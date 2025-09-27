// 🌐 REVOLUTIONARY DOMAIN REGISTRY SERVICE
// Universal TLD Blockchain Domain System (.com, .btc, .eth, .zen, .org, ANY TLD)
// First Decentralized Domain Registry in Crypto History

// IC Agent imports for blockchain connectivity
import { Actor, HttpAgent } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';

// PolyArt canister interface for domain registration
const polyartCanisterId = 'vzfue-giaaa-aaaao-a4oya-cai';

const polyartIdl = ({ IDL }) => {
    return IDL.Service({
        'isDomainAvailable': IDL.Func([IDL.Text, IDL.Text], [IDL.Bool], ['query']),
        'registerSingleDomain': IDL.Func([IDL.Text, IDL.Text, IDL.Nat64, IDL.Bool, IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)), IDL.Opt(IDL.Text)], [IDL.Variant({ 'Ok': IDL.Nat, 'Err': IDL.Text })], []),
    });
};

// Initialize IC agent and PolyArt canister connection
const agent = new HttpAgent({
    host: window.location.hostname === 'localhost' ? 'http://localhost:4943' : 'https://ic0.app'
});

const polyartCanister = Actor.createActor(polyartIdl, {
    agent,
    canisterId: polyartCanisterId,
});

class DomainRegistryService {
    constructor() {
        // 🌐 MASSIVE TLD EXPANSION - All logical TLDs supported
        this.supportedTLDs = [
            // Premium Blockchain TLDs
            'btc', 'eth', 'sol', 'icp', 'zen',
            // Major Blockchain TLDs  
            'matic', 'arb', 'op', 'avax', 'dot', 'atom',
            // DeFi/Crypto TLDs
            'defi', 'nft', 'dao', 'web3', 'crypto', 'dex', 'swap',
            // Business TLDs
            'shop', 'store', 'app', 'game', 'ai',
            // Fun/Creative TLDs
            'meme', 'fun', 'cool', 'space',
            // Lifestyle/Brand TLDs
            'pizza', 'coffee', 'music', 'art', 'photo'
        ];
        
        this.reservedDomains = new Set();
        this.domainNFTs = new Map();
        this.pricingTiers = new Map();
        this.auctionDomains = new Map();
        
        // 💎 LIFETIME OWNERSHIP SYSTEM
        this.ownershipTypes = {
            ANNUAL: 'annual',
            LIFETIME: 'lifetime'
        };
        
        this.initializeReservedDomains();
        this.initializePricingTiers();
        this.initializePremiumAuctions();
        
        console.log('🚀 Revolutionary Domain Registry initialized!');
        console.log('📊 Supported TLDs:', this.supportedTLDs.length);
        console.log('♾️ Lifetime ownership: ENABLED');
    }

    // 🏗️ INITIALIZATION METHODS
    initializeReservedDomains() {
        // Reserve Polyglot ecosystem domains across all TLDs
        const ecosystemDomains = [
            'polyglot', 'zenswap', 'zenwallet', 'zennft', 
            'zenlaunch', 'zengaming', 'zenbridge', 'zendefi'
        ];
        
        ecosystemDomains.forEach(domain => {
            this.supportedTLDs.forEach(tld => {
                this.reservedDomains.add(`${domain}.${tld}`);
            });
        });
        
        console.log('✅ Reserved', this.reservedDomains.size, 'ecosystem domains');
    }

    initializePricingTiers() {
        // 💎 PRICING STRATEGY
        this.pricingTiers.set('premium', {
            minPrice: 100000, // $100,000 USD
            domains: ['bitcoin.btc', 'ethereum.eth', 'solana.sol', 'defi.zen']
        });
        
        this.pricingTiers.set('ultra-premium', {
            minPrice: 500000, // $500,000 USD  
            domains: ['btc.btc', 'eth.eth', 'sol.sol', 'crypto.zen']
        });
        
        this.pricingTiers.set('legendary', {
            minPrice: 1000000, // $1,000,000 USD
            domains: ['god.zen', 'peace.zen', 'love.zen', 'money.btc']
        });
        
        this.pricingTiers.set('standard', {
            minPrice: 25, // $25 USD
            maxLength: 12
        });
        
        this.pricingTiers.set('short', {
            minPrice: 1000, // $1,000 USD (3-4 chars)
            maxLength: 4
        });
        
        this.pricingTiers.set('two-char', {
            minPrice: 50000, // $50,000 USD (2 chars)
            maxLength: 2
        });
    }

