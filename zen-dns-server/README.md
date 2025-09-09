# 🌐 Polyglot DNS Server - 34-TLD Domain System

Complete DNS infrastructure for your public domain registry supporting all 34 TLDs (.zen, .btc, .eth, .sol, .icp, .defi, .nft, .dao, etc.)

## 🎯 What This Does

- **DNS Resolution**: Resolves all 34 TLD domains to your server
- **HTTP Routing**: Proxies HTTP requests to your IC bridge canister  
- **Public Access**: Makes your domain registry work for everyone globally
- **Auto-Restart**: Systemd service ensures 24/7 operation

## 🚀 Quick Deploy

### Option 1: One-Command Deploy (Recommended)
```bash
cd /Polyglot.fi/zen-dns-server
sudo ./deploy.sh
```

### Option 2: Manual Setup
```bash
# Install dependencies
npm install

# Start DNS + HTTP proxy
sudo node dns-server-enhanced.js
```

## 📋 DNS Records Setup

After deploying, configure these DNS records at your domain registrar:

```dns
# Replace 1.2.3.4 with your actual server IP
*.zen      A    1.2.3.4
*.btc      A    1.2.3.4  
*.eth      A    1.2.3.4
*.sol      A    1.2.3.4
*.icp      A    1.2.3.4
*.defi     A    1.2.3.4
*.nft      A    1.2.3.4
*.dao      A    1.2.3.4
*.web3     A    1.2.3.4
*.crypto   A    1.2.3.4
# ... continue for all 34 TLDs
```

## 🏗️ Architecture

```
User types "myproject.zen"
        ↓
DNS Server (Your Server:53) 
        ↓
HTTP Proxy (Your Server:80)
        ↓  
IC Bridge Canister (quypj-maaaa-aaaan-qz6ia-cai)
        ↓
PolyArt Canister (Check domain ownership)
        ↓
Serve content or "Register domain" page
```

## 🎯 Supported TLDs (34 Total)

**Tier 1 - Premium Blockchain:**
- .btc, .eth, .sol, .matic, .arb, .op, .avax, .dot, .atom

**Tier 2 - DeFi/Crypto:** 
- .zen, .icp, .defi, .nft, .dao, .web3, .crypto, .dex, .swap

**Tier 3 - Business:**
- .shop, .store, .app, .game, .ai

**Tier 4 - Creative:**
- .meme, .fun, .cool, .space, .pizza, .coffee, .music, .art, .photo

## 🔧 Configuration

### Environment Variables
```bash
export SERVER_IP=1.2.3.4  # Your public server IP
```

### Key Files
- `dns-server-enhanced.js` - Main DNS + HTTP server
- `deploy.sh` - Automated deployment script  
- `test-dns.js` - Test suite
- `package.json` - Dependencies

## 🧪 Testing

```bash
# Test locally
node test-dns.js

# Test DNS resolution  
dig polyglot.zen @YOUR_SERVER_IP

# Test HTTP proxy
curl -H "Host: polyglot.zen" http://YOUR_SERVER_IP
```

## 📊 Monitoring

```bash
# Check service status
systemctl status polyglot-dns

# View logs
journalctl -u polyglot-dns -f

# Restart service
systemctl restart polyglot-dns
```

## 🔥 Going Live Checklist

- [ ] Deploy server to public VPS (DigitalOcean, AWS, etc.)
- [ ] Get static public IP address
- [ ] Run `sudo ./deploy.sh` 
- [ ] Configure DNS records for all 34 TLDs
- [ ] Test with `dig` and `curl`
- [ ] Monitor logs and performance

## 🌟 Result

Once deployed, **anyone in the world** can:

1. **Register domains** through your marketplace (polyglot.fi/domains)
2. **Access domains** by typing `myproject.zen` in any browser  
3. **Build websites** on their domains via your platform
4. **Own forever** as NFTs on Internet Computer

Your domain registry becomes a **complete decentralized web platform**!

## 💡 Pro Tips

- Use a CDN (Cloudflare) for better global performance
- Monitor DNS query logs for popular domains  
- Set up alerts for service downtime
- Consider load balancing for high traffic

## 🆘 Troubleshooting

**DNS not resolving?**
- Check firewall allows port 53/UDP
- Verify DNS records are propagated (use dig)
- Ensure running as root (required for port 53)

**HTTP not working?**
- Check port 80 is open
- Verify IC bridge canister is accessible
- Check proxy headers in logs

**Service crashes?**
- Check logs: `journalctl -u polyglot-dns -n 50`
- Verify Node.js version (18+ recommended)
- Check memory/disk space

---

🎉 **Your 34-TLD domain registry is ready to serve the world!**
