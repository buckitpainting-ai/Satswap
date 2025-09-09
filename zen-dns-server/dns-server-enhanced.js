#!/usr/bin/env node

const dns = require('dns-packet');
const dgram = require('dgram');
const fetch = require('node-fetch');

// 🌐 CONFIGURATION
const DNS_PORT = 53;
const HTTP_PROXY_PORT = 80;
const FALLBACK_DNS = '8.8.8.8';

// Your IC bridge canister - PolyArt has the HTTP routing logic
const IC_BRIDGE_CANISTER = 'vzfue-giaaa-aaaao-a4oya-cai.ic0.app';

// 🎯 ALL 34 SUPPORTED TLDs
const SUPPORTED_TLDS = [
    'zen', 'btc', 'eth', 'sol', 'icp', 'matic', 'arb', 'op', 'avax', 'dot',
    'atom', 'defi', 'nft', 'dao', 'web3', 'crypto', 'dex', 'swap', 'shop', 
    'store', 'app', 'game', 'ai', 'meme', 'fun', 'cool', 'space', 'pizza', 
    'coffee', 'music', 'art', 'photo'
];

// Your server's public IP (replace with actual IP)
const YOUR_SERVER_IP = process.env.SERVER_IP || '1.2.3.4';

console.log(`🚀 Starting Polyglot DNS Server`);
console.log(`📍 Server IP: ${YOUR_SERVER_IP}`);
console.log(`🌐 Supporting ${SUPPORTED_TLDS.length} TLDs: ${SUPPORTED_TLDS.join(', ')}`);

// 🌐 DNS SERVER
const dnsServer = dgram.createSocket('udp4');

dnsServer.on('message', async (msg, rinfo) => {
    try {
        const query = dns.decode(msg);
        const question = query.questions[0];
        const domain = question.name;
        
        console.log(`🔍 DNS Query: ${domain} (${question.type})`);
        
        // Check if this is one of our supported TLD domains
        const supportedTLD = SUPPORTED_TLDS.find(tld => domain.endsWith('.' + tld));
        
        if (supportedTLD && question.type === 'A') {
            console.log(`✅ Supported domain: ${domain} (.${supportedTLD})`);
            
            // Respond with your server IP for all supported domains
            const response = dns.encode({
                type: 'response',
                id: query.id,
                flags: dns.AUTHORITATIVE_ANSWER,
                questions: query.questions,
                answers: [{
                    name: domain,
                    type: 'A',
                    class: 'IN',
                    ttl: 300,
                    data: YOUR_SERVER_IP
                }]
            });
            
            dnsServer.send(response, rinfo.port, rinfo.address);
            console.log(`📤 Responded with IP: ${YOUR_SERVER_IP} for ${domain}`);
            return;
        }
        
        // Forward non-supported domains to fallback DNS
        console.log(`🔄 Forwarding ${domain} to fallback DNS`);
        await forwardDNSQuery(msg, rinfo, query);
        
    } catch (error) {
        console.error('❌ DNS processing error:', error);
    }
});

async function forwardDNSQuery(originalMsg, originalRinfo, originalQuery) {
    const client = dgram.createSocket('udp4');
    
    client.on('message', (response) => {
        // Forward response back to original client
        dnsServer.send(response, originalRinfo.port, originalRinfo.address);
        client.close();
    });
    
    client.on('error', (err) => {
        console.error('🚨 Forward DNS error:', err);
        client.close();
    });
    
    // Send to fallback DNS
    client.send(originalMsg, DNS_PORT, FALLBACK_DNS);
    
    // Timeout after 5 seconds
    setTimeout(() => {
        client.close();
    }, 5000);
}

// 🌐 HTTP PROXY SERVER (Routes HTTP requests to IC)
const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');

const httpServer = express();

// Proxy all requests to IC bridge canister
httpServer.use('*', (req, res, next) => {
    const host = req.get('host') || '';
    console.log(`🌍 HTTP Request: ${host}${req.originalUrl}`);
    
    // Check if this is a supported domain
    const supportedTLD = SUPPORTED_TLDS.find(tld => host.endsWith('.' + tld));
    
    if (supportedTLD) {
        console.log(`🎯 Redirecting ${host} to PolyArt canister`);
        
        // Direct redirect to PolyArt canister with proper Host header
        const targetUrl = `https://${IC_BRIDGE_CANISTER}${req.originalUrl}`;
        
        console.log(`🔄 Redirecting to: ${targetUrl}`);
        res.redirect(302, targetUrl);
    } else {
        console.log(`❌ Unsupported domain: ${host}`);
        res.status(404).send(`
            <html><head><title>Domain Not Supported</title></head>
            <body style="font-family: Arial; text-align: center; padding: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;">
                <h1>🌐 Domain Not Supported</h1>
                <p>The domain <strong>${host}</strong> is not part of the Polyglot Domain System.</p>
                <p>Supported TLDs: ${SUPPORTED_TLDS.map(tld => '.' + tld).join(', ')}</p>
                <a href="https://polyglot.fi/domains" style="color: #FFD700; text-decoration: none;">
                    🚀 Register Your Domain Now
                </a>
            </body></html>
        `);
    }
});

// 🚀 START SERVERS
dnsServer.bind(DNS_PORT, () => {
    console.log(`🌐 DNS Server running on port ${DNS_PORT}`);
    console.log(`📡 Resolving all *.{${SUPPORTED_TLDS.join(',')}} domains to ${YOUR_SERVER_IP}`);
});

httpServer.listen(HTTP_PROXY_PORT, '0.0.0.0', () => {
    console.log(`🌍 HTTP Proxy Server running on 0.0.0.0:${HTTP_PROXY_PORT} (GLOBALLY ACCESSIBLE)`);
    console.log(`🔄 Proxying all supported domains to ${IC_BRIDGE_CANISTER}`);
});

// 🎯 GRACEFUL SHUTDOWN
process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down Polyglot DNS Server...');
    dnsServer.close();
    process.exit(0);
});

console.log(`
🎉 POLYGLOT DNS SERVER READY!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🌐 DNS Server: Port ${DNS_PORT}
🌍 HTTP Proxy: Port ${HTTP_PROXY_PORT}  
📡 Bridge Canister: ${IC_BRIDGE_CANISTER}
🎯 Supported TLDs: ${SUPPORTED_TLDS.length} domains
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
`);
