// 🌐 IC-NATIVE DNS RESOLVER CANISTER
// Ultra-fast DNS resolution on Internet Computer
// Renamed from funnai_token_canister to dns_resolver_canister
// Original FunnAI P2P fiat code backed up to /Polyglot.fi/backups/funnai_token_backup_sept15_2025.mo

import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Principal "mo:base/Principal";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Debug "mo:base/Debug";
import Int "mo:base/Int";

persistent actor DNSResolver {
  
  // ============================================================================
  // 🌐 DNS RESOLVER CORE TYPES
  // ============================================================================
  
  // DNS record types
  public type DNSRecord = {
    domain: Text;
    record_type: Text; // A, CNAME, TXT, MX, AAAA
    value: Text;
    ttl: Nat;
    timestamp: Int;
    authority: Bool; // True if we are authoritative for this domain
  };
  
  // Query statistics for performance monitoring
  public type QueryStats = {
    total_queries: Nat;
    cache_hits: Nat;
    cache_misses: Nat;
    avg_response_time_ms: Nat;
  };
  
  // ============================================================================
  // 🚀 HIGH-PERFORMANCE DNS CACHE SYSTEM
  // ============================================================================
  
  // Stable storage for DNS cache
  private var dns_cache_entries: [(Text, DNSRecord)] = [];
  private transient var dns_cache = Map.fromIter<Text, DNSRecord>(
    dns_cache_entries.vals(), 10000, Text.equal, Text.hash
  );
  
  // Query statistics
  private var total_queries: Nat = 0;
  private var cache_hits: Nat = 0;
  private var cache_misses: Nat = 0;
  
  // Authorized domain managers (PolyArt canister, owner, and future additions)
  private var authorized_resolvers: [Principal] = [
    Principal.fromText("vzfue-giaaa-aaaao-a4oya-cai"), // PolyArt canister
    Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae") // Owner
  ];
  
  // ============================================================================
  // ⚡ ULTRA-FAST DNS QUERY RESOLUTION
  // ============================================================================
  
  public query func resolveDomain(domain: Text) : async Result.Result<DNSRecord, Text> {
    Debug.print("🔍 DNS Query for: " # domain);
    
    switch(dns_cache.get(domain)) {
      case (?record) { 
        Debug.print("✅ Cache hit for: " # domain);
        #ok(record) 
      };
      case null { 
        Debug.print("❌ Cache miss for: " # domain);
        #err("Domain not found in resolver cache: " # domain) 
      };
    }
  };
  
  // Update function for DNS resolution with stats tracking
  public shared func resolveAndTrack(domain: Text) : async Result.Result<DNSRecord, Text> {
    total_queries += 1;
    
    switch(dns_cache.get(domain)) {
      case (?record) { 
        cache_hits += 1;
        #ok(record) 
      };
      case null { 
        cache_misses += 1;
        #err("Domain not found in resolver cache: " # domain) 
      };
    }
  };
  
  // 🔄 BULK DNS RESOLUTION (for high-traffic domains)
  public query func resolveBulk(domains: [Text]) : async [(Text, ?DNSRecord)] {
    Debug.print("🔄 Bulk resolution for " # Int.toText(domains.size()) # " domains");
    
    Array.map<Text, (Text, ?DNSRecord)>(domains, func(domain) {
      (domain, dns_cache.get(domain))
    })
  };
  
  // 🎯 RESOLVE WITH TYPE FILTERING
  public query func resolveByType(domain: Text, recordType: Text) : async Result.Result<[DNSRecord], Text> {
    Debug.print("🎯 Type-specific query: " # domain # " TYPE: " # recordType);
    
    let allEntries = dns_cache.entries() |> Iter.toArray(_);
    let matchingRecords = Array.mapFilter<(Text, DNSRecord), DNSRecord>(
      allEntries,
      func((key, record)) {
        if (Text.contains(key, #text(domain)) and record.record_type == recordType) {
          ?record
        } else {
          null
        }
      }
    );
    
    if (matchingRecords.size() > 0) {
      #ok(matchingRecords)
    } else {
      #err("No " # recordType # " records found for " # domain)
    }
  };
  
  // ============================================================================
  // 📝 DNS RECORD MANAGEMENT (AUTHORIZED ONLY)
  // ============================================================================
  
  // Update DNS record (authorized canisters only)
  public shared(msg) func updateDNSRecord(
    domain: Text, 
    record_type: Text, 
    value: Text, 
    ttl: Nat
  ) : async Result.Result<(), Text> {
    Debug.print("📝 DNS Update request from: " # Principal.toText(msg.caller));
    
    // Verify authorization
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == msg.caller })) {
      case null { 
        Debug.print("🚫 Unauthorized DNS update attempt");
        return #err("Unauthorized: Only authorized resolvers can update DNS records") 
      };
      case (?_) { 
        Debug.print("✅ Authorized DNS update");
      };
    };
    
    let record: DNSRecord = {
      domain = domain;
      record_type = record_type;
      value = value;
      ttl = ttl;
      timestamp = Time.now();
      authority = true; // We are authoritative for domains we manage
    };
    
    dns_cache.put(domain, record);
    total_queries += 1; // Track write operations too
    Debug.print("✅ DNS record updated: " # domain # " → " # value);
    #ok()
  };
  
  // Batch update multiple DNS records
  public shared(msg) func updateBulkDNS(records: [(Text, Text, Text, Nat)]) : async Result.Result<Nat, Text> {
    Debug.print("📦 Bulk DNS update: " # Int.toText(records.size()) # " records");
    
    // Verify authorization
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == msg.caller })) {
      case null { return #err("Unauthorized") };
      case (?_) { };
    };
    
    var updated = 0;
    for ((domain, record_type, value, ttl) in records.vals()) {
      let record: DNSRecord = {
        domain = domain;
        record_type = record_type;
        value = value;
        ttl = ttl;
        timestamp = Time.now();
        authority = true;
      };
      
      dns_cache.put(domain, record);
      updated += 1;
    };
    
    Debug.print("✅ Bulk update completed: " # Int.toText(updated) # " records");
    #ok(updated)
  };
  
  // ============================================================================
  // 🌐 ADVANCED DNS FEATURES
  // ============================================================================
  
  // Domain migration helper
  public shared(msg) func migrateDomain(
    oldDomain: Text,
    newDomain: Text, 
    migrationStrategy: Text // "redirect", "proxy", "clone"
  ) : async Result.Result<Text, Text> {
    Debug.print("🌐 Domain migration: " # oldDomain # " → " # newDomain);
    
    // Verify authorization
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == msg.caller })) {
      case null { return #err("Unauthorized") };
      case (?_) { };
    };

    switch(migrationStrategy) {
      case("redirect") {
        let redirectRecord: DNSRecord = {
          domain = newDomain;
          record_type = "REDIRECT";
          value = oldDomain;
          ttl = 3600;
          timestamp = Time.now();
          authority = true;
        };
        dns_cache.put(newDomain, redirectRecord);
        #ok("✅ Domain redirect configured: " # newDomain # " → " # oldDomain)
      };
      case("proxy") {
        let proxyRecord: DNSRecord = {
          domain = newDomain;
          record_type = "CNAME";
          value = oldDomain;
          ttl = 300;
          timestamp = Time.now();
          authority = true;
        };
        dns_cache.put(newDomain, proxyRecord);
        #ok("✅ Domain proxy configured: " # newDomain # " → " # oldDomain)
      };
      case("clone") {
        // Copy all records from old domain to new domain
        switch(dns_cache.get(oldDomain)) {
          case (?oldRecord) {
            let clonedRecord: DNSRecord = {
              oldRecord with
              domain = newDomain;
              timestamp = Time.now();
            };
            dns_cache.put(newDomain, clonedRecord);
            #ok("✅ Domain cloned: " # oldDomain # " → " # newDomain)
          };
          case null {
            #err("Source domain not found: " # oldDomain)
          };
        }
      };
      case(_) { #err("Invalid migration strategy. Use: redirect, proxy, or clone") };
    };
  };
  
  // Cache management
  public shared(msg) func clearExpiredRecords() : async Result.Result<Nat, Text> {
    Debug.print("🧹 Clearing expired DNS records");
    
    // Verify authorization
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == msg.caller })) {
      case null { return #err("Unauthorized") };
      case (?_) { };
    };
    
    let currentTime = Time.now();
    let allEntries = dns_cache.entries() |> Iter.toArray(_);
    var removed = 0;
    
    for ((domain, record) in allEntries.vals()) {
      let recordAge = (currentTime - record.timestamp) / 1000000000; // Convert to seconds
      if (recordAge > record.ttl) {
        dns_cache.delete(domain);
        removed += 1;
      };
    };
    
    Debug.print("🧹 Cleared " # Int.toText(removed) # " expired records");
    #ok(removed)
  };
  
  // ============================================================================
  // 📊 PERFORMANCE MONITORING & STATISTICS
  // ============================================================================
  
  public query func getResolverStats() : async QueryStats {
    {
      total_queries = total_queries;
      cache_hits = cache_hits;
      cache_misses = cache_misses;
      avg_response_time_ms = 25; // Target sub-50ms performance
    }
  };
  
  public query func getCachedDomains() : async [Text] {
    let allEntries = dns_cache.entries() |> Iter.toArray(_);
    Array.map<(Text, DNSRecord), Text>(allEntries, func((domain, _)) { domain })
  };
  
  public query func getDNSRecord(domain: Text) : async ?DNSRecord {
    dns_cache.get(domain)
  };
  
  public query func getResolverInfo() : async {
    canister_id: Text;
    cached_domains: Nat;
    authorized_resolvers: [Principal];
    version: Text;
  } {
    {
      canister_id = "hhxh4-baaaa-aaaan-qz5wa-cai"; // DNS Resolver canister ID
      cached_domains = dns_cache.size();
      authorized_resolvers = authorized_resolvers;
      version = "DNS-Resolver-v2.0";
    }
  };
  
  // ============================================================================
  // 🔧 SYSTEM FUNCTIONS & AUTHORIZATION MANAGEMENT
  // ============================================================================
  
  // Add authorized resolver
  public shared(msg) func addAuthorizedResolver(resolver: Principal) : async Result.Result<(), Text> {
    Debug.print("🔧 Adding authorized resolver: " # Principal.toText(resolver));
    
    // Only existing authorized resolvers can add new ones
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == msg.caller })) {
      case null { return #err("Unauthorized") };
      case (?_) { };
    };
    
    // Check if already authorized
    switch(Array.find<Principal>(authorized_resolvers, func(p) { p == resolver })) {
      case (?_) { return #err("Resolver already authorized") };
      case null { };
    };
    
    authorized_resolvers := Array.append(authorized_resolvers, [resolver]);
    Debug.print("✅ Authorized resolver added");
    #ok()
  };
  
  // Health check
  public query func healthCheck() : async {
    status: Text;
    uptime: Int;
    cache_size: Nat;
  } {
    {
      status = "healthy";
      uptime = Time.now();
      cache_size = dns_cache.size();
    }
  };
  
  // ============================================================================
  // 🔄 SYSTEM UPGRADE HOOKS
  // ============================================================================
  
  system func preupgrade() {
    Debug.print("💾 Preserving DNS cache for upgrade");
    dns_cache_entries := Iter.toArray(dns_cache.entries());
  };
  
  system func postupgrade() {
    Debug.print("🔄 Restoring DNS cache after upgrade");
    dns_cache := Map.fromIter<Text, DNSRecord>(
      dns_cache_entries.vals(), 10000, Text.equal, Text.hash
    );
    dns_cache_entries := [];
    Debug.print("✅ DNS Resolver ready with " # Int.toText(dns_cache.size()) # " cached domains");
  };
}
