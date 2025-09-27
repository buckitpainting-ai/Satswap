// Advanced Multi-Hop Routing Integration Module
// Integrates the advanced multi-hop routing algorithms with nexus-routing-helpers

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import Principal "mo:base/Principal";

// Import advanced routing module
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  // Re-export types from AdvancedMultiHopRouting
  public type RoutingHop = AdvancedMultiHopRouting.RoutingHop;
  public type MultiHopRoute = AdvancedMultiHopRouting.MultiHopRoute;
  public type RoutePriority = AdvancedMultiHopRouting.RoutePriority;
  public type SimilarToken = AdvancedMultiHopRouting.SimilarToken;
  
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
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Find optimal multi-hop route between tokens
  public func findOptimalRoute(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    maxHops: Nat,
    prioritizeFactor: RoutePriority
  ) : async {
    route: MultiHopRoute;
    summary: RouteSummary;
    path: [Text];
  } {
    // Convert principals to text symbols
    let fromTokenSymbol = Principal.toText(fromToken);
    let toTokenSymbol = Principal.toText(toToken);
    
    // Determine if this is a cross-chain operation
    let isCrossChain = checkIfCrossChainOperation(fromTokenSymbol, toTokenSymbol);
    
    // Set up route params
    let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
      fromToken = fromTokenSymbol;
      toToken = toTokenSymbol;
      amount = Float.fromInt(amount);
      maxHops = maxHops;
      timeout = 5000.0; // 5 seconds timeout
      prioritizeFactor = prioritizeFactor;
      includeCrossChain = isCrossChain;
    };
    
    // Find the optimal route
    let optimalRoute = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
    
    // Extract path from route
    let path = extractPathFromRoute(optimalRoute);
    
    // Create route summary
    let summary = createRouteSummary(optimalRoute, isCrossChain);
    
    return {
      route = optimalRoute;
      summary = summary;
      path = path;
    };
  };
  
  // Find similar tokens to help with routing
  public func findSimilarTokens(
    tokenSymbol: Text,
    limit: Nat
  ) : async [SimilarToken] {
    return await AdvancedMultiHopRouting.getSimilarTokens(tokenSymbol, limit);
  };
  
  // Analyze trade-offs between different routing options
  public func analyzeRouteTradeoffs(
    routes: [MultiHopRoute]
  ) : [(MultiHopRoute, Text)] {
    return AdvancedMultiHopRouting.analyzeRouteTradeoffs(routes);
  };
  
  // Convert the multi-hop route to NexusRoute format
  public func convertToNexusRoute(
    route: MultiHopRoute,
    fromToken: Principal,
    toToken: Principal,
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
    
    // Check if this is a cross-chain route
    let bridgeHop = findBridgeHop(route.hops);
    
    // Extract bridge info if present
    let bridgeInfo = switch (bridgeHop) {
      case (?hop) {
        // Extract source and destination chains from bridge hop
        let bridgeAddress = hop.poolAddress;
        let bridgeName = Text.split(bridgeAddress, #char(':'))[1];
        
        let sourceChain = extractChainFromToken(hop.fromToken);
        let destChain = extractChainFromToken(hop.toToken);
        
        ?{
          bridgeName = bridgeName;
          sourceChain = sourceChain;
          destinationChain = destChain;
          estimatedTime = Nat.fromInt(Int.abs(Int.fromFloat(hop.executionTime)));
          bridgeFee = Nat.fromInt(Int.abs(Int.fromFloat(hop.fee * Float.fromInt(amount))));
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
      expectedOutput = Nat.fromInt(Int.abs(Int.fromFloat(route.totalOutput)));
      totalFees = Nat.fromInt(Int.abs(Int.fromFloat(route.totalFee)));
      executionTime = Nat.fromInt(Int.abs(Int.fromFloat(route.totalExecutionTime)));
      path = path;
      bridgeInfo = bridgeInfo;
    };
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Check if this is a cross-chain operation
  private func checkIfCrossChainOperation(
    fromTokenSymbol: Text, 
    toTokenSymbol: Text
  ) : Bool {
    let fromChain = extractChainFromToken(fromTokenSymbol);
    let toChain = extractChainFromToken(toTokenSymbol);
    
    return fromChain != toChain;
  };
  
  // Extract chain identifier from token symbol
  private func extractChainFromToken(tokenSymbol: Text) : Text {
    let parts = Text.split(tokenSymbol, #char(':'));
    if (parts.size() > 0) {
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
    
    // Start path with first token
    var path = [route.hops[0].fromToken];
    
    // Add each destination token to path
    for (hop in route.hops.vals()) {
      path := Array.append(path, [hop.toToken]);
    };
    
    return path;
  };
  
  // Find bridge hop in route if present
  private func findBridgeHop(hops: [RoutingHop]) : ?RoutingHop {
    for (hop in hops.vals()) {
      if (Text.startsWith(hop.poolAddress, #text("bridge:"))) {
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
    let bridges = Array.mapFilter<RoutingHop, Text>(
      route.hops,
      func(hop) : ?Text {
        if (Text.startsWith(hop.poolAddress, #text("bridge:"))) {
          let parts = Text.split(hop.poolAddress, #char(':'));
          if (parts.size() > 1) {
            return ?parts[1];
          };
        };
        return null;
      }
    );
    
    return {
      hops = route.hops.size();
      isCrossChain = isCrossChain;
      estimatedOutput = route.totalOutput;
      estimatedFee = route.totalFee;
      estimatedExecutionTime = route.totalExecutionTime;
      successProbability = route.successProbability;
      bridges = bridges;
      priceImpact = route.totalPriceImpact;
    };
  };
};
