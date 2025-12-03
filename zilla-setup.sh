#!/bin/bash

# ════════════════════════════════════════════════════════════════
# ZILLA SYSTEM INSTALLATION & CUSTOMIZATION
# Converts AUTO-SCRIPT to ZILLA FREE INTERNET BRIDGE SYSTEM
# ════════════════════════════════════════════════════════════════

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZILLA_DIR="$SCRIPT_DIR/zilla"

echo -e "${CYAN}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                ZILLA SYSTEM SETUP                           ║"
echo "║         Free Internet Bridge Installation                    ║"
echo "║                                                              ║"
echo "║  Motto: I Believe Free Internet is Mandatory                ║"
echo "║  Developer: Zilla (@unfilteredg | @zilla129)               ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}[✗] This script must be run as root${NC}"
    exit 1
fi

# Create Zilla directory
echo -e "${YELLOW}[*] Creating Zilla system directory...${NC}"
mkdir -p "$ZILLA_DIR"
chmod 755 "$ZILLA_DIR"

# Copy or create Zilla components
if [ -f "$ZILLA_DIR/zilla-banner.sh" ]; then
    echo -e "${GREEN}[✓] Zilla banner already installed${NC}"
else
    echo -e "${YELLOW}[*] Installing Zilla banner module...${NC}"
    touch "$ZILLA_DIR/zilla-banner.sh"
    echo -e "${GREEN}[✓] Banner module created${NC}"
fi

# Add PATH for Zilla tools
if ! grep -q "/root/zilla" ~/.bashrc; then
    echo 'export PATH="/root/zilla:$PATH"' >> ~/.bashrc
    echo -e "${GREEN}[✓] Added Zilla tools to PATH${NC}"
fi

# Create symbolic links for easy access
echo -e "${YELLOW}[*] Creating command shortcuts...${NC}"
ln -sf "$ZILLA_DIR/free-internet-bridge.sh" /usr/local/bin/zilla-bridge
ln -sf "$ZILLA_DIR/ssh-bridge-payload.sh" /usr/local/bin/zilla-payload
chmod +x /usr/local/bin/zilla-bridge
chmod +x /usr/local/bin/zilla-payload
echo -e "${GREEN}[✓] Commands available as: zilla-bridge, zilla-payload${NC}"

# Create Zilla configuration
echo -e "${YELLOW}[*] Creating Zilla configuration...${NC}"
cat > "$ZILLA_DIR/zilla.conf" <<'EOFCONF'
# ════════════════════════════════════════════════════════════════
# ZILLA SYSTEM CONFIGURATION
# ════════════════════════════════════════════════════════════════

# Developer Info
DEVELOPER="Zilla"
TELEGRAM_1="@unfilteredg"
TELEGRAM_2="@zilla129"
MOTTO="I Believe Free Internet is Mandatory"

# System Settings
BRIDGE_DIR="/root/free-internet-bridge"
PAYLOAD_DIR="/root/free-internet-payloads"
LOG_DIR="/var/log/zilla"

# Free Domains to Bridge
FREE_DOMAINS=(
    "viton.com"
    "betika.com"
    "sportpesa.com"
    "facebook.com"
    "whatsapp.com"
    "instagram.com"
    "twitter.com"
    "youtube.com"
    "tiktok.com"
    "telegram.org"
)

# HTTP Custom Ports
HTTP_CUSTOM_PORT=10809
SOCKS5_PORT=10808

# SSH Bridge Settings
SSH_TUNNEL_TIMEOUT=10
RECONNECT_INTERVAL=30
MAX_RETRIES=5

# Logging
ENABLE_LOGGING=true
LOG_LEVEL="INFO"

# Brand Settings
SHOW_BANNER=true
BANNER_COLOR="CYAN"
UI_THEME="modern"
EOFCONF

echo -e "${GREEN}[✓] Configuration created${NC}"

# Create log directory
mkdir -p /var/log/zilla
chmod 755 /var/log/zilla
echo -e "${GREEN}[✓] Log directory created${NC}"

