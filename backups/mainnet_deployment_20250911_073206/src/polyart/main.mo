import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Nat32 "mo:base/Nat32";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Debug "mo:base/Debug";
import Blob "mo:base/Blob";
import Option "mo:base/Option";
import Buffer "mo:base/Buffer";
import Error "mo:base/Error";

persistent actor PolyArt {

  // ===== WISEMANGOVERN BACKUP INTEGRATION =====
  private let wisemanGovernCanister = actor("rqva3-vaaaa-aaaan-qz6oa-cai") : actor {
    // Domain ownership queries
    getDomainOwner: (Text) -> async ?Principal;
    getDomainInfo: (Text) -> async ?WisemanDomainInfo;
    getAllDomainsBy: (Principal) -> async [WisemanDomainInfo];
    verifyDomainOwnership: (Text, Principal) -> async Bool;
    
    // Domain operations
    registerDomain: (WisemanDomainInfo) -> async Result.Result<(), Text>;
    transferDomain: (Text, Principal, WisemanTransferType) -> async Result.Result<(), Text>;
    
    // Batch operations
    batchRegisterDomains: ([WisemanDomainInfo]) -> async WisemanBatchResult<Text>;
    batchDomainCheck: ([Text]) -> async [(Text, ?Principal)];
    
    // Portfolio and stats
    getPortfolioStats: (Principal) -> async WisemanPortfolioStats;
    getTotalDomains: () -> async Nat;
    getDomainCount: (Principal) -> async Nat;
  };

  // ===== COMPATIBLE TYPES FOR WISEMANGOVERN INTEGRATION =====
  public type WisemanDomainInfo = {
    domain: Text;           // "stake.btc"
    tld: Text;             // "btc"
    owner: Principal;       // Current owner
    registeredAt: Int;      // Timestamp
    expiresAt: ?Int;        // Optional expiry (null for lifetime)
    isLifetime: Bool;       // Lifetime ownership flag
    metadata: WisemanDomainMetadata;
    transferHistory: [WisemanTransferRecord];
  };
  
  public type WisemanDomainMetadata = {
    name: Text;            // "Stake.btc - Universal Staking"
    description: Text;      // Domain description
    image_url: Text;        // Domain logo/image
    website_url: ?Text;     // Associated website
    social_links: [(Text, Text)]; // Social media links
    tags: [Text];          // Category tags
    purchase_price: Nat;    // Original purchase price
    market_value: ?Nat;     // Current market value estimate
  };
  
  public type WisemanTransferRecord = {
    fromOwner: Principal;
    toOwner: Principal;
    timestamp: Int;
    txHash: ?Text;         // Transaction hash if applicable
    transferType: WisemanTransferType;
  };
  
  public type WisemanTransferType = {
    #Sale: Nat;           // Sale price
    #Transfer;            // Free transfer
    #Gift;                // Gift transfer
    #Inheritance;         // Estate transfer
  };
  
  public type WisemanBatchResult<T> = {
    successful: [T];
    failed: [(Text, Text)]; // (item, error_message)
  };
  
  public type WisemanPortfolioStats = {
    totalDomains: Nat;
    lifetimeDomains: Nat;
    expiringDomains: Nat;
    totalValue: Nat;
    topTLDs: [(Text, Nat)];        // (TLD, count)
    recentActivity: [WisemanTransferRecord];
  };

  // 🌐 UNIVERSAL DOMAIN SYSTEM - SUPPORTS ANY TLD INCLUDING .COM INFRASTRUCTURE!
  // Revolutionary system that works with ANY domain: .com, .org, .btc, .eth, .yourTLD, etc.
  // Users can switch their existing .com domains to our service!

  // 💰 ZENSWAP PAYMENT INTEGRATION - CRITICAL FIX!
  private let zenswapCanister = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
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

  // State for the NFT canister
  private stable var nfts_entries: [(Nat, NFT)] = [];
  private transient var nfts = Map.fromIter<Nat, NFT>(nfts_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var nextTokenId: Nat = 0;
  
  // CanisterCreatures ecosystem revenue sharing
  private stable var canister_creatures_entries: [(Nat, CanisterCreature)] = [];
  private transient var canister_creatures = Map.fromIter<Nat, CanisterCreature>(canister_creatures_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var total_ecosystem_revenue: Nat = 0;
  private stable var last_revenue_distribution: Int = 0;

  // Domain NFT system - RESTORED from Phase 2  
  private stable var domain_nfts_entries_v2: [(Nat, DomainNFT)] = [];
  private transient var domain_nfts = Map.fromIter<Nat, DomainNFT>(domain_nfts_entries_v2.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var domain_owners_entries: [(Text, Principal)] = [];
  private transient var domain_owners = Map.fromIter<Text, Principal>(domain_owners_entries.vals(), 10, func(a: Text, b: Text): Bool { a == b }, func(a: Text): Nat32 { Text.hash(a) });
  
  // Define an NFT with artist, metadata, and royalty info
  public type NFT = {
    id: Nat;
    owner: Principal;
    artist: Principal;
    royalty: Nat; // 4% in basis points (400)
    metadata: Text;
    image_url: Text;
    is_bitcoin_ordinal: Bool;
    ordinal_id: ?Text;
  };

  // CanisterCreatures NFT type with ecosystem benefits
  public type CanisterCreature = {
    id: Nat;
    owner: Principal;
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    ordinal_id: Text;
    minted_timestamp: Int;
    trading_fee_discount: Nat; // Percentage discount (0-100)
    accumulated_revenue: Nat; // Total ckBTC earned
    staking_multiplier: Nat; // 100 = 1x, 200 = 2x, etc.
    last_claim_timestamp: Int;
    is_staked: Bool;
    stake_unlock_time: ?Int;
  };

  public type CreatureType = {
    #Bull;
    #Bear;
  };

  public type RarityTier = {
    #Common;    // 300 NFTs - 25% discount
    #Rare;      // 125 NFTs - 50% discount  
    #Epic;      // 60 NFTs - 75% discount
    #Legendary; // 15 NFTs - 100% discount (FREE trading)
  };

  // Domain NFT type - ENHANCED with payment tracking
  // CURRENT DomainNFT type - keeping original structure for compatibility  
  public type DomainNFT = {
    id: Nat;
    owner: Principal;
    domain: Text; // Domain name only (e.g., "bitcoin")
    tld: Text; // TLD only (e.g., "btc")  
    registrar: Principal; // Who minted it
    registration_timestamp: Int;
    expiry_timestamp: ?Int; // null for lifetime domains
    metadata: Text; // JSON metadata
    image_url: Text; // Generated domain image
    purchase_price: Nat; // Price paid in USD cents
    is_lifetime: Bool; // true for lifetime, false for annual
    transfer_count: Nat; // How many times transferred
    last_resolution_check: Int; // Last time domain was resolved
    dns_records: [(Text, Text)]; // DNS record storage
  };

  // NEW: Separate payment tracking for new purchases
  public type DomainPayment = {
    domain_id: Nat;
    payment_token: Text;
    transaction_id: ?Text;
  };

  // Payment tracking for new domains
  private stable var domain_payments_entries: [(Nat, DomainPayment)] = [];
  private transient var domain_payments = Map.fromIter<Nat, DomainPayment>(domain_payments_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });

  // The royalty amount is hard-coded at 5% for CanisterCreatures
  private transient let canisterCreaturesRoyalty: Nat = 500; // 5% in basis points (10000 = 100%)
  private transient let ecosystemRevenueShare: Nat = 2000; // 20% of platform fees go to holders

  // Function to mint a CanisterCreature Bitcoin Ordinal
  public shared(_msg) func mintCanisterCreature(
    owner: Principal,
    creature_type: CreatureType,
    rarity: RarityTier,
    metadata: Text,
    image_url: Text,
    ordinal_id: Text
  ) : async Result.Result<Nat, Text> {
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    // Determine trading fee discount based on rarity
    let discount = switch(rarity) {
      case(#Common) { 25 };    // 25% discount
      case(#Rare) { 50 };      // 50% discount  
      case(#Epic) { 75 };      // 75% discount
      case(#Legendary) { 100 }; // FREE trading
    };
    
    let newCanisterCreature: CanisterCreature = {
      id = tokenId;
      owner = owner;
      creature_type = creature_type;
      rarity = rarity;
      metadata = metadata;
      image_url = image_url;
      ordinal_id = ordinal_id;
      minted_timestamp = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue = 0;
      staking_multiplier = 100; // 1x multiplier initially
      last_claim_timestamp = Time.now();
      is_staked = false;
      stake_unlock_time = null;
    };
    
    canister_creatures.put(tokenId, newCanisterCreature);
    #ok(tokenId)
  };

  // Function to mint a new regular NFT
  public shared(_msg) func mint(
    owner: Principal,
    artist: Principal,
    metadata: Text,
    image_url: Text,
    royalty_rate: Nat,
  ) : async Result.Result<Nat, Text> {
    // This function can only be called by the marketplace canister
    // A check would be implemented here to ensure the caller is the marketplace canister
    // if (msg.caller != marketplaceCanisterID) { ... };
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    let newNFT: NFT = {
      id = tokenId;
      owner = owner;
      artist = artist;
      royalty = royalty_rate;
      metadata = metadata;
      image_url = image_url;
      is_bitcoin_ordinal = false;
      ordinal_id = null;
    };
    nfts.put(tokenId, newNFT);
    
    #ok(tokenId)
  };

  // Special mint function for the limited edition Bitcoin Ordinal NFTs
  public shared(_msg) func mintBitcoinOrdinal(
    owner: Principal,
    artist: Principal,
    metadata: Text,
    image_url: Text,
    ordinal_id: Text,
    royalty_rate: Nat,
  ) : async Result.Result<Nat, Text> {
    // This function would be a more complex implementation
    // For this example, we'll assume a successful mint
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    let newNFT: NFT = {
      id = tokenId;
      owner = owner;
      artist = artist;
      royalty = royalty_rate;
      metadata = metadata;
      image_url = image_url;
      is_bitcoin_ordinal = true;
      ordinal_id = ?ordinal_id;
    };
    nfts.put(tokenId, newNFT);
    
    #ok(tokenId)
  };
  
  // ICRC-7 Functions (simplified for demonstration)
  public query func icrc7_metadata(id: Nat) : async Result.Result<NFT, Text> {
    switch (nfts.get(id)) {
      case (?nft) { #ok(nft) };
      case (null) { #err("NFT not found") };
    };
  };

  public query func icrc7_owner_of(id: Nat) : async Result.Result<Principal, Text> {
    switch (nfts.get(id)) {
      case (?nft) { #ok(nft.owner) };
      case (null) { #err("NFT not found") };
    };
  };

  // Get all NFTs for marketplace display
  public query func getAllNFTs() : async [(Nat, NFT)] {
    nfts.entries() |> Iter.toArray(_)
  };

  // CanisterCreatures ecosystem functions
  public query func getAllCanisterCreatures() : async [(Nat, CanisterCreature)] {
    canister_creatures.entries() |> Iter.toArray(_)
  };

  // Get trading fee discount for a CanisterCreature holder
  public query func getTradingDiscount(user: Principal) : async Nat {
    let userCreatures = canister_creatures.entries() 
      |> Iter.toArray(_) 
      |> Array.filter(_, func((_id, creature): (Nat, CanisterCreature)): Bool { 
          creature.owner == user 
        });
    
    if (userCreatures.size() == 0) { return 0 };
    
    // Return highest discount if user owns multiple
    let maxDiscount = Array.foldLeft<(Nat, CanisterCreature), Nat>(
      userCreatures, 
      0, 
      func(acc, (id, creature)) { 
        if (creature.trading_fee_discount > acc) { 
          creature.trading_fee_discount 
        } else { 
          acc 
        } 
      }
    );
    
    maxDiscount
  };

  // Record ecosystem revenue (called by platform services)
  public shared(_msg) func recordEcosystemRevenue(amount: Nat) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    #ok()
  };

  // Calculate revenue share for CanisterCreature holder
  public query func calculateRevenueShare(tokenId: Nat) : async Nat {
    switch(canister_creatures.get(tokenId)) {
      case null { 0 };
      case (?creature) {
        let totalSupply = 500; // Fixed supply
        let baseShare = total_ecosystem_revenue * ecosystemRevenueShare / 10000 / totalSupply;
        
        // Rarity multiplier for revenue sharing
        let rarityMultiplier = switch(creature.rarity) {
          case(#Common) { 100 };    // 1x
          case(#Rare) { 150 };      // 1.5x  
          case(#Epic) { 200 };      // 2x
          case(#Legendary) { 300 }; // 3x
        };
        
        let stakingMultiplier = if (creature.is_staked) { 
          creature.staking_multiplier 
        } else { 
          100 
        };
        
        baseShare * rarityMultiplier / 100 * stakingMultiplier / 100
      };
    };
  };

  // Stake a CanisterCreature for enhanced benefits
  public shared(_msg) func stakeCanisterCreature(
    tokenId: Nat, 
    stakeDuration: Nat // days
  ) : async Result.Result<(), Text> {
    switch(canister_creatures.get(tokenId)) {
      case null { #err("CanisterCreature not found") };
      case (?creature) {
        if (creature.owner != _msg.caller) {
          return #err("Not the owner");
        };
        
        let multiplier = switch(stakeDuration) {
          case (30) { 110 };   // 10% bonus
          case (90) { 125 };   // 25% bonus
          case (180) { 150 };  // 50% bonus
          case (365) { 200 };  // 100% bonus
          case (_) { 100 };    // No bonus for other durations
        };
        
        let unlockTime = Time.now() + (stakeDuration * 24 * 60 * 60 * 1_000_000_000);
        
        let updatedCreature: CanisterCreature = {
          creature with
          is_staked = true;
          staking_multiplier = multiplier;
          stake_unlock_time = ?unlockTime;
        };
        
        canister_creatures.put(tokenId, updatedCreature);
        #ok()
      };
    };
  };

  // Transfer CanisterCreature with benefits preservation
  public shared(_msg) func transferCanisterCreature(
    tokenId: Nat, 
    newOwner: Principal
  ) : async Result.Result<(), Text> {
    switch(canister_creatures.get(tokenId)) {
      case null { #err("CanisterCreature not found") };
      case (?creature) {
        if (creature.owner != _msg.caller) {
          return #err("Not the owner");
        };
        
        let updatedCreature: CanisterCreature = {
          creature with
          owner = newOwner;
          // Note: Benefits and staking status transfer with ownership
        };
        
        canister_creatures.put(tokenId, updatedCreature);
        #ok()
      };
    };
  };

  // Get limited edition collection info
  public query func getLimitedEditionInfo() : async {total: Nat; minted: Nat; remaining: Nat} {
    let totalLimit = 500;
    let minted = nextTokenId;
    let remaining = if (totalLimit >= minted) { totalLimit - minted } else { 0 };
    
    {
      total = totalLimit;
      minted = minted;
      remaining = remaining;
      };

  };

  // ============================================
  // FRONTEND INTEGRATION FUNCTIONS
  // ============================================

  // Distribute revenue from NFT marketplace to CanisterCreature holders
  public shared(_msg) func distributeRevenue(amount: Nat, _token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    last_revenue_distribution := Time.now();
    
    // Revenue is automatically distributed via staking and governance mechanisms
    // Individual claims are handled through calculateRevenueShare function
    
    #ok()
  };

  // Distribute revenue specifically from listing fees
  public shared(_msg) func distributeListingRevenue(_listingId: Text, amount: Nat, _token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    #ok()
  };

  // Special launch function to mint CanisterCreature to specific address
  public shared(_msg) func mintLaunchCanisterCreature(params: {
    owner: {principal: Text};
    creature_type: CreatureType;
    rarity: RarityTier;
    metadata: Text;
    image_url: Text;
    ordinal_id: Text;
  }) : async Result.Result<{tokenId: Nat}, Text> {
    
    let ownerPrincipal = try {
      Principal.fromText(params.owner.principal)
    } catch (_) {
      return #err("Invalid owner principal")
    };

    let tokenId = nextTokenId;
    nextTokenId += 1;

    let discount = switch(params.rarity) {
      case(#Common) { 25 };
      case(#Rare) { 50 };
      case(#Epic) { 75 };
      case(#Legendary) { 100 };
    };

    let creature: CanisterCreature = {
      id = tokenId;
      owner = ownerPrincipal;
      creature_type = params.creature_type;
      rarity = params.rarity;
      metadata = params.metadata;
      image_url = params.image_url;
      ordinal_id = params.ordinal_id;
      minted_timestamp = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue = 0;
      staking_multiplier = switch(params.rarity) {
        case(#Legendary) { 1000 }; // 10x multiplier for launch legendary
        case(#Epic) { 500 };       // 5x multiplier
        case(#Rare) { 300 };       // 3x multiplier
        case(#Common) { 200 };     // 2x multiplier
      };
      last_claim_timestamp = Time.now();
      is_staked = false;
      stake_unlock_time = null;
    };

    canister_creatures.put(tokenId, creature);
    #ok({ tokenId = tokenId })
  };

  // Get total ecosystem stats for frontend display
  public query func getEcosystemStats() : async {
    totalRevenue: Nat;
    totalHolders: Nat;
    totalCreatures: Nat;
    lastDistribution: Int;
  } {
    {
      totalRevenue = total_ecosystem_revenue;
      totalHolders = canister_creatures.size();
      totalCreatures = canister_creatures.size();
      lastDistribution = last_revenue_distribution;
    }
  };

  // 🛒 PURCHASE DOMAIN WITH PAYMENT PROCESSING - CRITICAL FIX!
  public shared(msg) func purchaseDomain(
    domain: Text,
    tld: Text,
    paymentToken: Text,    // "POLY", "ckBTC", "ckETH", "ckUSDC", "ckSOL"
    is_lifetime: Bool
  ) : async Result.Result<{tokenId: Nat; transactionId: Text; price: Nat}, Text> {
    
    let caller = msg.caller;
    let fullDomain = domain # "." # tld;
    
    // 🔍 Check if domain is already registered
    switch(domain_owners.get(fullDomain)) {
      case(?existingOwner) {
        return #err("❌ Domain " # fullDomain # " is already registered");
      };
      case(null) { /* Domain is available */ };
    };
    
    // 💰 Calculate domain price based on TLD and lifetime option
    let domainPrice = calculateDomainPrice(domain, tld, is_lifetime);
    
    // 🔄 Process payment via ZenSwap
    Debug.print("💳 Processing payment: " # Nat.toText(domainPrice) # " " # paymentToken # " for " # fullDomain);
    
    let paymentResult = await zenswapCanister.executeSwap(
      domainPrice,
      paymentToken,  // User's payment token
      "ckUSDC",      // Convert to ckUSDC for unified pricing
      caller
    );
    
    switch(paymentResult) {
      case(#ok(payment)) {
        // ✅ Payment successful - mint domain NFT
        let tokenId = nextTokenId;
        nextTokenId += 1;

        let domainNFT: DomainNFT = {
          id = tokenId;
          owner = caller;
          domain = domain;
          tld = tld;
          registrar = Principal.fromActor(PolyArt); // This canister as registrar
          registration_timestamp = Time.now();
          expiry_timestamp = if (is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) }; // 1 year
          metadata = "Polyglot Domain NFT: " # fullDomain # " | " # (if (is_lifetime) "Lifetime" else "Annual") # " | Price: " # Nat.toText(domainPrice) # " " # paymentToken;
          image_url = generateDomainNFTImage(domain, tld);
          purchase_price = domainPrice;
          is_lifetime = is_lifetime;
          transfer_count = 0;
          last_resolution_check = Time.now();
          dns_records = [];
        };

        // Store payment info separately
        let paymentInfo: DomainPayment = {
          domain_id = tokenId;
          payment_token = paymentToken;
          transaction_id = ?Nat.toText(payment.txId);
        };
        domain_payments.put(tokenId, paymentInfo);

        domain_nfts.put(tokenId, domainNFT);
        domain_owners.put(fullDomain, caller);
        
        Debug.print("✅ Domain registered: " # fullDomain # " → Token ID: " # Nat.toText(tokenId));
        
        #ok({
          tokenId = tokenId;
          transactionId = Nat.toText(payment.txId);
          price = domainPrice;
        });
      };
      case(#err(error)) {
        Debug.print("❌ Payment failed: " # error);
        #err("💳 Payment failed: " # error);
      };
    }
  };

  // 📊 CALCULATE DOMAIN PRICE BASED ON TLD AND TYPE
  private func calculateDomainPrice(domain: Text, tld: Text, is_lifetime: Bool) : Nat {
    // Base prices per TLD (in ckUSDC cents)
    let basePrices = switch(tld) {
      // Premium TLDs
      case("btc") { if (is_lifetime) 25000 else 2500 }; // $250 lifetime, $25 annual
      case("eth") { if (is_lifetime) 20000 else 2000 }; // $200 lifetime, $20 annual
      case("sol") { if (is_lifetime) 15000 else 1500 }; // $150 lifetime, $15 annual
      
      // Standard TLDs  
      case("zen") { if (is_lifetime) 10000 else 1000 }; // $100 lifetime, $10 annual
      case("icp") { if (is_lifetime) 12000 else 1200 }; // $120 lifetime, $12 annual
      case("defi") { if (is_lifetime) 8000 else 800 };  // $80 lifetime, $8 annual
      case("nft") { if (is_lifetime) 8000 else 800 };   // $80 lifetime, $8 annual
      case("dao") { if (is_lifetime) 8000 else 800 };   // $80 lifetime, $8 annual
      
      // Budget TLDs
      case("meme") { if (is_lifetime) 5000 else 500 };  // $50 lifetime, $5 annual
      case("fun") { if (is_lifetime) 5000 else 500 };   // $50 lifetime, $5 annual
      case("cool") { if (is_lifetime) 5000 else 500 };  // $50 lifetime, $5 annual
      
      // Mass market TLDs
      case(_) { if (is_lifetime) 4000 else 400 };       // $40 lifetime, $4 annual default
    };
    
    // Premium pricing for short domains
    let domainLength = Text.size(domain);
    let lengthMultiplier = if (domainLength <= 2) {
      10 // 10x for 1-2 character domains
    } else if (domainLength <= 3) {
      5  // 5x for 3 character domains  
    } else if (domainLength <= 4) {
      2  // 2x for 4 character domains
    } else {
      1  // Normal price for 5+ characters
    };
    
    basePrices * lengthMultiplier
  };

  // 🎨 GENERATE DOMAIN NFT IMAGE URL
  private func generateDomainNFTImage(domain: Text, tld: Text) : Text {
    "https://polyglot.fi/api/domain-nft/" # domain # "." # tld # "/image.svg"
  };

  // 🚀 REVOLUTIONARY UNIVERSAL DOMAIN MINTING
  // Supports ANY TLD: .com, .org, .btc, .eth, .yourTLD - EVERYTHING!
  // Users can mint their existing .com domains or any custom TLD
  public shared(msg) func mintDomain(
    owner: Principal,
    domain: Text,
    tld: Text,        // ANY TLD supported: com, org, btc, eth, etc.
    purchase_price: Nat,
    is_lifetime: Bool,
    metadata: Text,
    image_url: Text
  ) : async Result.Result<{tokenId: Nat}, Text> {
    let tokenId = nextTokenId;
    nextTokenId += 1;

    let domainNFT: DomainNFT = {
      id = tokenId;
      owner = owner;
      domain = domain;
      tld = tld;
      registrar = msg.caller;
      registration_timestamp = Time.now();
      expiry_timestamp = if (is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) }; // 1 year
      metadata = metadata;
      image_url = image_url;
      purchase_price = purchase_price;
      is_lifetime = is_lifetime;
      transfer_count = 0;
      last_resolution_check = Time.now();
      dns_records = [];
    };

    domain_nfts.put(tokenId, domainNFT);
    domain_owners.put(domain, owner);
    
    // Sync with backup canister
    let fullDomain = domain # "." # tld;
    try {
      let wisemanDomainInfo = _convertToWisemanFormat(domainNFT);
      ignore await wisemanGovernCanister.registerDomain(wisemanDomainInfo);
      Debug.print("✅ Domain registered and synced with backup: " # fullDomain);
    } catch (e) {
      Debug.print("⚠️ Domain registered locally but backup sync failed: " # fullDomain);
    };
    
    #ok({ tokenId = tokenId })
  };

  // Bulk domain mint function for mega mint script
  public shared(msg) func mintDomainsBulk(
    owner: Principal,
    domains: [{ domain: Text; tld: Text; purchase_price: Nat; is_lifetime: Bool; metadata: Text; image_url: Text }],
    _batch_id: Text
  ) : async Result.Result<{count: Nat; tokenIds: [Nat]}, Text> {
    let tokenIds = Array.tabulate<Nat>(domains.size(), func(i) {
      let tokenId = nextTokenId + i;
      tokenId
    });

    var i = 0;
    for (domainData in domains.vals()) {
      let tokenId = tokenIds[i];
      let domainNFT: DomainNFT = {
        id = tokenId;
        owner = owner;
        domain = domainData.domain;
        tld = domainData.tld;
        registrar = msg.caller;
        registration_timestamp = Time.now();
        expiry_timestamp = if (domainData.is_lifetime) { null } else { ?(Time.now() + (365 * 24 * 60 * 60 * 1_000_000_000)) };
        metadata = domainData.metadata;
        image_url = domainData.image_url;
        purchase_price = domainData.purchase_price;
        is_lifetime = domainData.is_lifetime;
        transfer_count = 0;
        last_resolution_check = Time.now();
        dns_records = [];
      };

      domain_nfts.put(tokenId, domainNFT);
      domain_owners.put(domainData.domain, owner);
      i += 1;
    };

    nextTokenId += domains.size();
    #ok({ count = domains.size(); tokenIds = tokenIds })
  };

  // Verify domain ownership (called by Website Builder)
  public query func verifyDomainOwnership(domain: Text, owner: Principal) : async Bool {
    switch (domain_owners.get(domain)) {
      case (?domainOwner) { domainOwner == owner };
      case (null) { false };
    }
  };

  // Get all domain NFTs
  // DOMAIN RECOVERY FUNCTION - manually restore domains from old storage
  public shared(msg) func recoverDomainsFromOldStorage() : async Result.Result<{recovered: Nat; skipped: Nat}, Text> {
    // Only allow the owner to call this
    if (msg.caller != Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae")) {
      return #err("❌ Access denied: Only owner can recover domains");
    };
    
    var recovered = 0;
    var skipped = 0;
    
    // Migrate domains from old storage to current storage
    for ((id, domain) in domain_nfts_entries.vals()) {
      switch (domain_nfts.get(id)) {
        case null {
          // Domain not in current storage, restore it
          domain_nfts.put(id, domain);
          recovered += 1;
        };
        case (?_existing) {
          // Domain already exists in current storage, skip
          skipped += 1;
        };
      };
    };
    
    // Update the stable v2 storage to reflect current state
    domain_nfts_entries_v2 := domain_nfts.entries() |> Iter.toArray(_);
    
    #ok({recovered = recovered; skipped = skipped})
  };

  // Get domains from old storage (for debugging)
  public query func getOldStorageDomains() : async [(Nat, DomainNFT)] {
    domain_nfts_entries
  };

  public query func getAllDomainNFTs() : async [(Nat, DomainNFT)] {
    domain_nfts.entries() |> Iter.toArray(_)
  };

  // NEW: Get ALL domains including those in old storage (for recovery)
  public query func getAllDomainsIncludingOld() : async {
    current_storage: [(Nat, DomainNFT)];
    old_storage: [(Nat, DomainNFT)];
    total_count: Nat;
  } {
    let current = domain_nfts.entries() |> Iter.toArray(_);
    let old = domain_nfts_entries;
    {
      current_storage = current;
      old_storage = old;
      total_count = current.size() + old.size();
    }
  };

  // BULK REGISTER ALL NFT DOMAINS TO GLOBAL OWNERSHIP REGISTRY
  public shared(msg) func bulkRegisterDomainsGlobally() : async Result.Result<{registered: Nat; skipped: Nat; errors: Nat}, Text> {
    // Only allow the owner to call this
    if (msg.caller != Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae")) {
      return #err("❌ Access denied: Only owner can bulk register domains");
    };
    
    var registered = 0;
    var skipped = 0;
    var errors = 0;
    
    Debug.print("🔄 Starting bulk domain registration to global registry...");
    
    // Register all NFT domains to global ownership registry
    for ((tokenId, domainNFT) in domain_nfts.entries()) {
      let fullDomain = domainNFT.domain # "." # domainNFT.tld;
      
      // Check if already registered globally
      switch(domain_owners.get(fullDomain)) {
        case (?existingOwner) {
          if (existingOwner == domainNFT.owner) {
            skipped += 1; // Already correctly registered
            Debug.print("✅ " # fullDomain # " already registered to correct owner");
          } else {
            errors += 1; // Conflict - registered to different owner
            Debug.print("❌ " # fullDomain # " registered to different owner: " # Principal.toText(existingOwner));
          };
        };
        case (null) {
          // Not registered globally - register it now
          domain_owners.put(fullDomain, domainNFT.owner);
          registered += 1;
          Debug.print("🆕 " # fullDomain # " registered globally to " # Principal.toText(domainNFT.owner));
        };
      };
    };
    
    // Update stable storage
    domain_owners_entries := domain_owners.entries() |> Iter.toArray(_);
    
    Debug.print("🎯 Bulk registration complete: " # Nat.toText(registered) # " registered, " # Nat.toText(skipped) # " skipped, " # Nat.toText(errors) # " errors");
    
    #ok({
      registered = registered;
      skipped = skipped;
      errors = errors;
    })
  };

  // ===== WISEMANGOVERN-COMPATIBLE FUNCTIONS =====
  
  // Convert DomainNFT to WisemanDomainInfo format
  private func _convertToWisemanFormat(nft: DomainNFT): WisemanDomainInfo {
    let transferHistory: [WisemanTransferRecord] = []; // Would need to be tracked separately
    {
      domain = nft.domain # "." # nft.tld;
      tld = nft.tld;
      owner = nft.owner;
      registeredAt = nft.registration_timestamp;
      expiresAt = nft.expiry_timestamp;
      isLifetime = nft.is_lifetime;
      metadata = {
        name = nft.domain # "." # nft.tld;
        description = nft.metadata;
        image_url = nft.image_url;
        website_url = null;
        social_links = [];
        tags = [];
        purchase_price = nft.purchase_price;
        market_value = null;
      };
      transferHistory = transferHistory;
    }
  };

  // Get domain owner - compatible with WisemanGovern
  public query func getDomainOwner(domain: Text): async ?Principal {
    domain_owners.get(domain)
  };

  // Get domain info - compatible with WisemanGovern  
  public query func getDomainInfo(domain: Text): async ?WisemanDomainInfo {
    // Find the domain NFT first
    for ((tokenId, nft) in domain_nfts.entries()) {
      let fullDomain = nft.domain # "." # nft.tld;
      if (fullDomain == domain) {
        return ?_convertToWisemanFormat(nft);
      };
    };
    null
  };

  // Get all domains by owner - compatible with WisemanGovern
  public query func getAllDomainsBy(owner: Principal): async [WisemanDomainInfo] {
    let buffer = Buffer.Buffer<WisemanDomainInfo>(0);
    for ((tokenId, nft) in domain_nfts.entries()) {
      if (nft.owner == owner) {
        buffer.add(_convertToWisemanFormat(nft));
      };
    };
    Buffer.toArray(buffer)
  };

  // Verify domain ownership - enhanced version
  public query func verifyDomainOwnershipEnhanced(domain: Text, owner: Principal): async Bool {
    switch (domain_owners.get(domain)) {
      case (?domainOwner) { Principal.equal(domainOwner, owner) };
      case null { false };
    }
  };

  // Batch domain check - compatible with WisemanGovern
  public query func batchDomainCheck(domainList: [Text]): async [(Text, ?Principal)] {
    let buffer = Buffer.Buffer<(Text, ?Principal)>(domainList.size());
    for (domain in domainList.vals()) {
      let owner = domain_owners.get(domain);
      buffer.add((domain, owner));
    };
    Buffer.toArray(buffer)
  };

  // Sync with backup canister
  public shared(msg) func syncWithBackupCanister(): async Result.Result<{synced: Nat; failed: Nat}, Text> {
    // Only allow owner to sync
    if (msg.caller != Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae")) {
      return #err("❌ Access denied: Only owner can sync with backup");
    };
    
    var synced = 0;
    var failed = 0;
    
    Debug.print("🔄 Starting sync with WisemanGovern backup canister...");
    
    // Convert all domains to WisemanGovern format and sync
    let allDomains = Buffer.Buffer<WisemanDomainInfo>(0);
    for ((tokenId, nft) in domain_nfts.entries()) {
      allDomains.add(_convertToWisemanFormat(nft));
    };
    
    // Batch register with backup canister
    try {
      let result = await wisemanGovernCanister.batchRegisterDomains(Buffer.toArray(allDomains));
      synced := result.successful.size();
      failed := result.failed.size();
      
      Debug.print("✅ Sync complete: " # Nat.toText(synced) # " synced, " # Nat.toText(failed) # " failed");
    } catch (e) {
      Debug.print("❌ Sync failed: " # Error.message(e));
      return #err("Sync failed with backup canister");
    };
    
    #ok({synced = synced; failed = failed})
  };

  // Get total domains - compatible with WisemanGovern
  public query func getTotalDomains(): async Nat {
    domain_nfts.size()
  };

  // Get domain count for owner - compatible with WisemanGovern
  public query func getDomainCount(owner: Principal): async Nat {
    var count = 0;
    for ((tokenId, nft) in domain_nfts.entries()) {
      if (nft.owner == owner) {
        count += 1;
      };
    };
    count
  };

  // Get domains owned by specific user
  public query func getDomainsByOwner(owner: Principal) : async [(Nat, DomainNFT)] {
    domain_nfts.entries() 
    |> Iter.toArray(_)
    |> Array.filter(_, func((_id, domain): (Nat, DomainNFT)): Bool { domain.owner == owner })
  };

  // Update domain image URL (for custom NFT artwork)
  public shared(msg) func updateDomainImage(tokenId: Nat, newImageUrl: Text) : async Result.Result<(), Text> {
    switch(domain_nfts.get(tokenId)) {
      case (null) { #err("Domain not found") };
      case (?domain) {
        if (domain.owner != msg.caller) {
          return #err("Only domain owner can update image");
        };
        
        let updatedDomain: DomainNFT = {
          domain with
          image_url = newImageUrl;
        };
        
        domain_nfts.put(tokenId, updatedDomain);
        domain_owners.put(domain.domain, updatedDomain.owner);
        #ok()
      };
    };
  };

  // Batch update domain images (for admin use)
  public shared(msg) func batchUpdateDomainImages(updates: [(Nat, Text)]) : async Result.Result<Nat, Text> {
    var successCount: Nat = 0;
    
    for ((tokenId, imageUrl) in updates.vals()) {
      switch(domain_nfts.get(tokenId)) {
        case (?domain) {
          if (domain.owner == msg.caller) {
            let updatedDomain: DomainNFT = {
              domain with
              image_url = imageUrl;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            domain_owners.put(domain.domain, updatedDomain.owner);
            successCount += 1;
          };
        };
        case (null) { /* Skip missing domains */ };
      };
    };
    
    #ok(successCount)
  };

  // Check if domain is available
  public query func isDomainAvailable(domain: Text) : async Bool {
    switch (domain_owners.get(domain)) {
      case (?_) { false }; // Domain is taken
      case (null) { true }; // Domain is available
    }
  };

  // Transfer domain ownership
  public shared(msg) func transferDomain(tokenId: Nat, newOwner: Principal) : async Result.Result<(), Text> {
    switch (domain_nfts.get(tokenId)) {
      case (?domainNFT) {
        if (domainNFT.owner != msg.caller) {
          return #err("Only domain owner can transfer");
        };
        
        let updatedDomain: DomainNFT = {
          domainNFT with 
          owner = newOwner;
          transfer_count = domainNFT.transfer_count + 1;
        };
        
        domain_nfts.put(tokenId, updatedDomain);
        domain_owners.put(domainNFT.domain, newOwner);
        #ok()
      };
      case (null) { #err("Domain not found") };
    }
  };

  // Transfer domain by domain name - compatible with WisemanGovern
  public shared(msg) func transferDomainByName(domain: Text, newOwner: Principal, transferType: WisemanTransferType) : async Result.Result<(), Text> {
    // Find the domain NFT
    var foundTokenId: ?Nat = null;
    for ((tokenId, nft) in domain_nfts.entries()) {
      let fullDomain = nft.domain # "." # nft.tld;
      if (fullDomain == domain) {
        foundTokenId := ?tokenId;
      };
    };

    switch (foundTokenId) {
      case (?tokenId) {
        switch (domain_nfts.get(tokenId)) {
          case (?domainNFT) {
            if (domainNFT.owner != msg.caller) {
              return #err("Only domain owner can transfer");
            };
            
            let updatedDomain: DomainNFT = {
              domainNFT with 
              owner = newOwner;
              transfer_count = domainNFT.transfer_count + 1;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            domain_owners.put(domain, newOwner);
            
            // Sync with backup canister
            try {
              let wisemanDomainInfo = _convertToWisemanFormat(updatedDomain);
              ignore await wisemanGovernCanister.transferDomain(domain, newOwner, transferType);
              Debug.print("✅ Domain transfer synced with backup: " # domain);
            } catch (e) {
              Debug.print("⚠️ Domain transferred locally but backup sync failed: " # domain);
            };
            
            #ok()
          };
          case (null) { #err("Domain NFT not found") };
        }
      };
      case (null) { #err("Domain not found: " # domain) };
    }
  };

  // 🌐 DNS MANAGEMENT SYSTEM FOR .ZEN DOMAINS
  
  // Set DNS record for a domain (only domain owner can do this)
  public shared(msg) func setDNSRecord(domain: Text, recordType: Text, value: Text) : async Result.Result<(), Text> {
    // Verify domain ownership
    switch (domain_owners.get(domain)) {
      case (?owner) {
        if (owner != msg.caller) {
          return #err("Only domain owner can set DNS records");
        };
        
        // Find the domain NFT and update DNS records
        for ((tokenId, domainNFT) in domain_nfts.entries()) {
          if (domainNFT.domain == domain) {
            let updatedRecords = Array.append(
              Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != recordType }),
              [(recordType, value)]
            );
            
            let updatedDomain = {
              id = domainNFT.id;
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              registrar = domainNFT.registrar;
              registration_timestamp = domainNFT.registration_timestamp;
              expiry_timestamp = domainNFT.expiry_timestamp;
              metadata = domainNFT.metadata;
              image_url = domainNFT.image_url;
              purchase_price = domainNFT.purchase_price;
              is_lifetime = domainNFT.is_lifetime;
              transfer_count = domainNFT.transfer_count;
              last_resolution_check = Time.now();
              dns_records = updatedRecords;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            Debug.print("🌐 DNS record set: " # domain # " " # recordType # " -> " # value);
            return #ok();
          };
        };
        #err("Domain NFT not found")
      };
      case (null) { #err("Domain not found") };
    }
  };
  
  // 🌟 PORTAL API - Get domains for dynamic portal loading
  public query func getPortalDomains() : async {
    totalDomains: Nat;
    tldCounts: [(Text, Nat)];
    featuredDomains: [{domain: Text; tld: Text; description: Text}];
  } {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    // Count domains by TLD
    var tldCountsMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      let currentCount = switch(tldCountsMap.get(domainNFT.tld)) {
        case(?count) { count };
        case(null) { 0 };
      };
      tldCountsMap.put(domainNFT.tld, currentCount + 1);
    };
    
    // Featured domains for the portal
    let featuredDomains = [
      {domain = "polyglot"; tld = "btc"; description = "Revolutionary Internet Portal"},
      {domain = "defi"; tld = "eth"; description = "Decentralized Finance Hub"},
      {domain = "nft"; tld = "sol"; description = "NFT Marketplace & Gallery"},
      {domain = "web3"; tld = "dao"; description = "DAO Governance Tools"},
      {domain = "gaming"; tld = "zen"; description = "Web3 Gaming Platform"},
      {domain = "wallet"; tld = "crypto"; description = "Multi-Chain Wallet"},
      {domain = "marketplace"; tld = "shop"; description = "Decentralized Commerce"},
      {domain = "art"; tld = "nft"; description = "Digital Art Collection"}
    ];
    
    {
      totalDomains = allDomains.size();
      tldCounts = tldCountsMap.entries() |> Iter.toArray(_);
      featuredDomains = featuredDomains;
    }
  };

  // 🔍 PORTAL API - Search domains
  public query func searchDomains(searchTerm: Text) : async [{domain: Text; tld: Text; owner: Principal}] {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    let searchLower = Text.toLowercase(searchTerm);
    
    let matchedDomains = Array.mapFilter<(Nat, DomainNFT), {domain: Text; tld: Text; owner: Principal}>(
      allDomains,
      func((_, domainNFT)) {
        let domainLower = Text.toLowercase(domainNFT.domain);
        let tldLower = Text.toLowercase(domainNFT.tld);
        
        if (Text.contains(domainLower, #text(searchLower)) or 
            Text.contains(tldLower, #text(searchLower))) {
          ?{
            domain = domainNFT.domain;
            tld = domainNFT.tld;
            owner = domainNFT.owner;
          }
        } else {
          null
        }
      }
    );
    
    // Return first 50 matches
    let maxResults = if (matchedDomains.size() > 50) { 50 } else { matchedDomains.size() };
    Array.tabulate<{domain: Text; tld: Text; owner: Principal}>(maxResults, func(i) { matchedDomains[i] })
  };

  // 📊 PORTAL API - Get TLD statistics
  public query func getTLDStats() : async [(Text, {count: Nat; featured: Bool})] {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    var tldStatsMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      let currentCount = switch(tldStatsMap.get(domainNFT.tld)) {
        case(?count) { count };
        case(null) { 0 };
      };
      tldStatsMap.put(domainNFT.tld, currentCount + 1);
    };
    
    let featuredTLDs = ["btc", "eth", "sol", "zen", "icp", "defi", "nft", "dao"];
    
    Array.map<(Text, Nat), (Text, {count: Nat; featured: Bool})>(
      tldStatsMap.entries() |> Iter.toArray(_),
      func((tld, count)) {
        let featured = switch(Array.find(featuredTLDs, func(t: Text) : Bool { t == tld })) {
          case(?_) { true };
          case(null) { false };
        };
        (tld, {count = count; featured = featured})
      }
    )
  };

  // 📊 PORTAL API - Get portal statistics
  public query func getPortalStats() : async {
    totalDomains: Nat;
    totalTLDs: Nat;
    totalOwners: Nat;
    recentDomains: [{domain: Text; tld: Text; timestamp: Int}];
  } {
    let allDomains = domain_nfts.entries() |> Iter.toArray(_);
    
    // Count unique TLDs
    var tldSet = Map.HashMap<Text, Bool>(0, Text.equal, Text.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      tldSet.put(domainNFT.tld, true);
    };
    
    // Count unique owners
    var ownerSet = Map.HashMap<Principal, Bool>(0, Principal.equal, Principal.hash);
    for ((_, domainNFT) in allDomains.vals()) {
      ownerSet.put(domainNFT.owner, true);
    };
    
    // Get recent domains (last 10)
    let maxRecentDomains = if (allDomains.size() > 10) { 10 } else { allDomains.size() };
    let recentDomains = Array.tabulate<{domain: Text; tld: Text; timestamp: Int}>(
      maxRecentDomains,
      func(i) {
        let (_, domainNFT) = allDomains[allDomains.size() - 1 - i];
        {
          domain = domainNFT.domain;
          tld = domainNFT.tld;
          timestamp = domainNFT.registration_timestamp;
        }
      }
    );
    
    {
      totalDomains = allDomains.size();
      totalTLDs = tldSet.size();
      totalOwners = ownerSet.size();
      recentDomains = recentDomains;
    }
  };

  // Get DNS records for a domain
  public query func getDNSRecords(domain: Text) : async Result.Result<[(Text, Text)], Text> {
    for ((_, domainNFT) in domain_nfts.entries()) {
      if (domainNFT.domain == domain) {
        return #ok(domainNFT.dns_records);
      };
    };
    #err("Domain not found")
  };
  
  // Resolve domain to get DNS records (used by browsers/DNS servers)
  public query func resolveDomain(domain: Text) : async Result.Result<{records: [(Text, Text)]; owner: Principal}, Text> {
    for ((_, domainNFT) in domain_nfts.entries()) {
      if (domainNFT.domain == domain) {
        return #ok({
          records = domainNFT.dns_records;
          owner = domainNFT.owner;
        });
      };
    };
    #err("Domain not found")
  };
  
  // Set default DNS routing for ecosystem domains (admin only)
  public shared(msg) func setEcosystemDomainRouting(domain: Text, canisterId: Text) : async Result.Result<(), Text> {
    // Only allow specific ecosystem domains to be configured
    let ecosystemDomains = ["marketplace", "wallet", "gaming", "analytics", "satoshi", "polyglot"];
    let isEcosystemDomain = Array.find(ecosystemDomains, func(d: Text) : Bool { d == domain });
    
    switch (isEcosystemDomain) {
      case (?_) {
        // Find the domain NFT and set CNAME record
        for ((tokenId, domainNFT) in domain_nfts.entries()) {
          if (domainNFT.domain == domain) {
            let updatedRecords = Array.append(
              Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != "CNAME" }),
              [("CNAME", canisterId # ".ic0.app")]
            );
            
            let updatedDomain = {
              id = domainNFT.id;
              domain = domainNFT.domain;
              tld = domainNFT.tld;
              owner = domainNFT.owner;
              registrar = domainNFT.registrar;
              registration_timestamp = domainNFT.registration_timestamp;
              expiry_timestamp = domainNFT.expiry_timestamp;
              metadata = domainNFT.metadata;
              image_url = domainNFT.image_url;
              purchase_price = domainNFT.purchase_price;
              is_lifetime = domainNFT.is_lifetime;
              transfer_count = domainNFT.transfer_count;
              last_resolution_check = Time.now();
              dns_records = updatedRecords;
            };
            
            domain_nfts.put(tokenId, updatedDomain);
            Debug.print("🏢 Ecosystem domain routing set: " # domain # ".zen -> " # canisterId # ".ic0.app");
            return #ok();
          };
        };
        #err("Ecosystem domain NFT not found")
      };
      case (null) { #err("Not an ecosystem domain") };
    }
  };
  
  // Batch set DNS records for multiple domains (domain owner only)
  public shared(msg) func batchSetDNSRecords(domains: [(Text, Text, Text)]) : async Result.Result<{successCount: Nat}, Text> {
    var successCount = 0;
    
    for ((domain, recordType, value) in domains.vals()) {
      switch (domain_owners.get(domain)) {
        case (?owner) {
          if (owner == msg.caller) {
            // Find and update domain NFT
            for ((tokenId, domainNFT) in domain_nfts.entries()) {
              if (domainNFT.domain == domain) {
                let updatedRecords = Array.append(
                  Array.filter(domainNFT.dns_records, func((rType, _): (Text, Text)) : Bool { rType != recordType }),
                  [(recordType, value)]
                );
                
                let updatedDomain = {
                  id = domainNFT.id;
                  domain = domainNFT.domain;
                  tld = domainNFT.tld;
                  owner = domainNFT.owner;
                  registrar = domainNFT.registrar;
                  registration_timestamp = domainNFT.registration_timestamp;
                  expiry_timestamp = domainNFT.expiry_timestamp;
                  metadata = domainNFT.metadata;
                  image_url = domainNFT.image_url;
                  purchase_price = domainNFT.purchase_price;
                  is_lifetime = domainNFT.is_lifetime;
                  transfer_count = domainNFT.transfer_count;
                  last_resolution_check = Time.now();
                  dns_records = updatedRecords;
                };
                
                domain_nfts.put(tokenId, updatedDomain);
                successCount += 1;
              };
            };
          };
        };
        case (null) { /* Skip domains not found */ };
      };
    };
    
    #ok({successCount = successCount})
  };

  // ===== ADDITIONAL WISEMANGOVERN-COMPATIBLE FUNCTIONS =====
  
  // Get portfolio stats - compatible with WisemanGovern
  public func getPortfolioStats(owner: Principal): async WisemanPortfolioStats {
    let userDomains = await getAllDomainsBy(owner);
    let totalDomains = userDomains.size();
    
    var lifetimeDomains = 0;
    var expiringDomains = 0;
    var totalValue: Nat = 0;
    let tldMap = Map.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    
    let currentTime = Time.now();
    let thirtyDaysInNanos = 30 * 24 * 60 * 60 * 1_000_000_000;
    
    for (domainInfo in userDomains.vals()) {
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
      recentActivity = []; // Would need to track transfer history
    }
  };

  // Batch verify ownership - compatible with WisemanGovern
  public query func batchVerifyOwnership(domainList: [Text], owner: Principal): async [(Text, Bool)] {
    let buffer = Buffer.Buffer<(Text, Bool)>(domainList.size());
    for (domain in domainList.vals()) {
      let isOwner = switch (domain_owners.get(domain)) {
        case (?domainOwner) { Principal.equal(domainOwner, owner) };
        case null { false };
      };
      buffer.add((domain, isOwner));
    };
    Buffer.toArray(buffer)
  };

  // Get system health - compatible with WisemanGovern
  public query func getSystemHealth(): async Text {
    "PolyArt Domain System Operational - " # Nat.toText(domain_nfts.size()) # " domains managed, synced with WisemanGovern backup"
  };

  // Get version with backup integration info
  public query func getVersion(): async Text {
    "PolyArt Enhanced v2.0 - Domain NFT System with WisemanGovern Backup Integration"
  };

  // 🌐 HTTP REQUEST HANDLER FOR .ZEN DOMAIN RESOLUTION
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
    
    // Parse the request to extract domain
    let url = request.url;
    let host = getHostFromHeaders(request.headers);
    
    Debug.print("🌐 HTTP Request - URL: " # url # " Host: " # host);
    
    // 🚀 REVOLUTIONARY PORTAL MODE - Check IC canister access FIRST
    if (Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai")) or Text.contains(host, #text("ic0.app"))) {
      Debug.print("🎯 Portal mode activated for IC canister access");
      return serveRevolutionaryPortal();
    };
    
    // 🌐 ENHANCED DNS BRIDGE - Handle all supported TLDs
    switch(extractDomainAndTLD(host)) {
      case(?{domain; tld}) {
        Debug.print("✅ Supported domain detected: " # domain # "." # tld);
        
        // 🏠 ECOSYSTEM ROUTING (for ALL supported TLDs)
        // Check if this is an ecosystem domain across any TLD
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
            // 🚀 SERVE POLYGLOT.BTC DIRECTLY - No redirect needed!
            Debug.print("🎯 Serving polyglot.btc directly from PolyArt canister");
            return serveRevolutionaryPortal();
          };
          case (_) {
            // For all other domains, redirect to frontend with full domain info
            return redirectTo("https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/domain/" # domain # "." # tld);
          };
        };
      };
      case(null) {
        Debug.print("❌ Unsupported domain: " # host);
        
        // 🚀 REVOLUTIONARY PORTAL MODE - Direct IC canister access
        if (Text.contains(host, #text("vzfue-giaaa-aaaao-a4oya-cai")) or Text.contains(host, #text("ic0.app"))) {
          Debug.print("🎯 Portal mode activated for IC canister access");
          return serveRevolutionaryPortal();
        };
        
        // Return 404 for unsupported domains
        return {
          status_code = 404;
          headers = [("content-type", "text/html")];
          body = Blob.toArray(Text.encodeUtf8("<h1>Domain not supported</h1><p>The domain <strong>" # host # "</strong> is not supported by Polyglot Domain Registry.</p><p>Supported TLDs: .zen, .btc, .eth, .sol, .icp, and 27 more!</p>"));
          streaming_strategy = null;
        };
      };
    };
  };
  
  // 🌐 REVOLUTIONARY UNIVERSAL DNS PARSER - WORKS WITH ANY TLD!
  // Supports .com, .org, .btc, .eth, .yourCustomTLD - EVERYTHING!
  private func extractDomainAndTLD(host: Text) : ?{domain: Text; tld: Text} {
    // Find the last dot in the host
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
        // Extract domain (everything before the last dot)
        if (dotIndex > 0 and dotIndex < hostChars.size() - 1) {
          let domainChars = Array.tabulate<Char>(dotIndex, func(i) = hostChars[i]);
          let tldChars = Array.tabulate<Char>(hostChars.size() - dotIndex - 1, func(i) = hostChars[dotIndex + 1 + i]);
          
          let domain = Text.fromArray(domainChars);
          let tld = Text.fromArray(tldChars);
          
          // Validate that we have both domain and TLD
          if (domain.size() > 0 and tld.size() > 0) {
            return ?{domain = domain; tld = tld};
          };
        };
      };
      case null {
        // No dot found - treat as single domain with implicit TLD
        if (host.size() > 0) {
          return ?{domain = host; tld = "btc"}; // Default to .btc for single names
        };
      };
    };
    return null;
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
  
  // 🚀 REVOLUTIONARY PORTAL - Enhanced dynamic version
  private func serveRevolutionaryPortal() : {
    status_code: Nat16;
    headers: [(Text, Text)];
    body: [Nat8];
    streaming_strategy: ?{callback: shared () -> async ()};
  } {
    let portalHTML = "<!DOCTYPE html>
<html lang=\"en\">
<head>
    <meta charset=\"UTF-8\">
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
    
    <!-- Primary SEO Meta Tags -->
    <title>🚀 Revolutionary Internet Portal - Access 956+ Decentralized Domains | Polyglot.fi</title>
    <meta name=\"description\" content=\"Revolutionary Internet Portal: Access 956+ decentralized domains across 32 custom TLDs (.btc, .eth, .sol, .zen, .dao). Bypass traditional DNS with blockchain-native domains on Internet Computer.\">
    <meta name=\"keywords\" content=\"decentralized domains, blockchain DNS, web3 domains, Internet Computer, revolutionary internet, .btc domains, .eth domains, .sol domains, polyglot.btc, DNS alternative, decentralized web\">
    <meta name=\"author\" content=\"Polyglot.fi Revolutionary Internet\">
    <meta name=\"robots\" content=\"index, follow, max-image-preview:large, max-snippet:-1, max-video-preview:-1\">
    
    <!-- Open Graph / Facebook -->
    <meta property=\"og:type\" content=\"website\">
    <meta property=\"og:url\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    <meta property=\"og:title\" content=\"🚀 Revolutionary Internet Portal - Access 956+ Decentralized Domains\">
    <meta property=\"og:description\" content=\"Revolutionary Internet Portal: Access 956+ decentralized domains across 32 custom TLDs. Bypass traditional DNS with blockchain-native domains on Internet Computer.\">
    <meta property=\"og:image\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/portal-social-image.png\">
    <meta property=\"og:image:width\" content=\"1200\">
    <meta property=\"og:image:height\" content=\"630\">
    <meta property=\"og:site_name\" content=\"Polyglot.fi Revolutionary Internet\">
    
    <!-- Twitter -->
    <meta property=\"twitter:card\" content=\"summary_large_image\">
    <meta property=\"twitter:url\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    <meta property=\"twitter:title\" content=\"🚀 Revolutionary Internet Portal - Access 956+ Decentralized Domains\">
    <meta property=\"twitter:description\" content=\"Revolutionary Internet Portal: Access 956+ decentralized domains across 32 custom TLDs. Bypass traditional DNS with blockchain-native domains.\">
    <meta property=\"twitter:image\" content=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/portal-social-image.png\">
    <meta property=\"twitter:creator\" content=\"@PolyglotFi\">
    
    <!-- Additional SEO -->
    <meta name=\"theme-color\" content=\"#667eea\">
    <link rel=\"canonical\" href=\"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\">
    
    <!-- JSON-LD Structured Data -->
    <script type=\"application/ld+json\">
    {
        \"@context\": \"https://schema.org\",
        \"@type\": \"WebApplication\",
        \"name\": \"Revolutionary Internet Portal\",
        \"description\": \"Access 956+ decentralized domains across 32 custom TLDs (.btc, .eth, .sol, .zen, .dao). Bypass traditional DNS with blockchain-native domains on Internet Computer.\",
        \"url\": \"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/\",
        \"applicationCategory\": \"WebApplication\",
        \"operatingSystem\": \"Web Browser\",
        \"offers\": {
            \"@type\": \"Offer\",
            \"price\": \"0\",
            \"priceCurrency\": \"USD\"
        },
        \"creator\": {
            \"@type\": \"Organization\",
            \"name\": \"Polyglot.fi\",
            \"url\": \"https://polyglot.fi\"
        },
        \"keywords\": [\"decentralized domains\", \"blockchain DNS\", \"web3 domains\", \"Internet Computer\", \"revolutionary internet\"],
        \"mainEntity\": {
            \"@type\": \"Dataset\",
            \"name\": \"Revolutionary Domain Registry\",
            \"description\": \"956+ decentralized domains across 32 custom TLDs\",
            \"keywords\": [\"decentralized domains\", \"blockchain DNS\", \"web3 domains\"],
            \"distribution\": {
                \"@type\": \"DataDownload\",
                \"encodingFormat\": \"application/json\",
                \"contentUrl\": \"https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/?candid&method=getPortalDomains\"
            }
        }
    }
    </script>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'SF Pro Display', -apple-system, system-ui, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white; min-height: 100vh; padding: 20px;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        h1 { font-size: 3rem; text-align: center; margin: 2rem 0; 
             text-shadow: 2px 2px 4px rgba(0,0,0,0.3); }
        .subtitle { text-align: center; font-size: 1.2rem; margin-bottom: 3rem; opacity: 0.9; }
        .stats { display: flex; justify-content: center; gap: 2rem; margin: 2rem 0; flex-wrap: wrap; }
        .stat { background: rgba(255,255,255,0.1); padding: 1rem 2rem; border-radius: 10px; text-align: center; }
        .stat-number { font-size: 2rem; font-weight: bold; display: block; }
        .search-container { max-width: 600px; margin: 2rem auto; position: relative; }
        .domain-search { 
            width: 100%; padding: 1rem 1rem 1rem 3rem; font-size: 1.1rem; border: none; border-radius: 10px;
            background: rgba(255,255,255,0.9); color: #333;
        }
        .search-icon { position: absolute; left: 1rem; top: 50%; transform: translateY(-50%); font-size: 1.2rem; color: #666; }
        .search-results { 
            background: rgba(255,255,255,0.95); color: #333; border-radius: 10px; margin-top: 0.5rem;
            max-height: 300px; overflow-y: auto; display: none; position: absolute; width: 100%; z-index: 100;
        }
        .search-result { padding: 0.75rem 1rem; border-bottom: 1px solid #eee; cursor: pointer; }
        .search-result:hover { background: rgba(102, 126, 234, 0.1); }
        .revolutionary-message { 
            text-align: center; margin: 3rem 0; padding: 2rem;
            background: rgba(255,255,255,0.1); border-radius: 15px;
            border: 1px solid rgba(255,255,255,0.2);
        }
        .featured-domains { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1rem; margin: 2rem 0; }
        .domain-card { 
            background: rgba(255,255,255,0.1); padding: 1.5rem; border-radius: 10px;
            text-align: center; transition: all 0.3s ease; cursor: pointer;
            border: 1px solid rgba(255,255,255,0.2);
        }
        .domain-card:hover { background: rgba(255,255,255,0.2); transform: translateY(-2px); }
        .domain-name { font-size: 1.3rem; font-weight: bold; margin-bottom: 0.5rem; }
        .domain-desc { opacity: 0.8; font-size: 0.9rem; }
        .tld-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(120px, 1fr)); gap: 1rem; margin: 2rem 0; }
        .tld-button { 
            background: rgba(255,255,255,0.2); border: none; color: white; padding: 0.75rem 1rem;
            border-radius: 8px; cursor: pointer; font-size: 1rem; font-weight: 600;
            transition: all 0.3s ease; border: 1px solid rgba(255,255,255,0.3);
            display: flex; flex-direction: column; align-items: center; gap: 0.25rem;
        }
        .tld-button:hover { background: rgba(255,255,255,0.3); transform: translateY(-2px); }
        .tld-count { font-size: 0.8rem; opacity: 0.8; }
        .bookmark-instruction { 
            background: rgba(255,215,0,0.2); padding: 1.5rem; border-radius: 10px;
            border: 2px solid gold; margin: 2rem 0; text-align: center;
        }
        .qr-section { 
            background: rgba(255,255,255,0.1); padding: 2rem; border-radius: 15px; 
            margin: 2rem 0; text-align: center; border: 1px solid rgba(255,255,255,0.2);
        }
        .loading { opacity: 0.6; }
        .share-buttons { display: flex; justify-content: center; gap: 1rem; margin: 2rem 0; flex-wrap: wrap; }
        .share-btn { 
            background: rgba(255,255,255,0.2); color: white; border: none; padding: 0.75rem 1.5rem;
            border-radius: 8px; cursor: pointer; font-weight: 600; transition: all 0.3s ease;
        }
        .share-btn:hover { background: rgba(255,255,255,0.3); }
    </style>
</head>
<body>
    <div class=\"container\">
        <h1>🚀 Revolutionary Internet Portal</h1>
        <p class=\"subtitle\">Access Revolutionary Domains Across Multiple TLDs - Powered by Internet Computer</p>
        
        <div class=\"stats\" id=\"dynamicStats\">
            <div class=\"stat\"><span class=\"stat-number\" id=\"domainCount\">Loading...</span><br>Domains</div>
            <div class=\"stat\"><span class=\"stat-number\" id=\"tldCount\">Loading...</span><br>TLDs</div>
            <div class=\"stat\"><span class=\"stat-number\">100%</span><br>Decentralized</div>
            <div class=\"stat\"><span class=\"stat-number\">∞</span><br>Uncensorable</div>
        </div>
        
        <div class=\"bookmark-instruction\">
            ⭐ <strong>Bookmark this portal:</strong> vzfue-giaaa-aaaao-a4oya-cai.ic0.app<br>
            Your gateway to the Revolutionary Internet - Share it everywhere!
        </div>
        
        <div class=\"search-container\">
            <div class=\"search-icon\">🔍</div>
            <input type=\"text\" class=\"domain-search\" id=\"domainSearch\" placeholder=\"Search revolutionary domains... (e.g. 'polyglot', 'defi', 'btc')\">
            <div class=\"search-results\" id=\"searchResults\"></div>
        </div>
        
        <div class=\"revolutionary-message\">
            <h2>🌟 Welcome to Internet Freedom</h2>
            <p>You've discovered a parallel internet infrastructure that bypasses traditional DNS entirely. 
            These revolutionary domains (.btc, .eth, .zen, .sol, .dao, .defi, .nft, .web3) exist on the Internet Computer blockchain 
            and cannot be censored, controlled, or taken down by traditional authorities.</p>
            <p><strong>This is the future of the internet - decentralized, unstoppable, revolutionary.</strong></p>
        </div>
        
        <h2 style=\"text-align: center; margin: 2rem 0;\">🎯 Featured Revolutionary Domains:</h2>
        <div class=\"featured-domains\" id=\"featuredDomains\">
            <div class=\"loading\">Loading featured domains...</div>
        </div>
        
        <h2 style=\"text-align: center; margin: 2rem 0;\">🌐 Revolutionary TLD Directory:</h2>
        <div class=\"tld-grid\" id=\"tldGrid\">
            <div class=\"loading\">Loading TLD statistics...</div>
        </div>
        
        <div class=\"qr-section\">
            <h3>📱 Mobile Access & Sharing</h3>
            <p>Generate QR codes for instant access to revolutionary domains</p>
            <div class=\"share-buttons\">
                <button class=\"share-btn\" onclick=\"generateQR('polyglot.btc')\">📱 polyglot.btc QR</button>
                <button class=\"share-btn\" onclick=\"generateQR('defi.eth')\">📱 defi.eth QR</button>
                <button class=\"share-btn\" onclick=\"generateQR('nft.sol')\">📱 nft.sol QR</button>
                <button class=\"share-btn\" onclick=\"sharePortal()\">🔗 Share Portal</button>
            </div>
        </div>
        
        <div style=\"text-align: center; margin: 3rem 0; opacity: 0.8;\">
            <p>🔥 Revolutionary Internet Infrastructure - Built on Internet Computer</p>
            <p>🌟 Decentralized • Uncensorable • Community Owned • Blockchain Native</p>
            <p><strong>Share this portal:</strong> vzfue-giaaa-aaaao-a4oya-cai.ic0.app</p>
            <div style=\"margin: 2rem 0; padding: 1.5rem; background: rgba(255,255,255,0.1); border-radius: 15px; border: 1px solid rgba(255,255,255,0.2);\">
                <p style=\"font-size: 1.1em; margin-bottom: 1rem;\">🌟 <strong>Join the Revolutionary Internet Community</strong></p>
                
                <div style=\"display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px; margin: 1rem 0;\">
                    <a href=\"https://twitter.com/Polyglotfi_BTC\" target=\"_blank\" style=\"display: block; background: #1DA1F2; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">🐦 @Polyglotfi_BTC</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Daily revolutionary internet updates</div>
                    </a>
                    
                    <a href=\"https://tiktok.com/@polyglot.btc\" target=\"_blank\" style=\"display: block; background: #fe2c55; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">📱 polyglot.btc</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Viral videos about secret internet</div>
                    </a>
                    
                    <a href=\"https://discord.gg/polyglotbtc\" target=\"_blank\" style=\"display: block; background: #5865F2; color: white; padding: 15px; border-radius: 15px; text-decoration: none; text-align: center;\">
                        <div style=\"font-size: 1.2em; margin-bottom: 5px;\">💬 Polyglot.btc</div>
                        <div style=\"font-size: 0.9em; opacity: 0.9;\">Community of revolutionary explorers</div>
                    </a>
                </div>
                
                <div style=\"text-align: center; margin-top: 1.5rem; padding: 1rem; background: rgba(255,255,255,0.05); border-radius: 10px;\">
                    <p style=\"margin-bottom: 1rem; font-weight: bold;\">� The Revolution is Multi-Platform</p>
                    <p style=\"font-size: 0.9em; opacity: 0.9;\">📱 Discover on TikTok → 💬 Learn on Discord → 🐦 Share on Twitter → 🌐 Access via Portal</p>
                </div>
                
                <div style=\"margin-top: 1.5rem; text-align: center;\">
                    <button onclick=\"shareToTwitter()\" style=\"background: #1DA1F2; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        📱 Tweet About Portal
                    </button>
                    <button onclick=\"shareToTikTok()\" style=\"background: #fe2c55; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        🎵 TikTok Challenge
                    </button>
                    <button onclick=\"shareToDiscord()\" style=\"background: #5865F2; color: white; border: none; padding: 10px 20px; border-radius: 20px; cursor: pointer; margin: 5px;\">
                        � Share in Discord
                    </button>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Portal functionality will be enhanced with backend integration
        let searchTimeout;
        const searchInput = document.getElementById('domainSearch');
        const searchResults = document.getElementById('searchResults');
        
        searchInput.addEventListener('input', function() {
            clearTimeout(searchTimeout);
            const query = this.value.trim();
            
            if (query.length < 2) {
                searchResults.style.display = 'none';
                return;
            }
            
            searchTimeout = setTimeout(() => {
                // Call the real search API
                searchResults.innerHTML = '<div class=\"search-result\">🔍 Searching revolutionary domains...</div>';
                searchResults.style.display = 'block';
                performSearch(query);
            }, 300);
        });
        
        // Close search results when clicking outside
        document.addEventListener('click', function(e) {
            if (!e.target.closest('.search-container')) {
                searchResults.style.display = 'none';
            }
        });
        
        function visitDomain(domain, tld) {
            const portalUrl = `https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/domain/${domain}.${tld}`;
            window.open(portalUrl, '_blank');
        }
        
        function generateQR(domain) {
            const portalUrl = `https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/visit/${domain}`;
            alert(`📱 QR Code for ${domain}\\n\\nURL: ${portalUrl}\\n\\nQR generation coming soon!`);
        }
        
        function sharePortal() {
            const portalUrl = 'https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app';
            const shareText = '🚀 Check out the Revolutionary Internet Portal - access 956+ decentralized domains that bypass traditional DNS!';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal',
                    text: shareText,
                    url: portalUrl
                });
            } else {
                navigator.clipboard.writeText(portalUrl + ' - ' + shareText);
                alert('Portal link copied to clipboard!');
            }
        }
        
        // Twitter-specific sharing functions
        function shareToTwitter() {
            const portalUrl = 'https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app';
            const tweetText = '🚀 Just discovered the Revolutionary Internet Portal by @Polyglotfi_BTC - access 956+ decentralized domains across 32 custom TLDs that completely bypass Big Tech DNS! \\n\\n' + portalUrl + '\\n\\n#DecentralizedInternet #Web3Revolution #BitcoinDomains #InternetComputer';
            
            const twitterUrl = `https://twitter.com/intent/tweet?text=${encodeURIComponent(tweetText)}`;
            window.open(twitterUrl, '_blank');
        }
        
        function shareQRCode() {
            const qrText = '🔥 Revolutionary Internet Portal by @Polyglotfi_BTC\\n\\n956+ Decentralized Domains\\n32 Custom TLDs (.btc .eth .sol .zen)\\nCompletely Bypass Big Tech DNS\\n\\nScan to access: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n\\n#RevolutionaryInternet #DecentralizedWeb';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal QR Code',
                    text: qrText
                });
            } else {
                navigator.clipboard.writeText(qrText);
                alert('QR code sharing text copied to clipboard! Share this anywhere to spread the revolution 🚀');
            }
        }
        
        function shareToTikTok() {
            const challengeText = '🚀 THE 956 CHALLENGE: Find all revolutionary domains that bypass Big Tech DNS!\\n\\n' +
                                'I discovered polyglot.btc and 955+ more domains that exist outside traditional internet!\\n\\n' +
                                '📱 TikTok: polyglot.btc\\n' +
                                '💬 Discord: Polyglot.btc\\n' +
                                '🌐 Portal: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n\\n' +
                                '#956Challenge #SecretInternet #PolyglotBTC #RevolutionaryTech';
            
            if (navigator.share) {
                navigator.share({
                    title: 'The 956 Challenge - Revolutionary Internet',
                    text: challengeText
                });
            } else {
                navigator.clipboard.writeText(challengeText);
                alert('TikTok challenge text copied! 🎵 Paste this in your TikTok video description to join the revolution!');
            }
        }
        
        function shareToDiscord() {
            const discordText = '🔥 **REVOLUTIONARY INTERNET PORTAL DISCOVERED!** 🔥\\n\\n' +
                               '956+ decentralized domains that completely bypass Big Tech DNS:\\n' +
                               '• polyglot.btc - Revolutionary Internet Portal\\n' +
                               '• defi.eth - Decentralized Finance Hub\\n' +
                               '• gaming.zen - Web3 Gaming Platform\\n' +
                               '• Plus 953+ more revolutionary domains!\\n\\n' +
                               '🌐 Access Portal: https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app\\n' +
                               '💬 Join Discord: Polyglot.btc\\n' +
                               '🐦 Follow: @Polyglotfi_BTC\\n' +
                               '📱 TikTok: polyglot.btc\\n\\n' +
                               'The decentralized internet revolution is HERE! 🚀';
            
            if (navigator.share) {
                navigator.share({
                    title: 'Revolutionary Internet Portal - Discord Share',
                    text: discordText
                });
            } else {
                navigator.clipboard.writeText(discordText);
                alert('Discord message copied! 💬 Share this in your favorite Discord servers to spread the revolution!');
            }
        }
        
        // Load dynamic data from API
        async function loadPortalData() {
            try {
                // Load portal statistics
                const statsResponse = await fetch('/?candid&method=getPortalStats');
                if (statsResponse.ok) {
                    const stats = await statsResponse.json();
                    document.getElementById('domainCount').textContent = stats.totalDomains.toString();
                    document.getElementById('tldCount').textContent = stats.totalTLDs.toString();
                }
                
                // Load portal domains (includes featured domains and TLD counts)
                const domainsResponse = await fetch('/?candid&method=getPortalDomains');
                if (domainsResponse.ok) {
                    const domainsData = await domainsResponse.json();
                    
                    // Update featured domains
                    const featuredContainer = document.getElementById('featuredDomains');
                    featuredContainer.innerHTML = domainsData.featuredDomains.map(d => `
                        <div class=\"domain-card\" onclick=\"visitDomain('${d.domain}', '${d.tld}')\">
                            <div class=\"domain-name\">${d.domain}.${d.tld}</div>
                            <div class=\"domain-desc\">${d.description}</div>
                        </div>
                    `).join('');
                    
                    // Update TLD grid with real counts
                    const tldContainer = document.getElementById('tldGrid');
                    const sortedTLDs = domainsData.tldCounts.sort((a, b) => b[1] - a[1]);
                    tldContainer.innerHTML = sortedTLDs.map(([tld, count]) => `
                        <button class=\"tld-button\" onclick=\"filterByTLD('${tld}')\">
                            .${tld}
                            <span class=\"tld-count\">${count}</span>
                        </button>
                    `).join('');
                }
            } catch (error) {
                console.error('Failed to load portal data:', error);
                // Fallback to placeholder data if API fails
                document.getElementById('domainCount').textContent = '956+';
                document.getElementById('tldCount').textContent = '32';
                loadFallbackData();
            }
        }
        
        // Fallback data if API fails
        function loadFallbackData() {
            const featuredDomains = [
                {domain: 'polyglot', tld: 'btc', description: 'Revolutionary Internet Portal'},
                {domain: 'defi', tld: 'eth', description: 'Decentralized Finance Hub'},
                {domain: 'nft', tld: 'sol', description: 'NFT Marketplace & Gallery'},
                {domain: 'web3', tld: 'dao', description: 'DAO Governance Tools'},
                {domain: 'gaming', tld: 'zen', description: 'Web3 Gaming Platform'},
                {domain: 'wallet', tld: 'crypto', description: 'Multi-Chain Wallet'}
            ];
            
            const featuredContainer = document.getElementById('featuredDomains');
            featuredContainer.innerHTML = featuredDomains.map(d => `
                <div class=\"domain-card\" onclick=\"visitDomain('${d.domain}', '${d.tld}')\">
                    <div class=\"domain-name\">${d.domain}.${d.tld}</div>
                    <div class=\"domain-desc\">${d.description}</div>
                </div>
            `).join('');
            
            const tlds = [
                {name: 'btc', count: '150+'}, {name: 'eth', count: '120+'}, 
                {name: 'sol', count: '90+'}, {name: 'zen', count: '80+'},
                {name: 'dao', count: '75+'}, {name: 'defi', count: '65+'},
                {name: 'nft', count: '60+'}, {name: 'web3', count: '55+'}
            ];
            
            const tldContainer = document.getElementById('tldGrid');
            tldContainer.innerHTML = tlds.map(t => `
                <button class=\"tld-button\" onclick=\"filterByTLD('${t.name}')\">
                    .${t.name}
                    <span class=\"tld-count\">${t.count}</span>
                </button>
            `).join('');
        }
        
        // Initialize portal data loading
        loadPortalData();
        
        function filterByTLD(tld) {
            alert(`🔍 Filtering by .${tld} domains\\n\\nThis will show all domains with .${tld} TLD`);
        }
        
        // Enhanced search functionality with real API
        async function performSearch(query) {
            try {
                const searchResponse = await fetch(`/?candid&method=searchDomains&args=${encodeURIComponent(JSON.stringify([query]))}`);
                if (searchResponse.ok) {
                    const results = await searchResponse.json();
                    const searchResults = document.getElementById('searchResults');
                    
                    if (results.length === 0) {
                        searchResults.innerHTML = '<div class=\"search-result\">🚫 No revolutionary domains found</div>';
                    } else {
                        searchResults.innerHTML = results.slice(0, 10).map(result => `
                            <div class=\"search-result\" onclick=\"visitDomain('${result.domain}', '${result.tld}')\">
                                <strong>${result.domain}.${result.tld}</strong>
                                <div style=\"font-size: 0.8em; opacity: 0.7;\">Owner: ${result.owner}</div>
                            </div>
                        `).join('');
                    }
                    searchResults.style.display = 'block';
                } else {
                    throw new Error('Search API failed');
                }
            } catch (error) {
                console.error('Search failed:', error);
                const searchResults = document.getElementById('searchResults');
                searchResults.innerHTML = '<div class=\"search-result\">🔍 Search temporarily unavailable</div>';
                searchResults.style.display = 'block';
            }
        }
            alert(`🔍 Filtering by .${tld} domains\\n\\nThis will show all domains with .${tld} TLD`);
        }
    </script>
</body>
</html>";
    
    {
      status_code = 200;
      headers = [
        ("content-type", "text/html; charset=utf-8"),
        ("cache-control", "public, max-age=300"),
        ("x-portal-version", "2.0-dynamic")
      ];
      body = Blob.toArray(Text.encodeUtf8(portalHTML));
      streaming_strategy = null;
    }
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
      body = Blob.toArray(Text.encodeUtf8("Redirecting to " # destination));
      streaming_strategy = null;
    }
  };

  // System functions for upgrades
  // Old stable variable for migration
  private stable var domain_nfts_entries: [(Nat, DomainNFT)] = [];

  system func preupgrade() {
    nfts_entries := nfts.entries() |> Iter.toArray(_);
    canister_creatures_entries := canister_creatures.entries() |> Iter.toArray(_);
    domain_nfts_entries := domain_nfts.entries() |> Iter.toArray(_);
    domain_owners_entries := domain_owners.entries() |> Iter.toArray(_);
    domain_payments_entries := domain_payments.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    nfts_entries := [];
    canister_creatures_entries := [];
    
    // DOMAIN RECOVERY FIX: Migrate old domains instead of clearing them!
    // If we have domains in old storage and they're not in current storage, migrate them
    if (domain_nfts_entries.size() > 0) {
      for ((id, domain) in domain_nfts_entries.vals()) {
        switch (domain_nfts.get(id)) {
          case null {
            // Domain not in current storage, migrate it
            domain_nfts.put(id, domain);
          };
          case (?_existing) {
            // Domain already exists in current storage, keep current version
          };
        };
      };
      // Update the stable variable to reflect the merged data
      domain_nfts_entries_v2 := domain_nfts.entries() |> Iter.toArray(_);
    };
    
    // Now clear the old storage since we've migrated the data
    domain_nfts_entries := [];
    domain_owners_entries := [];
    domain_payments_entries := [];
  };
}
