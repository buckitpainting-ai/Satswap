// =========================================================================
// File: src/ai_canister/ml_models/ml_models.mo
//
// Enhanced Machine Learning Models for Zenswap AI
// This module implements various machine learning models used for predictions
// and analysis across the Zenswap platform.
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
import Option "mo:base/Option";
import Time "mo:base/Time";
import Random "mo:base/Random";

// Import the centralized library modules
import Lib "../src/zenswap/lib/lib";

module {
  // Create a singleton instance to use throughout this module
  private let mlModelsInstance = Lib.MLModels.getInstance();
  
  // Re-export original types for compatibility
  public type ModelType = Lib.MLModels.ModelType;
  public type ModelConfig = Lib.MLModels.ModelConfig;
  public type Model = Lib.MLModels.Model;
  public type DataPoint = Lib.MLModels.DataPoint;
  public type PredictionResult = Lib.MLModels.PredictionResult;
  
  // Re-export new ML model types
  public type ActivationFunction = Lib.MLModels.ActivationFunction;
  public type LossFunction = Lib.MLModels.LossFunction;
  public type NeuralLayer = Lib.MLModels.NeuralLayer;
  public type NeuralNetwork = Lib.MLModels.NeuralNetwork;
  public type TrainingParams = Lib.MLModels.TrainingParams;
  public type TrainingMetrics = Lib.MLModels.TrainingMetrics;
  public type FeatureSet = Lib.MLModels.FeatureSet;
  public type ModelArchitecture = Lib.MLModels.ModelArchitecture;
  public type TimeSeries = Lib.MLModels.TimeSeries;
  public type TimeSeriesConfig = Lib.MLModels.TimeSeriesConfig;
  public type PredictionInterval = Lib.MLModels.PredictionInterval;
  public type ModelPersistenceFormat = Lib.MLModels.ModelPersistenceFormat;
  
  // =========================================================================
  // ORIGINAL ML MODEL FUNCTIONS
  // =========================================================================
  
  public func createModel(modelType: ModelType, config: ModelConfig) : Model {
    mlModelsInstance.createModel(modelType, config)
  };
  
  public func trainModel(model: Model, trainingData: [DataPoint]) : Model {
    mlModelsInstance.trainModel(model, trainingData)
  };
  
  public func predict(model: Model, input: DataPoint) : PredictionResult {
    mlModelsInstance.predict(model, input)
  };
  
  public func evaluateModel(model: Model, testData: [DataPoint]) : Float {
    mlModelsInstance.evaluateModel(model, testData)
  };
  
  // =========================================================================
  // NEW NEURAL NETWORK FUNCTIONS
  // =========================================================================
  
  // Neural Network functions
  public func createNeuralNetwork(
    inputSize: Nat,
    hiddenLayers: [Nat],
    outputSize: Nat,
    activation: ActivationFunction
  ) : NeuralNetwork {
    mlModelsInstance.createNeuralNetwork(inputSize, hiddenLayers, outputSize, activation)
  };
  
  public func trainNeuralNetwork(
    network: NeuralNetwork,
    trainingData: [(FeatureSet, FeatureSet)],
    params: TrainingParams
  ) : (NeuralNetwork, TrainingMetrics) {
    mlModelsInstance.trainNeuralNetwork(network, trainingData, params)
  };
  
  public func forwardPass(network: NeuralNetwork, input: FeatureSet) : FeatureSet {
    mlModelsInstance.forwardPass(network, input)
  };
  
  public func serializeModel(
    network: NeuralNetwork,
    format: ModelPersistenceFormat
  ) : Text {
    mlModelsInstance.serializeModel(network, format)
  };
  
  public func deserializeModel(
    serialized: Text,
    format: ModelPersistenceFormat
  ) : ?NeuralNetwork {
    mlModelsInstance.deserializeModel(serialized, format)
  };
  
  // Advanced Prediction Models functions
  public func createTimeSeriesModel(config: TimeSeriesConfig) : Model {
    mlModelsInstance.createTimeSeriesModel(config)
  };
  
  public func trainTimeSeriesModel(
    model: Model,
    timeSeries: TimeSeries,
    windowSize: Nat
  ) : Model {
    mlModelsInstance.trainTimeSeriesModel(model, timeSeries, windowSize)
  };
  
  public func predictTimeSeries(
    model: Model,
    history: TimeSeries,
    horizon: Nat,
    confidenceLevel: Float
  ) : (TimeSeries, [PredictionInterval]) {
    mlModelsInstance.predictTimeSeries(model, history, horizon, confidenceLevel)
  };
  
  public func generateFeatures(
    timeSeries: TimeSeries,
    featureCount: Nat
  ) : [FeatureSet] {
    mlModelsInstance.generateFeatures(timeSeries, featureCount)
  };
  
  // =========================================================================
  // BACKWARDS COMPATIBILITY CLASS
  // =========================================================================
  
  // For backward compatibility, keep the class available but have it delegate to the singleton
  public class MLModelsClass() {
    // Original ML model functions
    public func createModel(modelType: ModelType, config: ModelConfig) : Model {
      mlModelsInstance.createModel(modelType, config)
    };
    
    public func trainModel(model: Model, trainingData: [DataPoint]) : Model {
      mlModelsInstance.trainModel(model, trainingData)
    };
    
    public func predict(model: Model, input: DataPoint) : PredictionResult {
      mlModelsInstance.predict(model, input)
    };
    
    public func evaluateModel(model: Model, testData: [DataPoint]) : Float {
      mlModelsInstance.evaluateModel(model, testData)
    };
    
    // New Neural Network functions
    public func createNeuralNetwork(
      inputSize: Nat,
      hiddenLayers: [Nat],
      outputSize: Nat,
      activation: ActivationFunction
    ) : NeuralNetwork {
      mlModelsInstance.createNeuralNetwork(inputSize, hiddenLayers, outputSize, activation)
    };
    
    public func trainNeuralNetwork(
      network: NeuralNetwork,
      trainingData: [(FeatureSet, FeatureSet)],
      params: TrainingParams
    ) : (NeuralNetwork, TrainingMetrics) {
      mlModelsInstance.trainNeuralNetwork(network, trainingData, params)
    };
    
    public func forwardPass(network: NeuralNetwork, input: FeatureSet) : FeatureSet {
      mlModelsInstance.forwardPass(network, input)
    };
    
    public func serializeModel(
      network: NeuralNetwork,
      format: ModelPersistenceFormat
    ) : Text {
      mlModelsInstance.serializeModel(network, format)
    };
    
    public func deserializeModel(
      serialized: Text,
      format: ModelPersistenceFormat
    ) : ?NeuralNetwork {
      mlModelsInstance.deserializeModel(serialized, format)
    };
    
    // Advanced Prediction Models functions
    public func createTimeSeriesModel(config: TimeSeriesConfig) : Model {
      mlModelsInstance.createTimeSeriesModel(config)
    };
    
    public func trainTimeSeriesModel(
      model: Model,
      timeSeries: TimeSeries,
      windowSize: Nat
    ) : Model {
      mlModelsInstance.trainTimeSeriesModel(model, timeSeries, windowSize)
    };
    
    public func predictTimeSeries(
      model: Model,
      history: TimeSeries,
      horizon: Nat,
      confidenceLevel: Float
    ) : (TimeSeries, [PredictionInterval]) {
      mlModelsInstance.predictTimeSeries(model, history, horizon, confidenceLevel)
    };
    
    public func generateFeatures(
      timeSeries: TimeSeries,
      featureCount: Nat
    ) : [FeatureSet] {
      mlModelsInstance.generateFeatures(timeSeries, featureCount)
    };
  };
};