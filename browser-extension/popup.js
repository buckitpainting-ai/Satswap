// 🚀 REVOLUTIONARY INTERNET BROWSER POPUP
// Controls the browser extension popup interface

const FEATURED_DOMAINS = [
  { domain: 'polyglot', tld: 'btc', icon: '🌐', desc: 'Revolutionary Portal' },
  { domain: 'defi', tld: 'eth', icon: '💰', desc: 'DeFi Hub' },
  { domain: 'gaming', tld: 'zen', icon: '🎮', desc: 'Web3 Gaming' },
  { domain: 'nft', tld: 'sol', icon: '🎨', desc: 'NFT Marketplace' },
  { domain: 'swap', tld: 'dex', icon: '🔄', desc: 'Token Exchange' },
  { domain: 'wallet', tld: 'crypto', icon: '💎', desc: 'Multi-Chain Wallet' },
  { domain: 'dao', tld: 'dao', icon: '🏛️', desc: 'DAO Governance' },
  { domain: 'web3', tld: 'web3', icon: '🌍', desc: 'Web3 Platform' },
  { domain: 'trade', tld: 'btc', icon: '📈', desc: 'Bitcoin Trading' },
  { domain: 'stake', tld: 'eth', icon: '🏆', desc: 'ETH Staking' },
  { domain: 'bridge', tld: 'sol', icon: '🌉', desc: 'Cross-Chain Bridge' },
  { domain: 'yield', tld: 'defi', icon: '🌱', desc: 'Yield Farming' },
  { domain: 'mint', tld: 'nft', icon: '✨', desc: 'NFT Minting' },
  { domain: 'vote', tld: 'dao', icon: '🗳️', desc: 'Governance Voting' },
  { domain: 'shop', tld: 'shop', icon: '🛒', desc: 'Crypto Shopping' },
  { domain: 'music', tld: 'music', icon: '🎵', desc: 'Music Platform' }
];

document.addEventListener('DOMContentLoaded', async () => {
  console.log('🚀 Revolutionary Internet Popup Loaded!');
  
  // Load stats
  loadStats();
  
  // Setup search
  setupSearch();
  
  // Load featured domains
  loadFeaturedDomains();
});

async function loadStats() {
  try {
    // Get usage stats from storage
    const result = await chrome.storage.local.get(['domainStats']);
    const stats = result.domainStats || {};
    
    // Update display
    document.getElementById('todayVisits').textContent = stats.totalVisits || '0';
    
    console.log('📊 Stats loaded:', stats);
  } catch (error) {
    console.error('Error loading stats:', error);
  }
}

function setupSearch() {
  const searchInput = document.getElementById('domainSearch');
  const domainsList = document.getElementById('domainsList');
  
  let searchTimeout;
  
  searchInput.addEventListener('input', (e) => {
    const query = e.target.value.toLowerCase().trim();
    
    clearTimeout(searchTimeout);
    
    if (query.length < 2) {
      domainsList.innerHTML = '';
      return;
    }
    
    searchTimeout = setTimeout(() => {
      performSearch(query);
    }, 300);
  });
}

function performSearch(query) {
  const domainsList = document.getElementById('domainsList');
  
  // Filter featured domains based on query
  const results = FEATURED_DOMAINS.filter(item => 
    item.domain.includes(query) || 
    item.tld.includes(query) ||
    item.desc.toLowerCase().includes(query)
  );
  
  if (results.length === 0) {
    domainsList.innerHTML = `
      <div style="text-align: center; padding: 20px; opacity: 0.7;">
        🔍 No domains found for "${query}"
        <br><br>
        <small>Try: btc, eth, sol, zen, defi, nft, dao, web3</small>
      </div>
    `;
    return;
  }
  
  domainsList.innerHTML = results.map(item => `
    <div class="domain-item" onclick="visitDomain('${item.domain}', '${item.tld}')">
      <div class="domain-icon">${item.icon}</div>
      <div>
        <div class="domain-name">${item.domain}.${item.tld}</div>
        <div style="font-size: 11px; opacity: 0.8;">${item.desc}</div>
      </div>
    </div>
  `).join('');
}

function loadFeaturedDomains() {
  // Featured domains are already in the HTML, but we can add click tracking
  const quickButtons = document.querySelectorAll('.quick-btn');
  
  quickButtons.forEach(button => {
    button.addEventListener('click', () => {
      // Track click
      trackDomainVisit(button.textContent.trim());
    });
  });
}

function visitDomain(domain, tld) {
  console.log(`🎯 Visiting revolutionary domain: ${domain}.${tld}`);
  
  // Track the visit
  trackDomainVisit(`${domain}.${tld}`);
  
  // Send message to background script
  chrome.runtime.sendMessage({
    action: 'visitDomain',
    domain: domain,
    tld: tld
  }, (response) => {
    if (response && response.success) {
      console.log('✅ Domain visit successful');
      
      // Show success feedback
      showNotification(`🚀 Opening ${domain}.${tld}...`);
      
      // Close popup after a brief delay
      setTimeout(() => {
        window.close();
      }, 500);
    } else {
      console.error('❌ Domain visit failed');
      showNotification('❌ Failed to open domain', 'error');
    }
  });
}

function trackDomainVisit(domainName) {
  chrome.storage.local.get(['domainStats'], (result) => {
    const stats = result.domainStats || {};
    const tld = domainName.split('.').pop();
    
    stats[tld] = (stats[tld] || 0) + 1;
    stats.totalVisits = (stats.totalVisits || 0) + 1;
    stats.lastVisit = Date.now();
    
    // Track daily visits
    const today = new Date().toDateString();
    stats.daily = stats.daily || {};
    stats.daily[today] = (stats.daily[today] || 0) + 1;
    
    chrome.storage.local.set({ domainStats: stats });
    
    // Update display
    document.getElementById('todayVisits').textContent = stats.daily[today] || '1';
  });
}

function showNotification(message, type = 'success') {
  // Create notification element
  const notification = document.createElement('div');
  notification.style.cssText = `
    position: fixed;
    top: 10px;
    left: 50%;
    transform: translateX(-50%);
    background: ${type === 'error' ? '#ff4444' : '#44ff44'};
    color: white;
    padding: 8px 16px;
    border-radius: 20px;
    font-size: 12px;
    z-index: 10000;
    animation: slideIn 0.3s ease-out;
  `;
  
  notification.textContent = message;
  document.body.appendChild(notification);
  
  // Add CSS animation
  const style = document.createElement('style');
  style.textContent = `
    @keyframes slideIn {
      from { opacity: 0; transform: translateX(-50%) translateY(-20px); }
      to { opacity: 1; transform: translateX(-50%) translateY(0); }
    }
  `;
  document.head.appendChild(style);
  
  // Remove after 2 seconds
  setTimeout(() => {
    notification.remove();
    style.remove();
  }, 2000);
}

// Quick access functions
window.visitDomain = visitDomain;

// Keyboard shortcuts
document.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') {
    const searchInput = document.getElementById('domainSearch');
    if (searchInput.value.trim()) {
      // Try to visit the first search result
      const firstResult = document.querySelector('.domain-item');
      if (firstResult) {
        firstResult.click();
      }
    } else {
      // Default to polyglot.btc
      visitDomain('polyglot', 'btc');
    }
  }
  
  if (e.key === 'Escape') {
    window.close();
  }
});

// Focus search input on popup open
document.getElementById('domainSearch').focus();

console.log('✅ Revolutionary Internet popup ready!');
