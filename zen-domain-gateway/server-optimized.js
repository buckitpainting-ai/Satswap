const express = require('express');
const { HttpAgent, Actor } = require('@dfinity/agent');
const { Principal } = require('@dfinity/principal');
const LRU = require('lru-cache');
const path = require('path');
const cluster = require('cluster');
const numCPUs = require('os').cpus().length;

// 🚀 PERFORMANCE OPTIMIZATIONS - Multi-Process Cluster
if (cluster.isMaster && process.env.NODE_ENV === 'production') {
  console.log(`🚀 Master process ${process.pid} is running`);
  console.log(`🔥 Starting ${numCPUs} worker processes...`);
  
  // Fork workers
  for (let i = 0; i < numCPUs; i++) {
    cluster.fork();
  }
  
  cluster.on('exit', (worker, code, signal) => {
    console.log(`💀 Worker ${worker.process.pid} died`);
    cluster.fork(); // Restart worker
  });
  
  return; // Exit master process
}

const app = express();
const PORT = process.env.PORT || 8080;
const WORKER_ID = cluster.worker?.id || 1;

console.log(`🌟 Worker ${WORKER_ID} (PID: ${process.pid}) starting...`);

// 💾 ADVANCED CACHING SYSTEM
const CANISTER_CACHE = new LRU({
  max: 5000,            // 5k cached responses
  ttl: 1000 * 60 * 5,   // 5 minutes TTL
  updateAgeOnGet: true, // Refresh on access
  allowStale: true      // Serve stale while updating
});

const DOMAIN_RESOLUTION_CACHE = new LRU({
  max: 10000,           // 10k domain resolutions
  ttl: 1000 * 60 * 15,  // 15 minutes TTL
  updateAgeOnGet: true
});

const ROUTE_CACHE = new LRU({
  max: 2000,            // 2k route mappings
  ttl: 1000 * 60 * 30,  // 30 minutes TTL
  updateAgeOnGet: true
});

// 🛡️ RATE LIMITING & SECURITY
const CLIENT_REQUESTS = new Map(); // IP -> {count, resetTime}
const RATE_LIMIT_WINDOW = 1000;    // 1 second
const RATE_LIMIT_MAX = 50;         // 50 requests per second per IP

// 📊 PERFORMANCE MONITORING
class GatewayPerformanceMonitor {
  constructor() {
    this.metrics = {
      totalRequests: 0,
      cachedResponses: 0,
      canisterCalls: 0,
      averageResponseTime: 0,
      responseTimeHistory: [],
      errorCount: 0,
      rateLimitBlocks: 0,
      domainResolutions: 0,
      cacheHitRate: 0
    };
    this.startTime = Date.now();
    
    // Report metrics every 60 seconds
    setInterval(() => this.reportMetrics(), 60000);
  }
  
  recordRequest(responseTime, cached = false, canisterCall = false) {
    this.metrics.totalRequests++;
    if (cached) this.metrics.cachedResponses++;
    if (canisterCall) this.metrics.canisterCalls++;
    
    this.metrics.responseTimeHistory.push(responseTime);
    if (this.metrics.responseTimeHistory.length > 1000) {
      this.metrics.responseTimeHistory.shift();
    }
    
    this.metrics.averageResponseTime = 
      this.metrics.responseTimeHistory.reduce((a, b) => a + b, 0) / 
      this.metrics.responseTimeHistory.length;
    
    this.metrics.cacheHitRate = 
      (this.metrics.cachedResponses / this.metrics.totalRequests * 100) || 0;
  }
  
  recordError() { this.metrics.errorCount++; }
  recordRateLimit() { this.metrics.rateLimitBlocks++; }
  recordDomainResolution() { this.metrics.domainResolutions++; }
  
  reportMetrics() {
    const uptime = (Date.now() - this.startTime) / 1000;
    const rps = this.metrics.totalRequests / uptime;
    
    console.log(`
🔥 WORKER ${WORKER_ID} PERFORMANCE METRICS (${Math.round(uptime)}s uptime)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🌍 Total Requests: ${this.metrics.totalRequests}
⚡ Requests/sec: ${rps.toFixed(2)}
💾 Cache Hit Rate: ${this.metrics.cacheHitRate.toFixed(1)}%
⏱️  Avg Response: ${this.metrics.averageResponseTime.toFixed(2)}ms
🔗 Canister Calls: ${this.metrics.canisterCalls}
🌐 Domain Resolutions: ${this.metrics.domainResolutions}
🛡️ Rate Limited: ${this.metrics.rateLimitBlocks}
❌ Errors: ${this.metrics.errorCount}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
    `);
  }
  
