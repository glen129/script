#!/bin/bash

# ========================================================
# ZILLA FREE INTERNET BRIDGE SYSTEM
# Motto: "I Believe Free Internet is Mandatory"
# Developer: Zilla (@unfilteredg | @zilla129)
# ========================================================

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

# Animated Banner Function
show_zilla_banner() {
    clear
    echo -e "${CYAN}"; echo ""
    for i in {1..3}; do
        echo -e "  ╔═══════════════════════════════════════════════════════════╗"
        sleep 0.1
    done
    
    echo -e "${WHITE}  ║                                                           ║${NC}"
    echo -e "${MAGENTA}  ║        ███████╗██╗██╗     ██╗      █████╗              ║${NC}"
    echo -e "${MAGENTA}  ║        ╚════██║██║██║     ██║     ██╔══██╗             ║${NC}"
    echo -e "${MAGENTA}  ║            ██╔╝██║██║     ██║     ███████║             ║${NC}"
    echo -e "${MAGENTA}  ║           ██╔╝ ██║██║     ██║     ██╔══██║             ║${NC}"
    echo -e "${MAGENTA}  ║          ███████╗██║███████╗███████╗██║  ██║             ║${NC}"
    echo -e "${MAGENTA}  ║          ╚══════╝╚═╝╚══════╝╚══════╝╚═╝  ╚═╝             ║${NC}"
    echo -e "${WHITE}  ║                                                           ║${NC}"
    echo -e "${CYAN}  ║   FREE INTERNET BRIDGE - Unlimited Access Anywhere        ║${NC}"
    echo -e "${GREEN}  ║   🔓 Free Internet is Mandatory 🔓                         ║${NC}"
    echo -e "${WHITE}  ║                                                           ║${NC}"
    echo -e "${YELLOW}  ║   Developer: Zilla (@unfilteredg | @zilla129)            ║${NC}"
    echo -e "${YELLOW}  ║   Telegram: t.me/unfilteredg                             ║${NC}"
    echo -e "${WHITE}  ║                                                           ║${NC}"
    
    echo -e "${CYAN}  ╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Modern status indicator
show_status() {
    local status=$1
    local message=$2
    
    case $status in
        "success")
            echo -e "${GREEN}[✓]${NC} ${message}"
            ;;
        "error")
            echo -e "${RED}[✗]${NC} ${message}"
            ;;
        "info")
            echo -e "${BLUE}[ℹ]${NC} ${message}"
            ;;
        "warning")
            echo -e "${YELLOW}[!]${NC} ${message}"
            ;;
        "loading")
            echo -e "${CYAN}[⟳]${NC} ${message}"
            ;;
    esac
}

# Animated loading bar
show_progress() {
    local current=$1
    local total=$2
    local width=30
    local percentage=$((current * 100 / total))
    local completed=$((percentage * width / 100))
    
    printf "\r${CYAN}["
    printf "%${completed}s" | tr ' ' '█'
    printf "%$((width - completed))s" | tr ' ' '░'
    printf "] ${percentage}%${NC}"
}

# Export functions for use in other scripts
export -f show_zilla_banner
export -f show_status
export -f show_progress
