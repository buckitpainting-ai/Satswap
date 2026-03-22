// AI DATA INTEGRATION SYSTEM FOR CHAIN-KEY ARCHITECTURE
// Powers Zenswap's revolutionary machine learning with NEXUS AI integration
// Processes chain-key routing data, NEXUS optimization, and cross-chain indexer insights

import Debug "mo:base/Debug";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Time "mo:base/Time";
import HashMap "mo:base/HashMap";
import Text "mo:base/Text";
import Principal "mo:base/Principal";
import Buffer "mo:base/Buffer";
import Iter "mo:base/Iter";

module AIDataIntegration {

  // ============================================================================
  // CHAIN-KEY AI DATA TYPES
  // ============================================================================
  
  public type ChainKeySwapRequest = {
    fromToken: Principal;
    toToken: Principal;
    amount: Nat;
    user: Principal;
    routingTier: RoutingTier;           // Which tier was used
    nexusOptimized: Bool;               // Used NEXUS AI optimization
    estimatedOutput: Nat;
    cyclesBudget: Nat;                  // ICP cycles allocated
  };
  
  public type ChainKeySwapResult = {
    txId: Nat;
    amountIn: Nat;
    amountOut: Nat;
    success: Bool;
    executionTime: Nat;                 // Nanoseconds
    cyclesUsed: Nat;                    // Actual ICP cycles consumed
    route: [RouteStep];                 // Detailed routing path
    tier: RoutingTier;                  // Primary tier used
    priceImpact: Float;                 // Actual price impact
    savingsAchieved: Float;             // Savings vs traditional DEX
  };
  
  public type RoutingTier = {
    #ChainKey;      // Internal ckToken routing
    #NexusAI;       // NEXUS AI optimized
    #CrossChain;    // Cross-chain indexer
    #Traditional;   // External DEX
  };
  
  public type RouteStep = {
    fromToken: Principal;
    toToken: Principal;
    routingSystem: Text;                // "ChainKey-Internal", "NEXUS-AI", etc.
    cyclesUsed: Nat;
    timeMs: Nat;
    priceImpact: Float;
  };
  
  public type NexusMarketCondition = {
    timestamp: Int;
    nexusTokenPrice: Float;             // NEXUS token current price
    nexusAIConfidence: Float;           // AI confidence level (0-1)
    chainKeyLiquidity: Float;           // ckToken liquidity levels
    crossChainVolume: Float;            // Cross-chain indexer volume
    icpCyclesCost: Float;               // Current ICP cycles price
    routingEfficiency: Float;           // System routing efficiency
    userSatisfactionScore: Float;       // User experience metric
  };
  
  public type ChainKeyUserPattern = {
    userId: Principal;
    preferredTier: RoutingTier;         // User's preferred routing tier
    nexusHoldings: Float;               // NEXUS token holdings
    avgTransactionSize: Nat;            // Average swap amount
    routingPreferences: {               // User routing preferences
      prioritizeSpeed: Bool;
      prioritizeCost: Bool;
      useNexusOptimization: Bool;
      acceptHigherSlippage: Bool;
    };
    successRate: Float;                 // Historical success rate
    avgSavings: Float;                  // Average savings achieved
  };

  // ============================================================================
  // NEXUS AI LEARNING PATTERNS
  // ============================================================================
  
  public type NexusAIInsight = {
    insightType: {
      #RouteOptimization;               // Route efficiency insights
      #PriceMovement;                   // Price prediction insights  
      #LiquidityShift;                  // Liquidity change patterns
      #UserBehavior;                    // User behavior patterns
      #SystemPerformance;               // Performance optimization
    };
    confidence: Float;                  // AI confidence (0-1)
    impact: Float;                      // Expected impact (0-1)
    recommendation: Text;               // AI recommendation text
    implementationCost: Nat;            // ICP cycles to implement
    expectedSavings: Float;             // Expected savings percentage
  };
  
