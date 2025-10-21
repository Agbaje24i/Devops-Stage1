DevOps Stage 1 Project – Automated Deployment

Author
Agbaje Isaac Adekunle 
GitHub: [https://github.com/Agbaje24i/Devops-Stage1](https://github.com/Agbaje24i/Devops-Stage1)  

Overview
This project demonstrates a fully automated deployment of a Dockerized application on a remote Ubuntu server using a Bash script (`deploy.sh`).  

The script handles:

- Git repository cloning and branch management  
- Docker image build, transfer, and container deployment  
- Installation of Docker, Docker Compose, and Nginx (if missing)  
- Nginx reverse proxy configuration for port 80 access  
- Logging, error handling, and idempotent deployment  

The application is accessible via the server’s public IP: [http://74.235.67.132](http://74.235.67.132)

Features
- Automated server setup (Docker, Docker Compose, Nginx)  
- Deployment of Dockerized application  
- Nginx reverse proxy setup for HTTP access  
- Idempotent deployment (safe to re-run multiple times)  
- Logging of deployment steps and errors  

Prerequisites
- Ubuntu 22.04 LTS server (Azure VM used in this project)  
- SSH access to the server  
- Git installed locally  
- Docker image (`devops-stage1-app.tar`)  

> Note: The script handles installation of Docker, Docker Compose, and Nginx if they are not already installed.

 Usage

1. Make the script executable:
bash
chmod +x deploy.sh