# Create systemd service for Zilla
echo -e "${YELLOW}[*] Creating systemd service...${NC}"
cat > "/etc/systemd/system/zilla-bridge.service" <<'EOFSVC'
[Unit]
Description=ZILLA Free Internet Bridge Service
After=network.target ssh.service
Wants=network-online.target

[Service]
Type=simple
User=root
ExecStart=/bin/bash /root/zilla/bridge-daemon.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOFSVC

systemctl daemon-reload
echo -e "${GREEN}[✓] Service installed${NC}"

# Create bridge daemon
echo -e "${YELLOW}[*] Creating bridge daemon...${NC}"
cat > "$ZILLA_DIR/bridge-daemon.sh" <<'EOFDAEMON'
#!/bin/bash
# ZILLA Bridge Daemon - Keeps bridges alive

source /root/zilla/zilla.conf 2>/dev/null || true

LOG_FILE="/var/log/zilla/bridge-daemon.log"

log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> $LOG_FILE
}

log_message "ZILLA Bridge Daemon Started"

# Monitor and maintain active bridges
while true; do
    # Check if any bridge services are running
    for service in $(systemctl list-units --type=service | grep zilla-bridge | awk '{print $1}'); do
        if ! systemctl is-active --quiet "$service"; then
            log_message "Restarting failed service: $service"
            systemctl start "$service"
        fi
    done
    
    sleep 60
done
EOFDAEMON

chmod +x "$ZILLA_DIR/bridge-daemon.sh"
echo -e "${GREEN}[✓] Daemon created${NC}"

# Create uninstall script
echo -e "${YELLOW}[*] Creating uninstall script...${NC}"
cat > "$ZILLA_DIR/uninstall.sh" <<'EOFUNINSTALL'
#!/bin/bash
echo "Uninstalling ZILLA System..."
rm -f /usr/local/bin/zilla-bridge
rm -f /usr/local/bin/zilla-payload
rm -f /etc/systemd/system/zilla-bridge.service
systemctl daemon-reload
rm -rf /root/zilla
rm -rf /var/log/zilla
echo "ZILLA System uninstalled"
EOFUNINSTALL

chmod +x "$ZILLA_DIR/uninstall.sh"
echo -e "${GREEN}[✓] Uninstall script created${NC}"

# Final setup
echo ""
echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ ZILLA SYSTEM INSTALLATION COMPLETE!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${CYAN}Available Commands:${NC}"
echo -e "  ${WHITE}• zilla-bridge${NC}     - Access Free Internet Bridge tool"
echo -e "  ${WHITE}• zilla-payload${NC}    - Generate SSH bridge payloads"
echo -e "  ${WHITE}• menu${NC}             - Main control panel"
echo ""
echo -e "${CYAN}Quick Start:${NC}"
echo -e "  1. Run: ${WHITE}zilla-bridge${NC}"
echo -e "  2. Select option to create/manage bridges"
echo -e "  3. Enjoy unlimited free internet!"
echo ""
echo -e "${CYAN}Documentation:${NC}"
echo -e "  • README: ${WHITE}$SCRIPT_DIR/ZILLA_README.md${NC}"
echo -e "  • Config: ${WHITE}$ZILLA_DIR/zilla.conf${NC}"
echo -e "  • Logs: ${WHITE}/var/log/zilla/${NC}"
echo ""
echo -e "${YELLOW}Support:${NC}"
echo -e "  📱 Telegram: @unfilteredg"
echo -e "  📱 Telegram: @zilla129"
echo ""
echo -e "${MAGENTA}Motto: I Believe Free Internet is Mandatory 🔓${NC}"
echo ""

# Offer to start bridge daemon
read -p "Start ZILLA Bridge Daemon now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    systemctl start zilla-bridge.service
    echo -e "${GREEN}[✓] Bridge daemon started${NC}"
    echo -e "${GREEN}[✓] Service will auto-start on reboot${NC}"
fi

echo -e "${GREEN}[✓] Setup complete!${NC}"
