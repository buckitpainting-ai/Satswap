/**
 * token-detail.js — Token detail page rendered at /#/token/{id}
 *
 * Shows token info, active marketplace listings with buy UI,
 * and a listing form for the token owner.
 *
 * Depends on: constants.js, platform-service.js, marketplace-service.js,
 *             icp-auth.js, multi-ledger.js
 */
window.APP = window.APP || {};

window.APP.TokenDetail = (function () {
  'use strict';

  const C  = window.APP.CONSTANTS;
  const PS = window.APP.PlatformService;
  const MS = window.APP.MarketplaceService;

  let _container = null;
  let _currentTokenId = null;

  // ── Show / Hide ─────────────────────────────────────────────────────────────

  function show(tokenId) {
    _currentTokenId = tokenId;
    _ensureContainer();
    _container.style.display = 'block';
    document.getElementById('main-content')?.style && (document.getElementById('main-content').style.display = 'none');
    document.getElementById('token-explorer-section')?.style && (document.getElementById('token-explorer-section').style.display = 'none');
    _load(tokenId);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  function hide() {
    if (_container) _container.style.display = 'none';
    document.getElementById('main-content')?.style && (document.getElementById('main-content').style.display = '');
    document.getElementById('token-explorer-section')?.style && (document.getElementById('token-explorer-section').style.display = '');
    _currentTokenId = null;
    window.history.pushState(null, '', '/');
  }

  // ── Container bootstrap ──────────────────────────────────────────────────────

  function _ensureContainer() {
    if (_container) return;
    _container = document.createElement('div');
    _container.id = 'token-detail-page';
    _container.style.cssText = 'display:none; min-height:100vh; padding: 80px 16px 60px;';
    document.body.appendChild(_container);
  }

  // ── Main load ────────────────────────────────────────────────────────────────

  async function _load(tokenId) {
    _container.innerHTML = `
      <div style="max-width:860px;margin:0 auto;">
        <button id="td-back" class="btn btn-ghost btn-sm" style="margin-bottom:24px;">← Back to tokens</button>
        <div id="td-body"><div class="loading-spinner"></div></div>
      </div>`;
    _container.querySelector('#td-back').addEventListener('click', () => {
      hide();
    });

    try {
      const token = await PS.getToken(tokenId);
      if (!token) { _renderError('Token not found.'); return; }

      const [listings, userBalance, icpPriceUsd] = await Promise.all([
        MS.getListingsByToken(tokenId),
        (async () => {
          const auth  = window.APP.Auth;
          const icpId = token.icpCanisterId?.[0]?.toString();
          if (!auth.isAuthenticated() || !icpId) return null;
          try {
            return await MS.getTokenBalance(icpId, auth.getPrincipal().toString(), auth.getAgent());
          } catch (_) { return null; }
        })(),
        (async () => {
          try {
            const q = await PS.quoteFee('Starter', 'ICP');
            // Derive live ICP/USD price: fee in USD ÷ fee in ICP
            return (q.usdCents / 100) / (Number(q.amountBigInt) / 1e8);
          } catch (_) { return null; }
        })(),
      ]);
      const activeListings = listings.filter(l => l.active);
      _renderToken(token, activeListings, userBalance, icpPriceUsd);
    } catch (err) {
      _renderError('Failed to load token: ' + (err.message || err));
    }
  }

  // ── Error state ───────────────────────────────────────────────────────────────

  function _renderError(msg) {
    document.getElementById('td-body').innerHTML =
      `<div class="error-hint" style="padding:32px;text-align:center;">${_esc(msg)}</div>`;
  }

  // ── Token page render ─────────────────────────────────────────────────────────

  function _renderToken(token, activeListings, userBalance, icpPriceUsd) {
    const tier     = PS.variantKey(token.tier);
    const tierInfo = C.TIERS.find(t => t.key === tier) || C.TIERS[0];
    const icpId    = token.icpCanisterId?.[0]?.toString();
    const auth     = window.APP.Auth;
    const isOwner  = auth.isAuthenticated() &&
      auth.getPrincipal().toString() === token.creatorPrincipal.toString();
    const canList  = isOwner && icpId; // can list only if Standard/Premium (has ICP ledger)
    const canSend  = auth.isAuthenticated() && icpId && userBalance != null && userBalance > 0n;

    const logoHtml = token.meta.logoUrl
      ? `<img src="${_esc(token.meta.logoUrl)}" class="token-logo" style="width:80px;height:80px;border-radius:50%;object-fit:cover;" onerror="this.style.display='none'" alt="" />`
      : `<div style="width:80px;height:80px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:28px;font-weight:700;background:${tierInfo.gradient};">${_esc(token.meta.symbol.slice(0,2))}</div>`;

    const socialLinks = [
      token.meta.websiteUrl  && `<a href="${_esc(token.meta.websiteUrl)}" target="_blank" class="token-link">🌐 Website</a>`,
      token.meta.twitterHandle && `<a href="https://x.com/${_esc(token.meta.twitterHandle.replace('@',''))}" target="_blank" class="token-link">𝕏 Twitter</a>`,
      token.meta.telegramLink  && `<a href="${_esc(token.meta.telegramLink)}" target="_blank" class="token-link">✈ Telegram</a>`,
      token.meta.discordLink   && `<a href="${_esc(token.meta.discordLink)}" target="_blank" class="token-link">💬 Discord</a>`,
      `<a href="https://solscan.io/token/${_esc(token.solMintAddress)}" target="_blank" class="token-link">◎ Solscan</a>`,
      icpId ? `<a href="https://dashboard.internetcomputer.org/canister/${icpId}" target="_blank" class="token-link">∞ ICP Ledger</a>` : '',
    ].filter(Boolean).join('');

    const decimals = Number(token.meta.decimals);
    const balanceHtml = (auth.isAuthenticated() && icpId)
      ? `<div id="td-balance" style="margin-top:14px;padding:10px 14px;background:#0a0a14;border-radius:10px;display:inline-flex;align-items:center;gap:14px;flex-wrap:wrap;">
           <span style="opacity:0.7;font-size:0.85rem;">Your balance:</span>
           <span style="font-weight:700;font-size:1rem;" id="td-balance-val">${userBalance != null ? MS.formatTokenAmount(userBalance, decimals) : '…'}</span>
           <span style="opacity:0.6;font-size:0.85rem;">${_esc(token.meta.symbol)}</span>
           ${canSend ? `<button id="td-send-btn" class="btn btn-ghost btn-sm">↑ Send</button>` : ''}
         </div>`
      : '';
    const listButton = canList
      ? `<button id="td-list-btn" class="btn btn-gradient" style="margin-top:16px;">List Tokens for Sale</button>`
      : icpId
      ? ''
      : `<p class="field-hint" style="margin-top:12px;">Upgrade to Standard or Premium to list tokens on the marketplace.</p>`;

    const shareUrl       = `${window.location.origin}/#/token/${token.id}`;
    const twitterShareUrl = `https://x.com/intent/tweet?text=${encodeURIComponent('Buy $' + token.meta.symbol + ' (' + token.meta.name + ') on the ICP Sol Token Creator! \uD83D\uDE80')}&url=${encodeURIComponent(shareUrl)}`;

    document.getElementById('td-body').innerHTML = `
      <!-- Token header -->
      <div class="glass-card" style="padding:28px;margin-bottom:24px;">
        <div style="display:flex;align-items:flex-start;gap:20px;flex-wrap:wrap;">
          ${logoHtml}
          <div style="flex:1;min-width:200px;">
            <div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:6px;">
              <h1 style="margin:0;font-size:1.6rem;">${_esc(token.meta.name)}</h1>
              <span class="token-symbol" style="font-size:1rem;opacity:0.6;">$${_esc(token.meta.symbol)}</span>
              <span class="token-tier-badge" style="background:${tierInfo.gradient};padding:2px 10px;border-radius:20px;font-size:0.75rem;">${tier}</span>
              ${token.zenswapListed ? '<span class="token-zenswap-badge">⚡ Zenswap</span>' : ''}
            </div>
            <p style="margin:0 0 10px;opacity:0.8;">${_esc(token.meta.description || '')}</p>
            <div class="token-links" style="display:flex;flex-wrap:wrap;gap:8px;">${socialLinks}</div>
          </div>
        </div>
        <div style="margin-top:16px;display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
          <input type="text" value="${shareUrl}" readonly
            style="flex:1;min-width:180px;padding:6px 10px;border-radius:8px;border:1px solid var(--border);background:#0a0a14;font-size:0.8rem;color:#aaa;"
            onclick="this.select()" />
          <button class="btn btn-ghost btn-sm" onclick="navigator.clipboard.writeText('${shareUrl}').then(()=>window.APP.showToast('Link copied!','ok'))">
            📋 Copy link
          </button>
          <a href="${twitterShareUrl}" target="_blank" rel="noopener"
             class="btn btn-ghost btn-sm" style="text-decoration:none;">
            𝕏 Share on X
          </a>
        </div>
        ${balanceHtml}
        ${listButton}
      </div>

      <!-- Send form (hidden by default) -->
      ${canSend ? _renderSendForm(token, icpId) : ''}

      <!-- Listing form (hidden by default) -->
      ${canList ? _renderListForm(token, icpId) : ''}

      <!-- Active listings -->
      <div id="td-listings">
        <h2 style="margin-bottom:16px;">
          🏷️ Active Listings
          <span style="font-size:0.9rem;opacity:0.6;margin-left:8px;">(${activeListings.length})</span>
        </h2>
        ${activeListings.length === 0
          ? `<div class="glass-card" style="padding:32px;text-align:center;opacity:0.6;">No active listings yet.</div>`
          : activeListings.map(l => _renderListingCard(l, token, icpPriceUsd)).join('')
        }
      </div>
    `;

    // Wire send button
    if (canSend) {
      document.getElementById('td-send-btn')?.addEventListener('click', () => {
        const form = document.getElementById('td-send-form');
        if (form) form.style.display = form.style.display === 'none' ? 'block' : 'none';
      });
      _wireSendForm(token, icpId, userBalance);
    }

    // Wire list button
    if (canList) {
      document.getElementById('td-list-btn')?.addEventListener('click', () => {
        const form = document.getElementById('td-list-form');
        if (form) form.style.display = form.style.display === 'none' ? 'block' : 'none';
      });
      _wireListForm(token, icpId, icpPriceUsd);
    }

    // Wire all buy buttons
    activeListings.forEach(listing => {
      _wireBuyCard(listing, token);
    });
  }

  // ── Send form ──────────────────────────────────────────────────────────────────

  function _renderSendForm(token, icpId) {
    return `
      <div id="td-send-form" class="glass-card" style="display:none;padding:24px;margin-bottom:24px;">
        <h3 style="margin:0 0 16px;">Send ${_esc(token.meta.symbol)}</h3>
        <p class="field-hint">Send tokens directly to any principal — outside the marketplace.</p>
        <div class="form-grid" style="gap:16px;margin-bottom:16px;">
          <div>
            <label class="section-label">Recipient Principal ID</label>
            <input id="send-to" type="text" class="input-field" placeholder="e.g. aaaaa-aa…" />
          </div>
          <div>
            <label class="section-label">Amount (${_esc(token.meta.symbol)})</label>
            <input id="send-amount" type="number" class="input-field" min="0" step="any" placeholder="e.g. 1000" />
          </div>
        </div>
        <div id="send-status" class="status-msg" style="display:none;"></div>
        <button id="send-submit" class="btn btn-gradient">Send Tokens</button>
      </div>
    `;
  }

  function _wireSendForm(token, tokenLedgerId, userBalance) {
    const toIn      = document.getElementById('send-to');
    const amountIn  = document.getElementById('send-amount');
    const submitBtn = document.getElementById('send-submit');
    const statusEl  = document.getElementById('send-status');
    const decimals  = Number(token.meta.decimals);

    submitBtn?.addEventListener('click', async () => {
      const auth = window.APP.Auth;
      if (!auth.isAuthenticated()) {
        window.APP.showToast('Connect Internet Identity first', 'error');
        return;
      }
      const toPrincipal = (toIn.value || '').trim();
      const displayAmt  = parseFloat(amountIn.value);
      if (!toPrincipal) { window.APP.showToast('Enter a recipient principal', 'error'); return; }
      if (!displayAmt || displayAmt <= 0) { window.APP.showToast('Enter a valid amount', 'error'); return; }

      const rawAmt = BigInt(Math.round(displayAmt * Math.pow(10, decimals)));
      if (rawAmt > userBalance) {
        window.APP.showToast('Amount exceeds your balance', 'error');
        return;
      }

      submitBtn.disabled = true;
      statusEl.style.display = 'block';
      statusEl.textContent = 'Sending…';

      try {
        await MS.sendTokens(tokenLedgerId, toPrincipal, rawAmt, auth.getAgent());
        window.APP.showToast(`Sent ${displayAmt.toLocaleString()} ${token.meta.symbol}!`, 'ok');
        statusEl.textContent = 'Sent successfully!';
        toIn.value = '';
        amountIn.value = '';
        // Refresh page to update balance
        await _load(_currentTokenId);
      } catch (err) {
        statusEl.textContent = 'Error: ' + (err.message || err);
        window.APP.showToast('Send failed: ' + (err.message || err), 'error');
        submitBtn.disabled = false;
      }
    });
  }

  // ── Listing form ──────────────────────────────────────────────────────────────

  function _renderListForm(token, icpId) {
    return `
      <div id="td-list-form" class="glass-card" style="display:none;padding:24px;margin-bottom:24px;">
        <h3 style="margin:0 0 16px;">List Tokens for Sale</h3>
        <p class="field-hint">Deposit your ${_esc(token.meta.symbol)} tokens and set a price. Buyers pay ICP to receive your tokens.</p>
        <div class="form-grid" style="gap:16px;margin-bottom:16px;">
          <div>
            <label class="section-label">Tokens to deposit (${_esc(token.meta.symbol)})</label>
            <input id="list-amount" type="number" class="input-field" min="1" step="1" placeholder="e.g. 500000000" />
            <span class="field-hint">Display amount — enter how many ${_esc(token.meta.symbol)} tokens you want to list</span>
          </div>
          <div>
            <label class="section-label">Price per ${_esc(token.meta.symbol)} (USD)</label>
            <div style="display:flex;align-items:stretch;">
              <span style="padding:10px 12px;background:#0a0a14;border:1px solid var(--border);border-right:none;border-radius:8px 0 0 8px;opacity:0.7;">$</span>
              <input id="list-price-usd" type="number" class="input-field" min="0" step="any"
                style="border-radius:0 8px 8px 0;flex:1;" placeholder="e.g. 0.000001" />
            </div>
            <div id="list-price-converted" class="field-hint" style="margin-top:5px;min-height:1.2em;">
              Enter a price to see ICP conversion
            </div>
            <input id="list-price" type="hidden" value="0" />
          </div>
        </div>
        <div id="list-fee-preview" style="padding:10px;border-radius:8px;background:#0a0a14;margin-bottom:16px;display:none;">
          Listing fee: <strong id="list-fee-value">…</strong> ICP
        </div>
        <div id="list-status" class="status-msg" style="display:none;"></div>
        <button id="list-submit" class="btn btn-gradient" disabled>Approve & List</button>
      </div>
    `;
  }

  function _wireListForm(token, tokenLedgerId, icpPriceUsd) {
    const amountIn    = document.getElementById('list-amount');
    const priceUsdIn  = document.getElementById('list-price-usd');
    const priceHidden = document.getElementById('list-price');
    const priceConv   = document.getElementById('list-price-converted');
    const feeBox      = document.getElementById('list-fee-preview');
    const feeVal      = document.getElementById('list-fee-value');
    const submitBtn   = document.getElementById('list-submit');

    const tokenDecimals = Number(token.meta.decimals);
    const _icpPrice     = icpPriceUsd || null; // null = oracle unavailable
    const _icpLabel     = icpPriceUsd ? `$${icpPriceUsd.toFixed(2)}/ICP (live oracle)` : '$10/ICP (oracle unavailable, estimate only)';

    function usdToE8s(usdPerToken) {
      const rate = _icpPrice || 10;
      return Math.max(1, Math.round(usdPerToken / rate * 1e8));
    }

    async function updateFeePreview() {
      const displayAmt = parseFloat(amountIn.value);
      const usdPrice   = parseFloat(priceUsdIn.value);

      if (usdPrice > 0) {
        const e8s = usdToE8s(usdPrice);
        priceHidden.value = e8s;
        priceConv.textContent =
          `≈ ${e8s.toLocaleString()} ICP e8s per token  ·  ${(e8s / 1e8).toFixed(8)} ICP  ·  ${_icpLabel}`;
        priceConv.style.color = '#14F195';
      } else {
        priceHidden.value = 0;
        priceConv.textContent = 'Enter a price to see ICP conversion';
        priceConv.style.color = '';
      }

      if (!displayAmt || !usdPrice || displayAmt <= 0 || usdPrice <= 0) {
        feeBox.style.display = 'none';
        submitBtn.disabled = true;
        return;
      }
      const price  = usdToE8s(usdPrice);
      const rawAmt = BigInt(Math.round(displayAmt)) * BigInt(10) ** BigInt(tokenDecimals);
      try {
        const fee = await MS.getListingFeeQuote(rawAmt, price, tokenDecimals);
        feeBox.style.display = 'block';
        feeVal.textContent = MS.formatIcp(fee);
        submitBtn.disabled = false;
      } catch (_) {
        feeBox.style.display = 'none';
        submitBtn.disabled = true;
      }
    }

    amountIn?.addEventListener('input', updateFeePreview);
    priceUsdIn?.addEventListener('input', updateFeePreview);

    submitBtn?.addEventListener('click', async () => {
      const auth = window.APP.Auth;
      if (!auth.isAuthenticated()) {
        window.APP.showToast('Connect Internet Identity first', 'error');
        return;
      }
      const displayAmt = parseFloat(amountIn.value);
      const usdPrice   = parseFloat(priceUsdIn.value);
      if (!displayAmt || !usdPrice) { window.APP.showToast('Enter amount and USD price', 'error'); return; }
      const price = usdToE8s(usdPrice);

      submitBtn.disabled = true;
      const statusEl = document.getElementById('list-status');
      statusEl.style.display = 'block';

      const rawDepositAmt = BigInt(Math.round(displayAmt)) * BigInt(10) ** BigInt(tokenDecimals);

      try {
        const agentOpts = { agent: auth.getAgent() };
        await MS.listTokenForSale({
          tokenId        : Number(token.id),
          tokenLedgerId  : tokenLedgerId,
          tokensToDeposit: rawDepositAmt,
          pricePerUnitE8s: price,
          tokenDecimals  : tokenDecimals,
          agentOpts,
          onStatus: (msg) => { statusEl.textContent = msg; },
        });
        window.APP.showToast('Listing created!', 'ok');
        window.APP.confetti?.();
        await _load(_currentTokenId);
      } catch (err) {
        statusEl.textContent = 'Error: ' + (err.message || err);
        window.APP.showToast('Listing failed: ' + (err.message || err), 'error');
        submitBtn.disabled = false;
      }
    });
  }

  // ── Listing cards ─────────────────────────────────────────────────────────────

  function _renderListingCard(listing, token, icpPriceUsd) {
    const remaining = Number(listing.tokensRemaining);
    const decimals  = Number(token.meta.decimals);
    const priceE8s  = Number(listing.pricePerUnitE8s);
    const displayRemaining = MS.formatTokenAmount(remaining, decimals);
    const priceDisplay = MS.formatIcp(priceE8s);
    const priceUsdDisplay = (icpPriceUsd && priceE8s > 0)
      ? ` · ~$${(priceE8s / 1e8 * icpPriceUsd).toPrecision(4)}`
      : '';

    const percentSold = listing.tokensDeposited > 0n
      ? Math.round((1 - Number(listing.tokensRemaining) / Number(listing.tokensDeposited)) * 100)
      : 0;

    return `
      <div class="glass-card" style="padding:20px;margin-bottom:16px;" data-listing="${listing.id}">
        <div style="display:flex;justify-content:space-between;align-items:flex-start;flex-wrap:wrap;gap:12px;margin-bottom:14px;">
          <div>
            <div style="font-size:1.2rem;font-weight:600;">${displayRemaining} ${_esc(token.meta.symbol)} available</div>
            <div style="opacity:0.6;font-size:0.85rem;">${percentSold}% sold · ${_timeAgo(Number(listing.listedAt) / 1e9)}</div>
          </div>
          <div style="text-align:right;">
            <div style="font-size:1.1rem;font-weight:600;">${priceDisplay} ICP${priceUsdDisplay}</div>
            <div style="opacity:0.6;font-size:0.75rem;">per ${_esc(token.meta.symbol)}</div>
          </div>
        </div>
        <!-- Progress bar -->
        <div style="height:4px;background:#1a1a2e;border-radius:4px;margin-bottom:16px;overflow:hidden;">
          <div style="height:100%;width:${percentSold}%;background:linear-gradient(90deg,#9945FF,#14F195);border-radius:4px;"></div>
        </div>
        <!-- Buy widget -->
        <div class="buy-widget" data-listing="${listing.id}" data-price="${priceE8s}" data-remaining="${remaining}" data-decimals="${decimals}" data-symbol="${_esc(token.meta.symbol)}">
          <div style="display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap;">
            <div style="flex:1;min-width:140px;">
              <label class="section-label">Amount to buy (${_esc(token.meta.symbol)})</label>
              <input type="number" class="input-field buy-amount-input" min="1" step="1"
                placeholder="Enter amount" style="margin-top:4px;" />
            </div>
            <div style="min-width:120px;">
              <label class="section-label">You pay (ICP)</label>
              <div class="mono buy-cost-display" style="padding:10px 12px;border-radius:8px;background:#0a0a14;margin-top:4px;min-height:38px;line-height:1.2;">—</div>
            </div>
            <button class="btn btn-gradient buy-submit-btn" data-listing="${listing.id}" style="min-width:120px;">Buy Tokens</button>
          </div>
          <div class="buy-status status-msg" style="display:none;margin-top:10px;"></div>
        </div>
      </div>
    `;
  }

  function _wireBuyCard(listing, token) {
    const widget    = document.querySelector(`.buy-widget[data-listing="${listing.id}"]`);
    if (!widget) return;

    const amountIn  = widget.querySelector('.buy-amount-input');
    const costDisp  = widget.querySelector('.buy-cost-display');
    const submitBtn = widget.querySelector('.buy-submit-btn');
    const statusEl  = widget.querySelector('.buy-status');
    const remaining = Number(listing.tokensRemaining);
    const priceE8s  = Number(listing.pricePerUnitE8s);
    const decimals  = Number(token.meta.decimals);

    // remaining is raw units; convert display input to raw for the cap check
    const displayRemaining = remaining / Math.pow(10, decimals);

    amountIn?.addEventListener('input', () => {
      const displayAmt = parseFloat(amountIn.value);
      if (!displayAmt || displayAmt <= 0) { costDisp.textContent = '—'; return; }
      const costE8s = displayAmt * priceE8s;
      costDisp.textContent = MS.formatIcp(costE8s) + ' ICP';
      submitBtn.disabled = displayAmt > displayRemaining;
      if (displayAmt > displayRemaining) {
        amountIn.style.borderColor = '#ff4444';
        costDisp.textContent = 'Exceeds available supply';
      } else {
        amountIn.style.borderColor = '';
      }
    });

    submitBtn?.addEventListener('click', async () => {
      const auth = window.APP.Auth;
      if (!auth.isAuthenticated()) {
        window.APP.showToast('Connect Internet Identity to buy tokens', 'error');
        return;
      }
      const displayAmt = parseFloat(amountIn.value);
      if (!displayAmt || displayAmt <= 0)        { window.APP.showToast('Enter a valid amount', 'error'); return; }
      if (displayAmt > displayRemaining)          { window.APP.showToast('Not enough tokens available', 'error'); return; }

      submitBtn.disabled = true;
      statusEl.style.display = 'block';
      statusEl.textContent = '';

      try {
        const agentOpts = { agent: auth.getAgent() };
        await MS.buyTokens({
          listing,
          tokenAmount: Math.round(displayAmt),  // display units; MS.buyTokens converts to raw
          tokenDecimals: decimals,
          agentOpts,
          onStatus: (msg) => { statusEl.textContent = msg; },
        });
        window.APP.showToast(`Bought ${displayAmt.toLocaleString()} ${token.meta.symbol}!`, 'ok');
        window.APP.confetti?.();
        await _load(_currentTokenId);
      } catch (err) {
        statusEl.textContent = 'Error: ' + (err.message || err);
        window.APP.showToast('Buy failed: ' + (err.message || err), 'error');
        submitBtn.disabled = false;
      }
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────────

  function _timeAgo(timestampSeconds) {
    const diff = Date.now() / 1000 - timestampSeconds;
    if (diff < 60)    return 'just now';
    if (diff < 3600)  return `${Math.floor(diff / 60)}m ago`;
    if (diff < 86400) return `${Math.floor(diff / 3600)}h ago`;
    return `${Math.floor(diff / 86400)}d ago`;
  }

  function _esc(s) {
    return (s || '').toString()
      .replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
  }

  return { show, hide };
})();
