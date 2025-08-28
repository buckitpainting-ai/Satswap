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
    // Wait for services to be available
    const checkServices = () => {
      if (window.WalletService && window.connectWallet) {
        const connectBtn = document.getElementById('connect-wallet');
        if (connectBtn) {
          connectBtn.addEventListener('click', window.connectWallet);
          console.log('✅ Wallet button initialized');
        }
      } else {
        // Retry after a short delay
        setTimeout(checkServices, 100);
      }
    };
    checkServices();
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