// 🏰 ULTIMATE DOMAIN PORTFOLIO MANAGEMENT SYSTEM
// Your $10M+ Domain Empire with Marketplace Integration

class DomainPortfolioManager {
  constructor() {
    this.domains = [];
    this.totalValue = 0;
    this.categorizedDomains = {};
    this.marketplaceListings = [];
    this.init();
  }

  async init() {
    await this.loadDomainPortfolio();
    await this.categorizePortfolio();
    await this.generateMarketplaceListings();
    await this.calculatePortfolioValue();
    this.renderPortfolio();
  }

  async loadDomainPortfolio() {
    // Your complete domain portfolio - 104 NFTs!
    this.domains = [
      // Initial Premium Collection (Token IDs 27-53)
      { id: 27, domain: 'polyglot.zen', tld: 'zen', value: 250000, category: 'brandProtection', marketPrice: 400000 },
      { id: 28, domain: 'marketplace.zen', tld: 'zen', value: 50000, category: 'commercial', marketPrice: 85000 },
      { id: 29, domain: 'wallet.zen', tld: 'zen', value: 45000, category: 'commercial', marketPrice: 75000 },
      { id: 30, domain: 'satoshi.zen', tld: 'zen', value: 200000, category: 'historic', marketPrice: 350000 },
      { id: 31, domain: 'gaming.zen', tld: 'zen', value: 40000, category: 'commercial', marketPrice: 65000 },
      { id: 32, domain: 'analytics.zen', tld: 'zen', value: 35000, category: 'commercial', marketPrice: 55000 },
      { id: 33, domain: 'bitcoin.btc', tld: 'btc', value: 500000, category: 'ultimate', marketPrice: 1200000 },
      { id: 34, domain: 'ethereum.eth', tld: 'eth', value: 400000, category: 'ultimate', marketPrice: 1000000 },
      { id: 35, domain: 'solana.sol', tld: 'sol', value: 300000, category: 'ultimate', marketPrice: 750000 },
      { id: 36, domain: 'polyglot.btc', tld: 'btc', value: 150000, category: 'brandProtection', marketPrice: 300000 },
      { id: 37, domain: 'polyglot.eth', tld: 'eth', value: 120000, category: 'brandProtection', marketPrice: 250000 },
      { id: 38, domain: 'polyglot.sol', tld: 'sol', value: 100000, category: 'brandProtection', marketPrice: 200000 },
      { id: 39, domain: 'zen.btc', tld: 'btc', value: 180000, category: 'philosophy', marketPrice: 350000 },
      { id: 40, domain: 'zen.eth', tld: 'eth', value: 150000, category: 'philosophy', marketPrice: 280000 },
      { id: 41, domain: 'zen.sol', tld: 'sol', value: 120000, category: 'philosophy', marketPrice: 220000 },
      { id: 42, domain: 'defi.btc', tld: 'btc', value: 200000, category: 'defiProtocols', marketPrice: 400000 },
      { id: 43, domain: 'defi.eth', tld: 'eth', value: 180000, category: 'defiProtocols', marketPrice: 350000 },
      { id: 44, domain: 'defi.sol', tld: 'sol', value: 150000, category: 'defiProtocols', marketPrice: 280000 },
      { id: 45, domain: 'nft.btc', tld: 'btc', value: 160000, category: 'nftDomains', marketPrice: 300000 },
      { id: 46, domain: 'nft.eth', tld: 'eth', value: 140000, category: 'nftDomains', marketPrice: 260000 },
      { id: 47, domain: 'nft.sol', tld: 'sol', value: 120000, category: 'nftDomains', marketPrice: 220000 },
      { id: 48, domain: 'crypto.btc', tld: 'btc', value: 180000, category: 'generic', marketPrice: 350000 },
      { id: 49, domain: 'crypto.eth', tld: 'eth', value: 160000, category: 'generic', marketPrice: 300000 },
      { id: 50, domain: 'dao.btc', tld: 'btc', value: 140000, category: 'governance', marketPrice: 280000 },
      { id: 51, domain: 'dao.eth', tld: 'eth', value: 120000, category: 'governance', marketPrice: 240000 },
      { id: 52, domain: 'web3.btc', tld: 'btc', value: 200000, category: 'web3', marketPrice: 400000 },
      { id: 53, domain: 'web3.eth', tld: 'eth', value: 180000, category: 'web3', marketPrice: 350000 },

      // ULTIMATE DOMAIN EMPIRE (Token IDs 54-130) - ULTRA PREMIUM!
      { id: 54, domain: 'x.btc', tld: 'btc', value: 2000000, category: 'singleChar', marketPrice: 5000000, forSale: true, salePrice: 3500000 },
      { id: 55, domain: 'x.eth', tld: 'eth', value: 1500000, category: 'singleChar', marketPrice: 4000000, forSale: true, salePrice: 2800000 },
      { id: 56, domain: 'x.sol', tld: 'sol', value: 1000000, category: 'singleChar', marketPrice: 2500000, forSale: true, salePrice: 1800000 },
      { id: 57, domain: '1.btc', tld: 'btc', value: 3000000, category: 'singleChar', marketPrice: 7500000, forSale: true, salePrice: 5000000 },
      { id: 58, domain: '0.eth', tld: 'eth', value: 2500000, category: 'singleChar', marketPrice: 6000000, forSale: true, salePrice: 4200000 },
      { id: 59, domain: 'ai.ai', tld: 'ai', value: 5000000, category: 'aiRevolution', marketPrice: 15000000, forSale: true, salePrice: 10000000 },
      { id: 60, domain: 'go.btc', tld: 'btc', value: 800000, category: 'shortWords', marketPrice: 2000000, forSale: true, salePrice: 1400000 },
      { id: 61, domain: 'ok.eth', tld: 'eth', value: 600000, category: 'shortWords', marketPrice: 1500000, forSale: true, salePrice: 1000000 },
      { id: 62, domain: 'uniswap.dex', tld: 'dex', value: 800000, category: 'dexProtocols', marketPrice: 2000000 },
      { id: 63, domain: 'compound.defi', tld: 'defi', value: 500000, category: 'defiProtocols', marketPrice: 1200000 },
      { id: 64, domain: 'aave.defi', tld: 'defi', value: 450000, category: 'defiProtocols', marketPrice: 1100000 },
      { id: 65, domain: 'curve.defi', tld: 'defi', value: 400000, category: 'defiProtocols', marketPrice: 1000000 },
      { id: 66, domain: 'yearn.defi', tld: 'defi', value: 350000, category: 'defiProtocols', marketPrice: 900000 },
      { id: 67, domain: 'maker.defi', tld: 'defi', value: 600000, category: 'defiProtocols', marketPrice: 1500000 },
      { id: 68, domain: 'sushi.dex', tld: 'dex', value: 300000, category: 'dexProtocols', marketPrice: 750000 },
      { id: 69, domain: 'pancake.dex', tld: 'dex', value: 250000, category: 'dexProtocols', marketPrice: 650000 },
      { id: 70, domain: 'gpt.ai', tld: 'ai', value: 1200000, category: 'aiRevolution', marketPrice: 3500000, forSale: true, salePrice: 2500000 },
      { id: 71, domain: 'chatgpt.ai', tld: 'ai', value: 2000000, category: 'aiRevolution', marketPrice: 5000000, forSale: true, salePrice: 3500000 },
      { id: 72, domain: 'claude.ai', tld: 'ai', value: 800000, category: 'aiRevolution', marketPrice: 2000000, forSale: true, salePrice: 1400000 },
      { id: 73, domain: 'openai.ai', tld: 'ai', value: 3000000, category: 'aiRevolution', marketPrice: 8000000, forSale: true, salePrice: 5500000 },
      { id: 74, domain: 'machine.ai', tld: 'ai', value: 400000, category: 'aiRevolution', marketPrice: 1000000 },
      { id: 75, domain: 'neural.ai', tld: 'ai', value: 350000, category: 'aiRevolution', marketPrice: 900000 },
      { id: 76, domain: 'blockchain.app', tld: 'app', value: 600000, category: 'appDomains', marketPrice: 1500000 },
      { id: 77, domain: 'metaverse.app', tld: 'app', value: 800000, category: 'appDomains', marketPrice: 2000000, forSale: true, salePrice: 1400000 },
      { id: 78, domain: 'wallet.app', tld: 'app', value: 500000, category: 'appDomains', marketPrice: 1200000 },
      { id: 79, domain: 'exchange.app', tld: 'app', value: 450000, category: 'appDomains', marketPrice: 1100000 },
      { id: 80, domain: 'trading.app', tld: 'app', value: 400000, category: 'appDomains', marketPrice: 1000000 },
      { id: 81, domain: 'pizza.shop', tld: 'shop', value: 250000, category: 'lifestyle', marketPrice: 600000 },
      { id: 82, domain: 'coffee.shop', tld: 'shop', value: 300000, category: 'lifestyle', marketPrice: 750000 },
      { id: 83, domain: 'beer.shop', tld: 'shop', value: 200000, category: 'lifestyle', marketPrice: 500000 },
      { id: 84, domain: 'wine.shop', tld: 'shop', value: 250000, category: 'lifestyle', marketPrice: 650000 },
      { id: 85, domain: 'food.shop', tld: 'shop', value: 400000, category: 'lifestyle', marketPrice: 1000000 },
      { id: 86, domain: 'fashion.shop', tld: 'shop', value: 350000, category: 'lifestyle', marketPrice: 900000 },
      { id: 87, domain: 'play.game', tld: 'game', value: 500000, category: 'gaming', marketPrice: 1200000 },
      { id: 88, domain: 'win.game', tld: 'game', value: 400000, category: 'gaming', marketPrice: 1000000 },
      { id: 89, domain: 'level.game', tld: 'game', value: 300000, category: 'gaming', marketPrice: 750000 },
      { id: 90, domain: 'boss.game', tld: 'game', value: 250000, category: 'gaming', marketPrice: 650000 },
      { id: 91, domain: 'quest.game', tld: 'game', value: 200000, category: 'gaming', marketPrice: 500000 },
      { id: 92, domain: 'hodl.meme', tld: 'meme', value: 400000, category: 'memeCoins', marketPrice: 1000000 },
      { id: 93, domain: 'moon.meme', tld: 'meme', value: 350000, category: 'memeCoins', marketPrice: 900000 },
      { id: 94, domain: 'diamond.meme', tld: 'meme', value: 300000, category: 'memeCoins', marketPrice: 800000 },
      { id: 95, domain: 'ape.meme', tld: 'meme', value: 250000, category: 'memeCoins', marketPrice: 650000 },
      { id: 96, domain: 'doge.meme', tld: 'meme', value: 500000, category: 'memeCoins', marketPrice: 1200000 },
      { id: 97, domain: 'pepe.meme', tld: 'meme', value: 300000, category: 'memeCoins', marketPrice: 800000 },
      { id: 98, domain: 'music.art', tld: 'art', value: 450000, category: 'creativeArts', marketPrice: 1100000 },
      { id: 99, domain: 'digital.art', tld: 'art', value: 400000, category: 'creativeArts', marketPrice: 1000000 },
      { id: 100, domain: 'pixel.art', tld: 'art', value: 250000, category: 'creativeArts', marketPrice: 650000 },
      { id: 101, domain: 'abstract.art', tld: 'art', value: 200000, category: 'creativeArts', marketPrice: 500000 },
      { id: 102, domain: 'photo.art', tld: 'art', value: 300000, category: 'creativeArts', marketPrice: 750000 },
      { id: 103, domain: 'mars.space', tld: 'space', value: 600000, category: 'spaceExploration', marketPrice: 1500000, forSale: true, salePrice: 1000000 },
      { id: 104, domain: 'moon.space', tld: 'space', value: 500000, category: 'spaceExploration', marketPrice: 1200000 },
      { id: 105, domain: 'galaxy.space', tld: 'space', value: 400000, category: 'spaceExploration', marketPrice: 1000000 },
      { id: 106, domain: 'star.space', tld: 'space', value: 350000, category: 'spaceExploration', marketPrice: 900000 },
      { id: 107, domain: 'rocket.space', tld: 'space', value: 300000, category: 'spaceExploration', marketPrice: 750000 },
      { id: 108, domain: 'bridge.eth', tld: 'eth', value: 500000, category: 'crossChain', marketPrice: 1200000 },
      { id: 109, domain: 'bridge.sol', tld: 'sol', value: 400000, category: 'crossChain', marketPrice: 1000000 },
      { id: 110, domain: 'bridge.btc', tld: 'btc', value: 600000, category: 'crossChain', marketPrice: 1500000 },
      { id: 111, domain: 'cross.crypto', tld: 'crypto', value: 450000, category: 'crossChain', marketPrice: 1100000 },
      { id: 112, domain: 'multi.crypto', tld: 'crypto', value: 400000, category: 'crossChain', marketPrice: 1000000 },
      { id: 113, domain: 'swap.defi', tld: 'defi', value: 700000, category: 'defiProtocols', marketPrice: 1800000 },
      { id: 114, domain: 'yield.defi', tld: 'defi', value: 600000, category: 'defiProtocols', marketPrice: 1500000 },
      { id: 115, domain: 'stake.defi', tld: 'defi', value: 550000, category: 'defiProtocols', marketPrice: 1400000 },
      { id: 116, domain: 'farm.defi', tld: 'defi', value: 500000, category: 'defiProtocols', marketPrice: 1200000 },
      { id: 117, domain: 'pool.defi', tld: 'defi', value: 450000, category: 'defiProtocols', marketPrice: 1100000 },
      { id: 118, domain: 'lend.defi', tld: 'defi', value: 400000, category: 'defiProtocols', marketPrice: 1000000 },
      { id: 119, domain: 'borrow.defi', tld: 'defi', value: 350000, category: 'defiProtocols', marketPrice: 900000 },
      { id: 120, domain: 'ny.btc', tld: 'btc', value: 800000, category: 'geographic', marketPrice: 2000000, forSale: true, salePrice: 1400000 },
      { id: 121, domain: 'la.eth', tld: 'eth', value: 700000, category: 'geographic', marketPrice: 1800000 },
      { id: 122, domain: 'sf.sol', tld: 'sol', value: 600000, category: 'geographic', marketPrice: 1500000 },
      { id: 123, domain: 'miami.btc', tld: 'btc', value: 500000, category: 'geographic', marketPrice: 1200000 },
      { id: 124, domain: 'london.eth', tld: 'eth', value: 600000, category: 'geographic', marketPrice: 1500000 },
      { id: 125, domain: 'tokyo.zen', tld: 'zen', value: 450000, category: 'geographic', marketPrice: 1100000 },
      { id: 126, domain: 'god.zen', tld: 'zen', value: 2000000, category: 'philosophy', marketPrice: 5000000, forSale: true, salePrice: 3500000 },
      { id: 127, domain: 'love.zen', tld: 'zen', value: 1500000, category: 'philosophy', marketPrice: 3500000, forSale: true, salePrice: 2500000 },
      { id: 128, domain: 'peace.zen', tld: 'zen', value: 1000000, category: 'philosophy', marketPrice: 2500000 },
      { id: 129, domain: 'wisdom.zen', tld: 'zen', value: 800000, category: 'philosophy', marketPrice: 2000000 },
      { id: 130, domain: 'truth.zen', tld: 'zen', value: 600000, category: 'philosophy', marketPrice: 1500000 }
    ];
  }

