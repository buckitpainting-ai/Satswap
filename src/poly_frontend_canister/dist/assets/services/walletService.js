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
    },
    
    // Add wallet-specific functionality
    async getTokenPrice(tokenPrincipal) {
      if (!global.actors?.polyWallet) {
        console.warn('polyWallet actor not initialized');
        return 0;
      }
      
      try {
        const price = await global.actors.polyWallet.getPrice(global.ic.Principal.fromText(tokenPrincipal));
        return Number(price) / 1e12; // Convert from e12s to USD
      } catch (error) {
        console.error('Failed to get token price:', error);
        return 0;
      }
    },
    
    async cashOut(fromTokenPrincipal, amount, fiatCurrency, bankAccount) {
      if (!global.actors?.polyWallet || !currentPrincipal) {
        return { ok: false, error: 'Wallet not connected or actor not initialized' };
      }
      
      try {
        const result = await global.actors.polyWallet.cashOut(
          global.ic.Principal.fromText(fromTokenPrincipal),
          BigInt(amount * 1e8), // Convert to e8s
          fiatCurrency,
          bankAccount
        );
        
        if (result.ok) {
          return { ok: true, message: result.ok };
        } else {
          return { ok: false, error: result.err };
        }
      } catch (error) {
        console.error('Cash out failed:', error);
        return { ok: false, error: error.message };
      }
    },
    
    // Real-time balance updates
    async refreshBalances() {
      if (!currentPrincipal) {
        return {};
      }
      
      return await this.getBalances();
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
          applicationLogo: "https://polyglot.btc/logo.png",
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
      // Use the global actors from app.js
      if (!global.actors?.polyWallet) {
        console.warn('polyWallet actor not initialized');
        return balances;
      }
      
      const principalObj = global.ic.Principal.fromText(principal);
      
      // Get POLY balance from wallet canister
      try {
        const polyBalance = await global.actors.polyWallet.getBalance(principalObj, 'POLY');
        balances.POLY = Number(polyBalance) / 1e8; // Convert from e8s
      } catch (error) {
        console.warn('Failed to get POLY balance:', error);
        balances.POLY = 0;
      }
      
      // Get ckBTC balance
      try {
        const ckbtcBalance = await global.actors.ckbtcLedger.icrc1_balance_of({
          owner: principalObj,
          subaccount: []
        });
        balances.ckBTC = Number(ckbtcBalance) / 1e8; // Convert from satoshis
      } catch (error) {
        console.warn('Failed to get ckBTC balance:', error);
        balances.ckBTC = 0;
      }
      
      // Get ckETH balance  
      try {
        const ckethBalance = await global.actors.ckethLedger.icrc1_balance_of({
          owner: principalObj,
          subaccount: []
        });
        balances.ckETH = Number(ckethBalance) / 1e18; // Convert from wei
      } catch (error) {
        console.warn('Failed to get ckETH balance:', error);
        balances.ckETH = 0;
      }
      
      // Get ckUSDC balance
      try {
        const ckusdcBalance = await global.actors.ckusdcLedger.icrc1_balance_of({
          owner: principalObj,
          subaccount: []
        });
        balances.ckUSDC = Number(ckusdcBalance) / 1e6; // Convert from micro USDC
      } catch (error) {
        console.warn('Failed to get ckUSDC balance:', error);
        balances.ckUSDC = 0;
      }
      
      console.log('✅ Real wallet balances loaded:', balances);
      
    } catch (error) {
      console.error('Error fetching real balances:', error);
    }
    
    return balances;
  }

  // Phantom Wallet connection (Solana + Multi-chain)
  async function connectPhantom() {
    if (global.phantom?.solana) {
      try {
        console.log('🦄 Connecting to Phantom wallet...');
        
        // Connect to Phantom
        const response = await global.phantom.solana.connect();
        
        if (response.publicKey) {
          const phantomAddress = response.publicKey.toString();
          console.log('✅ Phantom connected:', phantomAddress);
          
          // Create a derived IC principal from Phantom address
          // This allows Phantom users to access IC features
          currentPrincipal = await deriveICPrincipalFromAddress(phantomAddress, 'phantom');
          
          return { 
            ok: true, 
            walletType: 'phantom', 
            principal: currentPrincipal,
            crossChainAddress: phantomAddress,
            supportedChains: ['solana', 'ethereum', 'ic']
          };
        }
      } catch (error) {
        console.error('❌ Phantom connection failed:', error);
        return { ok: false, error: 'Phantom connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'Phantom wallet not detected. Please install Phantom browser extension.' };
  }

  // MetaMask connection (Ethereum + Multi-chain)
  async function connectMetaMask() {
    if (global.ethereum?.isMetaMask) {
      try {
        console.log('🦊 Connecting to MetaMask wallet...');
        
        // Request account access
        const accounts = await global.ethereum.request({ method: 'eth_requestAccounts' });
        
        if (accounts && accounts.length > 0) {
          const ethAddress = accounts[0];
          console.log('✅ MetaMask connected:', ethAddress);
          
          // Create a derived IC principal from Ethereum address
          // This allows MetaMask users to access IC features
          currentPrincipal = await deriveICPrincipalFromAddress(ethAddress, 'metamask');
          
          // Get current network
          const chainId = await global.ethereum.request({ method: 'eth_chainId' });
          
          return { 
            ok: true, 
            walletType: 'metamask', 
            principal: currentPrincipal,
            crossChainAddress: ethAddress,
            chainId: chainId,
            supportedChains: ['ethereum', 'polygon', 'bsc', 'arbitrum', 'ic']
          };
        }
      } catch (error) {
        console.error('❌ MetaMask connection failed:', error);
        return { ok: false, error: 'MetaMask connection failed: ' + error.message };
      }
    }
    return { ok: false, error: 'MetaMask not detected. Please install MetaMask browser extension.' };
  }

  // WalletConnect integration (Mobile + Multi-chain)
  async function connectWalletConnect() {
    try {
      console.log('📱 Initializing WalletConnect...');
      
      // Simple WalletConnect v2 implementation
      if (typeof window.WalletConnectModal !== 'undefined') {
        const modal = new window.WalletConnectModal({
          projectId: 'polyglot-fi-dex', // Should be a real project ID
          chains: [1, 56, 137, 42161], // Ethereum, BSC, Polygon, Arbitrum
        });
        
        const session = await modal.connect();
        
        if (session && session.accounts && session.accounts.length > 0) {
          const address = session.accounts[0].split(':').pop(); // Extract address from CAIP-10
          console.log('✅ WalletConnect connected:', address);
          
          // Create a derived IC principal from WalletConnect address
          currentPrincipal = await deriveICPrincipalFromAddress(address, 'walletconnect');
          
          return {
            ok: true,
            walletType: 'walletconnect',
            principal: currentPrincipal,
            crossChainAddress: address,
            session: session,
            supportedChains: ['ethereum', 'polygon', 'bsc', 'arbitrum', 'ic']
          };
        }
      } else {
        // Fallback: Simple mobile bridge
        const userAddress = prompt('Enter your wallet address to connect via mobile bridge:');
        if (userAddress && userAddress.length > 20) {
          currentPrincipal = await deriveICPrincipalFromAddress(userAddress, 'mobile-bridge');
          
          return {
            ok: true,
            walletType: 'mobile-bridge',
            principal: currentPrincipal,
            crossChainAddress: userAddress,
            supportedChains: ['ethereum', 'ic']
          };
        }
      }
      
      return { ok: false, error: 'WalletConnect session failed to establish' };
    } catch (error) {
      console.error('❌ WalletConnect failed:', error);
      return { ok: false, error: 'WalletConnect failed: ' + error.message };
    }
  }

  // 🌉 CROSS-CHAIN BRIDGE: Derive IC Principal from external wallet addresses
  async function deriveICPrincipalFromAddress(address, walletType) {
    try {
      // Create a deterministic IC principal from external wallet address
      // This allows cross-chain wallets to have consistent IC identity
      
      const encoder = new TextEncoder();
      const data = encoder.encode(`polyglot-bridge-${walletType}-${address}`);
      
      // Use Web Crypto API for deterministic hashing
      const hashBuffer = await crypto.subtle.digest('SHA-256', data);
      const hashArray = new Uint8Array(hashBuffer);
      
      // Convert to IC Principal format (simplified)
      const principalBytes = hashArray.slice(0, 29); // IC principals are 29 bytes
      const principal = Array.from(principalBytes)
        .map(b => b.toString(16).padStart(2, '0'))
        .join('');
      
      // Format as IC principal with dashes
      const formatted = `${principal.substring(0, 5)}-${principal.substring(5, 10)}-${principal.substring(10, 15)}-${principal.substring(15, 20)}-${principal.substring(20, 25)}-${walletType.substring(0, 3)}`;
      
      console.log(`🌉 Cross-chain bridge: ${address} (${walletType}) -> ${formatted}`);
      return formatted;
      
    } catch (error) {
      console.error('❌ Cross-chain principal derivation failed:', error);
      // Fallback: use a mock principal
      return `mock-${walletType}-${address.substring(0, 8)}-bridge`;
    }
  }
  
  global.WalletService = service;
})(window);
