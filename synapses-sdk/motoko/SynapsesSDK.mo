/// Synapses Motoko SDK
/// 
/// Official Motoko SDK for Synapses - World's First AI-Optimized Bitcoin Token Standard
/// 
/// Features:
/// - 🤖 AI-Optimized Token Operations
/// - 📈 Predictive Analytics Integration
/// - 🛡️ MEV Protection Built-in
/// - ⚡ Quantum-Resistant Security
/// - 🌱 Carbon-Negative Operations
/// - 🔮 Cross-Reality Ready
///
/// Usage:
/// ```motoko
/// import Synapses "mo:synapses-sdk";
/// 
/// let synapses = Synapses.SynapsesClient("qb76e-niaaa-aaaan-qz6lq-cai");
/// let result = await synapses.createToken("MyToken", "MTK", 1000000, [#DynamicSupply, #MEVProtection]);
/// ```

import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Time "mo:base/Time";
import Debug "mo:base/Debug";

module {
    
    /// AI Features available for Synapses tokens
    public type AIFeature = {
        #DynamicSupply;
        #PredictivePricing;
        #MEVProtection;
        #OptimalDistribution;
        #QuantumResistance;
        #CarbonNegative;
        #TimeLocked;
        #CrossReality;
    };

    /// Token creation configuration
    public type TokenConfig = {
        name: Text;
        symbol: Text;
        initial_supply: Nat;
        decimals: Nat;
        ai_features: [AIFeature];
    };

    /// Synapses token representation
    public type SynapseToken = {
        id: Text;
        name: Text;
        symbol: Text;
        total_supply: Nat;
        decimals: Nat;
        creator: Principal;
        created_at: Int;
        ai_features: [AIFeature];
        ai_optimization_level: Float;
        neural_confidence_score: Float;
        quantum_resistant: Bool;
        mev_protection_active: Bool;
        carbon_negative: Bool;
        cross_reality_enabled: Bool;
        metadata: Text;
    };

    /// AI Tokenomics analysis result
    public type TokenomicsAnalysis = {
        token_id: Text;
        current_price_prediction: Nat;
        supply_recommendation: Text;
        market_sentiment_score: Float;
        ai_confidence: Float;
        optimal_trading_window: Text;
        carbon_offset_rate: Float;
        quantum_threat_level: Text;
        mev_savings_percent: Float;
    };

    /// Market conditions for analysis
    public type MarketConditions = {
        trading_volume_24h: Nat;
        price_volatility: Float;
        holder_count: Nat;
        staking_ratio: Float;
        social_sentiment: Float;
        network_activity: Float;
    };

    /// Supply adjustment recommendation
    public type SupplyAdjustment = {
        current_supply: Nat;
        target_supply: Nat;
        adjustment_amount: Int;
        adjustment_reason: Text;
        ai_confidence: Float;
        execution_timestamp: Int;
    };

    /// Price prediction result
    public type PricePrediction = {
        predicted_price: Nat;
        confidence: Float;
        timeframe: Text;
    };

    /// Sentiment analysis result
    public type SentimentAnalysis = {
        sentiment_score: Float;
        trend: Text;
        signals: [Text];
    };

    /// AI Tokenomics dashboard data
    public type AITokenomicsDashboard = {
        token_info: SynapseToken;
        market_conditions: MarketConditions;
        ai_predictions: {
            supply_adjustment_rate: Float;
            demand_prediction_accuracy: Float;
            optimal_price_target: Nat;
            liquidity_optimization_score: Float;
            market_sentiment_score: Float;
            ai_confidence_level: Float;
        };
        latest_adjustment: ?SupplyAdjustment;
        performance_metrics: {
            price_stability: Float;
            liquidity_health: Float;
            holder_growth: Float;
            ai_accuracy: Float;
        };
    };

    /// Main Synapses client class
    public class SynapsesClient(canister_id: Text) {
        
        private let canisterId = canister_id;
        
        /// Get the canister principal
        public func getCanisterId() : Principal {
            Principal.fromText(canisterId)
        };

        /// Create a new AI-optimized Synapses token
        public func createToken(
            name: Text,
            symbol: Text,
            initial_supply: Nat,
            decimals: Nat,
            ai_features: [AIFeature]
        ) : async Result.Result<SynapseToken, Text> {
            
            let canister = actor(canisterId) : actor {
                createSynapseToken: (Text, Text, Nat, Nat, [AIFeature]) -> async Result.Result<SynapseToken, Text>;
            };
            
            try {
                await canister.createSynapseToken(name, symbol, initial_supply, decimals, ai_features)
            } catch (error) {
                #err("Failed to create token: " # Error.message(error))
            }
        };

        /// Launch the Genesis SYN token
        public func launchGenesisSYN() : async Result.Result<SynapseToken, Text> {
            
            let canister = actor(canisterId) : actor {
                launchGenesisSYN: () -> async Result.Result<SynapseToken, Text>;
            };
            
            try {
                await canister.launchGenesisSYN()
            } catch (error) {
                #err("Failed to launch Genesis SYN: " # Error.message(error))
            }
        };

        /// Analyze token tokenomics with AI
        public func analyzeTokenomics(token_id: Text) : async Result.Result<TokenomicsAnalysis, Text> {
            
            let canister = actor(canisterId) : actor {
                analyzeSynapseTokenomics: (Text) -> async Result.Result<TokenomicsAnalysis, Text>;
            };
            
            try {
                await canister.analyzeSynapseTokenomics(token_id)
            } catch (error) {
                #err("Failed to analyze tokenomics: " # Error.message(error))
            }
        };

        /// Analyze dynamic supply needs
        public func analyzeDynamicSupply(token_id: Text) : async Result.Result<SupplyAdjustment, Text> {
            
            let canister = actor(canisterId) : actor {
                analyzeDynamicSupply: (Text) -> async Result.Result<SupplyAdjustment, Text>;
            };
            
            try {
                await canister.analyzeDynamicSupply(token_id)
            } catch (error) {
                #err("Failed to analyze supply: " # Error.message(error))
            }
        };

        /// Get AI price prediction
        public func predictOptimalPrice(token_id: Text) : async Result.Result<PricePrediction, Text> {
            
            let canister = actor(canisterId) : actor {
                predictOptimalPrice: (Text) -> async Result.Result<PricePrediction, Text>;
            };
            
            try {
                await canister.predictOptimalPrice(token_id)
            } catch (error) {
                #err("Failed to predict price: " # Error.message(error))
            }
        };

        /// Analyze market sentiment
        public func analyzeSentiment(token_id: Text) : async Result.Result<SentimentAnalysis, Text> {
            
            let canister = actor(canisterId) : actor {
                analyzeSentiment: (Text) -> async Result.Result<SentimentAnalysis, Text>;
            };
            
            try {
                await canister.analyzeSentiment(token_id)
            } catch (error) {
                #err("Failed to analyze sentiment: " # Error.message(error))
            }
        };

        /// Execute AI-optimized supply adjustment
        public func executeSupplyAdjustment(token_id: Text, adjustment: SupplyAdjustment) : async Result.Result<Text, Text> {
            
            let canister = actor(canisterId) : actor {
                executeSupplyAdjustment: (Text, SupplyAdjustment) -> async Result.Result<Text, Text>;
            };
            
            try {
                await canister.executeSupplyAdjustment(token_id, adjustment)
            } catch (error) {
                #err("Failed to execute adjustment: " # Error.message(error))
            }
        };

        /// Transfer Synapses tokens with AI optimization
        public func transferSynapse(
            to: Principal,
            token_id: Text,
            amount: Nat,
            ai_optimize: Bool
        ) : async Result.Result<Text, Text> {
            
            let canister = actor(canisterId) : actor {
                transferSynapse: (Principal, Text, Nat, Bool) -> async Result.Result<Text, Text>;
            };
            
            try {
                await canister.transferSynapse(to, token_id, amount, ai_optimize)
            } catch (error) {
                #err("Failed to transfer tokens: " # Error.message(error))
            }
        };

        /// Get comprehensive AI tokenomics dashboard
        public func getAITokenomicsDashboard(token_id: Text) : async Result.Result<AITokenomicsDashboard, Text> {
            
            let canister = actor(canisterId) : actor {
                getAITokenomicsDashboard: (Text) -> async Result.Result<AITokenomicsDashboard, Text>;
            };
            
            try {
                await canister.getAITokenomicsDashboard(token_id)
            } catch (error) {
                #err("Failed to get dashboard: " # Error.message(error))
            }
        };
    };

    /// Utility functions for working with AI features
    public module Utils {
        
        /// Check if a token has a specific AI feature
        public func hasAIFeature(token: SynapseToken, feature: AIFeature) : Bool {
            Array.find<AIFeature>(token.ai_features, func(f) = f == feature) != null
        };

        /// Get AI optimization level description
        public func getOptimizationDescription(level: Float) : Text {
            if (level >= 0.9) {
                "🚀 Revolutionary (90%+)"
            } else if (level >= 0.8) {
                "⚡ Advanced (80-89%)"
            } else if (level >= 0.7) {
                "🤖 Enhanced (70-79%)"
            } else if (level >= 0.6) {
                "📈 Optimized (60-69%)"
            } else {
                "🔧 Basic (<60%)"
            }
        };

        /// Format market sentiment
        public func formatSentiment(score: Float) : Text {
            if (score >= 0.8) {
                "🚀 Extremely Bullish"
            } else if (score >= 0.6) {
                "📈 Bullish" 
            } else if (score >= 0.4) {
                "⚖️ Neutral"
            } else if (score >= 0.2) {
                "📉 Bearish"
            } else {
                "💔 Extremely Bearish"
            }
        };

        /// Calculate token age in days
        public func getTokenAge(created_at: Int) : Nat {
            let current_time = Time.now();
            let age_ns = current_time - created_at;
            let age_days = age_ns / (24 * 60 * 60 * 1_000_000_000);
            Int.abs(age_days)
        };

        /// Format supply amount with decimals
        public func formatSupply(amount: Nat, decimals: Nat) : Text {
            let divisor = 10 ** decimals;
            let whole = amount / divisor;
            let fraction = amount % divisor;
            
            if (fraction == 0) {
                Nat.toText(whole)
            } else {
                Nat.toText(whole) # "." # Nat.toText(fraction)
            }
        };

        /// Validate AI feature combination
        public func validateAIFeatures(features: [AIFeature]) : Bool {
            // Basic validation - ensure no duplicates and reasonable combinations
            let unique_features = Array.foldLeft<AIFeature, [AIFeature]>(features, [], func(acc, feature) {
                if (Array.find<AIFeature>(acc, func(f) = f == feature) == null) {
                    Array.append(acc, [feature])
                } else {
                    acc
                }
            });
            
            unique_features.size() == features.size() and features.size() <= 8
        };
    };

    /// Constants for the Synapses ecosystem
    public module Constants {
        public let POLYGLOT_BITCOIN_CANISTER = "qb76e-niaaa-aaaan-qz6lq-cai";
        public let GENESIS_SYN_SUPPLY = 21_000_000_000_000; // 21M with 6 decimals
        public let MAX_SYN_SUPPLY = 42_000_000_000_000; // 42M max
        public let MIN_SYN_SUPPLY = 10_500_000_000_000; // 10.5M min
        public let AI_CONFIDENCE_THRESHOLD = 0.75;
        public let MAX_SUPPLY_ADJUSTMENT = 0.02; // 2%
    };
}
