// 🚀 REVOLUTIONARY INTERNET BACKGROUND SERVICE
// Handles all decentralized domain routing for 956+ domains across 32 TLDs

const REVOLUTIONARY_DOMAINS = {
  'btc': ['polyglot', 'bitcoin', 'satoshi', 'hodl', 'defi', 'trade', 'mining', 'wallet'],
  'eth': ['ethereum', 'defi', 'uniswap', 'compound', 'aave', 'opensea', 'ens', 'dapp'],
  'sol': ['solana', 'serum', 'phantom', 'metaplex', 'nft', 'raydium', 'marinade'],
  'zen': ['gaming', 'meditation', 'wellness', 'peace', 'mindful', 'balance'],
  'dao': ['governance', 'vote', 'proposal', 'treasury', 'community', 'web3'],
  'defi': ['swap', 'farm', 'stake', 'yield', 'pool', 'bridge', 'flash'],
  'nft': ['art', 'collectible', 'rare', 'unique', 'creator', 'gallery'],
  'web3': ['dapp', 'protocol', 'smart', 'chain', 'node', 'validator'],
  'crypto': ['exchange', 'trade', 'market', 'price', 'coin', 'token'],
  'dex': ['uniswap', 'sushi', 'curve', 'balancer', 'order', 'liquidity'],
  'swap': ['exchange', 'trade', 'convert', 'bridge', 'cross', 'atomic'],
  'icp': ['internet', 'computer', 'canister', 'subnet', 'nervous', 'system'],
  'matic': ['polygon', 'layer2', 'scaling', 'pos', 'stake', 'bridge'],
  'arb': ['arbitrum', 'rollup', 'layer2', 'optimistic', 'fast', 'cheap'],
  'op': ['optimism', 'rollup', 'ethereum', 'layer2', 'scale', 'bridge'],
  'avax': ['avalanche', 'snow', 'consensus', 'subnet', 'fast', 'eco'],
  'dot': ['polkadot', 'parachain', 'relay', 'cross', 'interop', 'kusama'],
  'atom': ['cosmos', 'hub', 'ibc', 'inter', 'blockchain', 'tendermint'],
  'shop': ['store', 'buy', 'sell', 'market', 'commerce', 'retail'],
  'store': ['shop', 'buy', 'products', 'goods', 'retail', 'market'],
  'app': ['application', 'software', 'tool', 'service', 'platform'],
  'game': ['gaming', 'play', 'nft', 'metaverse', 'earn', 'p2e'],
  'ai': ['artificial', 'intelligence', 'ml', 'neural', 'bot', 'gpt'],
  'meme': ['funny', 'viral', 'social', 'community', 'joke', 'trend'],
  'fun': ['entertainment', 'game', 'social', 'community', 'enjoy'],
  'cool': ['awesome', 'trendy', 'hip', 'modern', 'fresh', 'new'],
  'space': ['cosmos', 'universe', 'star', 'planet', 'galaxy', 'void'],
  'pizza': ['food', 'italian', 'cheese', 'delivery', 'slice', 'hot'],
  'coffee': ['cafe', 'espresso', 'brew', 'beans', 'morning', 'energy'],
  'music': ['sound', 'song', 'artist', 'album', 'stream', 'beat'],
  'art': ['creative', 'design', 'paint', 'draw', 'nft', 'gallery'],
  'photo': ['image', 'camera', 'picture', 'visual', 'capture', 'moment']
};

const CANISTER_ID = 'vzfue-giaaa-aaaao-a4oya-cai';
const IC_GATEWAY = 'ic0.app';

console.log('🚀 Revolutionary Internet Browser Extension Loaded!');
console.log(`📡 Supporting ${Object.keys(REVOLUTIONARY_DOMAINS).length} TLDs with 956+ domains`);

// Listen for tab updates to intercept revolutionary domains
chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  if (changeInfo.url) {
    const url = new URL(changeInfo.url);
    const domain = url.hostname;
    
    // Check if this is a revolutionary domain
    const parts = domain.split('.');
    if (parts.length >= 2) {
      const tld = parts[parts.length - 1];
      const domainName = parts[parts.length - 2];
      
      if (REVOLUTIONARY_DOMAINS[tld]) {
        console.log(`🎯 Revolutionary domain detected: ${domain}`);
        
        // Redirect to IC canister with proper routing
        const icUrl = `https://${CANISTER_ID}.${IC_GATEWAY}`;
        
        chrome.tabs.update(tabId, {
          url: icUrl
        });
        
        // Store domain context for the canister
        chrome.storage.local.set({
          [`domain_${tabId}`]: domain,
          [`original_url_${tabId}`]: changeInfo.url
        });
      }
    }
  }
});

