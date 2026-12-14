# Week 03: Bash Scripting for Security Automation

**Goal:** Turn the manual commands from Weeks 1 and 2 into scripts that check server security and report failed SSH logins automatically.

**Environment:** the hardened Ubuntu Server 26.04 LTS VM from Week 2, managed over SSH (key login) from Windows PowerShell.

## Scripts in this folder

| Script | What it does | Concepts |
| --- | --- | --- |
| `hello.sh` | Prints a greeting, date, server name, logged-in sessions and disk usage | shebang, variables, `$( )` command substitution |
| `check.sh` | Checks that fail2ban, SSH and the ufw firewall are running; prints OK or ALERT | `for` loop, `if`/`else`, `systemctl is-active`, `grep -q` |
| `failed_logins.sh` | Counts failed SSH logins per IP from the journal and flags IPs at or above a threshold | pipelines, `awk`, `sort`, `uniq -c`, `while read`, `-z`, `-ge`, `exit` |

## Commands and concepts I learned

| Item | Meaning |
| --- | --- |
| `#!/bin/bash` | Shebang: run this file with Bash |
| `NAME="Santo"` / `$NAME` | Store a value / read it back (no spaces around `=`) |
| `$(command)` | Insert a command's output into text |
| `chmod +x file.sh` then `./file.sh` | Make a script executable and run it |
| `if [ ... ]; then ... else ... fi` | Make a decision; spaces inside `[ ]` are required |
| `for X in a b; do ... done` | Repeat work for each item |
| `while read COUNT IP; do ... done` | Process input line by line, split into variables |
| `awk '{print $2}'`, `$NF`, `$(NF-3)` | Pick a field by position, the last field, or count from the end |
| `awk -F: '{print $1}' /etc/passwd` | Use a different separator (colon) |
| `sed -i 's/old/new/' file` / `sed -i '26d' file` | Replace text / delete line 26 without an editor |
| `bash -n script.sh` | Check a script's syntax without running it |
| `who \| wc -l` | Count logged-in sessions (tty = console, pts = SSH) |

## Lab results

1. `check.sh` printed three `[OK]` lines. After `sudo systemctl stop fail2ban` it printed `[ALERT] fail2ban is NOT running!`; after starting fail2ban again all three were OK. Testing that an alert really fires is as important as seeing OK.
2. `failed_logins.sh` reported `[ALERT] 192.168.207.1 - 3 failed attempts` (my own Week 2 test). With `THRESHOLD=5` the same IP showed as `[INFO]`.
3. Automation: root's crontab runs the report every hour and appends it to `report.log`. Root is used because the script calls `sudo` and cron cannot type a password.

```
0 * * * * /home/santo/scripts/failed_logins.sh >> /home/santo/scripts/report.log 2>&1
```

## Choosing an alert threshold

- Measure the normal level (baseline) first, then set the threshold clearly above it.
- Humans retry a few times; bots retry hundreds of times, often within minutes.
- Internet-facing servers need higher thresholds than internal ones, or alerts become noise (alert fatigue).
- Use levels (INFO, WARNING, ALERT) and adjust them over time.

## Mistakes and how I fixed them

- **Pasted two commands at once:** the second command waited without running. Fix: run one command at a time.
- **`crontab -e` closed with "No modification made":** the line was not saved in nano. Fix: added the job with one command, `(sudo crontab -l 2>/dev/null; echo "...") | sudo crontab -`, then checked it with `sudo crontab -l`.
- **`line 26: 0: command not found`:** the cron line had been pasted into the script by mistake. Fix: found it with `tail -3`, removed it with `sed -i '26d'`, checked with `bash -n`.
- **Typo in the sudo password:** shown as `Authentication failed` and recorded in the logs, a reminder that sudo failures are security events too.

## Key takeaways

1. Scripts never forget a step; humans do.
2. Variables make scripts easy to change (one threshold, one place).
3. Always test the failure path, not only the success path.
4. Read error messages: they point to the exact line.
5. cron plus a script equals monitoring that runs while I sleep.

## Next week

Networking 1: OSI and TCP/IP, IP addressing, subnetting, DNS and DHCP. Lab: Wireshark captures of DNS and HTTP.
