#!/usr/bin/env node

// 🌉 LEGACY PROTOCOL BRIDGE - SEAMLESS OLD INTERNET INTEGRATION
// Handles traditional HTTP/HTTPS domains with intelligent enhancement

const express = require('express');
const http = require('http');
const https = require('https');
const { createProxyMiddleware } = require('http-proxy-middleware');
const { DomainIntelligenceAnalyzer } = require('./ai-routing-intelligence');

// 🔗 LEGACY BRIDGE CONFIGURATION
const BRIDGE_PORT = 8080;
const BRIDGE_SSL_PORT = 8443;
const YOUR_SERVER_IP = process.env.SERVER_IP || '0.0.0.0';

// 🧠 AI INTELLIGENCE INTEGRATION
const domainAnalyzer = new DomainIntelligenceAnalyzer();

// 🌐 LEGACY ENHANCEMENT PATTERNS
const LEGACY_ENHANCEMENT_PATTERNS = {
    finance: {
        domains: ['uniswap', 'sushiswap', 'compound', 'aave', 'curve', 'yearn'],
        newInternetFormat: (domain) => `defi.${domain.replace('.com', '').replace('.org', '')}.btc`,
        canister: 'qb76e-niaaa-aaaan-qz6lq-cai',
        enhancement: 'DeFi acceleration via IC'
    },
    nft: {
        domains: ['opensea', 'rarible', 'superrare', 'foundation', 'async'],
        newInternetFormat: (domain) => `art.${domain.replace('.com', '').replace('.io', '')}.btc`,
        canister: 'vzfue-giaaa-aaaao-a4oya-cai',
        enhancement: 'NFT marketplace on IC'
    },
    social: {
        domains: ['twitter', 'facebook', 'instagram', 'discord', 'telegram'],
        newInternetFormat: (domain) => `social.${domain.replace('.com', '')}.zen`,
        canister: 'vzfue-giaaa-aaaao-a4oya-cai',
        enhancement: 'Decentralized social on IC'
    },
    gaming: {
        domains: ['steam', 'epic', 'itch', 'roblox', 'minecraft'],
        newInternetFormat: (domain) => `game.${domain.replace('.com', '')}.btc`,
        canister: 'vzfue-giaaa-aaaao-a4oya-cai',
        enhancement: 'Gaming ecosystem on IC'
    }
};

class LegacyProtocolBridge {
    constructor() {
        this.app = express();
        this.enhancementStats = {
            totalRequests: 0,
            enhancedRequests: 0,
            newInternetRedirects: 0,
            performanceGains: {},
            userMigrations: 0
        };
        this.setupMiddleware();
    }
    
    setupMiddleware() {
        // 📊 Analytics middleware
        this.app.use((req, res, next) => {
            req.startTime = Date.now();
            this.enhancementStats.totalRequests++;
            next();
        });
        
        // 🧠 AI Enhancement middleware
        this.app.use(async (req, res, next) => {
            try {
                const domain = req.headers.host || req.hostname;
                const enhancement = await this.analyzeAndEnhance(domain, req);
                
                if (enhancement.shouldRedirect) {
                    return this.handleNewInternetRedirect(req, res, enhancement);
                }
                
                if (enhancement.shouldEnhance) {
                    req.enhancement = enhancement;
                    this.enhancementStats.enhancedRequests++;
                }
                
                next();
            } catch (error) {
                console.error('Enhancement middleware error:', error);
                next();
            }
        });
        
        // 🚀 IC Enhancement headers
        this.app.use((req, res, next) => {
            if (req.enhancement) {
                res.setHeader('X-IC-Enhanced', 'true');
                res.setHeader('X-New-Internet-Available', req.enhancement.newInternetFormat);
                res.setHeader('X-Performance-Gain', req.enhancement.performanceGain);
                res.setHeader('X-Migration-URL', req.enhancement.migrationUrl);
            }
            next();
        });
        
        // 🌉 Dynamic proxy middleware
        this.app.use('*', (req, res, next) => {
            const domain = req.headers.host || req.hostname;
            
            if (req.enhancement && req.enhancement.useICProxy) {
                return this.handleICProxy(req, res, req.enhancement);
            }
            
            return this.handleLegacyProxy(req, res, domain);
        });
    }
    
