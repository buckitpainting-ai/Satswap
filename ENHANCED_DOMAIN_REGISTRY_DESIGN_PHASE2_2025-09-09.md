# 🚀 PHASE 2: ENHANCED DOMAIN REGISTRY DESIGN
*September 9, 2025 - WisemanGovern Enhancement Specifications*

## 🎯 **COMPREHENSIVE DOMAIN REGISTRY INTERFACE**

### **Core Data Structures**
```motoko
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
```

### **Core Registry Functions**
```motoko
// ===== DOMAIN OWNERSHIP QUERIES =====
public query func getDomainOwner(domain: Text): async ?Principal
public query func getDomainInfo(domain: Text): async ?DomainInfo
public query func getAllDomainsBy(owner: Principal): async [DomainInfo]
public query func getTotalDomains(): async Nat
public query func getDomainCount(owner: Principal): async Nat
public query func getDomainsBy(owner: Principal, offset: Nat, limit: Nat): async [DomainInfo]

// ===== DOMAIN VERIFICATION =====
public query func verifyDomainOwnership(domain: Text, owner: Principal): async Bool
public query func batchDomainCheck(domains: [Text]): async [(Text, ?Principal)]
public query func batchVerifyOwnership(domains: [Text], owner: Principal): async [(Text, Bool)]

// ===== DOMAIN OPERATIONS =====
public func registerDomain(domainInfo: DomainInfo): async Result.Result<(), Text>
public func transferDomain(domain: Text, newOwner: Principal, transferType: TransferType): async Result.Result<(), Text>
public func updateDomainMetadata(domain: Text, metadata: DomainMetadata): async Result.Result<(), Text>
public func setDomainWebsite(domain: Text, websiteUrl: Text): async Result.Result<(), Text>

// ===== BATCH OPERATIONS =====
public func batchRegisterDomains(domains: [DomainInfo]): async BatchResult<Text>
public func batchTransferDomains(transfers: [(Text, Principal, TransferType)]): async BatchResult<Text>
public func batchUpdateMetadata(updates: [(Text, DomainMetadata)]): async BatchResult<Text>

// ===== PORTFOLIO MANAGEMENT =====
public query func getPortfolioValue(owner: Principal): async Nat
public query func getPortfolioStats(owner: Principal): async PortfolioStats
public query func searchDomains(query: Text, filters: DomainFilters): async [DomainInfo]
public query func getExpiringSoon(owner: Principal, days: Nat): async [DomainInfo]

// ===== MARKETPLACE INTEGRATION =====
public func listDomainForSale(domain: Text, price: Nat): async Result.Result<(), Text>
public func removeDomainFromSale(domain: Text): async Result.Result<(), Text>
public query func getDomainsForSale(): async [DomainListing]
public func purchaseDomain(domain: Text, buyer: Principal): async Result.Result<(), Text>
```

### **Advanced Query Functions**
```motoko
public type PortfolioStats = {
    totalDomains: Nat;
    lifetimeDomains: Nat;
    expiringDomains: Nat;
    totalValue: Nat;
    topTLDs: [(Text, Nat)];        // (TLD, count)
    recentActivity: [TransferRecord];
};

public type DomainFilters = {
    tlds: ?[Text];                 // Filter by TLDs
    owner: ?Principal;             // Filter by owner
    isLifetime: ?Bool;             // Filter by lifetime status
    priceRange: ?(Nat, Nat);       // Filter by price range
    registeredAfter: ?Int;         // Filter by registration date
};

public type DomainListing = {
    domain: Text;
    owner: Principal;
    price: Nat;
    listedAt: Int;
    description: Text;
};

// ===== CELEBRITY & PREMIUM DOMAINS =====
public query func getCelebrityDomains(): async [DomainInfo]
public query func getPremiumDomains(): async [DomainInfo]
public query func getSingleCharacterDomains(): async [DomainInfo]
public func markDomainAsPremium(domain: Text, category: Text): async Result.Result<(), Text>
```

---

## 🔒 **BACKUP CANISTER SYSTEM DESIGN**

### **Backup Canister Interface**
```motoko
// ===== BACKUP OPERATIONS =====
public func backupDomain(domainInfo: DomainInfo): async Result.Result<(), Text>
public func backupBatch(domains: [DomainInfo]): async BatchResult<Text>
public func syncWithPrimary(): async Result.Result<Text, Text>

// ===== RECOVERY OPERATIONS =====
public query func verifyBackupIntegrity(): async Bool
public query func compareWithPrimary(domain: Text): async ComparisonResult
public func restoreDomain(domain: Text): async Result.Result<DomainInfo, Text>
public func fullSystemRestore(): async Result.Result<Text, Text>

// ===== AUDIT FUNCTIONS =====
public query func getBackupStats(): async BackupStats
public query func getLastSyncTime(): async Int
public query func getIntegrityReport(): async IntegrityReport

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
```

---

## ⚡ **IMPLEMENTATION PRIORITIES**

### **Phase 2A: Core Functions (Immediate)**
1. ✅ `getDomainOwner()` - Fix current verification issues
2. ✅ `getAllDomainsBy()` - Portfolio management
3. ✅ `batchDomainCheck()` - Bulk verification
4. ✅ `registerDomain()` - New domain registration

### **Phase 2B: Advanced Features (Next)**
1. 🔄 Transfer system with history
2. 🔄 Metadata management
3. 🔄 Portfolio analytics
4. 🔄 Marketplace integration

### **Phase 2C: Backup System (Parallel)**
1. 🛡️ Backup canister deployment
2. 🛡️ Real-time sync implementation
3. 🛡️ Recovery procedures
4. 🛡️ Integrity monitoring

---

## 🎯 **CRITICAL DOMAINS TEST PLAN**

### **Priority Verification Targets:**
```motoko
let criticalDomains = [
    "stake.btc",      // Universal Staking PWA
    "swap.btc",       // DEX Aggregator
    "voice.btc",      // Voice-to-blockchain (MISSING)
    "create.btc",     // Voice website builder
    "gaming.btc",     // Gaming platform (MISSING)
    "satoshi.btc",    // Celebrity tribute
    "saylor.btc",     // Celebrity tribute
    "polyglot.btc",   // Main domain
];
```

### **Test Commands After Implementation:**
```bash
# Test individual domain verification
dfx canister call wisemangovern_canister getDomainOwner '("stake.btc")'

# Test portfolio query
dfx canister call wisemangovern_canister getAllDomainsBy '(principal "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")'

# Test batch verification
dfx canister call wisemangovern_canister batchDomainCheck '(vec {"stake.btc"; "swap.btc"; "voice.btc"; "create.btc"})'

# Test portfolio stats
dfx canister call wisemangovern_canister getPortfolioStats '(principal "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")'
```

---

**Ready to implement Phase 2A core functions? This will immediately solve your domain verification issues and provide the foundation for managing your 2,134+ domain empire! 🚀**
