# Week 02: Linux Intermediate and Server Hardening

**Goal:** Understand how a Linux server runs (processes, services, packages, logs, scheduled jobs), then harden a fresh Ubuntu server the way a cloud security engineer secures a new EC2 instance.

**Environment:** Ubuntu Server 26.04 LTS in a VMware VM (private lab network), managed over SSH from Windows PowerShell.

## Commands I learned

| Command | What it does | When I use it |
| --- | --- | --- |
| `ps aux \| grep sshd` | Lists running processes and filters them | Spot unknown or suspicious processes |
| `sudo ss -tlnp` | Shows listening ports and which process owns them | Check which doors are open on a server |
| `systemctl status ssh` | Shows a service's state | Check if a service runs and why |
| `systemctl cat ssh` | Shows a service's unit file | See what a service really executes |
| `systemctl list-unit-files --state=enabled` | Lists services that start at boot | Find unwanted or malicious persistence |
| `sudo apt update && sudo apt upgrade -y` | Fetches and installs updates | First task on every new server |
| `sudo journalctl -u ssh --since "15 minutes ago" --no-pager` | Reads one service's logs for a time window | Investigate logins and errors |
| `grep -i "failed"` | Keeps only matching lines, ignoring case | Pull failed logins out of large logs |
| `awk '{print $(NF-3)}' \| sort \| uniq -c \| sort -rn` | Extracts a field and counts each value | Count failed logins per IP |
| `crontab -l` / `crontab -e` | Lists or edits a user's scheduled jobs | Automate tasks; hunt hidden attacker jobs |
| `ssh-keygen -t ed25519` | Creates an SSH key pair | Replace passwords with keys |
| `sudo sshd -t` / `sudo sshd -T` | Tests SSH config / shows the settings in effect | Validate before restarting SSH |
| `sudo ufw status verbose` | Shows firewall rules and defaults | Confirm what traffic is allowed |
| `sudo fail2ban-client status sshd` | Shows failed attempts and banned IPs | Confirm automatic blocking works |

## Key concepts

- **Process:** a running program with its own PID. `sshd` splits each login into a root `[priv]` process and a user process (privilege separation).
- **Service and systemd:** systemd (PID 1) starts and supervises services. Ubuntu uses socket activation for SSH: systemd listens on port 22 and starts `sshd` only when someone connects.
- **start vs enable:** `start` runs a service now; `enable` runs it at every boot.
- **Logs:** every login attempt is recorded with user, source IP, time and method (`Accepted password`, `Accepted publickey`, `Failed password`). Server logs use UTC.
- **cron:** runs jobs on a schedule (`minute hour day month weekday`). Attackers abuse cron and `@reboot` for persistence.

## Lab: hardening a fresh Ubuntu server

1. **Update:** installed all pending security updates with apt.
2. **SSH keys:** generated an ed25519 key pair on Windows (protected by a passphrase) and added the public key to `~/.ssh/authorized_keys` on the server (folder 700, file 600).
3. **Disable password and root login:** created `/etc/ssh/sshd_config.d/01-hardening.conf`. Files in that folder are read in name order and the first value wins, so `01-` overrides the installer's `50-cloud-init.conf`.

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
MaxAuthTries 3
```

4. **Validate before restart:** `sudo sshd -t` (no output means valid), then `sudo sshd -T` to confirm the active values, then `sudo systemctl restart ssh`, with a second session kept open as a fallback.
5. **Firewall (ufw):** default deny incoming, allow outgoing, and SSH only from the lab subnet. The SSH rule was added before enabling the firewall to avoid a lockout.

```
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.207.0/24 to any port 22 proto tcp
sudo ufw enable
```

6. **fail2ban:** installed it and created `/etc/fail2ban/jail.local`: three failures within 10 minutes means a 10-minute ban through ufw.

```
[DEFAULT]
bantime  = 10m
findtime = 10m
maxretry = 3
banaction = ufw

[sshd]
enabled = true
backend = systemd
```

## Verification

| Test | Expected | Result |
| --- | --- | --- |
| Login with my key | Asks for key passphrase, then logs in | Pass, log shows `Accepted publickey` |
| Force password login | `Permission denied (publickey)` | Pass, no password prompt |
| Login as root | `Permission denied (publickey)` | Pass |
| Firewall status | Only 22/tcp from the lab subnet | Pass |
| Three failed logins from Windows | IP banned, then unbanned after 10 minutes | Pass: 3 `Found`, `Ban` 1 second later, `Unban` exactly 10 minutes later |

## Mistakes and how I fixed them

- **Pasted two commands at once:** `fail2ban-client` ran before the restarted service had created its socket and failed. Fix: run one command at a time and wait a few seconds after a restart.
- **Ran a test in the wrong window:** my attack test ran from inside the server, so the source was the server itself and fail2ban ignores its own addresses (`ignoreself`). Fix: always read the prompt (`PS C:\...` is Windows, `user@host` is the server).
- **Banned myself:** the ban also cut my open SSH session. Fix: waited out the 10-minute ban; the VMware console (like the EC2 Serial Console in AWS) is the fallback door.
- **grep matched itself:** `ps aux | grep ssh` showed the grep process. Fix: ignore that line or use `pgrep`.

## Key takeaways

1. Updates first: most breaches use known, unpatched flaws.
2. Keys beat passwords: with password login off, brute force has nothing to guess.
3. Defense in depth: firewall, key-only SSH, no root login and fail2ban each stop attacks the others miss.
4. Prove it with logs: every change was confirmed in the logs, not assumed.
5. Always keep a way back in before changing access controls.

## Next week

Bash scripting: variables, loops, conditionals, grep, awk and sed. Lab: a script that scans logs for failed SSH logins.
