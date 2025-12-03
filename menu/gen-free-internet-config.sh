#!/bin/bash
# =========================================
# Free Internet Bridge - User Configuration Generator
# For HTTP Custom Users
# =========================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

clear
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║ Free Internet Bridge Config Generator     ║${NC}"
echo -e "${BLUE}║ For HTTP Custom Users                     ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# Get user input
read -rp "Enter username: " username
read -rp "Enter VPS IP: " vps_ip
read -rp "Enter HTTP Custom Port (default 10809): " port
port=${port:-10809}

# Generate configuration
CONFIG_DIR="/home/vps/public_html"
USERNAME_LOWER=$(echo $username | tr '[:upper:]' '[:lower:]')
CONFIG_FILE="$CONFIG_DIR/free-internet-$USERNAME_LOWER.json"

mkdir -p "$CONFIG_DIR"

# Create XRAY config with free internet bypass
cat > "$CONFIG_FILE" <<EOF
{
  "log": {
    "loglevel": "info"
  },
  "inbounds": [
    {
      "port": $port,
      "listen": "0.0.0.0",
      "protocol": "http",
      "settings": {
        "userLevel": 8
      },
      "sniffing": {
        "enabled": true,
        "destOverride": [
          "http",
          "tls"
        ]
      },
      "tag": "http-in"
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct",
      "settings": {
        "domainStrategy": "UseIPv4"
      }
    },
    {
      "protocol": "freedom",
      "tag": "free-internet",
      "settings": {
        "domainStrategy": "UseIPv4",
        "redirect": ""
      }
    }
  ],
  "routing": {
    "rules": [
      {
        "type": "field",
        "domain": [
          "viton.com",
          "betika.com",
          "sportybet.com",
          "1xbet.com",
          "wikipedia.org",
          "google.com",
          "facebook.com",
          "whatsapp.com",
          "telegram.org"
        ],
        "outboundTag": "free-internet"
      },
      {
        "type": "field",
        "ip": [
          "0.0.0.0/0"
        ],
        "outboundTag": "direct"
      }
    ]
  }
}
EOF

# Create Pac file for automatic proxy configuration
cat > "$CONFIG_DIR/free-internet-$USERNAME_LOWER.pac" <<'PACEOF'
function FindProxyForURL(url, host) {
    // Free Internet Hosts - No Data Usage
    var freeHosts = [
        "viton.com",
        "betika.com",
        "sportybet.com",
        "1xbet.com",
        "wikipedia.org",
        "google.com",
        "facebook.com",
        "whatsapp.com",
        "telegram.org",
        "cloudflare.com",
        "github.com"
    ];

    for (var i = 0; i < freeHosts.length; i++) {
        if (shExpMatch(host, "*" + freeHosts[i])) {
            return "DIRECT";
        }
    }

    // All other traffic through HTTP Custom proxy
    return "HTTP VPS_IP:PORT";
}
PACEOF

# Replace placeholders
sed -i "s/VPS_IP/$vps_ip/g" "$CONFIG_DIR/free-internet-$USERNAME_LOWER.pac"
sed -i "s/PORT/$port/g" "$CONFIG_DIR/free-internet-$USERNAME_LOWER.pac"

# Create detailed configuration guide
cat > "$CONFIG_DIR/free-internet-$USERNAME_LOWER-guide.txt" <<EOF
╔════════════════════════════════════════════╗
║ Free Internet Bridge Configuration Guide   ║
╚════════════════════════════════════════════╝

USER: $username
VPS IP: $vps_ip
HTTP CUSTOM PORT: $port

═══════════════════════════════════════════════════════════

ANDROID CONFIGURATION:

1. HTTP Custom Proxy Setup:
   - Host/IP: $vps_ip
   - Port: $port
   - Type: HTTP

2. Free Internet Hosts (No Data Usage):
   ✓ viton.com
   ✓ betika.com
   ✓ sportybet.com
   ✓ 1xbet.com
   ✓ wikipedia.org
   ✓ google.com
   ✓ facebook.com
   ✓ whatsapp.com
   ✓ telegram.org

3. Other Websites:
   - Use HTTP Custom proxy normally
   - Data will be deducted

