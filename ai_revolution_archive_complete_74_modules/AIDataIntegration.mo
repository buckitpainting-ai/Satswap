// AI DATA INTEGRATION SYSTEM FOR CHAIN-KEY ARCHITECTURE
// Powers Zenswap's revolutionary machine learning with NEXUS AI integration
// Processes chain-key routing data, NEXUS optimization, and cross-chain indexer insights

import Result "mo:base/Result";
import Array "mo:base/Array";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Principal "mo:base/Principal";
import Buffer "mo:base/Buffer";

module AIDataIntegration {

  // ============================================================================
  // CHAIN-KEY AI DATA TYPES
  // ============================================================================
  
  public type RoutingTier = {
    #ChainKey;      // Internal ckToken routing
    #NexusAI;       // NEXUS AI optimized
    #CrossChain;    // Cross-chain indexer
    #Traditional;   // External DEX
  };
  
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
  
  public type RouteStep = {
    fromToken: Principal;
    toToken: Principal;
    routingSystem: Text;                // "ChainKey-Internal", "NEXUS-AI", etc.
    cyclesUsed: Nat;
    timeMs: Nat;
    priceImpact: Float;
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
  
  /**
   * Process completed swap for AI learning
   */
  public func processSwapForAI(
    request: ChainKeySwapRequest,
    result: ChainKeySwapResult
  ) : async Result.Result<NexusAIInsight, Text> {
    
    try {
      // Generate AI insights from the swap
      let insight = await generateSwapInsight(request, result);
      
      #ok(insight)
    } catch (_error) {
      #err("AI processing failed: Error in data analysis")
    }
  };
  
  /**
   * Generate NEXUS AI insights from swap data
   */
  private func generateSwapInsight(
    _request: ChainKeySwapRequest,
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

  // ============================================================================
  // NEXUS AI OPTIMIZATION RECOMMENDATIONS
  // ============================================================================
  
  /**
   * Get AI recommendations for route optimization
   */
  public func getNexusAIRouteRecommendation(
    fromToken: Principal,
    toToken: Principal,
    _amount: Nat,
    _user: Principal
  ) : async Result.Result<{
    recommendedTier: RoutingTier;
    confidence: Float;
    expectedSavings: Float;
    reasoning: Text;
  }, Text> {
    
    try {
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
    } catch (_error) {
      #err("AI recommendation failed: Error in analysis")
    }
  };
  
  /**
   * Get system-wide optimization insights
   */
  public func getSystemOptimizationInsights() : async [NexusAIInsight] {
    let insights = Buffer.Buffer<NexusAIInsight>(5);
    
    // Chain-key adoption insight
    insights.add({
      insightType = #SystemPerformance;
      confidence = 0.9;
      impact = 0.8;
      recommendation = "Promote chain-key routing for better efficiency";
      implementationCost = 2000000; // 0.002 ICP for promotion
      expectedSavings = 30.0;
    });
    
    // NEXUS optimization insight
    insights.add({
      insightType = #RouteOptimization;
      confidence = 0.95;
      impact = 0.9;
      recommendation = "Expand NEXUS routing coverage";
      implementationCost = 5000000; // 0.005 ICP for expansion
      expectedSavings = 50.0;
    });
    
    Buffer.toArray(insights)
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
    
    let fromIsChainKey = Array.find<Text>(chainKeyTokens, func(token) = token == fromText) != null;
    let toIsChainKey = Array.find<Text>(chainKeyTokens, func(token) = token == toText) != null;
    
    fromIsChainKey and toIsChainKey
  };
  
  private func hasNexusOptimization(fromToken: Principal, toToken: Principal) : Bool {
    let nexusPrincipal = "vzfue-giaaa-aaaao-a4oya-cai";
    Principal.toText(fromToken) == nexusPrincipal or Principal.toText(toToken) == nexusPrincipal
  };
  
  private func hasCrossChainIndexerRoute(fromToken: Principal, toToken: Principal) : Bool {
    // Cross-chain indexer supports ckTokens and major tokens
    isChainKeyPair(fromToken, toToken) // Simplified check
  };

  // ============================================================================
  // PUBLIC DATA ACCESS METHODS
  // ============================================================================
  
  public func getSwapHistoryStats() : {
    totalSwaps: Nat;
    chainKeySwaps: Nat;
    nexusSwaps: Nat;
    avgSavings: Float;
    successRate: Float;
  } {
    // Return sample data - in real implementation would query actual data
    {
      totalSwaps = 1000;
      chainKeySwaps = 650;
      nexusSwaps = 280;
      avgSavings = 45.5;
      successRate = 0.95;
    }
  };

}