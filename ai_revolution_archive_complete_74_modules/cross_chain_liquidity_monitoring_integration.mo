// =========================================================================
// File: src/ai_canister/cross_chain_liquidity_monitoring_integration.mo
//
// Cross-Chain Liquidity Monitoring Integration Module for Zenswap AI
// This module provides integration between the liquidity monitoring system
// and other AI components of the Polyglot.fi ecosystem.
//
// =========================================================================

import CrossChainLiquidityMonitoring "./cross_chain_liquidity_monitoring";
import CrossChainDataCollection "./cross_chain_data_collection";
import CrossChainRelationshipMapping "./cross_chain_relationship_mapping";
import BridgePerformancePrediction "./bridge_performance_prediction";
import AnomalyDetection "./anomaly_detection";

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
    // =========================================================================
    // Integration Types
    // =========================================================================

    // Enhanced liquidity recommendation that combines data from multiple systems
    public type EnhancedLiquidityRecommendation = {
        tokenSymbol: Text;                          // Token symbol
        chainId: Text;                              // Chain ID
        bestLiquidityPools: [PoolRecommendation];   // Best liquidity pools
        bestBridgeRoutes: [BridgeRouteRecommendation]; // Best bridge routes
        liquidityHealthScore: Float;                // Overall liquidity health score (0-1)
        anomalyWarnings: [Text];                    // Any detected anomalies
        recommendationTimestamp: Int;               // When this recommendation was generated
        confidenceScore: Float;                     // Confidence in recommendation (0-1)
    };

    // Recommended pool for liquidity
    public type PoolRecommendation = {
        poolId: Text;                               // Pool ID
        protocol: Text;                             // Protocol name (e.g., Uniswap, Curve)
        impermanentLossRisk: Float;                 // Risk of impermanent loss (0-1)
        estimatedApy: Float;                        // Estimated APY
        liquidityScore: Float;                      // Liquidity score (0-1)
        riskScore: Float;                           // Risk score (0-1)
        recommendationReason: Text;                 // Reason for recommendation
    };

    // Recommended bridge route for liquidity
    public type BridgeRouteRecommendation = {
        sourceChain: Text;                          // Source chain
        destinationChain: Text;                     // Destination chain
        bridges: [Text];                            // Bridge protocols in this route
        liquidityScore: Float;                      // Liquidity score (0-1) 
        efficiencyScore: Float;                     // Efficiency score (0-1)
        costScore: Float;                           // Cost score (0-1, higher is better/cheaper)
        securityScore: Float;                       // Security score (0-1)
        timeScore: Float;                           // Time score (0-1, higher is faster)
        overallScore: Float;                        // Overall score (0-1)
    };

    // Liquidity action recommendation types
    public type LiquidityActionType = {
        #AddLiquidity;                              // Add liquidity to a pool
        #RemoveLiquidity;                           // Remove liquidity from a pool
        #RebalanceLiquidity;                        // Rebalance liquidity across chains
        #ArbitrageOpportunity;                      // Arbitrage opportunity
        #MigrateToNewPool;                          // Migrate to a different pool
        #SplitLiquidity;                            // Split liquidity across multiple pools
        #ConsolidateLiquidity;                      // Consolidate liquidity from multiple pools
        #AvoidBridge;                               // Avoid a specific bridge
        #OptimizeGasFees;                           // Optimize gas fees for liquidity operations
    };

    // Comprehensive liquidity health report
    public type LiquidityHealthReport = {
        tokenId: Text;                              // Token identifier
        timestamp: Int;                             // Report timestamp
        overallHealth: Float;                       // Overall health score (0-1)
        chainDistribution: [(Text, Float)];         // Distribution across chains
        fragmentation: Float;                       // Liquidity fragmentation score (0-1)
        vulnerabilities: [Text];                    // Identified vulnerabilities
        opportunityScore: Float;                    // Opportunity score (0-1)
        recommendations: [Text];                    // Recommended actions
        trends: {                                   // Trends in key metrics
            tvlTrend: Float;                        // TVL change rate
            utilizationTrend: Float;                // Utilization change rate
            fragmentationTrend: Float;              // Fragmentation change rate
        };
    };

    // =========================================================================
    // Integration Functions
    // =========================================================================

    // Generate enhanced liquidity recommendations
    public func generateEnhancedLiquidityRecommendation(
        tokenSymbol: Text,
        chainId: Text
    ) : EnhancedLiquidityRecommendation {
        // Get data from multiple systems
        let liquiditySystem = CrossChainLiquidityMonitoring.generateDemoSystem();
        let tokenLiquidity = CrossChainLiquidityMonitoring.getTokenLiquidityStatus(liquiditySystem, tokenSymbol);
        
        // Create pool recommendations
        let poolRecs = Buffer.Buffer<PoolRecommendation>(3);
        let topPools = CrossChainLiquidityMonitoring.getTopLiquidityPools(liquiditySystem, 5);
        
        for (pool in topPools.vals()) {
            var isRelevantPool = false;
            
            // Check if this pool contains our token
            for (token in pool.tokens.vals()) {
                if (token.tokenSymbol == tokenSymbol) {
                    isRelevantPool := true;
                };
            };
            
            if (isRelevantPool and pool.chainId == chainId) {
                // Calculate some recommendation metrics
                let impermanentLossRisk = calculateImpermanentLossRisk(pool);
                let estimatedApy = Option.get(pool.apy, 0.05); // Default to 5% if not available
                let liquidityScore = pool.totalValueLocked / 1000000.0; // Normalize by million
                let liquidityScore_capped = Float.min(liquidityScore, 1.0); // Cap at 1.0
                let riskScore = 1.0 - (impermanentLossRisk * 0.5 + (1.0 - liquidityScore_capped) * 0.5);
                
                poolRecs.add({
                    poolId = pool.poolId;
                    protocol = pool.protocol;
                    impermanentLossRisk = impermanentLossRisk;
                    estimatedApy = estimatedApy;
                    liquidityScore = liquidityScore_capped;
                    riskScore = riskScore;
                    recommendationReason = generateRecommendationReason(pool, riskScore, estimatedApy);
                });
                
                if (poolRecs.size() >= 3) break;
            };
        };
        
        // Create bridge route recommendations
        let bridgeRecs = Buffer.Buffer<BridgeRouteRecommendation>(3);
        let bridgeRoutes = generateBridgeRouteRecommendations(liquiditySystem, chainId);
        
        for (route in bridgeRoutes.vals()) {
            bridgeRecs.add(route);
            if (bridgeRecs.size() >= 3) break;
        };
        
        // Check for anomalies
        let anomalyWarnings = detectLiquidityAnomalies(liquiditySystem, tokenSymbol, chainId);
        
        // Generate the overall recommendation
        {
            tokenSymbol = tokenSymbol;
            chainId = chainId;
            bestLiquidityPools = Buffer.toArray(poolRecs);
            bestBridgeRoutes = Buffer.toArray(bridgeRecs);
            liquidityHealthScore = calculateOverallLiquidityHealth(
                liquiditySystem, tokenSymbol, chainId);
            anomalyWarnings = anomalyWarnings;
            recommendationTimestamp = Time.now();
            confidenceScore = 0.85; // High confidence based on multiple data sources
        }
    };
    
    // Calculate risk of impermanent loss based on pool characteristics
    private func calculateImpermanentLossRisk(pool: CrossChainLiquidityMonitoring.LiquidityPool) : Float {
        // Higher risk for volatile pairs, lower for stable pairs
        switch (pool.poolType) {
            case (#StableSwap) { return 0.1 };  // Lowest IL risk
            case (#ConstantProduct) { return 0.5 };  // Medium IL risk
            case (#ConcentratedLiquidity) { return 0.4 };  // Medium-low IL risk
            case (#WeightedPool) { return 0.6 };  // Medium-high IL risk
            case _ { return 0.5 };  // Default medium risk
        };
    };
    
    // Generate a human-readable recommendation reason
    private func generateRecommendationReason(
        pool: CrossChainLiquidityMonitoring.LiquidityPool, 
        riskScore: Float,
        estimatedApy: Float
    ) : Text {
        if (riskScore > 0.8) {
            return "High liquidity, low risk pool with good returns of " # Float.toText(estimatedApy * 100) # "% APY";
        } else if (riskScore > 0.6) {
            return "Balanced risk-return profile with " # Float.toText(estimatedApy * 100) # "% estimated APY";
        } else if (estimatedApy > 0.15) {
            return "Higher risk pool but with attractive returns of " # Float.toText(estimatedApy * 100) # "% APY";
        } else {
            return "Consider only for specific trading strategies, moderate returns of " # Float.toText(estimatedApy * 100) # "% APY";
        };
    };
    
    // Generate bridge route recommendations
    private func generateBridgeRouteRecommendations(
        system: CrossChainLiquidityMonitoring.LiquidityMonitoringSystem,
        sourceChain: Text
    ) : [BridgeRouteRecommendation] {
        let recommendations = Buffer.Buffer<BridgeRouteRecommendation>(5);
        let destinationChains = ["ETH", "BSC", "AVAX", "MATIC", "SOL", "ICP"];
        
        for (destChain in destinationChains.vals()) {
            if (destChain != sourceChain) {
                let bridges = CrossChainLiquidityMonitoring.getBridgeStatus(system, sourceChain, destChain);
                
                if (bridges.size() > 0) {
                    // Find the best bridge for this route
                    var bestBridge = bridges[0];
                    var bestHealthScore = bestBridge.healthScore;
                    
                    for (i in Iter.range(1, bridges.size() - 1)) {
                        if (i < bridges.size() and bridges[i].healthScore > bestHealthScore) {
                            bestBridge := bridges[i];
                            bestHealthScore := bridges[i].healthScore;
                        };
                    };
                    
                    // Calculate scores
                    let liquidityScore = bestBridge.liquidity.totalValueLockedUsd / 10000000.0; // Normalize
                    let liquidityScore_capped = Float.min(liquidityScore, 1.0); // Cap at 1.0
                    
                    let efficiencyScore = bestBridge.healthScore;
                    
                    let costScore = 1.0 - (bestBridge.metrics.averageFee / 50.0); // Normalize
                    let costScore_capped = Float.max(0.0, Float.min(costScore, 1.0)); // Cap between 0-1
                    
                    let securityScore = bestBridge.metrics.successRate24h;
                    
                    let timeScore = 1.0 - (Float.fromInt(bestBridge.metrics.averageTransferTime) / 3600.0); // Normalize by hour
                    let timeScore_capped = Float.max(0.1, Float.min(timeScore, 1.0)); // Cap between 0.1-1
                    
                    let overallScore = (liquidityScore_capped * 0.25 + 
                                      efficiencyScore * 0.2 + 
                                      costScore_capped * 0.2 + 
                                      securityScore * 0.25 + 
                                      timeScore_capped * 0.1);
                    
                    recommendations.add({
                        sourceChain = sourceChain;
                        destinationChain = destChain;
                        bridges = [bestBridge.bridgeName];
                        liquidityScore = liquidityScore_capped;
                        efficiencyScore = efficiencyScore;
                        costScore = costScore_capped;
                        securityScore = securityScore;
                        timeScore = timeScore_capped;
                        overallScore = overallScore;
                    });
                };
            };
        };
        
        // Sort by overall score
        let recArray = Buffer.toArray(recommendations);
        Array.sort(recArray, func(a: BridgeRouteRecommendation, b: BridgeRouteRecommendation) : {#less; #equal; #greater} {
            if (a.overallScore > b.overallScore) {
                #less
            } else if (a.overallScore < b.overallScore) {
                #greater
            } else {
                #equal
            };
        })
    };
    
    // Detect liquidity anomalies for a specific token and chain
    private func detectLiquidityAnomalies(
        system: CrossChainLiquidityMonitoring.LiquidityMonitoringSystem,
        tokenSymbol: Text,
        chainId: Text
    ) : [Text] {
        let warnings = Buffer.Buffer<Text>(5);
        
        // Check if token exists in our system
        switch (CrossChainLiquidityMonitoring.getTokenLiquidityStatus(system, tokenSymbol)) {
            case (null) {
                warnings.add("Token not found in liquidity monitoring system.");
                return Buffer.toArray(warnings);
            };
            case (?tokenLiquidity) {
                // Check for chain-specific liquidity
                var chainLiqFound = false;
                var chainLiquidityUsd = 0.0;
                
                for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                    if (chainLiq.chainId == chainId) {
                        chainLiqFound := true;
                        chainLiquidityUsd := chainLiq.liquidityUsd;
                    };
                };
                
                if (not chainLiqFound) {
                    warnings.add("No liquidity found for " # tokenSymbol # " on " # chainId # ".");
                    return Buffer.toArray(warnings);
                };
                
                // Check for low liquidity
                if (chainLiquidityUsd < 100000.0) {
                    warnings.add("Low liquidity warning: Only $" # Float.toText(chainLiquidityUsd) # 
                                " available for " # tokenSymbol # " on " # chainId # ".");
                };
                
                // Check for liquidity concentration
                if (tokenLiquidity.distribution.size() > 0) {
                    let maxDist = Array.foldLeft<Float, Float>(
                        tokenLiquidity.distribution, 0.0, Float.max);
                    
                    if (maxDist > 0.8) {
                        warnings.add("Liquidity concentration warning: " # Float.toText(maxDist * 100) # 
                                    "% of " # tokenSymbol # " liquidity is concentrated on a single chain.");
                    };
                };
                
                // Check bridges
                for (bridge in tokenLiquidity.bridgeConnections.vals()) {
                    if ((bridge.sourceChain == chainId or bridge.destChain == chainId) and
                        bridge.utilizationRate > 0.9) {
                        warnings.add("High bridge utilization (" # Float.toText(bridge.utilizationRate * 100) # 
                                    "%) on " # bridge.bridgeProtocol # " between " # 
                                    bridge.sourceChain # " and " # bridge.destChain # ".");
                    };
                };
            };
        };
        
        // Check for relevant alerts in the system
        for (alert in system.alerts.vals()) {
            switch (alert.tokenId) {
                case (?alertToken) {
                    if (alertToken == tokenSymbol) {
                        warnings.add(alert.alertType.toText() # " alert: " # alert.description);
                    };
                };
                case (_) {};
            };
            
            switch (alert.chainId) {
                case (?alertChain) {
                    if (alertChain == chainId) {
                        warnings.add(alert.alertType.toText() # " alert on " # chainId # ": " # alert.description);
                    };
                };
                case (_) {};
            };
        };
        
        Buffer.toArray(warnings)
    };
    
    // Calculate overall liquidity health score
    private func calculateOverallLiquidityHealth(
        system: CrossChainLiquidityMonitoring.LiquidityMonitoringSystem,
        tokenSymbol: Text,
        chainId: Text
    ) : Float {
        // Default to medium health if we can't calculate
        var healthScore = 0.5;
        
        switch (CrossChainLiquidityMonitoring.getTokenLiquidityStatus(system, tokenSymbol)) {
            case (null) {
                return healthScore;
            };
            case (?tokenLiquidity) {
                // Find chain-specific metrics
                for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                    if (chainLiq.chainId == chainId) {
                        // Calculate health based on multiple factors
                        
                        // Liquidity factor (0-1)
                        let liquidityFactor = Float.min(chainLiq.liquidityUsd / 1000000.0, 1.0);
                        
                        // Volume factor (0-1)
                        let volumeFactor = Float.min(chainLiq.volume24h / chainLiq.liquidityUsd, 1.0);
                        
                        // Market share factor (0-1)
                        let marketShareFactor = chainLiq.marketShare;
                        
                        // Bridge connection factor (0-1)
                        var bridgeConnectionFactor = 0.5; // Default
                        var bridgeConnectionCount = 0;
                        
                        for (bridge in tokenLiquidity.bridgeConnections.vals()) {
                            if (bridge.sourceChain == chainId or bridge.destChain == chainId) {
                                bridgeConnectionCount += 1;
                                bridgeConnectionFactor += (1.0 - bridge.bridgingFee) * 0.1;
                            };
                        };
                        
                        bridgeConnectionFactor := Float.min(bridgeConnectionFactor, 1.0);
                        
                        // Calculate weighted health score
                        healthScore := liquidityFactor * 0.4 + 
                                    volumeFactor * 0.2 + 
                                    marketShareFactor * 0.2 + 
                                    bridgeConnectionFactor * 0.2;
                    };
                };
            };
        };
        
        // Cap between 0-1
        Float.max(0.0, Float.min(healthScore, 1.0))
    };
    
    // Generate a comprehensive liquidity health report
    public func generateLiquidityHealthReport(tokenSymbol: Text) : LiquidityHealthReport {
        let system = CrossChainLiquidityMonitoring.generateDemoSystem();
        var overallHealth = 0.0;
        let chainDistribution = Buffer.Buffer<(Text, Float)>(5);
        var fragmentation = 0.5; // Default medium fragmentation
        let vulnerabilities = Buffer.Buffer<Text>(3);
        var opportunityScore = 0.0;
        let recommendations = Buffer.Buffer<Text>(3);
        
        switch (CrossChainLiquidityMonitoring.getTokenLiquidityStatus(system, tokenSymbol)) {
            case (null) {
                return {
                    tokenId = tokenSymbol;
                    timestamp = Time.now();
                    overallHealth = 0.5;
                    chainDistribution = [];
                    fragmentation = 0.5;
                    vulnerabilities = ["Token not found in monitoring system"];
                    opportunityScore = 0.0;
                    recommendations = ["Add liquidity for this token to supported chains"];
                    trends = {
                        tvlTrend = 0.0;
                        utilizationTrend = 0.0;
                        fragmentationTrend = 0.0;
                    };
                };
            };
            case (?tokenLiquidity) {
                // Calculate overall health
                overallHealth := tokenLiquidity.totalValueLockedUsd / 10000000.0; // Normalize
                overallHealth := Float.min(overallHealth, 1.0); // Cap at 1.0
                
                // Get chain distribution
                var totalLiquidity = 0.0;
                let chainLiqMap = HashMap.HashMap<Text, Float>(10, Text.equal, Text.hash);
                
                for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                    chainLiqMap.put(chainLiq.chainId, chainLiq.liquidityUsd);
                    totalLiquidity += chainLiq.liquidityUsd;
                    
                    // Add to distribution buffer
                    chainDistribution.add((chainLiq.chainId, chainLiq.liquidityUsd));
                };
                
                // Calculate fragmentation (higher value means more fragmented)
                fragmentation := 1.0 - (
                    Array.foldLeft<Float, Float>(
                        tokenLiquidity.distribution, 
                        0.0, 
                        func(acc: Float, val: Float) : Float {
                            acc + (val * val)
                        }
                    )
                );
                
                // Check for vulnerabilities
                if (totalLiquidity < 100000.0) {
                    vulnerabilities.add("Overall low liquidity across all chains");
                };
                
                if (tokenLiquidity.chainLiquidity.size() < 3) {
                    vulnerabilities.add("Limited cross-chain presence (" # 
                                      Int.toText(tokenLiquidity.chainLiquidity.size()) # 
                                      " chains only)");
                };
                
                for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                    if (chainLiq.liquidityUsd > 0 and chainLiq.volume24h / chainLiq.liquidityUsd > 3.0) {
                        vulnerabilities.add("Potentially unsustainable trading volume relative to liquidity on " # 
                                         chainLiq.chainId);
                    };
                };
                
                // Calculate opportunity score
                opportunityScore := calculateOpportunityScore(tokenLiquidity);
                
                // Generate recommendations
                if (fragmentation > 0.7) {
                    recommendations.add("Consider consolidating liquidity to fewer chains to improve efficiency");
                };
                
                if (tokenLiquidity.chainLiquidity.size() < 2) {
                    recommendations.add("Expand to additional chains to improve cross-chain accessibility");
                };
                
                // Find chains with opportunity for more liquidity
                if (opportunityScore > 0.7) {
                    recommendations.add("High opportunity score suggests potential for additional liquidity provision");
                    
                    // Find which specific chain has highest opportunity
                    var bestChain = "ETH"; // Default
                    var bestOpportunity = 0.0;
                    
                    for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                        let chainOpp = chainLiq.volume24h / (chainLiq.liquidityUsd + 1.0);
                        if (chainOpp > bestOpportunity) {
                            bestOpportunity := chainOpp;
                            bestChain := chainLiq.chainId;
                        };
                    };
                    
                    recommendations.add("Consider adding more liquidity on " # bestChain);
                };
                
                // Final report
                return {
                    tokenId = tokenSymbol;
                    timestamp = Time.now();
                    overallHealth = overallHealth;
                    chainDistribution = Buffer.toArray(chainDistribution);
                    fragmentation = fragmentation;
                    vulnerabilities = Buffer.toArray(vulnerabilities);
                    opportunityScore = opportunityScore;
                    recommendations = Buffer.toArray(recommendations);
                    trends = {
                        tvlTrend = 0.05;  // Sample trend (5% increase)
                        utilizationTrend = 0.02; // Sample trend (2% increase)
                        fragmentationTrend = -0.01; // Sample trend (1% decrease)
                    };
                };
            };
        };
    };
    
    // Calculate opportunity score
    private func calculateOpportunityScore(tokenLiquidity: CrossChainLiquidityMonitoring.TokenLiquidity) : Float {
        var totalVolume = 0.0;
        var totalLiquidity = 0.0;
        
        for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
            totalVolume += chainLiq.volume24h;
            totalLiquidity += chainLiq.liquidityUsd;
        };
        
        if (totalLiquidity == 0.0) {
            return 0.0;
        };
        
        // Higher volume to liquidity ratio means more opportunity
        let volumeLiqRatio = totalVolume / totalLiquidity;
        
        // Normalize to 0-1 scale
        let normalizedRatio = Float.min(volumeLiqRatio / 2.0, 1.0);
        
        normalizedRatio
    };
    
    // Generate actionable liquidity recommendations
    public func generateLiquidityActions(
        tokenSymbol: Text
    ) : [{ actionType: LiquidityActionType; description: Text; priority: Float }] {
        let system = CrossChainLiquidityMonitoring.generateDemoSystem();
        let actions = Buffer.Buffer<{ actionType: LiquidityActionType; description: Text; priority: Float }>(5);
        
        switch (CrossChainLiquidityMonitoring.getTokenLiquidityStatus(system, tokenSymbol)) {
            case (null) {
                actions.add({
                    actionType = #AddLiquidity;
                    description = "Initial liquidity provision recommended for " # tokenSymbol;
                    priority = 1.0;
                });
                
                return Buffer.toArray(actions);
            };
            case (?tokenLiquidity) {
                // Check for rebalance opportunity
                if (tokenLiquidity.chainLiquidity.size() >= 2) {
                    var maxUtilChain = "";
                    var maxUtil = 0.0;
                    var minUtilChain = "";
                    var minUtil = Float.maxValue;
                    
                    for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
                        if (chainLiq.liquidityUsd > 0) {
                            let utilization = chainLiq.volume24h / chainLiq.liquidityUsd;
                            
                            if (utilization > maxUtil) {
                                maxUtil := utilization;
                                maxUtilChain := chainLiq.chainId;
                            };
                            
                            if (utilization < minUtil) {
                                minUtil := utilization;
                                minUtilChain := chainLiq.chainId;
                            };
                        };
                    };
                    
                    // If there's a significant difference in utilization
                    if (maxUtil > minUtil * 3.0 and minUtil > 0) {
                        actions.add({
                            actionType = #RebalanceLiquidity;
                            description = "Rebalance liquidity from " # minUtilChain # " to " # maxUtilChain # 
                                         " due to " # Float.toText(Float.fromInt(Int.abs(Int.fromFloat(maxUtil / minUtil)))) # 
                                         "x higher utilization";
                            priority = 0.9;
                        });
                    };
                };
                
                // Check for arbitrage opportunities
                for (bridgeConn in tokenLiquidity.bridgeConnections.vals()) {
                    // Simple price comparison example (in real world, would use actual prices)
                    let sourcePriceOpt = getPriceOnChain(tokenLiquidity, bridgeConn.sourceChain);
                    let destPriceOpt = getPriceOnChain(tokenLiquidity, bridgeConn.destChain);
                    
                    switch (sourcePriceOpt, destPriceOpt) {
                        case (?sourcePrice, ?destPrice) {
                            let priceDiffPercent = Float.abs(sourcePrice - destPrice) / sourcePrice;
                            
                            if (priceDiffPercent > 0.02) { // 2% price difference threshold
                                let buyChain = if (sourcePrice < destPrice) bridgeConn.sourceChain else bridgeConn.destChain;
                                let sellChain = if (sourcePrice < destPrice) bridgeConn.destChain else bridgeConn.sourceChain;
                                
                                actions.add({
                                    actionType = #ArbitrageOpportunity;
                                    description = "Arbitrage opportunity: " # Float.toText(priceDiffPercent * 100) # 
                                                 "% price difference between " # buyChain # 
                                                 " and " # sellChain;
                                    priority = 0.85;
                                });
                            };
                        };
                        case (_, _) {};
                    };
                };
                
                // Check bridge status for potential warnings
                for (bridge in system.bridges.vals()) {
                    if (bridge.tokenPair.sourceToken.tokenSymbol == tokenSymbol or 
                        bridge.tokenPair.destToken.tokenSymbol == tokenSymbol) {
                        
                        switch (bridge.status) {
                            case (#Congested) {
                                actions.add({
                                    actionType = #AvoidBridge;
                                    description = "Avoid " # bridge.bridgeName # " bridge between " # 
                                                 bridge.sourceChain # " and " # bridge.destinationChain # 
                                                 " due to congestion";
                                    priority = 0.8;
                                });
                            };
                            case (#LowLiquidity) {
                                actions.add({
                                    actionType = #AddLiquidity;
                                    description = "Add liquidity to " # bridge.bridgeName # " bridge between " # 
                                                 bridge.sourceChain # " and " # bridge.destinationChain;
                                    priority = 0.7;
                                });
                            };
                            case (_) {};
                        };
                        
                        // Check fee efficiency
                        if (bridge.metrics.averageFee > 25.0) {
                            actions.add({
                                actionType = #OptimizeGasFees;
                                description = "High fees on " # bridge.bridgeName # " bridge, consider optimizing gas usage or alternative bridges";
                                priority = 0.65;
                            });
                        };
                    };
                };
                
                // Check for excessive fragmentation
                if (tokenLiquidity.chainLiquidity.size() > 5) {
                    actions.add({
                        actionType = #ConsolidateLiquidity;
                        description = "Liquidity is excessively fragmented across " # 
                                     Int.toText(tokenLiquidity.chainLiquidity.size()) # 
                                     " chains, consider consolidation";
                        priority = 0.6;
                    });
                };
                
                // Sort by priority
                let actionsArray = Buffer.toArray(actions);
                Array.sort(actionsArray, func(a, b) {
                    if (a.priority > b.priority) { #less }
                    else if (a.priority < b.priority) { #greater }
                    else { #equal }
                })
            };
        };
    };
    
    // Helper to get price on a specific chain
    private func getPriceOnChain(tokenLiquidity: CrossChainLiquidityMonitoring.TokenLiquidity, chainId: Text) : ?Float {
        for (chainLiq in tokenLiquidity.chainLiquidity.vals()) {
            if (chainLiq.chainId == chainId) {
                return ?chainLiq.priceUsd;
            };
        };
        null
    };
    
    // Generate a sample enhanced liquidity recommendation
    public func generateSampleEnhancedRecommendation() : EnhancedLiquidityRecommendation {
        generateEnhancedLiquidityRecommendation("USDC", "ETH")
    };
    
    // Generate a sample liquidity health report
    public func generateSampleLiquidityHealthReport() : LiquidityHealthReport {
        generateLiquidityHealthReport("BTC")
    };
    
    // Generate sample actionable liquidity recommendations
    public func generateSampleLiquidityActions() : [{ actionType: LiquidityActionType; description: Text; priority: Float }] {
        generateLiquidityActions("USDC")
    };
};
