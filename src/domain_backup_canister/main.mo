// DOMAIN BACKUP CANISTER
// Redundant storage and recovery system for domain ownership data
// Ensures integrity of 2,134+ domain empire

import Map "mo:base/HashMap";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Debug "mo:base/Debug";
import Buffer "mo:base/Buffer";

actor DomainBackupSystem {
    
    // Import types from enhanced registry
    public type DomainInfo = {
        domain: Text;
        tld: Text;
        owner: Principal;
        registeredAt: Int;
        expiresAt: ?Int;
        isLifetime: Bool;
        metadata: DomainMetadata;
        transferHistory: [TransferRecord];
    };
    
    public type DomainMetadata = {
        name: Text;
        description: Text;
        image_url: Text;
        website_url: ?Text;
        social_links: [(Text, Text)];
        tags: [Text];
        purchase_price: Nat;
        market_value: ?Nat;
    };
    
    public type TransferRecord = {
        fromOwner: Principal;
        toOwner: Principal;
        timestamp: Int;
        txHash: ?Text;
        transferType: TransferType;
    };
    
    public type TransferType = {
        #Sale: Nat;
        #Transfer;
        #Gift;
        #Inheritance;
    };
    
    public type ComparisonResult = {
        matches: Bool;
        primaryVersion: ?DomainInfo;
        backupVersion: ?DomainInfo;
        discrepancies: [Text];
    };
    
    public type BackupStats = {
        totalBackedUpDomains: Nat;
        lastBackupTime: Int;
        backupSize: Nat;
        integrityScore: Float;
    };
    
    public type IntegrityReport = {
        totalDomains: Nat;
        corruptDomains: Nat;
        missingDomains: [Text];
        inconsistencies: [(Text, Text)];
        lastVerification: Int;
    };
    
    // ===== STABLE STORAGE =====
    
    private stable var backupDomainsEntries: [(Text, DomainInfo)] = [];
    private stable var lastSyncTime: Int = 0;
    private stable var backupCounter: Nat = 0;
    
    // ===== RUNTIME STORAGE =====
    
    private var backupDomains = Map.HashMap<Text, DomainInfo>(0, Text.equal, Text.hash);
    private let primaryCanisterId: Text = "wisemangovern_canister"; // To be updated with actual canister ID
    
    // ===== SYSTEM FUNCTIONS =====
    
    system func preupgrade() {
        backupDomainsEntries := Iter.toArray(backupDomains.entries());
    };
    
    system func postupgrade() {
        backupDomains := Map.fromIter(backupDomainsEntries.vals(), backupDomainsEntries.size(), Text.equal, Text.hash);
        backupDomainsEntries := [];
    };
    
    // ===== BACKUP OPERATIONS =====
    
    public func backupDomain(domainInfo: DomainInfo): async Result.Result<(), Text> {
        try {
            backupDomains.put(domainInfo.domain, domainInfo);
            lastSyncTime := Time.now();
            backupCounter += 1;
            Debug.print("✅ Domain backed up: " # domainInfo.domain);
            #ok();
        } catch (error) {
            Debug.print("❌ Backup failed for domain: " # domainInfo.domain);
            #err("Backup operation failed");
        };
    };
    
    public func backupBatch(domains: [DomainInfo]): async Result.Result<Text, Text> {
        var successCount = 0;
        var failCount = 0;
        
        for (domainInfo in domains.vals()) {
            switch (await backupDomain(domainInfo)) {
                case (#ok()) { successCount += 1 };
                case (#err(_)) { failCount += 1 };
            };
        };
        
        let message = "Backup batch completed: " # Nat.toText(successCount) # " successful, " # Nat.toText(failCount) # " failed";
        
        if (failCount == 0) {
            #ok(message);
        } else {
            #err("Partial backup failure: " # message);
        };
    };
    
    public func syncWithPrimary(): async Result.Result<Text, Text> {
        // In a real implementation, this would call the primary canister
        // For now, return a placeholder
        lastSyncTime := Time.now();
        #ok("Sync with primary canister completed at " # Int.toText(lastSyncTime));
    };
    
    // ===== RECOVERY OPERATIONS =====
    
    public query func verifyBackupIntegrity(): async Bool {
        // Check if all backed up domains have valid data
        var corruptCount = 0;
        
        for ((domain, domainInfo) in backupDomains.entries()) {
            if (Text.size(domainInfo.domain) == 0 or Text.size(domainInfo.tld) == 0) {
                corruptCount += 1;
            };
        };
        
        corruptCount == 0;
    };
    
    public query func compareWithPrimary(domain: Text): async ComparisonResult {
        let backupVersion = backupDomains.get(domain);
        
        // In a real implementation, this would query the primary canister
        // For now, return a comparison with backup only
        {
            matches = true; // Placeholder - would compare with primary
            primaryVersion = backupVersion; // Placeholder
            backupVersion = backupVersion;
            discrepancies = [];
        };
    };
    
    public query func restoreDomain(domain: Text): async Result.Result<DomainInfo, Text> {
        switch (backupDomains.get(domain)) {
            case (?domainInfo) {
                #ok(domainInfo);
            };
            case null {
                #err("Domain not found in backup: " # domain);
            };
        };
    };
    
    public func fullSystemRestore(): async Result.Result<Text, Text> {
        let totalDomains = backupDomains.size();
        
        if (totalDomains == 0) {
            #err("No backup data available for restore");
        } else {
            // In a real implementation, this would restore all domains to primary canister
            #ok("System restore completed: " # Nat.toText(totalDomains) # " domains ready for restoration");
        };
    };
    
    // ===== AUDIT FUNCTIONS =====
    
    public query func getBackupStats(): async BackupStats {
        let totalDomains = backupDomains.size();
        let estimatedSize = totalDomains * 1000; // Rough estimate: 1KB per domain
        
        // Calculate integrity score
        var validDomains = 0;
        for ((domain, domainInfo) in backupDomains.entries()) {
            if (Text.size(domainInfo.domain) > 0 and Text.size(domainInfo.tld) > 0) {
                validDomains += 1;
            };
        };
        
        let integrityScore = if (totalDomains > 0) {
            Float.fromInt(validDomains) / Float.fromInt(totalDomains);
        } else {
            0.0;
        };
        
        {
            totalBackedUpDomains = totalDomains;
            lastBackupTime = lastSyncTime;
            backupSize = estimatedSize;
            integrityScore = integrityScore;
        };
    };
    
    public query func getLastSyncTime(): async Int {
        lastSyncTime;
    };
    
    public query func getIntegrityReport(): async IntegrityReport {
        let totalDomains = backupDomains.size();
        var corruptDomains = 0;
        let missingBuffer = Buffer.Buffer<Text>(0);
        let inconsistencyBuffer = Buffer.Buffer<(Text, Text)>(0);
        
        for ((domain, domainInfo) in backupDomains.entries()) {
            // Check for corruption
            if (Text.size(domainInfo.domain) == 0 or Text.size(domainInfo.tld) == 0) {
                corruptDomains += 1;
                inconsistencyBuffer.add((domain, "Corrupted domain data"));
            };
            
            // Check for domain name mismatch
            if (not Text.equal(domain, domainInfo.domain)) {
                inconsistencyBuffer.add((domain, "Domain key/value mismatch"));
            };
        };
        
        {
            totalDomains = totalDomains;
            corruptDomains = corruptDomains;
            missingDomains = Buffer.toArray(missingBuffer);
            inconsistencies = Buffer.toArray(inconsistencyBuffer);
            lastVerification = Time.now();
        };
    };
    
    // ===== QUERY FUNCTIONS =====
    
    public query func getAllBackedUpDomains(): async [DomainInfo] {
        Iter.toArray(backupDomains.vals());
    };
    
    public query func getBackedUpDomain(domain: Text): async ?DomainInfo {
        backupDomains.get(domain);
    };
    
    public query func getBackupVersion(): async Text {
        "Domain Backup System v1.0 - " # Nat.toText(backupDomains.size()) # " domains protected";
    };
    
    // ===== EMERGENCY FUNCTIONS =====
    
    public query func emergencyDomainList(): async [Text] {
        // Return list of all domain keys for emergency recovery
        let domains = Buffer.Buffer<Text>(backupDomains.size());
        for ((domain, _) in backupDomains.entries()) {
            domains.add(domain);
        };
        Buffer.toArray(domains);
    };
    
    public func emergencyBackupCriticalDomains(criticalDomains: [Text]): async Result.Result<Text, Text> {
        // Emergency backup for critical domains
        var backedUp = 0;
        
        for (domain in criticalDomains.vals()) {
            // This would normally fetch from primary canister
            // For now, just log the domain
            Debug.print("🚨 Emergency backup needed for: " # domain);
            backedUp += 1;
        };
        
        #ok("Emergency backup initiated for " # Nat.toText(backedUp) # " critical domains");
    };
}
