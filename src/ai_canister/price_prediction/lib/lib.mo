// =========================================================================
// File: src/ai_canister/price_prediction.mo
//
// Neural Network Price Prediction Model for Zenswap AI
// This module implements a neural network model for predicting crypto
// asset prices based on historical data and market indicators.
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
import Random "mo:base/Random";
import Char "mo:base/Char";
import Nat32 "mo:base/Nat32";

module {
  // =========================================================================
  // 📊 NEURAL NETWORK TYPES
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
    layers: [NNLayer];
    inputSize: Nat;
    outputSize: Nat;
    learningRate: Float;
    lastUpdated: Int;
    trainingIterations: Nat;
    errorHistory: [Float];
  };

  public type PriceModelConfig = {
    modelType: ModelType;
    timeframe: Timeframe;
    featureSet: FeatureSet;
    token: Text;
    chain: Text;
  };

  public type ModelType = {
    #ShortTerm;   // 1-24 hours
    #MediumTerm;  // 1-7 days
    #LongTerm;    // 1-4 weeks
  };

  public type Timeframe = {
    #Minutes5;
    #Minutes15;
    #Minutes30;
    #Hours1;
    #Hours4;
    #Hours12;
    #Days1;
  };

  public type FeatureSet = {
    #Basic;       // OHLCV only
    #Technical;   // OHLCV + technical indicators
    #Advanced;    // Technical + sentiment + blockchain metrics
    #Full;        // All available features
  };

  public type PricePrediction = {
    symbol: Text;
    chain: Text;
    currentPrice: Float;
    predictions: [(Text, PricePoint)]; // (timeframe, prediction)
    confidence: Float;
    supportLevels: [Float];
    resistanceLevels: [Float];
    trendStrength: Float;
    volatilityForecast: Float;
    predictionId: Text;
    timestamp: Int;
  };

  public type PricePoint = {
    timestamp: Int;
    price: Float;
    upperBound: Float; // Upper confidence interval
    lowerBound: Float; // Lower confidence interval
    probability: Float;
  };

  public type TrainingDataPoint = {
    features: [Float];
    target: Float;
    timestamp: Int;
  };

  // =========================================================================
  // 🧠 NEURAL NETWORK IMPLEMENTATION
  // =========================================================================

  // Create a new neural network with specified architecture
  public func createNeuralNetwork(
    architecture: [Nat],
    learningRate: Float
  ) : NeuralNetwork {
    if (architecture.size() < 2) {
      Debug.trap("Neural network must have at least input and output layers");
    };

    let layerCount = architecture.size() - 1;
    let layersBuffer = Buffer.Buffer<NNLayer>(layerCount);

    for (i in Iter.range(0, layerCount - 1)) {
      let inputSize = architecture[i];
      let outputSize = architecture[i + 1];
      
      // Initialize weights with small random values
      let weightsBuffer = Buffer.Buffer<[Float]>(inputSize);
      for (_ in Iter.range(0, inputSize - 1)) {
        let neuronWeights = Array.tabulate<Float>(
          outputSize, 
          func(j) { (Float.fromInt((Time.now() + Int.fromNat(j)) % 1000)) / 1000.0 * 0.2 - 0.1 }
        );
        weightsBuffer.add(neuronWeights);
      };
      
      // Initialize biases with zeros
      let biases = Array.tabulate<Float>(
        outputSize, 
        func(_) { 0.0 }
      );
      
      // Choose activation function based on layer position
      let activation = if (i == layerCount - 1) {
        #Linear // Output layer
      } else {
        #ReLU // Hidden layers
      };
      
      layersBuffer.add({
        weights = Buffer.toArray(weightsBuffer);
        biases = biases;
        activation = activation;
      });
    };
    
    {
      layers = Buffer.toArray(layersBuffer);
      inputSize = architecture[0];
      outputSize = architecture[architecture.size() - 1];
      learningRate = learningRate;
      lastUpdated = Time.now();
      trainingIterations = 0;
      errorHistory = [];
    }
  };

  // Forward pass through the neural network
  public func predict(
    network: NeuralNetwork,
    input: [Float]
  ) : [Float] {
    if (input.size() != network.inputSize) {
      Debug.trap("Input size mismatch");
    };
    
    var currentOutput = input;
    
    for (layer in Iter.fromArray(network.layers)) {
      // Matrix multiplication: input * weights + biases
      let layerOutput = Buffer.Buffer<Float>(layer.biases.size());
      
      for (j in Iter.range(0, layer.biases.size() - 1)) {
        var sum = layer.biases[j];
        
        for (i in Iter.range(0, currentOutput.size() - 1)) {
          sum += currentOutput[i] * layer.weights[i][j];
        };
        
        // Apply activation function
        let activatedValue = applyActivation(sum, layer.activation);
        layerOutput.add(activatedValue);
      };
      
      currentOutput := Buffer.toArray(layerOutput);
    };
    
    currentOutput
  };

  // Train the neural network on a batch of data using backpropagation
  public func trainBatch(
    network: NeuralNetwork,
    trainingData: [TrainingDataPoint],
    epochs: Nat
  ) : NeuralNetwork {
    var updatedNetwork = network;
    var errorHistory = Buffer.Buffer<Float>(network.errorHistory.size() + epochs);
    
    // Copy existing error history
    for (error in Iter.fromArray(network.errorHistory)) {
      errorHistory.add(error);
    };
    
    // Train for specified number of epochs
    for (_ in Iter.range(0, epochs - 1)) {
      var epochError : Float = 0.0;
      
      // Process each training example
      for (dataPoint in Iter.fromArray(trainingData)) {
        let features = dataPoint.features;
        let target = [dataPoint.target]; // Single output value
        
        // Forward pass
        let prediction = predict(updatedNetwork, features);
        
        // Calculate error
        let errors = Array.tabulate<Float>(
          target.size(), 
          func(i) { target[i] - prediction[i] }
        );
        
        // Calculate mean squared error for this example
        let mse = Array.foldLeft<Float, Float>(
          Array.map<Float, Float>(errors, func(e) { e * e }), 
          0.0, 
          func(acc, val) { acc + val }
        ) / Float.fromInt(errors.size());
        
        epochError += mse;
        
        // Backward pass (backpropagation)
        updatedNetwork := backpropagate(updatedNetwork, features, prediction, errors);
      };
      
      // Calculate average error for this epoch
      let avgError = epochError / Float.fromInt(trainingData.size());
      errorHistory.add(avgError);
    };
    
    // Return updated network with new error history
    {
      updatedNetwork with
      errorHistory = Buffer.toArray(errorHistory);
      trainingIterations = updatedNetwork.trainingIterations + epochs;
      lastUpdated = Time.now();
    }
  };

  // =========================================================================
  // 📊 PRICE PREDICTION FUNCTIONS
  // =========================================================================

  // Initialize a price prediction model for a specific token
  public func createPricePredictionModel(config: PriceModelConfig) : NeuralNetwork {
    let architecture = getPriceModelArchitecture(config);
    let learningRate = 0.001; // Standard learning rate
    
    createNeuralNetwork(architecture, learningRate)
  };

  // Predict future price movement for a token
  public func predictPrice(
    model: NeuralNetwork,
    token: Text,
    chain: Text,
    currentPrice: Float,
    features: [Float],
    timeframes: [Text]
  ) : PricePrediction {
    // Generate predictions for each timeframe
    let predictions = Buffer.Buffer<(Text, PricePoint)>(timeframes.size());
    let now = Time.now();
    
    // Base confidence on model's error history
    let modelConfidence = calculateModelConfidence(model);
    
    // Use the model to predict future prices
    let outputValues = predict(model, features);
    
    for (i in Iter.range(0, timeframes.size() - 1)) {
      let timeframe = timeframes[i];
      let priceChange = if (i < outputValues.size()) {
        outputValues[i]
      } else {
        0.0 // Default if not enough outputs
      };
      
      // Calculate predicted price based on current price and predicted change
      let predictedPrice = currentPrice * (1.0 + priceChange);
      
      // Add variation based on timeframe (further out has wider bounds)
      let varianceFactor = switch (timeframe) {
        case "1h" { 0.005 };
        case "4h" { 0.01 };
        case "12h" { 0.015 };
        case "24h" { 0.02 };
        case "3d" { 0.035 };
        case "7d" { 0.05 };
        case "14d" { 0.075 };
        case "30d" { 0.1 };
        case _ { 0.02 };
      };
      
      // Calculate confidence intervals
      let upperBound = predictedPrice * (1.0 + varianceFactor);
      let lowerBound = predictedPrice * (1.0 - varianceFactor);
      
      // Adjust probability based on confidence and timeframe
      let probability = modelConfidence * (1.0 - (Float.fromInt(i) * 0.05));
      
      // Calculate prediction timestamp based on timeframe
      let predTimestamp = now + timeframeToSeconds(timeframe);
      
      // Create price point prediction
      let pricePoint : PricePoint = {
        timestamp = predTimestamp;
        price = predictedPrice;
        upperBound = upperBound;
        lowerBound = lowerBound;
        probability = probability;
      };
      
      predictions.add((timeframe, pricePoint));
    };
    
    // Calculate support and resistance levels
    let supportLevels = calculateSupportLevels(currentPrice, outputValues);
    let resistanceLevels = calculateResistanceLevels(currentPrice, outputValues);
    
    // Calculate trend strength based on predicted movement consistency
    let trendStrength = calculateTrendStrength(outputValues);
    
    // Calculate volatility forecast based on prediction bounds
    let volatilityForecast = calculateVolatilityForecast(predictions);
    
    // Generate unique prediction ID
    let predictionId = "pred_" # Text.fromChar(Char.fromNat32(Nat32.fromNat(now % 10000000)));
    
    {
      symbol = token;
      chain = chain;
      currentPrice = currentPrice;
      predictions = Buffer.toArray(predictions);
      confidence = modelConfidence;
      supportLevels = supportLevels;
      resistanceLevels = resistanceLevels;
      trendStrength = trendStrength;
      volatilityForecast = volatilityForecast;
      predictionId = predictionId;
      timestamp = now;
    }
  };

  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================

  // Apply activation function to a value
  private func applyActivation(value: Float, activation: ActivationFunction) : Float {
    switch (activation) {
      case (#ReLU) {
        Float.max(0.0, value)
      };
      case (#Sigmoid) {
        1.0 / (1.0 + Float.exp(-value))
      };
      case (#Tanh) {
        let expPos = Float.exp(value);
        let expNeg = Float.exp(-value);
        (expPos - expNeg) / (expPos + expNeg)
      };
      case (#LeakyReLU) {
        Float.max(0.01 * value, value)
      };
      case (#Linear) {
        value
      };
    }
  };

  // Derivative of activation function
  private func activationDerivative(value: Float, activation: ActivationFunction) : Float {
    switch (activation) {
      case (#ReLU) {
        if (value > 0.0) { 1.0 } else { 0.0 }
      };
      case (#Sigmoid) {
        let sigValue = applyActivation(value, #Sigmoid);
        sigValue * (1.0 - sigValue)
      };
      case (#Tanh) {
        let expPos = Float.exp(value);
        let expNeg = Float.exp(-value);
        let tanhValue = (expPos - expNeg) / (expPos + expNeg);
        1.0 - (tanhValue * tanhValue)
      };
      case (#LeakyReLU) {
        if (value > 0.0) { 1.0 } else { 0.01 }
      };
      case (#Linear) {
        1.0
      };
    }
  };

  // Backpropagation algorithm implementation
  private func backpropagate(
    network: NeuralNetwork,
    inputs: [Float],
    outputs: [Float],
    errors: [Float]
  ) : NeuralNetwork {
    let layerCount = network.layers.size();
    let updatedLayers = Buffer.Buffer<NNLayer>(layerCount);
    
    // Convert to arrays of buffers for mutability
    let layerOutputsBuffers = Buffer.Buffer<[Float]>(layerCount + 1);
    
    // Forward pass to store all activations
    var currentOutput = inputs;
    layerOutputsBuffers.add(currentOutput);
    
    for (layer in Iter.fromArray(network.layers)) {
      let layerOutput = Buffer.Buffer<Float>(layer.biases.size());
      
      for (j in Iter.range(0, layer.biases.size() - 1)) {
        var sum = layer.biases[j];
        
        for (i in Iter.range(0, currentOutput.size() - 1)) {
          sum += currentOutput[i] * layer.weights[i][j];
        };
        
        let activatedValue = applyActivation(sum, layer.activation);
        layerOutput.add(activatedValue);
      };
      
      currentOutput := Buffer.toArray(layerOutput);
      layerOutputsBuffers.add(currentOutput);
    };
    
    // Backward pass
    var deltas = errors;
    
    // Go through layers in reverse
    var layerIndex = layerCount - 1;
    while (layerIndex >= 0) {
      let layer = network.layers[layerIndex];
      let layerInputs = layerOutputsBuffers.get(layerIndex);
      let layerOutputs = layerOutputsBuffers.get(layerIndex + 1);
      
      // Update weights and biases based on deltas
      let updatedWeights = Buffer.Buffer<[Float]>(layer.weights.size());
      let updatedBiases = Buffer.Buffer<Float>(layer.biases.size());
      
      // Update biases
      for (j in Iter.range(0, layer.biases.size() - 1)) {
        let updatedBias = layer.biases[j] + network.learningRate * deltas[j];
        updatedBiases.add(updatedBias);
      };
      
      // Update weights
      for (i in Iter.range(0, layer.weights.size() - 1)) {
        let neuronWeights = layer.weights[i];
        let updatedNeuronWeights = Buffer.Buffer<Float>(neuronWeights.size());
        
        for (j in Iter.range(0, neuronWeights.size() - 1)) {
          let updatedWeight = neuronWeights[j] + network.learningRate * deltas[j] * layerInputs[i];
          updatedNeuronWeights.add(updatedWeight);
        };
        
        updatedWeights.add(Buffer.toArray(updatedNeuronWeights));
      };
      
      // Calculate deltas for next layer back (if not at input layer)
      if (layerIndex > 0) {
        let previousLayer = network.layers[layerIndex - 1];
        let newDeltas = Buffer.Buffer<Float>(previousLayer.biases.size());
        
        for (i in Iter.range(0, previousLayer.biases.size() - 1)) {
          var sum : Float = 0.0;
          
          for (j in Iter.range(0, layer.biases.size() - 1)) {
            sum += deltas[j] * layer.weights[i][j];
          };
          
          // Apply derivative of activation function
          let derivative = activationDerivative(layerOutputs[i], previousLayer.activation);
          newDeltas.add(sum * derivative);
        };
        
        deltas := Buffer.toArray(newDeltas);
      };
      
      // Add updated layer to result
      updatedLayers.add({
        weights = Buffer.toArray(updatedWeights);
        biases = Buffer.toArray(updatedBiases);
        activation = layer.activation;
      });
      
      layerIndex -= 1;
    };
    
    // Reverse the layers back to original order
    let reversedLayers = Array.tabulate<NNLayer>(
      layerCount,
      func(i) { updatedLayers.get(layerCount - i - 1) }
    );
    
    {
      network with
      layers = reversedLayers;
    }
  };

  // Determine the neural network architecture based on model configuration
  private func getPriceModelArchitecture(config: PriceModelConfig) : [Nat] {
    let inputSize = switch (config.featureSet) {
      case (#Basic) { 5 };  // OHLCV
      case (#Technical) { 15 }; // OHLCV + 10 technical indicators
      case (#Advanced) { 25 }; // Technical + 10 additional metrics
      case (#Full) { 40 }; // All features
    };
    
    let outputSize = switch (config.modelType) {
      case (#ShortTerm) { 3 }; // 1h, 4h, 12h predictions
      case (#MediumTerm) { 5 }; // 1h, 4h, 12h, 24h, 3d predictions
      case (#LongTerm) { 8 }; // 1h, 4h, 12h, 24h, 3d, 7d, 14d, 30d predictions
    };
    
    // Create hidden layers based on model complexity
    let hiddenSize1 = inputSize * 2;
    let hiddenSize2 = (inputSize + outputSize) / 2 * 3 / 2;
    
    [inputSize, hiddenSize1, hiddenSize2, outputSize]
  };

  // Calculate model confidence based on error history
  private func calculateModelConfidence(model: NeuralNetwork) : Float {
    if (model.errorHistory.size() == 0) {
      return 0.5; // Default confidence if no training has occurred
    };
    
    // Use the most recent errors (last 10 or fewer)
    let errorCount = Nat.min(10, model.errorHistory.size());
    let recentErrors = Array.tabulate<Float>(
      errorCount,
      func(i) { model.errorHistory[model.errorHistory.size() - errorCount + i] }
    );
    
    // Calculate average recent error
    let avgError = Array.foldLeft<Float, Float>(
      recentErrors, 
      0.0, 
      func(acc, val) { acc + val }
    ) / Float.fromInt(recentErrors.size());
    
    // Convert error to confidence score (0.5-0.95)
    let baseConfidence = Float.max(0.5, Float.min(0.95, 1.0 - avgError));
    
    // Adjust for training iterations (more training = higher confidence)
    let trainingBonus = Float.min(0.05, Float.fromInt(model.trainingIterations) / 1000.0);
    
    baseConfidence + trainingBonus
  };

  // Calculate support levels from predicted prices
  private func calculateSupportLevels(currentPrice: Float, predictions: [Float]) : [Float] {
    let minPrediction = Array.foldLeft<Float, Float>(
      predictions,
      currentPrice,
      func(acc, val) { Float.min(acc, currentPrice * (1.0 + val)) }
    );
    
    [
      minPrediction * 0.98,
      minPrediction * 0.99,
      currentPrice * 0.97
    ]
  };

  // Calculate resistance levels from predicted prices
  private func calculateResistanceLevels(currentPrice: Float, predictions: [Float]) : [Float] {
    let maxPrediction = Array.foldLeft<Float, Float>(
      predictions,
      currentPrice,
      func(acc, val) { Float.max(acc, currentPrice * (1.0 + val)) }
    );
    
    [
      currentPrice * 1.03,
      maxPrediction * 1.01,
      maxPrediction * 1.02
    ]
  };

  // Calculate trend strength based on prediction consistency
  private func calculateTrendStrength(predictions: [Float]) : Float {
    if (predictions.size() < 2) {
      return 0.5; // Neutral if not enough predictions
    };
    
    // Check if predictions are consistently positive or negative
    var positiveCount = 0;
    var negativeCount = 0;
    
    for (pred in Iter.fromArray(predictions)) {
      if (pred > 0.0) {
        positiveCount += 1;
      } else if (pred < 0.0) {
        negativeCount += 1;
      };
    };
    
    // Calculate consistency ratio
    let total = predictions.size();
    let consistency = Float.max(
      Float.fromInt(positiveCount), 
      Float.fromInt(negativeCount)
    ) / Float.fromInt(total);
    
    // Calculate average magnitude
    let avgMagnitude = Array.foldLeft<Float, Float>(
      Array.map<Float, Float>(predictions, func(p) { Float.abs(p) }),
      0.0,
      func(acc, val) { acc + val }
    ) / Float.fromInt(total);
    
    // Combine consistency and magnitude for trend strength (0-1)
    Float.min(1.0, (consistency * 0.6 + avgMagnitude * 10.0 * 0.4))
  };

  // Calculate volatility forecast based on prediction bounds
  private func calculateVolatilityForecast(predictions: Buffer.Buffer<(Text, PricePoint)>) : Float {
    if (predictions.size() == 0) {
      return 0.2; // Default moderate volatility
    };
    
    // Calculate average spread between upper and lower bounds
    var spreadSum : Float = 0.0;
    
    for (i in Iter.range(0, predictions.size() - 1)) {
      let (_, pricePoint) = predictions.get(i);
      let percentSpread = (pricePoint.upperBound - pricePoint.lowerBound) / pricePoint.price;
      spreadSum += percentSpread;
    };
    
    let avgSpread = spreadSum / Float.fromInt(predictions.size());
    
    // Convert to volatility forecast (0-1 scale)
    Float.min(1.0, avgSpread * 5.0) // Scale for reasonable output range
  };

  // Convert timeframe string to seconds
  private func timeframeToSeconds(timeframe: Text) : Int {
    switch (timeframe) {
      case "1h" { 3600_000_000_000 };
      case "4h" { 14400_000_000_000 };
      case "12h" { 43200_000_000_000 };
      case "24h" { 86400_000_000_000 };
      case "3d" { 259200_000_000_000 };
      case "7d" { 604800_000_000_000 };
      case "14d" { 1209600_000_000_000 };
      case "30d" { 2592000_000_000_000 };
      case _ { 86400_000_000_000 }; // Default to 1 day
    }
  };
};
