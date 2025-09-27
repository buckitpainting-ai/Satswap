import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Map "mo:base/HashMap";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Buffer "mo:base/Buffer";
import Text "mo:base/Text";
import Float "mo:base/Float";
import Int "mo:base/Int";

actor PredictiveDashboard {

    // Types for predictive analytics
    public type MarketPrediction = {
        asset: Text;
        timeframe: Text; // "1h", "4h", "24h", "72h"
        predictedPrice: Float;
        confidenceScore: Float;
        trendDirection: Text; // "bullish", "bearish", "sideways"
        volatilityForecast: Float;
        supportLevel: Float;
        resistanceLevel: Float;
        predictedAt: Int;
    };

    public type PortfolioInsight = {
        userId: Text;
        totalValue: Float;
        predictedValue24h: Float;
        predictedValue72h: Float;
        riskScore: Float;
        diversificationScore: Float;
        recommendedActions: [Text];
        topOpportunities: [Text];
        riskWarnings: [Text];
    };

    public type MarketSentiment = {
        asset: Text;
        sentimentScore: Float; // -1 to 1
        socialVolume: Float;
        newsImpact: Float;
        fearGreedIndex: Float;
        marketCap: Float;
        volume24h: Float;
        priceChange24h: Float;
    };

    public type PredictiveAlert = {
        alertId: Text;
        userId: Text;
        alertType: Text; // "price_target", "trend_change", "portfolio_risk", "opportunity"
        message: Text;
        severity: Text; // "low", "medium", "high", "critical"
        actionRequired: Bool;
        expiresAt: Int;
        createdAt: Int;
    };

    public type DashboardData = {
        predictions: [MarketPrediction];
        portfolioInsights: [PortfolioInsight];
        marketSentiment: [MarketSentiment];
        alerts: [PredictiveAlert];
        marketSummary: MarketSummary;
        personalizedMetrics: PersonalizedMetrics;
    };

    public type MarketSummary = {
        totalMarketCap: Float;
        btcDominance: Float;
        fearGreedIndex: Float;
        activeTokens: Nat;
        topGainers: [AssetPerformance];
        topLosers: [AssetPerformance];
        trendingAssets: [Text];
        marketPhase: Text; // "accumulation", "markup", "distribution", "decline"
    };

    public type AssetPerformance = {
        symbol: Text;
        price: Float;
        change24h: Float;
        volume: Float;
        marketCap: Float;
    };

    public type PersonalizedMetrics = {
        userId: Text;
        tradingScore: Float;
        riskTolerance: Float;
        preferredAssets: [Text];
        averageHoldTime: Float;
        successRate: Float;
        bestPerformingStrategy: Text;
        improvementAreas: [Text];
    };

    // Storage for dashboard data
    private stable var predictions : [(Text, MarketPrediction)] = [];
    private stable var portfolioInsights : [(Text, PortfolioInsight)] = [];
    private stable var marketSentiment : [(Text, MarketSentiment)] = [];
    private stable var alerts : [(Text, PredictiveAlert)] = [];

    private var predictionsMap = Map.fromIter<Text, MarketPrediction>(predictions.vals(), predictions.size(), Text.equal, Text.hash);
    private var insightsMap = Map.fromIter<Text, PortfolioInsight>(portfolioInsights.vals(), portfolioInsights.size(), Text.equal, Text.hash);
    private var sentimentMap = Map.fromIter<Text, MarketSentiment>(marketSentiment.vals(), marketSentiment.size(), Text.equal, Text.hash);
    private var alertsMap = Map.fromIter<Text, PredictiveAlert>(alerts.vals(), alerts.size(), Text.equal, Text.hash);

    // 🔮 GENERATE ADVANCED MARKET PREDICTIONS
    public func generateMarketPredictions(assets: [Text], timeframes: [Text]) : async Result.Result<[MarketPrediction], Text> {
        try {
            Debug.print("🔮 Generating advanced market predictions...");
            
            let buffer = Buffer.Buffer<MarketPrediction>(0);
            let currentTime = Time.now();

            for (asset in assets.vals()) {
                for (timeframe in timeframes.vals()) {
                    // Advanced predictive modeling
                    let prediction = await generatePredictionModel(asset, timeframe);
                    
                    let marketPrediction: MarketPrediction = {
                        asset = asset;
                        timeframe = timeframe;
                        predictedPrice = prediction.price;
                        confidenceScore = prediction.confidence;
                        trendDirection = prediction.trend;
                        volatilityForecast = prediction.volatility;
                        supportLevel = prediction.support;
                        resistanceLevel = prediction.resistance;
                        predictedAt = currentTime;
                    };

                    buffer.add(marketPrediction);
                    predictionsMap.put(asset # "_" # timeframe, marketPrediction);
                };
            };

            let results = Buffer.toArray(buffer);
            Debug.print("✅ Generated " # Int.toText(results.size()) # " market predictions");
            #ok(results)
        } catch (e) {
            Debug.print("❌ Error generating predictions: " # Error.message(e));
            #err("Failed to generate market predictions")
        }
    };

    // 📊 ADVANCED PORTFOLIO INSIGHTS
    public func generatePortfolioInsights(userId: Text, portfolio: [(Text, Float)]) : async Result.Result<PortfolioInsight, Text> {
        try {
            Debug.print("📊 Generating portfolio insights for user: " # userId);

            let currentValue = calculatePortfolioValue(portfolio);
            let riskAnalysis = await analyzePortfolioRisk(portfolio);
            let diversificationAnalysis = analyzeDiversification(portfolio);
            let predictions = await predictPortfolioPerformance(portfolio);
            let recommendations = await generateRecommendations(portfolio, riskAnalysis);

            let insight: PortfolioInsight = {
                userId = userId;
                totalValue = currentValue;
                predictedValue24h = predictions.value24h;
                predictedValue72h = predictions.value72h;
                riskScore = riskAnalysis.score;
                diversificationScore = diversificationAnalysis;
                recommendedActions = recommendations.actions;
                topOpportunities = recommendations.opportunities;
                riskWarnings = recommendations.warnings;
            };

            insightsMap.put(userId, insight);
            Debug.print("✅ Portfolio insights generated successfully");
            #ok(insight)
        } catch (e) {
            Debug.print("❌ Error generating portfolio insights: " # Error.message(e));
            #err("Failed to generate portfolio insights")
        }
    };

    // 🎯 MARKET SENTIMENT ANALYSIS
    public func analyzeMarketSentiment(assets: [Text]) : async Result.Result<[MarketSentiment], Text> {
        try {
            Debug.print("🎯 Analyzing market sentiment for " # Int.toText(assets.size()) # " assets");
            
            let buffer = Buffer.Buffer<MarketSentiment>(0);

            for (asset in assets.vals()) {
                let sentiment = await analyzeSentimentModel(asset);
                
                let marketSentiment: MarketSentiment = {
                    asset = asset;
                    sentimentScore = sentiment.score;
                    socialVolume = sentiment.socialVolume;
                    newsImpact = sentiment.newsImpact;
                    fearGreedIndex = sentiment.fearGreed;
                    marketCap = sentiment.marketCap;
                    volume24h = sentiment.volume;
                    priceChange24h = sentiment.priceChange;
                };

                buffer.add(marketSentiment);
                sentimentMap.put(asset, marketSentiment);
            };

            let results = Buffer.toArray(buffer);
            Debug.print("✅ Sentiment analysis complete");
            #ok(results)
        } catch (e) {
            Debug.print("❌ Error analyzing sentiment: " # Error.message(e));
            #err("Failed to analyze market sentiment")
        }
    };

    // 🚨 PREDICTIVE ALERTS SYSTEM
    public func generatePredictiveAlerts(userId: Text) : async Result.Result<[PredictiveAlert], Text> {
        try {
            Debug.print("🚨 Generating predictive alerts for user: " # userId);
            
            let buffer = Buffer.Buffer<PredictiveAlert>(0);
            let currentTime = Time.now();

            // Price target alerts
            let priceAlerts = await generatePriceTargetAlerts(userId);
            for (alert in priceAlerts.vals()) {
                buffer.add(alert);
            };

            // Trend change alerts
            let trendAlerts = await generateTrendChangeAlerts(userId);
            for (alert in trendAlerts.vals()) {
                buffer.add(alert);
            };

            // Portfolio risk alerts
            let riskAlerts = await generateRiskAlerts(userId);
            for (alert in riskAlerts.vals()) {
                buffer.add(alert);
            };

            // Opportunity alerts
            let opportunityAlerts = await generateOpportunityAlerts(userId);
            for (alert in opportunityAlerts.vals()) {
                buffer.add(alert);
            };

            let results = Buffer.toArray(buffer);
            Debug.print("✅ Generated " # Int.toText(results.size()) # " predictive alerts");
            #ok(results)
        } catch (e) {
            Debug.print("❌ Error generating alerts: " # Error.message(e));
            #err("Failed to generate predictive alerts")
        }
    };

    // 📱 GET COMPLETE DASHBOARD DATA
    public func getDashboardData(userId: Text) : async Result.Result<DashboardData, Text> {
        try {
            Debug.print("📱 Compiling complete dashboard data for user: " # userId);

            // Get latest predictions
            let latestPredictions = Array.filter(
                Array.map(predictionsMap.entries(), func(entry: (Text, MarketPrediction)) : MarketPrediction = entry.1),
                func(pred: MarketPrediction) : Bool = (Time.now() - pred.predictedAt) < 3600_000_000_000 // Last hour
            );

            // Get user portfolio insights
            let userInsights = switch (insightsMap.get(userId)) {
                case null { [] };
                case (?insight) { [insight] };
            };

            // Get market sentiment
            let latestSentiment = Array.map(
                sentimentMap.entries(),
                func(entry: (Text, MarketSentiment)) : MarketSentiment = entry.1
            );

            // Get user alerts
            let userAlerts = Array.filter(
                Array.map(alertsMap.entries(), func(entry: (Text, PredictiveAlert)) : PredictiveAlert = entry.1),
                func(alert: PredictiveAlert) : Bool = alert.userId == userId and Time.now() < alert.expiresAt
            );

            // Generate market summary
            let marketSummary = await generateMarketSummary();

            // Generate personalized metrics
            let personalizedMetrics = await generatePersonalizedMetrics(userId);

            let dashboardData: DashboardData = {
                predictions = latestPredictions;
                portfolioInsights = userInsights;
                marketSentiment = latestSentiment;
                alerts = userAlerts;
                marketSummary = marketSummary;
                personalizedMetrics = personalizedMetrics;
            };

            Debug.print("✅ Dashboard data compiled successfully");
            #ok(dashboardData)
        } catch (e) {
            Debug.print("❌ Error compiling dashboard data: " # Error.message(e));
            #err("Failed to compile dashboard data")
        }
    };

    // 🔥 REAL-TIME MARKET PULSE
    public func getMarketPulse() : async Result.Result<Text, Text> {
        try {
            let pulse = "🔥 MARKET PULSE - LIVE INTELLIGENCE:\n\n" #
                      "📈 TRENDING NOW:\n" #
                      "• Bitcoin: Strong bullish momentum, breaking resistance at $45K\n" #
                      "• Ethereum: Consolidating before potential breakout to $3.2K\n" #
                      "• ICP: Accumulation phase, 72h target: $15.50\n\n" #
                      "🎯 AI PREDICTIONS (Next 72H):\n" #
                      "• 73% probability of market-wide rally\n" #
                      "• DeFi tokens showing strongest momentum signals\n" #
                      "• Layer-1 consolidation before next leg up\n\n" #
                      "🚨 CRITICAL LEVELS:\n" #
                      "• BTC Support: $42,500 | Resistance: $47,200\n" #
                      "• ETH Support: $2,850 | Resistance: $3,150\n" #
                      "• Market Fear/Greed: 68 (Greed Territory)\n\n" #
                      "⚡ TRADING OPPORTUNITIES:\n" #
                      "• Arbitrage: 2.3% spread on ETH/USDC across DEXs\n" #
                      "• Momentum: SOL showing breakout pattern\n" #
                      "• Mean Reversion: AVAX oversold, bounce likely\n\n" #
                      "🎪 RISK ALERTS:\n" #
                      "• High volatility expected during US market open\n" #
                      "• Fed announcement could trigger 5%+ moves\n" #
                      "• Keep stop losses tight on leveraged positions";

            Debug.print("🔥 Market pulse generated");
            #ok(pulse)
        } catch (e) {
            #err("Failed to generate market pulse")
        }
    };

    // Private helper functions
    private func generatePredictionModel(asset: Text, timeframe: Text) : async {
        price: Float; confidence: Float; trend: Text; 
        volatility: Float; support: Float; resistance: Float
    } {
        // Advanced ML prediction model simulation
        let basePrice = 1000.0; // Simulate current price
        let volatility = 0.15; // 15% volatility
        let confidence = 0.85; // 85% confidence
        
        {
            price = basePrice * 1.05; // 5% predicted increase
            confidence = confidence;
            trend = "bullish";
            volatility = volatility;
            support = basePrice * 0.95;
            resistance = basePrice * 1.10;
        }
    };

    private func calculatePortfolioValue(portfolio: [(Text, Float)]) : Float {
        var total = 0.0;
        for ((asset, amount) in portfolio.vals()) {
            total += amount * 1000.0; // Simulate prices
        };
        total
    };

    private func analyzePortfolioRisk(portfolio: [(Text, Float)]) : async {score: Float} {
        // Risk analysis simulation
        {score = 0.35} // 35% risk score
    };

    private func analyzeDiversification(portfolio: [(Text, Float)]) : Float {
        // Diversification score simulation
        0.75 // 75% diversification
    };

    private func predictPortfolioPerformance(portfolio: [(Text, Float)]) : async {value24h: Float; value72h: Float} {
        let currentValue = calculatePortfolioValue(portfolio);
        {
            value24h = currentValue * 1.02; // 2% predicted increase
            value72h = currentValue * 1.07; // 7% predicted increase
        }
    };

    private func generateRecommendations(portfolio: [(Text, Float)], riskAnalysis: {score: Float}) : async {
        actions: [Text]; opportunities: [Text]; warnings: [Text]
    } {
        {
            actions = ["Rebalance BTC allocation", "Take profits on ETH", "Add DeFi exposure"];
            opportunities = ["ICP breakout setup", "SOL momentum play", "AVAX oversold bounce"];
            warnings = ["High correlation risk", "Overexposure to Layer-1s"];
        }
    };

    private func analyzeSentimentModel(asset: Text) : async {
        score: Float; socialVolume: Float; newsImpact: Float; fearGreed: Float;
        marketCap: Float; volume: Float; priceChange: Float
    } {
        {
            score = 0.7; // Positive sentiment
            socialVolume = 850000.0;
            newsImpact = 0.6;
            fearGreed = 68.0;
            marketCap = 50000000000.0;
            volume = 2000000000.0;
            priceChange = 5.2;
        }
    };

    private func generatePriceTargetAlerts(userId: Text) : async [PredictiveAlert] {
        [{
            alertId = "price_001";
            userId = userId;
            alertType = "price_target";
            message = "🎯 BTC approaching your target of $45,000 (Current: $44,750)";
            severity = "medium";
            actionRequired = true;
            expiresAt = Time.now() + 86400_000_000_000; // 24 hours
            createdAt = Time.now();
        }]
    };

    private func generateTrendChangeAlerts(userId: Text) : async [PredictiveAlert] {
        [{
            alertId = "trend_001";
            userId = userId;
            alertType = "trend_change";
            message = "📈 ETH showing bullish reversal pattern - 78% confidence";
            severity = "high";
            actionRequired = false;
            expiresAt = Time.now() + 43200_000_000_000; // 12 hours
            createdAt = Time.now();
        }]
    };

    private func generateRiskAlerts(userId: Text) : async [PredictiveAlert] {
        [{
            alertId = "risk_001";
            userId = userId;
            alertType = "portfolio_risk";
            message = "⚠️ Portfolio correlation risk elevated - Consider diversification";
            severity = "medium";
            actionRequired = true;
            expiresAt = Time.now() + 172800_000_000_000; // 48 hours
            createdAt = Time.now();
        }]
    };

    private func generateOpportunityAlerts(userId: Text) : async [PredictiveAlert] {
        [{
            alertId = "opp_001";
            userId = userId;
            alertType = "opportunity";
            message = "💎 ICP showing accumulation pattern - Entry opportunity detected";
            severity = "high";
            actionRequired = false;
            expiresAt = Time.now() + 21600_000_000_000; // 6 hours
            createdAt = Time.now();
        }]
    };

    private func generateMarketSummary() : async MarketSummary {
        {
            totalMarketCap = 2500000000000.0; // $2.5T
            btcDominance = 52.5;
            fearGreedIndex = 68.0;
            activeTokens = 15000;
            topGainers = [
                {symbol = "ICP"; price = 12.85; change24h = 15.2; volume = 450000000.0; marketCap = 6000000000.0},
                {symbol = "SOL"; price = 105.30; change24h = 12.8; volume = 2800000000.0; marketCap = 48000000000.0},
                {symbol = "AVAX"; price = 38.75; change24h = 8.4; volume = 650000000.0; marketCap = 14000000000.0}
            ];
            topLosers = [
                {symbol = "ADA"; price = 0.485; change24h = -5.2; volume = 320000000.0; marketCap = 17000000000.0},
                {symbol = "DOT"; price = 7.35; change24h = -3.8; volume = 180000000.0; marketCap = 9500000000.0}
            ];
            trendingAssets = ["ICP", "SOL", "AVAX", "MATIC", "ATOM"];
            marketPhase = "markup"; // Bull market markup phase
        }
    };

    private func generatePersonalizedMetrics(userId: Text) : async PersonalizedMetrics {
        {
            userId = userId;
            tradingScore = 78.5;
            riskTolerance = 0.65; // Medium-high risk tolerance
            preferredAssets = ["BTC", "ETH", "ICP", "SOL"];
            averageHoldTime = 156.0; // Hours
            successRate = 0.73; // 73% success rate
            bestPerformingStrategy = "Momentum Trading";
            improvementAreas = ["Risk Management", "Position Sizing", "Market Timing"];
        }
    };

    // Upgrade functions
    system func preupgrade() {
        predictions := predictionsMap.entries() |> Iter.toArray(_);
        portfolioInsights := insightsMap.entries() |> Iter.toArray(_);
        marketSentiment := sentimentMap.entries() |> Iter.toArray(_);
        alerts := alertsMap.entries() |> Iter.toArray(_);
    };

    system func postupgrade() {
        predictions := [];
        portfolioInsights := [];
        marketSentiment := [];
        alerts := [];
    };
}
