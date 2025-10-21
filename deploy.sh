#!/bin/bash
# DevOps Stage 1 Deployment Script
# Author: Agbaje Isaac Adekunle
# Usage: chmod +x deploy.sh && ./deploy.sh

# ------------------ ERROR HANDLING ------------------
set -e
trap 'echo "❌ Error occurred at line $LINENO"; exit 1' ERR

# ------------------ LOGGING ------------------
LOG_FILE="deploy_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -i "$LOG_FILE") 2>&1
echo "🚀 Starting DevOps Stage 1 Deployment..."

# ------------------ FUNCTIONS ------------------
log() {
    echo "$(date +"%Y-%m-%d %H:%M:%S") - $1"
}

validate_input() {
    if [[ -z "$1" ]]; then
        echo "❌ $2 cannot be empty!"
        exit 1
    fi
}

# ------------------ USER INPUT ------------------
read -p "Enter Git repository URL: " GIT_REPO
validate_input "$GIT_REPO" "Git repository URL"

read -p "Enter Personal Access Token (PAT): " PAT
validate_input "$PAT" "Personal Access Token"

read -p "Enter branch name (default: main): " BRANCH
BRANCH=${BRANCH:-main}

read -p "Enter remote server SSH username: " SSH_USER
validate_input "$SSH_USER" "SSH Username"

read -p "Enter remote server IP address: " SSH_HOST
validate_input "$SSH_HOST" "SSH Host"

read -p "Enter SSH key path (full path to private key): " SSH_KEY
validate_input "$SSH_KEY" "SSH Key Path"

read -p "Enter internal container port: " APP_PORT
validate_input "$APP_PORT" "Application Port"

read -p "Do you want to cleanup old deployment? (yes/no): " CLEANUP

PROJECT_DIR="stage1-app"
IMAGE_NAME="stage1-app"

# ------------------ GIT OPERATIONS ------------------
if [ -d "$PROJECT_DIR" ]; then
    log "Repository exists. Pulling latest changes..."
    git -C "$PROJECT_DIR" fetch
    git -C "$PROJECT_DIR" checkout "$BRANCH"
    git -C "$PROJECT_DIR" pull origin "$BRANCH"
else
    log "Cloning repository $GIT_REPO..."
    git clone -b "$BRANCH" "https://$PAT@${GIT_REPO#https://}" "$PROJECT_DIR"
fi

# ------------------ SSH CONNECTIVITY CHECK ------------------
log "Checking SSH connectivity..."
ssh -i "$SSH_KEY" -o BatchMode=yes -o ConnectTimeout=5 "$SSH_USER@$SSH_HOST" "echo '✅ SSH connection successful'"

# ------------------ SERVER PREPARATION ------------------
log "Preparing remote server..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_HOST" << EOF
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose nginx
sudo usermod -aG docker $SSH_USER || true
sudo systemctl enable docker
sudo systemctl start docker
sudo systemctl enable nginx
sudo systemctl start nginx
EOF

# ------------------ FILE TRANSFER ------------------
log "Transferring project files..."
scp -i "$SSH_KEY" -r "$PROJECT_DIR" "$SSH_USER@$SSH_HOST:~/"

# ------------------ DOCKER DEPLOYMENT ------------------
log "Deploying Docker container..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_HOST" << EOF
cd ~/$PROJECT_DIR

# Cleanup old container if requested
if [[ "$CLEANUP" == "yes" ]]; then
    docker stop $IMAGE_NAME || true
    docker rm $IMAGE_NAME || true
    log "Old container removed."
fi

# Remove any existing container
docker stop $IMAGE_NAME || true
docker rm $IMAGE_NAME || true

# Build and run new container
docker build -t $IMAGE_NAME .
docker run -d --name $IMAGE_NAME -p $APP_PORT:$APP_PORT $IMAGE_NAME
EOF

# ------------------ NGINX CONFIGURATION ------------------
log "Configuring Nginx reverse proxy..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_HOST" << EOF
sudo tee /etc/nginx/sites-available/$IMAGE_NAME << 'NGINX_CONF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://localhost:$APP_PORT;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINX_CONF

sudo ln -sf /etc/nginx/sites-available/$IMAGE_NAME /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
EOF

# ------------------ VALIDATION ------------------
log "Validating deployment..."
ssh -i "$SSH_KEY" "$SSH_USER@$SSH_HOST" << EOF
echo "Checking Docker service..."
systemctl is-active docker

echo "Checking container..."
docker ps | grep $IMAGE_NAME

echo "Testing application endpoint..."
curl -I http://localhost
EOF

log "✅ Deployment completed successfully!"
log "Logs saved to $LOG_FILE"
