/**
 * Token Feature Extraction Module
 * 
 * This module is responsible for extracting relevant features from token data
 * for use in generating token embeddings. It handles normalization, transformation,
 * and feature selection processes.
 */

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Hash "mo:base/Hash";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import TokenEmbeddings "./token_embeddings";

module {
    // Type definitions
    public type TokenId = Text;
    public type Feature = Float;
    public type FeatureVector = [Feature];
    public type FeatureName = Text;
    public type FeatureCategory = Text;
    
    public type FeatureMetadata = {
        name: FeatureName;
        category: FeatureCategory;
        importance: Float; // 0.0 to 1.0
        normalizedRange: (Float, Float);
        description: Text;
    };
    
    public type FeatureError = {
        #InvalidToken;
        #MissingData;
        #ProcessingError: Text;
        #UnsupportedFeature: Text;
    };
    
    public type FeatureConfig = {
        includeMarketData: Bool;
        includeOnChainData: Bool;
        includeMetadata: Bool;
        includeProtocolData: Bool;
        maxHistoricalDays: Nat;
        featureImportanceThreshold: Float;
    };
    
    public type TokenFeatures = {
        tokenId: TokenId;
        features: [(FeatureName, Feature)];
        vector: FeatureVector;
        metadata: [FeatureMetadata];
        extractionTime: Time.Time;
        dataVersion: Nat;
    };
    
    // Feature extraction class
    public class TokenFeatureExtractor(config: FeatureConfig) {
        // Store feature definitions with metadata
        private let featureDefinitions = HashMap.HashMap<FeatureName, FeatureMetadata>(50, Text.equal, Text.hash);
        
        // Initialize with default feature definitions
        public func init() {
            // Token properties features
            addFeatureDefinition({
                name = "token_age_days";
                category = "token_property";
                importance = 0.7;
                normalizedRange = (0.0, 1000.0);
                description = "Age of token in days, normalized";
            });
            
            addFeatureDefinition({
                name = "total_supply_normalized";
                category = "token_property";
                importance = 0.6;
                normalizedRange = (0.0, 1.0);
                description = "Normalized total supply (log-scaled)";
            });
            
            addFeatureDefinition({
                name = "is_inflationary";
                category = "token_property";
                importance = 0.5;
                normalizedRange = (0.0, 1.0);
                description = "Whether token has inflationary mechanics (0=no, 1=yes)";
            });
            
            addFeatureDefinition({
                name = "is_governance";
                category = "token_property";
                importance = 0.4;
                normalizedRange = (0.0, 1.0);
                description = "Whether token has governance rights (0=no, 1=yes)";
            });
            
            // Market data features
            if (config.includeMarketData) {
                addFeatureDefinition({
                    name = "price_volatility_30d";
                    category = "market_data";
                    importance = 0.8;
                    normalizedRange = (0.0, 1.0);
                    description = "30-day price volatility, normalized";
                });
                
                addFeatureDefinition({
                    name = "volume_to_mcap_ratio";
                    category = "market_data";
                    importance = 0.7;
                    normalizedRange = (0.0, 1.0);
                    description = "Daily trading volume to market cap ratio";
                });
                
                addFeatureDefinition({
                    name = "price_correlation_eth";
                    category = "market_data";
                    importance = 0.6;
                    normalizedRange = (-1.0, 1.0);
                    description = "Price correlation with ETH";
                });
                
                addFeatureDefinition({
                    name = "price_correlation_btc";
                    category = "market_data";
                    importance = 0.6;
                    normalizedRange = (-1.0, 1.0);
                    description = "Price correlation with BTC";
                });
            };
            
            // On-chain data features
            if (config.includeOnChainData) {
                addFeatureDefinition({
                    name = "unique_holders_normalized";
                    category = "on_chain_data";
                    importance = 0.7;
                    normalizedRange = (0.0, 1.0);
                    description = "Number of unique holders, normalized (log-scaled)";
                });
                
                addFeatureDefinition({
                    name = "holder_concentration";
                    category = "on_chain_data";
                    importance = 0.6;
                    normalizedRange = (0.0, 1.0);
                    description = "Concentration of holdings (Gini coefficient)";
                });
                
                addFeatureDefinition({
                    name = "daily_transactions_normalized";
                    category = "on_chain_data";
                    importance = 0.7;
                    normalizedRange = (0.0, 1.0);
                    description = "Daily transaction count, normalized (log-scaled)";
                });
                
                addFeatureDefinition({
                    name = "contract_interactions";
                    category = "on_chain_data";
                    importance = 0.5;
                    normalizedRange = (0.0, 1.0);
                    description = "Contract interaction frequency, normalized";
                });
            };
            
            // Metadata features
            if (config.includeMetadata) {
                addFeatureDefinition({
                    name = "social_sentiment";
                    category = "metadata";
                    importance = 0.6;
                    normalizedRange = (-1.0, 1.0);
                    description = "Social media sentiment score";
                });
                
                addFeatureDefinition({
                    name = "developer_activity";
                    category = "metadata";
                    importance = 0.5;
                    normalizedRange = (0.0, 1.0);
                    description = "Developer activity score, normalized";
                });
                
                addFeatureDefinition({
                    name = "community_growth";
                    category = "metadata";
                    importance = 0.4;
                    normalizedRange = (0.0, 1.0);
                    description = "Community growth rate, normalized";
                });
                
                addFeatureDefinition({
                    name = "market_sector_defi";
                    category = "metadata";
                    importance = 0.5;
                    normalizedRange = (0.0, 1.0);
                    description = "Token association with DeFi sector";
                });
            };
            
            // Protocol data features
            if (config.includeProtocolData) {
                addFeatureDefinition({
                    name = "protocol_tvl_normalized";
                    category = "protocol_data";
                    importance = 0.7;
                    normalizedRange = (0.0, 1.0);
                    description = "Protocol TVL, normalized (log-scaled)";
                });
                
                addFeatureDefinition({
                    name = "protocol_revenue_normalized";
                    category = "protocol_data";
                    importance = 0.6;
                    normalizedRange = (0.0, 1.0);
                    description = "Protocol revenue, normalized (log-scaled)";
                });
                
                addFeatureDefinition({
                    name = "governance_participation";
                    category = "protocol_data";
                    importance = 0.4;
                    normalizedRange = (0.0, 1.0);
                    description = "Governance participation rate";
                });
                
                addFeatureDefinition({
                    name = "protocol_integrations";
                    category = "protocol_data";
                    importance = 0.5;
                    normalizedRange = (0.0, 1.0);
                    description = "Number of integrations with other protocols, normalized";
                });
            };
        };
        
        // Add a feature definition
        private func addFeatureDefinition(metadata: FeatureMetadata) {
            if (metadata.importance >= config.featureImportanceThreshold) {
                featureDefinitions.put(metadata.name, metadata);
            };
        };
        
        // Extract features for a token
        public func extractFeatures(token: TokenEmbeddings.TokenInfo) : async Result.Result<TokenFeatures, FeatureError> {
            try {
                let tokenId = token.symbol;
                let features = Buffer.Buffer<(FeatureName, Feature)>(featureDefinitions.size());
                
                // Extract token property features
                await extractTokenPropertyFeatures(token, features);
                
                // Extract market data features if configured
                if (config.includeMarketData) {
                    await extractMarketDataFeatures(token, features);
                };
                
                // Extract on-chain data features if configured
                if (config.includeOnChainData) {
                    await extractOnChainDataFeatures(token, features);
                };
                
                // Extract metadata features if configured
                if (config.includeMetadata) {
                    await extractMetadataFeatures(token, features);
                };
                
                // Extract protocol data features if configured
                if (config.includeProtocolData) {
                    await extractProtocolDataFeatures(token, features);
                };
                
                // Create feature vector
                let featureVector = createFeatureVector(Buffer.toArray(features));
                
                // Get all feature metadata
                let metadataArray = getFeatureMetadataArray();
                
                // Create TokenFeatures object
                let tokenFeatures: TokenFeatures = {
                    tokenId = tokenId;
                    features = Buffer.toArray(features);
                    vector = featureVector;
                    metadata = metadataArray;
                    extractionTime = Time.now();
                    dataVersion = 1; // Increment this when data model changes
                };
                
                #ok(tokenFeatures)
            } catch (e) {
                #err(#ProcessingError(Error.message(e)))
            }
        };
        
        // Extract token property features
        private func extractTokenPropertyFeatures(token: TokenEmbeddings.TokenInfo, features: Buffer.Buffer<(FeatureName, Feature)>) : async () {
            // These would typically come from on-chain data or a database
            // For now, we'll use placeholder values
            
            // Token age (placeholder - would be calculated based on deployment date)
            let tokenAge: Float = 500.0; // Assuming 500 days old
            let normalizedAge = normalizeFeature(tokenAge, 0.0, 1000.0);
            features.add(("token_age_days", normalizedAge));
            
            // Total supply (placeholder)
            let totalSupply: Float = switch (token.symbol) {
                case "BTC" { 21000000.0 };
                case "ETH" { 120000000.0 };
                default { 1000000000.0 };
            };
            let normalizedSupply = normalizeFeature(Float.log(totalSupply), 0.0, Float.log(1000000000000.0));
            features.add(("total_supply_normalized", normalizedSupply));
            
            // Is inflationary (placeholder)
            let isInflationary: Float = switch (token.symbol) {
                case "BTC" { 0.0 }; // Not inflationary
                case "ETH" { 0.0 }; // Post-merge, not significantly inflationary
                default { 1.0 }; // Most other tokens are inflationary
            };
            features.add(("is_inflationary", isInflationary));
            
            // Is governance token (placeholder)
            let isGovernance: Float = switch (token.symbol) {
                case "UNI" { 1.0 };
                case "COMP" { 1.0 };
                case "MKR" { 1.0 };
                case "AAVE" { 1.0 };
                default { 0.0 };
            };
            features.add(("is_governance", isGovernance));
        };
        
        // Extract market data features
        private func extractMarketDataFeatures(token: TokenEmbeddings.TokenInfo, features: Buffer.Buffer<(FeatureName, Feature)>) : async () {
            // These would typically come from market data API or database
            // For now, we'll use placeholder values
            
            // Price volatility (placeholder)
            let volatility: Float = switch (token.symbol) {
                case "BTC" { 0.45 };
                case "ETH" { 0.52 };
                case "USDC" { 0.02 };
                case "USDT" { 0.02 };
                default { 0.7 };
            };
            features.add(("price_volatility_30d", volatility));
            
            // Volume to market cap ratio (placeholder)
            let volumeToMcapRatio: Float = switch (token.symbol) {
                case "BTC" { 0.03 };
                case "ETH" { 0.05 };
                case "USDC" { 0.12 };
                case "USDT" { 0.15 };
                default { 0.08 };
            };
            features.add(("volume_to_mcap_ratio", volumeToMcapRatio));
            
            // Price correlation with ETH (placeholder)
            let ethCorrelation: Float = switch (token.symbol) {
                case "ETH" { 1.0 };
                case "BTC" { 0.8 };
                case "USDC" { -0.1 };
                case "USDT" { -0.1 };
                default { 0.6 };
            };
            features.add(("price_correlation_eth", ethCorrelation));
            
            // Price correlation with BTC (placeholder)
            let btcCorrelation: Float = switch (token.symbol) {
                case "BTC" { 1.0 };
                case "ETH" { 0.8 };
                case "USDC" { -0.1 };
                case "USDT" { -0.1 };
                default { 0.7 };
            };
            features.add(("price_correlation_btc", btcCorrelation));
        };
        
        // Extract on-chain data features
        private func extractOnChainDataFeatures(token: TokenEmbeddings.TokenInfo, features: Buffer.Buffer<(FeatureName, Feature)>) : async () {
            // These would typically come from on-chain data or indexers
            // For now, we'll use placeholder values
            
            // Unique holders (placeholder)
            let uniqueHolders: Float = switch (token.symbol) {
                case "BTC" { 1000000.0 };
                case "ETH" { 800000.0 };
                case "USDC" { 500000.0 };
                case "USDT" { 600000.0 };
                default { 100000.0 };
            };
            let normalizedHolders = normalizeFeature(Float.log(uniqueHolders), 0.0, Float.log(10000000.0));
            features.add(("unique_holders_normalized", normalizedHolders));
            
            // Holder concentration (placeholder)
            let holderConcentration: Float = switch (token.symbol) {
                case "BTC" { 0.4 };
                case "ETH" { 0.45 };
                case "USDC" { 0.7 };
                case "USDT" { 0.75 };
                default { 0.6 };
            };
            features.add(("holder_concentration", holderConcentration));
            
            // Daily transactions (placeholder)
            let dailyTransactions: Float = switch (token.symbol) {
                case "BTC" { 350000.0 };
                case "ETH" { 1200000.0 };
                case "USDC" { 800000.0 };
                case "USDT" { 1500000.0 };
                default { 50000.0 };
            };
            let normalizedTransactions = normalizeFeature(Float.log(dailyTransactions), 0.0, Float.log(5000000.0));
            features.add(("daily_transactions_normalized", normalizedTransactions));
            
            // Contract interactions (placeholder)
            let contractInteractions: Float = switch (token.symbol) {
                case "BTC" { 0.1 }; // Bitcoin has limited scripting capabilities
                case "ETH" { 0.7 }; // Ethereum has extensive smart contract usage
                case "USDC" { 0.8 }; // USDC is often used in DeFi contracts
                case "USDT" { 0.7 }; // USDT is often used in DeFi contracts
                default { 0.5 };
            };
            features.add(("contract_interactions", contractInteractions));
        };
        
        // Extract metadata features
        private func extractMetadataFeatures(token: TokenEmbeddings.TokenInfo, features: Buffer.Buffer<(FeatureName, Feature)>) : async () {
            // These would typically come from social media APIs, GitHub APIs, etc.
            // For now, we'll use placeholder values
            
            // Social sentiment (placeholder)
            let socialSentiment: Float = switch (token.symbol) {
                case "BTC" { 0.6 };
                case "ETH" { 0.7 };
                case "DOGE" { 0.8 };
                case "SHIB" { 0.6 };
                default { 0.5 };
            };
            features.add(("social_sentiment", socialSentiment));
            
            // Developer activity (placeholder)
            let developerActivity: Float = switch (token.symbol) {
                case "BTC" { 0.7 };
                case "ETH" { 0.9 };
                case "DOT" { 0.8 };
                case "SOL" { 0.8 };
                default { 0.4 };
            };
            features.add(("developer_activity", developerActivity));
            
            // Community growth (placeholder)
            let communityGrowth: Float = switch (token.symbol) {
                case "BTC" { 0.4 }; // Mature, slower growth
                case "ETH" { 0.5 }; // Mature, slower growth
                case "SOL" { 0.8 }; // Newer, faster growth
                case "AVAX" { 0.7 }; // Newer, faster growth
                default { 0.5 };
            };
            features.add(("community_growth", communityGrowth));
            
            // Market sector - DeFi (placeholder)
            let sectorDefi: Float = switch (token.symbol) {
                case "AAVE" { 1.0 };
                case "UNI" { 1.0 };
                case "COMP" { 1.0 };
                case "MKR" { 1.0 };
                case "CRV" { 1.0 };
                case "SNX" { 1.0 };
                default { 0.0 };
            };
            features.add(("market_sector_defi", sectorDefi));
        };
        
        // Extract protocol data features
        private func extractProtocolDataFeatures(token: TokenEmbeddings.TokenInfo, features: Buffer.Buffer<(FeatureName, Feature)>) : async () {
            // These would typically come from protocol analytics platforms or custom indexers
            // For now, we'll use placeholder values
            
            // Protocol TVL (placeholder)
            let protocolTvl: Float = switch (token.symbol) {
                case "UNI" { 5000000000.0 }; // Uniswap TVL
                case "AAVE" { 6000000000.0 }; // Aave TVL
                case "MKR" { 8000000000.0 }; // MakerDAO TVL
                case "COMP" { 3000000000.0 }; // Compound TVL
                default { 0.0 };
            };
            let normalizedTvl = if (protocolTvl > 0.0) {
                normalizeFeature(Float.log(protocolTvl), 0.0, Float.log(10000000000.0))
            } else {
                0.0
            };
            features.add(("protocol_tvl_normalized", normalizedTvl));
            
            // Protocol revenue (placeholder)
            let protocolRevenue: Float = switch (token.symbol) {
                case "UNI" { 15000000.0 }; // Uniswap monthly revenue
                case "AAVE" { 5000000.0 }; // Aave monthly revenue
                case "MKR" { 10000000.0 }; // MakerDAO monthly revenue
                case "COMP" { 3000000.0 }; // Compound monthly revenue
                default { 0.0 };
            };
            let normalizedRevenue = if (protocolRevenue > 0.0) {
                normalizeFeature(Float.log(protocolRevenue), 0.0, Float.log(100000000.0))
            } else {
                0.0
            };
            features.add(("protocol_revenue_normalized", normalizedRevenue));
            
            // Governance participation (placeholder)
            let governanceParticipation: Float = switch (token.symbol) {
                case "UNI" { 0.15 }; // Uniswap governance participation
                case "AAVE" { 0.2 }; // Aave governance participation
                case "MKR" { 0.3 }; // MakerDAO governance participation
                case "COMP" { 0.18 }; // Compound governance participation
                default { 0.0 };
            };
            features.add(("governance_participation", governanceParticipation));
            
            // Protocol integrations (placeholder)
            let protocolIntegrations: Float = switch (token.symbol) {
                case "UNI" { 0.9 }; // Uniswap is widely integrated
                case "AAVE" { 0.8 }; // Aave is widely integrated
                case "MKR" { 0.7 }; // MakerDAO is widely integrated
                case "COMP" { 0.6 }; // Compound is widely integrated
                default { 0.3 };
            };
            features.add(("protocol_integrations", protocolIntegrations));
        };
        
        // Create feature vector from feature name-value pairs
        private func createFeatureVector(features: [(FeatureName, Feature)]) : FeatureVector {
            // Create an ordered feature vector based on defined feature order
            let featureNames = Iter.toArray(featureDefinitions.keys());
            let featureMap = HashMap.HashMap<FeatureName, Feature>(features.size(), Text.equal, Text.hash);
            
            // Create map for easy lookup
            for ((name, value) in features.vals()) {
                featureMap.put(name, value);
            };
            
            // Create vector in correct order
            Array.map<FeatureName, Feature>(
                featureNames,
                func(name: FeatureName) : Feature {
                    switch (featureMap.get(name)) {
                        case (?value) { value };
                        case (null) { 0.0 }; // Default to 0.0 for missing features
                    }
                }
            )
        };
        
        // Get all feature metadata
        public func getFeatureMetadataArray() : [FeatureMetadata] {
            Iter.toArray(featureDefinitions.vals())
        };
        
        // Normalize a feature value to the range [0, 1]
        private func normalizeFeature(value: Float, min: Float, max: Float) : Float {
            if (max == min) {
                return 0.5; // Default mid-point if range is zero
            };
            
            let normalized = (value - min) / (max - min);
            
            // Clamp to [0, 1]
            if (normalized < 0.0) {
                return 0.0;
            } else if (normalized > 1.0) {
                return 1.0;
            } else {
                return normalized;
            }
        };
        
        // Get feature importance
        public func getFeatureImportance(featureName: FeatureName) : Float {
            switch (featureDefinitions.get(featureName)) {
                case (?metadata) { metadata.importance };
                case (null) { 0.0 };
            }
        };
        
        // Get all feature names
        public func getAllFeatureNames() : [FeatureName] {
            Iter.toArray(featureDefinitions.keys())
        };
        
        // Add a custom feature definition
        public func addCustomFeatureDefinition(metadata: FeatureMetadata) {
            addFeatureDefinition(metadata);
        };
        
        // Get feature count
        public func getFeatureCount() : Nat {
            featureDefinitions.size()
        };
    };
}
