import React, { createContext, useContext, useState, useCallback, useEffect, useRef } from 'react';
import { AuthClient } from '@dfinity/auth-client';
import { ccService } from '../services/ccService';

const WalletCtx = createContext(null);

const II_URL = 'https://identity.internetcomputer.org';
const WHITELISTED = [
  'y5muf-hyaaa-aaaan-q46ra-cai',
  'ytozn-4iaaa-aaaan-q46qa-cai',
  '5iuf4-2yaaa-aaaan-q46pa-cai',
  '5bxoa-mqaaa-aaaan-q46oq-cai',
  'yup7z-rqaaa-aaaan-q46qq-cai',
  'ohphf-rqaaa-aaaan-q5avq-cai', // cc_chain_fusion_canister
];

export function WalletProvider({ children }) {
  const [walletType, setWalletType]         = useState(null); // 'ii' | 'plug' | 'xverse' | 'phantom'
  const [principal, setPrincipal]           = useState(null);
  const [btcAddress, setBtcAddress]         = useState(null);
  const [solAddress, setSolAddress]         = useState(null);
  // Optional secondary wallets — independent of the IC wallet requirement
  const [ethWallet, setEthWallet]           = useState(null); // { type:'metamask', address:'0x…' }
  const [creationBalance, setCreationBalance] = useState(null);
  const [tokenBalances, setTokenBalances]   = useState({}); // { ICP, ckBTC, ckETH, ckUSDC }
  const [connecting, setConnecting]         = useState(false);
  const [error, setError]                   = useState(null);
  const authClientRef                       = useRef(null);

  const _afterConnect = useCallback(async (type, principalText, identity = null) => {
    setWalletType(type);
    setPrincipal(principalText);
    setError(null);
    if (identity) ccService.setIdentity(identity);
    if (principalText && principalText !== 'btc-wallet') {
      // Load all token balances in parallel
      try {
        const [creation, balResults] = await Promise.all([
          ccService.getCreationTokenBalance(principalText).catch(() => ({ balance: 0 })),
          Promise.allSettled([
            ccService.getTokenBalance('ICP',    principalText),
            ccService.getTokenBalance('ckBTC',  principalText),
            ccService.getTokenBalance('ckETH',  principalText),
            ccService.getTokenBalance('ckUSDC', principalText),
          ]),
        ]);
        setCreationBalance(creation.balance);
        const [icp, ckbtc, cketh, ckusdc] = balResults.map(r => r.status === 'fulfilled' ? r.value : 0);
        setTokenBalances({ ICP: icp, ckBTC: ckbtc, ckETH: cketh, ckUSDC: ckusdc });
      } catch (_) {
        setCreationBalance(0);
        setTokenBalances({});
      }
    }
  }, []);

  // Pre-create AuthClient once at mount so connectII can call .login() synchronously
  // within the user gesture (mobile browsers block popups opened after an async gap).
  useEffect(() => {
    (async () => {
      try {
        const authClient = await AuthClient.create({ idleOptions: { disableIdle: true } });
        authClientRef.current = authClient;
        if (await authClient.isAuthenticated()) {
          const identity = authClient.getIdentity();
          const p = identity.getPrincipal().toText();
          await _afterConnect('ii', p, identity);
        }
      } catch (_) {}
    })();
  }, [_afterConnect]);

  const connectII = useCallback(async () => {
    setConnecting(true);
    setError(null);
    try {
      // Reuse the pre-created client so .login() fires within the user gesture on mobile.
      // Fall back to creating a new one only if the ref isn't ready yet.
      const authClient = authClientRef.current
        ?? await AuthClient.create({ idleOptions: { disableIdle: true } });
      if (!authClientRef.current) authClientRef.current = authClient;

      // On mobile, passing windowOpenerFeatures with explicit dimensions can trigger
      // the browser's popup-blocker heuristic — omit it on touch devices.
      const isMobile = navigator.maxTouchPoints > 0;

      await new Promise((resolve, reject) => {
        // 10-minute timeout so the UI doesn't hang forever if the popup is closed without completing
        const timeoutId = setTimeout(() => reject(new Error('Login timed out — please try again')), 10 * 60 * 1000);
        authClient.login({
          identityProvider: II_URL,
          maxTimeToLive: BigInt(30 * 24 * 60 * 60 * 1000000000),
          // NOTE: do NOT pass toolbar/location/menubar=0 — modern Chrome nulls window.opener when those are set,
          // which silently breaks the postMessage the II popup sends back to this page.
          ...(!isMobile && { windowOpenerFeatures: `left=${Math.max(0, window.screen.width / 2 - 525 / 2)},top=${Math.max(0, window.screen.height / 2 - 705 / 2)},width=525,height=705` }),

          onSuccess: () => { clearTimeout(timeoutId); resolve(); },
          onError: async (err) => {
            clearTimeout(timeoutId);
            // 'UserInterrupt' fires when the II popup closes itself immediately after the QR-code
            // flow completes on the phone.  The delegation is already stored in the authClient
            // storage by the time onError fires, but isAuthenticated() sometimes needs a moment
            // to reflect it — so we retry up to 10 times with 200 ms gaps before giving up.
            if (err === 'UserInterrupt') {
              for (let i = 0; i < 10; i++) {
                try {
                  if (await authClient.isAuthenticated()) { resolve(); return; }
                } catch (_) {}
                await new Promise(r => setTimeout(r, 200));
              }
              // Still not authenticated — treat as genuine interrupt, don't error, just close quietly
              resolve();
              return;
            }
            console.error('II login onError:', err);
            reject(typeof err === 'string' ? new Error(err) : (err || new Error('Unknown II error')));
          },
        });
      });
      const identity = authClient.getIdentity();
      const p = identity.getPrincipal().toText();
      await _afterConnect('ii', p, identity);
    } catch (e) {
      console.error('Internet Identity login failed:', e);
      setError(`Internet Identity login failed: ${e?.message || String(e)}`);
    } finally {
      setConnecting(false);
    }
  }, [_afterConnect]);

  const connectPlug = useCallback(async () => {
    setConnecting(true);
    setError(null);
    if (!window.ic?.plug) {
      setError('Plug wallet extension not found. Install it from plugwallet.ooo');
      setConnecting(false);
      return;
    }
    try {
      const connected = await window.ic.plug.requestConnect({ whitelist: WHITELISTED });
      if (!connected) throw new Error('User rejected');
      const p = await window.ic.plug.getPrincipal();
      // Plug supplies its own authenticated HttpAgent — use it directly
      if (window.ic.plug.agent) ccService.setAgent(window.ic.plug.agent);
      await _afterConnect('plug', p.toText());
    } catch (e) {
      setError('Plug connection failed: ' + e.message);
    } finally {
      setConnecting(false);
    }
  }, [_afterConnect]);

  const connectXverse = useCallback(async () => {
    setConnecting(true);
    setError(null);
    if (!window.XverseProviders?.BitcoinProvider) {
      setError('Xverse wallet extension not found. Install it from xverse.app');
      setConnecting(false);
      return;
    }
    try {
      const { addresses } = await window.XverseProviders.BitcoinProvider.connect({
        purposes: ['ordinals', 'payment'],
        message: 'Connect to Canister Creations',
      });
      const ordinals = addresses.find(a => a.purpose === 'ordinals');
      const payment  = addresses.find(a => a.purpose === 'payment');
      setBtcAddress(ordinals?.address ?? payment?.address ?? null);
      await _afterConnect('xverse', ordinals?.address ?? payment?.address ?? 'btc-wallet');
    } catch (e) {
      setError('Xverse connection failed: ' + e.message);
    } finally {
      setConnecting(false);
    }
  }, [_afterConnect]);

  const connectMetaMask = useCallback(async () => {
    setError(null);
    if (!window.ethereum) {
      setError('MetaMask not found. Install the extension from metamask.io');
      return;
    }
    try {
      const accounts = await window.ethereum.request({ method: 'eth_requestAccounts' });
      if (accounts && accounts.length > 0) {
        setEthWallet({ type: 'metamask', address: accounts[0] });
      }
    } catch (e) {
      setError('MetaMask connection failed: ' + e.message);
    }
  }, []);

  const disconnectEthWallet = useCallback(() => {
    setEthWallet(null);
  }, []);

  const connectPhantom = useCallback(async () => {
    setConnecting(true);
    setError(null);
    if (!window.phantom?.solana) {
      setError('Phantom wallet extension not found. Install it from phantom.app');
      setConnecting(false);
      return;
    }
    try {
      const resp = await window.phantom.solana.connect();
      const addr = resp.publicKey.toString();
      setSolAddress(addr);
      await _afterConnect('phantom', addr);
    } catch (e) {
      setError('Phantom connection failed: ' + e.message);
    } finally {
      setConnecting(false);
    }
  }, [_afterConnect]);

  const disconnect = useCallback(async () => {
    if (walletType === 'ii') {
      const authClient = await AuthClient.create({ idleOptions: { disableIdle: true } });
      await authClient.logout();
    }
    if (walletType === 'plug') {
      try { await window.ic?.plug?.disconnect(); } catch (_) {}
    }
    if (walletType === 'phantom') {
      try { window.phantom?.solana?.disconnect(); } catch (_) {}
    }
    setWalletType(null);
    setPrincipal(null);
    setBtcAddress(null);
    setSolAddress(null);
    setEthWallet(null);
    setCreationBalance(null);
    setTokenBalances({});
    ccService.setIdentity(null);
  }, [walletType]);

  const connect = useCallback(async (type) => {
    if (type === 'ii')        return connectII();
    if (type === 'plug')      return connectPlug();
    if (type === 'xverse')    return connectXverse();
    if (type === 'phantom')   return connectPhantom();
    if (type === 'metamask')  return connectMetaMask();
  }, [connectII, connectPlug, connectXverse, connectPhantom, connectMetaMask]);

  const displayPrincipal = principal
    ? (principal.length > 16 ? `${principal.slice(0, 8)}…${principal.slice(-4)}` : principal)
    : null;

  return (
    <WalletCtx.Provider value={{
      walletType, principal, btcAddress, solAddress,
      ethWallet, ethAddress: ethWallet?.address ?? null,
      creationBalance, tokenBalances, connecting, error,
      isConnected: !!walletType,
      isICWallet: walletType === 'ii' || walletType === 'plug',
      displayPrincipal,
      connect, disconnect, connectMetaMask, disconnectEthWallet,
    }}>
      {children}
    </WalletCtx.Provider>
  );
}

export function useWallet() {
  const ctx = useContext(WalletCtx);
  if (!ctx) throw new Error('useWallet must be used inside WalletProvider');
  return ctx;
}
