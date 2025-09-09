// 🚀 REVOLUTIONARY INTERNET CONTENT SCRIPT
// Injects revolutionary domain handling into all web pages

console.log('🌟 Revolutionary Internet Content Script Loaded!');

// Inject domain context into pages
const script = document.createElement('script');
script.src = chrome.runtime.getURL('inject.js');
(document.head || document.documentElement).appendChild(script);
script.remove();

// Check if we're on a revolutionary domain page
chrome.runtime.sendMessage({ action: 'getDomainInfo' }, (response) => {
  if (response && response.domain) {
    console.log(`🎯 Revolutionary domain detected: ${response.domain}`);
    
    // Add revolutionary domain indicator to page
    const indicator = document.createElement('div');
    indicator.id = 'revolutionary-indicator';
    indicator.innerHTML = `
      <div style="
        position: fixed;
        top: 10px;
        right: 10px;
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 8px 16px;
        border-radius: 20px;
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        font-size: 12px;
        font-weight: 600;
        z-index: 999999;
        box-shadow: 0 4px 12px rgba(0,0,0,0.3);
        backdrop-filter: blur(10px);
        border: 1px solid rgba(255,255,255,0.2);
        cursor: pointer;
        transition: all 0.3s ease;
      " onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'">
        🚀 ${response.domain} - Revolutionary Internet
      </div>
    `;
    
    document.body.appendChild(indicator);
    
    // Add click handler for indicator
    indicator.addEventListener('click', () => {
      window.open(`https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app`, '_blank');
    });
  }
});

// Monitor for revolutionary domain links on the page
function monitorRevolutionaryLinks() {
  const links = document.querySelectorAll('a[href]');
  
  links.forEach(link => {
    const href = link.getAttribute('href');
    if (href) {
      try {
        const url = new URL(href, window.location.origin);
        const domain = url.hostname;
        const parts = domain.split('.');
        
        if (parts.length >= 2) {
          const tld = parts[parts.length - 1];
          
          // Check if this is a revolutionary TLD
          const revolutionaryTLDs = ['btc', 'eth', 'sol', 'zen', 'dao', 'defi', 'nft', 'web3', 'crypto', 'dex', 'swap', 'icp', 'matic', 'arb', 'op', 'avax', 'dot', 'atom', 'shop', 'store', 'app', 'game', 'ai', 'meme', 'fun', 'cool', 'space', 'pizza', 'coffee', 'music', 'art', 'photo'];
          
          if (revolutionaryTLDs.includes(tld)) {
            // Add revolutionary indicator to the link
            link.style.position = 'relative';
            
            const badge = document.createElement('span');
            badge.innerHTML = '🚀';
            badge.style.cssText = `
              position: absolute;
              top: -5px;
              right: -5px;
              font-size: 10px;
              background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
              border-radius: 50%;
              width: 16px;
              height: 16px;
              display: flex;
              align-items: center;
              justify-content: center;
              z-index: 1000;
              pointer-events: none;
            `;
            
            link.appendChild(badge);
            
            // Add title attribute
            link.title = `🚀 Revolutionary Internet Domain: ${domain}`;
          }
        }
      } catch (e) {
        // Invalid URL, skip
      }
    }
  });
}

// Run link monitoring
document.addEventListener('DOMContentLoaded', monitorRevolutionaryLinks);

// Monitor for dynamically added links
const observer = new MutationObserver((mutations) => {
  mutations.forEach((mutation) => {
    mutation.addedNodes.forEach((node) => {
      if (node.nodeType === Node.ELEMENT_NODE) {
        const links = node.querySelectorAll ? node.querySelectorAll('a[href]') : [];
        if (links.length > 0) {
          monitorRevolutionaryLinks();
        }
      }
    });
  });
});

observer.observe(document.body, {
  childList: true,
  subtree: true
});

// Add revolutionary search functionality
function addRevolutionarySearch() {
  // Only add if not already present
  if (document.getElementById('revolutionary-search')) return;
  
  const searchContainer = document.createElement('div');
  searchContainer.id = 'revolutionary-search';
  searchContainer.style.cssText = `
    position: fixed;
    top: 50px;
    right: 10px;
    width: 300px;
    background: rgba(0,0,0,0.9);
    backdrop-filter: blur(10px);
    border-radius: 10px;
    padding: 15px;
    color: white;
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
    z-index: 999998;
    display: none;
    border: 1px solid rgba(255,255,255,0.2);
  `;
  
  searchContainer.innerHTML = `
    <h4 style="margin: 0 0 10px 0; font-size: 14px;">🔍 Revolutionary Domain Search</h4>
    <input type="text" id="rev-search-input" placeholder="Search 956+ domains..." style="
      width: 100%;
      padding: 8px;
      border: 1px solid rgba(255,255,255,0.3);
      border-radius: 5px;
      background: rgba(255,255,255,0.1);
      color: white;
      font-size: 12px;
    ">
    <div id="rev-search-results" style="margin-top: 10px; max-height: 200px; overflow-y: auto;"></div>
  `;
  
  document.body.appendChild(searchContainer);
  
  // Add search functionality
  const searchInput = document.getElementById('rev-search-input');
  const searchResults = document.getElementById('rev-search-results');
  
  searchInput.addEventListener('input', (e) => {
    const query = e.target.value.toLowerCase();
    if (query.length < 2) {
      searchResults.innerHTML = '';
      return;
    }
    
    // Mock search results (in real app, this would query the canister)
    const mockResults = [
      'polyglot.btc', 'defi.eth', 'gaming.zen', 'nft.sol', 'swap.dex'
    ].filter(domain => domain.includes(query));
    
    searchResults.innerHTML = mockResults.map(domain => `
      <div style="
        padding: 5px;
        cursor: pointer;
        border-radius: 3px;
        font-size: 12px;
      " onmouseover="this.style.background='rgba(255,255,255,0.1)'" onmouseout="this.style.background='transparent'" onclick="window.open('https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app', '_blank')">
        🚀 ${domain}
      </div>
    `).join('');
  });
}

// Show search on Ctrl+Shift+R
document.addEventListener('keydown', (e) => {
  if (e.ctrlKey && e.shiftKey && e.key === 'R') {
    e.preventDefault();
    addRevolutionarySearch();
    const searchContainer = document.getElementById('revolutionary-search');
    searchContainer.style.display = searchContainer.style.display === 'none' ? 'block' : 'none';
  }
});

// Close search when clicking outside
document.addEventListener('click', (e) => {
  const searchContainer = document.getElementById('revolutionary-search');
  if (searchContainer && !searchContainer.contains(e.target)) {
    searchContainer.style.display = 'none';
  }
});

console.log('✅ Revolutionary Internet features loaded! Press Ctrl+Shift+R to search domains.');
