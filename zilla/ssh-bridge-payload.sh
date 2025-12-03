#!/bin/bash

# ════════════════════════════════════════════════════════════════
# ZILLA SSH BRIDGE PAYLOAD GENERATOR
# Generates advanced SSH payloads for free internet bridging
# ════════════════════════════════════════════════════════════════

source ~/.bashrc 2>/dev/null || true

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

PAYLOAD_DIR="/root/free-internet-payloads"
mkdir -p $PAYLOAD_DIR

# Generate SSH Proxy Payload
generate_ssh_proxy_payload() {
    local user=$1
    local domain=$2
    local ssh_port=$3
    local proxy_port=${4:-10809}
    
    cat > "$PAYLOAD_DIR/${user}_ssh_proxy.sh" <<'EOFPAYLOAD'
#!/bin/bash
# ════════════════════════════════════════════════════════════════
# ZILLA SSH BRIDGE PROXY PAYLOAD
# Automatic free internet bridging
# ════════════════════════════════════════════════════════════════

USER="$1"
DOMAIN="$2"
SSH_PORT="${3:-22}"
PROXY_PORT="${4:-10809}"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}[⟳] Initializing SSH Bridge Proxy...${NC}"

# Create SSH tunnel with SOCKS proxy
create_tunnel() {
    echo -e "${GREEN}[*] Creating tunnel to $DOMAIN:$SSH_PORT${NC}"
    
    ssh -D $PROXY_PORT \
        -f -C -q -N \
        -p $SSH_PORT \
        -o "StrictHostKeyChecking=no" \
        -o "UserKnownHostsFile=/dev/null" \
        -o "ConnectTimeout=10" \
        -o "ServerAliveInterval=60" \
        -o "ExitOnForwardFailure=yes" \
        $USER@$DOMAIN
    
    sleep 2
    
    if netstat -tlnp 2>/dev/null | grep -q ":$PROXY_PORT"; then
        echo -e "${GREEN}[✓] Tunnel established successfully${NC}"
        echo -e "${GREEN}[✓] Proxy available at 127.0.0.1:$PROXY_PORT${NC}"
        return 0
    else
        echo -e "${RED}[✗] Failed to establish tunnel${NC}"
        return 1
    fi
}

# Monitor and auto-reconnect
monitor_connection() {
    local retry_count=0
    local max_retries=5
    
    while true; do
        if ! pgrep -f "ssh -D $PROXY_PORT" > /dev/null 2>&1; then
            echo -e "${YELLOW}[!] Connection lost, reconnecting...${NC}"
            
            if create_tunnel; then
                retry_count=0
            else
                retry_count=$((retry_count + 1))
                if [ $retry_count -ge $max_retries ]; then
                    echo -e "${RED}[✗] Max retries reached, exiting${NC}"
                    exit 1
                fi
            fi
        fi
        sleep 30
    done
}

# Start
create_tunnel
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[✓] Bridge active! Monitoring connection...${NC}"
    monitor_connection
fi
EOFPAYLOAD

    chmod +x "$PAYLOAD_DIR/${user}_ssh_proxy.sh"
    echo -e "${GREEN}[✓] SSH Proxy payload generated${NC}"
}

