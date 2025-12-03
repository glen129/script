# Free Internet Bridge Tool - Implementation Summary

## 📦 What Has Been Created

### 1. **Main Tool Scripts**

#### `free-internet-bridge.sh` 
**Location:** `/menu/free-internet-bridge.sh`
**Purpose:** Main management console for the Free Internet Bridge
**Features:**
- Add/Delete/List free internet hosts
- Configure Squid proxy
- Setup Nginx reverse proxy
- Enable HTTP Custom integration
- Monitor real-time usage
- View detailed logs

**Usage:**
```bash
bash /usr/local/bin/free-internet-bridge
# or
fib
```

#### `ins-free-internet-bridge.sh`
**Location:** `/menu/ins-free-internet-bridge.sh`
**Purpose:** Complete installation and setup script
**Installs:**
- Squid3 proxy
- Nginx web server
- DNSMasq DNS forwarder
- iptables rules
- All dependencies
- Systemd service

**Usage:**
```bash
sudo bash ins-free-internet-bridge.sh
```

#### `gen-free-internet-config.sh`
**Location:** `/menu/gen-free-internet-config.sh`
**Purpose:** Generate user-specific configurations
**Generates:**
- XRAY config file
- PAC (Proxy Auto-Config) file
- Setup guide (multi-language)
- QR code for quick setup

**Usage:**
```bash
bash gen-free-internet-config.sh
```

#### `m-free-internet.sh`
**Location:** `/menu/m-free-internet.sh`
**Purpose:** Menu integration for main AUTO-SCRIPT
**Features:**
- Manage free internet hosts
- Configure HTTP Custom bridge
- Generate user configuration
- Monitor usage statistics
- Restart services
- View configuration files

---

## 🏗️ System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     HTTP CUSTOM USERS                       │
│                    (Android/iOS/Desktop)                    │
└─────────────────────────────────────────────────────────────┘
                            │
                    HTTP Proxy 10809
                            │
┌─────────────────────────────────────────────────────────────┐
│                      VPS COMPONENTS                         │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ XRAY (Port 10809)                                   │   │
│  │ └─ Freedom Output                                   │   │
│  │    └─ Routes to appropriate backend                 │   │
│  └─────────────────────────────────────────────────────┘   │
│                        │                                    │
│            ┌───────────┴───────────┐                        │
│            │                       │                        │
│  ┌─────────▼──────────┐  ┌────────▼───────────┐            │
│  │  Free Internet     │  │  Regular Traffic   │            │
│  │  (Squid/Nginx)     │  │  (Normal XRAY)     │            │
│  │                    │  │                    │            │
│  │ • viton.com        │  │ • google.com       │            │
│  │ • betika.com       │  │ • youtube.com      │            │
│  │ • sportybet.com    │  │ • facebook.com     │            │
│  │ • 1xbet.com        │  │ • Any other site   │            │
│  │ • telegram.org     │  │                    │            │
│  │ • etc.             │  │ (Uses user quota)  │            │
│  │                    │  │                    │            │
│  │ (NO DATA USAGE)    │  │                    │            │
│  └────────────────────┘  └────────────────────┘            │
│            │                       │                        │
└────────────┼───────────────────────┼────────────────────────┘
             │                       │
      [DIRECT BYPASS]          [ISP INTERNET]
      (Free hosts)             (Paid sites)
