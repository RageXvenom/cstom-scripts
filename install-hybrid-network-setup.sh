#!/bin/bash

set -e

echo "================================================="
echo "     _               _           _   _            "
echo "    / \   _ ____   _(_)_ __   __| | | \ | | __ _   "
echo "   / _ \ | '__\ \ / / | '_ \ / _\` | |  \| |/ _\` | "
echo "  / ___ \| |   \ V /| | | | | (_| | | |\  | (_| |  "
echo " /_/   \_\_|    \_/ |_|_| |_|\__,_| |_| \_|\__,_| "
echo ""
echo "              Arvind Nag Server Tools"
echo "================================================="
echo ""

OUTPUT_FILE="/root/server-network-info.txt"

echo "Installing Hybrid IPv4 + IPv6 Setup..."
echo ""

# Disable UFW
if command -v ufw >/dev/null 2>&1; then
    echo "Disabling UFW firewall..."
    ufw disable || true
    systemctl disable ufw 2>/dev/null || true
fi

# Enable hybrid networking
echo "Configuring IPv4 + IPv6 hybrid networking..."

cat <<EOF > /etc/sysctl.d/99-hybrid-network.conf
net.ipv4.ip_forward=1
net.ipv6.conf.all.forwarding=1
net.ipv6.conf.all.disable_ipv6=0
net.ipv6.conf.default.disable_ipv6=0
EOF

sysctl --system >/dev/null

echo ""
echo "Collecting network information..."

PUBLIC_IPV4=$(curl -4 -s https://api.ipify.org || echo "Unavailable")
PUBLIC_IPV6=$(curl -6 -s https://api64.ipify.org || echo "Unavailable")

LOCAL_IPV4=$(hostname -I | awk '{print $1}')
LOCAL_IPV6=$(ip -6 addr show scope global | grep inet6 | awk '{print $2}' | head -n1)

cat <<EOF > "$OUTPUT_FILE"
========================================
SERVER NETWORK INFORMATION
========================================

Public IPv4:
$PUBLIC_IPV4

Public IPv6:
$PUBLIC_IPV6

Local IPv4:
$LOCAL_IPV4

Local IPv6:
$LOCAL_IPV6

Generated At:
$(date)

========================================
EOF

echo ""
echo "========================================"
echo " NETWORK SETUP COMPLETE ✅"
echo "========================================"
echo ""

echo "📄 Network information saved to:"
echo "$OUTPUT_FILE"
echo ""

echo "📋 File contents:"
echo "----------------------------------------"
cat "$OUTPUT_FILE"
echo "----------------------------------------"
