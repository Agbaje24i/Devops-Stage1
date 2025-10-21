DevOps Stage 1 Project – Automated Deployment

Author
Agbaje Isaac Adekunle 
GitHub: [https://github.com/agbaje24i/devops-stage1](https://github.com/agbaje24i/devops-stage1)

Overview
This project demonstrates a fully automated deployment of a Dockerized application on a remote Ubuntu server using a Bash script. It covers the installation of Docker, Docker Compose, and Nginx, as well as reverse proxy configuration and container deployment. The application is accessible via the server's public IP is http://74.235.67.132


Features
- Automated server setup (Docker, Docker Compose, Nginx)
- Deployment of Dockerized application
- Nginx reverse proxy setup for port 80 access
- Idempotent deployment (safe to re-run)
- Logs deployment steps and errors

Prerequisites
- Ubuntu 22.04 LTS server (Azure VM used in this project)
- SSH access to the server
- Docker and Docker Compose installed (script handles installation if missing)
- Nginx installed (script handles installation if missing)
- Application Docker image (`devops-stage1-app.tar`)

 Usage
1. Transfer the Docker image to the server:
   scp -i <ssh-key> devops-stage1-app.tar azureuser@<http://74.235.67.132/:/home/azureuser/
