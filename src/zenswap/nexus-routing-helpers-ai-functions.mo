import Array "mo:base/Array";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Debug "mo:base/Debug";
import Error "mo:base/Error";

// Import AI modules
import RoutePrediction "../ai_canister/route_prediction/lib";
import CrossChainLiquidityMonitoring "../ai_canister/cross_chain_liquidity_monitoring/lib";
import BridgePerformancePrediction "../ai_canister/bridge_performance_prediction/lib";
import PricePrediction "../ai_canister/price_prediction/lib";
import CrossChainRelationshipMapping "../ai_canister/cross_chain_relationship_mapping/lib";

module {
  public type NexusRouteType = {
    #Direct;
    #SingleHop;
    #MultiHop;
    #CrossChain;
    #AI;
  };

  // Get enhanced liquidity data for token pair using CrossChainLiquidityMonitoring
  public func getLiquidityDataForTokenPair(
    fromTokenSymbol: Text,
    toTokenSymbol: Text
  ) : async {
    liquidity: Float;
    volume: Float;
    volatilityFrom: Float;
    volatilityTo: Float;
    estimatedSlippage: Float;
    liquidityScore: Float;
    directPoolExists: Bool;
  } {
    try {
      // Use CrossChainLiquidityMonitoring to get real liquidity data
      let fromChain = extractChainIdentifier(fromTokenSymbol);
      let toChain = extractChainIdentifier(toTokenSymbol);
      
      let request = {
        fromToken = fromTokenSymbol;
        toToken = toTokenSymbol;
        fromChain = fromChain;
        toChain = toChain;
      };
      
      let liquidityData = await CrossChainLiquidityMonitoring.getTokenPairLiquidity(request);
      
      return {
        liquidity = Float.fromInt(liquidityData.liquidity);
        volume = Float.fromInt(liquidityData.volume24h);
        volatilityFrom = liquidityData.volatilityFrom;
        volatilityTo = liquidityData.volatilityTo;
        estimatedSlippage = liquidityData.estimatedSlippage;
        liquidityScore = liquidityData.liquidityScore;
        directPoolExists = liquidityData.directPoolExists;
      };
    } catch (error) {
      // Fallback to simulated data if AI call fails
      Debug.print("AI liquidity data fetch failed, using fallback: " # Error.message(error));
      let tokenPairData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
      
      return {
        liquidity = tokenPairData.liquidity;
        volume = tokenPairData.volume;
        volatilityFrom = tokenPairData.volatilityFrom;
        volatilityTo = tokenPairData.volatilityTo;
        estimatedSlippage = calculateEstimatedSlippage(tokenPairData.liquidity, 1000.0); // Sample amount
        liquidityScore = calculateLiquidityScore(tokenPairData.liquidity, 1000.0); // Sample amount
        directPoolExists = tokenPairData.directPoolExists;
      };
    };
  };
  
  // Get enhanced network metrics using AI predictions
  public func getEnhancedNetworkMetrics(
    fromTokenSymbol: Text,
    toTokenSymbol: Text
  ) : async {
    marketTrend: Float;
    gasPrice: Float;
    congestion: Float;
    executionTimeMultiplier: Float;
    reliabilityFactor: Float;
  } {
    try {
      // Use AI modules to get enhanced network metrics
      let fromChain = extractChainIdentifier(fromTokenSymbol);
      let toChain = extractChainIdentifier(toTokenSymbol);
      
      // Create a request for network metrics
      let request = {
        chainId = fromChain;
        timestamp = Time.now();
      };
      
      // Use BridgePerformancePrediction to get network metrics
      let networkData = await BridgePerformancePrediction.getNetworkMetrics(request);
      
      return {
        marketTrend = networkData.marketTrend;
        gasPrice = networkData.gasPrice;
        congestion = networkData.congestion;
        executionTimeMultiplier = calculateExecutionTimeMultiplier(networkData.congestion);
        reliabilityFactor = calculateReliabilityFactor(networkData.networkHealth);
      };
    } catch (error) {
      // Fallback to basic data if AI call fails
      Debug.print("AI network metrics fetch failed, using fallback: " # Error.message(error));
      
      let tokenPairData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
      
      return {
        marketTrend = tokenPairData.marketTrend;
        gasPrice = tokenPairData.gasPrice;
        congestion = tokenPairData.congestion;
        executionTimeMultiplier = 1.0 + tokenPairData.congestion * 0.5; // Higher congestion = longer time
        reliabilityFactor = 1.0 - tokenPairData.congestion * 0.2; // Higher congestion = lower reliability
      };
    };
  };
  
  // Calculate execution time multiplier based on network congestion
  private func calculateExecutionTimeMultiplier(congestion: Float) : Float {
    if (congestion < 0.2) { return 0.9 }; // Low congestion, faster execution
    if (congestion < 0.4) { return 1.0 }; // Normal congestion
    if (congestion < 0.6) { return 1.2 }; // Moderate congestion
    if (congestion < 0.8) { return 1.5 }; // High congestion
    return 2.0; // Severe congestion, much longer execution time
  };
  
  // Calculate reliability factor based on network health
  private func calculateReliabilityFactor(networkHealth: Float) : Float {
    if (networkHealth < 0.5) { return 0.8 }; // Poor network health
    if (networkHealth < 0.7) { return 0.9 }; // Fair network health
    if (networkHealth < 0.9) { return 0.95 }; // Good network health
    return 1.0; // Excellent network health
  };
  
  // Get optimal hop count for a route using AI prediction
  public func getOptimalHopCount(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async Nat {
    try {
      // Use AI to determine optimal hop count
      let fromTokenSymbol = Principal.toText(fromToken);
      let toTokenSymbol = Principal.toText(toToken);
      
      // Create request for route complexity analysis
      let request = {
        fromToken = fromTokenSymbol;
        toToken = toTokenSymbol;
        amount = Float.fromInt(amount);
      };
      
      // Call the AI module
      let routeAnalysis = await RoutePrediction.analyzeRouteComplexity(request);
      
      return Nat.fromInt(Int.abs(Int.fromFloat(routeAnalysis.optimalHopCount)));
    } catch (_) {
      // Fallback to simple hop count logic
      if (isNexusToken(fromToken) or isNexusToken(toToken)) { 
        return 1;
      } else if (checkIfCrossChainOperation(Principal.toText(fromToken), Principal.toText(toToken))) {
        return 3;
      } else {
        return 2;
      };
    };
  };
  
  // Analyze real-time price impact using AI predictions
  public func analyzeRealTimePriceImpact(
    fromTokenSymbol: Text,
    toTokenSymbol: Text,
    amount: Nat
  ) : async {
    impactPercentage: Float;
    volatilityImpact: Float;
    liquidityRatio: Float;
  } {
    try {
      // Use AI to analyze price impact
      let request = {
        fromToken = fromTokenSymbol;
        toToken = toTokenSymbol;
        amount = Float.fromInt(amount);
        timestamp = Time.now();
      };
      
      // Call the AI price prediction module
      let priceImpact = await PricePrediction.analyzePriceImpact(request);
      
      return {
        impactPercentage = priceImpact.impactPercentage;
        volatilityImpact = priceImpact.volatilityImpact;
        liquidityRatio = priceImpact.liquidityRatio;
      };
    } catch (_) {
      // Fallback to simplified price impact calculation
      let tokenPairData = await getTokenPairMarketData(fromTokenSymbol, toTokenSymbol);
      let estimatedSlippage = calculateEstimatedSlippage(tokenPairData.liquidity, Float.fromInt(amount));
      
      return {
        impactPercentage = estimatedSlippage * 100.0;
        volatilityImpact = (tokenPairData.volatilityFrom + tokenPairData.volatilityTo) / 2.0;
        liquidityRatio = Float.fromInt(amount) / tokenPairData.liquidity;
      };
    };
  };
  
  // Record route prediction for AI model improvement
  public func recordRoutePrediction(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    prediction: RoutePrediction.RoutePrediction
  ) : () {
    // In production, this would store prediction data for later evaluation
    Debug.print("Recorded route prediction for future model improvement:");
    Debug.print("From: " # Principal.toText(fromToken));
    Debug.print("To: " # Principal.toText(toToken));
    Debug.print("Amount: " # Nat.toText(amount));
    Debug.print("Prediction ID: " # prediction.predictionId);
    Debug.print("Route Type: " # routeTypeToText(mapAiRouteTypeToNexusRouteType(prediction.recommendedRoute)));
  };
  
  // Calculate optimized fees using network conditions
  public func calculateOptimizedFees(
    amount: Nat, 
    routeType: NexusRouteType,
    networkMetrics: {
      marketTrend: Float;
      gasPrice: Float;
      congestion: Float;
      executionTimeMultiplier: Float;
      reliabilityFactor: Float;
    }
  ) : Nat {
    // Base fees based on route type
    let baseFee = calculateFees(amount, routeType);
    
    // Fee multiplier based on network conditions
    let feeMultiplier = 1.0 + 
      (networkMetrics.congestion * 0.3) + // Higher congestion = higher fees
      (networkMetrics.gasPrice / 100.0); // Higher gas price = higher fees
    
    return Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(baseFee) * feeMultiplier)));
  };
  
  // Calculate enhanced cost savings considering cross-chain operations
  public func calculateEnhancedCostSavings(
    routeType: NexusRouteType,
    isCrossChain: Bool
  ) : Float {
    let baseSavings = calculateCostSavings(routeType);
    
    // Apply cross-chain adjustment
    if (isCrossChain) {
      // Cross-chain operations have higher baseline costs, so savings are more significant
      return baseSavings * 1.2; // 20% more savings on cross-chain
    };
    
    return baseSavings;
  };

  // Helper functions referenced above

  // Extract chain identifier from token symbol
  public func extractChainIdentifier(tokenSymbol: Text) : Text {
    let parts = Text.split(tokenSymbol, #char(':'));
    if (parts.size() >= 2) {
      return parts[0];
    };
    return "default";  // Default chain identifier
  };
  
  // Check if this is a cross-chain operation
  public func checkIfCrossChainOperation(fromTokenSymbol: Text, toTokenSymbol: Text) : Bool {
    let fromChain = extractChainIdentifier(fromTokenSymbol);
    let toChain = extractChainIdentifier(toTokenSymbol);
    return fromChain != toChain;
  };
  
  // Get token pair market data (fallback function)
  public func getTokenPairMarketData(fromTokenSymbol: Text, toTokenSymbol: Text) : async {
    liquidity: Float;
    volume: Float;
    volatilityFrom: Float;
    volatilityTo: Float;
    gasPrice: Float;
    congestion: Float;
    marketTrend: Float;
    directPoolExists: Bool;
  } {
    // Mock implementation for demonstration
    return {
      liquidity = 1000000.0;
      volume = 500000.0;
      volatilityFrom = 0.05;
      volatilityTo = 0.03;
      gasPrice = 50.0;
      congestion = 0.3;
      marketTrend = 0.02;  // Slightly positive market trend
      directPoolExists = true;
    };
  };
  
  // Calculate estimated slippage based on liquidity and amount
  public func calculateEstimatedSlippage(liquidity: Float, amount: Float) : Float {
    // Simple slippage model: higher amount and lower liquidity means higher slippage
    let liquidityRatio = amount / liquidity;
    if (liquidityRatio < 0.001) { return 0.001 };  // Minimal slippage
    if (liquidityRatio < 0.01) { return liquidityRatio * 2.0 };
    if (liquidityRatio < 0.05) { return liquidityRatio * 3.0 };
    if (liquidityRatio < 0.1) { return liquidityRatio * 4.0 };
    return liquidityRatio * 5.0;  // Very high slippage for large orders
  };
  
  // Calculate liquidity score (higher is better)
  public func calculateLiquidityScore(liquidity: Float, amount: Float) : Float {
    let ratio = amount / liquidity;
    if (ratio > 0.2) { return 0.5 };  // Poor liquidity
    if (ratio > 0.1) { return 0.7 };  // Moderate liquidity
    if (ratio > 0.01) { return 0.9 };  // Good liquidity
    return 1.0;  // Excellent liquidity
  };
  
  // Check if token is a nexus token
  public func isNexusToken(token: Principal) : Bool {
    let nexusTokens = [
      "ryjl3-tyaaa-aaaaa-aaaba-cai",  // Example Nexus token IDs
      "r7inp-6aaaa-aaaaa-aaabq-cai",
      "rdmx6-jaaaa-aaaaa-aaadq-cai"
    ];
    
    let tokenText = Principal.toText(token);
    for (nexusToken in nexusTokens.vals()) {
      if (nexusToken == tokenText) {
        return true;
      };
    };
    
    return false;
  };
  
  // Map AI route type to Nexus route type
  public func mapAiRouteTypeToNexusRouteType(aiRouteType: Text) : NexusRouteType {
    switch (aiRouteType) {
      case "direct" { #Direct };
      case "single_hop" { #SingleHop };
      case "multi_hop" { #MultiHop };
      case "cross_chain" { #CrossChain };
      case _ { #AI };  // Default to AI type for any other value
    };
  };
  
  // Convert route type to text
  public func routeTypeToText(routeType: NexusRouteType) : Text {
    switch (routeType) {
      case (#Direct) { "Direct" };
      case (#SingleHop) { "SingleHop" };
      case (#MultiHop) { "MultiHop" };
      case (#CrossChain) { "CrossChain" };
      case (#AI) { "AI" };
    };
  };
  
  // Calculate fees based on amount and route type
  public func calculateFees(amount: Nat, routeType: NexusRouteType) : Nat {
    let baseRate = switch (routeType) {
      case (#Direct) { 0.001 };  // 0.1% for direct routes
      case (#SingleHop) { 0.003 };  // 0.3% for single-hop routes
      case (#MultiHop) { 0.005 };  // 0.5% for multi-hop routes
      case (#CrossChain) { 0.01 };  // 1.0% for cross-chain routes
      case (#AI) { 0.002 };  // 0.2% for AI-optimized routes
    };
    
    return Nat.fromInt(Int.abs(Int.fromFloat(Float.fromInt(amount) * baseRate)));
  };
  
  // Calculate cost savings based on route type
  public func calculateCostSavings(routeType: NexusRouteType) : Float {
    switch (routeType) {
      case (#Direct) { 0.0 };  // Direct routes are the baseline
      case (#SingleHop) { 0.02 };  // 2% savings compared to alternatives
      case (#MultiHop) { 0.05 };  // 5% savings (when this is actually optimal)
      case (#CrossChain) { 0.08 };  // 8% savings for cross-chain operations
      case (#AI) { 0.1 };  // 10% savings with AI-optimized routes
    };
  };
};
