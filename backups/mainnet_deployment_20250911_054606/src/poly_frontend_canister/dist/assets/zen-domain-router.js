// Multi-Domain Frontend Router - Handles .btc and .zen domain routing
// Primary ecosystem uses .btc domains, wellness platform uses .zen

class MultiDomainRouter {
  constructor() {
    // Primary .btc domains for main ecosystem
    this.btcDomainRoutes = {
      'polyglot.btc': '/',
      'poly.btc': '/',
      'zenswap.btc': '/trading.html', 
      'trade.btc': '/trading.html',
      'dex.btc': '/trading.html',
      'marketplace.btc': '/marketplace.html',
      'nft.btc': '/marketplace.html',
      'launchpad.btc': '/launchpad.html',
      'satoshi.btc': '/launchpad.html',
      'wallet.btc': '/wallet.html',
      'gaming.btc': '/gaming.html',
      'play.btc': '/gaming.html',
      'analytics.btc': '/analytics.html',
      'voice.btc': '/voice-deploy.html',
      'deploy.btc': '/voice-deploy.html',
      // Revolutionary Bitcoin L2 System
      'bitcoinl2.btc': '/bitcoin-l2-landing.html',
      'layer2.btc': '/bitcoin-l2-demo.html',
      'pbtc.btc': '/bitcoin-l2-architecture.html',
      'quantumbtc.btc': '/bitcoin-l2-landing.html',
      'aibitcoin.btc': '/bitcoin-l2-demo.html',
      'timelock.btc': '/bitcoin-l2-architecture.html'
    };
    
    // Alternative .btc domains for flexibility
    this.btcAlternatives = {
      'defi.btc': '/',
      'swap.btc': '/trading.html',
      'ordinals.btc': '/marketplace.html',
      'mint.btc': '/launchpad.html',
      'launch.btc': '/launchpad.html',
      'hodl.btc': '/wallet.html',
      'secure.btc': '/wallet.html',
      'casino.btc': '/gaming.html',
      'jackpot.btc': '/gaming.html',
      'data.btc': '/analytics.html',
      'stats.btc': '/analytics.html',
      'ai.btc': '/voice-deploy.html',
      'smart.btc': '/voice-deploy.html'
    };
    
    // .zen domains reserved for wellness platform
    this.zenDomainRoutes = {
      'wellness.zen': '/wellness.html',
      'polyglot.zen': '/wellness.html', // Redirect main .zen to wellness
      'zen.btc': '/wellness.html' // Bridge domain
    };
    
    this.init();
  }
  
  init() {
    // Check if current URL should be a domain
    this.handleDomainRouting();
    
    // Add domain links throughout the site
    this.convertDomainLinks();
    
    // Set up domain indicators
    this.addDomainIndicators();
  }
  
  handleDomainRouting() {
    const currentPath = window.location.pathname + window.location.hash;
    
    // Check .btc domains first (primary ecosystem)
    for (const [domain, path] of Object.entries({...this.btcDomainRoutes, ...this.btcAlternatives})) {
      if (currentPath === path || currentPath.startsWith(path)) {
        this.updatePageForDomain(domain, path, 'btc');
        break;
      }
    }
    
    // Check .zen domains (wellness focused)
    for (const [domain, path] of Object.entries(this.zenDomainRoutes)) {
      if (currentPath === path || currentPath.startsWith(path)) {
        this.updatePageForDomain(domain, path, 'zen');
        break;
      }
    }
  }
  
  updatePageForDomain(domain, path, type) {
    // Update title and meta tags
    const title = document.title;
    document.title = title.replace(/houma-xiaaa.*\.ic0\.app/, domain);
    
    // Update canonical URL
    const canonical = document.querySelector('link[rel="canonical"]');
    if (canonical) {
      canonical.href = `https://${domain}`;
    }
    
    // Update meta descriptions based on domain type
    const description = document.querySelector('meta[name="description"]');
    if (description && type === 'btc') {
      description.content = description.content.replace(/polyglot\.zen/g, domain);
    }
  }
  
