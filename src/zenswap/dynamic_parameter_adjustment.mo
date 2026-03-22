// =========================================================================
// File: src/zenswap/dynamic_parameter_adjustment.mo (Enhanced Version)
//
// Enhanced Dynamic Parameter Adjustment for Zenswap AI
// This module implements advanced parameter optimization algorithms to
// dynamically adjust system parameters based on market conditions and feedback.
//
// =========================================================================

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import _Array "mo:base/Array";  // Used by implementation files but not directly in this interface
import _Time "mo:base/Time";    // Used by implementation files but not directly in this interface
import _Buffer "mo:base/Buffer";  // Used by implementation files but not directly in this interface
import _HashMap "mo:base/HashMap";  // Used by implementation files but not directly in this interface
import _Debug "mo:base/Debug";  // Used by implementation files but not directly in this interface
import _Error "mo:base/Error";  // Used by implementation files but not directly in this interface
import _Iter "mo:base/Iter";  // Used by implementation files but not directly in this interface
import _Option "mo:base/Option";  // Used by implementation files but not directly in this interface

// Remove circular dependency to lib
// No need to import lib here

module {
  
  // ============================================================================
  // TYPES
  // ============================================================================

  // Define types directly instead of importing them
  public type TransactionOutcome = {
    #Success;
    #Failure;
    #Pending;
    #Partial;
  };
  
  public type TransactionFeedback = {
    transactionId: Text;
    timestamp: Int;
    outcome: TransactionOutcome;
    executionTimeMs: Int;
    gasUsed: Float;
    userSatisfaction: Float; // 0.0 to 1.0
    comments: ?Text;
  };
  
  public type ParameterAdjustment = {
    parameterId: Text;
    previousValue: Float;
    newValue: Float;
    adjustmentReason: Text;
    confidenceScore: Float; // 0.0 to 1.0
    timestamp: Int;
  };
  
  public type SystemPerformanceMetrics = {
    averageExecutionTimeMs: Int;
    successRate: Float; // 0.0 to 1.0
    userSatisfactionAvg: Float; // 0.0 to 1.0
    costEfficiencyScore: Float; // 0.0 to 1.0
    systemUtilization: Float; // 0.0 to 1.0
    anomalyScore: Float; // 0.0 to 1.0, higher means more anomalies
  };
  
  public type TokenPairRecommendation = {
    baseToken: Text;
    quoteToken: Text;
    confidence: Float;
    expectedVolume: Float;
    expectedProfitability: Float;
  };
  
  // Parameter optimization types
  public type Parameter = {
    id: Text;
    value: Float;
    minValue: Float;
    maxValue: Float;
    description: Text;
  };
  
  public type ParameterUpdate = {
    parameterId: Text;
    newValue: Float;
    reason: Text;
    timestamp: Int;
  };
  
  public type ParameterSet = {
    id: Text;
    parameters: [Parameter];
    performance: Float;
    createdAt: Int;
  };
  
  public type FeedbackData = {
    parameterSetId: Text;
    metrics: [(Text, Float)];
    timestamp: Int;
  };
  
  public type OptimizationGoal = {
    #MaximizeProfit;
    #MinimizeLoss;
    #MaximizeThroughput;
    #MinimizeLatency;
    #MaximizeReliability;
    #Custom: Text;
  };
  
  public type ParameterSpace = {
    parameters: [Parameter];
    constraints: [(Text, Text, Float)]; // (param1Id, param2Id, relationConstraint)
  };
  
  public type ParameterBounds = {
    min: Float;
    max: Float;
    step: Float;
  };
  
  public type OptimizationResult = {
    parameterValues: [(Text, Float)];
    score: Float;
    iterations: Nat;
    converged: Bool;
    message: Text;
  };
  
  public type OptimizationMetric = {
    name: Text;
    weight: Float;
    target: Float;
    isHigherBetter: Bool;
  };
  
  public type SystemState = {
    parameters: [(Text, Float)];
    metrics: [(Text, Float)];
    timestamp: Int;
  };
  
  public type ExperimentConfig = {
    id: Text;
    parameterSpace: ParameterSpace;
    metrics: [OptimizationMetric];
    duration: Int; // Duration in milliseconds
    samplingInterval: Int; // Milliseconds between samples
    abortThreshold: ?Float; // Optional threshold to abort experiment
  };
  
  public type ExperimentResult = {
    experimentId: Text;
    startTimestamp: Int;
    endTimestamp: Int;
    initialState: SystemState;
    finalState: SystemState;
    parameterTrajectory: [(Int, [(Text, Float)])]; // (timestamp, params)
    metricTrajectory: [(Int, [(Text, Float)])]; // (timestamp, metrics)
    success: Bool;
    message: Text;
  };
  
  // Factory functions instead of stateful instances
  private func getAdjusterInstance() : DynamicParameterAdjustment {
    // Create a new instance every time
    return DynamicParameterAdjustment();
  };
  
  private func getParamOptimizerInstance() : DynamicParameterAdjustment {
    // Create a new instance every time
    return DynamicParameterAdjustment();
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  // All functions delegate to the singleton implementation
  
// Record transaction feedback for learning
public func recordTransactionFeedback(feedback: TransactionFeedback) : () {
  getAdjusterInstance().recordTransactionFeedback(feedback);
};// Get parameter adjustments based on recent feedback
public func getParameterAdjustments() : [ParameterAdjustment] {
  getAdjusterInstance().getParameterAdjustments();
};// Optimize route parameters for a specific token pair
public func optimizeRouteParameters(
  fromToken: Text,
  toToken: Text,
  amount: Float
) : TokenPairRecommendation {
  getAdjusterInstance().optimizeRouteParameters(
    fromToken,
    toToken,
    amount
  );
};// Get current system performance metrics
public func getSystemPerformanceMetrics() : SystemPerformanceMetrics {
  getAdjusterInstance().getSystemPerformanceMetrics();
};// Get current learning rate
public func getCurrentLearningRate() : Float {
  getAdjusterInstance().getCurrentLearningRate();
};// Get exploration rate
public func getExplorationRate() : Float {
  getAdjusterInstance().getExplorationRate();
};  // Get token pair recommendation with optimized parameters
  public func getTokenPairRecommendation(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : TokenPairRecommendation {
    optimizeRouteParameters(fromToken, toToken, amount);
  };
  
// Reset learning parameters to defaults
public func resetLearningParameters() : () {
  getAdjusterInstance().resetLearningParameters();
};  

// =========================================================================
// NEW PARAMETER OPTIMIZATION FUNCTIONS
// =========================================================================

// Parameter Optimizer functions
public func updateParameter(param: Parameter, value: Float) : ParameterUpdate {
  getParamOptimizerInstance().updateParameter(param, value)
};

public func getOptimalParameters(
  currentParams: ParameterSet,
  feedback: FeedbackData
) : ParameterSet {
  getParamOptimizerInstance().getOptimalParameters(currentParams, feedback)
};

public func adjustParameters(feedback: FeedbackData) : ParameterSet {
  getParamOptimizerInstance().adjustParameters(feedback)
};

// Advanced parameter optimization functions
public func defineParameterSpace(
  parameters: [Text],
  bounds: [ParameterBounds]
) : ParameterSpace {
  getParamOptimizerInstance().defineParameterSpace(parameters, bounds)
};

public func optimizeForGoal(
  parameterSpace: ParameterSpace,
  goal: OptimizationGoal,
  currentState: SystemState
) : OptimizationResult {
  getParamOptimizerInstance().optimizeForGoal(parameterSpace, goal, currentState)
};

public func runExperiment(
  config: ExperimentConfig,
  parameterSet: ParameterSet
) : ExperimentResult {
  getParamOptimizerInstance().runExperiment(config, parameterSet)
};

public func evaluateParameterPerformance(
  parameterSet: ParameterSet,
  metrics: [OptimizationMetric]
) : [Float] {
  getParamOptimizerInstance().evaluateParameterPerformance(parameterSet, metrics)
};

public func suggestParameterAdjustments(
  currentParams: ParameterSet,
  performanceData: [ExperimentResult]
) : ParameterSet {
  getParamOptimizerInstance().suggestParameterAdjustments(currentParams, performanceData)
};

// =========================================================================
// BACKWARDS COMPATIBILITY CLASSES
// =========================================================================

// For backward compatibility, keep the class available but have it delegate to the singleton
public class DynamicParameterAdjustment() {
  // Original parameter adjustment functions
  public func recordTransactionFeedback(feedback: TransactionFeedback) : () {
    getAdjusterInstance().recordTransactionFeedback(feedback);
  };
  
  public func getParameterAdjustments() : [ParameterAdjustment] {
    getAdjusterInstance().getParameterAdjustments();
  };
  
  public func optimizeRouteParameters(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : TokenPairRecommendation {
    getAdjusterInstance().optimizeRouteParameters(fromToken, toToken, amount);
  };
  
  public func getSystemPerformanceMetrics() : SystemPerformanceMetrics {
    getAdjusterInstance().getSystemPerformanceMetrics();
  };
  
  public func getCurrentLearningRate() : Float {
    getAdjusterInstance().getCurrentLearningRate();
  };
  
  public func getExplorationRate() : Float {
    getAdjusterInstance().getExplorationRate();
  };
  
  public func resetLearningParameters() : () {
    getAdjusterInstance().resetLearningParameters();
  };
  
  // Enhanced parameter optimizer functions
  public func updateParameter(param: Parameter, value: Float) : ParameterUpdate {
    getParamOptimizerInstance().updateParameter(param, value)
  };
  
  public func getOptimalParameters(
    currentParams: ParameterSet,
    feedback: FeedbackData
  ) : ParameterSet {
    getParamOptimizerInstance().getOptimalParameters(currentParams, feedback)
  };
  
  public func adjustParameters(feedback: FeedbackData) : ParameterSet {
    getParamOptimizerInstance().adjustParameters(feedback)
  };
  
  // Advanced parameter optimization functions
  public func defineParameterSpace(
    parameters: [Text],
    bounds: [ParameterBounds]
  ) : ParameterSpace {
    getParamOptimizerInstance().defineParameterSpace(parameters, bounds)
  };
  
  public func optimizeForGoal(
    parameterSpace: ParameterSpace,
    goal: OptimizationGoal,
    currentState: SystemState
  ) : OptimizationResult {
    getParamOptimizerInstance().optimizeForGoal(parameterSpace, goal, currentState)
  };
  
  public func runExperiment(
    config: ExperimentConfig,
    parameterSet: ParameterSet
  ) : ExperimentResult {
    getParamOptimizerInstance().runExperiment(config, parameterSet)
  };
  
  public func evaluateParameterPerformance(
    parameterSet: ParameterSet,
    metrics: [OptimizationMetric]
  ) : [Float] {
    getParamOptimizerInstance().evaluateParameterPerformance(parameterSet, metrics)
  };
  
  public func suggestParameterAdjustments(
    currentParams: ParameterSet,
    performanceData: [ExperimentResult]
  ) : ParameterSet {
    getParamOptimizerInstance().suggestParameterAdjustments(currentParams, performanceData)
  };
};

// New class for more semantic naming while still maintaining backward compatibility
public class DynamicParameterOptimizer() {
  public func updateParameter(param: Parameter, value: Float) : ParameterUpdate {
    getParamOptimizerInstance().updateParameter(param, value)
  };
  
  public func getOptimalParameters(
    currentParams: ParameterSet,
    feedback: FeedbackData
  ) : ParameterSet {
    getParamOptimizerInstance().getOptimalParameters(currentParams, feedback)
  };
  
  public func adjustParameters(feedback: FeedbackData) : ParameterSet {
    getParamOptimizerInstance().adjustParameters(feedback)
  };
  
  public func defineParameterSpace(
    parameters: [Text],
    bounds: [ParameterBounds]
  ) : ParameterSpace {
    getParamOptimizerInstance().defineParameterSpace(parameters, bounds)
  };
  
  public func optimizeForGoal(
    parameterSpace: ParameterSpace,
    goal: OptimizationGoal,
    currentState: SystemState
  ) : OptimizationResult {
    getParamOptimizerInstance().optimizeForGoal(parameterSpace, goal, currentState)
  };
  
  public func runExperiment(
    config: ExperimentConfig,
    parameterSet: ParameterSet
  ) : ExperimentResult {
    getParamOptimizerInstance().runExperiment(config, parameterSet)
  };
  
  public func evaluateParameterPerformance(
    parameterSet: ParameterSet,
    metrics: [OptimizationMetric]
  ) : [Float] {
    getParamOptimizerInstance().evaluateParameterPerformance(parameterSet, metrics)
  };
  
  public func suggestParameterAdjustments(
    currentParams: ParameterSet,
    performanceData: [ExperimentResult]
  ) : ParameterSet {
    getParamOptimizerInstance().suggestParameterAdjustments(currentParams, performanceData)
  };
};
};