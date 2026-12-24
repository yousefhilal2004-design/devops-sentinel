
# 🛡️ DevOps Sentinel

### Service Monitoring Platform — From Development to Deployment

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)
![Jenkins](https://img.shields.io/badge/Jenkins-D24939?style=for-the-badge&logo=jenkins&logoColor=white)
![GHCR](https://img.shields.io/badge/GHCR-24292F?style=for-the-badge&logo=github&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge&logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?style=for-the-badge&logo=git&logoColor=white)

---

## 📖 Project Overview

DevOps Sentinel is a containerized service-monitoring platform
developed as an independent, hands-on DevOps engineering project.

The application allows users to register services, check their
availability, and review stored monitoring results through the REST API.

The main purpose of this project is to demonstrate how different
DevOps technologies and practices can work together throughout
the software development lifecycle.

The project covers application development, database integration,
Linux administration, automation, containerization, automated
testing, continuous integration, security scanning, monitoring,
deployment, and database recovery.

Rather than focusing on individual tools separately, DevOps Sentinel
combines these technologies into a single practical system.

**Verified CI/CD milestone:** Jenkins automatically detects Git changes, runs
18 automated tests against an isolated PostgreSQL database, builds and verifies
an image, publishes it to GHCR, and deploys the exact digest to local staging.
A controlled rollback drill restored the prior verified API and worker image
while the staging database remained running. See the [Jenkins CI/CD guide](docs/jenkins-ci.md).
This is a WSL-based learning deployment, not a public production environment.

---

## 📑 Table of Contents

- [Project Objectives](#-project-objectives)
- [Key Features](#-key-features)
- [Technology Stack](#-technology-stack)
- [System Architecture](#-system-architecture)
- [Project Development Roadmap](#-project-development-roadmap)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [API Documentation](#-api-documentation)
- [Database](#-database)
- [Background Worker](#-background-worker)
- [Docker and Containerization](#-docker-and-containerization)
- [Testing and Code Quality](#-testing-and-code-quality)
- [CI/CD Pipeline](#-cicd-pipeline)
- [Security](#-security)
- [Monitoring and Observability](#-monitoring-and-observability)
- [Linux Deployment](#-linux-deployment)
- [Database Backup and Recovery](#-database-backup-and-recovery)
- [Deployment Operations](#-deployment-operations)
- [Troubleshooting](#-troubleshooting)
- [Project Documentation](#-project-documentation)
- [Skills Demonstrated](#-skills-demonstrated)
- [Future Improvements](#-future-improvements)
- [Author](#-author)

---

## 🎯 Project Objectives

The main objectives of DevOps Sentinel are:

- Build a functional REST API using Python and FastAPI.
- Integrate PostgreSQL for persistent data storage.
- Implement background service-monitoring tasks.
- Apply Linux and Bash automation skills.
- Manage application configuration through environment variables.
- Containerize application components using Docker.
- Orchestrate multiple services using Docker Compose.
- Implement automated testing and code quality checks.
- Build continuous integration workflows using GitHub Actions and Jenkins.
- Publish verified images to GHCR and automate local staging deployment and application rollback.
- Identify security vulnerabilities in dependencies and images.
- Deploy and manage the application in a Linux environment.
- Implement database backup and recovery procedures.
- Document the complete development and deployment lifecycle.

---

## ✨ Key Features

### Application Features

- RESTful API using FastAPI.
- Service registration and management.
- Create, read, update, and delete operations.
- Background service availability monitoring.
- Monitoring check history.
- PostgreSQL database integration.
- Interactive Swagger API documentation.
- Application health endpoints.
- Environment-based configuration.

### DevOps Features

- Linux-based development environment.
- Bash automation scripts.
- Docker multi-stage builds.
- Non-root application containers.
- Docker Compose orchestration.
- Container health checks.
- Service dependency management.
- Internal Docker networking.
- Persistent Docker volumes.
- Automated CI with GitHub Actions and Jenkins (Pipeline as Code).
- Automatic SCM polling for the trusted Jenkins branch.
- Commit/build-number image tags and verified GHCR digests.
- Automated testing and linting.
- Dependency vulnerability auditing.
- Trivy container vulnerability scanning.

### Monitoring Features

- Periodic HTTPS availability checks for registered services.
- HTTP status codes and response times for each check.
- Persistent check history in PostgreSQL.
- Structured worker logs and API health checks.

### Deployment and Operations

- Local Linux deployment using WSL2.
- Private service port bindings.
- Deployment verification scripts.
- Database backup automation.
- Database recovery testing.
- Scheduled backups using cron.
- Application management scripts.
- Manual development deployment update workflow.
- Automated isolated staging deployment and post-deployment health verification.
- Tested application-image rollback after a simulated release rejection.

---

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Operating System | Ubuntu Linux, WSL2 |
| Programming | Python, Bash |
| Backend Framework | FastAPI |
| API Documentation | Swagger UI, OpenAPI |
| Database | PostgreSQL 17 |
| Background Processing | Python Worker |
| Version Control | Git |
| Repository Hosting | GitHub |
| Containerization | Docker |
| Container Orchestration | Docker Compose |
| Continuous Integration | GitHub Actions, Jenkins |
| Container Registry | GitHub Container Registry (GHCR) |
| Continuous Deployment | Jenkins, Docker Compose (local staging) |
| Automated Testing | pytest |
| Code Quality | Ruff |
| Dependency Security | pip-audit |
| Container Security | Trivy |
| Task Scheduling | Cron |
| Database Backup | pg_dump |
| Database Recovery | pg_restore |

---

## 🏗️ System Architecture

DevOps Sentinel consists of three main application services:

1. FastAPI application.
2. PostgreSQL database.
3. Background monitoring worker.

### Application Architecture

```mermaid
flowchart TD
    Client[User / API Client]
    API[FastAPI Application]
    DB[(PostgreSQL Database)]
    Worker[Background Monitoring Worker]
    Services[Registered External Services]
    Backup[Database Backup Files]

    Client -->|HTTP Requests| API
    API -->|Read and Write| DB
    Worker -->|Read Services| DB
    Worker -->|Availability Checks| Services
    Worker -->|Store Check Results| DB
    DB -->|pg_dump| Backup
```

### Development and Delivery Workflow

```mermaid
flowchart TD
    Git[GitHub repository] --> Actions[GitHub Actions CI and security]
    Git --> Jenkins[Jenkins SCM polling]
    Jenkins --> Tests[pytest and disposable PostgreSQL]
    Tests -->|Pass| Build[Docker build and image verification]
    Tests -->|Fail| Failed[Failed build; no release]
    Build --> Registry[GHCR: verified image digest]
    Registry --> Staging[Local staging: Docker Compose]
    Staging --> Check{Health and release checks pass?}
    Check -->|Yes| Good[Record last-good digest]
    Check -->|No| Rollback[Restore last-good app image]
    Rollback --> Recover[Verify recovered service and fail release]
```

GitHub Actions provides independent code-quality and security checks. Jenkins
runs its own tests and image verification before publishing and deploying to
staging. GitHub Actions security results are not currently a required gate in
the Jenkins publishing job. The existing development deployment remains manual.

---

## 📚 Project Development Roadmap

The project was developed progressively, starting with application
foundations and ending with local Linux deployment and operations.

The following table summarizes the major development phases.

| Phase | Focus | Main Technologies |
|---|---|---|
| Foundation | Project setup and Linux environment | Linux, Git, Python |
| Backend Development | REST API and application structure | FastAPI, Python |
| Database Integration | Persistent data storage | PostgreSQL |
| Monitoring Logic | Background service checks | Python Worker |
| Configuration and Automation | Environment variables and scripts | Bash, Python |
| Testing and Quality | Automated tests and code quality | pytest, Ruff |
| Containerization | Containerization and service orchestration | Docker, Docker Compose |
| CI and Security | Continuous integration and security | GitHub Actions, Trivy, pip-audit |
| Jenkins CI/CD | Pipeline as Code, SCM polling, image publishing | Jenkins, pytest, GHCR |
| Deployment | Linux operations and automated local staging | Linux, Bash, Cron, PostgreSQL, Docker Compose |
| Recovery Drill | Verify release rejection and restore last-good digest | Jenkins, Bash, GHCR |
| Kubernetes Fundamentals | Container orchestration fundamentals | Planned |
| Kubernetes Deployment | Kubernetes-based application deployment | Planned |

### Application Foundations

The initial development phases focused on building the application
and preparing the development environment.

Main activities included:

- Preparing the Linux development environment.
- Creating the Git repository.
- Configuring Python virtual environments.
- Organizing application directories.
- Developing REST API endpoints.
- Connecting the application to PostgreSQL.
- Implementing background monitoring tasks.
- Managing configuration and dependencies.
- Implementing automated tests.

### Docker and Docker Compose

The application was containerized to provide a consistent and
reproducible runtime environment.

Main activities included:

- Creating a Dockerfile.
- Implementing multi-stage Docker builds.
- Running the application as a non-root user.
- Configuring Docker Compose.
- Connecting the API, worker, and database.
- Configuring Docker networks.
- Implementing persistent database storage.
- Configuring container health checks.
- Managing service dependencies.

### CI/CD and Security

Continuous integration was introduced to automate application
validation and improve software quality.

Main activities included:

- Configuring GitHub Actions.
- Running Ruff linting and formatting checks.
- Executing automated pytest tests.
- Preparing an isolated test database.
- Auditing Python dependencies.
- Building Docker images automatically.
- Scanning container images using Trivy.
- Resolving dependency vulnerabilities.
- Preventing failed validation from being treated as successful.
- Adding a version-controlled Jenkinsfile, SCM polling and registry credentials.
- Publishing verified AMD64 image manifests and archiving their digests.

### Linux Deployment and Operations

The application was deployed in a local Ubuntu Linux environment
using WSL2 and Docker Compose.

Main activities included:

- Preparing the deployment environment.
- Configuring private environment files.
- Binding application ports to localhost.
- Resolving host port conflicts.
- Deploying the API, database, and background worker.
- Creating deployment verification scripts.
- Implementing PostgreSQL backup procedures.
- Implementing database recovery testing.
- Preparing scheduled backups using cron.
- Creating deployment management scripts.
- Preparing manual development deployment updates.
- Configuring a separate Jenkins-managed staging environment on port 8002.
- Verifying health, database connectivity and running API/worker image identities.
- Exercising automatic application-image rollback in staging.
- Completing project documentation.

### Future Stages

Kubernetes fundamentals and Kubernetes deployment are planned
as future extensions after completing dedicated Kubernetes learning.

---

## 📂 Project Structure

```text
devops-sentinel/
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── security.yml
├── app/
│   ├── __init__.py
│   ├── config.py
│   ├── database.py
│   ├── main.py
│   └── models.py
├── worker/
│   ├── __init__.py
│   └── main.py
├── tests/
│   ├── conftest.py
│   ├── test_api.py
│   └── test_worker.py
├── scripts/
│   ├── backup_compose.sh
│   ├── backup_postgres.sh
│   └── check_postgres.sh
├── deploy/
│   ├── verify.sh
│   ├── backup-db.sh
│   ├── test-restore.sh
│   ├── manage.sh
│   ├── update.sh
│   └── staging-release.sh
├── docs/
│   └── jenkins-ci.md
├── .dockerignore
├── .gitignore
├── .env.example
├── .env.compose.example
├── Dockerfile
├── Jenkinsfile
├── compose.yaml
├── compose.staging.yaml
├── pyproject.toml
├── requirements.txt
├── requirements-dev.txt
└── README.md
```

The structure separates application logic, background processing,
testing, deployment automation, and documentation.

---

## 🚀 Getting Started

### Prerequisites

Make sure the following tools are installed:

- Git
- Docker Engine or Docker Desktop
- Docker Compose
- Linux or WSL2
- Python for local development

Verify Docker:

```bash
docker --version
docker compose version
```

Verify Git:

```bash
git --version
```

### 1. Clone the Repository

Using HTTPS:

```bash
git clone https://github.com/yousefhilal2004-design/devops-sentinel.git

cd devops-sentinel
```

Or using SSH:

```bash
git clone git@github.com:yousefhilal2004-design/devops-sentinel.git

cd devops-sentinel
```

### 2. Configure Environment Variables

Create the local environment file:

```bash
cp .env.compose.example .env.compose

chmod 600 .env.compose
```

Edit the configuration:

```bash
nano .env.compose
```

Configure the database credentials, application settings,
and approved monitoring hosts.

Replace example passwords with unique passwords.

Never commit the actual environment file to GitHub.

### 3. Validate Docker Compose

```bash
docker compose --env-file .env.compose config --quiet
```

### 4. Build and Start the Application

```bash
docker compose --env-file .env.compose up -d --build --remove-orphans
```

The `--remove-orphans` flag removes obsolete containers from this Compose
project. It does not delete the PostgreSQL named volume or its data.

### 5. Verify Container Status

```bash
docker compose --env-file .env.compose ps
```

The following three services should be running:

| Service | Purpose |
|---|---|
| api | FastAPI REST API |
| db | PostgreSQL database |
| worker | Background monitoring |

### 6. Access the Application

| Service | URL |
|---|---|
| FastAPI | http://localhost:8001 |
| Swagger UI | http://localhost:8001/docs |
| ReDoc | http://localhost:8001/redoc |
| OpenAPI | http://localhost:8001/openapi.json |
| Health Endpoint | http://localhost:8001/health |

The API is published on localhost port 8001; the database and worker
remain on the internal Docker network.

---

## 🔌 API Documentation

DevOps Sentinel provides REST API endpoints for managing
registered services and accessing monitoring information.

### Available Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Application information |
| GET | `/health` | Application health |
| GET | `/docs` | Swagger documentation |
| GET | `/redoc` | ReDoc documentation |
| GET | `/openapi.json` | OpenAPI specification |
| POST | `/services` | Register a new service |
| GET | `/services` | List registered services |
| GET | `/services/{service_id}` | Retrieve a service |
| PATCH | `/services/{service_id}` | Update a service |
| DELETE | `/services/{service_id}` | Delete a service |
| GET | `/checks` | Retrieve recent monitoring checks |
| GET | `/services/{service_id}/checks` | Retrieve monitoring history |

### Check Application Health

```bash
curl -fsS http://localhost:8001/health
```

### List Registered Services

```bash
curl -fsS http://localhost:8001/services
```

### Retrieve a Specific Service

Replace SERVICE_ID with an existing service identifier.

```bash
curl -fsS http://localhost:8001/services/SERVICE_ID
```

### Retrieve Monitoring History

```bash
curl -fsS \
  "http://localhost:8001/services/SERVICE_ID/checks?limit=10"
```

### Interactive API Testing

Swagger UI provides an interactive interface for testing
API endpoints and viewing request and response schemas.

Open:

http://localhost:8001/docs

Use the documented request schemas when creating or updating
registered services.

---

## 🗄️ Database

PostgreSQL is used as the main database for DevOps Sentinel.

The database stores registered services and monitoring results.

### Database Features

- Persistent application data.
- Integration with FastAPI.
- Integration with the background worker.
- Docker volume-based storage.
- Database health checks.
- Environment-based credentials.
- Separate test database.
- Backup and recovery support.

### Database Access

PostgreSQL runs internally on port 5432.

The database port is not published to the host in the
current application deployment.

Application components communicate with PostgreSQL through
Docker's internal network.

### Persistent Storage

Docker volumes are used to preserve database data when
containers are stopped or recreated.

View existing volumes:

```bash
docker volume ls
```

Avoid removing database volumes unless the stored data is
no longer required and an appropriate backup exists.

---

## ⚙️ Background Worker

The background worker performs service-monitoring tasks
independently of the FastAPI application.

### Worker Responsibilities

- Retrieve registered services from PostgreSQL.
- Perform service availability checks.
- Process monitoring results.
- Store check history in PostgreSQL.
- Continue monitoring independently of API requests.

The worker runs as a separate Docker Compose service.

### View Worker Logs

```bash
docker compose --env-file .env.compose logs --tail=100 worker
```

Follow worker logs:

```bash
docker compose --env-file .env.compose logs -f worker
```

The monitoring worker should only check authorized services
that satisfy the application's monitoring configuration.

---

## 🐳 Docker and Containerization

Docker provides a consistent runtime environment for
DevOps Sentinel.

### Docker Implementation

The project uses:

- Multi-stage Docker builds.
- A Python-based application image.
- Separate builder and runtime stages.
- Optimized dependency installation.
- Non-root application execution.
- Docker Compose service orchestration.
- Container health checks.
- Persistent volumes.
- Internal networking.
- Environment-based configuration.

### Container Architecture

```mermaid
flowchart TD
    Host[Linux Host]

    subgraph Docker[Docker Compose Environment]
        API[API Container]
        Worker[Worker Container]
        DB[(PostgreSQL Container)]

        API --> DB
        Worker --> DB
    end

    Host -->|127.0.0.1:8001| API
```

### Build the Application Image

```bash
docker compose --env-file .env.compose build
```

### Start Services

```bash
docker compose --env-file .env.compose up -d --remove-orphans
```

### Stop Services

```bash
docker compose --env-file .env.compose stop
```

### Restart Services

```bash
docker compose --env-file .env.compose restart
```

### View Logs

```bash
docker compose --env-file .env.compose logs --tail=100
```

### Remove Containers While Preserving Named Volumes

```bash
docker compose --env-file .env.compose down
```

Do not use `down -v` during normal operations because it
removes Compose-managed volumes and may delete application data.

---

## 🧪 Testing and Code Quality

Automated testing and code quality checks are important parts
of the development workflow.

### Create a Python Virtual Environment

```bash
python3 -m venv .venv

source .venv/bin/activate
```

### Install Dependencies

```bash
python -m pip install -r requirements.txt

python -m pip install -r requirements-dev.txt
```

### Ruff Linting

```bash
python -m ruff check app worker tests
```

Automatically fix supported linting issues:

```bash
python -m ruff check app worker tests --fix
```

### Ruff Formatting

Check formatting:

```bash
python -m ruff format --check app worker tests
```

Apply formatting:

```bash
python -m ruff format app worker tests
```

### Test Database

Integration tests use a separate PostgreSQL database.

| Setting | Value |
|---|---|
| Container | sentinel-test-db |
| Database | sentinel_test |
| Host Port | 5433 |
| Container Port | 5432 |

The test database is isolated from the deployed application
database.

Create the test database container if it does not already exist:

```bash
docker run -d \
  --name sentinel-test-db \
  -e POSTGRES_USER=sentinel \
  -e POSTGRES_PASSWORD=sentinel_local_dev_only \
  -e POSTGRES_DB=sentinel_test \
  -p 127.0.0.1:5433:5432 \
  postgres:17
```

The example password above is intended only for disposable
local testing.

If the container already exists, start it instead:

```bash
docker start sentinel-test-db
```

Verify database readiness:

```bash
docker exec sentinel-test-db \
  pg_isready -U sentinel -d sentinel_test
```

### Run Automated Tests

Use the isolated test database configuration before running tests.

```bash
export DATABASE_URL="postgresql://sentinel:sentinel_local_dev_only@127.0.0.1:5433/sentinel_test"

export ALLOWED_MONITOR_HOSTS="example.com"

python -m pytest -v
```

Clear the temporary database configuration after testing:

```bash
unset DATABASE_URL
unset ALLOWED_MONITOR_HOSTS
```

Never run database integration tests against the deployed
application database.

---

## 🔄 CI/CD Pipeline

DevOps Sentinel combines GitHub Actions for code-quality and security checks
with a version-controlled Jenkins CI/CD pipeline for registry publishing and
staging delivery.

### GitHub Actions CI

The GitHub Actions workflows provide feedback about code quality, testing,
dependency security, and container security.

### Pipeline Components

| Component | Purpose |
|---|---|
| Repository Checkout | Retrieve source code |
| Python Setup | Prepare Python environment |
| Dependency Installation | Install required packages |
| Ruff Linting | Detect code quality issues |
| Ruff Formatting | Validate formatting |
| PostgreSQL Test Service | Provide isolated test database |
| pytest | Execute automated tests |
| Dependency Audit | Identify vulnerable packages |
| Docker Build | Build the application image |
| Trivy Scan | Detect container vulnerabilities |

### Pipeline Workflow

```mermaid
flowchart TD
    Push[Git Push / Pull Request]
    CI[GitHub Actions]
    Quality[Lint and Format]
    Test[Automated Tests]
    Audit[Dependency Audit]
    Build[Docker Image Build]
    Scan[Trivy Security Scan]
    Result{Validation Passed?}
    Success[Successful CI]
    Failure[Failed CI - Review Logs]

    Push --> CI
    CI --> Quality
    CI --> Test
    CI --> Audit
    CI --> Build
    Build --> Scan
    Quality --> Result
    Test --> Result
    Audit --> Result
    Scan --> Result
    Result -->|Yes| Success
    Result -->|No| Failure
```

### View Pipeline Results

[GitHub Actions Workflows](https://github.com/yousefhilal2004-design/devops-sentinel/actions)

### Jenkins CI/CD

| Stage | Responsibility |
|---|---|
| Checkout | Retrieve the configured Git revision; tag images by commit and build number |
| Automated Tests | Run 18 pytest tests using a disposable PostgreSQL 17 database |
| Build Docker Image | Package the tested revision, including source and revision labels |
| Verify Image | Check non-root user, Python version and application imports |
| Publish to GHCR | Push the AMD64 image and archive its immutable registry digest |
| Deploy Staging | Pull the exact digest, start separate Compose services and verify health |
| Automatic Rollback | Restore the prior verified image if the release gate fails |

See [Jenkins setup, credential IDs, deployment and rollback guide](docs/jenkins-ci.md)
for the reproducible workflow. Registry and DB credentials are stored in
Jenkins, not in source code. The staging job is for trusted local builds only.

### Verified rollback drill

In Jenkins build #11, all 18 tests passed, the candidate was published and
deployed, and a simulated post-deployment release gate deliberately rejected it.
Jenkins restored the previous digest and verified the API, worker and database.

| Evidence | Result |
|---|---|
| Candidate digest | `sha256:783f18bc1e5e…` |
| Restored known-good digest | `sha256:62e3365ba10a…` |
| API health after recovery | Healthy; database connected |
| Jenkins release status | FAILURE (intentional release rejection) |

The staging DB volume was preserved. A single-host Compose rollout can have a
brief service interruption. This exercise demonstrates application-image rollback,
not database schema rollback or guaranteed zero downtime.

---

## 🔐 Security

Security is integrated into the development, containerization,
and deployment workflow.

### Dependency Security

Python dependencies are audited to identify known vulnerabilities.

```bash
python -m pip_audit -r requirements.txt
```

### Container Security

Trivy scans the application container image for known
vulnerabilities.

The CI security policy checks high and critical severity findings.

A failed security scan requires reviewing the affected packages,
updating vulnerable dependencies when fixes are available,
rebuilding the image, and running the validation again.

### Container Hardening

The application Docker image uses:

- Multi-stage builds.
- Non-root execution.
- A separate runtime environment.
- Reduced unnecessary runtime tooling.
- Dependency vulnerability scanning.

### Secret Management

Sensitive configuration is stored in local environment files.

Examples include:

- Database passwords.
- Application database connection settings.

Only example configuration files should be committed.

The actual `.env.compose` file must remain private.

Verify that the environment file is ignored:

```bash
git check-ignore .env.compose
```

Verify that it is not tracked:

```bash
git ls-files .env.compose
```

### Network Security

The current deployment uses private host bindings.

| Service | Host Binding |
|---|---|
| FastAPI | 127.0.0.1:8001 |
| PostgreSQL | Not published |
| Worker | Not published |

This configuration reduces unnecessary network exposure.

A public production deployment would require additional
security controls, authentication, HTTPS, and infrastructure
hardening.

---

## 📊 Monitoring and Observability

The background Python worker checks approved HTTPS services at a
configurable interval and records the results in PostgreSQL.
Each check includes its availability status, HTTP status code,
response time, optional error message, and timestamp.

### Monitoring Architecture

```mermaid
flowchart LR
    Worker[Python Background Worker]
    Targets[Approved HTTPS Services]
    DB[(PostgreSQL)]
    API[FastAPI]
    User[API Client]
    Worker -->|Availability Checks| Targets
    Worker -->|Store Check Results| DB
    API -->|Read History| DB
    User -->|View Results| API
```

### Check Service Availability

Inspect recent check results:

```bash
curl -fsS http://localhost:8001/checks
```

Inspect the history of a registered service (replace the ID as needed):

```bash
curl -fsS http://localhost:8001/services/1/checks
```

### Inspect Health and Logs

```bash
curl -fsS http://localhost:8001/health
docker compose --env-file .env.compose logs --tail=100 api worker
```

The health endpoint checks database connectivity, and the worker's
structured logs report service check results and errors.


---

## 🖥️ Linux Deployment

The current deployment environment is Ubuntu Linux running
through WSL2.

This environment was used to practice Linux deployment,
Docker Compose operations, private networking, application
verification, and database management.

### Deployment Architecture

```mermaid
flowchart TD
    Windows[Windows Host]
    WSL[Ubuntu WSL2]

    subgraph Application[Docker Compose Stack]
        API[FastAPI]
        DB[(PostgreSQL)]
        Worker[Monitoring Worker]
    end

    Windows --> WSL
    WSL --> API
    API --> DB
    Worker --> DB
```

### Port Configuration

| Service | Host Port | Container Port |
|---|---:|---:|
| Development FastAPI | 8001 (localhost) | 8000 |
| Jenkins staging FastAPI | 8002 (localhost) | 8000 |
| PostgreSQL (both environments) | Private | 5432 |

The development and staging Compose projects have separate networks and named
volumes. PostgreSQL is not published to the host. Jenkins staging is described
in the [deployment guide](docs/jenkins-ci.md).

### Deploy the Application

```bash
docker compose --env-file .env.compose up -d --build --remove-orphans
```

### Verify Deployment

```bash
docker compose --env-file .env.compose ps
```

Run the deployment verification script:

```bash
./deploy/verify.sh
```

The script checks:

- Docker Compose configuration.
- Container status.
- API health endpoint.
- Recent service check results from the API.

### Deployment Scope

The current deployment is a local Linux learning deployment.

The application can be adapted to a dedicated Ubuntu server,
but remote production hosting is not claimed as part of the
current implementation.

---

## 💾 Database Backup and Recovery

Database backup and recovery procedures are included to
protect application data and practice operational reliability.

### Backup Architecture

```mermaid
flowchart LR
    DB[(Application Database)]
    Dump[pg_dump]
    File[Timestamped Backup File]
    Restore[pg_restore]
    TestDB[(Temporary Recovery Database)]
    Verify[Recovery Verification]

    DB --> Dump
    Dump --> File
    File --> Restore
    Restore --> TestDB
    TestDB --> Verify
```

### Create a Database Backup

```bash
./deploy/backup-db.sh
```

Backups are stored outside the Git repository:

```text
~/sentinel-backups/
```

The backup script uses:

- PostgreSQL pg_dump.
- Timestamped backup filenames.
- PostgreSQL custom backup format.
- Restricted file permissions.
- Temporary files during backup creation.
- Archive validation using pg_restore.

### View Available Backups

```bash
ls -lh ~/sentinel-backups/
```

### Test Database Recovery

Select an existing backup file:

```bash
LATEST_BACKUP="$(find "$HOME/sentinel-backups" \
    -maxdepth 1 \
    -type f \
    -name 'sentinel-*.dump' \
    | sort | tail -n 1)"
```

Run the recovery test:

```bash
./deploy/test-restore.sh "$LATEST_BACKUP"
```

The recovery script restores the selected backup into a
temporary database.

This allows backup recovery to be tested without overwriting
the application database.

### Scheduled Backups

Cron can be used to schedule daily database backups.

Example schedule:

```cron
0 2 * * * /absolute/path/to/devops-sentinel/deploy/backup-db.sh >> /absolute/path/to/backup.log 2>&1
```

Replace the example paths with the actual deployment and
log file paths.

In WSL2, scheduled backups require WSL and Docker to be running.

Local backup files should eventually be supplemented with
encrypted off-site backups and a backup retention policy.

---

## 🔧 Deployment Operations

The deploy directory contains Bash scripts that simplify
application administration.

### Deployment Scripts

| Script | Responsibility |
|---|---|
| verify.sh | Verify application endpoints |
| backup-db.sh | Create PostgreSQL backups |
| test-restore.sh | Test database recovery |
| manage.sh | Manage application services |
| update.sh | Perform manual development deployment updates |
| staging-release.sh | Deploy and verify published digests; restore last-known-good staging image |

### Application Management

Display available commands:

```bash
./deploy/manage.sh help
```

Start the application:

```bash
./deploy/manage.sh start
```

Stop the application:

```bash
./deploy/manage.sh stop
```

Restart the application:

```bash
./deploy/manage.sh restart
```

Check application status:

```bash
./deploy/manage.sh status
```

View API logs:

```bash
./deploy/manage.sh logs api
```

View worker logs:

```bash
./deploy/manage.sh logs worker
```

Follow application logs:

```bash
./deploy/manage.sh follow api
```

Verify application endpoints:

```bash
./deploy/manage.sh verify
```

Create a database backup:

```bash
./deploy/manage.sh backup
```

### Manual Deployment Updates

The update script provides a basic deployment workflow.

```mermaid
flowchart TD
    Start[Start Update]
    Clean[Check Git Working Directory]
    Backup[Create Database Backup]
    Pull[Pull Latest Changes]
    Config[Validate Compose Configuration]
    Build[Build Application Image]
    Deploy[Update Containers]
    Verify[Verify Application Endpoints]
    Finish[Update Completed]

    Start --> Clean
    Clean --> Backup
    Backup --> Pull
    Pull --> Config
    Config --> Build
    Build --> Deploy
    Deploy --> Verify
    Verify --> Finish
```

Before updating, make sure the working directory is clean
and the latest changes have passed CI validation.

```bash
git status
```

Run the update script:

```bash
./deploy/update.sh
```

This manual development update script does not automatically roll back.
Jenkins staging uses the separate `deploy/staging-release.sh` script for
verified application-image rollback.

---

## 🩺 Troubleshooting

### Container Status

```bash
docker compose --env-file .env.compose ps -a
```

### Application Logs

```bash
docker compose --env-file .env.compose logs --tail=100 api
```

### Database Logs

```bash
docker compose --env-file .env.compose logs --tail=100 db
```

### Worker Logs

```bash
docker compose --env-file .env.compose logs --tail=100 worker
```

### Port Already in Use

A port conflict occurs when another application or container
is already using the required host port.

Check active listening ports:

```bash
sudo ss -ltnp
```

Check published Docker ports:

```bash
docker ps --format 'table {{.Names}}\t{{.Ports}}'
```

Change the host-side port mapping when necessary without
changing the application's internal container port.

### API Container Is Unhealthy

Check API and database logs:

```bash
docker compose --env-file .env.compose logs api db
```

Verify database health and application configuration.

### No Recent Monitoring Results

Check that at least one service is registered and enabled:

```bash
curl -fsS http://localhost:8001/services
docker compose --env-file .env.compose logs --tail=100 worker
```

Verify the target is an approved public HTTPS host, check its error
message in the monitoring history, and allow the worker's configured
interval to elapse before checking again.


### GitHub HTTPS Authentication Failure

GitHub does not support account password authentication
for Git operations over HTTPS.

If SSH authentication is configured, update the remote:

```bash
git remote set-url origin \
  git@github.com:yousefhilal2004-design/devops-sentinel.git
```

Test SSH authentication:

```bash
ssh -T git@github.com
```

Push changes:

```bash
git push origin main
```

---

## 📋 Project Documentation

The README is the main project documentation. The FastAPI application
also exposes interactive Swagger UI at `/docs` and OpenAPI at `/openapi.json`.

---

## 🧠 Skills Demonstrated

This project demonstrates practical experience across
multiple areas of DevOps engineering.

### Linux Administration

- Linux command-line operations.
- File and directory management.
- File permissions.
- Process and service management.
- Environment configuration.
- Scheduled tasks.
- Application troubleshooting.

### Bash and Automation

- Bash scripting.
- Error handling.
- Environment variables.
- Deployment automation.
- Backup automation.
- Operational scripts.
- Recovery testing.

### Git and GitHub

- Repository management.
- Version control.
- Structured commits.
- Remote repository management.
- SSH authentication.
- GitHub Actions and Jenkins integration.
- Version-controlled pipelines and feature-branch development.
- Project documentation.

### Networking

- HTTP communication.
- API endpoints.
- Service availability monitoring.
- TCP port configuration.
- Docker networking.
- Localhost bindings.
- Internal service communication.
- Port conflict troubleshooting.

### Python and Backend Development

- Python application development.
- REST API implementation.
- FastAPI.
- Background processing.
- Dependency management.
- Database integration.
- Automated testing.

### Docker

- Docker image creation.
- Dockerfile development.
- Multi-stage builds.
- Docker Compose.
- Container networking.
- Persistent volumes.
- Container health checks.
- Service orchestration.
- Container troubleshooting.

### CI/CD and Security

- Continuous integration.
- Automated quality checks.
- Automated testing.
- Container image validation.
- Dependency vulnerability auditing.
- Container vulnerability scanning.
- Secret management.
- Basic container hardening.
- Registry authentication, immutable image digests and artifact traceability.
- Automated deployment and rollback with Jenkins.

### Monitoring and Observability

- Service availability checks.
- HTTP status and response time tracking.
- Persistent monitoring history.
- Health endpoints and structured logs.

### Deployment and Operations

- Linux application deployment.
- Application lifecycle management.
- Deployment verification.
- Database backup.
- Database recovery testing.
- Scheduled backups.
- Manual development deployment updates.
- Automated staging deployments and health verification.
- Recovery from an intentionally rejected release.
- Operational troubleshooting.

---

## 🔮 Future Improvements

The current project provides a foundation for more advanced
DevOps and infrastructure engineering topics.

### Infrastructure

- Dedicated remote Linux server deployment.
- Cloud infrastructure deployment.
- Infrastructure as Code using Terraform.
- Configuration management using Ansible.

### Container Orchestration

- Kubernetes fundamentals.
- Kubernetes Deployments and Services.
- ConfigMaps and Secrets.
- Persistent Volumes.
- Kubernetes health probes.
- Helm charts.
- Kubernetes-based application deployment.

### CI/CD

- Dedicated remote staging and production deployment environments.
- Integrated security approval gates for Jenkins publishing.
- Signed images, published attestations and stronger release provenance.
- GitOps workflows and versioned release automation.
- Database migration compatibility and configuration rollback.

### Security

- HTTPS reverse proxy.
- API authentication and authorization.
- Advanced secret management.
- Additional container security policies.
- Software Bill of Materials.
- Image signing.

### Observability

- Automated alerting.
- Centralized logging.
- Distributed tracing.
- OpenTelemetry.
- Infrastructure monitoring.
- Service-level objectives.

### Reliability

- Automated backup retention.
- Encrypted off-site backups.
- Disaster recovery procedures.
- High availability.
- Load balancing.
- Performance testing.

---

## 📌 Project Status

DevOps Sentinel currently focuses on the complete
Docker Compose–based application lifecycle.

| Area | Status |
|---|---|
| Application Development | Implemented |
| PostgreSQL Integration | Implemented |
| Background Monitoring | Implemented |
| Linux and Bash Automation | Implemented |
| Docker Containerization | Implemented |
| Docker Compose | Implemented |
| Automated Testing | Implemented |
| GitHub Actions CI | Implemented |
| Jenkins CI and SCM polling | Implemented and verified |
| GHCR image publishing by digest | Implemented and verified |
| Automated local staging deployment | Implemented and verified |
| Application-image rollback (controlled drill) | Implemented and verified |
| Security Scanning | Implemented |
| Service Check History and Logs | Implemented |
| Local Linux Deployment | Implemented |
| Backup and Recovery Scripts | Implemented |
| Deployment Management Scripts | Implemented |
| Automated Remote Deployment | Planned |
| Cloud Infrastructure | Planned |
| Terraform | Planned |
| Kubernetes | Planned |
| Helm | Planned |

The current milestone covers development, containerization, CI/CD, GHCR image
publishing, automated local staging deployment and a tested rollback drill.

Kubernetes integration will be introduced in future versions
after completing dedicated Kubernetes learning.

---

## 🎓 What I Learned

Building DevOps Sentinel helped me understand how different
DevOps tools work together in a practical application.

During this project, I practiced building a backend application,
connecting it to a database, running background tasks,
containerizing services, and managing their communication.

I also learned how to automate testing and code quality checks,
identify security vulnerabilities, inspect service check history,
and manage an application deployment in a Linux environment.

Some of the most important lessons were:

- Understanding the complete application lifecycle.
- Troubleshooting container startup failures.
- Resolving host port conflicts.
- Managing application configuration securely.
- Investigating failed CI workflows and registry manifest compatibility.
- Validating automatic polling, digest-based releases and a rollback drill.
- Updating vulnerable dependencies.
- Understanding the importance of persistent storage.
- Preparing database backup and recovery procedures.
- Understanding the difference between monitoring and deployment.
- Writing clear technical documentation.

This project represents an important milestone in my
DevOps learning journey and provides a foundation for
future cloud and Kubernetes projects.

---

## 👨‍💻 Author

**Yousef Aed Hilal**

Computer Engineering — Birzeit University

Aspiring DevOps Engineer

Interests:

- DevOps Engineering
- Linux Administration
- Cloud Computing
- Infrastructure Automation
- Containerization
- CI/CD
- Monitoring and Observability

GitHub:

https://github.com/yousefhilal2004-design

Project Repository:

https://github.com/yousefhilal2004-design/devops-sentinel

---

## ⭐ Acknowledgments

This project was developed as an independent practical learning
project to apply DevOps engineering concepts in a complete
application environment.

The project uses open-source technologies including Python,
FastAPI, PostgreSQL, Docker, and GitHub Actions.

---

**DevOps Sentinel — Build. Test. Secure. Deploy. Monitor. Improve.**
