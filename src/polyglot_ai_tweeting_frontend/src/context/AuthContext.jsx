import React, { createContext, useContext, useState, useEffect, useCallback } from 'react';
import { AuthClient } from '@dfinity/auth-client';
import { HttpAgent } from '@dfinity/agent';
import { resetActor, getActorWithIdentity } from '../declarations/index.js';

// ── Constants ──────────────────────────────────────────────────────────────
const II_URL   = 'https://identity.ic0.app';
const NFID_URL = 'https://nfid.one/authenticate/?applicationName=Polyglot%20AI%20Tweeting';
const CANISTER_WHITELIST = [process.env.CANISTER_ID];

export const WALLETS = [
  {
    id      : 'ii',
    name    : 'Internet Identity',
    icon    : '🔑',
    desc    : 'Official ICP identity provider',
    color   : '#3b00b9',
  },
  {
    id      : 'nfid',
    name    : 'NFID',
    icon    : '🪪',
    desc    : 'Login with email or Google',
    color   : '#1a1a2e',
  },
  {
    id      : 'plug',
    name    : 'Plug Wallet',
    icon    : '🔌',
    desc    : 'Browser extension wallet',
    color   : '#f3a44a',
  },
  {
    id      : 'bitfinity',
    name    : 'Bitfinity',
    icon    : '∞',
    desc    : 'Bitcoin + ICP wallet',
    color   : '#ff6b35',
  },
];