  async categorizePortfolio() {
    this.categorizedDomains = {
      singleChar: this.domains.filter(d => d.category === 'singleChar'),
      aiRevolution: this.domains.filter(d => d.category === 'aiRevolution'),
      ultimate: this.domains.filter(d => d.category === 'ultimate'),
      defiProtocols: this.domains.filter(d => d.category === 'defiProtocols'),
      dexProtocols: this.domains.filter(d => d.category === 'dexProtocols'),
      philosophy: this.domains.filter(d => d.category === 'philosophy'),
      geographic: this.domains.filter(d => d.category === 'geographic'),
      brandProtection: this.domains.filter(d => d.category === 'brandProtection'),
      lifestyle: this.domains.filter(d => d.category === 'lifestyle'),
      gaming: this.domains.filter(d => d.category === 'gaming'),
      memeCoins: this.domains.filter(d => d.category === 'memeCoins'),
      creativeArts: this.domains.filter(d => d.category === 'creativeArts'),
      spaceExploration: this.domains.filter(d => d.category === 'spaceExploration'),
      crossChain: this.domains.filter(d => d.category === 'crossChain'),
      appDomains: this.domains.filter(d => d.category === 'appDomains'),
      commercial: this.domains.filter(d => d.category === 'commercial'),
      nftDomains: this.domains.filter(d => d.category === 'nftDomains'),
      generic: this.domains.filter(d => d.category === 'generic'),
      governance: this.domains.filter(d => d.category === 'governance'),
      web3: this.domains.filter(d => d.category === 'web3'),
      historic: this.domains.filter(d => d.category === 'historic'),
      shortWords: this.domains.filter(d => d.category === 'shortWords')
    };
  }

