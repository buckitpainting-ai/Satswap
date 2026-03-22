// Dynamic Parameter Adjustment Helper
// Integrates AI feedback loop for nexus-routing-helpers

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Error "mo:base/Error";
import HashMap "mo:base/HashMap";
import Buffer "mo:base/Buffer";

// Import AI modules
import Lib "./lib";
import DynamicParameterAdjustment "./dynamic_parameter_adjustment";
import RoutePrediction "./route_prediction";
import MLModels "./ml_models/ml_models";

// Aliases for convenience (TODO: Re-enable when modules are available)
// type ParameterAdjustment = DynamicParameterAdjustment.ParameterAdjustment;
// type TokenPairRecommendation = DynamicParameterAdjustment.TokenPairRecommendation;

// New type for route parameters
type RouteParameters = {
  bridgeWeights : [(Text, Float)];
  gasMultiplier : Float;
  routeTypeWeights : [(Text, Float)];
  slippageTolerance : Float;
  timeoutSeconds : Float;
};

module {
// Export the route parameters type at the module level
public type DynamicRouteParameters = {
  slippageTolerance: Float;
  gasMultiplier: Float;
  timeoutSeconds: Float;
  routeTypeWeights: [(Text, Float)];
  bridgeWeights: [(Text, Float)];
};

// Class for dynamic routing parameters
  public class DynamicRoutingParametersClass() {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  // Use the module-level DynamicRouteParameters type
  
  // Transaction result for feedback
  public type TransactionResult = {
    transactionId: Text;
    fromToken: Text;
    toToken: Text;
    amount: Float;
    routeType: Text;
    bridgeName: ?Text;
    executionTime: Float;
    gasUsed: Float;
    slippage: Float;
    success: Bool;
    errorMessage: ?Text;
  };
  
  // Token pair recommendation type
  public type TokenPairRecommendation = {
    baseToken: Text;
    quoteToken: Text;
    confidence: Float;
    expectedVolume: Float;
    expectedProfitability: Float;
  };

  // Parameter adjustment type for tracking changes
  public type ParameterAdjustment = {
    parameterName: Text;
    oldValue: Float;
    newValue: Float;
    adjustmentReason: Text;
    timestamp: Int;
  };

  // System performance metrics type
  public type SystemPerformanceMetrics = {
    avgExecutionTime: Float;
    successRate: Float;
    throughput: Float;
    errorRate: Float;
  };

  // Transaction feedback type for fallback functionality
  public type TransactionFeedback = {
    transactionId: Text;
    executionTimeMs: Int;
    gasUsed: Float;
    outcome: {#Success; #Failure};
    timestamp: Int;
    userSatisfaction: Float;
    comments: ?Text;
  };

  // Parameter adjustment snapshot
  public type ParameterAdjustmentSnapshot = {
    timestamp: Int;
    adjustments: [ParameterAdjustment];
  };

  // ============================================================================
  // PRIVATE STATE
  // ============================================================================
  
  // Cache for dynamic parameters to avoid excessive calls
  private let parameterCache = HashMap.HashMap<Text, (TokenPairRecommendation, Int)>(
    100, Text.equal, Text.hash
  );
  
  // History of parameter adjustments for analysis
  private let adjustmentHistory = Buffer.Buffer<ParameterAdjustmentSnapshot>(100);
  
  // Cache validity period (30 minutes in nanoseconds)
  private let cacheValidityPeriod : Int = 1800000000000;
  
  // Create fallback functionality for DynamicParameterAdjustment (TODO: Replace when module available)
  private let fallbackAdjustments = Buffer.Buffer<ParameterAdjustment>(100);
  
  // Helper function to create default route parameters
  private func createDefaultRouteParameters() : RouteParameters {
    return {
      bridgeWeights = [("default", 1.0)];
      gasMultiplier = 1.0;
      routeTypeWeights = [("default", 1.0)];
      slippageTolerance = 0.02;
      timeoutSeconds = 30.0;
    };
  };
  
  // Helper function to convert RouteParameters to TokenPairRecommendation
  private func routeParamsToRecommendation(fromToken: Text, toToken: Text, amount: Float, params: RouteParameters) : TokenPairRecommendation {
    return {
      baseToken = fromToken;
      quoteToken = toToken;
      confidence = 0.9; // Default high confidence
      expectedVolume = amount * (1.0 - params.slippageTolerance); // Estimate with slippage
      expectedProfitability = 0.01; // 1% expected profitability as default
    };
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Get dynamically optimized parameters for a specific token pair and amount
  public func getDynamicParameters(
    fromToken: Text,
    toToken: Text, 
    amount: Float
  ) : TokenPairRecommendation {
    // Create cache key
    let cacheKey = fromToken # ":" # toToken;
    
    // Check if parameters are cached and not expired
    switch (parameterCache.get(cacheKey)) {
      case (?cached) {
        let (params, timestamp) = cached;
        if (Time.now() - timestamp < cacheValidityPeriod) {
          return params; // Return cached parameters if valid
        };
        // Continue if expired
      };
      case (null) {
        // No cached parameters
      };
    };
    
    // Get default route parameters
    let routeParams = createDefaultRouteParameters();
    
    // Convert to TokenPairRecommendation
    let recommendation = routeParamsToRecommendation(fromToken, toToken, amount, routeParams);
    
    // Cache the parameters
    parameterCache.put(cacheKey, (recommendation, Time.now()));
    
    return recommendation;
  }; // End of getDynamicParameters
  
  // Submit transaction feedback to improve future adjustments
  public func submitTransactionFeedback(result: TransactionResult) : () {
    // Map success to TransactionOutcome
    let outcome = if (result.success) {
      #Success;
    } else {
      #Failure;
    };
    
    // Create feedback record
    let feedback : TransactionFeedback = {
      transactionId = result.transactionId;
      executionTimeMs = Float.toInt(result.executionTime); // Convert Float to Int
      gasUsed = result.gasUsed;
      outcome = outcome;
      timestamp = Time.now();
      userSatisfaction = 0.5; // Default middle value
      comments = null;
    };
    
    // TODO: Submit feedback to the adjustment module when available
    Debug.print("Transaction feedback recorded for ID: " # feedback.transactionId);
  };
  
  // Apply dynamic parameters to slippage calculation
  public func calculateDynamicSlippage(
    baseSlippage: Float,
    dynamicParams: DynamicRouteParameters
  ) : Float {
    return baseSlippage * dynamicParams.slippageTolerance;
  };
  
  // Apply dynamic parameters to gas calculation
  public func calculateDynamicGas(
    baseGas: Float,
    dynamicParams: DynamicRouteParameters
  ) : Float {
    return baseGas * dynamicParams.gasMultiplier;
  };
  
  // Apply dynamic parameters to route type selection
  public func applyDynamicRouteWeights(
    routes: [(Text, Float)], // (routeType, baseScore)
    dynamicParams: DynamicRouteParameters
  ) : [(Text, Float)] {
    // Create a map of dynamic weights
    let weightMap = HashMap.HashMap<Text, Float>(
      10, Text.equal, Text.hash
    );
    
    // Populate the map from parameter weights
    for ((routeType, weight) in dynamicParams.routeTypeWeights.vals()) {
      weightMap.put(routeType, weight);
    };
    
    // Apply weights to routes
    return Array.map<(Text, Float), (Text, Float)>(
      routes,
      func((routeType, baseScore)) : (Text, Float) {
        let weight = switch (weightMap.get(routeType)) {
          case (?w) { w };
          case (null) { 1.0 }; // Default weight if not specified
        };
        
        return (routeType, baseScore * weight);
      }
    );
  };
  
  // Apply dynamic parameters to bridge selection
  public func applyDynamicBridgeWeights(
    bridges: [(Text, Float)], // (bridgeName, baseScore)
    dynamicParams: DynamicRouteParameters
  ) : [(Text, Float)] {
    // Create a map of dynamic weights
    let weightMap = HashMap.HashMap<Text, Float>(
      20, Text.equal, Text.hash
    );
    
    // Populate the map from parameter weights
    for ((bridgeName, weight) in dynamicParams.bridgeWeights.vals()) {
      weightMap.put(bridgeName, weight);
    };
    
    // Apply weights to bridges
    return Array.map<(Text, Float), (Text, Float)>(
      bridges,
      func((bridgeName, baseScore)) : (Text, Float) {
        let weight = switch (weightMap.get(bridgeName)) {
          case (?w) { w };
          case (null) { 1.0 }; // Default weight if not specified
        };
        
        return (bridgeName, baseScore * weight);
      }
    );
  };
  
  // Get timeout with dynamic adjustment
  public func getDynamicTimeout(
    baseTimeout: Float,
    dynamicParams: DynamicRouteParameters
  ) : Float {
    // Enhanced timeout calculation combining base timeout with dynamic parameters
    Debug.print("Calculating dynamic timeout - base: " # Float.toText(baseTimeout) # 
               "s, dynamic timeout: " # Float.toText(dynamicParams.timeoutSeconds) # "s");
    
    // Use base timeout as starting point and adjust with dynamic parameters  
    // Use gasMultiplier as congestion indicator (higher gas = higher congestion = longer timeout)
    let adjustedTimeout = baseTimeout * (1.0 + (dynamicParams.gasMultiplier - 1.0) * 0.1);
    
    // Apply bounds with consideration for base timeout
    let minTimeout : Float = Float.max(30.0, baseTimeout * 0.5); // Min 30s or 50% of base
    let maxTimeout : Float = Float.min(600.0, baseTimeout * 3.0); // Max 10 minutes or 300% of base
    
    // Combine adjusted timeout with dynamic params and apply bounds
    let finalTimeout = Float.max(adjustedTimeout, dynamicParams.timeoutSeconds);
    return Float.max(minTimeout, Float.min(maxTimeout, finalTimeout));
  };
  
  // Get current system performance metrics
  public func getSystemPerformanceMetrics() : SystemPerformanceMetrics {
    // TODO: Replace with actual metrics when DynamicParameterAdjustment module is available
    return {
      avgExecutionTime = 1.2; // 1.2 seconds average
      successRate = 0.95; // 95% success rate
      throughput = 100.0; // 100 transactions per second
      errorRate = 0.05; // 5% error rate
    };
  };
  
    // Get token pair specific recommendations
  public func getTokenPairRecommendation(_fromToken: Text, _toToken: Text) : async {
    gasMultiplier: Float;
    slippageTolerance: Float;
    recommendedRoute: Text;
    recommendedBridge: ?Text;
  } {
    // The getTokenPairRecommendation doesn't exist in dynamicAdjuster
    // Return some default values instead
    return {
      gasMultiplier = 1.0;
      slippageTolerance = 0.005;
      recommendedRoute = "direct";
      recommendedBridge = null;
    };
  };
  
  // Add this function for compatibility with nexus-routing-helpers.mo
  public func getDynamicRouteParameters(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : DynamicRouteParameters {
    // Enhanced parameter calculation based on token pair and amount
    Debug.print("Calculating dynamic parameters for " # fromToken # " -> " # toToken # 
               ", amount: " # Float.toText(amount));
    
    // Calculate amount-based slippage (larger amounts = higher slippage tolerance needed)
    let amountBasedSlippage = if (amount > 10000.0) { 0.015 } // 1.5% for large amounts
                             else if (amount > 1000.0) { 0.01 } // 1% for medium amounts  
                             else { 0.005 }; // 0.5% for small amounts
    
    // Token pair specific adjustments (some pairs have higher volatility)
    let tokenPairMultiplier = if (fromToken == "BTC" or toToken == "BTC") { 1.2 } // Bitcoin pairs
                             else if (fromToken == "ETH" or toToken == "ETH") { 1.1 } // Ethereum pairs
                             else { 1.0 }; // Stable pairs
    
    let finalSlippage = amountBasedSlippage * tokenPairMultiplier;
    
    return {
      slippageTolerance = finalSlippage;
      gasMultiplier = 1.2 + (amount / 100000.0); // Higher gas buffer for larger amounts
      timeoutSeconds = 60.0 + (amount / 1000.0); // Longer timeout for larger amounts
      routeTypeWeights = [("direct", 1.0), ("bridge", 0.8)]; // Prefer direct routes
      bridgeWeights = [("canonical", 1.0), ("fast", 0.9)]; // Prefer canonical bridges
    };
  };  // Get latest parameter adjustments
  public func getLatestParameterAdjustments() : async [ParameterAdjustment] {
    return []; // Empty array fallback
  };
  
  // Save parameter adjustments to history
  public func saveParameterAdjustments() : async () {
    let adjustments = Buffer.toArray(fallbackAdjustments);
    
    // Create a snapshot
    let snapshot : ParameterAdjustmentSnapshot = {
      timestamp = Time.now();
      adjustments = adjustments;
    };
    
    // Add to history
    adjustmentHistory.add(snapshot);
    
    // Keep only the most recent 100 snapshots
    while (adjustmentHistory.size() > 100) {
      let _ = adjustmentHistory.remove(0);
    };
  };
  
  // Get adjustment history
  public func getAdjustmentHistory() : [ParameterAdjustmentSnapshot] {
    return Buffer.toArray(adjustmentHistory);
  };
}; // End of DynamicRoutingParametersClass

// Export the function to create a new instance (moved here to be after class definition)
public func createDynamicRoutingParameters() : DynamicRoutingParametersClass {
  return DynamicRoutingParametersClass();
};

}; // End of module
