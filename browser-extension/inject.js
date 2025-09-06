// 🚀 REVOLUTIONARY INTERNET INJECTION SCRIPT
// Injected into page context to handle domain routing at the lowest level

(function() {
  'use strict';
  
  console.log('🌟 Revolutionary Internet Domain Handler Injected!');
  
  // Override window.location behavior for revolutionary domains
  const originalLocation = window.location;
  
  // Revolutionary TLDs
  const REVOLUTIONARY_TLDS = ['btc', 'eth', 'sol', 'zen', 'dao', 'defi', 'nft', 'web3', 'crypto', 'dex', 'swap', 'icp', 'matic', 'arb', 'op', 'avax', 'dot', 'atom', 'shop', 'store', 'app', 'game', 'ai', 'meme', 'fun', 'cool', 'space', 'pizza', 'coffee', 'music', 'art', 'photo'];
  
  // Intercept navigation attempts to revolutionary domains
  const originalOpen = window.open;
  window.open = function(url, target, features) {
    if (url && typeof url === 'string') {
      try {
        const urlObj = new URL(url, window.location.origin);
        const domain = urlObj.hostname;
        const parts = domain.split('.');
        
        if (parts.length >= 2) {
          const tld = parts[parts.length - 1];
          
          if (REVOLUTIONARY_TLDS.includes(tld)) {
            console.log(`🎯 Intercepted revolutionary domain: ${domain}`);
            
            // Redirect to IC canister with domain context
            const icUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app${urlObj.pathname}${urlObj.search}`;
            return originalOpen.call(this, icUrl, target, features);
          }
        }
      } catch (e) {
        // Fall back to original behavior
      }
    }
    
    return originalOpen.call(this, url, target, features);
  };
  
  // Intercept form submissions to revolutionary domains
  document.addEventListener('submit', function(e) {
    const form = e.target;
    if (form.action) {
      try {
        const actionUrl = new URL(form.action, window.location.origin);
        const domain = actionUrl.hostname;
        const parts = domain.split('.');
        
        if (parts.length >= 2) {
          const tld = parts[parts.length - 1];
          
          if (REVOLUTIONARY_TLDS.includes(tld)) {
            e.preventDefault();
            console.log(`🎯 Intercepted form submission to revolutionary domain: ${domain}`);
            
            // Redirect form to IC canister
            const icUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app${actionUrl.pathname}${actionUrl.search}`;
            form.action = icUrl;
            form.submit();
          }
        }
      } catch (e) {
        // Continue with original submission
      }
    }
  });
  
  // Add revolutionary domain detection to all links
  function enhanceLinks() {
    const links = document.querySelectorAll('a[href]');
    
    links.forEach(link => {
      if (link.dataset.revolutionaryEnhanced) return; // Already processed
      
      const href = link.getAttribute('href');
      if (href) {
        try {
          const url = new URL(href, window.location.origin);
          const domain = url.hostname;
          const parts = domain.split('.');
          
          if (parts.length >= 2) {
            const tld = parts[parts.length - 1];
            
            if (REVOLUTIONARY_TLDS.includes(tld)) {
              link.dataset.revolutionaryEnhanced = 'true';
              
              // Add click handler to intercept
              link.addEventListener('click', function(e) {
                e.preventDefault();
                console.log(`🚀 Navigating to revolutionary domain: ${domain}`);
                
                // Navigate to IC canister
                const icUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app${url.pathname}${url.search}`;
                window.location.href = icUrl;
              });
              
              // Add visual indicator
              if (!link.querySelector('.revolutionary-badge')) {
                const badge = document.createElement('span');
                badge.className = 'revolutionary-badge';
                badge.innerHTML = ' 🚀';
                badge.style.cssText = `
                  color: #667eea;
                  font-size: 0.8em;
                  margin-left: 2px;
                `;
                link.appendChild(badge);
              }
            }
          }
        } catch (e) {
          // Invalid URL, skip
        }
      }
    });
  }
  
  // Enhance links on page load
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', enhanceLinks);
  } else {
    enhanceLinks();
  }
  
  // Monitor for dynamically added links
  const observer = new MutationObserver(function(mutations) {
    mutations.forEach(function(mutation) {
      mutation.addedNodes.forEach(function(node) {
        if (node.nodeType === Node.ELEMENT_NODE) {
          if (node.tagName === 'A' && node.href) {
            enhanceLinks();
          } else if (node.querySelectorAll) {
            const links = node.querySelectorAll('a[href]');
            if (links.length > 0) {
              enhanceLinks();
            }
          }
        }
      });
    });
  });
  
  if (document.body) {
    observer.observe(document.body, {
      childList: true,
      subtree: true
    });
  }
  
  // Add keyboard shortcut for quick domain access
  document.addEventListener('keydown', function(e) {
    if (e.ctrlKey && e.shiftKey && e.key === 'P') {
      e.preventDefault();
      window.open('https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app', '_blank');
    }
  });
  
  // Expose revolutionary API for websites to use
  window.revolutionaryInternet = {
    version: '1.0.0',
    supportedTLDs: REVOLUTIONARY_TLDS,
    navigate: function(domain) {
      const parts = domain.split('.');
      if (parts.length >= 2) {
        const tld = parts[parts.length - 1];
        
        if (REVOLUTIONARY_TLDS.includes(tld)) {
          const icUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app`;
          window.location.href = icUrl;
          return true;
        }
      }
      return false;
    },
    isRevolutionaryDomain: function(domain) {
      const parts = domain.split('.');
      if (parts.length >= 2) {
        const tld = parts[parts.length - 1];
        return REVOLUTIONARY_TLDS.includes(tld);
      }
      return false;
    }
  };
  
  console.log('✅ Revolutionary Internet API exposed on window.revolutionaryInternet');
  console.log('🔥 Press Ctrl+Shift+P for quick portal access!');
  
})();
