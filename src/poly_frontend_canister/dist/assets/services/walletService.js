// Wallet service abstraction (authentication + balances)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: true };
  
  let currentPrincipal = null;
  let authClient = null;
  
  const service = {
    async connect(kind='plug'){
      if (cfg.USE_MOCKS) {
        return { ok: true, walletType: kind, principal: 'aaaa-bbbb-cccc-mock', balances: { ICP: 123.456, ckBTC: 0.42 } };
      }
      
      try {
        if (kind === 'internet-identity' || kind === 'ii') {
          return await connectInternetIdentity();
        } else if (kind === 'plug') {
          return await connectPlug();
        } else {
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
    if (!global.ic?.plug && global.AuthClient) {
      authClient = await global.AuthClient.create();
      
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
    return { ok: false, error: 'AuthClient not available' };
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
  
  global.WalletService = service;
})(window);