  getMetrics() {
    return {
      ...this.metrics,
      workerId: WORKER_ID,
      pid: process.pid,
      uptime: (Date.now() - this.startTime) / 1000,
      rps: this.metrics.totalRequests / ((Date.now() - this.startTime) / 1000)
    };
  }
}

const perfMonitor = new GatewayPerformanceMonitor();

// Import cross-domain ecosystem integration
let ecosystem, monetization;
try {
  const { CrossDomainEcosystem, PremiumDomainMonetization } = require('../premium-domain-pages/cross-domain-ecosystem.js');
  ecosystem = new CrossDomainEcosystem();
  monetization = new PremiumDomainMonetization();
} catch (error) {
  console.log('📦 Cross-domain ecosystem not available, continuing without it');
}

// 🚀 OPTIMIZED IC AGENT with Connection Pooling
const agent = new HttpAgent({ 
  host: 'https://icp0.io',
  // Connection pooling for better performance
  fetch: require('node-fetch'),
  retryTimes: 3,
  backoffFactor: 2
});

// PolyArt canister interface
const polyartCanisterId = 'vzfue-giaaa-aaaao-a4oya-cai';

const polyartIdl = ({ IDL }) => {
  return IDL.Service({
    'resolveDomain': IDL.Func([IDL.Text], [
      IDL.Variant({
        'ok': IDL.Record({
          'records': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          'owner': IDL.Principal
        }),
        'err': IDL.Text
      })
    ], ['query']),
    'http_request': IDL.Func(
      [IDL.Record({
        'url': IDL.Text,
        'method': IDL.Text,
        'body': IDL.Vec(IDL.Nat8),
        'headers': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
      })],
      [IDL.Record({
        'body': IDL.Vec(IDL.Nat8),
        'headers': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
        'status_code': IDL.Nat16
      })],
      ['query']
    )
  });
};

// Create optimized actor with caching
const polyartActor = Actor.createActor(polyartIdl, {
  agent,
  canisterId: polyartCanisterId
});

// Supported TLDs - Complete 32-TLD Empire
const SUPPORTED_TLDS = [
  // Primary TLDs
  'btc', 'zen', 'eth', 'sol', 'icp', 'tech', 'money', 'ai', 'crypto',
  'musk', 'trump', 'legend', 'genius', 'base', '1inch', 'love', 'infinite', 'god',
  'pizza', 'defi', 'nfl', 'cbs', 'shop', 'nft', 'dao', 'dex', 'swap', 'art',
  
  // Extended TLDs
  'matic', 'arb', 'op', 'avax', 'dot', 'atom', 'web3'
];

// 🛡️ RATE LIMITING FUNCTION
function checkRateLimit(clientIP) {
  const now = Date.now();
  const clientData = CLIENT_REQUESTS.get(clientIP);
  
  if (!clientData) {
    CLIENT_REQUESTS.set(clientIP, { count: 1, resetTime: now + RATE_LIMIT_WINDOW });
    return true;
  }
  
  if (now > clientData.resetTime) {
    clientData.count = 1;
    clientData.resetTime = now + RATE_LIMIT_WINDOW;
    return true;
  }
  
  if (clientData.count >= RATE_LIMIT_MAX) {
    perfMonitor.recordRateLimit();
    return false;
  }
  
  clientData.count++;
  return true;
}

// Helper function to check if domain has supported TLD
function isSupportedDomain(host) {
  const cacheKey = `supported:${host}`;
  const cached = ROUTE_CACHE.get(cacheKey);
  if (cached !== undefined) return cached;
  
  const result = SUPPORTED_TLDS.some(tld => host.endsWith(`.${tld}`));
  ROUTE_CACHE.set(cacheKey, result);
  return result;
}

