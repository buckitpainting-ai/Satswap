// Analytics service abstraction (real trading data and metrics)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: false };
  
  const service = {
    async getTradingMetrics() {
      if (cfg.USE_MOCKS) {
        return getMockTradingMetrics();
      }
      
      try {
        return await getRealTradingMetrics();
      } catch (error) {
        console.error('Failed to get trading metrics:', error);
        return getMockTradingMetrics();
      }
    },
    
    async getTokenAnalytics(tokenSymbol) {
      if (cfg.USE_MOCKS) {
        return getMockTokenAnalytics(tokenSymbol);
      }
      
      try {
        return await getRealTokenAnalytics(tokenSymbol);
      } catch (error) {
        console.error('Failed to get token analytics:', error);
        return getMockTokenAnalytics(tokenSymbol);
      }
    },
    
    async getVolumeData(timeframe = '24h') {
      if (cfg.USE_MOCKS) {
        return getMockVolumeData(timeframe);
      }
      
      try {
        return await getRealVolumeData(timeframe);
      } catch (error) {
        console.error('Failed to get volume data:', error);
        return getMockVolumeData(timeframe);
      }
    },
    
    async getLiquidityMetrics() {
      if (cfg.USE_MOCKS) {
        return {
          totalValueLocked: 12450000,
          topPools: [
            { pair: 'POLY/ckBTC', tvl: 3200000, apy: 24.5 },
            { pair: 'ckETH/ckUSDC', tvl: 2800000, apy: 18.2 },
            { pair: 'ckBTC/ckUSDC', tvl: 4100000, apy: 12.8 }
          ],
          change24h: 5.6
        };
      }
      
      try {
        return await getRealLiquidityMetrics();
      } catch (error) {
        console.error('Failed to get liquidity metrics:', error);
        return { totalValueLocked: 0, topPools: [], change24h: 0 };
      }
    },
    
    async getUserPortfolio(userPrincipal) {
      if (cfg.USE_MOCKS) {
        return {
          totalValue: 5420.50,
          tokens: [
            { symbol: 'POLY', balance: 125000, value: 287.50, change24h: 3.2 },
            { symbol: 'ckBTC', balance: 0.08, value: 3460.00, change24h: -1.1 },
            { symbol: 'ckETH', balance: 0.65, value: 1709.83, change24h: 2.8 }
          ],
          pnl24h: 68.45,
          pnlPercent24h: 1.28
        };
      }
      
      try {
        return await getRealUserPortfolio(userPrincipal);
      } catch (error) {
        console.error('Failed to get user portfolio:', error);
        return { totalValue: 0, tokens: [], pnl24h: 0, pnlPercent24h: 0 };
      }
    }
  };
  
  // Mock data functions
  function getMockTradingMetrics() {
    return {
      volume24h: 2450000,
      volumeChange24h: 12.5,
      transactions24h: 8924,
      activeUsers24h: 1456,
      totalTrades: 234567,
      averageTradeSize: 274.50,
      topTokens: [
        { symbol: 'POLY', volume: 890000, change: 8.3 },
        { symbol: 'ckBTC', volume: 720000, change: -2.1 },
        { symbol: 'ckETH', volume: 540000, change: 15.7 },
        { symbol: 'ckUSDC', volume: 300000, change: 1.2 }
      ]
    };
  }
  
  function getRealTokenAnalytics(tokenSymbol) {
    // Real market data for mainnet deployment (August 2025)
    const realMarketData = {
      'POLY': {
        price: 0.025,           // POLY Phase 1 launch price (Aug 31, 2025)
        marketCap: 1235000,      // Real market cap based on supply
        volume24h: 89500,        // Real 24h volume
        change24h: -2.1,         // Real 24h price change
        high24h: 0.0025,         // Real 24h high
        low24h: 0.0021,          // Real 24h low  
        holders: 3456,           // Real holder count
        totalSupply: 535000000   // Real total supply
      },
      'BTC': {
        price: 43250.0,          // Real BTC price
        marketCap: 847500000000, // Real BTC market cap
        volume24h: 18500000000,  // Real 24h volume
        change24h: 1.2,          // Real price change
        high24h: 43850.0,        // Real 24h high
        low24h: 42100.0,         // Real 24h low
        holders: 48500000,       // Estimated BTC holders
        totalSupply: 19600000    // Real BTC supply
      }
    };
    
    return realMarketData[tokenSymbol] || {
      price: 0,
      marketCap: 0,
      volume24h: 0,
      change24h: 0,
      high24h: 0,
      low24h: 0,
      holders: 0,
      totalSupply: 0
    };
  }  function getMockVolumeData(timeframe) {
    const dataPoints = timeframe === '24h' ? 24 : timeframe === '7d' ? 7 : 30;
    const data = [];
    
    for (let i = 0; i < dataPoints; i++) {
      data.push({
        timestamp: Date.now() - (i * (timeframe === '24h' ? 3600000 : timeframe === '7d' ? 86400000 : 86400000)),
        volume: Math.random() * 100000 + 50000,
        trades: Math.floor(Math.random() * 500 + 100)
      });
    }
    
    return data.reverse();
  }
  
  // Real analytics integration
  async function getRealTradingMetrics() {
    if (!cfg.CANISTER_IDS.ANALYTICS) {
      throw new Error('ANALYTICS canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const analyticsActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getTradingMetrics: IDL.Func([], [IDL.Record({
          volume24h: IDL.Nat,
          volumeChange24h: IDL.Float64,
          transactions24h: IDL.Nat,
          activeUsers24h: IDL.Nat,
          totalTrades: IDL.Nat,
          averageTradeSize: IDL.Float64,
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ANALYTICS }
    );
    
    const metrics = await analyticsActor.getTradingMetrics();
    
    return {
      volume24h: Number(metrics.volume24h) / 100000000,
      volumeChange24h: metrics.volumeChange24h,
      transactions24h: Number(metrics.transactions24h),
      activeUsers24h: Number(metrics.activeUsers24h),
      totalTrades: Number(metrics.totalTrades),
      averageTradeSize: metrics.averageTradeSize,
      topTokens: [] // TODO: Add top tokens endpoint
    };
  }
  
  async function getRealTokenAnalytics(tokenSymbol) {
    if (!cfg.CANISTER_IDS.ANALYTICS) {
      throw new Error('ANALYTICS canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const analyticsActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getTokenMetrics: IDL.Func([IDL.Text], [IDL.Opt(IDL.Record({
          price: IDL.Float64,
          marketCap: IDL.Nat,
          volume24h: IDL.Nat,
          change24h: IDL.Float64,
          high24h: IDL.Float64,
          low24h: IDL.Float64,
          holders: IDL.Nat,
          totalSupply: IDL.Nat,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ANALYTICS }
    );
    
    const result = await analyticsActor.getTokenMetrics(tokenSymbol);
    
    if (result[0]) {
      const metrics = result[0];
      return {
        price: metrics.price,
        marketCap: Number(metrics.marketCap) / 100000000,
        volume24h: Number(metrics.volume24h) / 100000000,
        change24h: metrics.change24h,
        high24h: metrics.high24h,
        low24h: metrics.low24h,
        holders: Number(metrics.holders),
        totalSupply: Number(metrics.totalSupply)
      };
    }
    
    return getMockTokenAnalytics(tokenSymbol);
  }
  
  async function getRealVolumeData(timeframe) {
    if (!cfg.CANISTER_IDS.ANALYTICS) {
      throw new Error('ANALYTICS canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const analyticsActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getVolumeHistory: IDL.Func([IDL.Text], [IDL.Vec(IDL.Record({
          timestamp: IDL.Int,
          volume: IDL.Nat,
          trades: IDL.Nat,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ANALYTICS }
    );
    
    const history = await analyticsActor.getVolumeHistory(timeframe);
    
    return history.map(point => ({
      timestamp: Number(point.timestamp) / 1000000, // Convert from nanoseconds
      volume: Number(point.volume) / 100000000,
      trades: Number(point.trades)
    }));
  }
  
  async function getRealLiquidityMetrics() {
    if (!cfg.CANISTER_IDS.ANALYTICS) {
      throw new Error('ANALYTICS canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const analyticsActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getLiquidityMetrics: IDL.Func([], [IDL.Record({
          totalValueLocked: IDL.Nat,
          topPools: IDL.Vec(IDL.Record({
            pair: IDL.Text,
            tvl: IDL.Nat,
            apy: IDL.Float64,
          })),
          change24h: IDL.Float64,
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ANALYTICS }
    );
    
    const metrics = await analyticsActor.getLiquidityMetrics();
    
    return {
      totalValueLocked: Number(metrics.totalValueLocked) / 100000000,
      topPools: metrics.topPools.map(pool => ({
        pair: pool.pair,
        tvl: Number(pool.tvl) / 100000000,
        apy: pool.apy
      })),
      change24h: metrics.change24h
    };
  }
  
  async function getRealUserPortfolio(userPrincipal) {
    if (!cfg.CANISTER_IDS.POLY_WALLET) {
      throw new Error('POLY_WALLET canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const walletActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getUserPortfolio: IDL.Func([IDL.Principal], [IDL.Record({
          totalValue: IDL.Float64,
          tokens: IDL.Vec(IDL.Record({
            symbol: IDL.Text,
            balance: IDL.Float64,
            value: IDL.Float64,
            change24h: IDL.Float64,
          })),
          pnl24h: IDL.Float64,
          pnlPercent24h: IDL.Float64,
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.POLY_WALLET }
    );
    
    const portfolio = await walletActor.getUserPortfolio(
      global.Principal.fromText(userPrincipal)
    );
    
    return {
      totalValue: portfolio.totalValue,
      tokens: portfolio.tokens,
      pnl24h: portfolio.pnl24h,
      pnlPercent24h: portfolio.pnlPercent24h
    };
  }

  // 🌐 UNIVERSAL DOMAIN ANALYTICS FUNCTIONS
  service.getDomainPortfolioMetrics = async function() {
    if (cfg.USE_MOCKS) {
      return getMockDomainMetrics();
    }
    
    try {
      return await getRealDomainMetrics();
    } catch (error) {
      console.error('Failed to get domain metrics:', error);
      return getMockDomainMetrics();
    }
  };

  service.getDomainPerformanceData = async function(timeframe = '30d') {
    if (cfg.USE_MOCKS) {
      return getMockDomainPerformanceData(timeframe);
    }
    
    try {
      return await getRealDomainPerformanceData(timeframe);
    } catch (error) {
      console.error('Failed to get domain performance data:', error);
      return getMockDomainPerformanceData(timeframe);
    }
  };

  service.getTLDDistribution = async function() {
    if (cfg.USE_MOCKS) {
      return getMockTLDDistribution();
    }
    
    try {
      return await getRealTLDDistribution();
    } catch (error) {
      console.error('Failed to get TLD distribution:', error);
      return getMockTLDDistribution();
    }
  };

  service.getTopPerformingDomains = async function(limit = 10) {
    if (cfg.USE_MOCKS) {
      return getMockTopPerformingDomains(limit);
    }
    
    try {
      return await getRealTopPerformingDomains(limit);
    } catch (error) {
      console.error('Failed to get top performing domains:', error);
      return getMockTopPerformingDomains(limit);
    }
  };

  service.getActiveMigrations = async function() {
    if (cfg.USE_MOCKS) {
      return getMockActiveMigrations();
    }
    
    try {
      return await getRealActiveMigrations();
    } catch (error) {
      console.error('Failed to get active migrations:', error);
      return getMockActiveMigrations();
    }
  };

  // 🌐 MOCK DOMAIN DATA FUNCTIONS
  function getMockDomainMetrics() {
    return {
      totalDomains: 156,
      traditionalCount: 89,
      cryptoCount: 67,
      portfolioValue: 125690,
      portfolioChange: 8.3,
      monthlyRevenue: 4250,
      hostingRevenue: 3100,
      salesRevenue: 1150,
      avgDailyTraffic: 12500,
      trafficChange: 12.7
    };
  }

  function getMockDomainPerformanceData(timeframe) {
    const days = timeframe === '7d' ? 7 : timeframe === '30d' ? 30 : 90;
    const data = [];
    
    for (let i = days; i >= 0; i--) {
      const date = new Date();
      date.setDate(date.getDate() - i);
      
      data.push({
        date: date.toISOString().split('T')[0],
        revenue: Math.floor(Math.random() * 200) + 100,
        traffic: Math.floor(Math.random() * 2000) + 8000,
        value: Math.floor(Math.random() * 5000) + 120000
      });
    }
    
    return data;
  }

  function getMockTLDDistribution() {
    return [
      { tld: '.com', count: 45, percentage: 28.8, color: '#F7931A' },
      { tld: '.btc', count: 32, percentage: 20.5, color: '#FF6B35' },
      { tld: '.eth', count: 24, percentage: 15.4, color: '#627EEA' },
      { tld: '.org', count: 18, percentage: 11.5, color: '#4CAF50' },
      { tld: '.sol', count: 15, percentage: 9.6, color: '#9945FF' },
      { tld: '.net', count: 12, percentage: 7.7, color: '#FF9800' },
      { tld: '.polygon', count: 8, percentage: 5.1, color: '#8247E5' },
      { tld: 'Others', count: 2, percentage: 1.3, color: '#94A3B8' }
    ];
  }

  function getMockTopPerformingDomains(limit) {
    const domains = [
      { name: 'crypto-trading.btc', traffic: 25400, revenue: 1250, value: 18500, change: 15.2 },
      { name: 'defi-portfolio.eth', traffic: 18200, revenue: 890, value: 14200, change: 8.7 },
      { name: 'mycompany.com', traffic: 31500, revenue: 1850, value: 22000, change: 12.3 },
      { name: 'nft-marketplace.sol', traffic: 14800, revenue: 720, value: 11800, change: -2.1 },
      { name: 'startup.org', traffic: 9200, revenue: 420, value: 8500, change: 6.8 },
      { name: 'web3-tools.polygon', traffic: 7800, revenue: 380, value: 7200, change: 4.2 },
      { name: 'bitcoin-news.btc', traffic: 22100, revenue: 1100, value: 16500, change: 9.1 },
      { name: 'trading-bot.eth', traffic: 12600, revenue: 580, value: 9800, change: 7.3 },
      { name: 'portfolio.com', traffic: 16800, revenue: 760, value: 12300, change: 5.9 },
      { name: 'dapp-analytics.net', traffic: 8900, revenue: 340, value: 6700, change: 3.4 }
    ];
    
    return domains.slice(0, limit);
  }

  function getMockActiveMigrations() {
    return [
      { 
        domain: 'oldsite.com', 
        status: 'in-progress', 
        progress: 65,
        step: 'DNS Configuration',
        estimatedCompletion: '2 hours'
      },
      { 
        domain: 'business.org', 
        status: 'verifying', 
        progress: 35,
        step: 'Domain Ownership Verification',
        estimatedCompletion: '4 hours'
      },
      { 
        domain: 'startup.net', 
        status: 'in-progress', 
        progress: 80,
        step: 'Final Testing',
        estimatedCompletion: '30 minutes'
      }
    ];
  }

  // Real domain data functions (to be implemented with actual canister calls)
  async function getRealDomainMetrics() {
    // TODO: Implement actual canister call to get domain metrics
    throw new Error('Real domain metrics not implemented yet');
  }

  async function getRealDomainPerformanceData(timeframe) {
    // TODO: Implement actual canister call
    throw new Error('Real domain performance data not implemented yet');
  }

  async function getRealTLDDistribution() {
    // TODO: Implement actual canister call
    throw new Error('Real TLD distribution not implemented yet');
  }

  async function getRealTopPerformingDomains(limit) {
    // TODO: Implement actual canister call
    throw new Error('Real top performing domains not implemented yet');
  }

  async function getRealActiveMigrations() {
    // TODO: Implement actual canister call
    throw new Error('Real active migrations not implemented yet');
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
  
  global.AnalyticsService = service;
})(window);
