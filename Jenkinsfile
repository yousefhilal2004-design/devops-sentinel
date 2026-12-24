// DevOps Sentinel - trusted local Jenkins CI/CD pipeline for staging.
// Use a trusted local node for this learning lab. Do not run untrusted
// pull-request code with Docker access on the Jenkins controller.
pipeline {
    agent any

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                script {
                    def scmVars = checkout scm
                    env.SOURCE_BRANCH = scmVars.GIT_BRANCH ?: ''
                    echo "Source branch: ${env.SOURCE_BRANCH}"
                    def revision = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()
                    env.IMAGE_REF = 'devops-sentinel:ci-' + revision + '-' + env.BUILD_NUMBER
                }
                sh 'git log -1 --oneline'
            }
        }

        stage('Automated Tests') {
            steps {
                sh '''
                    set -eu
                    VENV=$(mktemp -d)
                    DB_ID=""

                    cleanup() {
                        if [ -n "$DB_ID" ]; then
                            docker rm -f "$DB_ID" || true
                        fi
                        rm -rf "$VENV"
                    }
                    trap cleanup EXIT

                    python3 -m venv "$VENV"
                    "$VENV/bin/pip" install -r requirements-dev.txt

                    # This database and password are disposable CI fixtures only.
                    # If port 5433 is already occupied, fail rather than use it.
                    DB_ID=$(docker run -d --rm \\
                        -p 127.0.0.1:5433:5432 \\
                        -e POSTGRES_USER=sentinel \\
                        -e POSTGRES_PASSWORD=ci_test_only_password \\
                        -e POSTGRES_DB=sentinel_test \\
                        postgres:17)

                    READY=0
                    for i in $(seq 1 30); do
                        if docker exec "$DB_ID" pg_isready \\
                            -h 127.0.0.1 -U sentinel -d sentinel_test; then
                            READY=1
                            break
                        fi
                        sleep 2
                    done
                    test "$READY" = "1"

                    export APP_ENV=testing
                    export DATABASE_URL=postgresql://sentinel:ci_test_only_password@127.0.0.1:5433/sentinel_test
                    export ALLOWED_MONITOR_HOSTS=example.com
                    export MONITOR_INTERVAL_SECONDS=30
                    export MONITOR_TIMEOUT_SECONDS=5

                    "$VENV/bin/python" -m pytest -v --junitxml=test-results.xml
                '''
            }
            post {
                always {
                    archiveArtifacts artifacts: 'test-results.xml', allowEmptyArchive: true
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \\
                        --label org.opencontainers.image.source=https://github.com/yousefhilal2004-design/devops-sentinel \\
                        --label "org.opencontainers.image.revision=$(git rev-parse HEAD)" \\
                        -t "$IMAGE_REF" .
                '''
            }
        }

        stage('Verify Image') {
            steps {
                sh '''
                    test "$(docker image inspect --format '{{.Config.User}}' "$IMAGE_REF")" = sentinel
                    docker run --rm --entrypoint python "$IMAGE_REF" --version
                    docker run --rm --entrypoint python "$IMAGE_REF" \\
                        -c "import app.main; import worker.main; print('Application imports successful')"
                    docker image inspect --format '{{.Id}}' "$IMAGE_REF"
                    echo "Validated image: $IMAGE_REF"
                '''
            }
        }

        stage('Publish to GHCR') {
            when {
                expression {
                    // This private lab job builds only the branches we trust.
                    return env.SOURCE_BRANCH in [
                        'origin/main', 'main', 'refs/remotes/origin/main', 'refs/heads/main',
                        'origin/feature/jenkins-ci', 'feature/jenkins-ci',
                        'refs/remotes/origin/feature/jenkins-ci', 'refs/heads/feature/jenkins-ci'
                    ]
                }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'ghcr-credentials',
                    usernameVariable: 'GHCR_USERNAME',
                    passwordVariable: 'GHCR_TOKEN'
                )]) {
                    sh '''
                        set +x
                        set -eu
                        export DOCKER_CONFIG=$(mktemp -d)

                        cleanup_registry() {
                            docker logout ghcr.io >/dev/null 2>&1 || true
                            rm -rf "$DOCKER_CONFIG"
                        }
                        trap cleanup_registry EXIT

                        REGISTRY_REPO=ghcr.io/yousefhilal2004-design/devops-sentinel
                        TAG=$(printf '%s' "$IMAGE_REF" | cut -d: -f2)
                        REMOTE_IMAGE="$REGISTRY_REPO:$TAG"

                        printf '%s' "$GHCR_TOKEN" | docker login ghcr.io \\
                            --username "$GHCR_USERNAME" --password-stdin
                        docker tag "$IMAGE_REF" "$REMOTE_IMAGE"
                        # Lab compatibility: publish just the tested AMD64 manifest.
                        # The remote image will not carry the local index/attestations.
                        docker push --platform linux/amd64 "$REMOTE_IMAGE"

                        # Confirm the image exists remotely; preserve its immutable digest.
                        INSPECTION=$(docker buildx imagetools inspect "$REMOTE_IMAGE")
                        printf '%s\\n' "$INSPECTION"
                        DIGEST=$(printf '%s\\n' "$INSPECTION" | awk '/^Digest:/ {print $2; exit}')
                        case "$DIGEST" in
                            sha256:*) ;;
                            *) echo "Could not verify published image digest"; exit 1 ;;
                        esac
                        printf '%s@%s\\n' "$REGISTRY_REPO" "$DIGEST" > published-image.txt
                        printf '%s\\n' "$REMOTE_IMAGE" > published-tag.txt
                        echo "Published and verified: $REMOTE_IMAGE"
                    '''
                }
                archiveArtifacts artifacts: 'published-image.txt,published-tag.txt', fingerprint: true
            }
        }

        stage('Deploy Staging') {
            when {
                expression {
                    // Checkout cleans the workspace; this file exists only after publishing.
                    return fileExists('published-image.txt')
                }
            }
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'ghcr-credentials',
                        usernameVariable: 'GHCR_USERNAME',
                        passwordVariable: 'GHCR_TOKEN'
                    ),
                    string(
                        credentialsId: 'sentinel-staging-db-password',
                        variable: 'STAGING_DB_PASSWORD'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu
                        umask 077
                        export DOCKER_CONFIG=$(mktemp -d)
                        cleanup_registry() {
                            docker logout ghcr.io >/dev/null 2>&1 || true
                            rm -rf "$DOCKER_CONFIG"
                        }
                        trap cleanup_registry EXIT

                        export SENTINEL_IMAGE=$(cat published-image.txt)
                        printf '%s\\n' "$SENTINEL_IMAGE" | grep -Eq '^ghcr[.]io/yousefhilal2004-design/devops-sentinel@sha256:[a-f0-9]{64} {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}

                        printf '%s' "$STAGING_DB_PASSWORD" | grep -Eq '^[a-fA-F0-9]{48} {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}


                        dc() {
                            docker compose -p devops-sentinel-staging -f compose.staging.yaml "$@"
                        }

                        printf '%s' "$GHCR_TOKEN" | docker login ghcr.io \\
                            --username "$GHCR_USERNAME" --password-stdin

                        echo "Deploying verified staging image: $SENTINEL_IMAGE"
                        dc config --quiet
                        dc pull api worker
                        # The PostgreSQL 17 image is already available from tests.
                        # Never rebuild the verified application artifact during deploy.
                        dc up -d --no-build --pull never --wait --wait-timeout 150
                        dc ps

                        echo "Verifying staging API and database connectivity"
                        curl --max-time 10 -fsS http://127.0.0.1:8002/health
                        echo
                        curl --max-time 10 -fsS -o /dev/null http://127.0.0.1:8002/services
                        curl --max-time 10 -fsS -o /dev/null http://127.0.0.1:8002/checks?limit=1

                        for service in api worker; do
                            CID=$(dc ps -q "$service")
                            test -n "$CID"
                            test "$(docker inspect --format '{{.State.Running}}' "$CID")" = true
                            test "$(docker inspect --format '{{.Config.Image}}' "$CID")" = "$SENTINEL_IMAGE"
                        done

                        # Save the verified release identity outside the ephemeral workspace.
                        STATE_DIR="$HOME/.sentinel-staging"
                        mkdir -p "$STATE_DIR"
                        if [ -f "$STATE_DIR/last-good-image" ]; then
                            cp "$STATE_DIR/last-good-image" "$STATE_DIR/previous-good-image"
                        fi
                        printf '%s\\n' "$SENTINEL_IMAGE" > "$STATE_DIR/last-good-image.tmp"
                        mv "$STATE_DIR/last-good-image.tmp" "$STATE_DIR/last-good-image"
                        cp published-image.txt deployed-image.txt
                        echo "Staging deployment verified successfully."
                    '''
                }
                archiveArtifacts artifacts: 'deployed-image.txt', fingerprint: true
            }
        }
    }

    post {
        success {
            echo 'Pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check Console Output.'
        }
    }
}
