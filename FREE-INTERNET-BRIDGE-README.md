# Free Internet Bridge Tool - Complete Guide

## Overview

The **Free Internet Bridge Tool** is an advanced VPS feature that bridges internet from your VPS to HTTP Custom users, allowing them to access whitelisted "free internet" hosts without using their mobile data quota.

### How It Works

```
┌─────────────────────────────────────────────────────────┐
│                    USER DEVICE                          │
│         (Android/iOS/Windows/Mac/Desktop)              │
└─────────────────────────────────────────────────────────┘
                          │
                    HTTP Custom Proxy
                   (IP:10809 or custom)
                          │
┌─────────────────────────────────────────────────────────┐
│                       VPS SERVER                        │
│  ┌────────────────────────────────────────────────────┐ │
│  │  Free Internet Bridge Manager                      │ │
│  │  ├─ Squid Proxy (Port 3128)                       │ │
│  │  ├─ Nginx Reverse Proxy (Port 8888)              │ │
│  │  ├─ XRAY Freedom Output (Port 10809)             │ │
│  │  ├─ DNS Forwarder (Port 53)                      │ │
│  │  └─ IPTables Traffic Routing                     │ │
│  └────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────┘
                          │
                    ┌─────┴─────┐
                    │           │
          ┌─────────▼──┐  ┌─────▼────────┐
          │  FREE HOSTS │  │ OTHER SITES  │
          │ No Data Used│  │  Uses Quota  │
          └────────────┘  └──────────────┘

          ✓ viton.com           • google.com
          ✓ betika.com          • facebook.com
          ✓ sportybet.com       • wikipedia.org
          ✓ 1xbet.com           • whatsapp.com
          ✓ telegram.org        • etc.
```

## Features

✅ **Zero-Cost Access** - Free hosts consume no user quota  
✅ **Automatic Routing** - Seamless switching between free/paid traffic  
✅ **Easy Configuration** - Simple web-based management  
✅ **Multi-Device Support** - Android, iOS, Windows, Mac, Desktop  
✅ **Real-Time Monitoring** - Track bandwidth and usage  
✅ **DNS Hijacking** - Transparent proxy for DNS queries  
✅ **Traffic Optimization** - Squid caching for faster speeds  
✅ **User Management** - Per-user configuration generation  

## Installation

### Method 1: Automatic Installation

```bash
wget https://your-repo/ins-free-internet-bridge.sh
chmod +x ins-free-internet-bridge.sh
sudo ./ins-free-internet-bridge.sh
```

### Method 2: Manual Installation

1. **Run installer:**
```bash
bash /path/to/ins-free-internet-bridge.sh
```

2. **Start the bridge:**
```bash
free-internet-bridge
# or short command
fib
```

## Configuration

### 1. Manage Free Internet Hosts

```bash
free-internet-bridge
```

Menu Options:
- **Add Host** - Add new free internet domain
- **List Hosts** - View all configured hosts
- **Delete Host** - Remove a host
- **Configure Squid** - Setup proxy caching
- **Setup Nginx** - Configure reverse proxy
- **Enable HTTP Custom** - Integrate with XRAY
- **Monitor Usage** - Real-time statistics

### 2. Default Free Hosts

```
viton.com           - Sports betting
betika.com          - Online betting
sportybet.com       - Sports betting platform
1xbet.com           - Betting platform
wikipedia.org       - Encyclopedia
google.com          - Search engine
facebook.com        - Social media
whatsapp.com        - Messaging app
telegram.org        - Messaging platform
cloudflare.com      - CDN/DNS services
github.com          - Code repository
```

### 3. Add Custom Host

```bash
# In Free Internet Bridge menu
Option: 1 (Add Free Internet Host)
Enter: sportybet.com
Description: Sports Betting Platform
Priority: 10
```

## User Configuration

### Generate Configuration for User

```bash
gen-free-internet-config
```

Provide:
- Username
- VPS IP Address
- HTTP Custom Port (default: 10809)

Output: Configuration files + setup guide

### Configuration Files Generated

1. **XRAY Config** - `free-internet-username.json`
2. **PAC File** - `free-internet-username.pac` (auto-proxy)
3. **Setup Guide** - `free-internet-username-guide.txt`
4. **QR Code** - `free-internet-username-qr.png`

## Client Setup Instructions

### Android Setup

```
1. Open VPN/Proxy App
2. Create new HTTP Custom profile
3. Enter:
   - Host/IP: [VPS_IP]
   - Port: 10809
   - Type: HTTP
4. Save and activate
5. Visit free sites (no quota used)
```

### iOS Setup

```
1. Go to Settings > WiFi
2. Select Network > HTTP Proxy
3. Manual configuration
4. Server: [VPS_IP]
   Port: 10809
5. Save
```

### Windows Setup

```
1. Control Panel > Internet Options
2. Connections > LAN Settings
3. ✓ Use proxy server for your LAN
4. Address: [VPS_IP]
   Port: 10809
```

### Desktop/Mac Setup

