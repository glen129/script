#!/bin/bash
# =========================================
# Add to m-system.sh or main menu
# Free Internet Bridge Integration
# =========================================

# Add this option to your main menu:

show_free_internet_menu() {
    while true; do
        clear
        echo -e "\e[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\e[0m"
        echo -e "\E[0;41;36m   Free Internet Bridge Manager     \E[0m"
        echo -e "\e[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\e[0m"
        echo ""
        echo -e "\e[1;36m 1 \e[0m: Manage Free Internet Hosts"
        echo -e "\e[1;36m 2 \e[0m: Configure HTTP Custom Bridge"
        echo -e "\e[1;36m 3 \e[0m: Generate User Configuration"
        echo -e "\e[1;36m 4 \e[0m: Monitor Free Internet Usage"
        echo -e "\e[1;36m 5 \e[0m: View Free Internet Statistics"
        echo -e "\e[1;36m 6 \e[0m: Configure Squid Proxy"
        echo -e "\e[1;36m 7 \e[0m: Restart All Services"
        echo -e "\e[1;36m 8 \e[0m: View Configuration Files"
        echo -e "\e[1;36m x \e[0m: Back to Main Menu"
        echo -e "\e[1;33m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\e[0m"
        echo ""
        read -p " Select option : " opt
        echo ""
        case $opt in
            1) 
                clear
                free-internet-bridge
                ;;
            2)
                clear
                echo "Configuring HTTP Custom Bridge..."
                sleep 1
                ;;
            3)
                clear
                bash /usr/local/bin/gen-free-internet-config
                ;;
            4)
                clear
                echo "Monitoring Free Internet Usage..."
                tail -100 /var/log/free-internet-bridge.log
                read -n 1 -s -r -p "Press any key to continue"
                ;;
            5)
                clear
                echo "Free Internet Statistics:"
                echo ""
                echo "Total Hosts Configured: $(wc -l < /etc/free-internet-hosts.conf 2>/dev/null || echo 0)"
                echo "Active Connections: $(netstat -an 2>/dev/null | grep ESTABLISHED | wc -l)"
                echo "Squid Cache Status: $(systemctl is-active squid 2>/dev/null || echo 'Inactive')"
                echo ""
                read -n 1 -s -r -p "Press any key to continue"
                ;;
            6)
                clear
                echo "Restarting Squid Proxy..."
                systemctl restart squid
                sleep 2
                echo "Squid restarted successfully"
                sleep 2
                ;;
            7)
                clear
                echo "Restarting all services..."
                systemctl restart squid
                systemctl restart nginx
                systemctl restart dnsmasq
                echo "All services restarted"
                sleep 2
                ;;
            8)
                clear
                echo "Configuration Files:"
                echo ""
                echo "1. Free Internet Hosts:"
                head -5 /etc/free-internet-hosts.conf
                echo ""
                echo "2. Squid ACL:"
                head -5 /etc/squid/acl/free-internet-hosts.acl
                echo ""
                read -n 1 -s -r -p "Press any key to continue"
                ;;
            x) break ;;
            *) echo "Invalid option"; sleep 1 ;;
        esac
    done
}

# Call the menu
show_free_internet_menu
