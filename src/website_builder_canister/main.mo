import Map "mo:base/HashMap";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Debug "mo:base/Debug";
import Nat "mo:base/Nat";

persistent actor WebsiteBuilder {
    
    // Type definitions
    public type Website = {
        id: Text;
        owner: Principal;
        domain: Text;
        template: Text;
        content: WebsiteContent;
        settings: WebsiteSettings;
        subscription: SubscriptionInfo;
        isPublished: Bool;
        createdAt: Int;
        updatedAt: Int;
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
    private stable var nextWebsiteId: Nat = 1;
    private stable var nextAssetId: Nat = 1;
    private stable var websitesEntries: [(Text, Website)] = [];
    private stable var templatesEntries: [(Text, Template)] = [];
    
    // Runtime storage
    private transient var websites = Map.HashMap<Text, Website>(0, Text.equal, Text.hash);
    private transient var templates = Map.HashMap<Text, Template>(0, Text.equal, Text.hash);
    private transient var userWebsites = Map.HashMap<Principal, [Text]>(0, Principal.equal, Principal.hash);
    
    // Initialize with default templates
    system func preupgrade() {
        websitesEntries := Iter.toArray(websites.entries());
        templatesEntries := Iter.toArray(templates.entries());
    };
    
    system func postupgrade() {
        websites := Map.fromIter(websitesEntries.vals(), websitesEntries.size(), Text.equal, Text.hash);
        templates := Map.fromIter(templatesEntries.vals(), templatesEntries.size(), Text.equal, Text.hash);
        websitesEntries := [];
        templatesEntries := [];
        
        // Initialize default templates if empty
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
                    subscription = {
                        plan = "starter";
                        status = "active";
                        expiresAt = now + (30 * 24 * 60 * 60 * 1_000_000_000); // 30 days
                        autoRenew = true;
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
        // In production, this would check subscription status
        // For now, return true for testing
        true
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
}
