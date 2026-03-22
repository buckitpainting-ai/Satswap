import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Nat32 "mo:base/Nat32";
import Array "mo:base/Array";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Nat "mo:base/Nat";

// 🏰 ENHANCED NFT MARKETPLACE WITH DOMAIN PORTFOLIO INTEGRATION
actor DomainMarketplace {
  
  // Enhanced Listing type with domain-specific fields
  public type DomainListing = {
    id: Nat;
    tokenId: Nat;
    domain: Text;
    tld: Text;
    price: Nat; // in POLY tokens
    seller: Principal;
    category: Text;
    rarity: Text;
    imageUrl: Text;
    description: Text;
    tags: [Text];
    isLifetime: Bool;
    purchasePrice: Nat;
    marketValue: Nat;
    featured: Bool;
    forSaleSign: Text;
    is_moderated: Bool;
    created_at: Int;
  };

  public type PortfolioStats = {
    totalDomains: Nat;
    totalValue: Nat;
    totalMarketValue: Nat;
    forSaleCount: Nat;
    forSaleValue: Nat;
    categories: [(Text, Nat)];
  };

  // State management
  private stable var listings_entries: [(Nat, DomainListing)] = [];
  private var listings = Map.fromIter<Nat, DomainListing>(listings_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var nextListingId: Nat = 1;

  // Owner and ecosystem principal
  let ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  let polyartPrincipal: Principal = Principal.fromText("houma-xiaaa-aaaan-qz5xq-cai"); // Your PolyArt canister

  // 🎨 GENERATE CUSTOM NFT ARTWORK FOR DOMAINS
  public func generateDomainArtwork(domain: Text, tld: Text, category: Text) : async Text {
    let artworkStyles = Map.HashMap<Text, Text>(10, Text.equal, Text.hash);
    
    // Category-specific artwork styles
    artworkStyles.put("singleChar", "https://api.dicebear.com/7.x/identicon/svg?seed=" # domain # "&backgroundColor=ff6b35,f7931e,ffe66d&size=512");
    artworkStyles.put("aiRevolution", "https://api.dicebear.com/7.x/bottts/svg?seed=" # domain # "&backgroundColor=6c5ce7,a55eea,26de81&size=512");
    artworkStyles.put("ultimate", "https://api.dicebear.com/7.x/shapes/svg?seed=" # domain # "&backgroundColor=ffd700,ff6b35,ee5a52&size=512");
    artworkStyles.put("defiProtocols", "https://api.dicebear.com/7.x/miniavs/svg?seed=" # domain # "&backgroundColor=2ed573,1e90ff,ff6348&size=512");
    artworkStyles.put("philosophy", "https://api.dicebear.com/7.x/lorelei/svg?seed=" # domain # "&backgroundColor=9c88ff,fbc531,44bd32&size=512");
    artworkStyles.put("geographic", "https://api.dicebear.com/7.x/thumbs/svg?seed=" # domain # "&backgroundColor=ff9ff3,54a0ff,5f27cd&size=512");
    artworkStyles.put("lifestyle", "https://api.dicebear.com/7.x/fun-emoji/svg?seed=" # domain # "&size=512");
    artworkStyles.put("gaming", "https://api.dicebear.com/7.x/pixel-art/svg?seed=" # domain # "&size=512");
    
    switch (artworkStyles.get(category)) {
      case (?artwork) artwork;
      case null "https://api.dicebear.com/7.x/identicon/svg?seed=" # domain # "&size=512";
    }
  };

  // 🏷️ LIST DOMAIN FOR SALE WITH CUSTOM PRICING
  public shared(msg) func listDomainForSale(
    tokenId: Nat,
    domain: Text,
    tld: Text,
    price: Nat,
    category: Text,
    rarity: Text,
    description: Text,
    tags: [Text],
    purchasePrice: Nat,
    marketValue: Nat
  ) : async Result.Result<Nat, Text> {
    
    // Verify ownership through PolyArt canister
    try {
      let polyart = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
        verifyDomainOwnership : (Text, Principal) -> async Bool;
      };
      let fullDomain = domain # "." # tld;
      let isOwner = await polyart.verifyDomainOwnership(fullDomain, msg.caller);
      if (not isOwner) {
        return #err("Unauthorized: You do not own this domain");
      };
    } catch (_e) {
      return #err("Failed to verify domain ownership via PolyArt");
    };
    
    let listingId = nextListingId;
    nextListingId := nextListingId + 1;
    
    let imageUrl = await generateDomainArtwork(domain, tld, category);
    let featured = price >= 1000000; // Featured if price >= 1M POLY
    let forSaleSign = "🏷️ FOR SALE - " # Nat.toText(price) # " POLY";
    
    let newListing: DomainListing = {
      id = listingId;
      tokenId = tokenId;
      domain = domain;
      tld = tld;
      price = price;
      seller = msg.caller;
      category = category;
      rarity = rarity;
      imageUrl = imageUrl;
      description = description;
      tags = tags;
      isLifetime = true; // All your domains are lifetime
      purchasePrice = purchasePrice;
      marketValue = marketValue;
      featured = featured;
      forSaleSign = forSaleSign;
      is_moderated = false;
      created_at = Time.now();
    };
    
    listings.put(listingId, newListing);
    #ok(listingId)
  };

  // 🛒 ENHANCED BUY DOMAIN FUNCTION
  public shared(msg) func buyDomain(listingId: Nat) : async Result.Result<Text, Text> {
    switch (listings.get(listingId)) {
      case (?listing) {
        // Prevent self-purchase
        if (listing.seller == msg.caller) {
          return #err("Cannot buy your own listing");
        };
        
        // Process payment via ICRC-1 transfer
        let icrc1 = actor("ryjl3-tyaaa-aaaaa-aaaba-cai") : actor {
          icrc1_transfer : ({
            to: { owner: Principal; subaccount: ?[Nat8] };
            amount: Nat;
            fee: ?Nat;
            memo: ?[Nat8];
            from_subaccount: ?[Nat8];
            created_at_time: ?Nat64;
          }) -> async { #Ok: Nat; #Err: { #InsufficientFunds: { balance: Nat }; #BadFee: { expected_fee: Nat }; #TemporarilyUnavailable; #GenericError: { error_code: Nat; message: Text }; #Duplicate: { duplicate_of: Nat }; #BadBurn: { min_burn_amount: Nat }; #CreatedInFuture: { ledger_time: Nat64 }; #TooOld } };
        };
        
        // Calculate fees
        let marketplaceFee = listing.price * 25 / 1000; // 2.5% fee
        let sellerAmount = listing.price - marketplaceFee;
        
        // Transfer seller amount
        let sellerTransfer = await icrc1.icrc1_transfer({
          to = { owner = listing.seller; subaccount = null };
          amount = sellerAmount;
          fee = null;
          memo = null;
          from_subaccount = null;
          created_at_time = null;
        });
        
        switch (sellerTransfer) {
          case (#Err(e)) {
            return #err("Payment failed: " # debug_show(e));
          };
          case (#Ok(_)) {};
        };
        
        // Transfer marketplace fee to owner
        let _feeTransfer = await icrc1.icrc1_transfer({
          to = { owner = ownerPrincipal; subaccount = null };
          amount = marketplaceFee;
          fee = null;
          memo = null;
          from_subaccount = null;
          created_at_time = null;
        });
        
        // Transfer domain NFT to buyer through PolyArt canister
        try {
          let polyart = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
            transferDomain : (Nat, Principal) -> async Result.Result<(), Text>;
          };
          let transferResult = await polyart.transferDomain(listing.tokenId, msg.caller);
          switch (transferResult) {
            case (#err(e)) { return #err("Domain transfer failed: " # e) };
            case (#ok(())) {};
          };
        } catch (_e) {
          return #err("Domain transfer failed — contact support for refund");
        };
        
        ignore listings.remove(listingId);
        #ok("Domain " # listing.domain # "." # listing.tld # " purchased successfully for " # Nat.toText(listing.price) # " POLY!")
      };
      case (null) {
        #err("Listing not found")
      };
    };
  };

  // 📊 GET PORTFOLIO STATISTICS
  public query func getPortfolioStats() : async PortfolioStats {
    let allListings = listings.vals() |> Iter.toArray(_);
    let totalValue = Array.foldLeft<DomainListing, Nat>(allListings, 0, func(acc, listing) { acc + listing.marketValue });
    let forSaleValue = Array.foldLeft<DomainListing, Nat>(allListings, 0, func(acc, listing) { acc + listing.price });
    
    // Count categories
    let categoryMap = Map.HashMap<Text, Nat>(10, Text.equal, Text.hash);
    for (listing in allListings.vals()) {
      switch (categoryMap.get(listing.category)) {
        case (?count) categoryMap.put(listing.category, count + 1);
        case null categoryMap.put(listing.category, 1);
      };
    };
    
    let categories = categoryMap.entries() |> Iter.toArray(_);
    
    {
      totalDomains = allListings.size();
      totalValue = totalValue;
      totalMarketValue = totalValue;
      forSaleCount = allListings.size();
      forSaleValue = forSaleValue;
      categories = categories;
    }
  };

  // 🎯 GET FEATURED LISTINGS (High-value domains)
  public query func getFeaturedListings() : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    Array.filter<DomainListing>(allListings, func(listing) { listing.featured })
  };

  // 🔍 GET LISTINGS BY CATEGORY
  public query func getListingsByCategory(category: Text) : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    Array.filter<DomainListing>(allListings, func(listing) { listing.category == category })
  };

  // 💎 GET LISTINGS BY RARITY
  public query func getListingsByRarity(rarity: Text) : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    Array.filter<DomainListing>(allListings, func(listing) { listing.rarity == rarity })
  };

  // 📈 GET LISTINGS BY PRICE RANGE
  public query func getListingsByPriceRange(minPrice: Nat, maxPrice: Nat) : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    Array.filter<DomainListing>(allListings, func(listing) { 
      listing.price >= minPrice and listing.price <= maxPrice 
    })
  };

  // 🏆 GET TOP VALUABLE DOMAINS
  public query func getTopValueDomains(count: Nat) : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    let sortedByValue = Array.sort<DomainListing>(allListings, func(a, b) {
      if (a.marketValue > b.marketValue) #less
      else if (a.marketValue < b.marketValue) #greater
      else #equal
    });
    Array.subArray<DomainListing>(sortedByValue, 0, count)
  };

  // ⚙️ ADMIN: BULK LIST DOMAINS (for your portfolio)
  public shared(msg) func bulkListDomains(domains: [(Nat, Text, Text, Nat, Text, Text, Text, [Text], Nat, Nat)]) : async Result.Result<[Nat], Text> {
    if (msg.caller != ownerPrincipal) {
      return #err("Unauthorized: Only owner can bulk list domains");
    };
    
    var listingIds: [Nat] = [];
    
    for ((tokenId, domain, tld, price, category, rarity, description, tags, purchasePrice, marketValue) in domains.vals()) {
      let listingResult = await listDomainForSale(tokenId, domain, tld, price, category, rarity, description, tags, purchasePrice, marketValue);
      switch (listingResult) {
        case (#ok(id)) listingIds := Array.append<Nat>(listingIds, [id]);
        case (#err(_)) {}; // Skip errors in bulk operation
      };
    };
    
    #ok(listingIds)
  };

  // 🎨 UPDATE DOMAIN ARTWORK
  public shared(msg) func updateDomainArtwork(listingId: Nat, newImageUrl: Text) : async Result.Result<Text, Text> {
    switch (listings.get(listingId)) {
      case (?listing) {
        if (listing.seller != msg.caller and msg.caller != ownerPrincipal) {
          return #err("Unauthorized: Only seller or owner can update artwork");
        };
        
        let updatedListing = {
          listing with imageUrl = newImageUrl;
        };
        listings.put(listingId, updatedListing);
        #ok("Artwork updated successfully")
      };
      case (null) #err("Listing not found");
    };
  };

  // 💰 UPDATE LISTING PRICE
  public shared(msg) func updateListingPrice(listingId: Nat, newPrice: Nat) : async Result.Result<Text, Text> {
    switch (listings.get(listingId)) {
      case (?listing) {
        if (listing.seller != msg.caller and msg.caller != ownerPrincipal) {
          return #err("Unauthorized: Only seller or owner can update price");
        };
        
        let updatedForSaleSign = "🏷️ FOR SALE - " # Nat.toText(newPrice) # " POLY";
        let updatedListing = {
          listing with 
          price = newPrice;
          forSaleSign = updatedForSaleSign;
          featured = newPrice >= 1000000;
        };
        listings.put(listingId, updatedListing);
        #ok("Price updated to " # Nat.toText(newPrice) # " POLY")
      };
      case (null) #err("Listing not found");
    };
  };

  // 🗑️ REMOVE LISTING
  public shared(msg) func removeListing(listingId: Nat) : async Result.Result<Text, Text> {
    switch (listings.get(listingId)) {
      case (?listing) {
        if (listing.seller != msg.caller and msg.caller != ownerPrincipal) {
          return #err("Unauthorized: Only seller or owner can remove listing");
        };
        
        ignore listings.remove(listingId);
        #ok("Listing removed successfully")
      };
      case (null) #err("Listing not found");
    };
  };

  // 📋 GET ALL LISTINGS
  public query func getAllListings() : async [DomainListing] {
    listings.vals() |> Iter.toArray(_)
  };

  // 🔍 SEARCH LISTINGS
  public query func searchListings(searchTerm: Text) : async [DomainListing] {
    let allListings = listings.vals() |> Iter.toArray(_);
    Array.filter<DomainListing>(allListings, func(listing) {
      Text.contains(listing.domain, #text searchTerm) or
      Text.contains(listing.description, #text searchTerm) or
      Array.find<Text>(listing.tags, func(tag) { Text.contains(tag, #text searchTerm) }) != null
    })
  };

  // System functions for upgrades
  system func preupgrade() {
    listings_entries := listings.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    listings_entries := [];
  };
}
