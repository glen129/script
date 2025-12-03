# 🔓 ZILLA FREE INTERNET BRIDGE SYSTEM

**Motto:** _"I Believe Free Internet is Mandatory"_

---

## 👤 Developer Information

- **Name:** Zilla
- **Telegram:** [@unfilteredg](https://t.me/unfilteredg) | [@zilla129](https://t.me/zilla129)
- **Vision:** Providing unlimited free internet access to everyone

---

## 🚀 Features

### Core Features (Maintained from Original)
- **SSH over WebSocket** - Secure tunnel access
- **XRAY Protocols** - VLESS, VMESS, Trojan, Shadowsocks
- **gRPC & WebSocket** - Modern transport protocols
- **SSL/TLS Encryption** - Automatic certificate management
- **Service Management** - Easy start/stop/restart
- **Bandwidth Monitoring** - Real-time usage tracking
- **User Management** - Create, renew, delete accounts

### 🆕 Zilla Enhancements

#### 1. **Free Internet Bridge**
- Auto-detects free domains (Viton, Betika, SpartPesa, etc.)
- Bridges VPS internet to local users
- Automatic failover when data ends
- HTTP Custom proxy integration

#### 2. **Modern UI/UX**
- Animated Zilla banner
- Color-coded status indicators
- Modern progress bars
- Interactive menus with visual hierarchy

#### 3. **Smart Payload Generation**
- Auto-generates SSH bridge payloads
- HTTP Custom proxy configs
- Domain-specific configurations
- Connection monitoring

#### 4. **Advanced Bridging**
```
User (No Data) → HTTP Custom Proxy → VPS Bridge → Free Domain → Internet
↓
Automatic reconnection when data available
```

---

## 📋 Installation

### Quick Setup
```bash
# Download and install
wget https://your-repo/setup.sh -O setup.sh && chmod +x setup.sh && sudo bash setup.sh

# Or with Zilla Free Internet Bridge
bash setup.sh --with-bridge
```

### Manual Setup
```bash
# Clone repository
git clone https://github.com/your-repo/AUTO-SCRIPT.git
cd AUTO-SCRIPT

# Run setup
sudo bash setup.sh
```

---

## 🎯 Quick Start

### Access the Main Menu
```bash
menu
```

### Options Available
```
1. Menu SSH                    - Create/manage SSH accounts
2. Menu Vmess                  - VMESS protocol configuration
3. Menu Trojan                 - Trojan protocol configuration
4. Menu Shadowsocks            - Shadowsocks configuration
5. Menu Setting                - System settings
6. Status Service              - Check all services
7. Clear RAM Cache             - Free up memory
8. Free Internet Bridge         - Enable free domain bridging
9. Reboot VPS                  - System reboot
x. Exit                        - Exit menu
```

---

## 🌐 Free Internet Bridge Usage

### Access Free Internet Tool
```bash
/root/zilla/free-internet-bridge.sh
```

### Bridge Configuration Steps

1. **Auto-Detect Domains**
   ```
   Option 1 → Scans all free domains automatically
   ```

2. **Manual Bridge Creation**
   ```
   Option 2 → Enter domain + username → Creates bridge
   ```

3. **Generate SSH Payload**
   ```
   Option 4 → Generates bridge connection payload
   ```

4. **View Active Bridges**
   ```
   Option 3 → List all running bridges
   ```

### Supported Free Domains
- viton.com
- betika.com
- sportpesa.com
- facebook.com
- whatsapp.com
- instagram.com
- twitter.com
- youtube.com

---

## 📡 Service Ports

| Service | Port | Protocol |
|---------|------|----------|
| OpenSSH | 22 | SSH |
| SSH WebSocket | 80 | WS |
| SSH SSL WebSocket | 443 | WSS |
| Stunnel4 | 222, 777 | SSL |
| Dropbear | 109, 143 | SSH |
| XRAY VMESS WS TLS | 443 | WS+TLS |
| XRAY VLESS WS TLS | 443 | WS+TLS |
| XRAY Trojan WS TLS | 443 | WS+TLS |
| XRAY Shadowsocks | 443 | WS+TLS |
| HTTP Custom Proxy | 10809 | HTTP |
| SOCKS5 Proxy | 10808 | SOCKS |
| Nginx | 81 | HTTP |

---

## 🔧 Advanced Configuration

### Create Custom Bridge
```bash
# Manual bridge creation
cd /root/zilla/
./free-internet-bridge.sh

# Select option 2
# Enter your domain
# Enter username
# Bridge will auto-start
```

### View Bridge Status
```bash
systemctl status zilla-bridge-{username}.service
```

### Monitor Connections
```bash
tail -f /var/log/zilla-bridge.log
```

---

## 📊 File Structure

```
AUTO-SCRIPT/
├── zilla/
│   ├── zilla-banner.sh           # Animated banners & UI
│   ├── free-internet-bridge.sh    # Bridge tool
│   └── zilla-config.conf          # Configuration
├── menu/
│   ├── menu.sh                    # Main menu (updated with Zilla branding)
│   ├── m-sshovpn.sh              # SSH menu
│   ├── m-vmess.sh                # VMESS menu
│   ├── m-trojan.sh               # Trojan menu
│   ├── m-ssws.sh                 # Shadowsocks menu
│   └── m-system.sh               # System menu
├── xray/
│   ├── ins-xray.sh               # XRAY installer
│   ├── add-*.sh                  # Protocol add scripts
│   └── del-*.sh                  # Protocol delete scripts
├── ssh/
│   ├── ssh-vpn.sh                # SSH/VPN setup
│   ├── usernew.sh                # User creation
│   └── trial.sh                  # Trial account
└── setup.sh                       # Main installation
```

---

## 🛡️ Security Features

- ✅ SSL/TLS Encryption
- ✅ Fail2Ban Protection
- ✅ Automatic Cert Renewal
- ✅ User Session Management
- ✅ Connection Monitoring
- ✅ Automatic Reconnection

---

## 🔐 Account Management

### Create SSH Account
```bash
usernew
# Enter username
# Enter password
# Enter expiration days
```

### Create Trial Account
```bash
trial
# Get automatic 7-day trial
```

### Check Active Accounts
```bash
cek
```

### Delete Account
```bash
userdel {username}
```

---

## 📞 Support & Contact

**Get Help:**
- Telegram: [@unfilteredg](https://t.me/unfilteredg)
- Telegram: [@zilla129](https://t.me/zilla129)
- Issues: Report via telegram

**Version:** 2.0 (Zilla Edition)
**Last Updated:** December 2025

---

## ⚖️ License & Terms

This system is provided AS-IS. Users are responsible for:
- Local laws and regulations compliance
- Internet usage policies
- ISP terms of service

---

## 🙏 Credits

**Original Framework:** NETWORK TWEAKER
**Enhanced by:** ZILLA
**Free Internet Vision:** Making internet access universal

---

## 🎯 Philosophy

> _"Free Internet is not just a goal—it's a fundamental right. Through innovation and technology, we bridge the digital divide and empower every person with unlimited access."_

### Our Mission
1. **Accessibility** - Internet for everyone
2. **Privacy** - Encrypted, secure connections
3. **Freedom** - Bypass restrictions, access knowledge
4. **Reliability** - Always-on, auto-reconnecting
5. **Simplicity** - Easy to use, hard to break

---

**Made with ❤️ by Zilla**
🔓 _Free Internet is Mandatory_ 🔓