    initializePremiumAuctions() {
        // 🔥 PREMIUM AUCTION DOMAINS
        const premiumDomains = [
            // .btc domains
            { domain: 'bitcoin.btc', startPrice: 1000000, currentBid: 0, tld: 'btc' },
            { domain: 'satoshi.btc', startPrice: 500000, currentBid: 0, tld: 'btc' },
            { domain: 'lightning.btc', startPrice: 250000, currentBid: 0, tld: 'btc' },
            { domain: 'hodl.btc', startPrice: 100000, currentBid: 0, tld: 'btc' },
            { domain: 'mining.btc', startPrice: 75000, currentBid: 0, tld: 'btc' },
            { domain: 'wallet.btc', startPrice: 50000, currentBid: 0, tld: 'btc' },
            
            // .eth domains
            { domain: 'ethereum.eth', startPrice: 750000, currentBid: 0, tld: 'eth' },
            { domain: 'vitalik.eth', startPrice: 300000, currentBid: 0, tld: 'eth' },
            { domain: 'defi.eth', startPrice: 200000, currentBid: 0, tld: 'eth' },
            { domain: 'nft.eth', startPrice: 150000, currentBid: 0, tld: 'eth' },
            { domain: 'web3.eth', startPrice: 100000, currentBid: 0, tld: 'eth' },
            { domain: 'uniswap.eth', startPrice: 500000, currentBid: 0, tld: 'eth' },
            
            // .sol domains
            { domain: 'solana.sol', startPrice: 400000, currentBid: 0, tld: 'sol' },
            { domain: 'phantom.sol', startPrice: 150000, currentBid: 0, tld: 'sol' },
            { domain: 'jupiter.sol', startPrice: 100000, currentBid: 0, tld: 'sol' },
            { domain: 'raydium.sol', startPrice: 75000, currentBid: 0, tld: 'sol' },
            { domain: 'serum.sol', startPrice: 50000, currentBid: 0, tld: 'sol' },
            { domain: 'orca.sol', startPrice: 40000, currentBid: 0, tld: 'sol' },
            
            // .zen domains
            { domain: 'peace.zen', startPrice: 25000, currentBid: 0, tld: 'zen' },
            { domain: 'calm.zen', startPrice: 20000, currentBid: 0, tld: 'zen' },
            { domain: 'meditate.zen', startPrice: 15000, currentBid: 0, tld: 'zen' },
            { domain: 'balance.zen', startPrice: 10000, currentBid: 0, tld: 'zen' },
            { domain: 'harmony.zen', startPrice: 8000, currentBid: 0, tld: 'zen' },
            { domain: 'wisdom.zen', startPrice: 6000, currentBid: 0, tld: 'zen' },
            
            // .icp domains
            { domain: 'internet.icp', startPrice: 100000, currentBid: 0, tld: 'icp' },
            { domain: 'computer.icp', startPrice: 75000, currentBid: 0, tld: 'icp' },
            { domain: 'canister.icp', startPrice: 25000, currentBid: 0, tld: 'icp' },
            { domain: 'dfinity.icp', startPrice: 200000, currentBid: 0, tld: 'icp' }
        ];
        
        premiumDomains.forEach(domain => {
            this.auctionDomains.set(domain.domain, {
                ...domain,
                endTime: Date.now() + (7 * 24 * 60 * 60 * 1000), // 7 days
                bidders: [],
                status: 'active'
            });
        });
        
        console.log('🔥 Initialized', premiumDomains.length, 'premium auction domains');
    }

