// Nexus Integration for Advanced Multi-Hop Routing
// Connects the nexus-routing-helpers with the advanced multi-hop routing

import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Text "mo:base/Text";
import Debug "mo:base/Debug";
import Array "mo:base/Array";
import Option "mo:base/Option";
import Principal "mo:base/Principal";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Buffer "mo:base/Buffer";

// Import required modules
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing";
import RoutingIntegration "./advanced-routing-integration";
import AIPrediction "../ai_canister/route_prediction";
import DynamicParams "../ai_canister/dynamic_parameter_adjustment";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  public type NexusRouteConfig = {
    maxHops: Nat;
    timeoutMs: Nat;
    includeCrossChain: Bool;
    optimizeFor: {
      #priceImpact;
      #executionSpeed;
      #gasCost;
      #reliability;
      #balanced;
    };
    useAIPredictions: Bool;
    slippageTolerance: Float;
  };
  
  public type NexusRouteResult = {
    routes: [AdvancedMultiHopRouting.MultiHopRoute];
    bestRoute: AdvancedMultiHopRouting.MultiHopRoute;
    alternatives: [AdvancedMultiHopRouting.MultiHopRoute];
    summary: RoutingIntegration.RouteSummary;
    timestamp: Int;
    executionTimeMs: Int;
  };
  
  public type RouteCache = {
    var lastUpdated: Int;
    var routes: HashMap.HashMap<Text, NexusRouteResult>;
  };
  
  // ============================================================================
  // MODULE STATE
  // ============================================================================
  
  // Cache for recent route calculations (to avoid recalculating within short timeframes)
  private let routeCache : RouteCache = {
    var lastUpdated = Time.now();
    var routes = HashMap.HashMap<Text, NexusRouteResult>(10, Text.equal, Text.hash);
  };
  
  // Default route configuration
  private let defaultConfig : NexusRouteConfig = {
    maxHops = 3;
    timeoutMs = 5000;
    includeCrossChain = true;
    optimizeFor = #balanced;
    useAIPredictions = true;
    slippageTolerance = 0.005;  // 0.5%
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Calculate optimal Nexus route with advanced multi-hop routing
  public func calculateNexusRoute(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    config: ?NexusRouteConfig
  ) : async NexusRouteResult {
    let startTime = Time.now();
    
    // Use provided config or default
    let routeConfig = Option.get(config, defaultConfig);
    
    // Generate cache key
    let cacheKey = generateCacheKey(fromToken, toToken, amount, routeConfig);
    
    // Check cache first (if not stale)
    switch (routeCache.routes.get(cacheKey)) {
      case (?cachedResult) {
        // If cache is fresh (less than 30 seconds old), return it
        if (Time.now() - cachedResult.timestamp < 30_000_000_000) {
          return cachedResult;
        };
      };
      case (null) {};
    };
    
    // Convert optimization preference to RoutePriority
    let priority = convertToRoutePriority(routeConfig.optimizeFor);
    
    // Apply dynamic parameter adjustments if AI predictions are enabled
    let adjustedMaxHops = if (routeConfig.useAIPredictions) {
      await DynamicParams.getOptimalParameterValue("maxHops", Nat.toText(routeConfig.maxHops));
    } else {
      routeConfig.maxHops;
    };
    
    // Find optimal route
    let routeResult = await RoutingIntegration.findOptimalRoute(
      fromToken,
      toToken,
      amount,
      adjustedMaxHops,
      priority
    );
    
    // If AI predictions are enabled, get alternative routes
    let alternativeRoutes = if (routeConfig.useAIPredictions) {
      await getAlternativeRoutes(fromToken, toToken, amount, adjustedMaxHops, priority);
    } else {
      [];
    };
    
    // Calculate execution time
    let executionTimeMs = (Time.now() - startTime) / 1_000_000;
    
    // Create result
    let result : NexusRouteResult = {
      routes = [routeResult.route];
      bestRoute = routeResult.route;
      alternatives = alternativeRoutes;
      summary = routeResult.summary;
      timestamp = Time.now();
      executionTimeMs = executionTimeMs;
    };
    
    // Update cache
    routeCache.routes.put(cacheKey, result);
    routeCache.lastUpdated := Time.now();
    
    return result;
  };
  
  // Convert a standard route to advanced multi-hop route
  public func enhanceStandardRoute(
    standardRoute: {
      path: [Text];
      expectedOutput: Nat;
    },
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async AdvancedMultiHopRouting.MultiHopRoute {
    // Create parameters for advanced routing
    let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
      fromToken = Principal.toText(fromToken);
      toToken = Principal.toText(toToken);
      amount = Float.fromInt(amount);
      maxHops = standardRoute.path.size();
      timeout = 5000.0;
      prioritizeFactor = #balanced;
      includeCrossChain = true;
    };
    
    // Get advanced route
    let advancedRoute = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
    
    // If the paths don't match exactly, enhance the route with AI predictions
    if (not pathsMatch(standardRoute.path, advancedRoute)) {
      return await enhanceWithAI(standardRoute, fromToken, toToken, amount);
    };
    
    return advancedRoute;
  };
  
  // Get routing prediction with AI analysis
  public func getAIRoutePrediction(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async {
    prediction: Text;
    confidence: Float;
    suggestedRoute: ?AdvancedMultiHopRouting.MultiHopRoute;
  } {
    let prediction = await AIPrediction.predictOptimalRoute(
      Principal.toText(fromToken), 
      Principal.toText(toToken), 
      Float.fromInt(amount)
    );
    
    // If confidence is high enough, get suggested route
    var suggestedRoute : ?AdvancedMultiHopRouting.MultiHopRoute = null;
    
    if (prediction.confidence > 0.8) {
      let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
        fromToken = Principal.toText(fromToken);
        toToken = Principal.toText(toToken);
        amount = Float.fromInt(amount);
        maxHops = 3;
        timeout = 5000.0;
        prioritizeFactor = #balanced;
        includeCrossChain = true;
      };
      
      let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
      suggestedRoute := ?route;
    };
    
    return {
      prediction = prediction.description;
      confidence = prediction.confidence;
      suggestedRoute = suggestedRoute;
    };
  };
  
  // Clear the route cache
  public func clearRouteCache() : () {
    routeCache.routes := HashMap.HashMap<Text, NexusRouteResult>(10, Text.equal, Text.hash);
    routeCache.lastUpdated := Time.now();
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Generate cache key for route calculation
  private func generateCacheKey(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    config: NexusRouteConfig
  ) : Text {
    let priorityText = priorityToText(config.optimizeFor);
    
    return Principal.toText(fromToken) # "_" # 
           Principal.toText(toToken) # "_" # 
           Nat.toText(amount) # "_" # 
           Nat.toText(config.maxHops) # "_" # 
           priorityText # "_" # 
           (if (config.includeCrossChain) "cross" else "single") # "_" #
           (if (config.useAIPredictions) "ai" else "noai");
  };
  
  // Convert optimization preference to text for cache key
  private func priorityToText(priority: {
    #priceImpact;
    #executionSpeed;
    #gasCost;
    #reliability;
    #balanced;
  }) : Text {
    switch (priority) {
      case (#priceImpact) { "price" };
      case (#executionSpeed) { "speed" };
      case (#gasCost) { "gas" };
      case (#reliability) { "reliability" };
      case (#balanced) { "balanced" };
    };
  };
  
  // Convert optimization preference to RoutePriority
  private func convertToRoutePriority(priority: {
    #priceImpact;
    #executionSpeed;
    #gasCost;
    #reliability;
    #balanced;
  }) : AdvancedMultiHopRouting.RoutePriority {
    switch (priority) {
      case (#priceImpact) { #minPriceImpact };
      case (#executionSpeed) { #minTime };
      case (#gasCost) { #minGasCost };
      case (#reliability) { #maxReliability };
      case (#balanced) { #balanced };
    };
  };
  
  // Get alternative routes
  private func getAlternativeRoutes(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    maxHops: Nat,
    priority: AdvancedMultiHopRouting.RoutePriority
  ) : async [AdvancedMultiHopRouting.MultiHopRoute] {
    // Try different priorities to get alternative routes
    let altPriorities : [AdvancedMultiHopRouting.RoutePriority] = [
      #minPriceImpact,
      #minTime,
      #minGasCost,
      #maxReliability
    ];
    
    // Filter out the current priority
    let filteredPriorities = Array.filter<AdvancedMultiHopRouting.RoutePriority>(
      altPriorities,
      func(p) { p != priority }
    );
    
    // Get routes for each alternative priority
    let altRoutes = Buffer.Buffer<AdvancedMultiHopRouting.MultiHopRoute>(3);
    
    for (altPriority in filteredPriorities.vals()) {
      let routeResult = await RoutingIntegration.findOptimalRoute(
        fromToken,
        toToken,
        amount,
        maxHops,
        altPriority
      );
      
      altRoutes.add(routeResult.route);
    };
    
    return Buffer.toArray(altRoutes);
  };
  
  // Check if paths match
  private func pathsMatch(
    path1: [Text],
    route: AdvancedMultiHopRouting.MultiHopRoute
  ) : Bool {
    // Extract path from route
    let path2 = extractPathFromRoute(route);
    
    // Compare paths
    if (path1.size() != path2.size()) {
      return false;
    };
    
    for (i in Nat.range(0, path1.size() - 1)) {
      if (i >= path2.size() or path1[i] != path2[i]) {
        return false;
      };
    };
    
    return true;
  };
  
  // Extract path from route
  private func extractPathFromRoute(route: AdvancedMultiHopRouting.MultiHopRoute) : [Text] {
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
  
  // Enhance standard route with AI prediction
  private func enhanceWithAI(
    standardRoute: {
      path: [Text];
      expectedOutput: Nat;
    },
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async AdvancedMultiHopRouting.MultiHopRoute {
    // Construct a multi-hop route from standard route
    let hops = Buffer.Buffer<AdvancedMultiHopRouting.RoutingHop>(standardRoute.path.size() - 1);
    
    for (i in Nat.range(0, standardRoute.path.size() - 2)) {
      let fromTokenSymbol = standardRoute.path[i];
      let toTokenSymbol = standardRoute.path[i + 1];
      
      // Get pool address (use a placeholder if not available)
      let poolAddress = await getPoolAddressForTokens(fromTokenSymbol, toTokenSymbol);
      
      // Use AI to predict hop metrics
      let hopMetrics = await AIPrediction.predictHopMetrics(
        fromTokenSymbol,
        toTokenSymbol,
        Float.fromInt(amount) / Float.fromInt(standardRoute.path.size() - 1)
      );
      
      // Create hop
      let hop : AdvancedMultiHopRouting.RoutingHop = {
        fromToken = fromTokenSymbol;
        toToken = toTokenSymbol;
        poolAddress = poolAddress;
        outputAmount = hopMetrics.expectedOutput;
        fee = hopMetrics.fee;
        executionTime = hopMetrics.executionTime;
        priceImpact = hopMetrics.priceImpact;
      };
      
      hops.add(hop);
    };
    
    // Calculate totals
    var totalOutput : Float = Float.fromInt(standardRoute.expectedOutput);
    var totalFee : Float = 0;
    var totalExecutionTime : Float = 0;
    var totalPriceImpact : Float = 0;
    
    for (hop in hops.vals()) {
      totalFee += hop.fee;
      totalExecutionTime += hop.executionTime;
      totalPriceImpact += hop.priceImpact;
    };
    
    // Create multi-hop route
    return {
      hops = Buffer.toArray(hops);
      totalOutput = totalOutput;
      totalFee = totalFee;
      totalExecutionTime = totalExecutionTime;
      totalPriceImpact = totalPriceImpact;
      successProbability = 0.95;  // Default success probability
    };
  };
  
  // Get pool address for token pair
  private func getPoolAddressForTokens(
    fromToken: Text,
    toToken: Text
  ) : async Text {
    // TODO: Implement actual pool address lookup
    // For now, return a placeholder
    return "pool:" # fromToken # "_" # toToken;
  };
};
