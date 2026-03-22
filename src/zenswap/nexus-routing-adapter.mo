// Nexus Routing Adapter
// Connects the advanced multi-hop routing with the existing nexus-routing-helpers

import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Text "mo:base/Text";
import Debug "mo:base/Debug";
import Array "mo:base/Array";
import Principal "mo:base/Principal";
import Buffer "mo:base/Buffer";
import Error "mo:base/Error";
import Option "mo:base/Option";
import Time "mo:base/Time";
import Iter "mo:base/Iter";

// Import advanced routing modules
import AdvancedMultiHopRouting "./advanced_multi_hop_routing";
import NexusRouting "./nexus-routing-helpers";
import RoutingIntegration "./advanced-routing-integration";
import DynamicParams "./dynamic-routing-parameters";
import AIPrediction "./enhanced_route_prediction";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  // Legacy route type for backward compatibility
  public type LegacyRoute = {
    path : [Text];
    expectedOutput : Nat;
    totalFees : Nat;
    executionTime : Nat;
    routeType : Text;
    poolAddresses : [Text];
    bridgeInfo : ?{
      bridgeName : Text;
      sourceChain : Text;
      destinationChain : Text;
      estimatedTime : Nat;
      bridgeFee : Nat;
    };
  };
  
  // Configuration for routing adapter
  public type RoutingAdapterConfig = {
    useAdvancedRouting : Bool;
    maxHops : Nat;
    includeCrossChain : Bool;
    defaultPriority : {
      #priceImpact;
      #executionSpeed;
      #gasCost;
      #reliability;
      #balanced;
    };
    useAIPredictions : Bool;
    useDynamicParams : Bool;
    fallbackToLegacy : Bool;
  };
  
  // Default configuration
  private let defaultConfig : RoutingAdapterConfig = {
    useAdvancedRouting = true;
    maxHops = 3;
    includeCrossChain = true;
    defaultPriority = #balanced;
    useAIPredictions = true;
    useDynamicParams = true;
    fallbackToLegacy = true;
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Calculate route using either advanced or legacy routing
  public func calculateRoute(
    fromToken : Principal,
    toToken : Principal,
    amount : Nat,
    config : ?RoutingAdapterConfig
  ) : async LegacyRoute {
    let startTime = Time.now();
    let adapterConfig = Option.get(config, defaultConfig);
    
    if (adapterConfig.useAdvancedRouting) {
      try {
        return await calculateWithAdvancedRouting(fromToken, toToken, amount, adapterConfig);
      } catch (e) {
        Debug.print("Error in advanced routing: " # Error.message(e));
        
        if (adapterConfig.fallbackToLegacy) {
          Debug.print("Falling back to legacy routing");
          return await calculateWithLegacyRouting(fromToken, toToken, amount);
        } else {
          throw Error.reject("Advanced routing failed: " # Error.message(e));
        };
      };
    } else {
      return await calculateWithLegacyRouting(fromToken, toToken, amount);
    };
  };
  
  // Convert advanced route to legacy format
  public func convertAdvancedToLegacyRoute(
    route : AdvancedMultiHopRouting.MultiHopRoute
  ) : LegacyRoute {
    // Extract path
    let path = Buffer.Buffer<Text>(route.hops.size() + 1);
    
    if (route.hops.size() > 0) {
      path.add(route.hops[0].fromToken);
      
      for (hop in route.hops.vals()) {
        path.add(hop.toToken);
      };
    };
    
    // Extract pool addresses  
    let poolAddresses = Array.map<AdvancedMultiHopRouting.RouteHop, Text>(
      route.hops,
      func(hop) { hop.dexOrSystem }
    );
    
    // Extract bridge info if present
    let bridgeHop = findBridgeHop(route.hops);
    
    let bridgeInfo = switch (bridgeHop) {
      case (?hop) {
        // Extract bridge information
        let bridgeAddress = hop.poolAddress;
        let bridgeName = Text.split(bridgeAddress, #char(':'))[1];
        
        let sourceChain = extractChainFromToken(hop.fromToken);
        let destChain = extractChainFromToken(hop.toToken);
        
        ?{
          bridgeName = bridgeName;
          sourceChain = sourceChain;
          destinationChain = destChain;
          estimatedTime = Nat.fromInt(Int.abs(Int.fromFloat(hop.executionTime)));
          bridgeFee = Nat.fromInt(Int.abs(Int.fromFloat(hop.fee)));
        }
      };
      case (null) {
        null
      };
    };
    
    // Determine route type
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
      path = Buffer.toArray(path);
      expectedOutput = Nat.fromInt(Int.abs(Int.fromFloat(route.totalOutput)));
      totalFees = Nat.fromInt(Int.abs(Int.fromFloat(route.totalFee)));
      executionTime = Nat.fromInt(Int.abs(Int.fromFloat(route.totalExecutionTime)));
      routeType = routeType;
      poolAddresses = poolAddresses;
      bridgeInfo = bridgeInfo;
    };
  };
  
  // Find optimal route using ai prediction
  public func findOptimalRouteWithAI(
    fromToken : Principal,
    toToken : Principal,
    amount : Nat
  ) : async {
    route : LegacyRoute;
    confidence : Float;
    alternativeRoutes : [LegacyRoute];
  } {
    // Get AI prediction
    let prediction = AIPrediction.predictOptimalRoute(
      Principal.toText(fromToken),
      Principal.toText(toToken),
      Float.fromInt(amount)
    );
    
    // Calculate main route
    let routeResult = await NexusRouting.calculateNexusRoute(
      fromToken,
      toToken,
      amount,
      ?{
        maxHops = 3;
        timeoutMs = 5000;
        includeCrossChain = true;
        optimizeFor = #balanced;
        useAIPredictions = true;
        slippageTolerance = 0.005;
      }
    );
    
    // Convert main route to legacy format
    let mainRoute = convertAdvancedToLegacyRoute(routeResult.bestRoute);
    
    // Convert alternative routes
    let alternativeRoutes = Array.map<AdvancedMultiHopRouting.MultiHopRoute, LegacyRoute>(
      routeResult.alternatives,
      convertAdvancedToLegacyRoute
    );
    
    return {
      route = mainRoute;
      confidence = prediction.confidence;
      alternativeRoutes = alternativeRoutes;
    };
  };
  
  // Get routing stats
  public func getRoutingStats() : async {
    advancedRoutingEnabled : Bool;
    averageExecutionTime : Int;
    successRate : Float;
    routeCount : Nat;
    averageHopCount : Float;
    crossChainPercentage : Float;
  } {
    // In a real implementation, these values would be calculated from actual stats
    return {
      advancedRoutingEnabled = true;
      averageExecutionTime = 120;  // milliseconds
      successRate = 0.95;  // 95%
      routeCount = 1000;
      averageHopCount = 2.3;
      crossChainPercentage = 0.15;  // 15%
    };
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  private func calculateWithAdvancedRouting(
    fromToken : Principal,
    toToken : Principal,
    amount : Nat,
    config : RoutingAdapterConfig
  ) : async LegacyRoute {
    // Calculate liquidity threshold based on config
    let liquidityThreshold = if (config.useDynamicParams) {
      let thresholdText = await DynamicParams.getOptimalParameterValue("liquidityThreshold", Nat.toText(amount / 10));
      switch (Nat.fromText(thresholdText)) {
        case (?threshold) { threshold };
        case (null) { amount / 10 };
      }
    } else {
      amount / 10
    };
    
    // Calculate route with Nexus routing
    let routeResult = await NexusRouting.calculateNexusRoute(
      fromToken,
      toToken,
      amount,
      liquidityThreshold,
      Principal.toText(fromToken) // Use fromToken as nexus canister reference
    );
    
    // Convert to legacy format
    return convertAdvancedToLegacyRoute(routeResult);
  };
  
  // Calculate route with legacy routing system
  private func calculateWithLegacyRouting(
    fromToken : Principal,
    toToken : Principal,
    amount : Nat
  ) : async LegacyRoute {
    // This is a placeholder that would call the legacy routing system
    // In a real implementation, this would integrate with the existing system
    
    // Create a simple placeholder route
    return {
      path = [Principal.toText(fromToken), Principal.toText(toToken)];
      expectedOutput = amount * 98 / 100;  // 2% slippage
      totalFees = amount * 3 / 1000;  // 0.3% fee
      executionTime = 5000;  // 5 seconds
      routeType = "direct";
      poolAddresses = ["pool:" # Principal.toText(fromToken) # "_" # Principal.toText(toToken)];
      bridgeInfo = null;
    };
  };
  
  // Find bridge hop in route if present
  private func findBridgeHop(hops : [AdvancedMultiHopRouting.RouteHop]) : ?AdvancedMultiHopRouting.RouteHop {
    for (hop in hops.vals()) {
      if (Text.startsWith(Principal.toText(hop.fromToken), #text("bridge:"))) {
        return ?hop;
      };
    };
    return null;
  };
  
  // Extract chain identifier from token symbol
  private func extractChainFromToken(tokenSymbol : Text) : Text {
    let parts = Text.split(tokenSymbol, #char(':'));
    let partsArray = Iter.toArray(parts);
    if (partsArray.size() > 0) {
      return partsArray[0];
    };
    
    // For true "any token, any chain" design - detect from Principal format
    // Check for Chain Key token patterns (IC-native)
    if (Text.startsWith(tokenSymbol, #text("ck"))) {
      return "ICP"; // Chain Key tokens are IC-native
    };
    
    // Check for known token patterns to determine likely chain
    if (Text.contains(tokenSymbol, #text("0x")) or Text.size(tokenSymbol) == 42) {
      return "ETH"; // Ethereum address format
    };
    
    // Default to ICP for unknown tokens (Chain Key ecosystem fallback)
    return "ICP"; // Revolutionary DEX built on Internet Computer
  };
};