  async generateMarketplaceListings() {
    this.marketplaceListings = this.domains
      .filter(d => d.forSale)
      .map(domain => ({
        ...domain,
        listingId: `listing_${domain.id}`,
        imageUrl: this.generateNFTImage(domain),
        description: this.generateDescription(domain),
        tags: this.generateTags(domain),
        rarity: this.calculateRarity(domain),
        forSaleSign: `🏷️ FOR SALE - ${domain.salePrice.toLocaleString()} POLY`,
        featured: domain.value > 1000000
      }));
  }

  generateNFTImage(domain) {
    const categoryImages = {
      singleChar: `https://api.dicebear.com/7.x/identicon/svg?seed=${domain.domain}&backgroundColor=ff6b35,f7931e,ffe66d,4ecdc4,45b7d1&size=512`,
      aiRevolution: `https://api.dicebear.com/7.x/bottts/svg?seed=${domain.domain}&backgroundColor=6c5ce7,a55eea,26de81,fd79a8&size=512`,
      ultimate: `https://api.dicebear.com/7.x/shapes/svg?seed=${domain.domain}&backgroundColor=ffd700,ff6b35,ee5a52&size=512`,
      defiProtocols: `https://api.dicebear.com/7.x/miniavs/svg?seed=${domain.domain}&backgroundColor=2ed573,1e90ff,ff6348&size=512`,
      philosophy: `https://api.dicebear.com/7.x/lorelei/svg?seed=${domain.domain}&backgroundColor=9c88ff,fbc531,44bd32&size=512`,
      geographic: `https://api.dicebear.com/7.x/thumbs/svg?seed=${domain.domain}&backgroundColor=ff9ff3,54a0ff,5f27cd&size=512`,
      lifestyle: `https://api.dicebear.com/7.x/fun-emoji/svg?seed=${domain.domain}&size=512`,
      gaming: `https://api.dicebear.com/7.x/pixel-art/svg?seed=${domain.domain}&size=512`
    };
    
    return categoryImages[domain.category] || `https://api.dicebear.com/7.x/identicon/svg?seed=${domain.domain}&size=512`;
  }

