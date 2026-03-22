/**
 * dfinity-shim.js — Loads IC libraries from esm.sh CDN
 * and exposes them on window.ic for all consuming scripts.
 */
(function () {
  'use strict';
  window.ic = window.ic || {};

  window.__dfinityReady = (async function loadDfinityLibs() {
    try {
      const [agentMod, principalMod, authClientMod, candidMod] = await Promise.all([
        import('https://esm.sh/@dfinity/agent@3.4.3'),
        import('https://esm.sh/@dfinity/principal@3.4.3'),
        import('https://esm.sh/@dfinity/auth-client@3.4.3'),
        import('https://esm.sh/@dfinity/candid@3.4.3'),
      ]);
      window.ic.agent      = agentMod;
      window.ic.Actor      = agentMod.Actor;
      window.ic.HttpAgent  = agentMod.HttpAgent;
      window.ic.principal  = principalMod;
      window.ic.Principal  = principalMod.Principal;
      window.ic.candid     = candidMod;
      window.ic.IDL        = candidMod.IDL;
      window.IDL           = candidMod.IDL;
      window.ic.authClient = authClientMod;
      window.AuthClient    = authClientMod.AuthClient;
      window.__dfinity_loaded = true;
      window.dispatchEvent(new CustomEvent('dfinity:loaded'));
      console.log('[dfinity-shim] ✅ @dfinity libraries loaded');
      return true;
    } catch (err) {
      console.error('[dfinity-shim] ❌ Failed to load @dfinity libraries:', err);
      window.__dfinity_loaded = false;
      window.dispatchEvent(new CustomEvent('dfinity:error', { detail: err }));
      return false;
    }
  })();
})();
