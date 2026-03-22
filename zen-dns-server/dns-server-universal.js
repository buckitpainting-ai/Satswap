#!/usr/bin/env node

/**
 * 🌍 TRULY UNIVERSAL DNS SERVER - QUERIES CANISTER FOR ANY TLD
 * Revolutionary DNS server that works with ANY domain by querying PolyArt canister directly
 * Supports: .com, .org, .btc, .eth, .anytld - everything your canister supports!
 * 
 * Date: September 28, 2025
 * Purpose: Enable universal domain resolution for your revolutionary system
 */

const dns = require('dns-packet');
const dgram = require('dgram');
const { LRUCache } = require('lru-cache');
const fetch = require('node-fetch');

// 🚀 CONFIGURATION
const DNS_PORT = 53;
const FALLBACK_DNS = '8.8.8.8';
const YOUR_SERVER_IP = process.env.SERVER_IP || '208.74.42.60';

// 🌐 IC INFRASTRUCTURE
const IC_BOUNDARY_NODES = [
    '147.75.83.83',    // Primary IC HTTP gateway
    '23.227.38.65',    // IC boundary node
    '147.75.77.47',    // IC boundary node backup
];

// 🎯 YOUR POLYART CANISTER (Universal Domain Registry)
const POLYART_CANISTER_ID = 'vzfue-giaaa-aaaao-a4oya-cai';
const FRONTEND_CANISTER_ID = 'houma-xiaaa-aaaan-qz5xq-cai';

// 💾 PERFORMANCE CACHE
const DNS_CACHE = new LRUCache({
    max: 50000,          // Large cache for universal domains
    ttl: 1000 * 300,     // 5 minutes TTL
    updateAgeOnGet: true
});

console.log(`
🌍 UNIVERSAL DNS SERVER - TRULY REVOLUTIONARY!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🎯 PolyArt Canister: ${POLYART_CANISTER_ID}
🌐 Frontend Canister: ${FRONTEND_CANISTER_ID}
📍 Server IP: ${YOUR_SERVER_IP}
💾 DNS Cache: ${DNS_CACHE.max} entries
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🌟 REVOLUTIONARY FEATURES:
✅ Supports ANY TLD (.com, .org, .btc, .eth, .anything)
✅ Queries canister directly for domain ownership
✅ No hardcoded TLD limitations
✅ Traditional internet (.com) support
✅ Direct IC boundary node routing
✅ Universal domain revolution!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
`);

// 🌐 UNIVERSAL DNS SERVER
const dnsServer = dgram.createSocket('udp4');

dnsServer.on('message', async (msg, rinfo) => {
    try {
        const query = dns.decode(msg);
        const question = query.questions[0];
        const domain = question.name;
        
        console.log(`🔍 Universal DNS Query: ${domain} (${question.type}) from ${rinfo.address}`);
        
        // Check cache first
        const cacheKey = `${domain}:${question.type}`;
        const cached = DNS_CACHE.get(cacheKey);
        if (cached) {
            console.log(`⚡ Cache hit: ${domain}`);
            dnsServer.send(cached, rinfo.port, rinfo.address);
            return;
        }
        
        if (question.type === 'A') {
            // Query PolyArt canister to check if domain is owned
            const isOwned = await checkDomainOwnership(domain);
            
            if (isOwned) {
                console.log(`✅ Domain owned: ${domain} → IC gateway`);
                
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
                        data: IC_BOUNDARY_NODES[0] // Route to IC gateway
                    }],
                    additionals: [{
                        name: 'polyglot-routing.ic',
                        type: 'TXT',
                        class: 'IN',
                        ttl: 300,
                        data: `canister=${POLYART_CANISTER_ID};type=universal;frontend=${FRONTEND_CANISTER_ID}`
                    }]
                });
                
                // Cache the response
                DNS_CACHE.set(cacheKey, response);
                dnsServer.send(response, rinfo.port, rinfo.address);
                return;
            } else {
                console.log(`❌ Domain not owned: ${domain} → fallback DNS`);
                // Forward to fallback DNS for unowned domains
                await forwardQuery(query, rinfo);
                return;
            }
        }
        
        // For non-A records, forward to fallback
        await forwardQuery(query, rinfo);
        
    } catch (error) {
        console.error(`🚨 DNS Query Error: ${error.message}`);
        // Send empty response on error
        try {
            const errorResponse = dns.encode({
                type: 'response',
                id: query.id,
                flags: dns.RECURSION_DESIRED,
                questions: query.questions,
                answers: []
            });
            dnsServer.send(errorResponse, rinfo.port, rinfo.address);
        } catch (e) {
            console.error(`🚨 Error response failed: ${e.message}`);
        }
    }
});

