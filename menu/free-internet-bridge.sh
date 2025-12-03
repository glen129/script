#!/bin/bash
# =========================================
# Free Internet Bridge Tool
# Bridges VPS Internet to HTTP Custom Users
# By: NETWORK TWEAKER
# =========================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Configuration
HOSTS_FILE="/etc/free-internet-hosts.conf"
IPTABLES_RULE_FILE="/etc/iptables/rules.free-internet"
SQUID_BYPASS_FILE="/etc/squid/acl/free-internet-hosts.acl"
LOG_FILE="/var/log/free-internet-bridge.log"

# Free Internet Hosts Database
declare -a FREE_HOSTS=(
    "viton.com"
    "betika.com"
    "sportybet.com"
    "1xbet.com"
    "draftkings.com"
    "fanduel.com"
    "wikipedia.org"
    "google.com"
    "facebook.com"
    "whatsapp.com"
    "telegram.org"
    "cloudflare.com"
    "github.com"
)

# Initialize
init_system() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║  Free Internet Bridge Tool - v1.0          ║${NC}"
    echo -e "${BLUE}║  For HTTP Custom Users                      ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Create necessary directories
    mkdir -p /etc/free-internet-hosts
    mkdir -p /etc/squid/acl
    mkdir -p /var/log
    touch $LOG_FILE
    
    echo -e "${GREEN}[✓] System initialized${NC}"
}

