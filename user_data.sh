#!/bin/bash
set -e

# --- Install dependencies ---
sudo apt-get update -y
sudo apt-get install -y git curl unzip ca-certificates apt-transport-https software-properties-common

# --- Install Docker ---
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo tee /etc/apt/keyrings/docker.asc > /dev/null
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${UBUNTU_CODENAME}") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update -y
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker ubuntu

# --- Remove Apache if present ---
sudo systemctl stop apache2 || true
sudo apt-get purge -y apache2* || true
sudo apt-get autoremove -y

# --- Install AWS CLI ---
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip awscliv2.zip
sudo ./aws/install
rm -rf awscliv2.zip aws/
aws --version

# --- Install k3s ---
curl -sfL https://get.k3s.io | sh -
sleep 30

# --- Setup kubeconfig for ubuntu user ---
mkdir -p /home/ubuntu/.kube
sudo cp /etc/rancher/k3s/k3s.yaml /home/ubuntu/.kube/config
sudo chown  ubuntu:ubuntu /home/ubuntu/.kube/config

# --- Install kubectl ---
curl -LO https://dl.k8s.io/release/`curl -LS https://dl.k8s.io/release/stable.txt`/bin/linux/amd64/kubectl
chmod +x ./kubectl
sudo mv ./kubectl /usr/local/bin/kubectl

sudo k3s kubectl version
sudo kubectl version --client
echo "---------------- Finish ----------------"
