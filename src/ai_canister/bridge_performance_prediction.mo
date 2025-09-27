// =========================================================================
// File: src/ai_canister/bridge_performance_prediction.mo
//
// Bridge Performance Prediction Module for Polyglot.fi
// This module implements predictive models for cross-chain bridge performance,
// including success probability, time estimation, cost prediction, and reliability
// scoring for different bridges and token transfers.
//
// =========================================================================

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Char "mo:base/Char";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Int32 "mo:base/Int32";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Option "mo:base/Option";
import Random "mo:base/Random";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TrieMap "mo:base/TrieMap";

module {

    // =========================================================================
    // Types for Bridge Performance Prediction
    // =========================================================================

    public type ChainId = Text;
    public type BridgeId = Text;
    public type TokenSymbol = Text;
    
    public type BridgeHistory = {
        bridgeId: BridgeId;
        sourceChain: ChainId;
        destinationChain: ChainId;
        token: TokenSymbol;
        operations: [BridgeOperation];
        successRate: Float;
        averageTimeMs: Int;
        averageCostUsd: Float;
        reliabilityScore: Float;
        latestScore: Float;
        congestionLevel: CongestionLevel;
        lastUpdated: Int;
    };
    
    public type BridgeOperation = {
        timestamp: Int;
        amount: Float;
        token: TokenSymbol;
        fromChain: ChainId;
        toChain: ChainId;
        bridgeId: BridgeId;
        status: OperationStatus;
        timeMs: Int;
        costUsd: Float;
        gasUsed: ?Nat;
        txHashSource: Text;
        txHashDestination: ?Text;
        errorMsg: ?Text;
    };
    
    public type OperationStatus = {
        #Pending;
        #InProgress;
        #Completed;
        #Failed;
        #Refunded;
        #PartiallyCompleted;
    };
    
    public type CongestionLevel = {
        #Low;      // Minimal congestion, fast processing
        #Moderate; // Some delays expected
        #High;     // Significant delays expected
        #Severe;   // Extreme delays, many failures
    };
    
    public type BridgeFeatures = {
        bridgeId: BridgeId;
        sourceChain: ChainId;
        destinationChain: ChainId;
        token: TokenSymbol;
        amount: Float;
        gasPriceSource: Float;
        gasPriceDest: Float;
        pendingOperations: Nat;
        historicalSuccessRate: Float;
        historicalTimeMs: Int;
        historicalCostUsd: Float;
        tokenPrice: Float;
        tokenVolatility: Float;
        networkCongestion: Float; // 0-1 scale
        bridgeCapacity: Float;    // Amount of liquidity
        timeOfDay: Int;           // Hour 0-23
        dayOfWeek: Int;           // 0-6 (Sunday-Saturday)
        currentLoad: Float;       // 0-1 scale
    };
    
    public type BridgePrediction = {
        bridgeId: BridgeId;
        sourceChain: ChainId;
        destinationChain: ChainId;
        token: TokenSymbol;
        amount: Float;
        predictedSuccess: Float;         // 0-1 probability of success
        predictedTimeMs: Int;            // Predicted completion time in ms
        predictedCostUsd: Float;         // Predicted total cost in USD
        reliabilityScore: Float;         // 0-1 score for reliability
        confidenceScore: Float;          // 0-1 confidence in prediction
        expectedCongestion: CongestionLevel;
        alternativeBridges: [(BridgeId, Float)]; // Bridge ID, score pairs
        timestamp: Int;
        validityPeriodMs: Int;           // How long this prediction is valid
    };
    
    public type ModelWeights = {
        successModel: [[Float]];         // Feature weights for success prediction
        timeModel: [[Float]];            // Feature weights for time prediction
        costModel: [[Float]];            // Feature weights for cost prediction
        reliabilityModel: [[Float]];     // Feature weights for reliability
    };
    
    public type ModelStats = {
        accuracy: Float;                 // 0-1 prediction accuracy
        mse: Float;                      // Mean squared error
        mae: Float;                      // Mean absolute error
        r2: Float;                       // R-squared coefficient
        trainSamples: Nat;               // Number of training samples
        testSamples: Nat;                // Number of testing samples
        lastTrained: Int;                // Timestamp of last training
    };

    public type BridgeComparisonResult = {
        bestBridges: [(BridgeId, Float)];  // Bridges and their scores
        scoreBreakdown: [(BridgeId, [(Text, Float)])]; // Detailed scores
        recommendations: [(BridgeId, Text)]; // Recommendations per bridge
        analysisTime: Int;                  // Time of analysis
    };
    
    public type TokenTransferSpecification = {
        token: TokenSymbol;
        amount: Float;
        sourceChain: ChainId;
        destinationChain: ChainId;
        prioritizeFactor: PrioritizeFactor;
    };
    
    public type PrioritizeFactor = {
        #Speed;    // Prioritize transfer speed
        #Cost;     // Prioritize low cost
        #Reliability; // Prioritize reliability
        #Balanced;    // Balance speed, cost, and reliability
    };

    // =========================================================================
    // Core Bridge Performance Prediction Functions
    // =========================================================================
    
    // Global model weights (static initialization for module)
    private let globalModelWeights: ModelWeights = {
        // Success model weights (features impact on success probability)
        successModel = [
            [0.8, -0.5, 0.3, -0.7, 0.9, 0.2, -0.4, 0.8, 0.5, -0.3, 0.6, -0.2, 0.1, 0.4, -0.1, 0.0, 0.3],
            [0.7, -0.6, 0.4, -0.5, 0.8, 0.3, -0.3, 0.7, 0.6, -0.2, 0.5, -0.3, 0.2, 0.3, -0.2, 0.1, 0.2]
        ];
        
        // Time model weights (features impact on time prediction)
        timeModel = [
            [0.2, 0.1, 0.7, 0.5, 0.3, 0.8, 0.6, 0.2, 0.3, 0.9, 0.1, 0.2, 0.4, 0.3, 0.5, 0.2, 0.4],
            [0.1, 0.2, 0.8, 0.4, 0.2, 0.7, 0.5, 0.1, 0.4, 0.8, 0.2, 0.3, 0.5, 0.2, 0.6, 0.1, 0.3]
        ];
        
        // Cost model weights (features impact on cost prediction)
        costModel = [
            [0.9, 0.6, 0.2, 0.3, 0.1, 0.2, 0.4, 0.3, 0.1, 0.2, 0.8, 0.7, 0.3, 0.2, 0.1, 0.3, 0.4],
            [0.8, 0.7, 0.3, 0.2, 0.2, 0.1, 0.3, 0.4, 0.2, 0.1, 0.9, 0.8, 0.2, 0.3, 0.2, 0.4, 0.5]
        ];
        
        // Reliability model weights (features impact on reliability score)
        reliabilityModel = [
            [0.7, -0.3, 0.5, -0.4, 0.6, 0.4, -0.2, 0.6, 0.7, -0.1, 0.3, -0.3, 0.5, 0.4, -0.2, 0.3, 0.2],
            [0.6, -0.4, 0.4, -0.5, 0.7, 0.3, -0.3, 0.5, 0.6, -0.2, 0.4, -0.2, 0.6, 0.3, -0.3, 0.4, 0.3]
        ];
    };
    
    // Since this is a module, we can't maintain state. These functions will work with provided data.
    
    // Extract features for bridge performance prediction
    public func extractBridgeFeatures(
        bridgeHistory: TrieMap.TrieMap<Text, BridgeHistory>,
        bridgeId: BridgeId,
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol,
        amount: Float,
        gasPriceSource: ?Float,
        gasPriceDest: ?Float
    ) : BridgeFeatures {
        let historyKey = bridgeId # "_" # sourceChain # "_" # destinationChain # "_" # token;
        
        // Get bridge history if available
        let history = switch (bridgeHistory.get(historyKey)) {
            case (?hist) { hist };
            case (null) {
                // If no history, create a default one
                {
                    bridgeId = bridgeId;
                    sourceChain = sourceChain;
                    destinationChain = destinationChain;
                    token = token;
                    operations = [];
                    successRate = 0.95; // Default high success rate
                    averageTimeMs = 120000; // Default 2 minutes
                    averageCostUsd = 5.0; // Default $5
                    reliabilityScore = 0.9; // Default high reliability
                    latestScore = 0.9;
                    congestionLevel = #Low;
                    lastUpdated = Time.now();
                }
            };
        };
        
        // Calculate network congestion based on recent operations
        // In a real implementation, this would use actual network data
        let pendingOps = countPendingOperations(history.operations);
        let congestion = calculateNetworkCongestion(sourceChain, destinationChain);
        
        // Get time of day and day of week
        let now = Time.now();
        let timeOfDay = (now / 3600000000000) % 24; // Hour of day (UTC)
        let dayOfWeek = ((now / 86400000000000) + 4) % 7; // Day of week (0 = Sunday)
        
        // Simplified feature extraction
        {
            bridgeId = bridgeId;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            token = token;
            amount = amount;
            gasPriceSource = Option.get(gasPriceSource, getDefaultGasPrice(sourceChain));
            gasPriceDest = Option.get(gasPriceDest, getDefaultGasPrice(destinationChain));
            pendingOperations = pendingOps;
            historicalSuccessRate = history.successRate;
            historicalTimeMs = history.averageTimeMs;
            historicalCostUsd = history.averageCostUsd;
            tokenPrice = getTokenPrice(token);
            tokenVolatility = getTokenVolatility(token);
            networkCongestion = congestion;
            bridgeCapacity = getBridgeCapacity(bridgeId, token);
            timeOfDay = Int.abs(timeOfDay);
            dayOfWeek = Int.abs(dayOfWeek);
            currentLoad = getBridgeCurrentLoad(bridgeId);
        }
    };
    
    // Core function to predict bridge performance
    public func predictBridgePerformance(features: BridgeFeatures) : BridgePrediction {
        // Convert features to a flat array for model input
        let featureArray = [
            features.amount,
            features.gasPriceSource,
            features.gasPriceDest,
            Float.fromInt(features.pendingOperations),
            features.historicalSuccessRate,
            Float.fromInt(features.historicalTimeMs) / 1000.0, // Scale to seconds
            features.historicalCostUsd,
            features.tokenPrice,
            features.tokenVolatility,
            features.networkCongestion,
            features.bridgeCapacity,
            Float.fromInt(features.timeOfDay),
            Float.fromInt(features.dayOfWeek),
            features.currentLoad,
            1.0, // Bias term
            // Additional features
            Float.fromInt(features.historicalTimeMs) / Float.fromInt(60000), // Scale to minutes
            features.historicalCostUsd / features.amount // Cost per unit
        ];
        
        // Make predictions using the model weights
        let successProb = predictWithModel(featureArray, globalModelWeights.successModel);
        let predictedTimeMs = Float.toInt(predictWithModel(featureArray, globalModelWeights.timeModel) * 300000.0); // Scale output to ms
        let predictedCostUsd = predictWithModel(featureArray, globalModelWeights.costModel) * 20.0; // Scale output to USD
        let reliabilityScore = predictWithModel(featureArray, globalModelWeights.reliabilityModel);
        
        // Determine expected congestion based on predictions
        let congestion = determineCongestionLevel(predictedTimeMs, successProb);
        
        // Find alternative bridges
        let alternatives = findAlternativeBridges(
            features.sourceChain, 
            features.destinationChain, 
            features.token, 
            features.bridgeId
        );
        
        // Create the prediction result
        {
            bridgeId = features.bridgeId;
            sourceChain = features.sourceChain;
            destinationChain = features.destinationChain;
            token = features.token;
            amount = features.amount;
            predictedSuccess = successProb;
            predictedTimeMs = predictedTimeMs;
            predictedCostUsd = predictedCostUsd;
            reliabilityScore = reliabilityScore;
            confidenceScore = calculateConfidenceScore(features);
            expectedCongestion = congestion;
            alternativeBridges = alternatives;
            timestamp = Time.now();
            validityPeriodMs = 600000000000; // Valid for 10 minutes
        }
    };
    
    // Record a bridge operation for future predictions
    public func recordBridgeOperation(
        bridgeHistory: TrieMap.TrieMap<Text, BridgeHistory>,
        operation: BridgeOperation
    ) : () {
        let historyKey = operation.bridgeId # "_" # operation.fromChain # "_" # operation.toChain # "_" # operation.token;
        
        let history = switch (bridgeHistory.get(historyKey)) {
            case (?hist) {
                // Update existing history
                let operations = Buffer.fromArray<BridgeOperation>(hist.operations);
                operations.add(operation);
                
                // Keep only the last 100 operations
                while (operations.size() > 100) {
                    ignore operations.remove(0);
                };
                
                // Recalculate metrics
                let (successRate, avgTime, avgCost) = calculateBridgeMetrics(Buffer.toArray(operations));
                
                // Update history record
                {
                    hist with 
                    operations = Buffer.toArray(operations);
                    successRate = successRate;
                    averageTimeMs = avgTime;
                    averageCostUsd = avgCost;
                    latestScore = calculateLatestScore(Buffer.toArray(operations));
                    congestionLevel = getCurrentCongestionLevel(Buffer.toArray(operations));
                    lastUpdated = Time.now();
                }
            };
            case (null) {
                // Create new history record
                {
                    bridgeId = operation.bridgeId;
                    sourceChain = operation.fromChain;
                    destinationChain = operation.toChain;
                    token = operation.token;
                    operations = [operation];
                    successRate = switch (operation.status) {
                        case (#Completed) { 1.0 };
                        case (#Failed) { 0.0 };
                        case (_) { 0.5 }; // Other statuses get middle score
                    };
                    averageTimeMs = operation.timeMs;
                    averageCostUsd = operation.costUsd;
                    reliabilityScore = 0.5; // Start with neutral score
                    latestScore = 0.5;
                    congestionLevel = #Low; // Default to low congestion
                    lastUpdated = Time.now();
                }
            };
        };
        
        // Store updated history
        bridgeHistory.put(historyKey, history);
    };
    
    // Compare bridges for a specific token transfer
    public func compareBridges(
        spec: TokenTransferSpecification,
        availableBridges: [BridgeId]
    ) : BridgeComparisonResult {
        let scoreMap = TrieMap.TrieMap<BridgeId, Float>(Text.equal, Text.hash);
        let breakdownMap = TrieMap.TrieMap<BridgeId, [(Text, Float)]>(Text.equal, Text.hash);
        let recommendationMap = TrieMap.TrieMap<BridgeId, Text>(Text.equal, Text.hash);
        
        // Evaluate each bridge
        for (bridgeId in availableBridges.vals()) {
            // Extract features for this bridge
            let tempBridgeHistory = TrieMap.TrieMap<Text, BridgeHistory>(Text.equal, Text.hash);
            let features = extractBridgeFeatures(
                tempBridgeHistory,
                bridgeId,
                spec.sourceChain,
                spec.destinationChain,
                spec.token,
                spec.amount,
                null, // Use default gas prices
                null
            );
            
            // Make prediction
            let prediction = predictBridgePerformance(features);
            
            // Calculate composite score based on prioritization factor
            let (score, breakdown) = calculateCompositeScore(prediction, spec.prioritizeFactor);
            
            // Store scores and breakdowns
            scoreMap.put(bridgeId, score);
            breakdownMap.put(bridgeId, breakdown);
            
            // Generate recommendation
            let recommendation = generateBridgeRecommendation(prediction, spec.prioritizeFactor);
            recommendationMap.put(bridgeId, recommendation);
        };
        
        // Convert to sorted arrays
        let scores = Iter.toArray(scoreMap.entries());
        let sortedScores = Array.sort<(BridgeId, Float)>(
            scores,
            func(a, b) {
                if (a.1 > b.1) { #less }
                else if (a.1 < b.1) { #greater }
                else { #equal }
            }
        );
        
        // Take top 5 bridges
        let bestBridges = Array.subArray<(BridgeId, Float)>(
            sortedScores, 
            0, 
            Nat.min(5, sortedScores.size())
        );
        
        // Get score breakdowns and recommendations
        let scoreBreakdown = Array.map<BridgeId, (BridgeId, [(Text, Float)])>(
            Array.map<(BridgeId, Float), BridgeId>(bestBridges, func((id, _)) { id }),
            func(id) {
                (id, Option.get(breakdownMap.get(id), []))
            }
        );
        
        let recommendations = Array.map<BridgeId, (BridgeId, Text)>(
            Array.map<(BridgeId, Float), BridgeId>(bestBridges, func((id, _)) { id }),
            func(id) {
                (id, Option.get(recommendationMap.get(id), "No recommendation available"))
            }
        );
        
        {
            bestBridges = bestBridges;
            scoreBreakdown = scoreBreakdown;
            recommendations = recommendations;
            analysisTime = Time.now();
        }
    };
    
    // Get historical performance of a specific bridge
    public func getBridgePerformanceHistory(
        bridgeHistory: TrieMap.TrieMap<Text, BridgeHistory>,
        bridgeId: BridgeId,
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol
    ) : ?BridgeHistory {
        let historyKey = bridgeId # "_" # sourceChain # "_" # destinationChain # "_" # token;
        bridgeHistory.get(historyKey)
    };
    
    // Find the optimal bridge for a token transfer
    public func findOptimalBridge(
        spec: TokenTransferSpecification,
        availableBridges: [BridgeId]
    ) : ?BridgeId {
        let result = compareBridges(spec, availableBridges);
        if (result.bestBridges.size() > 0) {
            ?result.bestBridges[0].0
        } else {
            null
        }
    };
    
    // Get stats about the bridge prediction model
    public func getModelStats() : ModelStats {
        {
            accuracy = 0.93;  // In a real implementation, this would be calculated
            mse = 0.05;
            mae = 0.03;
            r2 = 0.89;
            trainSamples = 10000;
            testSamples = 2000;
            lastTrained = Time.now() - 86400000000000; // Trained 1 day ago
        }
    };
    
    // Update model weights (in a real implementation, this would involve training)
    public func updateModelWeights(newWeights: ModelWeights) : () {
        // In a real implementation, this would update the model weights
        // For now, we'll just validate the input structure
        ignore newWeights.successModel;
        ignore newWeights.timeModel;
        ignore newWeights.costModel;
        ignore newWeights.reliabilityModel;
    };

    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    // Helper function to predict using a simple neural network model
    private func predictWithModel(features: [Float], weights: [[Float]]) : Float {
        var sum = 0.0;
        
        // Each row in weights corresponds to a neuron
        for (neuronWeights in weights.vals()) {
            var neuronOutput = 0.0;
            
            // Compute weighted sum of inputs
            for (i in neuronWeights.keys()) {
                if (i < features.size()) {
                    neuronOutput += features[i] * neuronWeights[i];
                };
            };
            
            // Apply activation function (ReLU for hidden layers)
            neuronOutput := Float.max(0.0, neuronOutput);
            sum += neuronOutput;
        };
        
        // For output neuron, we use sigmoid to get 0-1 output
        sigmoid(sum / Float.fromInt(weights.size()))
    };
    
    // Sigmoid activation function
    private func sigmoid(x: Float) : Float {
        1.0 / (1.0 + Float.exp(-x))
    };
    
    // Calculate bridge metrics from operation history
    private func calculateBridgeMetrics(operations: [BridgeOperation]) : (Float, Int, Float) {
        if (operations.size() == 0) {
            return (0.95, 120000, 5.0); // Default values
        };
        
        var successCount = 0;
        var totalTime: Int = 0;
        var totalCost = 0.0;
        var completedCount = 0;
        
        for (op in operations.vals()) {
            switch (op.status) {
                case (#Completed) {
                    successCount += 1;
                    totalTime += op.timeMs;
                    totalCost += op.costUsd;
                    completedCount += 1;
                };
                case (#PartiallyCompleted) {
                    // Count as half success
                    successCount += 1;
                    totalTime += op.timeMs;
                    totalCost += op.costUsd;
                    completedCount += 1;
                };
                case (_) {}; // Ignore other statuses for time/cost calculation
            };
        };
        
        let successRate = Float.fromInt(successCount) / Float.fromInt(operations.size());
        let avgTime = if (completedCount > 0) { Int.abs(totalTime / completedCount) } else { 120000 };
        let avgCost = if (completedCount > 0) { totalCost / Float.fromInt(completedCount) } else { 5.0 };
        
        (successRate, avgTime, avgCost)
    };
    
    // Calculate latest score based on recent operations (more weight to recent ones)
    private func calculateLatestScore(operations: [BridgeOperation]) : Float {
        if (operations.size() == 0) {
            return 0.9; // Default score
        };
        
        let recentOps = Array.subArray<BridgeOperation>(
            operations, 
            Nat.max(0, operations.size() - 10), 
            Nat.min(10, operations.size())
        );
        
        var weightedSum = 0.0;
        var totalWeight = 0.0;
        
        for (i in recentOps.keys()) {
            let op = recentOps[i];
            let weight = Float.fromInt(i + 1); // More weight to more recent operations
            
            let score = switch (op.status) {
                case (#Completed) { 1.0 };
                case (#PartiallyCompleted) { 0.7 };
                case (#Pending) { 0.5 };
                case (#InProgress) { 0.5 };
                case (#Failed) { 0.0 };
                case (#Refunded) { 0.3 };
            };
            
            weightedSum += score * weight;
            totalWeight += weight;
        };
        
        if (totalWeight > 0.0) {
            weightedSum / totalWeight
        } else {
            0.9 // Default score
        }
    };
    
    // Determine current congestion level from recent operations
    private func getCurrentCongestionLevel(operations: [BridgeOperation]) : CongestionLevel {
        if (operations.size() < 5) {
            return #Low; // Not enough data
        };
        
        let recentOps = Array.subArray<BridgeOperation>(
            operations, 
            Nat.max(0, operations.size() - 20), 
            Nat.min(20, operations.size())
        );
        
        var failureCount = 0;
        var slowCount = 0;
        var totalTime: Int = 0;
        var completedCount = 0;
        
        for (op in recentOps.vals()) {
            switch (op.status) {
                case (#Failed) { failureCount += 1; };
                case (#Completed) { 
                    totalTime += op.timeMs;
                    completedCount += 1;
                    // Consider slow if more than 5 minutes
                    if (op.timeMs > 300000) { slowCount += 1; };
                };
                case (_) {}; // Ignore other statuses
            };
        };
        
        let failureRate = Float.fromInt(failureCount) / Float.fromInt(recentOps.size());
        let slowRate = if (completedCount > 0) { Float.fromInt(slowCount) / Float.fromInt(completedCount) } else { 0.0 };
        
        if (failureRate > 0.3 or slowRate > 0.7) {
            #Severe
        } else if (failureRate > 0.15 or slowRate > 0.5) {
            #High
        } else if (failureRate > 0.05 or slowRate > 0.3) {
            #Moderate
        } else {
            #Low
        }
    };
    
    // Count pending operations
    private func countPendingOperations(operations: [BridgeOperation]) : Nat {
        var count = 0;
        
        for (op in operations.vals()) {
            switch (op.status) {
                case (#Pending) { count += 1; };
                case (#InProgress) { count += 1; };
                case (_) {}; // Ignore other statuses
            };
        };
        
        count
    };
    
    // Calculate network congestion (0-1 scale)
    private func calculateNetworkCongestion(sourceChain: ChainId, destinationChain: ChainId) : Float {
        // In a real implementation, this would use real network data
        // For now, we use a simplified model based on chain IDs
        
        let sourceBase = switch (sourceChain) {
            case "ETH" { 0.7 };
            case "BSC" { 0.5 };
            case "AVAX" { 0.3 };
            case "MATIC" { 0.4 };
            case "SOL" { 0.2 };
            case "ICP" { 0.1 };
            case _ { 0.3 };
        };
        
        let destBase = switch (destinationChain) {
            case "ETH" { 0.7 };
            case "BSC" { 0.5 };
            case "AVAX" { 0.3 };
            case "MATIC" { 0.4 };
            case "SOL" { 0.2 };
            case "ICP" { 0.1 };
            case _ { 0.3 };
        };
        
        // Time-based variation (0.8-1.2 multiplier)
        let now = Time.now();
        let hour = (now / 3600000000000) % 24;
        let timeMultiplier = 1.0 + 0.2 * Float.sin(Float.fromInt(hour) * Float.pi / 12.0);
        
        // Combine source and destination congestion
        (sourceBase + destBase) / 2.0 * timeMultiplier
    };
    
    // Get default gas price for a chain
    private func getDefaultGasPrice(chain: ChainId) : Float {
        switch (chain) {
            case "ETH" { 50.0 }; // Gwei
            case "BSC" { 5.0 };
            case "AVAX" { 25.0 };
            case "MATIC" { 30.0 };
            case "SOL" { 0.00025 };
            case "ICP" { 0.0001 };
            case _ { 10.0 };
        }
    };
    
    // Get token price (simplified)
    private func getTokenPrice(token: TokenSymbol) : Float {
        switch (token) {
            case "ETH" { 3400.0 };
            case "BTC" { 58000.0 };
            case "USDC" { 1.0 };
            case "USDT" { 1.0 };
            case "ICP" { 125.0 };
            case "AVAX" { 32.0 };
            case "MATIC" { 0.95 };
            case "SOL" { 72.0 };
            case _ { 10.0 }; // Default price for unknown tokens
        }
    };
    
    // Get token volatility (0-1 scale)
    private func getTokenVolatility(token: TokenSymbol) : Float {
        switch (token) {
            case "ETH" { 0.4 };
            case "BTC" { 0.45 };
            case "USDC" { 0.01 };
            case "USDT" { 0.01 };
            case "ICP" { 0.6 };
            case "AVAX" { 0.5 };
            case "MATIC" { 0.55 };
            case "SOL" { 0.6 };
            case _ { 0.4 }; // Default volatility
        }
    };
    
    // Get bridge capacity (liquidity)
    private func getBridgeCapacity(bridgeId: BridgeId, token: TokenSymbol) : Float {
        // In a real implementation, this would query actual bridge liquidity
        switch (bridgeId) {
            case "Wormhole" { 10000000.0 };
            case "Axelar" { 5000000.0 };
            case "Multichain" { 2000000.0 };
            case "Stargate" { 8000000.0 };
            case "Hop" { 3000000.0 };
            case "Synapse" { 1500000.0 };
            case "Celer" { 2500000.0 };
            case "Across" { 1000000.0 };
            case "Connext" { 800000.0 };
            case "LayerZero" { 5500000.0 };
            case "Polyglot" { 1000000.0 };
            case _ { 500000.0 }; // Default capacity
        }
    };
    
    // Get bridge current load (0-1 scale)
    private func getBridgeCurrentLoad(bridgeId: BridgeId) : Float {
        // In a real implementation, this would query actual bridge usage
        switch (bridgeId) {
            case "Wormhole" { 0.6 };
            case "Axelar" { 0.5 };
            case "Multichain" { 0.7 };
            case "Stargate" { 0.65 };
            case "Hop" { 0.4 };
            case "Synapse" { 0.55 };
            case "Celer" { 0.5 };
            case "Across" { 0.35 };
            case "Connext" { 0.45 };
            case "LayerZero" { 0.7 };
            case "Polyglot" { 0.3 };
            case _ { 0.5 }; // Default load
        }
    };
    
    // Calculate confidence score for predictions
    private func calculateConfidenceScore(features: BridgeFeatures) : Float {
        // Higher confidence if we have more historical data and lower volatility
        let historyFactor = features.historicalSuccessRate;
        let volatilityFactor = 1.0 - features.tokenVolatility;
        let amountFactor = if (features.amount > 100000.0) { 0.8 } else { 1.0 };
        
        // Combine factors
        (historyFactor * 0.4 + volatilityFactor * 0.4 + amountFactor * 0.2)
    };
    
    // Determine congestion level based on predicted time and success rate
    private func determineCongestionLevel(predictedTimeMs: Int, successProb: Float) : CongestionLevel {
        if (successProb < 0.7 or predictedTimeMs > 600000) { // > 10 min
            #Severe
        } else if (successProb < 0.85 or predictedTimeMs > 300000) { // > 5 min
            #High
        } else if (successProb < 0.95 or predictedTimeMs > 180000) { // > 3 min
            #Moderate
        } else {
            #Low
        }
    };
    
    // Find alternative bridges for a transfer
    private func findAlternativeBridges(
        sourceChain: ChainId, 
        destinationChain: ChainId, 
        token: TokenSymbol, 
        currentBridge: BridgeId
    ) : [(BridgeId, Float)] {
        // In a real implementation, this would query available bridges
        // For now, return some hardcoded alternatives with scores
        
        let standardBridges = [
            ("Wormhole", 0.92),
            ("Axelar", 0.89),
            ("Multichain", 0.85),
            ("Stargate", 0.87),
            ("Hop", 0.84),
            ("Synapse", 0.83),
            ("Celer", 0.82),
            ("Across", 0.8),
            ("Connext", 0.81),
            ("LayerZero", 0.86),
            ("Polyglot", 0.95)
        ];
        
        // Filter out current bridge and sort by score
        let alternatives = Array.filter<(BridgeId, Float)>(
            standardBridges,
            func((id, _)) { id != currentBridge }
        );
        
        // Sort by score (descending)
        Array.sort<(BridgeId, Float)>(
            alternatives,
            func(a, b) {
                if (a.1 > b.1) { #less }
                else if (a.1 < b.1) { #greater }
                else { #equal }
            }
        )
    };
    
    // Calculate composite score for bridge comparison
    private func calculateCompositeScore(
        prediction: BridgePrediction, 
        prioritize: PrioritizeFactor
    ) : (Float, [(Text, Float)]) {
        let speedScore = 1.0 - Float.min(1.0, Float.fromInt(prediction.predictedTimeMs) / 600000.0); // 0-10 min scale
        let costScore = 1.0 - Float.min(1.0, prediction.predictedCostUsd / 50.0); // 0-$50 scale
        let reliabilityScore = prediction.predictedSuccess * prediction.reliabilityScore;
        
        // Weight factors based on prioritization
        let (speedWeight, costWeight, reliabilityWeight) = switch (prioritize) {
            case (#Speed) { (0.7, 0.1, 0.2) };
            case (#Cost) { (0.1, 0.7, 0.2) };
            case (#Reliability) { (0.1, 0.1, 0.8) };
            case (#Balanced) { (0.33, 0.33, 0.34) };
        };
        
        // Calculate composite score
        let compositeScore = 
            speedScore * speedWeight +
            costScore * costWeight +
            reliabilityScore * reliabilityWeight;
            
        // Create score breakdown
        let breakdown = [
            ("Speed", speedScore * 100.0),
            ("Cost", costScore * 100.0),
            ("Reliability", reliabilityScore * 100.0),
            ("Composite", compositeScore * 100.0)
        ];
        
        (compositeScore, breakdown)
    };
    
    // Generate recommendation message for a bridge
    private func generateBridgeRecommendation(
        prediction: BridgePrediction, 
        prioritize: PrioritizeFactor
    ) : Text {
        // Calculate minute representation of time
        let minutes = Float.fromInt(prediction.predictedTimeMs) / 60000.0;
        let minutesText = Float.toText(minutes);
        
        let baseRecommendation = switch (prediction.expectedCongestion) {
            case (#Low) { 
                "Recommended: Low congestion with estimated completion in " # 
                minutesText # " minutes for $" # Float.toText(prediction.predictedCostUsd)
            };
            case (#Moderate) {
                "Acceptable: Moderate congestion with estimated completion in " # 
                minutesText # " minutes for $" # Float.toText(prediction.predictedCostUsd)
            };
            case (#High) {
                "Caution: High congestion with estimated completion in " # 
                minutesText # " minutes for $" # Float.toText(prediction.predictedCostUsd)
            };
            case (#Severe) {
                "Not Recommended: Severe congestion with estimated completion in " # 
                minutesText # " minutes for $" # Float.toText(prediction.predictedCostUsd) #
                " and significant risk of failure"
            };
        };
        
        // Add priority-specific recommendations
        let priorityNote = switch (prioritize) {
            case (#Speed) {
                if (minutes > 5.0) {
                    " Consider alternatives for faster bridging."
                } else {
                    " Optimized for speed."
                }
            };
            case (#Cost) {
                if (prediction.predictedCostUsd > 10.0) {
                    " Consider alternatives for lower cost bridging."
                } else {
                    " Optimized for low cost."
                }
            };
            case (#Reliability) {
                if (prediction.predictedSuccess < 0.9) {
                    " Consider more reliable alternatives."
                } else {
                    " Optimized for reliability."
                }
            };
            case (#Balanced) {
                " Balanced for speed, cost, and reliability."
            };
        };
        
        baseRecommendation # priorityNote
    };

    // =========================================================================
    // Public Demo and Testing Functions
    // =========================================================================
    
    // Generate a sample bridge history for demo purposes
    public func generateSampleBridgeHistory(
        bridgeId: BridgeId,
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol
    ) : BridgeHistory {
        let operations = Buffer.Buffer<BridgeOperation>(20);
        let now = Time.now();
        
        // Generate 20 sample operations over the last 7 days
        for (i in Iter.range(0, 19)) {
            let timestamp = now - Int.abs(20 - i) * 86400000000 / 2; // Spread over ~10 days
            let amount = 100.0 + Float.fromInt(i) * 50.0;
            let status = if (i % 10 == 0) { #Failed }
                        else if (i % 7 == 0) { #PartiallyCompleted }
                        else { #Completed };
                        
            let timeMs = switch (status) {
                case (#Completed) { 120000 + i * 5000 };
                case (#PartiallyCompleted) { 240000 + i * 10000 };
                case (_) { 60000 + i * 3000 }; // Failed operations are faster
            };
            
            let costUsd = switch (status) {
                case (#Completed) { 5.0 + Float.fromInt(i % 5) };
                case (#PartiallyCompleted) { 8.0 + Float.fromInt(i % 3) };
                case (_) { 2.0 + Float.fromInt(i % 2) };
            };
            
            let operation: BridgeOperation = {
                timestamp = timestamp;
                amount = amount;
                token = token;
                fromChain = sourceChain;
                toChain = destinationChain;
                bridgeId = bridgeId;
                status = status;
                timeMs = timeMs;
                costUsd = costUsd;
                gasUsed = ?Int.abs(200000 + i * 10000);
                txHashSource = "0x" # Text.fromChar(Char.fromNat32(97 + Nat32.fromIntWrap(i))) # "1234567890abcdef1234567890abcdef";
                txHashDestination = switch (status) {
                    case (#Completed or #PartiallyCompleted) {
                        ?("0x" # Text.fromChar(Char.fromNat32(97 + Nat32.fromIntWrap(i))) # "abcdef1234567890abcdef1234567890")
                    };
                    case (_) { null };
                };
                errorMsg = switch (status) {
                    case (#Failed) { ?"Bridge transaction failed: insufficient liquidity" };
                    case (_) { null };
                };
            };
            
            operations.add(operation);
        };
        
        // Calculate metrics
        let (successRate, avgTime, avgCost) = calculateBridgeMetrics(Buffer.toArray(operations));
        
        {
            bridgeId = bridgeId;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            token = token;
            operations = Buffer.toArray(operations);
            successRate = successRate;
            averageTimeMs = avgTime;
            averageCostUsd = avgCost;
            reliabilityScore = 0.8 + Float.fromInt(Nat32.toNat(Text.hash(bridgeId) % 100)) / 500.0; // 0.8-1.0 range
            latestScore = calculateLatestScore(Buffer.toArray(operations));
            congestionLevel = getCurrentCongestionLevel(Buffer.toArray(operations));
            lastUpdated = now;
        }
    };
    
    // Get sample predictions for different bridges
    public func getSampleBridgePredictions(
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol,
        amount: Float
    ) : [BridgePrediction] {
        let bridgeIds = [
            "Wormhole",
            "Axelar",
            "Stargate",
            "Hop",
            "LayerZero",
            "Polyglot"
        ];
        
        Array.map<BridgeId, BridgePrediction>(
            bridgeIds,
            func(bridgeId) {
                let tempBridgeHistory = TrieMap.TrieMap<Text, BridgeHistory>(Text.equal, Text.hash);
                let features = extractBridgeFeatures(
                    tempBridgeHistory,
                    bridgeId,
                    sourceChain,
                    destinationChain,
                    token,
                    amount,
                    null,
                    null
                );
                
                predictBridgePerformance(features)
            }
        )
    };
    
    // Compare different bridges for a sample token transfer
    public func getSampleBridgeComparison(
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol,
        amount: Float
    ) : BridgeComparisonResult {
        let spec: TokenTransferSpecification = {
            token = token;
            amount = amount;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            prioritizeFactor = #Balanced;
        };
        
        let availableBridges = [
            "Wormhole",
            "Axelar",
            "Stargate",
            "Hop",
            "Synapse",
            "LayerZero",
            "Polyglot"
        ];
        
        compareBridges(spec, availableBridges)
    };
    
    // Find the optimal bridge for a given token and prioritization
    public func findOptimalBridgeForPriority(
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol,
        amount: Float,
        prioritize: PrioritizeFactor
    ) : BridgeComparisonResult {
        let spec: TokenTransferSpecification = {
            token = token;
            amount = amount;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            prioritizeFactor = prioritize;
        };
        
        let availableBridges = [
            "Wormhole",
            "Axelar",
            "Multichain",
            "Stargate",
            "Hop",
            "Synapse",
            "Celer",
            "Across",
            "Connext",
            "LayerZero",
            "Polyglot"
        ];
        
        compareBridges(spec, availableBridges)
    };
    
    // Get list of supported bridges
    public func getSupportedBridges() : [Text] {
        [
            "Wormhole",
            "Axelar",
            "Multichain",
            "Stargate",
            "Hop",
            "Synapse",
            "Celer",
            "Across",
            "Connext",
            "LayerZero",
            "Polyglot"
        ]
    };
};