  public type RouteOptimizationData = {
    fromToken: Principal;
    toToken: Principal;
    historicalRoutes: [ChainKeySwapResult];
    optimalTier: RoutingTier;
    avgSavings: Float;
    successRate: Float;
    userSatisfaction: Float;
    nexusAIRecommendation: ?NexusAIInsight;
  };

  // ============================================================================
  // AI DATA PROCESSING ENGINE
  // ============================================================================
  
  private var swapHistory = Buffer.Buffer<ChainKeySwapResult>(1000);
  private var marketConditions = Buffer.Buffer<NexusMarketCondition>(100);
  private var userPatterns = HashMap.HashMap<Principal, ChainKeyUserPattern>(100, Principal.equal, Principal.hash);
  private var aiInsights = Buffer.Buffer<NexusAIInsight>(50);
  
  /**
   * Process completed swap for AI learning
   */
  public func processSwapForAI(
    request: ChainKeySwapRequest,
    result: ChainKeySwapResult
  ) : async Result.Result<NexusAIInsight, Text> {
    
    try {
      // Store swap result for learning
      swapHistory.add(result);
      
      // Update user patterns
      updateUserPattern(request.user, request, result);
      
      // Generate AI insights from the swap
      let insight = await generateSwapInsight(request, result);
      aiInsights.add(insight);
      
      // Update market conditions if significant swap
      if (request.amount > 1000000) { // Large swap threshold
        await updateMarketConditions(result);
      };
      
      #ok(insight)
    } catch (error) {
      #err("AI processing failed: Error in data analysis")
    }
  };
  
  /**
   * Generate NEXUS AI insights from swap data
   */
  private func generateSwapInsight(
    request: ChainKeySwapRequest,
    result: ChainKeySwapResult
  ) : async NexusAIInsight {
    
    // Analyze routing efficiency
    let routingEfficiency = calculateRoutingEfficiency(result);
    let savingsAchieved = result.savingsAchieved;
    
    if (routingEfficiency > 0.9 and savingsAchieved > 50.0) {
      // High efficiency route - recommend to other users
      {
        insightType = #RouteOptimization;
        confidence = 0.95;
        impact = 0.8;
        recommendation = "Route via " # routingTierToText(result.tier) # " achieved " # 
                        Float.toText(savingsAchieved) # "% savings. Recommend for similar swaps.";
        implementationCost = 500000; // 0.0005 ICP to update routing preferences
        expectedSavings = savingsAchieved * 0.8; // 80% of achieved savings
      }
    } else if (result.tier == #Traditional and savingsAchieved < 10.0) {
      // Poor traditional route - suggest chain-key alternative
      {
        insightType = #RouteOptimization;
        confidence = 0.85;
        impact = 0.6;
        recommendation = "Traditional DEX used with low savings. Investigate chain-key or NEXUS AI alternatives.";
        implementationCost = 1000000; // 0.001 ICP for investigation
        expectedSavings = 40.0; // Expected 40% savings improvement
      }
    } else {
      // General optimization insight
      {
        insightType = #SystemPerformance;
        confidence = 0.7;
        impact = 0.4;
        recommendation = "Standard routing performance. Monitor for optimization opportunities.";
        implementationCost = 200000; // 0.0002 ICP for monitoring
        expectedSavings = 5.0; // Minor optimization expected
      }
    }
  };
  
