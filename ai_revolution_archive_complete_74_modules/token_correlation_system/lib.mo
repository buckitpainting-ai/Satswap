/**
 * Token Correlation System Integration
 * 
 * This file integrates the Token Correlation Analysis, Clustering, Regime Detection,
 * and Visualization modules into a cohesive system. It provides a unified interface
 * for token relationship analysis and visualization.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 24
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Text "mo:base/Text";
import Time "mo:base/Time";

// Import the component modules
import TokenCorr "token_correlation_analysis";
import TokenCluster "token_cluster_analysis";
import MarketRegime "market_regime_detection";
import TokenVis "token_visualization";
import VectorDB "vector_database";
import TokenEmbed "token_embeddings";

module {
    // Configuration for the entire token correlation system
    public type TokenCorrelationSystemConfig = {
        // Correlation analysis configuration
        correlationConfig: TokenCorr.TokenCorrelationConfig;
        // Clustering configuration
        clusterConfig: ?TokenCluster.ClusteringConfig;
        // Regime detection configuration
        regimeConfig: ?MarketRegime.RegimeDetectionConfig;
        // Whether to enable visualization
        enableVisualization: Bool;
    };

    // Unified system for token correlation analysis
    public class TokenCorrelationSystem(
        config: TokenCorrelationSystemConfig,
        vectorDb: VectorDB.VectorDatabase,
        tokenEmbeddings: TokenEmbed.TokenEmbeddings
    ) {
        // Initialize component modules
        public let correlationAnalysis = TokenCorr.TokenCorrelationAnalysis(
            config.correlationConfig,
            vectorDb,
            tokenEmbeddings
        );
        
        // Initialize optional components
        public let clusterAnalysis = switch (config.clusterConfig) {
            case (null) { null };
            case (?clusterConfig) {
                ?TokenCluster.TokenClusterAnalysis(
                    clusterConfig,
                    correlationAnalysis,
                    vectorDb
                )
            };
        };
        
        public let regimeDetection = switch (config.regimeConfig) {
            case (null) { null };
            case (?regimeConfig) {
                ?MarketRegime.MarketRegimeDetection(
                    regimeConfig,
                    correlationAnalysis,
                    switch (clusterAnalysis) {
                        case (null) {
                            // Create a default cluster analyzer if not provided
                            TokenCluster.createDefaultClusterAnalyzer(
                                correlationAnalysis,
                                vectorDb
                            )
                        };
                        case (?ca) { ca };
                    }
                )
            };
        };
        
        // Initialize visualization if enabled
        public let visualization = if (config.enableVisualization) {
            ?TokenVis.createVisualizer(
                correlationAnalysis,
                clusterAnalysis,
                regimeDetection
            )
        } else {
            null
        };
        
        // Run comprehensive token analysis
        public func runComprehensiveAnalysis(tokens: [Text], timeSeries: [(Text, TokenCorr.TokenTimeSeries)]) : Text {
            // Step 1: Run batch correlation analysis
            let correlationsCalculated = correlationAnalysis.runBatchCorrelationAnalysis(
                tokens,
                timeSeries
            );
            
            // Step 2: Create token relationship graph
            let graph = correlationAnalysis.createTokenRelationshipGraph(
                tokens,
                0.3, // minimum correlation
                true, // include negative correlations
                "comprehensive-graph"
            );
            
            // Step 3: Run cluster analysis if enabled
            let clusterCount = switch (clusterAnalysis) {
                case (null) { 0 };
                case (?ca) {
                    ca.runClusterAnalysis(tokens)
                };
            };
            
            // Step 4: Detect market regimes if enabled
            let regimes = switch (regimeDetection) {
                case (null) { [] };
                case (?rd) {
                    rd.detectRegimeChanges(
                        tokens,
                        timeSeries,
                        {
                            minRegimeDuration = 7 * 24 * 60 * 60 * 1000000000; // 7 days
                            numRegimes = 3;
                            sensitivity = 0.5;
                            transitionType = #both;
                        }
                    )
                };
            };
            
            // Generate summary report
            var report = "# Token Correlation Analysis Summary\n\n";
            
            report #= "## Analysis Scope\n";
            report #= "* Tokens analyzed: " # Nat.toText(tokens.size()) # "\n";
            report #= "* Correlations calculated: " # Nat.toText(correlationsCalculated) # "\n";
            report #= "* Graph density: " # Float.toText(graph.density) # "\n";
            
            if (clusterCount > 0) {
                report #= "* Token clusters detected: " # Nat.toText(clusterCount) # "\n";
            };
            
            if (regimes.size() > 0) {
                report #= "* Market regimes identified: " # Nat.toText(regimes.size()) # "\n";
            };
            
            // Add visualization URLs if enabled
            switch (visualization) {
                case (null) { /* No visualization */ };
                case (?vis) {
                    report #= "\n## Visualization Resources\n";
                    report #= "* Network graph: `/visualize/network?graphId=comprehensive-graph`\n";
                    report #= "* Correlation heatmap: `/visualize/heatmap?tokens=" # 
                              Text.join(",", Array.map<Text, Text>(tokens, func(t) { t })) # "`\n";
                    
                    if (regimes.size() > 0) {
                        report #= "* Regime timeline: `/visualize/regimes`\n";
                    };
                };
            };
            
            return report;
        };
        
        // Get token swap recommendations based on correlations
        public func getSwapRecommendations(baseTokenId: Text, baseTokenChain: Text, maxResults: Nat) : [TokenCorr.CorrelatedSwapRecommendation] {
            return correlationAnalysis.findCorrelatedTokens({
                baseTokenId = baseTokenId;
                baseTokenChain = baseTokenChain;
                minCorrelation = 0.5;
                maxResults = maxResults;
                correlationType = #both;
                tokenTypes = null;
            });
        };
        
        // Get arbitrage opportunities based on cointegration
        public func getArbitrageOpportunities(baseTokenId: Text, maxResults: Nat) : [TokenCorr.CorrelatedSwapRecommendation] {
            return correlationAnalysis.getCointegratedSwapPairs(
                baseTokenId,
                0.7,
                maxResults
            );
        };
        
        // Generate visualization JSON data
        public func generateVisualizationData(tokenIds: [Text]) : ?Text {
            switch (visualization) {
                case (null) { 
                    return null;
                };
                case (?vis) {
                    // Create graph for visualization
                    let graph = correlationAnalysis.createTokenRelationshipGraph(
                        tokenIds,
                        0.3,
                        true,
                        "visualization-graph"
                    );
                    
                    // Generate network graph data
                    let networkData = vis.generateNetworkGraphData(
                        graph,
                        0.3,
                        switch (clusterAnalysis) {
                            case (null) { false };
                            case (?_) { true };
                        }
                    );
                    
                    // Convert to JSON
                    return ?vis.networkGraphToJson(networkData);
                };
            };
        };
    };

    // Create a default token correlation system
    public func createDefaultSystem(
        vectorDb: VectorDB.VectorDatabase,
        tokenEmbeddings: TokenEmbed.TokenEmbeddings
    ) : TokenCorrelationSystem {
        // Default correlation config
        let correlationConfig: TokenCorr.TokenCorrelationConfig = {
            minDataPoints = 30;
            defaultLookbackPeriod = 30 * 24 * 60 * 60 * 1000000000; // 30 days
            significanceThreshold = 0.05;
            stabilityThreshold = 0.5;
            useEmbeddingsForFiltering = true;
        };
        
        // Default cluster config
        let clusterConfig: TokenCluster.ClusteringConfig = {
            minClusterSize = 3;
            minCoherence = 0.5;
            includeNegative = true;
        };
        
        // Default regime config
        let regimeConfig: MarketRegime.RegimeDetectionConfig = {
            lookbackPeriod = 90 * 24 * 60 * 60 * 1000000000; // 90 days
            volatilityWindow = 14 * 24 * 60 * 60 * 1000000000; // 14 days
            regimeChangeThreshold = 0.3;
        };
        
        // Create and return the system
        return TokenCorrelationSystem(
            {
                correlationConfig = correlationConfig;
                clusterConfig = ?clusterConfig;
                regimeConfig = ?regimeConfig;
                enableVisualization = true;
            },
            vectorDb,
            tokenEmbeddings
        );
    };
};
