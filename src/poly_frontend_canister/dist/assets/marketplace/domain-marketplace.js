// ZenDomains Marketplace Integration
class DomainMarketplace {
  constructor() {
    this.currentCollection = 'ordinals';
    this.domainFilters = {
      tld: 'all',
      priceRange: 'all',
      lengthRange: 'all'
    };
    this.mockDomainListings = this.generateMockDomainListings();
  }

  generateMockDomainListings() {
    const domains = [
      // Premium .btc domains
      { domain: 'bitcoin.btc', tld: 'btc', price: 1000000, length: 7, owner: '0x1234...5678', listed: true, views: 15420, category: 'legendary' },
      { domain: 'crypto.btc', tld: 'btc', price: 500000, length: 6, owner: '0x2345...6789', listed: true, views: 8930, category: 'ultra-premium' },
      { domain: 'buy.btc', tld: 'btc', price: 250000, length: 3, owner: '0x3456...789a', listed: true, views: 12340, category: 'ultra-premium' },
      { domain: 'pay.btc', tld: 'btc', price: 200000, length: 3, owner: '0x4567...89ab', listed: true, views: 9876, category: 'ultra-premium' },
      { domain: 'wallet.btc', tld: 'btc', price: 150000, length: 6, owner: '0x5678...9abc', listed: true, views: 7654, category: 'premium' },
      
      // Premium .eth domains
      { domain: 'ethereum.eth', tld: 'eth', price: 800000, length: 8, owner: '0x6789...abcd', listed: true, views: 11234, category: 'legendary' },
      { domain: 'defi.eth', tld: 'eth', price: 400000, length: 4, owner: '0x789a...bcde', listed: true, views: 13456, category: 'ultra-premium' },
      { domain: 'nft.eth', tld: 'eth', price: 350000, length: 3, owner: '0x89ab...cdef', listed: true, views: 16789, category: 'ultra-premium' },
      { domain: 'dao.eth', tld: 'eth', price: 300000, length: 3, owner: '0x9abc...def0', listed: true, views: 8765, category: 'ultra-premium' },
      { domain: 'smart.eth', tld: 'eth', price: 180000, length: 5, owner: '0xabcd...ef01', listed: true, views: 5432, category: 'premium' },
      
      // Premium .sol domains
      { domain: 'solana.sol', tld: 'sol', price: 600000, length: 6, owner: '0xbcde...f012', listed: true, views: 9876, category: 'legendary' },
      { domain: 'fast.sol', tld: 'sol', price: 275000, length: 4, owner: '0xcdef...0123', listed: true, views: 6543, category: 'ultra-premium' },
      { domain: 'speed.sol', tld: 'sol', price: 220000, length: 5, owner: '0xdef0...1234', listed: true, views: 7890, category: 'premium' },
      { domain: 'web3.sol', tld: 'sol', price: 190000, length: 4, owner: '0xef01...2345', listed: true, views: 4567, category: 'premium' },
      { domain: 'mint.sol', tld: 'sol', price: 160000, length: 4, owner: '0xf012...3456', listed: true, views: 8901, category: 'premium' },
      
      // Premium .zen domains
      { domain: 'zen.zen', tld: 'zen', price: 500000, length: 3, owner: '0x0123...4567', listed: true, views: 12345, category: 'legendary' },
      { domain: 'peace.zen', tld: 'zen', price: 180000, length: 5, owner: '0x1234...5678', listed: true, views: 5678, category: 'premium' },
      { domain: 'calm.zen', tld: 'zen', price: 120000, length: 4, owner: '0x2345...6789', listed: true, views: 3456, category: 'premium' },
      { domain: 'wisdom.zen', tld: 'zen', price: 95000, length: 6, owner: '0x3456...789a', listed: true, views: 2345, category: 'premium' },
      { domain: 'harmony.zen', tld: 'zen', price: 85000, length: 7, owner: '0x4567...89ab', listed: true, views: 1987, category: 'standard' },
      
      // Premium .icp domains
      { domain: 'icp.icp', tld: 'icp', price: 400000, length: 3, owner: '0x5678...9abc', listed: true, views: 8765, category: 'legendary' },
      { domain: 'canister.icp', tld: 'icp', price: 95000, length: 8, owner: '0x6789...abcd', listed: true, views: 4321, category: 'premium' },
      { domain: 'dfinity.icp', tld: 'icp', price: 200000, length: 7, owner: '0x789a...bcde', listed: true, views: 6543, category: 'premium' },
      { domain: 'web3.icp', tld: 'icp', price: 150000, length: 4, owner: '0x89ab...cdef', listed: true, views: 5432, category: 'premium' },
      { domain: 'chain.icp', tld: 'icp', price: 125000, length: 5, owner: '0x9abc...def0', listed: true, views: 3210, category: 'premium' },
      
      // Standard domains across TLDs
      { domain: 'trading.btc', tld: 'btc', price: 45000, length: 7, owner: '0xabcd...ef01', listed: true, views: 1234, category: 'standard' },
      { domain: 'exchange.eth', tld: 'eth', price: 65000, length: 8, owner: '0xbcde...f012', listed: true, views: 2345, category: 'standard' },
      { domain: 'yield.sol', tld: 'sol', price: 35000, length: 5, owner: '0xcdef...0123', listed: true, views: 3456, category: 'standard' },
      { domain: 'meditation.zen', tld: 'zen', price: 25000, length: 10, owner: '0xdef0...1234', listed: true, views: 987, category: 'standard' },
      { domain: 'protocol.icp', tld: 'icp', price: 55000, length: 8, owner: '0xef01...2345', listed: true, views: 1876, category: 'standard' },
      
      // Affordable domains
      { domain: 'shop.btc', tld: 'btc', price: 15000, length: 4, owner: '0xf012...3456', listed: true, views: 567, category: 'standard' },
      { domain: 'store.eth', tld: 'eth', price: 18000, length: 5, owner: '0x0123...4567', listed: true, views: 789, category: 'standard' },
      { domain: 'app.sol', tld: 'sol', price: 12000, length: 3, owner: '0x1234...5678', listed: true, views: 345, category: 'standard' },
      { domain: 'blog.zen', tld: 'zen', price: 8000, length: 4, owner: '0x2345...6789', listed: true, views: 234, category: 'standard' },
      { domain: 'data.icp', tld: 'icp', price: 22000, length: 4, owner: '0x3456...789a', listed: true, views: 456, category: 'standard' },
      
      // Entry-level domains
      { domain: 'test123.btc', tld: 'btc', price: 500, length: 7, owner: '0x4567...89ab', listed: true, views: 45, category: 'standard' },
      { domain: 'myname.eth', tld: 'eth', price: 750, length: 6, owner: '0x5678...9abc', listed: true, views: 67, category: 'standard' },
      { domain: 'project.sol', tld: 'sol', price: 1200, length: 7, owner: '0x6789...abcd', listed: true, views: 89, category: 'standard' },
      { domain: 'personal.zen', tld: 'zen', price: 300, length: 8, owner: '0x789a...bcde', listed: true, views: 23, category: 'standard' },
      { domain: 'developer.icp', tld: 'icp', price: 1800, length: 9, owner: '0x89ab...cdef', listed: true, views: 78, category: 'standard' }
    ];

    return domains.map((domain, index) => ({
      ...domain,
      id: `domain_${index + 1}`,
      image: this.generateDomainImage(domain.domain, domain.tld),
      listedAt: new Date(Date.now() - Math.random() * 30 * 24 * 60 * 60 * 1000).toISOString(),
      lastSale: domain.price * (0.7 + Math.random() * 0.4), // Previous sale price
      verified: domain.category !== 'standard' || Math.random() > 0.3,
      trending: Math.random() > 0.8,
      offers: Math.floor(Math.random() * 5)
    }));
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
    let filtered = [...this.mockDomainListings];
    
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

  buyDomain(domainId) {
    const domain = this.mockDomainListings.find(d => d.id === domainId);
    if (!domain) return;

    const confirmed = confirm(`Buy ${domain.domain} for $${domain.price.toLocaleString()}?`);
    if (confirmed) {
      alert(`🎉 Purchase initiated for ${domain.domain}!\n\nThis will integrate with the ZenSwap payment system and mint the domain as an NFT to your wallet.`);
    }
  }

  makeOffer(domainId) {
    const domain = this.mockDomainListings.find(d => d.id === domainId);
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
