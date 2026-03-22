// =========================================================================
// File: src/ai_canister/bridge_performance_prediction.mo
//
// Enhanced Bridge Performance Prediction for Zenswap AI
// This module implements advanced prediction algorithms for cross-chain bridge
// performance metrics and reliability analysis.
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
import Lib "../src/zenswap/bridge_performance_prediction/lib_enhanced";

module {
  // Use a function to get a BridgePerformancePredictor instance when needed
  private func getBridgePredictorInstance() : Lib.BridgePerformancePredictor {
    Lib.createBridgePerformancePredictor()
  };
  
  // Re-export original types for compatibility
  public type Bridge = Lib.Bridge;
  public type BridgeMetrics = Lib.BridgeMetrics;
  public type PerformancePrediction = Lib.PerformancePrediction;
  public type HistoricalData = Lib.HistoricalData;
  public type PredictionModel = Lib.PredictionModel;
  
  // Re-export new chain metrics types
  public type ChainId = Lib.ChainId;
  public type MetricType = Lib.MetricType;
  public type TimeWindow = Lib.TimeWindow;
  public type ChainMetric = Lib.ChainMetric;
  public type MetricSeries = Lib.MetricSeries;
  public type ChainPair = Lib.ChainPair;
  public type BridgeStats = Lib.BridgeStats;
  public type ReliabilityScore = Lib.ReliabilityScore;
  public type NetworkStatus = Lib.NetworkStatus;
  public type PredictionAccuracy = Lib.PredictionAccuracy;
  
  // =========================================================================
  // ORIGINAL BRIDGE PERFORMANCE FUNCTIONS
  // =========================================================================
  
  public func createPredictionModel(
    bridgeId: Text,
    historicalData: HistoricalData
  ) : PredictionModel {
    getBridgePredictorInstance().createPredictionModel(bridgeId, historicalData)
  };
  
  public func updateWeights(
    model: PredictionModel,
    newData: [[Float]]
  ) : PredictionModel {
    // Pass the 2D array directly as required by the library function
    getBridgePredictorInstance().updateWeights(model, newData)
  };
  
  public func predictPerformance(
    bridge: Bridge,
    amount: Float,
    token: Text
  ) : PerformancePrediction {
    getBridgePredictorInstance().predictPerformance(bridge, amount, token)
  };
  
  public func analyzeTrend(
    bridgeId: Text,
    metricType: Text,
    days: Nat
  ) : [Float] {
    getBridgePredictorInstance().analyzeTrend(bridgeId, metricType, days)
  };
  
  // =========================================================================
  // NEW CHAIN METRICS ANALYZER FUNCTIONS
  // =========================================================================
  
  // Chain Metrics Analyzer functions
  public func getChainMetric(
    chainId: ChainId,
    metricType: MetricType,
    window: TimeWindow
  ) : ChainMetric {
    getBridgePredictorInstance().getChainMetric(chainId, metricType, window)
  };
  
  public func getMetricHistory(
    chainId: ChainId,
    metricType: MetricType,
    startTime: Time.Time,
    endTime: Time.Time
  ) : MetricSeries {
    getBridgePredictorInstance().getMetricHistory(chainId, metricType, startTime, endTime)
  };
  
  public func compareBridges(
    bridges: [Bridge],
    metricTypes: [MetricType]
  ) : [(Bridge, [ChainMetric])] {
    getBridgePredictorInstance().compareBridges(bridges, metricTypes)
  };
  
  public func calculateBridgeReliability(
    bridge: Bridge,
    timeWindow: TimeWindow
  ) : ReliabilityScore {
    getBridgePredictorInstance().calculateBridgeReliability(bridge, timeWindow)
  };
  
  public func getBridgeStatistics(
    sourceChain: ChainId,
    targetChain: ChainId,
    timeWindow: TimeWindow
  ) : BridgeStats {
    getBridgePredictorInstance().getBridgeStatistics(sourceChain, targetChain, timeWindow)
  };
  
  public func getCurrentNetworkStatus() : NetworkStatus {
    getBridgePredictorInstance().getCurrentNetworkStatus()
  };
  
  public func evaluatePredictionAccuracy(
    predictions: [PerformancePrediction],
    actuals: [BridgeMetrics]
  ) : PredictionAccuracy {
    getBridgePredictorInstance().evaluatePredictionAccuracy(predictions, actuals)
  };
  
  // =========================================================================
  // BACKWARDS COMPATIBILITY CLASS
  // =========================================================================
  
  // For backward compatibility, keep the class available but have it delegate to the singleton
  public class BridgePerformancePredictorClass() {
    // Original bridge performance functions
    public func createPredictionModel(
      bridgeId: Text,
      historicalData: HistoricalData
    ) : PredictionModel {
      getBridgePredictorInstance().createPredictionModel(bridgeId, historicalData)
    };
    
    public func updateWeights(
      model: PredictionModel,
      newData: [[Float]]
    ) : PredictionModel {
      // Pass the 2D array directly as required by the library function
      getBridgePredictorInstance().updateWeights(model, newData)
    };
    
    public func predictPerformance(
      bridge: Bridge,
      amount: Float,
      token: Text
    ) : PerformancePrediction {
      getBridgePredictorInstance().predictPerformance(bridge, amount, token)
    };
    
    public func analyzeTrend(
      bridgeId: Text,
      metricType: Text,
      days: Nat
    ) : [Float] {
      getBridgePredictorInstance().analyzeTrend(bridgeId, metricType, days)
    };
    
    // New chain metrics analyzer functions
    public func getChainMetric(
      chainId: ChainId,
      metricType: MetricType,
      window: TimeWindow
    ) : ChainMetric {
      getBridgePredictorInstance().getChainMetric(chainId, metricType, window)
    };
    
    public func getMetricHistory(
      chainId: ChainId,
      metricType: MetricType,
      startTime: Time.Time,
      endTime: Time.Time
    ) : MetricSeries {
      getBridgePredictorInstance().getMetricHistory(chainId, metricType, startTime, endTime)
    };
    
    public func compareBridges(
      bridges: [Bridge],
      metricTypes: [MetricType]
    ) : [(Bridge, [ChainMetric])] {
      getBridgePredictorInstance().compareBridges(bridges, metricTypes)
    };
    
    public func calculateBridgeReliability(
      bridge: Bridge,
      timeWindow: TimeWindow
    ) : ReliabilityScore {
      getBridgePredictorInstance().calculateBridgeReliability(bridge, timeWindow)
    };
    
    public func getBridgeStatistics(
      sourceChain: ChainId,
      targetChain: ChainId,
      timeWindow: TimeWindow
    ) : BridgeStats {
      getBridgePredictorInstance().getBridgeStatistics(sourceChain, targetChain, timeWindow)
    };
    
    public func getCurrentNetworkStatus() : NetworkStatus {
      getBridgePredictorInstance().getCurrentNetworkStatus()
    };
    
    public func evaluatePredictionAccuracy(
      predictions: [PerformancePrediction],
      actuals: [BridgeMetrics]
    ) : PredictionAccuracy {
      getBridgePredictorInstance().evaluatePredictionAccuracy(predictions, actuals)
    };
  };
};