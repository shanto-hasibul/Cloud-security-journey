# Week 4: Networking 1 (21-27 Dec 2026)

## Topics
- OSI and TCP/IP models
- IP addressing and private IP ranges
- Subnetting
- DNS and DHCP

## Subnetting practice
Usable hosts = 2^(32 - prefix) - 2

| Prefix | Total addresses | Usable hosts |
|---|---|---|
| /24 | 256 | 254 |
| /26 | 64 | 62 |
| /27 | 32 | 30 |
| /28 | 16 | 14 |

Splitting 192.168.1.0/24 into four /26 subnets:

| Subnet | Network | First host | Last host | Broadcast |
|---|---|---|---|---|
| 1 | 192.168.1.0 | 192.168.1.1 | 192.168.1.62 | 192.168.1.63 |
| 2 | 192.168.1.64 | 192.168.1.65 | 192.168.1.126 | 192.168.1.127 |
| 3 | 192.168.1.128 | 192.168.1.129 | 192.168.1.190 | 192.168.1.191 |
| 4 | 192.168.1.192 | 192.168.1.193 | 192.168.1.254 | 192.168.1.255 |

## Lab: Wireshark packet capture
Environment: Kali Linux VM in VMware (NAT), capturing on eth0.

### DNS
```
nslookup google.com
```
- Display filter: `dns`
- The VM sends the query, and the DNS server sends the response from port 53.
- An A record returns an IPv4 address. An AAAA record returns an IPv6 address.
- TTL shows how long the answer can be cached.

### HTTP
```
curl http://example.com
```
- Display filter: `http`
- I saw the `GET` request and the `200 OK` response on port 80.
- The page content was readable in plain text.

### HTTPS
```
curl https://example.com
```
- Display filter: `tls`
- I saw the Client Hello and encrypted Application Data on port 443.
- The content was not readable, but the site name was visible in the SNI field.

## Problem I solved
- **Symptom:** `nslookup` timed out, `ping 8.8.8.8` got no reply, and Wireshark showed only ARP packets.
- **Cause:** the VMware NAT and DHCP services were stopped on the Windows host.
- **Fix:** I started both services, and the VM was back online.

## What I learned
- HTTP can be read by anyone on the network path, so passwords must only be sent over HTTPS.
- Wireshark is useful for both troubleshooting and security checks.
- Only capture traffic on networks I own or have permission to test.
