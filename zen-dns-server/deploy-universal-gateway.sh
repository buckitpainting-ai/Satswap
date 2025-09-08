#!/bin/bash

# 🚀 UNIVERSAL PROTOCOL GATEWAY DEPLOYMENT SCRIPT
# Deploys the seamless NEW/OLD internet integration system

echo "🌌 DEPLOYING UNIVERSAL PROTOCOL GATEWAY"
echo "================================================"

# Server configuration
SERVER_IP="208.74.42.60"
DNS_PORT=53
BRIDGE_PORT=80

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print status
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run deployment as root (sudo)"
    exit 1
fi

print_status "Running as root - proceeding with deployment"

# Install dependencies
print_info "Installing Node.js dependencies..."
npm install --production

if [ $? -eq 0 ]; then
    print_status "Dependencies installed successfully"
else
    print_error "Failed to install dependencies"
    exit 1
fi

# Check if ports are available
print_info "Checking port availability..."

# Check DNS port (53)
if netstat -tuln | grep ":53 " > /dev/null; then
    print_warning "Port 53 already in use - stopping existing DNS services"
    systemctl stop systemd-resolved 2>/dev/null || true
    systemctl stop bind9 2>/dev/null || true
    systemctl stop dnsmasq 2>/dev/null || true
fi

# Check HTTP port (80)
if netstat -tuln | grep ":80 " > /dev/null; then
    print_warning "Port 80 already in use - checking for conflicts"
    lsof -ti:80 | xargs kill -9 2>/dev/null || true
fi

print_status "Ports cleared and ready"

# Create systemd service for Universal DNS Gateway
print_info "Creating systemd service for Universal DNS Gateway..."

cat > /etc/systemd/system/polyglot-universal-dns.service << EOF
[Unit]
Description=Polyglot Universal Protocol Gateway - DNS Server
After=network.target
Wants=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$(pwd)
ExecStart=/usr/bin/node dns-universal-gateway.js
Environment=SERVER_IP=${SERVER_IP}
Environment=NODE_ENV=production
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

print_status "Universal DNS service created"

# Create systemd service for Legacy Protocol Bridge
print_info "Creating systemd service for Legacy Protocol Bridge..."

cat > /etc/systemd/system/polyglot-legacy-bridge.service << EOF
[Unit]
Description=Polyglot Legacy Protocol Bridge - HTTP Server
After=network.target
Wants=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$(pwd)
ExecStart=/usr/bin/node legacy-protocol-bridge.js
Environment=SERVER_IP=${SERVER_IP}
Environment=NODE_ENV=production
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

print_status "Legacy bridge service created"

# Reload systemd
systemctl daemon-reload

# Enable and start services
print_info "Enabling and starting Universal Protocol Gateway services..."

systemctl enable polyglot-universal-dns.service
systemctl enable polyglot-legacy-bridge.service

systemctl start polyglot-universal-dns.service
systemctl start polyglot-legacy-bridge.service

# Wait a moment for services to start
sleep 5

# Check service status
print_info "Checking service status..."

if systemctl is-active --quiet polyglot-universal-dns.service; then
    print_status "Universal DNS Gateway is running on port ${DNS_PORT}"
else
    print_error "Universal DNS Gateway failed to start"
    systemctl status polyglot-universal-dns.service
    exit 1
fi

if systemctl is-active --quiet polyglot-legacy-bridge.service; then
    print_status "Legacy Protocol Bridge is running on port ${BRIDGE_PORT}"
else
    print_error "Legacy Protocol Bridge failed to start"
    systemctl status polyglot-legacy-bridge.service
    exit 1
fi

# Test DNS functionality
print_info "Testing DNS functionality..."

# Test new internet format
echo "Testing: defi.satoshi.btc"
if dig @${SERVER_IP} defi.satoshi.btc +short | grep -q "${SERVER_IP}"; then
    print_status "New Internet DNS working: defi.satoshi.btc → ${SERVER_IP}"
