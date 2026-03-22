// =========================================================================
// File: src/ai_canister/ml_models.mo
//
// Machine Learning Models for Zenswap AI
// This module implements gradient boosting and other ML models for
// route prediction, slippage estimation, and other AI-powered features.
//
// =========================================================================

import Array "mo:base/Array";
import _Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import _HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import _Random "mo:base/Random";

// NOTE: Not importing lib to avoid circular dependency
// import Lib "../lib/lib";

module {
  // Create a self-referential instance instead of using lib to avoid circular dependency
  // private let mlModelsInstance = Lib.mlModelsModule.MLModels();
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
  // 🚀 MODEL INITIALIZATION AND TRAINING
  // =========================================================================

  // Create a new gradient boosting model with default parameters
  public func createGradientBoostingModel() : GradientBoostingModel {
    // Use the direct implementation without singleton to avoid circular dependency
    return _createGradientBoostingModel();
  };

  // Original implementation kept for reference but not used directly
  private func _createGradientBoostingModel() : GradientBoostingModel {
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
      };
    }
  };
  
  // Create a gradient boosting model with custom configuration
  public func createCustomGradientBoostingModel(config: ModelConfig) : GradientBoostingModel {
    // Use the direct implementation without singleton to avoid circular dependency
    return _createCustomGradientBoostingModel(config);
  };
  
  // Original implementation kept for reference but not used directly
  private func _createCustomGradientBoostingModel(config: ModelConfig) : GradientBoostingModel {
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
      };
    }
  };
  
  // Train a gradient boosting model on provided data
  public func trainGradientBoostingModel(
    model: GradientBoostingModel, 
    trainingData: [TrainingData],
    featureNames: [Text],
    config: ModelConfig
  ) : GradientBoostingModel {
    // Direct implementation to avoid circular dependencies
    
    // Initialize parameters for training
    let startTime = Time.now();
    let baseValue = calculateMean(Array.map<TrainingData, Float>(trainingData, func(d) { d.target }));
    
    // Initialize residuals (target - baseValue)
    var residuals = Array.map<TrainingData, Float>(trainingData, func(d) { d.target - baseValue });
    let treeBuffer = Buffer.Buffer<Tree>(config.numTrees);
    
    for (i in Iter.range(0, config.numTrees - 1)) {
      // Build a tree to predict current residuals
      let tree = buildDecisionTree(trainingData, residuals, config.maxDepth, config.minSamplesLeaf);
      treeBuffer.add(tree);
      
      // Update residuals based on tree predictions
      residuals := Array.tabulate<Float>(trainingData.size(), 
        func(i) {
          let prediction = predictWithTree(trainingData[i].features, tree);
          residuals[i] - config.learningRate * prediction
        });
    };
    
    // Calculate model performance metrics
    let predictions = Array.map<TrainingData, Float>(trainingData, 
      func(data) { predictWithGBModel({
        trees = Buffer.toArray(treeBuffer);
        learningRate = config.learningRate;
        baseValue = baseValue;
        featureNames = featureNames;
        stats = model.stats;
      }, data.features) });
    
    let labels = Array.map<TrainingData, Float>(trainingData, func(d) { d.target });
    let metrics = calculateModelMetrics(predictions, labels);
    
    // Return the trained model
    {
      trees = Buffer.toArray(treeBuffer);
      learningRate = config.learningRate;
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
      };
    }
  };
  
  // =========================================================================
  // 🔮 PREDICTION FUNCTIONS
  // =========================================================================
  
  // Make a prediction with the gradient boosting model
  public func predictWithGBModel(model: GradientBoostingModel, features: FeatureVector) : Float {
    // Direct implementation to avoid circular dependencies
    return _predictWithGBModel(model, features);
  };
  
  // Original implementation kept for reference but not used directly
  private func _predictWithGBModel(model: GradientBoostingModel, features: FeatureVector) : Float {
    var prediction = model.baseValue;
    
    for (tree in model.trees.vals()) {
      let treePrediction = predictWithTree(features, tree);
      prediction += model.learningRate * treePrediction;
    };
    
    prediction
  };
  
  // Make a prediction with a single decision tree
  public func predictWithTree(features: FeatureVector, tree: Tree) : Float {
    // Direct implementation to avoid circular dependencies
    return _predictWithTree(features, tree);
  };
  
  // Original implementation kept for reference but not used directly
  private func _predictWithTree(features: FeatureVector, tree: Tree) : Float {
    var nodeIdx = 0;
    
    // Traverse the tree until a leaf is reached
    while (nodeIdx < tree.nodes.size() and not tree.nodes[nodeIdx].isLeaf) {
      let node = tree.nodes[nodeIdx];
      let featureValue = features[node.featureId];
      
      if (featureValue <= node.threshold) {
        nodeIdx := node.leftChild;
      } else {
        nodeIdx := node.rightChild;
      };
    };
    if (nodeIdx < tree.leafValues.size()) {
      tree.leafValues[nodeIdx]
    } else {
      0.0 // Default prediction if something goes wrong
    }
  };
  
  // Make a prediction with confidence score
  public func predictWithConfidence(
    model: GradientBoostingModel, 
    features: FeatureVector
  ) : PredictionResult {
    // Direct implementation to avoid circular dependencies
    let prediction = _predictWithGBModel(model, features);
    let confidence = calculateConfidence(model, features);
    let featureImportance = calculateFeatureImportance(model, features);
    
    {
      prediction = prediction;
      confidence = confidence;
      featureImportance = featureImportance;
      predictionTime = Time.now();
      modelVersion = "1.0.0";
    }
  };
  
  // No need for conversion function as we're using direct implementations
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================
  
  // Build a decision tree to predict the given residuals
  // Helper function to create a single leaf tree
  private func createSingleLeafTree(leafValue: Float) : Tree {
    let nodeBuffer = Buffer.Buffer<Node>(1);
    let leafBuffer = Buffer.Buffer<Float>(1);
    
    nodeBuffer.add({
      featureId = 0;
      threshold = 0.0;
      leftChild = 0;
      rightChild = 0;
      isLeaf = true;
    });
    
    leafBuffer.add(leafValue);
    
    {
      nodes = Buffer.toArray(nodeBuffer);
      leafValues = Buffer.toArray(leafBuffer);
    }
  };

  private func buildDecisionTree(
    data: [TrainingData], 
    residuals: [Float], 
    _maxDepth: Nat, 
    minSamplesLeaf: Nat
  ) : Tree {
    // Enhanced decision tree building with minimum samples leaf validation
    _Debug.print("Building decision tree with " # Nat.toText(data.size()) # " samples, minSamplesLeaf: " # Nat.toText(minSamplesLeaf));
    
    // Validate minimum samples requirement for meaningful tree construction
    if (data.size() < minSamplesLeaf * 2) {
      _Debug.print("Warning: Dataset too small for specified minSamplesLeaf. Creating single leaf node.");
      // Return a simple tree with just one leaf containing the mean residual
      let meanResidual = calculateMean(residuals);
      return createSingleLeafTree(meanResidual);
    };
    
    // This is a simplified implementation of decision tree building
    // In a production system, this would be a full recursive tree builder
    let nodeBuffer = Buffer.Buffer<Node>(3); // Root + 2 leaves
    let leafBuffer = Buffer.Buffer<Float>(2); // 2 leaf values
    
    // Create a root node with a simple split on the first feature
    let splitFeature = 0;
    let splitValue = calculateMean(Array.map<TrainingData, Float>(data, func(d) { d.features[splitFeature] }));
    
    // Create the root node
    nodeBuffer.add({
      featureId = splitFeature;
      threshold = splitValue;
      leftChild = 1;
      rightChild = 2;
      isLeaf = false;
    });
    
    // Create leaf nodes (left and right)
    nodeBuffer.add({
      featureId = 0;
      threshold = 0.0;
      leftChild = 0;
      rightChild = 0;
      isLeaf = true;
    });
    
    nodeBuffer.add({
      featureId = 0;
      threshold = 0.0;
      leftChild = 0;
      rightChild = 0;
      isLeaf = true;
    });
    
    // Calculate leaf values based on mean residuals with minSamplesLeaf validation
    let leftIndices : [Bool] = Array.tabulate<Bool>(data.size(),
      func(i) { data[i].features[splitFeature] <= splitValue });
    
    let rightIndices : [Bool] = Array.tabulate<Bool>(data.size(),
      func(i) { data[i].features[splitFeature] > splitValue });
    
    // Count samples for each side of the split for minSamplesLeaf validation
    let leftCount = Array.foldLeft<Bool, Nat>(leftIndices, 0, func(acc, b) { if (b) acc + 1 else acc });
    let rightCount = Array.foldLeft<Bool, Nat>(rightIndices, 0, func(acc, b) { if (b) acc + 1 else acc });
    
    _Debug.print("Split sample counts - left: " # Nat.toText(leftCount) # 
               ", right: " # Nat.toText(rightCount) # 
               ", required minSamplesLeaf: " # Nat.toText(minSamplesLeaf));
    
    let leftValues : [?Float] = Array.tabulate<?Float>(residuals.size(),
      func(i) { if (leftIndices[i]) { ?residuals[i] } else { null } });
    
    let rightValues : [?Float] = Array.tabulate<?Float>(residuals.size(),
      func(i) { if (rightIndices[i]) { ?residuals[i] } else { null } });
    
    let leftMean = calculateMeanOfOptionalValues(leftValues);
    let rightMean = calculateMeanOfOptionalValues(rightValues);
    
    leafBuffer.add(leftMean);
    leafBuffer.add(rightMean);
    
    {
      nodes = Buffer.toArray(nodeBuffer);
      leafValues = Buffer.toArray(leafBuffer);
    }
  };
  
  // Calculate mean of an array of floats
  private func calculateMean(values: [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    let sum = Array.foldLeft<Float, Float>(values, 0.0, func(acc, val) { acc + val });
    sum / Float.fromInt(values.size())
  };
  
  // Calculate mean of optional values (ignoring nulls)
  private func calculateMeanOfOptionalValues(values: [?Float]) : Float {
    var sum : Float = 0.0;
    var count : Nat = 0;
    
    for (val in Iter.fromArray(values)) {
      switch (val) {
        case (?value) {
          sum += value;
          count += 1;
        };
        case (null) {};
      };
    };
    
    if (count == 0) {
      return 0.0;
    };
    
    sum / Float.fromInt(count)
  };
  
  // Calculate model performance metrics
  private func calculateModelMetrics(predictions: [Float], actuals: [Float]) : {
    accuracy: Float; 
    rmse: Float;
    mae: Float;
    r2: Float;
  } {
    if (predictions.size() == 0 or predictions.size() != actuals.size()) {
      return {
        accuracy = 0.0;
        rmse = 0.0;
        mae = 0.0;
        r2 = 0.0;
      };
    };
    
    var squaredErrorSum : Float = 0.0;
    var absErrorSum : Float = 0.0;
    
    // Calculate RMSE and MAE
    for (i in Iter.range(0, predictions.size() - 1)) {
      let error = predictions[i] - actuals[i];
      squaredErrorSum += error * error;
      absErrorSum += Float.abs(error);
    };
    
    let rmse = Float.sqrt(squaredErrorSum / Float.fromInt(predictions.size()));
    let mae = absErrorSum / Float.fromInt(predictions.size());
    
    // Calculate R-squared
    let actualMean = calculateMean(actuals);
    var totalSumSquares : Float = 0.0;
    
    for (actual in Iter.fromArray(actuals)) {
      let dev = actual - actualMean;
      totalSumSquares += dev * dev;
    };
    
    let r2 = if (totalSumSquares > 0.0) { 
      1.0 - (squaredErrorSum / totalSumSquares) 
    } else { 
      0.0 
    };
    
    // Calculate classification accuracy for regression
    // (within 10% of actual value is considered "accurate")
    var correctPredictions : Nat = 0;
    
    for (i in Iter.range(0, predictions.size() - 1)) {
      let error = Float.abs(predictions[i] - actuals[i]);
      let relativeError = if (actuals[i] != 0.0) { 
        error / Float.abs(actuals[i]) 
      } else if (error < 0.01) { 
        0.0 
      } else { 
        1.0 
      };
      
      if (relativeError <= 0.1) { // Within 10%
        correctPredictions += 1;
      };
    };
    
    let accuracy = Float.fromInt(correctPredictions) / Float.fromInt(predictions.size());
    
    {
      accuracy = accuracy;
      rmse = rmse;
      mae = mae;
      r2 = r2;
    }
  };
  
  // Calculate feature importance
  private func calculateFeatureImportance(model: GradientBoostingModel, features: FeatureVector) : [(Text, Float)] {
    // Simple implementation for demonstration
    // In a real system, this would calculate actual feature importance
    
    let featureImportance = Buffer.Buffer<(Text, Float)>(features.size());
    
    for (i in Iter.range(0, Int.min(features.size(), model.featureNames.size()) - 1)) {
      let featureName = if (i < model.featureNames.size()) {
        model.featureNames[i]
      } else {
        "Feature_" # Nat.toText(i)
      };
      
      // Simplified importance calculation - would be based on actual model in production
      let importance = 1.0 / Float.fromInt(i + 1); // Decreasing importance by index
      featureImportance.add((featureName, importance));
    };
    
    // Sort by importance
    let sortedImportance = Buffer.toArray(featureImportance);
    Array.sort(sortedImportance, func(a: (Text, Float), b: (Text, Float)) : { #less; #equal; #greater } {
      if (a.1 > b.1) { #less }
      else if (a.1 < b.1) { #greater }
      else { #equal }
    })
  };
  
  // Calculate prediction confidence
  private func calculateConfidence(model: GradientBoostingModel, features: FeatureVector) : Float {
    // This is a simplified confidence calculation
    // Real implementation would use prediction variance or more sophisticated methods
    
    // Confidence is based on model quality and feature coverage
    let modelQuality = if (model.stats.r2 > 0.0) {
      model.stats.r2  // R-squared as a quality measure
    } else {
      0.5  // Default quality
    };
    
    // Check for feature coverage
    let featureCoverage = if (features.size() == model.featureNames.size()) {
      1.0  // All features present
    } else if (features.size() > model.featureNames.size()) {
      0.9  // Extra features present (not ideal)
    } else {
      Float.fromInt(features.size()) / Float.fromInt(model.featureNames.size())  // Missing features
    };
    
    // Combine metrics into confidence score
    modelQuality * featureCoverage * 0.95  // Cap at 95% confidence
  };
};
