// Common script for multi-page layout: loads header partial, highlights active link.
(function(){
  const headerTarget = document.getElementById('site-header');
  if (headerTarget) {
    fetch('./assets/partials/header.html')
      .then(r => r.text())
      .then(html => {
        headerTarget.innerHTML = html;
        highlightActiveNav();
        // Initialize wallet button after header loads
        initializeWalletButton();
      })
      .catch(err => console.error('Failed to load header partial:', err));
  }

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
        console.log('✅ Wallet button initialized');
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
      console.log('🔗 Wallet modal opened');
    }
  };

  window.closeWalletModal = function() {
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.style.display = 'none';
      console.log('❌ Wallet modal closed');
    }
  };

  window.selectWallet = async function(walletType) {
    console.log(`🔗 Selecting ${walletType} wallet...`);
    
    try {
      // Close modal first
      closeWalletModal();
      
      // Use universal connectWallet if available, otherwise use our own implementation
      if (window.connectWallet && typeof window.connectWallet === 'function') {
        await window.connectWallet(walletType);
      } else {
        // Fallback to WalletService directly
        let result;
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
          default:
            result = { success: false, error: `${walletType} not yet supported` };
        }
        
        if (result.success) {
          updateWalletUI(result);
        } else {
          alert(`Failed to connect ${walletType}: ${result.error}`);
        }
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