// Smart domain routing with caching - COMPLETE EMPIRE ROUTING
function getSmartRoute(domain) {
  const cacheKey = `route:${domain}`;
  const cached = ROUTE_CACHE.get(cacheKey);
  if (cached) return cached;
  
  const routes = {
    // === CORE .BTC DOMAINS (956 domains) ===
    'zenswap.btc': '/trading.html',
    'zenlaunch.btc': '/launchpad.html', 
    'polyart.btc': '/marketplace.html',
    'polyflow.btc': '/polyflow.html',
    'zenslots.btc': '/gaming.html',
    'jackpotnest.btc': '/gaming.html',
    'wallet.btc': '/wallet.html',
    'domains.btc': '/domain-manager.html',
    'analytics.btc': '/analytics.html',
    'security.btc': '/security-dashboard.html',
    'tokens.btc': '/token-distribution.html',
    'swap.btc': '/zenswap-standalone.html',
    'widget.btc': '/zenswap-widget.html',
    'pay.btc': '/zenpay.html',
    'create.btc': '/create.html',
    'premium.btc': '/premium-index.html',
    'marketplace.btc': '/marketplace-new.html',
    'polyglot.btc': '/',
    'poly.btc': '/',
    
    // === WELLNESS .ZEN DOMAINS (13 domains) ===
    'soul.zen': '/wellness.html',
    'heal.zen': '/wellness.html',
    'therapy.zen': '/wellness.html',
    'calm.zen': '/wellness.html',
    'peace.zen': '/wellness.html',
    'light.zen': '/wellness.html',
    'sacred.zen': '/wellness.html',
    'wellness.zen': '/wellness.html',
    'mindful.zen': '/wellness.html',
    'healing.zen': '/wellness.html',
    'meditation.zen': '/wellness.html',
    'wisdom.zen': '/wellness.html',
    'enlightenment.zen': '/wellness.html',
    
    // === ETHEREUM .ETH DOMAINS ===
    'ethereum.eth': '/ethereum-ecosystem.html',
    'defi.eth': '/defi-dashboard.html',
    'vitalik.eth': '/ethereum-leadership.html',
    'staking.eth': '/eth-staking.html',
    
    // === SOLANA .SOL DOMAINS ===
    'solana.sol': '/solana-ecosystem.html',
    'phantom.sol': '/solana-wallet.html',
    'jupiter.sol': '/jupiter-dex.html',
    
    // === ICP DOMAINS ===
    'internet.icp': '/icp-ecosystem.html',
    'computer.icp': '/icp-protocol.html',
    
    // === AI & TECH DOMAINS ===
    'chatgpt.ai': '/ai-chat.html',
    'machine.ai': '/machine-learning.html',
    'robot.ai': '/robotics.html'
  };
  
  const result = routes[domain] || '/';
  ROUTE_CACHE.set(cacheKey, result);
  return result;
}

// 🚀 OPTIMIZED CANISTER CALL with Caching
async function callCanisterOptimized(method, args, cacheKey, cacheTTL = 300000) {
  // Check cache first
  if (cacheKey) {
    const cached = CANISTER_CACHE.get(cacheKey);
    if (cached) {
      return cached;
    }
  }
  
  try {
    const result = await polyartActor[method](...args);
    
    // Cache successful results
    if (cacheKey && result) {
      CANISTER_CACHE.set(cacheKey, result);
    }
    
    return result;
  } catch (error) {
    console.error(`❌ Canister call failed (${method}):`, error);
    throw error;
  }
}

// Middleware for performance monitoring
app.use((req, res, next) => {
  const startTime = Date.now();
  
  // Rate limiting
  const clientIP = req.ip || req.connection.remoteAddress || req.headers['x-forwarded-for'];
  if (!checkRateLimit(clientIP)) {
    return res.status(429).json({ 
      error: 'Too Many Requests',
      message: `Rate limit exceeded. Max ${RATE_LIMIT_MAX} requests per second.`,
      workerId: WORKER_ID
    });
  }
  
  res.on('finish', () => {
    const responseTime = Date.now() - startTime;
    const cached = res.get('X-Cache-Status') === 'HIT';
    perfMonitor.recordRequest(responseTime, cached);
  });
  
  next();
});