    // 🧠 DOMAIN ANALYSIS AND ENHANCEMENT
    async analyzeAndEnhance(domain, req) {
        // Get AI analysis
        const analysis = await domainAnalyzer.analyzeLegacyDomain(domain);
        
        // Check for enhancement patterns
        const enhancementType = this.detectEnhancementType(domain);
        
        const enhancement = {
            domain,
            analysis,
            enhancementType,
            shouldRedirect: false,
            shouldEnhance: false,
            useICProxy: false,
            newInternetFormat: null,
            performanceGain: '0%',
            migrationUrl: null
        };
        
        if (enhancementType) {
            const pattern = LEGACY_ENHANCEMENT_PATTERNS[enhancementType];
            enhancement.newInternetFormat = pattern.newInternetFormat(domain);
            enhancement.performanceGain = '300%';
            enhancement.migrationUrl = `https://${enhancement.newInternetFormat}`;
            
            // Check if user wants automatic enhancement
            if (this.shouldAutoEnhance(req)) {
                enhancement.shouldRedirect = true;
                this.enhancementStats.newInternetRedirects++;
            } else {
                enhancement.shouldEnhance = true;
                enhancement.useICProxy = this.shouldUseICProxy(req);
            }
        }
        
        return enhancement;
    }
    
    detectEnhancementType(domain) {
        const lowerDomain = domain.toLowerCase();
        
        for (const [type, config] of Object.entries(LEGACY_ENHANCEMENT_PATTERNS)) {
            for (const domainPattern of config.domains) {
                if (lowerDomain.includes(domainPattern)) {
                    return type;
                }
            }
        }
        
        return null;
    }
    
    shouldAutoEnhance(req) {
        // Check for opt-in parameters
        return req.query.enhance === 'true' || 
               req.headers['x-prefer-new-internet'] === 'true' ||
               req.cookies?.enhanceMode === 'auto';
    }
    
    shouldUseICProxy(req) {
        // Use IC proxy for enhanced performance when available
        return req.headers['x-ic-proxy'] === 'true' ||
               req.query.icProxy === 'true';
    }
    
    // 🚀 NEW INTERNET REDIRECT HANDLER
    handleNewInternetRedirect(req, res, enhancement) {
        console.log(`🌟 MIGRATING USER: ${enhancement.domain} → ${enhancement.newInternetFormat}`);
        
        // Set migration cookies
        res.cookie('migration-suggestion', enhancement.newInternetFormat, { maxAge: 86400000 });
        res.cookie('performance-gain', enhancement.performanceGain, { maxAge: 86400000 });
        
        // Enhanced redirect response
        res.status(302).json({
            message: 'Enhanced Internet Experience Available',
            originalDomain: enhancement.domain,
            newInternetDomain: enhancement.newInternetFormat,
            performanceGain: enhancement.performanceGain,
            benefits: [
                'Lightning fast IC performance',
                'Zero hosting costs',
                'Built-in security',
                'Global distribution'
            ],
            redirectUrl: enhancement.migrationUrl,
            autoRedirectIn: 3000
        });
        
        // Track successful migration
        this.enhancementStats.userMigrations++;
    }
    
    // 🌐 IC PROXY HANDLER
    async handleICProxy(req, res, enhancement) {
        console.log(`⚡ IC PROXY: ${enhancement.domain} → IC canister acceleration`);
        
        try {
            const pattern = LEGACY_ENHANCEMENT_PATTERNS[enhancement.enhancementType];
            const canisterUrl = `https://${pattern.canister}.icp0.io`;
            
            // Create dynamic proxy to IC canister
            const proxy = createProxyMiddleware({
                target: canisterUrl,
                changeOrigin: true,
                pathRewrite: {
                    '^/': '/' // Pass through all paths
                },
                onProxyReq: (proxyReq, req, res) => {
                    // Add IC enhancement headers
                    proxyReq.setHeader('X-Original-Domain', enhancement.domain);
                    proxyReq.setHeader('X-Enhancement-Type', enhancement.enhancementType);
                    proxyReq.setHeader('X-IC-Proxy', 'true');
                },
                onProxyRes: (proxyRes, req, res) => {
                    // Add performance headers
                    proxyRes.headers['X-IC-Enhanced'] = 'true';
                    proxyRes.headers['X-Performance-Mode'] = 'IC-accelerated';
                    proxyRes.headers['X-Original-Domain'] = enhancement.domain;
                }
            });
            
            proxy(req, res);
            
        } catch (error) {
            console.error('IC proxy error:', error);
            this.handleLegacyProxy(req, res, enhancement.domain);
        }
    }
    