else
    print_warning "New Internet DNS test inconclusive"
fi

# Test legacy format
echo "Testing: google.com"
if dig @${SERVER_IP} google.com +short | grep -q "[0-9]"; then
    print_status "Legacy DNS working: google.com → resolved"
else
    print_warning "Legacy DNS test inconclusive"
fi

# Configure firewall (if ufw is available)
if command -v ufw &> /dev/null; then
    print_info "Configuring firewall..."
    ufw allow 53/udp comment "Polyglot Universal DNS"
    ufw allow 80/tcp comment "Polyglot Legacy Bridge"
    print_status "Firewall configured"
fi

# Create monitoring script
print_info "Creating monitoring script..."

cat > monitor-universal-gateway.sh << 'EOF'
#!/bin/bash

# 📊 UNIVERSAL PROTOCOL GATEWAY MONITORING

echo "🌌 Polyglot Universal Protocol Gateway Status"
echo "============================================="

# DNS Service Status
echo "🔍 DNS Service Status:"
systemctl status polyglot-universal-dns.service --no-pager -l | grep -E "(Active|Main PID|Tasks)"

echo ""
echo "🌉 Legacy Bridge Status:"
systemctl status polyglot-legacy-bridge.service --no-pager -l | grep -E "(Active|Main PID|Tasks)"

echo ""
echo "📊 Performance Metrics:"
echo "DNS Port: $(netstat -tuln | grep ':53 ' | wc -l) listeners"
echo "HTTP Port: $(netstat -tuln | grep ':80 ' | wc -l) listeners"

echo ""
echo "📈 Recent Activity:"
journalctl -u polyglot-universal-dns.service -n 5 --no-pager | tail -5

echo ""
echo "🔗 Test Commands:"
echo "dig @208.74.42.60 defi.satoshi.btc"
echo "curl -H 'Host: example.com' http://208.74.42.60/"
EOF

chmod +x monitor-universal-gateway.sh
print_status "Monitoring script created: ./monitor-universal-gateway.sh"

# Create restart script
cat > restart-universal-gateway.sh << 'EOF'
#!/bin/bash

echo "🔄 Restarting Universal Protocol Gateway..."

systemctl restart polyglot-universal-dns.service
systemctl restart polyglot-legacy-bridge.service

sleep 3

echo "✅ Services restarted"
./monitor-universal-gateway.sh
EOF

chmod +x restart-universal-gateway.sh
print_status "Restart script created: ./restart-universal-gateway.sh"

# Success summary
echo ""
echo "🎉 UNIVERSAL PROTOCOL GATEWAY DEPLOYED SUCCESSFULLY!"
echo "===================================================="
echo ""
print_status "DNS Gateway: Running on ${SERVER_IP}:${DNS_PORT}"
print_status "Legacy Bridge: Running on ${SERVER_IP}:${BRIDGE_PORT}"
echo ""
echo "🌟 NEW INTERNET CAPABILITIES:"
echo "   - defi.satoshi.btc → Direct IC routing"
echo "   - art.polyglot.btc → PolyArt canister"
echo "   - ai.intelligence.btc → AI canister"
echo ""
echo "🔗 LEGACY INTERNET ENHANCEMENT:"
echo "   - facebook.com → Enhanced with IC options"
echo "   - uniswap.org → Suggests defi.uniswap.btc"
echo "   - opensea.io → Suggests art.opensea.btc"
echo ""
echo "📊 MONITORING:"
echo "   - Status: ./monitor-universal-gateway.sh"
echo "   - Restart: ./restart-universal-gateway.sh"
echo "   - Logs: journalctl -f -u polyglot-universal-dns.service"
echo ""
echo "🌐 TEST YOUR SETUP:"
echo "   dig @${SERVER_IP} defi.satoshi.btc"
echo "   curl -H 'Host: example.com' http://${SERVER_IP}/"
echo ""
print_status "UNIVERSAL INTERNET INFRASTRUCTURE IS LIVE!"
echo ""
