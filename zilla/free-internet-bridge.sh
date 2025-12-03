#!/bin/bash

# ========================================================
# ZILLA FREE INTERNET BRIDGE TOOL
# Creates free internet access by bridging VPS with
# popular free domains (Viton, Betika, etc.)
# ========================================================

source ~/.bashrc

# Configuration
FREE_DOMAINS=(
    "viton.com"
    "betika.com"
    "sportpesa.com"
    "facebook.com"
    "whatsapp.com"
    "instagram.com"
    "twitter.com"
    "youtube.com"
)

BRIDGE_DIR="/root/free-internet-bridge"
BRIDGE_CONFIG="$BRIDGE_DIR/bridge.conf"
LOG_FILE="/var/log/zilla-bridge.log"

# Initialize bridge directory
init_bridge() {
    mkdir -p $BRIDGE_DIR
    mkdir -p /var/log
    touch $BRIDGE_CONFIG
    touch $LOG_FILE
}

# Generate SSH bridge payload for HTTP custom
generate_ssh_payload() {
    local username=$1
    local domain=$2
    local ssh_port=${3:-22}
    local http_port=${4:-80}
    
    cat > "$BRIDGE_DIR/${username}_bridge_payload.txt" <<EOF
#!/bin/bash
# ZILLA FREE INTERNET BRIDGE PAYLOAD
# Generated for free domain: $domain
# Username: $username

# SSH Bridge Configuration
SSH_HOST="$domain"
SSH_PORT="$ssh_port"
SSH_USER="$username"
SSH_PASSWORD="<password_here>"

# HTTP Custom Proxy Configuration
PROXY_HOST="127.0.0.1"
PROXY_PORT="10809"

# WebSocket Configuration
WS_PATH="/ss-ws"
WS_SECURITY="tls"
WS_SNI="$domain"

# Auto-redirect when data ends
DATA_CHECK_INTERVAL=60
MAX_RETRY=5

# Connection Manager
establish_bridge() {
    echo "[*] Establishing bridge connection to $domain..."
    
    # Create SSH tunnel
    ssh -D $PROXY_PORT -f -C -q -N \
        -p $SSH_PORT \
        -o "StrictHostKeyChecking=no" \
        -o "UserKnownHostsFile=/dev/null" \
        $SSH_USER@$SSH_HOST
    
    if [ $? -eq 0 ]; then
        echo "[✓] Bridge connected successfully"
        return 0
    else
        echo "[✗] Bridge connection failed"
        return 1
    fi
}

# Monitor connection
monitor_bridge() {
    while true; do
        # Check if tunnel is still active
        if ! pgrep -f "ssh -D $PROXY_PORT" > /dev/null; then
            echo "[!] Connection lost, reconnecting..."
            establish_bridge
        fi
        sleep $DATA_CHECK_INTERVAL
    done
}

# Start bridge
echo "[⟳] Starting ZILLA Free Internet Bridge..."
establish_bridge
monitor_bridge &
EOF

    echo "[✓] Payload generated: $BRIDGE_DIR/${username}_bridge_payload.txt"
}

