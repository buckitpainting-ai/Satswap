import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Nat32 "mo:base/Nat32";

actor PolyArt {
  // State for the NFT canister
  private stable var nfts_entries: [(Nat, NFT)] = [];
  private var nfts = Map.fromIter<Nat, NFT>(nfts_entries.vals(), 10, func(a: Nat, b: Nat): Bool { a == b }, func(a: Nat): Nat32 { Nat32.fromNat(a) });
  private stable var nextTokenId: Nat = 0;
  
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

  // The royalty amount is hard-coded at 4%
  let royaltyRate: Nat = 400; // 4% in basis points (10000 = 100%)

  // Function to mint a new NFT, can only be called by the marketplace canister
  public shared(_msg) func mint(
    owner: Principal,
    artist: Principal,
    metadata: Text,
    image_url: Text,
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
      royalty = royaltyRate;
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
    ordinal_id: Text
  ) : async Result.Result<Nat, Text> {
    // This function would be a more complex implementation
    // For this example, we'll assume a successful mint
    
    let tokenId = nextTokenId;
    nextTokenId := nextTokenId + 1;
    
    let newNFT: NFT = {
      id = tokenId;
      owner = owner;
      artist = artist;
      royalty = royaltyRate;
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

  // System functions for upgrades
  system func preupgrade() {
    nfts_entries := nfts.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    nfts_entries := [];
  };
}