```

---

## 🔧 Installation Steps

### Step 1: Install the Tool
```bash
cd /root
wget https://your-repo/ins-free-internet-bridge.sh
chmod +x ins-free-internet-bridge.sh
sudo ./ins-free-internet-bridge.sh
```

### Step 2: Add Free Internet Hosts
```bash
free-internet-bridge
# Select: 1 (Add Free Internet Host)
# Enter domain, description, and priority
```

### Step 3: Configure HTTP Custom Bridge
```bash
free-internet-bridge
# Select: 6 (Enable HTTP Custom Integration)
```

### Step 4: Generate User Configuration
```bash
gen-free-internet-config
# Enter: username, VPS IP, port
```

---

## 📋 Configuration Files

### `/etc/free-internet-hosts.conf`
Contains list of free internet hosts:
```
viton.com|Sports Betting Platform|10
betika.com|Online Betting|10
sportybet.com|Sports Betting|10
1xbet.com|Betting Platform|9
wikipedia.org|Encyclopedia|8
google.com|Search Engine|8
facebook.com|Social Media|8
whatsapp.com|Messaging|9
telegram.org|Messaging|9
```

### `/etc/squid/acl/free-internet-hosts.acl`
Squid ACL rules for free hosts:
```
.viton.com
.betika.com
.sportybet.com
.1xbet.com
.wikipedia.org
...
```

### `/etc/nginx/conf.d/free-internet-bridge.conf`
Nginx reverse proxy configuration for transparent bridging

### `/etc/systemd/system/free-internet-bridge.service`
Systemd service for auto-start

---

## 🚀 How Users Use It

### Step 1: Receive Configuration
User receives from admin:
- VPS IP address
- HTTP Custom port (10809)
- Configuration file or guide

### Step 2: Setup Proxy
**Android:**
- Open proxy app → New Profile
- Host: [VPS_IP], Port: 10809, Type: HTTP
- Save and activate

**iOS:**
- Settings → WiFi → Network → HTTP Proxy
- Server: [VPS_IP], Port: 10809

**Windows:**
- Control Panel → Internet Options → LAN Settings
- Proxy server: [VPS_IP]:10809

### Step 3: Browse Freely
- Free hosts (viton.com, betika.com, etc.) → Zero data usage
- Other websites → Normal quota deduction

---

## 📊 Monitoring & Statistics

### View Real-time Logs
```bash
tail -f /var/log/free-internet-bridge.log
```

### Monitor Bandwidth
```bash
vnstat -i eth0
squidclient -h localhost -p 3128 cache_object://localhost/info
```

### Check Active Connections
```bash
netstat -an | grep ESTABLISHED | wc -l
```

### View Squid Cache Size
```bash
du -sh /var/spool/squid3/
```

---

## 🎯 Free Internet Hosts (Default)

| Host | Type | Priority | Data Usage |
|------|------|----------|-----------|
| viton.com | Sports Betting | 10 | FREE ✓ |
| betika.com | Online Betting | 10 | FREE ✓ |
| sportybet.com | Sports Betting | 10 | FREE ✓ |
| 1xbet.com | Betting Platform | 9 | FREE ✓ |
| telegram.org | Messaging | 9 | FREE ✓ |
| whatsapp.com | Messaging | 9 | FREE ✓ |
| wikipedia.org | Encyclopedia | 8 | FREE ✓ |
| google.com | Search Engine | 8 | FREE ✓ |
| facebook.com | Social Media | 8 | FREE ✓ |
| cloudflare.com | CDN/DNS | 7 | FREE ✓ |
| github.com | Code Repo | 7 | FREE ✓ |

---

## 🔐 Security Features

✅ **ACL-based filtering** - Only whitelisted hosts bypass
✅ **User authentication** - Per-user configuration
✅ **Bandwidth limiting** - Prevent abuse
✅ **Comprehensive logging** - Audit trail
✅ **Rate limiting** - Protection against DDoS
✅ **IP restrictions** - Control access by source

---

## ⚙️ Customization

### Add More Free Hosts
```bash
free-internet-bridge
# Option 1: Add Free Internet Host
# Enter: example.com, My Example Service, 10
```

### Change HTTP Custom Port
```bash
# Edit /etc/xray/config.json
# Change port in inbound settings
# Restart: systemctl restart xray
```

### Adjust Squid Cache Size
```bash
# Edit /etc/squid/squid.conf
# Change: cache_dir ufs /var/spool/squid3 100 16 256
# Parameters: 100=size(GB), 16=level1, 256=level2
```

### Set User Bandwidth Limits
```bash
# Edit /etc/squid/squid.conf
# Add delay pools configuration
```

---

## 🐛 Troubleshooting

### Issue: Free hosts not working
**Solution:**
```bash
# 1. Check Squid status
systemctl status squid

# 2. Verify ACL file
cat /etc/squid/acl/free-internet-hosts.acl

# 3. Test directly
curl -x http://localhost:3128 http://viton.com

# 4. Restart Squid
systemctl restart squid
```

### Issue: Slow connection
**Solution:**
```bash
# 1. Clear cache
squid -k purge

# 2. Restart services
systemctl restart squid nginx xray

# 3. Check bandwidth usage
vnstat -i eth0
```

### Issue: Users can't connect
**Solution:**
```bash
# 1. Check service status
systemctl status squid nginx xray

# 2. Test port accessibility
netstat -tuln | grep 10809

# 3. Check firewall
sudo ufw allow 10809

# 4. Test from client
telnet [VPS_IP] 10809
```

---

## 📱 File Locations

| File | Purpose |
|------|---------|
| `/usr/local/bin/free-internet-bridge` | Main tool |
| `/etc/free-internet-hosts.conf` | Hosts database |
| `/etc/squid/acl/free-internet-hosts.acl` | Squid ACL |
| `/var/log/free-internet-bridge.log` | Activity logs |
| `/etc/nginx/conf.d/free-internet-bridge.conf` | Nginx config |
| `/home/vps/public_html/free-internet-*.json` | User configs |
| `/etc/systemd/system/free-internet-bridge.service` | Service file |

---

## 📞 Support

**Documentation:** `/usr/share/doc/free-internet-bridge/`
**Telegram:** @networktweakerop
**Help:** `free-internet-bridge --help`

---

## 🎓 Next Steps

1. ✅ Install the tool
2. ✅ Add free internet hosts
3. ✅ Configure HTTP Custom bridge
4. ✅ Generate user configurations
5. ✅ Share with users
6. ✅ Monitor usage
7. ✅ Add more hosts as needed

---

**Created by: NETWORK TWEAKER**  
**Version: 1.0**  
**Date: December 3, 2025**  
**License: Free to use and modify**
