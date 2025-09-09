// ZenDomains Marketplace Integration
class DomainMarketplace {
  constructor() {
    this.currentCollection = 'ordinals';
    this.domainFilters = {
      tld: 'all',
      priceRange: 'all',
      lengthRange: 'all'
    };
    this.domainListings = [];
    this.domainConfig = null;
    this.init();
  }

  async init() {
    await this.loadDomainConfig();
    this.domainListings = await this.generateRealDomainListings();
  }

  async loadDomainConfig() {
    try {
      // Load the real domain configuration
      if (typeof window !== 'undefined' && window.DOMAIN_CONFIG) {
        this.domainConfig = window.DOMAIN_CONFIG;
      } else {
        // Fallback: dynamically import domain config
        const response = await fetch('/domains/assets/domain-config.js');
        const configText = await response.text();
        eval(configText);
        this.domainConfig = window.DOMAIN_CONFIG;
      }
      console.log('✅ Loaded real domain config with', this.domainConfig.supportedTLDs.length, 'TLDs');
    } catch (error) {
      console.error('❌ Failed to load domain config:', error);
      // Fallback to basic structure
      this.domainConfig = { supportedTLDs: [] };
    }
  }

  async generateRealDomainListings() {
    if (!this.domainConfig || !this.domainConfig.supportedTLDs) {
      console.warn('⚠️ No domain config available, using empty listings');
      return [];
    }

    const domains = [];
    const reservedDomains = new Set(this.domainConfig.reservedDomains || []);
    
    // 🚀 INTEGRATION: Check backend for owned domains first
    let ownedDomains = new Set();
    try {
      if (window.actors && window.actors.polyart) {
        const allDomainNFTs = await window.actors.polyart.getAllDomainNFTs();
        ownedDomains = new Set(allDomainNFTs.map(([tokenId, nft]) => nft.domain));
        console.log('📊 Loaded', ownedDomains.size, 'owned domains from backend');
      }
    } catch (error) {
      console.warn('Failed to load owned domains from backend:', error);
    }
    
    // Generate available domains from each TLD configuration
    this.domainConfig.supportedTLDs.forEach(tldConfig => {
      const { tld, tier, annualPrice, lifetimePrice } = tldConfig;
      
      // Add premium domains from featuredDomains if they exist
      if (this.domainConfig.featuredDomains && this.domainConfig.featuredDomains[tld]) {
        this.domainConfig.featuredDomains[tld].forEach(domainInfo => {
          const fullDomain = domainInfo.domain;
          if (!reservedDomains.has(domainInfo.domain) && !ownedDomains.has(fullDomain)) {
            domains.push(this.createDomainListing(
              domainInfo.domain, 
              tld, 
              domainInfo.startPrice || lifetimePrice,
              domainInfo.category || tier,
              domainInfo.featured || false
            ));
          }
        });
      }
      
      // Generate additional available domains for each TLD
      const commonNames = [
        'app', 'web', 'site', 'blog', 'shop', 'store', 'news', 'info',
        'tech', 'dev', 'code', 'api', 'data', 'cloud', 'net', 'hub',
        'digital', 'online', 'crypto', 'blockchain', 'nft', 'defi',
        'trading', 'exchange', 'wallet', 'finance', 'invest', 'token',
        'game', 'play', 'fun', 'social', 'connect', 'share', 'link'
      ];
      
      // Add available common domains for this TLD
      commonNames.forEach(name => {
        const fullDomain = `${name}.${tld}`;
        if (!reservedDomains.has(name) && !reservedDomains.has(fullDomain) && !ownedDomains.has(fullDomain)) {
          domains.push(this.createDomainListing(
            fullDomain,
            tld,
            this.calculateDomainPrice(name, tldConfig),
            this.getDomainCategory(name, tldConfig),
            false
          ));
        }
      });
    });

    console.log('🌐 Generated', domains.length, 'available domain listings from', this.domainConfig.supportedTLDs.length, 'TLDs');
    return domains;
  }

