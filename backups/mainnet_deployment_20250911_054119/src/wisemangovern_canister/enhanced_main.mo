// ENHANCED WISEMANGOVERN CANISTER WITH DOMAIN REGISTRY
// Revolutionary Domain Management System for Polyglot.btc Ecosystem
// Manages 2,134+ Domain Empire with Backup & Recovery

import Map "mo:base/HashMap";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Nat "mo:base/Nat";
import Buffer "mo:base/Buffer";
import Iter "mo:base/Iter";
import Debug "mo:base/Debug";
import Option "mo:base/Option";

persistent actor WisemanGovernEnhanced {
    
    // ===== TYPE DEFINITIONS =====
    
    public type DomainInfo = {
        domain: Text;           // "stake.btc"
        tld: Text;             // "btc"
        owner: Principal;       // Current owner
        registeredAt: Int;      // Timestamp
        expiresAt: ?Int;        // Optional expiry (null for lifetime)
        isLifetime: Bool;       // Lifetime ownership flag
        metadata: DomainMetadata;
        transferHistory: [TransferRecord];
    };
    
    public type DomainMetadata = {
        name: Text;            // "Stake.btc - Universal Staking"
        description: Text;      // Domain description
        image_url: Text;        // Domain logo/image
        website_url: ?Text;     // Associated website
        social_links: [(Text, Text)]; // Social media links
        tags: [Text];          // Category tags
        purchase_price: Nat;    // Original purchase price
        market_value: ?Nat;     // Current market value estimate
    };
    
    public type TransferRecord = {
        fromOwner: Principal;
        toOwner: Principal;
        timestamp: Int;
        txHash: ?Text;         // Transaction hash if applicable
        transferType: TransferType;
    };
    
    public type TransferType = {
        #Sale: Nat;           // Sale price
        #Transfer;            // Free transfer
        #Gift;                // Gift transfer
        #Inheritance;         // Estate transfer
    };
    
    public type BatchResult<T> = {
        successful: [T];
        failed: [(Text, Text)]; // (item, error_message)
    };
    
    public type PortfolioStats = {
        totalDomains: Nat;
        lifetimeDomains: Nat;
        expiringDomains: Nat;
        totalValue: Nat;
        topTLDs: [(Text, Nat)];        // (TLD, count)
        recentActivity: [TransferRecord];
    };
    
    // ===== STABLE STORAGE =====
    
    private stable var domainsEntries: [(Text, DomainInfo)] = [];
    private stable var ownerDomainsEntries: [(Principal, [Text])] = [];
    private stable var nextDomainId: Nat = 1;
    
    // ===== RUNTIME STORAGE =====
    
    private transient var domains = Map.HashMap<Text, DomainInfo>(0, Text.equal, Text.hash);
    private transient var ownerDomains = Map.HashMap<Principal, [Text]>(0, Principal.equal, Principal.hash);
    
    // ===== SYSTEM FUNCTIONS =====
    
    system func preupgrade() {
        domainsEntries := Iter.toArray(domains.entries());
        ownerDomainsEntries := Iter.toArray(ownerDomains.entries());
    };
    
    system func postupgrade() {
        domains := Map.fromIter(domainsEntries.vals(), domainsEntries.size(), Text.equal, Text.hash);
        ownerDomains := Map.fromIter(ownerDomainsEntries.vals(), ownerDomainsEntries.size(), Principal.equal, Principal.hash);
        domainsEntries := [];
        ownerDomainsEntries := [];
    };
    
    // ===== CORE DOMAIN OWNERSHIP QUERIES =====
    
    public query func getDomainOwner(domain: Text): async ?Principal {
        switch (domains.get(domain)) {
            case (?domainInfo) { ?domainInfo.owner };
            case null { null };
        };
    };
    
    public query func getDomainInfo(domain: Text): async ?DomainInfo {
        domains.get(domain);
    };
    
    public query func getAllDomainsBy(owner: Principal): async [DomainInfo] {
        switch (ownerDomains.get(owner)) {
            case (?domainList) {
                let buffer = Buffer.Buffer<DomainInfo>(domainList.size());
                for (domain in domainList.vals()) {
                    switch (domains.get(domain)) {
                        case (?domainInfo) { buffer.add(domainInfo) };
                        case null {};
                    };
                };
                Buffer.toArray(buffer);
            };
            case null { [] };
        };
    };
    
    public query func getTotalDomains(): async Nat {
        domains.size();
    };
    
    public query func getDomainCount(owner: Principal): async Nat {
        switch (ownerDomains.get(owner)) {
            case (?domainList) { domainList.size() };
            case null { 0 };
        };
    };
    
    // ===== DOMAIN VERIFICATION =====
    
    public query func verifyDomainOwnership(domain: Text, owner: Principal): async Bool {
        switch (domains.get(domain)) {
            case (?domainInfo) { Principal.equal(domainInfo.owner, owner) };
            case null { false };
        };
    };
    
    public query func batchDomainCheck(domainList: [Text]): async [(Text, ?Principal)] {
        let buffer = Buffer.Buffer<(Text, ?Principal)>(domainList.size());
        for (domain in domainList.vals()) {
            let owner = switch (domains.get(domain)) {
                case (?domainInfo) { ?domainInfo.owner };
                case null { null };
            };
            buffer.add((domain, owner));
        };
        Buffer.toArray(buffer);
    };
    
    public query func batchVerifyOwnership(domainList: [Text], owner: Principal): async [(Text, Bool)] {
        let buffer = Buffer.Buffer<(Text, Bool)>(domainList.size());
        for (domain in domainList.vals()) {
            let isOwner = switch (domains.get(domain)) {
                case (?domainInfo) { Principal.equal(domainInfo.owner, owner) };
                case null { false };
            };
            buffer.add((domain, isOwner));
        };
        Buffer.toArray(buffer);
    };
    
    // ===== DOMAIN OPERATIONS =====
    
    public func registerDomain(domainInfo: DomainInfo): async Result.Result<(), Text> {
        // Check if domain already exists
        switch (domains.get(domainInfo.domain)) {
            case (?existing) { 
                #err("Domain already registered: " # domainInfo.domain);
            };
            case null {
                // Register domain
                domains.put(domainInfo.domain, domainInfo);
                
                // Update owner's domain list
                let currentDomains = switch (ownerDomains.get(domainInfo.owner)) {
                    case (?existing) { existing };
                    case null { [] };
                };
                let newDomains = Array.append<Text>(currentDomains, [domainInfo.domain]);
                ownerDomains.put(domainInfo.owner, newDomains);
                
                Debug.print("✅ Domain registered: " # domainInfo.domain);
                #ok();
            };
        };
    };
    
    public func transferDomain(domain: Text, newOwner: Principal, transferType: TransferType): async Result.Result<(), Text> {
        switch (domains.get(domain)) {
            case (?domainInfo) {
                let currentOwner = domainInfo.owner;
                
                // Create transfer record
                let transferRecord: TransferRecord = {
                    fromOwner = currentOwner;
                    toOwner = newOwner;
                    timestamp = Time.now();
                    txHash = null;
                    transferType = transferType;
                };
                
                // Update domain info with new owner and transfer history
                let updatedHistory = Array.append<TransferRecord>(domainInfo.transferHistory, [transferRecord]);
                let updatedDomain: DomainInfo = {
                    domain = domainInfo.domain;
                    tld = domainInfo.tld;
                    owner = newOwner;
                    registeredAt = domainInfo.registeredAt;
                    expiresAt = domainInfo.expiresAt;
                    isLifetime = domainInfo.isLifetime;
                    metadata = domainInfo.metadata;
                    transferHistory = updatedHistory;
                };
                
                domains.put(domain, updatedDomain);
                
                // Update owner mappings
                _removeDomainFromOwner(currentOwner, domain);
                _addDomainToOwner(newOwner, domain);
                
                Debug.print("✅ Domain transferred: " # domain # " from " # Principal.toText(currentOwner) # " to " # Principal.toText(newOwner));
                #ok();
            };
            case null {
                #err("Domain not found: " # domain);
            };
        };
    };
    
    // ===== BATCH OPERATIONS =====
    
    public func batchRegisterDomains(domainList: [DomainInfo]): async BatchResult<Text> {
        let successfulBuffer = Buffer.Buffer<Text>(domainList.size());
        let failedBuffer = Buffer.Buffer<(Text, Text)>(0);
        
        for (domainInfo in domainList.vals()) {
            switch (await registerDomain(domainInfo)) {
                case (#ok()) {
                    successfulBuffer.add(domainInfo.domain);
                };
                case (#err(error)) {
                    failedBuffer.add((domainInfo.domain, error));
                };
            };
        };
        
        {
            successful = Buffer.toArray(successfulBuffer);
            failed = Buffer.toArray(failedBuffer);
        };
    };
    
    // ===== PORTFOLIO MANAGEMENT =====
    
    public func getPortfolioStats(owner: Principal): async PortfolioStats {
        let userDomainsList = switch (ownerDomains.get(owner)) {
            case (?domainNames) {
                Array.mapFilter<Text, DomainInfo>(domainNames, func(name) {
                    domains.get(name)
                })
            };
            case null { [] };
        };
        
        let totalDomains = userDomainsList.size();
        
        var lifetimeDomains = 0;
        var expiringDomains = 0;
        var totalValue: Nat = 0;
        let tldMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
        let recentTransfers = Buffer.Buffer<TransferRecord>(10);
        
        let currentTime = Time.now();
        let thirtyDaysInNanos = 30 * 24 * 60 * 60 * 1_000_000_000;
        
        for (domainInfo in userDomainsList.vals()) {
            // Count lifetime domains
            if (domainInfo.isLifetime) {
                lifetimeDomains += 1;
            };
            
            // Count expiring domains (within 30 days)
            switch (domainInfo.expiresAt) {
                case (?expiry) {
                    if (expiry - currentTime < thirtyDaysInNanos) {
                        expiringDomains += 1;
                    };
                };
                case null {};
            };
            
            // Calculate total value
            totalValue += domainInfo.metadata.purchase_price;
            
            // Count TLDs
            let currentCount = Option.get(tldMap.get(domainInfo.tld), 0);
            tldMap.put(domainInfo.tld, currentCount + 1);
            
            // Collect recent transfers
            for (transfer in domainInfo.transferHistory.vals()) {
                if (currentTime - transfer.timestamp < thirtyDaysInNanos and recentTransfers.size() < 10) {
                    recentTransfers.add(transfer);
                };
            };
        };
        
        // Convert TLD map to sorted array
        let tldEntries = Iter.toArray(tldMap.entries());
        let sortedTLDs = Array.sort<(Text, Nat)>(tldEntries, func(a, b) = 
            if (a.1 > b.1) { #less } else if (a.1 < b.1) { #greater } else { #equal }
        );
        
        {
            totalDomains = totalDomains;
            lifetimeDomains = lifetimeDomains;
            expiringDomains = expiringDomains;
            totalValue = totalValue;
            topTLDs = Array.take<(Text, Nat)>(sortedTLDs, 10);
            recentActivity = Buffer.toArray(recentTransfers);
        };
    };
    
    // ===== CELEBRITY & PREMIUM DOMAINS =====
    
    public query func getCelebrityDomains(): async [DomainInfo] {
        let celebrityDomains = ["satoshi.btc", "saylor.btc", "dorsey.btc", "thiel.btc", "wozniak.btc", "musk.btc", "gates.btc", "bezos.btc", "buffett.btc", "vitalik.btc"];
        let buffer = Buffer.Buffer<DomainInfo>(celebrityDomains.size());
        
        for (domain in celebrityDomains.vals()) {
            switch (domains.get(domain)) {
                case (?domainInfo) { buffer.add(domainInfo) };
                case null {};
            };
        };
        
        Buffer.toArray(buffer);
    };
    
    // ===== CRITICAL DOMAIN VERIFICATION =====
    
    public query func getCriticalDomains(): async [DomainInfo] {
        let criticalDomains = ["stake.btc", "swap.btc", "voice.btc", "create.btc", "gaming.btc", "polyglot.btc"];
        let buffer = Buffer.Buffer<DomainInfo>(criticalDomains.size());
        
        for (domain in criticalDomains.vals()) {
            switch (domains.get(domain)) {
                case (?domainInfo) { buffer.add(domainInfo) };
                case null {};
            };
        };
        
        Buffer.toArray(buffer);
    };
    
    // ===== HELPER FUNCTIONS =====
    
    private func _removeDomainFromOwner(owner: Principal, domain: Text) {
        switch (ownerDomains.get(owner)) {
            case (?domainList) {
                let filteredDomains = Array.filter<Text>(domainList, func(d) = not Text.equal(d, domain));
                ownerDomains.put(owner, filteredDomains);
            };
            case null {};
        };
    };
    
    private func _addDomainToOwner(owner: Principal, domain: Text) {
        let currentDomains = switch (ownerDomains.get(owner)) {
            case (?existing) { existing };
            case null { [] };
        };
        let newDomains = Array.append<Text>(currentDomains, [domain]);
        ownerDomains.put(owner, newDomains);
    };
    
    // ===== EMERGENCY FUNCTIONS =====
    
    public query func getSystemHealth(): async Text {
        "Enhanced Domain Registry System Operational - " # Nat.toText(domains.size()) # " domains managed";
    };
    
    public query func getVersion(): async Text {
        "WisemanGovern Enhanced v2.0 - Domain Registry System";
    };
}
