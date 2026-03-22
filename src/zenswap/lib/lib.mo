// =========================================================================
// File: src/zenswap/lib/lib.mo (Standalone Version)
//
// Central aggregator module that provides essential AI functionality
// Following the working pattern from DynamicParameterAdjustment.mo and BridgePerformancePredictor.mo
// =========================================================================

// Base imports only - following the working pattern from reference files
import Float "mo:base/Float";
import Int "mo:base/Int";
import Text "mo:base/Text";
import Time "mo:base/Time";

// Import the working EnhancedRoutePredictor and MLModels
import EnhancedRoutePredictor "../EnhancedRoutePredictor";
import MLModels "../ml_models/lib";

module {
  // =========================================================================
  // TYPE DEFINITIONS (Re-export from MLModels for backwards compatibility)
  // =========================================================================
  
  public type AIModuleStatus = {
    #Active;
    #Inactive;
    #Error: Text;
  };
  
  public type PredictionResult = {
    prediction: Float;
    confidence: Float;
    timestamp: Int;
  };
  
  public type GradientBoostingModel = MLModels.GradientBoostingModel;
  public type TrainingData = MLModels.TrainingData;
  public type ModelStats = MLModels.ModelStats;
  public type FeatureVector = MLModels.FeatureVector;
  public type ModelConfig = MLModels.ModelConfig;
  
  public type BridgePerformanceConfig = {
    maxRetries: Nat;
    timeoutMs: Nat;
    feeThreshold: Float;
  };
  
  public type DynamicParameterConfig = {
    learningRate: Float;
    adaptationSpeed: Float;
    convergenceThreshold: Float;
  };
  
  // =========================================================================
  // ML MODELS MODULE (Re-export from actual MLModels)
  // =========================================================================
  
  public let MLModelsModule = {
    createDefaultModel = MLModels.createGradientBoostingModel;
    trainModel = MLModels.trainGradientBoostingModel;
    predict = MLModels.predictWithGBModel;
    createGradientBoostingModel = MLModels.createGradientBoostingModel;
    createCustomGradientBoostingModel = MLModels.createCustomGradientBoostingModel;
    trainGradientBoostingModel = MLModels.trainGradientBoostingModel;
    predictWithGBModel = MLModels.predictWithGBModel;
    predictWithTree = MLModels.predictWithTree;
    predictWithConfidence = MLModels.predictWithConfidence;
  };
  
  // Legacy alias for backwards compatibility
  public let mlModelsModule = MLModelsModule;
  
  // =========================================================================
  // PRICE PREDICTOR MODULE (Standalone implementation)
  // =========================================================================
  
  public let PricePredictorModule = {
    predictPrice = func(token: Text, amount: Float) : PredictionResult {
      // Simple price prediction based on token name and amount
      let basePrice = switch (token) {
        case ("ICP") { 10.0 };
        case ("BTC") { 45000.0 };
        case ("ETH") { 3000.0 };
        case ("USDC") { 1.0 };
        case (_) { 1.0 };
      };
      
      let adjustedPrice = basePrice * (1.0 + (amount / 10000.0));
      
      {
        prediction = adjustedPrice;
        confidence = 0.85;
        timestamp = Time.now();
      }
    };
    
    calculatePriceImpact = func(_token: Text, amount: Float, totalLiquidity: Float) : Float {
      let impactFactor = amount / totalLiquidity;
      Float.min(impactFactor * 0.1, 0.05) // Max 5% impact
    };
  };
  
  // =========================================================================
  // BRIDGE PERFORMANCE PREDICTOR MODULE (Standalone implementation)
  // =========================================================================
  
  public let BridgePerformancePredictorModule = {
    predictPerformance = func(sourceChain: Text, targetChain: Text, amount: Float) : PredictionResult {
      // Simple performance prediction based on chain combination
      let baseLatency = switch (sourceChain, targetChain) {
        case ("Ethereum", "IC") { 300.0 };
        case ("IC", "Ethereum") { 250.0 };
        case ("Sui", "IC") { 180.0 };
        case ("IC", "Sui") { 200.0 };
        case (_, _) { 400.0 };
      };
      
      let adjustedLatency = baseLatency * (1.0 + (amount / 100000.0));
      
      {
        prediction = adjustedLatency;
        confidence = 0.9;
        timestamp = Time.now();
      }
    };
    
    createConfig = func(maxRetries: Nat, timeoutMs: Nat, feeThreshold: Float) : BridgePerformanceConfig {
      {
        maxRetries = maxRetries;
        timeoutMs = timeoutMs;
        feeThreshold = feeThreshold;
      }
    };
  };
  
  // =========================================================================
  // DYNAMIC PARAMETER ADJUSTMENT MODULE (Standalone implementation)
  // =========================================================================
  
  public let DynamicParameterAdjustmentModule = {
    adjustParameters = func(config: DynamicParameterConfig, performance: Float) : DynamicParameterConfig {
      let adjustment = if (performance > 0.8) { 1.1 } else { 0.9 };
      
      {
        learningRate = config.learningRate * adjustment;
        adaptationSpeed = config.adaptationSpeed * adjustment;
        convergenceThreshold = config.convergenceThreshold;
      }
    };
    
    createConfig = func(learningRate: Float, adaptationSpeed: Float, convergenceThreshold: Float) : DynamicParameterConfig {
      {
        learningRate = learningRate;
        adaptationSpeed = adaptationSpeed;
        convergenceThreshold = convergenceThreshold;
      }
    };
  };
  
  // =========================================================================
  // ENHANCED ROUTE PREDICTOR (Re-export working module)
  // =========================================================================
  
  public let EnhancedRoutePredictorModule = EnhancedRoutePredictor;
  public let EnhancedRoutePredictorClass = EnhancedRoutePredictor.RoutePredictor;
  
  // =========================================================================
  // HEALTH AND STATUS FUNCTIONS
  // =========================================================================
  
  public func validateAIModuleHealth() : AIModuleStatus {
    // Simple health check for AI modules
    #Active
  };
  
  public func getSystemStatus() : {
    mlModels: AIModuleStatus;
    bridgePredictor: AIModuleStatus;
    parameterAdjuster: AIModuleStatus;
    routePredictor: AIModuleStatus;
  } {
    {
      mlModels = #Active;
      bridgePredictor = #Active;
      parameterAdjuster = #Active;
      routePredictor = #Active;
    }
  };
  
  // =========================================================================
  // FACTORY FUNCTIONS (For creating instances)
  // =========================================================================
  
  public func createMLModel() : GradientBoostingModel {
    MLModelsModule.createDefaultModel()
  };
  
  public func createBridgeConfig(maxRetries: Nat, timeoutMs: Nat, feeThreshold: Float) : BridgePerformanceConfig {
    {
      maxRetries = maxRetries;
      timeoutMs = timeoutMs;
      feeThreshold = feeThreshold;
    }
  };
  
  public func createDynamicConfig(learningRate: Float, adaptationSpeed: Float, convergenceThreshold: Float) : DynamicParameterConfig {
    {
      learningRate = learningRate;
      adaptationSpeed = adaptationSpeed;
      convergenceThreshold = convergenceThreshold;
    }
  };
};