#!/bin/bash

# 🚀 POLYGLOT DOMAIN SYSTEM - OPTIMIZATION DEPLOYMENT SCRIPT
# This script helps manage and deploy optimized versions of the revolutionary domain system

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m' 
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🚀 POLYGLOT DOMAIN SYSTEM OPTIMIZER v2.0"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${NC}"

# Function to display current system status
show_status() {
    echo -e "${YELLOW}📊 CURRENT SYSTEM STATUS${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Check DNS server status
    DNS_PID=$(pgrep -f "dns-server" || echo "")
    if [ -n "$DNS_PID" ]; then
        echo -e "🌐 DNS Server: ${GREEN}RUNNING${NC} (PID: $DNS_PID)"
    else
        echo -e "🌐 DNS Server: ${RED}STOPPED${NC}"
    fi
    
    # Check gateway status
    GATEWAY_PID=$(pgrep -f "server\.js" || echo "")
    if [ -n "$GATEWAY_PID" ]; then
        echo -e "🌍 Gateway: ${GREEN}RUNNING${NC} (PID: $GATEWAY_PID)"
    else
        echo -e "🌍 Gateway: ${RED}STOPPED${NC}"
    fi
    
    # Check ports
    echo "🔍 Port Status:"
    netstat -tlnp 2>/dev/null | grep -E "(53|8080)" | while read line; do
        echo "  $line"
    done || echo "  No ports 53/8080 in use"
    
    echo ""
}

# Function to start optimized DNS server
start_optimized_dns() {
    echo -e "${GREEN}🚀 Starting OPTIMIZED DNS Server...${NC}"
    
    # Stop existing DNS server
    pkill -f "dns-server" 2>/dev/null || true
    sleep 2
    
    # Start optimized version
    cd /Polyglot.fi/zen-dns-server
    nohup node dns-server-optimized.js > dns-optimized.log 2>&1 &
    echo "✅ Optimized DNS server started with PID: $!"
    echo "📄 Logs: /Polyglot.fi/zen-dns-server/dns-optimized.log"
}

# Function to start optimized gateway
start_optimized_gateway() {
    echo -e "${GREEN}🌍 Starting OPTIMIZED Gateway...${NC}"
    
    # Stop existing gateway
    pkill -f "zen-domain-gateway" 2>/dev/null || true
    sleep 2
    
    # Install dependencies if needed
    cd /Polyglot.fi/zen-domain-gateway
    if [ ! -d "node_modules" ]; then
        echo "📦 Installing dependencies..."
        npm install --no-audit --no-fund
    fi
    
    # Start optimized gateway
    nohup node server-optimized.js > gateway-optimized.log 2>&1 &
    echo "✅ Optimized gateway started with PID: $!"
    echo "📄 Logs: /Polyglot.fi/zen-domain-gateway/gateway-optimized.log"
}

# Function to start original servers (fallback)
start_original_servers() {
    echo -e "${YELLOW}🔄 Starting ORIGINAL servers (fallback)...${NC}"
    
    # Stop any running servers
    pkill -f "dns-server" 2>/dev/null || true
    pkill -f "zen-domain-gateway" 2>/dev/null || true
    sleep 2
    
    # Start original DNS server
    cd /Polyglot.fi/zen-dns-server
    nohup node dns-server-enhanced.js > dns-original.log 2>&1 &
    echo "✅ Original DNS server started"
    
    # Start original gateway
    cd /Polyglot.fi/zen-domain-gateway
    nohup node server.js > gateway-original.log 2>&1 &
    echo "✅ Original gateway started"
}