  generateDescription(domain) {
    const descriptions = {
      'x.btc': 'The ultimate single-character Bitcoin domain. Own the most valuable crypto real estate.',
      '1.btc': 'Number one Bitcoin domain - the genesis of digital excellence.',
      'ai.ai': 'The perfect AI domain - own the future of artificial intelligence.',
      'openai.ai': 'OpenAI company domain - capitalize on the AI revolution.',
      'bitcoin.btc': 'The ultimate Bitcoin domain - own the king of crypto.',
      'ethereum.eth': 'The ultimate Ethereum domain - smart contract royalty.',
      'god.zen': 'Divine zen domain - spiritual enlightenment meets crypto.',
      'mars.space': 'Mars exploration domain - claim your stake in space colonization.'
    };
    
    return descriptions[domain.domain] || `Premium ${domain.tld.toUpperCase()} domain in the ${domain.category} category.`;
  }

  generateTags(domain) {
    const categoryTags = {
      singleChar: ['Ultra-Rare', 'Single Character', 'Premium', 'Investment Grade'],
      aiRevolution: ['AI', 'Technology', 'Future', 'Innovation'],
      ultimate: ['Ultimate', 'King', 'Supreme', 'Legendary'],
      defiProtocols: ['DeFi', 'Protocol', 'Finance', 'Yield'],
      philosophy: ['Zen', 'Wisdom', 'Spiritual', 'Peace'],
      geographic: ['Location', 'City', 'Global', 'Premium']
    };
    
    return [...(categoryTags[domain.category] || []), domain.tld.toUpperCase(), 'NFT Domain'];
  }

