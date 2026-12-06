#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

# Switch away from regional EC2 mirror if it returns 503 and use archive.ubuntu.com
sed -i 's|ap-southeast-1.ec2.archive.ubuntu.com|archive.ubuntu.com|g' /etc/apt/sources.list
apt-get -o Acquire::Retries=5 update -y
apt-get -o Acquire::Retries=5 install -y ca-certificates curl gnupg lsb-release unzip

# Install Docker Engine + Docker Compose v2 plugin
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get -o Acquire::Retries=5 update -y
apt-get -o Acquire::Retries=5 install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker
usermod -aG docker ubuntu

# Install AWS CLI v2 for ECR authentication via IAM instance role
if ! command -v aws >/dev/null 2>&1; then
  curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
  unzip -qo /tmp/awscliv2.zip -d /tmp
  /tmp/aws/install
  rm -rf /tmp/aws /tmp/awscliv2.zip
fi

# Prepare deployment directories matching Jenkinsfile REMOTE_DIR
mkdir -p /home/ubuntu/app/nginx /home/ubuntu/app/monitoring
chown -R ubuntu:ubuntu /home/ubuntu/app

echo "EC2 bootstrap completed at $(date -u)" > /home/ubuntu/app/.bootstrap-complete
