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

actor PolyArt {
  // State for the NFT canister
  private stable var nfts_entries: [(Nat, NFT)] = [];
  private var nfts = Map.fromIter<Nat, NFT>(nfts_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var nextTokenId: Nat = 0;
  
  // CanisterCreatures ecosystem revenue sharing
  private stable var canister_creatures_entries: [(Nat, CanisterCreature)] = [];
  private var canister_creatures = Map.fromIter<Nat, CanisterCreature>(canister_creatures_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var total_ecosystem_revenue: Nat = 0;
  private stable var last_revenue_distribution: Int = 0;
  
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

  // The royalty amount is hard-coded at 5% for CanisterCreatures
  let canisterCreaturesRoyalty: Nat = 500; // 5% in basis points (10000 = 100%)
  let ecosystemRevenueShare: Nat = 2000; // 20% of platform fees go to holders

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
      |> Array.filter(_, func((id, creature): (Nat, CanisterCreature)): Bool { 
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
    let remaining = if (totalLimit > minted) { totalLimit - minted } else { 0 };
    
    {
      total = totalLimit;
      minted = minted;
      remaining = remaining;
    }
  };

  // ============================================
  // FRONTEND INTEGRATION FUNCTIONS
  // ============================================

  // Function to purchase a CanisterCreature (called from frontend)
  public shared(msg) func purchaseCanisterCreature(
    creatureId: Nat,
    buyer: Text,
    creatureType: CreatureType,
    rarity: RarityTier,
    priceInBTC: Float
  ) : async Result.Result<Nat, Text> {
    // Convert buyer text to Principal
    let buyerPrincipal = try {
      Principal.fromText(buyer)
    } catch (_) {
      return #err("Invalid buyer principal")
    };

    // Generate new token ID
    let tokenId = nextTokenId;
    nextTokenId += 1;

    // Determine discount based on rarity
    let discount = switch(rarity) {
      case(#Common) { 25 };
      case(#Rare) { 50 };
      case(#Epic) { 75 };
      case(#Legendary) { 100 };
    };

    // Create CanisterCreature
    let creature: CanisterCreature = {
      id = tokenId;
      owner = buyerPrincipal;
      creature_type = creatureType;
      rarity = rarity;
      metadata = "CanisterCreature #" # Nat.toText(tokenId);
      image_url = "./authentic-ordinal-collection/generated-variations/ordinal-" # 
                  (if (tokenId < 100) { if (tokenId < 10) "00" else "0" } else "") # 
                  Nat.toText(tokenId) # ".png";
      ordinal_id = "cc-" # Nat.toText(tokenId) # "-" # Int.toText(Time.now());
      minted_timestamp = Time.now();
      trading_fee_discount = discount;
      accumulated_revenue = 0;
      staking_multiplier = 100;
      last_claim_timestamp = Time.now();
      is_staked = false;
      stake_unlock_time = null;
    };

    canister_creatures.put(tokenId, creature);
    #ok(tokenId)
  };

  // Get user's CanisterCreatures for discount calculation
  public query func getUserCanisterCreatures(userPrincipal: Text) : async Result.Result<{creatures: [CanisterCreature]}, Text> {
    let principal = try {
      Principal.fromText(userPrincipal)
    } catch (_) {
      return #err("Invalid principal")
    };

    let userCreatures = Array.filter<CanisterCreature>(
      Iter.toArray(canister_creatures.vals()),
      func(creature) { creature.owner == principal }
    );

    #ok({ creatures = userCreatures })
  };

  // Distribute revenue from NFT marketplace to CanisterCreature holders
  public shared(msg) func distributeRevenue(amount: Nat, token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    last_revenue_distribution := Time.now();
    
    // Revenue is automatically distributed via staking and governance mechanisms
    // Individual claims are handled through calculateRevenueShare function
    
    #ok()
  };

  // Distribute revenue specifically from listing fees
  public shared(msg) func distributeListingRevenue(listingId: Text, amount: Nat, token: Text) : async Result.Result<(), Text> {
    total_ecosystem_revenue += amount;
    #ok()
  };

  // Special launch function to mint CanisterCreature to specific address
  public shared(msg) func mintLaunchCanisterCreature(params: {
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

  // System functions for upgrades
  system func preupgrade() {
    nfts_entries := nfts.entries() |> Iter.toArray(_);
    canister_creatures_entries := canister_creatures.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    nfts_entries := [];
    canister_creatures_entries := [];
  };
}
