/**
 * Advanced Anomaly Detection Module
 * 
 * This module provides comprehensive anomaly detection for token activity across
 * multiple chains, using various statistical and machine learning methods to
 * identify unusual behavior patterns that may indicate security issues, market
 * manipulation, or trading opportunities.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 26
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Iter "mo:base/Iter";
import List "mo:base/List";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Order "mo:base/Order";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Int "mo:base/Int";

import TokenEmbed "../token_embeddings";

module {
    // Type definitions for anomaly detection

    /// Anomaly detection types
    public type AnomalyType = {
        #priceSpike;       // Sudden large price movement
        #volumeSpike;      // Unusual trading volume
        #liquidityChange;  // Significant liquidity changes
        #walletActivity;   // Unusual wallet behavior
        #tradingPattern;   // Abnormal trading patterns
        #smartContract;    // Smart contract interaction anomalies
        #networkActivity;  // Chain-level anomalies
        #correlationBreak; // Break in historical correlations
        #fundamentalShift; // Changes in token fundamentals
        #sentimentShift;   // Major sentiment changes
    };

    /// Anomaly severity levels
    public type SeverityLevel = {
        #info;      // Informational, not necessarily actionable
        #low;       // Low severity, worth monitoring
        #medium;    // Medium severity, potential concern
        #high;      // High severity, likely requires attention
        #critical;  // Critical severity, immediate attention needed
    };

    /// Confidence in anomaly detection
    public type ConfidenceLevel = {
        #veryLow;   // < 20% confidence
        #low;       // 20-40% confidence
        #medium;    // 40-60% confidence
        #high;      // 60-80% confidence
        #veryHigh;  // 80-100% confidence
    };

    /// Status of an anomaly
    public type AnomalyStatus = {
        #active;     // Currently occurring
        #resolved;   // No longer an issue
        #monitoring; // Under observation
        #verified;   // Confirmed as valid anomaly
        #falseAlarm; // Determined to be a false positive
    };

    /// Detected anomaly record
    public type AnomalyRecord = {
        id: Text;                    // Unique identifier
        tokenId: Text;               // Affected token
        chainId: Text;               // Chain where anomaly was detected
        anomalyType: AnomalyType;    // Type of anomaly
        severity: SeverityLevel;     // Severity level
        confidence: ConfidenceLevel; // Confidence in detection
        status: AnomalyStatus;       // Current status
        detectionTime: Time.Time;    // When it was detected
        resolutionTime: ?Time.Time;  // When it was resolved (if applicable)
        metrics: [AnomalyMetric];    // Relevant metrics
        description: Text;           // Human-readable description
        relatedAnomalies: [Text];    // IDs of related anomalies
        possibleCauses: [Text];      // Possible reasons for anomaly
        recommendedActions: [Text];  // Suggested responses
    };

    /// Metric associated with an anomaly
    public type AnomalyMetric = {
        name: Text;              // Metric name
        value: Float;            // Current value
        expectedValue: Float;    // Expected normal value
        deviation: Float;        // Percentage deviation
        zScore: Float;           // Statistical significance (z-score)
        threshold: Float;        // Threshold for anomaly detection
    };

    /// Anomaly detection algorithm configuration
    public type AlgorithmConfig = {
        algorithmType: {
            #zScore;             // Z-score based detection
            #movingAverage;      // Moving average based
            #isolationForest;    // Isolation Forest algorithm
            #autoencoderML;      // Autoencoder-based ML
            #seasonalDecomp;     // Seasonal decomposition
            #changePoint;        // Change point detection
            #klDivergence;       // KL divergence from normal distribution
            #rulesBased;         // Rules-based detection
            #ensemble;           // Ensemble of multiple methods
        };
        lookbackPeriod: Nat;     // Historical data window size
        sensitivityLevel: Float; // 0.0-1.0, higher is more sensitive
        thresholds: [(Text, Float)]; // Named thresholds for this algorithm
    };

    /// Time series data for anomaly detection
    public type TimeSeries = {
        values: [Float];        // Series of values
        timestamps: [Time.Time]; // Corresponding timestamps
    };

    /// Anomaly detection result
    public type DetectionResult = {
        isAnomaly: Bool;          // Whether an anomaly was detected
        anomalyScore: Float;      // 0.0-1.0 score, higher is more anomalous
        contributingFactors: [(Text, Float)]; // Factors with contribution scores
        detectionMethod: Text;    // Algorithm that detected the anomaly
        detectionTime: Time.Time; // When detection occurred
    };

    /// Anomaly alert subscription
    public type AlertSubscription = {
        id: Text;                 // Subscription ID
        subscriber: Text;         // Subscriber identifier
        tokenFilters: ?[Text];    // Specific tokens to monitor (null = all)
        chainFilters: ?[Text];    // Specific chains to monitor (null = all)
        typeFilters: ?[AnomalyType]; // Types of anomalies to alert on
        minSeverity: SeverityLevel; // Minimum severity to trigger alert
        minConfidence: ConfidenceLevel; // Minimum confidence to trigger alert
        creationTime: Time.Time;  // When subscription was created
        lastNotified: ?Time.Time; // Last notification time
        active: Bool;             // Whether subscription is active
    };

    // Main class for anomaly detection
    public class AnomalyDetection(tokenEmbeddings: TokenEmbed.TokenEmbeddings) {
        
        // Store anomalies by token ID
        private let anomaliesByToken = HashMap.HashMap<Text, [AnomalyRecord]>(50, Text.equal, Text.hash);
        
        // Store anomalies by chain ID
        private let anomaliesByChain = HashMap.HashMap<Text, [AnomalyRecord]>(20, Text.equal, Text.hash);
        
        // Store all anomalies by ID for quick lookup
        private let anomaliesById = HashMap.HashMap<Text, AnomalyRecord>(100, Text.equal, Text.hash);
        
        // Store time series data for tokens
        private let timeSeriesData = HashMap.HashMap<Text, HashMap.HashMap<Text, TimeSeries>>(
            50, Text.equal, Text.hash
        );
        
        // Store detection algorithms
        private let algorithms = HashMap.HashMap<Text, AlgorithmConfig>(10, Text.equal, Text.hash);
        
        // Store alert subscriptions
        private let alertSubscriptions = HashMap.HashMap<Text, AlertSubscription>(50, Text.equal, Text.hash);
        
        // Initialize with default detection algorithms
        public func initialize() {
            // Z-Score algorithm
            algorithms.put("z_score", {
                algorithmType = #zScore;
                lookbackPeriod = 30; // 30 data points
                sensitivityLevel = 0.7;
                thresholds = [
                    ("price", 3.0),     // 3 std deviations for price
                    ("volume", 4.0),    // 4 std deviations for volume
                    ("liquidity", 2.5)  // 2.5 std deviations for liquidity
                ];
            });
            
            // Moving Average algorithm
            algorithms.put("moving_average", {
                algorithmType = #movingAverage;
                lookbackPeriod = 20;
                sensitivityLevel = 0.6;
                thresholds = [
                    ("deviation", 0.15), // 15% deviation from MA
                    ("persistence", 3.0)  // Must persist for 3 data points
                ];
            });
            
            // Isolation Forest algorithm
            algorithms.put("isolation_forest", {
                algorithmType = #isolationForest;
                lookbackPeriod = 100;
                sensitivityLevel = 0.8;
                thresholds = [
                    ("anomaly_score", 0.65) // Anomaly score threshold
                ];
            });
            
            // Rules-based detection
            algorithms.put("rules_based", {
                algorithmType = #rulesBased;
                lookbackPeriod = 10;
                sensitivityLevel = 0.5;
                thresholds = [
                    ("price_change", 0.2),    // 20% price change
                    ("volume_change", 5.0),   // 5x volume change
                    ("tx_count", 3.0)         // 3x transaction count
                ];
            });
            
            // Ensemble method
            algorithms.put("ensemble", {
                algorithmType = #ensemble;
                lookbackPeriod = 50;
                sensitivityLevel = 0.65;
                thresholds = [
                    ("min_votes", 2.0),      // Minimum number of algorithms that must agree
                    ("confidence", 0.7)      // Minimum confidence score
                ];
            });
        };
        
        // Add time series data for a token
        public func addTimeSeriesData(
            tokenId: Text,
            metricType: Text,
            values: [Float],
            timestamps: [Time.Time]
        ) {
            if (values.size() != timestamps.size() or values.size() == 0) {
                Debug.print("Invalid time series data: values and timestamps must have same non-zero length");
                return;
            };
            
            // Get or create the metrics map for this token
            let tokenMetrics = switch (timeSeriesData.get(tokenId)) {
                case (null) {
                    let newMap = HashMap.HashMap<Text, TimeSeries>(10, Text.equal, Text.hash);
                    timeSeriesData.put(tokenId, newMap);
                    newMap
                };
                case (?metrics) {
                    metrics
                };
            };
            
            // Add or update the time series
            tokenMetrics.put(metricType, {
                values = values;
                timestamps = timestamps;
            });
        };
        
        // Detect anomalies for a specific token
        public func detectAnomalies(tokenId: Text, chainId: Text) : [AnomalyRecord] {
            // Get time series data for this token
            let tokenData = switch (timeSeriesData.get(tokenId)) {
                case (null) { return []; }; // No data for this token
                case (?data) { data };
            };
            
            // Check if we have price data
            let priceData = switch (tokenData.get("price")) {
                case (null) { return []; }; // No price data
                case (?data) { data };
            };
            
            // Check if we have volume data
            let volumeData = switch (tokenData.get("volume")) {
                case (null) { null }; // Optional
                case (?data) { ?data };
            };
            
            // Check if we have liquidity data
            let liquidityData = switch (tokenData.get("liquidity")) {
                case (null) { null }; // Optional
                case (?data) { ?data };
            };
            
            // Results from different algorithms
            let results = Buffer.Buffer<DetectionResult>(5);
            
            // Apply each algorithm
            for ((algorithmId, config) in algorithms.entries()) {
                let result = switch (config.algorithmType) {
                    case (#zScore) {
                        detectWithZScore(priceData, volumeData, config)
                    };
                    case (#movingAverage) {
                        detectWithMovingAverage(priceData, config)
                    };
                    case (#rulesBased) {
                        detectWithRules(priceData, volumeData, liquidityData, config)
                    };
                    case (#isolationForest) {
                        // Simplified for now, would use a more complex implementation
                        detectWithZScore(priceData, volumeData, config)
                    };
                    case (_) {
                        // Default to z-score for other algorithms (simplified)
                        detectWithZScore(priceData, volumeData, config)
                    };
                };
                
                if (result.isAnomaly) {
                    results.add(result);
                };
            };
            
            // If we have anomalies, create records
            if (results.size() > 0) {
                let anomalyRecords = Buffer.Buffer<AnomalyRecord>(results.size());
                
                for (result in results.vals()) {
                    let id = tokenId # "-" # chainId # "-" # Int.toText(Time.now());
                    
                    // Determine anomaly type (simplified)
                    let anomalyType: AnomalyType = if (Text.contains(result.detectionMethod, #text "price")) {
                        #priceSpike
                    } else if (Text.contains(result.detectionMethod, #text "volume")) {
                        #volumeSpike
                    } else if (Text.contains(result.detectionMethod, #text "liquidity")) {
                        #liquidityChange
                    } else {
                        #tradingPattern
                    };
                    
                    // Determine severity based on anomaly score
                    let severity: SeverityLevel = if (result.anomalyScore > 0.9) {
                        #critical
                    } else if (result.anomalyScore > 0.8) {
                        #high
                    } else if (result.anomalyScore > 0.6) {
                        #medium
                    } else if (result.anomalyScore > 0.4) {
                        #low
                    } else {
                        #info
                    };
                    
                    // Determine confidence level
                    let confidence: ConfidenceLevel = if (result.anomalyScore > 0.9) {
                        #veryHigh
                    } else if (result.anomalyScore > 0.7) {
                        #high
                    } else if (result.anomalyScore > 0.5) {
                        #medium
                    } else if (result.anomalyScore > 0.3) {
                        #low
                    } else {
                        #veryLow
                    };
                    
                    // Create metrics
                    let metrics = Buffer.Buffer<AnomalyMetric>(result.contributingFactors.size());
                    
                    for ((name, contribution) in result.contributingFactors.vals()) {
                        // This is simplified - in a real implementation we would look up actual values
                        metrics.add({
                            name = name;
                            value = contribution * 10.0; // Placeholder
                            expectedValue = 5.0;         // Placeholder
                            deviation = contribution * 100.0;
                            zScore = contribution * 3.0; // Placeholder
                            threshold = 2.0;             // Placeholder
                        });
                    };
                    
                    // Create description
                    let description = switch (anomalyType) {
                        case (#priceSpike) {
                            "Unusual price movement detected for " # tokenId # 
                            " on " # chainId # " with anomaly score of " # 
                            Float.toText(result.anomalyScore);
                        };
                        case (#volumeSpike) {
                            "Unusual trading volume detected for " # tokenId # 
                            " on " # chainId # " with anomaly score of " # 
                            Float.toText(result.anomalyScore);
                        };
                        case (#liquidityChange) {
                            "Significant liquidity change detected for " # tokenId # 
                            " on " # chainId # " with anomaly score of " # 
                            Float.toText(result.anomalyScore);
                        };
                        case (#tradingPattern) {
                            "Abnormal trading pattern detected for " # tokenId # 
                            " on " # chainId # " with anomaly score of " # 
                            Float.toText(result.anomalyScore);
                        };
                        case (_) {
                            "Anomaly detected for " # tokenId # 
                            " on " # chainId # " with anomaly score of " # 
                            Float.toText(result.anomalyScore);
                        };
                    };
                    
                    // Create recommendations
                    let recommendations = switch (severity) {
                        case (#critical) {
                            ["Immediate attention required", "Consider halting trading", "Investigate for manipulation"];
                        };
                        case (#high) {
                            ["Monitor closely", "Prepare for volatility", "Consider reducing exposure"];
                        };
                        case (#medium) {
                            ["Monitor for further developments", "Review position sizing"];
                        };
                        case (#low) {
                            ["Keep on watch list", "No immediate action required"];
                        };
                        case (#info) {
                            ["Informational only"];
                        };
                    };
                    
                    // Create anomaly record
                    let record: AnomalyRecord = {
                        id = id;
                        tokenId = tokenId;
                        chainId = chainId;
                        anomalyType = anomalyType;
                        severity = severity;
                        confidence = confidence;
                        status = #active;
                        detectionTime = result.detectionTime;
                        resolutionTime = null;
                        metrics = Buffer.toArray(metrics);
                        description = description;
                        relatedAnomalies = [];
                        possibleCauses = ["Market movement", "News event", "Whale activity"];
                        recommendedActions = recommendations;
                    };
                    
                    // Store the record
                    anomaliesById.put(id, record);
                    anomalyRecords.add(record);
                    
                    // Add to token and chain maps
                    addAnomalyToTokenMap(tokenId, record);
                    addAnomalyToChainMap(chainId, record);
                    
                    // Process alerts for this anomaly
                    processAlertsForAnomaly(record);
                };
                
                return Buffer.toArray(anomalyRecords);
            } else {
                return [];
            };
        };
        
        // Detect anomalies across all tokens
        public func detectAnomaliesAcrossTokens() : [AnomalyRecord] {
            let allResults = Buffer.Buffer<AnomalyRecord>(20);
            
            for ((tokenId, _) in timeSeriesData.entries()) {
                // For simplicity, we'll use "default" for chainId
                // In a real implementation, we'd iterate through chains for each token
                let results = detectAnomalies(tokenId, "default");
                for (result in results.vals()) {
                    allResults.add(result);
                };
            };
            
            return Buffer.toArray(allResults);
        };
        
        // Helper function to add anomaly to token map
        private func addAnomalyToTokenMap(tokenId: Text, anomaly: AnomalyRecord) {
            switch (anomaliesByToken.get(tokenId)) {
                case (null) {
                    anomaliesByToken.put(tokenId, [anomaly]);
                };
                case (?anomalies) {
                    anomaliesByToken.put(tokenId, Array.append(anomalies, [anomaly]));
                };
            };
        };
        
        // Helper function to add anomaly to chain map
        private func addAnomalyToChainMap(chainId: Text, anomaly: AnomalyRecord) {
            switch (anomaliesByChain.get(chainId)) {
                case (null) {
                    anomaliesByChain.put(chainId, [anomaly]);
                };
                case (?anomalies) {
                    anomaliesByChain.put(chainId, Array.append(anomalies, [anomaly]));
                };
            };
        };
        
        // Process alerts for a new anomaly
        private func processAlertsForAnomaly(anomaly: AnomalyRecord) {
            for ((_, subscription) in alertSubscriptions.entries()) {
                if (subscription.active) {
                    // Check if token is included
                    let tokenMatch = switch (subscription.tokenFilters) {
                        case (null) { true }; // No filter means all tokens
                        case (?tokens) {
                            Array.find<Text>(tokens, func(t) { t == anomaly.tokenId }) != null
                        };
                    };
                    
                    if (tokenMatch) {
                        // Check if chain is included
                        let chainMatch = switch (subscription.chainFilters) {
                            case (null) { true }; // No filter means all chains
                            case (?chains) {
                                Array.find<Text>(chains, func(c) { c == anomaly.chainId }) != null
                            };
                        };
                        
                        if (chainMatch) {
                            // Check if anomaly type is included
                            let typeMatch = switch (subscription.typeFilters) {
                                case (null) { true }; // No filter means all types
                                case (?types) {
                                    Array.find<AnomalyType>(types, func(t) { 
                                        // Compare types
                                        switch (t, anomaly.anomalyType) {
                                            case (#priceSpike, #priceSpike) { true };
                                            case (#volumeSpike, #volumeSpike) { true };
                                            case (#liquidityChange, #liquidityChange) { true };
                                            case (#walletActivity, #walletActivity) { true };
                                            case (#tradingPattern, #tradingPattern) { true };
                                            case (#smartContract, #smartContract) { true };
                                            case (#networkActivity, #networkActivity) { true };
                                            case (#correlationBreak, #correlationBreak) { true };
                                            case (#fundamentalShift, #fundamentalShift) { true };
                                            case (#sentimentShift, #sentimentShift) { true };
                                            case (_, _) { false };
                                        }
                                    }) != null
                                };
                            };
                            
                            if (typeMatch) {
                                // Check severity level (subscription.minSeverity <= anomaly.severity)
                                let severityMatch = switch (subscription.minSeverity, anomaly.severity) {
                                    case (#info, _) { true }; // info matches everything
                                    case (#low, #info) { false };
                                    case (#low, _) { true };
                                    case (#medium, #info) { false };
                                    case (#medium, #low) { false };
                                    case (#medium, _) { true };
                                    case (#high, #critical) { true };
                                    case (#high, #high) { true };
                                    case (#high, _) { false };
                                    case (#critical, #critical) { true };
                                    case (#critical, _) { false };
                                };
                                
                                if (severityMatch) {
                                    // Check confidence level (subscription.minConfidence <= anomaly.confidence)
                                    let confidenceMatch = switch (subscription.minConfidence, anomaly.confidence) {
                                        case (#veryLow, _) { true }; // veryLow matches everything
                                        case (#low, #veryLow) { false };
                                        case (#low, _) { true };
                                        case (#medium, #veryLow) { false };
                                        case (#medium, #low) { false };
                                        case (#medium, _) { true };
                                        case (#high, #veryHigh) { true };
                                        case (#high, #high) { true };
                                        case (#high, _) { false };
                                        case (#veryHigh, #veryHigh) { true };
                                        case (#veryHigh, _) { false };
                                    };
                                    
                                    if (confidenceMatch) {
                                        // If we get here, the subscription matches and we should trigger an alert
                                        // In a real implementation, this would send a notification
                                        Debug.print("Alert triggered for subscription " # subscription.id # 
                                            " for anomaly " # anomaly.id);
                                        
                                        // Update last notified time
                                        alertSubscriptions.put(subscription.id, {
                                            id = subscription.id;
                                            subscriber = subscription.subscriber;
                                            tokenFilters = subscription.tokenFilters;
                                            chainFilters = subscription.chainFilters;
                                            typeFilters = subscription.typeFilters;
                                            minSeverity = subscription.minSeverity;
                                            minConfidence = subscription.minConfidence;
                                            creationTime = subscription.creationTime;
                                            lastNotified = ?Time.now();
                                            active = subscription.active;
                                        });
                                    };
                                };
                            };
                        };
                    };
                };
            };
        };
        
        // Create an alert subscription
        public func createAlertSubscription(
            subscriber: Text,
            tokenFilters: ?[Text],
            chainFilters: ?[Text],
            typeFilters: ?[AnomalyType],
            minSeverity: SeverityLevel,
            minConfidence: ConfidenceLevel
        ) : Text {
            let id = subscriber # "-" # Int.toText(Time.now());
            
            let subscription: AlertSubscription = {
                id = id;
                subscriber = subscriber;
                tokenFilters = tokenFilters;
                chainFilters = chainFilters;
                typeFilters = typeFilters;
                minSeverity = minSeverity;
                minConfidence = minConfidence;
                creationTime = Time.now();
                lastNotified = null;
                active = true;
            };
            
            alertSubscriptions.put(id, subscription);
            return id;
        };
        
        // Update anomaly status
        public func updateAnomalyStatus(
            anomalyId: Text,
            newStatus: AnomalyStatus
        ) : Bool {
            switch (anomaliesById.get(anomalyId)) {
                case (null) { 
                    return false; 
                };
                case (?anomaly) {
                    let updatedAnomaly: AnomalyRecord = {
                        id = anomaly.id;
                        tokenId = anomaly.tokenId;
                        chainId = anomaly.chainId;
                        anomalyType = anomaly.anomalyType;
                        severity = anomaly.severity;
                        confidence = anomaly.confidence;
                        status = newStatus;
                        detectionTime = anomaly.detectionTime;
                        resolutionTime = if (newStatus == #resolved) {
                            ?Time.now()
                        } else {
                            anomaly.resolutionTime
                        };
                        metrics = anomaly.metrics;
                        description = anomaly.description;
                        relatedAnomalies = anomaly.relatedAnomalies;
                        possibleCauses = anomaly.possibleCauses;
                        recommendedActions = anomaly.recommendedActions;
                    };
                    
                    anomaliesById.put(anomalyId, updatedAnomaly);
                    return true;
                };
            };
        };
        
        // Get all anomalies for a token
        public func getAnomaliesForToken(tokenId: Text) : [AnomalyRecord] {
            switch (anomaliesByToken.get(tokenId)) {
                case (null) { [] };
                case (?anomalies) { anomalies };
            };
        };
        
        // Get all anomalies for a chain
        public func getAnomaliesForChain(chainId: Text) : [AnomalyRecord] {
            switch (anomaliesByChain.get(chainId)) {
                case (null) { [] };
                case (?anomalies) { anomalies };
            };
        };
        
        // Get an anomaly by ID
        public func getAnomaly(id: Text) : ?AnomalyRecord {
            anomaliesById.get(id);
        };
        
        // Get all active anomalies
        public func getActiveAnomalies() : [AnomalyRecord] {
            let active = Buffer.Buffer<AnomalyRecord>(20);
            
            for ((_, anomaly) in anomaliesById.entries()) {
                if (anomaly.status == #active) {
                    active.add(anomaly);
                };
            };
            
            return Buffer.toArray(active);
        };
        
        // Find correlated anomalies
        public func findCorrelatedAnomalies(anomalyId: Text) : [AnomalyRecord] {
            switch (anomaliesById.get(anomalyId)) {
                case (null) { return []; };
                case (?anomaly) {
                    let tokenId = anomaly.tokenId;
                    let detectionTime = anomaly.detectionTime;
                    
                    // Find anomalies in same time window (within 1 hour)
                    let timeWindow: Int = 3600_000_000_000; // 1 hour in nanoseconds
                    let minTime = detectionTime - timeWindow;
                    let maxTime = detectionTime + timeWindow;
                    
                    let correlated = Buffer.Buffer<AnomalyRecord>(10);
                    
                    // First check explicitly linked related anomalies
                    for (relatedId in anomaly.relatedAnomalies.vals()) {
                        switch (anomaliesById.get(relatedId)) {
                            case (null) { };
                            case (?related) {
                                if (related.id != anomalyId) { // Don't include self
                                    correlated.add(related);
                                };
                            };
                        };
                    };
                    
                    // Then check for other anomalies in the time window
                    for ((_, otherAnomaly) in anomaliesById.entries()) {
                        if (otherAnomaly.id != anomalyId and 
                            otherAnomaly.detectionTime >= minTime and 
                            otherAnomaly.detectionTime <= maxTime) {
                            
                            // If it's the same token or anomaly type, it might be correlated
                            if (otherAnomaly.tokenId == tokenId or 
                                otherAnomaly.anomalyType == anomaly.anomalyType) {
                                
                                // Check if we already added it
                                let exists = Array.find<AnomalyRecord>(
                                    Buffer.toArray(correlated),
                                    func(a) { a.id == otherAnomaly.id }
                                ) != null;
                                
                                if (not exists) {
                                    correlated.add(otherAnomaly);
                                };
                            };
                        };
                    };
                    
                    return Buffer.toArray(correlated);
                };
            };
        };
        
        // Get similar tokens with anomalies
        public func getSimilarTokensWithAnomalies(
            tokenId: Text,
            maxResults: Nat
        ) : [(Text, [AnomalyRecord])] {
            // Get embedding for the target token and find similar tokens
            // For now, return empty array as we need proper token embedding integration
            let results = Buffer.Buffer<(Text, [AnomalyRecord])>(0);
            
            // TODO: Implement proper token similarity search when embedding system is ready
            // This would require getting the token's embedding vector and comparing with others
            
            // For now, just get anomalies for the original token
            let anomalies = getAnomaliesForToken(tokenId);
            if (anomalies.size() > 0) {
                results.add((tokenId, anomalies));
            };
            
            return Buffer.toArray(results);
        };
        
        // Z-Score anomaly detection algorithm
        private func detectWithZScore(
            priceData: TimeSeries,
            volumeData: ?TimeSeries,
            config: AlgorithmConfig
        ) : DetectionResult {
            if (priceData.values.size() == 0) {
                return {
                    isAnomaly = false;
                    anomalyScore = 0.0;
                    contributingFactors = [];
                    detectionMethod = "z_score";
                    detectionTime = Time.now();
                };
            };
            
            // Get the lookback period
            let lookbackPeriod = Nat.min(config.lookbackPeriod, priceData.values.size() - 1);
            
            // Get most recent price and historical data
            let currentPrice = priceData.values[priceData.values.size() - 1];
            let historicalPrices = Array.tabulate<Float>(
                lookbackPeriod,
                func(i) {
                    priceData.values[priceData.values.size() - 2 - i]
                }
            );
            
            // Calculate mean and standard deviation
            let sum = Array.foldLeft<Float, Float>(
                historicalPrices,
                0.0,
                func(acc, price) { acc + price }
            );
            let mean = sum / Float.fromInt(historicalPrices.size());
            
            let sumOfSquaredDiffs = Array.foldLeft<Float, Float>(
                historicalPrices,
                0.0,
                func(acc, price) { acc + (price - mean) * (price - mean) }
            );
            let stdDev = Float.sqrt(sumOfSquaredDiffs / Float.fromInt(historicalPrices.size()));
            
            // Calculate z-score
            let zScore = if (stdDev > 0.0) {
                Float.abs(currentPrice - mean) / stdDev
            } else {
                0.0
            };
            
            // Get threshold for price
            let priceThreshold = switch (Array.find<(Text, Float)>(
                config.thresholds,
                func(t) { t.0 == "price" }
            )) {
                case (null) { 3.0 }; // Default
                case (?(_, threshold)) { threshold };
            };
            
            // Check if price is anomalous
            let isPriceAnomaly = zScore > priceThreshold;
            
            // Check volume if available
            let isVolumeAnomaly = switch (volumeData) {
                case (null) { false };
                case (?data) {
                    if (data.values.size() == 0) {
                        false
                    } else {
                        // Similar calculation for volume
                        let currentVolume = data.values[data.values.size() - 1];
                        let historicalVolumes = Array.tabulate<Float>(
                            Nat.min(lookbackPeriod, data.values.size() - 1),
                            func(i) {
                                data.values[data.values.size() - 2 - i]
                            }
                        );
                        
                        let volSum = Array.foldLeft<Float, Float>(
                            historicalVolumes,
                            0.0,
                            func(acc, vol) { acc + vol }
                        );
                        let volMean = volSum / Float.fromInt(historicalVolumes.size());
                        
                        let volSumOfSquaredDiffs = Array.foldLeft<Float, Float>(
                            historicalVolumes,
                            0.0,
                            func(acc, vol) { acc + (vol - volMean) * (vol - volMean) }
                        );
                        let volStdDev = Float.sqrt(volSumOfSquaredDiffs / Float.fromInt(historicalVolumes.size()));
                        
                        let volZScore = if (volStdDev > 0.0) {
                            Float.abs(currentVolume - volMean) / volStdDev
                        } else {
                            0.0
                        };
                        
                        // Get threshold for volume
                        let volumeThreshold = switch (Array.find<(Text, Float)>(
                            config.thresholds,
                            func(t) { t.0 == "volume" }
                        )) {
                            case (null) { 4.0 }; // Default
                            case (?(_, threshold)) { threshold };
                        };
                        
                        volZScore > volumeThreshold
                    }
                };
            };
            
            // Combine results
            let isAnomaly = isPriceAnomaly or isVolumeAnomaly;
            
            // Calculate anomaly score (0.0-1.0)
            let anomalyScore = if (isAnomaly) {
                let priceScore = if (isPriceAnomaly) {
                    Float.min(1.0, zScore / (priceThreshold * 2.0))
                } else {
                    0.0
                };
                
                let volumeScore = if (isVolumeAnomaly) {
                    0.8 // Placeholder - would use actual calculation
                } else {
                    0.0
                };
                
                Float.max(priceScore, volumeScore) * config.sensitivityLevel
            } else {
                0.0
            };
            
            // Contributing factors
            let factors = Buffer.Buffer<(Text, Float)>(2);
            
            if (isPriceAnomaly) {
                factors.add(("price", zScore / priceThreshold));
            };
            
            if (isVolumeAnomaly) {
                factors.add(("volume", 0.8)); // Placeholder value
            };
            
            return {
                isAnomaly = isAnomaly;
                anomalyScore = anomalyScore;
                contributingFactors = Buffer.toArray(factors);
                detectionMethod = "z_score";
                detectionTime = Time.now();
            };
        };
        
        // Moving average anomaly detection
        private func detectWithMovingAverage(
            priceData: TimeSeries,
            config: AlgorithmConfig
        ) : DetectionResult {
            if (priceData.values.size() < config.lookbackPeriod + 1) {
                return {
                    isAnomaly = false;
                    anomalyScore = 0.0;
                    contributingFactors = [];
                    detectionMethod = "moving_average";
                    detectionTime = Time.now();
                };
            };
            
            // Calculate moving average
            let lookbackPeriod = config.lookbackPeriod;
            
            let currentPrice = priceData.values[priceData.values.size() - 1];
            
            // Calculate MA over the lookback period
            var maSum: Float = 0.0;
            for (i in Iter.range(0, lookbackPeriod - 1)) {
                let idx = priceData.values.size() - 2 - i;
                if (idx >= 0 and idx < priceData.values.size()) {
                    maSum += priceData.values[idx];
                };
            };
            
            let movingAverage = maSum / Float.fromInt(lookbackPeriod);
            
            // Calculate percentage deviation
            let deviation = Float.abs(currentPrice - movingAverage) / movingAverage;
            
            // Get threshold
            let deviationThreshold = switch (Array.find<(Text, Float)>(
                config.thresholds,
                func(t) { t.0 == "deviation" }
            )) {
                case (null) { 0.15 }; // Default 15%
                case (?(_, threshold)) { threshold };
            };
            
            let isAnomaly = deviation > deviationThreshold;
            
            // Calculate anomaly score
            let anomalyScore = if (isAnomaly) {
                Float.min(1.0, deviation / (deviationThreshold * 2.0)) * config.sensitivityLevel
            } else {
                0.0
            };
            
            return {
                isAnomaly = isAnomaly;
                anomalyScore = anomalyScore;
                contributingFactors = [("price_deviation", deviation)];
                detectionMethod = "moving_average";
                detectionTime = Time.now();
            };
        };
        
        // Rule-based anomaly detection
        private func detectWithRules(
            priceData: TimeSeries,
            volumeData: ?TimeSeries,
            liquidityData: ?TimeSeries,
            config: AlgorithmConfig
        ) : DetectionResult {
            if (priceData.values.size() < 2) {
                return {
                    isAnomaly = false;
                    anomalyScore = 0.0;
                    contributingFactors = [];
                    detectionMethod = "rules_based";
                    detectionTime = Time.now();
                };
            };
            
            // Get current and previous values
            let currentPrice = priceData.values[priceData.values.size() - 1];
            let previousPrice = priceData.values[priceData.values.size() - 2];
            
            // Calculate price change
            let priceChange = Float.abs(currentPrice - previousPrice) / previousPrice;
            
            // Get price change threshold
            let priceChangeThreshold = switch (Array.find<(Text, Float)>(
                config.thresholds,
                func(t) { t.0 == "price_change" }
            )) {
                case (null) { 0.2 }; // Default 20%
                case (?(_, threshold)) { threshold };
            };
            
            let isPriceAnomaly = priceChange > priceChangeThreshold;
            
            // Check volume if available
            let isVolumeAnomaly = switch (volumeData) {
                case (null) { false };
                case (?data) {
                    if (data.values.size() < 2) {
                        false
                    } else {
                        let currentVolume = data.values[data.values.size() - 1];
                        let previousVolume = data.values[data.values.size() - 2];
                        
                        let volumeChange = if (previousVolume > 0.0) {
                            currentVolume / previousVolume
                        } else {
                            0.0
                        };
                        
                        // Get volume change threshold
                        let volumeChangeThreshold = switch (Array.find<(Text, Float)>(
                            config.thresholds,
                            func(t) { t.0 == "volume_change" }
                        )) {
                            case (null) { 5.0 }; // Default 5x
                            case (?(_, threshold)) { threshold };
                        };
                        
                        volumeChange > volumeChangeThreshold
                    }
                };
            };
            
            // Check liquidity if available (simplified)
            let isLiquidityAnomaly = switch (liquidityData) {
                case (null) { false };
                case (?data) {
                    if (data.values.size() < 2) {
                        false
                    } else {
                        // Simplified check
                        let currentLiquidity = data.values[data.values.size() - 1];
                        let previousLiquidity = data.values[data.values.size() - 2];
                        
                        let liquidityChange = if (previousLiquidity > 0.0) {
                            Float.abs(currentLiquidity - previousLiquidity) / previousLiquidity
                        } else {
                            0.0
                        };
                        
                        liquidityChange > 0.3 // 30% change in liquidity
                    }
                };
            };
            
            // Combine results
            let isAnomaly = isPriceAnomaly or isVolumeAnomaly or isLiquidityAnomaly;
            
            // Calculate anomaly score
            let anomalyScore = if (isAnomaly) {
                let priceScore = if (isPriceAnomaly) {
                    Float.min(1.0, priceChange / priceChangeThreshold)
                } else {
                    0.0
                };
                
                let volumeScore = if (isVolumeAnomaly) {
                    0.8 // Placeholder
                } else {
                    0.0
                };
                
                let liquidityScore = if (isLiquidityAnomaly) {
                    0.7 // Placeholder
                } else {
                    0.0
                };
                
                Float.max(priceScore, Float.max(volumeScore, liquidityScore)) * config.sensitivityLevel
            } else {
                0.0
            };
            
            // Contributing factors
            let factors = Buffer.Buffer<(Text, Float)>(3);
            
            if (isPriceAnomaly) {
                factors.add(("price_change", priceChange));
            };
            
            if (isVolumeAnomaly) {
                factors.add(("volume_change", 0.8)); // Placeholder
            };
            
            if (isLiquidityAnomaly) {
                factors.add(("liquidity_change", 0.7)); // Placeholder
            };
            
            return {
                isAnomaly = isAnomaly;
                anomalyScore = anomalyScore;
                contributingFactors = Buffer.toArray(factors);
                detectionMethod = "rules_based";
                detectionTime = Time.now();
            };
        };
    };
};