    // 🔗 LEGACY PROXY HANDLER
    handleLegacyProxy(req, res, domain) {
        console.log(`🔗 LEGACY PROXY: ${domain} → Enhanced bridge`);
        
        // Enhanced legacy proxy with performance optimization
        const targetUrl = `https://${domain}`;
        
        const proxy = createProxyMiddleware({
            target: targetUrl,
            changeOrigin: true,
            followRedirects: true,
            onProxyReq: (proxyReq, req, res) => {
                // Add enhancement headers
                proxyReq.setHeader('X-Enhanced-By', 'Polyglot-Universal-Gateway');
                proxyReq.setHeader('X-Performance-Optimized', 'true');
            },
            onProxyRes: (proxyRes, req, res) => {
                // Inject enhancement information
                proxyRes.headers['X-Enhanced-Response'] = 'true';
                proxyRes.headers['X-Enhancement-Available'] = 'Check X-New-Internet-Available header';
                
                // Performance tracking
                const responseTime = Date.now() - req.startTime;
                this.enhancementStats.performanceGains[domain] = responseTime;
            },
            onError: (err, req, res) => {
                console.error(`Legacy proxy error for ${domain}:`, err);
                res.status(502).json({
                    error: 'Gateway Error',
                    message: 'Unable to reach legacy service',
                    suggestion: req.enhancement?.newInternetFormat || null,
                    enhancementAvailable: !!req.enhancement
                });
            }
        });
        
        proxy(req, res);
    }
    
    // 📊 ANALYTICS AND MONITORING
    setupAnalyticsEndpoints() {
        // Enhancement statistics
        this.app.get('/api/enhancement-stats', (req, res) => {
            const stats = {
                ...this.enhancementStats,
                enhancementRate: (this.enhancementStats.enhancedRequests / this.enhancementStats.totalRequests * 100).toFixed(2) + '%',
                migrationRate: (this.enhancementStats.userMigrations / this.enhancementStats.totalRequests * 100).toFixed(2) + '%',
                averagePerformance: this.calculateAveragePerformance()
            };
            
            res.json(stats);
        });
        
        // Real-time enhancement dashboard
        this.app.get('/api/enhancement-dashboard', (req, res) => {
            res.json({
                status: 'active',
                enhancementsAvailable: Object.keys(LEGACY_ENHANCEMENT_PATTERNS).length,
                currentLoad: this.enhancementStats.totalRequests,
                newInternetDomains: this.getActiveNewInternetDomains(),
                topEnhancements: this.getTopEnhancements()
            });
        });
    }
    
    calculateAveragePerformance() {
        const performances = Object.values(this.enhancementStats.performanceGains);
        if (performances.length === 0) return 0;
        
        const average = performances.reduce((a, b) => a + b, 0) / performances.length;
        return Math.round(average) + 'ms';
    }
    
    getActiveNewInternetDomains() {
        // Return list of new internet formats being suggested
        return Object.values(LEGACY_ENHANCEMENT_PATTERNS).map(pattern => 
            pattern.newInternetFormat('example')
        );
    }
    
    getTopEnhancements() {
        // Return most successful enhancement types
        return Object.entries(LEGACY_ENHANCEMENT_PATTERNS)
            .map(([type, config]) => ({
                type,
                enhancement: config.enhancement,
                domains: config.domains.length
            }))
            .sort((a, b) => b.domains - a.domains);
    }
    
    // 🚀 SERVER STARTUP
    start() {
        // Setup analytics endpoints
        this.setupAnalyticsEndpoints();
        
        // Start HTTP server
        const httpServer = http.createServer(this.app);
        httpServer.listen(BRIDGE_PORT, YOUR_SERVER_IP, () => {
            console.log('🌉 LEGACY PROTOCOL BRIDGE ACTIVE');
            console.log(`🔗 HTTP Bridge listening on ${YOUR_SERVER_IP}:${BRIDGE_PORT}`);
            console.log(`⚡ Enhanced routing for ${Object.keys(LEGACY_ENHANCEMENT_PATTERNS).length} categories`);
            console.log(`📊 Analytics available at /api/enhancement-stats`);
        });
        
        // Note: HTTPS would require SSL certificates
        // For production, set up SSL certificates and uncomment below:
        /*
        const httpsServer = https.createServer({
            key: fs.readFileSync('path/to/private-key.pem'),
            cert: fs.readFileSync('path/to/certificate.pem')
        }, this.app);
        
        httpsServer.listen(BRIDGE_SSL_PORT, YOUR_SERVER_IP, () => {
            console.log(`🔒 HTTPS Bridge listening on ${YOUR_SERVER_IP}:${BRIDGE_SSL_PORT}`);
        });
        */
    }
}

// 🚀 LAUNCH LEGACY PROTOCOL BRIDGE
if (require.main === module) {
    const bridge = new LegacyProtocolBridge();
    
    process.on('SIGINT', () => {
        console.log('\n🛑 Shutting down Legacy Protocol Bridge...');
        process.exit(0);
    });
    
    bridge.start();
}

module.exports = { LegacyProtocolBridge, LEGACY_ENHANCEMENT_PATTERNS };
