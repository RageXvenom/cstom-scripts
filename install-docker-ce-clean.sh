#!/bin/bash

set -e

echo "================================================="
echo "      _              _           _     _   _      "
echo "     / \   _ ____   _(_)_ __   __| |   | \ | |     "
echo "    / _ \ | '__\ \ / / | '_ \ / _\` |   |  \| |     "
echo "   / ___ \| |   \ V /| | | | | (_| |   | |\  |     "
echo "  /_/   \_\_|    \_/ |_|_| |_|\__,_|   |_| \_|     "
echo ""
echo "            Arvind Nag Server Tools"
echo "================================================="
echo ""

echo "Detecting OS..."

. /etc/os-release

if [[ "$ID" == "ubuntu" ]]; then
    REPO_OS="ubuntu"
elif [[ "$ID" == "debian" ]]; then
    REPO_OS="debian"
else
    echo "Unsupported OS: $ID"
    exit 1
fi

echo "Detected OS: $ID ($VERSION_CODENAME)"

echo ""
echo "Cleaning old Docker installations..."

systemctl stop docker 2>/dev/null || true

docker rm -f $(docker ps -aq) 2>/dev/null || true
docker rmi -f $(docker images -q) 2>/dev/null || true
docker volume rm $(docker volume ls -q) 2>/dev/null || true

apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

rm -f /etc/apt/sources.list.d/docker.list

echo ""
echo "Installing dependencies..."

apt-get update

apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

echo ""
echo "Adding Docker GPG key..."

install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/$REPO_OS/gpg \
 | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

chmod a+r /etc/apt/keyrings/docker.gpg

echo ""
echo "Setting up Docker repository..."

echo \
"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/$REPO_OS \
$(lsb_release -cs) stable" \
> /etc/apt/sources.list.d/docker.list

echo ""
echo "Installing Docker..."

apt-get update

apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo ""
echo "Starting Docker service..."

systemctl enable docker
systemctl start docker

echo ""
echo "========================================"
echo " Docker Installation Complete ✅"
echo "========================================"

docker --version

echo ""
echo "Docker Service Status:"
systemctl status docker --no-pager

echo ""
echo "Done 👍"