═══════════════════════════════════════════════════════════

iOS CONFIGURATION:

1. WiFi Settings:
   - Go to WiFi
   - Select network
   - HTTP PROXY: Manual

2. Server: $vps_ip
   Port: $port

3. Free Sites Strategy:
   - Some apps may need PAC file
   - Check app proxy settings

═══════════════════════════════════════════════════════════

WINDOWS CONFIGURATION:

1. Internet Options:
   - Go to Control Panel
   - Internet Options
   - Connections Tab
   - LAN Settings

2. Proxy Settings:
   - Use proxy server for your LAN
   - Address: $vps_ip
   - Port: $port
   - Do not use for local addresses

3. Automatic Configuration:
   - Use automatic configuration script
   - URL: http://$vps_ip/free-internet-$USERNAME_LOWER.pac

═══════════════════════════════════════════════════════════

DESKTOP/MAC CONFIGURATION:

1. Network Settings:
   - System Preferences
   - Network
   - Advanced
   - Proxies Tab

2. HTTP Proxy:
   - Server: $vps_ip
   - Port: $port

3. HTTPS Proxy:
   - Server: $vps_ip
   - Port: $port

═══════════════════════════════════════════════════════════

HOW IT WORKS:

1. Traffic to free hosts → Bypasses through VPS (No quota)
2. Traffic to other sites → Uses HTTP Custom (Quota deducted)
3. When data ends → Can still access free hosts
4. Automatic routing based on domain

═══════════════════════════════════════════════════════════

TROUBLESHOOTING:

Problem: Can't access free sites
Solution: Check VPS IP and port are correct
         Restart proxy application

Problem: Slow connection
Solution: Use WiFi instead of mobile data
         Check network conditions
         Restart VPS services

Problem: Sites not loading
Solution: Clear browser cache
         Try different browser
         Check DNS settings

═══════════════════════════════════════════════════════════

SUPPORT:
Contact: NETWORK TWEAKER
Telegram: @networktweakerop

═══════════════════════════════════════════════════════════
EOF

# Create install command
cat > "$CONFIG_DIR/install-free-internet-$USERNAME_LOWER.sh" <<EOF
#!/bin/bash
# Installation script for $username

wget -O /home/vps/free-internet-$USERNAME_LOWER.json "http://$vps_ip/free-internet-$USERNAME_LOWER.json"
wget -O /home/vps/free-internet-$USERNAME_LOWER.pac "http://$vps_ip/free-internet-$USERNAME_LOWER.pac"

echo "Configuration installed!"
echo "Use this proxy: $vps_ip:$port"
EOF

chmod +x "$CONFIG_FILE"
chmod 644 "$CONFIG_DIR/free-internet-$USERNAME_LOWER.pac"
chmod 644 "$CONFIG_DIR/free-internet-$USERNAME_LOWER-guide.txt"

# Generate QR code if possible
if command -v qrencode &> /dev/null; then
    QR_TEXT="PROXY $vps_ip:$port"
    qrencode -o "$CONFIG_DIR/free-internet-$USERNAME_LOWER-qr.png" "$QR_TEXT"
    echo -e "${GREEN}[✓] QR Code generated${NC}"
fi

# Summary
clear
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║ Configuration Generated Successfully!     ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Configuration Details:${NC}"
echo "  Username: $username"
echo "  VPS IP: $vps_ip"
echo "  HTTP Custom Port: $port"
echo ""
echo -e "${YELLOW}Generated Files:${NC}"
echo "  • XRAY Config: $(basename $CONFIG_FILE)"
echo "  • PAC File: free-internet-$USERNAME_LOWER.pac"
echo "  • Guide: free-internet-$USERNAME_LOWER-guide.txt"
echo ""
echo -e "${YELLOW}Share with User:${NC}"
echo "  URL: http://$vps_ip/free-internet-$USERNAME_LOWER-guide.txt"
echo ""
echo -e "${YELLOW}Quick Setup Links:${NC}"
echo "  Config: http://$vps_ip/$(basename $CONFIG_FILE)"
echo "  PAC: http://$vps_ip/free-internet-$USERNAME_LOWER.pac"
echo ""
read -n 1 -s -r -p "Press any key to continue..."
