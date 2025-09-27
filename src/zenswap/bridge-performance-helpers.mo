// Get performance data for a specific bridge
public func getBridgePerformanceData(
  sourceChain: Text,
  destChain: Text,
  tokenSymbol: Text,
  amount: Float,
  bridgeName: Text
) : async {
  bridgeName: Text;
  estimatedTime: Float;
  bridgeFee: Float;
  securityScore: Float;
} {
  try {
    // Create request for bridge performance data
    let request = {
      sourceChain = sourceChain;
      destinationChain = destChain;
      tokenSymbol = tokenSymbol;
      bridgeName = bridgeName;
      amount = amount;
    };
    
    // Get performance data for this specific bridge
    let performanceData = await BridgePerformancePrediction.getBridgePerformance(request);
    
    return {
      bridgeName = bridgeName;
      estimatedTime = performanceData.estimatedTime;
      bridgeFee = performanceData.bridgeFee;
      securityScore = performanceData.securityScore;
    };
  } catch (error) {
    // Fallback data if AI call fails
    Debug.print("AI bridge performance data fetch failed, using fallback: " # Error.message(error));
    
    // Provide reasonable defaults based on the bridge
    let (estimatedTime, bridgeFee, securityScore) = getBridgeDefaultMetrics(bridgeName);
    
    return {
      bridgeName = bridgeName;
      estimatedTime = estimatedTime;
      bridgeFee = bridgeFee * amount;
      securityScore = securityScore;
    };
  };
};

// Get default metrics for different bridges
private func getBridgeDefaultMetrics(bridgeName: Text) : (Float, Float, Float) {
  switch (bridgeName) {
    case "Axelar" { 
      return (180.0, 0.003, 0.95); // 3 minutes, 0.3% fee, 95% security
    };
    case "Wormhole" { 
      return (120.0, 0.004, 0.93); // 2 minutes, 0.4% fee, 93% security
    };
    case "LayerZero" { 
      return (90.0, 0.005, 0.92); // 1.5 minutes, 0.5% fee, 92% security
    };
    case "Celer" { 
      return (150.0, 0.0035, 0.91); // 2.5 minutes, 0.35% fee, 91% security
    };
    case "Synapse" { 
      return (200.0, 0.0025, 0.89); // 3.3 minutes, 0.25% fee, 89% security
    };
    case "Multichain" { 
      return (240.0, 0.002, 0.87); // 4 minutes, 0.2% fee, 87% security
    };
    case _ { 
      // Default values for unknown bridges
      return (180.0, 0.004, 0.85); // 3 minutes, 0.4% fee, 85% security
    };
  };
};
