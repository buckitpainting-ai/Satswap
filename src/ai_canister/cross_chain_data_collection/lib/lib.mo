// =========================================================================
// File: src/ai_canister/cross_chain_data_collection.mo
//
// Cross-Chain Data Collection Module for Zenswap AI
// This module implements advanced data collection mechanisms specifically 
// for cross-chain operations, gathering metrics across multiple blockchains.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Option "mo:base/Option";
import Error "mo:base/Error";

module {
    // =========================================================================
    // Types for Cross-Chain Data Collection
    // =========================================================================

    public type ChainId = Text; // Unique identifier for each blockchain (e.g., "ICP", "ETH", "SOL")

    public type CrossChainOperation = {
        operationId: Text;
        sourceChain: ChainId;
        destinationChain: ChainId;
        tokenSymbol: Text;
        amount: Float;
        startTimestamp: Int;
        endTimestamp: ?Int;
        status: OperationStatus;
        bridgeUsed: Text;
        txHashSource: Text;
        txHashDestination: ?Text;
        gasCostSource: Float;
        gasCostDestination: ?Float;
        route: [RouteSegment];
        metrics: OperationMetrics;
        metadataJson: Text; // Additional chain-specific data
    };

    public type RouteSegment = {
        segmentId: Nat;
        segmentType: SegmentType;
        fromToken: Text;
        toToken: Text;
        bridgeOrDex: Text;
        estimatedFee: Float;
        actualFee: ?Float;
        estimatedDuration: Int;
        actualDuration: ?Int;
        status: OperationStatus;
    };

    public type SegmentType = {
        #Bridge;
        #Swap;
        #Unwrap;
        #Wrap;
        #ChainKeySignature;
        #Settlement;
    };

    public type OperationStatus = {
        #Pending;
        #InProgress;
        #Completed;
        #Failed;
        #TimedOut;
        #Cancelled;
        #BridgeLocked;
        #PartiallyCompleted;
    };

    public type OperationMetrics = {
        totalDuration: ?Int;       // Total time in milliseconds
        bridgeDuration: ?Int;      // Time spent in bridge operations
        routingDuration: ?Int;     // Time spent in routing
        settlementDuration: ?Int;  // Time spent in settlement
        totalFee: ?Float;          // Total fees paid across all chains
        slippage: ?Float;          // Total slippage experienced
        gasEfficiency: ?Float;     // Gas efficiency metric
        bridgeEfficiency: ?Float;  // Bridge efficiency metric
        userExperienceScore: ?Float; // UX score (subjective)
        crossChainImpact: ?Float;  // Impact on cross-chain liquidity
    };

    // Chain-specific data collection configurations
    public type ChainConfig = {
        chainId: ChainId;
        enabled: Bool;
        collectionFrequency: Int;  // In milliseconds
        requiredConfirmations: Nat; // Required confirmations for finality
        rpcEndpoints: [Text];
        dataProviders: [DataProvider];
        blockTimeMs: Nat;         // Average block time in milliseconds
        customMetrics: [Text];    // Chain-specific metrics to collect
        maxRetries: Nat;          // Maximum retry attempts for data collection
        retryDelayMs: Nat;        // Delay between retries
    };

    public type DataProvider = {
        name: Text;
        endpoint: Text;
        apiKey: ?Text;
        dataType: Text;
        weightage: Float;         // Reliability weight
        costPerQuery: Float;      // Cost per API call
    };
    
    public type CollectionStats = {
        chainId: ChainId;
        operationsTracked: Nat;
        successfulOperations: Nat;
        failedOperations: Nat;
        averageDuration: Float;
        totalFeesTracked: Float;
        lastUpdated: Int;
        dataPointsCollected: Nat;
    };

    // Chain-specific data collection configurations
    private let defaultConfigs: [ChainConfig] = [
        // Layer 1 Blockchains
        {
            chainId = "BTC";
            enabled = true;
            collectionFrequency = 600_000;
            requiredConfirmations = 6;
            rpcEndpoints = ["https://btc.getblock.io/"];
            dataProviders = [{
                name = "BlockCypher";
                endpoint = "https://api.blockcypher.com/v1/btc/main";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.95;
                costPerQuery = 0.0015;
            }];
            blockTimeMs = 600_000;
            customMetrics = ["fee_rate", "block_height"];
            maxRetries = 3;
            retryDelayMs = 10_000;
        },
        {
            chainId = "ETH";
            enabled = true;
            collectionFrequency = 12_000;
            requiredConfirmations = 12;
            rpcEndpoints = ["https://mainnet.infura.io/v3/", "https://eth-mainnet.g.alchemy.com/v2/"];
            dataProviders = [
                {
                    name = "Etherscan";
                    endpoint = "https://api.etherscan.io/api";
                    apiKey = null;
                    dataType = "transactions";
                    weightage = 0.9;
                    costPerQuery = 0.001;
                },
                {
                    name = "The Graph";
                    endpoint = "https://api.thegraph.com/subgraphs/name/uniswap/uniswap-v3";
                    apiKey = null;
                    dataType = "liquidity";
                    weightage = 0.8;
                    costPerQuery = 0.002;
                }
            ];
            blockTimeMs = 12_000;
            customMetrics = ["gas_used", "gas_price", "base_fee", "priority_fee"];
            maxRetries = 5;
            retryDelayMs = 2_000;
        },
        {
            chainId = "SOL";
            enabled = true;
            collectionFrequency = 400;
            requiredConfirmations = 32;
            rpcEndpoints = ["https://api.mainnet-beta.solana.com"];
            dataProviders = [{
                name = "Solana Explorer";
                endpoint = "https://explorer-api.solana.com/v2";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.85;
                costPerQuery = 0.0005;
            }];
            blockTimeMs = 400;
            customMetrics = ["compute_units_used", "accounts_referenced"];
            maxRetries = 4;
            retryDelayMs = 1_000;
        },
        {
            chainId = "ADA";
            enabled = true;
            collectionFrequency = 20_000;
            requiredConfirmations = 20;
            rpcEndpoints = ["https://cardano-mainnet.blockfrost.io/api/v0"];
            dataProviders = [{
                name = "BlockFrost";
                endpoint = "https://cardano-mainnet.blockfrost.io/api/v0";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.88;
                costPerQuery = 0.001;
            }];
            blockTimeMs = 20_000;
            customMetrics = ["tx_count", "pool_stats"];
            maxRetries = 3;
            retryDelayMs = 2_000;
        },
        {
            chainId = "DOT";
            enabled = true;
            collectionFrequency = 6_000;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://rpc.polkadot.io"];
            dataProviders = [{
                name = "Subscan";
                endpoint = "https://polkadot.api.subscan.io";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.85;
                costPerQuery = 0.001;
            }];
            blockTimeMs = 6_000;
            customMetrics = ["finality", "validator_count"];
            maxRetries = 3;
            retryDelayMs = 2_000;
        },
        {
            chainId = "AVAX";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://api.avax.network/ext/bc/C/rpc"];
            dataProviders = [{
                name = "SnowTrace";
                endpoint = "https://api.snowtrace.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.84;
                costPerQuery = 0.0007;
            }];
            blockTimeMs = 2_000;
            customMetrics = ["gas_used", "c_chain_stats"];
            maxRetries = 4;
            retryDelayMs = 1_500;
        },
        {
            chainId = "ATOM";
            enabled = true;
            collectionFrequency = 6_500;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://cosmos-mainnet-rpc.allthatnode.com:26657"];
            dataProviders = [{
                name = "Mintscan";
                endpoint = "https://api-cosmos.mintscan.io";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.86;
                costPerQuery = 0.0008;
            }];
            blockTimeMs = 6_500;
            customMetrics = ["validator_stats", "ibc_transfers"];
            maxRetries = 3;
            retryDelayMs = 2_000;
        },
        {
            chainId = "ICP";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://ic0.app"];
            dataProviders = [{
                name = "IC Explorer";
                endpoint = "https://ic-explorer.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 1.0;
                costPerQuery = 0.0;
            }];
            blockTimeMs = 1_000;
            customMetrics = ["cycles_used", "execution_time"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "ALGO";
            enabled = true;
            collectionFrequency = 4_500;
            requiredConfirmations = 4;
            rpcEndpoints = ["https://mainnet-api.algonode.cloud"];
            dataProviders = [{
                name = "AlgoExplorer";
                endpoint = "https://algoexplorer.io/api/v2";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.87;
                costPerQuery = 0.0005;
            }];
            blockTimeMs = 4_500;
            customMetrics = ["transaction_fees", "asset_transfers"];
            maxRetries = 3;
            retryDelayMs = 1_500;
        },
        {
            chainId = "NEAR";
            enabled = true;
            collectionFrequency = 1_000;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://rpc.mainnet.near.org"];
            dataProviders = [{
                name = "NEAR Explorer";
                endpoint = "https://explorer-api.mainnet.near.org";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.85;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 1_000;
            customMetrics = ["gas_used", "storage_used"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "XTZ";
            enabled = true;
            collectionFrequency = 30_000;
            requiredConfirmations = 60;
            rpcEndpoints = ["https://mainnet.api.tez.ie"];
            dataProviders = [{
                name = "TzStats";
                endpoint = "https://api.tzstats.com";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.84;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 30_000;
            customMetrics = ["gas_used", "storage_size"];
            maxRetries = 3;
            retryDelayMs = 5_000;
        },
        
        // Layer 2 Solutions & Sidechains
        {
            chainId = "MATIC";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 64;
            rpcEndpoints = ["https://polygon-rpc.com"];
            dataProviders = [{
                name = "Polygonscan";
                endpoint = "https://api.polygonscan.com/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0008;
            }];
            blockTimeMs = 2_000;
            customMetrics = ["gas_used", "gas_price"];
            maxRetries = 4;
            retryDelayMs = 1_500;
        },
        {
            chainId = "ARBI";
            enabled = true;
            collectionFrequency = 250;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://arb1.arbitrum.io/rpc"];
            dataProviders = [{
                name = "Arbiscan";
                endpoint = "https://api.arbiscan.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.82;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 250;
            customMetrics = ["gas_used", "l1_cost"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "OP";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://mainnet.optimism.io"];
            dataProviders = [{
                name = "Optimistic Etherscan";
                endpoint = "https://api-optimistic.etherscan.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.83;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 2_000;
            customMetrics = ["gas_used", "l1_fee"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "ZkSYNC";
            enabled = true;
            collectionFrequency = 1_000;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://api.zksync.io/api/v0.2"];
            dataProviders = [{
                name = "zkSync Explorer";
                endpoint = "https://zksync2-mainnet.zkscan.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0007;
            }];
            blockTimeMs = 1_000;
            customMetrics = ["gas_used", "proof_generation_time"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "IMX";
            enabled = true;
            collectionFrequency = 500;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://api.x.immutable.com/v1"];
            dataProviders = [{
                name = "Immutable X API";
                endpoint = "https://api.x.immutable.com/v1";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.82;
                costPerQuery = 0.0005;
            }];
            blockTimeMs = 500;
            customMetrics = ["gas_free_tx_count", "nft_volume"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "BASE";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://mainnet.base.org"];
            dataProviders = [{
                name = "Basescan";
                endpoint = "https://api.basescan.org/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 2_000;
            customMetrics = ["gas_used", "l1_data_fee"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        
        // App-Specific Chains & Ecosystems
        {
            chainId = "BSC";
            enabled = true;
            collectionFrequency = 3_000;
            requiredConfirmations = 15;
            rpcEndpoints = ["https://bsc-dataseed.binance.org"];
            dataProviders = [{
                name = "BscScan";
                endpoint = "https://api.bscscan.com/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0008;
            }];
            blockTimeMs = 3_000;
            customMetrics = ["gas_used", "validator_count"];
            maxRetries = 4;
            retryDelayMs = 1_500;
        },
        {
            chainId = "FTM";
            enabled = true;
            collectionFrequency = 1_000;
            requiredConfirmations = 2;
            rpcEndpoints = ["https://rpc.ftm.tools"];
            dataProviders = [{
                name = "FTMScan";
                endpoint = "https://api.ftmscan.com/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 1_000;
            customMetrics = ["gas_used", "validator_count"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "CRO";
            enabled = true;
            collectionFrequency = 5_600;
            requiredConfirmations = 15;
            rpcEndpoints = ["https://evm.cronos.org"];
            dataProviders = [{
                name = "Cronoscan";
                endpoint = "https://api.cronoscan.com/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.79;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 5_600;
            customMetrics = ["gas_used", "validator_count"];
            maxRetries = 3;
            retryDelayMs = 2_000;
        },
        {
            chainId = "HBAR";
            enabled = true;
            collectionFrequency = 2_000;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://mainnet-public.mirrornode.hedera.com/api/v1"];
            dataProviders = [{
                name = "Hedera Explorer";
                endpoint = "https://mainnet-public.mirrornode.hedera.com/api/v1";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.83;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 2_000;
            customMetrics = ["gas_used", "consensus_timestamp"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        
        // Emerging Networks
        {
            chainId = "FLOW";
            enabled = true;
            collectionFrequency = 2_500;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://rest-mainnet.onflow.org"];
            dataProviders = [{
                name = "Flow Explorer";
                endpoint = "https://flowscan.org/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.81;
                costPerQuery = 0.0006;
            }];
            blockTimeMs = 2_500;
            customMetrics = ["computation_used", "execution_effort"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "APT";
            enabled = true;
            collectionFrequency = 1_000;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://fullnode.mainnet.aptoslabs.com"];
            dataProviders = [{
                name = "Aptos Explorer";
                endpoint = "https://explorer.aptoslabs.com/api/v1";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0005;
            }];
            blockTimeMs = 1_000;
            customMetrics = ["gas_used", "gas_unit_price"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        },
        {
            chainId = "SUI";
            enabled = true;
            collectionFrequency = 400;
            requiredConfirmations = 1;
            rpcEndpoints = ["https://fullnode.mainnet.sui.io"];
            dataProviders = [{
                name = "Sui Explorer";
                endpoint = "https://explorer-api.sui.io/api";
                apiKey = null;
                dataType = "transactions";
                weightage = 0.8;
                costPerQuery = 0.0005;
            }];
            blockTimeMs = 400;
            customMetrics = ["gas_used", "computation_units"];
            maxRetries = 3;
            retryDelayMs = 1_000;
        }
    ];

    // =========================================================================
    // Core Data Collection Functions
    // =========================================================================
    
    // Initialize data collection system for a new cross-chain operation
    public func initializeOperationTracking(
        sourceChain: ChainId,
        destinationChain: ChainId,
        tokenSymbol: Text,
        amount: Float,
        bridgeUsed: Text,
        txHashSource: Text,
        route: [RouteSegment]
    ) : CrossChainOperation {
        {
            operationId = generateOperationId(sourceChain, destinationChain, txHashSource);
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            tokenSymbol = tokenSymbol;
            amount = amount;
            startTimestamp = Time.now();
            endTimestamp = null;
            status = #InProgress;
            bridgeUsed = bridgeUsed;
            txHashSource = txHashSource;
            txHashDestination = null;
            gasCostSource = 0.0;
            gasCostDestination = null;
            route = route;
            metrics = {
                totalDuration = null;
                bridgeDuration = null;
                routingDuration = null;
                settlementDuration = null;
                totalFee = null;
                slippage = null;
                gasEfficiency = null;
                bridgeEfficiency = null;
                userExperienceScore = null;
                crossChainImpact = null;
            };
            metadataJson = "{}";
        }
    };

    // Capture data from source chain
    public func captureSourceChainData(operation: CrossChainOperation, gasUsed: Float) : CrossChainOperation {
        {
            operation with
            gasCostSource = gasUsed;
        }
    };

    // Update operation with destination chain data
    public func captureDestinationChainData(
        operation: CrossChainOperation,
        txHashDestination: Text,
        status: OperationStatus,
        gasUsed: Float
    ) : CrossChainOperation {
        {
            operation with
            txHashDestination = ?txHashDestination;
            status = status;
            gasCostDestination = ?gasUsed;
            endTimestamp = ?Time.now();
        }
    };

    // Update a specific route segment with actual metrics
    public func updateRouteSegment(
        operation: CrossChainOperation,
        segmentId: Nat,
        status: OperationStatus,
        actualFee: ?Float,
        actualDuration: ?Int
    ) : Result.Result<CrossChainOperation, Text> {
        if (segmentId >= operation.route.size()) {
            return #err("Invalid segment ID");
        };
        
        let updatedRoute = Buffer.fromArray<RouteSegment>(operation.route);
        let segment = updatedRoute.get(segmentId);
        let updatedSegment = {
            segment with
            status = status;
            actualFee = actualFee;
            actualDuration = actualDuration;
        };
        
        updatedRoute.put(segmentId, updatedSegment);
        
        #ok({
            operation with
            route = Buffer.toArray(updatedRoute);
        })
    };

    // Calculate complete metrics for an operation
    public func calculateOperationMetrics(operation: CrossChainOperation) : CrossChainOperation {
        if (Option.isNull(operation.endTimestamp)) {
            return operation; // Can't calculate metrics for incomplete operations
        };
        
        // Calculate basic metrics
        let totalDuration = Option.get(operation.endTimestamp, Time.now()) - operation.startTimestamp;
        
        // Calculate fees and durations across segments
        var totalFee: Float = operation.gasCostSource;
        var bridgeDuration: Int = 0;
        var routingDuration: Int = 0;
        var settlementDuration: Int = 0;
        
        for (segment in operation.route.vals()) {
            switch(segment.actualFee) {
                case (?fee) { totalFee += fee };
                case (null) { totalFee += segment.estimatedFee };
            };
            
            switch(segment.actualDuration) {
                case (?duration) {
                    switch(segment.segmentType) {
                        case (#Bridge) { bridgeDuration += duration };
                        case (#Settlement) { settlementDuration += duration };
                        case (_) { routingDuration += duration };
                    };
                };
                case (null) {}; // Skip if no actual duration
            };
        };
        
        // Add destination gas costs if available
        switch (operation.gasCostDestination) {
            case (?gasCost) { totalFee += gasCost };
            case (null) {};
        };
        
        // Calculate efficiency metrics
        let gasEfficiency = if (totalFee > 0) {
            Some(operation.amount / totalFee)
        } else {
            null
        };
        
        // Bridge efficiency based on time and cost
        let bridgeEfficiency = if (bridgeDuration > 0 and totalFee > 0) {
            Some(Float.fromInt(1_000_000 / bridgeDuration) / totalFee)
        } else {
            null
        };
        
        // User experience score (simplified)
        let userExperienceScore = if (totalDuration > 0) {
            // Lower time and fees = better score
            Some(10.0 - Float.min(9.9, Float.fromInt(totalDuration) / 1_000_000.0 + totalFee * 10.0))
        } else {
            null
        };
        
        // Calculate cross-chain impact
        // (This is a placeholder - would normally factor in market depth, etc.)
        let crossChainImpact = Some(operation.amount / 10_000.0); // Simplified impact metric
        
        // Return updated operation with metrics
        {
            operation with
            metrics = {
                totalDuration = ?totalDuration;
                bridgeDuration = ?bridgeDuration;
                routingDuration = ?routingDuration;
                settlementDuration = ?settlementDuration;
                totalFee = ?totalFee;
                slippage = null; // Would require price data comparison
                gasEfficiency = gasEfficiency;
                bridgeEfficiency = bridgeEfficiency;
                userExperienceScore = userExperienceScore;
                crossChainImpact = crossChainImpact;
            };
        }
    };

    // =========================================================================
    // Chain-Specific Collection Functions
    // =========================================================================

    // Get configuration for a specific chain
    public func getChainConfig(chainId: ChainId) : ?ChainConfig {
        for (config in defaultConfigs.vals()) {
            if (config.chainId == chainId) {
                return ?config;
            };
        };
        null
    };

    // Collect chain-specific data
    public func collectChainSpecificData(chainId: ChainId, txHash: Text) : async Result.Result<Text, Text> {
        let configOpt = getChainConfig(chainId);
        switch (configOpt) {
            case (null) {
                return #err("Chain configuration not found for: " # chainId);
            };
            case (?config) {
                if (not config.enabled) {
                    return #err("Data collection disabled for chain: " # chainId);
                };
                
                // In a real implementation, this would make external calls
                // to the configured RPC endpoints and data providers
                
                // Simulating data collection result
                let data = "{\"txHash\": \"" # txHash # "\", \"chainId\": \"" # chainId # 
                          "\", \"timestamp\": " # Int.toText(Time.now()) # 
                          ", \"status\": \"success\", \"metrics\": { ... }}";
                
                return #ok(data);
            };
        };
    };
    
    // Create cross-chain operation statistics
    public func generateChainCollectionStats(chainId: ChainId) : CollectionStats {
        // In a real implementation, these would be calculated from actual data
        {
            chainId = chainId;
            operationsTracked = 100;
            successfulOperations = 94;
            failedOperations = 6;
            averageDuration = 45_000.0; // milliseconds
            totalFeesTracked = 12.5;
            lastUpdated = Time.now();
            dataPointsCollected = 2_500;
        }
    };

    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    // Generate a unique operation ID
    private func generateOperationId(sourceChain: ChainId, destinationChain: ChainId, txHash: Text) : Text {
        sourceChain # "-" # destinationChain # "-" # txHash # "-" # Int.toText(Time.now())
    };
    
    // Check if a chain is supported
    public func isChainSupported(chainId: ChainId) : Bool {
        for (config in defaultConfigs.vals()) {
            if (config.chainId == chainId) {
                return true;
            };
        };
        false
    };
    
    // Get list of supported chains
    public func getSupportedChains() : [ChainId] {
        Array.map<ChainConfig, ChainId>(
            defaultConfigs, 
            func (config: ChainConfig) : ChainId { config.chainId }
        )
    };
    
    // Log operation to debug console (useful during development)
    public func logOperation(operation: CrossChainOperation) : () {
        Debug.print("Cross-Chain Operation: " # operation.operationId);
        Debug.print("From: " # operation.sourceChain # " To: " # operation.destinationChain);
        Debug.print("Token: " # operation.tokenSymbol # " Amount: " # Float.toText(operation.amount));
        Debug.print("Status: " # debugStatus(operation.status));
        Debug.print("Route segments: " # Nat.toText(operation.route.size()));
    };
    
    // Helper to convert status to debug string
    private func debugStatus(status: OperationStatus) : Text {
        switch(status) {
            case (#Pending) { "Pending" };
            case (#InProgress) { "InProgress" };
            case (#Completed) { "Completed" };
            case (#Failed) { "Failed" };
            case (#TimedOut) { "TimedOut" };
            case (#Cancelled) { "Cancelled" };
            case (#BridgeLocked) { "BridgeLocked" };
            case (#PartiallyCompleted) { "PartiallyCompleted" };
        }
    };
    
    // Create a sample/demo operation for testing
    public func createSampleOperation() : CrossChainOperation {
        let routeSegments = [
            {
                segmentId = 0;
                segmentType = #Wrap;
                fromToken = "ETH";
                toToken = "WETH";
                bridgeOrDex = "Ethereum Native";
                estimatedFee = 0.001;
                actualFee = ?0.00095;
                estimatedDuration = 12_000;
                actualDuration = ?11_500;
                status = #Completed;
            },
            {
                segmentId = 1;
                segmentType = #Swap;
                fromToken = "WETH";
                toToken = "USDC";
                bridgeOrDex = "Uniswap V3";
                estimatedFee = 0.003;
                actualFee = ?0.0035;
                estimatedDuration = 15_000;
                actualDuration = ?16_200;
                status = #Completed;
            },
            {
                segmentId = 2;
                segmentType = #Bridge;
                fromToken = "USDC";
                toToken = "USDC";
                bridgeOrDex = "Portal Bridge";
                estimatedFee = 0.02;
                actualFee = ?0.02;
                estimatedDuration = 600_000;
                actualDuration = ?540_000;
                status = #Completed;
            },
            {
                segmentId = 3;
                segmentType = #Swap;
                fromToken = "USDC";
                toToken = "ICP";
                bridgeOrDex = "Zenswap";
                estimatedFee = 0.005;
                actualFee = ?0.0048;
                estimatedDuration = 2_000;
                actualDuration = ?1_800;
                status = #Completed;
            }
        ];
        
        let operation: CrossChainOperation = {
            operationId = "ETH-ICP-0x123456789-" # Int.toText(Time.now());
            sourceChain = "ETH";
            destinationChain = "ICP";
            tokenSymbol = "ETH";
            amount = 1.5;
            startTimestamp = Time.now() - 600_000_000;
            endTimestamp = ?Time.now();
            status = #Completed;
            bridgeUsed = "Portal Bridge";
            txHashSource = "0x123456789abcdef123456789abcdef123456789abcdef123456789abcdef1234";
            txHashDestination = ?"efcdab9876543210efcdab9876543210efcdab9876543210efcdab9876543210";
            gasCostSource = 0.005;
            gasCostDestination = ?0.002;
            route = routeSegments;
            metrics = {
                totalDuration = ?569_500;
                bridgeDuration = ?540_000;
                routingDuration = ?18_000;
                settlementDuration = ?11_500;
                totalFee = ?0.0363;
                slippage = ?0.0015;
                gasEfficiency = ?41.32;
                bridgeEfficiency = ?11.25;
                userExperienceScore = ?8.2;
                crossChainImpact = ?0.00015;
            };
            metadataJson = "{\"sourceGasPrice\":25,\"destGasPrice\":0.000005,\"sourceBlockNumber\":12345678}";
        };
        
        operation
    };
};
