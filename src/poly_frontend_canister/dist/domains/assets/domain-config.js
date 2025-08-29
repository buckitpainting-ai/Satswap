// 🌐 DOMAIN REGISTRY CONFIGURATION
// Multi-TLD Blockchain Domain System Configuration

const DOMAIN_CONFIG = {
    // 🏗️ SUPPORTED TLDs
    supportedTLDs: [
        {
            tld: 'zen',
            name: 'ZEN Domains',
            description: 'Peaceful DeFi domains for meditation and balance',
            icon: '🧘',
            color: '#00a7d4',
            basePrice: 25,
            multiplier: 1.5,
            featured: true
        },
        {
            tld: 'btc',
            name: 'Bitcoin Domains',
            description: 'Bitcoin ecosystem domains for BTC projects',
            icon: '₿',
            color: '#f7931a',
            basePrice: 25,
            multiplier: 3.0,
            featured: true
        },
        {
            tld: 'eth',
            name: 'Ethereum Domains',
            description: 'Ethereum ecosystem domains for ETH projects',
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