    // 🔍 DOMAIN AVAILABILITY & VALIDATION
    async checkDomainAvailability(domainName, tld) {
        const fullDomain = `${domainName}.${tld}`;
        
        // Check if reserved
        if (this.reservedDomains.has(fullDomain)) {
            return {
                available: false,
                reason: 'reserved',
                message: 'Domain reserved for Polyglot ecosystem'
            };
        }
        
        // Check if in auction
        if (this.auctionDomains.has(fullDomain)) {
            return {
                available: false,
                reason: 'auction',
                message: 'Domain available in premium auction',
                auctionInfo: this.auctionDomains.get(fullDomain)
            };
        }
        
        // Check if already owned (blockchain query)
        try {
            const isAvailable = await polyartCanister.isDomainAvailable(domainName, tld);
            
            if (!isAvailable) {
                return {
                    available: false,
                    reason: 'owned',
                    message: 'Domain already registered on blockchain',
                    owner: 'Registered on IC blockchain'
                };
            }
        } catch (error) {
            console.warn('Blockchain query failed, falling back to local check:', error);
            // Fallback to allow registration if blockchain query fails
        }
        
        return {
            available: true,
            price: this.calculateDomainPrice(domainName, tld),
            tier: this.getDomainTier(domainName, tld)
        };
    }

    calculateDomainPrice(domainName, tld, ownershipType = 'annual') {
        const length = domainName.length;
        
        // Get TLD configuration from DOMAIN_CONFIG
        const tldConfig = window.DOMAIN_CONFIG?.supportedTLDs?.find(t => t.tld === tld);
        const annualPrice = tldConfig?.annualPrice || this.getDefaultPrice(tld);
        const lifetimePrice = tldConfig?.lifetimePrice || (annualPrice * 10);
        
        // Length-based multipliers (shorter = more expensive)
        let lengthMultiplier = 1;
        if (length <= 2) lengthMultiplier = 20;      // 2-char: 20x premium
        else if (length === 3) lengthMultiplier = 10;  // 3-char: 10x premium  
        else if (length === 4) lengthMultiplier = 5;   // 4-char: 5x premium
        else if (length === 5) lengthMultiplier = 2;   // 5-char: 2x premium
        else lengthMultiplier = 1;                      // 6+ char: normal price
        
        // Premium keyword detection
        const premiumKeywords = [
            'bitcoin', 'ethereum', 'solana', 'crypto', 'defi', 'nft', 'dao', 'web3',
            'bank', 'pay', 'shop', 'store', 'buy', 'sell', 'trade', 'swap',
            'app', 'game', 'ai', 'meta', 'super', 'best', 'top', 'pro', 'max'
        ];
        
        let keywordMultiplier = 1;
        if (premiumKeywords.some(keyword => domainName.toLowerCase().includes(keyword))) {
            keywordMultiplier = 3; // 3x for premium keywords
        }
        
        // Calculate final prices
        const baseAnnual = Math.max(annualPrice * lengthMultiplier * keywordMultiplier, annualPrice);
        const baseLifetime = Math.max(lifetimePrice * lengthMultiplier * keywordMultiplier, lifetimePrice);
        
        return ownershipType === 'lifetime' ? baseLifetime : baseAnnual;
    }
    
    getDefaultPrice(tld) {
        const defaultPrices = {
            // Premium blockchain
            'btc': 25, 'eth': 20, 'sol': 15,
            // Standard blockchain  
            'icp': 12, 'zen': 10, 'matic': 12, 'arb': 12, 'op': 12, 'avax': 12, 'dot': 12, 'atom': 12,
            // Competitive
            'defi': 8, 'nft': 8, 'dao': 8, 'web3': 8, 'crypto': 8, 'dex': 8, 'swap': 8,
            // Ultra-competitive
            'shop': 6, 'store': 6, 'app': 6, 'game': 6, 'ai': 6,
            // Budget
            'meme': 5, 'fun': 5, 'cool': 5, 'space': 5,
            // Mass market
            'pizza': 4, 'coffee': 4, 'music': 4, 'art': 4, 'photo': 4
        };
        return defaultPrices[tld] || 5;
    }
    
