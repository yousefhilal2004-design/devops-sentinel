#!/usr/bin/env bash
# Isolated WSL staging only. Restore the last verified app image; never reset DB.
set +x
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."

valid_ref() {
    [[ "$1" =~ ^ghcr[.]io/yousefhilal2004-design/devops-sentinel@sha256:[a-f0-9]{64}$ ]]
}

CANDIDATE=$(cat published-image.txt)
valid_ref "$CANDIDATE" || { echo "Invalid published image digest"; exit 1; }
[[ "$STAGING_DB_PASSWORD" =~ ^[a-fA-F0-9]{48}$ ]] || {
    echo "Staging DB password must be the original 48-character hex secret."
    exit 1
}

DRILL=$(printenv SIMULATE_STAGING_FAILURE || true)
case "$DRILL" in
    true|false|"") ;;
    *) echo "Invalid failure simulation parameter"; exit 1 ;;
esac

STATE_DIR="$HOME/.sentinel-staging"
mkdir -p "$STATE_DIR"
LAST_GOOD=""
if [[ -s "$STATE_DIR/last-good-image" ]]; then
    LAST_GOOD=$(cat "$STATE_DIR/last-good-image")
    valid_ref "$LAST_GOOD" || { echo "Invalid last-known-good image record"; exit 1; }
fi

if [[ "$DRILL" == true && ( -z "$LAST_GOOD" || "$CANDIDATE" == "$LAST_GOOD" ) ]]; then
    echo "Rollback drill requires a different candidate and a verified previous image."
    exit 1
fi

DOCKER_CONFIG=$(mktemp -d)
export DOCKER_CONFIG
cleanup_registry() {
    docker logout ghcr.io >/dev/null 2>&1 || true
    rm -rf "$DOCKER_CONFIG"
}
trap cleanup_registry EXIT

printf '%s' "$GHCR_TOKEN" | docker login ghcr.io \
    --username "$GHCR_USERNAME" --password-stdin

dc() {
    docker compose -p devops-sentinel-staging -f compose.staging.yaml "$@"
}

# Explicit error handling is required because this function runs in an if block.
# No down -v, database restore, or schema reversal is performed.
deploy_image() {
    export SENTINEL_IMAGE="$1"
    local mode="$2" cid running image service
    echo "Deploying staging image: $SENTINEL_IMAGE ($mode)"
    dc config --quiet || return 1
    if [[ "$mode" == rollback ]] && docker image inspect "$SENTINEL_IMAGE" >/dev/null 2>&1; then
        echo "Using the locally cached known-good image."
    else
        dc pull api worker || return 1
    fi
    dc up -d --no-build --pull never --wait --wait-timeout 150 || return 1
    dc ps || return 1

    curl --max-time 10 -fsS http://127.0.0.1:8002/health || return 1
    echo
    curl --max-time 10 -fsS -o /dev/null http://127.0.0.1:8002/services || return 1
    curl --max-time 10 -fsS -o /dev/null 'http://127.0.0.1:8002/checks?limit=1' || return 1

    for service in api worker; do
        cid=$(dc ps -q "$service") || return 1
        [[ -n "$cid" ]] || return 1
        running=$(docker inspect --format '{{.State.Running}}' "$cid") || return 1
        [[ "$running" == true ]] || return 1
        image=$(docker inspect --format '{{.Config.Image}}' "$cid") || return 1
        [[ "$image" == "$SENTINEL_IMAGE" ]] || return 1
    done
}

if deploy_image "$CANDIDATE" candidate; then
    if [[ "$DRILL" != true ]]; then
        if [[ -n "$LAST_GOOD" && "$LAST_GOOD" != "$CANDIDATE" ]]; then
            printf '%s\n' "$LAST_GOOD" > "$STATE_DIR/previous-good-image.tmp"
            mv "$STATE_DIR/previous-good-image.tmp" "$STATE_DIR/previous-good-image"
        fi
        printf '%s\n' "$CANDIDATE" > "$STATE_DIR/last-good-image.tmp"
        mv "$STATE_DIR/last-good-image.tmp" "$STATE_DIR/last-good-image"
        printf '%s\n' "$CANDIDATE" > deployed-image.txt
        echo "Staging deployment verified successfully."
        exit 0
    fi
    echo "SIMULATED FAILURE: deliberately reject the candidate after verification."
else
    echo "Candidate deployment or health verification failed."
fi

if [[ -z "$LAST_GOOD" ]]; then
    echo "No verified previous image exists. Manual recovery required."
    exit 1
fi

echo "Automatic rollback to the last verified image: $LAST_GOOD"
if deploy_image "$LAST_GOOD" rollback; then
    printf '%s\n' "$LAST_GOOD" > rolled-back-image.txt
    echo "Rollback verified successfully. The failed release remains rejected."
else
    echo "Rollback verification failed. Manual recovery required."
fi
# A rejected release must remain a failed Jenkins build, even if recovery works.
exit 1