  /**
   * Update user behavioral patterns
   */
  private func updateUserPattern(
    user: Principal,
    request: ChainKeySwapRequest,
    result: ChainKeySwapResult
  ) {
    switch (userPatterns.get(user)) {
      case (?existingPattern) {
        // Update existing pattern
        let updatedPattern = {
          userId = user;
          preferredTier = if (result.success and result.savingsAchieved > 30.0) {
            result.tier // Update preferred tier if successful
          } else {
            existingPattern.preferredTier
          };
          nexusHoldings = existingPattern.nexusHoldings; // Would be updated from NEXUS canister
          avgTransactionSize = (existingPattern.avgTransactionSize + request.amount) / 2;
          routingPreferences = {
            prioritizeSpeed = existingPattern.routingPreferences.prioritizeSpeed;
            prioritizeCost = result.savingsAchieved > 20.0; // Update based on savings
            useNexusOptimization = request.nexusOptimized and result.success;
            acceptHigherSlippage = existingPattern.routingPreferences.acceptHigherSlippage;
          };
          successRate = if (result.success) {
            Float.min(1.0, existingPattern.successRate * 0.9 + 0.1) // Weighted update
          } else {
            existingPattern.successRate * 0.95 // Slight decrease on failure
          };
          avgSavings = (existingPattern.avgSavings + result.savingsAchieved) / 2.0;
        };
        userPatterns.put(user, updatedPattern);
      };
      case null {
        // Create new pattern
        let newPattern = {
          userId = user;
          preferredTier = result.tier;
          nexusHoldings = 0.0; // Would query NEXUS canister
          avgTransactionSize = request.amount;
          routingPreferences = {
            prioritizeSpeed = result.executionTime < 5000000000; // Less than 5 seconds
            prioritizeCost = result.savingsAchieved > 20.0;
            useNexusOptimization = request.nexusOptimized;
            acceptHigherSlippage = result.priceImpact > 0.05; // More than 5%
          };
          successRate = if (result.success) { 1.0 } else { 0.0 };
          avgSavings = result.savingsAchieved;
        };
        userPatterns.put(user, newPattern);
      };
    }
  };

  // ============================================================================
  // NEXUS AI OPTIMIZATION RECOMMENDATIONS
  // ============================================================================
  
  /**
   * Get AI recommendations for route optimization
   */
  public func getNexusAIRouteRecommendation(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
    user: Principal
  ) : async Result.Result<{
    recommendedTier: RoutingTier;
    confidence: Float;
    expectedSavings: Float;
    reasoning: Text;
  }, Text> {
    
    try {
      // Get user pattern
      let userPattern = userPatterns.get(user);
      
      // Analyze historical data for this token pair
      let historicalData = getHistoricalRouteData(fromToken, toToken);
      
      // Get current market conditions
      let currentConditions = getCurrentMarketConditions();
      
      // Generate recommendation based on chain-key system
      let recommendation = if (isChainKeyPair(fromToken, toToken)) {
        // Chain-key tokens - recommend tier 1
        {
          recommendedTier = #ChainKey;
          confidence = 0.95;
          expectedSavings = 80.0;
          reasoning = "Chain-key routing offers ultra-low costs and high efficiency for ckToken pairs";
        }
      } else if (hasNexusOptimization(fromToken, toToken)) {
        // NEXUS optimization available
        {
          recommendedTier = #NexusAI;
          confidence = 0.88;
          expectedSavings = 65.0;
          reasoning = "NEXUS AI optimization available for this token pair with strong historical performance";
        }
      } else if (hasCrossChainIndexerRoute(fromToken, toToken)) {
        // Cross-chain indexer route
        {
          recommendedTier = #CrossChain;
          confidence = 0.75;
          expectedSavings = 40.0;
          reasoning = "Cross-chain indexer provides alternative routing with moderate savings";
        }
      } else {
        // Fall back to traditional
        {
          recommendedTier = #Traditional;
          confidence = 0.60;
          expectedSavings = 0.0;
          reasoning = "Traditional DEX routing required - no chain-key or NEXUS optimization available";
        }
      };
      
      #ok(recommendation)
    } catch (error) {
      #err("AI recommendation failed: Error in analysis")
    }
  };
  
