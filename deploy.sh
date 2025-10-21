#!/bin/bash
# deploy.sh - Automated deployment script for DevOps Stage 1
# Make sure this file is executable: chmod +x deploy.sh

# --- Function to log messages ---
log() {
    echo "$(date +"%Y-%m-%d %H:%M:%S") - $1"
}

# --- Step 1: Collect parameters from user ---
read -p "Enter Git Repository URL: " GIT_REPO
read -p "Enter Personal Access Token (PAT): " PAT
read -p "Enter branch name (default: main): " BRANCH
BRANCH=${BRANCH:-main}
read -p "Enter remote server username: " SSH_USER
read -p "Enter remote server IP: " SSH_IP
read -p "Enter SSH key path: " SSH_KEY
read -p "Enter application port: " APP_PORT

log "Parameters collected."

# --- Step 2: Clone the repository ---
PROJECT_NAME=$(basename "$GIT_REPO" .git)

if [ -d "$PROJECT_NAME" ]; then
    log "Project directory $PROJECT_NAME exists. Skipping clone..."
    cd "."   # Stay in current folder
else
    log "Cloning repository $GIT_REPO..."
    git clone -b "$BRANCH" "https://$PAT@${GIT_REPO#https://}" "$PROJECT_NAME"
    cd "$PROJECT_NAME"
fi

# --- Step 3: Verify Docker files ---
if [ -f "Dockerfile" ]; then
    log "Dockerfile found."
elif [ -f "docker-compose.yml" ]; then
    log "docker-compose.yml found."
else
    log "ERROR: No Dockerfile or docker-compose.yml found!"
    exit 1
fi
# --- Step 4: Build Docker image locally ---
log "Building Docker image..."
IMAGE_NAME="devops-stage1-app"
docker build -t $IMAGE_NAME .

# --- Step 5: Save and transfer Docker image to remote Azure VM ---
log "Saving Docker image to tar file..."
docker save -o ${IMAGE_NAME}.tar $IMAGE_NAME

log "Copying Docker image to remote Azure VM..."
scp -i "$SSH_KEY" ${IMAGE_NAME}.tar ${SSH_USER}@${SSH_IP}:/home/${SSH_USER}/

# --- Step 6: Deploy on Azure VM ---
log "Deploying container on Azure VM..."
ssh -i "$SSH_KEY" ${SSH_USER}@${SSH_IP} <<EOF
    echo "Loading Docker image..."
    docker load -i ${IMAGE_NAME}.tar

    echo "Stopping and removing any existing container..."
    docker stop ${IMAGE_NAME} || true
    docker rm ${IMAGE_NAME} || true

    echo "Starting new container..."
    docker run -d -p ${APP_PORT}:3000 --name ${IMAGE_NAME} ${IMAGE_NAME}

    echo "Deployment successful! Application is running on port ${APP_PORT}"
EOF

log "Deployment completed successfully!"
