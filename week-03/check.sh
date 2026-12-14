#!/bin/bash
# Security check: are my guards running?

for SERVICE in fail2ban ssh; do
    if systemctl is-active --quiet "$SERVICE"; then
        echo "[OK]    $SERVICE is running"
    else
        echo "[ALERT] $SERVICE is NOT running!"
    fi
done

if sudo ufw status | grep -q "Status: active"; then
    echo "[OK]    Firewall is active"
else
    echo "[ALERT] Firewall is OFF!"
fi
