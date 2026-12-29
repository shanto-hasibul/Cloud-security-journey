# Week 5: Networking 2 (28 Dec 2026 - 3 Jan 2027)

## Topics
- **HTTP and HTTPS:** requests and responses, GET and POST, status codes (200, 404, 500)
- **TLS:** encryption, certificates, integrity, and the handshake
- **Ports:** 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS
- **Firewalls:** inbound and outbound traffic, default deny
- **NAT:** many private IP addresses sharing one public IP address
- **VPN:** encrypted tunnels, Client VPN and Site-to-Site VPN

## Lab: Tighten a Linux firewall with ufw
Environment: two VMs on the same VMware NAT network.

| Machine | Role | IP address |
|---|---|---|
| Ubuntu Server | Target | 192.168.207.130 |
| Kali Linux | Scanner | 192.168.207.128 |

### 1. Check the current rules
```
sudo ufw status verbose
```
The firewall was active with default deny incoming. SSH was open to the whole subnet (192.168.207.0/24), and logging was off.

### 2. Allow SSH only from Kali
```
sudo ufw allow from 192.168.207.128 to any port 22 proto tcp
sudo ufw status numbered
sudo ufw delete 1
```
I added the new rule before deleting the old one, so SSH access was never fully closed. Rule numbers change after each delete, so I checked the list again.

### 3. Turn on logging
```
sudo ufw logging on
```

### 4. Scan the server from Kali
```
nmap 192.168.207.130
```
Result: the only open port was 22/tcp (SSH).

### 5. Read the firewall log
```
sudo tail -n 20 /var/log/ufw.log
```
The log showed the blocked scan attempts. One example:

| Field | Value | Meaning |
|---|---|---|
| SRC | 192.168.207.128 | Kali sent the packet |
| DPT | 111 | The port it tried to reach |

## What I learned from the lab
- Least privilege: open only the ports that are needed, and only to the machines that need them.
- A scan shows what an attacker can see, so it is a good way to test firewall rules.
- Logs show who tried to connect and which port they tried.
- AWS Security Groups use the same idea: allow rules based on port, protocol, and source.
- Only scan machines I own or have permission to test.

## AWS Academy Cloud Foundations, Module 4: AWS Cloud Security
- **Shared Responsibility Model:** AWS secures the cloud itself (data centers, hardware, network). The customer secures what they put in it (data, access, configuration).
- **IAM:** users, groups, roles, and policies control who can do what in an AWS account.
- **Securing a new account:** protect the root user with MFA, avoid using it for daily work, and give each person only the access they need.
- **Protecting data:** encrypt data at rest and in transit, and keep S3 buckets private unless public access is needed.
- **Security services:** AWS Organizations, AWS KMS, Amazon Cognito, and AWS Shield.
- **Compliance:** AWS provides reports and tools that help customers meet security standards.
