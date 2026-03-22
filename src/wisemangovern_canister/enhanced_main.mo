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
import Int "mo:base/Int";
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
    
    private var domainsEntries: [(Text, DomainInfo)] = [];
    private var ownerDomainsEntries: [(Principal, [Text])] = [];
    private var _nextDomainId: Nat = 1;
    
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
    
    public shared(msg) func registerDomain(domainInfo: DomainInfo): async Result.Result<(), Text> {
        // Only the claimed owner can register a domain for themselves
        if (msg.caller != domainInfo.owner) {
            return #err("Unauthorized: caller must match domain owner");
        };
        // Check if domain already exists
        switch (domains.get(domainInfo.domain)) {
            case (?_existing) { 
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
    
    public shared(msg) func transferDomain(domain: Text, newOwner: Principal, transferType: TransferType): async Result.Result<(), Text> {
        switch (domains.get(domain)) {
            case (?domainInfo) {
                let currentOwner = domainInfo.owner;
                
                // Only the current owner can transfer
                if (msg.caller != currentOwner) {
                    return #err("Unauthorized: only domain owner can transfer");
                };
                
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
    
    public shared(msg) func batchRegisterDomains(domainList: [DomainInfo]): async BatchResult<Text> {
        let successfulBuffer = Buffer.Buffer<Text>(domainList.size());
        let failedBuffer = Buffer.Buffer<(Text, Text)>(0);
        
        for (domainInfo in domainList.vals()) {
            // Ensure caller owns all domains in batch
            if (msg.caller != domainInfo.owner) {
                failedBuffer.add((domainInfo.domain, "Unauthorized: caller must match domain owner"));
            } else {
                switch (await registerDomain(domainInfo)) {
                    case (#ok()) {
                        successfulBuffer.add(domainInfo.domain);
                    };
                    case (#err(error)) {
                        failedBuffer.add((domainInfo.domain, error));
                    };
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

    // ===== ENHANCED SEARCH FUNCTIONS =====
    
    // Revolutionary search function with proper SLD/TLD separation
    public query func searchDomains(searchTerm: Text, searchType: Text): async [{domain: Text; tld: Text; owner: Principal}] {
        let allDomains = domains.entries() |> Iter.toArray(_);
        let searchLower = Text.toLowercase(searchTerm);
        let typeUpper = Text.toUppercase(searchType);
        
        let matchedDomains = Array.mapFilter<(Text, DomainInfo), {domain: Text; tld: Text; owner: Principal}>(
            allDomains,
            func((_, domainInfo)) {
                let domainLower = Text.toLowercase(domainInfo.domain);
                let tldLower = Text.toLowercase(domainInfo.tld);
                let fullDomain = domainLower # "." # tldLower;
                
                // Handle different search types
                if (typeUpper == "EXACT") {
                    // Exact match for full domain
                    if (fullDomain == searchLower) {
                        ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                    } else { null }
                } else if (typeUpper == "SLD") {
                    // Second-level domain only
                    if (domainLower == searchLower) {
                        ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                    } else { null }
                } else if (typeUpper == "TLD") {
                    // Top-level domain only
                    if (tldLower == searchLower) {
                        ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                    } else { null }
                } else {
                    // Default: search both domain and tld (partial match)
                    if (Text.contains(domainLower, #text(searchLower)) or 
                        Text.contains(tldLower, #text(searchLower)) or
                        Text.contains(fullDomain, #text(searchLower))) {
                        ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                    } else { null }
                }
            }
        );
        
        // Return up to 50 matches
        let maxResults = if (matchedDomains.size() > 50) { 50 } else { matchedDomains.size() };
        Array.tabulate<{domain: Text; tld: Text; owner: Principal}>(maxResults, func(i) { matchedDomains[i] })
    };
    
    // Find exact domain match
    public query func findExactDomain(fullDomain: Text): async ?{domain: Text; tld: Text; owner: Principal} {
        // Parse the full domain (e.g., "polyglot.btc" -> "polyglot", "btc")
        let parsed = _parseFullDomain(fullDomain);
        switch (parsed) {
            case (?{sld; tld}) {
                let domainKey = sld # "." # tld;
                switch (domains.get(domainKey)) {
                    case (?domainInfo) {
                        ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                    };
                    case null { null };
                };
            };
            case null { null };
        };
    };
    
    // Find all domains by SLD (e.g., "polyglot" finds polyglot.btc, polyglot.com, etc.)
    public query func findDomainsBySLD(sld: Text): async [{domain: Text; tld: Text; owner: Principal}] {
        let sldLower = Text.toLowercase(sld);
        let allDomains = domains.entries() |> Iter.toArray(_);
        
        let matchedDomains = Array.mapFilter<(Text, DomainInfo), {domain: Text; tld: Text; owner: Principal}>(
            allDomains,
            func((_, domainInfo)) {
                let domainLower = Text.toLowercase(domainInfo.domain);
                if (domainLower == sldLower) {
                    ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                } else { null }
            }
        );
        matchedDomains
    };
    
    // Find all domains by TLD (e.g., "btc" finds all *.btc domains)
    public query func findDomainsByTLD(tld: Text): async [{domain: Text; tld: Text; owner: Principal}] {
        let tldLower = Text.toLowercase(tld);
        let allDomains = domains.entries() |> Iter.toArray(_);
        
        let matchedDomains = Array.mapFilter<(Text, DomainInfo), {domain: Text; tld: Text; owner: Principal}>(
            allDomains,
            func((_, domainInfo)) {
                let domainTldLower = Text.toLowercase(domainInfo.tld);
                if (domainTldLower == tldLower) {
                    ?{domain = domainInfo.domain; tld = domainInfo.tld; owner = domainInfo.owner}
                } else { null }
            }
        );
        matchedDomains
    };
    
    // Helper function to parse full domain into SLD and TLD
    private func _parseFullDomain(fullDomain: Text): ?{sld: Text; tld: Text} {
        let chars = Text.toArray(fullDomain);
        var dotIndex = -1;
        var i = 0;
        
        // Find the last dot
        for (char in chars.vals()) {
            if (char == '.') {
                dotIndex := i;
            };
            i := i + 1;
        };
        
        if (dotIndex > 0 and dotIndex < Int.abs(chars.size() - 1) and chars.size() > 0) {
            let sld = Text.fromArray(Array.subArray(chars, 0, Int.abs(dotIndex)));
            let startIndex = Int.abs(dotIndex + 1);
            let remainingSize = if (chars.size() >= startIndex) { 
                Int.abs(chars.size() - startIndex)
            } else { 0 };
            let tld = Text.fromArray(Array.subArray(chars, startIndex, remainingSize));
            ?{sld = sld; tld = tld}
        } else {
            null
        }
    };
    
    // Parse traditional DNS format (subdomain.domain.tld) for coexistence with traditional systems
    private func _parseTraditionalDNS(input: Text) : ?{subdomain: Text; domain: Text; tld: Text} {
        let parts = Text.split(input, #char('.')) |> Iter.toArray(_);
        
        if (parts.size() >= 3) {
            // Has subdomain: www.polyglot.btc -> subdomain="www", domain="polyglot", tld="btc"
            let lastIndex = Int.abs(Int.max(0, parts.size() - 1));
            let tld = parts[lastIndex];
            let domain = parts[Int.abs(Int.max(0, lastIndex - 1))];
            let subdomainParts = Array.subArray(parts, 0, Int.abs(lastIndex - 1));
            let subdomain = Text.join(".", subdomainParts.vals());
            
            ?{subdomain = subdomain; domain = domain; tld = tld}
        } else if (parts.size() == 2) {
            // No subdomain: polyglot.btc -> subdomain="", domain="polyglot", tld="btc"
            ?{subdomain = ""; domain = parts[0]; tld = parts[1]}
        } else {
            null
        }
    };
    
    // ===== COMPREHENSIVE SEARCH FUNCTION =====
    
    // Revolutionary search function with full traditional DNS support
    public query func searchDomainsAdvanced(searchTerm: Text): async [{domain: Text; tld: Text; owner: Principal; matchType: Text}] {
        let allDomains = domains.entries() |> Iter.toArray(_);
        let searchLower = Text.toLowercase(searchTerm);
        
        let matchedDomains = Array.mapFilter<(Text, DomainInfo), {domain: Text; tld: Text; owner: Principal; matchType: Text}>(
            allDomains,
            func((_, domainInfo)) {
                let domainLower = Text.toLowercase(domainInfo.domain);
                let tldLower = Text.toLowercase(domainInfo.tld);
                let fullDomainLower = domainLower # "." # tldLower;
                
                // 1. EXACT FULL DOMAIN MATCH (highest priority)
                if (fullDomainLower == searchLower or 
                    fullDomainLower == Text.trimStart(searchLower, #char('.'))) {
                    return ?{
                        domain = domainInfo.domain;
                        tld = domainInfo.tld;
                        owner = domainInfo.owner;
                        matchType = "exact_full_domain";
                    };
                };
                
                // 2. TRADITIONAL DNS FORMAT (www.domain.tld, subdomain.domain.tld)
                if (Text.contains(searchLower, #text("."))) {
                    switch(_parseTraditionalDNS(searchTerm)) {
                        case(?{subdomain; domain; tld}) {
                            if (domainLower == Text.toLowercase(domain) and tldLower == Text.toLowercase(tld)) {
                                return ?{
                                    domain = domainInfo.domain;
                                    tld = domainInfo.tld;
                                    owner = domainInfo.owner;
                                    matchType = "traditional_dns_" # subdomain;
                                };
                            };
                        };
                        case(null) {};
                    };
                };
                
                // 3. TLD-ONLY SEARCH (.btc, .com, etc.)
                if (Text.startsWith(searchLower, #text(".")) and searchLower.size() > 1) {
                    let searchTLD = Text.trimStart(searchLower, #char('.'));
                    if (tldLower == searchTLD) {
                        return ?{
                            domain = domainInfo.domain;
                            tld = domainInfo.tld;
                            owner = domainInfo.owner;
                            matchType = "tld_only";
                        };
                    };
                };
                
                // 4. SLD-ONLY SEARCH (polyglot, google, etc.)
                if (not Text.contains(searchLower, #text(".")) and domainLower == searchLower) {
                    return ?{
                        domain = domainInfo.domain;
                        tld = domainInfo.tld;
                        owner = domainInfo.owner;
                        matchType = "sld_only";
                    };
                };
                
                // 5. PARTIAL MATCH (fallback for user-friendly search)
                if (Text.contains(domainLower, #text(searchLower)) and searchLower.size() >= 3) {
                    return ?{
                        domain = domainInfo.domain;
                        tld = domainInfo.tld;
                        owner = domainInfo.owner;
                        matchType = "partial_sld";
                    };
                };
                
                return null;
            }
        );
        
        // Sort by priority: exact > traditional DNS > TLD > SLD > partial
        let priorityOrder = func(matchType: Text) : Nat {
            if (matchType == "exact_full_domain") {
                0
            } else if (Text.startsWith(matchType, #text("traditional_dns_"))) {
                1
            } else if (matchType == "tld_only") {
                2
            } else if (matchType == "sld_only") {
                3
            } else if (matchType == "partial_sld") {
                4
            } else {
                5
            }
        };
        
        let sortedDomains = Array.sort<{domain: Text; tld: Text; owner: Principal; matchType: Text}>(
            matchedDomains,
            func(a, b) = Nat.compare(priorityOrder(a.matchType), priorityOrder(b.matchType))
        );
        
        // Return first 50 matches
        let maxResults = if (sortedDomains.size() > 50) { 50 } else { sortedDomains.size() };
        Array.tabulate<{domain: Text; tld: Text; owner: Principal; matchType: Text}>(maxResults, func(i) { sortedDomains[i] })
    };

    // ===== EMERGENCY FUNCTIONS =====
    
    public query func getSystemHealth(): async Text {
        "Enhanced Domain Registry System Operational - " # Nat.toText(domains.size()) # " domains managed";
    };
    
    public query func getVersion(): async Text {
        "WisemanGovern Enhanced v2.0 - Domain Registry System";
    };
}
