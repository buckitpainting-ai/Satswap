/**
 * icp-auth.js — Internet Identity authentication for Sol Token Creator
 */
window.APP = window.APP || {};

window.APP.Auth = (function () {
  'use strict';

  const II_URL = 'https://identity.ic0.app';

  let _authClient = null;
  let _identity   = null;
  let _principal  = null;
  let _agent      = null;

  const listeners = [];

  function notify(event, data) {
    listeners.forEach(fn => fn(event, data));
  }

  async function init() {
    await window.__dfinityReady;
    const { AuthClient } = window.ic.authClient;
    _authClient = await AuthClient.create({
      idleOptions: { disableIdle: true }
    });

    const isAuth = await _authClient.isAuthenticated();
    if (isAuth) {
      await _setIdentity();
    }
    return isAuth;
  }

  async function _setIdentity() {
    _identity  = _authClient.getIdentity();
    _principal  = _identity.getPrincipal();
    const { HttpAgent } = window.ic;
    // v3: prefer async HttpAgent.create(); fall back to sync constructor for older builds
    if (HttpAgent.create) {
      _agent = await HttpAgent.create({ host: 'https://icp-api.io', identity: _identity });
    } else {
      _agent = new HttpAgent({ host: 'https://icp-api.io', identity: _identity });
    }
    notify('login', { principal: _principal });
  }

  async function login() {
    return new Promise((resolve, reject) => {
      _authClient.login({
        identityProvider: II_URL,
        maxTimeToLive: BigInt(7 * 24 * 60 * 60 * 1e9), // 7 days in ns
        onSuccess: async () => {
          await _setIdentity();
          notify('login', { principal: _principal });
          resolve(true);
        },
        onError: (err) => {
          console.error('[icp-auth] Login error:', err);
          reject(new Error(typeof err === 'string' ? err : 'Login failed'));
        },
      });
    });
  }

  async function logout() {
    await _authClient?.logout();
    _identity  = null;
    _principal = null;
    _agent     = null;
    notify('logout', {});
  }

  return {
    init,
    login,
    logout,
    isAuthenticated() { return !!_principal; },
    getPrincipal()    { return _principal; },
    getAgent()        { return _agent; },
    getIdentity()     { return _identity; },

    /** Subscribe to auth events: 'login' | 'logout' */
    on(fn) { listeners.push(fn); },

    /** Create an authenticated actor for any canister */
    createActor(canisterId, idlFactory) {
      if (!_agent) throw new Error('Not authenticated');
      const { Actor } = window.ic;
      return Actor.createActor(idlFactory, { agent: _agent, canisterId });
    },
  };
})();
