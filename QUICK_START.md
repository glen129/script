# 🚀 ZILLA SYSTEM - QUICK START GUIDE

## 1️⃣ CLONE THE REPOSITORY

```bash
cd /root
git clone https://github.com/glen129/script.git zilla-system
cd zilla-system
```

---

## 2️⃣ INSTALL & SETUP

### Option A: Quick Install (Automated)
```bash
bash zilla-setup.sh
```

### Option B: Manual Setup
```bash
# Create directories
mkdir -p /root/zilla
mkdir -p /root/free-internet-payloads
mkdir -p /var/log/zilla

# Copy files
cp zilla/*.sh /root/zilla/
chmod +x /root/zilla/*.sh

# Create symlinks
ln -sf /root/zilla/free-internet-bridge.sh /usr/local/bin/zilla-bridge
ln -sf /root/zilla/ssh-bridge-payload.sh /usr/local/bin/zilla-payload
cp menu/menu.sh /usr/local/bin/menu
chmod +x /usr/local/bin/menu /usr/local/bin/zilla-*
```

---

## 3️⃣ MAIN COMMANDS

### 🎯 Access Main Menu
```bash
menu
```
**What it does:** Opens the main control panel with all options

---

### 🌐 Free Internet Bridge Tool
```bash
zilla-bridge
```

**Menu Options:**
```
1. Auto-Detect Free Domains      (Scan for available free domains)
2. Create Manual Bridge          (Create bridge to specific domain)
3. List Active Bridges           (See all active bridges)
4. Generate SSH Payload          (Create SSH tunnel script)
5. Generate Proxy Config         (Create JSON proxy config)
6. Remove Bridge                 (Delete a bridge)
x. Exit                          (Close the tool)
```

**Example: Create a Bridge**
```bash
zilla-bridge
# Select option 2
# Enter domain: viton.com
# Enter username: user123
# Bridge created automatically!
```

---

### 📦 SSH Payload Generator
```bash
zilla-payload
```

**Menu Options:**
```
1. Generate SSH Proxy Payload       (For SSH tunneling)
2. Generate HTTP Custom Config      (For HTTP proxy)
3. Generate Complete Bridge Package (Full user package)
4. List Generated Payloads          (View saved payloads)
x. Exit
```

**Example: Generate Complete Package**
```bash
zilla-payload
# Select option 3
# Enter username: client001
# Enter domain: betika.com
# Enter VPS IP: your.vps.ip.address
# Enter password: yourpassword
# Enter SSH port: 22

# Package generated in /root/free-internet-payloads/
```

---

## 4️⃣ WORKFLOW EXAMPLES

### ✅ Step 1: Create a Free Internet Bridge

```bash
zilla-bridge
→ Select: 2 (Create Manual Bridge)
→ Domain: viton.com
→ Username: john_doe
→ Done! Bridge is active
```

### ✅ Step 2: Generate User Payload

```bash
zilla-payload
→ Select: 3 (Complete Bridge Package)
→ Username: john_doe
→ Domain: viton.com
→ VPS IP: 192.168.1.100
→ Password: secure_pass
→ SSH Port: 22
```

### ✅ Step 3: Share with User

The package is saved in:
```
/root/free-internet-payloads/john_doe/
```

Contents:
- `ssh-proxy.sh` - SSH tunnel script
- `http-config.json` - HTTP custom config
- `install.sh` - Auto-install script
- `README.txt` - Setup instructions

User can connect with:
```bash
# SSH tunnel method
bash ssh-proxy.sh

# Or use HTTP custom proxy
# Point to: 127.0.0.1:10809
```

---

## 5️⃣ LIST ALL ACTIVE BRIDGES

```bash
zilla-bridge
→ Select: 3 (List Active Bridges)
```

Shows:
- Bridge name
- Domain
- Status (active/inactive)
- Created date
- Last accessed

---

## 6️⃣ CHECK SYSTEM STATUS

```bash
# Check if services are running
systemctl status zilla-bridge.service

# View logs
tail -f /var/log/zilla/bridge.log

# Check bridge processes
ps aux | grep zilla
```

---

## 7️⃣ UPDATE SYSTEM

```bash
# Pull latest changes from GitHub
cd /root/zilla-system
git pull origin main

# Copy updated files
cp zilla/*.sh /root/zilla/
chmod +x /root/zilla/*.sh
```

---

## 8️⃣ CONFIGURATION

Edit the config file:
```bash
nano /root/zilla/zilla.conf
```

Settings you can change:
```bash
# Add/remove free domains
FREE_DOMAINS=(
    "viton.com"
    "betika.com"
    "sportpesa.com"
    # Add more domains here
)

# Change ports
HTTP_CUSTOM_PORT=10809
SOCKS5_PORT=10808

# Adjust reconnection
RECONNECT_INTERVAL=30
MAX_RETRIES=5
```

---

## 9️⃣ REMOVE A BRIDGE

```bash
zilla-bridge
→ Select: 6 (Remove Bridge)
→ Enter bridge name
→ Confirm deletion
```

---

## 🔟 UNINSTALL SYSTEM

```bash
bash /root/zilla-system/zilla/uninstall.sh
```

Or manually:
```bash
rm -rf /root/zilla
rm -rf /root/free-internet-payloads
rm -f /usr/local/bin/zilla-*
rm -f /usr/local/bin/menu
systemctl disable zilla-bridge.service
rm -f /etc/systemd/system/zilla-bridge.service
systemctl daemon-reload
```

---

## ⚡ QUICK REFERENCE

| Command | Purpose |
|---------|---------|
| `menu` | Main control panel |
| `zilla-bridge` | Create/manage free internet bridges |
| `zilla-payload` | Generate SSH/proxy payloads |
| `zilla-update` | Update system from GitHub |
| `nano /root/zilla/zilla.conf` | Edit configuration |
| `systemctl status zilla-bridge.service` | Check service status |

---

## 📱 CONTACT & SUPPORT

**Developer:** Zilla
- Telegram: [@unfilteredg](https://t.me/unfilteredg)
- Telegram: [@zilla129](https://t.me/zilla129)

**Repository:** https://github.com/glen129/script

---

## 🔓 MOTTO

**I Believe Free Internet is Mandatory**

---

**Version:** 2.0 | **Last Updated:** December 3, 2025
