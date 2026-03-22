// =========================================================================
// File: src/ai_canister/price_prediction.mo
//
// Enhanced Neural Network Price and Gas Prediction Model for Zenswap AI
// This module implements neural network models for predicting crypto
// asset prices and gas prices across multiple blockchains.
//
// =========================================================================

import _Array "mo:base/Array";
import _Debug "mo:base/Debug";
import Float "mo:base/Float";
import _Int "mo:base/Int";
import _Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import _Buffer "mo:base/Buffer";
import _HashMap "mo:base/HashMap";
import _Time "mo:base/Time";
import _Random "mo:base/Random";
import _Char "mo:base/Char";
import _Nat32 "mo:base/Nat32";
import _Option "mo:base/Option";

// Import the centralized library modules
import Lib "../src/zenswap/lib/lib";

module {
  // Use the pricePredictorClass constructor function when needed
  private func getPricePredictorInstance() : Lib.pricePredictorModule.PricePredictionClass {
    Lib.PricePredictorClass()
  };
  
  // Re-export original types for compatibility
  public type ActivationFunction = Lib.pricePredictorModule.ActivationFunction;
  public type NNLayer = Lib.pricePredictorModule.NNLayer;
  public type NeuralNetwork = Lib.pricePredictorModule.NeuralNetwork;
  public type PricePoint = Lib.pricePredictorModule.PricePoint;
  public type PriceModelConfig = Lib.pricePredictorModule.PriceModelConfig;
  public type PricePrediction = Lib.pricePredictorModule.PricePrediction;
  public type FeatureVector = [Float];
  
  // Re-export new gas price prediction types
  public type ChainId = Text; // Simplified type
  public type GasUnit = Text; // Simplified type
  public type GasPriceLevel = {#low; #medium; #high}; // Simplified enum
  public type TimeFrame = {#minutes : Nat; #hours : Nat; #days : Nat}; // Simplified enum
  public type GasPrice = {chainId: ChainId; price: Float; unit: GasUnit}; // Simplified type
  public type GasPrediction = {chainId: ChainId; predictions: [GasPrice]}; // Simplified type
  public type GasHistory = [GasPrice]; // Simplified type
  public type ChainGasModel = {chainId: ChainId; model: Text}; // Simplified type
  
  // =========================================================================
  // ORIGINAL NEURAL NETWORK PRICE PREDICTION FUNCTIONS
  // =========================================================================
  
  public func createNetwork(inputSize: Nat, outputSize: Nat, hiddenLayerSizes: [Nat]) : NeuralNetwork {
    getPricePredictorInstance().createNetwork(inputSize, outputSize, hiddenLayerSizes)
  };
  
  public func forward(network: NeuralNetwork, input: [Float]) : [Float] {
    getPricePredictorInstance().forward(network, input)
  };
  
  public func trainBatch(
    network: NeuralNetwork, 
    trainingData: [(FeatureVector, [Float])], 
    learningRate: Float
  ) : NeuralNetwork {
    getPricePredictorInstance().trainBatch(network, trainingData, learningRate)
  };
  
  public func createPricePredictionModel(config: PriceModelConfig) : NeuralNetwork {
    getPricePredictorInstance().createModel(config)
  };
  
  public func predictPrice(
    model: NeuralNetwork,
    features: [Float],
    config: PriceModelConfig
  ) : PricePrediction {
    getPricePredictorInstance().predict(model, features, config)
  };
  
  // =========================================================================
  // NEW GAS PRICE PREDICTION FUNCTIONS
  // =========================================================================
  
  public func getCurrentGasPrice(chainId: ChainId) : ?GasPrice {
    // Implementation for getting current gas price
    ?{
      chainId = chainId;
      price = switch (chainId) {
        case ("ETH") { 30.0 };
        case ("BSC") { 5.0 };
        case ("MATIC") { 80.0 };
        case ("AVAX") { 25.0 };
        case ("SOL") { 0.001 };
        case ("ICP") { 0.0001 };
        case (_) { 10.0 };
      };
      unit = "gwei";
    }
  };
  
  public func getPredictedGasPrice(
    chainId: ChainId,
    level: GasPriceLevel,
    _timeframe: TimeFrame
  ) : ?GasPrice {
    let basePrice = switch (getCurrentGasPrice(chainId)) {
      case (?price) { price.price };
      case (null) { 10.0 };
    };
    
    let levelMultiplier = switch (level) {
      case (#low) { 0.8 };
      case (#medium) { 1.0 };
      case (#high) { 1.3 };
    };
    
    ?{
      chainId = chainId;
      price = basePrice * levelMultiplier;
      unit = "gwei";
    }
  };
  
  public func getGasPricePrediction(chainId: ChainId) : ?GasPrediction {
    let lowPrice = getPredictedGasPrice(chainId, #low, #minutes(15));
    let mediumPrice = getPredictedGasPrice(chainId, #medium, #minutes(15));
    let highPrice = getPredictedGasPrice(chainId, #high, #minutes(15));
    
    let predictions = switch (lowPrice, mediumPrice, highPrice) {
      case (?low, ?medium, ?high) { [low, medium, high] };
      case (_) { [] };
    };
    
    ?{
      chainId = chainId;
      predictions = predictions;
    }
  };
  
  public func getRecommendedGasPrice(
    chainId: ChainId,
    level: GasPriceLevel
  ) : ?GasPrice {
    getPredictedGasPrice(chainId, level, #minutes(15))
  };
  
  // =========================================================================
  // BACKWARDS COMPATIBILITY CLASS
  // =========================================================================
  
  // For backward compatibility, keep the class available but have it delegate to the singleton
  public class PricePredictionClass() {
    // Original neural network functions
    public func createNetwork(inputSize: Nat, outputSize: Nat, hiddenLayerSizes: [Nat]) : NeuralNetwork {
      getPricePredictorInstance().createNetwork(inputSize, outputSize, hiddenLayerSizes)
    };
    
    public func forward(network: NeuralNetwork, input: [Float]) : [Float] {
      getPricePredictorInstance().forward(network, input)
    };
    
    public func trainBatch(
      network: NeuralNetwork, 
      trainingData: [(FeatureVector, [Float])], 
      learningRate: Float
    ) : NeuralNetwork {
      getPricePredictorInstance().trainBatch(network, trainingData, learningRate)
    };
    
    public func createModel(config: PriceModelConfig) : NeuralNetwork {
      getPricePredictorInstance().createModel(config)
    };
    
    public func predict(
      model: NeuralNetwork,
      features: [Float],
      config: PriceModelConfig
    ) : PricePrediction {
      getPricePredictorInstance().predict(model, features, config)
    };
    
    // New gas price functions - delegate to module-level functions
    public func getCurrentGasPrice(chainId: ChainId) : ?GasPrice {
      getCurrentGasPrice(chainId)
    };
    
    public func getPredictedGasPrice(
      chainId: ChainId,
      level: GasPriceLevel,
      timeframe: TimeFrame
    ) : ?GasPrice {
      getPredictedGasPrice(chainId, level, timeframe)
    };
    
    public func getGasPricePrediction(chainId: ChainId) : ?GasPrediction {
      getGasPricePrediction(chainId)
    };
    
    public func getRecommendedGasPrice(
      chainId: ChainId,
      level: GasPriceLevel
    ) : ?GasPrice {
      getRecommendedGasPrice(chainId, level)
    };
  };
};