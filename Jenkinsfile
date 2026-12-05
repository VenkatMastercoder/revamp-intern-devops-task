// CI/CD pipeline: Checkout -> Validate -> Build -> Tag -> Test -> Push to ECR -> Deploy to EC2 -> Verify
//
// Agent requirements: Docker with the Compose plugin, AWS CLI v2, curl, ssh/scp.
// Jenkins plugins: Pipeline, Git, GitHub (webhook trigger), SSH Agent.
// AWS access on the agent: an IAM instance role (preferred) or AWS CLI credentials
// allowed to push to the three ECR repositories.

pipeline {
    agent any

    triggers {
        githubPush()
        pollSCM('H/5 * * * *')
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    parameters {
        string(name: 'AWS_ACCOUNT_ID', defaultValue: '', description: 'AWS account ID owning the ECR repositories')
        string(name: 'EC2_HOST', defaultValue: '', description: 'Public IP or DNS name of the EC2 host')
        booleanParam(name: 'PUSH_TO_ECR', defaultValue: false, description: 'Push built images to Amazon ECR')
        booleanParam(name: 'DEPLOY_TO_EC2', defaultValue: false, description: 'Deploy built images from ECR to AWS EC2')
    }

    environment {
        // Deployment settings: edit defaults or pass via parameters for your AWS account and EC2 host
        AWS_REGION         = 'ap-southeast-1'      // AWS region of the ECR repositories
        EC2_USER           = 'ubuntu'              // SSH user on the EC2 host
        SSH_CREDENTIALS_ID = 'ec2-ssh-key'         // Jenkins credential ID (SSH private key) for the EC2 host
        APP_PORT           = '8080'                // Host port Nginx is published on
        DEPLOY_BRANCH      = 'main'                // Only this branch is eligible for ECR push and EC2 deploy

        SERVICES     = 'user-service product-service order-service'
        REMOTE_DIR   = "/home/${EC2_USER}/app"
        COMPOSE_TEST = "ci-${env.BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    env.GIT_SHORT = sh(script: 'git rev-parse --short=7 HEAD', returnStdout: true).trim()
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}-${env.GIT_SHORT}"
                    env.EFFECTIVE_ACCOUNT_ID = params.AWS_ACCOUNT_ID?.trim() ?: ''
                    env.EFFECTIVE_EC2_HOST   = params.EC2_HOST?.trim() ?: ''
                    if (env.EFFECTIVE_ACCOUNT_ID) {
                        env.REGISTRY_HOST = "${env.EFFECTIVE_ACCOUNT_ID}.dkr.ecr.${env.AWS_REGION}.amazonaws.com"
                        env.REGISTRY = "${env.REGISTRY_HOST}/"
                    } else {
                        env.REGISTRY_HOST = ''
                        env.REGISTRY = ''
                    }
                    // Plain pipeline jobs have no BRANCH_NAME; treat them as the deploy branch.
                    env.IS_DEPLOY_BRANCH = (env.BRANCH_NAME == null || env.BRANCH_NAME == env.DEPLOY_BRANCH).toString()
                    currentBuild.displayName = "#${env.BUILD_NUMBER} ${env.IMAGE_TAG}"
                }
                echo "Image tag: ${env.IMAGE_TAG}  Deploy branch: ${env.IS_DEPLOY_BRANCH}"
            }
        }

        stage('Validate') {
            steps {
                script {
                    if (params.PUSH_TO_ECR && !env.EFFECTIVE_ACCOUNT_ID) {
                        error 'AWS_ACCOUNT_ID is required when PUSH_TO_ECR=true'
                    }
                    if (params.DEPLOY_TO_EC2 && (!env.EFFECTIVE_ACCOUNT_ID || !env.EFFECTIVE_EC2_HOST)) {
                        error 'AWS_ACCOUNT_ID and EC2_HOST are required when DEPLOY_TO_EC2=true'
                    }
                }
                sh '''
                    set -eu
                    docker compose config --quiet
                    for svc in $SERVICES; do
                        test -f "services/$svc/Dockerfile"
                        test -f "services/$svc/package-lock.json"
                        # Stream source via stdin so syntax check works on both bare-metal and Docker-out-of-Docker agents
                        tar -cf - -C "services/$svc" src/index.js | docker run --rm -i -w /app node:24-alpine sh -c 'tar -xf - && node --check src/index.js'
                    done
                '''
            }
        }

        stage('Build') {
            steps {
                sh '''
                    set -eu
                    for svc in $SERVICES; do
                        docker build --pull -t "$svc:$IMAGE_TAG" "services/$svc"
                    done
                '''
            }
        }

        stage('Tag') {
            steps {
                sh '''
                    set -eu
                    for svc in $SERVICES; do
                        docker tag "$svc:$IMAGE_TAG" "${REGISTRY:-}$svc:$IMAGE_TAG"
                        docker tag "$svc:$IMAGE_TAG" "${REGISTRY:-}$svc:latest"
                    done
                '''
            }
        }

        stage('Test') {
            steps {
                sh '''
                    set -eu
                    NET_NAME="${COMPOSE_TEST}_app"
                    docker network create "$NET_NAME" >/dev/null
                    docker run -d --name "${COMPOSE_TEST}-user" --network "$NET_NAME" --network-alias user-service -e PORT=3001 "user-service:$IMAGE_TAG"
                    docker run -d --name "${COMPOSE_TEST}-product" --network "$NET_NAME" --network-alias product-service -e PORT=3002 "product-service:$IMAGE_TAG"
                    docker run -d --name "${COMPOSE_TEST}-order" --network "$NET_NAME" --network-alias order-service -e PORT=3003 "order-service:$IMAGE_TAG"
                    docker create --name "${COMPOSE_TEST}-nginx" --network "$NET_NAME" --network-alias nginx nginx:1.30-alpine
                    docker cp nginx/default.conf "${COMPOSE_TEST}-nginx:/etc/nginx/conf.d/default.conf"
                    docker start "${COMPOSE_TEST}-nginx"

                    # Wait for Nginx & services inside the isolated CI network
                    docker run --rm --network "$NET_NAME" alpine:3.20 sh -c '
                        for i in $(seq 1 20); do
                            wget -q -O /dev/null http://nginx/health && break
                            sleep 1
                        done
                        for path in health api/users api/products api/orders; do
                            echo "GET /$path"
                            wget -q -O - "http://nginx/$path"
                            echo
                        done
                        if wget -q -O /dev/null http://nginx/unknown; then
                            echo "Expected 404 for /unknown" >&2
                            exit 1
                        fi
                    '
                '''
            }
            post {
                always {
                    sh '''
                        docker rm -f "${COMPOSE_TEST}-nginx" "${COMPOSE_TEST}-user" "${COMPOSE_TEST}-product" "${COMPOSE_TEST}-order" >/dev/null 2>&1 || true
                        docker network rm "${COMPOSE_TEST}_app" >/dev/null 2>&1 || true
                    '''
                }
            }
        }

        stage('Push to ECR') {
            when { expression { env.IS_DEPLOY_BRANCH == 'true' && params.PUSH_TO_ECR } }
            steps {
                sh '''
                    set -eu
                    aws ecr get-login-password --region "$AWS_REGION" \
                        | docker login --username AWS --password-stdin "$REGISTRY_HOST"
                    for svc in $SERVICES; do
                        docker push "${REGISTRY}$svc:$IMAGE_TAG"
                        docker push "${REGISTRY}$svc:latest"
                    done
                '''
            }
        }

        stage('Deploy to EC2') {
            when { expression { env.IS_DEPLOY_BRANCH == 'true' && params.DEPLOY_TO_EC2 } }
            steps {
                sshagent(credentials: [env.SSH_CREDENTIALS_ID]) {
                    sh '''
                        set -eu
                        SSH_OPTS="-o StrictHostKeyChecking=accept-new -o ConnectTimeout=15"
                        TARGET="$EC2_USER@$EFFECTIVE_EC2_HOST"

                        ssh $SSH_OPTS "$TARGET" "mkdir -p $REMOTE_DIR/nginx"
                        scp $SSH_OPTS docker-compose.yml "$TARGET:$REMOTE_DIR/docker-compose.yml"
                        scp $SSH_OPTS nginx/default.conf "$TARGET:$REMOTE_DIR/nginx/default.conf"

                        # The EC2 host pulls from ECR with its IAM instance role; no keys are copied.
                        ssh $SSH_OPTS "$TARGET" \
                            "REMOTE_DIR=$REMOTE_DIR AWS_REGION=$AWS_REGION REGISTRY_HOST=$REGISTRY_HOST REGISTRY=$REGISTRY IMAGE_TAG=$IMAGE_TAG APP_PORT=$APP_PORT bash -s" <<'REMOTE'
set -eu
cd "$REMOTE_DIR"

aws ecr get-login-password --region "$AWS_REGION" \
    | docker login --username AWS --password-stdin "$REGISTRY_HOST"

# Keep the running release so it can be restored if this one fails
[ -f .env ] && cp .env .env.previous

cat > .env <<EOF
REGISTRY=$REGISTRY
IMAGE_TAG=$IMAGE_TAG
NGINX_PORT=$APP_PORT
EOF

docker compose pull
if ! docker compose up -d --no-build --wait --remove-orphans; then
    echo "Release $IMAGE_TAG failed health checks" >&2
    if [ -f .env.previous ]; then
        echo "Rolling back to the previous release" >&2
        cp .env.previous .env
        docker compose up -d --no-build --wait --remove-orphans || true
    fi
    exit 1
fi

docker image prune -f
echo "$IMAGE_TAG deployed at $(date -u +%FT%TZ)" >> releases.log
REMOTE
                    '''
                }
            }
        }

        stage('Verify') {
            when { expression { env.IS_DEPLOY_BRANCH == 'true' && params.DEPLOY_TO_EC2 } }
            steps {
                sh '''
                    set -eu
                    for path in health api/users api/products api/orders; do
                        echo "GET http://$EFFECTIVE_EC2_HOST:$APP_PORT/$path"
                        curl -fsS --retry 5 --retry-delay 3 --retry-all-errors --max-time 10 \
                            "http://$EFFECTIVE_EC2_HOST:$APP_PORT/$path"
                        echo
                    done
                '''
            }
        }
    }

    post {
        success {
            echo "Pipeline succeeded for ${env.IMAGE_TAG}"
        }
        failure {
            echo "Pipeline failed for ${env.IMAGE_TAG}; check the stage logs above"
        }
        always {
            sh '''
                for svc in $SERVICES; do
                    docker image rm -f "$svc:${IMAGE_TAG:-none}" "${REGISTRY:-}$svc:${IMAGE_TAG:-none}" >/dev/null 2>&1 || true
                done
                docker image prune -f >/dev/null 2>&1 || true
            '''
        }
    }
}
