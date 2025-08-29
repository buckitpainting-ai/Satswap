// 🌐 REVOLUTIONARY DOMAIN REGISTRY CONFIGURATION
// Complete TLD Universe + Lifetime Ownership System

const DOMAIN_CONFIG = {
    // 🚀 MASSIVE TLD EXPANSION - ALL LOGICAL TLDs
    supportedTLDs: [
        // 🏆 TIER 1: PREMIUM BLOCKCHAIN TLDs
        {
            tld: 'btc',
            name: 'Bitcoin Domains',
            description: 'Bitcoin ecosystem domains for BTC projects',
            icon: '₿',
            color: '#f7931a',
            tier: 'premium',
            annualPrice: 25,
            lifetimePrice: 250, // 10x annual = lifetime
            operationalCost: 1.00
        },
        {
            tld: 'eth',
            name: 'Ethereum Domains', 
            description: 'Ethereum ecosystem domains for ETH projects',
            icon: 'Ξ',
            color: '#627eea',
            tier: 'premium',
            annualPrice: 20,
            lifetimePrice: 200,
            operationalCost: 1.00
        },
        {
            tld: 'sol',
            name: 'Solana Domains',
            description: 'Solana ecosystem domains for SOL projects',
            icon: '☀',
            color: '#9945ff',
            tier: 'premium',
            annualPrice: 15,
            lifetimePrice: 150,
            operationalCost: 1.00
        },
        
        // 🥈 TIER 2: MAJOR BLOCKCHAIN TLDs
        {
            tld: 'icp',
            name: 'Internet Computer Domains',
            description: 'IC ecosystem domains - native Web3',
            icon: '∞',
            color: '#3b00b9',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 0.50
        },
        {
            tld: 'zen',
            name: 'ZEN Domains',
            description: 'Peaceful DeFi domains for meditation and balance',
            icon: '🧘',
            color: '#00a7d4',
            tier: 'standard',
            annualPrice: 10,
            lifetimePrice: 100,
            operationalCost: 0.50
        },
        {
            tld: 'matic',
            name: 'Polygon Domains',
            description: 'Polygon ecosystem domains',
            icon: '⬟',
            color: '#8247e5',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        {
            tld: 'arb',
            name: 'Arbitrum Domains',
            description: 'Arbitrum Layer 2 domains',
            icon: '🌉',
            color: '#28a0f0',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        {
            tld: 'op',
            name: 'Optimism Domains',
            description: 'Optimism Layer 2 domains',
            icon: '🔴',
            color: '#ff0420',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        {
            tld: 'avax',
            name: 'Avalanche Domains',
            description: 'Avalanche ecosystem domains',
            icon: '🏔️',
            color: '#e84142',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        {
            tld: 'dot',
            name: 'Polkadot Domains',
            description: 'Polkadot ecosystem domains',
            icon: '⚫',
            color: '#e6007a',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        {
            tld: 'atom',
            name: 'Cosmos Domains',
            description: 'Cosmos ecosystem domains',
            icon: '⚛️',
            color: '#2e3148',
            tier: 'standard',
            annualPrice: 12,
            lifetimePrice: 120,
            operationalCost: 1.00
        },
        
        // 🥉 TIER 3: DEFI/CRYPTO TLDs - COMPETITIVE PRICING
        {
            tld: 'defi',
            name: 'DeFi Domains',
            description: 'Decentralized Finance projects',
            icon: '🏦',
            color: '#00ff88',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'nft',
            name: 'NFT Domains',
            description: 'NFT projects and marketplaces',
            icon: '🎨',
            color: '#ff6b6b',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'dao',
            name: 'DAO Domains',
            description: 'Decentralized Autonomous Organizations',
            icon: '🏛️',
            color: '#4ecdc4',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'web3',
            name: 'Web3 Domains',
            description: 'Next generation internet applications',
            icon: '🌐',
            color: '#667eea',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'crypto',
            name: 'Crypto Domains',
            description: 'General cryptocurrency projects',
            icon: '🪙',
            color: '#f093fb',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'dex',
            name: 'DEX Domains',
            description: 'Decentralized exchanges',
            icon: '🔄',
            color: '#4facfe',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        {
            tld: 'swap',
            name: 'Swap Domains',
            description: 'Token swapping platforms',
            icon: '↔️',
            color: '#43e97b',
            tier: 'competitive',
            annualPrice: 8,
            lifetimePrice: 80,
            operationalCost: 0.50
        },
        
        // 🏪 TIER 4: BUSINESS/COMMERCIAL TLDs - ULTRA COMPETITIVE
        {
            tld: 'shop',
            name: 'Shop Domains',
            description: 'E-commerce and shopping platforms',
            icon: '🛍️',
            color: '#ff9a9e',
            tier: 'ultra-competitive',
            annualPrice: 6,
            lifetimePrice: 60,
            operationalCost: 0.50
        },
        {
            tld: 'store',
            name: 'Store Domains',
            description: 'Online stores and marketplaces',
            icon: '🏪',
            color: '#fecfef',
            tier: 'ultra-competitive',
            annualPrice: 6,
            lifetimePrice: 60,
            operationalCost: 0.50
        },
        {
            tld: 'app',
            name: 'App Domains',
            description: 'Applications and software',
            icon: '📱',
            color: '#667eea',
            tier: 'ultra-competitive',
            annualPrice: 6,
            lifetimePrice: 60,
            operationalCost: 0.50
        },
        {
            tld: 'game',
            name: 'Game Domains',
            description: 'Gaming platforms and projects',
            icon: '🎮',
            color: '#764ba2',
            tier: 'ultra-competitive',
            annualPrice: 6,
            lifetimePrice: 60,
            operationalCost: 0.50
        },
        {
            tld: 'ai',
            name: 'AI Domains',
            description: 'Artificial Intelligence projects',
            icon: '🤖',
            color: '#667eea',
            tier: 'ultra-competitive',
            annualPrice: 6,
            lifetimePrice: 60,
            operationalCost: 0.50
        },
        
        // 🎯 TIER 5: FUN/CREATIVE TLDs - BUDGET FRIENDLY
        {
            tld: 'meme',
            name: 'Meme Domains',
            description: 'Meme coins and fun projects',
            icon: '😂',
            color: '#ff6b6b',
            tier: 'budget',
            annualPrice: 5,
            lifetimePrice: 50,
            operationalCost: 0.50
        },
        {
            tld: 'fun',
            name: 'Fun Domains',
            description: 'Entertainment and fun projects',
            icon: '🎉',
            color: '#4ecdc4',
            tier: 'budget',
            annualPrice: 5,
            lifetimePrice: 50,
            operationalCost: 0.50
        },
        {
            tld: 'cool',
            name: 'Cool Domains',
            description: 'Cool and trendy projects',
            icon: '😎',
            color: '#45b7d1',
            tier: 'budget',
            annualPrice: 5,
            lifetimePrice: 50,
            operationalCost: 0.50
        },
        {
            tld: 'space',
            name: 'Space Domains',
            description: 'Space and cosmic themed projects',
            icon: '🚀',
            color: '#667eea',
            tier: 'budget',
            annualPrice: 5,
            lifetimePrice: 50,
            operationalCost: 0.50
        },
        
        // 🍕 TIER 6: LIFESTYLE/BRAND TLDs - MASS MARKET
        {
            tld: 'pizza',
            name: 'Pizza Domains',
            description: 'Food and restaurant domains',
            icon: '🍕',
            color: '#ff6b35',
            tier: 'mass-market',
            annualPrice: 4,
            lifetimePrice: 40,
            operationalCost: 0.50
        },
        {
            tld: 'coffee',
            name: 'Coffee Domains',
            description: 'Coffee shops and cafes',
            icon: '☕',
            color: '#8b4513',
            tier: 'mass-market',
            annualPrice: 4,
            lifetimePrice: 40,
            operationalCost: 0.50
        },
        {
            tld: 'music',
            name: 'Music Domains',
            description: 'Musicians and music platforms',
            icon: '🎵',
            color: '#ff6b6b',
            tier: 'mass-market',
            annualPrice: 4,
            lifetimePrice: 40,
            operationalCost: 0.50
        },
        {
            tld: 'art',
            name: 'Art Domains',
            description: 'Artists and art platforms',
            icon: '🎨',
            color: '#4ecdc4',
            tier: 'mass-market',
            annualPrice: 4,
            lifetimePrice: 40,
            operationalCost: 0.50
        },
        {
            tld: 'photo',
            name: 'Photo Domains',
            description: 'Photography and visual content',
            icon: '📸',
            color: '#667eea',
            tier: 'mass-market',
            annualPrice: 4,
            lifetimePrice: 40,
            operationalCost: 0.50
        }
    ],

    // 💰 LIFETIME OWNERSHIP ADVANTAGE
    ownershipOptions: {
        annual: {
            name: 'Annual Subscription',
            description: 'Pay yearly, traditional model',
            icon: '📅',
            renewable: true,
            benefit: 'Lower upfront cost'
        },
        lifetime: {
            name: 'Lifetime Ownership',
            description: 'Pay once, own forever - IC advantage!',
            icon: '♾️',
            renewable: false,
            benefit: 'Never pay again! True ownership NFT',
            advantage: '10x better than traditional domains'
        }
    },

    // 📊 COMPETITIVE ANALYSIS
    competitorComparison: {
        traditional: {
            '.com': { provider: 'GoDaddy', annual: 15, lifetime: 'Not available' },
            '.net': { provider: 'Namecheap', annual: 12, lifetime: 'Not available' },
            '.org': { provider: 'Porkbun', annual: 8, lifetime: 'Not available' }
        },
        ourAdvantage: {
            lifetimeOwnership: true,
            nftOwnership: true,
            crossChainResolution: true,
            noRenewalFees: true,
            realOwnership: true
        }
    },

    // 🎯 PRICING STRATEGY EXPLANATION
    pricingStrategy: {
        principle: 'Lifetime ownership + competitive annual pricing',
        lifetimeMultiplier: 10, // Lifetime = 10x annual
        profitMargin: '400-800%', // $1 cost → $4-8 price
        competitiveAdvantage: '90% lower operational costs than traditional DNS'
    }
            icon: 'Ξ',
            color: '#627eea',
            basePrice: 25,
            multiplier: 2.5,
            featured: true
        },
        {
            tld: 'sol',
            name: 'Solana Domains',
            description: 'Solana ecosystem domains for SOL projects',
            icon: '☀',
            color: '#9945ff',
            basePrice: 25,
            multiplier: 2.0,
            featured: true
        },
        {
            tld: 'icp',
            name: 'Internet Computer Domains',
            description: 'IC ecosystem domains for ICP projects',
            icon: '∞',
            color: '#3b00b9',
            basePrice: 25,
            multiplier: 1.0,
            featured: false
        }
    ],

    // 💰 PRICING TIERS
    pricingTiers: {
        'legendary': {
            name: 'Legendary',
            minPrice: 1000000,
            description: 'Ultra-rare domains that define the space',
            color: '#ffd700',
            icon: '👑',
            examples: ['god.zen', 'peace.zen', 'money.btc', 'crypto.eth']
        },
        'ultra-premium': {
            name: 'Ultra Premium',
            minPrice: 500000,
            description: 'Extremely valuable single-word domains',
            color: '#ff6b6b',
            icon: '💎',
            examples: ['btc.btc', 'eth.eth', 'sol.sol', 'zen.zen']
        },
        'premium': {
            name: 'Premium',
            minPrice: 100000,
            description: 'High-value ecosystem domains',
            color: '#8b5cf6',
            icon: '🏆',
            examples: ['bitcoin.btc', 'ethereum.eth', 'solana.sol']
        },
        'premium-keyword': {
            name: 'Premium Keyword',
            minPrice: 5000,
            description: 'Popular DeFi and crypto keywords',
            color: '#06d6a0',
            icon: '⭐',
            examples: ['trade.btc', 'swap.eth', 'defi.sol', 'nft.zen']
        },
        'two-char': {
            name: 'Two Character',
            minPrice: 50000,
            description: 'Extremely rare 2-character domains',
            color: '#f59e0b',
            icon: '🔥',
            examples: ['ai.zen', 'go.btc', 'me.eth', 'to.sol']
        },
        'short': {
            name: 'Short (3-4 chars)',
            minPrice: 1000,
            description: 'Valuable short domains',
            color: '#3b82f6',
            icon: '💫',
            examples: ['app.zen', 'pay.btc', 'dao.eth', 'dex.sol']
        },
        'standard': {
            name: 'Standard',
            minPrice: 25,
            description: 'Regular domains for everyone',
            color: '#6b7280',
            icon: '📝',
            examples: ['myproject.zen', 'company.btc', 'startup.eth']
        }
    },

    // 🏆 PREMIUM AUCTION DOMAINS
    premiumAuctions: [
        // .btc legendary domains
        { domain: 'bitcoin.btc', startPrice: 1000000, category: 'legendary', featured: true },
        { domain: 'satoshi.btc', startPrice: 500000, category: 'ultra-premium', featured: true },
        { domain: 'lightning.btc', startPrice: 250000, category: 'premium', featured: true },
        { domain: 'hodl.btc', startPrice: 100000, category: 'premium', featured: false },
        { domain: 'mining.btc', startPrice: 75000, category: 'premium', featured: false },
        { domain: 'wallet.btc', startPrice: 50000, category: 'premium-keyword', featured: false },
        { domain: 'pay.btc', startPrice: 25000, category: 'premium-keyword', featured: false },
        { domain: 'btc.btc', startPrice: 750000, category: 'ultra-premium', featured: true },
        
        // .eth legendary domains
        { domain: 'ethereum.eth', startPrice: 750000, category: 'legendary', featured: true },
        { domain: 'vitalik.eth', startPrice: 300000, category: 'ultra-premium', featured: true },
        { domain: 'defi.eth', startPrice: 200000, category: 'premium', featured: true },
        { domain: 'nft.eth', startPrice: 150000, category: 'premium', featured: false },
        { domain: 'web3.eth', startPrice: 100000, category: 'premium', featured: false },
        { domain: 'uniswap.eth', startPrice: 500000, category: 'ultra-premium', featured: true },
        { domain: 'metamask.eth', startPrice: 200000, category: 'premium', featured: false },
        { domain: 'eth.eth', startPrice: 600000, category: 'ultra-premium', featured: true },
        
        // .sol legendary domains
        { domain: 'solana.sol', startPrice: 400000, category: 'legendary', featured: true },
        { domain: 'phantom.sol', startPrice: 150000, category: 'premium', featured: true },
        { domain: 'jupiter.sol', startPrice: 100000, category: 'premium', featured: false },
        { domain: 'raydium.sol', startPrice: 75000, category: 'premium', featured: false },
        { domain: 'serum.sol', startPrice: 50000, category: 'premium-keyword', featured: false },
        { domain: 'orca.sol', startPrice: 40000, category: 'premium-keyword', featured: false },
        { domain: 'sol.sol', startPrice: 500000, category: 'ultra-premium', featured: true },
        
        // .zen legendary domains
        { domain: 'peace.zen', startPrice: 25000, category: 'legendary', featured: true },
        { domain: 'calm.zen', startPrice: 20000, category: 'premium', featured: true },
        { domain: 'meditate.zen', startPrice: 15000, category: 'premium', featured: false },
        { domain: 'balance.zen', startPrice: 10000, category: 'premium-keyword', featured: false },
        { domain: 'harmony.zen', startPrice: 8000, category: 'premium-keyword', featured: false },
        { domain: 'wisdom.zen', startPrice: 6000, category: 'premium-keyword', featured: false },
        { domain: 'zen.zen', startPrice: 100000, category: 'ultra-premium', featured: true },
        { domain: 'love.zen', startPrice: 50000, category: 'premium', featured: true },
        
        // .icp domains
        { domain: 'internet.icp', startPrice: 100000, category: 'premium', featured: false },
        { domain: 'computer.icp', startPrice: 75000, category: 'premium', featured: false },
        { domain: 'canister.icp', startPrice: 25000, category: 'premium-keyword', featured: false },
        { domain: 'dfinity.icp', startPrice: 200000, category: 'premium', featured: false },
        { domain: 'icp.icp', startPrice: 300000, category: 'ultra-premium', featured: false }
    ],

    // 🔒 RESERVED DOMAINS (Polyglot Ecosystem)
    reservedDomains: [
        // Core ecosystem
        'polyglot', 'zenswap', 'zenwallet', 'zennft', 'zenlaunch', 
        'zengaming', 'zenbridge', 'zendefi', 'zenanalytics',
        
        // Admin/system
        'admin', 'api', 'www', 'mail', 'ftp', 'dns', 'root',
        'system', 'config', 'backup', 'test', 'dev', 'staging',
        
        // Common protocols
        'http', 'https', 'tcp', 'udp', 'ip', 'dns', 'ssl', 'tls'
    ],

    // 🎯 PREMIUM KEYWORDS (Higher pricing)
    premiumKeywords: [
        // DeFi terms
        'trade', 'swap', 'defi', 'yield', 'stake', 'farm', 'pool',
        'liquidity', 'bridge', 'vault', 'protocol', 'token',
        
        // Crypto terms
        'crypto', 'blockchain', 'bitcoin', 'ethereum', 'solana',
        'nft', 'dao', 'web3', 'metaverse', 'dapp', 'smart',
        
        // Financial terms
        'bank', 'pay', 'payment', 'money', 'finance', 'loan',
        'credit', 'invest', 'portfolio', 'wealth', 'fund',
        
        // Popular short terms
        'app', 'api', 'buy', 'sell', 'send', 'get', 'go', 'me',
        'my', 'the', 'new', 'best', 'top', 'pro', 'max'
    ],

    // 🎨 DOMAIN CATEGORIES
    categories: [
        {
            id: 'defi',
            name: 'DeFi',
            description: 'Decentralized Finance projects',
            icon: '💰',
            keywords: ['swap', 'trade', 'defi', 'yield', 'stake']
        },
        {
            id: 'nft',
            name: 'NFT & Gaming',
            description: 'NFT collections and gaming projects',
            icon: '🎮',
            keywords: ['nft', 'game', 'art', 'collectible', 'metaverse']
        },
        {
            id: 'dao',
            name: 'DAO & Governance',
            description: 'Decentralized organizations',
            icon: '🏛️',
            keywords: ['dao', 'gov', 'vote', 'community', 'collective']
        },
        {
            id: 'infrastructure',
            name: 'Infrastructure',
            description: 'Blockchain infrastructure projects',
            icon: '🔧',
            keywords: ['node', 'validator', 'rpc', 'api', 'bridge']
        },
        {
            id: 'personal',
            name: 'Personal',
            description: 'Personal branding and portfolios',
            icon: '👤',
            keywords: ['portfolio', 'blog', 'personal', 'profile']
        }
    ],

    // ⚙️ SYSTEM SETTINGS
    settings: {
        // Domain validation
        minDomainLength: 1,
        maxDomainLength: 63,
        allowedCharacters: /^[a-z0-9-]+$/,
        
        // Pricing
        renewalMultiplier: 0.8, // 80% of original price for renewal
        bulkDiscountThreshold: 5, // 5+ domains
        bulkDiscountRate: 0.15, // 15% discount
        
        // Auctions
        defaultAuctionDuration: 7 * 24 * 60 * 60 * 1000, // 7 days
        bidExtensionTime: 5 * 60 * 1000, // 5 minutes
        minimumBidIncrement: 0.05, // 5% minimum increase
        
        // NFT metadata
        imageFormat: 'svg',
        descriptionTemplate: 'Decentralized blockchain domain: {domain}',
        
        // Marketplace integration
        marketplaceFee: 0.025, // 2.5% marketplace fee
        royaltyFee: 0.05, // 5% royalty to original creator
        
        // Revenue sharing
        ecosystemShare: 0.1, // 10% to Polyglot ecosystem
        developmentShare: 0.05, // 5% to development fund
        marketingShare: 0.05 // 5% to marketing fund
    }
};

// Export configuration
if (typeof window !== 'undefined') {
    window.DOMAIN_CONFIG = DOMAIN_CONFIG;
}

if (typeof module !== 'undefined' && module.exports) {
    module.exports = DOMAIN_CONFIG;
}
