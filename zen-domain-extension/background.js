// ZenDomain Browser Extension - Background Script
// Intercepts .zen domain requests and resolves them

const POLYART_CANISTER = 'vzfue-giaaa-aaaao-a4oya-cai';
const IC_GATEWAY = 'https://ic0.app';

// Domain to canister mapping
const DOMAIN_MAPPING = {
  'polyglot.zen': 'houma-xiaaa-aaaan-qz5xq-cai',
  'satoshi.zen': 'houma-xiaaa-aaaan-qz5xq-cai',
  'marketplace.zen': 'houma-xiaaa-aaaan-qz5xq-cai',
  'wallet.zen': 'houma-xiaaa-aaaan-qz5xq-cai',
  'gaming.zen': 'houma-xiaaa-aaaan-qz5xq-cai'
};

// Intercept .zen domain requests
chrome.webRequest.onBeforeRequest.addListener(
  function(details) {
    const url = new URL(details.url);
    const hostname = url.hostname;
    
    if (hostname.endsWith('.zen')) {
      console.log(`🌐 Intercepting .zen request: ${hostname}`);
      
      // Check if we have a direct mapping
      if (DOMAIN_MAPPING[hostname]) {
        const canisterId = DOMAIN_MAPPING[hostname];
        const redirectUrl = `${IC_GATEWAY}/${canisterId}.ic0.app${url.pathname}${url.search}`;
        
        console.log(`🔄 Redirecting ${hostname} -> ${redirectUrl}`);
        return { redirectUrl };
      }
      
      // For unknown .zen domains, try to resolve via PolyArt canister
      resolveDomainAsync(hostname).then(resolved => {
        if (resolved) {
          chrome.tabs.update(details.tabId, { 
            url: resolved 
          });
        }
      });
    }
  },
  { urls: ["*://*.zen/*"] },
  ["blocking"]
);

// Async domain resolution via PolyArt canister
async function resolveDomainAsync(domain) {
  try {
    // This would call your PolyArt canister's resolveDomain function
    const response = await fetch(`${IC_GATEWAY}/api/v2/canister/${POLYART_CANISTER}/call`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/cbor',
      },
      body: encodeCBOR({
        method_name: 'resolveDomain',
        arg: domain
      })
    });
    
    if (response.ok) {
      const data = await response.json();
      // Parse the response to get CNAME record
      return data.records?.find(r => r[0] === 'CNAME')?.[1];
    }
  } catch (error) {
    console.error('Domain resolution failed:', error);
  }
  
  return null;
}

// Simple CBOR encoding for IC calls
function encodeCBOR(data) {
  // Simplified - in real implementation use proper CBOR library
  return new Uint8Array([]);
}
