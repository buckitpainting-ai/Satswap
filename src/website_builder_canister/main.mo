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
import Error "mo:base/Error";

persistent actor WebsiteBuilder {
    
    // 🚀 POLYGLOT IC-VPS PLATFORM
    // Revolutionary hosting platform using Internet Computer as infrastructure
    
    // ZenSwap integration for subscription payments
    let zenswapCanister = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
        executeSwap: (Nat, Text, Text, Principal) -> async Result.Result<{
            amountOut: Nat;
            fee: Nat; 
            txId: Nat;
        }, Text>;
        getBestQuoteFromAllDEXs: (Text, Text, Nat) -> async Result.Result<{
            bestQuote: {amountOut: Nat; dex: Text};
            priceImpact: Float;
        }, Text>;
    };

    // PolyArt integration for domain ownership verification
    let polyartCanister = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
        getDomainOwner: query (Text) -> async ?Principal;
        isDomainRegistered: query (Text) -> async Bool;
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
    
    // Stable storage
    private var nextWebsiteId: Nat = 1;
    private var nextAssetId: Nat = 1;
    private var websitesEntries: [(Text, Website)] = [];
    private var templatesEntries: [(Text, Template)] = [];
    private var userSubscriptionsEntries: [(Principal, SubscriptionInfo)] = [];
    
    // Runtime storage
    private transient var websites = Map.HashMap<Text, Website>(0, Text.equal, Text.hash);
    private transient var templates = Map.HashMap<Text, Template>(0, Text.equal, Text.hash);
    private transient var userWebsites = Map.HashMap<Principal, [Text]>(0, Principal.equal, Principal.hash);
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
                user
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
                
                #ok("✅ Subscription activated! Plan: " # plan # " | Payment: " # paymentToken # " | Transaction: " # transactionId)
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
        let isDomainOwner = await verifyDomainOwnershipDirect(domain, caller);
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
        websitesEntries := Iter.toArray(websites.entries());
        templatesEntries := Iter.toArray(templates.entries());
        userSubscriptionsEntries := Iter.toArray(userSubscriptions.entries());
    };
    
    system func postupgrade() {
        websites := Map.fromIter(websitesEntries.vals(), websitesEntries.size(), Text.equal, Text.hash);
        templates := Map.fromIter(templatesEntries.vals(), templatesEntries.size(), Text.equal, Text.hash);
        userSubscriptions := Map.fromIter<Principal, SubscriptionInfo>(userSubscriptionsEntries.vals(), userSubscriptionsEntries.size(), Principal.equal, Principal.hash);
        websitesEntries := [];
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
        let polyart_canister = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
            verifyDomainOwnership: (Text, Principal) -> async Bool;
        };
        
        try {
            await polyart_canister.verifyDomainOwnership(domain, owner)
        } catch (error) {
            // Fallback: if canister call fails, deny access for security
            Debug.print("Domain verification failed");
            false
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
    public query func http_request(request: {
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
                return unsupportedDomainResponse(host);
            };
        }
    };
    
    // 🎯 HANDLE IC-VPS REQUEST (Main VPS Logic)
    private func handleICVPSRequest(
        domain: Text, 
        tld: Text, 
        request: HttpRequest,
        requestTime: Int
    ) : async HttpResponse {
        
        let fullDomain = domain # "." # tld;
        
        // 🏠 1. Check for ecosystem domains first (your services)
        if (tld == "zen") {
            switch(getEcosystemRoute(domain)) {
                case(?route) {
                    Debug.print("🏠 Routing ecosystem domain: " # domain # ".zen → " # route);
                    await updatePerformanceStats(fullDomain, requestTime);
                    return redirectTo("https://" # route # request.url);
                };
                case(null) { /* Continue to user domains */ };
            };
        };
        
        // 🔍 2. Verify domain registration
        switch(await verifyDomainOwnership(fullDomain)) {
            case(#registered(owner)) {
                Debug.print("✅ Registered domain: " # fullDomain # " Owner: " # debug_show(owner));
                return await serveICVPSContent(fullDomain, owner, request, requestTime);
            };
            case(#available) {
                Debug.print("🔓 Available domain: " # fullDomain);
                return domainAvailableResponse(fullDomain);
            };
            case(#error(msg)) {
                Debug.print("❌ Domain verification error: " # msg);
                return errorResponse("Domain verification failed: " # msg);
            };
        }
    };
    
    // 🌟 SERVE IC-VPS CONTENT (Your hosting platform in action!)
    private func serveICVPSContent(
        domain: Text,
        owner: Principal, 
        request: HttpRequest,
        requestTime: Int
    ) : async HttpResponse {
        
        // Find the VPS service for this domain
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.isPublished) {
                Debug.print("🚀 Serving IC-VPS content for: " # domain);
                
                // Apply rate limiting if configured
                if (await isRateLimited(website)) {
                    return rateLimitResponse();
                };
                
                // Update performance metrics  
                await updatePerformanceStats(domain, requestTime);
                
                // Apply performance optimizations based on VPS plan
                return await optimizedResponse(website, request);
            };
        };
        
        // No website configured - show default IC-VPS page
        Debug.print("📄 Serving default IC-VPS page for: " # domain);
        return defaultICVPSPage(domain, owner);
    };
        if (Text.endsWith(host, #text(".zen"))) {
            let domain = Text.trimEnd(host, #text(".zen"));
            Debug.print("🎯 .zen domain detected: " # domain);
            
            // Route to specific ecosystem services
            switch (domain) {
                case ("marketplace") {
                    return redirectTo("https://hjvku-2qaaa-aaaan-qz5xa-cai.ic0.app" # url);
                };
                case ("wallet") {
                    return redirectTo("https://ftjci-eaaaa-aaaan-qz5ya-cai.ic0.app" # url);  
                };
                case ("gaming") {
                    return redirectTo("https://f5lpa-7qaaa-aaaan-qz5za-cai.ic0.app" # url);
                };
                case ("analytics") {
                    return redirectTo("https://gr47x-uqaaa-aaaan-qz5ta-cai.ic0.app" # url);
                };
                case ("satoshi") {
                    return redirectTo("https://g76s7-paaaa-aaaan-qz5sa-cai.ic0.app" # url);
                };
                case ("polyglot") {
                    return redirectTo("https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app" # url);
                };
                case (_) {
                    // Check if it's a custom website domain
                    return serveCustomWebsite(domain, url);
                };
            };
        };
        
        // Default: return 404 for non-.zen domains
        return {
            status_code = 404;
            headers = [("content-type", "text/html")];
            body = Text.encodeUtf8("<h1>Domain not found</h1><p>This .zen domain is not registered or configured.</p>");
            streaming_strategy = null;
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
            body = Text.encodeUtf8("Redirecting to " # destination);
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
                    body = Text.encodeUtf8(html);
                    streaming_strategy = null;
                };
            };
        };
        
        // Website not found
        return {
            status_code = 404;
            headers = [("content-type", "text/html")];
            body = Text.encodeUtf8("<h1>Website not found</h1><p>The website " # domain # ".zen is not published or doesn't exist.</p>");
            streaming_strategy = null;
        };
    };
}
