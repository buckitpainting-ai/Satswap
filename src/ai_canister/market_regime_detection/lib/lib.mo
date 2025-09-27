/**
 * Market Regime Detection Module
 * 
 * This module extends the token correlation and clustering analysis to detect
 * different market regimes and identify regime shifts. It uses time series 
 * analysis and state detection algorithms to find patterns in token behavior.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 24
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Bool "mo:base/Bool";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Text "mo:base/Text";
import Time "mo:base/Time";

import TokenCorr "token_correlation_analysis";
import TokenCluster "token_cluster_analysis";

module {
    // Type definitions for market regime detection

    /// Represents a detected market regime
    public type MarketRegime = {
        id: Text;
        label: Text;
        startTime: Time.Time;
        endTime: ?Time.Time;
        characteristics: [MarketCharacteristic];
        volatility: Float;
        // Correlation structure during this regime
        avgCorrelation: Float;
        correlationDensity: Float;
        // Dominant tokens or clusters during this regime
        dominantTokens: [Text];
        dominantClusters: [Text];
    };

    /// Characteristic of a market regime
    public type MarketCharacteristic = {
        name: Text;
        value: Float;
        description: Text;
    };

    /// Market transition between regimes
    public type RegimeTransition = {
        fromRegimeId: Text;
        toRegimeId: Text;
        transitionTime: Time.Time;
        transitionDuration: Time.Time;
        transitionProbability: Float;
        triggerTokens: [Text];
        description: Text;
    };

    /// Parameters for regime detection
    public type RegimeDetectionParams = {
        // Minimum duration for a regime (in nanoseconds)
        minRegimeDuration: Time.Time;
        // Number of regimes to detect
        numRegimes: Nat;
        // Sensitivity to regime changes (0.0-1.0)
        sensitivity: Float;
        // Whether to detect gradual or abrupt transitions
        transitionType: {#gradual; #abrupt; #both};
    };

    /// Configuration for the regime detection module
    public type RegimeDetectionConfig = {
        // Lookback period for analysis
        lookbackPeriod: Time.Time;
        // Time window for volatility calculation
        volatilityWindow: Time.Time;
        // Threshold for regime change detection
        regimeChangeThreshold: Float;
    };

    // Main class for market regime detection
    public class MarketRegimeDetection(
        config: RegimeDetectionConfig, 
        correlationAnalysis: TokenCorr.TokenCorrelationAnalysis,
        clusterAnalysis: TokenCluster.TokenClusterAnalysis
    ) {
        // Store detected regimes
        private var regimes = Buffer.Buffer<MarketRegime>(0);
        
        // Store regime transitions
        private var transitions = Buffer.Buffer<RegimeTransition>(0);
        
        // Current active regime
        private var currentRegimeId: ?Text = null;
        
        // Hidden Markov Model state probabilities (simplified)
        // In a real implementation, this would be a proper HMM
        private var stateProbs = Buffer.Buffer<Float>(0);
        
        // Calculate volatility for a time series
        private func calculateVolatility(prices: [Float], window: Nat) : Float {
            if (prices.size() < window + 1) {
                return 0.0;
            };
            
            // Calculate returns
            var returns = Buffer.Buffer<Float>(prices.size() - 1);
            
            for (i in Iter.range(1, prices.size() - 1)) {
                let ret = (prices[i] - prices[i-1]) / prices[i-1];
                returns.add(ret);
            };
            
            // Calculate rolling volatility (standard deviation of returns)
            var volatilities = Buffer.Buffer<Float>(returns.size() - window + 1);
            
            for (i in Iter.range(0, returns.size() - window)) {
                // Extract window
                var sum: Float = 0.0;
                var sumSq: Float = 0.0;
                
                for (j in Iter.range(0, window - 1)) {
                    sum += returns.get(i + j);
                    sumSq += returns.get(i + j) * returns.get(i + j);
                };
                
                let mean = sum / Float.fromInt(window);
                let variance = sumSq / Float.fromInt(window) - mean * mean;
                let stdDev = Float.sqrt(variance);
                
                volatilities.add(stdDev);
            };
            
            // Return average volatility
            let totalVol = Array.foldLeft<Float, Float>(
                Buffer.toArray(volatilities), 
                0.0, 
                func(acc, val) { acc + val }
            );
            
            return totalVol / Float.fromInt(volatilities.size());
        };
        
        // Calculate correlation matrix for a set of tokens at a point in time
        private func calculateCorrelationMatrix(
            tokens: [Text],
            timestamp: Time.Time
        ) : [[Float]] {
            let n = tokens.size();
            var matrix = Array.tabulate<[Float]>(n, func(_) {
                Array.tabulate<Float>(n, func(_) { 0.0 })
            });
            
            // This would use correlationAnalysis to get historical correlations
            // For now, we'll use placeholder values
            for (i in Iter.range(0, n - 2)) {
                for (j in Iter.range(i + 1, n - 1)) {
                    let corr = 0.5; // Placeholder
                    matrix[i][j] := corr;
                    matrix[j][i] := corr;
                };
            };
            
            return matrix;
        };
        
        // Detect regime changes using Hidden Markov Models
        // This is a simplified implementation
        public func detectRegimeChanges(
            tokens: [Text],
            timeSeries: [(Text, TokenCorr.TokenTimeSeries)],
            params: RegimeDetectionParams
        ) : [MarketRegime] {
            // Convert time series to a more usable format
            let timeSeriesMap = HashMap.HashMap<Text, TokenCorr.TokenTimeSeries>(
                tokens.size(), Text.equal, Text.hash
            );
            
            for ((id, series) in timeSeries.vals()) {
                timeSeriesMap.put(id, series);
            };
            
            // Extract common timestamps across all series
            // For simplicity, we'll assume all series have the same timestamps
            let timestamps = switch (timeSeries[0]) {
                case ((_, series)) { series.timestamps };
                case (_) { []; }; // Should not happen
            };
            
            if (timestamps.size() < 10) {
                return []; // Not enough data
            };
            
            // Calculate features for regime detection
            var features = Buffer.Buffer<[Float]>(timestamps.size());
            
            for (t in Iter.range(0, timestamps.size() - 1)) {
                // Feature 1: Average return
                var avgReturn: Float = 0.0;
                var count: Nat = 0;
                
                for (tokenId in tokens.vals()) {
                    switch (timeSeriesMap.get(tokenId)) {
                        case (?series) {
                            if (t > 0 and t < series.prices.size()) {
                                let ret = (series.prices[t] - series.prices[t-1]) / 
                                         series.prices[t-1];
                                avgReturn += ret;
                                count += 1;
                            };
                        };
                        case (null) { /* Skip */ };
                    };
                };
                
                if (count > 0) {
                    avgReturn /= Float.fromInt(count);
                };
                
                // Feature 2: Correlation density
                let corrMatrix = calculateCorrelationMatrix(tokens, timestamps[t]);
                var avgCorr: Float = 0.0;
                var pairCount: Nat = 0;
                
                for (i in Iter.range(0, tokens.size() - 2)) {
                    for (j in Iter.range(i + 1, tokens.size() - 1)) {
                        avgCorr += corrMatrix[i][j];
                        pairCount += 1;
                    };
                };
                
                if (pairCount > 0) {
                    avgCorr /= Float.fromInt(pairCount);
                };
                
                // Feature 3: Average volatility
                var avgVol: Float = 0.0;
                count := 0;
                
                for (tokenId in tokens.vals()) {
                    switch (timeSeriesMap.get(tokenId)) {
                        case (?series) {
                            if (series.prices.size() >= 5) {
                                // Use a small window for this calculation
                                let window = Nat.min(5, series.prices.size() - t);
                                
                                if (t + window <= series.prices.size()) {
                                    let prices = Array.tabulate<Float>(
                                        window,
                                        func(i) { series.prices[t + i] }
                                    );
                                    
                                    let vol = calculateVolatility(prices, window - 1);
                                    avgVol += vol;
                                    count += 1;
                                };
                            };
                        };
                        case (null) { /* Skip */ };
                    };
                };
                
                if (count > 0) {
                    avgVol /= Float.fromInt(count);
                };
                
                // Combine features
                features.add([avgReturn, avgCorr, avgVol]);
            };
            
            // Apply K-means to feature vectors to identify regimes
            let featureArray = Buffer.toArray(features);
            let regimeClusters = kmeansClustering(
                featureArray, params.numRegimes
            );
            
            // Convert clusters to regimes
            var detectedRegimes = Buffer.Buffer<MarketRegime>(regimeClusters.size());
            
            for (i in Iter.range(0, regimeClusters.size() - 1)) {
                // Find start and end timestamps for this regime
                var startIndex = timestamps.size();
                var endIndex: Nat = 0;
                
                for (j in Iter.range(0, timestamps.size() - 1)) {
                    if (regimeClusters[j] == i) {
                        if (j < startIndex) {
                            startIndex := j;
                        };
                        if (j > endIndex) {
                            endIndex := j;
                        };
                    };
                };
                
                // Skip if regime is too short
                if (endIndex - startIndex < 5) {
                    continue;
                };
                
                // Calculate regime characteristics
                let characteristics: [MarketCharacteristic] = [
                    {
                        name = "Avg Return";
                        value = featureArray[startIndex][0];
                        description = if (featureArray[startIndex][0] > 0.0) {
                            "Positive returns";
                        } else {
                            "Negative returns";
                        };
                    },
                    {
                        name = "Correlation Structure";
                        value = featureArray[startIndex][1];
                        description = if (featureArray[startIndex][1] > 0.7) {
                            "High correlation";
                        } else if (featureArray[startIndex][1] > 0.3) {
                            "Medium correlation";
                        } else {
                            "Low correlation";
                        };
                    },
                    {
                        name = "Volatility";
                        value = featureArray[startIndex][2];
                        description = if (featureArray[startIndex][2] > 0.05) {
                            "High volatility";
                        } else if (featureArray[startIndex][2] > 0.02) {
                            "Medium volatility";
                        } else {
                            "Low volatility";
                        };
                    }
                ];
                
                // Create market regime
                let regime: MarketRegime = {
                    id = "regime-" # Nat.toText(i);
                    label = generateRegimeLabel(characteristics);
                    startTime = timestamps[startIndex];
                    endTime = if (endIndex < timestamps.size() - 1) {
                        ?timestamps[endIndex]
                    } else {
                        null
                    };
                    characteristics = characteristics;
                    volatility = featureArray[startIndex][2];
                    avgCorrelation = featureArray[startIndex][1];
                    correlationDensity = featureArray[startIndex][1];
                    dominantTokens = []; // Would determine in real implementation
                    dominantClusters = []; // Would determine in real implementation
                };
                
                detectedRegimes.add(regime);
            };
            
            // Sort regimes by start time
            let result = Buffer.toArray(detectedRegimes);
            
            // Store regimes
            regimes := detectedRegimes;
            
            return result;
        };
        
        // Generate a descriptive label for a regime based on its characteristics
        private func generateRegimeLabel(chars: [MarketCharacteristic]) : Text {
            var label = "";
            
            for (char in chars.vals()) {
                if (char.name == "Volatility") {
                    if (char.value > 0.05) {
                        label #= "High Volatility ";
                    } else if (char.value > 0.02) {
                        label #= "Medium Volatility ";
                    } else {
                        label #= "Low Volatility ";
                    };
                };
                
                if (char.name == "Avg Return") {
                    if (char.value > 0.02) {
                        label #= "Bull ";
                    } else if (char.value < -0.02) {
                        label #= "Bear ";
                    } else {
                        label #= "Neutral ";
                    };
                };
            };
            
            label #= "Regime";
            return label;
        };
        
        // K-means clustering implementation for feature vectors
        private func kmeansClustering(features: [[Float]], k: Nat) : [Nat] {
            let n = features.size();
            
            if (n < k) {
                return Array.tabulate<Nat>(n, func(i) { i % k });
            };
            
            // Initialize centroids randomly
            var centroids = Array.tabulate<[Float]>(k, func(i) {
                features[i % features.size()]
            });
            
            // Assign each point to nearest centroid
            var assignments = Array.tabulate<Nat>(n, func(i) { 0 });
            var changed = true;
            var iterations = 0;
            
            while (changed and iterations < 100) {
                changed := false;
                iterations += 1;
                
                // Assign points to clusters
                for (i in Iter.range(0, n - 1)) {
                    var minDist = Float.max;
                    var bestCluster = 0;
                    
                    for (j in Iter.range(0, k - 1)) {
                        let dist = calculateDistance(features[i], centroids[j]);
                        
                        if (dist < minDist) {
                            minDist := dist;
                            bestCluster := j;
                        };
                    };
                    
                    if (assignments[i] != bestCluster) {
                        assignments[i] := bestCluster;
                        changed := true;
                    };
                };
                
                if (not changed) {
                    break;
                };
                
                // Recalculate centroids
                centroids := Array.tabulate<[Float]>(k, func(_) {
                    Array.tabulate<Float>(
                        if (features.size() > 0 and features[0].size() > 0) {
                            features[0].size()
                        } else { 0 },
                        func(_) { 0.0 }
                    )
                });
                
                var counts = Array.tabulate<Nat>(k, func(_) { 0 });
                
                for (i in Iter.range(0, n - 1)) {
                    let cluster = assignments[i];
                    counts[cluster] += 1;
                    
                    for (j in Iter.range(0, features[i].size() - 1)) {
                        centroids[cluster][j] += features[i][j];
                    };
                };
                
                for (i in Iter.range(0, k - 1)) {
                    if (counts[i] > 0) {
                        centroids[i] := Array.map<Float, Float>(
                            centroids[i],
                            func(val) { val / Float.fromInt(counts[i]) }
                        );
                    };
                };
            };
            
            return assignments;
        };
        
        // Calculate Euclidean distance between feature vectors
        private func calculateDistance(v1: [Float], v2: [Float]) : Float {
            var sum: Float = 0.0;
            let dim = Nat.min(v1.size(), v2.size());
            
            for (i in Iter.range(0, dim - 1)) {
                let diff = v1[i] - v2[i];
                sum += diff * diff;
            };
            
            return Float.sqrt(sum);
        };
        
        // Detect transitions between regimes
        public func detectRegimeTransitions() : [RegimeTransition] {
            if (regimes.size() < 2) {
                return []; // Need at least two regimes
            };
            
            var detectedTransitions = Buffer.Buffer<RegimeTransition>(0);
            
            // Sort regimes by start time
            let sortedRegimes = Array.sort<MarketRegime>(
                Buffer.toArray(regimes),
                func(a, b) {
                    if (a.startTime < b.startTime) { #less }
                    else if (a.startTime > b.startTime) { #greater }
                    else { #equal }
                }
            );
            
            // Find transitions
            for (i in Iter.range(0, sortedRegimes.size() - 2)) {
                let fromRegime = sortedRegimes[i];
                let toRegime = sortedRegimes[i + 1];
                
                switch (fromRegime.endTime) {
                    case (null) { continue; }; // No end time
                    case (?endTime) {
                        // Calculate transition duration
                        let duration = toRegime.startTime - endTime;
                        
                        // Skip if there's a gap
                        if (duration > config.lookbackPeriod / 100) {
                            continue;
                        };
                        
                        // Create transition
                        let transition: RegimeTransition = {
                            fromRegimeId = fromRegime.id;
                            toRegimeId = toRegime.id;
                            transitionTime = endTime;
                            transitionDuration = duration;
                            transitionProbability = 0.8; // Placeholder
                            triggerTokens = []; // Would determine in real implementation
                            description = generateTransitionDescription(fromRegime, toRegime);
                        };
                        
                        detectedTransitions.add(transition);
                    };
                };
            };
            
            // Store transitions
            transitions := detectedTransitions;
            
            return Buffer.toArray(detectedTransitions);
        };
        
        // Generate description of transition between regimes
        private func generateTransitionDescription(from: MarketRegime, to: MarketRegime) : Text {
            var description = "Transition from " # from.label # " to " # to.label;
            
            // Check volatility changes
            if (to.volatility > from.volatility * 1.5) {
                description #= " with increasing volatility";
            } else if (to.volatility < from.volatility * 0.7) {
                description #= " with decreasing volatility";
            };
            
            // Check correlation changes
            if (to.avgCorrelation > from.avgCorrelation * 1.3) {
                description #= " and increasing asset correlation";
            } else if (to.avgCorrelation < from.avgCorrelation * 0.8) {
                description #= " and decreasing asset correlation";
            };
            
            return description;
        };
        
        // Get current market regime
        public func getCurrentRegime() : ?MarketRegime {
            switch (currentRegimeId) {
                case (null) { return null; };
                case (?id) {
                    for (regime in regimes.vals()) {
                        if (regime.id == id) {
                            return ?regime;
                        };
                    };
                    return null;
                };
            };
        };
        
        // Get all detected regimes
        public func getAllRegimes() : [MarketRegime] {
            return Buffer.toArray(regimes);
        };
        
        // Get all detected transitions
        public func getAllTransitions() : [RegimeTransition] {
            return Buffer.toArray(transitions);
        };
    };
    
    // Utility function to create MarketRegimeDetection with default config
    public func createDefaultRegimeDetector(
        correlationAnalysis: TokenCorr.TokenCorrelationAnalysis,
        clusterAnalysis: TokenCluster.TokenClusterAnalysis
    ) : MarketRegimeDetection {
        let defaultConfig: RegimeDetectionConfig = {
            lookbackPeriod = 90 * 24 * 60 * 60 * 1000000000; // 90 days in nanoseconds
            volatilityWindow = 14 * 24 * 60 * 60 * 1000000000; // 14 days in nanoseconds
            regimeChangeThreshold = 0.3;
        };
        
        return MarketRegimeDetection(defaultConfig, correlationAnalysis, clusterAnalysis);
    };
};
