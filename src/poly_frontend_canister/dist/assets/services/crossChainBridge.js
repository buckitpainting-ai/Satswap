// 🌉 CROSS-CHAIN BRIDGE SERVICE
// Enables MetaMask, Phantom, and WalletConnect users to access IC DEX features

(function(global) {
  'use strict';

  const CrossChainBridge = {
    
    // 🔗 SUPPORTED CHAINS AND NETWORKS
    SUPPORTED_CHAINS: {
      ethereum: {
        chainId: '0x1',
        name: 'Ethereum Mainnet',
        rpc: 'https://ethereum.publicnode.com',
        nativeCurrency: { name: 'Ethereum', symbol: 'ETH', decimals: 18 },
        blockExplorer: 'https://etherscan.io'
      },
      polygon: {
        chainId: '0x89',
        name: 'Polygon',
        rpc: 'https://polygon.publicnode.com',
        nativeCurrency: { name: 'MATIC', symbol: 'MATIC', decimals: 18 },
        blockExplorer: 'https://polygonscan.com'
      },
      bsc: {
        chainId: '0x38',
        name: 'BNB Smart Chain',
        rpc: 'https://bsc.publicnode.com',
        nativeCurrency: { name: 'BNB', symbol: 'BNB', decimals: 18 },
        blockExplorer: 'https://bscscan.com'
      },
      arbitrum: {
        chainId: '0xa4b1',
        name: 'Arbitrum One',
        rpc: 'https://arbitrum.publicnode.com',
        nativeCurrency: { name: 'Ethereum', symbol: 'ETH', decimals: 18 },
        blockExplorer: 'https://arbiscan.io'
      },
      solana: {
        name: 'Solana',
        rpc: 'https://api.mainnet-beta.solana.com',
        nativeCurrency: { name: 'Solana', symbol: 'SOL', decimals: 9 },
        blockExplorer: 'https://explorer.solana.com'
      },
      ic: {
        name: 'Internet Computer',
        rpc: 'https://ic0.app',
        nativeCurrency: { name: 'ICP', symbol: 'ICP', decimals: 8 },
        blockExplorer: 'https://dashboard.internetcomputer.org'
      }
    },

    // 🌉 BRIDGE TOKEN TO IC
    async bridgeToIC(fromChain, tokenAddress, amount, icPrincipal) {
      try {
        console.log(`🌉 Bridging ${amount} tokens from ${fromChain} to IC...`);
        
        // Mock bridge implementation - in production would use real bridge protocol
        const bridgeResult = {
          success: true,
          txHash: `0x${Math.random().toString(16).substr(2, 64)}`,
          icTxId: `${Math.random().toString(36).substr(2, 10)}`,
          amount: amount,
          fromChain: fromChain,
          toChain: 'ic',
          estimatedTime: '2-5 minutes',
          bridgeFee: (parseFloat(amount) * 0.001).toString() // 0.1% fee
        };

        return { ok: true, result: bridgeResult };
      } catch (error) {
        return { ok: false, error: error.message };
      }
    },

    // 🔄 EXECUTE CROSS-CHAIN SWAP
    async executeCrossChainSwap(fromWallet, fromChain, fromToken, toChain, toToken, amount) {
      try {
        console.log(`🔄 Cross-chain swap: ${amount} ${fromToken} (${fromChain}) -> ${toToken} (${toChain})`);
        
        // Step 1: Bridge tokens to IC if needed
        let icAmount = amount;
        if (fromChain !== 'ic') {
          const bridgeResult = await this.bridgeToIC(fromChain, fromToken, amount, fromWallet.principal);
          if (!bridgeResult.ok) {
            throw new Error(`Bridge failed: ${bridgeResult.error}`);
          }
          icAmount = bridgeResult.result.amount;
        }

        // Step 2: Execute swap on ZenSwap (IC)
        if (global.actors && global.actors.zenswap) {
          const swapResult = await global.actors.zenswap.swap({
            fromToken: fromChain === 'ic' ? fromToken : 'bridged-' + fromToken,
            toToken: toChain === 'ic' ? toToken : 'bridged-' + toToken,
            amount: parseFloat(icAmount) * 1e8, // Convert to e8s
            slippage: 0.5, // 0.5% slippage
            deadline: Date.now() + 300000 // 5 minutes
          });

          if (swapResult.ok) {
            // Step 3: Bridge back to target chain if needed
            if (toChain !== 'ic') {
              const bridgeBackResult = await this.bridgeFromIC(toChain, toToken, swapResult.ok.amountOut, fromWallet.crossChainAddress);
              return { ok: true, result: bridgeBackResult };
            }
            
            return { ok: true, result: swapResult.ok };
          } else {
            throw new Error(swapResult.err);
          }
        } else {
          throw new Error('ZenSwap canister not connected');
        }

      } catch (error) {
        console.error('❌ Cross-chain swap failed:', error);
        return { ok: false, error: error.message };
      }
    },

    // 📊 GET CROSS-CHAIN PRICES
    async getCrossChainPrice(chain, tokenAddress) {
      try {
        // Mock price feed - in production would use real price oracles
        const mockPrices = {
          'ethereum': { ETH: 2800, USDC: 1.0, USDT: 1.0, WBTC: 45000 },
          'polygon': { MATIC: 0.85, USDC: 1.0, WETH: 2800 },
          'bsc': { BNB: 320, BUSD: 1.0, WETH: 2800 },
          'solana': { SOL: 95, USDC: 1.0 },
          'ic': { ICP: 12.5, ckBTC: 45000, ckETH: 2800, ckUSDC: 1.0 }
        };

        const chainPrices = mockPrices[chain] || {};
        const price = chainPrices[tokenAddress] || 0;

        return { ok: true, price: price, chain: chain, token: tokenAddress };
      } catch (error) {
        return { ok: false, error: error.message };
      }
    },

    // 🎯 GET OPTIMAL ROUTE FOR CROSS-CHAIN SWAP
    async getOptimalRoute(fromChain, fromToken, toChain, toToken, amount) {
      try {
        // Mock route calculation - in production would check all 34 DEX integrations
        const route = {
          fromChain: fromChain,
          toChain: toChain,
          fromToken: fromToken,
          toToken: toToken,
          amount: amount,
          steps: [
            { action: 'bridge', from: fromChain, to: 'ic', fee: '0.1%' },
            { action: 'swap', dex: 'ZenSwap', route: `${fromToken} -> ${toToken}` },
            { action: 'bridge', from: 'ic', to: toChain, fee: '0.1%' }
          ],
          estimatedOutput: (parseFloat(amount) * 0.996).toString(), // 0.4% total fees
          estimatedTime: '3-8 minutes',
          totalFees: '0.4%'
        };

        return { ok: true, route: route };
      } catch (error) {
        return { ok: false, error: error.message };
      }
    },

    // 🔍 CHECK BRIDGE STATUS
    async checkBridgeStatus(txHash) {
      try {
        // Mock bridge status - in production would check real bridge
        const status = {
          txHash: txHash,
          status: 'confirmed',
          confirmations: 12,
          requiredConfirmations: 12,
          estimatedCompletion: 'Complete'
        };

        return { ok: true, status: status };
      } catch (error) {
        return { ok: false, error: error.message };
      }
    }
  };

  // Make service globally available
  global.CrossChainBridge = CrossChainBridge;
  
  console.log('🌉 Cross-Chain Bridge Service initialized with support for:', Object.keys(CrossChainBridge.SUPPORTED_CHAINS));

})(window);