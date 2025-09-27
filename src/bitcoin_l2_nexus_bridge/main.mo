import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Buffer "mo:base/Buffer";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Debug "mo:base/Debug";

/**
 * BITCOIN L2 NEXUS ORDINALS BRIDGE
 * 
 * Enables NEXUS ORDINALS on your Bitcoin Layer 2 platform
 * Developers can build, mint, and trade ordinals natively on your L2
 * Full integration with Polyglot.fi ecosystem
 */
actor BitcoinL2NexusBridge {

    // ============== TYPE DEFINITIONS ==============
    
    public type L2Asset = {
        #BTC_L2;     // Native Bitcoin L2
        #ETH_L2;     // Ethereum on L2
        #USDC_L2;    // USDC on L2
        #POLY_L2;    // POLY token on L2
        #CUSTOM;     // Custom L2 tokens
    };
    
    public type L2InscriptionData = {
        l2TxHash: Text;           // L2 transaction hash
        l2BlockHeight: Nat;       // L2 block height
        l2Address: Text;          // L2 wallet address
        inscriptionSize: Nat;     // Content size
        contentType: Text;        // MIME type
        contentHash: Text;        // Content hash
        gasFee: Nat;             // L2 gas fee (much cheaper!)
        timestamp: Int;           // Inscription time
        bridgeStatus: Text;       // "l2_only", "bridged_ic", "bridged_btc"
    };
    
    public type L2NexusOrdinal = {
        // Core Identity
        id: Nat;
        owner: Text;              // L2 address
        icOwner: ?Principal;      // IC principal if bridged
        
        // L2 Specific Data
        l2Inscription: L2InscriptionData;
        l2Collection: ?Text;
        
        // Content & Metadata
        name: Text;
        description: Text;
        imageUrl: Text;
        attributes: [(Text, Text)];
        
        // L2 Features
        stakingRewards: [(L2Asset, Nat)];
        tradingHistory: [L2Trade];
        domainBinding: ?Text;     // Bind to .btc domains
        
        // Developer Platform Integration
        developerApp: ?Text;      // Which L2 app created this
        customLogic: ?Text;       // Custom smart contract logic
        apiEndpoints: [Text];     // L2 API endpoints
        
        // Cross-Chain Capabilities
        bridgedToIC: Bool;
        bridgedToBTC: Bool;
        crossChainRoutes: [Text];
        
        // Statistics
        mintTimestamp: Int;
        lastActivity: Int;
        l2Transactions: Nat;
    };
    
    public type L2Trade = {
        ordinalId: Nat;
        fromAddress: Text;
        toAddress: Text;
        price: Nat;
        asset: L2Asset;
        l2TxHash: Text;
        timestamp: Int;
        tradingFees: Nat;
    };
    
    public type L2DeveloperApp = {
        appId: Text;
        name: Text;
        developer: Text;         // L2 address
        description: Text;
        apiEndpoint: Text;
        customFeatures: [Text];
        totalOrdinals: Nat;
        verified: Bool;
        integrationLevel: Text;  // "basic", "advanced", "premium"
    };
    
    public type BridgeRequest = {
        ordinalId: Nat;
        fromChain: Text;         // "l2", "ic", "btc"
        toChain: Text;
        requestor: Text;
        timestamp: Int;
        status: Text;            // "pending", "processing", "completed", "failed"
    };

    // ============== STATE VARIABLES ==============
    
    private stable var nextOrdinalId: Nat = 1;
    private stable var nextAppId: Nat = 1;
    
    // L2 Ordinals storage
    private stable var l2OrdinalsEntries: [(Nat, L2NexusOrdinal)] = [];
    private stable var developerAppsEntries: [(Text, L2DeveloperApp)] = [];
    private stable var bridgeRequestsEntries: [(Text, BridgeRequest)] = [];
    
    // Indexes
    private stable var ownerIndexEntries: [(Text, [Nat])] = [];
    private stable var appIndexEntries: [(Text, [Nat])] = [];
    private stable var domainIndexEntries: [(Text, [Nat])] = [];
    
    // Statistics
    private stable var totalL2Volume: [(L2Asset, Nat)] = [];
    private stable var totalL2Transactions: Nat = 0;
    private stable var activeDevelopers: Nat = 0;
    private stable var bridgeTransactions: Nat = 0;
    
    // Initialize HashMaps
    private var l2Ordinals = HashMap.HashMap<Nat, L2NexusOrdinal>(1000, Nat.equal, func(n: Nat) : Nat32 { Nat32.fromNat(n) });
    private var developerApps = HashMap.HashMap<Text, L2DeveloperApp>(100, Text.equal, Text.hash);
    private var bridgeRequests = HashMap.HashMap<Text, BridgeRequest>(500, Text.equal, Text.hash);
    
    private var ownerIndex = HashMap.HashMap<Text, [Nat]>(500, Text.equal, Text.hash);
    private var appIndex = HashMap.HashMap<Text, [Nat]>(100, Text.equal, Text.hash);
    private var domainIndex = HashMap.HashMap<Text, [Nat]>(200, Text.equal, Text.hash);

    // ============== L2 DEVELOPER PLATFORM ==============
    
    /**
     * Register a developer application on Bitcoin L2
     * Developers can build custom ordinal experiences
     */
    public func registerDeveloperApp(
        appName: Text,
        developer: Text,        // L2 address
        description: Text,
        apiEndpoint: Text,
        customFeatures: [Text]
    ) : async Result.Result<Text, Text> {
        
        let appId = "l2_app_" # Nat.toText(nextAppId);
        
        let app: L2DeveloperApp = {
            appId = appId;
            name = appName;
            developer = developer;
            description = description;
            apiEndpoint = apiEndpoint;
            customFeatures = customFeatures;
            totalOrdinals = 0;
            verified = false;  // Requires verification
            integrationLevel = "basic";
        };
        
        developerApps.put(appId, app);
        nextAppId += 1;
        activeDevelopers += 1;
        
        #ok(appId)
    };
    
    /**
     * Mint NEXUS ORDINAL directly on Bitcoin L2
     * Much cheaper gas fees than mainnet Bitcoin!
     */
    public func mintL2NexusOrdinal(
        owner: Text,              // L2 address
        appId: ?Text,            // Developer app ID
        name: Text,
        description: Text,
        imageUrl: Text,
        content: [Nat8],
        contentType: Text,
        domainBinding: ?Text,
        customLogic: ?Text       // Custom smart contract logic
    ) : async Result.Result<Nat, Text> {
        
        try {
            // Create L2 inscription (much cheaper than Bitcoin mainnet!)
            let l2Inscription = await createL2Inscription(
                content,
                contentType,
                owner
            );
            
            // Generate content hash
            let contentHash = await generateContentHash(content);
            
            // Create L2 Nexus Ordinal
            let l2Ordinal: L2NexusOrdinal = {
                // Core Identity
                id = nextOrdinalId;
                owner = owner;
                icOwner = null;  // Set when bridged to IC
                
                // L2 Specific Data
                l2Inscription = l2Inscription;
                l2Collection = appId;
                
                // Content & Metadata
                name = name;
                description = description;
                imageUrl = imageUrl;
                attributes = [];
                
                // L2 Features
                stakingRewards = [];
                tradingHistory = [];
                domainBinding = domainBinding;
                
                // Developer Platform Integration
                developerApp = appId;
                customLogic = customLogic;
                apiEndpoints = switch (appId) {
                    case (?id) {
                        switch (developerApps.get(id)) {
                            case (?app) { [app.apiEndpoint] };
                            case null { [] };
                        }
                    };
                    case null { [] };
                };
                
                // Cross-Chain Capabilities
                bridgedToIC = false;
                bridgedToBTC = false;
                crossChainRoutes = [];
                
                // Statistics
                mintTimestamp = Time.now();
                lastActivity = Time.now();
                l2Transactions = 1;  // Minting counts as first transaction
            };
            
            // Store ordinal
            l2Ordinals.put(nextOrdinalId, l2Ordinal);
            
            // Update indexes
            await updateOwnerIndex(owner, nextOrdinalId);
            
            switch (appId) {
                case (?id) { 
                    await updateAppIndex(id, nextOrdinalId);
                    await incrementAppOrdinalCount(id);
                };
                case null {};
            };
            
            switch (domainBinding) {
                case (?domain) { await updateDomainIndex(domain, nextOrdinalId) };
                case null {};
            };
            
            // Update statistics
            nextOrdinalId += 1;
            totalL2Transactions += 1;
            
            #ok(nextOrdinalId - 1)
            
        } catch (error) {
            #err("Failed to mint L2 Nexus Ordinal: " # debug_show(error))
        }
    };
    
    /**
     * Bridge L2 Nexus Ordinal to Internet Computer
     * Get full DeFi capabilities on IC!
     */
    public func bridgeToIC(
        ordinalId: Nat,
        icPrincipal: Principal,
        requestor: Text
    ) : async Result.Result<Text, Text> {
        
        switch (l2Ordinals.get(ordinalId)) {
            case null { #err("L2 Ordinal not found") };
            case (?ordinal) {
                if (ordinal.owner != requestor) {
                    return #err("Only owner can bridge ordinal");
                };
                
                if (ordinal.bridgedToIC) {
                    return #err("Already bridged to IC");
                };
                
                // Create bridge request
                let bridgeId = "bridge_" # Nat.toText(ordinalId) # "_" # Nat.toText(Int.abs(Time.now()));
                let bridgeRequest: BridgeRequest = {
                    ordinalId = ordinalId;
                    fromChain = "l2";
                    toChain = "ic";
                    requestor = requestor;
                    timestamp = Time.now();
                    status = "processing";
                };
                
                bridgeRequests.put(bridgeId, bridgeRequest);
                
                // Update ordinal as bridged
                let updatedOrdinal = {
                    ordinal with 
                    bridgedToIC = true;
                    icOwner = ?icPrincipal;
                    lastActivity = Time.now();
                    crossChainRoutes = Array.append(ordinal.crossChainRoutes, ["ic"]);
                };
                
                l2Ordinals.put(ordinalId, updatedOrdinal);
                
                // Update statistics
                bridgeTransactions += 1;
                
                // TODO: Call IC Nexus Ordinals canister to create representation
                
                #ok(bridgeId)
            };
        }
    };
    
    /**
     * Bridge to Bitcoin mainnet (for ultimate security)
     */
    public func bridgeToBitcoin(
        ordinalId: Nat,
        btcAddress: Text,
        requestor: Text
    ) : async Result.Result<Text, Text> {
        
        switch (l2Ordinals.get(ordinalId)) {
            case null { #err("L2 Ordinal not found") };
            case (?ordinal) {
                if (ordinal.owner != requestor) {
                    return #err("Only owner can bridge ordinal");
                };
                
                if (ordinal.bridgedToBTC) {
                    return #err("Already bridged to Bitcoin");
                };
                
                // Create bridge request for Bitcoin mainnet
                let bridgeId = "btc_bridge_" # Nat.toText(ordinalId) # "_" # Nat.toText(Int.abs(Time.now()));
                let bridgeRequest: BridgeRequest = {
                    ordinalId = ordinalId;
                    fromChain = "l2";
                    toChain = "btc";
                    requestor = requestor;
                    timestamp = Time.now();
                    status = "processing";
                };
                
                bridgeRequests.put(bridgeId, bridgeRequest);
                
                // Update ordinal
                let updatedOrdinal = {
                    ordinal with 
                    bridgedToBTC = true;
                    lastActivity = Time.now();
                    crossChainRoutes = Array.append(ordinal.crossChainRoutes, ["btc"]);
                };
                
                l2Ordinals.put(ordinalId, updatedOrdinal);
                
                bridgeTransactions += 1;
                
                #ok(bridgeId)
            };
        }
    };
    
    // ============== L2 TRADING SYSTEM ==============
    
    /**
     * Trade ordinals on L2 with cheap fees
     */
    public func tradeL2Ordinal(
        ordinalId: Nat,
        fromAddress: Text,
        toAddress: Text,
        price: Nat,
        asset: L2Asset,
        l2TxHash: Text
    ) : async Result.Result<Text, Text> {
        
        switch (l2Ordinals.get(ordinalId)) {
            case null { #err("L2 Ordinal not found") };
            case (?ordinal) {
                if (ordinal.owner != fromAddress) {
                    return #err("Seller does not own ordinal");
                };
                
                // Create trade record
                let trade: L2Trade = {
                    ordinalId = ordinalId;
                    fromAddress = fromAddress;
                    toAddress = toAddress;
                    price = price;
                    asset = asset;
                    l2TxHash = l2TxHash;
                    timestamp = Time.now();
                    tradingFees = price / 40;  // 2.5% fee
                };
                
                // Update ordinal owner and trading history
                let updatedTradingHistory = Array.append(ordinal.tradingHistory, [trade]);
                let updatedOrdinal = {
                    ordinal with 
                    owner = toAddress;
                    tradingHistory = updatedTradingHistory;
                    lastActivity = Time.now();
                    l2Transactions = ordinal.l2Transactions + 1;
                };
                
                l2Ordinals.put(ordinalId, updatedOrdinal);
                
                // Update indexes
                await updateOwnerIndex(toAddress, ordinalId);
                await removeFromOwnerIndex(fromAddress, ordinalId);
                
                // Update volume statistics
                await updateL2Volume(asset, price);
                totalL2Transactions += 1;
                
                #ok("Trade completed: " # l2TxHash)
            };
        }
    };
    
    // ============== DOMAIN INTEGRATION ==============
    
    /**
     * Bind L2 ordinal to domain from Polyglot.fi ecosystem
     */
    public func bindL2OrdinalToDomain(
        ordinalId: Nat,
        domain: Text,
        owner: Text
    ) : async Result.Result<Text, Text> {
        
        switch (l2Ordinals.get(ordinalId)) {
            case null { #err("L2 Ordinal not found") };
            case (?ordinal) {
                if (ordinal.owner != owner) {
                    return #err("Only owner can bind to domain");
                };
                
                // TODO: Verify domain ownership with PolyArt
                
                let updatedOrdinal = {
                    ordinal with 
                    domainBinding = ?domain;
                    lastActivity = Time.now();
                };
                
                l2Ordinals.put(ordinalId, updatedOrdinal);
                await updateDomainIndex(domain, ordinalId);
                
                #ok("L2 Ordinal #" # Nat.toText(ordinalId) # " bound to domain " # domain)
            };
        }
    };
    
    // ============== QUERY FUNCTIONS ==============
    
    /**
     * Get all L2 ordinals by owner
     */
    public query func getL2OrdinalsByOwner(owner: Text) : async [L2NexusOrdinal] {
        let ownedIds = switch (ownerIndex.get(owner)) {
            case null { [] };
            case (?ids) { ids };
        };
        
        let results = Buffer.Buffer<L2NexusOrdinal>(ownedIds.size());
        for (id in ownedIds.vals()) {
            switch (l2Ordinals.get(id)) {
                case null {};
                case (?ordinal) { results.add(ordinal) };
            };
        };
        
        Buffer.toArray(results)
    };
    
    /**
     * Get ordinals by developer app
     */
    public query func getOrdinalsByApp(appId: Text) : async [L2NexusOrdinal] {
        let appIds = switch (appIndex.get(appId)) {
            case null { [] };
            case (?ids) { ids };
        };
        
        let results = Buffer.Buffer<L2NexusOrdinal>(appIds.size());
        for (id in appIds.vals()) {
            switch (l2Ordinals.get(id)) {
                case null {};
                case (?ordinal) { results.add(ordinal) };
            };
        };
        
        Buffer.toArray(results)
    };
    
    /**
     * Get all developer apps
     */
    public query func getAllDeveloperApps() : async [L2DeveloperApp] {
        let results = Buffer.Buffer<L2DeveloperApp>(developerApps.size());
        for ((_, app) in developerApps.entries()) {
            results.add(app);
        };
        Buffer.toArray(results)
    };
    
    /**
     * Get L2 ecosystem statistics
     */
    public query func getL2EcosystemStats() : async {
        totalOrdinals: Nat;
        totalVolume: [(L2Asset, Nat)];
        totalTransactions: Nat;
        activeDevelopers: Nat;
        bridgeTransactions: Nat;
        uniqueOwners: Nat;
    } {
        {
            totalOrdinals = l2Ordinals.size();
            totalVolume = totalL2Volume;
            totalTransactions = totalL2Transactions;
            activeDevelopers = activeDevelopers;
            bridgeTransactions = bridgeTransactions;
            uniqueOwners = ownerIndex.size();
        }
    };
    
    // ============== HELPER FUNCTIONS ==============
    
    private func createL2Inscription(
        content: [Nat8],
        contentType: Text,
        owner: Text
    ) : async L2InscriptionData {
        
        let timestamp = Time.now();
        let contentHash = await generateContentHash(content);
        
        // Simulate L2 inscription (much cheaper than Bitcoin mainnet!)
        let l2TxHash = "l2_tx_" # Nat.toText(Int.abs(timestamp));
        let l2BlockHeight = Int.abs(timestamp) % 100000;
        let gasFee = content.size() / 10;  // Much cheaper on L2!
        
        {
            l2TxHash = l2TxHash;
            l2BlockHeight = l2BlockHeight;
            l2Address = owner;
            inscriptionSize = content.size();
            contentType = contentType;
            contentHash = contentHash;
            gasFee = gasFee;
            timestamp = timestamp;
            bridgeStatus = "l2_only";
        }
    };
    
    private func generateContentHash(content: [Nat8]) : async Text {
        let timestamp = Time.now();
        let size = content.size();
        "l2_hash_" # Nat.toText(size) # "_" # Nat.toText(Int.abs(timestamp))
    };
    
    private func updateOwnerIndex(owner: Text, ordinalId: Nat) : async () {
        let currentIds = switch (ownerIndex.get(owner)) {
            case null { [] };
            case (?ids) { ids };
        };
        ownerIndex.put(owner, Array.append(currentIds, [ordinalId]));
    };
    
    private func removeFromOwnerIndex(owner: Text, ordinalId: Nat) : async () {
        switch (ownerIndex.get(owner)) {
            case null {};
            case (?ids) {
                let newIds = Array.filter<Nat>(ids, func(id) { id != ordinalId });
                ownerIndex.put(owner, newIds);
            };
        };
    };
    
    private func updateAppIndex(appId: Text, ordinalId: Nat) : async () {
        let currentIds = switch (appIndex.get(appId)) {
            case null { [] };
            case (?ids) { ids };
        };
        appIndex.put(appId, Array.append(currentIds, [ordinalId]));
    };
    
    private func updateDomainIndex(domain: Text, ordinalId: Nat) : async () {
        let currentIds = switch (domainIndex.get(domain)) {
            case null { [] };
            case (?ids) { ids };
        };
        domainIndex.put(domain, Array.append(currentIds, [ordinalId]));
    };
    
    private func incrementAppOrdinalCount(appId: Text) : async () {
        switch (developerApps.get(appId)) {
            case null {};
            case (?app) {
                let updatedApp = {
                    app with 
                    totalOrdinals = app.totalOrdinals + 1;
                };
                developerApps.put(appId, updatedApp);
            };
        };
    };
    
    private func updateL2Volume(asset: L2Asset, amount: Nat) : async () {
        // Update volume tracking for L2 assets
        let currentVolume = Array.find<(L2Asset, Nat)>(
            totalL2Volume,
            func((a, _)) { a == asset }
        );
        
        switch (currentVolume) {
            case null {
                totalL2Volume := Array.append(totalL2Volume, [(asset, amount)]);
            };
            case (?(a, existing)) {
                totalL2Volume := Array.map<(L2Asset, Nat), (L2Asset, Nat)>(
                    totalL2Volume,
                    func((assetType, vol)) {
                        if (assetType == asset) { (assetType, vol + amount) }
                        else { (assetType, vol) }
                    }
                );
            };
        };
    };
    
    // ============== SYSTEM UPGRADE FUNCTIONS ==============
    
    system func preupgrade() {
        l2OrdinalsEntries := l2Ordinals.entries() |> Iter.toArray(_);
        developerAppsEntries := developerApps.entries() |> Iter.toArray(_);
        bridgeRequestsEntries := bridgeRequests.entries() |> Iter.toArray(_);
        ownerIndexEntries := ownerIndex.entries() |> Iter.toArray(_);
        appIndexEntries := appIndex.entries() |> Iter.toArray(_);
        domainIndexEntries := domainIndex.entries() |> Iter.toArray(_);
    };
    
    system func postupgrade() {
        l2Ordinals := HashMap.fromIter(l2OrdinalsEntries.vals(), l2OrdinalsEntries.size(), Nat.equal, func(n: Nat) : Nat32 { Nat32.fromNat(n) });
        developerApps := HashMap.fromIter(developerAppsEntries.vals(), developerAppsEntries.size(), Text.equal, Text.hash);
        bridgeRequests := HashMap.fromIter(bridgeRequestsEntries.vals(), bridgeRequestsEntries.size(), Text.equal, Text.hash);
        ownerIndex := HashMap.fromIter(ownerIndexEntries.vals(), ownerIndexEntries.size(), Text.equal, Text.hash);
        appIndex := HashMap.fromIter(appIndexEntries.vals(), appIndexEntries.size(), Text.equal, Text.hash);
        domainIndex := HashMap.fromIter(domainIndexEntries.vals(), domainIndexEntries.size(), Text.equal, Text.hash);
        
        // Clear entries
        l2OrdinalsEntries := [];
        developerAppsEntries := [];
        bridgeRequestsEntries := [];
        ownerIndexEntries := [];
        appIndexEntries := [];
        domainIndexEntries := [];
    };
}