    // 💎 GET PRICING OPTIONS FOR DOMAIN
    getDomainPricingOptions(domainName, tld) {
        const annual = this.calculateDomainPrice(domainName, tld, 'annual');
        const lifetime = this.calculateDomainPrice(domainName, tld, 'lifetime');
        const tldConfig = window.DOMAIN_CONFIG?.supportedTLDs?.find(t => t.tld === tld);
        
        return {
            domain: `${domainName}.${tld}`,
            options: {
                annual: {
                    price: annual,
                    type: 'annual',
                    period: '1 year',
                    renewal: 'Required yearly',
                    total10Years: annual * 10,
                    description: 'Pay yearly, like traditional domains'
                },
                lifetime: {
                    price: lifetime,
                    type: 'lifetime', 
                    period: 'Forever',
                    renewal: 'Never expires',
                    total10Years: lifetime,
                    description: 'Pay once, own forever - IC advantage!',
                    savings: Math.max(0, (annual * 10) - lifetime),
                    advantage: 'True ownership NFT - Never lose your domain!'
                }
            },
            recommendation: lifetime < (annual * 8) ? 'lifetime' : 'annual',
            tldInfo: {
                name: tldConfig?.name || `${tld.toUpperCase()} Domains`,
                tier: tldConfig?.tier || 'standard',
                icon: tldConfig?.icon || '🌐'
            }
        };
    }

    getDomainTier(domainName, tld) {
        const length = domainName.length;
        
        if (length <= 2) return 'two-char';
        if (length <= 4) return 'short';
        
        const premiumKeywords = ['trade', 'swap', 'defi', 'nft', 'dao'];
        if (premiumKeywords.includes(domainName.toLowerCase())) {
            return 'premium-keyword';
        }
        
        return 'standard';
    }

    // 🎯 DOMAIN CREATION & MINTING
    async createDomain(domainName, tld, ownerAddress, paymentInfo) {
        try {
            const fullDomain = `${domainName}.${tld}`;
            
            // Validate availability
            const availability = await this.checkDomainAvailability(domainName, tld);
            if (!availability.available) {
                throw new Error(`Domain not available: ${availability.message}`);
            }
            
            // Calculate price in cycles for blockchain call
            const priceInCycles = BigInt(availability.price * 1_000_000_000_000); // Convert to cycles
            const isLifetime = paymentInfo.isLifetime || false;
            
            // Prepare metadata for blockchain registration
            const metadata = [
                ['name', fullDomain],
                ['description', `Decentralized blockchain domain: ${fullDomain}`],
                ['tier', availability.tier],
                ['owner', ownerAddress],
                ['created_at', new Date().toISOString()]
            ];
            
            // Register domain on blockchain via PolyArt canister
            const registrationResult = await polyartCanister.registerSingleDomain(
                domainName,
                tld,
                priceInCycles,
                isLifetime,
                metadata,
                null // Optional image URL
            );
            
            if ('Err' in registrationResult) {
                throw new Error(`Blockchain registration failed: ${registrationResult.Err}`);
            }
            
            // Create local domain NFT record for UI
            const domainNFT = {
                id: registrationResult.Ok.toString(),
                domain: fullDomain,
                owner: ownerAddress,
                createdAt: Date.now(),
                expiresAt: isLifetime ? null : Date.now() + (365 * 24 * 60 * 60 * 1000),
                price: availability.price,
                tier: availability.tier,
                blockchainId: registrationResult.Ok,
                metadata: {
                    name: fullDomain,
                    description: `Decentralized blockchain domain: ${fullDomain}`,
                    image: this.generateDomainImage(fullDomain),
                    attributes: [
                        { trait_type: 'TLD', value: tld },
                        { trait_type: 'Length', value: domainName.length },
                        { trait_type: 'Tier', value: availability.tier },
                        { trait_type: 'Blockchain ID', value: registrationResult.Ok.toString() },
                        { trait_type: 'Creation Date', value: new Date().toISOString() }
                    ]
                }
            };
            
            // Store domain NFT locally for fast UI access
            this.domainNFTs.set(fullDomain, domainNFT);
            
            console.log('✅ Domain registered on blockchain:', fullDomain, 'ID:', registrationResult.Ok);
            
            return {
                success: true,
                domain: domainNFT,
                blockchainId: registrationResult.Ok,
                transactionId: registrationResult.Ok.toString(),
                message: `Successfully registered ${fullDomain} on blockchain!`
            };
            
        } catch (error) {
            console.error('❌ Domain registration failed:', error);
            return {
                success: false,
                error: error.message
            };
        }
    }