# Function to perform system health check
health_check() {
    echo -e "${BLUE}🏥 SYSTEM HEALTH CHECK${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Test DNS resolution
    echo "🔍 Testing DNS resolution..."
    if dig @localhost polyglot.btc +short | grep -q "208.74.42.60"; then
        echo -e "✅ DNS resolution: ${GREEN}WORKING${NC}"
    else
        echo -e "❌ DNS resolution: ${RED}FAILED${NC}"
    fi
    
    # Test gateway health endpoint
    echo "🌍 Testing gateway health..."
    if curl -s http://localhost:8080/health >/dev/null 2>&1; then
        echo -e "✅ Gateway health: ${GREEN}WORKING${NC}"
        
        # Get performance metrics
        echo "📊 Performance Metrics:"
        curl -s http://localhost:8080/health | jq -r '
            "  • Uptime: " + (.uptime | tostring) + "s",
            "  • Total Queries: " + (.performance.totalQueries | tostring),
            "  • QPS: " + (.performance.qps | tostring),
            "  • Cache Hit Rate: " + (.performance.cacheHitRate | tostring) + "%",
            "  • Avg Response: " + (.performance.avgResponseTime | tostring) + "ms"
        ' 2>/dev/null || echo "  (Metrics not available)"
    else
        echo -e "❌ Gateway health: ${RED}FAILED${NC}"
    fi
    
    echo ""
}

# Function to show performance comparison
performance_test() {
    echo -e "${BLUE}⚡ PERFORMANCE TEST${NC}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Test DNS response time
    echo "🔍 DNS Performance Test (10 queries):"
    for i in {1..10}; do
        TIME=$(dig @localhost test$i.btc +noall +stats | grep "Query time:" | awk '{print $4}')
        echo "  Query $i: ${TIME}ms"
        sleep 0.1
    done
    
    # Test gateway response time
    echo ""
    echo "🌍 Gateway Performance Test (5 requests):"
    for i in {1..5}; do
        TIME=$(curl -o /dev/null -s -w "%{time_total}" http://localhost:8080/health)
        echo "  Request $i: ${TIME}s"
        sleep 0.1
    done
    
    echo ""
}

# Function to stop all servers
stop_all() {
    echo -e "${RED}🛑 Stopping all domain system servers...${NC}"
    pkill -f "dns-server" 2>/dev/null || true
    pkill -f "zen-domain-gateway" 2>/dev/null || true
    sleep 2
    echo "✅ All servers stopped"
}

# Main menu
case "$1" in
    "status")
        show_status
        ;;
    "start")
        echo -e "${GREEN}🚀 Starting OPTIMIZED domain system...${NC}"
        start_optimized_dns
        sleep 3
        start_optimized_gateway
        sleep 2
        show_status
        ;;
    "start-original")
        echo -e "${YELLOW}🔄 Starting ORIGINAL domain system...${NC}"
        start_original_servers
        sleep 2
        show_status
        ;;
    "stop")
        stop_all
        ;;
    "restart")
        stop_all
        sleep 2
        start_optimized_dns
        sleep 3
        start_optimized_gateway
        sleep 2
        show_status
        ;;
    "health")
        health_check
        ;;
    "test")
        performance_test
        ;;
    "monitor")
        echo -e "${BLUE}📊 MONITORING MODE (Press Ctrl+C to exit)${NC}"
        while true; do
            clear
            show_status
            health_check
            sleep 10
        done
        ;;
    *)
        echo -e "${BLUE}🚀 POLYGLOT DOMAIN SYSTEM OPTIMIZER${NC}"
        echo ""
        echo "Usage: $0 <command>"
        echo ""
        echo "Commands:"
        echo -e "  ${GREEN}start${NC}          - Start optimized domain system"
        echo -e "  ${YELLOW}start-original${NC} - Start original domain system (fallback)"
        echo -e "  ${RED}stop${NC}           - Stop all domain system servers"
        echo -e "  ${BLUE}restart${NC}        - Restart optimized domain system"
        echo -e "  ${YELLOW}status${NC}         - Show current system status"
        echo -e "  ${BLUE}health${NC}         - Run comprehensive health check"
        echo -e "  ${GREEN}test${NC}           - Run performance tests"
        echo -e "  ${BLUE}monitor${NC}        - Continuous monitoring mode"
        echo ""
        echo "Examples:"
        echo "  $0 start     # Start optimized system"
        echo "  $0 health    # Check system health"
        echo "  $0 test      # Run performance tests"
        echo "  $0 monitor   # Continuous monitoring"
        echo ""
        exit 1
        ;;
esac

echo -e "${GREEN}✅ Operation completed successfully!${NC}"