  calculateRarity(domain) {
    if (domain.value >= 2000000) return 'Legendary';
    if (domain.value >= 1000000) return 'Epic';
    if (domain.value >= 500000) return 'Rare';
    if (domain.value >= 200000) return 'Uncommon';
    return 'Common';
  }

  async calculatePortfolioValue() {
    this.totalValue = this.domains.reduce((sum, domain) => sum + domain.value, 0);
    this.totalMarketValue = this.domains.reduce((sum, domain) => sum + domain.marketPrice, 0);
    this.forSaleValue = this.domains.filter(d => d.forSale).reduce((sum, domain) => sum + domain.salePrice, 0);
  }

  renderPortfolio() {
    console.log(`
🏰 ULTIMATE DOMAIN EMPIRE PORTFOLIO 🏰
=====================================

📊 PORTFOLIO STATISTICS:
• Total Domains: ${this.domains.length}
• Portfolio Value: $${this.totalValue.toLocaleString()}
• Market Value: $${this.totalMarketValue.toLocaleString()}
• For Sale Value: $${this.forSaleValue.toLocaleString()}

🏷️ DOMAINS FOR SALE:
${this.marketplaceListings.map(d => `• ${d.domain}.${d.tld} - $${d.salePrice.toLocaleString()} ${d.forSaleSign}`).join('\n')}

📈 TOP 10 MOST VALUABLE:
${this.domains.sort((a,b) => b.value - a.value).slice(0,10).map((d,i) => `${i+1}. ${d.domain}.${d.tld} - $${d.value.toLocaleString()}`).join('\n')}

🎯 CATEGORY BREAKDOWN:
${Object.entries(this.categorizedDomains).map(([cat, domains]) => `• ${cat}: ${domains.length} domains`).join('\n')}
    `);
  }

