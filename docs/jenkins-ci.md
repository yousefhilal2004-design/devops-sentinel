# Jenkins CI/CD: DevOps Sentinel staging

This guide describes the tested local WSL Ubuntu implementation. GitHub Actions
continues to run independent quality and security workflows. Jenkins handles
tests, image publishing and automatic staging deployment.

## Architecture and prerequisites

- Jenkins with Pipeline, Git and Credentials Binding support.
- Python 3 with venv support, Git, Docker Engine, Docker Compose V2 or newer,
  Docker Buildx, and curl on the trusted Linux execution node.
- Docker daemon access for the Jenkins build user (privileged; local lab only).
- Host port 5433 free for the disposable CI test DB and port 8002 free for staging.
- A GitHub Container Registry account with package-publishing access.
- Jenkins running while SCM polling occurs.

The existing development Compose project uses port 8001. Staging uses project
name `devops-sentinel-staging`, its own PostgreSQL named volume
`devops-sentinel-staging_postgres_data`, and localhost port 8002. Neither
database is published on a host port during normal application operation.

## Jenkins credentials

Create the credentials in the trusted Jenkins credentials store. Never commit
or print the real values.

| Credential ID | Jenkins kind | Contents |
|---|---|---|
| `ghcr-credentials` | Username with password | GitHub username and a classic PAT with required package write/read scope; avoid unnecessary repo/delete scope |
| `sentinel-staging-db-password` | Secret text | An independently generated 48-character hex password, e.g. generated locally using `openssl rand -hex 24` |

Keep the same DB secret while using the existing staging volume. Rotating the
secret requires coordinating PostgreSQL role credentials and service config;
changing just the environment variable does not update an initialized PostgreSQL
database. Use a scoped, short-lived token where available. The local lab uses
temporary Docker credential configuration directories and cleans them up when
the shell exits.

## Configure the Jenkins Pipeline job

1. Create a Pipeline job named `sentinel-ci`.
2. Choose **Pipeline script from SCM**, and select Git.
3. Set the repository URL to
   `https://github.com/yousefhilal2004-design/devops-sentinel.git`.
4. Use the trusted branch `*/main` after merging (the feature branch was
   `*/feature/jenkins-ci` during verification).
5. Use `Jenkinsfile` as Script Path. The public repository checkout does not
   need a GitHub password.
6. Configure **Poll SCM** with `H/5 * * * *` (approximately every five minutes).
7. Start one manual default build to establish the SCM baseline.

Only `main` and the trusted Jenkins feature branch are allowed to publish.
Never configure this privileged local job to execute untrusted PR code.

## Pipeline stages

| Stage | Action |
|---|---|
| Checkout | Clean workspace and check out the configured revision |
| Automated Tests | Install dev requirements in a temporary venv; use a disposable PostgreSQL 17 container on loopback port 5433; run pytest; archive XML |
| Build Docker Image | Build the application once and label it with source revision and rollback-drill status |
| Verify Image | Confirm the sentinel non-root runtime user, Python, and application imports |
| Publish to GHCR | Authenticate with the scoped token, push the tested AMD64 manifest, inspect its remote digest, archive the release reference |
| Deploy Staging | Pull the recorded image digest; start isolated Compose services; verify health and exact running image references |
| Recovery | On unsuccessful deployment or release verification, attempt restoration of the last-known-good app image and verify health again |

The temporary test DB is distinct from the persistent application DBs. The
Jenkinsfile prevents overlapping builds of this job. The publishing stage uses
`docker push --platform linux/amd64` after a manifest compatibility issue
during initial GHCR publication. This does not publish local index-level
attestations. Signed artifacts and richer provenance are future improvements.

## Inspect a deployed staging release

After a normal successful build:

```bash
curl -fsS http://127.0.0.1:8002/health
docker ps --filter name=devops-sentinel-staging
docker inspect --format '{{.Config.Image}}' devops-sentinel-staging-api-1
```

Expected health response:

```json
{"status":"healthy","database":"connected"}
```

The staging API also provides Swagger at http://localhost:8002/docs.
The worker is checked as a running process with the same published image digest.

The pipeline archives `test-results.xml`, `published-tag.txt`,
`published-image.txt`, and (on successful deployment) `deployed-image.txt`.
The last verified app digest is also stored under
`$HOME/.sentinel-staging/last-good-image` for the Jenkins user, outside the
ephemeral workspace.

## Repeat the controlled rollback drill

1. Ensure a normal staging deployment finished successfully.
2. Open **Build with Parameters** on the trusted Jenkins job.
3. Select `SIMULATE_STAGING_FAILURE` and start the build.
4. The build creates a distinct candidate (with a drill label), deploys it,
   checks health, then deliberately rejects the release.
5. Verify the previous last-good image is restored and health remains good.
   The build should end in **FAILURE** because the release was rejected,
   while rollback verification succeeds. The recovered image digest is
   archived as `rolled-back-image.txt`.
6. Keep the parameter disabled for normal deployments.

The candidate image remains published as test evidence, not an approved release.
Always select the verified deployed digest, not simply the newest tag.

### Recorded local validation (December 2026)

- Automated SCM trigger detected the GitHub commit.
- The normal Build #10 ran 18 passing tests and deployed
  `sha256:62e3365ba10ad10be69ad4dbd1ea8b4b1c92d008116bd44ff27def5bb0583f09`.
- Build #11 published the controlled drill candidate
  `sha256:783f18bc1e5e55252825f4094d5e355f59be172413a22d5c8d7ffb43e02713e8`.
- The release gate intentionally rejected the candidate, restored the Build #10
  image for both API and worker, and returned a healthy API/database response.
  The existing staging database container remained running.
- The expected final status was FAILURE, with
  `Rollback verified successfully. The failed release remains rejected.`

## Limitations and security considerations

This is a single-host local learning deployment, not a production-hosted
service. Recreating a single API instance can briefly interrupt traffic.
Automatic rollback restores the application image using the current staging
configuration; it does not reverse database migrations. Test migration
compatibility, backups and configuration recovery separately.
Recovery after a machine crash or interrupted build may require manual action.
Production would require isolated build/deploy agents, explicit release
permissions, security gates integrated into publishing, TLS and authentication,
secret management beyond local lab credentials, and monitored rollout strategies.
