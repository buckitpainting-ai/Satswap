import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Nat32 "mo:base/Nat32";

persistent actor NFTMarketplace {
  // ============== ECOSYSTEM ACCESS CONTROL ==============
  transient let OWNER : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Treasury principal — where marketplace fees are routed
  private var treasuryPrincipal : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Legacy aliases
  transient let _profitsPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  transient let ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  /// OWNER-only: update treasury principal
  public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
      if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
      treasuryPrincipal := newTreasury;
      #ok()
  };

  public query func getTreasuryPrincipal() : async Principal { treasuryPrincipal };
  
  // State for the marketplace
  private stable var listings_entries: [(Nat, Listing)] = [];
  private transient var listings = Map.fromIter<Nat, Listing>(listings_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var nextListingId: Nat = 0;
  
  public type Listing = {
    id: Nat;
    nftId: Nat;
    price: Nat;
    seller: Principal;
    is_moderated: Bool;
  };
  
  // Marketplace fees in ckBTC (represented as Nat for simplicity)
  transient let _listingFeeCKBTC = 1000000; // 0.01 ckBTC in satoshis
  transient let _mintingFeeCKBTC = 4000000; // 0.04 ckBTC in satoshis
  
  // Function for an artist to list an NFT for sale
  public shared(msg) func listNFT(nftId: Nat, price: Nat) : async Result.Result<Text, Text> {
    // Check for payment of the 0.01% fee in ckBTC
    // ...
    // Check that the user owns the NFT
    // ...
    
    let listingId = nextListingId;
    nextListingId := nextListingId + 1;
    
    let newListing: Listing = {
      id = listingId;
      nftId = nftId;
      price = price;
      seller = msg.caller;
      is_moderated = false; // Starts as un-moderated
    };
    listings.put(listingId, newListing);
    
    #ok("NFT listed successfully.")
  };
  
  // Function to buy an NFT
  public shared(msg) func buyNFT(listingId: Nat) : async Result.Result<Text, Text> {
    switch (listings.get(listingId)) {
      case (?listing) {
        // Check for payment in POLY
        // Check for approval to move funds
        // ...
        
        // Transfer the NFT to the buyer using ICRC-37
        // ...
        
        // Distribute profits and royalties
        // ...
        
        ignore listings.remove(listingId);
        #ok("NFT purchased successfully.")
      };
      case (null) {
        #err("Listing not found.")
      };
    };
  };

  // Moderation function, can only be called by the owner principal
  public shared(msg) func removeListing(listingId: Nat) : async Text {
    if (msg.caller != ownerPrincipal) {
      return "Unauthorized";
    };
    
    switch (listings.get(listingId)) {
      case (?listing) {
        // Remove the listing and keep the fee as a penalty
        ignore listings.remove(listingId);
        "Listing removed due to moderation."
      };
      case (null) {
        "Listing not found."
      };
    };
  };

  // Query function to get all listings
  public query func getListings() : async [Listing] {
    listings.vals() |> Iter.toArray(_)
  };

  // System functions for upgrades
  system func preupgrade() {
    listings_entries := listings.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    listings_entries := [];
  };
}
