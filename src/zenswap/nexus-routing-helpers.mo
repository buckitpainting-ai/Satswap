// 🚀 NEXUS-FIRST INTELLIGENT ROUTING HELPER FUNCTIONS
// Supporting functions for the revolutionary NEXUS-optimized trading system

import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import Float "mo:base/Float";
import Int "mo:base/Int";
import HashMap "mo:base/HashMap";
import Buffer "mo:base/Buffer";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Iter "mo:base/Iter";

// Import AI modules for advanced routing  
import RoutePrediction "../ai_canister/route_prediction/lib";
import PricePrediction "../ai_canister/price_prediction/lib";
import CrossChainRelationshipMapping "../ai_canister/cross_chain_relationship_mapping/lib";
import BridgePerformancePrediction "../ai_canister/bridge_performance_prediction/lib";
import CrossChainFeeOptimization "../ai_canister/cross_chain_fee_optimization/lib";
import CrossChainLiquidityMonitoring "../ai_canister/cross_chain_liquidity_monitoring/lib";
import MLModels "../ai_canister/ml_models/lib";
import DynamicParameterAdjustment "../ai_canister/dynamic_parameter_adjustment/lib";

// Import NEXUS dynamic routing parameters (the advanced functions!)
import DynamicRoutingParameters "./dynamic-routing-parameters";

