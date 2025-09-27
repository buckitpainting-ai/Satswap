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

import MLModels "../ml_models/lib";

module {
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
  
  // Predict optimal route using AI models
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
      confidence = calculateModelConfidence();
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
      case (?model) { model };
      case (null) { MLModels.createGradientBoostingModel() };
    };
    
    let featureNames = getFeatureNames();
    
    let updatedSuccessModel = MLModels.trainGradientBoostingModel(
      successModel,
      successTrainingData,
      featureNames,
      modelConfig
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
      case (null) { MLModels.createGradientBoostingModel() };
    };
    
    let updatedOutputModel = MLModels.trainGradientBoostingModel(
      outputModel,
      outputTrainingData,
      featureNames,
      modelConfig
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
      case (null) { MLModels.createGradientBoostingModel() };
    };
    
    let updatedTimeModel = MLModels.trainGradientBoostingModel(
      timeModel,
      timeTrainingData,
      featureNames,
      modelConfig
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
      case (null) { MLModels.createGradientBoostingModel() };
    };
    
    let updatedGasModel = MLModels.trainGradientBoostingModel(
      gasModel,
      gasTrainingData,
      featureNames,
      modelConfig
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
          metrics.add((name, model.stats));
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
    
    // Best route metrics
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
    
    // Find fastest alternative
    var fastestIndex = bestRouteIndex;
    var fastestTime = Float.maximumFinite;
    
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
      
      alternatives.add({
        routeType = routeTypes[fastestIndex];
        relativeDifference = relativeDiff;
        tradeoff = "faster execution";
      });
    };
    
    // Find cheapest alternative
    var cheapestIndex = bestRouteIndex;
    var cheapestCost = Float.maximumFinite;
    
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
      
      alternatives.add({
        routeType = routeTypes[cheapestIndex];
        relativeDifference = relativeDiff;
        tradeoff = "lower gas cost";
      });
    };
    
    // Find highest output alternative (if not already the best)
    var highestOutputIndex = bestRouteIndex;
    var highestOutput = 0.0;
    
    for (i in Iter.range(0, numRoutes - 1)) {
      if (i != bestRouteIndex and i < outputAmounts.size() and outputAmounts[i] > highestOutput) {
        highestOutput := outputAmounts[i];
        highestOutputIndex := i;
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
  
  // Calculate model confidence
  private func calculateModelConfidence() : Float {
    // In a real system, this would aggregate confidence across models
    // For now, we return a placeholder value
    0.85 // 85% confidence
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
};
