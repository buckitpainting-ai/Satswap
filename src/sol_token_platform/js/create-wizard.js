/**
 * create-wizard.js — 3-step token creation wizard
 * Step 1: Token Details
 * Step 2: Tier & Options
 * Step 3: Payment & Launch
 */
window.APP = window.APP || {};

window.APP.CreateWizard = (function () {
  'use strict';

  const C  = window.APP.CONSTANTS;
  const PS = window.APP.PlatformService;
  const ML = window.APP.MultiLedger;

  // ── State ──────────────────────────────────────────────────────────────────

  const state = {
    step:              1,
    tokenName:         '',
    tokenSymbol:       '',
    totalSupply:       1_000_000_000,
    decimals:          9,
    description:       '',
    websiteUrl:        '',
    twitterHandle:     '',
    telegramLink:      '',
    discordLink:       '',
    logoUrl:           '',
    // mintAuthority = user's Solana wallet pubkey (base58), so they control MintTo.
    // The actual SPL mint address is auto-generated on-chain by the canister.
    mintAuthority:     '',
    tierKey:           'Standard',
    addZenswap:        false,
    paymentTokenKey:   'ICP',
    feeQuote:          null,
    isLoading:         false,
    txStatus:          '',
  };

  let _el = null;

  // ── Entry point ─────────────────────────────────────────────────────────────

  function open() {
    const auth = window.APP.Auth;
    if (!auth.isAuthenticated()) {
      window.APP.showToast('Please connect Internet Identity first.', 'warn');
      return;
    }
    // Auto-fill the mint authority from the connected Solana wallet (if any).
    // The actual SPL mint address is derived on-chain by the canister — no manual input needed.
    state.mintAuthority = window.APP.SolanaWallet.getPublicKey() || '';
    state.step = 1;

    _el = document.getElementById('wizard-modal');
    if (!_el) { _buildModal(); _el = document.getElementById('wizard-modal'); }
    _renderStep();
    _el.classList.add('visible');
    document.body.classList.add('modal-open');
  }

  function close() {
    document.getElementById('wizard-modal')?.classList.remove('visible');
    document.body.classList.remove('modal-open');
  }

  // ── Modal HTML ─────────────────────────────────────────────────────────────

  function _buildModal() {
    const modal = document.createElement('div');
    modal.id = 'wizard-modal';
    modal.className = 'modal-overlay';
    modal.innerHTML = `
      <div class="modal-box wizard-box glass-card">
        <div class="modal-header">
          <div class="wizard-steps" id="wizard-step-indicators"></div>
          <button class="btn-icon modal-close" id="wizard-close">✕</button>
        </div>
        <div class="wizard-body" id="wizard-body"></div>
        <div class="wizard-footer" id="wizard-footer"></div>
      </div>
    `;
    document.body.appendChild(modal);
    modal.addEventListener('click', e => { if (e.target === modal) close(); });
    modal.querySelector('#wizard-close').addEventListener('click', close);
  }

  // ── Renderers ──────────────────────────────────────────────────────────────

  function _renderStep() {
    _renderStepIndicators();
    switch (state.step) {
      case 1: _renderStep1(); break;
      case 2: _renderStep2(); break;
      case 3: _renderStep3(); break;
    }
  }

  function _renderStepIndicators() {
    const el = document.getElementById('wizard-step-indicators');
    if (!el) return;
    el.innerHTML = [
      { n: 1, label: 'Token Details' },
      { n: 2, label: 'Tier & Options' },
      { n: 3, label: 'Payment & Launch' },
    ].map(s => `
      <div class="step-indicator ${s.n === state.step ? 'active' : s.n < state.step ? 'done' : ''}">
        <div class="step-num">${s.n < state.step ? '✓' : s.n}</div>
        <div class="step-label">${s.label}</div>
      </div>
    `).join('<div class="step-connector"></div>');
  }

  function _renderStep1() {
    const body   = document.getElementById('wizard-body');
    const footer = document.getElementById('wizard-footer');

    body.innerHTML = `
      <h2 class="wizard-title gradient-text">Token Details</h2>
      <p class="wizard-sub">Tell us about your Solana SPL token.</p>
      <div class="form-grid">
        <div class="form-group">
          <label>Token Name <span class="req">*</span></label>
          <input id="w-name" class="input-field" placeholder="e.g. My Awesome Token" value="${esc(state.tokenName)}" maxlength="64" />
        </div>
        <div class="form-group">
          <label>Symbol <span class="req">*</span></label>
          <input id="w-symbol" class="input-field" placeholder="e.g. MAT" value="${esc(state.tokenSymbol)}" maxlength="8" />
        </div>
        <div class="form-group">
          <label>Total Supply <span class="req">*</span></label>
          <input id="w-supply" type="number" class="input-field" value="${state.totalSupply}" min="1" />
        </div>
        <div class="form-group">
          <label>Decimals</label>
          <input id="w-decimals" type="number" class="input-field" value="${state.decimals}" min="0" max="18" />
        </div>
        <div class="form-group form-full">
          <label>Solana Mint Authority <small class="optional-label">(optional)</small></label>
          <input id="w-mint-auth" class="input-field" placeholder="Your Phantom / Solana wallet address" value="${esc(state.mintAuthority)}" />
          <small class="field-hint">🤖 Your SPL mint address is <strong>auto-created on-chain</strong> by the platform — no setup needed.<br/>
          Optionally enter your Solana wallet address above to receive <strong>MintTo authority</strong> so you can issue tokens from Phantom.</small>
        </div>
        <div class="form-group form-full">
          <label>Description</label>
          <textarea id="w-desc" class="input-field" rows="3" placeholder="What is your token about?" maxlength="500">${esc(state.description)}</textarea>
        </div>
        <div class="form-group">
          <label>Logo URL</label>
          <input id="w-logo" class="input-field" placeholder="https://example.com/logo.png" value="${esc(state.logoUrl)}" />
        </div>
        <div class="form-group">
          <label>Website</label>
          <input id="w-website" class="input-field" placeholder="https://yourtoken.io" value="${esc(state.websiteUrl)}" />
        </div>
        <div class="form-group">
          <label>Twitter / X</label>
          <input id="w-twitter" class="input-field" placeholder="@yourtoken" value="${esc(state.twitterHandle)}" />
        </div>
        <div class="form-group">
          <label>Telegram</label>
          <input id="w-telegram" class="input-field" placeholder="https://t.me/yourgroup" value="${esc(state.telegramLink)}" />
        </div>
        <div class="form-group">
          <label>Discord</label>
          <input id="w-discord" class="input-field" placeholder="https://discord.gg/invite" value="${esc(state.discordLink)}" />
        </div>
      </div>
    `;

    footer.innerHTML = `
      <div></div>
      <button id="btn-next-1" class="btn btn-gradient">Next: Choose Tier →</button>
    `;
    document.getElementById('btn-next-1').addEventListener('click', _step1Next);
  }

  function _step1Next() {
    const errs = [];
    state.tokenName     = document.getElementById('w-name').value.trim();
    state.tokenSymbol   = document.getElementById('w-symbol').value.trim().toUpperCase();
    state.totalSupply   = parseInt(document.getElementById('w-supply').value) || 0;
    state.decimals      = parseInt(document.getElementById('w-decimals').value) ?? 9;
    state.mintAuthority = document.getElementById('w-mint-auth').value.trim();
    state.description   = document.getElementById('w-desc').value.trim();
    state.logoUrl       = document.getElementById('w-logo').value.trim();
    state.websiteUrl    = document.getElementById('w-website').value.trim();
    state.twitterHandle = document.getElementById('w-twitter').value.trim();
    state.telegramLink  = document.getElementById('w-telegram').value.trim();
    state.discordLink   = document.getElementById('w-discord').value.trim();

    if (!state.tokenName)      errs.push('Token Name is required');
    if (!state.tokenSymbol)    errs.push('Symbol is required');
    if (state.totalSupply < 1) errs.push('Total Supply must be ≥ 1');

    if (errs.length) { window.APP.showToast(errs[0], 'warn'); return; }
    state.step = 2; _renderStep();
  }

  function _renderStep2() {
    const body   = document.getElementById('wizard-body');
    const footer = document.getElementById('wizard-footer');

    const tiersHtml = C.TIERS.map(tier => `
      <div class="tier-card ${state.tierKey === tier.key ? 'selected' : ''}" data-tier="${tier.key}">
        ${tier.badge ? `<div class="tier-badge">${tier.badge}</div>` : ''}
        <div class="tier-gradient-bar" style="background:${tier.gradient}"></div>
        <div class="tier-price gradient-text" style="background:${tier.gradient};-webkit-background-clip:text;-webkit-text-fill-color:transparent;">${tier.usdDisplay}</div>
        <div class="tier-name">${tier.label}</div>
        <ul class="tier-features">
          ${tier.features.map(f => `<li class="feat-yes">✓ ${f}</li>`).join('')}
          ${tier.missing.map(f => `<li class="feat-no">✗ ${f}</li>`).join('')}
        </ul>
      </div>
    `).join('');

    const zenswapUsd = C.ZENSWAP_ADDON.usdDisplay;
    body.innerHTML = `
      <h2 class="wizard-title gradient-text">Choose Your Tier</h2>
      <p class="wizard-sub">Select the plan that fits your project.</p>
      <div class="tier-grid">${tiersHtml}</div>
      <div class="addon-section ${state.tierKey === 'Premium' ? 'addon-included' : ''}">
        <label class="addon-row">
          <input type="checkbox" id="w-zenswap" ${state.addZenswap || state.tierKey === 'Premium' ? 'checked' : ''} ${state.tierKey === 'Premium' ? 'disabled' : ''} />
          <span class="addon-label">
            <img src="https://zenswap.io/favicon.ico" class="addon-icon" onerror="this.src=''" />
            Add Zenswap DEX Listing
            ${state.tierKey === 'Premium' ? '<span class="addon-included-badge">Included</span>' : `<span class="addon-price">${zenswapUsd}</span>`}
          </span>
        </label>
        <p class="addon-hint">Automatically list your token on Zenswap DEX after creation.</p>
      </div>
    `;

    footer.innerHTML = `
      <button id="btn-back-2" class="btn btn-ghost">← Back</button>
      <button id="btn-next-2" class="btn btn-gradient">Next: Payment →</button>
    `;

    // Tier card selection
    document.querySelectorAll('.tier-card').forEach(card => {
      card.addEventListener('click', () => {
        document.querySelectorAll('.tier-card').forEach(c => c.classList.remove('selected'));
        card.classList.add('selected');
        state.tierKey = card.dataset.tier;
        // Auto-include zenswap addon for Premium
        const zenswapEl = document.getElementById('w-zenswap');
        if (state.tierKey === 'Premium') {
          zenswapEl.checked = true;
          zenswapEl.disabled = true;
          card.closest('.modal-box').querySelector('.addon-section').classList.add('addon-included');
        } else {
          zenswapEl.disabled = false;
          card.closest('.modal-box').querySelector('.addon-section').classList.remove('addon-included');
        }
      });
    });

    document.getElementById('btn-back-2').addEventListener('click', () => { state.step = 1; _renderStep(); });
    document.getElementById('btn-next-2').addEventListener('click', () => {
      state.addZenswap = document.getElementById('w-zenswap').checked;
      state.step = 3; _renderStep();
      _loadFeeQuotes();
    });
  }

  async function _loadFeeQuotes() {
    const body = document.getElementById('wizard-body');
    const quotesEl = document.querySelector('.payment-quotes');
    if (!quotesEl) return;
    quotesEl.innerHTML = '<div class="loading-spinner"></div>';
    try {
      const quotes = await PS.quoteAllTokens(state.tierKey);
      state.feeQuotes = quotes; // cache
      _renderPaymentOptions(quotes);
    } catch (err) {
      console.error('[wizard] Fee quote error:', err);
      quotesEl.innerHTML = '<p class="error-hint">Failed to load fee quotes. Please try again.</p>';
    }
  }

  function _renderPaymentOptions(quotes) {
    const el = document.querySelector('.payment-quotes');
    if (!el) return;

    el.innerHTML = `
      <div class="payment-token-grid">
        ${quotes.map(q => {
          const tokenInfo = C.getToken(q.tokenKey);
          if (!tokenInfo) return '';
          const amount = C.formatAmount(q.amountBigInt, tokenInfo.decimals, 6);
          return `
            <label class="payment-option ${state.paymentTokenKey === q.tokenKey ? 'selected' : ''}">
              <input type="radio" name="payment-token" value="${q.tokenKey}" ${state.paymentTokenKey === q.tokenKey ? 'checked' : ''} />
              <span class="po-icon" style="color:${tokenInfo.color}">${tokenInfo.icon}</span>
              <span class="po-name">${tokenInfo.label}</span>
              <span class="po-amount">${amount}</span>
            </label>
          `;
        }).join('')}
      </div>
    `;

    el.querySelectorAll('input[name="payment-token"]').forEach(inp => {
      inp.addEventListener('change', () => {
        state.paymentTokenKey = inp.value;
        el.querySelectorAll('.payment-option').forEach(o => o.classList.remove('selected'));
        inp.closest('.payment-option').classList.add('selected');
      });
    });
  }

  function _renderStep3() {
    const body   = document.getElementById('wizard-body');
    const footer = document.getElementById('wizard-footer');

    const tierInfo = C.TIERS.find(t => t.key === state.tierKey);

    body.innerHTML = `
      <h2 class="wizard-title gradient-text">Payment & Launch</h2>
      <p class="wizard-sub">Review your order and choose a payment token.</p>
      <div class="review-summary glass-card-inner">
        <div class="review-row"><span>Token</span><strong>${esc(state.tokenName)} (${esc(state.tokenSymbol)})</strong></div>
        <div class="review-row"><span>Tier</span><strong style="background:${tierInfo.gradient};-webkit-background-clip:text;-webkit-text-fill-color:transparent;">${tierInfo.label} — ${tierInfo.usdDisplay}</strong></div>
        ${state.addZenswap && state.tierKey !== 'Premium' ? `<div class="review-row"><span>Zenswap Listing</span><strong>+${C.ZENSWAP_ADDON.usdDisplay}</strong></div>` : ''}
        <div class="review-row"><span>Solana Mint</span><small class="field-hint">🤖 Auto-generated on-chain at launch</small></div>
        ${state.mintAuthority ? `<div class="review-row"><span>Mint Authority</span><small class="mono">${esc(state.mintAuthority.slice(0,8))}…${esc(state.mintAuthority.slice(-6))}</small></div>` : '<div class="review-row"><span>Mint Authority</span><small class="field-hint">Platform (can transfer later)</small></div>'}
      </div>
      <h3 class="section-label">Select Payment Token</h3>
      <div class="payment-quotes">
        <div class="loading-spinner"></div>
      </div>
      <div id="launch-status" class="launch-status"></div>
    `;

    footer.innerHTML = `
      <button id="btn-back-3" class="btn btn-ghost">← Back</button>
      <button id="btn-launch" class="btn btn-gradient btn-launch">
        🚀 Approve & Launch Token
      </button>
    `;

    document.getElementById('btn-back-3').addEventListener('click', () => { state.step = 2; _renderStep(); });
    document.getElementById('btn-launch').addEventListener('click', _handleLaunch);
  }

  async function _handleLaunch() {
    const btn      = document.getElementById('btn-launch');
    const statusEl = document.getElementById('launch-status');
    const auth     = window.APP.Auth;

    if (!auth.isAuthenticated()) {
      window.APP.showToast('Connect Internet Identity first.', 'warn');
      return;
    }

    const tokenInfo = C.getToken(state.paymentTokenKey);
    const quote     = state.feeQuotes?.find(q => q.tokenKey === state.paymentTokenKey);
    if (!quote) { window.APP.showToast('No fee quote loaded. Wait a moment.', 'warn'); return; }

    function setStatus(msg, type = 'info') {
      statusEl.innerHTML = msg;
      statusEl.className = `launch-status ${type}`;
    }

    try {
      btn.disabled = true;
      state.isLoading = true;

      // Check if this is the user's first token — if so, skip the ICRC-2 approve
      // entirely since the backend will not pull any fee for the first token.
      const priorTokens = await PS.getUserTokens(auth.getPrincipal(), { agent: auth.getAgent() });
      const isFirstFree = Array.isArray(priorTokens) && priorTokens.length === 0;

      if (isFirstFree) {
        setStatus('🎁 First token is free — skipping payment approval…', 'info');
      } else {
        setStatus('Step 1/3: Approving payment…', 'info');
        const approveAmount = BigInt(quote.amountBigInt);
        await ML.approve(state.paymentTokenKey, approveAmount, auth.getAgent());
      }

      setStatus('Step 2/3: Creating Solana mint + ICP canister… (this takes 2–3 minutes, please keep this tab open)', 'info');

      const meta = {
        name          : state.tokenName,
        symbol        : state.tokenSymbol,
        totalSupply   : BigInt(state.totalSupply) * BigInt(10 ** state.decimals),
        decimals      : state.decimals,
        description   : state.description,
        websiteUrl    : state.websiteUrl,
        twitterHandle : state.twitterHandle,
        telegramLink  : state.telegramLink,
        discordLink   : state.discordLink,
        logoUrl       : state.logoUrl,
      };

      const result = await PS.createToken(
        meta, state.tierKey, state.paymentTokenKey,
        state.mintAuthority ? [state.mintAuthority] : [],   // mintAuthority: Candid ?Text
        [],  // metadataPdaB58: computed in future version with Solana web3.js
        { agent: auth.getAgent() }
      );

      if (result.err) throw new Error(result.err);

      const token = result.ok;

      // Zenswap add-on (Starter/Standard with checkbox)
      if (state.addZenswap && state.tierKey !== 'Premium') {
        setStatus('Step 3/3: Listing on Zenswap…', 'info');
        try {
          await ML.approve(state.paymentTokenKey,
            BigInt(state.feeQuotes.find(q => q.tokenKey === state.paymentTokenKey).amountBigInt),
            auth.getAgent()
          );
          await PS.addZenswapListing(Number(token.id), state.paymentTokenKey, { agent: auth.getAgent() });
        } catch (ze) {
          console.warn('[wizard] Zenswap listing failed (non-critical):', ze);
        }
      }

      // 🎉 Success!
      _showSuccess(token);

    } catch (err) {
      console.error('[wizard] Launch error:', err);
      setStatus(`❌ ${err.message || err}`, 'error');
      btn.disabled = false;
      state.isLoading = false;
    }
  }

  function _showSuccess(token) {
    const body   = document.getElementById('wizard-body');
    const footer = document.getElementById('wizard-footer');
    const icpId  = token.icpCanisterId?.[0]?.toString();

    body.innerHTML = `
      <div class="success-screen">
        <div class="success-icon">🎉</div>
        <h2 class="gradient-text">Token Created!</h2>
        <p class="success-sub">Your token is live on the Internet Computer.</p>
        <div class="success-details glass-card-inner">
          <div class="review-row"><span>Token</span><strong>${esc(token.meta.name)} (${esc(token.meta.symbol)})</strong></div>
          <div class="review-row"><span>Token ID</span><strong>#${token.id}</strong></div>
          ${icpId ? `<div class="review-row"><span>ICP Canister</span><a class="mono link" href="https://dashboard.internetcomputer.org/canister/${icpId}" target="_blank">${icpId}</a></div>` : ''}
          ${token.solMintAddress ? `<div class="review-row"><span>Solana Mint</span><a class="mono link" href="https://solscan.io/token/${token.solMintAddress}" target="_blank">${token.solMintAddress.slice(0,8)}…${token.solMintAddress.slice(-6)}</a></div>` : ''}
          <div class="review-row"><span>Tier</span><strong>${PS.variantKey(token.tier)}</strong></div>
        </div>
      </div>
    `;

    footer.innerHTML = `
      <button id="btn-done" class="btn btn-gradient btn-full">Done — View My Tokens</button>
    `;

    document.getElementById('btn-done').addEventListener('click', () => {
      close();
      window.APP.TokenExplorer.loadUserTokens();
      window.scrollTo({ top: document.getElementById('explore')?.offsetTop || 0, behavior: 'smooth' });
    });

    window.APP.confetti?.();
    window.APP.WalletWidget.refreshBalances();
    window.APP.TokenExplorer.reload();
  }

  // ── Utilities ──────────────────────────────────────────────────────────────
  function esc(s) { return (s || '').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;'); }

  return { open, close };
})();
