/**
 * Portfolio Visualization Module
 * 
 * This module generates visualization data structures for portfolio composition,
 * efficient frontier, risk analysis, and performance metrics that can be
 * consumed by frontend visualization libraries.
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

import PortfolioOpt "portfolio_optimization";
import PortfolioAnalysis "portfolio_analysis";
import TokenViz "token_visualization";

module {
    type Portfolio = PortfolioOpt.Portfolio;
    type EfficientFrontierPoint = PortfolioOpt.EfficientFrontierPoint;
    type PortfolioPerformance = PortfolioAnalysis.PortfolioPerformance;
    
    // Color palette for visualizations
    private let colorPalette: [Text] = [
        "#4285F4", "#34A853", "#FBBC05", "#EA4335", 
        "#673AB7", "#3F51B5", "#2196F3", "#03A9F4", 
        "#00BCD4", "#009688", "#4CAF50", "#8BC34A", 
        "#CDDC39", "#FFEB3B", "#FFC107", "#FF9800", 
        "#FF5722", "#795548", "#9E9E9E", "#607D8B"
    ];
    
    // Visualization data types
    
    // Portfolio composition data for pie/donut charts
    public type PortfolioCompositionData = {
        labels: [Text]; // Token names or categories
        values: [Float]; // Allocation percentages
        colors: [Text]; // Colors for each segment
        dataType: {#byToken; #byChain; #byCategory; #byRiskLevel}; // Organization type
        totalValue: Float; // Total portfolio value
        currency: Text; // Currency (e.g., "USD")
    };
    
    // Efficient frontier visualization data
    public type EfficientFrontierData = {
        points: [(Float, Float)]; // (risk, return) pairs
        portfolioPoint: ?(Float, Float); // Current portfolio position
        optimalPoint: ?(Float, Float); // Optimal portfolio position
        sharpeRatioPoint: ?(Float, Float); // Maximum Sharpe ratio point
        minRiskPoint: ?(Float, Float); // Minimum risk point
        maxReturnPoint: ?(Float, Float); // Maximum return point
    };
    
    // Time series data for line charts
    public type TimeSeriesData = {
        labels: [Text]; // Time period labels
        series: [TimeSeries]; // Multiple time series
        xAxisTitle: Text; // X-axis title
        yAxisTitle: Text; // Y-axis title
    };
    
    // Single time series
    public type TimeSeries = {
        name: Text; // Series name
        values: [Float]; // Series values
        color: Text; // Line color
    };
    
    // Risk breakdown data
    public type RiskBreakdownData = {
        riskFactors: [RiskFactor]; // Risk factors
        totalRisk: Float; // Total portfolio risk
        riskUnit: Text; // Risk unit (e.g., "Volatility (%)")
    };
    
    // Risk factor
    public type RiskFactor = {
        name: Text; // Factor name
        contribution: Float; // Risk contribution
        percentage: Float; // Percentage of total risk
        color: Text; // Display color
    };
    
    // Performance attribution data
    public type PerformanceAttributionData = {
        factors: [PerformanceFactor]; // Performance factors
        totalReturn: Float; // Total return
        period: Text; // Time period
    };
    
    // Performance factor
    public type PerformanceFactor = {
        name: Text; // Factor name
        contribution: Float; // Return contribution
        percentage: Float; // Percentage of total return
        color: Text; // Display color
        isPositive: Bool; // Whether contribution is positive
    };

    // Main class for portfolio visualization
    public class PortfolioVisualization() {
        
        // Generate portfolio composition data for pie/donut charts
        public func generatePortfolioComposition(
            portfolio: Portfolio,
            dataType: {#byToken; #byChain; #byCategory; #byRiskLevel}
        ) : PortfolioCompositionData {
            
            // For simplification, we'll just use the allocations directly
            // In a real system, you would aggregate by chain, category, or risk level when needed
            
            let allocations = portfolio.allocations;
            
            // Extract labels and values
            let labels = Array.map<PortfolioOpt.PortfolioAllocation, Text>(
                allocations,
                func(a) {
                    switch(dataType) {
                        case (#byToken) { a.tokenId };
                        case (#byChain) { a.chain };
                        case (#byCategory) { "Category" }; // Placeholder, would need token metadata
                        case (#byRiskLevel) { "Risk Level" }; // Placeholder, would need risk classification
                    }
                }
            );
            
            let values = Array.map<PortfolioOpt.PortfolioAllocation, Float>(
                allocations,
                func(a) { a.weight * 100.0 } // Convert to percentage
            );
            
            // Assign colors from palette
            let colors = Array.tabulate<Text>(
                allocations.size(),
                func(i) { colorPalette[i % colorPalette.size()] }
            );
            
            // Create composition data
            let compositionData: PortfolioCompositionData = {
                labels = labels;
                values = values;
                colors = colors;
                dataType = dataType;
                totalValue = portfolio.totalValue;
                currency = "USD";
            };
            
            return compositionData;
        };
        
        // Generate efficient frontier visualization data
        public func generateEfficientFrontierVisualization(
            efficientFrontier: [EfficientFrontierPoint],
            currentPortfolio: ?{risk: Float; return: Float},
            optimalPortfolio: ?{risk: Float; return: Float}
        ) : EfficientFrontierData {
            
            // Extract risk/return points from efficient frontier
            let points = Array.map<EfficientFrontierPoint, (Float, Float)>(
                efficientFrontier,
                func(point) { (point.volatility, point.expectedReturn) }
            );
            
            // Find point with maximum Sharpe ratio
            var maxSharpeRatio: Float = -1000.0;
            var maxSharpeIdx: Nat = 0;
            
            for (i in Iter.range(0, efficientFrontier.size() - 1)) {
                let point = efficientFrontier[i];
                if (point.sharpeRatio > maxSharpeRatio) {
                    maxSharpeRatio := point.sharpeRatio;
                    maxSharpeIdx := i;
                };
            };
            
            let sharpeRatioPoint = if (efficientFrontier.size() > 0) {
                ?(efficientFrontier[maxSharpeIdx].volatility, efficientFrontier[maxSharpeIdx].expectedReturn)
            } else {
                null
            };
            
            // Find minimum risk point
            var minRisk: Float = 1000.0;
            var minRiskIdx: Nat = 0;
            
            for (i in Iter.range(0, efficientFrontier.size() - 1)) {
                let point = efficientFrontier[i];
                if (point.volatility < minRisk) {
                    minRisk := point.volatility;
                    minRiskIdx := i;
                };
            };
            
            let minRiskPoint = if (efficientFrontier.size() > 0) {
                ?(efficientFrontier[minRiskIdx].volatility, efficientFrontier[minRiskIdx].expectedReturn)
            } else {
                null
            };
            
            // Find maximum return point
            var maxReturn: Float = -1000.0;
            var maxReturnIdx: Nat = 0;
            
            for (i in Iter.range(0, efficientFrontier.size() - 1)) {
                let point = efficientFrontier[i];
                if (point.expectedReturn > maxReturn) {
                    maxReturn := point.expectedReturn;
                    maxReturnIdx := i;
                };
            };
            
            let maxReturnPoint = if (efficientFrontier.size() > 0) {
                ?(efficientFrontier[maxReturnIdx].volatility, efficientFrontier[maxReturnIdx].expectedReturn)
            } else {
                null
            };
            
            // Create efficient frontier data
            let frontierData: EfficientFrontierData = {
                points = points;
                portfolioPoint = switch (currentPortfolio) {
                    case (null) { null };
                    case (?portfolio) { ?(portfolio.risk, portfolio.return) };
                };
                optimalPoint = switch (optimalPortfolio) {
                    case (null) { null };
                    case (?portfolio) { ?(portfolio.risk, portfolio.return) };
                };
                sharpeRatioPoint = sharpeRatioPoint;
                minRiskPoint = minRiskPoint;
                maxReturnPoint = maxReturnPoint;
            };
            
            return frontierData;
        };
        
        // Generate performance time series visualization
        public func generatePerformanceTimeSeries(
            portfolioHistory: [(Time.Time, Portfolio)],
            benchmarkHistory: ?[(Time.Time, Float)],
            period: {#day; #week; #month; #year; #all}
        ) : TimeSeriesData {
            
            if (portfolioHistory.size() == 0) {
                return {
                    labels = [];
                    series = [];
                    xAxisTitle = "Time";
                    yAxisTitle = "Value";
                };
            };
            
            // Sort history by timestamp
            let sortedHistory = Array.sort<(Time.Time, Portfolio)>(
                portfolioHistory,
                func(a, b) {
                    if (a.0 < b.0) { #less }
                    else if (a.0 > b.0) { #greater }
                    else { #equal }
                }
            );
            
            // Filter history based on period
            let filteredHistory = switch (period) {
                case (#all) { sortedHistory };
                case (_) {
                    let currentTime = Time.now();
                    let periodNanos = switch (period) {
                        case (#day) { 24 * 3600 * 1_000_000_000 };
                        case (#week) { 7 * 24 * 3600 * 1_000_000_000 };
                        case (#month) { 30 * 24 * 3600 * 1_000_000_000 };
                        case (#year) { 365 * 24 * 3600 * 1_000_000_000 };
                        case (#all) { 0 }; // Never reached due to switch above
                    };
                    
                    Array.filter<(Time.Time, Portfolio)>(
                        sortedHistory,
                        func(entry) { entry.0 >= (currentTime - periodNanos) }
                    )
                };
            };
            
            if (filteredHistory.size() == 0) {
                return {
                    labels = [];
                    series = [];
                    xAxisTitle = "Time";
                    yAxisTitle = "Value";
                };
            };
            
            // Create time labels
            let timeLabels = Array.map<(Time.Time, Portfolio), Text>(
                filteredHistory,
                func(entry) {
                    formatTimestamp(entry.0, period)
                }
            );
            
            // Create portfolio value series
            let portfolioValues = Array.map<(Time.Time, Portfolio), Float>(
                filteredHistory,
                func(entry) { entry.1.totalValue }
            );
            
            let portfolioSeries: TimeSeries = {
                name = "Portfolio Value";
                values = portfolioValues;
                color = "#4285F4"; // Blue
            };
            
            // Create benchmark series if available
            let allSeries = switch (benchmarkHistory) {
                case (null) { [portfolioSeries] };
                case (?benchmark) {
                    // Filter and sort benchmark data
                    let filteredBenchmark = switch (period) {
                        case (#all) { benchmark };
                        case (_) {
                            let currentTime = Time.now();
                            let periodNanos = switch (period) {
                                case (#day) { 24 * 3600 * 1_000_000_000 };
                                case (#week) { 7 * 24 * 3600 * 1_000_000_000 };
                                case (#month) { 30 * 24 * 3600 * 1_000_000_000 };
                                case (#year) { 365 * 24 * 3600 * 1_000_000_000 };
                                case (#all) { 0 }; // Never reached due to switch above
                            };
                            
                            Array.filter<(Time.Time, Float)>(
                                benchmark,
                                func(entry) { entry.0 >= (currentTime - periodNanos) }
                            )
                        };
                    };
                    
                    let sortedBenchmark = Array.sort<(Time.Time, Float)>(
                        filteredBenchmark,
                        func(a, b) {
                            if (a.0 < b.0) { #less }
                            else if (a.0 > b.0) { #greater }
                            else { #equal }
                        }
                    );
                    
                    // Map benchmark values to the same time points as portfolio
                    // This is a simplified approach - a real implementation would interpolate
                    let benchmarkValues = Array.map<(Time.Time, Portfolio), Float>(
                        filteredHistory,
                        func(entry) {
                            findClosestBenchmarkValue(entry.0, sortedBenchmark)
                        }
                    );
                    
                    let benchmarkSeries: TimeSeries = {
                        name = "Benchmark";
                        values = benchmarkValues;
                        color = "#34A853"; // Green
                    };
                    
                    [portfolioSeries, benchmarkSeries]
                };
            };
            
            // Create time series data
            let timeSeriesData: TimeSeriesData = {
                labels = timeLabels;
                series = allSeries;
                xAxisTitle = "Time";
                yAxisTitle = "Value (USD)";
            };
            
            return timeSeriesData;
        };
        
        // Generate risk breakdown visualization data
        public func generateRiskBreakdown(
            portfolio: Portfolio,
            riskFactors: [(Text, Float)]
        ) : RiskBreakdownData {
            
            // Calculate total risk
            let totalRisk = Array.foldLeft<(Text, Float), Float>(
                riskFactors,
                0.0,
                func(acc, factor) { acc + factor.1 }
            );
            
            // Create risk factors with percentages
            let factors = Array.mapWithIndex<(Text, Float), RiskFactor>(
                riskFactors,
                func(i, factor) {
                    let percentage = if (totalRisk > 0.0) {
                        factor.1 / totalRisk * 100.0
                    } else {
                        0.0
                    };
                    
                    {
                        name = factor.0;
                        contribution = factor.1;
                        percentage = percentage;
                        color = colorPalette[i % colorPalette.size()];
                    }
                }
            );
            
            // Create risk breakdown data
            let riskData: RiskBreakdownData = {
                riskFactors = factors;
                totalRisk = totalRisk;
                riskUnit = "Volatility (%)";
            };
            
            return riskData;
        };
        
        // Generate performance attribution visualization data
        public func generatePerformanceAttribution(
            performance: PortfolioPerformance
        ) : PerformanceAttributionData {
            
            // Extract attribution factors
            let attributionFactors = performance.attributionAnalysis;
            
            // Calculate total return
            let totalReturn = performance.totalReturn;
            
            // Create performance factors
            let factors = Array.mapWithIndex<PortfolioAnalysis.AttributionFactor, PerformanceFactor>(
                attributionFactors,
                func(i, factor) {
                    let percentage = if (totalReturn != 0.0) {
                        factor.contribution / totalReturn * 100.0
                    } else {
                        0.0
                    };
                    
                    {
                        name = factor.factorName;
                        contribution = factor.contribution;
                        percentage = percentage;
                        color = colorPalette[i % colorPalette.size()];
                        isPositive = factor.contribution >= 0.0;
                    }
                }
            );
            
            // Create performance attribution data
            let attributionData: PerformanceAttributionData = {
                factors = factors;
                totalReturn = totalReturn;
                period = "YTD"; // Placeholder
            };
            
            return attributionData;
        };

        // Generate portfolio health visualization (radar chart data)
        public func generatePortfolioHealthRadar(
            healthStatus: PortfolioAnalysis.PortfolioHealthStatus,
            riskMetrics: PortfolioOpt.PortfolioRiskMetrics
        ) : TokenViz.RadarChartData {
            
            // Define metrics for radar chart
            let metrics = [
                "Health Score",
                "Diversification",
                "Risk-Adjusted Return",
                "Volatility Management",
                "Drawdown Protection"
            ];
            
            // Map health status to radar values (0-100)
            let healthScore = healthStatus.healthScore;
            
            let diversificationScore = switch (healthStatus.diversificationStatus) {
                case (#poor) { 25.0 };
                case (#fair) { 50.0 };
                case (#good) { 75.0 };
                case (#excellent) { 95.0 };
            };
            
            let riskAdjustedReturn = Float.max(0.0, Float.min(100.0, riskMetrics.sharpeRatio * 25.0));
            
            let volatilityManagement = Float.max(0.0, Float.min(100.0, 100.0 - riskMetrics.volatility * 200.0));
            
            let drawdownProtection = Float.max(0.0, Float.min(100.0, 100.0 - riskMetrics.maxDrawdown * 100.0));
            
            // Create radar chart data
            let radarData: TokenViz.RadarChartData = {
                metrics = metrics;
                values = [healthScore, diversificationScore, riskAdjustedReturn, volatilityManagement, drawdownProtection];
                maxValue = 100.0;
                fillColor = "rgba(66, 133, 244, 0.3)";
                strokeColor = "#4285F4";
            };
            
            return radarData;
        };

        // Helper function to format timestamps
        private func formatTimestamp(timestamp: Time.Time, period: {#day; #week; #month; #year; #all}) : Text {
            // In a real implementation, this would format the timestamp appropriately
            // based on the period (e.g., HH:MM for day, MM-DD for week/month, etc.)
            
            // For simplicity, just return a basic string representation
            let seconds = timestamp / 1_000_000_000;
            let minutes = seconds / 60;
            let hours = minutes / 60;
            let days = hours / 24;
            
            switch (period) {
                case (#day) {
                    Int.toText(hours % 24) # ":" # Int.toText((minutes % 60) / 10 * 10);
                };
                case (#week) {
                    "Day " # Int.toText(days % 7 + 1);
                };
                case (#month) {
                    "Day " # Int.toText(days % 30 + 1);
                };
                case (#year) {
                    "Month " # Int.toText(days / 30 % 12 + 1);
                };
                case (#all) {
                    "T+" # Int.toText(days);
                };
            }
        };

        // Helper function to find closest benchmark value to a timestamp
        private func findClosestBenchmarkValue(
            timestamp: Time.Time,
            benchmarkData: [(Time.Time, Float)]
        ) : Float {
            if (benchmarkData.size() == 0) {
                return 0.0;
            };
            
            var closestDiff: Int = 2_147_483_647; // Large positive number
            var closestValue: Float = benchmarkData[0].1;
            
            for (entry in benchmarkData.vals()) {
                let diff = Int.abs(entry.0 - timestamp);
                
                if (diff < closestDiff) {
                    closestDiff := diff;
                    closestValue := entry.1;
                };
            };
            
            return closestValue;
        };

        // Convert visualization data to JSON string for frontend consumption
        public func portfolioCompositionToJson(data: PortfolioCompositionData) : Text {
            // In a real implementation, this would use proper JSON encoding
            var json = "{";
            
            // Add labels
            json #= "\"labels\":[";
            for (i in Iter.range(0, data.labels.size() - 1)) {
                if (i > 0) { json #= "," };
                json #= "\"" # data.labels[i] # "\"";
            };
            json #= "],";
            
            // Add values
            json #= "\"values\":[";
            for (i in Iter.range(0, data.values.size() - 1)) {
                if (i > 0) { json #= "," };
                json #= Float.toText(data.values[i]);
            };
            json #= "],";
            
            // Add colors
            json #= "\"colors\":[";
            for (i in Iter.range(0, data.colors.size() - 1)) {
                if (i > 0) { json #= "," };
                json #= "\"" # data.colors[i] # "\"";
            };
            json #= "],";
            
            // Add data type
            json #= "\"dataType\":\"";
            switch (data.dataType) {
                case (#byToken) { json #= "byToken" };
                case (#byChain) { json #= "byChain" };
                case (#byCategory) { json #= "byCategory" };
                case (#byRiskLevel) { json #= "byRiskLevel" };
            };
            json #= "\",";
            
            // Add total value and currency
            json #= "\"totalValue\":" # Float.toText(data.totalValue) # ",";
            json #= "\"currency\":\"" # data.currency # "\"";
            
            json #= "}";
            return json;
        };

        // Convert efficient frontier data to JSON
        public func efficientFrontierToJson(data: EfficientFrontierData) : Text {
            // In a real implementation, this would use proper JSON encoding
            var json = "{";
            
            // Add points
            json #= "\"points\":[";
            for (i in Iter.range(0, data.points.size() - 1)) {
                let (risk, return) = data.points[i];
                if (i > 0) { json #= "," };
                json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
            };
            json #= "],";
            
            // Add portfolio point
            json #= "\"portfolioPoint\":";
            switch (data.portfolioPoint) {
                case (null) { json #= "null" };
                case (?(risk, return)) {
                    json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
                };
            };
            json #= ",";
            
            // Add optimal point
            json #= "\"optimalPoint\":";
            switch (data.optimalPoint) {
                case (null) { json #= "null" };
                case (?(risk, return)) {
                    json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
                };
            };
            json #= ",";
            
            // Add Sharpe ratio point
            json #= "\"sharpeRatioPoint\":";
            switch (data.sharpeRatioPoint) {
                case (null) { json #= "null" };
                case (?(risk, return)) {
                    json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
                };
            };
            json #= ",";
            
            // Add min risk point
            json #= "\"minRiskPoint\":";
            switch (data.minRiskPoint) {
                case (null) { json #= "null" };
                case (?(risk, return)) {
                    json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
                };
            };
            json #= ",";
            
            // Add max return point
            json #= "\"maxReturnPoint\":";
            switch (data.maxReturnPoint) {
                case (null) { json #= "null" };
                case (?(risk, return)) {
                    json #= "{\"risk\":" # Float.toText(risk) # ",\"return\":" # Float.toText(return) # "}";
                };
            };
            
            json #= "}";
            return json;
        };
    };
};
