# Jenkins CI - local learning environment

This guide documents the Jenkins pipeline in the DevOps Sentinel repository.
The existing GitHub Actions workflows remain in place.

## Pipeline stages

1. Checkout the configured Git revision.
2. Run pytest against a disposable PostgreSQL 17 test container.
3. Archive the JUnit XML test report.
4. Build the Docker image.
5. Verify the non-root runtime user and Python application imports.

Images are tagged as `devops-sentinel:ci-<short-commit>-<build-number>`.
The temporary test container and Python virtual environment are cleaned up
when the test step ends. The application database is not used for testing.

## Run the pipeline

For the local WSL learning environment, configure a Jenkins Pipeline job
using **Pipeline script from SCM**, Git, and the repository URL:

```text
https://github.com/yousefhilal2004-design/devops-sentinel.git
Script Path: Jenkinsfile
```

Select the trusted branch you intend to build and run the pipeline once manually.
This pipeline requires Python with venv support, Docker, Git, an available local
port 5433, and network access for dependencies and base images.

For the local lab, enable **Poll SCM** with the schedule:

```text
H/5 * * * *
```

This checks for changes approximately every five minutes. After a new commit,
verify that the build was started by an SCM change rather than manually.
Keep Jenkins running while testing.

## Validation and limitations

The first SCM pipeline run on the feature branch completed successfully with
18 passing tests and successful image checks. Automatic SCM polling is the
next validation step. Registry publishing, deployment, and rollback automation
are not yet implemented in this Jenkins pipeline.

Docker access is privileged. Use only trusted branches in this private local
learning instance. A real shared CI system should use isolated build agents
and scoped deployment credentials, rather than running builds on its controller.
