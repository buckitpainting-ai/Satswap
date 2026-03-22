/**
 * Portfolio Optimization System
 * 
 * This module integrates portfolio optimization, analysis, and visualization
 * into a complete portfolio management system for token portfolios.
 * 
 * Part of Phase 5: Vector-Based Token Systems - Step 25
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
import Int "mo:base/Int";

import PortfolioOpt "portfolio_optimization";
import PortfolioAnalysis "portfolio_analysis";
import PortfolioViz "portfolio_visualization";
import TokenCorr "token_correlation_analysis";
import TokenEmbed "token_embeddings";
import MarketRegime "market_regime_detection";

module {
    // Re-export types for ease of use
    public type Portfolio = PortfolioOpt.Portfolio;
    public type PortfolioAllocation = PortfolioOpt.PortfolioAllocation;
    public type RiskProfile = PortfolioOpt.RiskProfile;
    public type PortfolioRecommendation = PortfolioOpt.PortfolioRecommendation;
    public type PortfolioRiskMetrics = PortfolioOpt.PortfolioRiskMetrics;
    public type PortfolioPerformance = PortfolioAnalysis.PortfolioPerformance;
    public type PortfolioHealthStatus = PortfolioAnalysis.PortfolioHealthStatus;
    
    // Combined API response for portfolio dashboard
    public type PortfolioDashboardData = {
        portfolio: Portfolio;
        riskMetrics: PortfolioRiskMetrics;
        performance: ?PortfolioPerformance;
        healthStatus: PortfolioHealthStatus;
        recommendations: [PortfolioRecommendation];
        compositionData: Text; // JSON string for composition visualization
        performanceData: Text; // JSON string for performance visualization
        efficientFrontierData: Text; // JSON string for efficient frontier
    };
    
    // Main class for portfolio system
    public class PortfolioSystem(
        tokenCorrelation: TokenCorr.TokenCorrelationAnalysis,
        marketRegimeDetector: MarketRegime.MarketRegimeDetection,
        tokenEmbeddings: TokenEmbed.TokenEmbeddings
    ) {
        
        // Create component modules
        private let portfolioOptimizer = PortfolioOpt.PortfolioOptimizer(tokenCorrelation);
        
        private let portfolioAnalysis = PortfolioAnalysis.PortfolioAnalysis(
            portfolioOptimizer,
            tokenCorrelation,
            marketRegimeDetector
        );
        
        private let portfolioVisualization = PortfolioViz.PortfolioVisualization();
        
        // Store user portfolios (userId -> portfolioId -> Portfolio)
        private let userPortfolios = HashMap.HashMap<Text, HashMap.HashMap<Text, Portfolio>>(
            20, Text.equal, Text.hash
        );
        
        // Create a new portfolio
        public func createPortfolio(
            userId: Text,
            name: Text,
            allocations: [PortfolioAllocation],
            totalValue: Float,
            riskProfile: RiskProfile
        ) : Portfolio {
            let portfolioId = userId # "-" # Int.toText(Time.now());
            
            let portfolio: Portfolio = {
                id = portfolioId;
                name = name;
                allocations = allocations;
                totalValue = totalValue;
                creationTime = Time.now();
                lastUpdated = Time.now();
                riskProfile = riskProfile;
                owner = ?userId;
            };
            
            // Add to user's portfolios
            switch (userPortfolios.get(userId)) {
                case (null) {
                    // First portfolio for this user
                    let portfolioMap = HashMap.HashMap<Text, Portfolio>(
                        5, Text.equal, Text.hash
                    );
                    portfolioMap.put(portfolioId, portfolio);
                    userPortfolios.put(userId, portfolioMap);
                };
                case (?portfolios) {
                    portfolios.put(portfolioId, portfolio);
                };
            };
            
            // Save in optimizer for access to recommendations
            portfolioOptimizer.savePortfolio(portfolio);
            
            // Record snapshot for history
            portfolioAnalysis.recordPortfolioSnapshot(portfolio);
            
            return portfolio;
        };
        
        // Update an existing portfolio
        public func updatePortfolio(
            userId: Text,
            portfolioId: Text,
            newAllocations: ?[PortfolioAllocation],
            newTotalValue: ?Float,
            newName: ?Text,
            newRiskProfile: ?RiskProfile
        ) : ?Portfolio {
            // Get existing portfolio
            let existingPortfolio = getPortfolio(userId, portfolioId);
            
            switch (existingPortfolio) {
                case (null) {
                    return null; // Portfolio not found
                };
                case (?portfolio) {
                    // Create updated portfolio
                    let updatedPortfolio: Portfolio = {
                        id = portfolio.id;
                        name = switch (newName) {
                            case (null) { portfolio.name };
                            case (?name) { name };
                        };
                        allocations = switch (newAllocations) {
                            case (null) { portfolio.allocations };
                            case (?allocs) { allocs };
                        };
                        totalValue = switch (newTotalValue) {
                            case (null) { portfolio.totalValue };
                            case (?value) { value };
                        };
                        creationTime = portfolio.creationTime;
                        lastUpdated = Time.now();
                        riskProfile = switch (newRiskProfile) {
                            case (null) { portfolio.riskProfile };
                            case (?profile) { profile };
                        };
                        owner = portfolio.owner;
                    };
                    
                    // Update in user portfolios
                    switch (userPortfolios.get(userId)) {
                        case (null) {
                            return null; // Should never happen
                        };
                        case (?portfolios) {
                            portfolios.put(portfolioId, updatedPortfolio);
                        };
                    };
                    
                    // Update in optimizer
                    portfolioOptimizer.savePortfolio(updatedPortfolio);
                    
                    // Record snapshot for history
                    portfolioAnalysis.recordPortfolioSnapshot(updatedPortfolio);
                    
                    return ?updatedPortfolio;
                };
            };
        };
        
        // Delete a portfolio
        public func deletePortfolio(
            userId: Text,
            portfolioId: Text
        ) : Bool {
            switch (userPortfolios.get(userId)) {
                case (null) {
                    return false; // User not found
                };
                case (?portfolios) {
                    portfolios.delete(portfolioId);
                    return true;
                };
            };
        };
        
        // Get a portfolio
        public func getPortfolio(
            userId: Text,
            portfolioId: Text
        ) : ?Portfolio {
            switch (userPortfolios.get(userId)) {
                case (null) {
                    return null; // User not found
                };
                case (?portfolios) {
                    return portfolios.get(portfolioId);
                };
            };
        };
        
        // Get all portfolios for a user
        public func getUserPortfolios(userId: Text) : [Portfolio] {
            switch (userPortfolios.get(userId)) {
                case (null) {
                    return []; // User not found
                };
                case (?portfolios) {
                    return Iter.toArray(portfolios.vals());
                };
            };
        };
        
        // Generate portfolio recommendations based on risk profile
        public func generateRecommendations(
            userId: Text,
            portfolioId: ?Text,
            riskProfile: ?RiskProfile
        ) : [PortfolioRecommendation] {
            // Get tokens from token embeddings
            // This is a simplified approach - in real system you'd use token data
            let allTokens = tokenEmbeddings.getAllTokenIds();
            
            // Use either specified portfolio or create new recommendations
            switch (portfolioId) {
                case (null) {
                    // No specific portfolio, generate fresh recommendation
                    let profile = switch (riskProfile) {
                        case (null) {
                            // Default moderate risk profile
                            {
                                riskTolerance = 0.5;
                                timeHorizon = #mediumTerm;
                                objectiveType = #balanced;
                                constraints = [];
                            }
                        };
                        case (?p) { p };
                    };
                    
                    let recommendation = portfolioOptimizer.createPortfolioRecommendation(
                        allTokens,
                        profile,
                        null
                    );
                    
                    return [recommendation];
                };
                case (?id) {
                    // Get existing portfolio
                    let currentPortfolio = getPortfolio(userId, id);
                    
                    switch (currentPortfolio) {
                        case (null) {
                            return []; // Portfolio not found
                        };
                        case (?portfolio) {
                            // Create recommendation based on current portfolio
                            let profile = switch (riskProfile) {
                                case (null) { portfolio.riskProfile };
                                case (?p) { p };
                            };
                            
                            let recommendation = portfolioOptimizer.createPortfolioRecommendation(
                                allTokens,
                                profile,
                                ?portfolio
                            );
                            
                            return [recommendation];
                        };
                    };
                };
            };
        };
        
        // Optimize portfolio for specific criteria
        public func optimizePortfolio(
            userId: Text,
            portfolioId: Text,
            targetReturn: ?Float,
            targetRisk: ?Float,
            constraints: ?[PortfolioOpt.PortfolioConstraint]
        ) : ?PortfolioRecommendation {
            // Get existing portfolio
            let currentPortfolio = getPortfolio(userId, portfolioId);
            
            switch (currentPortfolio) {
                case (null) {
                    return null; // Portfolio not found
                };
                case (?portfolio) {
                    // Extract tokens from portfolio
                    let tokens = Array.map<PortfolioAllocation, Text>(
                        portfolio.allocations,
                        func(a) { a.tokenId }
                    );
                    
                    // Create risk profile
                    let profile = portfolio.riskProfile;
                    
                    // Adjust risk tolerance based on target return/risk
                    let adjustedProfile: RiskProfile = switch (targetReturn, targetRisk) {
                        case (?return, null) {
                            // Adjust risk tolerance to match target return
                            // Simple mapping: 2% return = 0.0 risk, 22% return = 1.0 risk
                            let riskTolerance = Float.max(0.0, Float.min(1.0, (return - 0.02) / 0.2));
                            {
                                riskTolerance = riskTolerance;
                                timeHorizon = profile.timeHorizon;
                                objectiveType = profile.objectiveType;
                                constraints = switch (constraints) {
                                    case (null) { profile.constraints };
                                    case (?c) { c };
                                };
                            }
                        };
                        case (null, ?risk) {
                            // Adjust risk tolerance directly
                            {
                                riskTolerance = Float.max(0.0, Float.min(1.0, risk * 3.33)); // Scale 0-0.3 to 0-1
                                timeHorizon = profile.timeHorizon;
                                objectiveType = profile.objectiveType;
                                constraints = switch (constraints) {
                                    case (null) { profile.constraints };
                                    case (?c) { c };
                                };
                            }
                        };
                        case (?return, ?risk) {
                            // Use both - prioritize risk
                            {
                                riskTolerance = Float.max(0.0, Float.min(1.0, risk * 3.33));
                                timeHorizon = profile.timeHorizon;
                                objectiveType = profile.objectiveType;
                                constraints = switch (constraints) {
                                    case (null) { profile.constraints };
                                    case (?c) { c };
                                };
                            }
                        };
                        case (null, null) {
                            // No changes
                            {
                                riskTolerance = profile.riskTolerance;
                                timeHorizon = profile.timeHorizon;
                                objectiveType = profile.objectiveType;
                                constraints = switch (constraints) {
                                    case (null) { profile.constraints };
                                    case (?c) { c };
                                };
                            }
                        };
                    };
                    
                    // Generate recommendation
                    let recommendation = portfolioOptimizer.createPortfolioRecommendation(
                        tokens,
                        adjustedProfile,
                        ?portfolio
                    );
                    
                    return ?recommendation;
                };
            };
        };
        
        // Generate portfolio dashboard data
        public func generatePortfolioDashboard(
            userId: Text,
            portfolioId: Text
        ) : ?PortfolioDashboardData {
            // Get portfolio
            let portfolio = getPortfolio(userId, portfolioId);
            
            switch (portfolio) {
                case (null) {
                    return null; // Portfolio not found
                };
                case (?p) {
                    // Generate risk metrics
                    let riskMetrics = portfolioOptimizer.calculateRiskMetrics(p);
                    
                    // Generate performance metrics
                    let performance = portfolioAnalysis.calculatePerformance(
                        portfolioId,
                        null, // All time
                        null
                    );
                    
                    // Generate health status
                    let healthStatus = portfolioAnalysis.analyzePortfolioHealth(p);
                    
                    // Generate recommendations
                    let recommendations = generateRecommendations(userId, ?portfolioId, null);
                    
                    // Generate visualization data
                    
                    // 1. Portfolio composition
                    let compositionData = portfolioVisualization.generatePortfolioComposition(
                        p,
                        #byToken
                    );
                    let compositionJson = portfolioVisualization.portfolioCompositionToJson(compositionData);
                    
                    // 2. Performance data
                    let portfolioHistory = portfolioAnalysis.getPortfolioHistory(portfolioId, null);
                    let performanceTimeSeries = portfolioVisualization.generatePerformanceTimeSeries(
                        portfolioHistory,
                        null, // No benchmark for now
                        #month // Last month
                    );
                    // JSON conversion would be done in a real implementation
                    let performanceJson = "{\"data\":\"placeholder\"}";
                    
                    // 3. Efficient frontier
                    // Generate efficient frontier points
                    let tokens = Array.map<PortfolioAllocation, Text>(
                        p.allocations,
                        func(a) { a.tokenId }
                    );
                    
                    let efficientFrontier = portfolioOptimizer.calculateEfficientFrontier(
                        tokens,
                        20, // 20 points
                        0.02, // 2% min return
                        0.22 // 22% max return
                    );
                    
                    // Current portfolio risk/return
                    let currentPoint = {
                        risk = riskMetrics.volatility;
                        return = switch (performance) {
                            case (null) { 0.05 }; // Default
                            case (?perf) { perf.annualizedReturn };
                        };
                    };
                    
                    let efficientFrontierData = portfolioVisualization.generateEfficientFrontierVisualization(
                        efficientFrontier,
                        ?currentPoint,
                        null // No optimal point yet
                    );
                    
                    let efficientFrontierJson = portfolioVisualization.efficientFrontierToJson(efficientFrontierData);
                    
                    // Create dashboard data
                    let dashboardData: PortfolioDashboardData = {
                        portfolio = p;
                        riskMetrics = riskMetrics;
                        performance = performance;
                        healthStatus = healthStatus;
                        recommendations = recommendations;
                        compositionData = compositionJson;
                        performanceData = performanceJson;
                        efficientFrontierData = efficientFrontierJson;
                    };
                    
                    return ?dashboardData;
                };
            };
        };
        
        // Import historical returns data for optimization
        public func importTokenReturns(
            tokenId: Text,
            returns: [Float]
        ) {
            portfolioOptimizer.addTokenReturns(tokenId, returns);
        };
        
        // Apply a portfolio recommendation
        public func applyRecommendation(
            userId: Text,
            portfolioId: Text,
            recommendation: PortfolioRecommendation
        ) : ?Portfolio {
            // Get existing portfolio
            let currentPortfolio = getPortfolio(userId, portfolioId);
            
            switch (currentPortfolio) {
                case (null) {
                    return null; // Portfolio not found
                };
                case (?portfolio) {
                    // Apply the recommended allocations
                    let updatedPortfolio = updatePortfolio(
                        userId,
                        portfolioId,
                        ?recommendation.recommendedPortfolio.allocations,
                        null, // Keep current value
                        null, // Keep current name
                        null  // Keep current risk profile
                    );
                    
                    return updatedPortfolio;
                };
            };
        };
    };
};