  /**
   * Get system-wide optimization insights
   */
  public func getSystemOptimizationInsights() : async [NexusAIInsight] {
    let recentInsights = Buffer.Buffer<NexusAIInsight>(20);
    
    // Analyze recent swap data for patterns
    let recentSwaps = getRecentSwaps(100); // Last 100 swaps
    
    // Chain-key adoption insight
    let chainKeyUsage = calculateChainKeyUsageRate(recentSwaps);
    if (chainKeyUsage < 0.6) { // Less than 60% chain-key usage
      recentInsights.add({
        insightType = #SystemPerformance;
        confidence = 0.9;
        impact = 0.8;
        recommendation = "Chain-key usage at " # Float.toText(chainKeyUsage * 100.0) # 
                        "%. Promote chain-key routing for better efficiency.";
        implementationCost = 2000000; // 0.002 ICP for promotion
        expectedSavings = 30.0;
      });
    };
    
    // NEXUS optimization insight
    let nexusSuccessRate = calculateNexusSuccessRate(recentSwaps);
    if (nexusSuccessRate > 0.9) { // High NEXUS success rate
      recentInsights.add({
        insightType = #RouteOptimization;
        confidence = 0.95;
        impact = 0.9;
        recommendation = "NEXUS AI achieving " # Float.toText(nexusSuccessRate * 100.0) # 
                        "% success rate. Expand NEXUS routing coverage.";
        implementationCost = 5000000; // 0.005 ICP for expansion
        expectedSavings = 50.0;
      });
    };
    
    Buffer.toArray(recentInsights)
  };

  // ============================================================================
  // UTILITY AND HELPER FUNCTIONS
  // ============================================================================
  
  private func calculateRoutingEfficiency(result: ChainKeySwapResult) : Float {
    // Higher efficiency for lower cycles, faster execution, lower slippage
    let cycleScore = 1.0 - Float.min(1.0, Float.fromInt(result.cyclesUsed) / 10000000.0);
    let timeScore = 1.0 - Float.min(1.0, Float.fromInt(result.executionTime) / 20000000000.0);
    let slippageScore = 1.0 - Float.min(1.0, result.priceImpact / 0.1);
    
    (cycleScore * 0.4) + (timeScore * 0.3) + (slippageScore * 0.3)
  };
  
