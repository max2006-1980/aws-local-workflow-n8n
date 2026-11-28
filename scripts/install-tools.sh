
#!/bin/bash
set -eu

echo "=== Installing system dependencies ==="

sudo apt-get update -y
sudo apt-get install -y unzip jq curl ca-certificates docker.io

sudo systemctl enable --now docker
sudo usermod -aG docker ubuntu

# Terraform 1.10.4
echo "=== Installing Terraform ==="

cd /tmp

curl -fsSLo terraform.zip \
  https://releases.hashicorp.com/terraform/1.10.4/terraform_1.10.4_linux_amd64.zip

unzip -o terraform.zip
sudo install -m 0755 terraform /usr/local/bin/terraform

rm -f terraform.zip terraform

# kubectl v1.33.3
echo "=== Installing kubectl ==="

KUBECTL_VERSION="v1.33.3"

curl -fsSLo kubectl \
  "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"

sudo install -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl

# Helm v3.17.3
echo "=== Installing Helm ==="

curl -fsSLo helm.tar.gz \
  https://get.helm.sh/helm-v3.17.3-linux-amd64.tar.gz

tar -xzf helm.tar.gz
sudo install -m 0755 linux-amd64/helm /usr/local/bin/helm

rm -rf helm.tar.gz linux-amd64

# Verify installations
echo "=== Installed versions ==="

docker --version
terraform version
kubectl version --client
helm version

echo "=== Installation completed successfully ==="
