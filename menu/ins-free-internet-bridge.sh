#!/bin/bash
# =========================================
# Free Internet Bridge Installer
# Integrates with AUTO-SCRIPT
# =========================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

clear
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║ Free Internet Bridge Installation         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""

# Check root
if [ "${EUID}" -ne 0 ]; then
    echo -e "${RED}[✗] This script must be run as root${NC}"
    exit 1
fi

# System updates
echo -e "${YELLOW}[*] Updating system packages...${NC}"
apt-get update -qq
apt-get upgrade -y -qq

# Install dependencies
echo -e "${YELLOW}[*] Installing required packages...${NC}"
apt-get install -y -qq \
    squid3 \
    squid-common \
    nginx \
    dnsmasq \
    iptables-persistent \
    vnstat \
    curl \
    dnsutils \
    net-tools \
    iptables \
    dos2unix

echo -e "${GREEN}[✓] Dependencies installed${NC}"

# Create directories
echo -e "${YELLOW}[*] Creating configuration directories...${NC}"
mkdir -p /etc/free-internet-hosts
mkdir -p /etc/squid/acl
mkdir -p /etc/nginx/conf.d
mkdir -p /var/log/free-internet
chmod 755 /var/log/free-internet

# Initialize config files
echo -e "${YELLOW}[*] Initializing configuration files...${NC}"
touch /etc/free-internet-hosts.conf
touch /etc/squid/acl/free-internet-hosts.acl
touch /var/log/free-internet-bridge.log

# Add default hosts
echo -e "${YELLOW}[*] Adding default free internet hosts...${NC}"
cat > /etc/free-internet-hosts.conf <<EOF
viton.com|Sports Betting Platform|10
betika.com|Online Betting|10
sportybet.com|Sports Betting|10
1xbet.com|Betting Platform|9
wikipedia.org|Encyclopedia|8
google.com|Search Engine|8
facebook.com|Social Media|8
whatsapp.com|Messaging|9
telegram.org|Messaging|9
cloudflare.com|CDN Services|7
github.com|Code Repository|7
EOF

# Setup DNS forwarding for free hosts
echo -e "${YELLOW}[*] Configuring DNS forwarding...${NC}"
cat >> /etc/dnsmasq.conf <<'EOF'

# Free Internet Bridge DNS Configuration
address=/viton.com/VPSIP
address=/betika.com/VPSIP
address=/sportybet.com/VPSIP
address=/1xbet.com/VPSIP
address=/wikipedia.org/VPSIP
address=/google.com/VPSIP
address=/facebook.com/VPSIP
address=/whatsapp.com/VPSIP
address=/telegram.org/VPSIP

# Optimize DNS for free hosts
cache-size=1000
log-facility=/var/log/dnsmasq.log
log-queries
EOF

# Replace VPSIP with actual IP
VPSIP=$(curl -s ifconfig.me)
sed -i "s/VPSIP/$VPSIP/g" /etc/dnsmasq.conf

systemctl restart dnsmasq 2>/dev/null
echo -e "${GREEN}[✓] DNS forwarding configured${NC}"

# Configure Squid
echo -e "${YELLOW}[*] Configuring Squid proxy...${NC}"
cp /etc/squid/squid.conf /etc/squid/squid.conf.backup

cat >> /etc/squid/squid.conf <<'EOF'

# ===== Free Internet Bridge Configuration =====
# ACL for free internet hosts
acl free_internet_hosts dstdom_regex "/etc/squid/acl/free-internet-hosts.acl"

# Allow free internet hosts without data restriction
http_access allow free_internet_hosts

# Cache optimization for free hosts
cache allow free_internet_hosts
cache_replacement_policy lru
maximum_object_size 512 MB
cache_dir ufs /var/spool/squid3 100 16 256

# Performance settings
workers 4
max_filedescriptors 65536
cache_mem 256 MB
incoming_bandwidth_limit -1

