// AI Feedback Loop Integration Helper
// This module provides integration between the routing system and AI feedback loop

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Error "mo:base/Error";

// ✅ Files are in same canister - no imports needed!
// dynamic_parameter_adjustment.mo and route_prediction.mo are automatically available

module {
  // Re-export types from DynamicParameterAdjustment
  public type ParameterCategory = DynamicParameterCategory.ParameterCategory;
  public type ParameterAdjustment = DynamicParameterAdjustment.ParameterAdjustment;
  public type SystemPerformanceMetrics = DynamicParameterAdjustment.SystemPerformanceMetrics;
  public type TransactionOutcome = DynamicParameterAdjustment.TransactionOutcome;
  
  // Get current system performance metrics
  public func getSystemPerformanceMetrics() : SystemPerformanceMetrics {
    return DynamicParameterAdjustment.getSystemPerformanceMetrics();
  };
  
  // Get current learning rate
  public func getCurrentLearningRate() : Float {
    return DynamicParameterAdjustment.getCurrentLearningRate();
  };
  
  // Get current exploration rate
  public func getExplorationRate() : Float {
    return DynamicParameterAdjustment.getExplorationRate();
  };
  
  // Get latest parameter adjustments
  public func getParameterAdjustments() : async [ParameterAdjustment] {
    return await DynamicParameterAdjustment.getParameterAdjustments();
  };
  
  // Reset learning parameters (for testing)
  public func resetLearningParameters() : () {
    DynamicParameterAdjustment.resetLearningParameters();
  };
};
