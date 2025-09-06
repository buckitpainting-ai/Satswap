#!/usr/bin/env node

const dns = require('dns-packet');
const dgram = require('dgram');
const fetch = require('node-fetch');
const LRU = require('lru-cache');
const EventEmitter = require('events');

// 🚀 PERFORMANCE CONFIGURATION
const DNS_PORT = 53;
const HTTP_PROXY_PORT = 80;
const FALLBACK_DNS = '8.8.8.8';

// 🎯 PERFORMANCE OPTIMIZATIONS
const DNS_CACHE = new LRU({
    max: 10000,          // Cache up to 10k DNS responses
    ttl: 1000 * 300,     // 5 minutes TTL
    updateAgeOnGet: true // Refresh on access
});

const FORWARD_CACHE = new LRU({
    max: 5000,           // Cache forwarded DNS responses
    ttl: 1000 * 60,      // 1 minute TTL
    updateAgeOnGet: true
});

// 🛡️ RATE LIMITING
const CLIENT_RATE_LIMIT = new Map(); // IP -> {count, resetTime}
const RATE_LIMIT_WINDOW = 1000; // 1 second
const RATE_LIMIT_MAX = 100;     // 100 queries per second per IP

// 📊 PERFORMANCE METRICS
class PerformanceMonitor extends EventEmitter {
    constructor() {
        super();
        this.metrics = {
            totalQueries: 0,
            cachedResponses: 0,
            forwardedQueries: 0,
            averageResponseTime: 0,
            responseTimeHistory: [],
            errorCount: 0,
            rateLimitBlocks: 0
        };
        this.startTime = Date.now();
        
        // Emit metrics every 30 seconds
        setInterval(() => this.emitMetrics(), 30000);
    }
    
    recordQuery(responseTime, cached = false, forwarded = false) {
        this.metrics.totalQueries++;
        if (cached) this.metrics.cachedResponses++;
        if (forwarded) this.metrics.forwardedQueries++;
        
        // Track response time
        this.metrics.responseTimeHistory.push(responseTime);
        if (this.metrics.responseTimeHistory.length > 1000) {
            this.metrics.responseTimeHistory.shift();
        }
        
        this.metrics.averageResponseTime = 
            this.metrics.responseTimeHistory.reduce((a, b) => a + b, 0) / 
            this.metrics.responseTimeHistory.length;
    }
    
    recordError() {
        this.metrics.errorCount++;
    }
    
    recordRateLimit() {
        this.metrics.rateLimitBlocks++;
    }
    
    emitMetrics() {
        const uptime = (Date.now() - this.startTime) / 1000;
        const qps = this.metrics.totalQueries / uptime;
        const cacheHitRate = this.metrics.cachedResponses / this.metrics.totalQueries * 100;
        
        console.log(`
📊 PERFORMANCE METRICS (${Math.round(uptime)}s uptime)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔍 Total Queries: ${this.metrics.totalQueries}
⚡ Queries/sec: ${qps.toFixed(2)}
💾 Cache Hit Rate: ${cacheHitRate.toFixed(1)}%
⏱️  Avg Response: ${this.metrics.averageResponseTime.toFixed(2)}ms
🔄 Forwarded: ${this.metrics.forwardedQueries}
🛡️ Rate Limited: ${this.metrics.rateLimitBlocks}
❌ Errors: ${this.metrics.errorCount}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
        `);
    }
    
    getMetrics() {
        return {
            ...this.metrics,
            uptime: (Date.now() - this.startTime) / 1000,
            qps: this.metrics.totalQueries / ((Date.now() - this.startTime) / 1000),
            cacheHitRate: this.metrics.cachedResponses / this.metrics.totalQueries * 100
        };
    }
}

const perfMonitor = new PerformanceMonitor();

// Your IC bridge canister - PolyArt has the HTTP routing logic
const IC_BRIDGE_CANISTER = 'vzfue-giaaa-aaaao-a4oya-cai.ic0.app';

// 🎯 ALL 32 SUPPORTED TLDs (Updated list)
const SUPPORTED_TLDS = [
    'zen', 'btc', 'eth', 'sol', 'icp', 'matic', 'arb', 'op', 'avax', 'dot',
    'atom', 'defi', 'nft', 'dao', 'web3', 'crypto', 'dex', 'swap', 'shop', 
    'store', 'app', 'game', 'ai', 'meme', 'fun', 'cool', 'space', 'pizza', 
    'coffee', 'music', 'art', 'photo'
];

// Your server's public IP (replace with actual IP)
const YOUR_SERVER_IP = process.env.SERVER_IP || '208.74.42.60';

