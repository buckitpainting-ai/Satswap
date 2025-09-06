#!/bin/bash

# 🚀 ZERO-DEPENDENCY DEPLOYMENT SCRIPT
# Deploy the revolutionary IC-direct DNS system

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m' 
RED='\033[0;31m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

echo -e "${PURPLE}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 ZERO-DEPENDENCY DOMAIN SYSTEM DEPLOYMENT v3.0"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${NC}"

# Function to show system info
show_system_info() {
    echo -e "${BLUE}🌐 REVOLUTIONARY ARCHITECTURE${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ Direct Internet Computer integration"
    echo "✅ Zero external server dependencies" 
    echo "✅ Global IC boundary node routing"
    echo "✅ 956 domains across 32 TLDs ready"
    echo "✅ Works in ANY browser without extensions"
    echo ""
}

# Function to deploy IC-direct DNS
deploy_ic_direct() {
    echo -e "${GREEN}🌐 Deploying IC-Direct DNS Server...${NC}"
    
    # Stop any existing DNS servers
    echo "🛑 Stopping existing DNS services..."
    pkill -f "dns-server" 2>/dev/null || true
    sleep 3
    
    # Check if we have root access for port 53
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}❌ Root access required for DNS port 53${NC}"
        echo "Please run with: sudo $0 $1"
        exit 1
    fi
    
    cd /Polyglot.fi/zen-dns-server
    
    # Start IC-direct DNS server
    echo "🚀 Starting IC-direct DNS server..."
    nohup node dns-server-ic-direct.js > ic-direct-dns.log 2>&1 &
    DNS_PID=$!
    
    # Wait for startup
    sleep 3
    
    # Verify it's running
    if kill -0 $DNS_PID 2>/dev/null; then
        echo -e "✅ IC-Direct DNS server started (PID: ${GREEN}$DNS_PID${NC})"
        echo "📄 Logs: /Polyglot.fi/zen-dns-server/ic-direct-dns.log"
    else
        echo -e "${RED}❌ Failed to start IC-direct DNS server${NC}"
        exit 1
    fi
}

# Function to test the system
test_system() {
    echo -e "${YELLOW}🧪 Testing IC-Direct DNS System...${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Test DNS resolution
    echo "🔍 Testing DNS resolution for polyglot.btc..."
    RESULT=$(dig @localhost polyglot.btc +short 2>/dev/null | head -1)
    
    if [ -n "$RESULT" ]; then
        echo -e "✅ DNS Resolution: polyglot.btc → ${GREEN}$RESULT${NC}"
        
        # Check if it's pointing to IC
        if [[ "$RESULT" == "147.75.83.83" ]]; then
            echo -e "🌐 ${GREEN}SUCCESS: Pointing directly to Internet Computer!${NC}"
        else
            echo -e "⚠️ ${YELLOW}Warning: Not pointing to primary IC gateway${NC}"
        fi
    else
        echo -e "${RED}❌ DNS resolution test failed${NC}"
    fi
    
    # Test multiple domains
    echo ""
    echo "🎯 Testing multiple Polyglot domains:"
    for domain in "zenswap.btc" "soul.zen" "polyart.btc"; do
        RESULT=$(dig @localhost $domain +short 2>/dev/null | head -1)
        if [ -n "$RESULT" ]; then
            echo -e "  ✅ $domain → ${GREEN}$RESULT${NC}"
        else
            echo -e "  ❌ $domain → ${RED}FAILED${NC}"
        fi
        sleep 0.5
    done
    
    echo ""
}

# Function to show user instructions
show_user_guide() {
    echo -e "${BLUE}👥 USER ACCESS INSTRUCTIONS${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "To access Polyglot domains, users need to:"
    echo ""
    echo -e "${GREEN}1. Configure DNS Settings:${NC}"
    echo "   Primary DNS: $(curl -s ifconfig.me 2>/dev/null || echo 'YOUR.SERVER.IP')"
    echo "   Secondary DNS: 8.8.8.8"
    echo ""
    echo -e "${GREEN}2. Access domains directly:${NC}"
    echo "   🌐 polyglot.btc  (Main platform)"
    echo "   🌐 zenswap.btc   (DEX trading)"
    echo "   🌐 soul.zen      (Wellness hub)"
    echo "   🌐 polyart.btc   (NFT marketplace)"
    echo ""
    echo -e "${GREEN}3. Works on ANY device:${NC}"
    echo "   ✅ Windows, Mac, Linux computers"
    echo "   ✅ iPhone, Android phones"
    echo "   ✅ Smart TVs, tablets, routers"
    echo "   ✅ All browsers: Chrome, Firefox, Safari, Edge"
    echo ""
    echo -e "${YELLOW}📖 Full setup guide: /Polyglot.fi/domain-access-guide.html${NC}"
    echo ""
}