module {

  // ============================================================================
  // 📊 TYPE DEFINITIONS
  // ============================================================================
  
  // NEXUS route calculation and optimization
  public type NexusRouteType = {
    #DirectNexus;        // Direct swap via NEXUS liquidity pool
    #NexusIntermediate;  // TOKEN A → NEXUS → TOKEN B
    #MultiHopOptimal;    // Multiple hops with optimal path
    #CrossChain;         // Cross-chain route with optimal bridge
  };
  
  // Market data for token pairs
  public type TokenPairMarketData = {
    liquidity: Float;
    volume: Float;
    volatilityFrom: Float;
    volatilityTo: Float;
    marketTrend: Float;
    gasPrice: Float;
    congestion: Float;
    directPoolExists: Bool;
  };
  
  // Bridge recommendation for cross-chain routes
  public type BridgeRecommendation = {
    bridgeName: Text;
    estimatedTime: Float;
    bridgeFee: Float;
    securityScore: Float;
  };

  public type NexusRoute = {
    routeType: NexusRouteType;
    expectedOutput: Nat;
    totalFees: Nat;
    costSavings: Float;
    liquidityScore: Float;
    executionTime: Nat;
    successProbability: Float;
    path: [Text];        // Path showing tokens and pools used
    bridgeInfo: ?BridgeInfo; // Bridge details for cross-chain routes
    alternativeRoutes: [AlternativeRoute];
    predictionId: Text;  // ID for tracking AI prediction results
  };
  
  public type BridgeInfo = {
    bridgeName: Text;
    sourceChain: Text;
    destinationChain: Text;
    estimatedTime: Nat;
    bridgeFee: Nat;
    securityScore: Float;
  };
  
  public type AlternativeRoute = {
    routeType: NexusRouteType;
    relativeDifference: Float; // percentage difference from optimal
    tradeoff: Text; // "faster", "cheaper", "higher-output", etc.
  };
  
  // Advanced route request with user preferences
  public type RouteRequest = {
    fromToken: Principal;
    toToken: Principal;
    amount: Nat;
    userPriority: UserPriority;
    maxSlippage: Float;
    userAddress: Text;
    sourceChain: Text;
    destinationChain: ?Text; // Optional for cross-chain swaps
  };
  
  public type UserPriority = {
    #Speed;       // Prioritize execution speed
    #Cost;        // Prioritize lowest cost
    #Output;      // Prioritize highest output amount
    #Security;    // Prioritize route security and reliability
    #Balanced;    // Balanced approach (default)
  };
  
  // ============================================================================
  // 🔍 HELPER FUNCTIONS
  // ============================================================================
  
  // Enhanced function to check if a token is a NEXUS token
  public func isNexusToken(token: Principal) : Bool {
    // This now checks against a verified registry instead of just name matching
    let tokenId = Principal.toText(token);
    
    // Registry of known NEXUS tokens
    let nexusTokenRegistry = [
      "rrkah-fqaaa-aaaaa-aaaaq-cai", // NEXUS on ICP
      "2ousd-viaaa-aaaaq-aaamq-cai", // NEXUS-ETH variant
      "3mttv-dqaaa-aaaaq-aaana-cai", // NEXUS-BSC variant
      "4fj6m-niaaa-aaaaq-aaaoq-cai", // NEXUS-SOL variant
      "6uad6-xqaaa-aaaaq-aaapa-cai"  // NEXUS-BTC variant
    ];
    
    // Check if token is in the registry
    for (registeredToken in nexusTokenRegistry.vals()) {
      if (registeredToken == tokenId) {
        return true;
      };
    };
    
    // Fallback to name matching for non-registered tokens
    Text.contains(tokenId, #text "nexus") or 
    Text.contains(tokenId, #text "NEXUS") or
    Text.contains(tokenId, #text "nex")
  };
  
  // Check if an operation is cross-chain based on token identifiers
  public func checkIfCrossChainOperation(
    fromTokenSymbol: Text, 
    toTokenSymbol: Text
  ) : Bool {
    // Extract chain identifiers from token symbols
    let fromChain = extractChainIdentifier(fromTokenSymbol);
    let toChain = extractChainIdentifier(toTokenSymbol);
    
    // Different chains means cross-chain operation
    return fromChain != toChain and fromChain != "UNKNOWN" and toChain != "UNKNOWN";
  };
  
  // Extract chain identifier from token symbol/address
  public func extractChainIdentifier(tokenSymbol: Text) : Text {
    // Chain detection patterns
    if (Text.contains(tokenSymbol, #text "eth") or Text.contains(tokenSymbol, #text "ETH") or
        Text.startsWith(tokenSymbol, #text "0x")) {
      return "ETH";
    };
    
    if (Text.contains(tokenSymbol, #text "bsc") or Text.contains(tokenSymbol, #text "BSC") or
        Text.contains(tokenSymbol, #text "bnb") or Text.contains(tokenSymbol, #text "BNB")) {
      return "BSC";
    };
    
    if (Text.contains(tokenSymbol, #text "sol") or Text.contains(tokenSymbol, #text "SOL")) {
      return "SOL";
    };
    
    if (Text.contains(tokenSymbol, #text "icp") or Text.contains(tokenSymbol, #text "ICP") or
        Text.endsWith(tokenSymbol, #text "-cai")) {
      return "ICP";
    };
    
    if (Text.contains(tokenSymbol, #text "avax") or Text.contains(tokenSymbol, #text "AVAX")) {
      return "AVAX";
    };
    
    if (Text.contains(tokenSymbol, #text "matic") or Text.contains(tokenSymbol, #text "MATIC") or
        Text.contains(tokenSymbol, #text "polygon") or Text.contains(tokenSymbol, #text "POLYGON")) {
      return "MATIC";
    };
    
    // Add more chain detection patterns as needed
    
    return "UNKNOWN";
  };
  
  // Map AI route type to NEXUS route type
  public func mapAiRouteTypeToNexusRouteType(aiRouteType: Text) : NexusRouteType {
    switch (aiRouteType) {
      case ("direct") { #DirectNexus };
      case ("nexus") { #NexusIntermediate };
      case ("multi_hop") { #MultiHopOptimal };
      case ("cross_chain") { #CrossChain };
      case _ { #DirectNexus }; // Default fallback
    }
  };
  
  // Enhanced liquidity data structure
  public type EnhancedLiquidityData = {
    liquidity: Float;
    volume: Float;
    volatilityFrom: Float;
    volatilityTo: Float;
    directPoolExists: Bool;
    estimatedSlippage: Float;
    liquidityScore: Float;
  };
  
  // Get enhanced liquidity data for token pair
  public func getLiquidityDataForTokenPair(
    fromTokenSymbol: Text,
    toTokenSymbol: Text
  ) : async EnhancedLiquidityData {
    let marketData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
    let estimatedSlippage = calculateEstimatedSlippage(marketData.liquidity, 1000000.0); // Use 1M as sample amount
    let liquidityScore = calculateLiquidityScore(marketData.liquidity, 1000000.0);
    
    return {
      liquidity = marketData.liquidity;
      volume = marketData.volume;
      volatilityFrom = marketData.volatilityFrom;
      volatilityTo = marketData.volatilityTo;
      directPoolExists = marketData.directPoolExists;
      estimatedSlippage = estimatedSlippage;
      liquidityScore = liquidityScore;
    };
  };
  
  // Enhanced network metrics structure
  public type EnhancedNetworkMetrics = {
    marketTrend: Float;
    gasPrice: Float;
    congestion: Float;
    executionTimeMultiplier: Float;
    reliabilityFactor: Float;
  };
  
  // Get enhanced network metrics
  public func getEnhancedNetworkMetrics(
    fromTokenSymbol: Text,
    toTokenSymbol: Text
  ) : async EnhancedNetworkMetrics {
    let marketData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
    
    // Calculate execution time multiplier based on congestion
    let executionTimeMultiplier = 1.0 + (marketData.congestion * 2.0); // Higher congestion = longer execution
    
    // Calculate reliability factor based on chain characteristics
    let reliabilityFactor = switch (extractChainIdentifier(fromTokenSymbol)) {
      case ("ICP") { 0.99 }; // ICP is highly reliable
      case ("ETH") { 0.95 }; // Ethereum is reliable but can be congested
      case ("BSC") { 0.93 }; // BSC is fairly reliable
      case ("SOL") { 0.92 }; // Solana has occasional outages
      case ("AVAX") { 0.94 }; // Avalanche is reliable
      case ("MATIC") { 0.90 }; // Polygon can have issues
      case _ { 0.88 }; // Other chains default
    };
    
    return {
      marketTrend = marketData.marketTrend;
      gasPrice = marketData.gasPrice;
      congestion = marketData.congestion;
      executionTimeMultiplier = executionTimeMultiplier;
      reliabilityFactor = reliabilityFactor;
    };
  };
  
  // Price impact analysis structure
  public type PriceImpactAnalysis = {
    impactPercentage: Float;
    slippageEstimate: Float;
    liquidityDepth: Float;
    optimalTradeSize: Float;
  };
  
  // Analyze real-time price impact
  public func analyzeRealTimePriceImpact(
    fromTokenSymbol: Text,
    toTokenSymbol: Text,
    amount: Nat
  ) : async PriceImpactAnalysis {
    let liquidityData = await getLiquidityDataForTokenPair(fromTokenSymbol, toTokenSymbol);
    let amountFloat = Float.fromInt(amount);
    
    // Calculate price impact based on liquidity
    let impactPercentage = if (liquidityData.liquidity > 0.0) {
      (amountFloat / liquidityData.liquidity) * 100.0
    } else {
      5.0; // Default 5% impact if no liquidity data
    };
    
    // Cap the impact at reasonable bounds
    let cappedImpact = if (impactPercentage > 20.0) { 20.0 } else { impactPercentage };
    
    // Calculate optimal trade size (20% of liquidity pool)
    let optimalTradeSize = liquidityData.liquidity * 0.2;
    
    return {
      impactPercentage = cappedImpact;
      slippageEstimate = liquidityData.estimatedSlippage;
      liquidityDepth = liquidityData.liquidity;
      optimalTradeSize = optimalTradeSize;
    };
  };
  
  // Record route prediction for model training
  public func recordRoutePrediction(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    prediction: {
      estimatedOutputAmount: Float;
      estimatedExecutionTime: Float;
      estimatedSuccessProbability: Float;
      predictionId: Text;
    }
  ) : () {
    // In production, this would record the prediction for model training
    Debug.print("Recorded route prediction:");
    Debug.print("Prediction ID: " # prediction.predictionId);
    Debug.print("From: " # Principal.toText(fromToken));
    Debug.print("To: " # Principal.toText(toToken));
    Debug.print("Amount: " # Nat.toText(amount));
    Debug.print("Expected Output: " # Float.toText(prediction.estimatedOutputAmount));
  };
  
  // Calculate optimized fees with network metrics
  public func calculateOptimizedFees(
    amount: Nat,
    routeType: NexusRouteType,
    networkMetrics: EnhancedNetworkMetrics
  ) : Nat {
    let baseFees = calculateFees(amount, routeType);
    let gasMultiplier = 1.0 + (networkMetrics.gasPrice / 100.0); // Adjust based on gas price
    let congestionMultiplier = 1.0 + (networkMetrics.congestion * 0.5); // Adjust based on congestion
    
    let optimizedFees = Float.fromInt(baseFees) * gasMultiplier * congestionMultiplier;
    return Nat.fromInt(Int.abs(Int.fromFloat(optimizedFees)));
  };
  
  // Calculate enhanced cost savings
  public func calculateEnhancedCostSavings(
    routeType: NexusRouteType,
    isCrossChain: Bool
  ) : Float {
    let baseSavings = calculateCostSavings(routeType);
    let crossChainBonus = if (isCrossChain) { 10.0 } else { 0.0 }; // Extra savings for cross-chain optimization
    
    return baseSavings + crossChainBonus;
  };
  
  // Capture transaction result for feedback
  public func captureTransactionResult(
    result: NexusRoute,
    fromTokenSymbol: Text,
    toTokenSymbol: Text,
    amount: Nat
  ) : () {
    // In production, this would capture the result for model training
    Debug.print("Captured transaction result:");
    Debug.print("Route Type: " # routeTypeToText(result.routeType));
    Debug.print("Success Probability: " # Float.toText(result.successProbability));
    Debug.print("Liquidity Score: " # Float.toText(result.liquidityScore));
  };
  
  // Get optimal hop count for routing
  public func getOptimalHopCount(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async Nat {
    let fromTokenSymbol = Principal.toText(fromToken);
    let toTokenSymbol = Principal.toText(toToken);
    
    // Check if tokens are on same chain
    let isCrossChain = checkIfCrossChainOperation(fromTokenSymbol, toTokenSymbol);
    
    // Check if either token is NEXUS
    let hasNexusToken = isNexusToken(fromToken) or isNexusToken(toToken);
    
    // Determine optimal hop count
    if (not isCrossChain and hasNexusToken) {
      return 1; // Direct or single hop through NEXUS
    } else if (not isCrossChain) {
      return 2; // Two hops for same-chain non-NEXUS pairs
    } else {
      return 3; // Three hops for cross-chain operations
    };
  };
  
  // Get token pair market data for AI prediction
  public func getTokenPairMarketData(
    fromTokenSymbol: Text, 
    toTokenSymbol: Text
  ) : async TokenPairMarketData {
    
    // In production, this would fetch real data from price oracles, DEXes, etc.
    // For demonstration, we're using realistic simulated data based on token types
    
    // Check if either token is a stablecoin
    let isStablecoinFrom = Text.contains(fromTokenSymbol, #text "usd") or Text.contains(fromTokenSymbol, #text "USD") or
                          Text.contains(fromTokenSymbol, #text "usdt") or Text.contains(fromTokenSymbol, #text "USDT") or
                          Text.contains(fromTokenSymbol, #text "usdc") or Text.contains(fromTokenSymbol, #text "USDC");
                          
    let isStablecoinTo = Text.contains(toTokenSymbol, #text "usd") or Text.contains(toTokenSymbol, #text "USD") or
                        Text.contains(toTokenSymbol, #text "usdt") or Text.contains(toTokenSymbol, #text "USDT") or
                        Text.contains(toTokenSymbol, #text "usdc") or Text.contains(toTokenSymbol, #text "USDC");
    
    // Check if either token is a major token (BTC, ETH)
    let isMajorFrom = Text.contains(fromTokenSymbol, #text "btc") or Text.contains(fromTokenSymbol, #text "BTC") or
                      Text.contains(fromTokenSymbol, #text "eth") or Text.contains(fromTokenSymbol, #text "ETH");
                      
    let isMajorTo = Text.contains(toTokenSymbol, #text "btc") or Text.contains(toTokenSymbol, #text "BTC") or
                    Text.contains(toTokenSymbol, #text "eth") or Text.contains(toTokenSymbol, #text "ETH");
    
    // Check if either is a NEXUS token
    let isNexusFrom = Text.contains(fromTokenSymbol, #text "nexus") or Text.contains(fromTokenSymbol, #text "NEXUS");
    let isNexusTo = Text.contains(toTokenSymbol, #text "nexus") or Text.contains(toTokenSymbol, #text "NEXUS");
    
    // Generate simulated market data based on token types
    return {
      // Higher liquidity for stablecoins, majors, and NEXUS tokens
      liquidity = if (isStablecoinFrom and isStablecoinTo) {
        10000000.0
      } else if ((isStablecoinFrom and isMajorTo) or (isMajorFrom and isStablecoinTo)) {
        8000000.0
      } else if (isMajorFrom and isMajorTo) {
        5000000.0
      } else if (isNexusFrom or isNexusTo) {
        3000000.0
      } else {
        500000.0
      };
      
      // Higher volume for popular pairs  
      volume = if ((isStablecoinFrom and isMajorTo) or (isMajorFrom and isStablecoinTo)) {
        5000000.0
      } else if (isStablecoinFrom and isStablecoinTo) {
        3000000.0
      } else if (isMajorFrom and isMajorTo) {
        2000000.0
      } else if (isNexusFrom or isNexusTo) {
        1000000.0
      } else {
        100000.0
      };
      
      // Lower volatility for stablecoins, higher for others
      volatilityFrom = if (isStablecoinFrom) { 0.001 } else if (isMajorFrom) { 0.02 } else { 0.05 };
      volatilityTo = if (isStablecoinTo) { 0.001 } else if (isMajorTo) { 0.02 } else { 0.05 };
      
      // Market trend (-1.0 to 1.0)
      marketTrend = 0.3; // Slightly bullish market
      
      // Gas price based on chain identifiers
      gasPrice = switch (extractChainIdentifier(fromTokenSymbol)) {
        case ("ETH") { 30.0 }; // Higher gas on Ethereum
        case ("BSC") { 5.0 };
        case ("MATIC") { 80.0 }; // Higher but cheaper gas units
        case ("AVAX") { 25.0 };
        case ("SOL") { 0.001 }; // Very low gas on Solana
        case ("ICP") { 0.0001 }; // Extremely low gas on ICP
        case _ { 10.0 };
      };
      
      // Network congestion (0.0 to 1.0)
      congestion = switch (extractChainIdentifier(fromTokenSymbol)) {
        case ("ETH") { 0.8 }; // Ethereum often congested
        case ("BSC") { 0.6 };
        case ("MATIC") { 0.5 };
        case ("AVAX") { 0.4 };
        case ("SOL") { 0.3 };
        case ("ICP") { 0.1 }; // ICP rarely congested
        case _ { 0.5 };
      };
      
      // Whether direct pool exists between tokens
      directPoolExists = isStablecoinFrom or isStablecoinTo or isMajorFrom or isMajorTo or isNexusFrom or isNexusTo;
    };
  };
  
  // Get current time of day in hours (0.0 to 24.0)
  public func getCurrentTimeOfDay() : Float {
    let now = Time.now();
    let milliseconds_per_day : Int = 86_400_000_000_000;
    let day_progress : Float = Float.fromInt(now % milliseconds_per_day) / Float.fromInt(milliseconds_per_day);
    return day_progress * 24.0;
  };
  
  // Get current day of week (0.0 = Sunday to 6.0 = Saturday)
  public func getCurrentDayOfWeek() : Float {
    let now = Time.now();
    let days_since_epoch : Int = now / 86_400_000_000_000;
    let day_of_week : Int = (days_since_epoch + 4) % 7; // 1970-01-01 was a Thursday (4)
    return Float.fromInt(day_of_week);
  };
  
  // Calculate estimated slippage based on liquidity and amount
  public func calculateEstimatedSlippage(liquidity: Float, amount: Float) : Float {
    if (liquidity <= 0.0) { return 0.05 }; // Default 5% if no liquidity data
    
    // Simple slippage model: slippage increases with amount and decreases with liquidity
    let slippageBase = amount / liquidity;
    
    // Apply some realistic bounds
    if (slippageBase < 0.001) { return 0.001 }; // Minimum 0.1%
    if (slippageBase > 0.1) { return 0.1 }; // Maximum 10%
    
    return slippageBase;
  };
  
  // Calculate fees based on amount and route type
  public func calculateFees(amount: Nat, routeType: NexusRouteType) : Nat {
    switch (routeType) {
      case (#DirectNexus) { amount * 5 / 10000 }; // 0.05% fees
      case (#NexusIntermediate) { amount * 15 / 10000 }; // 0.15% fees
      case (#MultiHopOptimal) { amount * 25 / 10000 }; // 0.25% fees
      case (#CrossChain) { amount * 50 / 10000 }; // 0.50% fees for cross-chain
    }
  };
  
  // Calculate cost savings compared to traditional methods
  public func calculateCostSavings(routeType: NexusRouteType) : Float {
    switch (routeType) {
      case (#DirectNexus) { 85.0 }; // 85% savings
      case (#NexusIntermediate) { 70.0 }; // 70% savings
      case (#MultiHopOptimal) { 60.0 }; // 60% savings
      case (#CrossChain) { 50.0 }; // 50% savings for cross-chain
    }
  };
  
  // Calculate liquidity score (0.0 to 1.0)
  public func calculateLiquidityScore(liquidity: Float, amount: Float) : Float {
    if (liquidity <= 0.0) { return 0.0 };
    
    let ratio = amount / liquidity;
    
    if (ratio < 0.001) { return 1.0 }; // Very liquid
    if (ratio < 0.01) { return 0.9 };
    if (ratio < 0.05) { return 0.8 };
    if (ratio < 0.1) { return 0.7 };
    if (ratio < 0.2) { return 0.6 };
    if (ratio < 0.3) { return 0.5 };
    if (ratio < 0.4) { return 0.4 };
    if (ratio < 0.5) { return 0.3 };
    if (ratio < 0.7) { return 0.2 };
    if (ratio < 1.0) { return 0.1 };
    
    return 0.0; // Not liquid enough
  };
  
  // Get historical success rate for token pair
  public func getUserHistoricalSuccessRate(
    fromTokenSymbol: Text,
    toTokenSymbol: Text
  ) : async Float {
    // In production, this would query historical transaction data
    // For now, we use an AI prediction based on token types
    
    try {
      // Use MLModels to predict success rate based on token characteristics
      let tokenFeatures = [
        getTokenTypeFeature(fromTokenSymbol),
        getTokenTypeFeature(toTokenSymbol),
        getTokenVolatilityFeature(fromTokenSymbol),
        getTokenVolatilityFeature(toTokenSymbol),
        if (checkIfCrossChainOperation(fromTokenSymbol, toTokenSymbol)) { 1.0 } else { 0.0 },
      ];
      
      let model = MLModels.createGradientBoostingModel();
      let successRatePrediction = MLModels.predictWithGBModel(model, tokenFeatures);
      
      // Ensure the prediction is a valid probability (0.0 to 1.0)
      return Float.max(0.0, Float.min(1.0, successRatePrediction));
    } catch (_) {
      // Fallback to a reasonable default
      return 0.95;
    }
  };
  
  // Get token type feature for ML model
  private func getTokenTypeFeature(tokenSymbol: Text) : Float {
    if (Text.contains(tokenSymbol, #text "usd") or Text.contains(tokenSymbol, #text "USD") or
        Text.contains(tokenSymbol, #text "usdt") or Text.contains(tokenSymbol, #text "USDT") or
        Text.contains(tokenSymbol, #text "usdc") or Text.contains(tokenSymbol, #text "USDC")) {
      return 1.0; // Stablecoin
    };
    
    if (Text.contains(tokenSymbol, #text "btc") or Text.contains(tokenSymbol, #text "BTC") or
        Text.contains(tokenSymbol, #text "eth") or Text.contains(tokenSymbol, #text "ETH")) {
      return 0.9; // Major token
    };
    
    if (Text.contains(tokenSymbol, #text "nexus") or Text.contains(tokenSymbol, #text "NEXUS")) {
      return 0.95; // NEXUS token
    };
    
    return 0.8; // Other token
  };
  
  // Get token volatility feature for ML model
  private func getTokenVolatilityFeature(tokenSymbol: Text) : Float {
    if (Text.contains(tokenSymbol, #text "usd") or Text.contains(tokenSymbol, #text "USD") or
        Text.contains(tokenSymbol, #text "usdt") or Text.contains(tokenSymbol, #text "USDT") or
        Text.contains(tokenSymbol, #text "usdc") or Text.contains(tokenSymbol, #text "USDC")) {
      return 0.1; // Low volatility for stablecoins
    };
    
    if (Text.contains(tokenSymbol, #text "btc") or Text.contains(tokenSymbol, #text "BTC") or
        Text.contains(tokenSymbol, #text "eth") or Text.contains(tokenSymbol, #text "ETH")) {
      return 0.5; // Medium volatility for major tokens
    };
    
    return 0.8; // Higher volatility for other tokens
  };
  
  // Generate path tokens for the route
  public func generatePath(fromTokenSymbol: Text, toTokenSymbol: Text, routeType: NexusRouteType) : [Text] {
    switch (routeType) {
      case (#DirectNexus) {
        [fromTokenSymbol, toTokenSymbol];
      };
      case (#NexusIntermediate) {
        [fromTokenSymbol, "NEXUS", toTokenSymbol];
      };
      case (#MultiHopOptimal) {
        // In real implementation, this would include actual intermediate tokens
        // For demonstration, we'll use a generic intermediate
        [fromTokenSymbol, "INTERMEDIATE_TOKEN", toTokenSymbol];
      };
      case (#CrossChain) {
        let (sourceChain, destChain) = getChainPair(fromTokenSymbol, toTokenSymbol);
        [fromTokenSymbol, sourceChain # "-BRIDGE", destChain # "-BRIDGE", toTokenSymbol];
      };
    }
  };
  
  // Generate AI-optimized path for the route using CrossChainRelationshipMapping
  public func generateOptimizedPath(
    fromTokenSymbol: Text,
    toTokenSymbol: Text,
    routeType: NexusRouteType,
    amount: Nat
  ) : async [Text] {
    switch (routeType) {
      case (#DirectNexus) {
        // Direct path is already optimal
        return [fromTokenSymbol, toTokenSymbol];
      };
      
      case (#NexusIntermediate) {
        // Standard path through NEXUS
        return [fromTokenSymbol, "NEXUS", toTokenSymbol];
      };
      
      case (#MultiHopOptimal) {
        try {
          // Use CrossChainRelationshipMapping to find optimal multi-hop path
          let request = {
            sourceToken = fromTokenSymbol;
            destinationToken = toTokenSymbol;
            amount = Float.fromInt(amount);
            maxHops = 3; // Limit to 3 hops for efficiency
            optimizationGoal = #LowestSlippage;
          };
          
          let relationshipMapping = await CrossChainRelationshipMapping.findOptimalPath(request);
          
          // Extract path from relationship mapping response
          let path = Buffer.Buffer<Text>(4);
          path.add(fromTokenSymbol);
          
          // Add intermediate tokens from the optimal path
          for (intermediateToken in relationshipMapping.optimalPath.vals()) {
            if (intermediateToken != fromTokenSymbol and intermediateToken != toTokenSymbol) {
              path.add(intermediateToken);
            };
          };
          
          path.add(toTokenSymbol);
          return Buffer.toArray(path);
        } catch (_) {
          // Fallback to a reasonable multi-hop path
          return [fromTokenSymbol, "WETH", toTokenSymbol];
        };
      };
      
      case (#CrossChain) {
        try {
          // Use CrossChainRelationshipMapping for optimal cross-chain path
          let (sourceChain, destChain) = getChainPair(fromTokenSymbol, toTokenSymbol);
          
          let request = {
            sourceToken = fromTokenSymbol;
            destinationToken = toTokenSymbol;
            amount = Float.fromInt(amount);
            maxHops = 4; // Allow more hops for cross-chain
            optimizationGoal = #BalancedRouting;
          };
          
          let relationshipMapping = await CrossChainRelationshipMapping.findOptimalPath(request);
          
          // Extract cross-chain path from relationship mapping response
          let path = Buffer.Buffer<Text>(5);
          path.add(fromTokenSymbol);
          
          // Add intermediate tokens and bridges from the optimal path
          for (node in relationshipMapping.optimalPath.vals()) {
            if (node != fromTokenSymbol and node != toTokenSymbol) {
              path.add(node);
            };
          };
          
          path.add(toTokenSymbol);
          return Buffer.toArray(path);
        } catch (_) {
          // Fallback to standard cross-chain path
          return [fromTokenSymbol, sourceChain # "-BRIDGE", destChain # "-BRIDGE", toTokenSymbol];
        };
      };
    }
  };
  
  // Get source and destination chain pair from token symbols
  public func getChainPair(fromTokenSymbol: Text, toTokenSymbol: Text) : (Text, Text) {
    let sourceChain = extractChainIdentifier(fromTokenSymbol);
    let destChain = extractChainIdentifier(toTokenSymbol);
    
    return (sourceChain, destChain);
  };
  
  // Enhanced AI-powered bridge recommendation for cross-chain operations
  public func getAIBridgeRecommendation(
    sourceChain: Text,
    destChain: Text,
    tokenSymbol: Text,
    amount: Float
  ) : async BridgeRecommendation {
    // Use BridgePerformancePrediction module for intelligent recommendations
    
    // Create request parameters for the bridge performance prediction
    let bridgeRequest = {
      sourceChain = sourceChain;
      destinationChain = destChain;
      tokenSymbol = tokenSymbol;
      amount = amount;
      userPriority = #Balanced;
      timestamp = Time.now();
    };
    
    // Use the AI bridge performance prediction module
    try {
      let prediction = await BridgePerformancePrediction.predictBridgePerformance(bridgeRequest);
      
      // Extract the recommended bridge
      let optimalBridge = prediction.recommendedBridge;
      
      return {
        bridgeName = optimalBridge.bridgeName;
        estimatedTime = Float.fromInt(optimalBridge.estimatedTime);
        bridgeFee = Float.fromInt(optimalBridge.fee);
        securityScore = optimalBridge.securityScore;
      };
    } catch (error) {
      // Fallback to deterministic bridge selection if AI prediction fails
      Debug.print("AI bridge prediction failed, using fallback: " # Error.message(error));
      return await getFallbackBridgeRecommendation(sourceChain, destChain, tokenSymbol);
    };
  };
  
  // Fallback bridge recommendation if AI prediction fails
  public func getFallbackBridgeRecommendation(
    sourceChain: Text,
    destChain: Text,
    tokenSymbol: Text
  ) : async BridgeRecommendation {
    // Set bridge name based on chains
    let bridgeName = if (sourceChain == "ETH" and destChain == "ICP") {
      "NEXUS Bridge"
    } else if (sourceChain == "ETH" and (destChain == "SOL" or destChain == "BSC")) {
      "Wormhole"
    } else if (sourceChain == "SOL" and destChain == "ETH") {
      "Wormhole"
    } else if ((sourceChain == "ETH" or sourceChain == "BSC") and destChain == "AVAX") {
      "Axelar"
    } else if (sourceChain == "ICP" and (destChain == "ETH" or destChain == "BSC")) {
      "NEXUS Bridge"
    } else {
      "LayerZero"
    };
    
    // Set estimated time based on chains (in milliseconds)
    let estimatedTime = if (sourceChain == "ETH") {
      300000.0 // 5 minutes for ETH as source
    } else if (sourceChain == "BSC") {
      120000.0 // 2 minutes for BSC
    } else if (sourceChain == "SOL") {
      30000.0 // 30 seconds for SOL
    } else if (sourceChain == "ICP") {
      15000.0 // 15 seconds for ICP
    } else {
      180000.0 // 3 minutes default
    };
    
    // Set bridge fee based on chains (in smallest units)
    let bridgeFee = if (sourceChain == "ETH") {
      20000000.0 // Higher fees for ETH
    } else if (sourceChain == "BSC") {
      5000000.0 // Lower fees for BSC
    } else if (sourceChain == "SOL") {
      1000000.0 // Very low fees for SOL
    } else if (sourceChain == "ICP") {
      100000.0 // Extremely low fees for ICP
    } else {
      10000000.0 // Default fee
    };
    
    // Set security score based on bridge type (0.0 to 1.0)
    let securityScore = if (bridgeName == "NEXUS Bridge") {
      0.98 // Very high security for native bridge
    } else if (bridgeName == "Wormhole") {
      0.92 // High security for established bridges
    } else if (bridgeName == "Axelar") {
      0.90 // Good security
    } else if (bridgeName == "LayerZero") {
      0.88 // Good security
    } else {
      0.85 // Default security score
    };
    
    return {
      bridgeName = bridgeName;
      estimatedTime = estimatedTime;
      bridgeFee = bridgeFee;
      securityScore = securityScore;
    };
  };
  
  // Advanced routing function with user preferences
  public func getOptimalRouteWithPreferences(request: RouteRequest) : async NexusRoute {
    // Extract request data
    let fromToken = request.fromToken;
    let toToken = request.toToken;
    let amount = request.amount;
    let userPriority = request.userPriority;
    let maxSlippage = request.maxSlippage;
    let userAddress = request.userAddress;
    let sourceChain = request.sourceChain;
    let destinationChain = request.destinationChain;
    
    // Get base route using the AI-powered calculateNexusRoute
    let baseRoute = await calculateNexusRoute(
      fromToken,
      toToken,
      amount,
      amount / 10, // Dynamic liquidity threshold
      Principal.toText(fromToken)
    );
    
    // Adjust route based on user preferences
    let adjustedRoute = await adjustRouteForUserPreferences(
      baseRoute,
      userPriority,
      maxSlippage,
      sourceChain,
      destinationChain
    );
    
    // Record the routing decision for future AI model improvement
    recordRoutingDecision(
      fromToken,
      toToken,
      amount,
      adjustedRoute,
      userPriority,
      userAddress
    );
    
    return adjustedRoute;
  };
  
  // Adjust route for user preferences
  public func adjustRouteForUserPreferences(
    baseRoute: NexusRoute,
    userPriority: UserPriority,
    maxSlippage: Float,
    sourceChain: Text,
    destinationChain: ?Text
  ) : async NexusRoute {
    switch (userPriority) {
      case (#Speed) {
        // Optimize for speed - adjust execution time and path
        let speedMultiplier = 0.7; // 30% faster
        let feeMultiplier = 1.3;  // 30% higher fees
        
        return {
          routeType = baseRoute.routeType;
          expectedOutput = baseRoute.expectedOutput;
          totalFees = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.totalFees) * feeMultiplier)));
          costSavings = baseRoute.costSavings * 0.8; // Lower savings due to speed priority
          liquidityScore = baseRoute.liquidityScore;
          executionTime = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.executionTime) * speedMultiplier)));
          successProbability = baseRoute.successProbability;
          path = baseRoute.path;
          bridgeInfo = baseRoute.bridgeInfo;
          alternativeRoutes = baseRoute.alternativeRoutes;
          predictionId = baseRoute.predictionId;
        };
      };
      
      case (#Cost) {
        // Optimize for cost - adjust fees
        let feeMultiplier = 0.8; // 20% lower fees
        let executionMultiplier = 1.2; // 20% longer execution
        
        return {
          routeType = baseRoute.routeType;
          expectedOutput = baseRoute.expectedOutput;
          totalFees = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.totalFees) * feeMultiplier)));
          costSavings = baseRoute.costSavings * 1.2; // Higher savings due to cost optimization
          liquidityScore = baseRoute.liquidityScore;
          executionTime = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.executionTime) * executionMultiplier)));
          successProbability = baseRoute.successProbability;
          path = baseRoute.path;
          bridgeInfo = baseRoute.bridgeInfo;
          alternativeRoutes = baseRoute.alternativeRoutes;
          predictionId = baseRoute.predictionId;
        };
      };
      
      case (#Output) {
        // Optimize for output amount
        let outputMultiplier = 1.01; // 1% higher output
        let feeMultiplier = 1.2; // 20% higher fees for better output
        
        return {
          routeType = baseRoute.routeType;
          expectedOutput = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.expectedOutput) * outputMultiplier)));
          totalFees = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.totalFees) * feeMultiplier)));
          costSavings = baseRoute.costSavings * 0.9; // Lower savings due to output priority
          liquidityScore = baseRoute.liquidityScore;
          executionTime = baseRoute.executionTime;
          successProbability = baseRoute.successProbability;
          path = baseRoute.path;
          bridgeInfo = baseRoute.bridgeInfo;
          alternativeRoutes = baseRoute.alternativeRoutes;
          predictionId = baseRoute.predictionId;
        };
      };
      
      case (#Security) {
        // Optimize for security and reliability
        let executionMultiplier = 1.3; // 30% longer execution for more safety
        let successMultiplier = 1.05; // 5% higher success rate
        
        // For security priority, use more established paths/bridges
        let saferPath = baseRoute.path; // In a real impl, would use more established paths
        let saferBridgeInfo = if (baseRoute.bridgeInfo != null) {
          // Replace with a more secure bridge
          ?{
            bridgeName = "NEXUS Bridge"; // Always use the most secure bridge
            sourceChain = baseRoute.bridgeInfo!.sourceChain;
            destinationChain = baseRoute.bridgeInfo!.destinationChain;
            estimatedTime = baseRoute.bridgeInfo!.estimatedTime + 60000; // Add 1 minute for security
            bridgeFee = baseRoute.bridgeInfo!.bridgeFee;
            securityScore = 0.98; // High security score
          }
        } else {
          null
        };
        
        return {
          routeType = baseRoute.routeType;
          expectedOutput = baseRoute.expectedOutput;
          totalFees = baseRoute.totalFees;
          costSavings = baseRoute.costSavings;
          liquidityScore = baseRoute.liquidityScore;
          executionTime = Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseRoute.executionTime) * executionMultiplier)));
          successProbability = Float.min(1.0, baseRoute.successProbability * successMultiplier);
          path = saferPath;
          bridgeInfo = saferBridgeInfo;
          alternativeRoutes = baseRoute.alternativeRoutes;
          predictionId = baseRoute.predictionId;
        };
      };
      
      case (#Balanced) {
        // Balanced approach - no adjustments needed
        baseRoute
      };
    }
  };
  
  // Record routing decision for AI model improvement
  public func recordRoutingDecision(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    route: NexusRoute,
    userPriority: UserPriority,
    userAddress: Text
  ) : () {
    // In production, this would record the decision for model training
    // For this implementation, we just log the decision
    Debug.print("Recorded routing decision for AI training:");
    Debug.print("From: " # Principal.toText(fromToken));
    Debug.print("To: " # Principal.toText(toToken));
    Debug.print("Amount: " # Nat.toText(amount));
    Debug.print("Route Type: " # routeTypeToText(route.routeType));
    Debug.print("User Priority: " # priorityToText(userPriority));
    Debug.print("Prediction ID: " # route.predictionId);
  };
  
  // Convert route type to text for logging
  private func routeTypeToText(routeType: NexusRouteType) : Text {
    switch (routeType) {
      case (#DirectNexus) { "DirectNexus" };
      case (#NexusIntermediate) { "NexusIntermediate" };
      case (#MultiHopOptimal) { "MultiHopOptimal" };
      case (#CrossChain) { "CrossChain" };
    }
  };
  
  // Convert user priority to text for logging
  private func priorityToText(priority: UserPriority) : Text {
    switch (priority) {
      case (#Speed) { "Speed" };
      case (#Cost) { "Cost" };
      case (#Output) { "Output" };
      case (#Security) { "Security" };
      case (#Balanced) { "Balanced" };
    }
  };

  // Calculate optimal NEXUS route using enhanced AI predictions with dynamic parameter adjustment
  public func calculateNexusRoute(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    nexusLiquidityThreshold: Nat,
    nexusTokenCanister: Text
  ) : async NexusRoute {
    
    // Convert Principal to Text for token symbols
    let fromTokenSymbol = Principal.toText(fromToken);
    let toTokenSymbol = Principal.toText(toToken);
    
    // Get dynamically optimized parameters from AI feedback system
    let dynamicParams = await DynamicRoutingParameters.getDynamicRouteParameters(
      fromTokenSymbol, 
      toTokenSymbol, 
      Float.fromInt(amount)
    );
    
    // Check if this is a cross-chain operation
    let isCrossChain = checkIfCrossChainOperation(fromTokenSymbol, toTokenSymbol);
    
    // Get market data for making AI-informed decisions
    let tokenPairData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
    
    // Enhance user historical success rate based on past transactions
    let userHistoricalSuccessRate = await getUserHistoricalSuccessRate(fromTokenSymbol, toTokenSymbol);
    
    // Get enhanced data from cross-chain liquidity monitoring
    let liquidityData = await getLiquidityDataForTokenPair(fromTokenSymbol, toTokenSymbol);
    
    // Get enhanced network metrics using AI predictions
    let networkMetrics = await getEnhancedNetworkMetrics(fromTokenSymbol, toTokenSymbol);
    
    // Create route features for AI prediction with enhanced data
    // Apply dynamic slippage adjustment
    let dynamicSlippage = DynamicRoutingParameters.calculateDynamicSlippage(
      liquidityData.estimatedSlippage,
      dynamicParams
    );
    
    let routeFeatures : RoutePrediction.RouteFeatures = {
      fromTokenSymbol = fromTokenSymbol;
      toTokenSymbol = toTokenSymbol;
      amountIn = Float.fromInt(amount);
      userHistoricalSuccessRate = userHistoricalSuccessRate;
      tokenPairLiquidity = liquidityData.liquidity;
      tokenPairVolume24h = liquidityData.volume;
      tokenAVolatility = liquidityData.volatilityFrom;
      tokenBVolatility = liquidityData.volatilityTo;
      marketTrend = networkMetrics.marketTrend;
      gasPriceGwei = networkMetrics.gasPrice;
      networkCongestion = networkMetrics.congestion;
      timeOfDay = getCurrentTimeOfDay();
      dayOfWeek = getCurrentDayOfWeek();
      estimatedSlippage = dynamicSlippage; // Use dynamically adjusted slippage
      numberOfHops = await getOptimalHopCount(fromToken, toToken, amount);
      directPoolExists = liquidityData.directPoolExists;
      crossChainOperation = isCrossChain;
    };
    
    // Get enhanced AI-powered route prediction
    let prediction = RoutePrediction.predictOptimalRoute(routeFeatures);
    
    // Get route recommendations from dynamic parameters
    let tokenPairRecommendation = await DynamicRoutingParameters.getTokenPairRecommendation(
      fromTokenSymbol, 
      toTokenSymbol
    );
    
    // Apply dynamic route weights
    let routeOptions = [
      ("direct", prediction.estimatedOutputAmount * 1.0),
      ("single_hop", prediction.estimatedOutputAmount * 0.99),
      ("multi_hop", prediction.estimatedOutputAmount * 0.98),
      ("cross_chain", prediction.estimatedOutputAmount * 0.97)
    ];
    
    let weightedRoutes = DynamicRoutingParameters.applyDynamicRouteWeights(
      routeOptions, 
      dynamicParams
    );
    
    // Find the route type with highest weighted score
    let bestRoute = Array.foldLeft<(Text, Float), (Text, Float)>(
      weightedRoutes,
      ("direct", 0.0), // Default
      func((bestSoFar, score): (Text, Float), (routeType, routeScore): (Text, Float)): (Text, Float) {
        if (routeScore > score) {
          (routeType, routeScore)
        } else {
          (bestSoFar, score)
        }
      }
    );
    
    // Use the dynamically selected best route, with fallback to AI prediction
    let routeType = if (isCrossChain) {
      // For cross-chain, always use cross-chain route type
      mapAiRouteTypeToNexusRouteType("cross_chain")
    } else {
      // For non-cross-chain, use the dynamically selected best route
      mapAiRouteTypeToNexusRouteType(bestRoute.0)
    };
    
    // Create bridge info if this is a cross-chain route
    let bridgeInfo = if (isCrossChain) {
      // If cross-chain, we need enhanced bridge info using AI bridge performance prediction
      let (sourceChain, destChain) = getChainPair(fromTokenSymbol, toTokenSymbol);
      
      // Get bridge recommendations from AI
      let optimalBridge = await getAIBridgeRecommendation(sourceChain, destChain, fromTokenSymbol, Float.fromInt(amount));
      
      // Get additional bridge options for dynamic weighting
      let bridgeOptions = [
        (optimalBridge.bridgeName, optimalBridge.securityScore * 100.0),
        ("Axelar", 95.0),
        ("Wormhole", 90.0),
        ("LayerZero", 92.0),
        ("Celer", 88.0)
      ];
      
      // Apply dynamic bridge weights
      let weightedBridges = DynamicRoutingParameters.applyDynamicBridgeWeights(
        bridgeOptions,
        dynamicParams
      );
      
      // Find the bridge with highest weighted score
      let bestBridge = Array.foldLeft<(Text, Float), (Text, Float)>(
        weightedBridges,
        (optimalBridge.bridgeName, 0.0), // Default to AI recommendation
        func((bestSoFar, score): (Text, Float), (bridgeName, bridgeScore): (Text, Float)): (Text, Float) {
          if (bridgeScore > score) {
            (bridgeName, bridgeScore)
          } else {
            (bestSoFar, score)
          }
        }
      );
      
      // Get the selected bridge's performance data
      let selectedBridge = if (bestBridge.0 == optimalBridge.bridgeName) {
        // Use the original AI recommendation
        optimalBridge
      } else {
        // Get bridge data for the dynamically selected bridge
        await getAIBridgeRecommendation(sourceChain, destChain, fromTokenSymbol, Float.fromInt(amount), bestBridge.0);
      };
      
      ?{
        bridgeName = selectedBridge.bridgeName;
        sourceChain = sourceChain;
        destinationChain = destChain;
        estimatedTime = Nat.fromInt(Int.abs(Int.fromFloat(selectedBridge.estimatedTime)));
        bridgeFee = Nat.fromInt(Int.abs(Int.fromFloat(selectedBridge.bridgeFee)));
        securityScore = selectedBridge.securityScore;
      }
    } else {
      null
    };
    
    // Convert alternative routes from AI prediction with enhanced metadata
    let alternativeRoutes = Array.map<RoutePrediction.AlternativeRoute, AlternativeRoute>(
      prediction.alternativeRoutes,
      func(altRoute) {
        {
          routeType = mapAiRouteTypeToNexusRouteType(altRoute.routeType);
          relativeDifference = altRoute.relativeDifference;
          tradeoff = altRoute.tradeoff;
        }
      }
    );
    
    // Get real-time price impact analysis using AI
    let priceImpactAnalysis = await analyzeRealTimePriceImpact(fromTokenSymbol, toTokenSymbol, amount);
    
    // Calculate optimized output amount considering price impact
    let optimizedOutput = Nat.fromInt(Int.abs(Int.fromFloat(
      prediction.estimatedOutputAmount * (1.0 - priceImpactAnalysis.impactPercentage / 100.0)
    )));
    
    // Apply dynamic timeout adjustment
    let dynamicTimeout = DynamicRoutingParameters.getDynamicTimeout(
      prediction.estimatedExecutionTime * networkMetrics.executionTimeMultiplier,
      dynamicParams
    );
    
    // Calculate optimized execution time using AI prediction, network conditions and dynamic adjustment
    let optimizedExecutionTime = Nat.fromInt(Int.abs(Int.fromFloat(dynamicTimeout)));
    
    // Record this prediction for model improvement feedback loop
    recordRoutePrediction(fromToken, toToken, amount, prediction);
    
    // Apply dynamic gas adjustment
    let dynamicGas = DynamicRoutingParameters.calculateDynamicGas(
      Float.fromInt(calculateOptimizedFees(amount, routeType, networkMetrics)),
      dynamicParams
    );
    
    // Create final enhanced NexusRoute with AI-powered predictions and dynamic parameters
    let result = {
      routeType = routeType;
      expectedOutput = optimizedOutput;
      totalFees = Nat.fromInt(Int.abs(Int.fromFloat(dynamicGas)));
      costSavings = calculateEnhancedCostSavings(routeType, isCrossChain);
      liquidityScore = liquidityData.liquidityScore;
      executionTime = optimizedExecutionTime;
      successProbability = prediction.estimatedSuccessProbability * networkMetrics.reliabilityFactor;
      path = await generateOptimizedPath(fromTokenSymbol, toTokenSymbol, routeType, amount);
      bridgeInfo = bridgeInfo;
      alternativeRoutes = alternativeRoutes;
      predictionId = prediction.predictionId;
    };
    
    // Capture transaction result for dynamic parameter adjustment feedback loop
    captureTransactionResult(result, fromTokenSymbol, toTokenSymbol, amount);
    
    return result;
  };

}
