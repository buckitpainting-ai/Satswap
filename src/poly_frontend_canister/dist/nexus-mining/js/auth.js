/**
 * NexusAI Mining Platform — Internet Identity Authentication Service
 * 
 * Handles Internet Identity wallet connection exclusively.
 * Manages auth state, session persistence, and principal derivation.
 */
import { CONFIG, ERRORS, EVENTS } from './constants.js';

class AuthService {
  constructor() {
    this._principal = null;
    this._identity = null;
    this._authClient = null;
    this._agent = null;
    this._isAuthenticated = false;
    this._sessionExpiry = null;
    this._listeners = new Map();
  }

  // ===================== PUBLIC API =====================

  /**
   * Initialize the auth service. Call once on app startup.
   * Checks for existing session and restores if valid.
   */
  async initialize() {
    try {
      // Dynamic import — @dfinity/auth-client will be loaded from CDN or bundled
      const { AuthClient } = await this._loadAuthClient();
      
      this._authClient = await AuthClient.create({
        idleOptions: {
          idleTimeout: CONFIG.RATE_LIMITS.SESSION_TIMEOUT_MS,
          disableDefaultIdleCallback: true,
          onIdle: () => this._handleSessionExpiry(),
        },
      });

      // Check if already authenticated (browser session persistence)
      const isAuthenticated = await this._authClient.isAuthenticated();
      if (isAuthenticated) {
        this._identity = this._authClient.getIdentity();
        this._principal = this._identity.getPrincipal();
        this._isAuthenticated = !this._principal.isAnonymous();
        
        if (this._isAuthenticated) {
          await this._createAgent();
          this._emit(EVENTS.AUTH_CHANGED, { authenticated: true, principal: this.getPrincipalText() });
        }
      }
    } catch (err) {
      console.error('[AuthService] Initialization failed:', err);
      // Non-fatal — user can still try to log in
    }
  }

  /**
   * Trigger Internet Identity login flow.
   * Opens II popup, returns principal on success.
   * @returns {Promise<string>} Principal text
   * @throws {Error} If authentication fails
   */
  async login() {
    if (!this._authClient) {
      throw new Error('AuthService not initialized. Call initialize() first.');
    }

    return new Promise((resolve, reject) => {
      const identityProvider = CONFIG.IC.IS_LOCAL
        ? `${CONFIG.IC.LOCAL_HOST}?canisterId=${CONFIG.CANISTERS.INTERNET_IDENTITY}`
        : CONFIG.IC.IDENTITY_PROVIDER;

      this._authClient.login({
        identityProvider,
        maxTimeToLive: BigInt(CONFIG.RATE_LIMITS.SESSION_TIMEOUT_MS) * BigInt(1_000_000), // ms → ns
        onSuccess: async () => {
          try {
            this._identity = this._authClient.getIdentity();
            this._principal = this._identity.getPrincipal();
            this._isAuthenticated = !this._principal.isAnonymous();

            if (!this._isAuthenticated) {
              reject(new Error(ERRORS.AUTH_FAILED));
              return;
            }

            this._sessionExpiry = Date.now() + CONFIG.RATE_LIMITS.SESSION_TIMEOUT_MS;
            await this._createAgent();

            this._emit(EVENTS.AUTH_CHANGED, {
              authenticated: true,
              principal: this.getPrincipalText(),
            });

            resolve(this.getPrincipalText());
          } catch (err) {
            reject(err);
          }
        },
        onError: (err) => {
          console.error('[AuthService] Login error:', err);
          reject(new Error(ERRORS.AUTH_FAILED));
        },
      });
    });
  }

  /**
   * Logout — clears identity and session.
   */
  async logout() {
    if (this._authClient) {
      await this._authClient.logout();
    }
    this._principal = null;
    this._identity = null;
    this._agent = null;
    this._isAuthenticated = false;
    this._sessionExpiry = null;

    this._emit(EVENTS.AUTH_CHANGED, { authenticated: false, principal: null });
  }

  /**
   * Get the current principal as text.
   * @returns {string|null}
   */
  getPrincipalText() {
    return this._principal ? this._principal.toText() : null;
  }

  /**
   * Get the raw Principal object.
   * @returns {Principal|null}
   */
  getPrincipal() {
    return this._principal;
  }

  /**
   * Get the identity for creating actors.
   * @returns {Identity|null}
   */
  getIdentity() {
    return this._identity;
  }

  /**
   * Get or create an HttpAgent for canister calls.
   * @returns {HttpAgent|null}
   */
  getAgent() {
    return this._agent;
  }

  /**
   * Whether the user is authenticated.
   * @returns {boolean}
   */
  get isAuthenticated() {
    return this._isAuthenticated;
  }

  /**
   * Guard — throws if not authenticated.
   */
  requireAuth() {
    if (!this._isAuthenticated) {
      throw new Error(ERRORS.AUTH_REQUIRED);
    }
  }

  /**
   * Get shortened principal for display (e.g. "abc12...xyz89")
   * @returns {string}
   */
  getDisplayPrincipal() {
    const text = this.getPrincipalText();
    if (!text) return '';
    if (text.length <= 16) return text;
    return `${text.slice(0, 8)}...${text.slice(-6)}`;
  }

  /**
   * Subscribe to auth events.
   * @param {string} event
   * @param {Function} callback
   * @returns {Function} Unsubscribe function
   */
  on(event, callback) {
    if (!this._listeners.has(event)) {
      this._listeners.set(event, new Set());
    }
    this._listeners.get(event).add(callback);
    return () => this._listeners.get(event)?.delete(callback);
  }

  // ===================== PRIVATE =====================

  async _loadAuthClient() {
    // Use locally bundled @dfinity/auth-client (no external CDN dependency)
    const { AuthClient } = await import('./dfinity-bundle.js');
    return { AuthClient };
  }

  async _createAgent() {
    const { HttpAgent } = await import('./dfinity-bundle.js');
    this._agent = new HttpAgent({
      identity: this._identity,
      host: CONFIG.IC.IS_LOCAL ? CONFIG.IC.LOCAL_HOST : CONFIG.IC.HOST,
    });

    if (CONFIG.IC.IS_LOCAL) {
      await this._agent.fetchRootKey();
    }
  }

  _handleSessionExpiry() {
    console.log('[AuthService] Session expired due to inactivity');
    this.logout();
    this._emit(EVENTS.ERROR, { code: 'SESSION_EXPIRED', message: 'Session expired. Please sign in again.' });
  }

  _emit(event, data) {
    const listeners = this._listeners.get(event);
    if (listeners) {
      listeners.forEach(cb => {
        try { cb(data); } catch (e) { console.error('[AuthService] Event handler error:', e); }
      });
    }
    // Also dispatch DOM event for cross-module communication
    window.dispatchEvent(new CustomEvent(event, { detail: data }));
  }
}

// Singleton
export const authService = new AuthService();
export default authService;
