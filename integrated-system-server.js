#!/usr/bin/env node
// 🏆 INTEGRATED DOMAIN EMPIRE SERVER
// Combines DNS + Gateway + IC-Native routing for 2,033 domains

const express = require('express');
const dns = require('dns2');
const http = require('http');
const https = require('https');
const axios = require('axios');
const fs = require('fs');

// Load system configuration
const CONFIG = JSON.parse(fs.readFileSync('./system-config.json', 'utf8'));

console.log(`🚀 Starting Polyglot Domain Empire Server`);
console.log(`📊 Managing ${CONFIG.total_domains} domains`);
console.log(`🎯 Canister: ${CONFIG.canister_id}`);

// ================================
// ROUTE 1: DNS SERVER (Port 53)
// ================================
const dnsServer = dns.createServer({
  udp: true,
  tcp: true,
  handle: (request, send, rinfo) => {
    const [question] = request.questions;
    const domain = question.name;
    
    console.log(`🔍 DNS Query: ${domain}`);
    
    // Handle our domain portfolio
    if (isDomainInPortfolio(domain)) {
      const response = dns.Packet.createResponseFromRequest(request);
      
      // Route 1: IC-Native Resolution (Preferred)
      if (CONFIG.routing.ic_native.enabled) {
        response.answers.push({
          name: domain,
          type: dns.Packet.TYPE.A,
          class: dns.Packet.CLASS.IN,
          ttl: 300,
          data: '147.75.83.83' // IC boundary node
        });
      }
      
      // Route 2: DNS Bridge (Fallback)
      if (CONFIG.routing.dns_bridge.enabled) {
        response.answers.push({
          name: domain,
          type: dns.Packet.TYPE.CNAME,
          class: dns.Packet.CLASS.IN,
          ttl: 300,
          data: `${CONFIG.canister_id}.icp0.io`
        });
      }
      
      send(response);
      console.log(`✅ Resolved: ${domain} → IC Infrastructure`);
    } else {
      // Forward to upstream DNS
      dns.tcpLookup(question, '8.8.8.8').then(result => {
        send(result);
      }).catch(err => {
        console.log(`❌ DNS Error: ${err.message}`);
        send(dns.Packet.createResponseFromRequest(request));
      });
    }
  }
});

// ================================
// ROUTE 2: GATEWAY SERVER (Port 8080)
// ================================
const app = express();

app.use((req, res, next) => {
  console.log(`🌐 HTTP Request: ${req.get('host')}${req.url}`);
  next();
});

// Handle all portfolio domains
app.use('*', async (req, res) => {
  const hostname = req.get('host');
  const domain = hostname.split(':')[0]; // Remove port if present
  
  if (isDomainInPortfolio(domain)) {
    try {
      // Route to IC canister
      const canisterUrl = `https://${CONFIG.canister_id}.icp0.io${req.originalUrl}`;
      
      console.log(`🚀 Routing ${domain} → ${canisterUrl}`);
      
      const response = await axios.get(canisterUrl, {
        headers: {
          'Host': `${CONFIG.canister_id}.icp0.io`,
          'User-Agent': req.get('User-Agent') || 'Polyglot-Gateway'
        },
        timeout: 10000
      });
      
      // Forward response
      res.set(response.headers);
      res.status(response.status).send(response.data);
      
      console.log(`✅ Successfully served: ${domain}`);
      
    } catch (error) {
      console.log(`❌ Routing error for ${domain}:`, error.message);
      
      // Serve fallback page
      res.status(200).send(`
        <!DOCTYPE html>
        <html>
        <head>
          <title>${domain} - Polyglot Domain Empire</title>
          <style>
            body { font-family: Arial, sans-serif; text-align: center; padding: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }
            .container { max-width: 800px; margin: 0 auto; }
            .logo { font-size: 3em; margin-bottom: 20px; }
            .domain { font-size: 2em; color: #FFD700; margin: 20px 0; }
            .stats { background: rgba(255,255,255,0.1); padding: 20px; border-radius: 10px; margin: 20px 0; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="logo">🏆</div>
            <h1>Welcome to ${domain}</h1>
            <div class="domain">Part of the 2,033 Domain Empire</div>
            <div class="stats">
              <h3>🌐 Revolutionary Domain Portfolio</h3>
              <p>✅ ${CONFIG.total_domains} Premium Domains</p>
              <p>🚀 IC-Native Resolution</p>
              <p>💎 Lifetime Ownership</p>
              <p>🔗 Canister: ${CONFIG.canister_id}</p>
            </div>
            <p>This domain is part of the world's largest blockchain domain portfolio!</p>
          </div>
        </body>
        </html>
      `);
    }
  } else {
    res.status(404).send('Domain not found in portfolio');
  }
});

// ================================
// UTILITY FUNCTIONS
// ================================
function isDomainInPortfolio(domain) {
  // Check against our 2,033 domain portfolio
  const cleanDomain = domain.toLowerCase().replace(/\.$/, '');
  
  // Revolutionary brand TLDs (empty tld means it's a brand TLD)
  const brandTlds = [
    ...CONFIG.domains.revolutionary_brands.automotive,
    ...CONFIG.domains.revolutionary_brands.fashion,
    ...CONFIG.domains.revolutionary_brands.entertainment,
    ...CONFIG.domains.revolutionary_brands.financial,
    ...CONFIG.domains.revolutionary_brands.education
  ];
  
  if (brandTlds.includes(cleanDomain)) return true;
  
  // Traditional format domains (domain.tld)
  const parts = cleanDomain.split('.');
  if (parts.length === 2) {
    const [domain, tld] = parts;
    return CONFIG.domains.traditional_tlds.includes(tld);
  }
  
  // Premium .com domains
  return CONFIG.domains.premium_com.includes(cleanDomain);
}

// ================================
// SERVER STARTUP
// ================================

// Start DNS Server
dnsServer.listen({
  udp: { port: 53, address: '0.0.0.0' },
  tcp: { port: 53, address: '0.0.0.0' }
});

console.log('✅ DNS Server listening on port 53');

// Start Gateway Server  
const httpServer = http.createServer(app);
httpServer.listen(8080, '0.0.0.0', () => {
  console.log('✅ Gateway Server listening on port 8080');
});

// Startup complete
console.log('\n🏆 POLYGLOT DOMAIN EMPIRE ACTIVE!');
console.log(`📊 ${CONFIG.total_domains} domains ready to serve`);
console.log('🚀 IC-Native + DNS Bridge architecture deployed');
console.log('🌐 Universal access enabled for all domains\n');

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n🛑 Shutting down Polyglot Domain Empire...');
  dnsServer.close();
  httpServer.close();
  process.exit(0);
});
