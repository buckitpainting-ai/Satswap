/**
 * @dfinity Library Shim — Loads IC libraries from esm.sh CDN
 * and exposes them on window.ic for all consuming scripts.
 *
 * Usage: Include as a regular <script> tag BEFORE any scripts that
 * reference window.ic.agent, window.ic.principal, etc.
 *
 * Other scripts should await window.__dfinityReady before using the APIs.
 */
(function () {
  'use strict';

  // Initialise the namespace so that guards like `window.ic?.plug` still work
  // even before the CDN modules finish loading.
  window.ic = window.ic || {};

  window.__dfinityReady = (async function loadDfinityLibs() {
    try {
      // esm.sh bundles every dependency so bare-specifier imports just work.
      const [agentMod, principalMod, authClientMod, candidMod] = await Promise.all([
        import('https://esm.sh/@dfinity/agent@0.19.2'),
        import('https://esm.sh/@dfinity/principal@0.19.2'),
        import('https://esm.sh/@dfinity/auth-client@0.19.2'),
        import('https://esm.sh/@dfinity/candid@0.19.2'),
      ]);

      // ── Populate window.ic namespace ──────────────────────────────
      // Agent
      window.ic.agent  = agentMod;          // window.ic.agent.Actor, .HttpAgent …
      window.ic.Actor    = agentMod.Actor;
      window.ic.HttpAgent = agentMod.HttpAgent;

      // Principal
      window.ic.principal = principalMod;
      window.ic.Principal = principalMod.Principal;

      // Candid / IDL
      window.ic.candid = candidMod;
      window.ic.IDL    = candidMod.IDL;
      window.IDL       = candidMod.IDL;     // canister-idl.js also checks this

      // Auth client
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