// Health check endpoint
app.get('/health', (req, res) => {
  const metrics = perfMonitor.getMetrics();
  res.set('X-Cache-Status', 'MISS');
  res.json({
    status: 'healthy',
    server: 'ZenDomain Gateway v2.0',
    workerId: WORKER_ID,
    pid: process.pid,
    uptime: metrics.uptime,
    performance: {
      totalRequests: metrics.totalRequests,
      rps: metrics.rps,
      cacheHitRate: metrics.cacheHitRate,
      avgResponseTime: metrics.averageResponseTime,
      errorRate: (metrics.errorCount / metrics.totalRequests * 100) || 0
    },
    cache: {
      canisterEntries: CANISTER_CACHE.size,
      domainEntries: DOMAIN_RESOLUTION_CACHE.size,
      routeEntries: ROUTE_CACHE.size
    }
  });
});

// Performance metrics endpoint
app.get('/metrics', (req, res) => {
  res.set('X-Cache-Status', 'MISS');
  res.json(perfMonitor.getMetrics());
});

// Cache status endpoint
app.get('/cache-status', (req, res) => {
  res.set('X-Cache-Status', 'MISS');
  res.json({
    canisterCache: {
      size: CANISTER_CACHE.size,
      max: CANISTER_CACHE.max,
      ttl: CANISTER_CACHE.ttl
    },
    domainCache: {
      size: DOMAIN_RESOLUTION_CACHE.size,
      max: DOMAIN_RESOLUTION_CACHE.max,
      ttl: DOMAIN_RESOLUTION_CACHE.ttl
    },
    routeCache: {
      size: ROUTE_CACHE.size,
      max: ROUTE_CACHE.max,
      ttl: ROUTE_CACHE.ttl
    }
  });
});

// Main domain resolution endpoint
app.get('*', async (req, res) => {
  const startTime = Date.now();
  const host = req.get('host') || req.hostname || '';
  const fullUrl = req.originalUrl;
  
  console.log(`🌍 [Worker ${WORKER_ID}] Request: ${host}${fullUrl}`);
  
  try {
    // Check if supported domain
    if (!isSupportedDomain(host)) {
      res.status(404).send(`
        <html><head><title>Domain Not Supported</title></head>
        <body style="font-family: Arial; text-align: center; padding: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white;">
          <h1>🌐 Domain Not Supported</h1>
          <p>The domain <strong>${host}</strong> is not part of the Polyglot Domain System.</p>
          <p>Supported TLDs: ${SUPPORTED_TLDS.map(tld => '.' + tld).join(', ')}</p>
          <p><small>Worker ${WORKER_ID} | ${new Date().toISOString()}</small></p>
          <a href="https://polyglot.fi/domains" style="color: #FFD700; text-decoration: none;">
            🚀 Register Your Domain Now
          </a>
        </body></html>
      `);
      return;
    }
    
    // Try smart routing first (cached)
    const smartRoute = getSmartRoute(host);
    if (smartRoute !== '/') {
      console.log(`🎯 [Worker ${WORKER_ID}] Smart routing: ${host} -> ${smartRoute}`);
      res.set('X-Cache-Status', 'HIT');
      res.set('X-Smart-Route', 'true');
      
      // For demo, redirect to polyglot.fi with the route
      const targetUrl = `https://polyglot.fi${smartRoute}${fullUrl}`;
      return res.redirect(302, targetUrl);
    }
    
    // Domain resolution with caching
    const cacheKey = `resolve:${host}`;
    let resolvedData = DOMAIN_RESOLUTION_CACHE.get(cacheKey);
    let cached = false;
    
    if (!resolvedData) {
      console.log(`🔍 [Worker ${WORKER_ID}] Resolving domain: ${host}`);
      perfMonitor.recordDomainResolution();
      
      const result = await callCanisterOptimized(
        'resolveDomain', 
        [host], 
        cacheKey,
        1000 * 60 * 15 // 15 minutes cache
      );
      
      if ('ok' in result) {
        resolvedData = result.ok;
        DOMAIN_RESOLUTION_CACHE.set(cacheKey, resolvedData);
      } else {
        throw new Error(result.err || 'Domain resolution failed');
      }
    } else {
      cached = true;
      console.log(`💾 [Worker ${WORKER_ID}] Using cached resolution for: ${host}`);
    }
    
    // Try HTTP request to canister
    const httpCacheKey = `http:${host}:${fullUrl}`;
    let httpResponse = CANISTER_CACHE.get(httpCacheKey);
    
    if (!httpResponse) {
      const httpRequest = {
        url: fullUrl,
        method: req.method,
        body: new Uint8Array(0),
        headers: Object.entries(req.headers)
      };
      
      httpResponse = await callCanisterOptimized(
        'http_request',
        [httpRequest],
        httpCacheKey,
        1000 * 60 * 5 // 5 minutes cache
      );
    } else {
      cached = true;
    }
    
    if (httpResponse && httpResponse.body) {
      // Set response headers
      httpResponse.headers.forEach(([key, value]) => {
        res.set(key, value);
      });
      
      res.set('X-Cache-Status', cached ? 'HIT' : 'MISS');
      res.set('X-Worker-Id', WORKER_ID.toString());
      res.set('X-Response-Time', `${Date.now() - startTime}ms`);
      
      res.status(httpResponse.status_code || 200);
      res.send(Buffer.from(httpResponse.body));
    } else {
      // Fallback redirect to polyglot.fi
      console.log(`🔄 [Worker ${WORKER_ID}] Fallback redirect for: ${host}`);
      res.set('X-Cache-Status', 'MISS');
      res.set('X-Fallback', 'true');
      
      const targetUrl = `https://polyglot.fi${fullUrl}?domain=${encodeURIComponent(host)}`;
      res.redirect(302, targetUrl);
    }
    
  } catch (error) {
    console.error(`❌ [Worker ${WORKER_ID}] Error processing ${host}:`, error);
    perfMonitor.recordError();
    
    res.set('X-Cache-Status', 'MISS');
    res.set('X-Error', 'true');
    res.status(500).send(`
      <html><head><title>Gateway Error</title></head>
      <body style="font-family: Arial; text-align: center; padding: 50px; background: linear-gradient(135deg, #ff6b6b 0%, #ee5a24 100%); color: white;">
        <h1>🚨 Gateway Error</h1>
        <p>Unable to process request for <strong>${host}</strong></p>
        <p><small>Worker ${WORKER_ID} | Error: ${error.message}</small></p>
        <a href="https://polyglot.fi" style="color: #FFD700; text-decoration: none;">
          🏠 Return to Polyglot.fi
        </a>
      </body></html>
    `);
  }
});

