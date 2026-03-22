/**
 * Portfolio Analysis Module
 * 
 * This module provides comprehensive portfolio analysis tools including
 * risk metrics, performance attribution, portfolio health monitoring,
 * and rebalancing recommendations.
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

import PortfolioOpt "../portfolio_optimization";
import TokenCorr "../token_correlation_analysis";
import TokenEmbed "../token_embeddings";
import MarketRegime "../market_regime_detection";

module {
    type Portfolio = PortfolioOpt.Portfolio;
    type PortfolioRiskMetrics = PortfolioOpt.PortfolioRiskMetrics;
    
    // Portfolio performance metrics
    public type PortfolioPerformance = {
        totalReturn: Float; // Total return since inception
        annualizedReturn: Float; // Annualized return
        periodReturns: [(Text, Float)]; // Returns by period (e.g., "1D", "1W", "1M", "YTD", "1Y")
        benchmarkComparison: [(Text, Float)]; // Comparison with benchmarks
        riskAdjustedMetrics: PortfolioRiskMetrics; // Risk metrics
        attributionAnalysis: [AttributionFactor]; // Performance attribution
        drawdownAnalysis: DrawdownAnalysis; // Drawdown analysis
    };

    // Performance attribution factor
    public type AttributionFactor = {
        factorName: Text; // Name of the factor
        contribution: Float; // Contribution to performance
        weight: Float; // Weight in the portfolio
    };

    // Drawdown analysis
    public type DrawdownAnalysis = {
        maxDrawdown: Float; // Maximum drawdown
        maxDrawdownPeriod: (Time.Time, Time.Time); // Period of maximum drawdown
        currentDrawdown: Float; // Current drawdown from peak
        recoveryTime: ?Time.Time; // Estimated recovery time
        drawdownEvents: [DrawdownEvent]; // List of drawdown events
    };

    // Drawdown event
    public type DrawdownEvent = {
        startTime: Time.Time; // Start of drawdown
        endTime: ?Time.Time; // End of drawdown (null if ongoing)
        magnitude: Float; // Magnitude of drawdown
        duration: Int; // Duration in days
        recovered: Bool; // Whether recovery is complete
    };

    // Portfolio health status
    public type PortfolioHealthStatus = {
        healthScore: Float; // 0-100 score
        riskLevel: {#low; #moderate; #high; #extreme}; // Current risk level
        diversificationStatus: {#poor; #fair; #good; #excellent}; // Diversification status
        rebalanceNeeded: Bool; // Whether rebalancing is needed
        alerts: [PortfolioAlert]; // Active alerts
        recommendations: [Text]; // Recommendations
    };

    // Portfolio alert
    public type PortfolioAlert = {
        alertType: {
            #highConcentration; #lowDiversification; 
            #excessiveRisk; #driftFromTarget;
            #negativeCorrelationChange; #marketRegimeChange;
            #unusualActivity; #tokenPerformanceIssue;
        };
        severity: {#info; #warning; #critical};
        message: Text; // Alert message
        affectedTokens: [Text]; // Affected tokens
        timestamp: Time.Time; // Alert time
    };

    // Main portfolio analysis class
    public class PortfolioAnalysis(
        portfolioOptimizer: PortfolioOpt.PortfolioOptimizer,
        correlationAnalysis: TokenCorr.TokenCorrelationAnalysis,
        marketRegimeDetector: MarketRegime.MarketRegimeDetection
    ) {
        // Store historical portfolio data
        private let portfolioHistory = HashMap.HashMap<Text, [(Time.Time, Portfolio)]>(
            20, Text.equal, Text.hash
        );
        
        // Store portfolio performance data
        private let portfolioPerformance = HashMap.HashMap<Text, PortfolioPerformance>(
            20, Text.equal, Text.hash
        );
        
        // Store portfolio health status
        private let portfolioHealth = HashMap.HashMap<Text, PortfolioHealthStatus>(
            20, Text.equal, Text.hash
        );

        // Record a portfolio snapshot for historical tracking
        public func recordPortfolioSnapshot(portfolio: Portfolio) {
            let portfolioId = portfolio.id;
            let timestamp = Time.now();
            
            switch (portfolioHistory.get(portfolioId)) {
                case (null) {
                    // First entry for this portfolio
                    portfolioHistory.put(portfolioId, [(timestamp, portfolio)]);
                };
                case (?history) {
                    // Add to existing history
                    let newHistory = Array.append(history, [(timestamp, portfolio)]);
                    portfolioHistory.put(portfolioId, newHistory);
                };
            };
        };

        // Calculate portfolio performance
        public func calculatePerformance(
            portfolioId: Text,
            startTime: ?Time.Time,
            endTime: ?Time.Time
        ) : ?PortfolioPerformance {
            switch (portfolioHistory.get(portfolioId)) {
                case (null) { 
                    return null; // No history for this portfolio
                };
                case (?history) {
                    if (history.size() < 2) {
                        return null; // Need at least 2 snapshots for performance
                    };
                    
                    // Filter history based on time range if specified
                    let filteredHistory = switch (startTime, endTime) {
                        case (null, null) { history };
                        case (?start, null) {
                            Array.filter<(Time.Time, Portfolio)>(
                                history,
                                func(entry) { entry.0 >= start }
                            );
                        };
                        case (null, ?end) {
                            Array.filter<(Time.Time, Portfolio)>(
                                history,
                                func(entry) { entry.0 <= end }
                            );
                        };
                        case (?start, ?end) {
                            Array.filter<(Time.Time, Portfolio)>(
                                history,
                                func(entry) { entry.0 >= start and entry.0 <= end }
                            );
                        };
                    };
                    
                    if (filteredHistory.size() < 2) {
                        return null; // Not enough data in the time range
                    };
                    
                    // Sort history by timestamp (ascending)
                    let sortedHistory = Array.sort<(Time.Time, Portfolio)>(
                        filteredHistory,
                        func(a, b) {
                            if (a.0 < b.0) { #less }
                            else if (a.0 > b.0) { #greater }
                            else { #equal }
                        }
                    );
                    
                    // Get initial and final portfolio
                    let initialSnapshot = sortedHistory[0];
                    let finalSnapshot = sortedHistory[sortedHistory.size() - 1];
                    
                    // Calculate total return
                    let initialValue = initialSnapshot.1.totalValue;
                    let finalValue = finalSnapshot.1.totalValue;
                    let totalReturn = (finalValue - initialValue) / initialValue;
                    
                    // Calculate annualized return
                    let timeDiffNanos = finalSnapshot.0 - initialSnapshot.0;
                    let timeDiffYears = Float.fromInt(timeDiffNanos) / (365.0 * 24.0 * 3600.0 * 1_000_000_000.0);
                    
                    let annualizedReturn = if (timeDiffYears > 0.0) {
                        Float.pow((1.0 + totalReturn), (1.0 / timeDiffYears)) - 1.0
                    } else {
                        0.0
                    };
                    
                    // Calculate period returns (simplified)
                    let periodReturns: [(Text, Float)] = [
                        ("1D", calculatePeriodReturn(sortedHistory, 1)),
                        ("1W", calculatePeriodReturn(sortedHistory, 7)),
                        ("1M", calculatePeriodReturn(sortedHistory, 30)),
                        ("YTD", 0.0), // Placeholder, would need calendar logic
                        ("1Y", calculatePeriodReturn(sortedHistory, 365))
                    ];
                    
                    // Calculate benchmark comparison (placeholder)
                    let benchmarkComparison: [(Text, Float)] = [
                        ("Market", 0.05), // Placeholder values
                        ("Sector", 0.03),
                        ("Risk-adjusted", 0.02)
                    ];
                    
                    // Get risk metrics from optimizer
                    let riskAdjustedMetrics = portfolioOptimizer.calculateRiskMetrics(finalSnapshot.1);
                    
                    // Calculate attribution analysis (simplified)
                    let attributionFactors = Buffer.Buffer<AttributionFactor>(5);
                    
                    // Add sample attribution factors
                    attributionFactors.add({
                        factorName = "Asset Allocation";
                        contribution = 0.4 * totalReturn;
                        weight = 0.4;
                    });
                    
                    attributionFactors.add({
                        factorName = "Token Selection";
                        contribution = 0.3 * totalReturn;
                        weight = 0.3;
                    });
                    
                    attributionFactors.add({
                        factorName = "Market Timing";
                        contribution = 0.2 * totalReturn;
                        weight = 0.2;
                    });
                    
                    attributionFactors.add({
                        factorName = "Other Factors";
                        contribution = 0.1 * totalReturn;
                        weight = 0.1;
                    });
                    
                    // Calculate drawdown analysis
                    let drawdownAnalysis = calculateDrawdownAnalysis(sortedHistory);
                    
                    // Create portfolio performance
                    let performance: PortfolioPerformance = {
                        totalReturn = totalReturn;
                        annualizedReturn = annualizedReturn;
                        periodReturns = periodReturns;
                        benchmarkComparison = benchmarkComparison;
                        riskAdjustedMetrics = riskAdjustedMetrics;
                        attributionAnalysis = Buffer.toArray(attributionFactors);
                        drawdownAnalysis = drawdownAnalysis;
                    };
                    
                    // Store performance
                    portfolioPerformance.put(portfolioId, performance);
                    
                    return ?performance;
                };
            };
        };

        // Calculate period return (for a specified number of days)
        private func calculatePeriodReturn(
            history: [(Time.Time, Portfolio)],
            days: Nat
        ) : Float {
            if (history.size() < 2) {
                return 0.0;
            };
            
            // Get latest snapshot
            let latestSnapshot = history[history.size() - 1];
            let latestTime = latestSnapshot.0;
            let latestValue = latestSnapshot.1.totalValue;
            
            // Calculate time threshold (X days ago in nanoseconds)
            let nanosPerDay: Int = 24 * 3600 * 1_000_000_000;
            let threshold: Int = latestTime - (Int.fromNat(days) * nanosPerDay);
            
            // Find closest snapshot to threshold
            var closestDiff: Int = 2_147_483_647; // Large positive number
            var closestIdx: Nat = 0;
            
            for (i in Iter.range(0, history.size() - 1)) {
                let snapshot = history[i];
                let diff = Int.abs(snapshot.0 - threshold);
                
                if (diff < closestDiff) {
                    closestDiff := diff;
                    closestIdx := i;
                };
            };
            
            // Get previous value
            let previousValue = history[closestIdx].1.totalValue;
            
            // Calculate return
            if (previousValue > 0.0) {
                return (latestValue - previousValue) / previousValue;
            } else {
                return 0.0;
            };
        };

        // Calculate drawdown analysis
        private func calculateDrawdownAnalysis(
            history: [(Time.Time, Portfolio)]
        ) : DrawdownAnalysis {
            if (history.size() < 2) {
                return {
                    maxDrawdown = 0.0;
                    maxDrawdownPeriod = (0, 0);
                    currentDrawdown = 0.0;
                    recoveryTime = null;
                    drawdownEvents = [];
                };
            };
            
            // Extract portfolio values over time
            let values = Array.map<(Time.Time, Portfolio), (Time.Time, Float)>(
                history,
                func(entry) { (entry.0, entry.1.totalValue) }
            );
            
            // Initialize tracking variables
            var peakValue: Float = values[0].1;
            var peakTime: Time.Time = values[0].0;
            
            var maxDrawdown: Float = 0.0;
            var maxDrawdownStart: Time.Time = 0;
            var maxDrawdownEnd: Time.Time = 0;
            
            var currentDrawdown: Float = 0.0;
            var drawdownEvents = Buffer.Buffer<DrawdownEvent>(5);
            var currentDrawdownStart: ?Time.Time = null;
            
            // Loop through values to calculate drawdowns
            for (i in Iter.range(1, values.size() - 1)) {
                let (timestamp, value) = values[i];
                
                // New peak?
                if (value > peakValue) {
                    // If we were in a drawdown, it's now recovered
                    if (Option.isSome(currentDrawdownStart)) {
                        let startTime = Option.unwrap(currentDrawdownStart);
                        let duration = Int.abs(timestamp - startTime) / (24 * 3600 * 1_000_000_000);
                        
                        drawdownEvents.add({
                            startTime = startTime;
                            endTime = ?timestamp;
                            magnitude = currentDrawdown;
                            duration = duration;
                            recovered = true;
                        });
                        
                        currentDrawdownStart := null;
                    };
                    
                    // Update peak
                    peakValue := value;
                    peakTime := timestamp;
                    currentDrawdown := 0.0;
                } else {
                    // We're in a drawdown
                    let drawdown = (peakValue - value) / peakValue;
                    
                    // Start of a new drawdown?
                    if (Option.isNull(currentDrawdownStart)) {
                        currentDrawdownStart := ?timestamp;
                    };
                    
                    currentDrawdown := drawdown;
                    
                    // New max drawdown?
                    if (drawdown > maxDrawdown) {
                        maxDrawdown := drawdown;
                        maxDrawdownStart := peakTime;
                        maxDrawdownEnd := timestamp;
                    };
                };
            };
            
            // If we're still in a drawdown at the end
            if (Option.isSome(currentDrawdownStart)) {
                let startTime = Option.unwrap(currentDrawdownStart);
                let timestamp = values[values.size() - 1].0;
                let duration = Int.abs(timestamp - startTime) / (24 * 3600 * 1_000_000_000);
                
                drawdownEvents.add({
                    startTime = startTime;
                    endTime = null;
                    magnitude = currentDrawdown;
                    duration = duration;
                    recovered = false;
                });
            };
            
            // Calculate recovery time (very simplified estimation)
            let recoveryTime = if (currentDrawdown > 0.0) {
                // Estimate based on previous recovery rate
                // This is highly simplified - in reality would use more factors
                let latestValue = values[values.size() - 1].1;
                let avgDailyReturn = 0.0007; // Assume 0.07% average daily return
                let recoveryAmount = peakValue - latestValue;
                let recoveryDays = recoveryAmount / (latestValue * avgDailyReturn);
                let recoveryNanos = Int.fromFloat(recoveryDays * 24.0 * 3600.0 * 1_000_000_000.0);
                
                ?Int.add(values[values.size() - 1].0, recoveryNanos)
            } else {
                null
            };
            
            return {
                maxDrawdown = maxDrawdown;
                maxDrawdownPeriod = (maxDrawdownStart, maxDrawdownEnd);
                currentDrawdown = currentDrawdown;
                recoveryTime = recoveryTime;
                drawdownEvents = Buffer.toArray(drawdownEvents);
            };
        };

        // Analyze portfolio health
        public func analyzePortfolioHealth(portfolio: Portfolio) : PortfolioHealthStatus {
            // Extract tokens and weights
            let tokens = Array.map<PortfolioOpt.PortfolioAllocation, Text>(
                portfolio.allocations,
                func(a) { a.tokenId }
            );
            
            let weights = Array.map<PortfolioOpt.PortfolioAllocation, Float>(
                portfolio.allocations,
                func(a) { a.weight }
            );
            
            // Get risk metrics
            let riskMetrics = portfolioOptimizer.calculateRiskMetrics(portfolio);
            
            // Determine risk level
            let riskLevel = if (riskMetrics.volatility < 0.1) {
                #low
            } else if (riskMetrics.volatility < 0.2) {
                #moderate
            } else if (riskMetrics.volatility < 0.3) {
                #high
            } else {
                #extreme
            };
            
            // Determine diversification status
            let diversificationStatus = if (riskMetrics.diversificationScore < 0.3) {
                #poor
            } else if (riskMetrics.diversificationScore < 0.5) {
                #fair
            } else if (riskMetrics.diversificationScore < 0.7) {
                #good
            } else {
                #excellent
            };
            
            // Check if rebalancing is needed
            // Simplified logic: if any token is >5% away from target
            var rebalanceNeeded = false;
            
            // Generate alerts
            let alerts = Buffer.Buffer<PortfolioAlert>(5);
            
            // Check for high concentration
            let maxWeight = Array.foldLeft<Float, Float>(
                weights,
                0.0,
                func(acc, w) { Float.max(acc, w) }
            );
            
            if (maxWeight > 0.25) {
                // Over 25% in a single token
                let highConcentrationTokens = Buffer.Buffer<Text>(3);
                
                for (i in Iter.range(0, tokens.size() - 1)) {
                    if (weights[i] > 0.25) {
                        highConcentrationTokens.add(tokens[i]);
                    };
                };
                
                alerts.add({
                    alertType = #highConcentration;
                    severity = #warning;
                    message = "High concentration in " # Nat.toText(highConcentrationTokens.size()) # " tokens";
                    affectedTokens = Buffer.toArray(highConcentrationTokens);
                    timestamp = Time.now();
                });
                
                rebalanceNeeded := true;
            };
            
            // Check for low diversification
            if (riskMetrics.diversificationScore < 0.4) {
                alerts.add({
                    alertType = #lowDiversification;
                    severity = #warning;
                    message = "Low portfolio diversification score: " # Float.toText(riskMetrics.diversificationScore);
                    affectedTokens = [];
                    timestamp = Time.now();
                });
            };
            
            // Check for excessive risk
            if (riskMetrics.volatility > 0.3) {
                alerts.add({
                    alertType = #excessiveRisk;
                    severity = #critical;
                    message = "Portfolio volatility (" # Float.toText(riskMetrics.volatility) # ") exceeds recommended levels";
                    affectedTokens = [];
                    timestamp = Time.now();
                });
            };
            
            // Check for market regime change
            let currentRegime = marketRegimeDetector.getCurrentRegime();
            let significantChange = marketRegimeDetector.hasSignificantRegimeChange();
            
            if (significantChange) {
                alerts.add({
                    alertType = #marketRegimeChange;
                    severity = #critical;
                    message = "Market regime change detected. Consider portfolio adjustment.";
                    affectedTokens = [];
                    timestamp = Time.now();
                });
                
                rebalanceNeeded := true;
            };
            
            // Generate health score (0-100)
            // Weighted factors: risk (30%), diversification (30%), performance (20%), alerts (20%)
            let riskScore = Float.max(0.0, 100.0 * (1.0 - riskMetrics.volatility / 0.4));
            let diversificationScore = 100.0 * riskMetrics.diversificationScore;
            let performanceScore = Float.max(0.0, 50.0 + 100.0 * (riskMetrics.sharpeRatio / 3.0));
            let alertsPenalty = Float.fromInt(alerts.size()) * -5.0;
            
            let healthScore = Float.max(0.0, Float.min(100.0,
                0.3 * riskScore + 
                0.3 * diversificationScore + 
                0.2 * performanceScore + 
                0.2 * Float.max(0.0, 100.0 + alertsPenalty)
            ));
            
            // Generate recommendations
            let recommendations = Buffer.Buffer<Text>(5);
            
            if (rebalanceNeeded) {
                recommendations.add("Consider rebalancing your portfolio to improve diversification and risk metrics.");
            };
            
            if (riskMetrics.volatility > 0.25) {
                recommendations.add("Consider reducing allocation to high-volatility assets to improve risk profile.");
            };
            
            if (riskMetrics.diversificationScore < 0.5) {
                recommendations.add("Add more uncorrelated assets to improve diversification.");
            };
            
            if (significantChange) {
                switch (currentRegime) {
                    case (#bullish) {
                        recommendations.add("Market regime appears bullish. Consider increasing allocation to growth assets.");
                    };
                    case (#bearish) {
                        recommendations.add("Market regime appears bearish. Consider defensive positioning.");
                    };
                    case (#neutral) {
                        recommendations.add("Market regime is neutral. Maintain balanced allocation.");
                    };
                    case (#volatile) {
                        recommendations.add("Market volatility is high. Consider reducing position sizes and increasing cash reserves.");
                    };
                };
            };
            
            // Store and return health status
            let healthStatus: PortfolioHealthStatus = {
                healthScore = healthScore;
                riskLevel = riskLevel;
                diversificationStatus = diversificationStatus;
                rebalanceNeeded = rebalanceNeeded;
                alerts = Buffer.toArray(alerts);
                recommendations = Buffer.toArray(recommendations);
            };
            
            portfolioHealth.put(portfolio.id, healthStatus);
            return healthStatus;
        };

        // Get historical portfolio snapshots
        public func getPortfolioHistory(
            portfolioId: Text,
            maxEntries: ?Nat
        ) : [(Time.Time, Portfolio)] {
            switch (portfolioHistory.get(portfolioId)) {
                case (null) { []; };
                case (?history) {
                    switch (maxEntries) {
                        case (null) { history };
                        case (?max) {
                            if (history.size() <= max) {
                                history
                            } else {
                                // Return most recent entries
                                let startIdx = history.size() - max;
                                Array.tabulate<(Time.Time, Portfolio)>(
                                    max,
                                    func(i) { history[startIdx + i] }
                                )
                            }
                        };
                    }
                };
            }
        };

        // Get stored performance metrics
        public func getPerformanceMetrics(portfolioId: Text) : ?PortfolioPerformance {
            portfolioPerformance.get(portfolioId);
        };

        // Get stored health status
        public func getHealthStatus(portfolioId: Text) : ?PortfolioHealthStatus {
            portfolioHealth.get(portfolioId);
        };
    };
};
