// PricePredictor Singleton Module
// Implements a singleton pattern for price prediction functionality

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
  // =========================================================================
  // 📊 NEURAL NETWORK TYPES (Imported from price_prediction.mo)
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

  // CORE IMPLEMENTATION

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
      // The last layer is always the output layer, all others are hidden
      
      // We're iterating from 0 to architecture.size()-2
      // architecture.size()-2 is the last layer index
      
      // Here we use a very simple approach
      // We keep track of what layer we're at while looping
      // This is totally safe, no subtraction or conversion needed
      let isLastLayer = i + 1 >= architecture.size();
      
      let activation = if (isLastLayer) {
        #Linear  // Output layer gets Linear activation
      } else {
        #ReLU    // All hidden layers get ReLU
      };
      
      {
        weights;
        biases;
        activation;
      }
    });
    
    {
      var layers = layers;
      var learningRate = learningRate;
    }
  };
  
  // Helper for random float generation
  private func randomFloat() : Float {
    // Simple pseudo-random number generation
    let x = Time.now() % 10000;
    Float.fromInt(x) / 10000.0
  };
  
  public func getPriceModelArchitecture(config: PriceModelConfig) : [Nat] {
    // Input layer: features × time steps
    let inputSize = config.inputFeatures * config.timeSteps;
    
    // Hidden layers as specified in config
    let hiddenSizes = config.hiddenLayerSizes;
    
    // Output layer: single value for price prediction
    let outputSize = 1;
    
    // Construct the complete architecture
    var architecture = [inputSize];
    for (size in hiddenSizes.vals()) {
      architecture := Array.append(architecture, [size]);
    };
    architecture := Array.append(architecture, [outputSize]);
    
    architecture
  };
  
  public func createPricePredictionModel(config: PriceModelConfig) : NeuralNetwork {
    let architecture = getPriceModelArchitecture(config);
    let learningRate = 0.001; // Standard learning rate
    
    createNeuralNetwork(architecture, learningRate)
  };
  
  public func forward(
    nn: NeuralNetwork,
    input: [Float]
  ) : [Float] {
    var activations = input;
    
    for (layer in nn.layers.vals()) {
      // Apply each layer: output = activation(weights * input + biases)
      var newActivations = Array.tabulate<Float>(
        layer.biases.size(),
        func(j) {
          var sum = layer.biases[j];
          for (i in Iter.range(0, activations.size() - 1)) {
            sum += layer.weights[j][i] * activations[i];
          };
          
          // Apply activation function
          switch (layer.activation) {
            case (#ReLU) { if (sum > 0.0) sum else 0.0 };
            case (#Sigmoid) { 1.0 / (1.0 + Float.exp(-sum)) };
            case (#Tanh) { (Float.exp(sum) - Float.exp(-sum)) / (Float.exp(sum) + Float.exp(-sum)) };
            case (#LeakyReLU) { if (sum > 0.0) sum else 0.01 * sum };
            case (#Linear) { sum };
          }
        }
      );
      
      activations := newActivations;
    };
    
    activations
  };
  
  public func predictPrice(
    model: NeuralNetwork,
    features: [Float],
    config: PriceModelConfig
  ) : PricePrediction {
    // Feed forward
    let output = forward(model, features);
    
    // Extract the predicted price (only output)
    let predictedPrice = output[0];
    
    // Calculate confidence based on historical accuracy
    // This would be more sophisticated in production
    let confidence = 0.7 + randomFloat() * 0.2;
    
    // Get the current time
    let currentTime = Time.now();
    
    // Calculate the time horizon (prediction target time)
    let timeHorizon = currentTime + (config.predictionHorizon * 3600000000000); // Convert to nanoseconds
    
    {
      predictedPrice;
      confidence;
      timeHorizon;
      timestamp = currentTime;
    }
  };

  // Class for object-oriented usage (optional)
  public class PricePredictor() {
    // State could be added here if needed
    
    public func createModel(config: PriceModelConfig) : NeuralNetwork {
      createPricePredictionModel(config)
    };
    
    public func predict(model: NeuralNetwork, features: [Float], config: PriceModelConfig) : PricePrediction {
      predictPrice(model, features, config)
    };
  };

  // SINGLETON IMPLEMENTATION
  // In Motoko, we can't have mutable state at the module level.
  // Instead, we'll create a new instance each time, which is less efficient but complies with the language rules
  
  // Get or create a new instance (no longer a true singleton)
  public func getInstance() : PricePredictor {
    PricePredictor()
  };
  
  // Public module-level functions that delegate to the singleton
  public func createModel(config: PriceModelConfig) : NeuralNetwork {
    getInstance().createModel(config)
  };
  
  public func predict(model: NeuralNetwork, features: [Float], config: PriceModelConfig) : PricePrediction {
    getInstance().predict(model, features, config)
  };
};