# Create HTTP Custom proxy configuration for free domain access
generate_proxy_config() {
    local domain=$1
    local user=$2
    
    cat > "$BRIDGE_DIR/${user}_proxy_http_custom.json" <<'EOF'
{
  "log": {
    "loglevel": "none"
  },
  "inbounds": [
    {
      "port": 10809,
      "protocol": "http",
      "settings": {
        "userLevel": 8
      },
      "tag": "http-in"
    },
    {
      "port": 10808,
      "protocol": "socks",
      "settings": {
        "auth": "noauth",
        "udp": true,
        "userLevel": 8
      },
      "tag": "socks-in"
    }
  ],
  "outbounds": [
    {
      "protocol": "shadowsocks",
      "settings": {
        "servers": [
          {
            "address": "DOMAIN_PLACEHOLDER",
            "port": 443,
            "password": "PASSWORD_PLACEHOLDER",
            "method": "aes-128-gcm"
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "security": "tls",
        "tlsSettings": {
          "serverName": "DOMAIN_PLACEHOLDER",
          "allowInsecure": true
        },
        "wsSettings": {
          "path": "/ss-ws",
          "headers": {
            "Host": "DOMAIN_PLACEHOLDER"
          }
        }
      },
      "tag": "bridge-out"
    },
    {
      "protocol": "freedom",
      "tag": "direct"
    }
  ],
  "routing": {
    "rules": [
      {
        "outboundTag": "bridge-out",
        "type": "field",
        "domain": [
          "DOMAIN_PLACEHOLDER"
        ]
      }
    ]
  }
}
EOF
    
    # Replace placeholders
    sed -i "s|DOMAIN_PLACEHOLDER|$domain|g" "$BRIDGE_DIR/${user}_proxy_http_custom.json"
    
    echo "[✓] Proxy config generated: $BRIDGE_DIR/${user}_proxy_http_custom.json"
}

# Auto-detect and bridge free domains
auto_bridge_free_domains() {
    show_status "loading" "Scanning free internet domains..."
    
    for domain in "${FREE_DOMAINS[@]}"; do
        if ping -c 1 -W 2 "$domain" &>/dev/null; then
            show_status "success" "Found accessible domain: $domain"
            echo "ACTIVE_DOMAIN=$domain" >> $BRIDGE_CONFIG
        else
            show_status "info" "Domain $domain not accessible"
        fi
        sleep 1
    done
}

# Create HTTP proxy tunnel for free domain
create_http_bridge() {
    local domain=$1
    local user=$2
    
    show_status "loading" "Creating HTTP bridge for $domain..."
    
    # Generate necessary configurations
    generate_ssh_payload "$user" "$domain"
    generate_proxy_config "$domain" "$user"
    
    # Create bridge service
    cat > "/etc/systemd/system/zilla-bridge-$user.service" <<EOF
[Unit]
Description=ZILLA Free Internet Bridge - $user
After=network.target

[Service]
Type=simple
User=root
ExecStart=/bin/bash $BRIDGE_DIR/${user}_bridge_payload.txt
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable zilla-bridge-$user.service
    systemctl start zilla-bridge-$user.service
    
    show_status "success" "Bridge service created and started"
}

# List active bridges
list_bridges() {
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}Active ZILLA Free Internet Bridges:${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    
    if [ -f "$BRIDGE_CONFIG" ]; then
        cat $BRIDGE_CONFIG | while read line; do
            echo -e "${GREEN}• $line${NC}"
        done
    else
        show_status "warning" "No active bridges found"
    fi
}

# Main menu
show_bridge_menu() {
    while true; do
        clear
        show_zilla_banner
        
        echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║    FREE INTERNET BRIDGE CONFIGURATION      ║${NC}"
        echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}1.${NC} ${GREEN}Auto-Detect Free Domains${NC}"
        echo -e "${WHITE}2.${NC} ${GREEN}Create Manual Bridge${NC}"
        echo -e "${WHITE}3.${NC} ${GREEN}List Active Bridges${NC}"
        echo -e "${WHITE}4.${NC} ${YELLOW}Generate SSH Payload${NC}"
        echo -e "${WHITE}5.${NC} ${YELLOW}Generate Proxy Config${NC}"
        echo -e "${WHITE}6.${NC} ${RED}Remove Bridge${NC}"
        echo -e "${WHITE}x.${NC} ${RED}Exit${NC}"
        echo ""
        
        read -p "Select option: " choice
        
        case $choice in
            1) auto_bridge_free_domains ;;
            2) 
                read -p "Enter domain: " domain
                read -p "Enter username: " user
                create_http_bridge "$domain" "$user"
                ;;
            3) list_bridges ;;
            4)
                read -p "Enter username: " user
                read -p "Enter domain: " domain
                generate_ssh_payload "$user" "$domain"
                ;;
            5)
                read -p "Enter domain: " domain
                read -p "Enter username: " user
                generate_proxy_config "$domain" "$user"
                ;;
            6)
                read -p "Enter bridge username to remove: " user
                systemctl stop zilla-bridge-$user.service
                systemctl disable zilla-bridge-$user.service
                rm -f /etc/systemd/system/zilla-bridge-$user.service
                show_status "success" "Bridge removed"
                ;;
            x) break ;;
            *) show_status "error" "Invalid option" ;;
        esac
        
        read -p "Press enter to continue..."
    done
}

# Initialize
init_bridge

# Show menu if run directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    show_bridge_menu
fi
