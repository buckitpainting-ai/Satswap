// =========================================================================
// File: src/ai_canister/dynamic_parameter_adjustment.mo
//
// Enhanced Dynamic Parameter Adjustment for Zenswap AI
// This module implements advanced parameter optimization algorithms to
// dynamically adjust system parameters based on market conditions and feedback.
//
// =========================================================================

import _Array "mo:base/Array";  // Used by implementation files but not directly in this interface
import _Debug "mo:base/Debug";  // Used by implementation files but not directly in this interface
import Float "mo:base/Float";
import _Int "mo:base/Int";  // Used by implementation files but not directly in this interface
import _Iter "mo:base/Iter";  // Used by implementation files but not directly in this interface
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import _Buffer "mo:base/Buffer";  // Used by implementation files but not directly in this interface
import _HashMap "mo:base/HashMap";  // Used by implementation files but not directly in this interface
import Time "mo:base/Time";
import _Option "mo:base/Option";  // Used by implementation files but not directly in this interface

// Import the centralized library modules
import Lib "../src/zenswap/lib/lib";

module {
  // Create a singleton instance to use throughout this module
  private let dynamicParamAdjuster = Lib.DynamicParameterAdjusterClass();
  
  // Re-export original types for compatibility
  public type Parameter = Lib.dynamicParameterAdjusterModule.Parameter;
  public type ParameterUpdate = Lib.dynamicParameterAdjusterModule.ParameterUpdate;
  public type ParameterSet = Lib.dynamicParameterAdjusterModule.ParameterSet;
  public type FeedbackData = Lib.dynamicParameterAdjusterModule.FeedbackData;
  
  // Re-export new parameter optimization types
  public type OptimizationGoal = Lib.dynamicParameterAdjusterModule.OptimizationGoal;
  public type ParameterSpace = Lib.dynamicParameterAdjusterModule.ParameterSpace;
  public type ParameterBounds = Lib.dynamicParameterAdjusterModule.ParameterBounds;
  public type OptimizationResult = Lib.dynamicParameterAdjusterModule.OptimizationResult;
  public type OptimizationMetric = Lib.dynamicParameterAdjusterModule.OptimizationMetric;
  public type SystemState = Lib.dynamicParameterAdjusterModule.SystemState;
  public type ExperimentConfig = Lib.dynamicParameterAdjusterModule.ExperimentConfig;
  public type ExperimentResult = Lib.dynamicParameterAdjusterModule.ExperimentResult;
  
  // =========================================================================
  // ORIGINAL PARAMETER ADJUSTMENT FUNCTIONS
  // =========================================================================
  
  public func updateParameter(param: Parameter, value: Float) : ParameterUpdate {
    dynamicParamAdjuster.updateParameter(param, value)
  };
  
  public func getOptimalParameters(
    currentParams: ParameterSet,
    feedback: FeedbackData
  ) : ParameterSet {
    dynamicParamAdjuster.getOptimalParameters(currentParams, feedback)
  };
  
  public func adjustParameters(feedback: FeedbackData) : ParameterSet {
    dynamicParamAdjuster.adjustParameters(feedback)
  };
  
  // =========================================================================
  // NEW PARAMETER OPTIMIZATION FUNCTIONS
  // =========================================================================
  
  // Parameter Optimizer functions
  public func defineParameterSpace(
    parameters: [Text],
    bounds: [ParameterBounds]
  ) : ParameterSpace {
    dynamicParamAdjuster.defineParameterSpace(parameters, bounds)
  };
  
  public func optimizeForGoal(
    parameterSpace: ParameterSpace,
    goal: OptimizationGoal,
    currentState: SystemState
  ) : OptimizationResult {
    dynamicParamAdjuster.optimizeForGoal(parameterSpace, goal, currentState)
  };
  
  public func runExperiment(
    config: ExperimentConfig,
    parameterSet: ParameterSet
  ) : ExperimentResult {
    dynamicParamAdjuster.runExperiment(config, parameterSet)
  };
  
  public func evaluateParameterPerformance(
    parameterSet: ParameterSet,
    metrics: [OptimizationMetric]
  ) : [Float] {
    dynamicParamAdjuster.evaluateParameterPerformance(parameterSet, metrics)
  };
  
  public func suggestParameterAdjustments(
    currentParams: ParameterSet,
    performanceData: [ExperimentResult]
  ) : ParameterSet {
    dynamicParamAdjuster.suggestParameterAdjustments(currentParams, performanceData)
  };
  
  // =========================================================================
  // BACKWARDS COMPATIBILITY CLASS
  // =========================================================================
  
  // For backward compatibility, keep the class available but have it delegate to the singleton
  public class DynamicParameterAdjusterClass() {
    // Original parameter adjustment functions
    public func updateParameter(param: Parameter, value: Float) : ParameterUpdate {
      dynamicParamAdjuster.updateParameter(param, value)
    };
    
    public func getOptimalParameters(
      currentParams: ParameterSet,
      feedback: FeedbackData
    ) : ParameterSet {
      dynamicParamAdjuster.getOptimalParameters(currentParams, feedback)
    };
    
    public func adjustParameters(feedback: FeedbackData) : ParameterSet {
      dynamicParamAdjuster.adjustParameters(feedback)
    };
    
    // New parameter optimization functions
    public func defineParameterSpace(
      parameters: [Text],
      bounds: [ParameterBounds]
    ) : ParameterSpace {
      dynamicParamAdjuster.defineParameterSpace(parameters, bounds)
    };
    
    public func optimizeForGoal(
      parameterSpace: ParameterSpace,
      goal: OptimizationGoal,
      currentState: SystemState
    ) : OptimizationResult {
      dynamicParamAdjuster.optimizeForGoal(parameterSpace, goal, currentState)
    };
    
    public func runExperiment(
      config: ExperimentConfig,
      parameterSet: ParameterSet
    ) : ExperimentResult {
      dynamicParamAdjuster.runExperiment(config, parameterSet)
    };
    
    public func evaluateParameterPerformance(
      parameterSet: ParameterSet,
      metrics: [OptimizationMetric]
    ) : [Float] {
      dynamicParamAdjuster.evaluateParameterPerformance(parameterSet, metrics)
    };
    
    public func suggestParameterAdjustments(
      currentParams: ParameterSet,
      performanceData: [ExperimentResult]
    ) : ParameterSet {
      dynamicParamAdjuster.suggestParameterAdjustments(currentParams, performanceData)
    };
  };
};