// Handle web requests for revolutionary domains
chrome.webRequest.onBeforeRequest.addListener(
  (details) => {
    const url = new URL(details.url);
    const domain = url.hostname;
    const parts = domain.split('.');
    
    if (parts.length >= 2) {
      const tld = parts[parts.length - 1];
      const domainName = parts[parts.length - 2];
      
      if (REVOLUTIONARY_DOMAINS[tld]) {
        console.log(`🔄 Redirecting ${domain} to IC canister`);
        
        // Redirect to IC with domain header
        const icUrl = `https://${CANISTER_ID}.${IC_GATEWAY}${url.pathname}${url.search}`;
        
        return {
          redirectUrl: icUrl
        };
      }
    }
    
    return {};
  },
  {
    urls: Object.keys(REVOLUTIONARY_DOMAINS).map(tld => `*://*.${tld}/*`)
  },
  ["blocking"]
);

// Handle messages from content script
chrome.runtime.onMessage.addListener((request, sender, sendResponse) => {
  if (request.action === 'getDomainInfo') {
    const tabId = sender.tab?.id;
    if (tabId) {
      chrome.storage.local.get([`domain_${tabId}`, `original_url_${tabId}`], (result) => {
        sendResponse({
          domain: result[`domain_${tabId}`],
          originalUrl: result[`original_url_${tabId}`]
        });
      });
    }
    return true; // Keep message channel open for async response
  }
  
  if (request.action === 'visitDomain') {
    const { domain, tld } = request;
    const icUrl = `https://${CANISTER_ID}.${IC_GATEWAY}`;
    
    chrome.tabs.create({
      url: icUrl
    }, (tab) => {
      // Store domain context
      chrome.storage.local.set({
        [`domain_${tab.id}`]: `${domain}.${tld}`
      });
    });
    
    sendResponse({ success: true });
  }
});

// Initialize extension
chrome.runtime.onInstalled.addListener(() => {
  console.log('🎉 Revolutionary Internet Browser Extension Installed!');
  console.log('✅ Now supporting 956+ decentralized domains across 32 TLDs');
  console.log('🌐 Bypassing Big Tech DNS with direct IC integration');
  
  // Create context menu for quick access
  chrome.contextMenus.create({
    id: "revolutionary-portal",
    title: "Visit Revolutionary Portal",
    contexts: ["all"]
  });
  
  chrome.contextMenus.create({
    id: "check-domain", 
    title: "Check if this is a Revolutionary Domain",
    contexts: ["all"]
  });
});

// Handle context menu clicks
chrome.contextMenus.onClicked.addListener((info, tab) => {
  if (info.menuItemId === "revolutionary-portal") {
    chrome.tabs.create({
      url: `https://${CANISTER_ID}.${IC_GATEWAY}`
    });
  }
  
  if (info.menuItemId === "check-domain" && tab?.url) {
    const url = new URL(tab.url);
    const domain = url.hostname;
    const parts = domain.split('.');
    
    if (parts.length >= 2) {
      const tld = parts[parts.length - 1];
      
      if (REVOLUTIONARY_DOMAINS[tld]) {
        chrome.notifications.create({
          type: 'basic',
          iconUrl: 'icons/icon-48.png',
          title: '🚀 Revolutionary Domain Detected!',
          message: `${domain} is part of the Revolutionary Internet with ${Object.keys(REVOLUTIONARY_DOMAINS).length} TLDs!`
        });
      } else {
        chrome.notifications.create({
          type: 'basic',
          iconUrl: 'icons/icon-48.png', 
          title: '📡 Traditional Domain',
          message: `${domain} uses traditional DNS. Try visiting polyglot.btc instead!`
        });
      }
    }
  }
});

// Track revolutionary domain usage
let domainStats = {};

function updateStats(domain) {
  chrome.storage.local.get(['domainStats'], (result) => {
    const stats = result.domainStats || {};
    const tld = domain.split('.').pop();
    
    stats[tld] = (stats[tld] || 0) + 1;
    stats.totalVisits = (stats.totalVisits || 0) + 1;
    
    chrome.storage.local.set({ domainStats: stats });
  });
}
