// Enhanced PricePredictor Singleton Module
// Implements a singleton pattern for price prediction functionality
// Enhanced with gas price prediction capabilities from the archive module

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Time "mo:base/Time";
import _HashMap "mo:base/HashMap";
import Buffer "mo:base/Buffer";
import _Option "mo:base/Option";

module {
  // =========================================================================
  // 📊 ORIGINAL NEURAL NETWORK TYPES 
  // =========================================================================

  public type NNLayer = {
    weights: [[Float]]; // Matrix of weights
    biases: [Float];    // Biases for each neuron
    activation: ActivationFunction;
  };

  public type ActivationFunction = {
    #ReLU;
    #Sigmoid;
    #Tanh;
    #LeakyReLU;
    #Linear;
  };

  public type NeuralNetwork = {
    var layers: [NNLayer];
    var learningRate: Float;
  };

  public type PriceDataPoint = {
    timestamp: Int;
    price: Float;
    volume: Float;
    marketCap: Float;
  };

  public type TokenPriceData = {
    symbol: Text;
    data: [PriceDataPoint];
  };

  public type PriceModelConfig = {
    inputFeatures: Nat;   // Number of input features
    timeSteps: Nat;       // How many time steps to consider
    predictionHorizon: Nat; // How far ahead to predict (in time units)
    hiddenLayerSizes: [Nat]; // Sizes of hidden layers
    symbol: Text;         // Token symbol
  };

  public type PricePrediction = {
    predictedPrice: Float;
    confidence: Float;
    timeHorizon: Int;     // When this prediction is for
    timestamp: Int;       // When this prediction was made
  };

  // =========================================================================
  // 📊 NEW GAS PRICE PREDICTION TYPES 
  // =========================================================================

  public type ChainId = Text;
  
  public type GasUnit = {
    #gwei;  // Ethereum and EVM chains
    #lamports;  // Solana
    #cycles;  // Internet Computer
    #custom : Text;  // Custom chain units
  };
  
  public type GasPriceLevel = {
    #low;
    #average;
    #fast;
    #urgent;
    #custom : Nat;  // Custom percentile
  };
  
  public type TimeFrame = {
    #immediate;  // Next few minutes
    #shortTerm;  // Next few hours
    #mediumTerm;  // Next 24 hours
    #longTerm;   // Next week
  };
  
  public type GasPrice = {
    price : Float;
    unit : GasUnit;
    timestamp : Int;
    confidence : Float;  // 0.0 to 1.0
  };
  
  public type GasPrediction = {
    chainId : ChainId;
    current : GasPrice;
    predictions : [(TimeFrame, GasPrice)];
    trend : {
      #rising;
      #falling;
      #steady; // Changed from #stable to #steady to avoid reserved keyword
      #volatile;
    };
    lastUpdated : Int;
  };
  
  public type GasHistory = {
    chainId : ChainId;
    timeframe : TimeFrame;
    prices : [(Int, Float)];  // timestamp, price pairs
    average : Float;
    median : Float;
    min : Float;
    max : Float;
  };
  
  public type ChainGasModel = {
    chainId : ChainId;
    unit : GasUnit;
    baseMultiplier : Float;
    priorityMultiplier : Float;
    supportsEIP1559 : Bool;
    historicalVolatility : Float;
    predictiveAccuracy : Float;
    updateFrequency : Nat;  // In seconds
  };

  // =========================================================================
  // MODULE STATE
  // =========================================================================
  
  // Instead of module-level variable, we'll use a function that creates a new instance

  // Default supported chains and their gas models
  private let defaultChainModels : [(ChainId, ChainGasModel)] = [
    ("ETH", {
      chainId = "ETH";
      unit = #gwei;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.5;
      supportsEIP1559 = true;
      historicalVolatility = 0.25;
      predictiveAccuracy = 0.85;
      updateFrequency = 15;  // 15 seconds (1 block)
    }),
    ("BTC", {
      chainId = "BTC";
      unit = #custom "sats/vbyte";
      baseMultiplier = 1.0;
      priorityMultiplier = 2.0;
      supportsEIP1559 = false;
      historicalVolatility = 0.3;
      predictiveAccuracy = 0.8;
      updateFrequency = 600;  // ~10 minutes (1 block)
    }),
    ("ICP", {
      chainId = "ICP";
      unit = #cycles;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.0;
      supportsEIP1559 = false;
      historicalVolatility = 0.05;
      predictiveAccuracy = 0.95;
      updateFrequency = 1;  // 1 second
    }),
    ("SOL", {
      chainId = "SOL";
      unit = #lamports;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.2;
      supportsEIP1559 = false;
      historicalVolatility = 0.1;
      predictiveAccuracy = 0.9;
      updateFrequency = 1;  // ~1 second
    })
  ];

  // Helper function for random float generation (simple pseudorandom implementation)
  private func randomFloat() : Float {
    // In a real implementation, this would use a proper PRNG
    // This is a very naive implementation for demonstration
    let seed = Float.fromInt(Time.now() % 10000) / 10000.0;
    (seed * 15.0) % 1.0
  };
  
  // Custom implementation of hyperbolic tangent since Float module doesn't provide it
  private func tanh(x : Float) : Float {
    // tanh(x) = (e^x - e^-x) / (e^x + e^-x)
    let exp_x = Float.exp(x);
    let exp_neg_x = Float.exp(-x);
    (exp_x - exp_neg_x) / (exp_x + exp_neg_x)
  };

  // =========================================================================
  // NEURAL NETWORK IMPLEMENTATION
  // =========================================================================

  public func createNeuralNetwork(
    architecture: [Nat],
    learningRate: Float
  ) : NeuralNetwork {
    if (architecture.size() < 2) {
      Debug.trap("Neural network must have at least input and output layers");
    };
    
    let layers = Array.tabulate<NNLayer>(architecture.size() - 1, func(i) {
      let inputSize = architecture[i];
      let outputSize = architecture[i + 1];
      
      // Xavier/Glorot initialization for better convergence
      let scale = Float.sqrt(6.0 / Float.fromInt(inputSize + outputSize));
      
      // Initialize weights randomly between -scale and scale
      let weights = Array.tabulate<[Float]>(outputSize, func _ {
        Array.tabulate<Float>(inputSize, func _ {
          // Simple pseudo-random initialization
          (randomFloat() * 2.0 - 1.0) * scale
        })
      });
      
      // Initialize biases to small random values
      let biases = Array.tabulate<Float>(outputSize, func _ {
        (randomFloat() * 0.2 - 0.1)
      });
      
      // Use ReLU for hidden layers, Linear for output
      // Safe check for last hidden layer that won't trap
      let isLastHiddenLayer = if (architecture.size() >= 2 and i < architecture.size()) { 
        Nat.equal(i, architecture.size() - 2) 
      } else { 
        false 
      };
      let activation = if (isLastHiddenLayer) { #Linear } else { #ReLU };
      
      {
        weights = weights;
        biases = biases;
        activation = activation;
      }
    });
    
    {
      var layers = layers;
      var learningRate = learningRate;
    }
  };

  public func getPriceModelArchitecture(config: PriceModelConfig) : [Nat] {
    // Architecture: input layer -> hidden layers -> output layer (1 neuron for price)
    let inputSize = config.inputFeatures * config.timeSteps;
    let outputSize = 1;  // Single price prediction
    
    // Create a complete architecture including input, hidden, and output
    let architecture = Array.tabulate<Nat>(
      config.hiddenLayerSizes.size() + 2,  // +2 for input and output layers
      func (i) {
        if (i == 0) { inputSize }
        else if (i == config.hiddenLayerSizes.size() + 1) { outputSize }
        else { config.hiddenLayerSizes[i - 1] }
      }
    );
    
    architecture
  };

  public func createPricePredictionModel(config: PriceModelConfig) : NeuralNetwork {
    let architecture = getPriceModelArchitecture(config);
    createNeuralNetwork(architecture, 0.01)  // Default learning rate 0.01
  };

  public func forward(
    network: NeuralNetwork,
    input: [Float]
  ) : [Float] {
    var currentActivations = input;
    
    // Forward pass through each layer
    for (layer in network.layers.vals()) {
      let outputSize = layer.biases.size();
      let nextActivations = Array.tabulate<Float>(outputSize, func (j) {
        var sum = layer.biases[j];
        
        // Weighted sum of inputs
        for (i in Iter.range(0, currentActivations.size() - 1)) {
          sum += layer.weights[j][i] * currentActivations[i];
        };
        
        // Apply activation function
        switch (layer.activation) {
          case (#ReLU) { Float.max(0.0, sum) };
          case (#Sigmoid) { 1.0 / (1.0 + Float.exp(-sum)) };
          case (#Tanh) { tanh(sum) };
          case (#LeakyReLU) { Float.max(0.01 * sum, sum) };
          case (#Linear) { sum };
        }
      });
      
      currentActivations := nextActivations;
    };
    
    currentActivations
  };

  // =========================================================================
  // GAS PRICE PREDICTION IMPLEMENTATION
  // =========================================================================

  public func getCurrentGasPrice(chainId : ChainId) : ?GasPrice {
    // In a real implementation, this would fetch the current price from an oracle
    // For demonstration, we generate a synthetic price
    
    let chainModel = getChainModel(chainId);
    switch (chainModel) {
      case (null) { null };
      case (?model) {
        let basePrice = switch (model.chainId) {
          case ("ETH") { 50.0 + (randomFloat() * 20.0) }; // ~50-70 gwei
          case ("BTC") { 20.0 + (randomFloat() * 10.0) }; // ~20-30 sats/vbyte
          case ("SOL") { 5000.0 + (randomFloat() * 1000.0) }; // ~5000-6000 lamports
          case ("ICP") { 400000.0 + (randomFloat() * 100000.0) }; // ~400K-500K cycles
          case (_) { 10.0 + (randomFloat() * 5.0) }; // default
        };
        
        ?{
          price = basePrice;
          unit = model.unit;
          timestamp = Time.now();
          confidence = 0.95; // High confidence for current price
        }
      };
    }
  };

  public func getPredictedGasPrice(
    chainId : ChainId,
    level : GasPriceLevel,
    timeframe : TimeFrame
  ) : ?GasPrice {
    let currentGasPrice = getCurrentGasPrice(chainId);
    let chainModel = getChainModel(chainId);
    
    switch (currentGasPrice, chainModel) {
      case (null, _) { null };
      case (_, null) { null };
      case (?current, ?model) {
        let basePrice = current.price;
        
        // Apply level multiplier
        let levelMultiplier = switch (level) {
          case (#low) { 0.8 };
          case (#average) { 1.0 };
          case (#fast) { 1.5 };
          case (#urgent) { 2.0 };
          case (#custom(percentile)) { 
            0.5 + (Float.fromInt(percentile) / 50.0)  // Scale from 0.5 to 2.5
          };
        };
        
        // Apply time multiplier (prices are more uncertain further in the future)
        let timeMultiplier = switch (timeframe) {
          case (#immediate) { 1.0 };
          case (#shortTerm) { 1.0 + (randomFloat() * 0.5) }; // Up to 50% variation
          case (#mediumTerm) { 1.0 + (randomFloat() * 1.0) - 0.5 }; // -50% to +50%
          case (#longTerm) { 1.0 + (randomFloat() * 2.0) - 1.0 }; // -100% to +100%
        };
        
        // Calculate confidence based on time frame and model accuracy
        let confidence = switch (timeframe) {
          case (#immediate) { model.predictiveAccuracy };
          case (#shortTerm) { model.predictiveAccuracy * 0.8 };
          case (#mediumTerm) { model.predictiveAccuracy * 0.6 };
          case (#longTerm) { model.predictiveAccuracy * 0.4 };
        };
        
        let predictedPrice = basePrice * levelMultiplier * timeMultiplier;
        
        ?{
          price = predictedPrice;
          unit = current.unit;
          timestamp = Time.now();
          confidence = confidence;
        }
      };
    }
  };

  public func getGasPricePrediction(chainId : ChainId) : ?GasPrediction {
    let currentPrice = getCurrentGasPrice(chainId);
    
    switch (currentPrice) {
      case (null) { null };
      case (?current) {
        // Generate predictions for different timeframes
        var predictions = Buffer.Buffer<(TimeFrame, GasPrice)>(4);
        
        let immediatePrice = getPredictedGasPrice(chainId, #average, #immediate);
        let shortTermPrice = getPredictedGasPrice(chainId, #average, #shortTerm);
        let mediumTermPrice = getPredictedGasPrice(chainId, #average, #mediumTerm);
        let longTermPrice = getPredictedGasPrice(chainId, #average, #longTerm);
        
        switch (immediatePrice) { case (?p) { predictions.add((#immediate, p)) }; case (_) {} };
        switch (shortTermPrice) { case (?p) { predictions.add((#shortTerm, p)) }; case (_) {} };
        switch (mediumTermPrice) { case (?p) { predictions.add((#mediumTerm, p)) }; case (_) {} };
        switch (longTermPrice) { case (?p) { predictions.add((#longTerm, p)) }; case (_) {} };
        
        // Determine trend
        let trend = determineTrend(Buffer.toArray(predictions));
        
        ?{
          chainId = chainId;
          current = current;
          predictions = Buffer.toArray(predictions);
          trend = trend;
          lastUpdated = Time.now();
        }
      };
    }
  };

  // =========================================================================
  // HELPER FUNCTIONS
  // =========================================================================
  
  private func getChainModel(chainId : ChainId) : ?ChainGasModel {
    for ((id, model) in defaultChainModels.vals()) {
      if (id == chainId) { return ?model };
    };
    null
  };
  
  private func determineTrend(predictions : [(TimeFrame, GasPrice)]) : {#rising; #falling; #steady; #volatile} {
    if (predictions.size() < 2) { return #steady };
    
    var increasing = 0;
    var decreasing = 0;
    var lastPrice = 0.0;
    
    for (i in Iter.range(0, predictions.size() - 1)) {
      let (_, gasPrediction) = predictions[i];
      if (i > 0) {
        if (gasPrediction.price > lastPrice) { increasing += 1 };
        if (gasPrediction.price < lastPrice) { decreasing += 1 };
      };
      lastPrice := gasPrediction.price;
    };
    
    if (increasing > decreasing * 2) { #rising }
    else if (decreasing > increasing * 2) { #falling }
    else if (increasing == 0 and decreasing == 0) { #steady }
    else { #volatile }
  };
  
  // =========================================================================
  // SINGLETON IMPLEMENTATION
  // =========================================================================
  
  // Factory function to get PricePredictor instance
  public func getPricePredictor() : PricePredictor {
    PricePredictor()
  };
  
  public class PricePredictor() {
    // Original Neural Network price prediction methods
    public func createNetwork(inputSize: Nat, outputSize: Nat, hiddenLayerSizes: [Nat]) : NeuralNetwork {
      let architecture = Array.tabulate<Nat>(
        hiddenLayerSizes.size() + 2,
        func(i) {
          if (i == 0) { inputSize }
          else if (i == hiddenLayerSizes.size() + 1) { outputSize }
          else { hiddenLayerSizes[i - 1] }
        }
      );
      
      createNeuralNetwork(architecture, 0.01)
    };
    
    public func forward(network: NeuralNetwork, input: [Float]) : [Float] {
      // Direct implementation instead of self-reference
      var currentActivations = input;
      
      // Forward pass through each layer
      for (layer in network.layers.vals()) {
        let outputSize = layer.biases.size();
        let nextActivations = Array.tabulate<Float>(outputSize, func (j) {
          var sum = layer.biases[j];
          
          // Weighted sum of inputs
          for (i in Iter.range(0, currentActivations.size() - 1)) {
            sum += layer.weights[j][i] * currentActivations[i];
          };
          
          // Apply activation function
          switch (layer.activation) {
            case (#ReLU) { Float.max(0.0, sum) };
            case (#Sigmoid) { 1.0 / (1.0 + Float.exp(-sum)) };
            case (#Tanh) { tanh(sum) };
            case (#LeakyReLU) { Float.max(0.01 * sum, sum) };
            case (#Linear) { sum };
          }
        });
        
        currentActivations := nextActivations;
      };
      
      currentActivations
    };
    
    public func trainBatch(
      network: NeuralNetwork, 
      _trainingData: [(FeatureVector, [Float])], 
      learningRate: Float
    ) : NeuralNetwork {
      // TODO: Implement backpropagation for training
      // For now, just adjust the learning rate
      network.learningRate := learningRate;
      network
    };
    
    public func createModel(config: PriceModelConfig) : NeuralNetwork {
      createPricePredictionModel(config)
    };
    
    public func predict(model: NeuralNetwork, features: [Float], config: PriceModelConfig) : PricePrediction {
      let output = forward(model, features);
      
      if (output.size() == 0) {
        Debug.trap("Neural network produced no output");
      };
      
      // Extract the predicted price from the output
      let predictedPrice = output[0];
      
      // Calculate a simple confidence based on how many training epochs we've done
      // In a real implementation, this would use proper confidence metrics
      let confidence = 0.7 + (randomFloat() * 0.2);
      
      {
        predictedPrice = predictedPrice;
        confidence = confidence;
        timeHorizon = Time.now() + (config.predictionHorizon * 60 * 60 * 1000_000_000); // nanoseconds
        timestamp = Time.now();
      }
    };
    
    // New Gas Price prediction methods
    public func getCurrentGasPrice(chainId: ChainId) : ?GasPrice {
      // Implement directly instead of self-reference
      let chainModel = getChainModel(chainId);
      switch (chainModel) {
        case (null) { null };
        case (?model) {
          let basePrice = switch (model.chainId) {
            case ("ETH") { 50.0 + (randomFloat() * 20.0) }; // ~50-70 gwei
            case ("BTC") { 20.0 + (randomFloat() * 10.0) }; // ~20-30 sats/vbyte
            case ("SOL") { 5000.0 + (randomFloat() * 1000.0) }; // ~5000-6000 lamports
            case ("ICP") { 400000.0 + (randomFloat() * 100000.0) }; // ~400K-500K cycles
            case (_) { 10.0 + (randomFloat() * 5.0) }; // default
          };
          
          ?{
            price = basePrice;
            unit = model.unit;
            timestamp = Time.now();
            confidence = 0.95; // High confidence for current price
          }
        };
      }
    };
    
    public func getPredictedGasPrice(
      chainId: ChainId,
      level: GasPriceLevel,
      timeframe: TimeFrame
    ) : ?GasPrice {
      // Directly implement instead of self-reference
      let currentGasPrice = getCurrentGasPrice(chainId);
      let chainModel = getChainModel(chainId);
      
      switch (currentGasPrice, chainModel) {
        case (null, _) { null };
        case (_, null) { null };
        case (?current, ?model) {
          let basePrice = current.price;
          
          // Apply level multiplier
          let levelMultiplier = switch (level) {
            case (#low) { 0.8 };
            case (#average) { 1.0 };
            case (#fast) { 1.5 };
            case (#urgent) { 2.0 };
            case (#custom(percentile)) { 
              0.5 + (Float.fromInt(percentile) / 50.0)  // Scale from 0.5 to 2.5
            };
          };
          
          // Apply time multiplier (prices are more uncertain further in the future)
          let timeMultiplier = switch (timeframe) {
            case (#immediate) { 1.0 };
            case (#shortTerm) { 1.0 + (randomFloat() * 0.5) }; // Up to 50% variation
            case (#mediumTerm) { 1.0 + (randomFloat() * 1.0) - 0.5 }; // -50% to +50%
            case (#longTerm) { 1.0 + (randomFloat() * 2.0) - 1.0 }; // -100% to +100%
          };
          
          // Calculate confidence based on time frame and model accuracy
          let confidence = switch (timeframe) {
            case (#immediate) { model.predictiveAccuracy };
            case (#shortTerm) { model.predictiveAccuracy * 0.8 };
            case (#mediumTerm) { model.predictiveAccuracy * 0.6 };
            case (#longTerm) { model.predictiveAccuracy * 0.4 };
          };
          
          let predictedPrice = basePrice * levelMultiplier * timeMultiplier;
          
          ?{
            price = predictedPrice;
            unit = current.unit;
            timestamp = Time.now();
            confidence = confidence;
          }
        };
      }
    };
    
    public func getGasPricePrediction(chainId: ChainId) : ?GasPrediction {
      // Implement directly
      let currentPrice = getCurrentGasPrice(chainId);
      
      switch (currentPrice) {
        case (null) { null };
        case (?current) {
          // Generate predictions for different timeframes
          var predictions = Buffer.Buffer<(TimeFrame, GasPrice)>(4);
          
          let immediatePrice = getPredictedGasPrice(chainId, #average, #immediate);
          let shortTermPrice = getPredictedGasPrice(chainId, #average, #shortTerm);
          let mediumTermPrice = getPredictedGasPrice(chainId, #average, #mediumTerm);
          let longTermPrice = getPredictedGasPrice(chainId, #average, #longTerm);
          
          switch (immediatePrice) { case (?p) { predictions.add((#immediate, p)) }; case (_) {} };
          switch (shortTermPrice) { case (?p) { predictions.add((#shortTerm, p)) }; case (_) {} };
          switch (mediumTermPrice) { case (?p) { predictions.add((#mediumTerm, p)) }; case (_) {} };
          switch (longTermPrice) { case (?p) { predictions.add((#longTerm, p)) }; case (_) {} };
          
          // Determine trend
          let trend = determineTrend(Buffer.toArray(predictions));
          
          ?{
            chainId = chainId;
            current = current;
            predictions = Buffer.toArray(predictions);
            trend = trend;
            lastUpdated = Time.now();
          }
        };
      }
    };
    
    public func getRecommendedGasPrice(
      chainId: ChainId,
      level: GasPriceLevel
    ) : ?GasPrice {
      // Simply use the getPredictedGasPrice with immediate timeframe
      getPredictedGasPrice(chainId, level, #immediate)
    };
  };
  
  // Feature vector type alias for training data
  public type FeatureVector = [Float];
  
  public func getInstance() : PricePredictor {
    // Simply create a new instance each time
    // In a real application, you might want to implement a proper caching strategy
    // outside the module scope
    PricePredictor()
  };
  
  // Public module-level functions that delegate to the singleton
  
  // Original price prediction functions
  public func createModel(config: PriceModelConfig) : NeuralNetwork {
    getInstance().createModel(config)
  };
  
  public func predict(model: NeuralNetwork, features: [Float], config: PriceModelConfig) : PricePrediction {
    getInstance().predict(model, features, config)
  };
  
  // Deliberately NOT exposing gas price functions at module level to avoid duplicate definitions
  // These should be accessed through the singleton instance
};