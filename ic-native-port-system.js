// 🌉 IC-NATIVE GATEWAY BRIDGE
// Connects zen-domain-gateway to IC DNS Resolver (No Traditional Ports!)

const { HttpAgent, Actor } = require('@dfinity/agent');
const { Principal } = require('@dfinity/principal');

class ICNativePortSystem {
  constructor(polyartCanisterId, aiCanisterId) {
    this.agent = new HttpAgent({ host: 'https://icp0.io' });
    this.polyartCanisterId = polyartCanisterId;
    this.aiCanisterId = aiCanisterId;
    
    // PolyArt canister interface (your existing canister with new IC-native routing)
    this.polyartIdl = ({ IDL }) => {
      return IDL.Service({
        'routeDomain': IDL.Func([IDL.Text, IDL.Text], [
          IDL.Variant({
            'ok': IDL.Record({
              'target_canister': IDL.Principal,
              'routing_method': IDL.Text,
              'load_factor': IDL.Float64,
              'ai_confidence': IDL.Float64
            }),
            'err': IDL.Text
          })
        ], []),
        'registerDomainRouting': IDL.Func([IDL.Text, IDL.Principal, IDL.Vec(IDL.Principal)], [
          IDL.Variant({ 'ok': IDL.Null, 'err': IDL.Text })
        ], []),
        'getRoutingStats': IDL.Func([IDL.Text], [
          IDL.Opt(IDL.Record({
            'domain': IDL.Text,
            'routes': IDL.Vec(IDL.Record({
              'canister_id': IDL.Principal,
              'method_name': IDL.Text,
              'routing_type': IDL.Text,
              'priority': IDL.Nat
            })),
            'performance_metrics': IDL.Record({
              'avg_response_time': IDL.Nat,
              'success_rate': IDL.Float64,
              'last_updated': IDL.Int
            })
          }))
        ], ['query']),
        'resolveDomain': IDL.Func([IDL.Text], [
          IDL.Variant({
            'ok': IDL.Record({
              'records': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
              'owner': IDL.Principal
            }),
            'err': IDL.Text
          })
        ], ['query'])
      });
    };
    
    this.polyartActor = Actor.createActor(this.polyartIdl, {
      agent: this.agent,
      canisterId: this.polyartCanisterId
    });
  }

  // 🚀 REVOLUTIONARY: Route domain without traditional ports
  async routeDomainICNative(domain, requestData = '') {
    try {
      console.log(`🌐 IC-Native routing for: ${domain}`);
      console.log(`⚡ Using canister routing instead of ports!`);
      
      const result = await this.polyartActor.routeDomain(domain, requestData);
      
      if ('ok' in result) {
        const decision = result.ok;
        console.log(`🎯 Target canister: ${decision.target_canister.toText()}`);
        console.log(`🧠 AI confidence: ${decision.ai_confidence}`);
        console.log(`📊 Load factor: ${decision.load_factor}`);
        
        return {
          success: true,
          canisterId: decision.target_canister.toText(),
          method: decision.routing_method,
          confidence: decision.ai_confidence
        };
      } else {
        console.error(`❌ Routing failed: ${result.err}`);
        return { success: false, error: result.err };
      }
    } catch (error) {
      console.error(`💥 IC routing error:`, error);
      return { success: false, error: error.message };
    }
  }

  // 📋 Setup domain routing (replaces port configuration)
  async setupDomainRouting(domain, primaryCanisterId, fallbackCanisterIds = []) {
    try {
      const primaryCanister = Principal.fromText(primaryCanisterId);
      const fallbackCanisters = fallbackCanisterIds.map(id => Principal.fromText(id));
      
      const result = await this.polyartActor.registerDomainRouting(
        domain,
        primaryCanister,
        fallbackCanisters
      );
      
      if ('ok' in result) {
        console.log(`✅ Domain routing configured for: ${domain}`);
        console.log(`🎯 Primary canister: ${primaryCanisterId}`);
        console.log(`🛡️ Fallback canisters: ${fallbackCanisterIds.join(', ')}`);
        return { success: true };
      } else {
        console.error(`❌ Setup failed: ${result.err}`);
        return { success: false, error: result.err };
      }
    } catch (error) {
      console.error(`💥 Setup error:`, error);
      return { success: false, error: error.message };
    }
  }

  // 📊 Get domain performance stats
  async getDomainStats(domain) {
    try {
      const stats = await this.polyartActor.getRoutingStats(domain);
      
      if (stats.length > 0) {
        const domainStats = stats[0];
        return {
          domain: domainStats.domain,
          avgResponseTime: domainStats.performance_metrics.avg_response_time,
          successRate: domainStats.performance_metrics.success_rate,
          routesCount: domainStats.routes.length
        };
      } else {
        return null;
      }
    } catch (error) {
      console.error(`📊 Stats error:`, error);
      return null;
    }
  }

  // 🌐 Middleware for Express.js (replaces traditional routing)
  icNativeMiddleware() {
    return async (req, res, next) => {
      const domain = req.get('host') || req.hostname;
      
      console.log(`🌉 IC-Native middleware processing: ${domain}`);
      
      // Route through IC instead of traditional ports
      const routing = await this.routeDomainICNative(domain, JSON.stringify({
        path: req.path,
        method: req.method,
        userAgent: req.get('User-Agent')
      }));
      
      if (routing.success) {
        // Store IC routing info for use by other middleware
        req.icRouting = routing;
        console.log(`✅ IC routing successful for ${domain}`);
      } else {
        console.log(`⚠️ IC routing failed for ${domain}, using fallback`);
      }
      
      next();
    };
  }
}

// 🎯 EXAMPLE USAGE
async function setupExampleDomains() {
  const icPortSystem = new ICNativePortSystem(
    'vzfue-giaaa-aaaao-a4oya-cai',  // Your existing PolyArt canister
    'qb76e-niaaa-aaaan-qz6lq-cai'   // Your AI canister
  );
  
  // Setup routing for your domains (NO PORTS NEEDED!)
  await icPortSystem.setupDomainRouting(
    'polyglot.btc',
    'qb76e-niaaa-aaaan-qz6lq-cai',  // Your AI Bitcoin L2 canister
    ['vzfue-giaaa-aaaao-a4oya-cai']  // PolyArt fallback
  );
  
  await icPortSystem.setupDomainRouting(
    'polyglot.com',
    'qb76e-niaaa-aaaan-qz6lq-cai',   // AI canister for .com domains
    ['vzfue-giaaa-aaaao-a4oya-cai']  // PolyArt fallback
  );
  
  console.log('🚀 IC-Native port system configured!');
  console.log('🎯 Traditional ports replaced with canister routing!');
}

module.exports = { ICNativePortSystem, setupExampleDomains };