  // Marketplace Integration Functions
  async listDomainForSale(domainId, price) {
    const domain = this.domains.find(d => d.id === domainId);
    if (domain) {
      domain.forSale = true;
      domain.salePrice = price;
      await this.generateMarketplaceListings();
      return `✅ ${domain.domain}.${domain.tld} listed for sale at $${price.toLocaleString()}`;
    }
    return '❌ Domain not found';
  }

  async removeDomainFromSale(domainId) {
    const domain = this.domains.find(d => d.id === domainId);
    if (domain) {
      domain.forSale = false;
      delete domain.salePrice;
      await this.generateMarketplaceListings();
      return `✅ ${domain.domain}.${domain.tld} removed from sale`;
    }
    return '❌ Domain not found';
  }

  async updateDomainPrice(domainId, newPrice) {
    const domain = this.domains.find(d => d.id === domainId);
    if (domain && domain.forSale) {
      domain.salePrice = newPrice;
      return `✅ ${domain.domain}.${domain.tld} price updated to $${newPrice.toLocaleString()}`;
    }
    return '❌ Domain not found or not for sale';
  }

  exportPortfolioData() {
    return {
      totalDomains: this.domains.length,
      totalValue: this.totalValue,
      totalMarketValue: this.totalMarketValue,
      forSaleValue: this.forSaleValue,
      domains: this.domains,
      categories: this.categorizedDomains,
      marketplaceListings: this.marketplaceListings
    };
  }

