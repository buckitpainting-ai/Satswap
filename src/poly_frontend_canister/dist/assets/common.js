// Common script for multi-page layout: loads header partial, highlights active link.
(function(){
  // Auto-create #site-header if it doesn't exist (so ALL pages get the header + wallet modal)
  var headerTarget = document.getElementById('site-header');
  if (!headerTarget) {
    headerTarget = document.createElement('div');
    headerTarget.id = 'site-header';
    document.body.insertBefore(headerTarget, document.body.firstChild);
  }

  fetch('./assets/partials/header.html')
    .then(function(r){ return r.text(); })
    .then(function(html){
      headerTarget.innerHTML = html;

      // Scripts injected via innerHTML don't execute – clone them into live <script> elements
      var injectedScripts = headerTarget.querySelectorAll('script');
      injectedScripts.forEach(function(old){
        var s = document.createElement('script');
        if (old.src) { s.src = old.src; } else { s.textContent = old.textContent; }
        old.parentNode.replaceChild(s, old);
      });

      highlightActiveNav();
      // Initialize wallet button after header loads
      initializeWalletButton();
    })
    .catch(function(err){ console.error('Failed to load header partial:', err); });

  // Initialize wallet button functionality
  function initializeWalletButton() {
    // Wait for universal wallet fix to load
    const checkServices = () => {
      const connectBtn = document.getElementById('connect-wallet');
      if (connectBtn) {
        // Add click handler to open wallet modal
        connectBtn.addEventListener('click', function() {
          openWalletModal();
        });
      } else {
        // Retry after a short delay
        setTimeout(checkServices, 100);
      }
    };
    checkServices();
  }

  // Wallet modal functions (made global)
  window.openWalletModal = function() {
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.style.display = 'flex';
    }
  };

  window.closeWalletModal = function() {
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.style.display = 'none';
    }
  };

  window.selectWallet = async function(walletType) {
    
    try {
      // Close modal first
      closeWalletModal();
      
      // 1. Prefer WalletService.connect() (from walletService.js) – has the full switch
      if (window.WalletService && typeof window.WalletService.connect === 'function') {
        const result = await window.WalletService.connect(walletType);
        if (result.ok) {
          updateWalletUI({ address: result.principal || result.address, walletType: result.walletType });
        } else {
          alert('Failed to connect ' + walletType + ': ' + (result.error || 'Unknown error'));
        }
        return;
      }

      // 2. Fall back to universal connectWallet (from universal-wallet-fix.js)
      if (window.connectWallet && typeof window.connectWallet === 'function') {
        await window.connectWallet(walletType);
        return;
      }

      // 3. Last-resort minimal fallback
      var result;
      switch(walletType) {
        case 'internet-identity':
          result = await window.WalletService.connectInternetIdentity();
          break;
        case 'plug':
          result = await window.WalletService.connectPlug();
          break;
        case 'stoic':
          result = await window.WalletService.connectStoic();
          break;
        case 'metamask':
          result = await window.WalletService.connectMetaMask();
          break;
        case 'phantom':
          result = await window.WalletService.connectPhantom();
          break;
        default:
          result = { success: false, error: walletType + ' not yet supported' };
      }
      
      if (result.success) {
        updateWalletUI(result);
      } else {
        alert('Failed to connect ' + walletType + ': ' + result.error);
      }
    } catch (error) {
      console.error('Wallet connection error:', error);
      alert(`Failed to connect ${walletType}: ${error.message}`);
    }
  };

  // Update wallet UI after successful connection
  function updateWalletUI(result) {
    const connectBtn = document.getElementById('connect-wallet');
    const walletInfo = document.getElementById('wallet-info');
    const walletAddress = document.getElementById('wallet-address');
    
    if (connectBtn && result.address) {
      connectBtn.innerHTML = `
        <span class="wallet-icon">✅</span>
        <span class="wallet-text">${result.address.substring(0, 8)}...</span>
      `;
      connectBtn.style.background = 'linear-gradient(45deg, #4ade80, #22c55e)';
    }
    
    if (walletInfo) {
      walletInfo.classList.remove('hidden');
    }
    
    if (walletAddress && result.address) {
      walletAddress.textContent = result.address;
    }
  }

  function highlightActiveNav(){
    const path = window.location.pathname.split('/').pop();
    const pageKey =
      path === '' || path === 'index.html' ? 'home' :
      path.includes('marketplace') ? 'marketplace' :
      path.includes('launchpad') ? 'launchpad' :
      path.includes('trading') ? 'trading' :
      path.includes('gaming') ? 'gaming' : '';
    if (!pageKey) return;
    const link = document.querySelector(`.nav-link[data-page="${pageKey}"]`);
    if (link) link.classList.add('active');
  }
})();