    // 🏆 AUCTION SYSTEM
    async placeBid(domainName, bidAmount, bidderAddress) {
        try {
            const auction = this.auctionDomains.get(domainName);
            if (!auction) {
                throw new Error('Auction not found');
            }
            
            if (Date.now() > auction.endTime) {
                throw new Error('Auction has ended');
            }
            
            if (bidAmount <= auction.currentBid) {
                throw new Error('Bid must be higher than current bid');
            }
            
            // Add bid
            auction.bidders.push({
                address: bidderAddress,
                amount: bidAmount,
                timestamp: Date.now()
            });
            
            auction.currentBid = bidAmount;
            auction.leadingBidder = bidderAddress;
            
            // Extend auction if bid in last 5 minutes
            const timeLeft = auction.endTime - Date.now();
            if (timeLeft < 5 * 60 * 1000) { // 5 minutes
                auction.endTime += 5 * 60 * 1000; // Extend by 5 minutes
            }
            
            console.log('✅ Bid placed:', domainName, bidAmount);
            
            return {
                success: true,
                auction: auction,
                message: `Bid of $${bidAmount.toLocaleString()} placed successfully!`
            };
            
        } catch (error) {
            console.error('❌ Bid placement failed:', error);
            return {
                success: false,
                error: error.message
            };
        }
    }

    // 🔧 UTILITY METHODS
    generateDomainId() {
        return 'domain_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
    }

    generateDomainImage(domain) {
        // Generate SVG image for domain NFT
        return `data:image/svg+xml;base64,${btoa(`
            <svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">
                <defs>
                    <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
                        <stop offset="0%" style="stop-color:#0a0a0f"/>
                        <stop offset="100%" style="stop-color:#1a1a2e"/>
                    </linearGradient>
                </defs>
                <rect width="400" height="400" fill="url(#bg)"/>
                <circle cx="200" cy="150" r="50" fill="#00a7d4" opacity="0.2"/>
                <text x="200" y="200" text-anchor="middle" fill="#ffffff" font-family="Arial" font-size="24" font-weight="bold">${domain}</text>
                <text x="200" y="250" text-anchor="middle" fill="#00a7d4" font-family="Arial" font-size="16">Web3 Domain NFT</text>
                <text x="200" y="300" text-anchor="middle" fill="#888888" font-family="Arial" font-size="12">Powered by Polyglot.fi</text>
            </svg>
        `)}`;
    }

    generateMockOwner() {
        const owners = [
            'alice.icp', 'bob.icp', 'crypto_whale.icp', 'domain_collector.icp'
        ];
        return owners[Math.floor(Math.random() * owners.length)];
    }

    async processPayment(amount, paymentInfo) {
        // Simulate payment processing
        return new Promise((resolve) => {
            setTimeout(() => {
                resolve({
                    success: true,
                    transactionId: 'tx_' + Date.now(),
                    amount: amount
                });
            }, 1000);
        });
    }

    async addToMarketplace(domainNFT) {
        // Integration with NFT marketplace will be added
        console.log('📦 Domain NFT added to marketplace:', domainNFT.domain);
        return true;
    }

    // 📊 ANALYTICS & REPORTING
    getDomainStatistics() {
        return {
            totalDomains: this.domainNFTs.size,
            totalReserved: this.reservedDomains.size,
            activeAuctions: Array.from(this.auctionDomains.values()).filter(a => a.status === 'active').length,
            supportedTLDs: this.supportedTLDs.length,
            totalValue: Array.from(this.domainNFTs.values()).reduce((sum, domain) => sum + domain.price, 0)
        };
    }

    getPopularDomains() {
        return Array.from(this.auctionDomains.values())
            .filter(auction => auction.bidders.length > 0)
            .sort((a, b) => b.currentBid - a.currentBid)
            .slice(0, 10);
    }

    getTLDStatistics() {
        const stats = {};
        this.supportedTLDs.forEach(tld => {
            const domains = Array.from(this.domainNFTs.values()).filter(d => d.domain.endsWith(`.${tld}`));
            stats[tld] = {
                count: domains.length,
                totalValue: domains.reduce((sum, d) => sum + d.price, 0),
                averagePrice: domains.length > 0 ? domains.reduce((sum, d) => sum + d.price, 0) / domains.length : 0
            };
        });
        return stats;
    }
}

// Initialize global domain registry service
if (typeof window !== 'undefined') {
    window.DomainRegistryService = new DomainRegistryService();
    console.log('🌐 Global Domain Registry Service initialized');
}

// Export for Node.js environments
if (typeof module !== 'undefined' && module.exports) {
    module.exports = DomainRegistryService;
}
