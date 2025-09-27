// =========================================================================
// File: src/ai_canister/cross_chain_fee_optimization.mo
//
// Cross-Chain Fee Optimization Module for Polyglot.fi
// This module implements AI-driven fee optimization algorithms for cross-chain
// operations, including gas price prediction, fee strategies, timing optimization,
// and MEV protection across multiple blockchains.
//
// =========================================================================

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TrieMap "mo:base/TrieMap";

module {

    // =========================================================================
    // Types for Cross-Chain Fee Optimization
    // =========================================================================

    public type ChainId = Text;
    public type TokenSymbol = Text;
    
    public type GasPrice = {
        basePrice: Float;      // Base gas price (in native gas units)
        priorityPrice: Float;  // Priority fee (in native gas units)
        unit: Text;            // Gas price unit (e.g., "gwei", "lamports")
        usdPrice: Float;       // USD equivalent of gas price
        timestamp: Int;        // When this price was recorded
    };
    
    public type GasEstimation = {
        gasLimit: Nat;        // Estimated gas limit
        gasUsed: Nat;         // Estimated gas to be used
        confidence: Float;    // Confidence in estimation (0-1)
    };
    
    public type FeeStrategy = {
        #Aggressive;          // Higher fees for faster confirmation
        #Balanced;            // Medium fees for reasonable confirmation time
        #Economic;            // Lower fees for cost savings
        #Custom: Float;       // Custom multiplier for base fee (e.g., 1.2 = 120% of base fee)
    };
    
    public type FeeRecommendation = {
        chainId: ChainId;
        baseGasPrice: Float;
        recommendedGasPrice: Float;
        priorityFee: Float;
        gasUnit: Text;
        estimatedTimeSeconds: Int;
        usdCost: Float;
        confidence: Float;
        strategy: FeeStrategy;
        nextBlockProbability: Float;
        validityPeriodSeconds: Int;
        timestamp: Int;
    };
    
    public type ChainFeeHistory = {
        chainId: ChainId;
        baseFeeSeries: [(Int, Float)];  // Timestamp, base fee
        priorityFeeSeries: [(Int, Float)];  // Timestamp, priority fee
        blockTimesSeries: [(Int, Int)];  // Timestamp, block time (ms)
        lastUpdated: Int;
    };
    
    public type CrossChainFeeParams = {
        sourceChain: ChainId;
        destinationChain: ChainId;
        sourceGasPrice: Float;
        destGasPrice: Float;
        bridgeFee: Float;  // Bridge fee in USD
        relayerFee: Float;  // Relayer fee in USD
        protocolFee: Float;  // Protocol fee in USD
        totalUsdCost: Float;
        timestamp: Int;
    };
    
    public type CrossChainOperation = {
        sourceChain: ChainId;
        destinationChain: ChainId;
        sourceToken: TokenSymbol;
        destinationToken: TokenSymbol;
        amount: Float;
        estimatedUsdValue: Float;
        path: [HopInfo];  // Multi-hop path if applicable
    };
    
    public type HopInfo = {
        fromChain: ChainId;
        toChain: ChainId;
        fromToken: TokenSymbol;
        toToken: TokenSymbol;
        protocol: Text;
        estimatedGasUsed: Nat;
    };
    
    public type CrossChainFeeOptimizationResult = {
        operation: CrossChainOperation;
        recommendations: [ChainSpecificFeeRec];
        totalCost: Float;  // Total cost in USD
        savingsVsDefault: Float;  // Savings compared to default settings
        mevProtectionEnabled: Bool;
        timingRecommendation: TimingRecommendation;
        validityPeriodSeconds: Int;
        timestamp: Int;
    };
    
    public type ChainSpecificFeeRec = {
        chainId: ChainId;
        recommendedGasPrice: Float;
        priorityFee: Float;
        gasLimit: Nat;
        usdCost: Float;
        nextBlockProbability: Float;
    };
    
    public type TimingRecommendation = {
        #ExecuteNow;
        #Wait: Int;  // Wait for n seconds
        #SpecificTime: Int;  // Target specific timestamp
    };
    
    public type GasPredictionModel = {
        modelType: Text;  // "linear", "lstm", "ensemble", etc.
        weights: [[Float]];  // Model weights
        features: [Text];  // Feature names
        lastTrainingTime: Int;
        accuracy: Float;
        mse: Float;
    };
    
    public type FeeTimeSeries = {
        chainId: ChainId;
        timePoints: [Int];  // Timestamps
        baseFeePoints: [Float];  // Base fees at each timestamp
        priorityFeePoints: [Float];  // Priority fees at each timestamp
        blockTimePoints: [Int];  // Block times at each timestamp
    };
    
    public type TimingStrategy = {
        #MinimumFee;        // Execute when fees are lowest
        #FastConfirmation;  // Execute when confirmation is fastest
        #BalancedTiming;    // Balance between fee and confirmation time
        #AvoidCongestion;   // Avoid congested periods
    };
    
    public type MevProtectionParams = {
        enabled: Bool;
        protectionLevel: {
            #Standard;  // Basic MEV protection
            #Strong;    // Enhanced MEV protection
            #Maximum;   // Maximum MEV protection (higher cost)
        };
        privateTransaction: Bool;  // Use private transaction service if available
        estimatedCostIncrease: Float;  // As percentage of base cost
    };
    
    // Gas price oracle data
    public type GasOracle = {
        chainId: ChainId;
        timestamp: Int;
        slow: GasPrice;
        average: GasPrice;
        fast: GasPrice;
        source: Text;
        nextBlockFees: GasPrice;  // Fees needed to get included in next block
    };

    // =========================================================================
    // Core Cross-Chain Fee Optimization Functions
    // =========================================================================
    
    // Since this is a library module, we'll make these functions stateless
    // In a real implementation, storage would be handled by the calling actor
    
    // Initialize prediction models with some default weights
    private func initializeGasPredictionModels() {
        // Add some default models for common chains
        let chains = ["ETH", "BSC", "AVAX", "MATIC", "SOL", "ICP"];
        
        for (chain in chains.vals()) {
            let model: GasPredictionModel = {
                modelType = "ensemble";
                weights = [
                    [0.7, 0.2, 0.1, 0.4, -0.2, 0.3, 0.1, -0.1, 0.2],
                    [0.6, 0.3, 0.2, 0.3, -0.1, 0.2, 0.2, -0.2, 0.1]
                ];
                features = [
                    "time_of_day", 
                    "day_of_week", 
                    "recent_avg_base_fee", 
                    "recent_volatility", 
                    "blocks_since_fee_change",
                    "pending_tx_count",
                    "network_utilization",
                    "recent_block_time",
                    "bias"
                ];
                lastTrainingTime = Time.now() - 86400000000000;  // 1 day ago
                accuracy = 0.85;
                mse = 0.07;
            };
            
            // In a stateless library, we don't store this
            // The caller would store the returned model
        };
    };
    
    // Get current gas prices for a chain
    public func getCurrentGasPrices(chainId: ChainId) : GasOracle {
        // In a real implementation, this would query external APIs or use stored data
        // For now, we generate realistic gas prices based on the chain
        
        let timestamp = Time.now();
        
        let (baseUnit, basePrice, priorityPrice, usdMultiplier) = switch (chainId) {
            case "ETH" { ("gwei", 25.0, 1.5, 0.000000025); }; // ETH at ~$3500, 1 gwei = ~$0.0000035
            case "BSC" { ("gwei", 5.0, 0.0, 0.000000004); }; // BNB at ~$400, 1 gwei = ~$0.0000004
            case "AVAX" { ("nAVAX", 35.0, 2.0, 0.000000035); }; // AVAX at ~$35, 1 nAVAX = ~$0.000000035
            case "MATIC" { ("gwei", 50.0, 5.0, 0.000000001); }; // MATIC at ~$1, 1 gwei = ~$0.000000001
            case "SOL" { ("lamports", 0.00025, 0.0, 0.000001); }; // SOL at ~$70, 1 lamport = $0.000001
            case "ICP" { ("cycles", 0.0001, 0.0, 0.000001); }; // ICP at ~$120, approximated
            case _ { ("gwei", 10.0, 1.0, 0.000000010); }; // Default
        };
        
        // Add randomness to simulate market conditions
        let hashValue = Text.hash(chainId);
        let hashInt = Int.abs(Nat32.toNat(hashValue));
        let randomFactor = 1.0 + (Float.fromInt(hashInt % 40) - 20.0) / 100.0; // ±20%
        let basePriceWithNoise = basePrice * randomFactor;
        
        // Add time of day variation (more expensive during peak hours)
        let hour = (timestamp / 3600000000000) % 24;
        let peakFactor = if (hour >= 12 and hour <= 18) { 1.2 } else if (hour >= 8 and hour <= 22) { 1.1 } else { 0.9 };
        
        let finalBasePrice = basePriceWithNoise * peakFactor;
        let finalPriorityPrice = priorityPrice * randomFactor * peakFactor;
        
        // Calculate USD prices
        let slowUsd = (finalBasePrice * 0.8 + finalPriorityPrice * 0.5) * usdMultiplier * 21000.0; // For a simple transfer
        let avgUsd = (finalBasePrice + finalPriorityPrice) * usdMultiplier * 21000.0;
        let fastUsd = (finalBasePrice * 1.2 + finalPriorityPrice * 1.5) * usdMultiplier * 21000.0;
        let nextBlockUsd = (finalBasePrice * 1.5 + finalPriorityPrice * 2.0) * usdMultiplier * 21000.0;
        
        {
            chainId = chainId;
            timestamp = timestamp;
            slow = {
                basePrice = finalBasePrice * 0.8;
                priorityPrice = finalPriorityPrice * 0.5;
                unit = baseUnit;
                usdPrice = slowUsd;
                timestamp = timestamp;
            };
            average = {
                basePrice = finalBasePrice;
                priorityPrice = finalPriorityPrice;
                unit = baseUnit;
                usdPrice = avgUsd;
                timestamp = timestamp;
            };
            fast = {
                basePrice = finalBasePrice * 1.2;
                priorityPrice = finalPriorityPrice * 1.5;
                unit = baseUnit;
                usdPrice = fastUsd;
                timestamp = timestamp;
            };
            nextBlockFees = {
                basePrice = finalBasePrice * 1.5;
                priorityPrice = finalPriorityPrice * 2.0;
                unit = baseUnit;
                usdPrice = nextBlockUsd;
                timestamp = timestamp;
            };
            source = "Polyglot AI Oracle";
        }
    };
    
    // Recommend gas price based on strategy
    public func recommendFee(
        chainId: ChainId, 
        strategy: FeeStrategy
    ) : FeeRecommendation {

        
        let oracle = getCurrentGasPrices(chainId);
        
        let (baseGasPrice, priorityFee, estimatedTime, probability, usdCost) = switch (strategy) {
            case (#Economic) { 
                (
                    oracle.slow.basePrice, 
                    oracle.slow.priorityPrice, 
                    estimateConfirmationTime(chainId, oracle.slow.basePrice, oracle.slow.priorityPrice), 
                    0.6,
                    oracle.slow.usdPrice
                )
            };
            case (#Balanced) {
                (
                    oracle.average.basePrice, 
                    oracle.average.priorityPrice, 
                    estimateConfirmationTime(chainId, oracle.average.basePrice, oracle.average.priorityPrice), 
                    0.85,
                    oracle.average.usdPrice
                )
            };
            case (#Aggressive) {
                (
                    oracle.fast.basePrice, 
                    oracle.fast.priorityPrice, 
                    estimateConfirmationTime(chainId, oracle.fast.basePrice, oracle.fast.priorityPrice), 
                    0.95,
                    oracle.fast.usdPrice
                )
            };
            case (#Custom(multiplier)) {
                let customBase = oracle.average.basePrice * multiplier;
                let customPriority = oracle.average.priorityPrice * multiplier;
                (
                    customBase, 
                    customPriority, 
                    estimateConfirmationTime(chainId, customBase, customPriority), 
                    calculateNextBlockProbability(chainId, customBase, customPriority),
                    oracle.average.usdPrice * multiplier
                )
            };
        };
        
        {
            chainId = chainId;
            baseGasPrice = oracle.average.basePrice;
            recommendedGasPrice = baseGasPrice;
            priorityFee = priorityFee;
            gasUnit = oracle.average.unit;
            estimatedTimeSeconds = estimatedTime;
            usdCost = usdCost;
            confidence = 0.9;
            strategy = strategy;
            nextBlockProbability = probability;
            validityPeriodSeconds = 60;  // Valid for 60 seconds
            timestamp = oracle.timestamp;
        }
    };
    
    // Estimate gas for a cross-chain operation
    public func estimateGasForCrossChainOp(
        operation: CrossChainOperation
    ) : [ChainSpecificFeeRec] {

        
        // Create a buffer to store recommendations for each chain involved
        let recommendations = Buffer.Buffer<ChainSpecificFeeRec>(operation.path.size() + 2); // Source, dest, and intermediary chains
        
        // Add source chain
        let sourceOracle = getCurrentGasPrices(operation.sourceChain);
        recommendations.add({
            chainId = operation.sourceChain;
            recommendedGasPrice = sourceOracle.average.basePrice;
            priorityFee = sourceOracle.average.priorityPrice;
            gasLimit = estimateGasLimit(operation.sourceChain, "bridge_out");
            usdCost = sourceOracle.average.usdPrice;
            nextBlockProbability = 0.85;
        });
        
        // Add all path hops
        for (hop in operation.path.vals()) {
            let hopSourceOracle = getCurrentGasPrices(hop.fromChain);
            
            // Only add if not already added
            if (hop.fromChain != operation.sourceChain and not chainAlreadyInRecs(recommendations, hop.fromChain)) {
                recommendations.add({
                    chainId = hop.fromChain;
                    recommendedGasPrice = hopSourceOracle.average.basePrice;
                    priorityFee = hopSourceOracle.average.priorityPrice;
                    gasLimit = hop.estimatedGasUsed;
                    usdCost = hopSourceOracle.average.usdPrice * Float.fromInt(hop.estimatedGasUsed) / 21000.0;
                    nextBlockProbability = 0.85;
                });
            };
            
            // Add destination chain for this hop if not the final destination
            if (hop.toChain != operation.destinationChain and not chainAlreadyInRecs(recommendations, hop.toChain)) {
                let hopDestOracle = getCurrentGasPrices(hop.toChain);
                recommendations.add({
                    chainId = hop.toChain;
                    recommendedGasPrice = hopDestOracle.average.basePrice;
                    priorityFee = hopDestOracle.average.priorityPrice;
                    gasLimit = estimateGasLimit(hop.toChain, "intermediate");
                    usdCost = hopDestOracle.average.usdPrice;
                    nextBlockProbability = 0.85;
                });
            };
        };
        
        // Add destination chain if not already added
        if (not chainAlreadyInRecs(recommendations, operation.destinationChain)) {
            let destOracle = getCurrentGasPrices(operation.destinationChain);
            recommendations.add({
                chainId = operation.destinationChain;
                recommendedGasPrice = destOracle.average.basePrice;
                priorityFee = destOracle.average.priorityPrice;
                gasLimit = estimateGasLimit(operation.destinationChain, "bridge_in");
                usdCost = destOracle.average.usdPrice;
                nextBlockProbability = 0.85;
            });
        };
        
        Buffer.toArray(recommendations)
    };
    
    // Optimize fees for a cross-chain operation
    public func optimizeCrossChainFees(
        operation: CrossChainOperation,
        strategy: FeeStrategy,
        timing: TimingStrategy,
        mevProtection: MevProtectionParams
    ) : CrossChainFeeOptimizationResult {

        
        // Get base fee estimates
        let baseFeeRecs = estimateGasForCrossChainOp(operation);
        
        // Optimize based on strategy
        let strategyMultiplier = switch (strategy) {
            case (#Economic) { 0.8 };
            case (#Balanced) { 1.0 };
            case (#Aggressive) { 1.2 };
            case (#Custom(multiplier)) { multiplier };
        };
        
        // Apply optimization
        let optimizedRecs = Array.map<ChainSpecificFeeRec, ChainSpecificFeeRec>(
            baseFeeRecs,
            func(rec) {
                // Calculate optimized gas price
                let optimizedGasPrice = calculateOptimizedGasPrice(
                    rec.chainId, 
                    rec.recommendedGasPrice, 
                    strategyMultiplier,
                    timing
                );
                
                // Calculate optimized priority fee
                let optimizedPriorityFee = calculateOptimizedPriorityFee(
                    rec.chainId,
                    rec.priorityFee,
                    strategyMultiplier,
                    timing
                );
                
                // Get current oracle data
                let oracle = getCurrentGasPrices(rec.chainId);
                
                // Calculate USD cost with the optimized gas prices
                let gasUnitMultiplier = switch (rec.chainId) {
                    case "ETH" { 0.000000025 };
                    case "BSC" { 0.000000004 };
                    case "AVAX" { 0.000000035 };
                    case "MATIC" { 0.000000001 };
                    case "SOL" { 0.000001 };
                    case "ICP" { 0.000001 };
                    case _ { 0.000000010 };
                };
                
                let optimizedUsdCost = (optimizedGasPrice + optimizedPriorityFee) * 
                                      Float.fromInt(rec.gasLimit) * 
                                      gasUnitMultiplier;
                
                // Calculate probability of inclusion in next block
                let nextBlockProb = calculateNextBlockProbability(
                    rec.chainId,
                    optimizedGasPrice,
                    optimizedPriorityFee
                );
                
                // Create optimized recommendation
                {
                    rec with
                    recommendedGasPrice = optimizedGasPrice;
                    priorityFee = optimizedPriorityFee;
                    usdCost = optimizedUsdCost;
                    nextBlockProbability = nextBlockProb;
                }
            }
        );
        
        // Apply MEV protection if enabled
        let finalRecs = if (mevProtection.enabled) {
            applyMevProtection(optimizedRecs, operation, mevProtection.protectionLevel)
        } else {
            optimizedRecs
        };
        
        // Calculate total cost
        var totalCost = 0.0;
        for (rec in finalRecs.vals()) {
            totalCost += rec.usdCost;
        };
        
        // Calculate savings vs default
        var defaultCost = 0.0;
        for (rec in baseFeeRecs.vals()) {
            defaultCost += rec.usdCost;
        };
        
        let savingsVsDefault = defaultCost - totalCost;
        
        // Determine timing recommendation
        let timingRec = recommendTiming(operation, timing);
        
        // Create the final result
        {
            operation = operation;
            recommendations = finalRecs;
            totalCost = totalCost;
            savingsVsDefault = savingsVsDefault;
            mevProtectionEnabled = mevProtection.enabled;
            timingRecommendation = timingRec;
            validityPeriodSeconds = 60;
            timestamp = Time.now();
        }
    };
    
    // Record actual gas prices for future optimization
    public func recordGasPrice(
        chainId: ChainId,
        basePrice: Float,
        priorityPrice: Float,
        blockTimeMs: Int
    ) : () {
        let timestamp = Time.now();
        // In a module context, we can't maintain state
        // This would typically update a global fee history map
        Debug.print("Recorded gas price for " # chainId # ": base=" # Float.toText(basePrice) # ", priority=" # Float.toText(priorityPrice));
    };
        
    // Update gas prices and fees for a chain - returns updated history
    public func updateGasPrices(chainId: ChainId, basePrice: Float, priorityPrice: Float, blockTimeMs: Int, existingHistory: ?ChainFeeHistory) : ChainFeeHistory {
        let timestamp = Time.now();
        
        // Get existing history or create new one
        let history = switch (existingHistory) {
            case (?hist) { hist };
            case (null) {
                {
                    chainId = chainId;
                    baseFeeSeries = [];
                    priorityFeeSeries = [];
                    blockTimesSeries = [];
                    lastUpdated = timestamp;
                }
            };
        };        // Append new data points
        let baseFeeSeries = Buffer.fromArray<(Int, Float)>(history.baseFeeSeries);
        let priorityFeeSeries = Buffer.fromArray<(Int, Float)>(history.priorityFeeSeries);
        let blockTimesSeries = Buffer.fromArray<(Int, Int)>(history.blockTimesSeries);
        
        // Keep only last 1000 data points (remove oldest entries)
        while (baseFeeSeries.size() >= 1000) {
            let _ = baseFeeSeries.remove(0);
        };
        while (priorityFeeSeries.size() >= 1000) {
            let _ = priorityFeeSeries.remove(0);
        };
        while (blockTimesSeries.size() >= 1000) {
            let _ = blockTimesSeries.remove(0);
        };
        
        baseFeeSeries.add((timestamp, basePrice));
        priorityFeeSeries.add((timestamp, priorityPrice));
        blockTimesSeries.add((timestamp, blockTimeMs));
        
        // Return updated history
        {
            chainId = chainId;
            baseFeeSeries = Buffer.toArray(baseFeeSeries);
            priorityFeeSeries = Buffer.toArray(priorityFeeSeries);
            blockTimesSeries = Buffer.toArray(blockTimesSeries);
            lastUpdated = timestamp;
        }
    };
    
    // Get fee time series for analysis
    public func getGasPriceTimeSeries(
        gasHistory: TrieMap.TrieMap<ChainId, ChainFeeHistory>,
        chainId: ChainId, 
        hours: Nat
    ) : FeeTimeSeries {
        
        // Get history if available
        let history = switch (gasHistory.get(chainId)) {
            case (?hist) { hist };
            case (null) {
                // If no history, return empty series
                return {
                    chainId = chainId;
                    timePoints = [];
                    baseFeePoints = [];
                    priorityFeePoints = [];
                    blockTimePoints = [];
                };
            };
        };
        
        // Filter to requested time period
        let cutoffTime = Time.now() - Int.abs(hours) * 3600000000000;
        
        let timePoints = Buffer.Buffer<Int>(100);
        let baseFeePoints = Buffer.Buffer<Float>(100);
        let priorityFeePoints = Buffer.Buffer<Float>(100);
        let blockTimePoints = Buffer.Buffer<Int>(100);
        
        // Process base fee series
        for ((timestamp, fee) in history.baseFeeSeries.vals()) {
            if (timestamp >= cutoffTime) {
                timePoints.add(timestamp);
                baseFeePoints.add(fee);
            };
        };
        
        // Process priority fee series
        var i = 0;
        for ((timestamp, fee) in history.priorityFeeSeries.vals()) {
            if (timestamp >= cutoffTime) {
                if (i < timePoints.size()) {
                    priorityFeePoints.add(fee);
                };
                i += 1;
            };
        };
        
        // Process block time series
        i := 0;
        for ((timestamp, blockTime) in history.blockTimesSeries.vals()) {
            if (timestamp >= cutoffTime) {
                if (i < timePoints.size()) {
                    blockTimePoints.add(blockTime);
                };
                i += 1;
            };
        };
        
        // Return time series
        {
            chainId = chainId;
            timePoints = Buffer.toArray(timePoints);
            baseFeePoints = Buffer.toArray(baseFeePoints);
            priorityFeePoints = Buffer.toArray(priorityFeePoints);
            blockTimePoints = Buffer.toArray(blockTimePoints);
        }
    };
    
    // Get a sample cross-chain operation for demo purposes
    public func getSampleCrossChainOperation(
        sourceChain: ChainId,
        destinationChain: ChainId,
        token: TokenSymbol,
        amount: Float
    ) : CrossChainOperation {

        
        // Create a simple path
        let path = if (sourceChain == destinationChain) {
            // Direct transfer
            []
        } else {
            // Single hop through bridge
            [
                {
                    fromChain = sourceChain;
                    toChain = destinationChain;
                    fromToken = token;
                    toToken = token;
                    protocol = "Polyglot Bridge";
                    estimatedGasUsed = 250000;
                }
            ]
        };
        
        // Get token USD value
        let tokenUsdValue = getTokenUsdPrice(token);
        let totalUsdValue = amount * tokenUsdValue;
        
        {
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            sourceToken = token;
            destinationToken = token;
            amount = amount;
            estimatedUsdValue = totalUsdValue;
            path = path;
        }
    };
    
    // Get a sample complex cross-chain operation with multiple hops
    public func getSampleComplexOperation(
        sourceChain: ChainId,
        destinationChain: ChainId,
        sourceToken: TokenSymbol,
        destToken: TokenSymbol,
        amount: Float
    ) : CrossChainOperation {

        
        // Create a multi-hop path
        let path = if (sourceChain == destinationChain and sourceToken == destToken) {
            // Direct transfer (shouldn't happen in complex case)
            []
        } else if (sourceChain == destinationChain) {
            // Same chain, different token - use DEX
            [
                {
                    fromChain = sourceChain;
                    toChain = sourceChain;
                    fromToken = sourceToken;
                    toToken = destToken;
                    protocol = "Zenswap DEX";
                    estimatedGasUsed = 180000;
                }
            ]
        } else if (sourceToken == destToken) {
            // Different chain, same token - use bridge
            [
                {
                    fromChain = sourceChain;
                    toChain = destinationChain;
                    fromToken = sourceToken;
                    toToken = destToken;
                    protocol = "Wormhole Bridge";
                    estimatedGasUsed = 250000;
                }
            ]
        } else {
            // Different chain, different token - complex route
            [
                // First swap to a bridgeable token
                {
                    fromChain = sourceChain;
                    toChain = sourceChain;
                    fromToken = sourceToken;
                    toToken = "USDC";
                    protocol = "Zenswap DEX";
                    estimatedGasUsed = 180000;
                },
                // Bridge the token
                {
                    fromChain = sourceChain;
                    toChain = destinationChain;
                    fromToken = "USDC";
                    toToken = "USDC";
                    protocol = "Axelar Bridge";
                    estimatedGasUsed = 250000;
                },
                // Swap to target token
                {
                    fromChain = destinationChain;
                    toChain = destinationChain;
                    fromToken = "USDC";
                    toToken = destToken;
                    protocol = "Zenswap DEX";
                    estimatedGasUsed = 180000;
                }
            ]
        };
        
        // Get token USD value
        let tokenUsdValue = getTokenUsdPrice(sourceToken);
        let totalUsdValue = amount * tokenUsdValue;
        
        {
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            sourceToken = sourceToken;
            destinationToken = destToken;
            amount = amount;
            estimatedUsdValue = totalUsdValue;
            path = path;
        }
    };

    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    // Estimate confirmation time in seconds based on gas price
    private func estimateConfirmationTime(chainId: ChainId, baseGasPrice: Float, priorityFee: Float) : Int {
        // In a real implementation, this would use a prediction model
        // For now, use a simplified approach
        
        let oracle = getCurrentGasPrices(chainId);
        
        let baseRatio = baseGasPrice / oracle.average.basePrice;
        let priorityRatio = if (oracle.average.priorityPrice > 0.0) { 
            priorityFee / oracle.average.priorityPrice 
        } else { 
            1.0 
        };
        
        // Combine ratios with weights
        let combinedRatio = baseRatio * 0.7 + priorityRatio * 0.3;
        
        // Base times in seconds for different chains
        let baseTime = switch (chainId) {
            case "ETH" { 15 };  // Ethereum block time
            case "BSC" { 3 };   // BSC block time
            case "AVAX" { 3 };  // Avalanche block time
            case "MATIC" { 2 }; // Polygon block time
            case "SOL" { 1 };   // Solana block time
            case "ICP" { 2 };   // ICP block time (approximate)
            case _ { 5 };       // Default
        };
        
        // Apply ratio effect inversely (higher ratio = lower time)
        // For a standard fee (ratio = 1.0), expect confirmation in 2-3 blocks
        let blocks = if (combinedRatio >= 1.5) { 1 }
                  else if (combinedRatio >= 1.0) { 2 }
                  else if (combinedRatio >= 0.8) { 3 }
                  else if (combinedRatio >= 0.6) { 5 }
                  else { 10 };  // Very low fee
                  
        baseTime * blocks
    };
    
    // Calculate probability of inclusion in next block
    private func calculateNextBlockProbability(chainId: ChainId, gasPrice: Float, priorityFee: Float) : Float {
        let oracle = getCurrentGasPrices(chainId);
        
        // Calculate ratio to nextBlockFees
        let baseRatio = gasPrice / oracle.nextBlockFees.basePrice;
        let priorityRatio = if (oracle.nextBlockFees.priorityPrice > 0.0) { 
            priorityFee / oracle.nextBlockFees.priorityPrice 
        } else { 
            1.0 
        };
        
        // Combine ratios with weights
        let combinedRatio = baseRatio * 0.7 + priorityRatio * 0.3;
        
        // Calculate probability (sigmoid-like function)
        let probability = 1.0 / (1.0 + Float.exp(-10.0 * (combinedRatio - 0.5)));
        
        // Clamp to [0.1, 0.99] range
        Float.max(0.1, Float.min(0.99, probability))
    };
    
    // Estimate gas limit for different operations
    private func estimateGasLimit(chainId: ChainId, operationType: Text) : Nat {
        // Base gas values for common operations
        let baseValue = switch (operationType) {
            case "transfer" { 21000 };
            case "swap" { 150000 };
            case "bridge_out" { 250000 };
            case "bridge_in" { 200000 };
            case "intermediate" { 100000 };
            case _ { 100000 };
        };
        
        // Chain-specific multipliers
        let multiplier = switch (chainId) {
            case "ETH" { 1.0 };
            case "BSC" { 0.9 };
            case "AVAX" { 0.95 };
            case "MATIC" { 0.85 };
            case "SOL" { 0.1 }; // Different gas model
            case "ICP" { 0.2 }; // Different gas model
            case _ { 1.0 };
        };
        
        // Add safety margin
        let withSafety = Float.toInt(Float.fromInt(baseValue) * multiplier * 1.1);
        
        Int.abs(withSafety)
    };
    
    // Calculate optimized gas price based on strategy and timing
    private func calculateOptimizedGasPrice(
        chainId: ChainId, 
        baseGasPrice: Float, 
        strategyMultiplier: Float,
        timing: TimingStrategy
    ) : Float {
        // Get chain-specific oracle
        let oracle = getCurrentGasPrices(chainId);
        
        // Base adjustment from strategy
        let strategyAdjusted = baseGasPrice * strategyMultiplier;
        
        // Apply timing adjustment
        let timingMultiplier = switch (timing) {
            case (#MinimumFee) { 0.8 };
            case (#FastConfirmation) { 1.2 };
            case (#BalancedTiming) { 1.0 };
            case (#AvoidCongestion) { 1.1 };
        };
        
        // Apply time-of-day factor
        let hour = (Time.now() / 3600000000000) % 24;
        let timeOfDayFactor = getTimeOfDayFactor(hour);
        
        // Calculate final price
        let finalPrice = strategyAdjusted * timingMultiplier * timeOfDayFactor;
        
        // Ensure price is not below chain minimum
        getMinimumGasPrice(chainId, finalPrice)
    };
    
    // Calculate optimized priority fee
    private func calculateOptimizedPriorityFee(
        chainId: ChainId, 
        basePriorityFee: Float, 
        strategyMultiplier: Float,
        timing: TimingStrategy
    ) : Float {
        // Some chains don't use priority fees
        if (basePriorityFee == 0.0) {
            return 0.0;
        };
        
        // Apply strategy adjustment
        let strategyAdjusted = basePriorityFee * strategyMultiplier;
        
        // Apply timing adjustment
        let timingMultiplier = switch (timing) {
            case (#MinimumFee) { 0.7 };
            case (#FastConfirmation) { 1.3 };
            case (#BalancedTiming) { 1.0 };
            case (#AvoidCongestion) { 1.2 };
        };
        
        // Apply time-of-day factor
        let hour = (Time.now() / 3600000000000) % 24;
        let timeOfDayFactor = getTimeOfDayFactor(hour);
        
        strategyAdjusted * timingMultiplier * timeOfDayFactor
    };
    
    // Apply MEV protection adjustments
    private func applyMevProtection(
        recommendations: [ChainSpecificFeeRec], 
        operation: CrossChainOperation, 
        protectionLevel: { #Standard; #Strong; #Maximum }
    ) : [ChainSpecificFeeRec] {
        // Calculate protection multiplier based on level
        let protectionMultiplier = switch (protectionLevel) {
            case (#Standard) { 1.05 }; // 5% increase
            case (#Strong) { 1.1 };    // 10% increase
            case (#Maximum) { 1.2 };   // 20% increase
        };
        
        // Only apply to EVM chains where MEV is a concern
        Array.map<ChainSpecificFeeRec, ChainSpecificFeeRec>(
            recommendations,
            func(rec) {
                // Check if this is an EVM chain with MEV concerns
                let isMevChain = switch (rec.chainId) {
                    case "ETH" { true };
                    case "BSC" { true };
                    case "AVAX" { true };
                    case "MATIC" { true };
                    case _ { false };
                };
                
                if (isMevChain) {
                    // Apply protection multiplier to gas price
                    let protectedGasPrice = rec.recommendedGasPrice * protectionMultiplier;
                    let protectedPriorityFee = rec.priorityFee * protectionMultiplier;
                    
                    // Update USD cost proportionally
                    let protectedUsdCost = rec.usdCost * protectionMultiplier;
                    
                    // Update probability based on new gas price
                    let protectedProbability = calculateNextBlockProbability(
                        rec.chainId, 
                        protectedGasPrice, 
                        protectedPriorityFee
                    );
                    
                    {
                        rec with
                        recommendedGasPrice = protectedGasPrice;
                        priorityFee = protectedPriorityFee;
                        usdCost = protectedUsdCost;
                        nextBlockProbability = protectedProbability;
                    }
                } else {
                    rec
                }
            }
        )
    };
    
    // Recommend optimal timing for transaction
    private func recommendTiming(
        operation: CrossChainOperation,
        strategy: TimingStrategy
    ) : TimingRecommendation {
        // Current hour (UTC)
        let hour = (Time.now() / 3600000000000) % 24;
        
        switch (strategy) {
            case (#MinimumFee) {
                // Find lowest fee period (usually early morning UTC)
                // If currently in high-fee period, recommend waiting
                if (hour >= 12 and hour <= 20) {
                    // Calculate seconds until 3 AM UTC (low fee period)
                    let currentHourSeconds = (Time.now() / 1000000000) % (24 * 3600);
                    let targetHourSeconds = 3 * 3600; // 3 AM in seconds
                    
                    let waitSeconds = if (currentHourSeconds < targetHourSeconds) {
                        targetHourSeconds - currentHourSeconds
                    } else {
                        (24 * 3600) - currentHourSeconds + targetHourSeconds
                    };
                    
                    #Wait(waitSeconds)
                } else {
                    #ExecuteNow
                }
            };
            case (#FastConfirmation) {
                // Always execute immediately for fast confirmation
                #ExecuteNow
            };
            case (#BalancedTiming) {
                // Avoid peak periods, otherwise execute now
                if (hour >= 14 and hour <= 16) {
                    // Peak period, wait 1-2 hours
                    #Wait(3600 + (Time.now() % 3600))
                } else {
                    #ExecuteNow
                }
            };
            case (#AvoidCongestion) {
                // Check chain-specific congestion
                let sourceChainCongested = isChainCongested(operation.sourceChain);
                let destChainCongested = isChainCongested(operation.destinationChain);
                
                if (sourceChainCongested or destChainCongested) {
                    // Recommend waiting during congestion
                    #Wait(1800 + (Time.now() % 1800)) // 30-60 minutes
                } else {
                    #ExecuteNow
                }
            };
        }
    };
    
    // Check if chain is congested
    private func isChainCongested(chainId: ChainId) : Bool {
        // In a real implementation, this would check on-chain metrics
        // For now, use a time-based approximation
        
        let hour = (Time.now() / 3600000000000) % 24;
        
        // Chains have different peak periods
        switch (chainId) {
            case "ETH" { hour >= 13 and hour <= 19 };
            case "BSC" { (hour >= 2 and hour <= 5) or (hour >= 14 and hour <= 18) };
            case "AVAX" { hour >= 15 and hour <= 20 };
            case "MATIC" { hour >= 12 and hour <= 18 };
            case "SOL" { hour >= 14 and hour <= 19 };
            case "ICP" { false }; // Less congestion
            case _ { hour >= 14 and hour <= 18 };
        }
    };
    
    // Get time of day factor for gas price adjustment
    private func getTimeOfDayFactor(hour: Int) : Float {
        // Higher factors during peak hours
        if (hour >= 14 and hour <= 18) { 1.2 }      // Peak hours
        else if (hour >= 9 and hour <= 22) { 1.1 }  // Business hours
        else if (hour >= 6 and hour <= 9) { 1.0 }   // Morning
        else { 0.9 }                                // Night/early morning
    };
    
    // Ensure gas price is not below chain minimum
    private func getMinimumGasPrice(chainId: ChainId, price: Float) : Float {
        let minimum = switch (chainId) {
            case "ETH" { 1.0 };  // 1 gwei minimum
            case "BSC" { 3.0 };  // 3 gwei minimum
            case "AVAX" { 25.0 }; // 25 nAVAX minimum
            case "MATIC" { 30.0 }; // 30 gwei minimum
            case "SOL" { 0.00001 }; // Minimum lamports
            case "ICP" { 0.00001 }; // Minimum cycles equivalent
            case _ { 1.0 };
        };
        
        Float.max(minimum, price)
    };
    
    // Get token USD price
    private func getTokenUsdPrice(token: TokenSymbol) : Float {
        switch (token) {
            case "ETH" { 3400.0 };
            case "BTC" { 58000.0 };
            case "USDC" { 1.0 };
            case "USDT" { 1.0 };
            case "ICP" { 125.0 };
            case "AVAX" { 32.0 };
            case "MATIC" { 0.95 };
            case "SOL" { 72.0 };
            case "BNB" { 400.0 };
            case "ATOM" { 9.0 };
            case "DOT" { 15.0 };
            case _ { 10.0 }; // Default price for unknown tokens
        }
    };
    
    // Check if chain is already in recommendations list
    private func chainAlreadyInRecs(recommendations: Buffer.Buffer<ChainSpecificFeeRec>, chainId: ChainId) : Bool {
        for (rec in recommendations.vals()) {
            if (rec.chainId == chainId) {
                return true;
            };
        };
        
        false
    };
    
    // =========================================================================
    // Public Demo and Testing Functions
    // =========================================================================
    
    // Get fee comparison for all supported chains
    public func getFeeComparisonAllChains() : [(ChainId, FeeRecommendation, FeeRecommendation, FeeRecommendation)] {
        let chains = ["ETH", "BSC", "AVAX", "MATIC", "SOL", "ICP"];
        
        Array.map<ChainId, (ChainId, FeeRecommendation, FeeRecommendation, FeeRecommendation)>(
            chains,
            func(chain) {
                let slow = recommendFee(chain, #Economic);
                let average = recommendFee(chain, #Balanced);
                let fast = recommendFee(chain, #Aggressive);
                
                (chain, slow, average, fast)
            }
        )
    };
    
    // Get optimal fee strategy based on urgency and amount
    public func getOptimalFeeStrategy(
        chainId: ChainId,
        usdValue: Float,
        urgency: { #High; #Medium; #Low }
    ) : FeeStrategy {
        // Higher value transactions can afford higher fees
        // Lower value transactions should be more economical
        
        let valueFactor = if (usdValue > 10000.0) { 1.2 }
                       else if (usdValue > 1000.0) { 1.1 }
                       else if (usdValue > 100.0) { 1.0 }
                       else { 0.9 };
        
        // Urgency determines base strategy
        let urgencyStrategy = switch (urgency) {
            case (#High) { #Aggressive };
            case (#Medium) { #Balanced };
            case (#Low) { #Economic };
        };
        
        // Apply value factor
        switch (urgencyStrategy) {
            case (#Aggressive) { #Custom(1.2 * valueFactor) };
            case (#Balanced) { #Custom(1.0 * valueFactor) };
            case (#Economic) { #Custom(0.8 * valueFactor) };
        }
    };
    
    // Get a comprehensive fee optimization demo
    public func getFeeOptimizationDemo(
        sourceChain: ChainId,
        destinationChain: ChainId,
        sourceToken: TokenSymbol,
        destToken: TokenSymbol,
        amount: Float
    ) : CrossChainFeeOptimizationResult {
        // Create a complex operation with multiple hops
        let operation = getSampleComplexOperation(
            sourceChain,
            destinationChain,
            sourceToken,
            destToken,
            amount
        );
        
        // Use a balanced strategy for the demo
        optimizeCrossChainFees(
            operation,
            #Balanced,
            #BalancedTiming,
            {
                enabled = true;
                protectionLevel = #Standard;
                privateTransaction = false;
                estimatedCostIncrease = 5.0;
            }
        )
    };
    
    // Get MEV protection analysis for a transfer
    public func getMevProtectionAnalysis(
        sourceChain: ChainId,
        token: TokenSymbol,
        amount: Float
    ) : {
        withoutProtection: Float;
        withStandardProtection: Float;
        withStrongProtection: Float;
        withMaximumProtection: Float;
        recommendedLevel: { #Standard; #Strong; #Maximum; #None };
    } {
        // Only relevant for EVM chains
        let isEvmChain = switch (sourceChain) {
            case "ETH" { true };
            case "BSC" { true };
            case "AVAX" { true };
            case "MATIC" { true };
            case _ { false };
        };
        
        if (not isEvmChain) {
            {
                withoutProtection = 0.0;
                withStandardProtection = 0.0;
                withStrongProtection = 0.0;
                withMaximumProtection = 0.0;
                recommendedLevel = #None;
            }
        } else {
        
        // Get base cost
        let oracle = getCurrentGasPrices(sourceChain);
        let baseCost = oracle.average.usdPrice;
        
        // Calculate costs with different protection levels
        let standardCost = baseCost * 1.05;
        let strongCost = baseCost * 1.1;
        let maximumCost = baseCost * 1.2;
        
        // Determine recommendation based on token and amount
        let tokenValue = amount * getTokenUsdPrice(token);
        let recommendedLevel = if (tokenValue > 10000.0) {
            #Maximum
        } else if (tokenValue > 1000.0) {
            #Strong
        } else if (tokenValue > 100.0) {
            #Standard
        } else {
            #None
        };
        
        {
            withoutProtection = baseCost;
            withStandardProtection = standardCost;
            withStrongProtection = strongCost;
            withMaximumProtection = maximumCost;
            recommendedLevel = recommendedLevel;
        }
        }
    };
    
    // Get timing analysis for a cross-chain operation
    public func getTimingAnalysisForChain(chainId: ChainId) : {
        currentHour: Int;
        congestionLevel: Text;
        bestExecutionWindow: { #Now; #SpecificHour: Int };
        worstExecutionWindow: { #Now; #SpecificHour: Int };
        feeDifference: Float;
    } {
        let currentHour = Int.abs((Time.now() / 3600000000000) % 24);
        
        // Get best and worst hours for this chain
        let (bestHour, worstHour) = getBestWorstHours(chainId);
        
        // Get congestion description
        let congestion = if (isChainCongested(chainId)) {
            "High - Consider delaying non-urgent transactions"
        } else {
            "Normal - Good time for transactions"
        };
        
        // Calculate fee difference between best and worst times
        let oracle = getCurrentGasPrices(chainId);
        let currentFee = oracle.average.usdPrice;
        
        // Estimate fee at best/worst hours (simplified)
        let bestHourFactor = getTimeOfDayFactor(bestHour);
        let worstHourFactor = getTimeOfDayFactor(worstHour);
        
        let feeDiff = (worstHourFactor - bestHourFactor) * 100.0;
        
        {
            currentHour = currentHour;
            congestionLevel = congestion;
            bestExecutionWindow = if (bestHour == currentHour) { #Now } else { #SpecificHour(bestHour) };
            worstExecutionWindow = if (worstHour == currentHour) { #Now } else { #SpecificHour(worstHour) };
            feeDifference = feeDiff; // Percentage difference
        }
    };
    
    // Get best and worst hours for transactions
    private func getBestWorstHours(chainId: ChainId) : (Int, Int) {
        switch (chainId) {
            case "ETH" { (4, 16) };  // Best: 4 AM UTC, Worst: 4 PM UTC
            case "BSC" { (22, 3) };  // Best: 10 PM UTC, Worst: 3 AM UTC
            case "AVAX" { (5, 17) }; // Best: 5 AM UTC, Worst: 5 PM UTC
            case "MATIC" { (3, 15) }; // Best: 3 AM UTC, Worst: 3 PM UTC
            case "SOL" { (4, 16) };  // Best: 4 AM UTC, Worst: 4 PM UTC
            case "ICP" { (4, 16) };  // Best: 4 AM UTC, Worst: 4 PM UTC
            case _ { (4, 16) };      // Default
        }
    };
};
