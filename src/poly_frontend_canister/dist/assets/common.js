// Common script for multi-page layout: loads header partial, highlights active link.
(function(){
  const headerTarget = document.getElementById('site-header');
  if (headerTarget) {
    fetch('./assets/partials/header.html')
      .then(r => r.text())
      .then(html => {
        headerTarget.innerHTML = html;
        highlightActiveNav();
        // Defer wallet init to existing app.js if present
      })
      .catch(err => console.error('Failed to load header partial:', err));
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