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
PROJECT_NAME=$(basename "$GIT_REPO" .git)   # Extract repo name
if [ -d "$PROJECT_NAME" ]; then
    log "Project directory $PROJECT_NAME exists. Pulling latest changes..."
    cd "$PROJECT_NAME"
    git fetch --all
    git checkout "$BRANCH"
    git pull origin "$BRANCH"
else
    log "Cloning repository $GIT_REPO..."
    git clone -b "$BRANCH" "https://$PAT@${GIT_REPO#https://}" "$PROJECT_NAME"
    cd "$PROJECT_NAME"
fi

log "Repository ready on branch $BRANCH."

# --- Step 3: Verify Docker files ---
if [ -f "Dockerfile" ]; then
    log "Dockerfile found."
elif [ -f "docker-compose.yml" ]; then
    log "docker-compose.yml found."
else
    log "ERROR: No Dockerfile or docker-compose.yml found!"
    exit 1
fi
