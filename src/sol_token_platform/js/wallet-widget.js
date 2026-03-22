/**
 * wallet-widget.js — In-dapp wallet panel showing ICP/token balances
 * and canister cycle top-up feature.
 */
window.APP = window.APP || {};

window.APP.WalletWidget = (function () {
  'use strict';

  const C  = window.APP.CONSTANTS;
  const ML = window.APP.MultiLedger;
  const PS = window.APP.PlatformService;

  let _visible  = false;
  let _balances = {};
  let _container = null;

  // ── DOM ────────────────────────────────────────────────────────────────────

  function buildPanel() {
    const el = document.createElement('div');
    el.id = 'wallet-panel';
    el.className = 'wallet-panel glass-card';
    el.innerHTML = `
      <div class="wallet-panel-header">
        <span class="wallet-title">💼 My Wallet</span>
        <button class="btn-icon" id="wallet-close">✕</button>
      </div>
      <div class="wallet-principal" id="wallet-principal-display">
        <span id="wallet-principal-text" class="principal-short" title=""></span>
        <button class="btn-copy-principal" id="btn-copy-principal" title="Copy your principal ID">📋</button>
      </div>
      <div class="wallet-balances" id="wallet-balances-list">
        <div class="loading-hint">Loading balances…</div>
      </div>
      <hr class="wallet-divider">
      <div class="wallet-topup-section">
        <h4>⚡ Top-Up Canister Cycles</h4>
        <p class="topup-hint">Convert ICP to cycles for any canister you own.</p>
        <input type="text"  id="topup-canister-id"  placeholder="Canister ID (e.g. xxxxx-…)" class="input-field" />
        <input type="number" id="topup-icp-amount"  placeholder="ICP amount (e.g. 0.5)"      class="input-field" min="0.0001" step="0.0001" />
        <button id="btn-topup-canister" class="btn btn-gradient btn-sm">Top-Up Cycles</button>
        <div id="topup-status" class="status-msg"></div>
      </div>
    `;
    document.body.appendChild(el);
    _container = el;

    el.querySelector('#wallet-close').addEventListener('click', hide);
    el.querySelector('#btn-topup-canister').addEventListener('click', handleTopUp);

    return el;
  }

  // ── Balance rendering ──────────────────────────────────────────────────────

  function renderBalances() {
    const list = _container?.querySelector('#wallet-balances-list');
    if (!list) return;

    if (Object.keys(_balances).length === 0) {
      list.innerHTML = '<div class="loading-hint">Loading balances…</div>';
      return;
    }

    list.innerHTML = C.TOKENS.map(t => {
      const raw     = _balances[t.key] ?? 0n;
      const display = C.formatAmount(raw, t.decimals, 4);
      const isZero  = raw === 0n;
      return `
        <div class="balance-row ${isZero ? 'balance-zero' : ''}">
          <span class="balance-icon" style="color:${t.color}">${t.icon}</span>
          <span class="balance-symbol">${t.label}</span>
          <span class="balance-amount">${display}</span>
        </div>
      `;
    }).join('');
  }

  // ── Top-up handler ─────────────────────────────────────────────────────────

  async function handleTopUp() {
    const btn      = document.getElementById('btn-topup-canister');
    const statusEl = document.getElementById('topup-status');
    const canisterId = document.getElementById('topup-canister-id').value.trim();
    const icpAmount  = parseFloat(document.getElementById('topup-icp-amount').value);

    statusEl.textContent = '';
    statusEl.className = 'status-msg';

    if (!canisterId) { statusEl.textContent = '⚠️ Enter a canister ID'; statusEl.className = 'status-msg warn'; return; }
    if (!icpAmount || icpAmount <= 0) { statusEl.textContent = '⚠️ Enter a valid ICP amount'; statusEl.className = 'status-msg warn'; return; }

    const auth = window.APP.Auth;
    if (!auth.isAuthenticated()) {
      statusEl.textContent = '⚠️ Connect Internet Identity first.';
      statusEl.className = 'status-msg warn';
      return;
    }

    const icpE8s = Math.round(icpAmount * 1e8);

    try {
      btn.disabled = true;
      btn.textContent = 'Approving…';
      statusEl.textContent = 'Step 1/2: Approving ICP spend…';
      statusEl.className = 'status-msg info';

      await ML.approve('ICP', icpE8s, auth.getAgent());

      btn.textContent = 'Topping Up…';
      statusEl.textContent = 'Step 2/2: Converting ICP → cycles…';

      const result = await PS.topUpCanister(canisterId, icpE8s, { agent: auth.getAgent() });
      if (result.ok) {
        statusEl.textContent = `✅ Canister topped up successfully!`;
        statusEl.className = 'status-msg ok';
        document.getElementById('topup-icp-amount').value = '';
        // Refresh ICP balance
        const principal = auth.getPrincipal();
        _balances['ICP'] = await ML.getBalance('ICP', principal);
        renderBalances();
      } else {
        throw new Error(result.err);
      }
    } catch (err) {
      statusEl.textContent = `❌ ${err.message || err}`;
      statusEl.className = 'status-msg error';
    } finally {
      btn.disabled = false;
      btn.textContent = 'Top-Up Cycles';
    }
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  function show() {
    if (!_container) buildPanel();
    _visible = true;
    _container.classList.add('visible');
    const auth = window.APP.Auth;
    if (auth.isAuthenticated()) {
      const p = auth.getPrincipal().toString();
      const short = _container.querySelector('#wallet-principal-text');
      if (short) {
        short.textContent = '🔑 ' + C.shortPrincipal(p);
        short.title = p;
      }
      const copyBtn = _container.querySelector('#btn-copy-principal');
      if (copyBtn) {
        copyBtn.onclick = () => {
          navigator.clipboard.writeText(p).then(() => {
            copyBtn.textContent = '✅';
            copyBtn.title = 'Copied!';
            setTimeout(() => { copyBtn.textContent = '📋'; copyBtn.title = 'Copy your principal ID'; }, 1800);
          }).catch(() => {
            // fallback for browsers that restrict clipboard
            const ta = document.createElement('textarea');
            ta.value = p;
            ta.style.cssText = 'position:fixed;opacity:0';
            document.body.appendChild(ta);
            ta.select();
            document.execCommand('copy');
            document.body.removeChild(ta);
            copyBtn.textContent = '✅';
            setTimeout(() => { copyBtn.textContent = '📋'; }, 1800);
          });
        };
      }
      refreshBalances();
    }
  }

  function hide() {
    _visible = false;
    _container?.classList.remove('visible');
  }

  function toggle() {
    _visible ? hide() : show();
  }

  async function refreshBalances() {
    const auth = window.APP.Auth;
    if (!auth.isAuthenticated()) return;
    try {
      _balances = await ML.getAllBalances(auth.getPrincipal());
      renderBalances();
    } catch (e) {
      console.warn('[wallet-widget] Balance refresh error:', e);
    }
  }

  // Close on outside click
  document.addEventListener('click', (e) => {
    if (_visible && _container && !_container.contains(e.target) &&
        !e.target.closest('#btn-wallet')) {
      hide();
    }
  });

  return { show, hide, toggle, refreshBalances };
})();
