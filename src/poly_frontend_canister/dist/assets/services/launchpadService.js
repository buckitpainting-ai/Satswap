// Launchpad service abstraction (real token launches via ZenLaunch)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: false };
  const db = { launches: [] };

  // Preload mock launches if file exists
  if (cfg.USE_MOCKS && !db._loaded) {
    fetch('./assets/mocks/launches.json').then(r=>r.json()).then(data=>{ db.launches = data; db._loaded = true; }).catch(()=>{});
  }

  function simulateDelay(ms=400){ return new Promise(r=>setTimeout(r, ms)); }

  const service = {
    async deployToken(kind, spec){
      if (cfg.USE_MOCKS) {
        await simulateDelay();
        const id = `${kind}-mock-${Date.now()}`;
        const mockProject = { 
          id, 
          kind, 
          spec, 
          ts: Date.now(),
          name: spec.name,
          symbol: spec.symbol,
          description: spec.description,
          status: 'active',
          tokenCanister: `mock-canister-${id}`,
          progress: Math.random() * 100,
          target: 50000 + Math.random() * 100000,
          raised: Math.random() * 50000
        };
        db.launches.push(mockProject);
        
        // Auto-register with ZenSwap in mock mode
        setTimeout(() => {
          if (window.TradingService && window.TradingService.registerNewToken) {
            window.TradingService.registerNewToken(mockProject.tokenCanister, {
              symbol: spec.symbol,
              name: spec.name,
              decimals: spec.decimals || 8,
              standard: 'ICRC-1'
            }).catch(err => console.warn('Mock ZenSwap registration failed:', err));
          }
        }, 1000);
        
        return { ok: true, canisterId: mockProject.tokenCanister, launchId: mockProject.id };
      }
      
      try {
        const result = await realDeployToken(kind, spec);
        
        // Auto-register successful deployments with ZenSwap
        if (result.ok && result.canisterId) {
          setTimeout(() => {
            registerWithZenSwap(result.canisterId, spec);
          }, 2000);
        }
        
        return result;
      } catch (error) {
        console.error('Failed to deploy token:', error);
        return { ok: false, error: error.message };
      }
    },
    
    async recentLaunches(){
      if (cfg.USE_MOCKS) {
        return db.launches.slice(-10).reverse();
      }
      
      try {
        return await getRealLaunches();
      } catch (error) {
        console.error('Failed to get launches:', error);
        return [];
      }
    },
    
    async getLaunchStats() {
      if (cfg.USE_MOCKS) {
        // Enhanced mock statistics
        const totalProjects = Math.max(24, db.launches.length);
        const activeProjects = Math.floor(totalProjects * 0.3);
        const successfulProjects = Math.floor(totalProjects * 0.78);
        const totalRaised = db.launches.reduce((sum, l) => sum + (l.raised || 0), 0) || 1250000;
        
        return {
          totalProjects,
          activeProjects,
          successfulProjects,
          totalRaised,
          successRate: successfulProjects / totalProjects,
          averageRaise: totalRaised / totalProjects,
          monthlyGrowth: 0.25,
          zenswapIntegrations: totalProjects
        };
      }
      
      try {
        return await getRealLaunchStats();
      } catch (error) {
        console.error('Failed to get launch stats:', error);
        return { 
          totalProjects: 0, 
          activeProjects: 0, 
          successfulProjects: 0,
          totalRaised: 0, 
          successRate: 0,
          averageRaise: 0,
          monthlyGrowth: 0,
          zenswapIntegrations: 0
        };
      }
    },
    
    async createProject(projectData) {
      if (cfg.USE_MOCKS) {
        await simulateDelay();
        const project = { 
          id: 'proj-' + Date.now(), 
          ...projectData, 
          createdAt: Date.now(),
          status: 'pending'
        };
        db.launches.push(project);
        return { ok: true, projectId: project.id };
      }
      
      try {
        return await createRealProject(projectData);
      } catch (error) {
        console.error('Failed to create project:', error);
        return { ok: false, error: error.message };
      }
    }
  };
  
  // Real ZenLaunch canister integration
  async function realDeployToken(kind, spec) {
    if (!cfg.CANISTER_IDS.ZENLAUNCH) {
      throw new Error('ZENLAUNCH canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenlaunchActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        launchToken: IDL.Func([
          IDL.Record({
            tokenType: IDL.Text,
            name: IDL.Text,
            symbol: IDL.Text,
            totalSupply: IDL.Nat,
            description: IDL.Text,
            logo: IDL.Opt(IDL.Text),
            decimals: IDL.Nat8,
            fee: IDL.Nat,
          })
        ], [IDL.Variant({
          ok: IDL.Record({
            canisterId: IDL.Principal,
            launchId: IDL.Nat
          }),
          err: IDL.Text
        })], []),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENLAUNCH }
    );
    
    const tokenSpec = {
      tokenType: kind,
      name: spec.name,
      symbol: spec.symbol,
      totalSupply: spec.totalSupply || 1000000,
      description: spec.description || '',
      logo: spec.logo ? [spec.logo] : [],
      decimals: spec.decimals || 8,
      fee: spec.fee || 10000,
    };
    
    const result = await zenlaunchActor.launchToken(tokenSpec);
    
    if ('ok' in result) {
      return { 
        ok: true, 
        canisterId: result.ok.canisterId.toString(),
        launchId: result.ok.launchId.toString()
      };
    } else {
      return { ok: false, error: result.err };
    }
  }
  
  // Get real launch history
  async function getRealLaunches() {
    if (!cfg.CANISTER_IDS.ZENLAUNCH) {
      throw new Error('ZENLAUNCH canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenlaunchActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getAllProjects: IDL.Func([], [IDL.Vec(IDL.Record({
          id: IDL.Nat,
          name: IDL.Text,
          symbol: IDL.Text,
          description: IDL.Text,
          owner: IDL.Principal,
          tokenCanister: IDL.Opt(IDL.Principal),
          targetAmount: IDL.Nat,
          raisedAmount: IDL.Nat,
          startTime: IDL.Int,
          endTime: IDL.Int,
          isActive: IDL.Bool,
          isSuccessful: IDL.Bool,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENLAUNCH }
    );
    
    const projects = await zenlaunchActor.getAllProjects();
    
    // Transform to frontend format
    return projects.map(project => ({
      id: project.id.toString(),
      name: project.name,
      symbol: project.symbol,
      description: project.description,
      owner: project.owner.toString(),
      tokenCanister: project.tokenCanister[0]?.toString(),
      target: Number(project.targetAmount) / 100000000,
      raised: Number(project.raisedAmount) / 100000000,
      startTime: new Date(Number(project.startTime) / 1000000),
      endTime: new Date(Number(project.endTime) / 1000000),
      isActive: project.isActive,
      isSuccessful: project.isSuccessful,
      progress: project.targetAmount > 0 ? (Number(project.raisedAmount) / Number(project.targetAmount)) * 100 : 0
    })).reverse(); // Most recent first
  }
  
  // Get real launch statistics
  async function getRealLaunchStats() {
    if (!cfg.CANISTER_IDS.ZENLAUNCH) {
      throw new Error('ZENLAUNCH canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenlaunchActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getStats: IDL.Func([], [IDL.Record({
          totalProjects: IDL.Nat,
          activeProjects: IDL.Nat,
          successfulProjects: IDL.Nat,
          totalRaised: IDL.Nat,
        })], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENLAUNCH }
    );
    
    const stats = await zenlaunchActor.getStats();
    
    return {
      totalProjects: Number(stats.totalProjects),
      activeProjects: Number(stats.activeProjects),
      successfulProjects: Number(stats.successfulProjects),
      totalRaised: Number(stats.totalRaised) / 100000000,
      successRate: stats.totalProjects > 0 ? Number(stats.successfulProjects) / Number(stats.totalProjects) : 0
    };
  }
  
  // Create real project
  async function createRealProject(projectData) {
    if (!cfg.CANISTER_IDS.ZENLAUNCH) {
      throw new Error('ZENLAUNCH canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const zenlaunchActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        createProject: IDL.Func([
          IDL.Record({
            name: IDL.Text,
            symbol: IDL.Text,
            description: IDL.Text,
            targetAmount: IDL.Nat,
            duration: IDL.Nat, // in seconds
            tokenSpec: IDL.Record({
              decimals: IDL.Nat8,
              totalSupply: IDL.Nat,
              fee: IDL.Nat,
            })
          })
        ], [IDL.Variant({
          ok: IDL.Nat,
          err: IDL.Text
        })], []),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.ZENLAUNCH }
    );
    
    const projectSpec = {
      name: projectData.name,
      symbol: projectData.symbol,
      description: projectData.description || '',
      targetAmount: Math.floor((projectData.targetAmount || 1) * 100000000), // Convert to smallest units
      duration: projectData.duration || (30 * 24 * 60 * 60), // 30 days default
      tokenSpec: {
        decimals: projectData.decimals || 8,
        totalSupply: projectData.totalSupply || 1000000,
        fee: projectData.fee || 10000,
      }
    };
    
    const result = await zenlaunchActor.createProject(projectSpec);
    
    if ('ok' in result) {
      return { ok: true, projectId: result.ok.toString() };
    } else {
      return { ok: false, error: result.err };
    }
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
  
  // Auto-register deployed tokens with ZenSwap
  async function registerWithZenSwap(canisterId, tokenSpec) {
    try {
      if (!window.TradingService || !window.TradingService.registerNewToken) {
        console.warn('ZenSwap TradingService not available for registration');
        return;
      }
      
      await window.TradingService.registerNewToken(canisterId, {
        symbol: tokenSpec.symbol,
        name: tokenSpec.name,
        decimals: tokenSpec.decimals || 8,
        standard: 'ICRC-1',
        description: tokenSpec.description,
        logo: tokenSpec.logo
      });
      
      console.log(`Successfully registered ${tokenSpec.symbol} with ZenSwap`);
      
      // Create initial liquidity pool if specified
      if (tokenSpec.initialLiquidity) {
        setTimeout(() => {
          createInitialLiquidityPool(canisterId, tokenSpec);
        }, 5000);
      }
      
    } catch (error) {
      console.warn('Failed to register with ZenSwap:', error);
    }
  }
  
  // Create initial liquidity pool for new tokens
  async function createInitialLiquidityPool(canisterId, tokenSpec) {
    try {
      if (!window.TradingService || !window.TradingService.createLiquidityPool) {
        return;
      }
      
      // Create trading pair with ICP
      await window.TradingService.createLiquidityPool({
        token0: 'ICP',
        token1: canisterId,
        initialPrice: tokenSpec.initialPrice || 0.001, // Default 1000 tokens per ICP
        initialLiquidity: tokenSpec.initialLiquidity || 1000
      });
      
      console.log(`Created initial liquidity pool for ${tokenSpec.symbol}`);
      
    } catch (error) {
      console.warn('Failed to create liquidity pool:', error);
    }
  }
  
  // Enhanced project filtering and search
  service.searchProjects = async function(filters = {}) {
    try {
      const launches = await service.recentLaunches();
      
      return launches.filter(project => {
        // Filter by type
        if (filters.type && project.kind !== filters.type) {
          return false;
        }
        
        // Filter by status
        if (filters.status) {
          const projectStatus = getProjectStatus(project);
          if (projectStatus !== filters.status) {
            return false;
          }
        }
        
        // Search by name or symbol
        if (filters.search) {
          const search = filters.search.toLowerCase();
          const name = (project.name || project.spec?.name || '').toLowerCase();
          const symbol = (project.symbol || project.spec?.symbol || '').toLowerCase();
          
          if (!name.includes(search) && !symbol.includes(search)) {
            return false;
          }
        }
        
        // Filter by funding range
        if (filters.minRaised && (project.raised || 0) < filters.minRaised) {
          return false;
        }
        
        if (filters.maxRaised && (project.raised || 0) > filters.maxRaised) {
          return false;
        }
        
        return true;
      }).sort((a, b) => {
        // Sort by specified criteria or default to newest first
        if (filters.sortBy === 'raised') {
          return (b.raised || 0) - (a.raised || 0);
        } else if (filters.sortBy === 'progress') {
          return (b.progress || 0) - (a.progress || 0);
        } else {
          // Default: newest first
          return (b.ts || b.createdAt || 0) - (a.ts || a.createdAt || 0);
        }
      });
    } catch (error) {
      console.error('Failed to search projects:', error);
      return [];
    }
  };
  
  // Get project details by ID
  service.getProjectById = async function(projectId) {
    try {
      const launches = await service.recentLaunches();
      return launches.find(project => project.id === projectId);
    } catch (error) {
      console.error('Failed to get project by ID:', error);
      return null;
    }
  };
  
  // Get trending projects (most activity)
  service.getTrendingProjects = async function(limit = 6) {
    try {
      const launches = await service.recentLaunches();
      
      // Calculate trending score based on recent activity, progress, and raised amount
      const scored = launches.map(project => {
        const ageHours = (Date.now() - (project.ts || project.createdAt || 0)) / (1000 * 60 * 60);
        const recencyScore = Math.max(0, 168 - ageHours) / 168; // Higher score for newer projects (within 1 week)
        const progressScore = (project.progress || 0) / 100;
        const raisedScore = Math.min((project.raised || 0) / 100000, 1); // Normalize to max 100k
        
        const trendingScore = (recencyScore * 0.4) + (progressScore * 0.3) + (raisedScore * 0.3);
        
        return { ...project, trendingScore };
      });
      
      return scored
        .sort((a, b) => b.trendingScore - a.trendingScore)
        .slice(0, limit);
    } catch (error) {
      console.error('Failed to get trending projects:', error);
      return [];
    }
  };
  
  // Helper function to determine project status
  function getProjectStatus(project) {
    if (project.isSuccessful || project.progress >= 100) {
      return 'completed';
    } else if (project.isActive || project.status === 'active') {
      return 'active';
    } else {
      return 'pending';
    }
  }
  
  // Expose registerWithZenSwap for external use
  service.registerWithZenSwap = registerWithZenSwap;
  
  global.LaunchpadService = service;
})(window);
