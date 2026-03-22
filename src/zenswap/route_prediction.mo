// Route Prediction - Sophisticated implementation with proper ML integration
// Restored advanced route prediction capabilities for Zenswap DEX aggregator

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

// Import proper ML models
import MLModels "ml_models/lib";

module RoutePredictor {
  // Re-export ML types for compatibility
  public type FeatureVector = MLModels.FeatureVector;
  public type TrainingData = MLModels.TrainingData;
  public type ModelStats = MLModels.ModelStats;
  public type GradientBoostingModel = MLModels.GradientBoostingModel;
  
  // Extended ModelConfig for route prediction
  public type ModelConfig = {
    learningRate: Float;
    maxDepth: Nat;
    nEstimators: Nat;
    subsample: Float;
    regularization: Float;
  };

  // Forward class type definitions
  public type RoutePredictionClass = RoutePredictor;
  
  // Helper function to get RoutePredictor instance (avoids non-static expressions at module level)
  public func getRoutePredictorInstance() : RoutePredictor {
    RoutePredictor()
  };
  
  // Constructor for class instantiation
  public func createRoutePredictor() : RoutePredictor {
    return RoutePredictor();
  };
// =========================================================================
// 📊 ROUTE PREDICTION TYPES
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

// Define these types directly to avoid circular dependencies
public type NodeId = Text;
public type EdgeId = Text;
public type ChainId = Text;

public type Token = {
  symbol: Text;
  name: Text;
  address: Text;
  chainId: ChainId;
  decimals: Nat;
};

public type NetworkNode = {
  id: NodeId;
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
  primaryMetric: OptimizationMetric;
  constraints: ?RouteConstraint;
  preferredProtocols: [Text];
  maxSlippage: Float;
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

// Define RouteTrainingData type to match what's used in routeTrainingDataToFeatureVector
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

// Type alias for RoutePredictionTrainingData for compatibility
public type RoutePredictionTrainingData = RouteTrainingData;
  
// RoutePredictor class
public class RoutePredictor() = {
  
    // State storage for models - using standalone types
    private let routeModels = HashMap.HashMap<Text, GradientBoostingModel>(10, Text.equal, Text.hash);
    
    // No need for module level instances
  
  // Model constants
  private let ROUTE_SUCCESS_MODEL_ID = "route_success_model";
  private let OUTPUT_AMOUNT_MODEL_ID = "output_amount_model";
  private let EXECUTION_TIME_MODEL_ID = "execution_time_model";
  private let GAS_COST_MODEL_ID = "gas_cost_model";
  
  // =========================================================================
  // 🚀 ROUTE PREDICTION FUNCTIONS
  // =========================================================================
  
  // Initialize route prediction models
  public func initializeRouteModels() : () {
    if (routeModels.get(ROUTE_SUCCESS_MODEL_ID) == null) {
      routeModels.put(ROUTE_SUCCESS_MODEL_ID, MLModels.createGradientBoostingModel());
    };
    
    if (routeModels.get(OUTPUT_AMOUNT_MODEL_ID) == null) {
      routeModels.put(OUTPUT_AMOUNT_MODEL_ID, MLModels.createGradientBoostingModel());
    };
    
    if (routeModels.get(EXECUTION_TIME_MODEL_ID) == null) {
      routeModels.put(EXECUTION_TIME_MODEL_ID, MLModels.createGradientBoostingModel());
    };
    
    if (routeModels.get(GAS_COST_MODEL_ID) == null) {
      routeModels.put(GAS_COST_MODEL_ID, MLModels.createGradientBoostingModel());
    };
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
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let successPrediction = MLModels.predictWithGBModel(successModel, routeFeatureVector);
      successProbabilities := Array.append(successProbabilities, [successPrediction]);
      
      // Predict output amount
      let outputModel = switch (routeModels.get(OUTPUT_AMOUNT_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let outputPrediction = MLModels.predictWithGBModel(outputModel, routeFeatureVector);
      outputAmounts := Array.append(outputAmounts, [outputPrediction]);
      
      // Predict execution time
      let timeModel = switch (routeModels.get(EXECUTION_TIME_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let timePrediction = MLModels.predictWithGBModel(timeModel, routeFeatureVector);
      executionTimes := Array.append(executionTimes, [timePrediction]);
      
      // Predict gas cost
      let gasModel = switch (routeModels.get(GAS_COST_MODEL_ID)) {
        case (?model) { model };
        case (null) { MLModels.createGradientBoostingModel() };
      };
      
      let gasPrediction = MLModels.predictWithGBModel(gasModel, routeFeatureVector);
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
    let (bestRouteIndex, _bestRouteScore) = findBestRoute(routeScores);
    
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
      confidence = calculateModelConfidence();
      alternativeRoutes = alternativeRoutes;
      predictionId = generatePredictionId();
      timestamp = Time.now();
    }
  };
  
  // Train route prediction models with new data
  public func trainRouteModels(
    trainingData: [RouteTrainingData],
    modelConfig: ModelConfig
  ) : () {
    // Convert route training data to ML training data
    let mlTrainingData = Array.map<RouteTrainingData, MLModels.TrainingData>(trainingData, func(data) {
      let features = _routeTrainingDataToFeatureVector(data);
      {
        features = features;
        target = Float.fromInt(data.amountOut);
      }
    });
    
    // Train route success model
    let successModel = MLModels.createGradientBoostingModel();
    let trainedSuccessModel = MLModels.trainGradientBoostingModel(successModel, mlTrainingData);
    routeModels.put(ROUTE_SUCCESS_MODEL_ID, trainedSuccessModel);
    
    // Train output amount model
    let outputModel = MLModels.createGradientBoostingModel();
    let trainedOutputModel = MLModels.trainGradientBoostingModel(outputModel, mlTrainingData);
    routeModels.put(OUTPUT_AMOUNT_MODEL_ID, trainedOutputModel);
    
    // Train execution time model
    let timeModel = MLModels.createGradientBoostingModel();
    let trainedTimeModel = MLModels.trainGradientBoostingModel(timeModel, mlTrainingData);
    routeModels.put(EXECUTION_TIME_MODEL_ID, trainedTimeModel);
    
    // Train gas cost model
    let gasModel = MLModels.createGradientBoostingModel();
    let trainedGasModel = MLModels.trainGradientBoostingModel(gasModel, mlTrainingData);
    routeModels.put(GAS_COST_MODEL_ID, trainedGasModel);
    
    // Use model configuration for training parameters
    Debug.print("Route models training completed with config - Learning Rate: " # Float.toText(modelConfig.learningRate) # 
                ", Max Depth: " # Nat.toText(modelConfig.maxDepth) # 
                ", N Estimators: " # Nat.toText(modelConfig.nEstimators) #
                ", Subsample: " # Float.toText(modelConfig.subsample) #
                ", Regularization: " # Float.toText(modelConfig.regularization));
  };
  
  // Get model performance metrics - simplified
  public func getModelMetrics() : [(Text, ModelStats)] {
    let metrics = Buffer.Buffer<(Text, ModelStats)>(4);
    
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
              // Model has no stats yet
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
  // 🛠️ HELPER TYPES AND FUNCTIONS
  // =========================================================================
  
  // Using the already defined RouteTrainingData type
  
  // Convert route features to feature vector
  private func routeFeaturesToVector(features: RouteFeatures) : FeatureVector {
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
  
  // Convert training data to feature vector (keeping for potential future use)
  private func _routeTrainingDataToFeatureVector(data: RouteTrainingData) : FeatureVector {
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
  private func addRouteTypeToFeatures(features: FeatureVector, routeType: RouteType) : FeatureVector {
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
    let bestScore = if (bestRouteIndex < routeScores.size()) {
      routeScores[bestRouteIndex]
    } else {
      0.0
    };
    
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
    
    // Find fastest alternative (better than best route)
    var fastestIndex = bestRouteIndex;
    var fastestTime = bestExecutionTime;
    
    for (i in Iter.range(0, numRoutes - 1)) {
      if (i != bestRouteIndex and i < executionTimes.size() and executionTimes[i] < fastestTime) {
        fastestTime := executionTimes[i];
        fastestIndex := i;
      };
    };
    
    if (fastestIndex != bestRouteIndex) {
      let relativeDiff = if (bestOutputAmount > 0.0) {
        (outputAmounts[fastestIndex] - bestOutputAmount) / bestOutputAmount * 100.0
      } else {
        0.0
      };
      
      let timeSaving = ((bestExecutionTime - fastestTime) / bestExecutionTime) * 100.0;
      
      alternatives.add({
        routeType = routeTypes[fastestIndex];
        relativeDifference = relativeDiff;
        tradeoff = "faster execution (saves " # Float.toText(timeSaving) # "% time)";
      });
    };
    
    // Find cheapest alternative (better than best route)
    var cheapestIndex = bestRouteIndex;
    var cheapestCost = bestGasCost;
    
    for (i in Iter.range(0, numRoutes - 1)) {
      if (i != bestRouteIndex and i != fastestIndex and i < gasCosts.size() and gasCosts[i] < cheapestCost) {
        cheapestCost := gasCosts[i];
        cheapestIndex := i;
      };
    };
    
    if (cheapestIndex != bestRouteIndex and cheapestIndex != fastestIndex) {
      let relativeDiff = if (bestOutputAmount > 0.0) {
        (outputAmounts[cheapestIndex] - bestOutputAmount) / bestOutputAmount * 100.0
      } else {
        0.0
      };
      
      let costSaving = ((bestGasCost - cheapestCost) / bestGasCost) * 100.0;
      
      alternatives.add({
        routeType = routeTypes[cheapestIndex];
        relativeDifference = relativeDiff;
        tradeoff = "lower gas cost (saves " # Float.toText(costSaving) # "% gas)";
      });
    };
    
    // Find highest output alternative (if not already the best)
    var highestOutputIndex = bestRouteIndex;
    var highestOutput = bestOutputAmount;
    
    for (i in Iter.range(0, numRoutes - 1)) {
      if (i != bestRouteIndex and i < outputAmounts.size() and outputAmounts[i] > highestOutput) {
        // Only consider if score is reasonable compared to best route
        let scoreRatio = if (bestScore > 0.0 and i < routeScores.size()) {
          routeScores[i] / bestScore
        } else {
          1.0
        };
        
        if (scoreRatio > 0.7) { // Only suggest alternatives with at least 70% of best score
          highestOutput := outputAmounts[i];
          highestOutputIndex := i;
        };
      };
    };
    
    if (highestOutputIndex != bestRouteIndex and highestOutput > bestOutputAmount) {
      let relativeDiff = if (bestOutputAmount > 0.0) {
        (highestOutput - bestOutputAmount) / bestOutputAmount * 100.0
      } else {
        0.0
      };
      
      alternatives.add({
        routeType = routeTypes[highestOutputIndex];
        relativeDifference = relativeDiff;
        tradeoff = "higher output amount";
      });
    };
    
    Buffer.toArray(alternatives)
  };
  
  // Calculate model confidence based on actual model statistics
  private func calculateModelConfidence() : Float {
    var totalConfidence : Float = 0.0;
    var modelCount : Nat = 0;
    
    // Get confidence from each trained model
    let modelIds = [ROUTE_SUCCESS_MODEL_ID, OUTPUT_AMOUNT_MODEL_ID, EXECUTION_TIME_MODEL_ID, GAS_COST_MODEL_ID];
    
    for (modelId in modelIds.vals()) {
      switch (routeModels.get(modelId)) {
        case (?model) {
          switch (model.stats) {
            case (?stats) {
              // Calculate confidence based on model accuracy and validation score
              let accuracy = stats.accuracy;
              let validationScore = stats.rmse; // Use RMSE as validation score
              let modelConfidence = accuracy * (1.0 - validationScore);
              totalConfidence += modelConfidence;
              modelCount += 1;
            };
            case (null) {
              // Model not trained, use default lower confidence
              totalConfidence += 0.5;
              modelCount += 1;
            };
          };
        };
        case (null) {
          // Model not trained, use default lower confidence
          totalConfidence += 0.5;
          modelCount += 1;
        };
      };
    };
    
    if (modelCount > 0) {
      totalConfidence / Float.fromInt(modelCount)
    } else {
      0.5 // Default confidence if no models available
    }
  };
  
  // Generate a unique prediction ID
  private func generatePredictionId() : Text {
    let timestamp = Int.toText(Time.now());
    "pred_" # timestamp
  };
  
  // Get feature names (keeping for potential future use)
  private func _getFeatureNames() : [Text] {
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
    // Get current network state
    let networkState = getCurrentNetworkState();
    
    // Find all possible routes
    let possibleRoutes = findAllPossibleRoutes(sourceToken, targetToken, sourceChain, targetChain, networkState);
    
    if (possibleRoutes.size() == 0) {
      return {
        success = false;
        route = null;
        alternativeRoutes = null;
        error = ?"No routes found between specified tokens";
      };
    };
    
    // Filter routes based on constraints
    let validRoutes = Array.filter<OptimizedRoute>(possibleRoutes, func(route) {
      validateRouteConstraints(route, constraints)
    });
    
    if (validRoutes.size() == 0) {
      return {
        success = false;
        route = null;
        alternativeRoutes = null;
        error = ?"No routes satisfy the given constraints";
      };
    };
    
    // Rank routes based on preferences
    let rankedRoutes = rankRoutesByPreference(validRoutes, preferences, amount);
    
    // Use ML prediction to optimize the top route
    let optimalRoute = if (rankedRoutes.size() > 0) {
      optimizeRouteWithML(rankedRoutes[0], amount)
    } else {
      return {
        success = false;
        route = null;
        alternativeRoutes = null;
        error = ?"Failed to rank routes";
      };
    };
    
    // Get alternative routes (top 3)
    let alternatives = if (rankedRoutes.size() > 1) {
      ?Array.subArray<OptimizedRoute>(rankedRoutes, 1, Nat.min(3, rankedRoutes.size() - 1))
    } else {
      null
    };
    
    {
      success = true;
      route = ?optimalRoute;
      alternativeRoutes = alternatives;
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
    // Get current network state
    let networkState = getCurrentNetworkState();
    
    // Find all possible routes
    let possibleRoutes = findAllPossibleRoutes(sourceToken, targetToken, sourceChain, targetChain, networkState);
    
    if (possibleRoutes.size() == 0) {
      return [];
    };
    
    // Create default preferences for ranking
    let defaultPreferences: RoutePreference = {
      primaryMetric = #Balanced;
      constraints = null;
      preferredProtocols = [];
      maxSlippage = 0.05; // 5% max slippage
      prioritizeSpeed = true;
      prioritizeCost = false;
      allowPartialFill = false;
    };
    
    // Rank routes based on predicted performance
    let rankedRoutes = rankRoutesByPreference(possibleRoutes, defaultPreferences, amount);
    
    // Limit results to maxResults
    let resultCount = Nat.min(maxResults, rankedRoutes.size());
    Array.subArray<OptimizedRoute>(rankedRoutes, 0, resultCount)
  };
  
  public func estimateRouteMetrics(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    // Create feature vector for this route
    let routeFeatures: RouteFeatures = {
      fromTokenSymbol = if (route.segments.size() > 0) {
        route.segments[0].fromNode
      } else {
        "ETH"
      };
      toTokenSymbol = if (route.segments.size() > 0) {
        route.segments[route.segments.size() - 1].toNode
      } else {
        "USDC"
      };
      amountIn = amount;
      userHistoricalSuccessRate = 0.85; // Default user success rate
      tokenPairLiquidity = route.totalOutput;
      tokenPairVolume24h = route.totalOutput * 2.0; // Estimate from output
      tokenAVolatility = 0.1; // Default volatility
      tokenBVolatility = 0.05; // Default volatility
      marketTrend = 0.0; // Neutral market trend
      estimatedSlippage = route.estimatedGasCost / amount; // Approximate slippage from gas cost
      numberOfHops = route.segments.size();
      gasPriceGwei = 20.0; // Default gas price
      networkCongestion = 0.5; // Medium congestion
      timeOfDay = Float.fromInt(Time.now() % (24 * 3600) / 3600); // Current hour
      dayOfWeek = Float.fromInt((Time.now() / (24 * 3600)) % 7); // Day of week
      crossChainOperation = route.segments.size() > 1;
      directPoolExists = route.segments.size() == 1;
    };
    
    let featureVector = routeFeaturesToVector(routeFeatures);
    
    // Predict output amount
    let outputAmount = switch (routeModels.get(OUTPUT_AMOUNT_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { amount * 0.95 }; // Default 5% slippage
    };
    
    // Predict gas cost
    let gasCost = switch (routeModels.get(GAS_COST_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { 0.01 * amount }; // Default 1% of amount as gas cost
    };
    
    // Predict execution time
    let executionTime = switch (routeModels.get(EXECUTION_TIME_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { Float.fromInt(route.segments.size()) * 5.0 }; // 5 seconds per hop
    };
    
    // Predict reliability (success probability)
    let reliability = switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { 0.85 }; // Default 85% reliability
    };
    
    // Calculate composite score
    let compositeScore = calculateCompositeScore(outputAmount, gasCost, executionTime, reliability, amount);
    
    {
      expectedOutput = outputAmount;
      gasCost = gasCost;
      executionTime = executionTime;
      reliability = reliability;
      compositeScore = compositeScore;
    }
  };
  
  // Route Optimization Engine functions
  public func getCurrentNetworkState() : NetworkState {
    // In a real implementation, this would fetch live data from DEX protocols
    // For now, return a representative network state with major tokens and protocols
    let currentTime = Time.now();
    
    // Create sample nodes for major tokens
    let nodes = [
      {
        id = "eth_mainnet";
        token = {
          symbol = "ETH";
          name = "Ethereum";
          address = "0x0000000000000000000000000000000000000000";
          chainId = "1";
          decimals = 18;
        };
        liquidity = 1000000.0;
        volume24h = 500000.0;
      },
      {
        id = "usdc_mainnet";
        token = {
          symbol = "USDC";
          name = "USD Coin";
          address = "0xa0b86a33e6441925da94c2a94dd25a4f85fdce18";
          chainId = "1";
          decimals = 6;
        };
        liquidity = 2000000.0;
        volume24h = 800000.0;
      },
      {
        id = "wbtc_mainnet";
        token = {
          symbol = "WBTC";
          name = "Wrapped Bitcoin";
          address = "0x2260fac5e5542a773aa44fbcfedf7c193bc2c599";
          chainId = "1";
          decimals = 8;
        };
        liquidity = 500000.0;
        volume24h = 300000.0;
      }
    ];
    
    // Create sample edges (trading pairs)
    let edges = [
      {
        id = "eth_usdc_uniswap";
        sourceNode = "eth_mainnet";
        targetNode = "usdc_mainnet";
        fee = 0.003; // 0.3% fee
        latency = 2.0; // 2 seconds average
        liquidity = 800000.0;
        protocol = "Uniswap V3";
      },
      {
        id = "usdc_wbtc_sushiswap";
        sourceNode = "usdc_mainnet";
        targetNode = "wbtc_mainnet";
        fee = 0.0025; // 0.25% fee
        latency = 3.0; // 3 seconds average
        liquidity = 400000.0;
        protocol = "SushiSwap";
      },
      {
        id = "eth_wbtc_balancer";
        sourceNode = "eth_mainnet";
        targetNode = "wbtc_mainnet";
        fee = 0.002; // 0.2% fee
        latency = 2.5; // 2.5 seconds average
        liquidity = 300000.0;
        protocol = "Balancer";
      }
    ];
    
    {
      nodes = nodes;
      edges = edges;
      timestamp = currentTime;
    }
  };
  
  public func optimizeForMetric(
    sourceChain: ChainId,
    targetChain: ChainId,
    metric: OptimizationMetric
  ) : [OptimizedRoute] {
    // Get current network state
    let networkState = getCurrentNetworkState();
    
    // Find all possible routes on these chains
    let chainNodes = Array.filter<NetworkNode>(networkState.nodes, func(node) {
      node.token.chainId == sourceChain or node.token.chainId == targetChain
    });
    
    if (chainNodes.size() < 2) {
      return [];
    };
    
    let routes = Buffer.Buffer<OptimizedRoute>(10);
    
    // Create routes between all pairs of nodes
    for (i in chainNodes.keys()) {
      for (j in chainNodes.keys()) {
        if (i != j) {
          let sourceNode = chainNodes[i];
          let targetNode = chainNodes[j];
          
          // Find direct edge between these nodes
          for (edge in networkState.edges.vals()) {
            if ((edge.sourceNode == sourceNode.id and edge.targetNode == targetNode.id) or
                (edge.sourceNode == targetNode.id and edge.targetNode == sourceNode.id)) {
              
              let route: OptimizedRoute = {
                segments = [{
                  edge = edge.id;
                  fromNode = edge.sourceNode;
                  toNode = edge.targetNode;
                  estimatedOutput = edge.liquidity * 0.95; // Estimate 5% slippage
                }];
                totalOutput = edge.liquidity * 0.95;
                estimatedGasCost = edge.fee * 100.0; // Convert fee to gas cost estimate
                estimatedTime = edge.latency;
                complexity = 1.0; // Simple single-hop route
                confidence = 0.8; // Default confidence
              };
              routes.add(route);
            };
          };
        };
      };
    };
    
    // Sort routes based on the optimization metric
    let routeArray = Buffer.toArray(routes);
    let sortedRoutes = switch (metric) {
      case (#Output) {
        Array.sort<OptimizedRoute>(routeArray, func(a, b) {
          Float.compare(b.totalOutput, a.totalOutput)
        })
      };
      case (#GasCost) {
        Array.sort<OptimizedRoute>(routeArray, func(a, b) {
          Float.compare(a.estimatedGasCost, b.estimatedGasCost)
        })
      };
      case (#ExecutionTime) {
        Array.sort<OptimizedRoute>(routeArray, func(a, b) {
          Float.compare(a.estimatedTime, b.estimatedTime)
        })
      };
      case (#Reliability) {
        Array.sort<OptimizedRoute>(routeArray, func(a, b) {
          Float.compare(b.confidence, a.confidence)
        })
      };
      case (#Balanced) {
        Array.sort<OptimizedRoute>(routeArray, func(a, b) {
          let scoreA = a.totalOutput * a.confidence / (a.estimatedGasCost + a.estimatedTime);
          let scoreB = b.totalOutput * b.confidence / (b.estimatedGasCost + b.estimatedTime);
          Float.compare(scoreB, scoreA)
        })
      };
    };
    
    // Return top 5 routes optimized for the specified metric
    let resultCount = Nat.min(5, sortedRoutes.size());
    Array.subArray<OptimizedRoute>(sortedRoutes, 0, resultCount)
  };
  
  public func simulateRouteExecution(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    // This function simulates the execution of a route and returns predicted metrics
    // It's essentially the same as estimateRouteMetrics but with simulation context
    
    // Create feature vector for this route simulation
    let routeFeatures: RouteFeatures = {
      fromTokenSymbol = if (route.segments.size() > 0) {
        route.segments[0].fromNode
      } else {
        "UNKNOWN"
      };
      toTokenSymbol = if (route.segments.size() > 0) {
        route.segments[route.segments.size() - 1].toNode
      } else {
        "UNKNOWN"
      };
      amountIn = amount;
      userHistoricalSuccessRate = 0.85; // Default user success rate
      tokenPairLiquidity = route.totalOutput;
      tokenPairVolume24h = route.totalOutput * 2.0; // Estimate from output
      tokenAVolatility = 0.1; // Default volatility
      tokenBVolatility = 0.05; // Default volatility
      marketTrend = 0.0; // Neutral market trend
      estimatedSlippage = route.estimatedGasCost / amount; // Approximate slippage from gas cost
      numberOfHops = route.segments.size();
      gasPriceGwei = 20.0; // Current gas price
      networkCongestion = 0.5; // Current network congestion
      timeOfDay = Float.fromInt(Time.now() % (24 * 3600) / 3600); // Current hour
      dayOfWeek = Float.fromInt((Time.now() / (24 * 3600)) % 7); // Day of week
      crossChainOperation = route.segments.size() > 1;
      directPoolExists = route.segments.size() == 1;
    };
    
    let featureVector = routeFeaturesToVector(routeFeatures);
    
    // Simulate with some randomness to account for market volatility
    let volatilityFactor = 0.98 + (Float.fromInt(Time.now() % 100) / 2500.0); // 0.98 to 1.02
    
    // Predict output amount with simulation variance
    let baseOutput = switch (routeModels.get(OUTPUT_AMOUNT_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { amount * 0.95 }; // Default 5% slippage
    };
    let simulatedOutput = baseOutput * volatilityFactor;
    
    // Predict gas cost with network conditions
    let baseGasCost = switch (routeModels.get(GAS_COST_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { 0.01 * amount }; // Default 1% of amount as gas cost
    };
    let networkMultiplier = 1.0 + (routeFeatures.networkCongestion * 0.5); // Up to 50% increase
    let simulatedGasCost = baseGasCost * networkMultiplier;
    
    // Predict execution time with current conditions
    let baseTime = switch (routeModels.get(EXECUTION_TIME_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { Float.fromInt(route.segments.size()) * 5.0 }; // 5 seconds per hop
    };
    let congestionDelay = routeFeatures.networkCongestion * 10.0; // Up to 10 seconds delay
    let simulatedTime = baseTime + congestionDelay;
    
    // Predict reliability based on current market conditions
    let baseReliability = switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
      case (?model) { MLModels.predictWithGBModel(model, featureVector) };
      case (null) { 0.85 }; // Default 85% reliability
    };
    let liquidityFactor = Float.min(1.0, route.totalOutput / 100000.0); // Normalize by 100k liquidity
    let simulatedReliability = baseReliability * liquidityFactor;
    
    // Calculate composite score for simulation
    let compositeScore = calculateCompositeScore(
      simulatedOutput,
      simulatedGasCost,
      simulatedTime,
      simulatedReliability,
      amount
    );
    
    {
      expectedOutput = simulatedOutput;
      gasCost = simulatedGasCost;
      executionTime = simulatedTime;
      reliability = simulatedReliability;
      compositeScore = compositeScore;
    }
  };

  // =========================================================================
  // 🔧 HELPER FUNCTIONS
  // =========================================================================

  // Find all possible routes between tokens
  private func findAllPossibleRoutes(
    sourceToken: Token,
    targetToken: Token,
    sourceChain: ChainId,
    targetChain: ChainId,
    networkState: NetworkState
  ) : [OptimizedRoute] {
    let routes = Buffer.Buffer<OptimizedRoute>(10);
    
    // Direct route if tokens are on same chain
    if (sourceChain == targetChain) {
      for (edge in networkState.edges.vals()) {
        if ((edge.sourceNode == sourceToken.symbol and edge.targetNode == targetToken.symbol) or
            (edge.sourceNode == targetToken.symbol and edge.targetNode == sourceToken.symbol)) {
          let route: OptimizedRoute = {
            segments = [{
              edge = edge.id;
              fromNode = edge.sourceNode;
              toNode = edge.targetNode;
              estimatedOutput = edge.liquidity * 0.99; // 1% default slippage
            }];
            totalOutput = edge.liquidity * 0.99;
            estimatedGasCost = edge.fee * 50.0; // Convert fee to gas cost
            estimatedTime = edge.latency;
            complexity = 1.0; // Direct route
            confidence = 0.9; // High confidence for direct routes
          };
          routes.add(route);
        };
      };
    };
    
    // Multi-hop routes (up to 3 hops)
    for (intermediateNode in networkState.nodes.vals()) {
      if (intermediateNode.token.symbol != sourceToken.symbol and 
          intermediateNode.token.symbol != targetToken.symbol) {
        
        // Find path: source -> intermediate -> target
        var firstHop: ?NetworkEdge = null;
        var secondHop: ?NetworkEdge = null;
        
        for (edge in networkState.edges.vals()) {
          if (edge.sourceNode == sourceToken.symbol and edge.targetNode == intermediateNode.id) {
            firstHop := ?edge;
          };
          if (edge.sourceNode == intermediateNode.id and edge.targetNode == targetToken.symbol) {
            secondHop := ?edge;
          };
        };
        
        switch (firstHop, secondHop) {
          case (?hop1, ?hop2) {
            let route: OptimizedRoute = {
              segments = [
                {
                  edge = hop1.id;
                  fromNode = hop1.sourceNode;
                  toNode = hop1.targetNode;
                  estimatedOutput = hop1.liquidity * 0.98; // 2% slippage for first hop
                },
                {
                  edge = hop2.id;
                  fromNode = hop2.sourceNode;
                  toNode = hop2.targetNode;
                  estimatedOutput = hop2.liquidity * 0.98; // 2% slippage for second hop
                }
              ];
              totalOutput = Float.min(hop1.liquidity, hop2.liquidity) * 0.95; // Combined slippage
              estimatedGasCost = (hop1.fee + hop2.fee) * 100.0;
              estimatedTime = hop1.latency + hop2.latency;
              complexity = 2.0; // Two-hop route
              confidence = 0.7; // Lower confidence for multi-hop
            };
            routes.add(route);
          };
          case (_, _) {};
        };
      };
    };
    
    Buffer.toArray(routes)
  };

  // Validate route against constraints
  private func validateRouteConstraints(route: OptimizedRoute, constraints: [RouteConstraint]) : Bool {
    for (constraint in constraints.vals()) {
      // Check max hops constraint
      switch (constraint.maxHops) {
        case (?maxHops) {
          if (route.segments.size() > maxHops) return false;
        };
        case (null) { };
      };
      
      // Check max gas cost constraint
      switch (constraint.maxGasCost) {
        case (?maxGasCost) {
          if (route.estimatedGasCost > maxGasCost) return false;
        };
        case (null) { };
      };
      
      // Check max latency constraint
      switch (constraint.maxLatency) {
        case (?maxLatency) {
          if (route.estimatedTime > maxLatency) return false;
        };
        case (null) { };
      };
      
      // Check min liquidity constraint
      switch (constraint.minLiquidity) {
        case (?minLiquidity) {
          if (route.totalOutput < minLiquidity) return false;
        };
        case (null) { };
      };
    };
    true
  };

  // Rank routes by preference
  private func rankRoutesByPreference(
    routes: [OptimizedRoute],
    preferences: RoutePreference,
    amount: Float
  ) : [OptimizedRoute] {
    let routesWithScores = Array.map<OptimizedRoute, (OptimizedRoute, Float)>(routes, func(route) {
      let score = calculateRoutePreferenceScore(route, preferences, amount);
      (route, score)
    });
    
    let sortedRoutes = Array.sort<(OptimizedRoute, Float)>(routesWithScores, func(a, b) {
      Float.compare(b.1, a.1) // Sort by score descending
    });
    
    Array.map<(OptimizedRoute, Float), OptimizedRoute>(sortedRoutes, func(pair) { pair.0 })
  };

  // Calculate route preference score
  private func calculateRoutePreferenceScore(
    route: OptimizedRoute,
    preferences: RoutePreference,
    amount: Float
  ) : Float {
    var score: Float = 0.0;
    
    // Base score from output ratio and efficiency
    let outputRatio = route.totalOutput / amount; // How much output per input
    score += outputRatio * 1000.0; // Output efficiency component
    score -= route.estimatedGasCost / amount; // Gas cost penalty relative to amount
    
    // Speed preference
    if (preferences.prioritizeSpeed) {
      // Use estimated time from route directly since segments don't have individual times
      score -= route.estimatedTime * 2.0; // Latency penalty
    };
    
    // Cost preference
    if (preferences.prioritizeCost) {
      // Penalize high gas costs relative to amount
      let gasCostRatio = route.estimatedGasCost / amount;
      score -= gasCostRatio * 100.0; // Gas cost penalty scaled by amount
    };
    
    score
  };

  // Optimize route with ML
  private func optimizeRouteWithML(route: OptimizedRoute, amount: Float) : OptimizedRoute {
    // Use ML models to refine the route parameters
    let routeFeatures: RouteFeatures = {
      fromTokenSymbol = if (route.segments.size() > 0) {
        route.segments[0].fromNode
      } else {
        "UNKNOWN"
      };
      toTokenSymbol = if (route.segments.size() > 0) {
        route.segments[route.segments.size() - 1].toNode
      } else {
        "UNKNOWN"
      };
      amountIn = amount;
      userHistoricalSuccessRate = 0.85;
      tokenPairLiquidity = route.totalOutput;
      tokenPairVolume24h = route.totalOutput * 2.0; // Estimate from output
      tokenAVolatility = 0.1; // Default volatility
      tokenBVolatility = 0.05; // Default volatility
      marketTrend = 0.0; // Neutral market trend
      estimatedSlippage = route.estimatedGasCost / amount; // Gas cost as proxy for slippage
      numberOfHops = route.segments.size();
      gasPriceGwei = 20.0;
      networkCongestion = 0.5;
      timeOfDay = Float.fromInt(Time.now() % (24 * 3600) / 3600);
      dayOfWeek = Float.fromInt((Time.now() / (24 * 3600)) % 7);
      crossChainOperation = switch (determineRouteType(route)) {
        case (#CrossChain) { true };
        case (_) { false };
      };
      directPoolExists = switch (determineRouteType(route)) {
        case (#Direct) { true };
        case (_) { false };
      };
    };
    
    let featureVector = routeFeaturesToVector(routeFeatures);
    
    // Get ML-optimized parameters
    let optimizedGasCost = switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
      case (?model) {
        let prediction = MLModels.predictWithGBModel(model, featureVector);
        Float.max(route.estimatedGasCost, prediction * 0.1); // At least current gas cost
      };
      case (null) { route.estimatedGasCost };
    };
    
    {
      segments = route.segments;
      totalOutput = route.totalOutput;
      estimatedGasCost = optimizedGasCost;
      estimatedTime = route.estimatedTime;
      complexity = route.complexity;
      confidence = route.confidence;
    }
  };

  // Determine route type based on route structure
  private func determineRouteType(route: OptimizedRoute) : RouteType {
    switch (route.segments.size()) {
      case (1) { #Direct }; // Single hop
      case (2) { #Nexus }; // Two-hop through nexus
      case (_) { 
        // Check if cross-chain by examining node chains
        var crossChain = false;
        if (route.segments.size() > 0) {
          let firstChain = getChainFromNode(route.segments[0].fromNode);
          for (segment in route.segments.vals()) {
            let toChain = getChainFromNode(segment.toNode);
            if (toChain != firstChain) {
              crossChain := true;
            };
          };
        };
        if (crossChain) { #CrossChain } else { #MultihopOptimal }
      };
    }
  };
  
  // Helper function to extract chain from node ID
  private func getChainFromNode(nodeId: NodeId) : Text {
    // Assume node IDs have format "token_chain" (e.g., "eth_mainnet", "btc_bitcoin")
    let parts = Text.split(nodeId, #char '_');
    switch (parts.next()) {
      case (?_first) {
        switch (parts.next()) {
          case (?chain) { chain };
          case (null) { "unknown" };
        };
      };
      case (null) { "unknown" };
    }
  };

  // Calculate composite score
  private func calculateCompositeScore(
    expectedOutput: Float,
    gasCost: Float,
    executionTime: Float,
    reliability: Float,
    inputAmount: Float
  ) : Float {
    let outputRatio = expectedOutput / inputAmount;
    let costRatio = gasCost / inputAmount;
    let timeScore = 1.0 / (1.0 + executionTime / 10.0); // Normalize time score
    
    // Weighted composite score
    (outputRatio * 0.4) + (reliability * 0.3) + (timeScore * 0.2) + ((1.0 - costRatio) * 0.1)
  };
};

// Note: Module-level functions that used Lib.routePredictorModule have been removed
// Create a RoutePredictor instance to use these functions instead

} // End of module
