#!/bin/bash
# Failed SSH login report

THRESHOLD=3

echo "===== Failed SSH Login Report ====="
echo "Date:   $(date)"
echo "Server: $(hostname)"
echo "Alert if $THRESHOLD or more failed attempts"
echo "-----------------------------------"

RESULTS=$(sudo journalctl -u ssh --no-pager | grep "Failed password" | awk '{print $(NF-3)}' | sort | uniq -c | sort -rn)

if [ -z "$RESULTS" ]; then
    echo "No failed logins found."
    exit 0
fi

echo "$RESULTS" | while read COUNT IP; do
    if [ "$COUNT" -ge "$THRESHOLD" ]; then
        echo "[ALERT] $IP - $COUNT failed attempts"
    else
        echo "[INFO]  $IP - $COUNT failed attempts"
    fi
done
