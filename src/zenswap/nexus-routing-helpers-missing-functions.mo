// Get user historical success rate based on past transactions
public func getUserHistoricalSuccessRate(
  fromTokenSymbol: Text,
  toTokenSymbol: Text
) : async Float {
  try {
    // Create request for historical success rate
    let request = {
      fromToken = fromTokenSymbol;
      toToken = toTokenSymbol;
      timeframe = 30 * 24 * 60 * 60 * 1000000000; // 30 days in nanoseconds
    };
    
    // Call the MLModels module to get historical success rate
    let historicalData = await MLModels.getUserHistoricalSuccessRate(request);
    
    return historicalData.successRate;
  } catch (error) {
    // Fallback to a default high success rate if AI call fails
    Debug.print("AI historical data fetch failed, using fallback: " # Error.message(error));
    return 0.95; // Default 95% success rate
  };
};

// Get AI bridge recommendation for cross-chain operations
public func getAIBridgeRecommendation(
  sourceChain: Text,
  destChain: Text,
  tokenSymbol: Text,
  amount: Float,
  specificBridge: ?Text = null
) : async {
  bridgeName: Text;
  estimatedTime: Float;
  bridgeFee: Float;
  securityScore: Float;
} {
  // If a specific bridge was requested, return info for that bridge
  switch (specificBridge) {
    case (?bridge) {
      return await getBridgePerformanceData(sourceChain, destChain, tokenSymbol, amount, bridge);
    };
    case (null) {
      // Continue with AI recommendation
    };
  };
  
  try {
    // Create request for bridge recommendation
    let request = {
      sourceChain = sourceChain;
      destinationChain = destChain;
      tokenSymbol = tokenSymbol;
      amount = amount;
      timestamp = Time.now();
    };
    
    // Call the BridgePerformancePrediction module
    let recommendation = await BridgePerformancePrediction.recommendBridge(request);
    
    return {
      bridgeName = recommendation.bridgeName;
      estimatedTime = recommendation.estimatedTime;
      bridgeFee = recommendation.bridgeFee;
      securityScore = recommendation.securityScore;
    };
  } catch (error) {
    // Fallback to a default bridge if AI call fails
    Debug.print("AI bridge recommendation failed, using fallback: " # Error.message(error));
    
    // Default to Axelar if available for the chain pair, otherwise Wormhole
    let defaultBridge = if (
      (sourceChain == "ETH" and destChain == "ICP") or
      (sourceChain == "ICP" and destChain == "ETH")
    ) {
      "Axelar"
    } else {
      "Wormhole"
    };
    
    return {
      bridgeName = defaultBridge;
      estimatedTime = 180.0; // 3 minutes in seconds
      bridgeFee = amount * 0.003; // Default 0.3% fee
      securityScore = 0.95; // Default high security score
    };
  };
};

// Helper function to extract chain pair from token symbols
public func getChainPair(fromTokenSymbol: Text, toTokenSymbol: Text) : (Text, Text) {
  let sourceChain = extractChainIdentifier(fromTokenSymbol);
  let destChain = extractChainIdentifier(toTokenSymbol);
  return (sourceChain, destChain);
};

// Generate optimized path using AI and CrossChainRelationshipMapping
public func generateOptimizedPath(
  fromTokenSymbol: Text,
  toTokenSymbol: Text,
  routeType: NexusRouteType,
  amount: Nat
) : async [Text] {
  try {
    // Only use AI for complex routes (multi-hop or cross-chain)
    if (routeType == #Direct) {
      return [fromTokenSymbol, toTokenSymbol];
    };
    
    if (routeType == #SingleHop) {
      let nexusToken = "ryjl3-tyaaa-aaaaa-aaaba-cai"; // Default Nexus token
      return [fromTokenSymbol, nexusToken, toTokenSymbol];
    };
    
    // For multi-hop or cross-chain, use advanced AI path finding
    let request = {
      fromToken = fromTokenSymbol;
      toToken = toTokenSymbol;
      amount = Float.fromInt(amount);
      maxHops = 5;
    };
    
    // Call CrossChainRelationshipMapping for intelligent path finding
    let pathResult = await CrossChainRelationshipMapping.findOptimalPath(request);
    
    // Validate the path and ensure it's not empty
    if (pathResult.path.size() < 2) {
      // Fallback to default path if AI returns invalid path
      if (routeType == #CrossChain) {
        let (sourceChain, destChain) = getChainPair(fromTokenSymbol, toTokenSymbol);
        let bridgeToken = sourceChain # ".USDC";
        let destToken = destChain # ".USDC";
        return [fromTokenSymbol, bridgeToken, destToken, toTokenSymbol];
      } else {
        // Fallback for multi-hop
        let nexusToken = "ryjl3-tyaaa-aaaaa-aaaba-cai"; // Default Nexus token
        return [fromTokenSymbol, nexusToken, toTokenSymbol];
      };
    };
    
    return pathResult.path;
  } catch (error) {
    // Fallback path generation if AI fails
    Debug.print("AI path generation failed, using fallback: " # Error.message(error));
    
    // Fallback logic based on route type
    switch (routeType) {
      case (#Direct) { 
        return [fromTokenSymbol, toTokenSymbol]; 
      };
      case (#SingleHop) { 
        let nexusToken = "ryjl3-tyaaa-aaaaa-aaaba-cai"; // Default Nexus token
        return [fromTokenSymbol, nexusToken, toTokenSymbol];
      };
      case (#MultiHop) {
        let nexusToken = "ryjl3-tyaaa-aaaaa-aaaba-cai"; // Default Nexus token
        let stableToken = extractChainIdentifier(fromTokenSymbol) # ".USDC";
        return [fromTokenSymbol, stableToken, nexusToken, toTokenSymbol];
      };
      case (#CrossChain) {
        let (sourceChain, destChain) = getChainPair(fromTokenSymbol, toTokenSymbol);
        let sourceBridge = sourceChain # ".USDC";
        let destBridge = destChain # ".USDC";
        return [fromTokenSymbol, sourceBridge, destBridge, toTokenSymbol];
      };
      case (#AI) {
        let nexusToken = "ryjl3-tyaaa-aaaaa-aaaba-cai"; // Default Nexus token
        return [fromTokenSymbol, nexusToken, toTokenSymbol];
      };
    };
  };
};

// Get current time of day in hours (0-23)
public func getCurrentTimeOfDay() : Float {
  let now = Time.now();
  let epochSeconds = now / 1000000000;
  let secondsInDay = epochSeconds % 86400;
  let hours = Float.fromInt(secondsInDay / 3600);
  return hours;
};

// Get current day of week (0 = Sunday, 6 = Saturday)
public func getCurrentDayOfWeek() : Float {
  let now = Time.now();
  let epochSeconds = now / 1000000000;
  let epochDays = epochSeconds / 86400 + 4; // January 1, 1970 was a Thursday (4)
  let dayOfWeek = epochDays % 7;
  return Float.fromInt(dayOfWeek);
};
