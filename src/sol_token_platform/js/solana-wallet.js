/**
 * solana-wallet.js — Detects and interacts with Phantom, Solflare, and Backpack
 * Solana wallets for the Sol Token Creator platform.
 */
window.APP = window.APP || {};

window.APP.SolanaWallet = (function () {
  'use strict';

  let _provider  = null;
  let _publicKey = null;
  let _walletName = null;

  const listeners = [];

  function notify(event, data) {
    listeners.forEach(fn => fn(event, data));
  }

  /** Try to find an injected Solana wallet provider */
  function detectProvider() {
    // Phantom: newer versions inject at window.phantom.solana
    if (window.phantom?.solana?.isPhantom) {
      return { provider: window.phantom.solana, name: 'Phantom' };
    }
    // Phantom: legacy injection at window.solana
    if (window.solana?.isPhantom) {
      return { provider: window.solana, name: 'Phantom' };
    }
    // Solflare
    if (window.solflare?.isSolflare) {
      return { provider: window.solflare, name: 'Solflare' };
    }
    // Backpack (xNFT)
    if (window.backpack?.isBackpack) {
      return { provider: window.backpack, name: 'Backpack' };
    }
    // Generic window.solana fallback
    if (window.solana) {
      return { provider: window.solana, name: 'Solana Wallet' };
    }
    return null;
  }

  /**
   * Browser extensions (Phantom, etc.) inject window.solana asynchronously
   * after page scripts run.  Poll for up to 3 s before concluding no wallet
   * is present — this avoids false "not installed" errors on first click.
   */
  function waitForProvider(timeoutMs) {
    var ms = timeoutMs || 3000;
    var found = detectProvider();
    if (found) return Promise.resolve(found);
    return new Promise(function (resolve) {
      var start = Date.now();
      var timer = setInterval(function () {
        var f = detectProvider();
        if (f) { clearInterval(timer); resolve(f); return; }
        if (Date.now() - start >= ms) { clearInterval(timer); resolve(null); }
      }, 100);
    });
  }

  async function connect() {
    const found = await waitForProvider(3000);
    if (!found) {
      throw new Error(
        'No Solana wallet found. Please install Phantom, Solflare, or Backpack.'
      );
    }

    const { provider, name } = found;
    try {
      const resp = await provider.connect();
      _provider   = provider;
      _walletName = name;
      _publicKey  = resp.publicKey?.toString() || provider.publicKey?.toString();

      // Listen for disconnect
      provider.on?.('disconnect', () => {
        _provider   = null;
        _publicKey  = null;
        _walletName = null;
        notify('disconnect', {});
      });

      provider.on?.('accountChanged', (pubKey) => {
        _publicKey = pubKey?.toString() || null;
        notify('accountChanged', { publicKey: _publicKey });
      });

      notify('connect', { publicKey: _publicKey, wallet: _walletName });
      return _publicKey;
    } catch (err) {
      if (err.code === 4001) throw new Error('User rejected wallet connection.');
      throw err;
    }
  }

  async function disconnect() {
    try { await _provider?.disconnect(); } catch (_) {}
    _provider   = null;
    _publicKey  = null;
    _walletName = null;
    notify('disconnect', {});
  }

  /** Sign an arbitrary message (bytes) — for optional wallet verification */
  async function signMessage(message) {
    if (!_provider) throw new Error('Wallet not connected');
    const encoded = new TextEncoder().encode(message);
    const { signature } = await _provider.signMessage(encoded, 'utf8');
    return signature;
  }

  return {
    connect,
    disconnect,
    isConnected()   { return !!_publicKey; },
    getPublicKey()  { return _publicKey; },
    getWalletName() { return _walletName; },
    detectProvider,
    signMessage,
    on(fn) { listeners.push(fn); },
  };
})();
