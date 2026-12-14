#!/bin/bash
# My first script: a short server summary

NAME="Santo"
echo "Hello, $NAME!"
echo "Today is: $(date)"
echo "Server name: $(hostname)"
echo "Logged in users: $(who | wc -l)"
echo "Disk usage: $(df -h / | tail -1 | awk '{print $5}')"
