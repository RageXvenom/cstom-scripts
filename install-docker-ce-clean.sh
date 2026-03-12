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

echo "Checking existing Docker installation..."

if command -v docker >/dev/null 2>&1; then
    echo "Docker detected. Removing existing installation..."

    systemctl stop docker 2>/dev/null || true

    docker rm -f $(docker ps -aq) 2>/dev/null || true
    docker rmi -f $(docker images -q) 2>/dev/null || true
    docker volume rm $(docker volume ls -q) 2>/dev/null || true

    apt-get remove -y docker docker-engine docker.io containerd runc || true
fi

echo ""
echo "Installing latest Docker CE..."

apt-get update

apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/debian/gpg \
 | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

chmod a+r /etc/apt/keyrings/docker.gpg

echo \
"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/debian \
$(lsb_release -cs) stable" \
> /etc/apt/sources.list.d/docker.list

apt-get update

apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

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
