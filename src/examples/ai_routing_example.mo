// Example of using the AI-enhanced nexus routing helpers
import Debug "mo:base/Debug";
import Principal "mo:base/Principal";
import NexusRoutingHelpers "../zenswap/nexus-routing-helpers";
import AIRoutingHelpers "../zenswap/nexus-routing-helpers-ai-functions";

actor {
  // Example: Get optimal route with AI predictions
  public func getOptimalRouteExample(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat
  ) : async {
    route: NexusRoutingHelpers.NexusRoute;
    aiSuggestions: {
      optimalHops: Nat;
      liquidityData: {
        liquidity: Float;
        volume: Float;
        volatilityFrom: Float;
        volatilityTo: Float;
        estimatedSlippage: Float;
        liquidityScore: Float;
        directPoolExists: Bool;
      };
      networkMetrics: {
        marketTrend: Float;
        gasPrice: Float;
        congestion: Float;
        executionTimeMultiplier: Float;
        reliabilityFactor: Float;
      };
      priceImpact: {
        impactPercentage: Float;
        volatilityImpact: Float;
        liquidityRatio: Float;
      };
    };
  } {
    Debug.print("Calculating optimal route with AI predictions...");
    
    // Get the nexus token canister
    let nexusTokenCanister = "rrkah-fqaaa-aaaaa-aaaaq-cai"; // Example canister ID
    
    // Calculate the optimal route using AI-enhanced routing
    let route = await NexusRoutingHelpers.calculateNexusRoute(
      fromToken,
      toToken,
      amount,
      1_000_000, // Example liquidity threshold
      nexusTokenCanister
    );
    
    // Get additional AI insights for UI display or analytics
    let fromTokenSymbol = Principal.toText(fromToken);
    let toTokenSymbol = Principal.toText(toToken);
    
    let optimalHops = await AIRoutingHelpers.getOptimalHopCount(fromToken, toToken, amount);
    let liquidityData = await AIRoutingHelpers.getLiquidityDataForTokenPair(fromTokenSymbol, toTokenSymbol);
    let networkMetrics = await AIRoutingHelpers.getEnhancedNetworkMetrics(fromTokenSymbol, toTokenSymbol);
    let priceImpact = await AIRoutingHelpers.analyzeRealTimePriceImpact(fromTokenSymbol, toTokenSymbol, amount);
    
    Debug.print("AI-enhanced route calculation complete!");
    Debug.print("Route type: " # AIRoutingHelpers.routeTypeToText(route.routeType));
    Debug.print("Expected output: " # debug_show(route.expectedOutput));
    Debug.print("Success probability: " # debug_show(route.successProbability));
    
    return {
      route = route;
      aiSuggestions = {
        optimalHops = optimalHops;
        liquidityData = liquidityData;
        networkMetrics = networkMetrics;
        priceImpact = priceImpact;
      };
    };
  };
  
  // Example: Get AI bridge recommendation for cross-chain operations
  public func getBridgeRecommendationExample(
    sourceChain: Text,
    destinationChain: Text,
    tokenSymbol: Text,
    amount: Float
  ) : async {
    bridgeName: Text;
    estimatedTime: Float;
    bridgeFee: Float;
    securityScore: Float;
  } {
    Debug.print("Getting AI bridge recommendation...");
    
    let bridgeRecommendation = await AIRoutingHelpers.getAIBridgeRecommendation(
      sourceChain,
      destinationChain,
      tokenSymbol,
      amount
    );
    
    Debug.print("AI bridge recommendation complete!");
    Debug.print("Recommended bridge: " # bridgeRecommendation.bridgeName);
    Debug.print("Security score: " # debug_show(bridgeRecommendation.securityScore));
    
    return bridgeRecommendation;
  };
}
