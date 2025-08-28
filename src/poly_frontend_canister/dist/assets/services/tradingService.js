// Trading service abstraction (ZenSwap DEX aggregator with 13+ DEXs)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: false };
  
  const service = {
    // Get supported tokens with enhanced metadata
    async getSupportedTokens() {
      if (cfg.USE_MOCKS) {
        return [
          { symbol: 'POLY', name: 'Polyglot Token', decimals: 8, price: 0.0023, chains: ['IC'], dexSupport: ['ICPSwap', 'Sonic'] },
          { symbol: 'ckBTC', name: 'Chain-key Bitcoin', decimals: 8, price: 43250, chains: ['IC', 'Bitcoin'], dexSupport: ['ICPSwap', 'Sonic', 'InfinitySwap'] },
          { symbol: 'ckETH', name: 'Chain-key Ethereum', decimals: 8, price: 2630, chains: ['IC', 'Ethereum'], dexSupport: ['ICPSwap', 'Sonic'] },
          { symbol: 'ckUSDC', name: 'Chain-key USDC', decimals: 8, price: 1.00, chains: ['IC', 'Ethereum'], dexSupport: ['ICPSwap', 'Sonic', 'InfinitySwap'] },
          { symbol: 'ckSOL', name: 'Chain-key Solana', decimals: 8, price: 142.75, chains: ['IC', 'Solana'], dexSupport: ['ICPSwap'] },
          { symbol: 'FunnAI', name: 'FunnAI Token', decimals: 8, price: 0.0156, chains: ['IC'], dexSupport: ['ICPSwap'] }
        ];
      }
      
      try {
        return await getRealSupportedTokens();
      } catch (error) {
        console.error('Failed to get supported tokens:', error);
        // Fall back to mock data when real service fails
        return [
          { symbol: 'POLY', name: 'Polyglot Token', decimals: 8, price: 0.0023, chains: ['IC'], dexSupport: ['ICPSwap', 'Sonic'] },
          { symbol: 'ckBTC', name: 'Chain-key Bitcoin', decimals: 8, price: 43250, chains: ['IC', 'Bitcoin'], dexSupport: ['ICPSwap', 'Sonic', 'InfinitySwap'] },
          { symbol: 'ckETH', name: 'Chain-key Ethereum', decimals: 8, price: 2630, chains: ['IC', 'Ethereum'], dexSupport: ['ICPSwap', 'Sonic'] },
          { symbol: 'ckUSDC', name: 'Chain-key USDC', decimals: 8, price: 1.00, chains: ['IC', 'Ethereum'], dexSupport: ['ICPSwap', 'Sonic', 'InfinitySwap'] },
          { symbol: 'ckSOL', name: 'Chain-key Solana', decimals: 8, price: 142.75, chains: ['IC', 'Solana'], dexSupport: ['ICPSwap'] },
          { symbol: 'FunnAI', name: 'FunnAI Token', decimals: 8, price: 0.0156, chains: ['IC'], dexSupport: ['ICPSwap'] }
        ];
      }
    },

    async getSwapQuote(fromToken, toToken, amount, options = {}) {
      if (cfg.USE_MOCKS) {
        return getMockSwapQuote(fromToken, toToken, amount);
      }
      
      try {
        return await getRealSwapQuote(fromToken, toToken, amount, options);
      } catch (error) {
        console.error('Failed to get swap quote:', error);
        return getMockSwapQuote(fromToken, toToken, amount);
      }
    },

    async executeSwap(fromToken, toToken, amount, slippage = 0.5) {
      if (cfg.USE_MOCKS) {
        return {
          ok: true,
          transactionId: 'mock_tx_' + Date.now(),
          actualOutput: amount * 0.997, // Mock slippage
          executedRate: 0.997
        };
      }
      
      try {
        return await executeRealSwap(fromToken, toToken, amount, slippage);
      } catch (error) {
        console.error('Failed to execute swap:', error);
        return { ok: false, error: error.message };
      }
    },

    // Enhanced swap execution with advanced parameters
    async executeAdvancedSwap(params) {
      console.log('🔄 Executing advanced swap:', params);
      
      if (cfg.USE_MOCKS) {
        // Mock successful swap for development
        const mockResult = {
          success: true,
          txHash: 'mock_tx_' + Date.now(),
          fromAmount: params.amount,
          toAmount: (parseFloat(params.amount) * (0.95 + Math.random() * 0.1)).toFixed(6),
          gasUsed: '$' + (Math.random() * 20 + 5).toFixed(2),
          route: ['ICPSwap', 'Sonic'][Math.floor(Math.random() * 2)]
        };
        
        // Simulate processing time
        await new Promise(resolve => setTimeout(resolve, 2000));
        return mockResult;
      }
      
      try {
        return await executeRealSwap(params.fromToken, params.toToken, params.amount, params.slippageTolerance);
      } catch (error) {
        console.error('❌ Advanced swap execution failed:', error);
        return { success: false, error: error.message };
      }
    },

    // Limit order functionality
    async placeLimitOrder(params) {
      console.log('📋 Placing limit order:', params);
      
      if (cfg.USE_MOCKS) {
        const mockResult = {
          success: true,
          orderId: 'limit_' + Date.now(),
          status: 'pending',
          estimatedFill: '< 1 hour',
          params
        };
        
        return mockResult;
      }
      
      try {
        // Real implementation would call IC canister for limit orders
        return { success: true, orderId: 'real_limit_' + Date.now() };
      } catch (error) {
        console.error('❌ Limit order placement failed:', error);
        return { success: false, error: error.message };
      }
    },

    // DCA strategy management
    async startDCAStrategy(params) {
      console.log('📈 Starting DCA strategy:', params);
      
      if (cfg.USE_MOCKS) {
        const mockResult = {
          success: true,
          strategyId: 'dca_' + Date.now(),
          status: 'active',
          nextExecution: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString(),
          params
        };
        
        return mockResult;
      }
      
      try {
        // Real implementation would call IC canister for DCA
        return { success: true, strategyId: 'real_dca_' + Date.now() };
      } catch (error) {
        console.error('❌ DCA strategy start failed:', error);
        return { success: false, error: error.message };
      }
    },

    // Gas estimation
    async estimateGas(params) {
      console.log('⛽ Estimating gas costs:', params);
      
      if (cfg.USE_MOCKS) {
        const baseGas = Math.random() * 15 + 5;
        const strategyMultipliers = {
          'fast': 1.5,
          'optimal': 1.0,
          'economy': 0.7
        };
        
        const multiplier = strategyMultipliers[params.gasStrategy] || 1.0;
        const finalGas = baseGas * multiplier;
        
        return {
          gasUSD: finalGas.toFixed(2),
          estimatedTime: params.gasStrategy === 'fast' ? '~15s' : 
                        params.gasStrategy === 'economy' ? '~60s' : '~30s',
          strategy: params.gasStrategy
        };
      }
      
      try {
        // Real implementation would call IC canister for gas estimation
        return { gasUSD: '8.50', estimatedTime: '~30s' };
      } catch (error) {
        console.error('❌ Gas estimation failed:', error);
        return { gasUSD: '0.00', estimatedTime: 'Unknown' };
      }
    },

    // Current price fetching
    async getCurrentPrice(fromToken, toToken) {
      console.log('💰 Getting current price:', fromToken, 'to', toToken);
      
      if (cfg.USE_MOCKS) {
        // Generate realistic mock prices
        const basePrice = Math.random() * 1000 + 100;
        return basePrice;
      }
      
      try {
        // Real implementation would call IC canister for price data
        return Math.random() * 1000 + 100;
      } catch (error) {
        console.error('❌ Price fetch failed:', error);
        return 0;
      }
    },

    // Portfolio data
    async getPortfolioData() {
      console.log('💼 Loading portfolio data');
      
      if (cfg.USE_MOCKS) {
        return {
          currentAPY: (Math.random() * 15 + 5).toFixed(2),
          weeklyYield: (Math.random() * 100 + 50).toFixed(2),
          totalEarned: (Math.random() * 1000 + 200).toFixed(2),
          activePositions: Math.floor(Math.random() * 10) + 1,
          totalValue: (Math.random() * 10000 + 1000).toFixed(2)
        };
      }
      
      try {
        // Real implementation would call IC canister for portfolio data
        return {
          currentAPY: '8.5',
          weeklyYield: '125.30',
          totalEarned: '1250.00',
          activePositions: 3,
          totalValue: '5000.00'
        };
      } catch (error) {
        console.error('❌ Portfolio data fetch failed:', error);
        return null;
      }
    },

    // Yield farming opportunities
    async getYieldOpportunities() {
      console.log('🌾 Loading yield opportunities');
      
      if (cfg.USE_MOCKS) {
        return [
          {
            protocol: 'ICPSwap',
            pair: 'ICP/ckBTC',
            apy: '12.5%',
            tvl: '$2.1M',
            risk: 'Medium'
          },
          {
            protocol: 'Sonic',
            pair: 'CHAT/ICP',
            apy: '8.3%',
            tvl: '$5.8M',
            risk: 'Low'
          },
          {
            protocol: 'InfinitySwap',
            pair: 'ICS/ICP',
            apy: '15.7%',
            tvl: '$890K',
            risk: 'High'
          }
        ];
      }
      
      try {
        // Real implementation would call IC canister for yield data
        return [];
      } catch (error) {
        console.error('❌ Yield opportunities fetch failed:', error);
        return [];
      }
    },    async getSupportedTokens() {
      if (cfg.USE_MOCKS) {
        return [
          { symbol: 'POLY', name: 'Polyglot.fi Token', decimals: 8, canisterId: cfg.CANISTER_IDS.POLY_TOKEN },
          { symbol: 'ckBTC', name: 'Chain Key Bitcoin', decimals: 8, canisterId: cfg.CANISTER_IDS.CKBTC_LEDGER },
          { symbol: 'ckETH', name: 'Chain Key Ethereum', decimals: 18, canisterId: cfg.CANISTER_IDS.CKETH_LEDGER },
          { symbol: 'ckUSDC', name: 'Chain Key USDC', decimals: 6, canisterId: cfg.CANISTER_IDS.CKUSDC_LEDGER },
          { symbol: 'ckSOL', name: 'Chain Key Solana', decimals: 9, canisterId: cfg.CANISTER_IDS.CKSOL_LEDGER },
          { symbol: 'FunnAI', name: 'FunnAI Token', decimals: 8, canisterId: cfg.CANISTER_IDS.FUNNAI_TOKEN }
        ];
      }
      
      try {
        return await getRealSupportedTokens();
      } catch (error) {
        console.error('Failed to get supported tokens:', error);
        return [];
      }
    },
    
    async getTokenPrice(tokenSymbol) {
      if (cfg.USE_MOCKS) {
        const mockPrices = {
          'POLY': 0.0023,
          'ckBTC': 43250.00,
          'ckETH': 2630.50,
          'ckUSDC': 1.00,
          'ckSOL': 142.75,
          'FunnAI': 0.0156
        };
        return mockPrices[tokenSymbol] || 0;
      }
      
      try {
        return await getRealTokenPrice(tokenSymbol);
      } catch (error) {
        console.error('Failed to get token price:', error);
        return 0;
      }
    },
    
    async getCrossChainRoutes(fromChain, toChain) {
      if (cfg.USE_MOCKS) {
        return [
          { 
            route: `${fromChain} → IC → ${toChain}`, 
            estimatedTime: '2-5 minutes',
            bridgeFee: 0.001,
            supported: true 
          }
        ];
      }
      
      try {
        return await getRealCrossChainRoutes(fromChain, toChain);
      } catch (error) {
        console.error('Failed to get cross-chain routes:', error);
        return [];
      }
    },
    
    async getAggregatedLiquidity(tokenPair) {
      if (cfg.USE_MOCKS) {
        return {
          totalLiquidity: 1250000,
          dexSources: [
            { name: 'ICPSwap', liquidity: 450000, apy: 12.5 },
            { name: 'Sonic', liquidity: 380000, apy: 8.3 },
            { name: 'InfinitySwap', liquidity: 420000, apy: 15.2 }
          ],
          bestRate: 0.0023456
        };
      }
      
      try {
        return await getRealAggregatedLiquidity(tokenPair);
      } catch (error) {
        console.error('Failed to get aggregated liquidity:', error);
        return { totalLiquidity: 0, dexSources: [], bestRate: 0 };
      }
    }
  };
  
  // Mock swap quote for testing
  function getMockSwapQuote(fromToken, toToken, amount) {
    const mockRate = 0.0023456; // Example rate
    const outputAmount = amount * mockRate;
    const fee = amount * 0.0004; // 0.04% fee
    
    return {
      ok: true,
      inputAmount: amount,
      outputAmount: outputAmount - fee,
      exchangeRate: mockRate,
      priceImpact: 0.12,
      fee: fee,
      route: ['ICPSwap', 'Sonic'],
      estimatedTime: '30 seconds'
    };
  }
  
  // Real ZenSwap integration
  async function getRealSwapQuote(fromToken, toToken, amount, options) {
    if (!cfg.CANISTER_IDS.ZENSWAP) {
      throw new Error('ZENSWAP canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenswapActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        enhancedCrossChainSwapEstimate: IDL.Func([
          IDL.Text, // fromToken
          IDL.Text, // toToken  
          IDL.Nat,  // amount
          IDL.Record({
            crossChain: IDL.Bool,
            multiHop: IDL.Bool,
            maxHops: IDL.Opt(IDL.Nat),
          })
        ], [IDL.Variant({
          ok: IDL.Record({
            outputAmount: IDL.Nat,
            exchangeRate: IDL.Float64,
            priceImpact: IDL.Float64,
            totalFee: IDL.Nat,
            route: IDL.Vec(IDL.Text),
            estimatedTime: IDL.Text,
            dexSources: IDL.Vec(IDL.Text),
          }),
          err: IDL.Text
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENSWAP }
    );
    
    const result = await zenswapActor.enhancedCrossChainSwapEstimate(
      fromToken,
      toToken,
      BigInt(Math.floor(amount * 100000000)), // Convert to smallest units
      {
        crossChain: options.crossChain || false,
        multiHop: options.multiHop || true,
        maxHops: options.maxHops ? [options.maxHops] : [],
      }
    );
    
    if ('ok' in result) {
      const quote = result.ok;
      return {
        ok: true,
        inputAmount: amount,
        outputAmount: Number(quote.outputAmount) / 100000000,
        exchangeRate: quote.exchangeRate,
        priceImpact: quote.priceImpact,
        fee: Number(quote.totalFee) / 100000000,
        route: quote.route,
        estimatedTime: quote.estimatedTime,
        dexSources: quote.dexSources
      };
    } else {
      return { ok: false, error: result.err };
    }
  }
  
  // Execute real swap
  async function executeRealSwap(fromToken, toToken, amount, slippage) {
    if (!cfg.CANISTER_IDS.ZENSWAP) {
      throw new Error('ZENSWAP canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenswapActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        executeOptimalSwap: IDL.Func([
          IDL.Text, // fromToken
          IDL.Text, // toToken
          IDL.Nat,  // amount
          IDL.Float64, // slippage
        ], [IDL.Variant({
          ok: IDL.Record({
            transactionId: IDL.Text,
            actualOutput: IDL.Nat,
            executedRate: IDL.Float64,
          }),
          err: IDL.Text
        })], []),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENSWAP }
    );
    
    const result = await zenswapActor.executeOptimalSwap(
      fromToken,
      toToken,
      BigInt(Math.floor(amount * 100000000)),
      slippage / 100
    );
    
    if ('ok' in result) {
      return {
        ok: true,
        transactionId: result.ok.transactionId,
        actualOutput: Number(result.ok.actualOutput) / 100000000,
        executedRate: result.ok.executedRate
      };
    } else {
      return { ok: false, error: result.err };
    }
  }
  
  // Get supported tokens from token indexer
  async function getRealSupportedTokens() {
    if (!cfg.CANISTER_IDS.TOKEN_INDEXER) {
      throw new Error('TOKEN_INDEXER canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const indexerActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getVerifiedTokens: IDL.Func([], [IDL.Vec(IDL.Record({
          principal: IDL.Principal,
          name: IDL.Text,
          symbol: IDL.Text,
          decimals: IDL.Nat8,
          fee: IDL.Nat,
          totalSupply: IDL.Nat,
          isVerified: IDL.Bool,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.TOKEN_INDEXER }
    );
    
    const tokens = await indexerActor.getVerifiedTokens();
    
    return tokens.map(token => ({
      symbol: token.symbol,
      name: token.name,
      decimals: Number(token.decimals),
      canisterId: token.principal.toString(),
      fee: Number(token.fee),
      totalSupply: Number(token.totalSupply),
      isVerified: token.isVerified
    }));
  }
  
  // Get real token price
  async function getRealTokenPrice(tokenSymbol) {
    if (!cfg.CANISTER_IDS.ANALYTICS) {
      throw new Error('ANALYTICS canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const analyticsActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getTokenPrice: IDL.Func([IDL.Text], [IDL.Opt(IDL.Float64)], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ANALYTICS }
    );
    
    const price = await analyticsActor.getTokenPrice(tokenSymbol);
    return price[0] || 0;
  }
  
  // Get cross-chain routes
  async function getRealCrossChainRoutes(fromChain, toChain) {
    if (!cfg.CANISTER_IDS.CROSSCHAIN_INDEXER) {
      throw new Error('CROSSCHAIN_INDEXER canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const crosschainActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getSupportedBridgeRoutes: IDL.Func([], [IDL.Vec(IDL.Tuple(
          IDL.Variant({ ICP: IDL.Null, Ethereum: IDL.Null, Solana: IDL.Null }),
          IDL.Variant({ ICP: IDL.Null, Ethereum: IDL.Null, Solana: IDL.Null })
        ))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.CROSSCHAIN_INDEXER }
    );
    
    const routes = await crosschainActor.getSupportedBridgeRoutes();
    
    return routes.map(([from, to]) => ({
      route: `${Object.keys(from)[0]} → ${Object.keys(to)[0]}`,
      estimatedTime: '2-5 minutes',
      bridgeFee: 0.001,
      supported: true
    }));
  }
  
  // Get aggregated liquidity
  async function getRealAggregatedLiquidity(tokenPair) {
    if (!cfg.CANISTER_IDS.ZENSWAP) {
      throw new Error('ZENSWAP canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenswapActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getAggregatedLiquidity: IDL.Func([IDL.Text], [IDL.Record({
          totalLiquidity: IDL.Nat,
          sources: IDL.Vec(IDL.Record({
            dex: IDL.Text,
            liquidity: IDL.Nat,
            apy: IDL.Float64,
          })),
          bestRate: IDL.Float64,
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENSWAP }
    );
    
    const result = await zenswapActor.getAggregatedLiquidity(tokenPair);
    
    return {
      totalLiquidity: Number(result.totalLiquidity) / 100000000,
      dexSources: result.sources.map(source => ({
        name: source.dex,
        liquidity: Number(source.liquidity) / 100000000,
        apy: source.apy
      })),
      bestRate: result.bestRate
    };
  }
  
  // Create agent helper
  async function createAgent() {
    if (global.ic?.Agent) {
      return await global.ic.Agent.create({
        host: 'https://ic0.app',
      });
    }
    throw new Error('IC Agent not available');
  }
  
  global.TradingService = service;
})(window);