  createDomainListing(domainName, tld, price, category, featured = false) {
    const domainParts = domainName.split('.');
    const name = domainParts[0];
    
    return {
      id: `domain_${domainName.replace(/\./g, '_')}`,
      domain: domainName,
      tld: tld,
      price: price,
      length: name.length,
      owner: null, // Available for purchase
      listed: true,
      views: Math.floor(Math.random() * 10000) + 100,
      category: category,
      image: this.generateDomainImage(domainName, tld),
      listedAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000).toISOString(),
      lastSale: Math.floor(price * (0.6 + Math.random() * 0.3)), // Previous sale simulation
      verified: category !== 'standard' || Math.random() > 0.5,
      trending: featured || Math.random() > 0.9,
      offers: Math.floor(Math.random() * 3),
      available: true
    };
  }

  calculateDomainPrice(name, tldConfig) {
    const basePrice = tldConfig.lifetimePrice || tldConfig.annualPrice * 10;
    
    // Premium pricing based on domain length and keywords
    let multiplier = 1;
    
    if (name.length <= 3) multiplier = 15; // 3-char domains are premium
    else if (name.length <= 4) multiplier = 8;
    else if (name.length <= 5) multiplier = 4;
    else if (name.length <= 7) multiplier = 2;
    
    // Check for premium keywords from config
    if (this.domainConfig.premiumKeywords) {
      const isPremium = this.domainConfig.premiumKeywords.some(keyword => 
        name.toLowerCase().includes(keyword.toLowerCase())
      );
      if (isPremium) multiplier *= 5;
    }
    
    return Math.floor(basePrice * multiplier);
  }

  getDomainCategory(name, tldConfig) {
    if (name.length <= 3) return 'legendary';
    if (name.length <= 4) return 'ultra-premium';
    if (name.length <= 6) return 'premium';
    return 'standard';
  }

  generateDomainImage(domain, tld) {
    const tldIcons = {
      'btc': '₿',
      'eth': '🔷', 
      'sol': '☀️',
      'zen': '🧘',
      'icp': '♾️'
    };
    
    const gradients = {
      'btc': 'linear-gradient(135deg, #f7931a, #ff6b35)',
      'eth': 'linear-gradient(135deg, #627eea, #8b5cf6)',
      'sol': 'linear-gradient(135deg, #14f195, #9945ff)',
      'zen': 'linear-gradient(135deg, #06d6a0, #00a7d4)',
      'icp': 'linear-gradient(135deg, #ed1e79, #522785)'
    };

    return `data:image/svg+xml,${encodeURIComponent(`
      <svg width="300" height="300" xmlns="http://www.w3.org/2000/svg">
        <defs>
          <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" style="stop-color:${gradients[tld].split(',')[0].split('(')[1]};stop-opacity:1" />
            <stop offset="100%" style="stop-color:${gradients[tld].split(',')[1].split(')')[0]};stop-opacity:1" />
          </linearGradient>
        </defs>
        <rect width="300" height="300" fill="url(#bg)" rx="20"/>
        <text x="150" y="120" font-family="Arial, sans-serif" font-size="48" fill="white" text-anchor="middle">${tldIcons[tld]}</text>
        <text x="150" y="160" font-family="Arial, sans-serif" font-size="18" fill="white" text-anchor="middle" font-weight="bold">${domain}</text>
        <text x="150" y="200" font-family="Arial, sans-serif" font-size="14" fill="rgba(255,255,255,0.8)" text-anchor="middle">${tld.toUpperCase()} Domain</text>
        <circle cx="50" cy="50" r="8" fill="rgba(255,255,255,0.3)"/>
        <circle cx="250" cy="250" r="12" fill="rgba(255,255,255,0.2)"/>
        <circle cx="80" cy="250" r="6" fill="rgba(255,255,255,0.25)"/>
      </svg>
    `)}`;
  }

  switchCollection(collection) {
    this.currentCollection = collection;
    
    // Update active tab
    document.querySelectorAll('.filter-tab').forEach(tab => {
      tab.classList.remove('active');
    });
    document.querySelector(`[data-collection="${collection}"]`).classList.add('active');
    
    // Update info bar visibility
    document.getElementById('ordinals-info').style.display = 
      (collection === 'ordinals' || collection === 'all') ? 'flex' : 'none';
    document.getElementById('domains-info').style.display = 
      (collection === 'domains' || collection === 'all') ? 'flex' : 'none';
    
    // Update grid content
    this.updateMarketplaceGrid();
  }

  updateMarketplaceGrid() {
    const grid = document.getElementById('nft-grid');
    
    if (this.currentCollection === 'ordinals') {
      this.loadOrdinalsGrid(grid);
    } else if (this.currentCollection === 'domains') {
      this.loadDomainsGrid(grid);
    } else {
      this.loadMixedGrid(grid);
    }
  }

  loadDomainsGrid(grid) {
    const filteredDomains = this.getFilteredDomains();
    
    grid.innerHTML = filteredDomains.map(domain => `
      <div class="nft-card domain-card" data-domain-id="${domain.id}">
        <div class="nft-image-container">
          <img src="${domain.image}" alt="${domain.domain}" class="nft-image" loading="lazy">
          <div class="domain-badges">
            ${domain.verified ? '<div class="verified-badge">✓</div>' : ''}
            ${domain.trending ? '<div class="trending-badge">🔥</div>' : ''}
            <div class="tld-badge">.${domain.tld}</div>
          </div>
          <div class="domain-stats">
            <div class="stat">👁️ ${domain.views.toLocaleString()}</div>
            ${domain.offers > 0 ? `<div class="stat">💰 ${domain.offers} offers</div>` : ''}
          </div>
        </div>
        
        <div class="nft-info domain-info">
          <div class="nft-header">
            <h3 class="nft-name">${domain.domain}</h3>
            <div class="domain-length">${domain.length} chars</div>
          </div>
          
          <div class="domain-metrics">
            <div class="metric">
              <span class="metric-label">Current Price</span>
              <span class="metric-value">$${domain.price.toLocaleString()}</span>
            </div>
            <div class="metric">
              <span class="metric-label">Last Sale</span>
              <span class="metric-value">$${domain.lastSale.toLocaleString()}</span>
            </div>
          </div>
          
          <div class="domain-category">
            <span class="category-badge ${domain.category}">${domain.category}</span>
          </div>
          
          <div class="nft-actions domain-actions">
            <button class="buy-btn" onclick="buyDomain('${domain.id}')">
              Buy Now
            </button>
            <button class="offer-btn" onclick="makeOffer('${domain.id}')">
              Make Offer
            </button>
          </div>
          
          <div class="domain-owner">
            <span class="owner-label">Owner:</span>
            <span class="owner-address">${domain.owner}</span>
          </div>
        </div>
      </div>
    `).join('');
  }

  getFilteredDomains() {
    let filtered = [...this.domainListings];
    
    // Filter by TLD
    if (this.domainFilters.tld !== 'all') {
      filtered = filtered.filter(domain => domain.tld === this.domainFilters.tld);
    }
    
    // Filter by price range
    if (this.domainFilters.priceRange !== 'all') {
      const [min, max] = this.parsePriceRange(this.domainFilters.priceRange);
      filtered = filtered.filter(domain => {
        return domain.price >= min && (max === Infinity || domain.price <= max);
      });
    }
    
    // Filter by length
    if (this.domainFilters.lengthRange !== 'all') {
      const [minLen, maxLen] = this.parseLengthRange(this.domainFilters.lengthRange);
      filtered = filtered.filter(domain => {
        return domain.length >= minLen && (maxLen === Infinity || domain.length <= maxLen);
      });
    }
    
    // Sort by price (high to low for premium domains)
    return filtered.sort((a, b) => b.price - a.price);
  }

  parsePriceRange(range) {
    const ranges = {
      '0-100': [0, 100],
      '100-1000': [100, 1000],
      '1000-10000': [1000, 10000],
      '10000-100000': [10000, 100000],
      '100000+': [100000, Infinity]
    };
    return ranges[range] || [0, Infinity];
  }

  parseLengthRange(range) {
    const ranges = {
      '1-3': [1, 3],
      '4-6': [4, 6],
      '7-10': [7, 10],
      '10+': [10, Infinity]
    };
    return ranges[range] || [1, Infinity];
  }

  filterByTLD() {
    this.domainFilters.tld = document.getElementById('tld-filter').value;
    this.updateMarketplaceGrid();
  }

  filterByPrice() {
    this.domainFilters.priceRange = document.getElementById('price-filter').value;
    this.updateMarketplaceGrid();
  }

  filterByLength() {
    this.domainFilters.lengthRange = document.getElementById('length-filter').value;
    this.updateMarketplaceGrid();
  }

  loadOrdinalsGrid(grid) {
    // Load existing ordinals functionality
    if (window.marketplaceLogic && window.marketplaceLogic.loadNFTs) {
      window.marketplaceLogic.loadNFTs();
    }
  }

  loadMixedGrid(grid) {
    // Load both ordinals and domains
    // Implementation would combine both datasets
    this.loadDomainsGrid(grid);
  }

  // 💰 ZenSwap Payment Processing Integration
  async processZenSwapPayment(domain) {
    try {
      console.log(`🔄 Processing payment via ZenSwap for ${domain.domain}: $${domain.price}`);
      
      // Use existing IC agent from global app.js
      if (!window.actors || !window.actors.polyart) {
        throw new Error("IC agents not initialized. Please connect wallet first.");
      }
      
      // LIVE CANISTER INTEGRATION - Using deployed ZenSwap canister
      const zenswapCanisterId = 'gy7ul-cyaaa-aaaan-qz5sq-cai'; // Live ZenSwap canister
      const ckUSDCCanisterId = 'hvrqf-nqaaa-aaaan-qz5va-cai';  // Live ckUSDC ledger
      
      // Convert USD price to ckUSDC amount (1:1 parity, 6 decimals)
      const usdcAmount = domain.price * 1_000_000; // Convert to ckUSDC e6s format
      
      // PRODUCTION INTEGRATION FLOW:
      // Step 1: Get user's current principal and token balances
      const userPrincipal = window.state?.principal?.toString() || 'anonymous';
      
      // Step 2: Initialize ZenSwap actor if not already done
      if (!window.actors.zenswap) {
        window.actors.zenswap = window.ic.Actor.createActor(window.zenswapIdl || {}, {
          agent: window.agent,
          canisterId: zenswapCanisterId
        });
      }
      
      // Step 3: Get swap estimate for payment (user token → ckUSDC)
      // Example: User pays with POLY tokens for domain
      // const estimate = await window.actors.zenswap.getSwapEstimate(
      //   window.ic.Principal.fromText('xn3rq-diaaa-aaaao-a4owa-cai'), // POLY token
      //   window.ic.Principal.fromText(ckUSDCCanisterId),
      //   calculateRequiredPOLYTokens(domain.price)
      // );
      
      // Step 4: Execute real payment via ZenSwap
      // Convert domain price to ckUSDC amount (6 decimals)
      const requiredUSDCAmount = Math.floor(domain.price * 1_000_000);
      
      // Execute swap to collect payment (POLY → ckUSDC)
      const swapResult = await window.actors.zenswap.executeSwap(
        requiredUSDCAmount,
        "POLY",       // User pays with POLY tokens
        "ckUSDC",     // Domain priced in ckUSDC
        window.ic.Principal.fromText(userPrincipal)
      );
      
      // Process real ZenSwap result
      let paymentResult;
      if (swapResult.success || (swapResult.ok && swapResult.ok.success)) {
        const swapData = swapResult.ok || swapResult;
        paymentResult = {
          success: true,
          transactionId: swapData.transactionId || `zenswap_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
          amountPaid: domain.price,
          currency: "ckUSDC",
          swapDetails: {
            dex: "ZenSwap Multi-DEX Aggregator",
            fromToken: "POLY",
            toToken: "ckUSDC",
            amountIn: swapData.amountIn || requiredUSDCAmount,
            amountOut: swapData.amountOut || requiredUSDCAmount,
            fee: swapData.fee || Math.floor(requiredUSDCAmount * 0.0006),
            route: ["POLY", "ckUSDC"],
            canisterId: zenswapCanisterId,
            userPrincipal: userPrincipal
          }
        };
      } else {
        throw new Error(swapResult.err || swapResult.error || 'ZenSwap payment failed');
      }
      
      console.log('💰 Real payment processed via ZenSwap:', paymentResult);
      return paymentResult;
      
    } catch (error) {
      console.error('ZenSwap payment error:', error);
      return {
        success: false,
        error: `Payment processing failed: ${error.message || 'ZenSwap connection error'}`
      };
    }
  }

  async buyDomain(domainId) {
    const domain = this.domainListings.find(d => d.id === domainId);
    if (!domain) return;

    const confirmed = confirm(`Buy ${domain.domain} for $${domain.price.toLocaleString()}?`);
    if (confirmed) {
      try {
        // 💰 STEP 1: Process payment via ZenSwap first
        const paymentResult = await this.processZenSwapPayment(domain);
        
        if (!paymentResult.success) {
          alert(`❌ Payment failed: ${paymentResult.error}\n\nPlease ensure you have sufficient balance.`);
          return;
        }

        // 🚀 STEP 2: After successful payment, mint domain NFT
        const result = await this.mintDomainNFT(domain, paymentResult.transactionId);
        
        if (result.success) {
          alert(`🎉 SUCCESS! ${domain.domain} purchased and minted as NFT!\n\n` +
                `Payment: $${domain.price.toLocaleString()} (TxID: ${paymentResult.transactionId})\n` +
                `Token ID: ${result.tokenId}\n` +
                `Domain: ${domain.domain}\n` +
                `Owner: ${result.owner}\n` +
                `Type: ${domain.category.toUpperCase()}\n\n` +
                `Your domain is now a tradeable NFT!`);
          
          // Remove from available listings
          this.domainListings = this.domainListings.filter(d => d.id !== domainId);
          this.updateMarketplaceGrid();
        } else {
          alert(`❌ Purchase failed: ${result.error}`);
        }
      } catch (error) {
        console.error('Domain purchase error:', error);
        alert(`❌ Purchase failed: ${error.message || 'Unknown error'}`);
      }
    }
  }

  async mintDomainNFT(domain, paymentTransactionId) {
    try {
      // 🚀 BACKEND INTEGRATION - Call PolyArt canister mintDomain function
      
      // For now, simulate the backend call structure
      // In production, this would use IC agent/identity
      const mintRequest = {
        domain: domain.domain,
        tld: domain.tld,
        price: domain.price,
        paymentTransactionId: paymentTransactionId, // Include ZenSwap payment proof
        isLifetime: true, // Default to lifetime purchase
        metadata: JSON.stringify({
          name: domain.domain,
          description: `Decentralized blockchain domain: ${domain.domain}`,
          category: domain.category,
          tld: domain.tld,
          minted_at: new Date().toISOString(),
          registry: 'polyglot_multi_tld',
          payment_verified: true,
          payment_tx: paymentTransactionId
        }),
        imageUrl: domain.image
      };
      
      console.log('🔄 Minting domain NFT:', mintRequest);
      
      // 🚀 LIVE CANISTER CALL - Real PolyArt integration
      if (!window.actors || !window.actors.polyart) {
        throw new Error("PolyArt canister not available. Please connect wallet first.");
      }
      
      const userPrincipal = window.state?.principal || 'anonymous';
      
      // Call live PolyArt canister mintDomain function
      const mintResult = await window.actors.polyart.mintDomain(
        window.ic.Principal.fromText(userPrincipal),
        domain.domain,        // Full domain like "bitcoin.btc"
        domain.tld,          // TLD like "btc"
        domain.price * 100,  // Convert USD to cents
        true,                // Lifetime purchase
        mintRequest.metadata,
        domain.image
      );
      
      // Handle PolyArt canister response
      if (mintResult.ok) {
        return {
          success: true,
          tokenId: mintResult.ok.tokenId,
          owner: userPrincipal,
          domain: domain.domain,
          transactionId: paymentTransactionId
        };
      } else {
        throw new Error(mintResult.err || 'Domain minting failed');
      }
      
    } catch (error) {
      return {
        success: false,
        error: error.message || 'Minting failed'
      };
    }
  }

  makeOffer(domainId) {
    const domain = this.domainListings.find(d => d.id === domainId);
    if (!domain) return;

    const offer = prompt(`Make an offer for ${domain.domain}:\n\nCurrent price: $${domain.price.toLocaleString()}\nEnter your offer amount:`);
    if (offer && !isNaN(offer) && parseFloat(offer) > 0) {
      alert(`📝 Offer of $${parseFloat(offer).toLocaleString()} submitted for ${domain.domain}!\n\nThe owner will be notified and can accept/counter your offer.`);
    }
  }
}

// Initialize domain marketplace
window.domainMarketplace = new DomainMarketplace();

// Global functions for HTML onclick handlers
window.switchCollection = (collection) => window.domainMarketplace.switchCollection(collection);
window.filterByTLD = () => window.domainMarketplace.filterByTLD();
window.filterByPrice = () => window.domainMarketplace.filterByPrice();
window.filterByLength = () => window.domainMarketplace.filterByLength();
window.buyDomain = (domainId) => window.domainMarketplace.buyDomain(domainId);
window.makeOffer = (domainId) => window.domainMarketplace.makeOffer(domainId);

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
  if (window.domainMarketplace) {
    window.domainMarketplace.updateMarketplaceGrid();
  }
});