# Enable access logging for free internet usage
access_log /var/log/squid/free-internet-access.log
EOF

# Create Squid ACL file from hosts
while IFS='|' read -r host description priority; do
    echo ".$host" >> /etc/squid/acl/free-internet-hosts.acl
done < /etc/free-internet-hosts.conf

chmod 644 /etc/squid/acl/free-internet-hosts.acl
systemctl restart squid 2>/dev/null
echo -e "${GREEN}[✓] Squid proxy configured${NC}"

# Setup iptables rules for traffic bridging
echo -e "${YELLOW}[*] Configuring firewall rules...${NC}"
cat > /etc/iptables/rules.free-internet.v4 <<'EOF'
*filter
:INPUT ACCEPT [0:0]
:FORWARD ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]

# Allow free internet hosts
-A FORWARD -p tcp -m multiport --dports 80,443 -j ACCEPT
-A FORWARD -p tcp -m multiport --sports 80,443 -j ACCEPT

# Allow DNS
-A FORWARD -p udp --dport 53 -j ACCEPT
-A FORWARD -p tcp --dport 53 -j ACCEPT

COMMIT

*nat
:PREROUTING ACCEPT [0:0]
:INPUT ACCEPT [0:0]
:OUTPUT ACCEPT [0:0]
:POSTROUTING ACCEPT [0:0]

# NAT for free internet users
-A POSTROUTING -o eth0 -j MASQUERADE

COMMIT
EOF

iptables-restore < /etc/iptables/rules.free-internet.v4 2>/dev/null
echo -e "${GREEN}[✓] Firewall rules configured${NC}"

# Install free-internet-bridge script
echo -e "${YELLOW}[*] Installing Free Internet Bridge tool...${NC}"
cp /root/free-internet-bridge.sh /usr/local/bin/free-internet-bridge
chmod +x /usr/local/bin/free-internet-bridge

# Create menu shortcut
cat > /usr/local/bin/fib <<'EOF'
#!/bin/bash
/usr/local/bin/free-internet-bridge
EOF
chmod +x /usr/local/bin/fib

echo -e "${GREEN}[✓] Free Internet Bridge installed${NC}"

# Setup systemd service
echo -e "${YELLOW}[*] Creating systemd service...${NC}"
cat > /etc/systemd/system/free-internet-bridge.service <<'EOF'
[Unit]
Description=Free Internet Bridge Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/free-internet-bridge
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable free-internet-bridge.service 2>/dev/null
echo -e "${GREEN}[✓] Systemd service created${NC}"

# Summary
clear
echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Installation Complete!                   ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}✓ Free Internet Bridge successfully installed!${NC}"
echo ""
echo -e "${YELLOW}Configuration Summary:${NC}"
echo "  • Squid Proxy: Port 3128"
echo "  • HTTP Custom: Port 10809"
echo "  • Free Internet Bridge: Enabled"
echo "  • DNS Forwarding: Enabled"
echo "  • Default Free Hosts: $(wc -l < /etc/free-internet-hosts.conf)"
echo ""
echo -e "${YELLOW}Quick Commands:${NC}"
echo "  • Start tool: ${GREEN}free-internet-bridge${NC}"
echo "  • Short command: ${GREEN}fib${NC}"
echo "  • View logs: ${GREEN}tail -f /var/log/free-internet-bridge.log${NC}"
echo "  • Restart Squid: ${GREEN}systemctl restart squid${NC}"
echo ""
echo -e "${YELLOW}How to Use:${NC}"
echo "  1. Users configure HTTP Custom proxy: VPS_IP:10809"
echo "  2. All traffic to free hosts bypass data usage"
echo "  3. Other sites use normal HTTP Custom quota"
echo "  4. Monitor usage in Free Internet Bridge menu"
echo ""
echo -e "${BLUE}VPS IP: $(curl -s ifconfig.me)${NC}"
echo ""
read -n 1 -s -r -p "Press any key to continue..."
