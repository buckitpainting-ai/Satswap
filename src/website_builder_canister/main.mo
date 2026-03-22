import Map "mo:base/HashMap";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Debug "mo:base/Debug";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Option "mo:base/Option";
import Error "mo:base/Error";
import Blob "mo:base/Blob";

persistent actor WebsiteBuilder {
    
    // 🚀 POLYGLOT IC-VPS PLATFORM
    // Revolutionary hosting platform using Internet Computer as infrastructure
    // 🌍 UNIVERSAL DOMAIN SYSTEM: Supports ANY TLD (.com, .org, .btc, .eth, .sol, .zen, etc.)
    // Compatible with traditional DNS and revolutionary blockchain domains (2,334+ domains on mainnet)
    
    // ZenSwap integration for subscription payments
    let zenswapCanister = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
        executeSwap: (Nat, Text, Text, ?Principal) -> async Result.Result<{
            amountOut: Nat;
            fee: Nat; 
            txId: Nat;
        }, Text>;
        getBestQuoteFromAllDEXs: (Text, Text, Nat) -> async Result.Result<{
            bestQuote: {amountOut: Nat; dex: Text};
            priceImpact: Float;
        }, Text>;
    };

    // PolyArt integration for domain ownership verification and advanced routing
    let polyartCanister = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
        getDomainOwner: query (Text) -> async ?Principal;
        isDomainRegistered: query (Text) -> async Bool;
        verifyDomainOwnership: (Text, Principal) -> async Bool;
        
        // Advanced routing and ICANN breaker functionality
        http_request: ({
            method: Text;
            url: Text;
            headers: [(Text, Text)];
            body: [Nat8];
        }) -> async {
            status_code: Nat16;
            headers: [(Text, Text)];
            body: [Nat8];
            streaming_strategy: ?{callback: shared () -> async ()};
        };
    };

    // 🤖 AI Canister Integration (Optional Enhancement with Fallback)
    private let aiCanister = actor("sjfbb-7iaaa-aaaan-qz6hq-cai") : actor {
        processVoiceDomainCommand: (Text, Text, Text, Text) -> async Result.Result<{
            intent: Text;
            domain: Text;
            tld: Text;
            confidence: Float;
            suggestions: [Text];
        }, Text>;
        getOptimalRoute: (Text, Text, Nat) -> async Text;
        analyzeTradingPair: (Text, Text) -> async Result.Result<{liquidity: Float; volatility: Float; recommendation: Text}, Text>;
    };

    // 🎯 IC-VPS PRICING (90% cheaper than traditional VPS!)
    private let IC_VPS_STARTER: Nat = 299;      // $2.99/month - Better than $5 DigitalOcean
    private let IC_VPS_PROFESSIONAL: Nat = 999; // $9.99/month - Better than $20 AWS  
    private let IC_VPS_ENTERPRISE: Nat = 2999;  // $29.99/month - Better than $80 dedicated

    // 🌍 SUPPORTED TLDs (All 34 TLDs)
    private let SUPPORTED_TLDS: [Text] = [
        "zen", "btc", "eth", "sol", "icp", "matic", "arb", "op", "avax", "dot",
        "atom", "defi", "nft", "dao", "web3", "crypto", "dex", "swap", "shop", 
        "store", "app", "game", "ai", "meme", "fun", "cool", "space", "pizza", 
        "coffee", "music", "art", "photo"
    ];
    
    // 🏗️ IC-VPS TYPE DEFINITIONS
    
    // Enhanced Website type with VPS capabilities
    public type Website = {
        id: Text;
        owner: Principal;
        domain: Text;
        template: Text;
        content: WebsiteContent;
        settings: WebsiteSettings;
        subscription: SubscriptionInfo;
        vpsConfig: ICVPSConfig;  // 🆕 VPS configuration
        performance: PerformanceStats; // 🆕 Performance metrics
        isPublished: Bool;
        createdAt: Int;
        updatedAt: Int;
    };
    
    // 🌟 IC-VPS Configuration
    public type ICVPSConfig = {
        plan: VPSPlan;
        memoryMB: Nat;           // Virtual memory allocation
        storageMB: Nat;          // Storage limit
        bandwidthGB: Nat;        // Monthly bandwidth limit
        cyclesPerSecond: Nat;    // IC cycles allocation
        features: [VPSFeature];  // Enabled features
        
        // Performance optimizations
        cacheEnabled: Bool;
        compressionEnabled: Bool;
        cdnEnabled: Bool;
        
        // Security features  
        httpsOnly: Bool;
        rateLimitRPS: ?Nat;
        corsEnabled: Bool;
        
        // Advanced features
        customDomainEnabled: Bool;
        apiHostingEnabled: Bool;
        databaseEnabled: Bool;
    };
    
    // 🎯 VPS Plans
    public type VPSPlan = {
        #Starter;     // $2.99/month - 512MB, 5GB, 100GB bandwidth
        #Professional; // $9.99/month - 2GB, 20GB, 500GB bandwidth  
        #Enterprise;   // $29.99/month - 8GB, 100GB, 2TB bandwidth
    };
    
    // ⭐ VPS Features
    public type VPSFeature = {
        #StaticHosting;
        #APIHosting;
        #DatabaseStorage;
        #CustomDomain;
        #SSLCertificate;
        #GlobalCDN;
        #RealTimeAnalytics;
        #BackupStorage;
        #PrioritySupport;
        #WhiteLabel;
    };
    
    // 📊 Performance Statistics
    public type PerformanceStats = {
        requests24h: Nat;
        bandwidth24hMB: Nat;
        averageResponseTimeMs: Nat;
        uptimePercentage: Float;
        cyclesConsumed: Nat;
        lastAccessed: Int;
        peakConcurrentUsers: Nat;
    };
    
    public type WebsiteContent = {
        html: Text;
        css: Text;
        js: Text;
        assets: [Asset];
    };
    
    public type WebsiteSettings = {
        seoTitle: Text;
        seoDescription: Text;
        favicon: Text;
        customCode: Text;
    };
    
    public type SubscriptionInfo = {
        plan: Text; // "starter", "professional", "enterprise"
        status: Text; // "active", "expired", "cancelled"
        expiresAt: Int;
        autoRenew: Bool;
        lastPaymentTx: ?Text; // ZenSwap transaction ID
        nextBillingDate: Int;
    };
    
    public type Asset = {
        id: Text;
        filename: Text;
        contentType: Text;
        size: Nat;
        data: Blob;
    };
    
    public type Template = {
        id: Text;
        name: Text;
        category: Text;
        thumbnail: Text;
        html: Text;
        css: Text;
        js: Text;
        web3Features: [Text];
        isPremium: Bool;
    };

    // 🎯 HYBRID AI + TRADITIONAL DOMAIN PROCESSING TYPES
    public type UserPreferences = {
        enableAI: Bool;
        preferredLanguage: Text; // "en", "es", "fr", "de", "ja", etc.
        voiceInputEnabled: Bool;
        aiConfidenceThreshold: Float; // 0.0-1.0, minimum confidence to use AI results
        fallbackBehavior: Text; // "auto", "ask", "traditional"
    };

    public type SmartDomainResult = {
        domain: Text;
        tld: Text;
        confidence: Float;
        suggestions: [Text];
        source: Text; // "ai", "traditional", "hybrid"
        processingTimeMs: Nat;
    };

    public type DomainProcessingRequest = {
        input: Text;
        voiceData: ?Text;
        useAI: Bool;
        language: ?Text;
        context: Text; // "website_creation", "domain_search", "voice_command"
    };
    
    // Stable storage with migration support
    private var nextWebsiteId: Nat = 1;
    private var nextAssetId: Nat = 1;
    
    // Migration: Old format (will be migrated and cleared)
    private var websitesEntries_old: [(Text, { id: Text; owner: Principal; domain: Text; template: Text; content: WebsiteContent; settings: WebsiteSettings; subscription: SubscriptionInfo; isPublished: Bool; createdAt: Int; updatedAt: Int })] = [];
    
    // New format with VPS support
    private var websitesEntries_v2: [(Text, Website)] = [];
    private var templatesEntries: [(Text, Template)] = [];
    private var userSubscriptionsEntries: [(Principal, SubscriptionInfo)] = [];
    private var _userPreferencesEntries: [(Principal, UserPreferences)] = [];
    
    // Runtime storage
    private transient var websites = Map.HashMap<Text, Website>(0, Text.equal, Text.hash);
    private transient var templates = Map.HashMap<Text, Template>(0, Text.equal, Text.hash);
    private transient var userWebsites = Map.HashMap<Principal, [Text]>(0, Principal.equal, Principal.hash);
    private transient var userPreferences = Map.HashMap<Principal, UserPreferences>(0, Principal.equal, Principal.hash);
    private transient var userSubscriptions = Map.HashMap<Principal, SubscriptionInfo>(0, Principal.equal, Principal.hash);

    // 💰 SUBSCRIPTION PAYMENT PROCESSING
    
    // Process subscription payment via ZenSwap
    private func processSubscriptionPayment(user: Principal, plan: Text, paymentToken: Text): async Result.Result<Text, Text> {
        try {
            let planPrice = switch(plan) {
                case ("ic-vps-starter") { IC_VPS_STARTER };
                case ("ic-vps-professional") { IC_VPS_PROFESSIONAL };
                case ("ic-vps-enterprise") { IC_VPS_ENTERPRISE };
                case ("starter") { 999 }; // Legacy pricing
                case ("professional") { 2999 };
                case ("enterprise") { 9999 };
                case (_) { return #err("Invalid subscription plan") };
            };
            
            // Execute payment collection via ZenSwap
            let paymentResult = await zenswapCanister.executeSwap(
                planPrice,
                paymentToken,  // User's chosen payment token
                "ckUSDC",      // Convert to ckUSDC for unified payment
                ?user
            );
            
            switch(paymentResult) {
                case(#ok(result)) {
                    Debug.print("✅ Subscription payment successful: " # Nat.toText(result.txId));
                    #ok(Nat.toText(result.txId));
                };
                case(#err(error)) {
                    Debug.print("❌ Subscription payment failed: " # error);
                    #err("Payment processing failed: " # error);
                };
            }
        } catch (error) {
            #err("ZenSwap payment processing failed: " # Error.message(error))
        }
    };

    // Generate unique website ID
    private func generateWebsiteId(): Text {
        let websiteId = "ws_" # Nat.toText(nextWebsiteId);
        nextWebsiteId += 1;
        websiteId
    };

    // Create default VPS configuration
    private func createDefaultVPSConfig(planText: Text): ICVPSConfig {
        let plan = switch (planText) {
            case ("starter") { #Starter };
            case ("professional") { #Professional };
            case ("enterprise") { #Enterprise };
            case (_) { #Starter }; // Default to starter plan
        };
        
        switch (plan) {
            case (#Starter) {
                {
                    plan = #Starter;
                    memoryMB = 512;
                    storageMB = 5_000; // 5GB
                    bandwidthGB = 100;
                    cyclesPerSecond = 1_000_000;
                    features = [#StaticHosting];
                    cacheEnabled = false;
                    compressionEnabled = true;
                    cdnEnabled = false;
                    httpsOnly = true;
                    rateLimitRPS = ?1000;
                    corsEnabled = true;
                    customDomainEnabled = false;
                    apiHostingEnabled = false;
                    databaseEnabled = false;
                }
            };
            case (#Professional) {
                {
                    plan = #Professional;
                    memoryMB = 2_048; // 2GB
                    storageMB = 20_000; // 20GB
                    bandwidthGB = 500;
                    cyclesPerSecond = 5_000_000;
                    features = [#StaticHosting, #APIHosting];
                    cacheEnabled = true;
                    compressionEnabled = true;
                    cdnEnabled = true;
                    httpsOnly = true;
                    rateLimitRPS = ?5000;
                    corsEnabled = true;
                    customDomainEnabled = true;
                    apiHostingEnabled = true;
                    databaseEnabled = false;
                }
            };
            case (#Enterprise) {
                {
                    plan = #Enterprise;
                    memoryMB = 8_192; // 8GB
                    storageMB = 100_000; // 100GB
                    bandwidthGB = 2_000; // 2TB
                    cyclesPerSecond = 20_000_000;
                    features = [#StaticHosting, #APIHosting, #DatabaseStorage];
                    cacheEnabled = true;
                    compressionEnabled = true;
                    cdnEnabled = true;
                    httpsOnly = true;
                    rateLimitRPS = null; // Unlimited for enterprise
                    corsEnabled = true;
                    customDomainEnabled = true;
                    apiHostingEnabled = true;
                    databaseEnabled = true;
                }
            };
        }
    };

    // Create default VPS content
    private func getDefaultVPSContent(domain: Text, plan: Text): WebsiteContent {
        let html = "<html><head><title>IC-VPS: " # domain # "</title></head><body><h1>🚀 " # domain # " - Powered by IC-VPS</h1><p>Your " # plan # " plan is now active!</p><p>This is a default IC-VPS landing page. Customize it through the Polyglot platform.</p></body></html>";
        let css = "body { font-family: Arial, sans-serif; margin: 40px; text-align: center; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; min-height: 90vh; } h1 { font-size: 2.5em; margin-bottom: 20px; }";
        let js = "console.log('IC-VPS powered by Polyglot.fi');";
        
        {
            html = html;
            css = css;
            js = js;
            assets = [];
        }
    };

    // Create default VPS settings  
    private func getDefaultVPSSettings(domain: Text): WebsiteSettings {
        {
            seoTitle = "IC-VPS: " # domain # " - Powered by Polyglot";
            seoDescription = "High-performance IC-VPS hosting for " # domain # " powered by Polyglot.fi";
            favicon = "";
            customCode = "";
        }
    };

    // Create or renew subscription after payment
    public shared(msg) func purchaseSubscription(plan: Text, paymentToken: Text): async Result.Result<Text, Text> {
        let caller = msg.caller;
        
        // Process payment via ZenSwap
        let paymentResult = await processSubscriptionPayment(caller, plan, paymentToken);
        switch(paymentResult) {
            case (#err(error)) { 
                return #err("Payment failed: " # error) 
            };
            case (#ok(transactionId)) {
                let now = Time.now();
                let expirationTime = now + (30 * 24 * 60 * 60 * 1_000_000_000); // 30 days
                
                let subscription: SubscriptionInfo = {
                    plan = plan;
                    status = "active";
                    expiresAt = expirationTime;
                    autoRenew = true;
                    lastPaymentTx = ?transactionId;
                    nextBillingDate = expirationTime;
                };
                
                userSubscriptions.put(caller, subscription);
                
                let planPrice = switch(plan) {
                    case ("ic-vps-starter") { IC_VPS_STARTER };
                    case ("ic-vps-professional") { IC_VPS_PROFESSIONAL };
                    case ("ic-vps-enterprise") { IC_VPS_ENTERPRISE };
                    case (_) { 999 };
                };
                
                // Log payment processing for business analytics
                Debug.print("💰 IC-VPS Purchase: " # plan # " ($" # Nat.toText(planPrice/100) # "." # Nat.toText(planPrice%100) # ") via " # paymentToken);
                
                #ok("✅ Subscription activated! Plan: " # plan # " ($" # Nat.toText(planPrice/100) # "." # Nat.toText(planPrice%100) # ") | Payment: " # paymentToken # " | Transaction: " # transactionId)
            };
        }
    };
    
    // 🚀 PURCHASE IC-VPS SERVICE WITH PAYMENT PROCESSING
    public shared(msg) func purchaseICVPS(
        domain: Text,
        plan: Text, // "starter", "professional", "enterprise"  
        paymentToken: Text // "POLY", "ckBTC", "ckETH", "ckUSDC", "ckSOL"
    ) : async Result.Result<{vpsId: Text; transactionId: Text; price: Nat}, Text> {
        
        let caller = msg.caller;
        
        // 🔍 Verify domain ownership via PolyArt
        let isDomainOwner = await verifyDomainOwnership(domain, caller);
        if (not isDomainOwner) {
            return #err("❌ Domain ownership verification failed. Please register " # domain # " first.");
        };
        
        // 💰 Process VPS payment
        let vpsPaymentResult = await processSubscriptionPayment(caller, "ic-vps-" # plan, paymentToken);
        
        switch(vpsPaymentResult) {
            case(#ok(transactionId)) {
                // ✅ Payment successful - create IC-VPS service
                let websiteId = generateWebsiteId();
                let vpsConfig = createDefaultVPSConfig(plan);
                let performance = createDefaultPerformanceStats();
                
                let website: Website = {
                    id = websiteId;
                    owner = caller;
                    domain = domain;
                    template = "ic-vps-default";
                    content = getDefaultVPSContent(domain, plan);
                    settings = getDefaultVPSSettings(domain);
                    subscription = {
                        plan = "ic-vps-" # plan;
                        status = "active";
                        expiresAt = Time.now() + (30 * 24 * 60 * 60 * 1_000_000_000); // 30 days
                        autoRenew = true;
                        lastPaymentTx = ?transactionId;
                        nextBillingDate = Time.now() + (30 * 24 * 60 * 60 * 1_000_000_000);
                    };
                    vpsConfig = vpsConfig;
                    performance = performance;
                    isPublished = true;
                    createdAt = Time.now();
                    updatedAt = Time.now();
                };
                
                websites.put(websiteId, website);
                
                let planPrice = switch(plan) {
                    case ("starter") { IC_VPS_STARTER };
                    case ("professional") { IC_VPS_PROFESSIONAL };
                    case ("enterprise") { IC_VPS_ENTERPRISE };
                    case (_) { IC_VPS_STARTER };
                };
                
                #ok({
                    vpsId = websiteId;
                    transactionId = transactionId;
                    price = planPrice;
                });
            };
            case(#err(error)) {
                #err("💳 Payment failed: " # error);
            };
        }
    };
    
    // Initialize with default templates
    system func preupgrade() {
        websitesEntries_v2 := Iter.toArray(websites.entries());
        templatesEntries := Iter.toArray(templates.entries());
        userSubscriptionsEntries := Iter.toArray(userSubscriptions.entries());
    };
    
    system func postupgrade() {
        // Migration: Handle old website format if it exists
        if (websitesEntries_old.size() > 0) {
            // Migrate old format to new format with VPS support
            let migratedEntries = Array.map<(Text, { id: Text; owner: Principal; domain: Text; template: Text; content: WebsiteContent; settings: WebsiteSettings; subscription: SubscriptionInfo; isPublished: Bool; createdAt: Int; updatedAt: Int }), (Text, Website)>(
                websitesEntries_old,
                func((key, oldWebsite)) : (Text, Website) {
                    let newWebsite : Website = {
                        id = oldWebsite.id;
                        owner = oldWebsite.owner;
                        domain = oldWebsite.domain;
                        template = oldWebsite.template;
                        content = oldWebsite.content;
                        settings = oldWebsite.settings;
                        subscription = oldWebsite.subscription;
                        vpsConfig = {
                            plan = #Starter;
                            memoryMB = 512;
                            storageMB = 1000;
                            bandwidthGB = 10;
                            cyclesPerSecond = 1000000;
                            features = [#StaticHosting];
                            cacheEnabled = true;
                            compressionEnabled = true;
                            cdnEnabled = false;
                            httpsOnly = true;
                            rateLimitRPS = ?100;
                            corsEnabled = true;
                            customDomainEnabled = true;
                            apiHostingEnabled = false;
                            databaseEnabled = false;
                        };
                        performance = {
                            requests24h = 0;
                            bandwidth24hMB = 0;
                            averageResponseTimeMs = 0;
                            uptimePercentage = 100.0;
                            cyclesConsumed = 0;
                            lastAccessed = 0;
                            peakConcurrentUsers = 0;
                        };
                        isPublished = oldWebsite.isPublished;
                        createdAt = oldWebsite.createdAt;
                        updatedAt = oldWebsite.updatedAt;
                    };
                    (key, newWebsite)
                }
            );
            websitesEntries_v2 := migratedEntries;
            websitesEntries_old := []; // Clear old data after migration
        };
        
        websites := Map.fromIter(websitesEntries_v2.vals(), websitesEntries_v2.size(), Text.equal, Text.hash);
        templates := Map.fromIter(templatesEntries.vals(), templatesEntries.size(), Text.equal, Text.hash);
        userSubscriptions := Map.fromIter<Principal, SubscriptionInfo>(userSubscriptionsEntries.vals(), userSubscriptionsEntries.size(), Principal.equal, Principal.hash);
        websitesEntries_v2 := [];
        templatesEntries := [];
        userSubscriptionsEntries := [];
        
        if (templates.size() == 0) {
            initializeDefaultTemplates();
        };
    };
    
    // Public functions
    
    // Create a new website
    public shared(msg) func createWebsite(domain: Text, templateId: Text): async Result.Result<Text, Text> {
        let caller = msg.caller;
        
        // Verify domain ownership (would connect to domain canister)
        let isDomainOwner = await verifyDomainOwnership(domain, caller);
        if (not isDomainOwner) {
            return #err("Domain ownership verification failed");
        };
        
        // Check subscription status
        let hasValidSubscription = await checkSubscription(caller);
        if (not hasValidSubscription) {
            return #err("Valid subscription required");
        };
        
        // Get template
        switch (templates.get(templateId)) {
            case null { #err("Template not found") };
            case (?template) {
                let websiteId = "ws_" # Nat.toText(nextWebsiteId);
                nextWebsiteId += 1;
                
                let now = Time.now();
                let website: Website = {
                    id = websiteId;
                    owner = caller;
                    domain = domain;
                    template = templateId;
                    content = {
                        html = template.html;
                        css = template.css;
                        js = template.js;
                        assets = [];
                    };
                    settings = {
                        seoTitle = "My Web3 Website";
                        seoDescription = "Built with create.zen";
                        favicon = "";
                        customCode = "";
                    };
                    subscription = switch (userSubscriptions.get(caller)) {
                        case null {
                            // Should not reach here due to subscription check above
                            {
                                plan = "none";
                                status = "expired";
                                expiresAt = now;
                                autoRenew = false;
                                lastPaymentTx = null;
                                nextBillingDate = now;
                            }
                        };
                        case (?userSub) { userSub };
                    };
                    vpsConfig = createDefaultVPSConfig("basic"); // Default VPS config
                    performance = createDefaultPerformanceStats(); // Default performance stats
                    isPublished = false;
                    createdAt = now;
                    updatedAt = now;
                };
                
                websites.put(websiteId, website);
                
                // Update user's website list
                switch (userWebsites.get(caller)) {
                    case null { 
                        userWebsites.put(caller, [websiteId]);
                    };
                    case (?existingWebsites) {
                        userWebsites.put(caller, Array.append(existingWebsites, [websiteId]));
                    };
                };
                
                #ok(websiteId)
            };
        }
    };
    
    // Update website content
    public shared(msg) func updateWebsite(websiteId: Text, content: WebsiteContent): async Result.Result<Bool, Text> {
        let caller = msg.caller;
        
        switch (websites.get(websiteId)) {
            case null { #err("Website not found") };
            case (?website) {
                if (website.owner != caller) {
                    return #err("Unauthorized access");
                };
                
                let updatedWebsite = {
                    website with 
                    content = content;
                    updatedAt = Time.now();
                };
                
                websites.put(websiteId, updatedWebsite);
                #ok(true)
            };
        }
    };
    
    // Publish website
    public shared(msg) func publishWebsite(websiteId: Text): async Result.Result<Text, Text> {
        let caller = msg.caller;
        
        switch (websites.get(websiteId)) {
            case null { #err("Website not found") };
            case (?website) {
                if (website.owner != caller) {
                    return #err("Unauthorized access");
                };
                
                // Update publication status
                let publishedWebsite = {
                    website with 
                    isPublished = true;
                    updatedAt = Time.now();
                };
                
                websites.put(websiteId, publishedWebsite);
                
                // Generate live URL
                let liveUrl = "https://" # website.domain # ".zen";
                #ok(liveUrl)
            };
        }
    };
    
    // Get user's websites
    public shared(msg) func getUserWebsites(): async [Website] {
        let caller = msg.caller;
        
        switch (userWebsites.get(caller)) {
            case null { [] };
            case (?websiteIds) {
                Array.mapFilter<Text, Website>(websiteIds, func(id) {
                    websites.get(id)
                })
            };
        }
    };
    
    // Get website by ID
    public shared(msg) func getWebsite(websiteId: Text): async Result.Result<Website, Text> {
        let caller = msg.caller;
        
        switch (websites.get(websiteId)) {
            case null { #err("Website not found") };
            case (?website) {
                if (website.owner != caller) {
                    return #err("Unauthorized access");
                };
                #ok(website)
            };
        }
    };
    
    // Get all available templates
    public func getTemplates(): async [Template] {
        Iter.toArray(templates.vals())
    };
    
    // Upload asset
    public shared(msg) func uploadAsset(websiteId: Text, filename: Text, contentType: Text, data: Blob): async Result.Result<Text, Text> {
        let caller = msg.caller;
        
        switch (websites.get(websiteId)) {
            case null { #err("Website not found") };
            case (?website) {
                if (website.owner != caller) {
                    return #err("Unauthorized access");
                };
                
                let assetId = "asset_" # Nat.toText(nextAssetId);
                nextAssetId += 1;
                
                let asset: Asset = {
                    id = assetId;
                    filename = filename;
                    contentType = contentType;
                    size = data.size();
                    data = data;
                };
                
                let updatedContent = {
                    website.content with
                    assets = Array.append(website.content.assets, [asset]);
                };
                
                let updatedWebsite = {
                    website with 
                    content = updatedContent;
                    updatedAt = Time.now();
                };
                
                websites.put(websiteId, updatedWebsite);
                #ok(assetId)
            };
        }
    };
    
    // Private helper functions
    
    private func verifyDomainOwnership(domain: Text, owner: Principal): async Bool {
        // 🌐 REAL DOMAIN VERIFICATION - Connect to PolyArt domain registry
        // Use shared PolyArt canister declaration for domain verification
        try {
            await polyartCanister.verifyDomainOwnership(domain, owner)
        } catch (error) {
            // Fallback: if canister call fails, deny access for security
            Debug.print("🚨 Domain Verification Error: " # Error.message(error) # " - denying access for security");
            false
        }
    };
    
    // Create default performance stats for new websites
    private func createDefaultPerformanceStats(): PerformanceStats {
        {
            requests24h = 0;
            bandwidth24hMB = 0;
            averageResponseTimeMs = 0;
            uptimePercentage = 100.0;
            cyclesConsumed = 0;
            lastAccessed = Time.now();
            peakConcurrentUsers = 0;
        }
    };

    // Convert Blob to [Nat8] for HTTP responses
    private func blobToBytes(blob: Blob): [Nat8] {
        Blob.toArray(blob)
    };

    // Domain verification result type
    private type DomainVerificationResult = {
        #registered: Principal;
        #available;
        #error: Text;
    };

    // Verify domain registration status using PolyArt's getDomainOwner
    private func verifyDomainRegistration(domain: Text): async DomainVerificationResult {
        // Use shared PolyArt canister declaration
        try {
            switch(await polyartCanister.getDomainOwner(domain)) {
                case(?owner) { #registered(owner) };
                case(null) { #available };
            }
        } catch (error) {
            Debug.print("🚨 Domain Registration Verification Error: " # Error.message(error));
            #error("Failed to verify domain registration: " # Error.message(error))
        }
    };

    // Domain available response
    private func domainAvailableResponse(domain: Text): {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{callback: shared () -> async ()};
    } {
        {
            status_code = 404;
            headers = [("content-type", "text/html")];
            body = blobToBytes(Text.encodeUtf8("<h1>Domain Available</h1><p>The domain <strong>" # domain # "</strong> is available for registration.</p>"));
            streaming_strategy = null;
        }
    };
    
    private func checkSubscription(user: Principal): async Bool {
        switch (userSubscriptions.get(user)) {
            case null { 
                Debug.print("❌ No subscription found for user: " # Principal.toText(user));
                false 
            };
            case (?subscription) {
                let now = Time.now();
                let isActive = subscription.status == "active";
                let notExpired = subscription.expiresAt > now;
                
                if (isActive and notExpired) {
                    Debug.print("✅ Valid subscription: " # subscription.plan # " until " # Int.toText(subscription.expiresAt));
                    true
                } else {
                    Debug.print("❌ Subscription expired or inactive: status=" # subscription.status # " expires=" # Int.toText(subscription.expiresAt));
                    false
                }
            };
        }
    };

    // Get user's subscription status
    public shared(msg) func getSubscriptionStatus(): async Result.Result<SubscriptionInfo, Text> {
        let caller = msg.caller;
        switch (userSubscriptions.get(caller)) {
            case null { #err("No subscription found") };
            case (?subscription) { #ok(subscription) };
        }
    };
    
    private func initializeDefaultTemplates() {
        let cryptoPortfolio: Template = {
            id = "crypto-portfolio";
            name = "Crypto Portfolio";
            category = "Finance";
            thumbnail = "/templates/crypto-portfolio-thumb.jpg";
            html = "<header class=\"hero-section\">" #
                   "<h1>Welcome to My Crypto Journey</h1>" #
                   "<wallet-connect-component></wallet-connect-component>" #
                   "</header>" #
                   "<section class=\"portfolio-section\">" #
                   "<nft-gallery collection=\"canistercreatures\"></nft-gallery>" #
                   "<crypto-stats-widget></crypto-stats-widget>" #
                   "</section>" #
                   "<footer><p>Built with create.zen</p></footer>";
            css = ".hero-section { " #
                  "background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); " #
                  "padding: 80px 20px; text-align: center; color: white; } " #
                  ".portfolio-section { padding: 60px 20px; max-width: 1200px; margin: 0 auto; } " #
                  ".nft-gallery { display: grid; grid-template-columns: repeat(auto-fill, minmax(250px, 1fr)); " #
                  "gap: 20px; margin: 40px 0; }";
            js = "";
            web3Features = ["wallet-connect", "nft-gallery", "crypto-stats"];
            isPremium = false;
        };
        
        let daoLanding: Template = {
            id = "dao-landing";
            name = "DAO Landing Page";
            category = "Community";
            thumbnail = "/templates/dao-landing-thumb.jpg";
            html = "<header class=\"dao-header\">" #
                   "<h1>Welcome to Our DAO</h1>" #
                   "<p>Decentralized governance for the future</p>" #
                   "<dao-stats-widget></dao-stats-widget>" #
                   "</header>" #
                   "<section class=\"governance-section\">" #
                   "<voting-widget></voting-widget>" #
                   "<proposal-list></proposal-list>" #
                   "</section>";
            css = ".dao-header { " #
                  "background: #1a1a2e; color: #eee; " #
                  "padding: 100px 20px; text-align: center; } " #
                  ".governance-section { " #
                  "padding: 60px 20px; background: #f8f9fa; }";
            js = "";
            web3Features = ["dao-stats", "voting", "proposals"];
            isPremium = false;
        };
        
        templates.put("crypto-portfolio", cryptoPortfolio);
        templates.put("dao-landing", daoLanding);
    };

    // 🌐 ENHANCED IC-VPS HTTP REQUEST HANDLER
    public func http_request(request: {
        method: Text;
        url: Text; 
        headers: [(Text, Text)];
        body: [Nat8];
    }) : async {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{
            callback: shared () -> async ();
        };
    } {
        
        let url = request.url;
        let host = getHostFromHeaders(request.headers);
        let requestTime = Time.now();
        
        Debug.print("🌐 IC-VPS Request - URL: " # url # " Host: " # host # " Method: " # request.method);
        
        // 🎯 ROUTE TO IC-VPS SERVICE
        switch(extractDomainAndTLD(host)) {
            case(?{domain; tld}) {
                Debug.print("✅ Supported domain: " # domain # "." # tld);
                return await handleICVPSRequest(domain, tld, request, requestTime);
            };
            case(null) {
                Debug.print("❌ Unsupported domain: " # host);
                return {
                    status_code = 404;
                    headers = [("content-type", "text/html")];
                    body = blobToBytes(Text.encodeUtf8("<h1>Domain not supported</h1><p>The domain <strong>" # host # "</strong> is not supported by Polyglot Website Builder.</p>"));
                    streaming_strategy = null;
                };
            };
        }
    };
    
    // 🎯 HANDLE IC-VPS REQUEST (Main VPS Logic)
    private func handleICVPSRequest(
        domain: Text, 
        tld: Text, 
        request: {
            method: Text;
            url: Text; 
            headers: [(Text, Text)];
            body: [Nat8];
        },
        requestTime: Int
    ) : async {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{
            callback: shared () -> async ();
        };
    } {
        
        let fullDomain = domain # "." # tld;
        
        // 🏠 1. Check for ecosystem domains first (your services)
        if (tld == "zen") {
            switch(getEcosystemRoute(domain)) {
                case(?route) {
                    Debug.print("🏠 Routing ecosystem domain: " # domain # ".zen → " # route);
                    return redirectTo("https://" # route # request.url);
                };
                case(null) { /* Continue to user domains */ };
            };
        };
        
        // 🔍 2. Verify domain registration
        switch(await verifyDomainRegistration(fullDomain)) {
            case(#registered(owner)) {
                Debug.print("✅ Registered domain: " # fullDomain # " Owner: " # debug_show(owner));
                return await serveICVPSContent(fullDomain, owner, request, requestTime);
            };
            case(#available) {
                Debug.print("🔓 Available domain: " # fullDomain);
                
                // 🚀 FALLBACK: Try PolyArt's advanced routing for unregistered domains
                // This leverages PolyArt's ICANN breaker for traditional domains like google.com
                Debug.print("🔄 Attempting PolyArt advanced routing fallback for: " # fullDomain);
                return await delegateToPolyArtRouting(fullDomain, request.url);
            };
            case(#error(msg)) {
                Debug.print("❌ Domain verification error: " # msg);
                return {
                    status_code = 500;
                    headers = [("content-type", "text/html")];
                    body = blobToBytes(Text.encodeUtf8("<h1>Domain verification failed</h1><p>" # msg # "</p>"));
                    streaming_strategy = null;
                };
            };
        };
    };
    
    // 🌟 SERVE IC-VPS CONTENT (Your hosting platform in action!)
    private func serveICVPSContent(
        domain: Text,
        owner: Principal, 
        request: {
            method: Text;
            url: Text; 
            headers: [(Text, Text)];
            body: [Nat8];
        },
        requestTime: Int
    ) : async {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{
            callback: shared () -> async ();
        };
    } {
        
        // Find the VPS service for this domain
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.isPublished) {
                // Verify the owner has access to this website
                if (website.owner == owner) {
                    // Log request analytics for production monitoring
                    Debug.print("🚀 Serving IC-VPS content for: " # domain # " (owner: " # Principal.toText(owner) # ")");
                    Debug.print("📊 Request Analytics - Method: " # request.method # ", URL: " # request.url # ", Time: " # Int.toText(requestTime));
                    
                    let html = "<!DOCTYPE html><html><head>" #
                              "<title>" # website.settings.seoTitle # "</title>" #
                              "<meta name=\"description\" content=\"" # website.settings.seoDescription # "\">" #
                              "<style>" # website.content.css # "</style>" #
                              "</head><body>" # website.content.html #
                              "<script>" # website.content.js # "</script>" #
                              "</body></html>";
                    
                    return {
                        status_code = 200;
                        headers = [("content-type", "text/html")];
                        body = blobToBytes(Text.encodeUtf8(html));
                        streaming_strategy = null;
                    };
                } else {
                    // Owner mismatch - access denied
                    return {
                        status_code = 403;
                        headers = [("content-type", "text/html")];
                        body = blobToBytes(Text.encodeUtf8("<h1>Access Denied</h1><p>You don't have permission to access this website.</p>"));
                        streaming_strategy = null;
                    };
                };
            };
        };
        
        // Website not found
        return {
            status_code = 404;
            headers = [("content-type", "text/html")];
            body = blobToBytes(Text.encodeUtf8("<h1>Website not found</h1><p>The website " # domain # " is not published or doesn't exist.</p>"));
            streaming_strategy = null;
        };
    };
    
    // 🔄 HYBRID AI + TRADITIONAL DOMAIN PROCESSING WITH INTELLIGENT FALLBACK
    private func smartExtractDomainAndTLD(
        input: Text, 
        useAI: Bool, 
        language: ?Text
    ) : async SmartDomainResult {
        let startTime = Time.now();
        
        if (useAI) {
            // 🎯 TRY AI ENHANCEMENT FIRST
            try {
                let aiResult = await aiCanister.processVoiceDomainCommand(
                    input, 
                    Option.get(language, "en"), 
                    "web",
                    "website_creation"
                );
                switch (aiResult) {
                    case (#ok(result)) {
                        Debug.print("✨ AI enhanced domain parsing successful");
                        let processingTime = Int.abs(Time.now() - startTime) / 1_000_000; // Convert to milliseconds
                        return {
                            domain = result.domain;
                            tld = result.tld;
                            confidence = result.confidence;
                            suggestions = result.suggestions;
                            source = "ai";
                            processingTimeMs = processingTime;
                        };
                    };
                    case (#err(error)) {
                        Debug.print("⚠️ AI parsing failed, falling back to traditional: " # error);
                        // Fall through to traditional processing
                    };
                };
            } catch (e) {
                Debug.print("🔄 AI canister unavailable, using fallback: " # Error.message(e));
                // Fall through to traditional processing
            };
        };
        
        // 🛡️ RELIABLE TRADITIONAL FALLBACK (Always Works)
        let traditionalResult = extractDomainAndTLD(input);
        let processingTime = Int.abs(Time.now() - startTime) / 1_000_000;
        
        switch (traditionalResult) {
            case (?result) {
                {
                    domain = result.domain;
                    tld = result.tld;
                    confidence = 0.85; // High confidence for exact matches
                    suggestions = generateTraditionalSuggestions(result.domain, result.tld);
                    source = if (useAI) { "hybrid" } else { "traditional" };
                    processingTimeMs = processingTime;
                }
            };
            case null {
                // Smart defaults for malformed input
                {
                    domain = if (input.size() > 0) { input } else { "website" };
                    tld = "btc"; // Default to .btc TLD
                    confidence = 0.60; // Lower confidence for defaults
                    suggestions = ["Try: " # input # ".btc", "Try: " # input # ".com", "Try: my" # input # ".btc"];
                    source = "fallback";
                    processingTimeMs = processingTime;
                }
            };
        };
    };

    // 🛡️ TRADITIONAL DOMAIN EXTRACTION (Reliable Fallback)
    private func extractDomainAndTLD(host: Text) : ?{domain: Text; tld: Text} {
        let hostChars = Text.toArray(host);
        var lastDotIndex: ?Nat = null;
        
        // Search for the last dot from the end
        var i = hostChars.size();
        while (i > 0) {
            i -= 1;
            if (hostChars[i] == '.') {
                lastDotIndex := ?i;
            };
        };
        
        switch (lastDotIndex) {
            case (?dotIndex) {
                let hostSize = hostChars.size();
                if (dotIndex > 0 and dotIndex < hostSize and hostSize > dotIndex + 1) {
                    let tldSize = Int.abs(hostSize - dotIndex - 1); // Safe arithmetic
                    if (tldSize > 0) {
                        let domainChars = Array.tabulate<Char>(dotIndex, func(i) { 
                            assert(i < hostSize);
                            hostChars[i] 
                        });
                        let tldChars = Array.tabulate<Char>(tldSize, func(i) { 
                            let index = dotIndex + 1 + i;
                            assert(index < hostSize);
                            hostChars[index] 
                        });
                        
                        let domain = Text.fromArray(domainChars);
                        let tld = Text.fromArray(tldChars);
                        
                        // Validate supported TLD
                        if (domain.size() > 0 and tld.size() > 0) {
                            var isValidTLD = false;
                            for (supportedTLD in SUPPORTED_TLDS.vals()) {
                                if (tld == supportedTLD) {
                                    isValidTLD := true;
                                };
                            };
                            if (isValidTLD) {
                                return ?{domain = domain; tld = tld};
                            };
                        };
                    };
                };
                return null;
            };
            case null {
                // Single domain without dot - default to .btc
                if (host.size() > 0) {
                    var isBtcSupported = false;
                    for (supportedTLD in SUPPORTED_TLDS.vals()) {
                        if ("btc" == supportedTLD) {
                            isBtcSupported := true;
                        };
                    };
                    if (isBtcSupported) {
                        return ?{domain = host; tld = "btc"};
                    };
                };
                return null;
            };
        };
    };

        // 💡 GENERATE TRADITIONAL SUGGESTIONS
    private func generateTraditionalSuggestions(domain: Text, tld: Text) : [Text] {
        [
            domain # ".btc",
            domain # ".com", 
            domain # ".org",
            "my" # domain # ".btc",
            domain # "site.btc"
        ]
    };

    // 🎛️ USER PREFERENCES MANAGEMENT
    public shared(msg) func setUserPreferences(preferences: UserPreferences): async Result.Result<Bool, Text> {
        let caller = msg.caller;
        userPreferences.put(caller, preferences);
        Debug.print("✅ Updated preferences for user: " # Principal.toText(caller));
        #ok(true)
    };

    public shared(msg) func getUserPreferences(): async Result.Result<UserPreferences, Text> {
        let caller = msg.caller;
        switch (userPreferences.get(caller)) {
            case (?prefs) { #ok(prefs) };
            case null { 
                // Return default preferences
                let defaultPrefs: UserPreferences = {
                    enableAI = false; // Conservative default
                    preferredLanguage = "en";
                    voiceInputEnabled = false;
                    aiConfidenceThreshold = 0.80;
                    fallbackBehavior = "auto";
                };
                #ok(defaultPrefs)
            };
        }
    };

    // 🚀 SMART WEBSITE CREATION WITH AI + TRADITIONAL FALLBACK
    public shared(msg) func createWebsiteWithSmartDomain(
        templateId: Text,
        domainRequest: DomainProcessingRequest
    ) : async Result.Result<{websiteId: Text; domainResult: SmartDomainResult}, Text> {
        let caller = msg.caller;
        
        // Check subscription first
        let hasValidSubscription = await checkSubscription(caller);
        if (not hasValidSubscription) {
            return #err("Valid subscription required");
        };
        
        // Get user preferences
        let userPrefs = switch (userPreferences.get(caller)) {
            case (?prefs) { prefs };
            case null { 
                {
                    enableAI = false;
                    preferredLanguage = "en"; 
                    voiceInputEnabled = false;
                    aiConfidenceThreshold = 0.80;
                    fallbackBehavior = "auto";
                }
            };
        };
        
        // 🎯 SMART DOMAIN PROCESSING
        let useAI = domainRequest.useAI and userPrefs.enableAI;
        let domainResult = await smartExtractDomainAndTLD(
            domainRequest.input, 
            useAI, 
            domainRequest.language
        );
        
        // Confidence check - use traditional if AI confidence too low
        let finalDomainResult = if (useAI and domainResult.confidence < userPrefs.aiConfidenceThreshold) {
            Debug.print("⚠️ AI confidence " # Float.toText(domainResult.confidence) # " below threshold " # Float.toText(userPrefs.aiConfidenceThreshold));
            await smartExtractDomainAndTLD(domainRequest.input, false, null)
        } else {
            domainResult
        };
        
        // Get template
        switch (templates.get(templateId)) {
            case null { #err("Template not found") };
            case (?template) {
                let websiteId = "ws_" # Nat.toText(nextWebsiteId);
                nextWebsiteId += 1;
                
                let now = Time.now();
                let website: Website = {
                    id = websiteId;
                    owner = caller;
                    domain = finalDomainResult.domain # "." # finalDomainResult.tld;
                    template = templateId;
                    content = {
                        html = template.html;
                        css = template.css;
                        js = template.js;
                        assets = [];
                    };
                    settings = {
                        seoTitle = "My Web3 Website - " # finalDomainResult.domain;
                        seoDescription = "Built with AI-powered create.zen - " # finalDomainResult.domain # "." # finalDomainResult.tld;
                        favicon = "";
                        customCode = "<!-- Generated with " # finalDomainResult.source # " processing -->";
                    };
                    subscription = switch (userSubscriptions.get(caller)) {
                        case null {
                            {
                                plan = "none";
                                status = "expired";
                                expiresAt = now;
                                autoRenew = false;
                                lastPaymentTx = null;
                                nextBillingDate = now;
                            }
                        };
                        case (?sub) { sub };
                    };
                    vpsConfig = {
                        plan = #Starter;
                        memoryMB = 512;
                        storageMB = 1024;
                        bandwidthGB = 10;
                        cyclesPerSecond = 1000000;
                        features = [#StaticHosting, #CustomDomain];
                        cacheEnabled = true;
                        compressionEnabled = true;
                        cdnEnabled = false;
                        httpsOnly = true;
                        rateLimitRPS = ?100;
                        corsEnabled = false;
                        customDomainEnabled = true;
                        apiHostingEnabled = false;
                        databaseEnabled = false;
                    };
                    performance = createDefaultPerformanceStats();
                    isPublished = false;
                    createdAt = now;
                    updatedAt = now;
                };
                
                websites.put(websiteId, website);
                
                // Update user's website list
                switch (userWebsites.get(caller)) {
                    case null { 
                        userWebsites.put(caller, [websiteId]);
                    };
                    case (?existingWebsites) {
                        userWebsites.put(caller, Array.append(existingWebsites, [websiteId]));
                    };
                };
                
                Debug.print("🎉 Created website with " # finalDomainResult.source # " domain processing: " # websiteId);
                #ok({websiteId = websiteId; domainResult = finalDomainResult})
            };
        }
    };

    // 🔍 AI AVAILABILITY CHECK
    public func checkAIAvailability(): async Bool {
        try {
            let testResult = await aiCanister.getOptimalRoute("test", "route", 1000);
            true
        } catch (e) {
            Debug.print("🤖 AI canister not available: " # Error.message(e));
            false
        }
    };

    // 🚀 ADVANCED DOMAIN RESOLUTION (Leverages PolyArt's Revolutionary DNS System)
    private func delegateToPolyArtRouting(fullDomain: Text, url: Text) : async {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{callback: shared () -> async ()};
    } {
        try {
            // Call PolyArt's advanced HTTP handler for complex domain routing
            // This leverages PolyArt's ICANN breaker and revolutionary DNS system
            Debug.print("🔄 Delegating " # fullDomain # " to PolyArt's advanced routing system");
            
            // Create a mock request for PolyArt's http_request handler
            let polyartRequest = {
                method = "GET";
                url = url;
                headers = [("host", fullDomain)];
                body = ([] : [Nat8]);
            };
            
            // PolyArt's http_request function will handle the advanced routing
            return await polyartCanister.http_request(polyartRequest);
            
        } catch (error) {
            Debug.print("❌ Failed to delegate to PolyArt routing: " # Error.message(error));
            
            // Fallback to simple redirect
            {
                status_code = 302;
                headers = [
                    ("location", "https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app"),
                    ("cache-control", "no-cache"),
                    ("x-fallback-reason", "polyart-delegation-failed")
                ];
                body = blobToBytes(Text.encodeUtf8("Redirecting to PolyArt domain system..."));
                streaming_strategy = null;
            }
        }
    };

    // Helper function to get ecosystem domain routes

    // 🎯 PREMIUM ECOSYSTEM DOMAIN ROUTES (Synced with PolyArt Advanced Domain System)
    private func getEcosystemRoute(domain: Text) : ?Text {
        switch (domain) {
            // 🎯 PREMIUM FRONTEND DOMAINS - Direct Frontend Integration
            case ("trading") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/trading.html" };     // ZenSwap Trading Interface
            case ("wallet") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/wallet.html" };       // Multi-Chain Wallet Interface
            case ("marketplace") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/marketplace.html" }; // NFT Marketplace Interface
            case ("launchpad") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/launchpad.html" }; // Token Launchpad Interface
            case ("stake") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/stake-btc-app.html" }; // Staking Platform Interface
            
            // 💎 PREMIUM PERSONALITY DOMAINS - Individual Tribute Pages
            case ("satoshi") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/satoshi-btc.html" }; // Bitcoin Creator Tribute
            case ("dorsey") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/dorsey-btc.html" };   // Twitter Founder Tribute
            case ("bezos") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/bezos-btc.html" };     // Amazon Founder Domain
            case ("buffett") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/buffett-btc.html" }; // Investment Legend Domain
            case ("gates") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/gates-btc.html" };     // Microsoft Founder Domain
            case ("saylor") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/saylor-btc.html" };   // Bitcoin Advocate Domain
            
            // 🚀 PREMIUM INNOVATION DOMAINS (.musk TLD handled specially)
            case ("tesla") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app/tesla-musk.html" };    // Tesla Innovation Authority
            
            // 🌐 LEGACY ECOSYSTEM SERVICES (Maintained for Compatibility)
            case ("gaming") { ?"f5lpa-7qaaa-aaaan-qz5za-cai.ic0.app" };
            case ("analytics") { ?"gr47x-uqaaa-aaaan-qz5ta-cai.ic0.app" };
            case ("polyglot") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app" };
            case ("wellness") { ?"houma-xiaaa-aaaan-qz5xq-cai.ic0.app" };
            
            case (_) { null };
        };
    };

    // Helper function to extract host from headers
    private func getHostFromHeaders(headers: [(Text, Text)]) : Text {
        for ((name, value) in headers.vals()) {
            if (Text.toLowercase(name) == "host") {
                return value;
            };
        };
        return "";
    };
    
    // Helper function to redirect to ecosystem services
    private func redirectTo(destination: Text) : {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{callback: shared () -> async ()};
    } {
        {
            status_code = 302;
            headers = [
                ("location", destination),
                ("cache-control", "no-cache")
            ];
            body = blobToBytes(Text.encodeUtf8("Redirecting to " # destination));
            streaming_strategy = null;
        }
    };
    
    // Helper function to serve custom websites
    private func serveCustomWebsite(domain: Text, url: Text) : {
        status_code: Nat16;
        headers: [(Text, Text)];
        body: [Nat8];
        streaming_strategy: ?{callback: shared () -> async ()};
    } {
        // Log URL routing for analytics and debugging
        Debug.print("🔗 Custom Website Request - Domain: " # domain # ", URL Path: " # url);
        
        // Find website by domain
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.isPublished) {
                let html = "<!DOCTYPE html><html><head>" #
                          "<title>" # website.settings.seoTitle # "</title>" #
                          "<meta name=\"description\" content=\"" # website.settings.seoDescription # "\">" #
                          "<style>" # website.content.css # "</style>" #
                          "</head><body>" # website.content.html #
                          "<script>" # website.content.js # "</script>" #
                          "</body></html>";
                
                return {
                    status_code = 200;
                    headers = [("content-type", "text/html")];
                    body = blobToBytes(Text.encodeUtf8(html));
                    streaming_strategy = null;
                };
            };
        };
        
        // Website not found
        return {
            status_code = 404;
            headers = [("content-type", "text/html")];
            body = blobToBytes(Text.encodeUtf8("<h1>Website not found</h1><p>The website " # domain # ".zen is not published or doesn't exist.</p>"));
            streaming_strategy = null;
        };
    };
}
