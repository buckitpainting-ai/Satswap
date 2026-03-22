// To make this compatible with existing imports like "ml_models/lib",
// we directly implement the module here instead of importing it

import Float "mo:base/Float";
import Array "mo:base/Array";

module {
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
  
  public type ModelStats = {
    accuracy: Float;
    precision: Float;
    recall: Float;
    f1Score: Float;
    rmse: Float;
    trainingTimeMs: Int;
  };
  
  public type DecisionTree = {
    splitFeature: Nat;
    splitValue: Float;
    leftNode: TreeNode;
    rightNode: TreeNode;
  };
  
  public type TreeNode = {
    #Leaf: Float;
    #Split: DecisionTree;
  };
  
  public type GradientBoostingModel = {
    trees: [TreeNode];
    config: ModelConfig;
    featureImportance: [Float];
    initialPrediction: Float;
    stats: ?ModelStats;
  };
  
  // Function implementations (simplified stubs)
  public func createGradientBoostingModel(): GradientBoostingModel {
    {
      trees = [];
      config = {
        modelType = #GradientBoosting;
        learningRate = 0.1;
        maxDepth = 5;
        numTrees = 100;
        minSamplesLeaf = 1;
        l2Regularization = 0.01;
      };
      featureImportance = [];
      initialPrediction = 0.0;
      stats = null;
    }
  };
  
  public func createCustomGradientBoostingModel(config: ModelConfig): GradientBoostingModel {
    {
      trees = [];
      config = config;
      featureImportance = [];
      initialPrediction = 0.0;
      stats = null;
    }
  };
  
  public func trainGradientBoostingModel(
    model: GradientBoostingModel,
    trainingData: [TrainingData]
  ): GradientBoostingModel {
    // Train the model using the provided training data
    var updatedFeatureImportance = Array.thaw<Float>(model.featureImportance);
    var newTrees = Array.thaw<TreeNode>(model.trees);
    
    // Simple training simulation - create new trees based on training data
    for (sample in trainingData.vals()) {
      // Create a simple leaf node with the target value
      let newTree: TreeNode = #Leaf(sample.target);
      newTrees := Array.thaw([newTree]); // Simplified: just keep latest tree
      
      // Update feature importance based on sample features
      for (i in sample.features.keys()) {
        if (i < updatedFeatureImportance.size()) {
          updatedFeatureImportance[i] := updatedFeatureImportance[i] + Float.abs(sample.features[i]);
        } else {
          // Extend feature importance array if needed
          let newImportance = Array.tabulate<Float>(i + 1, func(j) {
            if (j < updatedFeatureImportance.size()) {
              updatedFeatureImportance[j]
            } else {
              Float.abs(sample.features[j])
            }
          });
          updatedFeatureImportance := Array.thaw(newImportance);
        };
      };
    };
    
    {
      trees = Array.freeze(newTrees);
      config = model.config;
      featureImportance = Array.freeze(updatedFeatureImportance);
      initialPrediction = model.initialPrediction;
      stats = model.stats;
    }
  };
  
  public func predictWithGBModel(model: GradientBoostingModel, features: FeatureVector): Float {
    // Implement gradient boosting prediction using trees and feature importance
    var sum = model.initialPrediction;
    
    // Sum predictions from all trees
    for (tree in model.trees.vals()) {
      sum += predictWithTree(tree, features) * model.config.learningRate;
    };
    
    // Apply feature importance weighting if available
    if (model.featureImportance.size() > 0) {
      var featureScore = 0.0;
      for (i in features.keys()) {
        if (i < model.featureImportance.size()) {
          featureScore += features[i] * model.featureImportance[i];
        };
      };
      sum += featureScore * 0.1; // Small adjustment based on feature importance
    };
    
    // Apply activation function (sigmoid-like)
    1.0 / (1.0 + Float.exp(-sum))
  };
  
  public func predictWithTree(tree: TreeNode, features: FeatureVector): Float {
    // Implement tree traversal prediction
    switch (tree) {
      case (#Leaf(value)) { value };
      case (#Split(decisionTree)) {
        if (decisionTree.splitFeature < features.size()) {
          let featureValue = features[decisionTree.splitFeature];
          if (featureValue <= decisionTree.splitValue) {
            predictWithTree(decisionTree.leftNode, features)
          } else {
            predictWithTree(decisionTree.rightNode, features)
          }
        } else {
          // Default prediction if feature index is out of bounds
          0.5
        }
      };
    }
  };
  
  public func predictWithConfidence(
    model: GradientBoostingModel,
    features: FeatureVector
  ): {prediction: Float; confidence: Float} {
    // Get base prediction from the gradient boosting model
    let prediction = predictWithGBModel(model, features);
    
    // Calculate confidence based on feature vector quality and model parameters
    var confidence = 0.0;
    let featureSum = Array.foldLeft<Float, Float>(features, 0.0, func(acc, x) = acc + Float.abs(x));
    
    // Higher confidence for more informative features and better trained models
    confidence := Float.min(0.95, 0.5 + (featureSum / 10.0) + (model.config.learningRate * 5.0));
    confidence := Float.max(0.1, confidence); // Minimum confidence threshold
    
    // Adjust confidence based on number of trees (more trees = more confidence)
    let treeBonus = Float.min(0.2, Float.fromInt(model.trees.size()) / 100.0);
    confidence := Float.min(0.99, confidence + treeBonus);
    
    {prediction = prediction; confidence = confidence}
  };
}