console.log(`🚀 Starting OPTIMIZED Polyglot DNS Server v2.0`);
console.log(`📍 Server IP: ${YOUR_SERVER_IP}`);
console.log(`🌐 Supporting ${SUPPORTED_TLDS.length} TLDs: ${SUPPORTED_TLDS.join(', ')}`);
console.log(`💾 DNS Cache: ${DNS_CACHE.max} entries, ${DNS_CACHE.ttl/1000}s TTL`);
console.log(`🛡️ Rate Limit: ${RATE_LIMIT_MAX} queries/sec per IP`);

// 🛡️ RATE LIMITING FUNCTION
function checkRateLimit(clientIP) {
    const now = Date.now();
    const clientData = CLIENT_RATE_LIMIT.get(clientIP);
    
    if (!clientData) {
        CLIENT_RATE_LIMIT.set(clientIP, { count: 1, resetTime: now + RATE_LIMIT_WINDOW });
        return true;
    }
    
    if (now > clientData.resetTime) {
        // Reset window
        clientData.count = 1;
        clientData.resetTime = now + RATE_LIMIT_WINDOW;
        return true;
    }
    
    if (clientData.count >= RATE_LIMIT_MAX) {
        perfMonitor.recordRateLimit();
        return false; // Rate limited
    }
    
    clientData.count++;
    return true;
}

// 🌐 OPTIMIZED DNS SERVER
const dnsServer = dgram.createSocket('udp4');

dnsServer.on('message', async (msg, rinfo) => {
    const startTime = Date.now();
    
    try {
        // Rate limiting check
        if (!checkRateLimit(rinfo.address)) {
            console.log(`🛡️ Rate limited: ${rinfo.address}`);
            return; // Drop the query
        }
        
        const query = dns.decode(msg);
        const question = query.questions[0];
        const domain = question.name;
        const queryKey = `${domain}:${question.type}:${question.class}`;
        
        // Check cache first
        const cachedResponse = DNS_CACHE.get(queryKey);
        if (cachedResponse) {
            dnsServer.send(cachedResponse, rinfo.port, rinfo.address);
            const responseTime = Date.now() - startTime;
            perfMonitor.recordQuery(responseTime, true);
            console.log(`💾 CACHED: ${domain} (${responseTime}ms)`);
            return;
        }
        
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
            
            // Cache the response
            DNS_CACHE.set(queryKey, response);
            
            dnsServer.send(response, rinfo.port, rinfo.address);
            const responseTime = Date.now() - startTime;
            perfMonitor.recordQuery(responseTime);
            console.log(`📤 Responded with IP: ${YOUR_SERVER_IP} for ${domain} (${responseTime}ms)`);
            return;
        }
        
        // Forward non-supported domains to fallback DNS with caching
        console.log(`🔄 Forwarding ${domain} to fallback DNS`);
        await forwardDNSQueryOptimized(msg, rinfo, query, queryKey, startTime);
        
    } catch (error) {
        console.error('❌ DNS processing error:', error);
        perfMonitor.recordError();
    }
});

async function forwardDNSQueryOptimized(originalMsg, originalRinfo, originalQuery, queryKey, startTime) {
    // Check forward cache
    const cachedForward = FORWARD_CACHE.get(queryKey);
    if (cachedForward) {
        dnsServer.send(cachedForward, originalRinfo.port, originalRinfo.address);
        const responseTime = Date.now() - startTime;
        perfMonitor.recordQuery(responseTime, true, true);
        console.log(`💾 FORWARD CACHED: ${originalQuery.questions[0].name} (${responseTime}ms)`);
        return;
    }
    
    const client = dgram.createSocket('udp4');
    
    const timeout = setTimeout(() => {
        client.close();
        console.log(`⏰ Forward DNS timeout for ${originalQuery.questions[0].name}`);
        perfMonitor.recordError();
    }, 3000); // Reduced timeout to 3 seconds
    
    client.on('message', (response) => {
        clearTimeout(timeout);
        
        // Cache the forwarded response
        FORWARD_CACHE.set(queryKey, response);
        
        // Forward response back to original client
        dnsServer.send(response, originalRinfo.port, originalRinfo.address);
        client.close();
        
        const responseTime = Date.now() - startTime;
        perfMonitor.recordQuery(responseTime, false, true);
        console.log(`✅ Forwarded: ${originalQuery.questions[0].name} (${responseTime}ms)`);
    });
    
    client.on('error', (err) => {
        clearTimeout(timeout);
        console.error('🚨 Forward DNS error:', err);
        perfMonitor.recordError();
        client.close();
    });
    
    // Send to fallback DNS
    client.send(originalMsg, DNS_PORT, FALLBACK_DNS);
}