  private func routingTierToText(tier: RoutingTier) : Text {
    switch (tier) {
      case (#ChainKey) { "Chain-Key" };
      case (#NexusAI) { "NEXUS-AI" };
      case (#CrossChain) { "Cross-Chain" };
      case (#Traditional) { "Traditional" };
    }
  };
  
  private func isChainKeyPair(fromToken: Principal, toToken: Principal) : Bool {
    let chainKeyTokens = [
      "gw5zd-ziaaa-aaaan-qz5tq-cai", // ckBTC
      "h3t5n-waaaa-aaaan-qz5ua-cai", // ckETH
      "h4s3z-3yaaa-aaaan-qz5uq-cai", // ckSOL
      "hvrqf-nqaaa-aaaan-qz5va-cai", // ckUSDC
      "ryjl3-tyaaa-aaaaa-aaaba-cai", // ICP
    ];
    
    let fromText = Principal.toText(fromToken);
    let toText = Principal.toText(toToken);
    
    Array.find<Text>(chainKeyTokens, func(token) = token == fromText) != null and
    Array.find<Text>(chainKeyTokens, func(token) = token == toText) != null
  };
  
  private func hasNexusOptimization(fromToken: Principal, toToken: Principal) : Bool {
    let nexusPrincipal = "vzfue-giaaa-aaaao-a4oya-cai";
    Principal.toText(fromToken) == nexusPrincipal or Principal.toText(toToken) == nexusPrincipal
  };
  
  private func hasCrossChainIndexerRoute(fromToken: Principal, toToken: Principal) : Bool {
    // Cross-chain indexer supports ckTokens and major tokens
    isChainKeyPair(fromToken, toToken) // Simplified check
  };
  
  private func updateMarketConditions(result: ChainKeySwapResult) : async () {
    let condition = {
      timestamp = Time.now();
      nexusTokenPrice = 1.0; // Would query NEXUS canister
      nexusAIConfidence = result.tier == #NexusAI and result.success ? 0.9 : 0.7;
      chainKeyLiquidity = 0.8; // Would query chain-key ledgers
      crossChainVolume = Float.fromInt(result.amountIn);
      icpCyclesCost = Float.fromInt(result.cyclesUsed) / Float.fromInt(result.amountIn);
      routingEfficiency = calculateRoutingEfficiency(result);
      userSatisfactionScore = if (result.savingsAchieved > 30.0) { 0.9 } else { 0.7 };
    };
    
    marketConditions.add(condition);
    
    // Keep only recent conditions (last 100)
    if (marketConditions.size() > 100) {
      let recent = Buffer.Buffer<NexusMarketCondition>(100);
      for (i in Iter.range(marketConditions.size() - 100, marketConditions.size() - 1)) {
        recent.add(marketConditions.get(i));
      };
      marketConditions := recent;
    };
  };
  
  private func getCurrentMarketConditions() : ?NexusMarketCondition {
    if (marketConditions.size() > 0) {
      ?marketConditions.get(marketConditions.size() - 1)
    } else {
      null
    }
  };
  
  private func getHistoricalRouteData(fromToken: Principal, toToken: Principal) : [ChainKeySwapResult] {
    Array.filter<ChainKeySwapResult>(
      Buffer.toArray(swapHistory),
      func(result) = {
        Array.find<RouteStep>(result.route, func(step) = 
          step.fromToken == fromToken and step.toToken == toToken
        ) != null
      }
    )
  };
  
  private func getRecentSwaps(count: Nat) : [ChainKeySwapResult] {
    let size = swapHistory.size();
    if (size <= count) {
      Buffer.toArray(swapHistory)
    } else {
      let recent = Buffer.Buffer<ChainKeySwapResult>(count);
      for (i in Iter.range(size - count, size - 1)) {
        recent.add(swapHistory.get(i));
      };
      Buffer.toArray(recent)
    }
  };
  
  private func calculateChainKeyUsageRate(swaps: [ChainKeySwapResult]) : Float {
    if (swaps.size() == 0) { return 0.0 };
    
    let chainKeySwaps = Array.filter<ChainKeySwapResult>(swaps, func(swap) = swap.tier == #ChainKey);
    Float.fromInt(chainKeySwaps.size()) / Float.fromInt(swaps.size())
  };
  
  private func calculateNexusSuccessRate(swaps: [ChainKeySwapResult]) : Float {
    let nexusSwaps = Array.filter<ChainKeySwapResult>(swaps, func(swap) = swap.tier == #NexusAI);
    if (nexusSwaps.size() == 0) { return 0.0 };
    
    let successfulNexusSwaps = Array.filter<ChainKeySwapResult>(nexusSwaps, func(swap) = swap.success);
    Float.fromInt(successfulNexusSwaps.size()) / Float.fromInt(nexusSwaps.size())
  };

  // ============================================================================
  // PUBLIC DATA ACCESS METHODS
  // ============================================================================
  
  public func getUserPattern(user: Principal) : ?ChainKeyUserPattern {
    userPatterns.get(user)
  };
  
  public func getSwapHistoryStats() : {
    totalSwaps: Nat;
    chainKeySwaps: Nat;
    nexusSwaps: Nat;
    avgSavings: Float;
    successRate: Float;
  } {
    let allSwaps = Buffer.toArray(swapHistory);
    let chainKeySwaps = Array.filter<ChainKeySwapResult>(allSwaps, func(s) = s.tier == #ChainKey);
    let nexusSwaps = Array.filter<ChainKeySwapResult>(allSwaps, func(s) = s.tier == #NexusAI);
    let successfulSwaps = Array.filter<ChainKeySwapResult>(allSwaps, func(s) = s.success);
    
    let totalSavings = Array.foldLeft<ChainKeySwapResult, Float>(
      allSwaps, 0.0, func(acc, swap) = acc + swap.savingsAchieved
    );
    
    {
      totalSwaps = allSwaps.size();
      chainKeySwaps = chainKeySwaps.size();
      nexusSwaps = nexusSwaps.size();
      avgSavings = if (allSwaps.size() > 0) { totalSavings / Float.fromInt(allSwaps.size()) } else { 0.0 };
      successRate = if (allSwaps.size() > 0) { Float.fromInt(successfulSwaps.size()) / Float.fromInt(allSwaps.size()) } else { 0.0 };
    }
  };

}