// 🔍 CHECK DOMAIN OWNERSHIP VIA CANISTER
async function checkDomainOwnership(domain) {
    try {
        // Try IC gateway first
        const icUrl = `https://${POLYART_CANISTER_ID}.icp0.io`;
        
        console.log(`🔍 Checking ownership: ${domain} via ${icUrl}`);
        
        // Use the resolveDomain function from your canister
        const response = await fetch(`${icUrl}/`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'User-Agent': 'PolyglotUniversalDNS/1.0'
            },
            body: JSON.stringify({
                method: 'resolveDomain',
                args: [domain]
            }),
            timeout: 5000
        });
        
        if (response.ok) {
            const data = await response.text();
            console.log(`📡 Canister response for ${domain}: ${data.substring(0, 100)}...`);
            
            // If we get any valid response (not error), domain exists
            return !data.includes('"err"') && !data.includes('Domain not found');
        }
        
        return false;
    } catch (error) {
        console.log(`⚠️ Canister query failed for ${domain}: ${error.message}`);
        return false;
    }
}

// 🔄 FORWARD QUERY TO FALLBACK DNS
async function forwardQuery(query, rinfo) {
    return new Promise((resolve) => {
        const fallbackClient = dgram.createSocket('udp4');
        const queryBuffer = dns.encode(query);
        
        fallbackClient.send(queryBuffer, 53, FALLBACK_DNS, (err) => {
            if (err) {
                console.error(`🚨 Fallback DNS error: ${err.message}`);
                resolve();
                return;
            }
        });
        
        fallbackClient.on('message', (msg) => {
            console.log(`🔄 Forwarded response from ${FALLBACK_DNS}`);
            dnsServer.send(msg, rinfo.port, rinfo.address);
            fallbackClient.close();
            resolve();
        });
        
        // Timeout after 5 seconds
        setTimeout(() => {
            fallbackClient.close();
            resolve();
        }, 5000);
    });
}

// 🚀 START SERVER
dnsServer.bind(DNS_PORT, () => {
    console.log(`
🌍 UNIVERSAL DNS SERVER ONLINE!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ DNS Server: Port ${DNS_PORT} (ROOT ACCESS)
🎯 Universal Domain Support: ANY TLD!
🚀 IC Gateway: ${IC_BOUNDARY_NODES[0]}
📡 PolyArt Canister: ${POLYART_CANISTER_ID}
💾 Cache: ${DNS_CACHE.max} entries, 5min TTL
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🌟 HOW IT WORKS:
1️⃣  User types: ANY domain (polyglot.btc, test.com, etc.)
2️⃣  DNS Query → Your Server (Port 53)
3️⃣  Server queries PolyArt canister for ownership
4️⃣  If owned → Response: domain = ${IC_BOUNDARY_NODES[0]}
5️⃣  If not owned → Forward to ${FALLBACK_DNS}
6️⃣  Browser → IC Boundary Node → Your canister! ✨

🚀 REVOLUTIONARY ACHIEVEMENT:
✅ TRUE universal domain system
✅ Supports ANY TLD without limitations
✅ Dynamic canister-based domain verification
✅ Traditional .com + crypto domain support
✅ The future of internet infrastructure!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    `);
});

// 🎯 GRACEFUL SHUTDOWN
process.on('SIGINT', () => {
    console.log(`
🛑 Shutting down Universal DNS Server...
📊 Final Stats:
💾 Cache Entries: ${DNS_CACHE.size}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✨ Universal DNS Server stopped gracefully.
    `);
    process.exit(0);
});

console.log(`🎉 Universal DNS Server initialized! Waiting for queries...`);