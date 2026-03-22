// Advanced Multi-Hop Routing Integration Module
// Integrates the advanced multi-hop routing algorithms with nexus-routing-helpers

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";

// Import advanced routing module
import AdvancedMultiHopRouting "./advanced_multi_hop_routing";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  // Re-export types from AdvancedMultiHopRouting
  public type RoutingHop = AdvancedMultiHopRouting.RouteHop;
  public type MultiHopRoute = AdvancedMultiHopRouting.MultiHopRoute;
  public type OptimizationStrategy = AdvancedMultiHopRouting.OptimizationStrategy;
  public type RoutingTier = AdvancedMultiHopRouting.RoutingTier;
  
  // Similar token for routing analysis
  public type SimilarToken = {
    symbol: Text;
    similarity: Float;
    chain: Text;
    liquidityScore: Float;
  };
  
  // Simplified hop for nexus integration
  public type NexusHop = {
    token: Text;
    poolAddress: Text;
    estimatedOutput: Float;
  };
  
  // Route summary for UI display
  public type RouteSummary = {
    hops: Nat;
    isCrossChain: Bool;
    estimatedOutput: Float;
    estimatedFee: Float;
    estimatedExecutionTime: Float;
    successProbability: Float;
    bridges: [Text];
    priceImpact: Float;
  };
  
  // ============================================================================
  // HELPER FUNCTIONS
  // ============================================================================
  
  // Check if a route contains any bridge hops (cross-chain operations)
  private func hasBridgeHop(hops: [AdvancedMultiHopRouting.RouteHop]) : Bool {
    for (hop in hops.vals()) {
      switch (hop.hopType) {
        case (#CrossChainIndex) { return true; };
        case (_) { /* continue */ };
      };
    };
    false
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Find optimal multi-hop route between tokens
  public func findOptimalRoute(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    maxHops: Nat,
    strategy: OptimizationStrategy
  ) : async {
    route: MultiHopRoute;
    summary: RouteSummary;
    path: [Text];
  } {
    // Use the provided tokens directly (no conversion needed)
    let fromTokenPrincipal = fromToken;
    let toTokenPrincipal = toToken;
    
    // Choose optimization strategy based on strategy parameter
    let optimizationStrategy : AdvancedMultiHopRouting.OptimizationStrategy = strategy;
    
    // Calculate route using the actual function signature
    let routeResult = await AdvancedMultiHopRouting.calculateAdvancedMultiHopRoute(
      fromTokenPrincipal,
      toTokenPrincipal, 
      amount,
      optimizationStrategy,
      maxHops
    );
    
    // Handle the Result type properly 
    let optimalRoute = switch (routeResult) {
      case (#ok(routes)) {
        if (Array.size(routes) > 0) {
          routes[0] // Return the best route
        } else {
          // Return a default route if none found
          {
            hops = [];
            totalCycles = 0;
            totalTime = 0;
            totalPriceImpact = 0.0;
            confidence = 0.0;
            tier = #Traditional;
            nexusOptimized = false;
            savingsVsTraditional = 0.0
          }
        }
      };
      case (#err(msg)) {
        Debug.print("Route calculation failed: " # msg);
        // Return a default route on error
        {
          hops = [];
          totalCycles = 0;
          totalTime = 0;
          totalPriceImpact = 0.0;
          confidence = 0.0;
          tier = #Traditional;
          nexusOptimized = false;
          savingsVsTraditional = 0.0
        }
      };
    };
    
    // Extract path from route
    let path = extractPathFromRoute(optimalRoute);
    
    // Check if route is cross-chain
    let isCrossChain = hasBridgeHop(optimalRoute.hops);
    
    // Create route summary
    let summary = createRouteSummary(optimalRoute, isCrossChain);
    
    {
      route = optimalRoute;
      summary = summary;
      path = path
    }
  };
  
  // Find similar tokens to help with routing
  public func findSimilarTokens(
    tokenSymbol: Text,
    limit: Nat
  ) : async [SimilarToken] {
    // For now, return similar tokens based on common patterns
    // This would typically query a token database or use ML similarity
    let commonTokens = [
      { symbol = "USDC"; similarity = 0.95; chain = "ETH"; liquidityScore = 100.0 },
      { symbol = "USDT"; similarity = 0.90; chain = "ETH"; liquidityScore = 95.0 },
      { symbol = "DAI"; similarity = 0.85; chain = "ETH"; liquidityScore = 80.0 },
      { symbol = "WETH"; similarity = 0.80; chain = "ETH"; liquidityScore = 90.0 },
      { symbol = "BTC"; similarity = 0.75; chain = "BTC"; liquidityScore = 85.0 }
    ];
    
    // Filter and limit results
    let filtered = Array.filter(commonTokens, func(token: SimilarToken) : Bool {
      token.symbol != tokenSymbol
    });
    
    let limitedResults = if (Array.size(filtered) > limit) {
      Array.take(filtered, limit)
    } else {
      filtered
    };
    
    return limitedResults;
  };
  
  // Analyze trade-offs between different routing options
  public func analyzeRouteTradeoffs(
    routes: [MultiHopRoute]
  ) : [(MultiHopRoute, Text)] {
    Array.map<MultiHopRoute, (MultiHopRoute, Text)>(routes, func(route: MultiHopRoute) : (MultiHopRoute, Text) {
      let analysis = if (route.nexusOptimized) {
        "Nexus-optimized route with " # Nat.toText(Array.size(route.hops)) # " hops. " #
        "Confidence: " # Float.toText(route.confidence) # ", " #
        "Price impact: " # Float.toText(route.totalPriceImpact) # "%"
      } else {
        "Traditional route with " # Nat.toText(Array.size(route.hops)) # " hops. " #
        "Time: " # Nat.toText(route.totalTime) # "ms, " #
        "Cycles: " # Nat.toText(route.totalCycles)
      };
      (route, analysis)
    })
  };
  
  // Convert the multi-hop route to NexusRoute format
  public func convertToNexusRoute(
    route: MultiHopRoute,
    _fromToken: Principal,
    _toToken: Principal,
    amount: Nat
  ) : {
    routeType: Text;
    expectedOutput: Nat;
    totalFees: Nat;
    executionTime: Nat;
    path: [Text];
    bridgeInfo: ?{
      bridgeName: Text;
      sourceChain: Text;
      destinationChain: Text;
      estimatedTime: Nat;
      bridgeFee: Nat;
      securityScore: Float;
    };
  } {
    // Extract path
    let path = extractPathFromRoute(route);
    
    // Find bridge hop for cross-chain detection
    let bridgeHop = findBridgeHop(route.hops);
    
    // Extract bridge info if present
    let bridgeInfo = switch (bridgeHop) {
      case (?hop) {
        // Extract source and destination chains from bridge hop
        let bridgeAddress = hop.dexOrSystem;
        let parts = Iter.toArray(Text.split(bridgeAddress, #char(':')));
        let bridgeName = if (Array.size(parts) > 1) {
          parts[1]
        } else {
          "unknown"
        };
        
        let sourceChain = extractChainFromToken(Principal.toText(hop.fromToken));
        let destChain = extractChainFromToken(Principal.toText(hop.toToken));
        
        ?{
          bridgeName = bridgeName;
          sourceChain = sourceChain;
          destinationChain = destChain;
          estimatedTime = hop.estimatedTime; // Use existing Nat field
          bridgeFee = hop.estimatedCycles; // Use cycles as proxy for fee
          securityScore = 0.95;  // Default security score for bridges
        }
      };
      case (null) {
        null
      };
    };
    
    // Determine route type based on number of hops and bridge presence
    let routeType = if (bridgeInfo != null) {
      "cross_chain"
    } else if (route.hops.size() == 1) {
      "direct"
    } else if (route.hops.size() == 2) {
      "single_hop"
    } else {
      "multi_hop"
    };
    
    return {
      routeType = routeType;
      expectedOutput = Int.abs(Float.toInt(Float.fromInt(amount) - (Float.fromInt(amount) * route.totalPriceImpact / 10000.0))); // Calculate expected output based on price impact
      totalFees = route.totalCycles + (amount / 1000); // Add proportional fees based on amount
      executionTime = route.totalTime; // Use available totalTime field
      path = path;
      bridgeInfo = bridgeInfo;
    };
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Extract chain identifier from token symbol
  private func extractChainFromToken(tokenSymbol: Text) : Text {
    let parts = Iter.toArray(Text.split(tokenSymbol, #char(':')));
    if (Array.size(parts) > 0) {
      return parts[0];
    };
    return "ETH"; // Default to ETH if no chain specified
  };
  
  // Extract path (token symbols) from route
  private func extractPathFromRoute(route: MultiHopRoute) : [Text] {
    // If route is empty, return empty path
    if (route.hops.size() == 0) {
      return [];
    };
    
    // Start path with first token (convert Principal to Text)
    var path = [Principal.toText(route.hops[0].fromToken)];
    
    // Add each destination token to path (convert Principal to Text)
    for (hop in route.hops.vals()) {
      path := Array.append(path, [Principal.toText(hop.toToken)]);
    };
    
    return path;
  };
  
  // Find bridge hop in route if present  
  private func findBridgeHop(hops: [AdvancedMultiHopRouting.RouteHop]) : ?AdvancedMultiHopRouting.RouteHop {
    for (hop in hops.vals()) {
      if (Text.startsWith(hop.dexOrSystem, #text("bridge:"))) {
        return ?hop;
      };
    };
    return null;
  };
  
  // Create route summary for UI display
  private func createRouteSummary(
    route: MultiHopRoute,
    isCrossChain: Bool
  ) : RouteSummary {
    // Extract bridge names if any
    let bridges = Array.mapFilter<AdvancedMultiHopRouting.RouteHop, Text>(
      route.hops,
      func(hop) : ?Text {
        if (Text.startsWith(hop.dexOrSystem, #text("bridge:"))) {
          let parts = Iter.toArray(Text.split(hop.dexOrSystem, #char(':')));
          if (Array.size(parts) > 1) {
            return ?parts[1];
          };
        };
        return null;
      }
    );
    
    return {
      hops = route.hops.size();
      isCrossChain = isCrossChain;
      estimatedOutput = Float.fromInt(route.totalCycles); // Use cycles as proxy
      estimatedFee = Float.fromInt(route.totalCycles); // Use cycles as proxy  
      estimatedExecutionTime = Float.fromInt(route.totalTime); // Use available field
      successProbability = route.confidence; // Use confidence as success probability
      bridges = bridges;
      priceImpact = route.totalPriceImpact;
    };
  };
};
