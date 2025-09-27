/**
 * MEGA DEX CANISTER - Main Entry Point
 * 
 * The ultimate cross-chain trading platform supporting all blockchains and DEXs.
 * This canister coordinates the entire Mega DEX system, providing a unified API
 * for cross-chain token discovery, price quotes, and trade execution.
 * 
 * September 21, 2025
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Trie "mo:base/Trie";

// Import core modules
import UniversalDexAdapter "./universal_dex_adapter";
import BlockchainRegistry "./blockchain_registry";
import UniversalTokenDb "./universal_token_db";
import MegaDexRouter "./mega_dex_router";

// Import AI modules for enhanced functionality
import CrossChainRelationshipMapping "../ai_canister/cross_chain_relationship_mapping";
import BridgePerformancePrediction "../ai_canister/bridge_performance_prediction";
import TokenEmbeddings "../ai_canister/token_embeddings";
import AnomalyDetection "../ai_canister/advanced_anomaly_detection";
import TokenCorrelation "../ai_canister/token_correlation_analysis";

// Types

/// Result type for operations
public type OperationResult<T> = {
    #ok: T;
    #err: {
        code: Nat;
        message: Text;
    };
};

/// Chain identifier type
public type ChainId = Text;

/// Token identifier type
public type TokenId = {
    chainId: ChainId;
    address: Text;
};

/// Quote request type
public type QuoteRequest = {
    fromToken: TokenId;
    toToken: TokenId;
    amount: Nat;
    userPreference: ?{
        #minTime;
        #minCost;
        #maxSecurity;
        #balanced;
    };
    slippageTolerance: ?Float;
};

/// Quote response type
public type QuoteResponse = {
    fromToken: TokenId;
    toToken: TokenId;
    inputAmount: Nat;
    estimatedOutput: Nat;
    minOutput: Nat;
    route: Route;
    priceImpact: Float;
    estimatedTime: Nat; // In seconds
    estimatedGasCost: GasCost;
    expiresAt: Time.Time;
};

/// Route segment representing one hop
public type RouteSegment = {
    fromToken: TokenId;
    toToken: TokenId;
    protocol: Text;
    protocolDisplayName: Text;
    type: {
        #swap;
        #bridge;
        #lp;
        #aggregator;
    };
    estimatedOutput: Nat;
    priceImpact: Float;
};

/// Complete route with multiple hops
public type Route = {
    segments: [RouteSegment];
    totalHops: Nat;
    crossChainHops: Nat;
};

/// Gas cost information
public type GasCost = {
    totalEstimatedCost: Float; // In USD
    breakdown: [(ChainId, Float)]; // Cost per chain
    token: Text; // Token used for display (e.g., "USD")
};

/// Chain information
public type ChainInfo = {
    id: ChainId;
    name: Text;
    nativeToken: TokenId;
    logoUrl: Text;
    explorerUrl: Text;
    isTestnet: Bool;
    isEnabled: Bool;
};

/// DEX protocol information
public type DexProtocolInfo = {
    id: Text;
    name: Text;
    description: Text;
    chains: [ChainId];
    website: Text;
    isEnabled: Bool;
};

/// Token information
public type TokenInfo = {
    id: TokenId;
    name: Text;
    symbol: Text;
    decimals: Nat8;
    logoUrl: ?Text;
    totalSupply: ?Nat;
    marketCap: ?Float;
    price: ?Float;
    priceUpdatedAt: ?Time.Time;
};

/// Transaction status
public type TransactionStatus = {
    #pending;
    #success;
    #failed: Text;
    #bridgePending;
};

/// Swap execution request
public type SwapRequest = {
    quoteId: Text;
    fromAddress: ?Text;
    toAddress: ?Text;
    slippageTolerance: Float;
    deadline: ?Time.Time;
    referrer: ?Text;
};

/// Swap execution response
public type SwapResponse = {
    success: Bool;
    transactionIds: [(ChainId, Text)];
    trackingId: Text;
};

/**
 * MegaDEX canister - Main implementation
 */
