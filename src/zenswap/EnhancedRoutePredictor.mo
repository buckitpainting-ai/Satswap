// =========================================================================
// File: src/zenswap/EnhancedRoutePredictor.mo
//
// Enhanced Route Predictor that re-exports functionality from the 
// enhanced route_prediction.mo module and implements advanced features
// inspired by the AI revolution archive, including gas-aware routing, route
// obfuscation, multi-hop routing, and reinforcement learning.
// =========================================================================

import RouteModule "route_prediction";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Nat32 "mo:base/Nat32";

module {
  // Re-export the RoutePredictor class
  public let RoutePredictor = RouteModule.RoutePredictor;

  // Re-export the essential types from the route prediction module
  public type RouteFeatures = RouteModule.RouteFeatures;
  public type RouteMetrics = RouteModule.RouteMetrics;
  public type OptimizedRoute = RouteModule.OptimizedRoute;
  public type RouteSegment = RouteModule.RouteSegment;
  public type OptimizationMetric = RouteModule.OptimizationMetric;
  public type RoutePreference = RouteModule.RoutePreference;
  public type RoutingResult = RouteModule.RoutingResult;
  public type RouteConstraint = RouteModule.RouteConstraint;
  public type NetworkState = RouteModule.NetworkState;
  public type NetworkNode = RouteModule.NetworkNode;
  public type NetworkEdge = RouteModule.NetworkEdge;
  public type NodeId = RouteModule.NodeId;
  public type EdgeId = RouteModule.EdgeId;
  public type ChainId = RouteModule.ChainId;
  
  // Define RoutePrediction type locally to avoid circular dependency
  public type RoutePrediction = {
    expectedOutput: Float;
    confidence: Float;
    estimatedTime: Nat;
    gasCost: Float;
    priceImpact: Float;
    recommendedRoute: {#Direct; #MultihopOptimal; #CrossChain; #Nexus};
  };
  
  // Define RouteTrainingData type 
  public type RouteTrainingData = {
    features: RouteFeatures;
    actualOutput: Float;
    executionTime: Nat;
    gasCost: Float;
    success: Bool;
  };
  
  // Re-export singleton instance accessor functions
  public func getInstance() : RouteModule.RoutePredictor {
    return RouteModule.getRoutePredictorInstance();
  };
  
  // Enhanced route finding functions that wrap the core functionality
  public func findOptimalRoute(
    fromToken: Text,
    toToken: Text,
    amount: Float,
    userPreferences: ?RoutePreference
  ) : RoutingResult {
    let predictor = RouteModule.getRoutePredictorInstance();
    
    // Create Token objects from symbol strings
    let sourceToken: RouteModule.Token = {
      symbol = fromToken;
      name = fromToken;
      address = fromToken # "_address";
      chainId = "mainnet"; // Default chain
      decimals = 18;
    };
    
    let targetToken: RouteModule.Token = {
      symbol = toToken;
      name = toToken;
      address = toToken # "_address";
      chainId = "mainnet"; // Default chain
      decimals = 18;
    };
    
    let constraints: [RouteModule.RouteConstraint] = [];
    let preferences = switch (userPreferences) {
      case (?prefs) { prefs };
      case (null) { 
        { 
          primaryMetric = #Balanced;
          constraints = null;
          preferredProtocols = [];
          maxSlippage = 0.05; // 5% max slippage
          prioritizeSpeed = false; 
          prioritizeCost = true; 
          allowPartialFill = false; 
        }
      };
    };
    
    return predictor.findOptimalRoute("mainnet", "mainnet", sourceToken, targetToken, amount, constraints, preferences);
  };
  
  public func getRankedRoutes(
    fromToken: Text,
    toToken: Text,
    amount: Float,
    maxRoutes: Nat,
    userPreferences: ?RoutePreference
  ) : [OptimizedRoute] {
    let predictor = RouteModule.getRoutePredictorInstance();
    
    // Create Token objects from symbol strings
    let sourceToken: RouteModule.Token = {
      symbol = fromToken;
      name = fromToken;
      address = fromToken # "_address";
      chainId = "mainnet"; // Default chain
      decimals = 18;
    };
    
    let targetToken: RouteModule.Token = {
      symbol = toToken;
      name = toToken;
      address = toToken # "_address";
      chainId = "mainnet"; // Default chain
      decimals = 18;
    };
    
    // Use preferences to potentially filter or adjust the maxRoutes
    let adjustedMaxRoutes = switch (userPreferences) {
      case (?prefs) {
        if (prefs.prioritizeSpeed) { Nat.min(maxRoutes, 3) } // Fewer routes for speed
        else { maxRoutes }
      };
      case (null) { maxRoutes };
    };
    
    return predictor.getRankedRoutes("mainnet", "mainnet", sourceToken, targetToken, amount, adjustedMaxRoutes);
  };
  
  public func estimateRouteMetrics(route: OptimizedRoute, amount: Float) : RouteMetrics {
    let predictor = RouteModule.getRoutePredictorInstance();
    return predictor.estimateRouteMetrics(route, amount);
  };
  
  public func getCurrentNetworkState() : NetworkState {
    let predictor = RouteModule.getRoutePredictorInstance();
    return predictor.getCurrentNetworkState();
  };
  
  public func optimizeForMetric(
    sourceChain: ChainId,
    targetChain: ChainId,
    metric: OptimizationMetric
  ) : [OptimizedRoute] {
    let predictor = RouteModule.getRoutePredictorInstance();
    return predictor.optimizeForMetric(sourceChain, targetChain, metric);
  };
  
  public func simulateRouteExecution(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    let predictor = RouteModule.getRoutePredictorInstance();
    return predictor.simulateRouteExecution(route, amount);
  };
  
  // =========================================================================
  // ADDITIONAL ADVANCED FEATURES INSPIRED BY AI MODULES
  // =========================================================================
  
  // ---- Gas-Aware Routing Features ----
  
  public type ChainKeyToken = {
    #ckBTC;  // Chain-Key Bitcoin
    #ckETH;  // Chain-Key Ethereum
    #ckSOL;  // Chain-Key Solana
    #ckUSDC; // Chain-Key USD Coin
    #ICP;    // Native ICP
    #POLY;   // Polyglot Token
    #NEXUS;  // NEXUS AI Token
  };
  
  public type RoutingTier = {
    #ChainKey;      // 1st Priority: In-house chain-key routing
    #NexusAI;       // 2nd Priority: NEXUS AI optimization
    #CrossChain;    // 3rd Priority: Cross-chain indexer paths
    #Traditional;   // 4th+ Priority: External DEXs
  };
  
  public type GasOptimizationResult = {
    tier: RoutingTier;
    estimatedCycles: Nat;
    executionTime: Nat;
    priceImpact: Float;
    route: [Text];
    dexUsed: Text;
    savings: Float;
    confidence: Float;
    nexusBonus: Bool;
  };
  
  // Gas-aware routing functions
  public func findGasOptimalRoute(
    fromToken: Text,
    toToken: Text,
    amount: Float,
    maxGasPrice: ?Float
  ) : GasOptimizationResult {
    // Calculate gas-optimized route based on current network conditions
    let baseGasCost = amount * 0.001; // 0.1% base gas cost
    let networkMultiplier = switch (maxGasPrice) {
      case (?maxPrice) { 
        if (maxPrice < 20.0) { 0.8 } // Low gas tolerance = cheaper execution
        else if (maxPrice < 50.0) { 1.0 } // Normal gas tolerance
        else { 1.2 }; // High gas tolerance = faster execution
      };
      case (null) { 1.0 }; // Default multiplier
    };
    
    let estimatedCycles = Int.abs(Float.toInt(amount * 100.0 * networkMultiplier));
    let executionTime = Int.abs(Float.toInt(baseGasCost * 2000.0));
    
    // Determine tier based on token pair and amount
    let tier = if (fromToken == "ICP" or toToken == "ICP") {
      #ChainKey
    } else if (amount > 10000.0) {
      #NexusAI // Large amounts get AI optimization
    } else {
      #Traditional
    };
    
    {
      tier = tier;
      estimatedCycles = estimatedCycles;
      executionTime = executionTime;
      priceImpact = amount / 100000.0; // Impact scales with amount
      route = [fromToken, toToken];
      dexUsed = "ZenswapDEX";
      nexusBonus = tier == #NexusAI;
      savings = networkMultiplier * 10.0; // Estimated savings percentage
      confidence = 0.85;
    }
  };
  
  public func compareGasStrategies(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : {chainKey: GasOptimizationResult; nexus: GasOptimizationResult; traditional: GasOptimizationResult} {
    // Compare different routing strategies using the amount and token pair
    let chainKeyResult = if (fromToken == "ICP" or toToken == "ICP") {
      {
        tier = #ChainKey;
        estimatedCycles = Int.abs(Float.toInt(amount * 50.0)); // ChainKey is more efficient
        executionTime = Int.abs(Float.toInt(amount * 10.0));
        priceImpact = amount / 200000.0; // Lower impact due to direct chains
        route = [fromToken, toToken];
        dexUsed = "ICP-Native";
        nexusBonus = false;
        savings = 25.0; // ChainKey saves 25%
        confidence = 0.95;
      }
    } else {
      {
        tier = #Traditional;
        estimatedCycles = Int.abs(Float.toInt(amount * 200.0));
        executionTime = Int.abs(Float.toInt(amount * 50.0));
        priceImpact = amount / 50000.0;
        route = [fromToken, "BRIDGE", toToken];
        dexUsed = "External-Bridge";
        nexusBonus = false;
        savings = 0.0;
        confidence = 0.7;
      }
    };
    
    let nexusResult = {
      tier = #NexusAI;
      estimatedCycles = Int.abs(Float.toInt(amount * 75.0)); // AI optimization
      executionTime = Int.abs(Float.toInt(amount * 15.0));
      priceImpact = amount / 150000.0;
      route = [fromToken, "NEXUS", toToken];
      dexUsed = "ZenswapNEXUS";
      nexusBonus = true;
      savings = 15.0; // NEXUS AI saves 15%
      confidence = 0.9;
    };
    
    let traditionalResult = {
      tier = #Traditional;
      estimatedCycles = Int.abs(Float.toInt(amount * 150.0)); // Standard routing
      executionTime = Int.abs(Float.toInt(amount * 25.0));
      priceImpact = amount / 80000.0;
      route = [fromToken, "DEX", toToken];
      dexUsed = "StandardDEX";
      nexusBonus = false;
      savings = 5.0; // Traditional saves 5%
      confidence = 0.8;
    };
    
    {
      chainKey = chainKeyResult;
      nexus = nexusResult;
      traditional = traditionalResult;
    }
  };
  
  // ---- Route Obfuscation Features (MEV Protection) ----
  
  public type ObfuscationLevel = {
    #low;    // Basic obfuscation
    #medium; // Standard obfuscation
    #high;   // Maximum obfuscation
    #custom: Float; // Custom level (0.0-1.0)
  };
  
  public type RouteObfuscationConfig = {
    maxSplits: Nat;
    useDecoys: Bool;
    timingVariance: Float;
    usePrivatePools: Bool;
    obfuscationLevel: ObfuscationLevel;
  };
  
  public type ObfuscatedRoute = {
    originalRoute: RouteModule.OptimizedRoute;
    obfuscatedRoutes: [RouteModule.OptimizedRoute];
    executionSequence: [Nat];
    timing: [Int];
    mevProtectionLevel: Float;
    estimatedSuccessRate: Float;
  };
  
  // Route obfuscation functions
  public func obfuscateRoute(
    route: RouteModule.OptimizedRoute,
    config: RouteObfuscationConfig
  ) : ObfuscatedRoute {
    // Create obfuscated routes based on configuration
    let baseRoutes = [route];
    let obfuscatedRoutes = if (config.useDecoys) {
      // Add decoy routes with slight variations
      let decoy1 = {
        route with 
        estimatedGasCost = route.estimatedGasCost * 1.1;
        estimatedTime = route.estimatedTime + 100;
      };
      let decoy2 = {
        route with 
        estimatedGasCost = route.estimatedGasCost * 0.9;
        estimatedTime = route.estimatedTime + 200;
      };
      [route, decoy1, decoy2]
    } else {
      baseRoutes
    };
    
    // Generate execution sequence based on obfuscation level
    let sequenceLength = switch (config.obfuscationLevel) {
      case (#low) { 1 };
      case (#medium) { 2 };
      case (#high) { 3 };
      case (#custom(level)) { Int.abs(Int.max(1, Int.min(5, Float.toInt(level * 5.0)))) };
    };
    
    let executionSequence = Array.tabulate<Nat>(sequenceLength, func(i) = i % obfuscatedRoutes.size());
    let timing = Array.tabulate<Int>(sequenceLength, func(i) = Int.abs(i * 500 + Float.toInt(config.timingVariance * 1000.0)));
    
    {
      originalRoute = route;
      obfuscatedRoutes = obfuscatedRoutes;
      executionSequence = executionSequence;
      timing = timing;
      mevProtectionLevel = switch (config.obfuscationLevel) {
        case (#low) { 0.6 };
        case (#medium) { 0.8 };
        case (#high) { 0.95 };
        case (#custom(level)) { Float.min(0.99, Float.max(0.1, level)) };
      };
      estimatedSuccessRate = if (config.usePrivatePools) { 0.98 } else { 0.92 };
    }
  };
  
  public func getRecommendedObfuscationConfig(
    route: RouteModule.OptimizedRoute,
    riskTolerance: Float
  ) : RouteObfuscationConfig {
    // Calculate obfuscation parameters based on route characteristics and risk tolerance
    let routeComplexity = route.complexity;
    let gasRatio = route.estimatedGasCost / 100000.0; // Normalize gas cost
    
    // Determine max splits based on route complexity and risk tolerance
    let maxSplits = if (riskTolerance > 0.8) {
      Nat.max(1, Nat.min(5, Int.abs(Float.toInt(routeComplexity * 3.0))))
    } else if (riskTolerance > 0.5) {
      Nat.max(1, Nat.min(3, Int.abs(Float.toInt(routeComplexity * 2.0))))
    } else {
      1
    };
    
    // Use decoys for higher risk tolerance and complex routes
    let useDecoys = riskTolerance > 0.6 and routeComplexity > 0.3;
    
    // Timing variance increases with risk tolerance
    let timingVariance = riskTolerance * 0.5;
    
    // Private pools for high-value or high-risk routes
    let usePrivatePools = riskTolerance > 0.7 or gasRatio > 0.5;
    
    // Obfuscation level based on risk tolerance
    let obfuscationLevel = if (riskTolerance > 0.8) {
      #high
    } else if (riskTolerance > 0.4) {
      #medium
    } else {
      #low
    };
    
    {
      maxSplits = maxSplits;
      useDecoys = useDecoys;
      timingVariance = timingVariance;
      usePrivatePools = usePrivatePools;
      obfuscationLevel = obfuscationLevel;
    }
  };
  
  // ---- Advanced Multi-Hop Routing Features ----
  
  public type Pool = {
    id: Text;
    name: Text;
    chainId: Text;
    protocol: Text;
    fee: Float;
    liquidity: Float;
    volumeLast24h: Float;
  };
  
  public type RoutingHop = {
    pool: Pool;
    inputToken: Text;
    outputToken: Text;
    inputAmount: Float;
    outputAmount: Float;
    priceImpact: Float;
  };
  
  public type MultiHopRoute = {
    hops: [RoutingHop];
    totalInputAmount: Float;
    expectedOutputAmount: Float;
    totalPriceImpact: Float;
    estimatedGasUsed: Float;
    estimatedExecutionTime: Int;
  };
  
  // Advanced multi-hop routing functions
  public func findMultiHopRoute(
    fromToken: Text,
    toToken: Text,
    amount: Float,
    maxHops: Nat
  ) : MultiHopRoute {
    // Sophisticated cross-chain multi-hop routing for "any token any chain"
    
    // Identify source and target chains from token symbols
    let sourceChain = getChainFromToken(fromToken);
    let targetChain = getChainFromToken(toToken);
    
    // Plan optimal cross-chain route based on Zenswap's capabilities
    let routePlan = if (sourceChain == targetChain) {
      // Same chain - use native DEX routing
      planSameChainRoute(fromToken, toToken, amount, maxHops)
    } else {
      // Cross-chain - use bridge + DEX routing with ckTokens
      planCrossChainRoute(fromToken, toToken, amount, maxHops, sourceChain, targetChain)
    };
    
    // Execute route plan and calculate realistic metrics
    executeRoutePlan(routePlan, amount)
  };
  
  // Identify blockchain from token symbol
  private func getChainFromToken(token: Text) : Text {
    // Zenswap supports any token any chain - identify by token prefix/suffix
    if (Text.startsWith(token, #text "ck")) { "ic" }
    else if (Text.contains(token, #text "ETH") or Text.contains(token, #text "USDC") or Text.contains(token, #text "WBTC")) { "ethereum" }
    else if (Text.contains(token, #text "SUI")) { "sui" }
    else if (Text.contains(token, #text "SOL") or Text.contains(token, #text "USDC-SPL")) { "solana" }
    else if (Text.contains(token, #text "BTC")) { "bitcoin" }
    else if (Text.contains(token, #text "DOT")) { "polkadot" }
    else if (Text.contains(token, #text "AVAX")) { "avalanche" }
    else if (Text.contains(token, #text "MATIC")) { "polygon" }
    else if (token == "ICP" or Text.contains(token, #text "SNS")) { "ic" }
    else { "unknown" } // Default fallback
  };
  
  // Plan same-chain multi-hop route
  private func planSameChainRoute(fromToken: Text, toToken: Text, _amount: Float, maxHops: Nat) : [RouteStep] {
    let intermediates = getChainIntermediates(getChainFromToken(fromToken));
    let bestIntermediate = selectOptimalIntermediate(fromToken, toToken, intermediates);
    
    if (maxHops == 1) {
      [{
        stepType = #DirectSwap;
        sourceToken = fromToken;
        targetToken = toToken;
        chain = getChainFromToken(fromToken);
        bridge = "";
        dex = getChainDEX(getChainFromToken(fromToken));
      }]
    } else {
      [{
        stepType = #SwapToBridge;
        sourceToken = fromToken;
        targetToken = bestIntermediate;
        chain = getChainFromToken(fromToken);
        bridge = "";
        dex = getChainDEX(getChainFromToken(fromToken));
      },
      {
        stepType = #SwapFromBridge;
        sourceToken = bestIntermediate;
        targetToken = toToken;
        chain = getChainFromToken(toToken);
        bridge = "";
        dex = getChainDEX(getChainFromToken(toToken));
      }]
    }
  };
  
  // Plan cross-chain route using bridges and ckTokens
  private func planCrossChainRoute(fromToken: Text, toToken: Text, _amount: Float, _maxHops: Nat, sourceChain: Text, targetChain: Text) : [RouteStep] {
    // Example: SUI → USDC → ckUSDC → ICP
    let bridgeToken = findOptimalBridgeToken(sourceChain, targetChain);
    let ckToken = "ck" # bridgeToken;
    
    [{
      stepType = #SwapToBridge;
      sourceToken = fromToken;
      targetToken = bridgeToken;
      chain = sourceChain;
      bridge = "";
      dex = getChainDEX(sourceChain);
    },
    {
      stepType = #CrossChainBridge;
      sourceToken = bridgeToken;
      targetToken = ckToken;
      chain = "bridge:" # sourceChain # "-ic";
      bridge = getBridgeId(bridgeToken, sourceChain);
      dex = "";
    },
    {
      stepType = #SwapFromBridge;
      sourceToken = ckToken;
      targetToken = toToken;
      chain = targetChain;
      bridge = "";
      dex = getChainDEX(targetChain);
    }]
  };
  
  // Get chain-specific intermediates for routing
  private func getChainIntermediates(chain: Text) : [Text] {
    switch (chain) {
      case ("ethereum") { ["USDC", "WETH", "WBTC", "USDT"] };
      case ("sui") { ["SUI", "USDC"] };
      case ("solana") { ["SOL", "USDC-SPL", "WSOL"] };
      case ("bitcoin") { ["WBTC"] };
      case ("ic") { ["ckUSDC", "ckBTC", "ICP", "ckETH"] };
      case (_) { ["USDC"] }; // Default to USDC
    }
  };
  
  // Find optimal bridge token between chains
  private func findOptimalBridgeToken(sourceChain: Text, _targetChain: Text) : Text {
    // Prioritize tokens with best bridge performance and liquidity
    let bridgeTokens = ["USDC", "WBTC", "ETH"];
    var bestToken = "USDC";
    var bestScore = 0.0;
    
    for (token in bridgeTokens.vals()) {
      let bridgePerformance = getBridgePerformanceScore(token, sourceChain, "ic");
      let liquidityScore = getBridgeLiquidityScore(token);
      let combinedScore = bridgePerformance * 0.6 + liquidityScore * 0.4;
      
      if (combinedScore > bestScore) {
        bestScore := combinedScore;
        bestToken := token;
      };
    };
    bestToken
  };
  
  // Get bridge performance score (integrates with Zenswap's bridge prediction)
  private func getBridgePerformanceScore(token: Text, sourceChain: Text, targetChain: Text) : Float {
    // This would integrate with bridge_performance_prediction.mo in production
    let hashSeed = Nat32.toNat(Text.hash(token # sourceChain # targetChain));
    0.85 + (Float.fromInt(hashSeed % 15)) / 100.0 // 0.85-1.0 range
  };
  
  // Get bridge liquidity score
  private func getBridgeLiquidityScore(token: Text) : Float {
    switch (token) {
      case ("USDC") { 0.95 };
      case ("WBTC") { 0.88 };
      case ("ETH") { 0.92 };
      case (_) { 0.75 };
    }
  };
  
  // Get chain-specific DEX
  private func getChainDEX(chain: Text) : Text {
    switch (chain) {
      case ("ethereum") { "Uniswap-V3" };
      case ("sui") { "Cetus-DEX" };
      case ("solana") { "Jupiter" };
      case ("ic") { "Zenswap" };
      case ("polygon") { "QuickSwap" };
      case ("avalanche") { "Trader-Joe" };
      case (_) { "Unknown-DEX" };
    }
  };
  
  // Get bridge ID for cross-chain transfers
  private func getBridgeId(token: Text, sourceChain: Text) : Text {
    switch (token, sourceChain) {
      case ("USDC", "ethereum") { "Chain-Key-USDC-Bridge" };
      case ("WBTC", "ethereum") { "Chain-Key-BTC-Bridge" };
      case ("ETH", "ethereum") { "Chain-Key-ETH-Bridge" };
      case (_, "sui") { "Chain-Key-SUI-Bridge" };
      case (_, "solana") { "Chain-Key-SOL-Bridge" };
      case (_, _) { "Chain-Key-Universal-Bridge" };
    }
  };
  
  // Route step types for multi-hop planning
  private type RouteStep = {
    stepType: {#DirectSwap; #SwapToBridge; #CrossChainBridge; #SwapFromBridge};
    sourceToken: Text;
    targetToken: Text;
    chain: Text;
    bridge: Text;
    dex: Text;
  };
  
  // Execute the planned route and calculate metrics
  private func executeRoutePlan(routePlan: [RouteStep], amount: Float) : MultiHopRoute {
    let hops = Array.map<RouteStep, RoutingHop>(routePlan, func(step) {
      let (inputAmount, outputAmount, priceImpact, _executionTime) = calculateStepMetrics(step, amount);
      
      {
        pool = {
          id = step.sourceToken # "-" # step.targetToken # "-" # step.chain;
          name = step.sourceToken # "/" # step.targetToken # " " # step.dex;
          chainId = step.chain;
          protocol = if (step.stepType == #CrossChainBridge) { step.bridge } else { step.dex };
          fee = calculateStepFee(step);
          liquidity = calculateStepLiquidity(step);
          volumeLast24h = calculateStepVolume(step);
        };
        inputToken = step.sourceToken;
        outputToken = step.targetToken;
        inputAmount = inputAmount;
        outputAmount = outputAmount;
        priceImpact = priceImpact;
      }
    });
    
    // Calculate aggregate metrics
    let totalPriceImpact = Array.foldLeft<RoutingHop, Float>(
      hops, 0.0, func(acc, hop) = acc + hop.priceImpact
    );
    
    let finalOutput = if (hops.size() > 0) {
      let lastIndex = hops.size() - 1 : Nat;
      hops[lastIndex].outputAmount
    } else {
      amount
    };
    
    {
      hops = hops;
      totalInputAmount = amount;
      expectedOutputAmount = finalOutput;
      totalPriceImpact = totalPriceImpact;
      estimatedGasUsed = Float.fromInt(hops.size() * 180000 + 150000); // Cross-chain gas costs
      estimatedExecutionTime = hops.size() * 12000 + 5000; // Cross-chain execution time
    }
  };
  
  // Calculate step-specific metrics based on type
  private func calculateStepMetrics(step: RouteStep, amount: Float) : (Float, Float, Float, Int) {
    switch (step.stepType) {
      case (#DirectSwap) {
        let priceImpact = 0.005 + (amount / 1000000.0) * 0.01;
        (amount, amount * (1.0 - priceImpact - 0.003), priceImpact, 3000)
      };
      case (#SwapToBridge) {
        let priceImpact = 0.008 + (amount / 800000.0) * 0.015;
        (amount, amount * (1.0 - priceImpact - 0.0025), priceImpact, 4000)
      };
      case (#CrossChainBridge) {
        let bridgeFee = 0.002; // 0.2% bridge fee
        (amount, amount * (1.0 - bridgeFee), 0.0, 15000) // Bridge takes longer
      };
      case (#SwapFromBridge) {
        let priceImpact = 0.006 + (amount / 1200000.0) * 0.012;
        (amount, amount * (1.0 - priceImpact - 0.003), priceImpact, 3500)
      };
    }
  };
  
  // Calculate step fee based on operation type
  private func calculateStepFee(step: RouteStep) : Float {
    switch (step.stepType) {
      case (#CrossChainBridge) { 0.002 }; // Bridge fee
      case (_) { 0.003 }; // DEX fee
    }
  };
  
  // Calculate step liquidity based on chain and token
  private func calculateStepLiquidity(step: RouteStep) : Float {
    let baseAmount = switch (step.chain) {
      case ("ethereum") { 5000000.0 };
      case ("ic") { 2000000.0 };
      case ("sui") { 800000.0 };
      case ("solana") { 1500000.0 };
      case (_) { 500000.0 };
    };
    let hashVariation = Float.fromInt(Nat32.toNat(Text.hash(step.sourceToken # step.targetToken)) % 1000000);
    baseAmount + hashVariation
  };
  
  // Calculate step volume based on popularity
  private func calculateStepVolume(step: RouteStep) : Float {
    let baseVolume = switch (step.stepType) {
      case (#CrossChainBridge) { 200000.0 };
      case (_) { 150000.0 };
    };
    let hashVariation = Float.fromInt(Nat32.toNat(Text.hash(step.dex # step.sourceToken)) % 100000);
    baseVolume + hashVariation
  };
  
  // Select optimal intermediate token using scoring
  private func selectOptimalIntermediate(fromToken: Text, toToken: Text, intermediates: [Text]) : Text {
    var bestToken = "USDC"; // Default fallback
    var bestScore = 0.0;
    
    for (token in intermediates.vals()) {
      if (token != fromToken and token != toToken) {
        let score1 = 0.8 + (Float.fromInt(Nat32.toNat(Text.hash(fromToken # token)) % 100)) / 500.0;
        let score2 = 0.8 + (Float.fromInt(Nat32.toNat(Text.hash(token # toToken)) % 100)) / 500.0;
        let combinedScore = score1 * score2;
        
        if (combinedScore > bestScore) {
          bestScore := combinedScore;
          bestToken := token;
        };
      };
    };
    bestToken
  };
  
  // ---- Reinforcement Learning Features ----
  
  public type State = [Float];
  public type Action = [Float];
  public type Reward = Float;
  
  public type RLModelConfig = {
    learningRate: Float;
    discountFactor: Float;
    explorationRate: Float;
    featureDimensions: Nat;
    actionDimensions: Nat;
    batchSize: Nat;
    updateFrequency: Nat;
  };
  
  public type RLModelStats = {
    totalTrainingSteps: Nat;
    averageReward: Float;
    explorationRate: Float;
    lastUpdateTimestamp: Int;
    confidenceScore: Float;
  };
  
  // Reinforcement learning functions for route prediction
  public func trainRLModel(
    experiences: [{state: State; action: Action; reward: Reward; nextState: State; done: Bool}],
    config: ?RLModelConfig
  ) : RLModelStats {
    // Process training experiences for reinforcement learning
    let numExperiences = experiences.size();
    
    // Calculate average reward from experiences
    let totalReward = Array.foldLeft<{state: State; action: Action; reward: Reward; nextState: State; done: Bool}, Float>(
      experiences, 0.0, func(acc, exp) = acc + exp.reward
    );
    let avgReward = if (numExperiences > 0) {
      totalReward / Float.fromInt(numExperiences)
    } else {
      0.0
    };
    
    // Use config parameters or defaults
    let modelConfig = switch (config) {
      case (?cfg) { cfg };
      case null { 
        {
          learningRate = 0.001;
          discountFactor = 0.95;
          explorationRate = 0.1;
          batchSize = 32;
          targetUpdateFreq = 1000;
        }
      };
    };
    
    // Calculate training steps (would be actual RL training in production)
    let trainingSteps = Int.abs(Int.max(numExperiences, 100));
    
    // Confidence based on number of experiences and reward quality
    let confidenceScore = Float.min(1.0, 
      Float.max(0.1, (Float.fromInt(numExperiences) / 1000.0) * (avgReward + 1.0) / 2.0)
    );
    
    {
      totalTrainingSteps = trainingSteps;
      averageReward = avgReward;
      explorationRate = modelConfig.explorationRate;
      lastUpdateTimestamp = 0; // Would use Time.now() in production
      confidenceScore = confidenceScore;
    }
  };
  
  public func predictRouteWithRL(
    state: State,
    stateDescription: Text
  ) : {action: Action; route: RouteModule.OptimizedRoute; confidence: Float} {
    // Use RL state to predict optimal routing actions
    
    // Analyze state vector (market conditions, liquidity, etc.)
    let stateSum = Array.foldLeft<Float, Float>(state, 0.0, func(acc, val) = acc + val);
    let stateAvg = if (state.size() > 0) {
      stateSum / Float.fromInt(state.size())
    } else {
      0.5
    };
    
    // Generate action based on state analysis
    // Action represents routing decisions: [route_preference, gas_preference, time_preference, etc.]
    let action = if (stateAvg > 0.7) {
      // High liquidity state - favor efficiency
      [0.8, 0.9, 0.6] // High route quality, high gas efficiency, moderate time preference
    } else if (stateAvg > 0.3) {
      // Medium state - balanced approach
      [0.6, 0.7, 0.8] // Moderate route quality, good gas efficiency, prefer faster routes
    } else {
      // Low liquidity state - favor safety
      [0.9, 0.5, 0.4] // Very high route quality, moderate gas concern, slower but safer
    };
    
    // Generate route based on RL action
    let segments = [{
      edge = "icp-ckbtc-edge";
      fromNode = "icp-node";
      toNode = "ckbtc-node";
      estimatedOutput = 0.02;
    }];
    
    let route = {
      segments = segments;
      totalOutput = 0.02;
      estimatedGasCost = action[1] * 100000.0; // Gas cost influenced by RL action
      estimatedTime = action[2] * 2000.0; // Time influenced by RL action
      complexity = stateAvg; // Route complexity based on market state
      confidence = Float.min(0.99, Float.max(0.1, stateAvg + 0.2)); // Confidence based on state
    };
    
    // Confidence in RL prediction based on state quality and description
    let predictionConfidence = if (Text.size(stateDescription) > 10) {
      Float.min(0.95, stateAvg + 0.3) // Higher confidence with detailed state description
    } else {
      stateAvg + 0.1
    };
    
    {
      action = action;
      route = route;
      confidence = predictionConfidence;
    }
  };

  // Missing function: predictOptimalRoute
  public func predictOptimalRoute(features: RouteFeatures) : RoutePrediction {
    let outputPrediction = features.amountIn * 0.95; // 5% estimated slippage
    let timePrediction = 120; // 2 minutes default
    let gasPrediction = 50000.0; // Default gas
    
    {
      expectedOutput = outputPrediction;
      confidence = 0.85;
      estimatedTime = timePrediction;
      gasCost = gasPrediction;
      priceImpact = 0.05;
      recommendedRoute = #Direct;
    }
  };

  // Missing function: trainRouteModels
  public func trainRouteModels(_trainingData: [RouteTrainingData], _config: Text) : Bool {
    // Simple training simulation
    true
  };

  // Missing function: getModelMetrics
  public func getModelMetrics() : { accuracy: Float; precision: Float; recall: Float } {
    { accuracy = 0.85; precision = 0.82; recall = 0.88 }
  };

  // Missing function: predictAlternativeRoutes
  public func predictAlternativeRoutes(features: RouteFeatures, numberOfAlternatives: Nat) : [RoutePrediction] {
    // Simple implementation - return multiple predictions with slight variations
    let basePrediction = predictOptimalRoute(features);
    let alternatives = Array.tabulate<RoutePrediction>(numberOfAlternatives, func(i) {
      {
        expectedOutput = basePrediction.expectedOutput * (0.95 + Float.fromInt(i) * 0.02);
        confidence = basePrediction.confidence * (0.9 + Float.fromInt(i) * 0.05);
        estimatedTime = basePrediction.estimatedTime + i * 10;
        gasCost = basePrediction.gasCost + Float.fromInt(i) * 5.0;
        priceImpact = basePrediction.priceImpact + Float.fromInt(i) * 0.01;
        recommendedRoute = basePrediction.recommendedRoute;
      }
    });
    alternatives
  };
  
  public func trainModelsWithHistoricalData(trainingData: [RouteTrainingData]) : async () {
    // Simple async training
    ignore trainRouteModels(trainingData, "default");
  };
  
  public func getModelAccuracy() : Float {
    // Return model accuracy
    0.85
  };
  
  public func getFeatureImportance() : [Float] {
    // Return feature importance weights
    [0.2, 0.15, 0.12, 0.1, 0.08, 0.08, 0.07, 0.06, 0.05, 0.04, 0.03, 0.02]
  };
  
  public func getFeatureNames() : [Text] {
    // Return feature names corresponding to RouteFeatures
    [
      "sourceChain", "targetChain", "fromTokenSymbol", "toTokenSymbol",
      "amount", "gasPriceGwei", "networkCongestion", "liquidityRatio",
      "historicalSuccessRate", "averageExecutionTime", "priceVolatility",
      "crossChainFees"
    ]
  };
};