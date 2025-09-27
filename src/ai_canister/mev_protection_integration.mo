// MEV Protection Integration Module
// Integrates MEV protection into main swap flows

import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

// Import related modules
import AdvancedMultiHopRouting "./advanced_multi_hop_routing";
import MevProtection "./mev_protection";
import RouteObfuscation "./route_obfuscation";
import MevAttackDetection "./mev_attack_detection";
import PrivatePools "./private_pools";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  public type Token = AdvancedMultiHopRouting.Token;
  public type MultiHopRoute = AdvancedMultiHopRouting.MultiHopRoute;
  
  public type MevProtectionLevel = MevProtection.MevProtectionLevel;
  
  public type MevProtectionConfig = {
    enableMevProtection : Bool;
    protectionLevel : ?MevProtectionLevel; // If null, auto-select based on risk
    autoAdaptLevel : Bool; // Automatically adjust level based on transaction size
    preferPrivatePools : Bool; // Whether to prefer private pools when available
    valueThresholds : {
      // USD thresholds for different protection levels
      minimalProtectionThreshold : Float;
      standardProtectionThreshold : Float;
      aggressiveProtectionThreshold : Float;
    };
  };
  
  public type ProtectedSwapResult = {
    success : Bool;
    outputAmount : Float;
    effectivePrice : Float;
    protectionApplied : {
      level : Text;
      routeSplitCount : Nat;
      usedPrivatePool : Bool;
      timeDelay : Nat; // in seconds
      decoyOperationsUsed : Nat;
    };
    fees : {
      tradingFees : Float;
      protectionPremium : Float;
      gasCosts : Float;
    };
    executionDetails : {
      startTime : Time.Time;
      endTime : Time.Time;
      steps : Nat;
      routeModifications : Text;
    };
  };

  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Main entry point for protected swap execution
  public func executeProtectedSwap(
    sourceToken : Token,
    destinationToken : Token,
    amount : Float,
    config : MevProtectionConfig
  ) : async Result.Result<ProtectedSwapResult, Text> {
    try {
      // Step 1: Find the optimal route
      let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(
        sourceToken,
        destinationToken,
        {
          amount = amount;
          maxHops = 4;
          includeCrossChain = true;
          optimizationStrategy = #balanced;
          maxSlippage = 0.5;
          deadline = ?(Time.now() + 3600000000000); // 1 hour
        }
      );
      
      // Step 2: Calculate USD value for protection level determination
      let estimatedUsdValue = estimateUsdValue(sourceToken, amount);
      
      // Step 3: Analyze MEV threat if protection is enabled
      if (not config.enableMevProtection) {
        // Execute swap without protection
        let result = await executeStandardSwap(route);
        return #ok(result);
      };
      
      // Step 4: Get protection level
      let protectionLevel = getEffectiveProtectionLevel(
        config, 
        estimatedUsdValue
      );
      
      // Step 5: Analyze MEV threat
      let threatAnalysis = await MevAttackDetection.analyzeMevThreat(
        route,
        estimatedUsdValue
      );
      
      Debug.print("MEV Threat Analysis: Risk Score " # Float.toText(threatAnalysis.overallRiskScore));
      
      // Step 6: Determine if we should use private pools
      let privatePoolRoute = if (config.preferPrivatePools) {
        await tryPrivatePoolRoute(sourceToken, destinationToken, amount);
      } else {
        null;
      };
      
      // Step 7: Apply MEV protection and execute
      let finalRoute = switch (privatePoolRoute) {
        case (?privateRoute) {
          // Use private pool if available
          Debug.print("Using private pool route");
          await executePrivatePoolSwap(privateRoute);
        };
        case (null) {
          // Apply standard MEV protection
          Debug.print("Applying MEV protection level: " # debug_show(protectionLevel));
          await executeMevProtectedSwap(route, protectionLevel, threatAnalysis);
        };
      };
      
      #ok(finalRoute);
    } catch (e) {
      #err("Failed to execute protected swap: " # Error.message(e));
    };
  };
  
  // Check if protection is recommended for a route
  public func isProtectionRecommended(
    route : MultiHopRoute,
    amountUsd : Float
  ) : async Bool {
    let threatAnalysis = await MevAttackDetection.analyzeMevThreat(
      route,
      amountUsd
    );
    
    // Protection is recommended if risk score is above 0.3 or value is high
    threatAnalysis.overallRiskScore > 0.3 or amountUsd > 10000.0;
  };
  
  // Get protection recommendation with explanation
  public func getProtectionRecommendation(
    route : MultiHopRoute,
    amountUsd : Float
  ) : async {
    recommendedLevel : MevProtectionLevel;
    explanation : Text;
    riskFactors : [Text];
    estimatedCostIncrease : Float; // Percentage
  } {
    let threatAnalysis = await MevAttackDetection.analyzeMevThreat(
      route,
      amountUsd
    );
    
    let riskFactors = Array.map<MevAttackDetection.MevAttackVectorInfo, Text>(
      threatAnalysis.detectedVectors,
      func (v) {
        debug_show(v.attackType) # ": " # v.description;
      }
    );
    
    let explanation = if (threatAnalysis.overallRiskScore > 0.7) {
      "High MEV risk detected. Aggressive protection strongly recommended due to high value and risk factors."
    } else if (threatAnalysis.overallRiskScore > 0.4) {
      "Moderate MEV risk detected. Standard protection recommended to mitigate potential value extraction."
    } else if (threatAnalysis.overallRiskScore > 0.2) {
      "Low MEV risk detected. Minimal protection recommended for basic protection."
    } else {
      "Very low MEV risk. Protection optional for this transaction."
    };
    
    // Estimate cost increase based on protection level
    let costIncrease = switch (threatAnalysis.recommendedProtectionLevel) {
      case (#minimal) { 2.0 };
      case (#standard) { 5.0 };
      case (#aggressive) { 10.0 };
      case (#custom(_)) { 5.0 };
    };
    
    {
      recommendedLevel = threatAnalysis.recommendedProtectionLevel;
      explanation = explanation;
      riskFactors = riskFactors;
      estimatedCostIncrease = costIncrease;
    };
  };

  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Execute a swap without MEV protection
  private func executeStandardSwap(route : MultiHopRoute) : async ProtectedSwapResult {
    // In a real implementation, this would execute the swap through normal channels
    // For now, simulate a successful swap
    
    let startTime = Time.now();
    let executionTime = 3_000_000_000; // 3 seconds in nanoseconds
    
    // Simulate waiting for execution
    let endTime = startTime + executionTime;
    
    {
      success = true;
      outputAmount = route.outputAmount;
      effectivePrice = route.outputAmount / route.inputAmount;
      protectionApplied = {
        level = "None";
        routeSplitCount = 1;
        usedPrivatePool = false;
        timeDelay = 0;
        decoyOperationsUsed = 0;
      };
      fees = {
        tradingFees = route.inputAmount * 0.003; // 0.3% trading fee
        protectionPremium = 0.0;
        gasCosts = route.estimatedGasCost;
      };
      executionDetails = {
        startTime = startTime;
        endTime = endTime;
        steps = 1;
        routeModifications = "None";
      };
    };
  };
  
  // Try to use a private pool route if available
  private func tryPrivatePoolRoute(
    sourceToken : Token,
    destinationToken : Token,
    amount : Float
  ) : async ?MultiHopRoute {
    // Find private pools for the token pair
    let availablePools = PrivatePools.findPrivatePoolsForPair(
      sourceToken,
      destinationToken
    );
    
    if (availablePools.size() > 0) {
      // Use the first available pool
      await PrivatePools.createPrivatePoolRoute(
        sourceToken,
        destinationToken,
        amount,
        availablePools[0]
      );
    } else {
      null;
    };
  };
  
  // Execute a swap through a private pool
  private func executePrivatePoolSwap(route : MultiHopRoute) : async ProtectedSwapResult {
    // Get the private pool info - assuming it's stored in the first hop's pool
    let poolId = route.hops[0].pool.id;
    let privatePool = Option.get(
      PrivatePools.getPrivatePoolById(poolId),
      {
        id = poolId;
        name = "Unknown Private Pool";
        supportedTokens = [];
        privacyLevel = #standard;
        usageFee = 0.05;
        minTradingAmount = 0.0;
        maxTradingAmount = null;
        averageSlippage = 0.001;
        chain = route.sourceChain;
        accessType = #permissionless;
        provider = {
          name = "Unknown Provider";
          reputation = 0.5;
          url = null;
        };
      }
    );
    
    // Execute the private swap
    let swapResult = await PrivatePools.executePrivatePoolSwap(
      route,
      privatePool
    );
    
    // Convert to standard result format
    {
      success = swapResult.success;
      outputAmount = swapResult.outputAmount;
      effectivePrice = swapResult.effectivePrice;
      protectionApplied = {
        level = debug_show(privatePool.privacyLevel);
        routeSplitCount = 1;
        usedPrivatePool = true;
        timeDelay = 0;
        decoyOperationsUsed = 0;
      };
      fees = {
        tradingFees = swapResult.feesPaid.poolFee;
        protectionPremium = swapResult.feesPaid.privacyFee;
        gasCosts = swapResult.feesPaid.networkFee;
      };
      executionDetails = {
        startTime = swapResult.executionTime - 2_000_000_000; // Estimate start time
        endTime = swapResult.executionTime;
        steps = 1;
        routeModifications = "Routed through private pool: " # privatePool.name;
      };
    };
  };
  
  // Execute a swap with MEV protection
  private func executeMevProtectedSwap(
    route : MultiHopRoute,
    protectionLevel : MevProtectionLevel,
    threatAnalysis : MevAttackDetection.MevThreatAnalysis
  ) : async ProtectedSwapResult {
    // Apply MEV protection
    let protectedRoute = await MevProtection.protectRouteFromMev(
      route,
      protectionLevel,
      null // No custom strategies
    );
    
    // In a real implementation, this would execute the protected routes
    // For now, simulate a successful protected execution
    
    let startTime = Time.now();
    
    // Apply different delays based on protection level
    let baseDelaySeconds = switch (protectionLevel) {
      case (#minimal) { 3 };
      case (#standard) { 8 };
      case (#aggressive) { 15 };
      case (#custom(settings)) { 
        Nat.fromIntWrap(Float.toInt(settings.timeShifting * 20.0));
      };
    };
    
    let delayNs = baseDelaySeconds * 1_000_000_000;
    let endTime = startTime + delayNs;
    
    // Calculate fees
    let baseFees = route.inputAmount * 0.003; // 0.3% base trading fee
    
    let protectionPremium = switch (protectionLevel) {
      case (#minimal) { baseFees * 0.1 }; // +10%
      case (#standard) { baseFees * 0.25 }; // +25%
      case (#aggressive) { baseFees * 0.5 }; // +50%
      case (#custom(_)) { baseFees * 0.3 }; // +30%
    };
    
    let estimatedGasCosts = protectedRoute.estimatedProtectionImpact.gasCostImpact + route.estimatedGasCost;
    
    // Create result with protection details
    let protectionLevelText = switch (protectionLevel) {
      case (#minimal) { "Minimal" };
      case (#standard) { "Standard" };
      case (#aggressive) { "Aggressive" };
      case (#custom(_)) { "Custom" };
    };
    
    {
      success = true;
      outputAmount = route.outputAmount * (1.0 - protectedRoute.estimatedProtectionImpact.slippageImpact);
      effectivePrice = route.outputAmount * (1.0 - protectedRoute.estimatedProtectionImpact.slippageImpact) / route.inputAmount;
      protectionApplied = {
        level = protectionLevelText;
        routeSplitCount = protectedRoute.protectedRoutes.size();
        usedPrivatePool = false;
        timeDelay = baseDelaySeconds;
        decoyOperationsUsed = if (protectionLevel == #aggressive) { 2 } else { 0 };
      };
      fees = {
        tradingFees = baseFees;
        protectionPremium = protectionPremium;
        gasCosts = estimatedGasCosts;
      };
      executionDetails = {
        startTime = startTime;
        endTime = endTime;
        steps = protectedRoute.executionPlan.steps.size();
        routeModifications = "Applied " # protectionLevelText # " MEV protection with " # 
                             Nat.toText(protectedRoute.protectedRoutes.size()) # " route segments";
      };
    };
  };
  
  // Get effective protection level based on config and value
  private func getEffectiveProtectionLevel(
    config : MevProtectionConfig,
    valueUsd : Float
  ) : MevProtectionLevel {
    // Use explicitly specified level if provided
    switch (config.protectionLevel) {
      case (?level) { 
        if (not config.autoAdaptLevel) {
          return level; // Use specified level without adaptation
        };
      };
      case (null) { /* continue to auto-selection */ };
    };
    
    // Auto-select or adapt based on value
    if (valueUsd >= config.valueThresholds.aggressiveProtectionThreshold) {
      #aggressive;
    } else if (valueUsd >= config.valueThresholds.standardProtectionThreshold) {
      #standard;
    } else if (valueUsd >= config.valueThresholds.minimalProtectionThreshold) {
      #minimal;
    } else {
      // Below minimal threshold, but still use minimal if enabled
      if (config.enableMevProtection) {
        #minimal;
      } else {
        #minimal; // Default fallback
      };
    };
  };
  
  // Estimate USD value of the input token
  private func estimateUsdValue(token : Token, amount : Float) : Float {
    // In a real implementation, this would query an oracle for prices
    // For now, use simplified price estimates for common tokens
    
    let symbol = Text.map(token.symbol, Char.toUpper);
    
    let estimatedUsdPrice = switch (symbol) {
      case ("ETH" or "WETH") { 2500.0 };
      case ("BTC" or "WBTC") { 35000.0 };
      case ("USDC" or "USDT" or "DAI") { 1.0 };
      case ("MATIC") { 0.75 };
      case ("SOL") { 100.0 };
      case (_) { 10.0 }; // Default fallback
    };
    
    amount * estimatedUsdPrice;
  };
};
