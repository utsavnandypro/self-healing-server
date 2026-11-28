#!/bin/bash

LOGFILE="/home/xenon/self-healing-server/scripts/watchdog.log"

if systemctl is-active --quiet nginx; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Nginx is running." >> "$LOGFILE"
else
    sudo systemctl start nginx
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Nginx restarted." >> "$LOGFILE"
fi
