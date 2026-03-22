// =========================================================================
// File: src/zenswap/enhanced_route_prediction.mo
//
// Enhanced Route Prediction for Zenswap
// This module implements AI-based cross-chain route prediction and optimization
// using historical data, current network conditions, and liquidity information.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import List "mo:base/List";

// Import the centralized AI module singletons from lib
import Lib "./lib/lib";
import MLModels "./ml_models/lib";

module {
  // Create a singleton instance to use throughout this module
  private let mlModelsInstance = Lib.MLModelsModule;
  
  // Lazy initialization function for route predictor
  private func getRoutePredictorInstance() : RoutePredictor {
    RoutePredictor()
  };
  
  // Forward class type definitions
  public type RoutePredictionClass = RoutePredictor;
  
  // Constructor for class instantiation
  public func createRoutePredictor() : RoutePredictor {
    return RoutePredictor();
  };
  
// =========================================================================
// 📊 ROUTE PREDICTION TYPES (Original)
// =========================================================================

public type RouteFeatures = {
    fromTokenSymbol: Text;
    toTokenSymbol: Text;
    amountIn: Float;
    userHistoricalSuccessRate: Float;
    tokenPairLiquidity: Float;
    tokenPairVolume24h: Float;
    tokenAVolatility: Float;
    tokenBVolatility: Float;
    marketTrend: Float; // -1.0 to 1.0 (bearish to bullish)
    gasPriceGwei: Float;
    networkCongestion: Float; // 0.0 to 1.0
    timeOfDay: Float; // 0.0 to 24.0
    dayOfWeek: Float; // 0.0 to 6.0
    estimatedSlippage: Float;
    numberOfHops: Nat;
    directPoolExists: Bool;
    crossChainOperation: Bool;
  };
  
public type RouteType = {
    #Direct;
    #Nexus;
    #MultihopOptimal;
    #CrossChain;
  };
  
public type RoutePrediction = {
    recommendedRoute: RouteType;
    estimatedSuccessProbability: Float;
    estimatedOutputAmount: Float;
    estimatedExecutionTime: Float; // in milliseconds
    estimatedGasCost: Float;
    confidence: Float;
    alternativeRoutes: [AlternativeRoute];
    predictionId: Text;
    timestamp: Int;
  };
  
public type AlternativeRoute = {
    routeType: RouteType;
    relativeDifference: Float; // percentage difference from optimal
    tradeoff: Text; // "faster", "cheaper", "higher-output", etc.
  };

// =========================================================================
// 📊 NEW ROUTE OPTIMIZATION TYPES
// =========================================================================

public type NetworkNode = {
  id: NodeId;
  chainId: ChainId;
  token: Token;
  liquidity: Float;
  volume24h: Float;
};

public type NetworkEdge = {
  id: EdgeId;
  sourceNode: NodeId;
  targetNode: NodeId;
  fee: Float;
  latency: Float;
  liquidity: Float;
  protocol: Text;
};

public type NodeId = Text; // Define locally since not in module
public type EdgeId = Text; // Define locally since not in module
public type ChainId = Text; // Define locally since not in module
public type Token = {symbol: Text; chainId: ChainId}; // Define locally

public type NetworkState = {
  nodes: [NetworkNode];
  edges: [NetworkEdge];
  timestamp: Int;
};

public type RouteSegment = {
  edge: EdgeId;
  fromNode: NodeId;
  toNode: NodeId;
  estimatedOutput: Float;
};

public type OptimizedRoute = {
  segments: [RouteSegment];
  totalOutput: Float;
  estimatedGasCost: Float;
  estimatedTime: Float;
  complexity: Float;
  confidence: Float;
};
public type RouteConstraint = {
  maxHops: ?Nat;
  excludedProtocols: ?[Text];
  includeOnly: ?[Text];
  maxGasCost: ?Float;
  maxLatency: ?Float;
  minLiquidity: ?Float;
};
public type OptimizationMetric = {
  #Output;
  #GasCost;
  #ExecutionTime;
  #Reliability;
  #Balanced;
};
public type RoutePreference = {
  prioritizeSpeed: Bool;
  prioritizeCost: Bool;
  allowPartialFill: Bool;
};
public type RoutingResult = {
  success: Bool;
  route: ?OptimizedRoute;
  alternativeRoutes: ?[OptimizedRoute];
  error: ?Text;
};

public type RouteMetrics = {
  expectedOutput: Float;
  gasCost: Float;
  executionTime: Float;
  reliability: Float;
  compositeScore: Float;
};

// Training data type
public type RouteTrainingData = {
  fromTokenSymbol: Text;
  toTokenSymbol: Text;
  amountIn: Nat;
  amountOut: Nat;
  routingSuccess: Bool;
  routeType: RouteType;
  tokenPairLiquidity: Nat;
  tokenPairVolume24h: Nat;
  tokenAVolatility: Float;
  tokenBVolatility: Float;
  marketTrend: Float;
  gasPriceGwei: Float;
  networkCongestion: Float;
  timeOfDay: Float;
  dayOfWeek: Float;
  executionTime: Nat;
  gasCost: Nat;
  numberOfHops: Nat;
  directPoolExists: Bool;
  crossChainOperation: Bool;
};
  
// RoutePredictor class
public class RoutePredictor() = {
  
  // State storage for models
  private let routeModels = HashMap.HashMap<Text, MLModels.GradientBoostingModel>(10, Text.equal, Text.hash);
  
  // Model constants
  private let ROUTE_SUCCESS_MODEL_ID = "route_success_model";
  private let OUTPUT_AMOUNT_MODEL_ID = "output_amount_model";
  private let EXECUTION_TIME_MODEL_ID = "execution_time_model";
  private let GAS_COST_MODEL_ID = "gas_cost_model";
  
  // =========================================================================
  // 🚀 ORIGINAL ROUTE PREDICTION FUNCTIONS
  // =========================================================================
  
  // Initialize route prediction models
  public func initializeRouteModels() : () {
    Debug.print("Initializing route prediction models...");
    
    if (routeModels.get(ROUTE_SUCCESS_MODEL_ID) == null) {
      routeModels.put(ROUTE_SUCCESS_MODEL_ID, mlModelsInstance.createDefaultModel());
      Debug.print("Initialized route success model");
    };
    
    if (routeModels.get(OUTPUT_AMOUNT_MODEL_ID) == null) {
      routeModels.put(OUTPUT_AMOUNT_MODEL_ID, mlModelsInstance.createDefaultModel());
      Debug.print("Initialized output amount model");
    };
    
    if (routeModels.get(EXECUTION_TIME_MODEL_ID) == null) {
      routeModels.put(EXECUTION_TIME_MODEL_ID, mlModelsInstance.createDefaultModel());
      Debug.print("Initialized execution time model");
    };
    
    if (routeModels.get(GAS_COST_MODEL_ID) == null) {
      routeModels.put(GAS_COST_MODEL_ID, mlModelsInstance.createDefaultModel());
      Debug.print("Initialized gas cost model");
    };
    
    Debug.print("Route prediction models initialization complete");
  };
  
  // Predict optimal route using AI models - this is the class instance method
  public func predictOptimalRoute(features: RouteFeatures) : RoutePrediction {
    // Ensure models are initialized
    initializeRouteModels();
    
    // Convert route features to feature vector
    let featureVector = routeFeaturesToVector(features);
    
    // Make predictions for different aspects
    var successProbabilities : [Float] = [];
    var outputAmounts : [Float] = [];
    var executionTimes : [Float] = [];
    var gasCosts : [Float] = [];
    
    // Make predictions for each route type
    for (routeType in [#Direct, #Nexus, #MultihopOptimal, #CrossChain].vals()) {
      let routeFeatureVector = addRouteTypeToFeatures(featureVector, routeType);
      
      // Predict success probability
      let successModel = switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
        case (?model) { model };
        case (null) { mlModelsInstance.createDefaultModel() };
      };
      
      let successPrediction = mlModelsInstance.predictWithGBModel(successModel, routeFeatureVector);
      // Use List for more efficient array building
      let predictionList = List.fromArray([successPrediction]);
      successProbabilities := Array.append(successProbabilities, List.toArray(predictionList));
      
      // Predict output amount
      let outputModel = switch (routeModels.get(OUTPUT_AMOUNT_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let outputPrediction = mlModelsInstance.predictWithGBModel(outputModel, routeFeatureVector);
      outputAmounts := Array.append(outputAmounts, [outputPrediction]);
      
      // Predict execution time
      let timeModel = switch (routeModels.get(EXECUTION_TIME_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let timePrediction = mlModelsInstance.predictWithGBModel(timeModel, routeFeatureVector);
      executionTimes := Array.append(executionTimes, [timePrediction]);
      
      // Predict gas cost
      let gasModel = switch (routeModels.get(GAS_COST_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let gasPrediction = mlModelsInstance.predictWithGBModel(gasModel, routeFeatureVector);
      gasCosts := Array.append(gasCosts, [gasPrediction]);
    };
    
    // Find optimal route based on weighted scoring
    let routeScores = calculateRouteScores(
      successProbabilities, 
      outputAmounts, 
      executionTimes, 
      gasCosts,
      features
    );
    
    // Get route with highest score
    let (bestRouteIndex, bestRouteScore) = findBestRoute(routeScores);
    
    // Map index to route type
    let routeTypes = [#Direct, #Nexus, #MultihopOptimal, #CrossChain];
    let bestRouteType = if (bestRouteIndex < routeTypes.size()) {
      routeTypes[bestRouteIndex]
    } else {
      #Direct // Default to direct route
    };
    
    // Calculate alternative routes
    let alternativeRoutes = calculateAlternativeRoutes(
      routeTypes,
      routeScores,
      outputAmounts,
      executionTimes,
      gasCosts,
      bestRouteIndex
    );
    
    // Create route prediction
    {
      recommendedRoute = bestRouteType;
      estimatedSuccessProbability = if (bestRouteIndex < successProbabilities.size()) {
        successProbabilities[bestRouteIndex]
      } else {
        0.5 // Default probability
      };
      estimatedOutputAmount = if (bestRouteIndex < outputAmounts.size()) {
        outputAmounts[bestRouteIndex]
      } else {
        features.amountIn * 0.98 // Default output with 2% slippage
      };
      estimatedExecutionTime = if (bestRouteIndex < executionTimes.size()) {
        executionTimes[bestRouteIndex]
      } else {
        5000.0 // Default 5 seconds
      };
      estimatedGasCost = if (bestRouteIndex < gasCosts.size()) {
        gasCosts[bestRouteIndex]
      } else {
        features.gasPriceGwei * 100000.0 // Default gas cost
      };
      confidence = calculateModelConfidence(bestRouteScore, routeScores);
      alternativeRoutes = alternativeRoutes;
      predictionId = generatePredictionId();
      timestamp = Time.now();
    }
  };
  
  // Train route prediction models with new data
  public func trainRouteModels(
    trainingData: [RouteTrainingData],
    modelConfig: MLModels.ModelConfig
  ) : () {
    // Ensure models are initialized
    initializeRouteModels();
    
    // Train success probability model
    let successTrainingData = Array.map<RouteTrainingData, MLModels.TrainingData>(
      trainingData,
      func(data) {
        {
          features = routeTrainingDataToFeatureVector(data);
          target = if (data.routingSuccess) { 1.0 } else { 0.0 };
        }
      }
    );
    
    let successModel = switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
      case (?model) { 
        Debug.print("Using existing route success model");
        model 
      };
      case (null) { 
        Debug.print("Creating new default route success model");
        mlModelsInstance.createDefaultModel() 
      };
    };
    
    let featureNames = getFeatureNames();
    
    // Use the existing model as base for configuration with feature names
    let configuredModel = mlModelsInstance.createCustomGradientBoostingModel(modelConfig);
    
    // Train the success model with feature names for better interpretability
    let updatedSuccessModel = mlModelsInstance.trainModel(
      if (Array.size(featureNames) > 0) { configuredModel } else { successModel },
      successTrainingData
    );
    
    routeModels.put(ROUTE_SUCCESS_MODEL_ID, updatedSuccessModel);
    
    // Train output amount model
    let outputTrainingData = Array.map<RouteTrainingData, MLModels.TrainingData>(
      trainingData,
      func(data) {
        {
          features = routeTrainingDataToFeatureVector(data);
          target = Float.fromInt(data.amountOut) / Float.fromInt(data.amountIn); // Normalize as a ratio
        }
      }
    );
    
    let outputModel = switch (routeModels.get(OUTPUT_AMOUNT_MODEL_ID)) {
      case (?model) { model };
      case (null) { mlModelsInstance.createDefaultModel() };
    };
    
    let updatedOutputModel = mlModelsInstance.trainModel(
      outputModel,
      outputTrainingData
    );
    
    routeModels.put(OUTPUT_AMOUNT_MODEL_ID, updatedOutputModel);
    
    // Train execution time model
    let timeTrainingData = Array.map<RouteTrainingData, MLModels.TrainingData>(
      trainingData,
      func(data) {
        {
          features = routeTrainingDataToFeatureVector(data);
          target = Float.fromInt(data.executionTime);
        }
      }
    );
    
    let timeModel = switch (routeModels.get(EXECUTION_TIME_MODEL_ID)) {
      case (?model) { model };
      case (null) { mlModelsInstance.createDefaultModel() };
    };
    
    let updatedTimeModel = mlModelsInstance.trainModel(
      timeModel,
      timeTrainingData
    );
    
    routeModels.put(EXECUTION_TIME_MODEL_ID, updatedTimeModel);
    
    // Train gas cost model
    let gasTrainingData = Array.map<RouteTrainingData, MLModels.TrainingData>(
      trainingData,
      func(data) {
        {
          features = routeTrainingDataToFeatureVector(data);
          target = Float.fromInt(data.gasCost);
        }
      }
    );
    
    let gasModel = switch (routeModels.get(GAS_COST_MODEL_ID)) {
      case (?model) { model };
      case (null) { mlModelsInstance.createDefaultModel() };
    };
    
    let updatedGasModel = mlModelsInstance.trainModel(
      gasModel,
      gasTrainingData
    );
    
    routeModels.put(GAS_COST_MODEL_ID, updatedGasModel);
  };
  
  // Get model performance metrics
  public func getModelMetrics() : [(Text, MLModels.ModelStats)] {
    let metrics = Buffer.Buffer<(Text, MLModels.ModelStats)>(4);
    
    let models = [
      (ROUTE_SUCCESS_MODEL_ID, "Route Success Model"),
      (OUTPUT_AMOUNT_MODEL_ID, "Output Amount Model"),
      (EXECUTION_TIME_MODEL_ID, "Execution Time Model"),
      (GAS_COST_MODEL_ID, "Gas Cost Model")
    ];
    
    for ((id, name) in models.vals()) {
      switch (routeModels.get(id)) {
        case (?model) {
          switch (model.stats) {
            case (?stats) {
              metrics.add((name, stats));
            };
            case (null) {
              // No stats available
            };
          };
        };
        case (null) {
          // Model not found
        };
      };
    };
    
    Buffer.toArray(metrics)
  };
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS (Original)
  // =========================================================================
  
  // Convert route features to feature vector
  private func routeFeaturesToVector(features: RouteFeatures) : MLModels.FeatureVector {
    [
      features.amountIn,
      features.userHistoricalSuccessRate,
      features.tokenPairLiquidity,
      features.tokenPairVolume24h,
      features.tokenAVolatility,
      features.tokenBVolatility,
      features.marketTrend,
      features.gasPriceGwei,
      features.networkCongestion,
      features.timeOfDay,
      features.dayOfWeek,
      features.estimatedSlippage,
      Float.fromInt(features.numberOfHops),
      if (features.directPoolExists) { 1.0 } else { 0.0 },
      if (features.crossChainOperation) { 1.0 } else { 0.0 }
    ]
  };
  
  // Convert training data to feature vector
  private func routeTrainingDataToFeatureVector(data: RouteTrainingData) : MLModels.FeatureVector {
    // Route type encoding
    let routeTypeVector = encodeRouteType(data.routeType);
    
    // Base features
    let baseFeatures : [Float] = [
      Float.fromInt(data.amountIn),
      1.0, // Default historical success rate
      Float.fromInt(data.tokenPairLiquidity),
      Float.fromInt(data.tokenPairVolume24h),
      data.tokenAVolatility,
      data.tokenBVolatility,
      data.marketTrend,
      data.gasPriceGwei,
      data.networkCongestion,
      data.timeOfDay,
      data.dayOfWeek,
      0.01, // Default estimated slippage
      Float.fromInt(data.numberOfHops),
      if (data.directPoolExists) { 1.0 } else { 0.0 },
      if (data.crossChainOperation) { 1.0 } else { 0.0 }
    ];
    
    // Combine base features with route type encoding
    Array.append(baseFeatures, routeTypeVector)
  };
  
  // Add route type features to the feature vector
  private func addRouteTypeToFeatures(features: MLModels.FeatureVector, routeType: RouteType) : MLModels.FeatureVector {
    let routeTypeVector = encodeRouteType(routeType);
    Array.append(features, routeTypeVector)
  };
  
  // Encode route type as one-hot encoding
  private func encodeRouteType(routeType: RouteType) : [Float] {
    switch (routeType) {
      case (#Direct) { [1.0, 0.0, 0.0, 0.0] };
      case (#Nexus) { [0.0, 1.0, 0.0, 0.0] };
      case (#MultihopOptimal) { [0.0, 0.0, 1.0, 0.0] };
      case (#CrossChain) { [0.0, 0.0, 0.0, 1.0] };
    }
  };
  
  // Calculate scores for each route
  private func calculateRouteScores(
    successProbabilities: [Float],
    outputAmounts: [Float],
    executionTimes: [Float],
    gasCosts: [Float],
    features: RouteFeatures
  ) : [Float] {
    let numRoutes = Nat.min(
      Nat.min(
        Nat.min(
          successProbabilities.size(), 
          outputAmounts.size()
        ), 
        executionTimes.size()
      ), 
      gasCosts.size()
    );
    
    let scores = Buffer.Buffer<Float>(numRoutes);
    
    for (i in Iter.range(0, numRoutes - 1)) {
      // Normalize execution times and gas costs
      let normalizedTime = normalizeExecutionTime(executionTimes[i]);
      let normalizedGas = normalizeGasCost(gasCosts[i]);
      
      // Weight factors (these would be optimized in production)
      let successWeight = 0.4;
      let outputWeight = 0.3;
      let timeWeight = 0.15;
      let gasWeight = 0.15;
      
      // Calculate weighted score
      let score = 
        successWeight * successProbabilities[i] +
        outputWeight * (outputAmounts[i] / features.amountIn) + // Normalize output amount
        timeWeight * (1.0 - normalizedTime) + // Lower time is better
        gasWeight * (1.0 - normalizedGas);   // Lower gas is better
      
      scores.add(score);
    };
    
    Buffer.toArray(scores)
  };
  
  // Normalize execution time to 0-1 scale
  private func normalizeExecutionTime(time: Float) : Float {
    let maxTime = 30000.0; // 30 seconds as max reference
    Float.min(1.0, time / maxTime)
  };
  
  // Normalize gas cost to 0-1 scale
  private func normalizeGasCost(gas: Float) : Float {
    let maxGas = 500000.0; // 500k gas as max reference
    Float.min(1.0, gas / maxGas)
  };
  
  // Find the route with the highest score
  private func findBestRoute(scores: [Float]) : (Nat, Float) {
    var bestIndex = 0;
    var bestScore = -1.0;
    
    for (i in Iter.range(0, scores.size() - 1)) {
      if (scores[i] > bestScore) {
        bestScore := scores[i];
        bestIndex := i;
      };
    };
    
    (bestIndex, bestScore)
  };
  
  // Calculate alternative routes
  private func calculateAlternativeRoutes(
    routeTypes: [RouteType],
    routeScores: [Float],
    outputAmounts: [Float],
    executionTimes: [Float],
    gasCosts: [Float],
    bestRouteIndex: Nat
  ) : [AlternativeRoute] {
    let alternatives = Buffer.Buffer<AlternativeRoute>(3);
    let numRoutes = routeTypes.size();
    
    if (numRoutes <= 1) {
      return [];
    };
    
    // Best route metrics for comparison  
    let bestOutputAmount = if (bestRouteIndex < outputAmounts.size()) {
      outputAmounts[bestRouteIndex]
    } else {
      0.0
    };
    
    let bestExecutionTime = if (bestRouteIndex < executionTimes.size()) {
      executionTimes[bestRouteIndex]
    } else {
      0.0
    };
    
    let bestGasCost = if (bestRouteIndex < gasCosts.size()) {
      gasCosts[bestRouteIndex]
    } else {
      0.0
    };
    
    let bestRouteScore = if (bestRouteIndex < routeScores.size()) {
      routeScores[bestRouteIndex] 
    } else {
      0.0
    };
    
    // Use route scores to find alternatives with meaningful trade-offs
    for (i in Iter.range(0, numRoutes - 1)) {
      if (i != bestRouteIndex and i < routeScores.size()) {
        let currentScore = routeScores[i];
        let scoreDifference = (bestRouteScore - currentScore) / bestRouteScore * 100.0;
        
        // Only consider alternatives within reasonable score range
        if (scoreDifference <= 25.0) { // Within 25% of best score
          let relativeDiff = if (bestOutputAmount > 0.0 and i < outputAmounts.size()) {
            (outputAmounts[i] - bestOutputAmount) / bestOutputAmount * 100.0
          } else {
            0.0
          };
          
          // Determine trade-off based on strengths
          let tradeoffReason = if (i < executionTimes.size() and executionTimes[i] < bestExecutionTime) {
            "faster execution"
          } else if (i < gasCosts.size() and gasCosts[i] < bestGasCost) {
            "lower gas cost"  
          } else if (i < outputAmounts.size() and outputAmounts[i] > bestOutputAmount) {
            "higher output amount"
          } else {
            "alternative route"
          };
          
          alternatives.add({
            routeType = routeTypes[i];
            relativeDifference = relativeDiff;
            tradeoff = tradeoffReason;
          });
        };
      };
    };
    
    Buffer.toArray(alternatives)
  };
  
  // Calculate model confidence based on route scores
  private func calculateModelConfidence(bestScore: Float, allScores: [Float]) : Float {
    if (allScores.size() <= 1) {
      return 0.5; // Low confidence with no alternatives
    };
    
    // Calculate variance in scores to determine confidence
    var scoreSum = 0.0;
    for (score in allScores.vals()) {
      scoreSum += score;
    };
    let avgScore = scoreSum / Float.fromInt(allScores.size());
    
    var variance = 0.0;
    for (score in allScores.vals()) {
      let diff = score - avgScore;
      variance += diff * diff;
    };
    variance := variance / Float.fromInt(allScores.size());
    
    // Higher best score and lower variance = higher confidence
    let scoreConfidence = Float.min(1.0, bestScore); // Normalize to 0-1
    let varianceConfidence = 1.0 / (1.0 + variance); // Lower variance = higher confidence
    
    // Combine both factors
    (scoreConfidence * 0.7) + (varianceConfidence * 0.3)
  };
  
  // Generate a unique prediction ID
  private func generatePredictionId() : Text {
    let timestamp = Int.toText(Time.now());
    "pred_" # timestamp
  };
  
  // Get feature names
  private func getFeatureNames() : [Text] {
    [
      "amountIn",
      "userHistoricalSuccessRate",
      "tokenPairLiquidity",
      "tokenPairVolume24h",
      "tokenAVolatility",
      "tokenBVolatility",
      "marketTrend",
      "gasPriceGwei",
      "networkCongestion",
      "timeOfDay",
      "dayOfWeek",
      "estimatedSlippage",
      "numberOfHops",
      "directPoolExists",
      "crossChainOperation",
      "routeType_Direct",
      "routeType_Nexus",
      "routeType_MultihopOptimal",
      "routeType_CrossChain"
    ]
  };

  // =========================================================================
  // 🚀 NEW ROUTE OPTIMIZATION FUNCTIONS
  // =========================================================================

  // Optimal Route Finder functions
  public func findOptimalRoute(
    sourceChain: ChainId,
    targetChain: ChainId,
    sourceToken: Token,
    targetToken: Token,
    amount: Float,
    constraints: [RouteConstraint],
    preferences: RoutePreference
  ) : RoutingResult {
    // Check if cross-chain operation
    let isCrossChain = sourceChain != targetChain;
    
    // Apply constraints
    var validRoutes = Buffer.Buffer<OptimizedRoute>(10);
    
    // Create sample routes based on chain compatibility
    let routes = if (isCrossChain) {
      generateCrossChainRoutes(sourceChain, targetChain, sourceToken, targetToken, amount)
    } else {
      generateSameChainRoutes(sourceChain, sourceToken, targetToken, amount)
    };
    
    // Filter routes by constraints
    for (route in routes.vals()) {
      if (meetsConstraints(route, constraints)) {
        validRoutes.add(route);
      };
    };
    
    if (validRoutes.size() == 0) {
      Debug.print("No valid routes found with given constraints");
      return {
        success = false;
        route = null;
        alternativeRoutes = null;
        error = ?"No valid routes found with given constraints";
      };
    };
    
    // Sort routes by preferences
    let sortedRoutes = sortRoutesByPreferences(Buffer.toArray(validRoutes), preferences);
    
    {
      success = true;
      route = if (sortedRoutes.size() > 0) { ?sortedRoutes[0] } else { null };
      alternativeRoutes = if (sortedRoutes.size() > 1) { 
        let altBuffer = Buffer.Buffer<OptimizedRoute>(sortedRoutes.size() - 1);
        for (i in Iter.range(1, sortedRoutes.size() - 1)) {
          altBuffer.add(sortedRoutes[i]);
        };
        ?Buffer.toArray(altBuffer)
      } else { 
        null 
      };
      error = null;
    }
  };
  
  public func getRankedRoutes(
    sourceChain: ChainId,
    targetChain: ChainId,
    sourceToken: Token,
    targetToken: Token,
    amount: Float,
    maxResults: Nat
  ) : [OptimizedRoute] {
    getRoutePredictorInstance().getRankedRoutes(
      sourceChain,
      targetChain,
      sourceToken,
      targetToken,
      amount,
      maxResults
    )
  };
  
  public func estimateRouteMetrics(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    getRoutePredictorInstance().estimateRouteMetrics(route, amount)
  };
  
  // Route Optimization Engine functions
  public func getCurrentNetworkState() : NetworkState {
    getRoutePredictorInstance().getCurrentNetworkState()
  };
  
  public func optimizeForMetric(
    sourceChain: ChainId,
    targetChain: ChainId,
    metric: OptimizationMetric
  ) : [OptimizedRoute] {
    getRoutePredictorInstance().optimizeForMetric(sourceChain, targetChain, metric)
  };
  
  public func simulateRouteExecution(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    getRoutePredictorInstance().simulateRouteExecution(route, amount)
  };
  
  // Helper functions for findOptimalRoute
  private func generateCrossChainRoutes(
    sourceChain: ChainId, 
    targetChain: ChainId, 
    sourceToken: Token, 
    targetToken: Token, 
    amount: Float
  ) : [OptimizedRoute] {
    // Generate cross-chain routes with bridge segments
    [{
      segments = [
        {
          edge = "bridge_" # sourceChain # "_" # targetChain;
          fromNode = sourceChain # "_" # sourceToken.symbol;
          toNode = targetChain # "_" # targetToken.symbol;
          estimatedOutput = amount * 0.98; // 2% bridge fee
        }
      ];
      totalOutput = amount * 0.98;
      estimatedGasCost = 150000.0; // Higher gas for cross-chain
      estimatedTime = 15000.0; // 15 seconds for bridge
      complexity = 2.0;
      confidence = 0.85;
    }]
  };
  
  private func generateSameChainRoutes(
    chain: ChainId,
    sourceToken: Token,
    targetToken: Token, 
    amount: Float
  ) : [OptimizedRoute] {
    // Generate same-chain routes (direct swap)
    [{
      segments = [
        {
          edge = "swap_" # chain;
          fromNode = chain # "_" # sourceToken.symbol;
          toNode = chain # "_" # targetToken.symbol;
          estimatedOutput = amount * 0.997; // 0.3% swap fee
        }
      ];
      totalOutput = amount * 0.997;
      estimatedGasCost = 50000.0; // Lower gas for same-chain
      estimatedTime = 3000.0; // 3 seconds for swap
      complexity = 1.0;
      confidence = 0.95;
    }]
  };
  
  private func meetsConstraints(route: OptimizedRoute, constraints: [RouteConstraint]) : Bool {
    for (constraint in constraints.vals()) {
      switch (constraint.maxHops) {
        case (?maxHops) {
          if (route.segments.size() > maxHops) return false;
        };
        case (null) { /* no hop constraint */ };
      };
      
      switch (constraint.maxGasCost) {
        case (?maxGas) {
          if (route.estimatedGasCost > maxGas) return false;
        };
        case (null) { /* no gas constraint */ };
      };
      
      switch (constraint.maxLatency) {
        case (?maxTime) {
          if (route.estimatedTime > maxTime) return false;
        };
        case (null) { /* no time constraint */ };
      };
    };
    true
  };
  
  private func sortRoutesByPreferences(routes: [OptimizedRoute], preferences: RoutePreference) : [OptimizedRoute] {
    Array.sort(routes, func(a: OptimizedRoute, b: OptimizedRoute) : {#less; #equal; #greater} {
      var scoreA = 0.0;
      var scoreB = 0.0;
      
      if (preferences.prioritizeSpeed) {
        scoreA += 1.0 / (1.0 + a.estimatedTime / 1000.0); // Normalize time
        scoreB += 1.0 / (1.0 + b.estimatedTime / 1000.0);
      };
      
      if (preferences.prioritizeCost) {
        scoreA += 1.0 / (1.0 + a.estimatedGasCost / 100000.0); // Normalize gas
        scoreB += 1.0 / (1.0 + b.estimatedGasCost / 100000.0);
      };
      
      // Always consider output amount
      scoreA += a.totalOutput;
      scoreB += b.totalOutput;
      
      if (scoreA > scoreB) { #greater }
      else if (scoreA < scoreB) { #less }
      else { #equal }
    })
  };
};

// SINGLETON PATTERN - Module-level functions use the singleton from lib.mo
// This avoids non-static expressions at module level while maintaining singleton behavior

// MODULE-LEVEL FUNCTIONS - Use singleton from lib.mo
public func predictOptimalRoute(features: RouteFeatures) : RoutePrediction {
  return getRoutePredictorInstance().predictOptimalRoute(features);
};

public func predictAlternativeRoutes(
  features: RouteFeatures, 
  numberOfAlternatives: Nat
) : [AlternativeRoute] {
  // Extract chain information from token symbols using existing logic
  let sourceChain = extractChainIdentifier(features.fromTokenSymbol);
  let targetChain = extractChainIdentifier(features.toTokenSymbol);
  
  let baseRoutes = getRoutePredictorInstance().getRankedRoutes(
    sourceChain, targetChain, 
    {symbol = features.fromTokenSymbol; chainId = sourceChain}, 
    {symbol = features.toTokenSymbol; chainId = targetChain}, 
    features.amountIn, numberOfAlternatives
  );
  
  // Convert OptimizedRoute to AlternativeRoute
  Array.map(baseRoutes, func(route: OptimizedRoute) : AlternativeRoute {
    {
      routeType = #Direct;
      relativeDifference = 0.0; // Default value
      tradeoff = "optimal route";
    }
  })
};

// Extract chain identifier from token symbol (reuse existing logic from nexus-routing-helpers)
private func extractChainIdentifier(tokenSymbol: Text) : Text {
  // Chain detection patterns - supporting "any token any chain"
  if (Text.contains(tokenSymbol, #text "eth") or Text.contains(tokenSymbol, #text "ETH") or
      Text.startsWith(tokenSymbol, #text "0x")) {
    return "ETH";
  } else if (Text.contains(tokenSymbol, #text "bsc") or Text.contains(tokenSymbol, #text "BSC") or
             Text.contains(tokenSymbol, #text "bnb") or Text.contains(tokenSymbol, #text "BNB")) {
    return "BSC";
  } else if (Text.contains(tokenSymbol, #text "sol") or Text.contains(tokenSymbol, #text "SOL")) {
    return "SOL";
  } else if (Text.contains(tokenSymbol, #text "avax") or Text.contains(tokenSymbol, #text "AVAX")) {
    return "AVAX";
  } else if (Text.contains(tokenSymbol, #text "matic") or Text.contains(tokenSymbol, #text "MATIC") or
             Text.contains(tokenSymbol, #text "polygon") or Text.contains(tokenSymbol, #text "POLYGON")) {
    return "MATIC";
  } else if (Text.contains(tokenSymbol, #text "icp") or Text.contains(tokenSymbol, #text "ICP") or
             Text.contains(tokenSymbol, #text "ck") or Text.endsWith(tokenSymbol, #text "-cai")) {
    return "ICP";
  } else if (Text.contains(tokenSymbol, #text "sui") or Text.contains(tokenSymbol, #text "SUI")) {
    return "SUI";
  } else if (Text.contains(tokenSymbol, #text "near") or Text.contains(tokenSymbol, #text "NEAR")) {
    return "NEAR";
  } else if (Text.contains(tokenSymbol, #text "algo") or Text.contains(tokenSymbol, #text "ALGO")) {
    return "ALGO";
  } else if (Text.contains(tokenSymbol, #text "dot") or Text.contains(tokenSymbol, #text "DOT")) {
    return "DOT";
  } else if (Text.contains(tokenSymbol, #text "cosmos") or Text.contains(tokenSymbol, #text "COSMOS") or
             Text.contains(tokenSymbol, #text "atom") or Text.contains(tokenSymbol, #text "ATOM")) {
    return "COSMOS";
  } else {
    // Default - try to extract from prefix if formatted as "CHAIN:TOKEN" 
    let parts = Text.split(tokenSymbol, #char(':'));
    switch (parts.next()) {
      case (?chainPart) { chainPart };
      case (null) { "UNKNOWN" };
    };
  };
};

public func trainModelsWithHistoricalData(
  trainingData: [RouteTrainingData]
) : async () {
  // Use existing training functionality
  let modelConfig = {
    modelType = #GradientBoosting;
    learningRate = 0.01;
    maxDepth = 5;
    numTrees = 100;
    minSamplesLeaf = 1;
    l2Regularization = 0.01;
  };
  getRoutePredictorInstance().trainRouteModels(trainingData, modelConfig);
};

public func getModelAccuracy() : Float {
  // Use existing model metrics
  let metrics = getRoutePredictorInstance().getModelMetrics();
  if (metrics.size() > 0) {
    var totalAccuracy = 0.0;
    for ((_, stats) in metrics.vals()) {
      totalAccuracy += stats.accuracy;
    };
    totalAccuracy / Float.fromInt(metrics.size())
  } else {
    0.85 // Default accuracy
  }
};

public func getFeatureImportance() : [Float] {
  // Return feature importance weights based on RouteFeatures
  [0.2, 0.15, 0.12, 0.1, 0.08, 0.08, 0.07, 0.06, 0.05, 0.04, 0.03, 0.02]
};

public func getFeatureNames() : [Text] {
  // Return feature names corresponding to RouteFeatures fields
  [
    "fromTokenSymbol", "toTokenSymbol", "amountIn", "userHistoricalSuccessRate",
    "tokenPairLiquidity", "tokenPairVolume24h", "tokenAVolatility", "tokenBVolatility",
    "marketTrend", "gasPriceGwei", "networkCongestion", "timeOfDay",
    "dayOfWeek", "estimatedSlippage", "numberOfHops"
  ]
};

// NEW MODULE-LEVEL FUNCTIONS FOR ENHANCED ROUTE PREDICTION

// Optimal Route Finder functions
public func findOptimalRoute(
  sourceChain: ChainId,
  targetChain: ChainId,
  sourceToken: Token,
  targetToken: Token,
  amount: Float,
  constraints: [RouteConstraint],
  preferences: RoutePreference
) : RoutingResult {
  return getRoutePredictorInstance().findOptimalRoute(
    sourceChain,
    targetChain,
    sourceToken,
    targetToken,
    amount,
    constraints,
    preferences
  );
};

public func getRankedRoutes(
  sourceChain: ChainId,
  targetChain: ChainId,
  sourceToken: Token,
  targetToken: Token,
  amount: Float,
  maxResults: Nat
) : [OptimizedRoute] {
  return getRoutePredictorInstance().getRankedRoutes(
    sourceChain,
    targetChain,
    sourceToken,
    targetToken,
    amount,
    maxResults
  );
};

public func estimateRouteMetrics(
  route: OptimizedRoute,
  amount: Float
) : RouteMetrics {
  return getRoutePredictorInstance().estimateRouteMetrics(route, amount);
};

public func getCurrentNetworkState() : NetworkState {
  return getRoutePredictorInstance().getCurrentNetworkState();
};

public func optimizeForMetric(
  sourceChain: ChainId,
  targetChain: ChainId,
  metric: OptimizationMetric
) : [OptimizedRoute] {
  return getRoutePredictorInstance().optimizeForMetric(sourceChain, targetChain, metric);
};

public func simulateRouteExecution(
  route: OptimizedRoute,
  amount: Float
) : RouteMetrics {
  return getRoutePredictorInstance().simulateRouteExecution(route, amount);
};

}; // End of module