actor MegaDEX {

    // System components
    private var universalDexAdapter: ?UniversalDexAdapter.UniversalDexAdapter = null;
    private var blockchainRegistry: ?BlockchainRegistry.BlockchainRegistry = null;
    private var universalTokenDb: ?UniversalTokenDb.UniversalTokenDb = null;
    private var megaDexRouter: ?MegaDexRouter.MegaDexRouter = null;
    
    // AI components
    private var relationshipMapping: ?CrossChainRelationshipMapping.CrossChainRelationshipMapping = null;
    private var bridgePrediction: ?BridgePerformancePrediction.BridgePerformancePrediction = null;
    private var tokenEmbeddings: ?TokenEmbeddings.TokenEmbeddings = null;
    private var anomalyDetection: ?AnomalyDetection.AnomalyDetection = null;
    private var tokenCorrelation: ?TokenCorrelation.TokenCorrelation = null;
    
    // System state
    private stable var isInitialized: Bool = false;
    private stable var owner: Principal = Principal.fromText("bkyz2-fmaaa-aaaah-qaaaq-cai");
    private stable var systemVersion: Text = "1.0.0";
    private var quotes = HashMap.HashMap<Text, QuoteResponse>(0, Text.equal, Text.hash);
    
    // Stats and metrics
    private var totalQuotesGenerated: Nat = 0;
    private var totalSwapsExecuted: Nat = 0;
    private var lastUpdateTime: Time.Time = Time.now();
    
    // System initialization
    public shared(msg) func initialize(): async OperationResult<Text> {
        if (msg.caller != owner) {
            return #err({
                code = 401;
                message = "Unauthorized: Only the owner can initialize the system";
            });
        };
        
        if (isInitialized) {
            return #err({
                code = 400;
                message = "System already initialized";
            });
        };
        
        try {
            // Initialize core components
            blockchainRegistry := ?BlockchainRegistry.BlockchainRegistry();
            universalTokenDb := ?UniversalTokenDb.UniversalTokenDb();
            
            // Initialize AI-enhanced components
            await initializeAIComponents();
            
            // Initialize adapter and router (which depend on other components)
            universalDexAdapter := ?UniversalDexAdapter.UniversalDexAdapter(
                Option.unwrap(blockchainRegistry),
                Option.unwrap(universalTokenDb)
            );
            
            megaDexRouter := ?MegaDexRouter.MegaDexRouter(
                Option.unwrap(universalDexAdapter),
                Option.unwrap(blockchainRegistry),
                Option.unwrap(universalTokenDb),
                Option.unwrap(relationshipMapping),
                Option.unwrap(bridgePrediction)
            );
            
            isInitialized = true;
            return #ok("MegaDEX system successfully initialized");
        } catch (e) {
            return #err({
                code = 500;
                message = "Initialization failed: " # Error.message(e);
            });
        };
    };
    
    // Initialize AI components
    private func initializeAIComponents(): async () {
        let principalAI = Principal.fromText("rdmx6-jaaaa-aaaah-qdrha-cai");
        
        // Initialize relationship mapping
        relationshipMapping := ?await CrossChainRelationshipMapping.CrossChainRelationshipMapping(principalAI);
        
        // Initialize bridge prediction
        bridgePrediction := ?await BridgePerformancePrediction.BridgePerformancePrediction(principalAI);
        
        // Initialize token embeddings
        tokenEmbeddings := ?await TokenEmbeddings.TokenEmbeddings(principalAI);
        
        // Initialize anomaly detection
        anomalyDetection := ?await AnomalyDetection.AnomalyDetection(principalAI);
        
        // Initialize token correlation
        tokenCorrelation := ?await TokenCorrelation.TokenCorrelation(principalAI);
    };
    
    // Check system status
    public query func getSystemStatus(): async {
        version: Text;
        initialized: Bool;
        chains: Nat;
        protocols: Nat;
        tokens: Nat;
        quotesGenerated: Nat;
        swapsExecuted: Nat;
        lastUpdateTime: Time.Time;
    } {
        let chainsCount = switch (blockchainRegistry) {
            case (null) { 0 };
            case (?registry) { registry.getChainCount() };
        };
        
        let protocolsCount = switch (universalDexAdapter) {
            case (null) { 0 };
            case (?adapter) { adapter.getProtocolCount() };
        };
        
        let tokensCount = switch (universalTokenDb) {
            case (null) { 0 };
            case (?db) { db.getTokenCount() };
        };
        
        return {
            version = systemVersion;
            initialized = isInitialized;
            chains = chainsCount;
            protocols = protocolsCount;
            tokens = tokensCount;
            quotesGenerated = totalQuotesGenerated;
            swapsExecuted = totalSwapsExecuted;
            lastUpdateTime = lastUpdateTime;
        };
    };
    
    // Get supported chains
    public query func getSupportedChains(): async [ChainInfo] {
        switch (blockchainRegistry) {
            case (null) { [] };
            case (?registry) { registry.getAllChains() };
        };
    };
    
    // Get supported DEX protocols
    public query func getSupportedProtocols(): async [DexProtocolInfo] {
        switch (universalDexAdapter) {
            case (null) { [] };
            case (?adapter) { adapter.getAllProtocols() };
        };
    };
    
    // Search for tokens across all chains
    public query func searchTokens(query: Text, limit: ?Nat): async [TokenInfo] {
        let actualLimit = Option.get(limit, 20);
        
        switch (universalTokenDb) {
            case (null) { [] };
            case (?db) { db.searchTokens(query, actualLimit) };
        };
    };
    
    // Get token by address and chain
    public query func getToken(tokenId: TokenId): async ?TokenInfo {
        switch (universalTokenDb) {
            case (null) { null };
            case (?db) { db.getToken(tokenId) };
        };
    };
    
    // Get quote for token swap
    public shared func getQuote(request: QuoteRequest): async OperationResult<QuoteResponse> {
        if (not isInitialized) {
            return #err({
                code = 503;
                message = "System not initialized";
            });
        };
        
        try {
            let router = Option.unwrap(megaDexRouter);
            let quote = await router.generateQuote(request);
            
            // Store quote for later execution
            let quoteId = generateQuoteId();
            quotes.put(quoteId, quote);
            
            totalQuotesGenerated += 1;
            return #ok(quote);
        } catch (e) {
            return #err({
                code = 500;
                message = "Failed to generate quote: " # Error.message(e);
            });
        };
    };
    
    // Execute swap based on quote
    public shared func executeSwap(request: SwapRequest): async OperationResult<SwapResponse> {
        if (not isInitialized) {
            return #err({
                code = 503;
                message = "System not initialized";
            });
        };
        
        // Find the quote
        let quoteOpt = quotes.get(request.quoteId);
        switch (quoteOpt) {
            case (null) {
                return #err({
                    code = 404;
                    message = "Quote not found or expired";
                });
            };
            case (?quote) {
                try {
                    let router = Option.unwrap(megaDexRouter);
                    let result = await router.executeSwap(quote, request);
                    
                    if (result.success) {
                        totalSwapsExecuted += 1;
                    };
                    
                    return #ok(result);
                } catch (e) {
                    return #err({
                        code = 500;
                        message = "Swap execution failed: " # Error.message(e);
                    });
                };
            };
        };
    };
    
    // Find similar tokens (using token embeddings)
    public query func findSimilarTokens(tokenId: TokenId, limit: ?Nat): async [TokenInfo] {
        let actualLimit = Option.get(limit, 10);
        
        switch (tokenEmbeddings, universalTokenDb) {
            case (?embeddings, ?db) {
                let similarIds = embeddings.findSimilarTokens(tokenId.chainId # ":" # tokenId.address, actualLimit);
                let result = Buffer.Buffer<TokenInfo>(similarIds.size());
                
                for (id in similarIds.vals()) {
                    let parts = Text.split(id, #text ":");
                    let iter = Iter.toArray(parts);
                    if (iter.size() >= 2) {
                        let tokenIdObj = {
                            chainId = iter[0];
                            address = iter[1];
                        };
                        
                        switch (db.getToken(tokenIdObj)) {
                            case (?tokenInfo) { result.add(tokenInfo); };
                            case (null) {};
                        };
                    };
                };
                
                return Buffer.toArray(result);
            };
            case (_, _) { return []; };
        };
    };
    
    // Get optimal path between chains (using relationship mapping)
    public query func getOptimalPathBetweenChains(fromChain: ChainId, toChain: ChainId): async ?{
        path: [ChainId];
        bridges: [Text];
        estimatedTime: Nat;
        estimatedCost: Float;
    } {
        switch (relationshipMapping) {
            case (?mapping) {
                return mapping.findShortestPath(fromChain, toChain);
            };
            case (null) { return null; };
        };
    };
    
    // Check for token anomalies (using anomaly detection)
    public query func checkTokenAnomalies(tokenId: TokenId): async [{
        anomalyType: Text;
        severity: { #critical; #high; #medium; #low; #info };
        description: Text;
        detectionTime: Time.Time;
    }] {
        switch (anomalyDetection) {
            case (?detection) {
                let anomalies = detection.getAnomaliesForToken(tokenId.chainId # ":" # tokenId.address);
                
                // Convert to the external type
                return Array.map(
                    anomalies,
                    func(a): {
                        anomalyType: Text;
                        severity: { #critical; #high; #medium; #low; #info };
                        description: Text;
                        detectionTime: Time.Time;
                    } {
                        {
                            anomalyType = switch (a.anomalyType) {
                                case (#priceSpike) { "priceSpike" };
                                case (#volumeSpike) { "volumeSpike" };
                                case (#liquidityChange) { "liquidityChange" };
                                case (#walletActivity) { "walletActivity" };
                                case (#tradingPattern) { "tradingPattern" };
                                case (#smartContract) { "smartContract" };
                                case (#networkActivity) { "networkActivity" };
                                case (#correlationBreak) { "correlationBreak" };
                                case (#fundamentalShift) { "fundamentalShift" };
                                case (#sentimentShift) { "sentimentShift" };
                            };
                            severity = a.severity;
                            description = a.description;
                            detectionTime = a.detectionTime;
                        }
                    }
                );
            };
            case (null) { return []; };
        };
    };
    
    // Get correlated tokens (using token correlation)
    public query func getCorrelatedTokens(tokenId: TokenId, limit: ?Nat): async [{
        token: TokenInfo;
        correlationScore: Float; // -1.0 to 1.0
        relationship: { #positive; #negative; #neutral };
    }] {
        let actualLimit = Option.get(limit, 10);
        
        switch (tokenCorrelation, universalTokenDb) {
            case (?correlation, ?db) {
                let correlations = correlation.getTokenCorrelations(tokenId.chainId # ":" # tokenId.address, actualLimit);
                let result = Buffer.Buffer<{
                    token: TokenInfo;
                    correlationScore: Float;
                    relationship: { #positive; #negative; #neutral };
                }>(correlations.size());
                
                for (c in correlations.vals()) {
                    let parts = Text.split(c.tokenId, #text ":");
                    let iter = Iter.toArray(parts);
                    if (iter.size() >= 2) {
                        let correlatedTokenId = {
                            chainId = iter[0];
                            address = iter[1];
                        };
                        
                        switch (db.getToken(correlatedTokenId)) {
                            case (?tokenInfo) {
                                result.add({
                                    token = tokenInfo;
                                    correlationScore = c.correlation;
                                    relationship = if (c.correlation > 0.5) {
                                        #positive;
                                    } else if (c.correlation < -0.5) {
                                        #negative;
                                    } else {
                                        #neutral;
                                    };
                                });
                            };
                            case (null) {};
                        };
                    };
                };
                
                return Buffer.toArray(result);
            };
            case (_, _) { return []; };
        };
    };
    
    // Get bridge performance (using bridge performance prediction)
    public query func getBridgePerformance(fromChain: ChainId, toChain: ChainId): async ?{
        bridges: [{
            name: Text;
            successRate: Float;
            estimatedTime: Nat;
            estimatedCost: Float;
            reliabilityScore: Float;
        }];
        recommended: Text;
    } {
        switch (bridgePrediction) {
            case (?prediction) {
                return prediction.getBridgeComparison(fromChain, toChain);
            };
            case (null) { return null; };
        };
    };
    
    // Helper function to generate quote ID
    private func generateQuoteId(): Text {
        let timestamp = Int.toText(Int.abs(Time.now()));
        let random = Int.toText(Int.abs(Time.now() / 1000000 * 1_103_515_245 + 12_345));
        return "q-" # timestamp # "-" # random;
    };
}
