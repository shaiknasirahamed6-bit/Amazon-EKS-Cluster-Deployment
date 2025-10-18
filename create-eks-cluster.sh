#!/bin/bash
set -e

# ------------------------------
# Step 1: Update and install prerequisites
# ------------------------------
sudo apt update -y
sudo apt upgrade -y
sudo apt install -y unzip curl

# ------------------------------
# Step 2: Install or update AWS CLI v2
# ------------------------------
if command -v aws &> /dev/null; then
    echo "AWS CLI already installed, updating..."
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip -o awscliv2.zip
    sudo ./aws/install --update
else
    echo "Installing AWS CLI..."
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    sudo ./aws/install
fi

aws --version

# ------------------------------
# Step 3: Install kubectl (EKS 1.34)
# ------------------------------
curl -LO "https://s3.us-west-2.amazonaws.com/amazon-eks/1.34.1/2025-09-19/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
kubectl version --client

# ------------------------------
# Step 4: Install eksctl
# ------------------------------
if ! command -v eksctl &> /dev/null; then
    curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz"
    tar -xzf eksctl_$(uname -s)_amd64.tar.gz
    sudo mv eksctl /usr/local/bin/
fi

eksctl version

# ------------------------------
# Step 5: Configure AWS CLI
# ------------------------------
echo "Configure AWS CLI (IAM user credentials)"
aws configure

# ------------------------------
# Step 6: Create EKS cluster
# ------------------------------
eksctl create cluster \
  --name my-eks-cluster \
  --region ap-south-1 \
  --nodegroup-name linux-nodes \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 3 \
  --managed

# ------------------------------
# Step 7: Verify cluster
# ------------------------------
eksctl get cluster --region ap-south-1
kubectl get nodes