# Add free internet host
add_host() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Add Free Internet Host${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    read -rp "Enter domain/host (e.g., viton.com): " host
    read -rp "Enter host description: " description
    read -rp "Enter priority (1-10, higher = more priority): " priority
    
    if [ -z "$host" ]; then
        echo -e "${RED}[✗] Host cannot be empty${NC}"
        sleep 2
        return
    fi
    
    # Validate host format
    if ! [[ "$host" =~ ^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        echo -e "${RED}[✗] Invalid host format${NC}"
        sleep 2
        return
    fi
    
    # Add to hosts file
    echo "$host|$description|$priority" >> $HOSTS_FILE
    
    # Add to Squid ACL
    echo ".$host" >> $SQUID_BYPASS_FILE
    
    # Add to iptables rules for traffic bridging
    add_iptables_rule "$host"
    
    echo -e "${GREEN}[✓] Host '$host' added successfully${NC}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Added host: $host - $description" >> $LOG_FILE
    sleep 2
}

# Add iptables rule for traffic bridging
add_iptables_rule() {
    local host=$1
    local ips=$(dig +short $host | grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b')
    
    if [ -z "$ips" ]; then
        echo -e "${YELLOW}[!] Could not resolve $host, skipping iptables rule${NC}"
        return
    fi
    
    for ip in $ips; do
        # Forward traffic to this host through VPS tunnel
        iptables -A FORWARD -d $ip -p tcp -m multiport --dports 80,443 -j ACCEPT 2>/dev/null
        iptables -A FORWARD -d $ip -p tcp -m multiport --dports 80,443 -j ACCEPT 2>/dev/null
        
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Added iptables rule for $host ($ip)" >> $LOG_FILE
    done
    
    # Save iptables rules
    iptables-save > /etc/iptables/rules.v4 2>/dev/null
}

# List all free internet hosts
list_hosts() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Free Internet Hosts${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if [ ! -f $HOSTS_FILE ] || [ ! -s $HOSTS_FILE ]; then
        echo -e "${RED}No hosts configured${NC}"
        sleep 2
        return
    fi
    
    echo -e "${BLUE}Configured Hosts:${NC}"
    echo ""
    
    count=1
    while IFS='|' read -r host description priority; do
        status=$(ping -c 1 -W 1 "$host" &>/dev/null && echo -e "${GREEN}Online${NC}" || echo -e "${RED}Offline${NC}")
        printf "%-3s %-30s %-30s %-10s %s\n" "$count)" "$host" "$description" "P:$priority" "$status"
        ((count++))
    done < $HOSTS_FILE
    
    echo ""
    read -n 1 -s -r -p "Press any key to back on menu"
}

# Delete free internet host
delete_host() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Delete Free Internet Host${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if [ ! -f $HOSTS_FILE ] || [ ! -s $HOSTS_FILE ]; then
        echo -e "${RED}No hosts configured${NC}"
        sleep 2
        return
    fi
    
    read -rp "Enter host to delete (e.g., viton.com): " host_to_delete
    
    if grep -q "^$host_to_delete|" $HOSTS_FILE; then
        sed -i "/^$host_to_delete|/d" $HOSTS_FILE
        sed -i "/\.$host_to_delete$/d" $SQUID_BYPASS_FILE
        echo -e "${GREEN}[✓] Host deleted${NC}"
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] Deleted host: $host_to_delete" >> $LOG_FILE
    else
        echo -e "${RED}[✗] Host not found${NC}"
    fi
    
    sleep 2
}

# Configure squid for free internet bypass
configure_squid() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Configure Squid Proxy${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if ! command -v squid &> /dev/null; then
        echo -e "${YELLOW}Installing Squid...${NC}"
        apt-get install -y squid3 squid-common &>/dev/null
    fi
    
    # Create Squid ACL configuration
    cat >> /etc/squid/squid.conf <<EOF

# Free Internet Bridge ACL
acl free_internet_hosts dstdom_regex "/etc/squid/acl/free-internet-hosts.acl"
http_access allow free_internet_hosts

# Cache settings for free hosts
cache allow free_internet_hosts
cache_replacement_policy lru
maximum_object_size 512 MB

EOF
    
    # Reload squid
    systemctl restart squid 2>/dev/null
    
    echo -e "${GREEN}[✓] Squid configured${NC}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Squid proxy configured for free internet" >> $LOG_FILE
    sleep 2
}

# Setup nginx reverse proxy for transparent bridging
setup_nginx_bridge() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Setup Nginx Reverse Proxy${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Create nginx config for free internet bridging
    cat > /etc/nginx/conf.d/free-internet-bridge.conf <<'EOF'
# Free Internet Bridge - Nginx Reverse Proxy Configuration

# Upstream free hosts
upstream free_internet_viton {
    server viton.com:443 ssl;
}

upstream free_internet_betika {
    server betika.com:443 ssl;
}

# Server block for free internet access
server {
    listen 8888;
    server_name free-internet.local;

    # Viton bridge
    location /viton/ {
        proxy_pass https://free_internet_viton/;
        proxy_ssl_verify off;
        proxy_set_header Host viton.com;
        proxy_set_header User-Agent "Mozilla/5.0";
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
    }

    # Betika bridge
    location /betika/ {
        proxy_pass https://free_internet_betika/;
        proxy_ssl_verify off;
        proxy_set_header Host betika.com;
        proxy_set_header User-Agent "Mozilla/5.0";
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
    }

    # General proxy bridge
    location / {
        proxy_pass $scheme://$host$request_uri;
        proxy_ssl_verify off;
        proxy_set_header Host $host;
        proxy_set_header User-Agent "Mozilla/5.0";
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }
}
EOF
    
    systemctl restart nginx 2>/dev/null
    echo -e "${GREEN}[✓] Nginx bridge configured${NC}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Nginx reverse proxy configured" >> $LOG_FILE
    sleep 2
}

# Enable HTTP Custom integration
enable_http_custom_bridge() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Enable HTTP Custom Bridge${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    # Update xray config to include free internet bypass
    cat >> /etc/xray/config.json <<'EOF'

    {
      "tag": "free-internet",
      "protocol": "freedom",
      "settings": {
        "domainStrategy": "AsIs",
        "redirect": ""
      },
      "streamSettings": {
        "network": "tcp"
      }
    }
EOF
    
    systemctl restart xray 2>/dev/null
    
    echo -e "${GREEN}[✓] HTTP Custom bridge enabled${NC}"
    echo ""
    echo -e "${BLUE}Users can now access free internet through:${NC}"
    echo "  - VPS IP: $(curl -s ifconfig.me)"
    echo "  - Port: 10809 (HTTP Custom)"
    echo "  - All configured free hosts will be accessible without data usage"
    echo ""
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] HTTP Custom bridge enabled" >> $LOG_FILE
    sleep 3
}

# Monitor free internet usage
monitor_usage() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Free Internet Bridge Monitor${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if ! command -v vnstat &> /dev/null; then
        apt-get install -y vnstat &>/dev/null
        systemctl start vnstat
    fi
    
    echo -e "${BLUE}Network Statistics:${NC}"
    vnstat -i eth0 2>/dev/null || echo "vnstat not available"
    
    echo ""
    echo -e "${BLUE}Squid Cache Statistics:${NC}"
    squidclient -h localhost -p 3128 cache_object://localhost/info 2>/dev/null | head -20 || echo "Squid not running"
    
    echo ""
    echo -e "${BLUE}Active Connections:${NC}"
    netstat -an | grep ESTABLISHED | wc -l | xargs echo "Total connections:"
    
    echo ""
    read -n 1 -s -r -p "Press any key to back on menu"
}

# View logs
view_logs() {
    clear
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}    Free Internet Bridge Logs${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    
    if [ ! -f $LOG_FILE ]; then
        echo -e "${RED}No logs available${NC}"
        sleep 2
        return
    fi
    
    tail -50 $LOG_FILE
    echo ""
    read -n 1 -s -r -p "Press any key to back on menu"
}

# Main menu
show_menu() {
    while true; do
        clear
        echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
        echo -e "${BLUE}║   Free Internet Bridge Management          ║${NC}"
        echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${GREEN}1${NC}) Add Free Internet Host"
        echo -e "${GREEN}2${NC}) List Free Internet Hosts"
        echo -e "${GREEN}3${NC}) Delete Free Internet Host"
        echo -e "${GREEN}4${NC}) Configure Squid Proxy"
        echo -e "${GREEN}5${NC}) Setup Nginx Bridge"
        echo -e "${GREEN}6${NC}) Enable HTTP Custom Integration"
        echo -e "${GREEN}7${NC}) Monitor Usage"
        echo -e "${GREEN}8${NC}) View Logs"
        echo -e "${GREEN}x${NC}) Exit"
        echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo ""
        read -rp "Select option: " choice
        
        case $choice in
            1) add_host ;;
            2) list_hosts ;;
            3) delete_host ;;
            4) configure_squid ;;
            5) setup_nginx_bridge ;;
            6) enable_http_custom_bridge ;;
            7) monitor_usage ;;
            8) view_logs ;;
            x) echo -e "${GREEN}Goodbye!${NC}"; exit 0 ;;
            *) echo -e "${RED}Invalid option${NC}"; sleep 2 ;;
        esac
    done
}

# Root check
if [ "${EUID}" -ne 0 ]; then
    echo -e "${RED}This script must be run as root${NC}"
    exit 1
fi

# Initialize and start
init_system
show_menu
