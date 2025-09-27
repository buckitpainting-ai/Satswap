// 🚀 IC-VPS Service Functions - Add these to website_builder_canister/main.mo

    // 🎯 CREATE IC-VPS SERVICE (Your hosting platform!)
    public shared(msg) func createICVPS(
        domain: Text,
        plan: VPSPlan,
        features: [VPSFeature]
    ) : async Result.Result<Text, Text> {
        
        let caller = msg.caller;
        
        // 🔍 Verify domain ownership
        let isDomainOwner = await verifyDomainOwnershipDirect(domain, caller);
        if (not isDomainOwner) {
            return #err("❌ Domain ownership verification failed. Please register " # domain # " first.");
        };
        
        // 🏗️ Create VPS configuration based on plan
        let vpsConfig = createVPSConfig(plan, features);
        
        // 💰 Process payment
        let planPrice = getVPSPlanPrice(plan);
        let paymentResult = await processVPSPayment(caller, planPrice, plan);
        
        switch(paymentResult) {
            case(#ok(transactionId)) {
                // ✅ Create the IC-VPS service
                let websiteId = generateWebsiteId();
                let website: Website = {
                    id = websiteId;
                    owner = caller;
                    domain = domain;
                    template = "ic-vps-default";
                    content = getDefaultVPSContent(domain, plan);
                    settings = getDefaultVPSSettings(domain);
                    subscription = {
                        plan = switch(plan) {
                            case(#Starter) { "IC-VPS-Starter" };
                            case(#Professional) { "IC-VPS-Pro" };
                            case(#Enterprise) { "IC-VPS-Enterprise" };
                        };
                        isActive = true;
                        expiresAt = Time.now() + (30 * 24 * 60 * 60 * 1000_000_000); // 30 days
                        autoRenew = true;
                        transactionId = ?transactionId;
                    };
                    vpsConfig = vpsConfig;
                    performance = {
                        requests24h = 0;
                        bandwidth24hMB = 0;
                        averageResponseTimeMs = 50;
                        uptimePercentage = 100.0;
                        cyclesConsumed = 0;
                        lastAccessed = Time.now();
                        peakConcurrentUsers = 0;
                    };
                    isPublished = true;
                    createdAt = Time.now();
                    updatedAt = Time.now();
                };
                
                websites.put(websiteId, website);
                
                #ok("🚀 IC-VPS created successfully! " # domain # " is now live on Internet Computer hosting platform. Transaction: " # transactionId);
            };
            case(#err(error)) {
                #err("💳 Payment failed: " # error);
            };
        }
    };
    
    // 📊 GET IC-VPS DASHBOARD DATA
    public query func getICVPSDashboard(domain: Text, caller: Principal) : async ?{
        domain: Text;
        plan: VPSPlan;
        status: Text;
        performance: PerformanceStats;
        config: ICVPSConfig;
        subscription: SubscriptionInfo;
        features: [VPSFeature];
    } {
        
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.owner == caller) {
                return ?{
                    domain = website.domain;
                    plan = website.vpsConfig.plan;
                    status = if (website.isPublished) { "🟢 Online" } else { "🔴 Offline" };
                    performance = website.performance;
                    config = website.vpsConfig;
                    subscription = website.subscription;
                    features = website.vpsConfig.features;
                };
            };
        };
        
        null
    };
    
    // 🌟 LIST AVAILABLE IC-VPS PLANS
    public query func getICVPSPlans() : async [{
        plan: VPSPlan;
        name: Text;
        description: Text;
        pricePerMonth: Nat;
        features: [Text];
        specs: {
            memoryMB: Nat;
            storageMB: Nat;
            bandwidthGB: Nat;
            domains: Nat;
        };
        comparison: Text;
    }] {
        [
            {
                plan = #Starter;
                name = "IC-VPS Starter";
                description = "Perfect for personal websites and small projects";
                pricePerMonth = IC_VPS_STARTER;
                features = [
                    "🌍 Global CDN via IC boundary nodes",
                    "⚡ Auto-scaling (unlimited traffic)",
                    "🛡️ Built-in DDoS protection", 
                    "🔒 Free SSL certificate",
                    "📊 Real-time analytics",
                    "🚫 Zero server maintenance",
                    "♾️ 99.9% uptime guarantee"
                ];
                specs = {
                    memoryMB = 512;
                    storageMB = 5000;
                    bandwidthGB = 100;
                    domains = 1;
                };
                comparison = "🆚 Better than $5 DigitalOcean droplet - More features, less cost!";
            },
            {
                plan = #Professional;
                name = "IC-VPS Professional";
                description = "For growing businesses and applications";
                pricePerMonth = IC_VPS_PROFESSIONAL;
                features = [
                    "🌟 Everything in Starter",
                    "🔧 API hosting capabilities",
                    "💾 Database storage",
                    "📈 Advanced analytics",
                    "🎯 Priority support",
                    "⚙️ Custom configurations"
                ];
                specs = {
                    memoryMB = 2048;
                    storageMB = 20000;
                    bandwidthGB = 500;
                    domains = 5;
                };
                comparison = "🆚 Better than $20 AWS EC2 - Superior performance, global reach!";
            },
            {
                plan = #Enterprise;
                name = "IC-VPS Enterprise";
                description = "High-performance hosting for large applications";
                pricePerMonth = IC_VPS_ENTERPRISE;
                features = [
                    "⭐ Everything in Professional",
                    "🏢 White-label hosting",
                    "🔄 Custom integrations",
                    "📞 24/7 dedicated support",
                    "🎛️ Full canister control",
                    "📊 Custom analytics dashboard"
                ];
                specs = {
                    memoryMB = 8192;
                    storageMB = 100000;
                    bandwidthGB = 2000;
                    domains = 999;
                };
                comparison = "🆚 Better than $80 dedicated server - Enterprise features, IC advantages!";
            }
        ]
    };
    
    // 🔧 UPGRADE IC-VPS PLAN
    public shared(msg) func upgradeICVPS(
        domain: Text,
        newPlan: VPSPlan
    ) : async Result.Result<Text, Text> {
        
        let caller = msg.caller;
        
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.owner == caller) {
                
                let currentPlan = website.vpsConfig.plan;
                if (currentPlan == newPlan) {
                    return #err("Already on this plan");
                };
                
                // Process upgrade payment
                let upgradeCost = calculateUpgradeCost(currentPlan, newPlan);
                let paymentResult = await processVPSPayment(caller, upgradeCost, newPlan);
                
                switch(paymentResult) {
                    case(#ok(transactionId)) {
                        // Update VPS configuration
                        let newConfig = createVPSConfig(newPlan, website.vpsConfig.features);
                        let updatedWebsite = {
                            website with 
                            vpsConfig = newConfig;
                            updatedAt = Time.now();
                        };
                        
                        websites.put(websiteId, updatedWebsite);
                        
                        return #ok("🚀 IC-VPS upgraded successfully! " # domain # " now on " # debug_show(newPlan) # " plan.");
                    };
                    case(#err(error)) {
                        return #err("Payment failed: " # error);
                    };
                };
            };
        };
        
        #err("IC-VPS service not found for domain: " # domain)
    };
    
    // 📈 GET IC-VPS ANALYTICS
    public query func getICVPSAnalytics(domain: Text, caller: Principal) : async ?{
        domain: Text;
        performance: PerformanceStats;
        usage: {
            cyclesUsedToday: Nat;
            bandwidthUsedMB: Nat;
            storageUsedMB: Nat;
            requestsCount: Nat;
        };
        costs: {
            cyclesCostUSD: Float;
            estimatedMonthlyCost: Float;
            comparedToAWS: Float; // How much they're saving
        };
    } {
        
        for ((websiteId, website) in websites.entries()) {
            if (website.domain == domain and website.owner == caller) {
                
                let cyclesCostUSD = Float.fromInt(website.performance.cyclesConsumed) * 0.000000001; // Rough conversion
                let awsCost = 20.0; // Equivalent AWS cost
                let savings = awsCost - cyclesCostUSD;
                
                return ?{
                    domain = domain;
                    performance = website.performance;
                    usage = {
                        cyclesUsedToday = website.performance.cyclesConsumed;
                        bandwidthUsedMB = website.performance.bandwidth24hMB;
                        storageUsedMB = calculateStorageUsed(website);
                        requestsCount = website.performance.requests24h;
                    };
                    costs = {
                        cyclesCostUSD = cyclesCostUSD;
                        estimatedMonthlyCost = cyclesCostUSD * 30.0;
                        comparedToAWS = savings;
                    };
                };
            };
        };
        
        null
    };