```
1. System Settings > Network
2. WiFi > Advanced > Proxies
3. HTTP Proxy:
   - Server: [VPS_IP]
   - Port: 10809
```

## Management Commands

### View Logs
```bash
tail -f /var/log/free-internet-bridge.log
```

### Monitor Bandwidth
```bash
vnstat -i eth0
# or
squidclient -h localhost -p 3128 cache_object://localhost/info
```

### Restart Services
```bash
systemctl restart squid
systemctl restart nginx
systemctl restart dnsmasq
systemctl restart xray
```

### Check Active Connections
```bash
netstat -an | grep ESTABLISHED | wc -l
```

### View Squid Cache
```bash
du -sh /var/spool/squid3/
```

## Architecture

### Components

| Component | Port | Purpose |
|-----------|------|---------|
| Squid Proxy | 3128 | HTTP caching & filtering |
| Nginx Bridge | 8888 | Reverse proxy & redirection |
| XRAY | 10809 | HTTP Custom output |
| DNS | 53 | Domain resolution |
| IPTables | - | Traffic routing rules |

### Traffic Flow

```
User Request
    ↓
HTTP Custom Proxy (10809)
    ↓
┌─ Free Host? ──→ DIRECT (no quota)
│
└─ Paid Host? ──→ XRAY Freedom Output
                    ↓
                IPTables Routing
                    ↓
                Internet
```

## Optimization

### Squid Caching Settings

```bash
# Configured in /etc/squid/squid.conf
cache_mem 256 MB
maximum_object_size 512 MB
cache_replacement_policy lru
```

### DNS Optimization

```bash
# Configured in /etc/dnsmasq.conf
cache-size=1000
log-queries
```

### XRAY Performance

```bash
# Workers: 4 (in config)
# Max connections: 65536
# Incoming bandwidth: Unlimited
```

## Troubleshooting

### Problem: Can't access free sites

**Solution:**
```bash
# 1. Check service status
systemctl status squid
systemctl status nginx
systemctl status xray

# 2. Test connectivity
curl -x http://localhost:3128 http://viton.com

# 3. Check ACL file
cat /etc/squid/acl/free-internet-hosts.acl
```

### Problem: Slow connection

**Solution:**
```bash
# Clear Squid cache
squid -k purge

# Restart services
systemctl restart squid nginx xray

# Check bandwidth
vnstat -i eth0
```

### Problem: Sites not loading

**Solution:**
```bash
# 1. Check DNS resolution
nslookup viton.com localhost

# 2. Test direct connection
ping -c 3 viton.com

# 3. Check firewall rules
sudo iptables -L -n
```

### Problem: Users can't connect

**Solution:**
```bash
# 1. Verify VPS IP
curl ifconfig.me

# 2. Check port accessibility
netstat -tuln | grep 10809

# 3. Test from client
telnet [VPS_IP] 10809
```

## Security Considerations

⚠️ **Security Points:**

1. **ACL Restrictions** - Only whitelisted hosts are free
2. **User Limits** - Per-user bandwidth limits possible
3. **Logging** - All access logged for audit
4. **Rate Limiting** - Prevent abuse with bandwidth caps
5. **IP Restrictions** - Limit access by IP range

### Enable Rate Limiting

```bash
# Edit /etc/squid/squid.conf
delay_pools 2

# Pool 1: Per-IP limit
delay_class 1 2
delay_access 1 allow all

# Pool 2: Aggregate limit
delay_class 2 1
delay_access 2 deny all
```

## Advanced Configuration

### Custom Host Rules

```bash
# Edit /etc/free-internet-hosts.conf format:
domain.com|description|priority

# Example:
example.com|My Custom Host|10
test.org|Test Service|5
```

### Per-User Limits

```bash
# Create /etc/free-internet/user-limits.conf
username:max_bandwidth:daily_quota
john:1000k:5GB
jane:2000k:10GB
```

## Maintenance

### Weekly Tasks

```bash
# Check log sizes
du -sh /var/log/free-internet-bridge.log

# Rotate logs
logrotate /etc/logrotate.d/free-internet-bridge

# Clear old cache
find /var/spool/squid3 -mtime +30 -delete
```

### Monthly Tasks

```bash
# Update host list
wget -O /etc/free-internet-hosts.conf \
  https://your-repo/hosts-list.conf

# Security update
apt update && apt upgrade -y

# Verify configurations
squid -k check
```

## Support & Documentation

**Documentation:** `/usr/share/doc/free-internet-bridge/`  
**Configuration:** `/etc/free-internet-hosts.conf`  
**Logs:** `/var/log/free-internet-bridge.log`  
**Script:** `/usr/local/bin/free-internet-bridge`  

## Version History

- **v1.0** (2025-12) - Initial release
- Squid proxy integration
- XRAY HTTP Custom support
- Multi-platform client setup
- Real-time monitoring

## License & Credits

Created by: **NETWORK TWEAKER**  
Based on: AUTO-SCRIPT Framework  
License: Free to use and modify  

---

**Made with ❤️ for FREE INTERNET ACCESS**
