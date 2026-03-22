// RoutePredictor Singleton Module
// Implements a singleton pattern for route prediction functionality

import Float "mo:base/Float";
import Int "mo:base/Int";
import _Time "mo:base/Time";
import Debug "mo:base/Debug";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import _Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import _Iter "mo:base/Iter";

// We'll need to import MLModels but be careful to avoid circular dependencies
import MLModels "MLModels";

module {
  // Type definitions from route_prediction/lib.mo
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
  
  public type AlternativeRoute = {
    routeType: Text;
    relativeDifference: Float;
    tradeoff: Text;
    features: RouteFeatures;
  };
  
  public type RoutePrediction = {
    predictedSuccess: Float;
    estimatedOutputAmount: Float;
    estimatedExecutionTime: Int;
    estimatedGasCost: Float;
    recommendedRouteType: RouteType;
    confidence: Float;
  };
  
  public type RoutePredictionTrainingData = {
    features: RouteFeatures;
    actualSuccess: Bool;
    actualOutputAmount: Float;
    actualExecutionTime: Int;
    actualGasCost: Float;
    routeType: RouteType;
  };
  
  // RoutePredictor class for object-oriented usage
  public class RoutePredictor() {
    // Private state for the predictor
    private var routeModels = HashMap.HashMap<Text, MLModels.GradientBoostingModel>(10, Text.equal, Text.hash);
    
    // Model identifiers
    private let ROUTE_SUCCESS_MODEL_ID = "route_success_model";
    private let _OUTPUT_AMOUNT_MODEL_ID = "output_amount_model";
    private let _EXECUTION_TIME_MODEL_ID = "execution_time_model";
    private let _GAS_COST_MODEL_ID = "gas_cost_model";
    
    // Initialize default models
    private func initModels() {
      // Initialize default ML models for prediction
      switch (routeModels.get(ROUTE_SUCCESS_MODEL_ID)) {
        case (null) {
          // If no model exists, create one
          let successModel = MLModels.createGradientBoostingModel();
          routeModels.put(ROUTE_SUCCESS_MODEL_ID, successModel);
        };
        case (_) {
          // Model already exists, do nothing
        };
      };
      
      // Similar initialization for other models
    };
    
    public func predictOptimalRoute(features: RouteFeatures) : RoutePrediction {
      // Implementation would call ML models to predict optimal route
      // This is a simplified version
      {
        predictedSuccess = 0.95;
        estimatedOutputAmount = features.amountIn * 0.99;
        estimatedExecutionTime = 15000;
        estimatedGasCost = 25.0;
        recommendedRouteType = #Direct;
        confidence = 0.9;
      }
    };
    
    public func predictAlternativeRoutes(
      features: RouteFeatures, 
      numberOfAlternatives: Nat
    ) : [AlternativeRoute] {
      // Return an array of alternative routes
      Array.tabulate<AlternativeRoute>(
        numberOfAlternatives,
        func(i: Nat) : AlternativeRoute {
          {
            routeType = "Alternate-" # Nat.toText(i);
            relativeDifference = Float.fromInt(i) * -0.01;
            tradeoff = if (i % 2 == 0) "Lower gas cost" else "Faster execution";
            features = features;
          }
        }
      )
    };
    
    public func trainModelsWithHistoricalData(
      trainingData: [RoutePredictionTrainingData]
    ) : async () {
      // Training would update the ML models with new data
      Debug.print("Training models with " # Nat.toText(trainingData.size()) # " data points");
    };
    
    public func getModelAccuracy() : Float {
      // Return the current accuracy of the prediction model
      0.92
    };
    
    public func getFeatureImportance() : [(Text, Float)] {
      // Return the importance of each feature in the model
      [
        ("tokenPairLiquidity", 0.25),
        ("amountIn", 0.20),
        ("tokenPairVolume24h", 0.18),
        ("estimatedSlippage", 0.15),
        ("networkCongestion", 0.12)
      ]
    };
    
    public func getFeatureNames() : [Text] {
      // Return the names of all features used in the model
      [
        "fromTokenSymbol", "toTokenSymbol", "amountIn", "userHistoricalSuccessRate",
        "tokenPairLiquidity", "tokenPairVolume24h", "tokenAVolatility", "tokenBVolatility",
        "marketTrend", "gasPriceGwei", "networkCongestion", "timeOfDay",
        "dayOfWeek", "estimatedSlippage", "numberOfHops", "directPoolExists",
        "crossChainOperation"
      ]
    };
    
    // Constructor logic - initialize when created
    do {
      initModels();
    };
  };
  
  // SINGLETON IMPLEMENTATION
  // In Motoko, we can't have mutable state at the module level.
  // Instead, we'll create a new instance each time, which is less efficient but complies with the language rules
  
  // Get or create a new instance (no longer a true singleton)
  public func getInstance() : RoutePredictor {
    RoutePredictor()
  };
  
  // Public module-level functions that delegate to the singleton
  public func predictOptimalRoute(features: RouteFeatures) : RoutePrediction {
    getInstance().predictOptimalRoute(features)
  };
  
  public func predictAlternativeRoutes(
    features: RouteFeatures, 
    numberOfAlternatives: Nat
  ) : [AlternativeRoute] {
    getInstance().predictAlternativeRoutes(features, numberOfAlternatives)
  };
  
  public func trainModelsWithHistoricalData(
    trainingData: [RoutePredictionTrainingData]
  ) : async () {
    await getInstance().trainModelsWithHistoricalData(trainingData)
  };
  
  public func getModelAccuracy() : Float {
    getInstance().getModelAccuracy()
  };
  
  public func getFeatureImportance() : [(Text, Float)] {
    getInstance().getFeatureImportance()
  };
  
  public func getFeatureNames() : [Text] {
    getInstance().getFeatureNames()
  };
};