/**
 * Portfolio Optimization Module
 * 
 * This module implements Modern Portfolio Theory (MPT) for token portfolios,
 * providing efficient frontier calculation, risk analysis, and optimization
 * algorithms for optimal token allocation.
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
import Order "mo:base/Order";

import TokenCorr "token_correlation_analysis";
import TokenEmbed "token_embeddings";

module {
    // Type definitions for portfolio optimization

    /// Asset allocation for a token in a portfolio
    public type PortfolioAllocation = {
        tokenId: Text;
        chain: Text;
        weight: Float;  // Percentage allocation (0.0-1.0)
        targetAmount: ?Float; // Optional target amount in USD
        currentAmount: ?Float; // Optional current amount in USD
    };

    /// Portfolio configuration for optimization
    public type Portfolio = {
        id: Text;
        name: Text;
        allocations: [PortfolioAllocation];
        totalValue: Float;
        creationTime: Time.Time;
        lastUpdated: Time.Time;
        riskProfile: RiskProfile;
        owner: ?Text; // Optional owner identifier
    };

    /// Risk profile for portfolio optimization
    public type RiskProfile = {
        riskTolerance: Float; // 0.0 (very low risk) to 1.0 (very high risk)
        timeHorizon: TimeHorizon; // Investment time horizon
        objectiveType: {#growth; #income; #preservation; #balanced};
        constraints: [PortfolioConstraint];
    };

    /// Time horizon for investment
    public type TimeHorizon = {
        #shortTerm;  // < 1 year
        #mediumTerm; // 1-3 years
        #longTerm;   // > 3 years
    };

    /// Portfolio constraint for optimization
    public type PortfolioConstraint = {
        constraintType: {
            #minWeight; #maxWeight; 
            #tokenInclusion; #tokenExclusion;
            #chainAllocation; #categoryAllocation;
        };
        target: Text; // Token ID, chain, or category
        minValue: ?Float; // Minimum value for constraint
        maxValue: ?Float; // Maximum value for constraint
    };

    /// Portfolio risk metrics
    public type PortfolioRiskMetrics = {
        volatility: Float; // Portfolio standard deviation
        var: Float; // Value at Risk (95% confidence)
        cvar: Float; // Conditional VaR
        sharpeRatio: Float; // Risk-adjusted return
        sortinoRatio: Float; // Downside risk-adjusted return
        maxDrawdown: Float; // Maximum historical drawdown
        diversificationScore: Float; // How diversified the portfolio is (0-1)
        correlationWithMarket: Float; // Correlation with market benchmark
    };

    /// Portfolio return metrics
    public type PortfolioReturnMetrics = {
        expectedReturn: Float; // Expected annual return
        historicalReturns: [Float]; // Historical period returns
        performanceVsBenchmark: Float; // Performance relative to benchmark
        returnContributions: [(Text, Float)]; // Return contribution by token
    };

    /// Portfolio recommendation
    public type PortfolioRecommendation = {
        currentPortfolio: ?Portfolio;
        recommendedPortfolio: Portfolio;
        expectedImprovement: Float; // Expected improvement in risk-adjusted return
        riskChangePercentage: Float; // % change in risk
        returnChangePercentage: Float; // % change in expected return
        rebalancingActions: [RebalancingAction];
        rationale: [Text]; // Reasons for recommendation
    };

    /// Rebalancing action for portfolio
    public type RebalancingAction = {
        actionType: {#buy; #sell; #hold};
        tokenId: Text;
        chain: Text;
        fromWeight: Float;
        toWeight: Float;
        estimatedImpact: Float; // Estimated impact on portfolio performance
        reason: Text; // Reason for this action
    };

    /// Efficient frontier point
    public type EfficientFrontierPoint = {
        expectedReturn: Float;
        volatility: Float;
        weights: [Float]; // Token weights at this point
        sharpeRatio: Float;
    };

    // Main class for portfolio optimization
    public class PortfolioOptimizer(correlationAnalysis: TokenCorr.TokenCorrelationAnalysis) {
        
        // Store historical returns for tokens
        private let tokenReturns = HashMap.HashMap<Text, [Float]>(50, Text.equal, Text.hash);
        
        // Store token volatility (standard deviation of returns)
        private let tokenVolatility = HashMap.HashMap<Text, Float>(50, Text.equal, Text.hash);
        
        // Store expected returns for tokens
        private let expectedReturns = HashMap.HashMap<Text, Float>(50, Text.equal, Text.hash);
        
        // Store optimized portfolios
        private let portfolios = HashMap.HashMap<Text, Portfolio>(20, Text.equal, Text.hash);
        
        // Add historical return data for a token
        public func addTokenReturns(tokenId: Text, returns: [Float]) {
            tokenReturns.put(tokenId, returns);
            
            // Calculate and store volatility
            let vol = calculateVolatility(returns);
            tokenVolatility.put(tokenId, vol);
            
            // Calculate and store expected return (simple average for now)
            let avgReturn = if (returns.size() > 0) {
                Array.foldLeft<Float, Float>(
                    returns,
                    0.0,
                    func(acc, r) { acc + r }
                ) / Float.fromInt(returns.size())
            } else {
                0.0
            };
            
            expectedReturns.put(tokenId, avgReturn);
        };
        
        // Calculate portfolio volatility
        public func calculatePortfolioVolatility(
            tokens: [Text],
            weights: [Float]
        ) : Float {
            if (tokens.size() != weights.size() or tokens.size() == 0) {
                return 0.0;
            };
            
            // Get correlation matrix
            let correlationMatrix = Array.tabulate<[Float]>(
                tokens.size(),
                func(i) {
                    Array.tabulate<Float>(tokens.size(), func(j) {
                        if (i == j) {
                            return 1.0;
                        } else {
                            // Use correlation from correlation analysis module
                            let token1 = tokens[i];
                            let token2 = tokens[j];
                            
                            // In a real implementation, this would use correlationAnalysis
                            // For now, use a placeholder correlation of 0.3
                            return 0.3;
                        };
                    })
                }
            );
            
            // Get volatility for each token
            let volatilities = Array.tabulate<Float>(
                tokens.size(),
                func(i) {
                    switch (tokenVolatility.get(tokens[i])) {
                        case (?vol) { vol };
                        case (null) { 0.3 }; // Default volatility if not found
                    }
                }
            );
            
            // Calculate portfolio variance
            var portfolioVariance: Float = 0.0;
            
            for (i in Iter.range(0, tokens.size() - 1)) {
                for (j in Iter.range(0, tokens.size() - 1)) {
                    portfolioVariance += weights[i] * weights[j] * volatilities[i] * volatilities[j] * correlationMatrix[i][j];
                };
            };
            
            // Return portfolio standard deviation (square root of variance)
            return Float.sqrt(portfolioVariance);
        };
        
        // Calculate portfolio expected return
        public func calculatePortfolioExpectedReturn(
            tokens: [Text],
            weights: [Float]
        ) : Float {
            if (tokens.size() != weights.size() or tokens.size() == 0) {
                return 0.0;
            };
            
            var expectedReturn: Float = 0.0;
            
            for (i in Iter.range(0, tokens.size() - 1)) {
                let tokenReturn = switch (expectedReturns.get(tokens[i])) {
                    case (?r) { r };
                    case (null) { 0.05 }; // Default expected return if not found
                };
                
                expectedReturn += weights[i] * tokenReturn;
            };
            
            return expectedReturn;
        };
        
        // Calculate Sharpe ratio for a portfolio
        public func calculateSharpeRatio(
            tokens: [Text],
            weights: [Float],
            riskFreeRate: Float
        ) : Float {
            let expectedReturn = calculatePortfolioExpectedReturn(tokens, weights);
            let volatility = calculatePortfolioVolatility(tokens, weights);
            
            if (volatility == 0.0) {
                return 0.0;
            };
            
            return (expectedReturn - riskFreeRate) / volatility;
        };
        
        // Helper function to calculate volatility (standard deviation)
        private func calculateVolatility(returns: [Float]) : Float {
            if (returns.size() < 2) {
                return 0.0;
            };
            
            // Calculate mean
            let mean = Array.foldLeft<Float, Float>(
                returns,
                0.0,
                func(acc, r) { acc + r }
            ) / Float.fromInt(returns.size());
            
            // Calculate sum of squared differences
            let variance = Array.foldLeft<Float, Float>(
                returns,
                0.0,
                func(acc, r) { acc + (r - mean) * (r - mean) }
            ) / Float.fromInt(returns.size() - 1);
            
            return Float.sqrt(variance);
        };
        
        // Calculate the efficient frontier for a set of tokens
        public func calculateEfficientFrontier(
            tokens: [Text],
            numPoints: Nat,
            minReturn: Float,
            maxReturn: Float
        ) : [EfficientFrontierPoint] {
            if (tokens.size() < 2) {
                return [];
            };
            
            let n = tokens.size();
            var frontier = Buffer.Buffer<EfficientFrontierPoint>(numPoints);
            
            // Generate points along the frontier
            for (i in Iter.range(0, numPoints - 1)) {
                let targetReturn = minReturn + (maxReturn - minReturn) * Float.fromInt(i) / Float.fromInt(numPoints - 1);
                
                // Find optimal weights for this target return
                let weights = optimizePortfolioForTargetReturn(tokens, targetReturn);
                
                // Calculate volatility for these weights
                let volatility = calculatePortfolioVolatility(tokens, weights);
                
                // Calculate Sharpe ratio (assuming 2% risk-free rate)
                let sharpeRatio = calculateSharpeRatio(tokens, weights, 0.02);
                
                // Create efficient frontier point
                let point: EfficientFrontierPoint = {
                    expectedReturn = targetReturn;
                    volatility = volatility;
                    weights = weights;
                    sharpeRatio = sharpeRatio;
                };
                
                frontier.add(point);
            };
            
            return Buffer.toArray(frontier);
        };
        
        // Optimize portfolio for a target return
        // This is a simplified implementation using a basic algorithm
        // A real implementation would use quadratic programming
        private func optimizePortfolioForTargetReturn(
            tokens: [Text],
            targetReturn: Float
        ) : [Float] {
            let n = tokens.size();
            
            // For now, just allocate weights inversely proportional to volatility
            // and then adjust to meet the target return
            // This is an extremely simplified approach for demonstration
            
            // Get token volatilities
            let volatilities = Array.tabulate<Float>(
                n,
                func(i) {
                    switch (tokenVolatility.get(tokens[i])) {
                        case (?vol) { vol };
                        case (null) { 0.3 }; // Default volatility
                    }
                }
            );
            
            // Get expected returns
            let returns = Array.tabulate<Float>(
                n,
                func(i) {
                    switch (expectedReturns.get(tokens[i])) {
                        case (?r) { r };
                        case (null) { 0.05 }; // Default return
                    }
                }
            );
            
            // Initial weights inversely proportional to volatility
            var weights = Array.tabulate<Float>(
                n,
                func(i) {
                    1.0 / volatilities[i]
                }
            );
            
            // Normalize weights to sum to 1.0
            let totalWeight = Array.foldLeft<Float, Float>(
                weights,
                0.0,
                func(acc, w) { acc + w }
            );
            
            weights := Array.tabulate<Float>(
                n,
                func(i) {
                    weights[i] / totalWeight
                }
            );
            
            // Calculate initial expected return
            var currentReturn = 0.0;
            for (i in Iter.range(0, n - 1)) {
                currentReturn += weights[i] * returns[i];
            };
            
            // Iterate to adjust weights to target return
            // This is a very basic approach and not truly optimal
            let iterations = 100;
            let stepSize = 0.01;
            
            for (_ in Iter.range(0, iterations - 1)) {
                if (Float.abs(currentReturn - targetReturn) < 0.0001) {
                    break;
                };
                
                if (currentReturn < targetReturn) {
                    // Need to increase return by shifting weight to higher-return assets
                    // Find highest and lowest return assets
                    var highestReturnIdx = 0;
                    var lowestReturnIdx = 0;
                    
                    for (i in Iter.range(1, n - 1)) {
                        if (returns[i] > returns[highestReturnIdx]) {
                            highestReturnIdx := i;
                        };
                        if (returns[i] < returns[lowestReturnIdx]) {
                            lowestReturnIdx := i;
                        };
                    };
                    
                    // Shift weight from lowest to highest return asset
                    let shift = Float.min(stepSize, weights[lowestReturnIdx]);
                    weights[lowestReturnIdx] -= shift;
                    weights[highestReturnIdx] += shift;
                } else {
                    // Need to decrease return by shifting weight to lower-return assets
                    // Find highest and lowest return assets
                    var highestReturnIdx = 0;
                    var lowestReturnIdx = 0;
                    
                    for (i in Iter.range(1, n - 1)) {
                        if (returns[i] > returns[highestReturnIdx]) {
                            highestReturnIdx := i;
                        };
                        if (returns[i] < returns[lowestReturnIdx]) {
                            lowestReturnIdx := i;
                        };
                    };
                    
                    // Shift weight from highest to lowest return asset
                    let shift = Float.min(stepSize, weights[highestReturnIdx]);
                    weights[highestReturnIdx] -= shift;
                    weights[lowestReturnIdx] += shift;
                };
                
                // Recalculate expected return
                currentReturn := 0.0;
                for (i in Iter.range(0, n - 1)) {
                    currentReturn += weights[i] * returns[i];
                };
            };
            
            return weights;
        };
        
        // Create a portfolio recommendation based on risk profile
        public func createPortfolioRecommendation(
            tokens: [Text],
            riskProfile: RiskProfile,
            currentPortfolio: ?Portfolio
        ) : PortfolioRecommendation {
            let n = tokens.size();
            
            // Set target return based on risk tolerance
            let targetReturn = 0.02 + riskProfile.riskTolerance * 0.2; // 2% to 22% return
            
            // Find optimal weights for this target return
            let weights = optimizePortfolioForTargetReturn(tokens, targetReturn);
            
            // Create allocations from weights
            let allocations = Array.tabulate<PortfolioAllocation>(
                n,
                func(i) {
                    {
                        tokenId = tokens[i];
                        chain = "unknown"; // In real impl, get from token metadata
                        weight = weights[i];
                        targetAmount = null;
                        currentAmount = null;
                    }
                }
            );
            
            // Create recommended portfolio
            let recommendedPortfolio: Portfolio = {
                id = "rec-" # Int.toText(Time.now());
                name = "Recommended Portfolio";
                allocations = allocations;
                totalValue = 1000.0; // Default value, would be based on actual amount
                creationTime = Time.now();
                lastUpdated = Time.now();
                riskProfile = riskProfile;
                owner = null;
            };
            
            // Create rebalancing actions if there is a current portfolio
            let rebalancingActions = switch (currentPortfolio) {
                case (null) { []; };
                case (?current) {
                    let actions = Buffer.Buffer<RebalancingAction>(n);
                    
                    // Create a map of current weights
                    let currentWeights = HashMap.HashMap<Text, Float>(
                        n, Text.equal, Text.hash
                    );
                    
                    for (allocation in current.allocations.vals()) {
                        currentWeights.put(allocation.tokenId, allocation.weight);
                    };
                    
                    // Create rebalancing actions for each token
                    for (i in Iter.range(0, n - 1)) {
                        let tokenId = tokens[i];
                        let newWeight = weights[i];
                        
                        let currentWeight = switch (currentWeights.get(tokenId)) {
                            case (?w) { w };
                            case (null) { 0.0 };
                        };
                        
                        let actionType = if (newWeight > currentWeight) {
                            #buy
                        } else if (newWeight < currentWeight) {
                            #sell
                        } else {
                            #hold
                        };
                        
                        if (actionType != #hold) {
                            let reason = if (actionType == #buy) {
                                "Increase allocation to improve " # (
                                    if (newWeight > 0.1) {
                                        "expected returns"
                                    } else {
                                        "diversification"
                                    }
                                )
                            } else {
                                "Reduce allocation to " # (
                                    if (currentWeight > 0.1) {
                                        "manage risk exposure"
                                    } else {
                                        "focus on higher performing assets"
                                    }
                                )
                            };
                            
                            let action: RebalancingAction = {
                                actionType = actionType;
                                tokenId = tokenId;
                                chain = "unknown"; // In real impl, get from token metadata
                                fromWeight = currentWeight;
                                toWeight = newWeight;
                                estimatedImpact = (newWeight - currentWeight) * 0.1; // Simplified impact calculation
                                reason = reason;
                            };
                            
                            actions.add(action);
                        };
                    };
                    
                    Buffer.toArray(actions)
                };
            };
            
            // Calculate metrics
            let recommendedVolatility = calculatePortfolioVolatility(tokens, weights);
            let recommendedReturn = calculatePortfolioExpectedReturn(tokens, weights);
            
            let (currentVolatility, currentReturn) = switch (currentPortfolio) {
                case (null) { (0.0, 0.0) };
                case (?current) {
                    let currentTokens = Array.map<PortfolioAllocation, Text>(
                        current.allocations,
                        func(a) { a.tokenId }
                    );
                    let currentWeights = Array.map<PortfolioAllocation, Float>(
                        current.allocations,
                        func(a) { a.weight }
                    );
                    
                    (
                        calculatePortfolioVolatility(currentTokens, currentWeights),
                        calculatePortfolioExpectedReturn(currentTokens, currentWeights)
                    )
                };
            };
            
            let riskChangePercentage = if (currentVolatility == 0.0) {
                0.0
            } else {
                (recommendedVolatility - currentVolatility) / currentVolatility * 100.0
            };
            
            let returnChangePercentage = if (currentReturn == 0.0) {
                0.0
            } else {
                (recommendedReturn - currentReturn) / currentReturn * 100.0
            };
            
            // Calculate expected improvement in Sharpe ratio
            let expectedImprovement = if (currentVolatility == 0.0 or currentReturn == 0.0) {
                0.0
            } else {
                let currentSharpe = (currentReturn - 0.02) / currentVolatility;
                let recommendedSharpe = (recommendedReturn - 0.02) / recommendedVolatility;
                recommendedSharpe - currentSharpe
            };
            
            // Create rationale for recommendation
            let rationale = Buffer.Buffer<Text>(3);
            
            rationale.add("Portfolio optimized for " # Float.toText(targetReturn * 100.0) # "% target return based on your risk profile.");
            
            if (riskChangePercentage < 0.0) {
                rationale.add("Risk reduction of " # Float.toText(-riskChangePercentage) # "% while maintaining similar returns.");
            } else if (returnChangePercentage > 0.0) {
                rationale.add("Return improvement of " # Float.toText(returnChangePercentage) # "% with controlled risk increase.");
            };
            
            if (tokens.size() > 5) {
                rationale.add("Enhanced diversification across " # Nat.toText(tokens.size()) # " different assets reduces specific token risk.");
            };
            
            // Create recommendation
            let recommendation: PortfolioRecommendation = {
                currentPortfolio = currentPortfolio;
                recommendedPortfolio = recommendedPortfolio;
                expectedImprovement = expectedImprovement;
                riskChangePercentage = riskChangePercentage;
                returnChangePercentage = returnChangePercentage;
                rebalancingActions = rebalancingActions;
                rationale = Buffer.toArray(rationale);
            };
            
            return recommendation;
        };
        
        // Calculate portfolio risk metrics
        public func calculateRiskMetrics(portfolio: Portfolio) : PortfolioRiskMetrics {
            let tokens = Array.map<PortfolioAllocation, Text>(
                portfolio.allocations,
                func(a) { a.tokenId }
            );
            
            let weights = Array.map<PortfolioAllocation, Float>(
                portfolio.allocations,
                func(a) { a.weight }
            );
            
            let volatility = calculatePortfolioVolatility(tokens, weights);
            
            // Calculate other metrics (simplified versions)
            let var = volatility * 1.65; // Approximation for 95% VaR
            let cvar = var * 1.2; // Approximation for CVaR
            let expectedReturn = calculatePortfolioExpectedReturn(tokens, weights);
            let sharpeRatio = (expectedReturn - 0.02) / volatility;
            
            // Simplified calculations for other metrics
            let sortinoRatio = sharpeRatio * 1.2; // Approximation
            let maxDrawdown = volatility * 2.0; // Approximation
            
            // Calculate diversification score
            let diversificationScore = calculateDiversificationScore(tokens, weights);
            
            // Calculate market correlation (simplified)
            let marketCorrelation = 0.7; // Placeholder value
            
            return {
                volatility = volatility;
                var = var;
                cvar = cvar;
                sharpeRatio = sharpeRatio;
                sortinoRatio = sortinoRatio;
                maxDrawdown = maxDrawdown;
                diversificationScore = diversificationScore;
                correlationWithMarket = marketCorrelation;
            };
        };
        
        // Calculate diversification score
        private func calculateDiversificationScore(tokens: [Text], weights: [Float]) : Float {
            if (tokens.size() < 2) {
                return 0.0;
            };
            
            // Calculate Herfindahl-Hirschman Index (HHI)
            let hhi = Array.foldLeft<Float, Float>(
                weights,
                0.0,
                func(acc, w) { acc + w * w }
            );
            
            // Convert HHI to a diversification score (1 - normalized HHI)
            // HHI ranges from 1/n to 1, so normalize to 0-1 scale
            let normalizedHhi = (hhi - 1.0 / Float.fromInt(tokens.size())) / 
                               (1.0 - 1.0 / Float.fromInt(tokens.size()));
            
            return 1.0 - normalizedHhi;
        };
        
        // Store and retrieve portfolios
        public func savePortfolio(portfolio: Portfolio) {
            portfolios.put(portfolio.id, portfolio);
        };
        
        public func getPortfolio(id: Text) : ?Portfolio {
            portfolios.get(id);
        };
        
        public func getAllPortfolios() : [Portfolio] {
            Iter.toArray(portfolios.vals());
        };
    };
};