# Function to show system status
show_status() {
    echo -e "${BLUE}📊 SYSTEM STATUS${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Check DNS server
    DNS_PID=$(pgrep -f "dns-server-ic-direct" 2>/dev/null || echo "")
    if [ -n "$DNS_PID" ]; then
        echo -e "🌐 IC-Direct DNS: ${GREEN}RUNNING${NC} (PID: $DNS_PID)"
    else
        echo -e "🌐 IC-Direct DNS: ${RED}STOPPED${NC}"
    fi
    
    # Check port 53
    PORT_53=$(netstat -tlnp 2>/dev/null | grep ":53 " | head -1 || echo "")
    if [ -n "$PORT_53" ]; then
        echo -e "📡 Port 53: ${GREEN}ACTIVE${NC}"
    else
        echo -e "📡 Port 53: ${RED}INACTIVE${NC}"
    fi
    
    # Show IC gateway status
    echo -e "🌐 IC Gateway: ${GREEN}147.75.83.83${NC} (Primary)"
    echo -e "🎯 PolyArt Canister: ${GREEN}vzfue-giaaa-aaaao-a4oya-cai${NC}"
    echo -e "📈 Domain Portfolio: ${GREEN}956 domains${NC} across ${GREEN}32 TLDs${NC}"
    
    echo ""
}

# Function to monitor logs
monitor_logs() {
    echo -e "${YELLOW}📄 MONITORING DNS SERVER LOGS${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Press Ctrl+C to exit monitoring"
    echo ""
    
    if [ -f "/Polyglot.fi/zen-dns-server/ic-direct-dns.log" ]; then
        tail -f /Polyglot.fi/zen-dns-server/ic-direct-dns.log
    else
        echo "Log file not found. Is the DNS server running?"
    fi
}

# Function to stop all services
stop_all() {
    echo -e "${RED}🛑 Stopping all services...${NC}"
    pkill -f "dns-server" 2>/dev/null || true
    sleep 2
    echo "✅ All services stopped"
}

# Function to show help
show_help() {
    echo -e "${BLUE}🚀 ZERO-DEPENDENCY DEPLOYMENT COMMANDS${NC}"
    echo ""
    echo "Usage: $0 <command>"
    echo ""
    echo "Commands:"
    echo -e "  ${GREEN}deploy${NC}        - Deploy IC-direct DNS system"
    echo -e "  ${YELLOW}status${NC}        - Show current system status"
    echo -e "  ${BLUE}test${NC}          - Test DNS resolution"
    echo -e "  ${YELLOW}guide${NC}         - Show user access instructions"
    echo -e "  ${PURPLE}monitor${NC}       - Monitor DNS server logs"
    echo -e "  ${RED}stop${NC}          - Stop all services"
    echo -e "  ${BLUE}info${NC}          - Show system architecture info"
    echo ""
    echo "Examples:"
    echo "  sudo $0 deploy    # Deploy the system"
    echo "  $0 status         # Check if running"
    echo "  $0 test           # Test DNS resolution"
    echo "  $0 guide          # Show user setup guide"
    echo ""
}

# Main command handler
case "$1" in
    "deploy")
        show_system_info
        deploy_ic_direct
        echo ""
        test_system
        echo ""
        show_user_guide
        ;;
    "status")
        show_status
        ;;
    "test")
        test_system
        ;;
    "guide")
        show_user_guide
        ;;
    "monitor")
        monitor_logs
        ;;
    "stop")
        stop_all
        ;;
    "info")
        show_system_info
        ;;
    *)
        show_help
        exit 1
        ;;
esac

echo -e "${GREEN}✅ Operation completed successfully!${NC}"
