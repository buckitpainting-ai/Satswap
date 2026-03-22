// =========================================================================
// File: src/ai_canister/cross_chain_liquidity_monitoring.mo
//
// Cross-Chain Liquidity Monitoring System for Zenswap AI
// Production-ready module with types and utility functions only.
// No mock data - all data must be provided by calling functions.
//
// =========================================================================

import Array "mo:base/Array";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Option "mo:base/Option";
import Order "mo:base/Order";

module {
    // =========================================================================
    // Types for Cross-Chain Liquidity Monitoring
    // =========================================================================

    public type ChainId = Text;
    
    // Liquidity pool representation
    public type LiquidityPool = {
        poolId: Text;                  // Unique identifier for the pool
        chainId: ChainId;              // Chain where this pool exists
        protocol: Text;                // DEX or protocol name (Uniswap, Curve, etc.)
        poolType: PoolType;            // Type of pool (constant product, stable, etc.)
        tokens: [PoolToken];           // Tokens in the pool
        totalValueLocked: Float;       // TVL in USD
        volume24h: Float;              // 24h trading volume
        fee: Float;                    // Fee percentage
        apy: ?Float;                   // Annual percentage yield if applicable
        creationTimestamp: Int;        // When the pool was created
        lastUpdatedTimestamp: Int;     // Last data update time
        metadataJson: Text;            // Additional protocol-specific data
    };

    public type PoolToken = {
        tokenAddress: Text;            // Token address on the chain
        tokenSymbol: Text;             // Token symbol
        tokenName: Text;               // Token name
        decimals: Nat;                 // Token decimals
        balance: Float;                // Token balance in the pool
        weightPercentage: Float;       // Weight percentage in the pool
        valueUsd: Float;               // Value in USD
        priceUsd: Float;               // Current price in USD
    };

    public type PoolType = {
        #ConstantProduct;              // x*y=k (like Uniswap V2)
        #StableSwap;                   // Stable asset pools (like Curve)
        #WeightedPool;                 // Weighted pools (like Balancer)
        #ConcentratedLiquidity;        // Concentrated liquidity (like Uniswap V3)
        #Hybrid;                       // Hybrid pool designs
        #Custom;                       // Custom pool designs
    };

    // Cross-chain bridge liquidity
    public type BridgeLiquidity = {
        bridgeId: Text;                // Unique identifier for this bridge
        bridgeName: Text;              // Name of bridge protocol
        sourceChain: ChainId;          // Source chain
        destinationChain: ChainId;     // Destination chain
        tokenPair: {                   // Token being bridged
            sourceToken: BridgeToken;  // Token on source chain
            destToken: BridgeToken;    // Token on destination chain
        };
        liquidity: {                   // Liquidity information
            sourceChainLocked: Float;   // Amount locked on source chain
            destChainLocked: Float;     // Amount available on destination chain
            totalValueLockedUsd: Float; // Total value in USD
        };
        metrics: {                     // Bridge performance metrics
            utilization24h: Float;      // 24h utilization percentage
            averageTransferTime: Int;   // Average transfer time in seconds
            successRate24h: Float;      // Success rate in last 24h (0-1)
            volumeBridged24h: Float;    // Volume bridged in last 24h
            averageFee: Float;          // Average fee in USD
        };
        status: BridgeStatus;          // Current operational status
        healthScore: Float;            // Overall health score (0-1)
        lastUpdatedTimestamp: Int;     // Last data update timestamp
    };

    public type BridgeToken = {
        tokenAddress: Text;            // Token address
        tokenSymbol: Text;             // Token symbol
        tokenName: Text;               // Token name
        decimals: Nat;                 // Token decimals
        priceUsd: Float;               // Current price in USD
    };

    public type BridgeStatus = {
        #Operational;                  // Fully operational
        #PartiallyOperational;         // Some issues but working
        #Congested;                    // High congestion
        #LowLiquidity;                 // Low liquidity warning
        #Paused;                       // Temporarily paused
        #Maintenance;                  // Under maintenance
        #Defunct;                      // No longer operational
    };

    // Token liquidity across multiple chains
    public type TokenLiquidity = {
        canonicalId: Text;             // Canonical ID across chains
        tokenSymbol: Text;             // Token symbol (e.g., USDC)
        tokenName: Text;               // Token name (e.g., USD Coin)
        chainLiquidity: [ChainTokenLiquidity]; // Liquidity per chain
        totalValueLockedUsd: Float;    // Total value locked across all chains
        distribution: [Float];         // Distribution percentages across chains
        bridgeConnections: [BridgeConnection]; // Bridge connections between chains
        lastUpdatedTimestamp: Int;     // Last data update time
    };

    public type ChainTokenLiquidity = {
        chainId: ChainId;              // Chain identifier
        tokenAddress: Text;            // Token address on this chain
        liquidityUsd: Float;           // Liquidity in USD
        volume24h: Float;              // 24-hour trading volume
        topPools: [Text];              // Top pool IDs by liquidity
        marketShare: Float;            // Market share on this chain (0-1)
        holdersCount: ?Nat;            // Number of holders if available
        priceUsd: Float;               // Current price in USD
        stakingAmount: ?Float;         // Amount staked if applicable
    };

    public type BridgeConnection = {
        sourceChain: ChainId;          // Source chain
        destChain: ChainId;            // Destination chain
        bridgeProtocol: Text;          // Bridge protocol name
        liquidity: {
            sourceToDestCapacity: Float; // Max capacity from source to dest in USD
            destToSourceCapacity: Float; // Max capacity from dest to source in USD
        };
        volumeDaily: Float;            // Daily volume through this bridge
        utilizationRate: Float;        // Utilization rate (0-1)
        bridgingFee: Float;            // Average bridging fee percentage
        transferTime: Int;             // Average transfer time in seconds
        trustAssumptions: Text;        // Trust assumptions description
    };

    // Global cross-chain liquidity metrics
    public type CrossChainLiquidityMetrics = {
        timestamp: Int;                // Timestamp of these metrics
        totalValueLockedUsd: Float;    // Total value locked across all chains
        chainTvlMap: [(ChainId, Float)]; // TVL per chain
        topBridgesByVolume: [Text];    // Top bridge IDs by volume
        topTokensByLiquidity: [Text];  // Top token IDs by liquidity
        liquidityConcentration: Float; // Liquidity concentration score (0-1)
                                       // Higher means more concentrated in fewer chains
        bridgeEfficiencyIndex: Float;  // Overall bridge efficiency (0-1)
        liquidityDistributionGini: Float; // Gini coefficient of liquidity distribution
        interchainFlowVolume: Float;   // Volume of assets moving between chains
        averageLiquidityDepth: Float;  // Average liquidity depth
        volatilityIndex: Float;        // Liquidity volatility index
    };

    // Liquidity alert for notifications
    public type LiquidityAlert = {
        alertId: Text;                 // Unique alert ID
        severity: {                    // Alert severity
            #Critical;                 // Critical issue requiring immediate attention
            #High;                     // High severity issue
            #Medium;                   // Medium severity issue
            #Low;                      // Low severity issue
            #Info;                     // Informational alert
        };
        alertType: {                   // Type of alert
            #LiquidityDrain;           // Sudden drop in liquidity
            #BridgeCongestion;         // Bridge congestion detected
            #ImbalancedPools;          // Severely imbalanced pools
            #ArbitragePotential;       // Arbitrage opportunity
            #BridgeFailure;            // Bridge failure detected
            #PriceImpactWarning;       // High price impact warning
            #LowLiquidity;             // Low liquidity warning
            #LiquidityFlowAnomaly;     // Abnormal liquidity flow
        };
        chainId: ?ChainId;             // Affected chain if applicable
        bridgeId: ?Text;               // Affected bridge if applicable
        poolId: ?Text;                 // Affected pool if applicable
        tokenId: ?Text;                // Affected token if applicable
        timestamp: Int;                // Alert timestamp
        description: Text;             // Human-readable description
        metricsBefore: Text;           // JSON string of metrics before
        metricsAfter: Text;            // JSON string of metrics after
        recommendedAction: ?Text;      // Recommended action if any
    };

    // System state for liquidity monitoring
    public type LiquidityMonitoringSystem = {
        pools: HashMap.HashMap<Text, LiquidityPool>;
        bridges: HashMap.HashMap<Text, BridgeLiquidity>;
        tokens: HashMap.HashMap<Text, TokenLiquidity>;
        alerts: Buffer.Buffer<LiquidityAlert>;
        supportedChains: [ChainId];
        lastUpdate: Int;
        globalMetrics: CrossChainLiquidityMetrics;
        lastUpdateTimestamp: Int;
    };

    // =========================================================================
    // Core Functions: Monitoring and Analysis
    // =========================================================================

    // Initialize an empty liquidity monitoring system
    public func init() : LiquidityMonitoringSystem {
        {
            pools = HashMap.HashMap<Text, LiquidityPool>(100, Text.equal, Text.hash);
            bridges = HashMap.HashMap<Text, BridgeLiquidity>(50, Text.equal, Text.hash);
            tokens = HashMap.HashMap<Text, TokenLiquidity>(200, Text.equal, Text.hash);
            globalMetrics = {
                timestamp = Time.now();
                totalValueLockedUsd = 0.0;
                chainTvlMap = [];
                topBridgesByVolume = [];
                topTokensByLiquidity = [];
                liquidityConcentration = 0.0;
                bridgeEfficiencyIndex = 0.0;
                liquidityDistributionGini = 0.0;
                interchainFlowVolume = 0.0;
                averageLiquidityDepth = 0.0;
                volatilityIndex = 0.0;
            };
            alerts = Buffer.Buffer<LiquidityAlert>(50);
            supportedChains = ["ETH", "BSC", "AVAX", "MATIC", "SOL", "ICP", "ATOM", "DOT", "NEAR", "FTM"];
            lastUpdate = Time.now();
            lastUpdateTimestamp = Time.now();
        }
    };

    // Add or update a liquidity pool (returns the pool for confirmation)
    public func addOrUpdatePool(poolsMap: HashMap.HashMap<Text, LiquidityPool>, pool: LiquidityPool) : LiquidityPool {
        poolsMap.put(pool.poolId, pool);
        pool
    };

    // Add or update bridge liquidity information (returns the bridge for confirmation)
    public func addOrUpdateBridge(bridgesMap: HashMap.HashMap<Text, BridgeLiquidity>, bridge: BridgeLiquidity) : BridgeLiquidity {
        bridgesMap.put(bridge.bridgeId, bridge);
        bridge
    };

    // Add or update token liquidity information (returns the token for confirmation)
    public func addOrUpdateToken(tokensMap: HashMap.HashMap<Text, TokenLiquidity>, token: TokenLiquidity) : TokenLiquidity {
        tokensMap.put(token.tokenSymbol, token);
        token
    };

    // Generate liquidity metrics across all chains
    public func generateGlobalMetrics(
        pools: HashMap.HashMap<Text, LiquidityPool>,
        bridges: HashMap.HashMap<Text, BridgeLiquidity>,
        tokens: HashMap.HashMap<Text, TokenLiquidity>,
        supportedChains: [ChainId]
    ) : CrossChainLiquidityMetrics {
        // Calculate total value locked across all chains
        var totalTvl = 0.0;
        let chainTvlBuffer = Buffer.Buffer<(ChainId, Float)>(supportedChains.size());
        
        // Calculate TVL per chain from pools
        let chainTvlMap = HashMap.HashMap<ChainId, Float>(supportedChains.size(), Text.equal, Text.hash);
        
        // Initialize all supported chains with zero TVL
        for (chainId in supportedChains.vals()) {
            chainTvlMap.put(chainId, 0.0);
        };
        
        // Add up all pool TVLs by chain
        for ((_, pool) in pools.entries()) {
            let currentTvl = Option.get(chainTvlMap.get(pool.chainId), 0.0);
            chainTvlMap.put(pool.chainId, currentTvl + pool.totalValueLocked);
            totalTvl += pool.totalValueLocked;
        };
        
        // Convert chain TVL map to array format
        for ((chainId, tvl) in chainTvlMap.entries()) {
            chainTvlBuffer.add((chainId, tvl));
        };

        // Collect bridge volumes for top bridges
        let bridgeVolumeMap = HashMap.HashMap<Text, Float>(bridges.size(), Text.equal, Text.hash);
        for ((_, bridge) in bridges.entries()) {
            bridgeVolumeMap.put(bridge.bridgeId, bridge.metrics.volumeBridged24h);
        };

        // Sort and get top bridges by volume
        let sortedBridges = Array.sort<(Text, Float)>(
            Iter.toArray(bridgeVolumeMap.entries()),
            func(a: (Text, Float), b: (Text, Float)) : Order.Order {
                if (a.1 > b.1) { #less } else if (a.1 < b.1) { #greater } else { #equal }
            }
        );
        
        let topBridges = Array.map<(Text, Float), Text>(
            Array.subArray(sortedBridges, 0, Nat.min(5, sortedBridges.size())), 
            func((id, _): (Text, Float)): Text { id }
        );
        
        // Collect token liquidity for top tokens
        let tokenLiquidityMap = HashMap.HashMap<Text, Float>(tokens.size(), Text.equal, Text.hash);
        for ((_, token) in tokens.entries()) {
            tokenLiquidityMap.put(token.canonicalId, token.totalValueLockedUsd);
        };
        
        // Sort and get top tokens by liquidity
        let sortedTokens = Array.sort<(Text, Float)>(
            Iter.toArray(tokenLiquidityMap.entries()),
            func(a: (Text, Float), b: (Text, Float)) : Order.Order {
                if (a.1 > b.1) { #less } else if (a.1 < b.1) { #greater } else { #equal }
            }
        );
        
        let topTokens = Array.map<(Text, Float), Text>(
            Array.subArray(sortedTokens, 0, Nat.min(10, sortedTokens.size())), 
            func((id, _): (Text, Float)): Text { id }
        );

        // Calculate liquidity concentration (higher means more concentrated)
        var liquidityConcentration = 0.0;
        if (chainTvlMap.size() > 0) {
            let values = Iter.toArray(chainTvlMap.vals());
            if (Array.size(values) > 0) {
                let maxTvl = Array.foldLeft<Float, Float>(values, 0.0, Float.max);
                liquidityConcentration := maxTvl / (totalTvl + 0.0000001); // Avoid division by zero
            };
        };

        // Calculate bridge efficiency index (average of all bridge health scores)
        var bridgeEfficiencySum = 0.0;
        var bridgeCount = 0;
        for ((_, bridge) in bridges.entries()) {
            bridgeEfficiencySum += bridge.healthScore;
            bridgeCount += 1;
        };
        
        let bridgeEfficiency = if (bridgeCount > 0) {
            bridgeEfficiencySum / Float.fromInt(bridgeCount)
        } else {
            0.0
        };

        // Calculate Gini coefficient for liquidity distribution
        let tvlValues = Iter.toArray(chainTvlMap.vals());
        let gini = calculateGiniCoefficient(tvlValues);

        // Calculate interchain flow volume (sum of all bridge volumes)
        var flowVolume = 0.0;
        for ((_, bridge) in bridges.entries()) {
            flowVolume += bridge.metrics.volumeBridged24h;
        };

        // Calculate average liquidity depth
        let avgDepth = if (pools.size() > 0) {
            totalTvl / Float.fromInt(pools.size())
        } else {
            0.0
        };

        // For volatility index, we'd need historical data
        // This would typically be calculated based on changes in liquidity over time
        // For now, we'll use a placeholder value
        let volatilityIndex = 0.1;

        {
            timestamp = Time.now();
            totalValueLockedUsd = totalTvl;
            chainTvlMap = Buffer.toArray(chainTvlBuffer);
            topBridgesByVolume = topBridges;
            topTokensByLiquidity = topTokens;
            liquidityConcentration = liquidityConcentration;
            bridgeEfficiencyIndex = bridgeEfficiency;
            liquidityDistributionGini = gini;
            interchainFlowVolume = flowVolume;
            averageLiquidityDepth = avgDepth;
            volatilityIndex = volatilityIndex;
        }
    };

    // Helper function to calculate Gini coefficient (measure of inequality)
    private func calculateGiniCoefficient(values: [Float]) : Float {
        if (values.size() < 2) return 0.0;
        
        let sortedValues = Array.sort(values, Float.compare);
        let n = Float.fromInt(sortedValues.size());
        var sumDifferences = 0.0;
        var sumValues = 0.0;
        
        for (i in Iter.range(0, sortedValues.size() - 1)) {
            for (j in Iter.range(0, sortedValues.size() - 1)) {
                sumDifferences += Float.abs(
                    sortedValues[i] - sortedValues[j]
                );
            };
            sumValues += sortedValues[i];
        };
        
        // Gini = sum of all absolute differences / (2 * n * sum of values)
        let gini = sumDifferences / (2.0 * n * sumValues + 0.0000001); // Avoid division by zero
        return gini;
    };

    // Update global metrics after any change to the system
    // Note: Returns new system with updated metrics since records are immutable
    public func updateGlobalMetrics(
        pools: HashMap.HashMap<Text, LiquidityPool>,
        bridges: HashMap.HashMap<Text, BridgeLiquidity>,
        tokens: HashMap.HashMap<Text, TokenLiquidity>,
        alerts: Buffer.Buffer<LiquidityAlert>,
        supportedChains: [ChainId]
    ) : LiquidityMonitoringSystem {
        {
            pools = pools;
            bridges = bridges;
            tokens = tokens;
            alerts = alerts;
            supportedChains = supportedChains;
            lastUpdate = Time.now();
            globalMetrics = generateGlobalMetrics(pools, bridges, tokens, supportedChains);
            lastUpdateTimestamp = Time.now();
        }
    };

    // Detect liquidity anomalies and generate alerts
    public func detectLiquidityAnomalies(
        monitoringSystem: LiquidityMonitoringSystem, 
        previousMetrics: CrossChainLiquidityMetrics
    ) : [LiquidityAlert] {
        let alerts = Buffer.Buffer<LiquidityAlert>(10);
        let currentMetrics = monitoringSystem.globalMetrics;
        
        // Check for significant drop in total TVL
        if (previousMetrics.totalValueLockedUsd > 0 and
            currentMetrics.totalValueLockedUsd < previousMetrics.totalValueLockedUsd * 0.9) {
            
            // Generate liquidity drain alert
            alerts.add({
                alertId = "LIQ_DRAIN_" # Int.toText(Time.now());
                severity = #High;
                alertType = #LiquidityDrain;
                chainId = null;
                bridgeId = null;
                poolId = null;
                tokenId = null;
                timestamp = Time.now();
                description = "Significant liquidity drain detected across chains. " #
                              "TVL dropped from $" # Float.toText(previousMetrics.totalValueLockedUsd) #
                              " to $" # Float.toText(currentMetrics.totalValueLockedUsd);
                metricsBefore = "TVL: $" # Float.toText(previousMetrics.totalValueLockedUsd);
                metricsAfter = "TVL: $" # Float.toText(currentMetrics.totalValueLockedUsd);
                recommendedAction = ?("Monitor for potential exploit or coordinated withdrawal. " # 
                                     "Consider temporary pause of high-value operations.");
            });
        };
        
        // Check for bridge congestion
        for ((bridgeId, bridge) in monitoringSystem.bridges.entries()) {
            if (bridge.status == #Congested) {
                alerts.add({
                    alertId = "BRIDGE_CONG_" # Int.toText(Time.now()) # "_" # bridgeId;
                    severity = #Medium;
                    alertType = #BridgeCongestion;
                    chainId = ?bridge.sourceChain;
                    bridgeId = ?bridge.bridgeId;
                    poolId = null;
                    tokenId = ?bridge.tokenPair.sourceToken.tokenSymbol;
                    timestamp = Time.now();
                    description = "Congestion detected on bridge " # bridge.bridgeName # 
                                 " from " # bridge.sourceChain # " to " # bridge.destinationChain;
                    metricsBefore = "Average transfer time: " # Int.toText(bridge.metrics.averageTransferTime) # "s";
                    metricsAfter = "Current congestion may increase transfer times significantly";
                    recommendedAction = ?("Consider using alternative bridge routes. " #
                                        "Recommended alternatives: " # getAlternativeBridges(monitoringSystem, bridge));
                });
            };
        };
        
        // Check for potential arbitrage opportunities
        // This is a simplified check for price differences of the same token across chains
        let tokenPriceMap = HashMap.HashMap<Text, HashMap.HashMap<ChainId, Float>>(
            100, Text.equal, Text.hash);
            
        // Collect prices across chains for each token
        for ((_, token) in monitoringSystem.tokens.entries()) {
            let symbol = token.tokenSymbol;
            let chainPriceMap = switch (tokenPriceMap.get(symbol)) {
                case (null) {
                    let newMap = HashMap.HashMap<ChainId, Float>(10, Text.equal, Text.hash);
                    tokenPriceMap.put(symbol, newMap);
                    newMap
                };
                case (?existingMap) { existingMap };
            };
            
            // Add price data from each chain
            for (chainLiquidity in token.chainLiquidity.vals()) {
                chainPriceMap.put(chainLiquidity.chainId, chainLiquidity.priceUsd);
            };
        };
        
        // Check for price differences greater than 1.5%
        for ((symbol, chainPriceMap) in tokenPriceMap.entries()) {
            if (chainPriceMap.size() > 1) {
                let prices = Iter.toArray(chainPriceMap.vals());
                let minPrice = Array.foldLeft<Float, Float>(prices, 999999999.0, Float.min);
                let maxPrice = Array.foldLeft<Float, Float>(prices, 0.0, Float.max);
                
                if (minPrice > 0 and ((maxPrice - minPrice) / minPrice) > 0.015) {
                    // Find chains with min and max prices
                    var minChain = "unknown";
                    var maxChain = "unknown";
                    
                    for ((chain, price) in chainPriceMap.entries()) {
                        if (price == minPrice) minChain := chain;
                        if (price == maxPrice) maxChain := chain;
                    };
                    
                    // Generate arbitrage alert
                    alerts.add({
                        alertId = "ARBITRAGE_" # Int.toText(Time.now()) # "_" # symbol;
                        severity = #Info;
                        alertType = #ArbitragePotential;
                        chainId = null;
                        bridgeId = null;
                        poolId = null;
                        tokenId = ?symbol;
                        timestamp = Time.now();
                        description = "Potential arbitrage opportunity for " # symbol # 
                                     " between " # minChain # " ($" # Float.toText(minPrice) # 
                                     ") and " # maxChain # " ($" # Float.toText(maxPrice) # ")";
                        metricsBefore = minChain # ": $" # Float.toText(minPrice) # ", " # 
                                       maxChain # ": $" # Float.toText(maxPrice);
                        metricsAfter = "Price difference: " # 
                                      Float.toText((maxPrice - minPrice) / minPrice * 100) # "%";
                        recommendedAction = ?("Consider arbitrage operation buying on " # minChain # 
                                            " and selling on " # maxChain);
                    });
                };
            };
        };
        
        // More anomaly checks can be added here
        
        Buffer.toArray(alerts)
    };

    // Helper to find alternative bridges for congested paths
    private func getAlternativeBridges(monitoringSystem: LiquidityMonitoringSystem, congestedBridge: BridgeLiquidity) : Text {
        let alternatives = Buffer.Buffer<Text>(3);
        
        for ((_, bridge) in monitoringSystem.bridges.entries()) {
            if (bridge.sourceChain == congestedBridge.sourceChain and 
                bridge.destinationChain == congestedBridge.destinationChain and
                bridge.bridgeId != congestedBridge.bridgeId and
                bridge.status != #Congested and
                bridge.status != #Paused and
                bridge.status != #Defunct) {
                
                alternatives.add(bridge.bridgeName);
            };
        };
        
        if (alternatives.size() == 0) {
            "No viable alternatives found"
        } else {
            Text.join(", ", Buffer.toArray(alternatives).vals())
        }
    };

    // Get liquidity status for a specific token across all chains
    public func getTokenLiquidityStatus(monitoringSystem: LiquidityMonitoringSystem, tokenSymbol: Text) : ?TokenLiquidity {
        var result : ?TokenLiquidity = null;
        // Find the token by symbol
        for ((_, token) in monitoringSystem.tokens.entries()) {
            if (token.tokenSymbol == tokenSymbol) {
                result := ?token;
            };
        };
        result
    };

    // Get bridge status between two chains
    public func getBridgeStatus(
        monitoringSystem: LiquidityMonitoringSystem,
        sourceChain: ChainId,
        destChain: ChainId
    ) : [BridgeLiquidity] {
        let result = Buffer.Buffer<BridgeLiquidity>(5);
        
        for ((_, bridge) in monitoringSystem.bridges.entries()) {
            if (bridge.sourceChain == sourceChain and bridge.destinationChain == destChain) {
                result.add(bridge);
            };
        };
        
        Buffer.toArray(result)
    };

    // Get top liquidity pools by TVL
    public func getTopLiquidityPools(monitoringSystem: LiquidityMonitoringSystem, limit: Nat) : [LiquidityPool] {
        let allPools = Iter.toArray(monitoringSystem.pools.vals());
        
        // Sort pools by TVL in descending order
        let sortedPools = Array.sort<LiquidityPool>(
            allPools,
            func(a: LiquidityPool, b: LiquidityPool) : Order.Order {
                if (a.totalValueLocked > b.totalValueLocked) { #less }
                else if (a.totalValueLocked < b.totalValueLocked) { #greater }
                else { #equal }
            }
        );
        
        // Return top N pools
        Array.subArray(sortedPools, 0, Nat.min(limit, sortedPools.size()))
    };

    // Get liquidity distribution across chains
    public func getLiquidityDistribution(monitoringSystem: LiquidityMonitoringSystem) : [(ChainId, Float)] {
        // If we already have the distribution in global metrics, return that
        if (monitoringSystem.globalMetrics.chainTvlMap.size() > 0) {
            return monitoringSystem.globalMetrics.chainTvlMap;
        };
        
        // Otherwise calculate it
        let chainTvlMap = HashMap.HashMap<ChainId, Float>(monitoringSystem.supportedChains.size(), Text.equal, Text.hash);
        
        // Initialize all supported chains with zero TVL
        for (chainId in monitoringSystem.supportedChains.vals()) {
            chainTvlMap.put(chainId, 0.0);
        };
        
        // Add up all pool TVLs by chain
        for ((_, pool) in monitoringSystem.pools.entries()) {
            let currentTvl = Option.get(chainTvlMap.get(pool.chainId), 0.0);
            chainTvlMap.put(pool.chainId, currentTvl + pool.totalValueLocked);
        };
        
        Iter.toArray(chainTvlMap.entries())
    };
    
    // Get the cross-chain liquidity flow graph
    public func getLiquidityFlowGraph(monitoringSystem: LiquidityMonitoringSystem) : {
        nodes: [ChainId];
        edges: [{from: ChainId; to: ChainId; volume: Float}];
    } {
        let nodes = Buffer.Buffer<ChainId>(monitoringSystem.supportedChains.size());
        let edges = Buffer.Buffer<{from: ChainId; to: ChainId; volume: Float}>(monitoringSystem.bridges.size());
        
        // Add all supported chains as nodes
        for (chain in monitoringSystem.supportedChains.vals()) {
            nodes.add(chain);
        };
        
        // Add bridge volumes as edges
        for ((_, bridge) in monitoringSystem.bridges.entries()) {
            edges.add({
                from = bridge.sourceChain;
                to = bridge.destinationChain;
                volume = bridge.metrics.volumeBridged24h;
            });
        };
        
        {
            nodes = Buffer.toArray(nodes);
            edges = Buffer.toArray(edges);
        }
    };

    // Utility function to create a pool from external data
    public func createPool(
        poolId: Text,
        chainId: ChainId,
        protocol: Text,
        poolType: PoolType,
        tokens: [PoolToken],
        totalValueLocked: Float,
        volume24h: Float,
        fee: Float,
        apy: ?Float,
        creationTimestamp: Int,
        metadataJson: Text
    ) : LiquidityPool {
        {
            poolId = poolId;
            chainId = chainId;
            protocol = protocol;
            poolType = poolType;
            tokens = tokens;
            totalValueLocked = totalValueLocked;
            volume24h = volume24h;
            fee = fee;
            apy = apy;
            creationTimestamp = creationTimestamp;
            lastUpdatedTimestamp = Time.now();
            metadataJson = metadataJson;
        }
    };

    // Utility function to create a bridge from external data
    public func createBridge(
        bridgeId: Text,
        bridgeName: Text,
        sourceChain: ChainId,
        destinationChain: ChainId,
        tokenPair: {sourceToken: BridgeToken; destToken: BridgeToken},
        sourceChainLocked: Float,
        destChainLocked: Float,
        metrics: {
            utilization24h: Float;
            averageTransferTime: Int;
            successRate24h: Float;
            volumeBridged24h: Float;
            averageFee: Float;
        },
        status: BridgeStatus,
        healthScore: Float
    ) : BridgeLiquidity {
        {
            bridgeId = bridgeId;
            bridgeName = bridgeName;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            tokenPair = tokenPair;
            liquidity = {
                sourceChainLocked = sourceChainLocked;
                destChainLocked = destChainLocked;
                totalValueLockedUsd = sourceChainLocked + destChainLocked;
            };
            metrics = metrics;
            status = status;
            healthScore = healthScore;
            lastUpdatedTimestamp = Time.now();
        }
    };

    // Utility function to create a token liquidity record from external data
    public func createTokenLiquidity(
        canonicalId: Text,
        tokenSymbol: Text,
        tokenName: Text,
        chainLiquidity: [ChainTokenLiquidity],
        bridgeConnections: [BridgeConnection]
    ) : TokenLiquidity {
        let totalTvl = Array.foldLeft<ChainTokenLiquidity, Float>(
            chainLiquidity, 0.0, func(acc, chain) { acc + chain.liquidityUsd }
        );
        
        let distribution = if (totalTvl > 0.0) {
            Array.map<ChainTokenLiquidity, Float>(
                chainLiquidity, 
                func(chain) { chain.liquidityUsd / totalTvl }
            )
        } else {
            Array.tabulate<Float>(chainLiquidity.size(), func(i) { 0.0 })
        };

        {
            canonicalId = canonicalId;
            tokenSymbol = tokenSymbol;
            tokenName = tokenName;
            chainLiquidity = chainLiquidity;
            totalValueLockedUsd = totalTvl;
            distribution = distribution;
            bridgeConnections = bridgeConnections;
            lastUpdatedTimestamp = Time.now();
        }
    };
};
