// Dynamic Parameter Adjustment Helper
// Integrates AI feedback loop for nexus-routing-helpers

import Array "mo:base/Array";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import HashMap "mo:base/HashMap";
import Buffer "mo:base/Buffer";

// Import AI modules
import DynamicParameterAdjustment "../ai_canister/dynamic_parameter_adjustment/lib";
import RoutePrediction "../ai_canister/route_prediction/lib";
import MLModels "../ai_canister/ml_models/lib";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  // Route parameters with dynamic adjustments
  public type DynamicRouteParameters = {
    slippageTolerance: Float;
    gasMultiplier: Float;
    timeoutSeconds: Float;
    routeTypeWeights: [(Text, Float)];
    bridgeWeights: [(Text, Float)];
  };
  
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
  
  // Parameter adjustment snapshot
  public type ParameterAdjustmentSnapshot = {
    timestamp: Int;
    adjustments: [DynamicParameterAdjustment.ParameterAdjustment];
  };

  // ============================================================================
  // PRIVATE STATE
  // ============================================================================
  
  // Cache for dynamic parameters to avoid excessive calls
  private let parameterCache = HashMap.HashMap<Text, (DynamicRouteParameters, Int)>(
    100, Text.equal, Text.hash
  );
  
  // History of parameter adjustments for analysis
  private let adjustmentHistory = Buffer.Buffer<ParameterAdjustmentSnapshot>(100);
  
  // Cache validity period (30 minutes in nanoseconds)
  private let cacheValidityPeriod : Int = 30 * 60 * 1000000000;
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Get dynamically optimized parameters for a route
  public func getDynamicRouteParameters(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : async DynamicRouteParameters {
    // Create a cache key
    let cacheKey = fromToken # ":" # toToken # ":" # Float.toText(amount);
    
    // Check if we have cached parameters that are still valid
    switch (parameterCache.get(cacheKey)) {
      case (?(params, timestamp)) {
        let now = Time.now();
        if (now - timestamp < cacheValidityPeriod) {
          // Cache is still valid, return cached parameters
          return params;
        };
      };
      case (null) {
        // No cached parameters
      };
    };
    
    // Get dynamically optimized parameters from AI
    let optimizedParams = await DynamicParameterAdjustment.optimizeRouteParameters(
      fromToken,
      toToken,
      amount
    );
    
    // Cache the parameters
    parameterCache.put(cacheKey, (optimizedParams, Time.now()));
    
    return optimizedParams;
  };
  
  // Submit transaction feedback to improve future adjustments
  public func submitTransactionFeedback(result: TransactionResult) : () {
    // Map success to TransactionOutcome
    let outcome = if (result.success) {
      #Success;
    } else {
      #Failure;
    };
    
    // Create feedback record
    let feedback : DynamicParameterAdjustment.TransactionFeedback = {
      transactionId = result.transactionId;
      fromToken = result.fromToken;
      toToken = result.toToken;
      amount = result.amount;
      routeType = result.routeType;
      bridgeName = result.bridgeName;
      executionTime = result.executionTime;
      gasUsed = result.gasUsed;
      slippage = result.slippage;
      outcome = outcome;
      timestamp = Time.now();
    };
    
    // Submit feedback to the adjustment module
    DynamicParameterAdjustment.recordTransactionFeedback(feedback);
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
    // Use the dynamically calculated timeout unless it's too extreme
    let minTimeout : Float = 30.0; // Minimum 30 seconds
    let maxTimeout : Float = 600.0; // Maximum 10 minutes
    
    return Float.max(minTimeout, Float.min(maxTimeout, dynamicParams.timeoutSeconds));
  };
  
  // Get current system performance metrics
  public func getSystemPerformanceMetrics() : DynamicParameterAdjustment.SystemPerformanceMetrics {
    return DynamicParameterAdjustment.getSystemPerformanceMetrics();
  };
  
  // Get token pair specific recommendations
  public func getTokenPairRecommendation(
    fromToken: Text, 
    toToken: Text
  ) : async {
    recommendedRoute: Text;
    recommendedBridge: ?Text;
    slippageTolerance: Float;
    gasMultiplier: Float;
  } {
    return await DynamicParameterAdjustment.getTokenPairRecommendation(fromToken, toToken);
  };
  
  // Get latest parameter adjustments
  public func getLatestParameterAdjustments() : async [DynamicParameterAdjustment.ParameterAdjustment] {
    return await DynamicParameterAdjustment.getParameterAdjustments();
  };
  
  // Save parameter adjustments to history
  public func saveParameterAdjustments() : async () {
    let adjustments = await DynamicParameterAdjustment.getParameterAdjustments();
    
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
};
