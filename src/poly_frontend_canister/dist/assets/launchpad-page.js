// Launchpad page specific bootstrap & UI wiring
(function(){
  const isLaunchpad = /launchpad\.html$/.test(window.location.pathname) || document.getElementById('launchpad-page');
  if (!isLaunchpad) return;

  async function refreshRecent(){
    const panel = document.getElementById('recent-launches');
    if (!panel || !window.LaunchpadService) return;
    try {
      const launches = await window.LaunchpadService.recentLaunches();
      panel.innerHTML = launches.length ? launches.map(l => `<li><span>${l.kind}</span> – <code>${l.spec?.symbol||l.spec?.name||'N/A'}</code></li>`).join('') : '<li>No launches yet</li>';
    } catch (e) {
      console.warn('Recent launches fetch failed', e);
    }
  }

  window.addEventListener('poly:services-ready', refreshRecent);
})();
