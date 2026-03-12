#!/bin/bash

set -e

echo "================================================="
echo "      ___               _           _   _         "
echo "     / _ \ _ __ __   __(_)_ __   __| | | \ | |    "
echo "    / /_)/ '__\ \ / / | '_ \ / _\` | |  \| |    "
echo "   / ___/| |   \ V /  | | | | (_| | | |\  |      "
echo "   \/    |_|    \_/   |_| |_|\__,_| |_| \_|      "
echo ""
echo "                 Arvind Nag"
echo "            Arvind Nag Server Tools"
echo "================================================="
echo ""

echo "========================================"
echo " Installing BALANCED Cache Cleaner"
echo "========================================"

# Main cleaner script
cat << 'EOF' > /usr/local/bin/balanced-cache-clear.sh
#!/bin/bash

LOG_FILE="/var/log/balanced-cache-clear.log"

echo "========== $(date) ==========" >> $LOG_FILE
echo "Memory Before:" >> $LOG_FILE
free -h >> $LOG_FILE

# Sync filesystem
sync

# Drop safe memory caches
echo 3 > /proc/sys/vm/drop_caches

# Reclaim slab memory softly
echo 2 > /proc/sys/vm/drop_caches

# Clean apt cache
apt-get clean >> $LOG_FILE 2>&1

# Vacuum journal but keep last 200MB
journalctl --vacuum-size=200M >> $LOG_FILE 2>&1

# Delete only temp files older than 1 day (safe)
find /tmp -type f -mtime +1 -delete 2>/dev/null
find /var/tmp -type f -mtime +1 -delete 2>/dev/null

# Clean user cache safely
for user in /home/*; do
    if [ -d "$user/.cache" ]; then
        find "$user/.cache" -type f -mtime +2 -delete 2>/dev/null
    fi
done

# Clean root cache safely
if [ -d /root/.cache ]; then
    find /root/.cache -type f -mtime +2 -delete 2>/dev/null
fi

echo "Memory After:" >> $LOG_FILE
free -h >> $LOG_FILE
echo "Balanced cache clean completed safely." >> $LOG_FILE
echo "" >> $LOG_FILE
EOF

chmod +x /usr/local/bin/balanced-cache-clear.sh

# Create systemd service
cat << 'EOF' > /etc/systemd/system/balanced-cache-clear.service
[Unit]
Description=Balanced Safe Cache Cleaner

[Service]
Type=oneshot
ExecStart=/usr/local/bin/balanced-cache-clear.sh
User=root
EOF

# Create timer (every 15 minutes)
cat << 'EOF' > /etc/systemd/system/balanced-cache-clear.timer
[Unit]
Description=Run Balanced Cache Cleaner Every 15 Minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=15min
Unit=balanced-cache-clear.service

[Install]
WantedBy=timers.target
EOF

# Reload and enable
systemctl daemon-reload
systemctl enable balanced-cache-clear.timer
systemctl restart balanced-cache-clear.timer

echo ""
echo "========================================"
echo " BALANCED INSTALL COMPLETE ✅"
echo "========================================"
echo ""

echo "Check timer:"
echo "systemctl list-timers | grep balanced"
echo ""

echo "Check logs:"
echo "cat /var/log/balanced-cache-clear.log"
