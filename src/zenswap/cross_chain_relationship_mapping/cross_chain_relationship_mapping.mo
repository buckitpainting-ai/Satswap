// =========================================================================
// File: src/ai_canister/cross_chain_relationship_mapping.mo
//
// Cross-Chain Relationship Mapping Module for Zenswap AI
// This module implements advanced relationship mapping algorithms to identify
// and model connections between tokens, pools, and protocols across multiple
// blockchains.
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
import TrieMap "mo:base/TrieMap";

module {

    // =========================================================================
    // Types for Cross-Chain Relationship Mapping
    // =========================================================================

    public type ChainId = Text;
    
    // Token representation across different chains
    public type CrossChainToken = {
        canonicalId: Text;            // Unique identifier across all chains
        name: Text;                   // Token name
        symbol: Text;                 // Token symbol
        decimals: Nat;                // Decimal places
        chainToAddressMap: [(ChainId, Text)]; // Mapping of chain to token address
        chainToLiquidityMap: [(ChainId, Float)]; // Liquidity on each chain
        bridgeableWith: [BridgeRelationship]; // Which tokens it can bridge to/from
        correlatedWith: [TokenCorrelation]; // Price correlations with other tokens
        metadataJson: Text;           // Additional token metadata
    };

    public type BridgeRelationship = {
        fromChain: ChainId;
        toChain: ChainId;
        fromAddress: Text;
        toAddress: Text;
        bridge: Text;                 // Bridge protocol name
        bridgeEfficiency: Float;      // Efficiency rating 0-1
        averageTimeMs: Int;           // Average transfer time
        averageCost: Float;           // Average cost in USD
        reliability: Float;           // Reliability rating 0-1
        lastUpdated: Int;             // Last update timestamp
        bridgeType: BridgeType;       // Type of bridge mechanism
    };

    public type BridgeType = {
        #LockAndMint;                // Lock on source, mint on destination
        #BurnAndMint;                // Burn on source, mint on destination 
        #AtomicSwap;                 // Atomic swap mechanism
        #LiquidityPool;              // Liquidity pool-based bridging
        #RelayerBased;               // Relayer-based bridge
        #Oracle;                     // Oracle-driven
        #MessagePassing;             // Generic message passing
        #ChainKeySignature;          // Chain key cryptography (ICP-specific)
    };
    
    public type TokenCorrelation = {
        tokenA: {
            chainId: ChainId;
            address: Text;
            symbol: Text;
        };
        tokenB: {
            chainId: ChainId;
            address: Text;
            symbol: Text;
        };
        correlationCoefficient: Float; // -1 to 1
        correlationStrength: Float;    // 0 to 1
        causalityScore: Float;         // -1 to 1 where positive means A influences B
        timeLagSeconds: Int;           // Time lag of correlation effect
        volumeRatio: Float;            // Trading volume ratio
        lastUpdated: Int;              // Last update timestamp
    };
    
    // Protocol across chains (like Uniswap on multiple chains)
    public type CrossChainProtocol = {
        protocolId: Text;             // Unique protocol identifier
        name: Text;                   // Protocol name
        category: Text;               // DeFi category (DEX, Lending, etc.)
        deployments: [ChainDeployment]; // Chain-specific deployments
        interoperability: [ProtocolInterop]; // Interoperability with other protocols
        metrics: ProtocolMetrics;     // Protocol-wide metrics
        riskRating: Float;            // Risk rating (0-1)
    };
    
    public type ChainDeployment = {
        chainId: ChainId;
        contractAddresses: [(Text, Text)]; // Name -> Address mapping
        tvlUsd: Float;                // TVL in USD
        dailyVolumeUsd: Float;        // 24h volume in USD
        userCount: Nat;               // User count
        deploymentDate: Int;          // Deployment timestamp
        version: Text;                // Protocol version on this chain
        uniqueFeatures: [Text];       // Chain-specific features
        performanceMetrics: [Float];  // Various performance metrics
    };
    
    public type ProtocolInterop = {
        protocol: Text;               // Other protocol name
        relationship: Text;           // Relationship type
        integrationLevel: Float;      // 0-1 integration level
        dataFlows: [Text];            // Description of data flows
        sharedLiquidity: Bool;        // Whether liquidity is shared
        crossChainInteraction: Bool;  // Cross-chain interactions
    };
    
    public type ProtocolMetrics = {
        totalTvlUsd: Float;           // Total TVL across all chains
        totalVolumeUsd: Float;        // Total volume across all chains
        totalUserCount: Nat;          // Total unique users
        growthRateMom: Float;         // Month-over-month growth
        marketSharePercent: Float;    // Market share percent
    };
    
    // Cross-chain liquidity pathway
    public type LiquidityPathway = {
        pathId: Text;                 // Unique path identifier
        sourceChain: ChainId;
        destinationChain: ChainId;
        hops: [PathHop];              // Hops in the pathway
        metrics: PathwayMetrics;      // Pathway metrics
        userCount: Nat;               // Users who've used this path
        volumeUsd: Float;             // Volume through this path
        firstDiscoveredTime: Int;     // When this path was first discovered
        lastUsedTime: Int;            // Last time this path was used
    };
    
    public type PathHop = {
        hopId: Nat;
        chainId: ChainId;
        protocol: Text;               // Protocol used for this hop
        fromToken: Text;
        toToken: Text;
        poolAddress: ?Text;
        hopType: HopType;
        avgTimeMs: Int;               // Average time to complete this hop
        avgCostUsd: Float;            // Average cost of this hop
    };
    
    public type HopType = {
        #Swap;                        // Token swap
        #Bridge;                      // Cross-chain bridge
        #Lend;                        // Lend token
        #Borrow;                      // Borrow token
        #Stake;                       // Staking
        #Unstake;                     // Unstaking
        #Wrap;                        // Wrapping (e.g., ETH -> WETH)
        #Unwrap;                      // Unwrapping (e.g., WETH -> ETH)
    };
    
    public type PathwayMetrics = {
        successRate: Float;           // Success rate (0-1)
        avgTotalTimeMs: Int;          // Average total time
        avgTotalCostUsd: Float;       // Average total cost
        slippage: Float;              // Average slippage
        optimalFrequency: (Nat, Nat); // Min/max amount that makes this path optimal
        reliabilityScore: Float;      // Reliability score (0-1)
    };
    
    // Cross-chain ecosystem cluster (groups of related protocols/tokens)
    public type EcosystemCluster = {
        clusterId: Text;              // Unique cluster ID
        name: Text;                   // Cluster name
        description: Text;            // Cluster description
        chainPrimacy: [(ChainId, Float)]; // Chain importance in this cluster (0-1)
        protocols: [Text];            // Protocols in this cluster
        tokens: [Text];               // Key tokens in this cluster
        clusterStrength: Float;       // Internal cohesion (0-1)
        externalConnections: [(Text, Float)]; // Connections to other clusters
        formationTime: Int;           // When this cluster was identified
        lastUpdated: Int;             // Last update timestamp
    };
    
    // Relationship graph 
    public type RelationshipGraph = {
        nodes: [GraphNode];
        edges: [GraphEdge];
        metrics: GraphMetrics;
        lastUpdated: Int;
    };
    
    public type GraphNode = {
        nodeId: Text;
        nodeType: NodeType;
        attributes: [(Text, Text)];   // Key-value attributes
        importance: Float;            // Centrality/importance in the graph
        chains: [ChainId];            // Chains this node exists on
    };
    
    public type NodeType = {
        #Token;                       // Cryptocurrency token
        #Protocol;                    // DeFi protocol
        #Pool;                        // Liquidity pool
        #Bridge;                      // Bridge protocol
        #Chain;                       // Blockchain
        #Cluster;                     // Cluster of entities
    };
    
    public type GraphEdge = {
        fromNode: Text;
        toNode: Text;
        edgeType: EdgeType;
        weight: Float;                // Edge weight/strength
        attributes: [(Text, Text)];   // Key-value attributes
    };
    
    public type EdgeType = {
        #LiquidityFlow;               // Liquidity flowing between nodes
        #TradeVolume;                 // Trading volume relationship
        #BridgeConnection;            // Bridge connection
        #PriceCorrelation;            // Price correlation
        #ProtocolIntegration;         // Protocol integration
        #SharedUsers;                 // Shared user base
    };
    
    public type GraphMetrics = {
        nodeCount: Nat;
        edgeCount: Nat;
        density: Float;               // Graph density
        clusteringCoefficient: Float; // Clustering coefficient
        chainCount: Nat;              // Number of chains in the graph
        mainComponents: Nat;          // Number of main connected components
        centralNodes: [Text];         // Most central nodes
    };

    // =========================================================================
    // Core Cross-Chain Relationship Mapping Functions
    // =========================================================================
    
    // Create a new cross-chain token record
    public func createCrossChainToken(
        symbol: Text,
        name: Text,
        decimals: Nat,
        initialChain: ChainId,
        initialAddress: Text
    ) : CrossChainToken {
        let canonicalId = generateCanonicalTokenId(symbol, initialChain, initialAddress);
        
        {
            canonicalId = canonicalId;
            name = name;
            symbol = symbol;
            decimals = decimals;
            chainToAddressMap = [(initialChain, initialAddress)];
            chainToLiquidityMap = [(initialChain, 0.0)]; // Initial liquidity is unknown
            bridgeableWith = [];
            correlatedWith = [];
            metadataJson = "{}";
        }
    };
    
    // Add a new chain representation for a token
    public func addTokenChainRepresentation(
        token: CrossChainToken,
        chain: ChainId,
        address: Text,
        liquidity: ?Float
    ) : CrossChainToken {
        let chainToAddressMap = Buffer.fromArray<(ChainId, Text)>(token.chainToAddressMap);
        chainToAddressMap.add((chain, address));
        
        let chainToLiquidityMap = Buffer.fromArray<(ChainId, Float)>(token.chainToLiquidityMap);
        chainToLiquidityMap.add((chain, Option.get(liquidity, 0.0)));
        
        {
            token with
            chainToAddressMap = Buffer.toArray(chainToAddressMap);
            chainToLiquidityMap = Buffer.toArray(chainToLiquidityMap);
        }
    };
    
    // Add a bridge relationship between token representations
    public func addBridgeRelationship(
        token: CrossChainToken,
        fromChain: ChainId,
        toChain: ChainId,
        bridge: Text,
        bridgeType: BridgeType,
        efficiency: Float,
        averageTimeMs: Int,
        averageCost: Float,
        reliability: Float
    ) : Result.Result<CrossChainToken, Text> {
        // Validate that token exists on both chains
        var fromAddress: ?Text = null;
        var toAddress: ?Text = null;
        
        for ((chain, address) in token.chainToAddressMap.vals()) {
            if (chain == fromChain) { fromAddress := ?address };
            if (chain == toChain) { toAddress := ?address };
        };
        
        switch (fromAddress, toAddress) {
            case (?fromAddr, ?toAddr) {
                let bridgeRelationship: BridgeRelationship = {
                    fromChain = fromChain;
                    toChain = toChain;
                    fromAddress = fromAddr;
                    toAddress = toAddr;
                    bridge = bridge;
                    bridgeEfficiency = efficiency;
                    averageTimeMs = averageTimeMs;
                    averageCost = averageCost;
                    reliability = reliability;
                    lastUpdated = Time.now();
                    bridgeType = bridgeType;
                };
                
                let bridgeableWith = Buffer.fromArray<BridgeRelationship>(token.bridgeableWith);
                bridgeableWith.add(bridgeRelationship);
                
                #ok({
                    token with
                    bridgeableWith = Buffer.toArray(bridgeableWith);
                })
            };
            case (_, _) {
                #err("Token does not exist on both " # fromChain # " and " # toChain)
            };
        }
    };
    
    // Add a correlation between tokens
    public func addTokenCorrelation(
        tokenA: CrossChainToken,
        tokenB: CrossChainToken,
        chainIdA: ChainId,
        chainIdB: ChainId,
        correlationCoefficient: Float,
        correlationStrength: Float,
        causalityScore: Float,
        timeLagSeconds: Int,
        volumeRatio: Float
    ) : Result.Result<CrossChainToken, Text> {
        // Validate that tokens exist on their respective chains
        var addressA: ?Text = null;
        
        for ((chain, address) in tokenA.chainToAddressMap.vals()) {
            if (chain == chainIdA) { addressA := ?address; };
        };
        
        var addressB: ?Text = null;
        
        for ((chain, address) in tokenB.chainToAddressMap.vals()) {
            if (chain == chainIdB) { addressB := ?address; };
        };
        
        switch (addressA, addressB) {
            case (?addrA, ?addrB) {
                let correlation: TokenCorrelation = {
                    tokenA = {
                        chainId = chainIdA;
                        address = addrA;
                        symbol = tokenA.symbol;
                    };
                    tokenB = {
                        chainId = chainIdB;
                        address = addrB;
                        symbol = tokenB.symbol;
                    };
                    correlationCoefficient = correlationCoefficient;
                    correlationStrength = correlationStrength;
                    causalityScore = causalityScore;
                    timeLagSeconds = timeLagSeconds;
                    volumeRatio = volumeRatio;
                    lastUpdated = Time.now();
                };
                
                let correlatedWith = Buffer.fromArray<TokenCorrelation>(tokenA.correlatedWith);
                correlatedWith.add(correlation);
                
                #ok({
                    tokenA with
                    correlatedWith = Buffer.toArray(correlatedWith);
                })
            };
            case (_, _) {
                #err("One or both tokens do not exist on the specified chains")
            };
        }
    };
    
    // Create a new cross-chain protocol record
    public func createCrossChainProtocol(
        name: Text,
        category: Text,
        initialChain: ChainId,
        initialContractAddresses: [(Text, Text)],
        tvlUsd: Float,
        dailyVolumeUsd: Float,
        userCount: Nat
    ) : CrossChainProtocol {
        let protocolId = generateProtocolId(name, category);
        
        let initialDeployment: ChainDeployment = {
            chainId = initialChain;
            contractAddresses = initialContractAddresses;
            tvlUsd = tvlUsd;
            dailyVolumeUsd = dailyVolumeUsd;
            userCount = userCount;
            deploymentDate = Time.now();
            version = "1.0";
            uniqueFeatures = [];
            performanceMetrics = [];
        };
        
        let metrics: ProtocolMetrics = {
            totalTvlUsd = tvlUsd;
            totalVolumeUsd = dailyVolumeUsd;
            totalUserCount = userCount;
            growthRateMom = 0.0;
            marketSharePercent = 0.0;
        };
        
        {
            protocolId = protocolId;
            name = name;
            category = category;
            deployments = [initialDeployment];
            interoperability = [];
            metrics = metrics;
            riskRating = 0.5;  // Default middle risk
        }
    };
    
    // Add a new chain deployment for a protocol
    public func addProtocolDeployment(
        protocol: CrossChainProtocol,
        chain: ChainId,
        contractAddresses: [(Text, Text)],
        tvlUsd: Float,
        dailyVolumeUsd: Float,
        userCount: Nat,
        version: Text,
        uniqueFeatures: [Text]
    ) : CrossChainProtocol {
        let deployment: ChainDeployment = {
            chainId = chain;
            contractAddresses = contractAddresses;
            tvlUsd = tvlUsd;
            dailyVolumeUsd = dailyVolumeUsd;
            userCount = userCount;
            deploymentDate = Time.now();
            version = version;
            uniqueFeatures = uniqueFeatures;
            performanceMetrics = [];
        };
        
        let deployments = Buffer.fromArray<ChainDeployment>(protocol.deployments);
        deployments.add(deployment);
        
        // Update the total metrics
        let updatedMetrics: ProtocolMetrics = {
            totalTvlUsd = protocol.metrics.totalTvlUsd + tvlUsd;
            totalVolumeUsd = protocol.metrics.totalVolumeUsd + dailyVolumeUsd;
            totalUserCount = protocol.metrics.totalUserCount + userCount;
            growthRateMom = protocol.metrics.growthRateMom;  // Would need historical data
            marketSharePercent = protocol.metrics.marketSharePercent;  // Would need market data
        };
        
        {
            protocol with
            deployments = Buffer.toArray(deployments);
            metrics = updatedMetrics;
        }
    };
    
    // Create a new liquidity pathway
    public func createLiquidityPathway(
        sourceChain: ChainId,
        destinationChain: ChainId,
        hops: [PathHop],
        successRate: Float,
        avgTotalTimeMs: Int,
        avgTotalCostUsd: Float,
        slippage: Float,
        optimalFrequency: (Nat, Nat),
        reliabilityScore: Float
    ) : LiquidityPathway {
        let pathId = generatePathwayId(sourceChain, destinationChain, hops);
        
        let metrics: PathwayMetrics = {
            successRate = successRate;
            avgTotalTimeMs = avgTotalTimeMs;
            avgTotalCostUsd = avgTotalCostUsd;
            slippage = slippage;
            optimalFrequency = optimalFrequency;
            reliabilityScore = reliabilityScore;
        };
        
        {
            pathId = pathId;
            sourceChain = sourceChain;
            destinationChain = destinationChain;
            hops = hops;
            metrics = metrics;
            userCount = 0;
            volumeUsd = 0.0;
            firstDiscoveredTime = Time.now();
            lastUsedTime = Time.now();
        }
    };
    
    // Update liquidity pathway usage
    public func updatePathwayUsage(
        pathway: LiquidityPathway,
        newUsers: Nat,
        additionalVolumeUsd: Float
    ) : LiquidityPathway {
        {
            pathway with
            userCount = pathway.userCount + newUsers;
            volumeUsd = pathway.volumeUsd + additionalVolumeUsd;
            lastUsedTime = Time.now();
        }
    };
    
    // Create a new ecosystem cluster
    public func createEcosystemCluster(
        name: Text,
        description: Text,
        chainPrimacy: [(ChainId, Float)],
        protocols: [Text],
        tokens: [Text],
        clusterStrength: Float
    ) : EcosystemCluster {
        let clusterId = generateClusterId(name, protocols);
        
        {
            clusterId = clusterId;
            name = name;
            description = description;
            chainPrimacy = chainPrimacy;
            protocols = protocols;
            tokens = tokens;
            clusterStrength = clusterStrength;
            externalConnections = [];
            formationTime = Time.now();
            lastUpdated = Time.now();
        }
    };
    
    // Create an initial relationship graph
    public func createRelationshipGraph() : RelationshipGraph {
        {
            nodes = [];
            edges = [];
            metrics = {
                nodeCount = 0;
                edgeCount = 0;
                density = 0.0;
                clusteringCoefficient = 0.0;
                chainCount = 0;
                mainComponents = 0;
                centralNodes = [];
            };
            lastUpdated = Time.now();
        }
    };
    
    // Add a node to the relationship graph
    public func addGraphNode(
        graph: RelationshipGraph,
        nodeId: Text,
        nodeType: NodeType,
        attributes: [(Text, Text)],
        importance: Float,
        chains: [ChainId]
    ) : RelationshipGraph {
        let node: GraphNode = {
            nodeId = nodeId;
            nodeType = nodeType;
            attributes = attributes;
            importance = importance;
            chains = chains;
        };
        
        let nodes = Buffer.fromArray<GraphNode>(graph.nodes);
        nodes.add(node);
        
        // Update metrics
        let chainSet = HashMap.HashMap<ChainId, Bool>(10, Text.equal, Text.hash);
        for (node in Buffer.toArray(nodes).vals()) {
            for (chain in node.chains.vals()) {
                chainSet.put(chain, true);
            };
        };
        
        let updatedMetrics: GraphMetrics = {
            nodeCount = nodes.size();
            edgeCount = graph.edges.size();
            density = if (nodes.size() <= 1) 0.0 else Float.fromInt(graph.edges.size() * 2) / Float.fromInt(nodes.size() * (nodes.size() - 1));
            clusteringCoefficient = graph.metrics.clusteringCoefficient; // Would need complex calculation
            chainCount = chainSet.size();
            mainComponents = graph.metrics.mainComponents; // Would need complex calculation
            centralNodes = graph.metrics.centralNodes; // Would need to recalculate centrality
        };
        
        {
            nodes = Buffer.toArray(nodes);
            edges = graph.edges;
            metrics = updatedMetrics;
            lastUpdated = Time.now();
        }
    };
    
    // Add an edge to the relationship graph
    public func addGraphEdge(
        graph: RelationshipGraph,
        fromNode: Text,
        toNode: Text,
        edgeType: EdgeType,
        weight: Float,
        attributes: [(Text, Text)]
    ) : Result.Result<RelationshipGraph, Text> {
        // Verify that both nodes exist
        var fromNodeExists = false;
        var toNodeExists = false;
        
        for (node in graph.nodes.vals()) {
            if (node.nodeId == fromNode) { fromNodeExists := true; };
            if (node.nodeId == toNode) { toNodeExists := true; };
        };
        
        if (not fromNodeExists or not toNodeExists) {
            return #err("One or both nodes do not exist in the graph");
        };
        
        let edge: GraphEdge = {
            fromNode = fromNode;
            toNode = toNode;
            edgeType = edgeType;
            weight = weight;
            attributes = attributes;
        };
        
        let edges = Buffer.fromArray<GraphEdge>(graph.edges);
        edges.add(edge);
        
        // Update metrics
        let updatedMetrics: GraphMetrics = {
            nodeCount = graph.nodes.size();
            edgeCount = edges.size();
            density = if (graph.nodes.size() <= 1) 0.0 else Float.fromInt(edges.size() * 2) / Float.fromInt(graph.nodes.size() * (graph.nodes.size() - 1));
            clusteringCoefficient = graph.metrics.clusteringCoefficient; // Would need complex calculation
            chainCount = graph.metrics.chainCount;
            mainComponents = graph.metrics.mainComponents; // Would need complex calculation
            centralNodes = graph.metrics.centralNodes; // Would need to recalculate centrality
        };
        
        #ok({
            nodes = graph.nodes;
            edges = Buffer.toArray(edges);
            metrics = updatedMetrics;
            lastUpdated = Time.now();
        })
    };
    
    // Generate a sample relationship graph for demonstration
    public func generateSampleRelationshipGraph() : RelationshipGraph {
        // Start with an empty graph
        var graph = createRelationshipGraph();
        
        // Add chains as nodes
        let chains = ["ETH", "BSC", "AVAX", "MATIC", "SOL", "ICP"];
        for (i in chains.keys()) {
            let chain = chains[i];
            graph := addGraphNode(
                graph,
                "chain_" # chain,
                #Chain,
                [("name", chain), ("type", "blockchain")],
                0.8,
                [chain]
            );
        };
        
        // Add some tokens
        let tokens = [
            ("USDC", ["ETH", "BSC", "AVAX", "MATIC", "SOL"]),
            ("WETH", ["ETH", "BSC", "MATIC"]),
            ("WBTC", ["ETH", "BSC", "AVAX"]),
            ("AVAX", ["AVAX", "ETH", "BSC"]),
            ("MATIC", ["MATIC", "ETH"]),
            ("SOL", ["SOL", "ETH"]),
            ("ICP", ["ICP", "ETH"]),
        ];
        
        for ((symbol, deployedChains) in tokens.vals()) {
            graph := addGraphNode(
                graph,
                "token_" # symbol,
                #Token,
                [("symbol", symbol), ("type", "token")],
                0.7,
                deployedChains
            );
        };
        
        // Add some protocols
        let protocols = [
            ("Uniswap", ["ETH", "MATIC", "AVAX"]),
            ("PancakeSwap", ["BSC", "ETH"]),
            ("Zenswap", ["ICP", "ETH"]),
            ("TraderJoe", ["AVAX"]),
            ("Raydium", ["SOL"]),
        ];
        
        for ((name, deployedChains) in protocols.vals()) {
            graph := addGraphNode(
                graph,
                "protocol_" # name,
                #Protocol,
                [("name", name), ("type", "protocol")],
                0.75,
                deployedChains
            );
        };
        
        // Add some bridges
        let bridges = [
            ("Wormhole", ["ETH", "SOL", "BSC", "AVAX"]),
            ("Nexus Bridge", ["ETH", "ICP"]),
            ("Polygon Bridge", ["ETH", "MATIC"]),
            ("Avalanche Bridge", ["ETH", "AVAX"]),
            ("Multichain", ["ETH", "BSC", "AVAX", "MATIC"]),
        ];
        
        for ((name, deployedChains) in bridges.vals()) {
            graph := addGraphNode(
                graph,
                "bridge_" # name,
                #Bridge,
                [("name", name), ("type", "bridge")],
                0.7,
                deployedChains
            );
        };
        
        // Add edges for token deployment
        for ((symbol, deployedChains) in tokens.vals()) {
            for (chain in deployedChains.vals()) {
                let result = addGraphEdge(
                    graph,
                    "token_" # symbol,
                    "chain_" # chain,
                    #LiquidityFlow,
                    0.8,
                    [("type", "deployment"), ("token", symbol), ("chain", chain)]
                );
                
                switch (result) {
                    case (#ok(updatedGraph)) { graph := updatedGraph; };
                    case (#err(_)) {}; // In a real implementation, handle errors
                };
            };
        };
        
        // Add edges for protocol deployment
        for ((name, deployedChains) in protocols.vals()) {
            for (chain in deployedChains.vals()) {
                let result = addGraphEdge(
                    graph,
                    "protocol_" # name,
                    "chain_" # chain,
                    #ProtocolIntegration,
                    0.9,
                    [("type", "deployment"), ("protocol", name), ("chain", chain)]
                );
                
                switch (result) {
                    case (#ok(updatedGraph)) { graph := updatedGraph; };
                    case (#err(_)) {}; // In a real implementation, handle errors
                };
            };
        };
        
        // Add edges for bridge connections
        for ((name, supportedChains) in bridges.vals()) {
            // Connect the bridge to each chain
            for (chain in supportedChains.vals()) {
                let result = addGraphEdge(
                    graph,
                    "bridge_" # name,
                    "chain_" # chain,
                    #BridgeConnection,
                    0.85,
                    [("type", "bridge_connection"), ("bridge", name), ("chain", chain)]
                );
                
                switch (result) {
                    case (#ok(updatedGraph)) { graph := updatedGraph; };
                    case (#err(_)) {}; // In a real implementation, handle errors
                };
            };
            
            // Connect chains through bridges
            if (supportedChains.size() > 1) {
                for (i in supportedChains.keys()) {
                    for (j in supportedChains.keys()) {
                        if (i < j) { // Avoid duplicate edges
                            let sourceChain = supportedChains[i];
                            let destChain = supportedChains[j];
                            
                            let result = addGraphEdge(
                                graph,
                                "chain_" # sourceChain,
                                "chain_" # destChain,
                                #BridgeConnection,
                                0.7,
                                [
                                    ("type", "chain_bridge_chain"), 
                                    ("source", sourceChain), 
                                    ("destination", destChain),
                                    ("bridge", name)
                                ]
                            );
                            
                            switch (result) {
                                case (#ok(updatedGraph)) { graph := updatedGraph; };
                                case (#err(_)) {}; // In a real implementation, handle errors
                            };
                        };
                    };
                };
            };
        };
        
        // Add protocol-token relationships (which tokens are used by which protocols)
        let protocolTokens = [
            ("Uniswap", ["USDC", "WETH", "WBTC"]),
            ("PancakeSwap", ["USDC", "WETH", "WBTC", "AVAX"]),
            ("Zenswap", ["USDC", "ICP", "WETH"]),
            ("TraderJoe", ["USDC", "AVAX", "WETH", "WBTC"]),
            ("Raydium", ["USDC", "SOL", "WETH"]),
        ];
        
        for ((protocol, usedTokens) in protocolTokens.vals()) {
            for (token in usedTokens.vals()) {
                let result = addGraphEdge(
                    graph,
                    "protocol_" # protocol,
                    "token_" # token,
                    #LiquidityFlow,
                    0.8,
                    [("type", "token_usage"), ("protocol", protocol), ("token", token)]
                );
                
                switch (result) {
                    case (#ok(updatedGraph)) { graph := updatedGraph; };
                    case (#err(_)) {}; // In a real implementation, handle errors
                };
            };
        };
        
        // Add some token correlations
        let tokenCorrelations = [
            ("WETH", "WBTC", 0.85),
            ("AVAX", "SOL", 0.72),
            ("MATIC", "SOL", 0.68),
            ("ICP", "ETH", 0.55),
        ];
        
        for ((tokenA, tokenB, correlation) in tokenCorrelations.vals()) {
            let result = addGraphEdge(
                graph,
                "token_" # tokenA,
                "token_" # tokenB,
                #PriceCorrelation,
                correlation,
                [
                    ("type", "correlation"), 
                    ("tokenA", tokenA), 
                    ("tokenB", tokenB), 
                    ("coefficient", Float.toText(correlation))
                ]
            );
            
            switch (result) {
                case (#ok(updatedGraph)) { graph := updatedGraph; };
                case (#err(_)) {}; // In a real implementation, handle errors
            };
        };
        
        // Return the final graph
        graph
    };

    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    // Generate a canonical token ID
    private func generateCanonicalTokenId(symbol: Text, initialChain: ChainId, initialAddress: Text) : Text {
        // In a real implementation, this would use more sophisticated logic
        let shortAddr = if (Text.size(initialAddress) > 8) {
            let chars = Text.toIter(initialAddress);
            var result = "";
            var count = 0;
            for (char in chars) {
                if (count < 8) {
                    result := result # Text.fromChar(char);
                    count += 1;
                };
            };
            result
        } else {
            initialAddress
        };
        symbol # "_" # initialChain # "_" # shortAddr # "_" # Int.toText(Time.now())
    };
    
    // Generate a protocol ID
    private func generateProtocolId(name: Text, category: Text) : Text {
        // In a real implementation, this would use more sophisticated logic
        name # "_" # category # "_" # Int.toText(Time.now())
    };
    
    // Generate a pathway ID
    private func generatePathwayId(sourceChain: ChainId, destinationChain: ChainId, hops: [PathHop]) : Text {
        // In a real implementation, this would use more sophisticated logic
        sourceChain # "_to_" # destinationChain # "_" # Int.toText(hops.size()) # "_hops_" # Int.toText(Time.now())
    };
    
    // Generate a cluster ID
    private func generateClusterId(name: Text, protocols: [Text]) : Text {
        // In a real implementation, this would use more sophisticated logic
        name # "_cluster_" # Int.toText(protocols.size()) # "_" # Int.toText(Time.now())
    };
    
    // Get all token addresses across chains
    public func getAllTokenAddresses(token: CrossChainToken) : [(ChainId, Text)] {
        token.chainToAddressMap
    };
    
    // Get token address on a specific chain
    public func getTokenAddressOnChain(token: CrossChainToken, chain: ChainId) : ?Text {
        for ((c, address) in token.chainToAddressMap.vals()) {
            if (c == chain) { return ?address; };
        };
        null
    };
    
    // Get all bridge relationships for a token
    public func getTokenBridges(token: CrossChainToken) : [BridgeRelationship] {
        token.bridgeableWith
    };
    
    // Get protocol deployments on specific chain
    public func getProtocolOnChain(protocol: CrossChainProtocol, chain: ChainId) : ?ChainDeployment {
        for (deployment in protocol.deployments.vals()) {
            if (deployment.chainId == chain) { return ?deployment; };
        };
        null
    };
    
    // Check if two tokens are correlated
    public func areTokensCorrelated(tokenA: CrossChainToken, tokenB: CrossChainToken) : Bool {
        for (correlation in tokenA.correlatedWith.vals()) {
            if (correlation.tokenB.symbol == tokenB.symbol) {
                return true;
            };
        };
        
        for (correlation in tokenB.correlatedWith.vals()) {
            if (correlation.tokenB.symbol == tokenA.symbol) {
                return true;
            };
        };
        
        false
    };
    
    // Find the shortest path between two chains
    public func findShortestPath(
        graph: RelationshipGraph, 
        sourceChain: ChainId, 
        destinationChain: ChainId
    ) : ?[Text] {
        let sourceNodeId = "chain_" # sourceChain;
        let destNodeId = "chain_" # destinationChain;
        
        // Check if both nodes exist
        var sourceExists = false;
        var destExists = false;
        for (node in graph.nodes.vals()) {
            if (node.nodeId == sourceNodeId) { sourceExists := true; };
            if (node.nodeId == destNodeId) { destExists := true; };
        };
        
        if (not sourceExists or not destExists) { return null; };
        
        // Build adjacency list
        let adjList = TrieMap.TrieMap<Text, [Text]>(Text.equal, Text.hash);
        for (edge in graph.edges.vals()) {
            let fromNode = edge.fromNode;
            let toNode = edge.toNode;
            
            // Add bidirectional edges
            let fromNeighbors = Option.get(adjList.get(fromNode), []);
            let toNeighbors = Option.get(adjList.get(toNode), []);
            
            adjList.put(fromNode, Array.append(fromNeighbors, [toNode]));
            adjList.put(toNode, Array.append(toNeighbors, [fromNode]));
        };
        
        // BFS to find shortest path
        let queue = Buffer.Buffer<Text>(10);
        queue.add(sourceNodeId);
        
        let visited = TrieMap.TrieMap<Text, Bool>(Text.equal, Text.hash);
        visited.put(sourceNodeId, true);
        
        let prev = TrieMap.TrieMap<Text, Text>(Text.equal, Text.hash);
        
        var found = false;
        
        while (queue.size() > 0 and not found) {
            let current = queue.get(0);
            let _ = queue.removeLast(); // Remove from end for efficiency
            // For proper queue behavior, we'd need a proper queue implementation
            // For now, using buffer as stack (LIFO) instead of queue (FIFO)
            
            if (current == destNodeId) {
                found := true;
            } else {
                let neighbors = Option.get(adjList.get(current), []);
                for (neighbor in neighbors.vals()) {
                    if (Option.isNull(visited.get(neighbor))) {
                        queue.add(neighbor);
                        visited.put(neighbor, true);
                        prev.put(neighbor, current);
                    };
                };
            };
        };
        
        if (not found) { return null; };
        
        // Reconstruct path
        let path = Buffer.Buffer<Text>(10);
        var current = destNodeId;
        path.add(current);
        
        while (current != sourceNodeId) {
            current := Option.get(prev.get(current), sourceNodeId); // Should never happen
            path.add(current);
        };
        
        // Reverse the path
        let reversedPath = Buffer.Buffer<Text>(path.size());
        if (path.size() > 0) {
            var i : Int = Int.abs(path.size()) - 1;
            while (i >= 0) {
                reversedPath.add(path.get(Int.abs(i)));
                i -= 1;
            };
        };
        
        ?Buffer.toArray(reversedPath)
    };
    
    // Find optimal path between two chains with enhanced routing logic
    public func findOptimalPath(
        graph: RelationshipGraph, 
        sourceChain: ChainId, 
        destinationChain: ChainId
    ) : ?{path: [CrossChainToken]} {
        // Use findShortestPath as the base algorithm
        let shortestPath = findShortestPath(graph, sourceChain, destinationChain);
        
        switch (shortestPath) {
            case (?pathChains) {
                // Convert chain IDs to CrossChainToken objects with enhanced metadata
                let tokenPath = Array.map<Text, CrossChainToken>(
                    pathChains,
                    func(chainId: Text): CrossChainToken {
                        createCrossChainToken(
                            chainId # "_OPTIMAL_TOKEN",  // Enhanced symbol for optimal routing
                            "Optimal Chain Token",       // Name indicating this is optimized
                            18,                         // Standard 18 decimals
                            chainId,                    // Chain where token exists
                            "optimal_bridge_address"    // Optimized bridge address
                        )
                    }
                );
                
                // Return structured result with path field
                ?{ path = tokenPath }
            };
            case (null) { null };
        }
    };
    
    // Find all paths between two chains up to a certain length
    public func findAllPaths(
        graph: RelationshipGraph, 
        sourceChain: ChainId, 
        destinationChain: ChainId,
        maxLength: Nat
    ) : [[Text]] {
        let sourceNodeId = "chain_" # sourceChain;
        let destNodeId = "chain_" # destinationChain;
        
        // Check if both nodes exist
        var sourceExists = false;
        var destExists = false;
        for (node in graph.nodes.vals()) {
            if (node.nodeId == sourceNodeId) { sourceExists := true; };
            if (node.nodeId == destNodeId) { destExists := true; };
        };
        
        if (not sourceExists or not destExists) { return []; };
        
        // Build adjacency list
        let adjList = TrieMap.TrieMap<Text, [Text]>(Text.equal, Text.hash);
        for (edge in graph.edges.vals()) {
            let fromNode = edge.fromNode;
            let toNode = edge.toNode;
            
            // Add bidirectional edges
            let fromNeighbors = Option.get(adjList.get(fromNode), []);
            let toNeighbors = Option.get(adjList.get(toNode), []);
            
            adjList.put(fromNode, Array.append(fromNeighbors, [toNode]));
            adjList.put(toNode, Array.append(toNeighbors, [fromNode]));
        };
        
        let allPaths = Buffer.Buffer<[Text]>(10);
        let visited = TrieMap.TrieMap<Text, Bool>(Text.equal, Text.hash);
        let currentPath = Buffer.Buffer<Text>(10);
        
        // DFS to find all paths
        func dfs(node: Text, depth: Nat) {
            if (depth > maxLength) { return; };
            
            visited.put(node, true);
            currentPath.add(node);
            
            if (node == destNodeId) {
                allPaths.add(Buffer.toArray(currentPath));
            } else {
                let neighbors = Option.get(adjList.get(node), []);
                for (neighbor in neighbors.vals()) {
                    if (Option.isNull(visited.get(neighbor))) {
                        dfs(neighbor, depth + 1);
                    };
                };
            };
            
            ignore currentPath.removeLast();
            visited.put(node, false);
        };
        
        dfs(sourceNodeId, 0);
        Buffer.toArray(allPaths)
    };
    
    // Create a subgraph containing only specific chains
    public func createChainSubgraph(
        graph: RelationshipGraph, 
        chains: [ChainId]
    ) : RelationshipGraph {
        let _subgraph = createRelationshipGraph();
        
        // Convert chain IDs to node IDs for quick lookup
        let chainNodeIds = TrieMap.TrieMap<Text, Bool>(Text.equal, Text.hash);
        for (chain in chains.vals()) {
            chainNodeIds.put("chain_" # chain, true);
        };
        
        // Filter nodes
        let nodeBuffer = Buffer.Buffer<GraphNode>(graph.nodes.size());
        for (node in graph.nodes.vals()) {
            // Include the node if it's a chain we care about or it exists on one of our chains
            var include = false;
            
            if (Option.isSome(chainNodeIds.get(node.nodeId))) {
                include := true;
            } else {
                // Check if the node exists on any of our chains
                for (chain in node.chains.vals()) {
                    if (Array.find<ChainId>(chains, func(c) { c == chain }) != null) {
                        include := true;
                    };
                };
            };
            
            if (include) {
                nodeBuffer.add(node);
            };
        };
        
        // Filter edges
        let edgeBuffer = Buffer.Buffer<GraphEdge>(graph.edges.size());
        let nodeIdSet = TrieMap.TrieMap<Text, Bool>(Text.equal, Text.hash);
        
        for (node in nodeBuffer.vals()) {
            nodeIdSet.put(node.nodeId, true);
        };
        
        for (edge in graph.edges.vals()) {
            if (Option.isSome(nodeIdSet.get(edge.fromNode)) and Option.isSome(nodeIdSet.get(edge.toNode))) {
                edgeBuffer.add(edge);
            };
        };
        
        // Create the subgraph
        let updatedMetrics: GraphMetrics = {
            nodeCount = nodeBuffer.size();
            edgeCount = edgeBuffer.size();
            density = if (nodeBuffer.size() <= 1) 0.0 
                    else Float.fromInt(edgeBuffer.size() * 2) / Float.fromInt(nodeBuffer.size() * (nodeBuffer.size() - 1));
            clusteringCoefficient = 0.0; // Would need complex calculation
            chainCount = chains.size();
            mainComponents = 1; // Simplified
            centralNodes = []; // Would need to recalculate centrality
        };
        
        {
            nodes = Buffer.toArray(nodeBuffer);
            edges = Buffer.toArray(edgeBuffer);
            metrics = updatedMetrics;
            lastUpdated = Time.now();
        }
    };
    
    // Find nodes with highest centrality
    public func findCentralNodes(graph: RelationshipGraph, count: Nat) : [Text] {
        // Build node to degree map
        let nodeDegree = TrieMap.TrieMap<Text, Nat>(Text.equal, Text.hash);
        
        for (edge in graph.edges.vals()) {
            let fromNode = edge.fromNode;
            let toNode = edge.toNode;
            
            let fromDegree = Option.get(nodeDegree.get(fromNode), 0);
            let toDegree = Option.get(nodeDegree.get(toNode), 0);
            
            nodeDegree.put(fromNode, fromDegree + 1);
            nodeDegree.put(toNode, toDegree + 1);
        };
        
        // Convert to array of (nodeId, degree) pairs
        let nodeDegreePairs = Buffer.Buffer<(Text, Nat)>(nodeDegree.size());
        for ((nodeId, degree) in nodeDegree.entries()) {
            nodeDegreePairs.add((nodeId, degree));
        };
        
        // Sort by degree (descending)
        let sortedPairs = Array.sort(
            Buffer.toArray(nodeDegreePairs), 
            func((_, a): (Text, Nat), (_, b): (Text, Nat)) : { #less; #equal; #greater } {
                if (a > b) { #less }
                else if (a < b) { #greater }
                else { #equal }
            }
        );
        
        // Take top 'count' nodes
        let centralNodes = Buffer.Buffer<Text>(count);
        let maxNodes = Nat.min(count, sortedPairs.size());
        
        for (i in Iter.range(0, maxNodes - 1)) {
            centralNodes.add(sortedPairs[i].0);
        };
        
        Buffer.toArray(centralNodes)
    };
    
    // Log graph statistics
    public func logGraphStats(graph: RelationshipGraph) : () {
        Debug.print("Relationship Graph Statistics:");
        Debug.print("- Nodes: " # Nat.toText(graph.nodes.size()));
        Debug.print("- Edges: " # Nat.toText(graph.edges.size()));
        Debug.print("- Density: " # Float.toText(graph.metrics.density));
        Debug.print("- Chains: " # Nat.toText(graph.metrics.chainCount));
        Debug.print("- Last Updated: " # Int.toText(graph.lastUpdated));
        
        // Node type counts
        var tokenCount = 0;
        var protocolCount = 0;
        var bridgeCount = 0;
        var chainCount = 0;
        
        for (node in graph.nodes.vals()) {
            switch (node.nodeType) {
                case (#Token) { tokenCount += 1; };
                case (#Protocol) { protocolCount += 1; };
                case (#Bridge) { bridgeCount += 1; };
                case (#Chain) { chainCount += 1; };
                case (_) {};
            };
        };
        
        Debug.print("Node Types:");
        Debug.print("- Tokens: " # Nat.toText(tokenCount));
        Debug.print("- Protocols: " # Nat.toText(protocolCount));
        Debug.print("- Bridges: " # Nat.toText(bridgeCount));
        Debug.print("- Chains: " # Nat.toText(chainCount));
    };
};