// ── Context ────────────────────────────────────────────────────────────────

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [authClient,    setAuthClient]    = useState(null);
  const [isConnected,   setIsConnected]   = useState(false);
  const [principal,     setPrincipal]     = useState(null);
  const [walletType,    setWalletType]    = useState(null);
  const [connecting,    setConnecting]    = useState(false);
  const [connectError,  setConnectError]  = useState('');
  const [showModal,     setShowModal]     = useState(false);

  // Initialize auth client on mount
  useEffect(() => {
    AuthClient.create().then(async (client) => {
      setAuthClient(client);
      if (await client.isAuthenticated()) {
        const identity = client.getIdentity();
        const p = identity.getPrincipal().toString();
        setPrincipal(p);
        setIsConnected(true);
        setWalletType(localStorage.getItem('pat_wallet') || 'ii');
        getActorWithIdentity(identity);
      }
    });
    // Check if Plug/Bitfinity was previously connected
    _checkExtensionReconnect();
  }, []);

  const _checkExtensionReconnect = async () => {
    const savedWallet = localStorage.getItem('pat_wallet');
    if (savedWallet === 'plug' && window.ic?.plug) {
      try {
        const connected = await window.ic.plug.isConnected();
        if (connected) {
          const p = await window.ic.plug.getPrincipal();
          setPrincipal(p.toString());
          setIsConnected(true);
          setWalletType('plug');
          await window.ic.plug.createAgent({ host: process.env.IC_HOST });
          getActorWithIdentity(null, 'plug');
        }
      } catch (_) {}
    } else if (savedWallet === 'bitfinity' && window.ic?.bitfinityWallet) {
      try {
        const connected = await window.ic.bitfinityWallet.isConnected();
        if (connected) {
          const p = await window.ic.bitfinityWallet.getPrincipal();
          setPrincipal(p.toString());
          setIsConnected(true);
          setWalletType('bitfinity');
          getActorWithIdentity(null, 'bitfinity');
        }
      } catch (_) {}
    }
  };

  // ── Connect handlers ───────────────────────────────────────────────────

  const connectII = useCallback(async () => {
    if (!authClient) return;
    await authClient.login({
      identityProvider: II_URL,
      onSuccess: () => {
        const identity = authClient.getIdentity();
        const p = identity.getPrincipal().toString();
        setPrincipal(p);
        setIsConnected(true);
        setWalletType('ii');
        localStorage.setItem('pat_wallet', 'ii');
        getActorWithIdentity(identity);
        setShowModal(false);
      },
      onError: (e) => setConnectError(e || 'Login failed'),
    });
  }, [authClient]);

  const connectNFID = useCallback(async () => {
    if (!authClient) return;
    await authClient.login({
      identityProvider: NFID_URL,
      onSuccess: () => {
        const identity = authClient.getIdentity();
        const p = identity.getPrincipal().toString();
        setPrincipal(p);
        setIsConnected(true);
        setWalletType('nfid');
        localStorage.setItem('pat_wallet', 'nfid');
        getActorWithIdentity(identity);
        setShowModal(false);
      },
      onError: (e) => setConnectError(e || 'NFID login failed'),
    });
  }, [authClient]);

  const connectPlug = useCallback(async () => {
    if (!window.ic?.plug) {
      setConnectError('Plug Wallet not installed. Get it at plugwallet.ooo');
      return;
    }
    const result = await window.ic.plug.requestConnect({
      whitelist : CANISTER_WHITELIST,
      host      : process.env.IC_HOST,
      timeout   : 50000,
    });
    if (result) {
      const p = await window.ic.plug.getPrincipal();
      setPrincipal(p.toString());
      setIsConnected(true);
      setWalletType('plug');
      localStorage.setItem('pat_wallet', 'plug');
      getActorWithIdentity(null, 'plug');
      setShowModal(false);
    } else {
      setConnectError('Plug connection rejected');
    }
  }, []);

  const connectBitfinity = useCallback(async () => {
    if (!window.ic?.bitfinityWallet) {
      setConnectError('Bitfinity Wallet not installed. Get it at bitfinity.network');
      return;
    }
    await window.ic.bitfinityWallet.requestConnect({
      whitelist : CANISTER_WHITELIST,
      timeout   : 50000,
    });
    const p = await window.ic.bitfinityWallet.getPrincipal();
    setPrincipal(p.toString());
    setIsConnected(true);
    setWalletType('bitfinity');
    localStorage.setItem('pat_wallet', 'bitfinity');
    getActorWithIdentity(null, 'bitfinity');
    setShowModal(false);
  }, []);

  const connect = useCallback(async (walletId) => {
    setConnecting(true);
    setConnectError('');
    try {
      if (walletId === 'ii')        await connectII();
      else if (walletId === 'nfid') await connectNFID();
      else if (walletId === 'plug') await connectPlug();
      else if (walletId === 'bitfinity') await connectBitfinity();
    } catch (e) {
      setConnectError(e?.message || 'Connection failed');
    } finally {
      setConnecting(false);
    }
  }, [connectII, connectNFID, connectPlug, connectBitfinity]);

  const disconnect = useCallback(async () => {
    if (walletType === 'ii' || walletType === 'nfid') {
      await authClient?.logout();
    } else if (walletType === 'plug' && window.ic?.plug) {
      await window.ic.plug.disconnect().catch(() => {});
    } else if (walletType === 'bitfinity' && window.ic?.bitfinityWallet) {
      await window.ic.bitfinityWallet.disconnect().catch(() => {});
    }
    localStorage.removeItem('pat_wallet');
    setPrincipal(null);
    setIsConnected(false);
    setWalletType(null);
    resetActor();
  }, [authClient, walletType]);

  // Get an authenticated agent for ledger ICRC-2 approve calls
  const getAuthenticatedAgent = useCallback(() => {
    if (walletType === 'plug')      return window.ic?.plug?.agent      || null;
    if (walletType === 'bitfinity') return window.ic?.bitfinityWallet?.agent || null;
    if (authClient && (walletType === 'ii' || walletType === 'nfid')) {
      return new HttpAgent({ identity: authClient.getIdentity(), host: process.env.IC_HOST });
    }
    return null;
  }, [authClient, walletType]);

  return (
    <AuthContext.Provider value={{
      isConnected, principal, walletType, connecting, connectError,
      showModal, setShowModal, connect, disconnect, getAuthenticatedAgent,
    }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used inside AuthProvider');
  return ctx;
}
