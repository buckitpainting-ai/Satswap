// =========================================================================
// File: src/ai_canister/anomaly_detection.mo
//
// Anomaly Detection System
// This module provides functions for detecting unusual patterns in trading
// data, market behavior, and network activity to enhance security and
// provide early warnings for potential issues.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Random "mo:base/Random";

module {
  // =========================================================================
  // 📊 ANOMALY DETECTION TYPES
  // =========================================================================

  public type AnomalyDetector = {
    id: Text;
    detectorType: DetectorType;
    thresholds: [Float];
    sensitivityLevel: Float; // 0.0 to 1.0
    trainingState: TrainingState;
    lastUpdated: Int;
    processingStats: ProcessingStats;
  };
  
  public type DetectorType = {
    #ZScore;            // Statistical Z-Score based anomaly detection
    #IsolationForest;   // Isolation Forest algorithm
    #DBSCAN;            // Density-Based Spatial Clustering
    #Autoencoder;       // Neural network based anomaly detection
    #RuleEngine;        // Rule-based anomaly detection
    #EnsembleMethod;    // Combination of multiple detectors
  };
  
  public type TrainingState = {
    trained: Bool;
    trainingData: TrainingData;
    modelParameters: [(Text, Float)];
    accuracy: Float;
    lastTrainingTime: Int;
  };
  
  public type TrainingData = {
    #PriceData: {
      timeframe: Text;
      dataPoints: Nat;
      timeStart: Int;
      timeEnd: Int;
    };
    #VolumeData: {
      timeframe: Text;
      dataPoints: Nat;
      timeStart: Int;
      timeEnd: Int;
    };
    #TransactionData: {
      transactionCount: Nat;
      timeStart: Int;
      timeEnd: Int;
    };
  };
  
  public type ProcessingStats = {
    processedDataPoints: Nat;
    anomaliesDetected: Nat;
    falsePositives: Nat;
    falseNegatives: Nat;
    averageProcessingTime: Float;
  };
  
  public type AnomalyResult = {
    timestamp: Int;
    severity: Float;      // 0.0 to 1.0
    anomalyType: AnomalyType;
    confidence: Float;    // 0.0 to 1.0
    detectedValue: Float;
    expectedValue: Float;
    percentDeviation: Float;
    description: Text;
    affectedEntities: [Text];
    id: Text;
  };
  
  public type AnomalyType = {
    #PriceSpike;         // Sudden significant price change
    #VolumeAnomaly;      // Unusual trading volume
    #TransactionPattern; // Unusual transaction pattern
    #LiquidityDrain;     // Significant liquidity removal
    #FrontRunning;       // Potential front-running activity
    #MarketManipulation; // Potential market manipulation
    #SecurityBreach;     // Potential security breach
    #SmartContractAbuse; // Unusual smart contract interaction
  };
  
  public type DataPoint = {
    timestamp: Int;
    value: Float;
    context: [(Text, Float)]; // Additional contextual data
  };
  
  public type WindowStatistics = {
    mean: Float;
    median: Float;
    stdDev: Float;
    min: Float;
    max: Float;
    range: Float;
    skewness: Float;
    kurtosis: Float;
  };
  
  public type AnomalyConfig = {
    baselinePeriod: Nat; // Number of data points for baseline
    sensitivityLevel: Float; // 0.0 to 1.0
    minimumDeviation: Float; // Minimum deviation to be considered anomaly
    detectorType: DetectorType;
  };
  
  // =========================================================================
  // 🔍 DETECTOR CREATION AND TRAINING
  // =========================================================================

  // Create a new anomaly detector
  public func createAnomalyDetector(config: AnomalyConfig) : AnomalyDetector {
    let defaultThresholds = switch (config.detectorType) {
      case (#ZScore) { [3.0, 4.0, 5.0] }; // Z-score thresholds
      case (#IsolationForest) { [0.55, 0.65, 0.75] }; // Anomaly scores
      case (#DBSCAN) { [1.5, 2.0, 2.5] }; // Distance thresholds
      case (#Autoencoder) { [0.05, 0.1, 0.15] }; // Reconstruction error
      case (#RuleEngine) { [0.6, 0.75, 0.9] }; // Rule match thresholds
      case (#EnsembleMethod) { [0.6, 0.75, 0.9] }; // Consensus thresholds
    };
    
    {
      id = "anomaly_detector_" # Int.toText(Time.now());
      detectorType = config.detectorType;
      thresholds = defaultThresholds;
      sensitivityLevel = config.sensitivityLevel;
      trainingState = {
        trained = false;
        trainingData = #PriceData {
          timeframe = "1h";
          dataPoints = 0;
          timeStart = 0;
          timeEnd = 0;
        };
        modelParameters = [];
        accuracy = 0.0;
        lastTrainingTime = 0;
      };
      lastUpdated = Time.now();
      processingStats = {
        processedDataPoints = 0;
        anomaliesDetected = 0;
        falsePositives = 0;
        falseNegatives = 0;
        averageProcessingTime = 0.0;
      };
    }
  };
  
  // Train anomaly detector with historical data
  public func trainDetector(
    detector: AnomalyDetector,
    trainingData: [DataPoint],
    knownAnomalies: [Int] // Timestamps of known anomalies for validation
  ) : AnomalyDetector {
    if (trainingData.size() == 0) {
      return detector; // Can't train with no data
    };
    
    // Calculate training data statistics
    let timeStart = trainingData[0].timestamp;
    let timeEnd = trainingData[trainingData.size() - 1].timestamp;
    
    let trainingValues = Array.map<DataPoint, Float>(
      trainingData,
      func(dp) { dp.value }
    );
    
    // Calculate basic statistics from training data
    let statistics = calculateStatistics(trainingValues);
    
    // Generate model parameters based on detector type
    let modelParams = switch (detector.detectorType) {
      case (#ZScore) {
        [
          ("mean", statistics.mean),
          ("stdDev", statistics.stdDev),
          ("sensitivityMultiplier", detector.sensitivityLevel * 2.0 + 1.0)
        ]
      };
      case (#IsolationForest) {
        // Simplified parameter representation
        [
          ("contamination", 0.05),
          ("maxSamples", Float.fromInt(Nat.min(256, trainingData.size()))),
          ("randomSeed", Float.fromInt(Int.abs(Time.now()) % 10000))
        ]
      };
      case (#DBSCAN) {
        [
          ("eps", statistics.stdDev * 2.0),
          ("minSamples", 5.0),
          ("metric", 1.0) // 1.0 represents Euclidean distance
        ]
      };
      case (#Autoencoder) {
        [
          ("encodingDimension", 8.0),
          ("activationFunction", 1.0), // 1.0 represents ReLU
          ("learningRate", 0.001),
          ("epochs", 10.0)
        ]
      };
      case (#RuleEngine) {
        [
          ("stdDevMultiplier", 3.0),
          ("minConsecutivePoints", 3.0),
          ("percentChangeThreshold", 0.1)
        ]
      };
      case (#EnsembleMethod) {
        [
          ("zScoreWeight", 0.4),
          ("ruleEngineWeight", 0.3),
          ("autoencoderWeight", 0.3)
        ]
      };
    };
    
    // Validate detector against known anomalies to estimate accuracy
    let accuracy = validateDetector(
      detector,
      trainingData,
      modelParams,
      knownAnomalies
    );
    
    // Create updated training state
    let newTrainingState = {
      trained = true;
      trainingData = #PriceData {
        timeframe = "1h"; // Assumed timeframe
        dataPoints = trainingData.size();
        timeStart = timeStart;
        timeEnd = timeEnd;
      };
      modelParameters = modelParams;
      accuracy = accuracy;
      lastTrainingTime = Time.now();
    };
    
    // Return updated detector
    {
      detector with
      trainingState = newTrainingState;
      lastUpdated = Time.now();
    }
  };
  
  // Validate detector accuracy against known anomalies
  private func validateDetector(
    detector: AnomalyDetector,
    data: [DataPoint],
    modelParams: [(Text, Float)],
    knownAnomalies: [Int]
  ) : Float {
    if (data.size() == 0 or knownAnomalies.size() == 0) {
      return 0.5; // Default accuracy when validation isn't possible
    };
    
    // Detect anomalies using the model parameters
    let detectedAnomalies = detectAnomaliesWithParams(
      detector.detectorType,
      data,
      modelParams,
      detector.sensitivityLevel
    );
    
    // Count true positives (correctly detected anomalies)
    var truePositives = 0;
    
    for (knownTimestamp in knownAnomalies.vals()) {
      // Consider it a match if we find a detection within a reasonable time window
      let timeWindow = 3600_000_000_000; // 1 hour in nanoseconds
      var found = false;
      
      label detection_loop for (detection in detectedAnomalies.vals()) {
        if (Int.abs(detection - knownTimestamp) < timeWindow) {
          found := true;
          break detection_loop;
        };
      };
      
      if (found) {
        truePositives := truePositives + 1;
      };
    };
    
    // Calculate precision and recall
    let precision = if (detectedAnomalies.size() > 0) {
      Float.fromInt(truePositives) / Float.fromInt(detectedAnomalies.size())
    } else {
      0.0
    };
    
    let recall = Float.fromInt(truePositives) / Float.fromInt(knownAnomalies.size());
    
    // Calculate F1 score
    if (precision + recall > 0.0) {
      2.0 * precision * recall / (precision + recall)
    } else {
      0.0
    }
  };
  
  // Helper function for validation - simplified anomaly detection
  private func detectAnomaliesWithParams(
    detectorType: DetectorType,
    data: [DataPoint],
    modelParams: [(Text, Float)],
    sensitivity: Float
  ) : [Int] {
    let result = Buffer.Buffer<Int>(8);
    
    switch (detectorType) {
      case (#ZScore) {
        // Find model parameters
        var mean = 0.0;
        var stdDev = 1.0;
        var sensitivityMultiplier = 3.0;
        
        for ((name, value) in modelParams.vals()) {
          switch (name) {
            case ("mean") { mean := value; };
            case ("stdDev") { stdDev := value; };
            case ("sensitivityMultiplier") { sensitivityMultiplier := value; };
            case (_) {};
          };
        };
        
        // Simple z-score detection
        if (stdDev > 0.0) {
          let threshold = sensitivityMultiplier * (1.0 - sensitivity * 0.5);
          
          for (point in data.vals()) {
            let zScore = Float.abs(point.value - mean) / stdDev;
            if (zScore > threshold) {
              result.add(point.timestamp);
            };
          };
        };
      };
      
      case (_) {
        // Other detector types would have their own implementation
        // Here we use a simplified approach for demonstration
        let values = Array.map<DataPoint, Float>(data, func(dp) { dp.value });
        let stats = calculateStatistics(values);
        let threshold = stats.stdDev * 3.0 * (1.0 - sensitivity * 0.5);
        
        for (point in data.vals()) {
          if (Float.abs(point.value - stats.mean) > threshold) {
            result.add(point.timestamp);
          };
        };
      };
    };
    
    Buffer.toArray(result)
  };
  
  // Update detector thresholds based on sensitivity
  public func updateDetectorThresholds(
    detector: AnomalyDetector,
    newSensitivity: Float
  ) : AnomalyDetector {
    // Clamp sensitivity between 0 and 1
    let sensitivity = Float.max(0.0, Float.min(1.0, newSensitivity));
    
    // Calculate new thresholds based on detector type
    let newThresholds = switch (detector.detectorType) {
      case (#ZScore) {
        // Lower thresholds mean more sensitivity
        let baseThreshold = 5.0 - sensitivity * 3.0; // Range: 2.0 to 5.0
        [baseThreshold, baseThreshold * 1.2, baseThreshold * 1.5]
      };
      case (#IsolationForest) {
        // Lower thresholds mean more anomalies
        let baseThreshold = 0.7 - sensitivity * 0.3; // Range: 0.4 to 0.7
        [baseThreshold, baseThreshold + 0.1, baseThreshold + 0.2]
      };
      case (#DBSCAN) {
        // Lower epsilon means more anomalies
        let baseThreshold = 3.0 - sensitivity * 2.0; // Range: 1.0 to 3.0
        [baseThreshold, baseThreshold + 0.5, baseThreshold + 1.0]
      };
      case (#Autoencoder) {
        // Lower thresholds mean more anomalies
        let baseThreshold = 0.15 - sensitivity * 0.1; // Range: 0.05 to 0.15
        [baseThreshold, baseThreshold + 0.05, baseThreshold + 0.1]
      };
      case (#RuleEngine) {
        // Higher thresholds mean more sensitivity
        let baseThreshold = 0.5 + sensitivity * 0.3; // Range: 0.5 to 0.8
        [baseThreshold, baseThreshold + 0.1, baseThreshold + 0.15]
      };
      case (#EnsembleMethod) {
        // Higher thresholds mean more sensitivity
        let baseThreshold = 0.5 + sensitivity * 0.3; // Range: 0.5 to 0.8
        [baseThreshold, baseThreshold + 0.1, baseThreshold + 0.15]
      };
    };
    
    {
      detector with
      thresholds = newThresholds;
      sensitivityLevel = sensitivity;
      lastUpdated = Time.now();
    }
  };
  
  // =========================================================================
  // 🔎 ANOMALY DETECTION FUNCTIONS
  // =========================================================================

  // Detect anomalies in a time series
  public func detectAnomalies(
    detector: AnomalyDetector,
    timeSeries: [DataPoint],
    contextInfo: ?[(Text, Text)]
  ) : [AnomalyResult] {
    if (not detector.trainingState.trained or timeSeries.size() == 0) {
      return []; // Can't detect anomalies without training or data
    };
    
    // Get detector parameters
    let modelParams = detector.trainingState.modelParameters;
    
    // Apply appropriate detection algorithm based on detector type
    let anomalies = switch (detector.detectorType) {
      case (#ZScore) {
        detectZScoreAnomalies(timeSeries, modelParams, detector.thresholds, detector.sensitivityLevel)
      };
      case (#IsolationForest) {
        // For demo purposes, we'll use a simplified approach rather than a full isolation forest
        detectStatisticalAnomalies(timeSeries, detector.thresholds, detector.sensitivityLevel)
      };
      case (#DBSCAN) {
        // Simplified density-based detection
        detectDensityBasedAnomalies(timeSeries, detector.thresholds, detector.sensitivityLevel)
      };
      case (#Autoencoder) {
        // Simplified pattern-based detection
        detectPatternAnomalies(timeSeries, detector.thresholds, detector.sensitivityLevel)
      };
      case (#RuleEngine) {
        // Rule-based detection
        detectRuleBasedAnomalies(timeSeries, detector.thresholds, detector.sensitivityLevel)
      };
      case (#EnsembleMethod) {
        // Combine multiple methods
        detectEnsembleAnomalies(timeSeries, detector.thresholds, detector.sensitivityLevel)
      };
    };
    
    // Add context information to anomalies
    addContextToAnomalies(anomalies, contextInfo)
  };
  
  // Z-Score based anomaly detection
  private func detectZScoreAnomalies(
    timeSeries: [DataPoint],
    modelParams: [(Text, Float)],
    thresholds: [Float],
    _sensitivity: Float
  ) : [AnomalyResult] {
    if (timeSeries.size() < 2) {
      return [];
    };
    
    // Get parameters from model
    var mean = 0.0;
    var stdDev = 1.0;
    
    for ((name, value) in modelParams.vals()) {
      switch (name) {
        case ("mean") { mean := value; };
        case ("stdDev") { stdDev := value; };
        case (_) {};
      };
    };
    
    // Fallback to calculating from data if parameters not found
    if (stdDev == 0.0) {
      let values = Array.map<DataPoint, Float>(timeSeries, func(dp) { dp.value });
      let stats = calculateStatistics(values);
      mean := stats.mean;
      stdDev := stats.stdDev;
    };
    
    let primaryThreshold = thresholds[0];
    let anomalies = Buffer.Buffer<AnomalyResult>(8);
    
    // Detect points that deviate significantly from the mean
    for (point in timeSeries.vals()) {
      if (stdDev > 0.0) {
        let zScore = Float.abs(point.value - mean) / stdDev;
        
        if (zScore > primaryThreshold) {
          // Calculate anomaly severity based on how much it exceeds threshold
          let severityBase = Float.min(1.0, (zScore - primaryThreshold) / primaryThreshold);
          let severity = 0.5 + severityBase * 0.5; // Scale to 0.5-1.0 range
          
          // Determine anomaly type based on direction and context
          let anomalyType = if (point.value > mean) {
            if (isPriceDatapoint(point)) {
              #PriceSpike
            } else if (isVolumeDatapoint(point)) {
              #VolumeAnomaly
            } else {
              #TransactionPattern
            };
          } else {
            if (isPriceDatapoint(point)) {
              #PriceSpike
            } else if (isLiquidityDatapoint(point)) {
              #LiquidityDrain
            } else {
              #TransactionPattern
            };
          };
          
          // Calculate confidence based on Z-score relative to thresholds
          let confidence = calculateConfidence(zScore, thresholds);
          
          // Calculate percent deviation
          let percentDeviation = (point.value - mean) / mean * 100.0;
          
          anomalies.add({
            timestamp = point.timestamp;
            severity = severity;
            anomalyType = anomalyType;
            confidence = confidence;
            detectedValue = point.value;
            expectedValue = mean;
            percentDeviation = percentDeviation;
            description = generateAnomalyDescription(anomalyType, percentDeviation, confidence);
            affectedEntities = getAffectedEntities(point);
            id = "anomaly_" # Int.toText(point.timestamp);
          });
        };
      };
    };
    
    Buffer.toArray(anomalies)
  };
  
  // Statistical anomaly detection (simplified implementation)
  private func detectStatisticalAnomalies(
    timeSeries: [DataPoint],
    thresholds: [Float],
    _sensitivity: Float
  ) : [AnomalyResult] {
    if (timeSeries.size() < 5) {
      return [];
    };
    
    // Calculate statistics in moving windows
    let windowSize = Nat.max(5, timeSeries.size() / 10);
    let anomalies = Buffer.Buffer<AnomalyResult>(8);
    
    // Process each point with its preceding window
    for (i in Iter.range(windowSize, timeSeries.size() - 1)) {
      let currentPoint = timeSeries[i];
      
      // Get window of previous points
      let windowStart = Int.abs(Int.max(0, i - windowSize));
      let window = Array.tabulate<DataPoint>(
        windowSize,
        func(j) { timeSeries[windowStart + j] }
      );
      
      let windowValues = Array.map<DataPoint, Float>(window, func(dp) { dp.value });
      let stats = calculateStatistics(windowValues);
      
      // Calculate deviation from window statistics
      let deviation = Float.abs(currentPoint.value - stats.mean);
      let deviationScore = if (stats.stdDev > 0.0) {
        deviation / stats.stdDev
      } else if (stats.mean > 0.0) {
        deviation / stats.mean
      } else {
        deviation
      };
      
      // Check if it exceeds threshold
      if (deviationScore > thresholds[0]) {
        let severity = Float.min(1.0, deviationScore / thresholds[2]);
        let percentChange = (currentPoint.value - stats.mean) / stats.mean * 100.0;
        let anomalyType = determineAnomalyType(currentPoint, percentChange);
        let confidence = calculateConfidence(deviationScore, thresholds);
        
        anomalies.add({
          timestamp = currentPoint.timestamp;
          severity = severity;
          anomalyType = anomalyType;
          confidence = confidence;
          detectedValue = currentPoint.value;
          expectedValue = stats.mean;
          percentDeviation = percentChange;
          description = generateAnomalyDescription(anomalyType, percentChange, confidence);
          affectedEntities = getAffectedEntities(currentPoint);
          id = "anomaly_" # Int.toText(currentPoint.timestamp);
        });
      };
    };
    
    Buffer.toArray(anomalies)
  };
  
  // Density-based anomaly detection (simplified DBSCAN)
  private func detectDensityBasedAnomalies(
    timeSeries: [DataPoint],
    thresholds: [Float],
    _sensitivity: Float
  ) : [AnomalyResult] {
    if (timeSeries.size() < 5) {
      return [];
    };
    
    let anomalies = Buffer.Buffer<AnomalyResult>(8);
    let values = Array.map<DataPoint, Float>(timeSeries, func(dp) { dp.value });
    
    // Calculate nearest neighbor distances (simplified)
    for (i in Iter.range(0, timeSeries.size() - 1)) {
      var minDistance = 1e10;
      
      // Find minimum distance to any other point
      for (j in Iter.range(0, timeSeries.size() - 1)) {
        if (i != j) {
          let distance = Float.abs(values[i] - values[j]);
          minDistance := Float.min(minDistance, distance);
        };
      };
      
      // If minimum distance is large, point is isolated (anomaly)
      if (minDistance > thresholds[0]) {
        let currentPoint = timeSeries[i];
        let severity = Float.min(1.0, minDistance / thresholds[2]);
        
        // Determine expected value from neighbors
        let expectedValue = calculateLocalExpectedValue(values, i);
        let percentDeviation = (currentPoint.value - expectedValue) / expectedValue * 100.0;
        
        let anomalyType = determineAnomalyType(currentPoint, percentDeviation);
        let confidence = Float.min(1.0, (minDistance - thresholds[0]) / (thresholds[2] - thresholds[0]));
        
        anomalies.add({
          timestamp = currentPoint.timestamp;
          severity = severity;
          anomalyType = anomalyType;
          confidence = confidence;
          detectedValue = currentPoint.value;
          expectedValue = expectedValue;
          percentDeviation = percentDeviation;
          description = "Isolated data point detected: " # 
                        Float.toText(Float.abs(percentDeviation)) # "% " # 
                        (if (percentDeviation > 0.0) { "higher" } else { "lower" }) # 
                        " than expected";
          affectedEntities = getAffectedEntities(currentPoint);
          id = "anomaly_" # Int.toText(currentPoint.timestamp);
        });
      };
    };
    
    Buffer.toArray(anomalies)
  };
  
  // Pattern-based anomaly detection (looking for unusual patterns)
  private func detectPatternAnomalies(
    timeSeries: [DataPoint],
    thresholds: [Float],
    _sensitivity: Float
  ) : [AnomalyResult] {
    if (timeSeries.size() < 10) {
      return [];
    };
    
    let anomalies = Buffer.Buffer<AnomalyResult>(8);
    let patternLength = 5; // Look for patterns of 5 points
    
    // Analyze each possible pattern
    for (i in Iter.range(0, timeSeries.size() - patternLength - 1)) {
      let pattern = Array.tabulate<DataPoint>(
        patternLength,
        func(j) { timeSeries[i + j] }
      );
      
      // Calculate pattern statistics
      let patternValues = Array.map<DataPoint, Float>(pattern, func(dp) { dp.value });
      let patternStats = calculateStatistics(patternValues);
      
      // Next point after pattern
      let nextPoint = timeSeries[i + patternLength];
      
      // Check if next point breaks pattern significantly
      let patternBreak = calculatePatternBreak(
        patternValues, 
        nextPoint.value,
        patternStats
      );
      
      if (patternBreak > thresholds[0]) {
        let severity = Float.min(1.0, patternBreak / thresholds[2]);
        let expectedValue = predictNextValue(patternValues);
        let percentDeviation = (nextPoint.value - expectedValue) / expectedValue * 100.0;
        
        let anomalyType = if (isSequentialJump(patternValues, nextPoint.value)) {
          if (percentDeviation > 0.0) {
            #MarketManipulation
          } else {
            #LiquidityDrain
          }
        } else {
          #TransactionPattern
        };
        
        anomalies.add({
          timestamp = nextPoint.timestamp;
          severity = severity;
          anomalyType = anomalyType;
          confidence = Float.min(1.0, (patternBreak - thresholds[0]) / (thresholds[2] - thresholds[0]));
          detectedValue = nextPoint.value;
          expectedValue = expectedValue;
          percentDeviation = percentDeviation;
          description = "Pattern anomaly detected: unexpected " # 
                        Float.toText(Float.abs(percentDeviation)) # "% " #
                        (if (percentDeviation > 0.0) { "increase" } else { "decrease" });
          affectedEntities = getAffectedEntities(nextPoint);
          id = "anomaly_" # Int.toText(nextPoint.timestamp);
        });
      };
    };
    
    Buffer.toArray(anomalies)
  };
  
  // Rule-based anomaly detection
  private func detectRuleBasedAnomalies(
    timeSeries: [DataPoint],
    thresholds: [Float],
    sensitivity: Float
  ) : [AnomalyResult] {
    if (timeSeries.size() < 3) {
      return [];
    };
    
    let anomalies = Buffer.Buffer<AnomalyResult>(8);
    
    // Rule 1: Consecutive jumps in same direction
    let consecutiveThreshold = 3;
    
    // Rule 2: Large single point deviation
    let singleDeviationThreshold = 0.2 * (1.0 + sensitivity); // 20-40% based on sensitivity
    
    // Rule 3: Extended flat period followed by jump
    let flatnessThreshold = 0.01 * (1.0 - sensitivity * 0.5); // 0.5-1% variation considered "flat"
    
    // Apply Rule 1: Check for consecutive jumps
    let values = Array.map<DataPoint, Float>(timeSeries, func(dp) { dp.value });
    
    var consecutiveUp = 0;
    var consecutiveDown = 0;
    
    for (i in Iter.range(1, values.size() - 1)) {
      let prevValue = values[i - 1];
      let currValue = values[i];
      let percentChange = (currValue - prevValue) / prevValue;
      
      if (percentChange > 0.05) { // 5% up
        consecutiveUp += 1;
        consecutiveDown := 0;
      } else if (percentChange < -0.05) { // 5% down
        consecutiveDown += 1;
        consecutiveUp := 0;
      } else {
        consecutiveUp := 0;
        consecutiveDown := 0;
      };
      
      if (consecutiveUp >= consecutiveThreshold or consecutiveDown >= consecutiveThreshold) {
        let currentPoint = timeSeries[i];
        let startPoint = timeSeries[i - (if (consecutiveUp >= consecutiveThreshold) { consecutiveUp } else { consecutiveDown })];
        
        let totalChange = (currValue - startPoint.value) / startPoint.value * 100.0;
        let severity = Float.min(1.0, Float.abs(totalChange) / 25.0); // 25% change = full severity
        
        let anomalyType = if (consecutiveUp >= consecutiveThreshold) {
          #MarketManipulation
        } else {
          #LiquidityDrain
        };
        
        anomalies.add({
          timestamp = currentPoint.timestamp;
          severity = severity;
          anomalyType = anomalyType;
          confidence = thresholds[0];
          detectedValue = currValue;
          expectedValue = startPoint.value * (1.0 + 0.02 * Float.fromInt(consecutiveThreshold)); // Expect modest growth
          percentDeviation = totalChange;
          description = "Detected " # Int.toText(if (consecutiveUp >= consecutiveThreshold) { consecutiveUp } else { consecutiveDown }) # 
                        " consecutive " # (if (consecutiveUp >= consecutiveThreshold) { "increases" } else { "decreases" }) #
                        " of " # Float.toText(Float.abs(totalChange)) # "%";
          affectedEntities = getAffectedEntities(currentPoint);
          id = "anomaly_consecutive_" # Int.toText(currentPoint.timestamp);
        });
        
        // Reset counters after finding anomaly
        consecutiveUp := 0;
        consecutiveDown := 0;
      };
    };
    
    // Apply Rule 2: Single large deviations
    for (i in Iter.range(1, values.size() - 1)) {
      let prevValue = values[i - 1];
      let currValue = values[i];
      let percentChange = (currValue - prevValue) / prevValue;
      
      if (Float.abs(percentChange) > singleDeviationThreshold) {
        let currentPoint = timeSeries[i];
        let severity = Float.min(1.0, Float.abs(percentChange) / (singleDeviationThreshold * 2.0));
        
        let anomalyType = if (percentChange > 0.0) {
          #PriceSpike
        } else {
          #LiquidityDrain
        };
        
        anomalies.add({
          timestamp = currentPoint.timestamp;
          severity = severity;
          anomalyType = anomalyType;
          confidence = thresholds[1];
          detectedValue = currValue;
          expectedValue = prevValue;
          percentDeviation = percentChange * 100.0;
          description = "Sudden " # (if (percentChange > 0.0) { "spike" } else { "drop" }) #
                        " of " # Float.toText(Float.abs(percentChange * 100.0)) # "% detected";
          affectedEntities = getAffectedEntities(currentPoint);
          id = "anomaly_spike_" # Int.toText(currentPoint.timestamp);
        });
      };
    };
    
    // Apply Rule 3: Flat period followed by jump
    let flatCheckPeriod = 5; // Check 5 points for flatness
    
    for (i in Iter.range(flatCheckPeriod, values.size() - 1)) {
      // Get preceding points to check for flatness
      let flatPeriod = Array.tabulate<Float>(
        flatCheckPeriod,
        func(j) { values[i - flatCheckPeriod + j] }
      );
      
      let flatStats = calculateStatistics(flatPeriod);
      let isFlat = (flatStats.max - flatStats.min) / flatStats.mean <= flatnessThreshold;
      
      if (isFlat) {
        let currValue = values[i];
        let flatMean = flatStats.mean;
        let percentChange = (currValue - flatMean) / flatMean;
        
        // Check if current point breaks the flat pattern significantly
        if (Float.abs(percentChange) > singleDeviationThreshold / 2.0) {
          let currentPoint = timeSeries[i];
          let severity = Float.min(1.0, Float.abs(percentChange) / singleDeviationThreshold);
          
          let anomalyType = if (percentChange > 0.0) {
            #MarketManipulation
          } else {
            #LiquidityDrain
          };
          
          anomalies.add({
            timestamp = currentPoint.timestamp;
            severity = severity;
            anomalyType = anomalyType;
            confidence = thresholds[2];
            detectedValue = currValue;
            expectedValue = flatMean;
            percentDeviation = percentChange * 100.0;
            description = "Unusual " # (if (percentChange > 0.0) { "jump" } else { "drop" }) #
                          " of " # Float.toText(Float.abs(percentChange * 100.0)) # 
                          "% after stable period detected";
            affectedEntities = getAffectedEntities(currentPoint);
            id = "anomaly_postflat_" # Int.toText(currentPoint.timestamp);
          });
        };
      };
    };
    
    Buffer.toArray(anomalies)
  };
  
  // Ensemble method combining multiple detection techniques
  private func detectEnsembleAnomalies(
    timeSeries: [DataPoint],
    thresholds: [Float],
    sensitivity: Float
  ) : [AnomalyResult] {
    // Get anomalies from different detectors
    let zScoreAnomalies = detectZScoreAnomalies(
      timeSeries, 
      [], // No params needed here
      [3.0, 4.0, 5.0], // Default Z-score thresholds
      sensitivity
    );
    
    let patternAnomalies = detectPatternAnomalies(
      timeSeries,
      thresholds,
      sensitivity
    );
    
    let ruleAnomalies = detectRuleBasedAnomalies(
      timeSeries,
      thresholds,
      sensitivity
    );
    
    // Combine anomalies, avoiding duplicates
    let resultMap = HashMap.HashMap<Int, AnomalyResult>(
      50, Int.equal, func(x: Int) : Nat32 { Nat32.fromNat(Int.abs(x)) }
    );
    
    // Helper to add anomaly while avoiding duplicates and combining confidence
    func addToResults(anomaly: AnomalyResult, weight: Float) {
      let timestamp = anomaly.timestamp;
      switch (resultMap.get(timestamp)) {
        case (?existing) {
          // Combine with existing anomaly, increasing confidence
          let combinedConfidence = Float.min(1.0, existing.confidence + anomaly.confidence * weight);
          let combinedSeverity = Float.max(existing.severity, anomaly.severity);
          
          resultMap.put(timestamp, {
            existing with
            confidence = combinedConfidence;
            severity = combinedSeverity;
          });
        };
        case (null) {
          // New anomaly, adjust confidence based on weight
          resultMap.put(timestamp, {
            anomaly with
            confidence = anomaly.confidence * weight;
          });
        };
      };
    };
    
    // Add anomalies from each detector with appropriate weights
    for (anomaly in zScoreAnomalies.vals()) {
      addToResults(anomaly, 1.0);
    };
    
    for (anomaly in patternAnomalies.vals()) {
      addToResults(anomaly, 0.8);
    };
    
    for (anomaly in ruleAnomalies.vals()) {
      addToResults(anomaly, 0.9);
    };
    
    // Convert to array and filter by minimum confidence
    let minConfidence = thresholds[0];
    let resultBuffer = Buffer.Buffer<AnomalyResult>(resultMap.size());
    
    for ((_, anomaly) in resultMap.entries()) {
      if (anomaly.confidence >= minConfidence) {
        resultBuffer.add(anomaly);
      };
    };
    
    Buffer.toArray(resultBuffer)
  };
  
  // Add context information to anomaly results
  private func addContextToAnomalies(
    anomalies: [AnomalyResult],
    contextInfo: ?[(Text, Text)]
  ) : [AnomalyResult] {
    switch (contextInfo) {
      case (null) {
        anomalies // No context to add
      };
      case (?_context) {
        // In a real implementation, we would enrich the anomalies with context
        // For this demo, we'll just return the original anomalies
        anomalies
      };
    }
  };
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================

  // Calculate basic statistics from array of values
  private func calculateStatistics(values: [Float]) : WindowStatistics {
    if (values.size() == 0) {
      return {
        mean = 0.0;
        median = 0.0;
        stdDev = 0.0;
        min = 0.0;
        max = 0.0;
        range = 0.0;
        skewness = 0.0;
        kurtosis = 0.0;
      };
    };
    
    // Calculate mean
    let sum = Array.foldLeft<Float, Float>(
      values, 0.0,
      func(acc, val) { acc + val }
    );
    
    let mean = sum / Float.fromInt(values.size());
    
    // Calculate median (simplified - not sorting)
    let median = values[values.size() / 2]; // Approximate median
    
    // Calculate min and max
    var min = values[0];
    var max = values[0];
    
    for (val in values.vals()) {
      min := Float.min(min, val);
      max := Float.max(max, val);
    };
    
    let range = max - min;
    
    // Calculate variance and std dev
    var sumSquaredDiff : Float = 0.0;
    var sumCubedDiff : Float = 0.0;
    var sumQuarticDiff : Float = 0.0;
    
    for (val in values.vals()) {
      let diff = val - mean;
      let squaredDiff = diff * diff;
      sumSquaredDiff += squaredDiff;
      sumCubedDiff += squaredDiff * diff;
      sumQuarticDiff += squaredDiff * squaredDiff;
    };
    
    let variance = sumSquaredDiff / Float.fromInt(values.size());
    let stdDev = Float.sqrt(variance);
    
    // Calculate skewness and kurtosis
    let skewness = if (stdDev > 0.0) {
      sumCubedDiff / (Float.fromInt(values.size()) * stdDev * stdDev * stdDev)
    } else {
      0.0
    };
    
    let kurtosis = if (stdDev > 0.0) {
      sumQuarticDiff / (Float.fromInt(values.size()) * variance * variance) - 3.0
    } else {
      0.0
    };
    
    {
      mean = mean;
      median = median;
      stdDev = stdDev;
      min = min;
      max = max;
      range = range;
      skewness = skewness;
      kurtosis = kurtosis;
    }
  };
  
  // Check if data point represents price data
  private func isPriceDatapoint(point: DataPoint) : Bool {
    for ((key, _) in point.context.vals()) {
      if (key == "type" or key == "dataType") {
        return true;
      };
    };
    
    // Default assumption: most data is price data
    true
  };
  
  // Check if data point represents volume data
  private func isVolumeDatapoint(point: DataPoint) : Bool {
    for ((key, value) in point.context.vals()) {
      if (key == "type" and value == 2.0) {
        return true;
      };
      if (key == "dataType" and value == 2.0) {
        return true;
      };
    };
    
    false
  };
  
  // Check if data point represents liquidity data
  private func isLiquidityDatapoint(point: DataPoint) : Bool {
    for ((key, value) in point.context.vals()) {
      if (key == "type" and value == 3.0) {
        return true;
      };
      if (key == "dataType" and value == 3.0) {
        return true;
      };
    };
    
    false
  };
  
  // Calculate confidence score based on how far the value exceeds thresholds
  private func calculateConfidence(value: Float, thresholds: [Float]) : Float {
    if (value < thresholds[0]) {
      return 0.5; // Below lowest threshold
    } else if (value < thresholds[1]) {
      return 0.5 + (value - thresholds[0]) / (thresholds[1] - thresholds[0]) * 0.2;
    } else if (value < thresholds[2]) {
      return 0.7 + (value - thresholds[1]) / (thresholds[2] - thresholds[1]) * 0.2;
    } else {
      return 0.9 + Float.min(0.1, (value - thresholds[2]) / thresholds[2] * 0.1);
    }
  };
  
  // Get entities affected by anomaly from data point
  private func getAffectedEntities(point: DataPoint) : [Text] {
    let entities = Buffer.Buffer<Text>(3);
    
    // Extract entities from context
    for ((key, value) in point.context.vals()) {
      if (key == "token" or key == "asset" or key == "pair") {
        entities.add("Token_" # Float.toText(value));
      } else if (key == "pool" or key == "contract") {
        entities.add("Contract_" # Float.toText(value));
      };
    };
    
    // Default entity if none found
    if (entities.size() == 0) {
      entities.add("UNKNOWN");
    };
    
    Buffer.toArray(entities)
  };
  
  // Generate human-readable description for anomaly
  private func generateAnomalyDescription(
    anomalyType: AnomalyType,
    percentDeviation: Float,
    confidence: Float
  ) : Text {
    let deviationText = Float.toText(Float.abs(percentDeviation));
    let direction = if (percentDeviation > 0.0) { "increase" } else { "decrease" };
    let confidenceText = if (confidence > 0.9) {
      "Very high confidence"
    } else if (confidence > 0.7) {
      "High confidence"
    } else if (confidence > 0.5) {
      "Medium confidence"
    } else {
      "Low confidence"
    };
    
    switch (anomalyType) {
      case (#PriceSpike) {
        "Unusual price " # direction # " of " # deviationText # "% detected. " # confidenceText # ".";
      };
      case (#VolumeAnomaly) {
        "Abnormal trading volume " # direction # " of " # deviationText # "% detected. " # confidenceText # ".";
      };
      case (#TransactionPattern) {
        "Unusual transaction pattern detected with " # deviationText # "% " # direction # " from normal. " # confidenceText # ".";
      };
      case (#LiquidityDrain) {
        "Significant liquidity " # direction # " of " # deviationText # "% detected. " # confidenceText # ".";
      };
      case (#FrontRunning) {
        "Potential front-running activity detected. " # confidenceText # ".";
      };
      case (#MarketManipulation) {
        "Potential market manipulation detected with " # deviationText # "% " # direction # ". " # confidenceText # ".";
      };
      case (#SecurityBreach) {
        "Security anomaly detected. " # confidenceText # ".";
      };
      case (#SmartContractAbuse) {
        "Unusual smart contract interaction pattern detected. " # confidenceText # ".";
      };
    }
  };
  
  // Determine anomaly type based on data point and percent change
  private func determineAnomalyType(point: DataPoint, percentChange: Float) : AnomalyType {
    // Check context for clues about data type
    for ((key, value) in point.context.vals()) {
      if (key == "type") {
        if (value == 1.0) {
          return #PriceSpike;
        } else if (value == 2.0) {
          return #VolumeAnomaly;
        } else if (value == 3.0) {
          return #LiquidityDrain;
        } else if (value == 4.0) {
          return #TransactionPattern;
        } else if (value == 5.0) {
          return #FrontRunning;
        } else if (value == 6.0) {
          return #MarketManipulation;
        };
      };
    };
    
    // Fallback determination based on percent change
    if (Float.abs(percentChange) > 50.0) {
      if (percentChange > 0.0) {
        #MarketManipulation
      } else {
        #SecurityBreach
      }
    } else if (Float.abs(percentChange) > 15.0) {
      #PriceSpike
    } else {
      #TransactionPattern
    }
  };
  
  // Calculate how much a point breaks an established pattern
  private func calculatePatternBreak(
    pattern: [Float],
    newValue: Float,
    stats: WindowStatistics
  ) : Float {
    if (stats.stdDev == 0.0) {
      return Float.abs((newValue - stats.mean) / stats.mean);
    };
    
    let zScore = Float.abs(newValue - stats.mean) / stats.stdDev;
    
    // Adjust for trend
    let trend = if (pattern.size() >= 3) {
      (pattern[pattern.size() - 1] - pattern[pattern.size() - 3]) / pattern[pattern.size() - 3]
    } else {
      0.0
    };
    
    let expectedValue = stats.mean * (1.0 + trend);
    let trendAdjustedDeviation = Float.abs(newValue - expectedValue) / stats.stdDev;
    
    Float.max(zScore, trendAdjustedDeviation)
  };
  
  // Predict next value based on pattern
  private func predictNextValue(pattern: [Float]) : Float {
    if (pattern.size() < 2) {
      return if (pattern.size() > 0) { pattern[0] } else { 0.0 };
    };
    
    // Simple linear prediction
    let lastValue = pattern[pattern.size() - 1];
    let secondLastValue = pattern[pattern.size() - 2];
    let trend = lastValue - secondLastValue;
    
    lastValue + trend
  };
  
  // Check if a value represents a sequential jump from previous values
  private func isSequentialJump(pattern: [Float], newValue: Float) : Bool {
    if (pattern.size() < 2) {
      return false;
    };
    
    let lastValue = pattern[pattern.size() - 1];
    let changePercent = (newValue - lastValue) / lastValue;
    
    Float.abs(changePercent) > 0.1 // 10% change threshold
  };
  
  // Calculate expected value based on local neighborhood
  private func calculateLocalExpectedValue(values: [Float], index: Nat) : Float {
    let windowSize = 5;
    let valueCount = values.size();
    
    if (valueCount <= 1) {
      return if (valueCount > 0) { values[0] } else { 0.0 };
    };
    
    let startIdx = Nat.max(0, index - windowSize);
    let endIdx = Nat.min(valueCount - 1, index + windowSize);
    
    var sum : Float = 0.0;
    var count : Nat = 0;
    
    for (i in Iter.range(startIdx, endIdx)) {
      if (i != index) {
        sum += values[i];
        count += 1;
      };
    };
    
    if (count > 0) {
      sum / Float.fromInt(count)
    } else {
      values[index] // Fallback to current value
    }
  };
  
  // =========================================================================
  // 🌟 HIGH-LEVEL APPLICATION FUNCTIONS
  // =========================================================================

  // Monitor price movements for anomalies
  public func monitorPriceMovements(
    detector: AnomalyDetector,
    _tokenSymbol: Text,
    priceHistory: [(Int, Float)], // (timestamp, price)
    context: ?[(Text, Text)]
  ) : [AnomalyResult] {
    // Convert to DataPoint format
    let dataPoints = Buffer.Buffer<DataPoint>(priceHistory.size());
    
    for ((timestamp, price) in priceHistory.vals()) {
      dataPoints.add({
        timestamp = timestamp;
        value = price;
        context = [("type", 1.0), ("token", 1.0)]; // Type 1 = price data
      });
    };
    
    detectAnomalies(detector, Buffer.toArray(dataPoints), context)
  };
  
  // Monitor trading volume for anomalies
  public func monitorTradingVolume(
    detector: AnomalyDetector,
    _tokenSymbol: Text,
    volumeHistory: [(Int, Float)], // (timestamp, volume)
    context: ?[(Text, Text)]
  ) : [AnomalyResult] {
    // Convert to DataPoint format
    let dataPoints = Buffer.Buffer<DataPoint>(volumeHistory.size());
    
    for ((timestamp, volume) in volumeHistory.vals()) {
      dataPoints.add({
        timestamp = timestamp;
        value = volume;
        context = [("type", 2.0), ("token", 2.0)]; // Type 2 = volume data
      });
    };
    
    detectAnomalies(detector, Buffer.toArray(dataPoints), context)
  };
  
  // Monitor liquidity changes for anomalies
  public func monitorLiquidityChanges(
    detector: AnomalyDetector,
    _poolId: Text,
    liquidityHistory: [(Int, Float)], // (timestamp, liquidity)
    context: ?[(Text, Text)]
  ) : [AnomalyResult] {
    // Convert to DataPoint format
    let dataPoints = Buffer.Buffer<DataPoint>(liquidityHistory.size());
    
    for ((timestamp, liquidity) in liquidityHistory.vals()) {
      dataPoints.add({
        timestamp = timestamp;
        value = liquidity;
        context = [("type", 3.0), ("pool", 3.0)]; // Type 3 = liquidity data
      });
    };
    
    detectAnomalies(detector, Buffer.toArray(dataPoints), context)
  };
  
  // Detect front-running attempts
  public func detectFrontRunning(
    detector: AnomalyDetector,
    transactions: [(Int, Float, Float)], // (timestamp, gas_price, transaction_value)
    context: ?[(Text, Text)]
  ) : [AnomalyResult] {
    if (transactions.size() < 10) {
      return []; // Need enough transactions to detect patterns
    };
    
    // Convert to DataPoint format focused on gas price
    let gasDataPoints = Buffer.Buffer<DataPoint>(transactions.size());
    
    for ((timestamp, gasPrice, value) in transactions.vals()) {
      gasDataPoints.add({
        timestamp = timestamp;
        value = gasPrice;
        context = [
          ("type", 5.0), // Type 5 = front-running data
          ("txValue", value)
        ];
      });
    };
    
    // Use specialized detector settings for front-running
    let frontRunDetector = {
      detector with
      detectorType = #EnsembleMethod;
      thresholds = [0.7, 0.8, 0.9]; // Higher sensitivity for security issues
    };
    
    detectAnomalies(frontRunDetector, Buffer.toArray(gasDataPoints), context)
  };
  
  // Create specialized security anomaly detector
  public func createSecurityAnomalyDetector(sensitivity: Float) : AnomalyDetector {
    let config : AnomalyConfig = {
      baselinePeriod = 100;
      sensitivityLevel = sensitivity;
      minimumDeviation = 0.1; // 10% minimum deviation
      detectorType = #EnsembleMethod;
    };
    
    let detector = createAnomalyDetector(config);
    
    // Increase sensitivity for security concerns
    updateDetectorThresholds(detector, Float.min(1.0, sensitivity * 1.2))
  };
};
