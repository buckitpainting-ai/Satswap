/**
 * token-explorer.js — Paginated grid of all tokens launched on the platform.
 */
window.APP = window.APP || {};

window.APP.TokenExplorer = (function () {
  'use strict';

  const C  = window.APP.CONSTANTS;
  const PS = window.APP.PlatformService;

  const PAGE_SIZE = 12;
  let _offset = 0;
  let _tokens  = [];
  let _mode    = 'all'; // 'all' | 'mine'

  // ── Public API ──────────────────────────────────────────────────────────────

  async function load(reset = false) {
    if (reset) { _offset = 0; _tokens = []; }

    const grid = document.getElementById('token-grid');
    const loadMoreBtn = document.getElementById('btn-load-more');
    if (!grid) return;

    _setLoading(true);
    try {
      const newTokens = await PS.getAllTokens(_offset, PAGE_SIZE);
      _tokens = reset ? newTokens : [..._tokens, ...newTokens];
      _offset += newTokens.length;

      _render(grid);

      if (loadMoreBtn) {
        loadMoreBtn.style.display = newTokens.length < PAGE_SIZE ? 'none' : 'block';
      }
    } catch (err) {
      console.error('[explorer] Load error:', err);
      grid.innerHTML = '<p class="error-hint">Failed to load tokens. Please refresh.</p>';
    } finally {
      _setLoading(false);
    }
  }

  async function loadUserTokens() {
    const auth = window.APP.Auth;
    if (!auth.isAuthenticated()) return;

    _mode = 'mine';
    const grid = document.getElementById('token-grid');
    if (!grid) return;

    _setLoading(true);
    try {
      const tokens = await PS.getUserTokens(auth.getPrincipal());
      _tokens = tokens;
      _offset = tokens.length;
      _render(grid);
      document.getElementById('btn-load-more')?.style && (document.getElementById('btn-load-more').style.display = 'none');
    } catch (err) {
      console.error('[explorer] User tokens error:', err);
    } finally {
      _setLoading(false);
    }
  }

  function reload() { load(true); }

  function showAll() {
    _mode = 'all';
    load(true);
  }

  // ── Rendering ───────────────────────────────────────────────────────────────

  function _render(grid) {
    if (_tokens.length === 0) {
      grid.innerHTML = `
        <div class="no-tokens">
          <div class="no-tokens-icon">🪙</div>
          <p>No tokens found yet. Be the first to create one!</p>
          <button class="btn btn-gradient" onclick="window.APP.CreateWizard.open()">Create Token</button>
        </div>
      `;
      return;
    }

    grid.innerHTML = _tokens.map(_renderCard).join('');
  }

  function _renderCard(token) {
    const tier     = PS.variantKey(token.tier);
    const tierInfo = C.TIERS.find(t => t.key === tier) || C.TIERS[0];
    const icpId    = token.icpCanisterId?.[0]?.toString();
    const age      = _timeAgo(Number(token.createdAt) / 1e9);

    const logoHtml = token.meta.logoUrl
      ? `<img src="${_esc(token.meta.logoUrl)}" class="token-logo" onerror="this.style.display='none'" alt="" />`
      : `<div class="token-logo-placeholder" style="background:${tierInfo.gradient}">${_esc(token.meta.symbol.slice(0,2))}</div>`;

    return `
      <div class="token-card glass-card" data-id="${token.id}">
        <div class="token-card-header" style="background:${tierInfo.gradient}"></div>
        <div class="token-card-body">
          <div class="token-logo-wrap">${logoHtml}</div>
          <div class="token-name-row">
            <span class="token-name">${_esc(token.meta.name)}</span>
            <span class="token-symbol">${_esc(token.meta.symbol)}</span>
          </div>
          <div class="token-tier-badge" style="background:${tierInfo.gradient}">${tier}</div>
          ${token.zenswapListed ? '<div class="token-zenswap-badge">⚡ Zenswap</div>' : ''}
          <p class="token-desc">${_esc(token.meta.description || 'No description')}</p>
          <div class="token-meta-row">
            <span title="Created ${age}" class="token-age">🕐 ${age}</span>
            <span class="token-id">#${token.id}</span>
          </div>
          <div class="token-links">
            <a href="https://solscan.io/token/${_esc(token.solMintAddress)}" target="_blank" class="token-link" title="View on Solscan">◎ Solscan</a>
            ${icpId ? `<a href="https://dashboard.internetcomputer.org/canister/${icpId}" target="_blank" class="token-link" title="ICP Canister">∞ ICP</a>` : ''}
            ${token.meta.websiteUrl ? `<a href="${_esc(token.meta.websiteUrl)}" target="_blank" class="token-link">🌐 Website</a>` : ''}
          </div>
          <a href="#/token/${token.id}" class="btn btn-gradient btn-full" style="margin-top:12px;text-align:center;display:block;text-decoration:none;">
            🏷️ View &amp; Buy
          </a>
        </div>
      </div>
    `;
  }

  function _setLoading(loading) {
    const spinner = document.getElementById('explorer-loading');
    if (spinner) spinner.style.display = loading ? 'flex' : 'none';
  }

  function _timeAgo(timestampSeconds) {
    const diff = Date.now() / 1000 - timestampSeconds;
    if (diff < 60)            return 'just now';
    if (diff < 3600)          return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400)         return `${Math.floor(diff / 3600)}h ago`;
    return `${Math.floor(diff / 86400)}d ago`;
  }

  function _esc(s) {
    return (s || '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
  }

  return { load, reload, loadUserTokens, showAll };
})();
