// DevOps Sentinel - trusted local Jenkins CI pipeline.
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
                checkout scm
                script {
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
                sh 'docker build -t "$IMAGE_REF" .'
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
