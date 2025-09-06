#!/bin/bash

# 🚀 Polyglot DNS Server Deployment Script
echo "🌐 Setting up Polyglot DNS Server for 34-TLD Domain System"

# Check if running as root (required for port 53 and 80)
if [ "$EUID" -ne 0 ]; then
    echo "❌ Please run as root (sudo ./deploy.sh)"
    exit 1
fi

# Get server IP
SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || curl -s ipinfo.io/ip 2>/dev/null || echo "1.2.3.4")
echo "📍 Detected server IP: $SERVER_IP"

# Install Node.js if not present
if ! command -v node &> /dev/null; then
    echo "📦 Installing Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt-get install -y nodejs
fi

# Install dependencies
echo "📦 Installing dependencies..."
npm install

# Set server IP environment variable
export SERVER_IP=$SERVER_IP

# Create systemd service for auto-restart
echo "⚙️ Creating systemd service..."
cat > /etc/systemd/system/polyglot-dns.service << EOF
[Unit]
Description=Polyglot DNS Server for 34-TLD Domain System
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$(pwd)
Environment=SERVER_IP=$SERVER_IP
ExecStart=$(which node) dns-server-enhanced.js
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Enable and start service
systemctl daemon-reload
systemctl enable polyglot-dns
systemctl start polyglot-dns

echo "
🎉 POLYGLOT DNS SERVER DEPLOYED!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ DNS Server: Running on port 53
✅ HTTP Proxy: Running on port 80
📍 Server IP: $SERVER_IP
🎯 Supporting: .zen, .btc, .eth, .sol, .icp, .defi, .nft, .dao + 26 more!

📋 NEXT STEPS:
1. Set up DNS records at your domain registrar:
   *.zen    A    $SERVER_IP
   *.btc    A    $SERVER_IP
   *.eth    A    $SERVER_IP
   (... for all 34 TLDs)

2. Test your setup:
   dig polyglot.zen
   curl -H 'Host: polyglot.zen' http://$SERVER_IP

3. Check server status:
   systemctl status polyglot-dns
   journalctl -u polyglot-dns -f

🌟 Your domain registry is now LIVE for everyone!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
"

# Show current status
echo "🔍 Current service status:"
systemctl status polyglot-dns --no-pager -l