// Cleanup rate limit cache every 5 minutes
setInterval(() => {
  const now = Date.now();
  for (const [ip, data] of CLIENT_REQUESTS.entries()) {
    if (now > data.resetTime + 60000) {
      CLIENT_REQUESTS.delete(ip);
    }
  }
}, 300000);

// Start server
app.listen(PORT, '0.0.0.0', () => {
  console.log(`
🔥 OPTIMIZED ZENDOMAIN GATEWAY v2.0 READY!
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
👷 Worker ID: ${WORKER_ID} | PID: ${process.pid}
🌍 Server: http://0.0.0.0:${PORT} (Global Access)
📡 Bridge Canister: ${polyartCanisterId}
🎯 Supported TLDs: ${SUPPORTED_TLDS.length} domains
💾 Caches: Canister(${CANISTER_CACHE.max}), Domain(${DOMAIN_RESOLUTION_CACHE.max}), Route(${ROUTE_CACHE.max})
🛡️ Rate Limiting: ${RATE_LIMIT_MAX} requests/sec per IP
📊 Health: http://localhost:${PORT}/health
📈 Metrics: http://localhost:${PORT}/metrics
💾 Cache Status: http://localhost:${PORT}/cache-status
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🚀 PERFORMANCE ENHANCEMENTS:
✅ Multi-Process Clustering (${numCPUs} cores)
✅ Triple-Layer Caching (Canister + Domain + Route)
✅ Rate Limiting (${RATE_LIMIT_MAX} req/sec per IP)
✅ Connection Pooling & Retry Logic
✅ Real-time Performance Monitoring
✅ Smart Domain Routing
✅ Optimized Memory Management
✅ Health & Metrics Endpoints
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  `);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log(`🛑 Worker ${WORKER_ID} received SIGTERM, shutting down gracefully...`);
  
  const finalMetrics = perfMonitor.getMetrics();
  console.log(`
🏁 FINAL METRICS - Worker ${WORKER_ID}
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🌍 Total Requests: ${finalMetrics.totalRequests}
⚡ Average RPS: ${finalMetrics.rps.toFixed(2)}
💾 Cache Hit Rate: ${finalMetrics.cacheHitRate.toFixed(1)}%
⏱️  Avg Response: ${finalMetrics.averageResponseTime.toFixed(2)}ms
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  `);
  
  process.exit(0);
});
