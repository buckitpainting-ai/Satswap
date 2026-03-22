// DynamicParameterAdjustment Module
// Implements functionality for dynamic parameter adjustment

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import _Array "mo:base/Array";
import Time "mo:base/Time";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import _Debug "mo:base/Debug";
import _Error "mo:base/Error";
import _Iter "mo:base/Iter";

module {
  
  // ============================================================================
  // TYPES
  // ============================================================================

  // Transaction outcome for feedback
  public type TransactionOutcome = {
    #Success;
    #Failure;
    #Partial;
  };

  // Transaction feedback record
  public type TransactionFeedback = {
    transactionId: Text;
    fromToken: Text;
    toToken: Text;
    amount: Float;
    routeType: Text;
    bridgeName: ?Text;
    executionTime: Float;
    gasUsed: Float;
    slippage: Float;
    outcome: TransactionOutcome;
    timestamp: Int;
  };

  // Parameter adjustment record
  public type ParameterAdjustment = {
    parameterName: Text;
    previousValue: Float;
    newValue: Float;
    adjustmentFactor: Float;
    confidence: Float;
    timestamp: Int;
    reason: Text;
  };

  // System performance metrics
  public type SystemPerformanceMetrics = {
    successRate: Float;
    averageExecutionTime: Float;
    averageGasUsage: Float;
    averageSlippage: Float;
    failureRate: Float;
    sampleSize: Nat;
    lastUpdated: Int;
  };

  // Token pair recommendation
  public type TokenPairRecommendation = {
    fromToken: Text;
    toToken: Text;
    recommendedRoute: Text;
    recommendedSlippage: Float;
    recommendedGasSettings: Text;
    expectedExecutionTime: Float;
    confidence: Float;
  };

  // Default values for parameters
  private let DEFAULT_LEARNING_RATE : Float = 0.05;
  private let DEFAULT_EXPLORATION_RATE : Float = 0.1;
  
  // Helper function to update running average
  private func updateRunningAverage(
    currentAvg: Float,
    newValue: Float,
    count: Nat
  ) : Float {
    if (count == 0) {
      newValue
    } else {
      (currentAvg * Float.fromInt(count) + newValue) / Float.fromInt(count + 1)
    }
  };

  // DynamicParameterAdjuster class implementation
  public class DynamicParameterAdjuster() {
    // Instance variables
    private var transactionHistory = Buffer.Buffer<TransactionFeedback>(100);
    private var currentLearningRate : Float = DEFAULT_LEARNING_RATE;
    private var explorationRate : Float = DEFAULT_EXPLORATION_RATE;
    private var adjustmentHistory = Buffer.Buffer<ParameterAdjustment>(100);
    private var performanceMetrics : SystemPerformanceMetrics = {
      successRate = 0.0;
      averageExecutionTime = 0.0;
      averageGasUsage = 0.0;
      averageSlippage = 0.0;
      failureRate = 0.0;
      sampleSize = 0;
      lastUpdated = Time.now();
    };
    private var tokenPairStats = HashMap.HashMap<Text, {
      successCount: Nat;
      failureCount: Nat;
      averageExecutionTime: Float;
      averageSlippage: Float;
    }>(50, Text.equal, Text.hash);
    
    // Update system metrics based on transaction history
    private func updateSystemMetrics() : () {
      let totalTransactions = transactionHistory.size();
      
      if (totalTransactions == 0) {
        return;
      };
      
      var successCount = 0;
      var failureCount = 0;
      var totalExecutionTime : Float = 0.0;
      var totalGasUsed : Float = 0.0;
      var totalSlippage : Float = 0.0;
      
      for (feedback in transactionHistory.vals()) {
        switch (feedback.outcome) {
          case (#Success) { successCount += 1 };
          case (#Failure) { failureCount += 1 };
          case (#Partial) { /* Count neither as success nor failure */ };
        };
        
        totalExecutionTime += feedback.executionTime;
        totalGasUsed += feedback.gasUsed;
        totalSlippage += feedback.slippage;
      };
      
      performanceMetrics := {
        successRate = Float.fromInt(successCount) / Float.fromInt(totalTransactions);
        averageExecutionTime = totalExecutionTime / Float.fromInt(totalTransactions);
        averageGasUsage = totalGasUsed / Float.fromInt(totalTransactions);
        averageSlippage = totalSlippage / Float.fromInt(totalTransactions);
        failureRate = Float.fromInt(failureCount) / Float.fromInt(totalTransactions);
        sampleSize = totalTransactions;
        lastUpdated = Time.now();
      };
    };
    
    // Analyze feedback and suggest parameter adjustments
    private func analyzeAndAdjustParameters(feedback: TransactionFeedback) : () {
      // For failed transactions, consider adjusting parameters
      if (feedback.outcome == #Failure) {
        // Example: If slippage is a likely cause, adjust slippage parameter
        if (feedback.slippage > performanceMetrics.averageSlippage * 1.5) {
          let newSlippage = performanceMetrics.averageSlippage * 1.2;
          
          adjustmentHistory.add({
            parameterName = "slippage";
            previousValue = feedback.slippage;
            newValue = newSlippage;
            adjustmentFactor = 1.2;
            confidence = 0.8;
            timestamp = Time.now();
            reason = "High slippage led to transaction failure";
          });
        };
        
        // Example: If gas usage was too low, adjust gas parameters
        if (feedback.gasUsed < performanceMetrics.averageGasUsage * 0.7) {
          let newGasValue = performanceMetrics.averageGasUsage * 1.1;
          
          adjustmentHistory.add({
            parameterName = "gasAmount";
            previousValue = feedback.gasUsed;
            newValue = newGasValue;
            adjustmentFactor = 1.1;
            confidence = 0.75;
            timestamp = Time.now();
            reason = "Low gas usage led to transaction failure";
          });
        };
      };
    };
    
    // Public methods
    
    // Record transaction feedback and update models
    public func recordFeedback(feedback: TransactionFeedback) : () {
      // Add to history
      transactionHistory.add(feedback);
      
      // Update token pair statistics
      let pairKey = feedback.fromToken # "-" # feedback.toToken;
      let currentStats = switch (tokenPairStats.get(pairKey)) {
        case (null) {
          {
            successCount = 0;
            failureCount = 0;
            averageExecutionTime = 0.0;
            averageSlippage = 0.0;
          }
        };
        case (?stats) { stats };
      };
      
      // Update stats based on outcome
      let newStats = switch (feedback.outcome) {
        case (#Success) {
          {
            successCount = currentStats.successCount + 1;
            failureCount = currentStats.failureCount;
            averageExecutionTime = updateRunningAverage(
              currentStats.averageExecutionTime,
              feedback.executionTime,
              currentStats.successCount
            );
            averageSlippage = updateRunningAverage(
              currentStats.averageSlippage,
              feedback.slippage,
              currentStats.successCount
            );
          }
        };
        case (#Failure) {
          {
            successCount = currentStats.successCount;
            failureCount = currentStats.failureCount + 1;
            averageExecutionTime = currentStats.averageExecutionTime;
            averageSlippage = currentStats.averageSlippage;
          }
        };
        case (#Partial) {
          {
            successCount = currentStats.successCount;
            failureCount = currentStats.failureCount;
            averageExecutionTime = updateRunningAverage(
              currentStats.averageExecutionTime,
              feedback.executionTime,
              currentStats.successCount
            );
            averageSlippage = updateRunningAverage(
              currentStats.averageSlippage,
              feedback.slippage,
              currentStats.successCount
            );
          }
        };
      };
      
      tokenPairStats.put(pairKey, newStats);
      
      // Update system metrics
      updateSystemMetrics();
      
      // Determine if any parameters need adjustment
      analyzeAndAdjustParameters(feedback);
    };
    
    // Get parameter adjustment history
    public func getAdjustments() : [ParameterAdjustment] {
      Buffer.toArray(adjustmentHistory)
    };
    
    // Get current exploration rate
    public func getExploration() : Float {
      explorationRate
    };
    
    // Get current learning rate
    public func getLearningRate() : Float {
      currentLearningRate
    };
    
    // Get current system performance metrics
    public func getMetrics() : SystemPerformanceMetrics {
      performanceMetrics
    };
    
    // Get optimized parameters for a token pair
    public func optimizeParameters(fromToken: Text, toToken: Text, amount: Float) : TokenPairRecommendation {
      let pairKey = fromToken # "-" # toToken;
      
      // Get statistics for this pair if available
      let pairStats = switch (tokenPairStats.get(pairKey)) {
        case (?stats) { stats };
        case (null) {
          // If no data for this pair, use system averages
          {
            successCount = 0;
            failureCount = 0;
            averageExecutionTime = performanceMetrics.averageExecutionTime;
            averageSlippage = performanceMetrics.averageSlippage;
          }
        };
      };
      
      // Calculate success rate for this pair
      let pairSuccessRate = if (pairStats.successCount + pairStats.failureCount == 0) {
        performanceMetrics.successRate // Use system average if no data
      } else {
        Float.fromInt(pairStats.successCount) / 
        Float.fromInt(pairStats.successCount + pairStats.failureCount)
      };
      
      // Determine recommended route based on amount and historical data
      let recommendedRoute = if (amount > 1000.0) {
        "split" // Split large amounts
      } else if (pairSuccessRate < 0.8) {
        "safe" // Use safer route for problematic pairs
      } else {
        "optimal" // Use optimal route for reliable pairs
      };
      
      // Calculate recommended slippage based on historical data
      let recommendedSlippage = if (pairStats.averageSlippage > 0.0) {
        // Add safety margin based on pair reliability
        pairStats.averageSlippage * (1.0 + (1.0 - pairSuccessRate) * 0.5)
      } else {
        // Default if no data
        0.01
      };
      
      // Recommend gas settings based on historical data
      let recommendedGasSettings = if (pairSuccessRate < 0.9) {
        "high" // Use high gas for problematic pairs
      } else {
        "medium" // Use medium gas for reliable pairs
      };
      
      // Expected execution time
      let expectedExecutionTime = if (pairStats.averageExecutionTime > 0.0) {
        pairStats.averageExecutionTime 
      } else {
        performanceMetrics.averageExecutionTime
      };
      
      // Calculate confidence based on sample size
      let confidence = Float.min(0.95, 
        0.5 + 0.45 * Float.min(1.0, Float.fromInt(pairStats.successCount) / 20.0)
      );
      
      {
        fromToken = fromToken;
        toToken = toToken;
        recommendedRoute = recommendedRoute;
        recommendedSlippage = recommendedSlippage;
        recommendedGasSettings = recommendedGasSettings;
        expectedExecutionTime = expectedExecutionTime;
        confidence = confidence;
      }
    };
    
    // Reset to defaults
    public func reset() : () {
      transactionHistory := Buffer.Buffer<TransactionFeedback>(100);
      currentLearningRate := DEFAULT_LEARNING_RATE;
      explorationRate := DEFAULT_EXPLORATION_RATE;
      adjustmentHistory := Buffer.Buffer<ParameterAdjustment>(100);
      performanceMetrics := {
        successRate = 0.0;
        averageExecutionTime = 0.0;
        averageGasUsage = 0.0;
        averageSlippage = 0.0;
        failureRate = 0.0;
        sampleSize = 0;
        lastUpdated = Time.now();
      };
      tokenPairStats := HashMap.HashMap<Text, {
        successCount: Nat;
        failureCount: Nat;
        averageExecutionTime: Float;
        averageSlippage: Float;
      }>(50, Text.equal, Text.hash);
    };
  };
  
  // Module-level factory function - serves as the main entry point
  public let DynamicParameterAdjustment = DynamicParameterAdjuster;
};