// MLModels Singleton Module
// Implements a singleton pattern for machine learning model functionality

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import Time "mo:base/Time";

module {
  // =========================================================================
  // 📊 MODEL TYPES
  // =========================================================================

  public type FeatureVector = [Float];
  
  public type TrainingData = {
    features: FeatureVector;
    target: Float;
  };
  
  public type ModelType = {
    #GradientBoosting;
    #RandomForest;
    #NeuralNetwork;
    #LinearRegression;
  };
  
  public type ModelConfig = {
    modelType: ModelType;
    learningRate: Float;
    maxDepth: Nat;
    numTrees: Nat;
    minSamplesLeaf: Nat;
    l2Regularization: Float;
  };
  
  public type PredictionResult = {
    prediction: Float;
    confidence: Float;
    featureImportance: [(Text, Float)];
    predictionTime: Int;
    modelVersion: Text;
  };
  
  public type ModelStats = {
    accuracy: Float;
    rmse: Float;
    mae: Float;
    r2: Float;
    trainingTime: Int;
    lastUpdated: Int;
    dataPoints: Nat;
  };
  
  public type Tree = {
    nodes: [Node];
    leafValues: [Float];
  };
  
  public type Node = {
    featureId: Nat;
    threshold: Float;
    leftChild: Nat;
    rightChild: Nat;
    isLeaf: Bool;
  };
  
  public type GradientBoostingModel = {
    trees: [Tree];
    learningRate: Float;
    baseValue: Float;
    featureNames: [Text];
    stats: ModelStats;
  };

  // =========================================================================
  // 🚀 MODEL IMPLEMENTATION
  // =========================================================================

  // Create a new gradient boosting model with default parameters
  public func createGradientBoostingModel() : GradientBoostingModel {
    {
      trees = [];
      learningRate = 0.1;
      baseValue = 0.0;
      featureNames = [];
      stats = {
        accuracy = 0.0;
        rmse = 0.0;
        mae = 0.0;
        r2 = 0.0;
        trainingTime = 0;
        lastUpdated = Time.now();
        dataPoints = 0;
      }
    }
  };

  // Create a custom gradient boosting model with specified parameters
  public func createCustomGradientBoostingModel(config: ModelConfig) : GradientBoostingModel {
    {
      trees = [];
      learningRate = config.learningRate;
      baseValue = 0.0;
      featureNames = [];
      stats = {
        accuracy = 0.0;
        rmse = 0.0;
        mae = 0.0;
        r2 = 0.0;
        trainingTime = 0;
        lastUpdated = Time.now();
        dataPoints = 0;
      }
    }
  };

  // Train a gradient boosting model on provided data
  public func trainGradientBoostingModel(
    model: GradientBoostingModel, 
    trainingData: [TrainingData],
    featureNames: [Text],
    iterations: Nat
  ) : GradientBoostingModel {
    if (trainingData.size() == 0) {
      Debug.trap("Training data cannot be empty");
    };
    
    let startTime = Time.now();
    
    // Extract features and targets
    let features = Buffer.Buffer<FeatureVector>(trainingData.size());
    let targets = Buffer.Buffer<Float>(trainingData.size());
    
    for (data in trainingData.vals()) {
      features.add(data.features);
      targets.add(data.target);
    };
    
    // Calculate base prediction (mean of targets)
    var baseValue = 0.0;
    for (target in targets.vals()) {
      baseValue += target;
    };
    baseValue := baseValue / Float.fromInt(targets.size());
    
    // Initialize predictions with base value
    let predictions = Buffer.Buffer<Float>(targets.size());
    for (_ in trainingData.vals()) {
      predictions.add(baseValue);
    };
    
    // Build trees iteratively
    let trees = Buffer.Buffer<Tree>(iterations);
    
    for (_ in Iter.range(0, iterations - 1)) {
      // Calculate residuals (target - prediction)
      let residuals = Buffer.Buffer<Float>(targets.size());
      for (i in Iter.range(0, targets.size() - 1)) {
        residuals.add(targets.get(i) - predictions.get(i));
      };
      
      // Build a regression tree on residuals
      let tree = buildRegressionTree(
        Buffer.toArray(features),
        Buffer.toArray(residuals),
        5,  // maxDepth
        1   // minSamplesLeaf
      );
      
      trees.add(tree);
      
      // Update predictions
      for (i in Iter.range(0, predictions.size() - 1)) {
        let featureVector = features.get(i);
        let treePrediction = predictWithTree(featureVector, tree);
        let newPrediction = predictions.get(i) + model.learningRate * treePrediction;
        predictions.put(i, newPrediction);
      };
    };
    
    // Calculate performance metrics
    let finalPredictions = Buffer.toArray(predictions);
    let targetArray = Buffer.toArray(targets);
    let metrics = calculateModelMetrics(finalPredictions, targetArray);
    
    {
      trees = Buffer.toArray(trees);
      learningRate = model.learningRate;
      baseValue = baseValue;
      featureNames = featureNames;
      stats = {
        accuracy = metrics.accuracy;
        rmse = metrics.rmse;
        mae = metrics.mae;
        r2 = metrics.r2;
        trainingTime = Time.now() - startTime;
        lastUpdated = Time.now();
        dataPoints = trainingData.size();
      }
    }
  };
  
  // Helper function to build a regression tree
  private func buildRegressionTree(
    features: [[Float]],
    targets: [Float],
    _maxDepth: Nat,
    _minSamplesLeaf: Nat
  ) : Tree {
    // For demonstration, we're creating a simplified tree
    // In a real implementation, this would use a more sophisticated algorithm
    
    if (features.size() == 0 or targets.size() == 0) {
      Debug.trap("Features and targets cannot be empty");
    };
    
    // Unused: let featureDim = features[0].size();
    
    // Create a simple decision stump for demonstration
    let nodes = Buffer.Buffer<Node>(3);
    let leafValues = Buffer.Buffer<Float>(2);
    
    // Split on the first feature at its median value
    let featureId = 0;
    
    // Find median of first feature
    let featureValues = Array.map<[Float], Float>(features, func(f) { f[featureId] });
    // Sort the array and capture the returned sorted array
    let sortedFeatureValues = Array.sort(featureValues, Float.compare);
    let median = if (sortedFeatureValues.size() % 2 == 0) {
      (sortedFeatureValues[sortedFeatureValues.size() / 2 - 1] + sortedFeatureValues[sortedFeatureValues.size() / 2]) / 2.0
    } else {
      sortedFeatureValues[sortedFeatureValues.size() / 2]
    };
    
    // Create root node
    nodes.add({
      featureId = featureId;
      threshold = median;
      leftChild = 1;
      rightChild = 2;
      isLeaf = false;
    });
    
    // Create leaf nodes
    let leftSamples = Buffer.Buffer<Float>(targets.size());
    let rightSamples = Buffer.Buffer<Float>(targets.size());
    
    for (i in Iter.range(0, features.size() - 1)) {
      if (features[i][featureId] <= median) {
        leftSamples.add(targets[i]);
      } else {
        rightSamples.add(targets[i]);
      };
    };
    
    // Calculate leaf values as the mean of samples in each node
    let leftMean = calculateMean(Buffer.toArray(leftSamples));
    let rightMean = calculateMean(Buffer.toArray(rightSamples));
    
    // Add left leaf
    nodes.add({
      featureId = 0;
      threshold = 0.0;
      leftChild = 0;
      rightChild = 0;
      isLeaf = true;
    });
    leafValues.add(leftMean);
    
    // Add right leaf
    nodes.add({
      featureId = 0;
      threshold = 0.0;
      leftChild = 0;
      rightChild = 0;
      isLeaf = true;
    });
    leafValues.add(rightMean);
    
    {
      nodes = Buffer.toArray(nodes);
      leafValues = Buffer.toArray(leafValues);
    }
  };

  // Helper function to calculate mean
  private func calculateMean(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    var sum = 0.0;
    for (val in values.vals()) {
      sum += val;
    };
    
    sum / Float.fromInt(values.size())
  };

  // Predict using a single tree
  public func predictWithTree(features: FeatureVector, tree: Tree) : Float {
    var nodeIndex = 0;
    
    while (nodeIndex < tree.nodes.size()) {
      let node = tree.nodes[nodeIndex];
      
      if (node.isLeaf) {
        // Find the leaf value index
        let leafIndex = findLeafIndex(nodeIndex, tree.nodes);
        return tree.leafValues[leafIndex];
      };
      
      if (node.featureId >= features.size()) {
        Debug.trap("Feature ID out of bounds");
      };
      
      let featureValue = features[node.featureId];
      
      if (featureValue <= node.threshold) {
        nodeIndex := node.leftChild;
      } else {
        nodeIndex := node.rightChild;
      };
    };
    
    Debug.trap("Invalid tree structure");
  };

  // Helper to find leaf index
  private func findLeafIndex(nodeIndex: Nat, nodes: [Node]) : Nat {
    // In a real implementation, this would be more sophisticated
    // For this simplified example, we assume leaves are numbered sequentially
    var leafCount = 0;
    
    for (i in Iter.range(0, nodeIndex)) {
      if (nodes[i].isLeaf) {
        leafCount += 1;
      };
    };
    
    leafCount
  };

  // Make a prediction with a full gradient boosting model
  public func predictWithGBModel(model: GradientBoostingModel, features: FeatureVector) : Float {
    var prediction = model.baseValue;
    
    for (tree in model.trees.vals()) {
      let treePrediction = predictWithTree(features, tree);
      prediction += model.learningRate * treePrediction;
    };
    
    prediction
  };

  // Make a prediction with confidence
  public func predictWithConfidence(
    model: GradientBoostingModel,
    features: FeatureVector,
    featureNames: [Text]
  ) : PredictionResult {
    let startTime = Time.now();
    
    let prediction = predictWithGBModel(model, features);
    
    // Calculate feature importance (simplified)
    let featureImportance = Buffer.Buffer<(Text, Float)>(features.size());
    
    for (i in Iter.range(0, Int.min(features.size(), featureNames.size()) - 1)) {
      let name = featureNames[i];
      // Simple feature importance heuristic (not accurate)
      let importance = Float.abs(features[i]) / 10.0;
      featureImportance.add((name, importance));
    };
    
    // Calculate confidence based on model stats
    let confidence = if (model.stats.accuracy > 0.0) {
      model.stats.accuracy
    } else {
      0.7 // Default confidence
    };
    
    {
      prediction = prediction;
      confidence = confidence;
      featureImportance = Buffer.toArray(featureImportance);
      predictionTime = Time.now() - startTime;
      modelVersion = "1.0"; // Model version
    }
  };

  // Calculate model metrics
  private func calculateModelMetrics(predictions: [Float], targets: [Float]) : {
    accuracy: Float;
    rmse: Float;
    mae: Float;
    r2: Float;
  } {
    if (predictions.size() != targets.size() or predictions.size() == 0) {
      return {
        accuracy = 0.0;
        rmse = 0.0;
        mae = 0.0;
        r2 = 0.0;
      };
    };
    
    var sumSquaredError = 0.0;
    var sumAbsError = 0.0;
    var sumTargets = 0.0;
    var sumSquaredTotal = 0.0;
    
    // Calculate mean of targets
    for (target in targets.vals()) {
      sumTargets += target;
    };
    let meanTarget = sumTargets / Float.fromInt(targets.size());
    
    // Calculate errors
    for (i in Iter.range(0, predictions.size() - 1)) {
      let error = predictions[i] - targets[i];
      sumSquaredError += error * error;
      sumAbsError += Float.abs(error);
      
      let deviation = targets[i] - meanTarget;
      sumSquaredTotal += deviation * deviation;
    };
    
    let rmse = Float.sqrt(sumSquaredError / Float.fromInt(predictions.size()));
    let mae = sumAbsError / Float.fromInt(predictions.size());
    
    // Calculate R² (coefficient of determination)
    let r2 = if (sumSquaredTotal > 0.0) {
      1.0 - (sumSquaredError / sumSquaredTotal)
    } else {
      0.0
    };
    
    // Calculate accuracy (simplified for regression)
    let accuracy = Float.max(0.0, 1.0 - (rmse / meanTarget));
    
    {
      accuracy = accuracy;
      rmse = rmse;
      mae = mae;
      r2 = r2;
    }
  };

  // Class for object-oriented usage
  public class MLModels() {
    public func createGBModel() : GradientBoostingModel {
      createGradientBoostingModel()
    };
    
    public func createCustomGBModel(config: ModelConfig) : GradientBoostingModel {
      createCustomGradientBoostingModel(config)
    };
    
    public func trainGBModel(
      model: GradientBoostingModel, 
      trainingData: [TrainingData],
      featureNames: [Text],
      iterations: Nat
    ) : GradientBoostingModel {
      trainGradientBoostingModel(model, trainingData, featureNames, iterations)
    };
    
    public func predict(model: GradientBoostingModel, features: FeatureVector) : Float {
      predictWithGBModel(model, features)
    };
    
    public func predictWithFeatureImportance(
      model: GradientBoostingModel,
      features: FeatureVector,
      featureNames: [Text]
    ) : PredictionResult {
      predictWithConfidence(model, features, featureNames)
    };
  };

  // SINGLETON IMPLEMENTATION
  // In Motoko, we can't have mutable state at the module level.
  // Instead, we'll create a new instance each time, which is less efficient but complies with the language rules
  
  // Get or create a new instance (no longer a true singleton)
  public func getInstance() : MLModels {
    MLModels()
  };
  
  // Public module-level functions that delegate to the singleton
  public func createModel() : GradientBoostingModel {
    getInstance().createGBModel()
  };
  
  public func createCustomModel(config: ModelConfig) : GradientBoostingModel {
    getInstance().createCustomGBModel(config)
  };
  
  public func trainModel(
    model: GradientBoostingModel, 
    trainingData: [TrainingData],
    featureNames: [Text],
    iterations: Nat
  ) : GradientBoostingModel {
    getInstance().trainGBModel(model, trainingData, featureNames, iterations)
  };
  
  public func predict(model: GradientBoostingModel, features: FeatureVector) : Float {
    getInstance().predict(model, features)
  };
  
  public func predictDetailed(
    model: GradientBoostingModel,
    features: FeatureVector,
    featureNames: [Text]
  ) : PredictionResult {
    getInstance().predictWithFeatureImportance(model, features, featureNames)
  };
};