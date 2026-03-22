// BridgePerformancePredictor Singleton Module
// Implements a singleton pattern for bridge performance prediction functionality
//
// Implementation Notes:
// ---------------------
// This module implements a singleton pattern for the BridgePerformancePredictor
// with special care to follow Motoko's static initialization rules.
//
// Key concepts:
// 1. In Motoko, module-level variables must be initialized with static expressions
// 2. Function calls like Time.now() are not static and can't be used at module level
// 3. We use a combination of techniques to handle this:
//    - Use nullable types with null initialization at module level
//    - Implement proper initialization functions called at runtime
//    - Defer all dynamic initialization to class constructors or function calls
//
// This design ensures we have a working singleton while following language rules.

// Only import what we actually use
import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
    // =========================================================================
    // Types for Bridge Performance Prediction (from bridge_performance_prediction.mo)
    // =========================================================================

    public type ChainId = Text;
    public type BridgeId = Text;
    public type TokenSymbol = Text;
    
    public type CongestionLevel = {
        #Low;
        #Medium;
        #High;
        #VeryHigh;
    };
    
    public type BridgeOperation = {
        operationId: Text;
        timestamp: Int;
        amount: Float;
        token: TokenSymbol;
        sender: Text;
        recipient: Text;
        gasUsed: Float;
        costUsd: Float;
        timeMs: Int;
        status: OperationStatus;
    };
    
    public type OperationStatus = {
        #Success;
        #Pending;
        #Failed;
        #Refunded;
    };
    
    public type BridgeFeatures = {
        bridgeId: BridgeId;
        sourceChain: ChainId;
        destinationChain: ChainId;
        token: TokenSymbol;
        amount: Float;
        gasPriceSource: Float;
        gasPriceDest: Float;
        pendingOperations: Int;
        historicalSuccessRate: Float;
        historicalTimeMs: Int;
        historicalCostUsd: Float;
        tokenPrice: Float;
        tokenVolatility: Float;
        networkCongestion: Float;
        bridgeCapacity: Float;
        timeOfDay: Int;    // 0-23
        dayOfWeek: Int;    // 0-6
        currentLoad: Float; // 0-1 representing current bridge load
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
    };

    public type ComparisonResult = {
        bridges: [BridgePrediction];
        bestOverall: BridgeId;
        bestForSpeed: BridgeId;
        bestForCost: BridgeId;
        bestForReliability: BridgeId;
        recommendedBridge: BridgeId;
        confidenceScore: Float;
    };

    public type ModelWeights = {
        successPredictionWeights: [Float];
        timePredictionWeights: [Float];
        costPredictionWeights: [Float];
        reliabilityWeights: [Float];
    };

    public type ModelStats = {
        successAccuracy: Float;
        timeMeanError: Float;
        costMeanError: Float;
        reliabilityAccuracy: Float;
        lastUpdated: Int;
        predictionCount: Int;
    };

    // =========================================================================
    // Core Implementation
    // =========================================================================
    
    // Convert features to a flat array for model input
    private func featuresToArray(features: BridgeFeatures) : [Float] {
        [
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
        ]
    };

    // This function was removed as we switched to createDefaultModelWeights
    
    // Function to create default model weights
    private func createDefaultModelWeights() : ModelWeights {
        {
            successPredictionWeights = [0.3, 0.1, 0.05, -0.2, 0.4, 0.0, -0.1, 0.05, -0.15, -0.25, 0.2, 0.0, 0.0, -0.3, 0.1, 0.0, -0.05];
            timePredictionWeights = [0.1, 0.05, 0.15, 0.3, -0.1, 0.5, 0.0, 0.0, 0.1, 0.3, -0.2, 0.05, 0.05, 0.35, 0.0, 0.4, 0.0];
            costPredictionWeights = [0.6, 0.3, 0.2, 0.05, 0.0, 0.0, 0.7, 0.1, 0.05, 0.1, -0.05, 0.0, 0.0, 0.05, 0.1, 0.0, 0.5];
            reliabilityWeights = [0.05, 0.1, 0.1, -0.2, 0.4, 0.1, 0.0, 0.0, -0.2, -0.3, 0.2, 0.0, 0.0, -0.25, 0.0, 0.1, 0.0];
        }
    };

    // Function to create initial model statistics with default values
    // Note: We use 0 as a placeholder for lastUpdated here to make this a static expression
    // The actual timestamp will be set during initialization in the class constructor
    private func createInitialModelStats() : ModelStats {
        {
            successAccuracy = 0.85;
            timeMeanError = 120.0;  // seconds
            costMeanError = 0.5;    // USD
            reliabilityAccuracy = 0.8;
            lastUpdated = 0;  // Static placeholder, will be updated on first use
            predictionCount = 0;
        }
    };

    // Dot product for prediction calculations
    private func dotProduct(a: [Float], b: [Float]) : Float {
        var sum = 0.0;
        let minSize = Int.min(a.size(), b.size());
        
        for (i in Iter.range(0, minSize - 1)) {
            sum += a[i] * b[i];
        };
        
        sum
    };

    // Sigmoid function for probability calculations
    private func sigmoid(x: Float) : Float {
        1.0 / (1.0 + Float.exp(-x))
    };

    // The main prediction function - will be used by the class instance
    private func _predictBridgePerformance(features: BridgeFeatures, weights: ModelWeights) : BridgePrediction {
        let featureArray = featuresToArray(features);
        
        // Make individual predictions
        let successProb = sigmoid(dotProduct(featureArray, weights.successPredictionWeights));
        
        let timeBase = dotProduct(featureArray, weights.timePredictionWeights);
        let floatMs = timeBase * 60000.0;
        let predictedTimeMs = Int.abs(Float.toInt(floatMs)); // Convert to ms
        
        let costMultiplier = Float.max(0.1, sigmoid(dotProduct(featureArray, weights.costPredictionWeights)) * 2);
        let predictedCostUsd = features.historicalCostUsd * costMultiplier;
        
        let reliability = sigmoid(dotProduct(featureArray, weights.reliabilityWeights));
        
        // Calculate confidence based on historical data similarity
        let confidence = 0.7 + (features.historicalSuccessRate * 0.3);
        
        {
            bridgeId = features.bridgeId;
            sourceChain = features.sourceChain;
            destinationChain = features.destinationChain;
            token = features.token;
            amount = features.amount;
            predictedSuccess = successProb;
            predictedTimeMs = predictedTimeMs;
            predictedCostUsd = predictedCostUsd;
            reliabilityScore = reliability;
            confidenceScore = confidence;
        }
    };
    
    // Compare multiple bridges
    public func compareBridges(predictions: [BridgePrediction]) : ComparisonResult {
        if (predictions.size() == 0) {
            Debug.trap("No bridge predictions provided for comparison");
        };
        
        var bestOverallIndex = 0;
        var bestSpeedIndex = 0;
        var bestCostIndex = 0;
        var bestReliabilityIndex = 0;
        var highestScore = 0.0;
        
        // Find best bridge for each category
        for (i in Iter.range(0, predictions.size() - 1)) {
            // Best for speed (lowest time)
            if (predictions[i].predictedTimeMs < predictions[bestSpeedIndex].predictedTimeMs) {
                bestSpeedIndex := i;
            };
            
            // Best for cost (lowest cost)
            if (predictions[i].predictedCostUsd < predictions[bestCostIndex].predictedCostUsd) {
                bestCostIndex := i;
            };
            
            // Best for reliability (highest reliability)
            if (predictions[i].reliabilityScore > predictions[bestReliabilityIndex].reliabilityScore) {
                bestReliabilityIndex := i;
            };
            
            // Calculate overall score (weighted combination)
            let speed = 1.0 - (Float.fromInt(predictions[i].predictedTimeMs) / 
                Float.fromInt(predictions[bestSpeedIndex].predictedTimeMs + 1));
            let cost = 1.0 - (predictions[i].predictedCostUsd / 
                (predictions[bestCostIndex].predictedCostUsd + 0.01));
            let reliability = predictions[i].reliabilityScore;
            let success = predictions[i].predictedSuccess;
            
            let score = (speed * 0.25) + (cost * 0.25) + (reliability * 0.25) + (success * 0.25);
            
            if (score > highestScore) {
                highestScore := score;
                bestOverallIndex := i;
            };
        };
        
        // For now, recommend the best overall bridge
        let recommendedIndex = bestOverallIndex;
        
        {
            bridges = predictions;
            bestOverall = predictions[bestOverallIndex].bridgeId;
            bestForSpeed = predictions[bestSpeedIndex].bridgeId;
            bestForCost = predictions[bestCostIndex].bridgeId;
            bestForReliability = predictions[bestReliabilityIndex].bridgeId;
            recommendedBridge = predictions[recommendedIndex].bridgeId;
            confidenceScore = predictions[recommendedIndex].confidenceScore;
        }
    };

    // Find optimal bridge based on user's priority
    public func findOptimalBridgeForPriority(
        predictions: [BridgePrediction], 
        priority: {#Speed; #Cost; #Reliability; #Success; #Balanced}
    ) : BridgePrediction {
        if (predictions.size() == 0) {
            Debug.trap("No bridge predictions provided");
        };
        
        var bestIndex = 0;
        var bestScore = 0.0;
        
        for (i in Iter.range(0, predictions.size() - 1)) {
            let pred = predictions[i];
            
            // Normalize values for scoring
            let maxTime = Float.fromInt(Array.foldLeft<BridgePrediction, Int>(
                predictions, 0, 
                func(max, p) { Int.max(max, p.predictedTimeMs) }
            ));
            
            let maxCost = Array.foldLeft<BridgePrediction, Float>(
                predictions, 0.0, 
                func(max, p) { Float.max(max, p.predictedCostUsd) }
            );
            
            let timeScore = 1.0 - (Float.fromInt(pred.predictedTimeMs) / maxTime);
            let costScore = 1.0 - (pred.predictedCostUsd / (maxCost + 0.001));
            
            let score = switch (priority) {
                case (#Speed) { 
                    timeScore * 0.7 + 
                    pred.reliabilityScore * 0.2 + 
                    costScore * 0.1 
                };
                case (#Cost) { 
                    costScore * 0.7 + 
                    pred.reliabilityScore * 0.2 + 
                    timeScore * 0.1 
                };
                case (#Reliability) { 
                    pred.reliabilityScore * 0.7 + 
                    timeScore * 0.15 + 
                    costScore * 0.15 
                };
                case (#Success) { 
                    pred.predictedSuccess * 0.7 + 
                    pred.reliabilityScore * 0.2 + 
                    timeScore * 0.1 
                };
                case (#Balanced) { 
                    timeScore * 0.25 + 
                    costScore * 0.25 + 
                    pred.reliabilityScore * 0.25 + 
                    pred.predictedSuccess * 0.25 
                };
            };
            
            if (score > bestScore) {
                bestScore := score;
                bestIndex := i;
            };
        };
        
        predictions[bestIndex]
    };
    
    // Create an updated stats object with current timestamp
    // This is a pure helper function with no side effects
    private func _createUpdatedStats(stats: ModelStats) : ModelStats {
        {
            successAccuracy = stats.successAccuracy;
            timeMeanError = stats.timeMeanError;
            costMeanError = stats.costMeanError;
            reliabilityAccuracy = stats.reliabilityAccuracy;
            lastUpdated = Time.now();
            predictionCount = stats.predictionCount;
        }
    };

    // =========================================================================
    // MAIN CLASS IMPLEMENTATION WITH INSTANCE STATE
    // =========================================================================
    // This class implements the BridgePerformancePredictor functionality with all state
    // stored in the instance, not at the module level. This fully complies with Motoko's
    // rules about static initialization in modules.
    public class BridgePerformancePredictor() {
        // Instance state - not module state
        private var weights : ModelWeights = createDefaultModelWeights();
        private var stats : ModelStats = _createUpdatedStats(createInitialModelStats());
        
        // Main prediction function that uses instance state
        public func predict(features: BridgeFeatures) : BridgePrediction {
            _predictBridgePerformance(features, weights)
        };
        
        public func compare(predictions: [BridgePrediction]) : ComparisonResult {
            compareBridges(predictions)
        };
        
        public func findOptimalBridge(
            predictions: [BridgePrediction], 
            priority: {#Speed; #Cost; #Reliability; #Success; #Balanced}
        ) : BridgePrediction {
            findOptimalBridgeForPriority(predictions, priority)
        };
        
        public func getStats() : ModelStats {
            stats
        };
        
        public func updateWeights(newWeights: ModelWeights) : () {
            weights := newWeights;
            stats := _createUpdatedStats(stats);
        };
    };

    // =========================================================================
    // SINGLETON IMPLEMENTATION - Static Factory Function Pattern
    // =========================================================================
    // Instead of maintaining mutable state at the module level, we use
    // a global instance created in the main actor using the BridgePerformancePredictor class.
    // The module only provides the class definition without global state.
    
    // Public factory function to create a new BridgePerformancePredictor instance
    // For singleton usage, the caller should maintain their own single instance
    public func create() : BridgePerformancePredictor {
        BridgePerformancePredictor()
    };
    
    // Public convenience functions that create a new instance and delegate to it
    // These are provided for backward compatibility but don't maintain singleton state
    public func predict(features: BridgeFeatures) : BridgePrediction {
        create().predict(features)
    };
    
    public func compare(predictions: [BridgePrediction]) : ComparisonResult {
        create().compare(predictions)
    };
    
    public func findOptimalBridge(
        predictions: [BridgePrediction], 
        priority: {#Speed; #Cost; #Reliability; #Success; #Balanced}
    ) : BridgePrediction {
        create().findOptimalBridge(predictions, priority)
    };
    
    public func getStats() : ModelStats {
        create().getStats()
    };
    
    public func updateWeights(newWeights: ModelWeights) : () {
        // Note: This doesn't persist since we're creating a new instance
        // For stateful updates, caller should use their own singleton instance
        let predictor = create();
        predictor.updateWeights(newWeights);
    };
};