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
        db.launches.push({ id, kind, spec, ts: Date.now() });
        return { ok: true, canisterId: id };
      }
      
      try {
        return await realDeployToken(kind, spec);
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
        return {
          totalProjects: db.launches.length,
          activeProjects: db.launches.filter(l => l.status === 'active').length,
          totalRaised: db.launches.reduce((sum, l) => sum + (l.raised || 0), 0),
          successRate: 0.78
        };
      }
      
      try {
        return await getRealLaunchStats();
      } catch (error) {
        console.error('Failed to get launch stats:', error);
        return { totalProjects: 0, activeProjects: 0, totalRaised: 0, successRate: 0 };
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
  
  global.LaunchpadService = service;
  global.LaunchpadService = service;
})(window);
