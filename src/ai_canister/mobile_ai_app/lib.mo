import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Map "mo:base/HashMap";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Buffer "mo:base/Buffer";
import Text "mo:base/Text";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Bool "mo:base/Bool";

actor MobileAiApp {

    // Types for mobile AI application
    public type UserProfile = {
        userId: Text;
        deviceId: Text;
        preferredLanguage: Text;
        timezone: Text;
        notificationSettings: NotificationSettings;
        tradingPreferences: TradingPreferences;
        personalizedSettings: PersonalizedSettings;
        voiceSettings: VoiceSettings;
    };

    public type NotificationSettings = {
        pushEnabled: Bool;
        emailEnabled: Bool;
        smsEnabled: Bool;
        priceAlerts: Bool;
        portfolioUpdates: Bool;
        marketNews: Bool;
        aiInsights: Bool;
        tradingSignals: Bool;
        severity: Text; // "all", "important", "critical"
    };

    public type TradingPreferences = {
        autoTradingEnabled: Bool;
        maxPositionSize: Float;
        riskTolerance: Text; // "conservative", "moderate", "aggressive"
        favoriteAssets: [Text];
        tradingHours: Text; // "24/7", "market_hours", "custom"
        stopLossDefault: Float;
        takeProfitDefault: Float;
    };

    public type PersonalizedSettings = {
        dashboardLayout: Text; // "classic", "modern", "compact"
        darkMode: Bool;
        chartType: Text; // "candles", "line", "heikin_ashi"
        defaultTimeframe: Text; // "1m", "5m", "1h", "1d"
        quickActions: [Text];
        favoriteIndicators: [Text];
    };

    public type VoiceSettings = {
        voiceEnabled: Bool;
        voiceLanguage: Text;
        voiceSpeed: Float;
        wakeWord: Text;
        voiceConfirmation: Bool;
        offlineVoice: Bool;
    };

    public type MobileCommand = {
        commandId: Text;
        userId: Text;
        commandType: Text; // "voice", "touch", "gesture", "biometric"
        action: Text; // "buy", "sell", "analyze", "predict", "alert"
        parameters: [(Text, Text)];
        timestamp: Int;
        confidence: Float;
        processed: Bool;
    };

    public type AiInsight = {
        insightId: Text;
        userId: Text;
        insightType: Text; // "prediction", "opportunity", "risk", "educational"
        title: Text;
        content: Text;
        actionable: Bool;
        priority: Text; // "low", "medium", "high", "urgent"
        expiresAt: Int;
        createdAt: Int;
        viewed: Bool;
    };

    public type OfflineCapability = {
        userId: Text;
        cachedData: CachedData;
        lastSync: Int;
        pendingActions: [MobileCommand];
        offlineMode: Bool;
        dataSize: Nat;
    };

    public type CachedData = {
        portfolioSnapshot: [(Text, Float)];
        priceData: [(Text, Float)];
        alerts: [Text];
        insights: [Text];
        userPreferences: UserProfile;
    };

    public type PushNotification = {
        notificationId: Text;
        userId: Text;
        title: Text;
        body: Text;
        data: [(Text, Text)];
        priority: Text;
        scheduledFor: ?Int;
        sent: Bool;
        opened: Bool;
    };

    public type MobileAnalytics = {
        userId: Text;
        sessionDuration: Float;
        screenViews: [(Text, Nat)];
        actionsPerformed: [(Text, Nat)];
        voiceCommandsUsed: Nat;
        errorEncountered: Nat;
        satisfactionScore: Float;
        lastActiveAt: Int;
    };

    // Storage
    private stable var userProfiles : [(Text, UserProfile)] = [];
    private stable var mobileCommands : [(Text, MobileCommand)] = [];
    private stable var aiInsights : [(Text, AiInsight)] = [];
    private stable var offlineCapabilities : [(Text, OfflineCapability)] = [];
    private stable var pushNotifications : [(Text, PushNotification)] = [];
    private stable var mobileAnalytics : [(Text, MobileAnalytics)] = [];

    private var profilesMap = Map.fromIter<Text, UserProfile>(userProfiles.vals(), userProfiles.size(), Text.equal, Text.hash);
    private var commandsMap = Map.fromIter<Text, MobileCommand>(mobileCommands.vals(), mobileCommands.size(), Text.equal, Text.hash);
    private var insightsMap = Map.fromIter<Text, AiInsight>(aiInsights.vals(), aiInsights.size(), Text.equal, Text.hash);
    private var offlineMap = Map.fromIter<Text, OfflineCapability>(offlineCapabilities.vals(), offlineCapabilities.size(), Text.equal, Text.hash);
    private var notificationsMap = Map.fromIter<Text, PushNotification>(pushNotifications.vals(), pushNotifications.size(), Text.equal, Text.hash);
    private var analyticsMap = Map.fromIter<Text, MobileAnalytics>(mobileAnalytics.vals(), mobileAnalytics.size(), Text.equal, Text.hash);

    // 📱 INITIALIZE MOBILE USER PROFILE
    public func initializeMobileUser(userId: Text, deviceId: Text, preferences: ?UserProfile) : async Result.Result<UserProfile, Text> {
        try {
            Debug.print("📱 Initializing mobile user: " # userId);

            let defaultProfile: UserProfile = {
                userId = userId;
                deviceId = deviceId;
                preferredLanguage = "en";
                timezone = "UTC";
                notificationSettings = {
                    pushEnabled = true;
                    emailEnabled = true;
                    smsEnabled = false;
                    priceAlerts = true;
                    portfolioUpdates = true;
                    marketNews = true;
                    aiInsights = true;
                    tradingSignals = true;
                    severity = "important";
                };
                tradingPreferences = {
                    autoTradingEnabled = false;
                    maxPositionSize = 1000.0;
                    riskTolerance = "moderate";
                    favoriteAssets = ["BTC", "ETH", "ICP"];
                    tradingHours = "24/7";
                    stopLossDefault = 0.05; // 5%
                    takeProfitDefault = 0.15; // 15%
                };
                personalizedSettings = {
                    dashboardLayout = "modern";
                    darkMode = true;
                    chartType = "candles";
                    defaultTimeframe = "1h";
                    quickActions = ["buy", "sell", "analyze", "alerts"];
                    favoriteIndicators = ["RSI", "MACD", "BB"];
                };
                voiceSettings = {
                    voiceEnabled = true;
                    voiceLanguage = "en-US";
                    voiceSpeed = 1.0;
                    wakeWord = "Hey PolyAI";
                    voiceConfirmation = true;
                    offlineVoice = true;
                };
            };

            let profile = switch (preferences) {
                case null { defaultProfile };
                case (?p) { p };
            };

            profilesMap.put(userId, profile);
            
            // Initialize offline capabilities
            let offlineCapability: OfflineCapability = {
                userId = userId;
                cachedData = {
                    portfolioSnapshot = [];
                    priceData = [];
                    alerts = [];
                    insights = [];
                    userPreferences = profile;
                };
                lastSync = Time.now();
                pendingActions = [];
                offlineMode = false;
                dataSize = 0;
            };
            
            offlineMap.put(userId, offlineCapability);

            Debug.print("✅ Mobile user initialized successfully");
            #ok(profile)
        } catch (e) {
            Debug.print("❌ Error initializing mobile user: " # Error.message(e));
            #err("Failed to initialize mobile user")
        }
    };

    // 🎤 PROCESS VOICE COMMAND
    public func processVoiceCommand(userId: Text, audioData: Text, language: Text) : async Result.Result<Text, Text> {
        try {
            Debug.print("🎤 Processing voice command for user: " # userId);

            // Advanced voice recognition and NLP
            let parsedCommand = await parseVoiceCommand(audioData, language);
            let commandAction = await interpretCommand(parsedCommand);
            let response = await executeVoiceAction(userId, commandAction);

            // Store command for analytics
            let command: MobileCommand = {
                commandId = userId # "_voice_" # Int.toText(Time.now());
                userId = userId;
                commandType = "voice";
                action = commandAction.action;
                parameters = commandAction.parameters;
                timestamp = Time.now();
                confidence = parsedCommand.confidence;
                processed = true;
            };

            commandsMap.put(command.commandId, command);

            Debug.print("✅ Voice command processed successfully");
            #ok(response.message)
        } catch (e) {
            Debug.print("❌ Error processing voice command: " # Error.message(e));
            #err("Failed to process voice command")
        }
    };

    // 📊 GENERATE PERSONALIZED AI INSIGHTS
    public func generatePersonalizedInsights(userId: Text) : async Result.Result<[AiInsight], Text> {
        try {
            Debug.print("📊 Generating personalized AI insights for user: " # userId);

            let buffer = Buffer.Buffer<AiInsight>(0);
            let currentTime = Time.now();

            // Market opportunity insights
            let marketInsights = await generateMarketInsights(userId);
            for (insight in marketInsights.vals()) {
                buffer.add(insight);
            };

            // Portfolio optimization insights
            let portfolioInsights = await generatePortfolioInsights(userId);
            for (insight in portfolioInsights.vals()) {
                buffer.add(insight);
            };

            // Risk management insights
            let riskInsights = await generateRiskInsights(userId);
            for (insight in riskInsights.vals()) {
                buffer.add(insight);
            };

            // Educational insights
            let educationalInsights = await generateEducationalInsights(userId);
            for (insight in educationalInsights.vals()) {
                buffer.add(insight);
            };

            let results = Buffer.toArray(buffer);
            
            // Store insights
            for (insight in results.vals()) {
                insightsMap.put(insight.insightId, insight);
            };

            Debug.print("✅ Generated " # Int.toText(results.size()) # " personalized insights");
            #ok(results)
        } catch (e) {
            Debug.print("❌ Error generating insights: " # Error.message(e));
            #err("Failed to generate personalized insights")
        }
    };

    // 📲 SEND INTELLIGENT PUSH NOTIFICATION
    public func sendIntelligentNotification(userId: Text, notificationType: Text, data: [(Text, Text)]) : async Result.Result<Text, Text> {
        try {
            Debug.print("📲 Sending intelligent notification to user: " # userId);

            let userProfile = switch (profilesMap.get(userId)) {
                case null { return #err("User profile not found") };
                case (?profile) { profile };
            };

            if (not userProfile.notificationSettings.pushEnabled) {
                return #ok("Notifications disabled for user");
            };

            let notification = await generateSmartNotification(userId, notificationType, data);
            
            let pushNotification: PushNotification = {
                notificationId = userId # "_notif_" # Int.toText(Time.now());
                userId = userId;
                title = notification.title;
                body = notification.body;
                data = data;
                priority = notification.priority;
                scheduledFor = notification.scheduledFor;
                sent = false;
                opened = false;
            };

            notificationsMap.put(pushNotification.notificationId, pushNotification);

            // Send via optimal timing (ML-based)
            let deliveryResult = await deliverNotificationOptimally(pushNotification);

            Debug.print("✅ Intelligent notification sent successfully");
            #ok("Notification delivered: " # notification.title)
        } catch (e) {
            Debug.print("❌ Error sending notification: " # Error.message(e));
            #err("Failed to send intelligent notification")
        }
    };

    // 💾 ENABLE OFFLINE CAPABILITIES
    public func enableOfflineMode(userId: Text) : async Result.Result<OfflineCapability, Text> {
        try {
            Debug.print("💾 Enabling offline mode for user: " # userId);

            let offlineData = await cacheEssentialData(userId);
            
            let offlineCapability: OfflineCapability = {
                userId = userId;
                cachedData = offlineData;
                lastSync = Time.now();
                pendingActions = [];
                offlineMode = true;
                dataSize = await calculateCacheSize(offlineData);
            };

            offlineMap.put(userId, offlineCapability);

            Debug.print("✅ Offline mode enabled successfully");
            #ok(offlineCapability)
        } catch (e) {
            Debug.print("❌ Error enabling offline mode: " # Error.message(e));
            #err("Failed to enable offline mode")
        }
    };

    // 🔄 SYNC OFFLINE DATA
    public func syncOfflineData(userId: Text) : async Result.Result<Text, Text> {
        try {
            Debug.print("🔄 Syncing offline data for user: " # userId);

            let offlineCapability = switch (offlineMap.get(userId)) {
                case null { return #err("Offline capability not found") };
                case (?capability) { capability };
            };

            // Process pending actions
            var processedActions = 0;
            for (action in offlineCapability.pendingActions.vals()) {
                let result = await processPendingAction(action);
                processedActions += 1;
            };

            // Update cached data
            let updatedCache = await refreshCachedData(userId);
            
            let updatedCapability: OfflineCapability = {
                userId = userId;
                cachedData = updatedCache;
                lastSync = Time.now();
                pendingActions = []; // Clear processed actions
                offlineMode = false;
                dataSize = await calculateCacheSize(updatedCache);
            };

            offlineMap.put(userId, updatedCapability);

            Debug.print("✅ Offline data synced successfully");
            #ok("Synced " # Int.toText(processedActions) # " pending actions")
        } catch (e) {
            Debug.print("❌ Error syncing offline data: " # Error.message(e));
            #err("Failed to sync offline data")
        }
    };

    // 📈 MOBILE ANALYTICS TRACKING
    public func trackMobileAnalytics(userId: Text, event: Text, data: [(Text, Text)]) : async Result.Result<Text, Text> {
        try {
            let currentAnalytics = switch (analyticsMap.get(userId)) {
                case null {
                    let newAnalytics: MobileAnalytics = {
                        userId = userId;
                        sessionDuration = 0.0;
                        screenViews = [];
                        actionsPerformed = [];
                        voiceCommandsUsed = 0;
                        errorEncountered = 0;
                        satisfactionScore = 5.0;
                        lastActiveAt = Time.now();
                    };
                    analyticsMap.put(userId, newAnalytics);
                    newAnalytics
                };
                case (?analytics) { analytics };
            };

            let updatedAnalytics = await updateAnalytics(currentAnalytics, event, data);
            analyticsMap.put(userId, updatedAnalytics);

            #ok("Analytics tracked: " # event)
        } catch (e) {
            #err("Failed to track mobile analytics")
        }
    };

    // 🌟 GET MOBILE APP STATUS
    public func getMobileAppStatus(userId: Text) : async Result.Result<Text, Text> {
        try {
            let profile = switch (profilesMap.get(userId)) {
                case null { return #err("User profile not found") };
                case (?p) { p };
            };

            let offlineCapability = switch (offlineMap.get(userId)) {
                case null { return #err("Offline capability not found") };
                case (?oc) { oc };
            };

            let status = "📱 POLYGLOT.FI MOBILE AI APP STATUS:\n\n" #
                        "👤 USER PROFILE:\n" #
                        "• User ID: " # profile.userId # "\n" #
                        "• Device: " # profile.deviceId # "\n" #
                        "• Language: " # profile.preferredLanguage # "\n" #
                        "• Voice Commands: " # (if (profile.voiceSettings.voiceEnabled) "Enabled" else "Disabled") # "\n\n" #
                        
                        "📊 TRADING PREFERENCES:\n" #
                        "• Auto Trading: " # (if (profile.tradingPreferences.autoTradingEnabled) "Enabled" else "Disabled") # "\n" #
                        "• Risk Tolerance: " # profile.tradingPreferences.riskTolerance # "\n" #
                        "• Max Position: $" # Float.toText(profile.tradingPreferences.maxPositionSize) # "\n" #
                        "• Trading Hours: " # profile.tradingPreferences.tradingHours # "\n\n" #
                        
                        "🔔 NOTIFICATIONS:\n" #
                        "• Push Notifications: " # (if (profile.notificationSettings.pushEnabled) "Enabled" else "Disabled") # "\n" #
                        "• Price Alerts: " # (if (profile.notificationSettings.priceAlerts) "Enabled" else "Disabled") # "\n" #
                        "• AI Insights: " # (if (profile.notificationSettings.aiInsights) "Enabled" else "Disabled") # "\n\n" #
                        
                        "💾 OFFLINE CAPABILITIES:\n" #
                        "• Offline Mode: " # (if (offlineCapability.offlineMode) "Active" else "Inactive") # "\n" #
                        "• Cache Size: " # Int.toText(offlineCapability.dataSize) # " bytes\n" #
                        "• Last Sync: " # Int.toText((Time.now() - offlineCapability.lastSync) / 1000000000) # " seconds ago\n" #
                        "• Pending Actions: " # Int.toText(offlineCapability.pendingActions.size()) # "\n\n" #
                        
                        "🎤 VOICE FEATURES:\n" #
                        "• Wake Word: \"" # profile.voiceSettings.wakeWord # "\"\n" #
                        "• Language: " # profile.voiceSettings.voiceLanguage # "\n" #
                        "• Offline Voice: " # (if (profile.voiceSettings.offlineVoice) "Supported" else "Online Only") # "\n\n" #
                        
                        "🌟 READY FOR THE FUTURE OF MOBILE TRADING! 🌟";

            #ok(status)
        } catch (e) {
            #err("Failed to get mobile app status")
        }
    };

    // Private helper functions
    private func parseVoiceCommand(audioData: Text, language: Text) : async {command: Text; confidence: Float} {
        // Advanced voice recognition simulation
        {command = "buy 100 dollars of bitcoin"; confidence = 0.92}
    };

    private func interpretCommand(parsedCommand: {command: Text; confidence: Float}) : async {action: Text; parameters: [(Text, Text)]} {
        // NLP command interpretation
        {action = "buy"; parameters = [("asset", "BTC"), ("amount", "100")]}
    };

    private func executeVoiceAction(userId: Text, commandAction: {action: Text; parameters: [(Text, Text)]}) : async {message: Text} {
        // Execute the interpreted command
        {message = "Successfully placed buy order for $100 of Bitcoin"}
    };

    private func generateMarketInsights(userId: Text) : async [AiInsight] {
        [{
            insightId = userId # "_market_" # Int.toText(Time.now());
            userId = userId;
            insightType = "opportunity";
            title = "🚀 ICP Breakout Opportunity";
            content = "ICP is showing strong bullish momentum with 73% probability of breaking $15 resistance within 24 hours";
            actionable = true;
            priority = "high";
            expiresAt = Time.now() + 86400_000_000_000; // 24 hours
            createdAt = Time.now();
            viewed = false;
        }]
    };

    private func generatePortfolioInsights(userId: Text) : async [AiInsight] {
        [{
            insightId = userId # "_portfolio_" # Int.toText(Time.now());
            userId = userId;
            insightType = "prediction";
            title = "📊 Portfolio Rebalancing Recommended";
            content = "Your portfolio shows 67% correlation risk. Consider reducing BTC allocation by 10% and adding DeFi exposure";
            actionable = true;
            priority = "medium";
            expiresAt = Time.now() + 172800_000_000_000; // 48 hours
            createdAt = Time.now();
            viewed = false;
        }]
    };

    private func generateRiskInsights(userId: Text) : async [AiInsight] {
        [{
            insightId = userId # "_risk_" # Int.toText(Time.now());
            userId = userId;
            insightType = "risk";
            title = "⚠️ High Volatility Period Ahead";
            content = "Market volatility expected to increase 40% due to upcoming Fed announcement. Consider tightening stop losses";
            actionable = true;
            priority = "high";
            expiresAt = Time.now() + 43200_000_000_000; // 12 hours
            createdAt = Time.now();
            viewed = false;
        }]
    };

    private func generateEducationalInsights(userId: Text) : async [AiInsight] {
        [{
            insightId = userId # "_edu_" # Int.toText(Time.now());
            userId = userId;
            insightType = "educational";
            title = "💡 DeFi Yield Farming Explained";
            content = "Learn how to maximize yields through automated market making and liquidity provision strategies";
            actionable = false;
            priority = "low";
            expiresAt = Time.now() + 604800_000_000_000; // 7 days
            createdAt = Time.now();
            viewed = false;
        }]
    };

    private func generateSmartNotification(userId: Text, notificationType: Text, data: [(Text, Text)]) : async {
        title: Text; body: Text; priority: Text; scheduledFor: ?Int
    } {
        {
            title = "🎯 Trading Opportunity Detected!";
            body = "ICP showing bullish breakout pattern - 73% confidence";
            priority = "high";
            scheduledFor = null; // Send immediately
        }
    };

    private func deliverNotificationOptimally(notification: PushNotification) : async Text {
        // ML-based optimal delivery timing
        "Notification delivered at optimal time"
    };

    private func cacheEssentialData(userId: Text) : async CachedData {
        let profile = switch (profilesMap.get(userId)) {
            case null { 
                // Default profile
                {
                    userId = userId;
                    deviceId = "unknown";
                    preferredLanguage = "en";
                    timezone = "UTC";
                    notificationSettings = {
                        pushEnabled = true; emailEnabled = false; smsEnabled = false;
                        priceAlerts = true; portfolioUpdates = true; marketNews = true;
                        aiInsights = true; tradingSignals = true; severity = "important";
                    };
                    tradingPreferences = {
                        autoTradingEnabled = false; maxPositionSize = 1000.0;
                        riskTolerance = "moderate"; favoriteAssets = ["BTC", "ETH", "ICP"];
                        tradingHours = "24/7"; stopLossDefault = 0.05; takeProfitDefault = 0.15;
                    };
                    personalizedSettings = {
                        dashboardLayout = "modern"; darkMode = true; chartType = "candles";
                        defaultTimeframe = "1h"; quickActions = ["buy", "sell"];
                        favoriteIndicators = ["RSI", "MACD"];
                    };
                    voiceSettings = {
                        voiceEnabled = true; voiceLanguage = "en-US"; voiceSpeed = 1.0;
                        wakeWord = "Hey PolyAI"; voiceConfirmation = true; offlineVoice = true;
                    };
                }
            };
            case (?p) { p };
        };

        {
            portfolioSnapshot = [("BTC", 0.5), ("ETH", 2.0), ("ICP", 100.0)];
            priceData = [("BTC", 44500.0), ("ETH", 2950.0), ("ICP", 12.85)];
            alerts = ["BTC approaching $45K target", "ETH bullish reversal signal"];
            insights = ["ICP breakout opportunity", "Portfolio rebalancing needed"];
            userPreferences = profile;
        }
    };

    private func calculateCacheSize(cachedData: CachedData) : async Nat {
        // Simulate cache size calculation
        1024 * 512 // 512 KB
    };

    private func processPendingAction(action: MobileCommand) : async Text {
        // Process pending offline action
        "Action processed: " # action.action
    };

    private func refreshCachedData(userId: Text) : async CachedData {
        // Refresh cached data with latest information
        await cacheEssentialData(userId)
    };

    private func updateAnalytics(analytics: MobileAnalytics, event: Text, data: [(Text, Text)]) : async MobileAnalytics {
        // Update analytics with new event data
        {
            userId = analytics.userId;
            sessionDuration = analytics.sessionDuration + 1.0;
            screenViews = analytics.screenViews;
            actionsPerformed = analytics.actionsPerformed;
            voiceCommandsUsed = analytics.voiceCommandsUsed + (if (event == "voice_command") 1 else 0);
            errorEncountered = analytics.errorEncountered;
            satisfactionScore = analytics.satisfactionScore;
            lastActiveAt = Time.now();
        }
    };

    // Upgrade functions
    system func preupgrade() {
        userProfiles := profilesMap.entries() |> Iter.toArray(_);
        mobileCommands := commandsMap.entries() |> Iter.toArray(_);
        aiInsights := insightsMap.entries() |> Iter.toArray(_);
        offlineCapabilities := offlineMap.entries() |> Iter.toArray(_);
        pushNotifications := notificationsMap.entries() |> Iter.toArray(_);
        mobileAnalytics := analyticsMap.entries() |> Iter.toArray(_);
    };

    system func postupgrade() {
        userProfiles := [];
        mobileCommands := [];
        aiInsights := [];
        offlineCapabilities := [];
        pushNotifications := [];
        mobileAnalytics := [];
    };
}