  // Generate HTML marketplace page
  generateMarketplaceHTML() {
    return `
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ultimate Domain Empire - Premium NFT Domains For Sale</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'Arial', sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            color: white;
        }
        .container { max-width: 1200px; margin: 0 auto; padding: 20px; }
        .header { text-align: center; margin-bottom: 40px; }
        .portfolio-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        .stat-card {
            background: rgba(255,255,255,0.1);
            padding: 20px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
            text-align: center;
        }
        .domains-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 30px;
        }
        .domain-card {
            background: rgba(255,255,255,0.1);
            border-radius: 20px;
            overflow: hidden;
            backdrop-filter: blur(10px);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .domain-card:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(0,0,0,0.3);
        }
        .domain-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
        }
        .domain-info {
            padding: 20px;
        }
        .domain-name {
            font-size: 1.5em;
            font-weight: bold;
            margin-bottom: 10px;
            color: #ffd700;
        }
        .domain-price {
            font-size: 1.3em;
            color: #00ff88;
            font-weight: bold;
            margin-bottom: 10px;
        }
        .domain-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 5px;
            margin-bottom: 15px;
        }
        .tag {
            background: rgba(255,255,255,0.2);
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.8em;
        }
        .rarity {
            display: inline-block;
            padding: 5px 15px;
            border-radius: 20px;
            font-weight: bold;
            margin-bottom: 10px;
        }
        .rarity.legendary { background: linear-gradient(45deg, #ff6b35, #f7931e); }
        .rarity.epic { background: linear-gradient(45deg, #667eea, #764ba2); }
        .rarity.rare { background: linear-gradient(45deg, #4ecdc4, #44a08d); }
        .for-sale-sign {
            background: linear-gradient(45deg, #ff6b35, #f7931e);
            color: white;
            padding: 10px;
            text-align: center;
            font-weight: bold;
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.7; }
            100% { opacity: 1; }
        }
        .buy-button {
            background: linear-gradient(45deg, #00ff88, #00d2ff);
            border: none;
            color: white;
            padding: 12px 24px;
            border-radius: 25px;
            cursor: pointer;
            font-weight: bold;
            width: 100%;
            transition: all 0.3s ease;
        }
        .buy-button:hover {
            background: linear-gradient(45deg, #00d2ff, #00ff88);
            transform: scale(1.05);
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🏰 ULTIMATE DOMAIN EMPIRE 🏰</h1>
            <p>Premium NFT Domains - The Most Valuable Crypto Real Estate</p>
        </div>
        
        <div class="portfolio-stats">
            <div class="stat-card">
                <h3>Total Domains</h3>
                <div style="font-size: 2em; color: #ffd700;">${this.domains.length}</div>
            </div>
            <div class="stat-card">
                <h3>Portfolio Value</h3>
                <div style="font-size: 2em; color: #00ff88;">$${this.totalValue.toLocaleString()}</div>
            </div>
            <div class="stat-card">
                <h3>Market Value</h3>
                <div style="font-size: 2em; color: #ff6b35;">$${this.totalMarketValue.toLocaleString()}</div>
            </div>
            <div class="stat-card">
                <h3>For Sale</h3>
                <div style="font-size: 2em; color: #667eea;">${this.marketplaceListings.length} Domains</div>
            </div>
        </div>

        <h2 style="text-align: center; margin-bottom: 30px;">🏷️ PREMIUM DOMAINS FOR SALE</h2>
        
        <div class="domains-grid">
            ${this.marketplaceListings.map(domain => `
                <div class="domain-card">
                    <img src="${domain.imageUrl}" alt="${domain.domain}.${domain.tld}" class="domain-image">
                    <div class="domain-info">
                        <div class="domain-name">${domain.domain}.${domain.tld}</div>
                        <div class="rarity ${domain.rarity.toLowerCase()}">${domain.rarity}</div>
                        <div class="domain-tags">
                            ${domain.tags.map(tag => `<span class="tag">${tag}</span>`).join('')}
                        </div>
                        <p style="margin-bottom: 15px; opacity: 0.9;">${domain.description}</p>
                        <div class="for-sale-sign">🏷️ FOR SALE</div>
                        <div class="domain-price">$${domain.salePrice.toLocaleString()}</div>
                        <button class="buy-button" onclick="buyDomain(${domain.id})">
                            🛒 BUY NOW - ${domain.salePrice.toLocaleString()} POLY
                        </button>
                    </div>
                </div>
            `).join('')}
        </div>
    </div>
    
    <script>
        async function buyDomain(domainId) {
            alert('🚀 Connecting to Web3 wallet for purchase...');
            // Integration with your NFT marketplace smart contract
            console.log('Purchasing domain:', domainId);
        }
    </script>
</body>
</html>
    `;
  }
}

// Initialize the portfolio manager
const portfolioManager = new DomainPortfolioManager();

// Export for use in your marketplace
if (typeof module !== 'undefined' && module.exports) {
  module.exports = DomainPortfolioManager;
}