  addDomainIndicators() {
    const currentPath = window.location.pathname;
    let activeDomain = null;
    let domainType = null;
    
    // Determine active domain
    for (const [domain, path] of Object.entries({...this.btcDomainRoutes, ...this.btcAlternatives})) {
      if (currentPath === path || currentPath.startsWith(path)) {
        activeDomain = domain;
        domainType = 'btc';
        break;
      }
    }
    
    if (!activeDomain) {
      for (const [domain, path] of Object.entries(this.zenDomainRoutes)) {
        if (currentPath === path || currentPath.startsWith(path)) {
          activeDomain = domain;
          domainType = 'zen';
          break;
        }
      }
    }
    
    if (activeDomain) {
      const indicator = document.createElement('div');
      const bgColor = domainType === 'btc' ? '#f7931a' : '#4a4af6'; // Bitcoin orange or zen blue
      const icon = domainType === 'btc' ? '₿' : '🧘';
      
      indicator.innerHTML = `
        <div style="position: fixed; top: 10px; right: 10px; background: ${bgColor}; color: white; padding: 8px 12px; border-radius: 8px; z-index: 10000; font-size: 12px; font-weight: 600; box-shadow: 0 2px 10px rgba(0,0,0,0.2);">
          ${icon} ${activeDomain}
        </div>
      `;
      document.body.appendChild(indicator);
    }
  }
  
  convertDomainLinks() {
    // Convert any hardcoded IC URLs to domain equivalents in displays
    document.querySelectorAll('a[href*="houma-xiaaa-aaaan-qz5xq-cai"]').forEach(link => {
      const href = link.href;
      const path = new URL(href).pathname + new URL(href).hash;
      
      // Check for .btc domain matches first
      for (const [domain, routePath] of Object.entries({...this.btcDomainRoutes, ...this.btcAlternatives})) {
        if (path === routePath || path.startsWith(routePath)) {
          if (link.textContent.includes('houma-xiaaa')) {
            link.textContent = link.textContent.replace(/houma-xiaaa.*\.ic0\.app/, domain);
          }
          link.title = `Visit ${domain}`;
          return;
        }
      }
      
      // Check for .zen domain matches
      for (const [domain, routePath] of Object.entries(this.zenDomainRoutes)) {
        if (path === routePath || path.startsWith(routePath)) {
          if (link.textContent.includes('houma-xiaaa')) {
            link.textContent = link.textContent.replace(/houma-xiaaa.*\.ic0\.app/, domain);
          }
          link.title = `Visit ${domain}`;
          return;
        }
      }
    });
  }
  
  // Utility method to get preferred domain for a path
  getPreferredDomain(path) {
    // Check .btc domains first (primary)
    for (const [domain, routePath] of Object.entries(this.btcDomainRoutes)) {
      if (path === routePath || path.startsWith(routePath)) {
        return domain;
      }
    }
    
    // Check .zen domains
    for (const [domain, routePath] of Object.entries(this.zenDomainRoutes)) {
      if (path === routePath || path.startsWith(routePath)) {
        return domain;
      }
    }
    
    return 'polyglot.btc'; // Default fallback
  }
  
  // Get all alternative domains for a given path
  getAlternativeDomains(path) {
    const alternatives = [];
    
    // Check all .btc domains
    for (const [domain, routePath] of Object.entries({...this.btcDomainRoutes, ...this.btcAlternatives})) {
      if (path === routePath || path.startsWith(routePath)) {
        alternatives.push(domain);
      }
    }
    
    // Check .zen domains
    for (const [domain, routePath] of Object.entries(this.zenDomainRoutes)) {
      if (path === routePath || path.startsWith(routePath)) {
        alternatives.push(domain);
      }
    }
    
    return alternatives;
  }
}

// Initialize when DOM is ready
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', () => {
    window.domainRouter = new MultiDomainRouter();
  });
} else {
  window.domainRouter = new MultiDomainRouter();
}
