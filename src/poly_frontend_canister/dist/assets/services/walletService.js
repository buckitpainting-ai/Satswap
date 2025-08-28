// Wallet service abstraction (authentication + balances)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: false };
  
  let currentPrincipal = null;
  let authClient = null;
  
  const service = {
    async connect(kind='plug'){
      if (cfg.USE_MOCKS) {
        return { ok: true, walletType: kind, principal: 'aaaa-bbbb-cccc-mock', balances: { ICP: 123.456, ckBTC: 0.42 } };
      }
      
      try {
        switch(kind) {
          case 'internet-identity':
          case 'ii':
            return await connectInternetIdentity();
          case 'plug':
            return await connectPlug();
          case 'stoic':
            return await connectStoic();
          case 'bitfinity':
            return await connectBitfinity();
          case 'nfid':
            return await connectNFID();
          case 'astrox':
            return await connectAstroX();
          case 'phantom':
            return await connectPhantom();
          case 'metamask':
            return await connectMetaMask();
          case 'walletconnect':
            return await connectWalletConnect();
          default:
            return { ok: false, error: 'Unsupported wallet type: ' + kind };
        }
      } catch (error) {
        return { ok: false, error: error.message };
      }
    },
    
    async getBalances(){
      if (cfg.USE_MOCKS) {
        try {
          const res = await fetch('./assets/mocks/balances.json');
          if (res.ok) return res.json();
        } catch(e) {}
        return { ICP: 123.456, ckBTC: 0.42, POLY: 9999 };
      }
      
      if (!currentPrincipal) {
        return {};
      }
      
      try {
        return await getRealBalances(currentPrincipal);
      } catch (error) {
        console.error('Failed to get real balances:', error);
        return {};
      }
    },
    
    getCurrentPrincipal() {
      return currentPrincipal;
    },
    
    isConnected() {
      return !!currentPrincipal;
    }
  };
  
  // Internet Identity connection
  async function connectInternetIdentity() {
    // Try to access AuthClient from global scope or require it
    let AuthClient = global.AuthClient;
    if (!AuthClient && global.require) {
      try {
        AuthClient = global.require('@dfinity/auth-client').AuthClient;
      } catch (e) {
        console.log('Could not require @dfinity/auth-client');
      }
    }
    
    if (AuthClient) {
      authClient = await AuthClient.create();
      
      return new Promise((resolve) => {
        authClient.login({
          identityProvider: 'https://identity.ic0.app',
          onSuccess: () => {
            currentPrincipal = authClient.getIdentity().getPrincipal().toString();
            resolve({ 
              ok: true, 
              walletType: 'internet-identity', 
              principal: currentPrincipal 
            });
          },
          onError: (error) => {
            resolve({ ok: false, error: error.message });
          }
        });
      });
    }
    return { ok: false, error: 'Internet Identity AuthClient not available' };
  }
  
  // Plug wallet connection
  async function connectPlug() {
    if (global.ic?.plug) {
      const whitelist = Object.values(cfg.CANISTER_IDS || {});
      const connected = await global.ic.plug.requestConnect({ whitelist });
      
      if (connected) {
        currentPrincipal = await global.ic.plug.agent.getPrincipal().toString();
        return { 
          ok: true, 
          walletType: 'plug', 
          principal: currentPrincipal 
        };
      }
    }
    return { ok: false, error: 'Plug wallet not available or connection failed' };
  }

  // Stoic Wallet connection
  async function connectStoic() {
    if (global.StoicIdentity) {
      try {
        const identity = await global.StoicIdentity.connect();
        if (identity) {
          currentPrincipal = identity.getPrincipal().toString();
          return {
            ok: true,
            walletType: 'stoic',
            principal: currentPrincipal
          };
        }
      } catch (error) {
        return { ok: false, error: 'Stoic wallet connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'Stoic wallet not available' };
  }

  // Bitfinity Wallet connection
  async function connectBitfinity() {
    if (global.ic?.infinityWallet) {
      try {
        const whitelist = Object.values(cfg.CANISTER_IDS || {});
        const connected = await global.ic.infinityWallet.requestConnect({ whitelist });
        
        if (connected) {
          currentPrincipal = await global.ic.infinityWallet.getPrincipal().toString();
          return {
            ok: true,
            walletType: 'bitfinity',
            principal: currentPrincipal
          };
        }
      } catch (error) {
        return { ok: false, error: 'Bitfinity wallet connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'Bitfinity wallet not available' };
  }

  // NFID connection
  async function connectNFID() {
    try {
      if (global.NFID) {
        const identity = await global.NFID.connect({
          applicationName: "Bulls & Bears Marketplace",
          applicationLogo: "https://polyglot.fi/logo.png",
        });
        
        if (identity) {
          currentPrincipal = identity.getPrincipal().toString();
          return {
            ok: true,
            walletType: 'nfid',
            principal: currentPrincipal
          };
        }
      }
    } catch (error) {
      return { ok: false, error: 'NFID connection failed: ' + error.message };
    }
    return { ok: false, error: 'NFID not available' };
  }

  // AstroX ME Wallet connection
  async function connectAstroX() {
    if (global.icx?.astroX) {
      try {
        const whitelist = Object.values(cfg.CANISTER_IDS || {});
        const connected = await global.icx.astroX.requestConnect({ whitelist });
        
        if (connected) {
          currentPrincipal = await global.icx.astroX.getPrincipal().toString();
          return {
            ok: true,
            walletType: 'astrox',
            principal: currentPrincipal
          };
        }
      } catch (error) {
        return { ok: false, error: 'AstroX wallet connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'AstroX wallet not available' };
  }
  
  // Get real balances from canisters
  async function getRealBalances(principal) {
    const balances = {};
    
    try {
      // Create agent for canister calls
      const agent = authClient?.getIdentity() || global.ic?.plug?.agent;
      if (!agent) throw new Error('No agent available');
      
      // Get POLY balance
      if (cfg.CANISTER_IDS.POLY_TOKEN) {
        const polyActor = global.ic.Actor.createActor(
          ({ IDL }) => IDL.Service({
            icrc1_balance_of: IDL.Func([IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) })], [IDL.Nat], ['query']),
          }),
          { agent, canisterId: cfg.CANISTER_IDS.POLY_TOKEN }
        );
        
        const polyBalance = await polyActor.icrc1_balance_of({
          owner: global.Principal.fromText(principal),
          subaccount: []
        });
        balances.POLY = Number(polyBalance) / 100000000; // Convert from 8 decimals
      }
      
      // Get ckBTC balance
      if (cfg.CANISTER_IDS.CKBTC_LEDGER) {
        const ckbtcActor = global.ic.Actor.createActor(
          ({ IDL }) => IDL.Service({
            icrc1_balance_of: IDL.Func([IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) })], [IDL.Nat], ['query']),
          }),
          { agent, canisterId: cfg.CANISTER_IDS.CKBTC_LEDGER }
        );
        
        const ckbtcBalance = await ckbtcActor.icrc1_balance_of({
          owner: global.Principal.fromText(principal),
          subaccount: []
        });
        balances.ckBTC = Number(ckbtcBalance) / 100000000; // Convert from 8 decimals
      }
      
      // TODO: Add other token balances (ckETH, ckUSDC, ckSOL, FunnAI)
      
    } catch (error) {
      console.error('Error fetching real balances:', error);
    }
    
    return balances;
  }

  // Phantom Wallet connection
  async function connectPhantom() {
    if (global.phantom?.ethereum || global.phantom?.solana) {
      try {
        // Check if Phantom supports IC (future feature)
        if (global.phantom.ic) {
          const accounts = await global.phantom.ic.connect();
          if (accounts && accounts.length > 0) {
            currentPrincipal = accounts[0];
            return { ok: true, walletType: 'phantom', principal: currentPrincipal };
          }
        }
        // Fallback: show info about IC support
        return { ok: false, error: 'Phantom wallet does not yet support Internet Computer. Please use another wallet.' };
      } catch (error) {
        return { ok: false, error: 'Phantom connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'Phantom wallet not detected' };
  }

  // MetaMask connection (for cross-chain features)
  async function connectMetaMask() {
    if (global.ethereum?.isMetaMask) {
      try {
        // Note: MetaMask doesn't directly support IC, but could be used for cross-chain features
        const accounts = await global.ethereum.request({ method: 'eth_requestAccounts' });
        if (accounts && accounts.length > 0) {
          // For demo purposes - would need bridge for real IC integration
          return { ok: false, error: 'MetaMask integration coming soon for cross-chain features' };
        }
      } catch (error) {
        return { ok: false, error: 'MetaMask connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'MetaMask not detected' };
  }

  // WalletConnect integration
  async function connectWalletConnect() {
    try {
      // WalletConnect would require additional setup for IC support
      return { ok: false, error: 'WalletConnect integration coming soon' };
    } catch (error) {
      return { ok: false, error: 'WalletConnect failed: ' + error.message };
    }
  }
  
  global.WalletService = service;
})(window);