# Generate HTTP Custom Config
generate_http_custom_payload() {
    local user=$1
    local domain=$2
    local vps_ip=$3
    local password=$4
    
    cat > "$PAYLOAD_DIR/${user}_http_custom.json" <<EOFCONFIG
{
  "description": "ZILLA Free Internet Bridge - HTTP Custom",
  "log": {
    "loglevel": "none",
    "access": "",
    "error": ""
  },
  "dns": {
    "servers": [
      "8.8.8.8",
      "8.8.4.4",
      "1.1.1.1"
    ]
  },
  "inbounds": [
    {
      "tag": "socks-in",
      "port": 10808,
      "protocol": "socks",
      "settings": {
        "auth": "noauth",
        "udp": true,
        "userLevel": 8
      },
      "sniffing": {
        "enabled": true,
        "destOverride": [
          "http",
          "tls"
        ]
      }
    },
    {
      "tag": "http-in",
      "port": 10809,
      "protocol": "http",
      "settings": {
        "userLevel": 8
      }
    }
  ],
  "outbounds": [
    {
      "tag": "bridge-out",
      "protocol": "shadowsocks",
      "settings": {
        "servers": [
          {
            "address": "$vps_ip",
            "port": 443,
            "method": "aes-128-gcm",
            "password": "$password",
            "level": 8,
            "ota": false
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "security": "tls",
        "tlsSettings": {
          "serverName": "$domain",
          "allowInsecure": true,
          "alpn": ["h2", "http/1.1"]
        },
        "wsSettings": {
          "path": "/ss-ws",
          "headers": {
            "Host": "$domain"
          }
        }
      },
      "mux": {
        "enabled": true,
        "concurrency": 8
      }
    },
    {
      "tag": "direct",
      "protocol": "freedom",
      "settings": {}
    },
    {
      "tag": "block",
      "protocol": "blackhole",
      "settings": {}
    }
  ],
  "routing": {
    "domainStrategy": "AsIs",
    "rules": [
      {
        "type": "field",
        "domain": [
          "$domain"
        ],
        "outboundTag": "bridge-out"
      },
      {
        "type": "field",
        "ip": [
          "geoip:private"
        ],
        "outboundTag": "direct"
      }
    ]
  }
}
EOFCONFIG

    echo -e "${GREEN}[✓] HTTP Custom config generated${NC}"
}

# Generate Complete Bridge Package
generate_bridge_package() {
    local user=$1
    local domain=$2
    local vps_ip=$3
    local password=$4
    local ssh_port=${5:-22}
    
    # Create user directory
    local user_dir="$PAYLOAD_DIR/$user"
    mkdir -p "$user_dir"
    
    echo -e "${CYAN}[⟳] Generating complete bridge package for $user...${NC}"
    
    # Generate SSH proxy
    generate_ssh_proxy_payload "$user" "$domain" "$ssh_port" "10809"
    
    # Generate HTTP custom
    generate_http_custom_payload "$user" "$domain" "$vps_ip" "$password"
    
    # Generate documentation
    cat > "$user_dir/README.txt" <<EOFDOC
ZILLA FREE INTERNET BRIDGE - $user
═══════════════════════════════════════════════════════════

Setup Instructions:
───────────────────

1. SSH Proxy Method (Recommended):
   - Run: bash ${user}_ssh_proxy.sh
   - Wait for tunnel to establish
   - Configure your app to use: 127.0.0.1:10809 (HTTP) or 127.0.0.1:10808 (SOCKS)

2. HTTP Custom Method:
   - Import ${user}_http_custom.json into your proxy client
   - Connect to bridge
   - Use application normally

Configuration:
───────────────
Domain: $domain
VPS IP: $vps_ip
Username: $user
SSH Port: $ssh_port
HTTP Port: 10809
SOCKS Port: 10808

Status:
───────
Connection automatically reconnects on failure
Proxy available 24/7

Support:
────────
Telegram: @unfilteredg | @zilla129
EOFDOC

    # Generate installation script
    cat > "$user_dir/install.sh" <<EOFINSTALL
#!/bin/bash
echo "Installing ZILLA Bridge for $user..."
cp ${user}_ssh_proxy.sh /usr/local/bin/zilla-bridge-$user
chmod +x /usr/local/bin/zilla-bridge-$user
echo "Installation complete!"
echo "Run: zilla-bridge-$user to start bridge"
EOFINSTALL

    chmod +x "$user_dir/install.sh"
    
    # Create summary
    echo ""
    echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✓ Bridge Package Generated Successfully${NC}"
    echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}Location: $user_dir${NC}"
    echo -e "${YELLOW}Files:${NC}"
    echo -e "  • ${user}_ssh_proxy.sh (Bridge tunnel)"
    echo -e "  • ${user}_http_custom.json (Proxy config)"
    echo -e "  • README.txt (Instructions)"
    echo -e "  • install.sh (Quick setup)"
    echo ""
}

# Interactive menu
show_payload_menu() {
    while true; do
        clear
        echo -e "${CYAN}╔════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║  ZILLA SSH BRIDGE PAYLOAD GENERATOR        ║${NC}"
        echo -e "${CYAN}╚════════════════════════════════════════════╝${NC}"
        echo ""
        echo -e "${WHITE}1.${NC} Generate SSH Proxy Payload"
        echo -e "${WHITE}2.${NC} Generate HTTP Custom Config"
        echo -e "${WHITE}3.${NC} Generate Complete Bridge Package"
        echo -e "${WHITE}4.${NC} List Generated Payloads"
        echo -e "${WHITE}x.${NC} Exit"
        echo ""
        read -p "Select option: " choice
        
        case $choice in
            1)
                read -p "Username: " user
                read -p "Domain: " domain
                read -p "SSH Port (default 22): " ssh_port
                ssh_port=${ssh_port:-22}
                read -p "Proxy Port (default 10809): " proxy_port
                proxy_port=${proxy_port:-10809}
                generate_ssh_proxy_payload "$user" "$domain" "$ssh_port" "$proxy_port"
                ;;
            2)
                read -p "Username: " user
                read -p "Domain: " domain
                read -p "VPS IP: " vps_ip
                read -s -p "Password: " password
                echo ""
                generate_http_custom_payload "$user" "$domain" "$vps_ip" "$password"
                ;;
            3)
                read -p "Username: " user
                read -p "Domain: " domain
                read -p "VPS IP: " vps_ip
                read -s -p "Password: " password
                echo ""
                read -p "SSH Port (default 22): " ssh_port
                ssh_port=${ssh_port:-22}
                generate_bridge_package "$user" "$domain" "$vps_ip" "$password" "$ssh_port"
                ;;
            4)
                echo -e "${CYAN}Generated Payloads:${NC}"
                ls -la "$PAYLOAD_DIR" 2>/dev/null || echo "No payloads generated yet"
                ;;
            x)
                break
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                ;;
        esac
        
        read -p "Press Enter to continue..."
    done
}

# Run menu
show_payload_menu