// 🌐 HTTP PROXY SERVER (Routes HTTP requests to IC)
const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');

const httpServer = express();

// Health check endpoint for monitoring
httpServer.get('/health', (req, res) => {
    const metrics = perfMonitor.getMetrics();
    res.json({
        status: 'healthy',
        server: 'Polyglot DNS Server v2.0',
        uptime: metrics.uptime,
        performance: {
            totalQueries: metrics.totalQueries,
            qps: metrics.qps,
            cacheHitRate: metrics.cacheHitRate,
            avgResponseTime: metrics.averageResponseTime,
            errorRate: (metrics.errorCount / metrics.totalQueries * 100) || 0
        },
        cache: {
            dnsEntries: DNS_CACHE.size,
            forwardEntries: FORWARD_CACHE.size
        }
    });
});

// Performance metrics endpoint
httpServer.get('/metrics', (req, res) => {
    const metrics = perfMonitor.getMetrics();
    res.json(metrics);
});

// Proxy all other requests to IC bridge canister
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
    console.log(`🌐 OPTIMIZED DNS Server running on port ${DNS_PORT}`);
    console.log(`📡 Resolving all *.{${SUPPORTED_TLDS.join(',')}} domains to ${YOUR_SERVER_IP}`);
    console.log(`💾 Caching enabled with ${DNS_CACHE.max} entry limit`);
});

httpServer.listen(HTTP_PROXY_PORT, '0.0.0.0', () => {
    console.log(`🌍 HTTP Proxy Server running on 0.0.0.0:${HTTP_PROXY_PORT} (GLOBALLY ACCESSIBLE)`);
    console.log(`🔄 Proxying all supported domains to ${IC_BRIDGE_CANISTER}`);
    console.log(`📊 Health endpoint: http://${YOUR_SERVER_IP}/health`);
    console.log(`📈 Metrics endpoint: http://${YOUR_SERVER_IP}/metrics`);
});

// 🎯 GRACEFUL SHUTDOWN
process.on('SIGINT', () => {
    console.log('\n🛑 Shutting down Optimized Polyglot DNS Server...');
    
    // Log final metrics
    const finalMetrics = perfMonitor.getMetrics();
    console.log(`
🏁 FINAL PERFORMANCE REPORT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔍 Total Queries Processed: ${finalMetrics.totalQueries}
⚡ Average QPS: ${finalMetrics.qps.toFixed(2)}
💾 Cache Hit Rate: ${finalMetrics.cacheHitRate.toFixed(1)}%
⏱️  Average Response Time: ${finalMetrics.averageResponseTime.toFixed(2)}ms
🛡️ Rate Limited Requests: ${finalMetrics.rateLimitBlocks}
❌ Total Errors: ${finalMetrics.errorCount}
⏰ Uptime: ${Math.round(finalMetrics.uptime)}s
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    `);
    
    dnsServer.close();
    process.exit(0);
});

// Cleanup rate limit cache every 5 minutes
setInterval(() => {
    const now = Date.now();
    for (const [ip, data] of CLIENT_RATE_LIMIT.entries()) {
        if (now > data.resetTime + 60000) { // Clean entries older than 1 minute
            CLIENT_RATE_LIMIT.delete(ip);
        }
    }
}, 300000);

console.log(`
🎉 OPTIMIZED POLYGLOT DNS SERVER v2.0 READY!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🌐 DNS Server: Port ${DNS_PORT} (Cached + Rate Limited)
🌍 HTTP Proxy: Port ${HTTP_PROXY_PORT} (Global Access)
📡 Bridge Canister: ${IC_BRIDGE_CANISTER}
🎯 Supported TLDs: ${SUPPORTED_TLDS.length} domains
💾 DNS Cache: ${DNS_CACHE.max} entries, ${DNS_CACHE.ttl/1000}s TTL  
🛡️ Rate Limiting: ${RATE_LIMIT_MAX} queries/sec per IP
📊 Health Check: http://${YOUR_SERVER_IP}/health
📈 Live Metrics: http://${YOUR_SERVER_IP}/metrics
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🚀 PERFORMANCE ENHANCEMENTS:
✅ DNS Response Caching (10k entries, 5min TTL)
✅ Forward Query Caching (5k entries, 1min TTL) 
✅ Rate Limiting (100 queries/sec per IP)
✅ Real-time Performance Monitoring
✅ Health Check & Metrics Endpoints
✅ Optimized Response Times
✅ Memory Management & Cleanup
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
`);
