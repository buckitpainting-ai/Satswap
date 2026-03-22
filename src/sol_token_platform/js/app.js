/**
 * app.js — Main application init for Sol Token Creator on Internet Computer
 * Wires all modules together, manages UI state, and launches the application.
 */
window.APP = window.APP || {};

(function () {
  'use strict';

  // ── Toast notifications ─────────────────────────────────────────────────────

  window.APP.showToast = function(msg, type = 'info') {
    let container = document.getElementById('toast-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'toast-container';
      document.body.appendChild(container);
    }
    const toast = document.createElement('div');
    toast.className = `toast toast-${type}`;
    toast.textContent = msg;
    container.appendChild(toast);
    requestAnimationFrame(() => toast.classList.add('show'));
    setTimeout(() => {
      toast.classList.remove('show');
      setTimeout(() => toast.remove(), 400);
    }, 3500);
  };

  // ── Confetti ────────────────────────────────────────────────────────────────

  window.APP.confetti = function() {
    const canvas = document.createElement('canvas');
    canvas.style.cssText = 'position:fixed;top:0;left:0;width:100%;height:100%;pointer-events:none;z-index:9999;';
    document.body.appendChild(canvas);
    const ctx = canvas.getContext('2d');
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;

    const particles = Array.from({ length: 120 }, () => ({
      x: Math.random() * canvas.width,
      y: -10,
      vx: (Math.random() - 0.5) * 6,
      vy: Math.random() * 4 + 2,
      color: ['#9945FF','#14F195','#FFD700','#FF6B00','#00CFFF'][Math.floor(Math.random()*5)],
      size: Math.random() * 8 + 4,
      angle: Math.random() * Math.PI * 2,
      spin: (Math.random() - 0.5) * 0.2,
    }));

    let frame = 0;
    function draw() {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      particles.forEach(p => {
        p.x  += p.vx;
        p.y  += p.vy;
        p.vy += 0.1;
        p.angle += p.spin;
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.angle);
        ctx.fillStyle = p.color;
        ctx.fillRect(-p.size/2, -p.size/2, p.size, p.size);
        ctx.restore();
      });
      frame++;
      if (frame < 150) requestAnimationFrame(draw);
      else canvas.remove();
    }
    draw();
  };

  // ── Star field ──────────────────────────────────────────────────────────────

  function initStarField() {
    const canvas = document.getElementById('star-canvas');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    let stars = [];

    function resize() {
      canvas.width  = window.innerWidth;
      canvas.height = window.innerHeight;
      stars = Array.from({ length: 180 }, () => ({
        x: Math.random() * canvas.width,
        y: Math.random() * canvas.height,
        r: Math.random() * 1.5 + 0.3,
        a: Math.random(),
        da: (Math.random() - 0.5) * 0.008,
      }));
    }

    function draw() {
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      stars.forEach(s => {
        s.a = Math.max(0.05, Math.min(1, s.a + s.da));
        if (s.a <= 0.05 || s.a >= 1) s.da *= -1;
        ctx.beginPath();
        ctx.arc(s.x, s.y, s.r, 0, Math.PI * 2);
        ctx.fillStyle = `rgba(255,255,255,${s.a})`;
        ctx.fill();
      });
      requestAnimationFrame(draw);
    }

    window.addEventListener('resize', resize);
    resize();
    draw();
  }

  // ── UI state helpers ────────────────────────────────────────────────────────

  function updateAuthUI() {
    const auth    = window.APP.Auth;
    const isAuth  = auth.isAuthenticated();
    const solWallet = window.APP.SolanaWallet;

    // ICP connection button
    const btnII   = document.getElementById('btn-connect-ii');
    const btnWallet = document.getElementById('btn-wallet');
    if (btnII) {
      btnII.textContent = isAuth
        ? '🔑 ' + window.APP.CONSTANTS.shortPrincipal(auth.getPrincipal().toString())
        : 'Connect Internet Identity';
      btnII.className = isAuth ? 'btn btn-ghost btn-sm connected' : 'btn btn-primary btn-sm';
    }
    if (btnWallet) btnWallet.style.display = isAuth ? 'inline-flex' : 'none';

    // Solana wallet button
    const btnSol = document.getElementById('btn-connect-sol');
    if (btnSol) {
      const pk = solWallet.getPublicKey();
      btnSol.textContent = pk
        ? `◎ ${pk.slice(0,4)}…${pk.slice(-4)}`
        : 'Connect Solana Wallet';
      btnSol.className = pk ? 'btn btn-ghost btn-sm connected' : 'btn btn-sol btn-sm';
    }

    // Hero CTA
    const cta = document.getElementById('hero-cta');
    if (cta) {
      cta.disabled = false;
    }

    // Token explorer tabs visibility
    const myTokensTab = document.getElementById('tab-my-tokens');
    if (myTokensTab) myTokensTab.style.display = isAuth ? 'inline-block' : 'none';
  }

  // ── Explorer tabs ────────────────────────────────────────────────────────────

  function initExplorerTabs() {
    document.getElementById('tab-all-tokens')?.addEventListener('click', function () {
      setActiveTab(this);
      window.APP.TokenExplorer.showAll();
    });
    document.getElementById('tab-my-tokens')?.addEventListener('click', function () {
      setActiveTab(this);
      window.APP.TokenExplorer.loadUserTokens();
    });
    document.getElementById('btn-load-more')?.addEventListener('click', () => {
      window.APP.TokenExplorer.load();
    });
  }

  function setActiveTab(btn) {
    document.querySelectorAll('.explorer-tab').forEach(t => t.classList.remove('active'));
    btn.classList.add('active');
  }

  // ── Stats banner ────────────────────────────────────────────────────────────

  async function loadStats() {
    try {
      const PS = window.APP.PlatformService;
      const [stats, mktStats] = await Promise.all([
        PS.getStats(),
        PS.getMarketplaceStats().catch(() => null),
      ]);
      const el = document.getElementById('stats-banner');
      if (!el) return;
      let volumeStr = '—';
      if (mktStats) {
        const volICP = Number(mktStats.totalIcpVolume) / 1e8;
        volumeStr = volICP >= 1000
          ? (volICP / 1000).toFixed(1) + 'k ICP'
          : volICP.toFixed(2) + ' ICP';
      }
      el.innerHTML = `
        <div class="stat-item"><span>${Number(stats.totalTokens)}</span>Tokens Created</div>
        <div class="stat-item"><span>${volumeStr}</span>Total Volume</div>
        <div class="stat-item"><span>${stats.splTemplateSet ? '\u2705 Live' : '\u23f3 Setup'}</span>Platform Status</div>
      `;
    } catch (_) { /* silent */ }
  }

  // ── Entry ────────────────────────────────────────────────────────────────────

  async function init() {
    // 1. Initialise star field animation immediately
    initStarField();

    // 2. Wait for dfinity libraries
    await window.__dfinityReady;

    // 3. Init ICP auth (checks existing session)
    const wasLoggedIn = await window.APP.Auth.init();
    updateAuthUI();
    if (wasLoggedIn) window.APP.WalletWidget.refreshBalances();

    // 4. Wire Auth events
    window.APP.Auth.on((event) => {
      updateAuthUI();
      if (event === 'login')  window.APP.WalletWidget.refreshBalances();
    });

    // 5. Wire Solana wallet events
    window.APP.SolanaWallet.on((event) => {
      updateAuthUI();
    });

    // 6. Wire buttons
    document.getElementById('btn-connect-ii')?.addEventListener('click', async () => {
      const auth = window.APP.Auth;
      if (auth.isAuthenticated()) {
        await auth.logout();
        updateAuthUI();
      } else {
        try { await auth.login(); }
        catch (e) { window.APP.showToast(e.message || 'Login failed', 'error'); }
      }
    });

    document.getElementById('btn-connect-sol')?.addEventListener('click', async () => {
      const sw = window.APP.SolanaWallet;
      if (sw.isConnected()) {
        await sw.disconnect();
      } else {
        try { await sw.connect(); window.APP.showToast('Solana wallet connected!', 'ok'); }
        catch (e) { window.APP.showToast(e.message || 'Wallet connection failed', 'error'); }
      }
    });

    document.getElementById('btn-wallet')?.addEventListener('click', () => {
      window.APP.WalletWidget.toggle();
    });

    document.getElementById('hero-cta')?.addEventListener('click', () => {
      window.APP.CreateWizard.open();
    });

    document.getElementById('nav-create')?.addEventListener('click', (e) => {
      e.preventDefault();
      window.APP.CreateWizard.open();
    });

    // 7. Load explorer + stats
    initExplorerTabs();
    loadStats();
    window.APP.TokenExplorer.load(true);

    // 8. Hash router — /#/token/{id} → token detail page
    function handleRoute() {
      const hash = window.location.hash;
      const m    = hash.match(/^#\/token\/(\d+)$/);
      if (m) {
        window.APP.TokenDetail.show(parseInt(m[1], 10));
      } else {
        window.APP.TokenDetail.hide();
      }
    }
    window.addEventListener('hashchange', handleRoute);
    handleRoute(); // handle on initial load (e.g. shared link)

    // 9. Scroll nav highlight
    window.addEventListener('scroll', _updateNavHighlight, { passive: true });

    console.log('[app] Sol Token Creator initialized.');
  }

  function _updateNavHighlight() {
    const sections = document.querySelectorAll('section[id]');
    const scrollY  = window.scrollY + 80;
    sections.forEach(sec => {
      const link = document.querySelector(`nav a[href="#${sec.id}"]`);
      if (!link) return;
      const top    = sec.offsetTop;
      const bottom = top + sec.offsetHeight;
      link.classList.toggle('nav-active', scrollY >= top && scrollY < bottom);
    });
  }

  // Start when DOM ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }

})();
