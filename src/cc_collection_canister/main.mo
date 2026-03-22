/// cc_collection_canister — ICRC-7 + ICRC-37 NFT Collection Manager
/// Full ICRC-7 and ICRC-37 (approval) implementation for ICP-native NFTs.
/// Supports: minting with price gate, dynamic metadata via HTTP outcalls,
///           configurable royalty (max 1500 BPS), collection management.
/// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae

import Array       "mo:base/Array";
import Blob        "mo:base/Blob";
import Buffer      "mo:base/Buffer";
import Hash        "mo:base/Hash";
import HashMap     "mo:base/HashMap";
import Int         "mo:base/Int";
import Iter        "mo:base/Iter";
import Nat         "mo:base/Nat";
import Nat32       "mo:base/Nat32";
import Nat64       "mo:base/Nat64";
import Option      "mo:base/Option";
import Principal   "mo:base/Principal";
import Result      "mo:base/Result";
import Text        "mo:base/Text";
import Time        "mo:base/Time";
import TrieMap     "mo:base/TrieMap";

persistent actor CCCollection {

  // ── Types ─────────────────────────────────────────────
  type Account = { owner: Principal; subaccount: ?Blob };

  type MetadataValue = {
    #Nat   : Nat;
    #Int   : Int;
    #Text  : Text;
    #Blob  : Blob;
    #Bool  : Bool;
    #Array : [MetadataValue];
    #Map   : [(Text, MetadataValue)];
  };

  type NFTMetadata = {
    tokenId      : Nat;
    name         : Text;
    description  : Text;
    image        : Text;   // URL (served via cc_asset_canister)
    attributes   : [(Text, MetadataValue)];
    royaltyBps   : Nat;
    creator      : Principal;
    mintedAt     : Int;
    dynamicUrl   : ?Text;  // If set, metadata is refreshed via HTTP outcall
  };

  type TransferArg = {
    from       : Account;
    to         : Account;
    token_id   : Nat;
    memo       : ?Blob;
    created_at_time : ?Nat64;
  };

  type TransferError = {
    #GenericError      : { message: Text; error_code: Nat };
    #Duplicate         : { duplicate_of: Nat };
    #NonExistingTokenId;
    #Unauthorized;
    #CreatedInFuture   : { ledger_time: Nat64 };
    #TooOld;
  };

  type ApproveArg = {
    from_subaccount : ?Blob;
    spender         : Account;
    token_id        : Nat;
    expires_at      : ?Nat64;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };

  type ApproveError = {
    #GenericError      : { message: Text; error_code: Nat };
    #Duplicate         : { duplicate_of: Nat };
    #NonExistingTokenId;
    #Unauthorized;
    #TooOld;
    #CreatedInFuture   : { ledger_time: Nat64 };
  };

  type IsApprovedArg = {
    from_subaccount : ?Blob;
    spender         : Account;
    token_id        : Nat;
  };

  type MintArg = {
    to          : Account;
    token_id    : ?Nat;   // If null, auto-assigned
    metadata    : { name: Text; description: Text; image: Text; attributes: [(Text, MetadataValue)]; dynamicUrl: ?Text };
    memo        : ?Blob;
  };

  type CollectionConfig = {
    name        : Text;
    symbol      : Text;
    description : Text;
    logo        : Text;
    royaltyBps  : Nat;     // default royalty for all tokens
    mintPrice   : Nat;     // price in e8s ICP (0 = free/owner-only)
    maxSupply   : ?Nat;    // null = unlimited
    transferable: Bool;
  };


  let OWNER    : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  let TREASURY  : Account   = { owner = Principal.fromText("mauj5-iiaaa-aaaan-q4rja-cai"); subaccount = null };
  let MAX_ROYALTY_BPS : Nat = 1500;

  // ── Tiered mint pricing (e8s ICP) ────────────────────────
  // 1 NFT = 0.1 ICP, 2-4 NFTs = 0.4 ICP total, 5+ NFTs = 1.0 ICP total
  let MINT_PRICE_1   : Nat = 10_000_000;   // 0.1 ICP
  let MINT_PRICE_2_4 : Nat = 40_000_000;   // 0.4 ICP
  let MINT_PRICE_5P  : Nat = 100_000_000;  // 1.0 ICP

  func tierPrice(qty: Nat) : Nat {
    if (qty == 0) return 0;
    if (qty == 1) return MINT_PRICE_1;
    if (qty < 5)  return MINT_PRICE_2_4;
    return MINT_PRICE_5P;
  };

  // ── Stable state ─────────────────────────────────────────
  stable var nextTokenId    : Nat = 0;
  stable var tokenEntries   : [(Nat, NFTMetadata)]             = [];
  stable var ownerEntries   : [(Nat, Principal)]               = [];  // tokenId → owner
  stable var approvalEntries: [(Text, (Account, ?Nat64))]      = [];  // "tokenId:spender" → approval
  stable var collectionConf : CollectionConfig = {
    name         = "Canister Creations";
    symbol       = "CC";
    description  = "ICP-native cross-chain NFT collection";
    logo         = "/images/cc-mascots/bull2.jpg";
    royaltyBps   = 500;
    mintPrice    = 0;
    maxSupply    = null;
    transferable = true;
  };

  stable var marketplaceCanister : Text = "";

  // ── Transient state ───────────────────────────────────────
  transient var tokens    = HashMap.fromIter<Nat, NFTMetadata>         (tokenEntries.vals(),    100, Nat.equal, Hash.hash);
  transient var owners    = HashMap.fromIter<Nat, Principal>           (ownerEntries.vals(),    100, Nat.equal, Hash.hash);
  transient var approvals = HashMap.fromIter<Text, (Account, ?Nat64)>  (approvalEntries.vals(),  50, Text.equal, Text.hash);

  // ── ICP Ledger for mint payments ─────────────────────────
  type Icrc1TransferError = {
    #BadFee           : { expected_fee: Nat };
    #InsufficientFunds: { balance: Nat };
    #GenericError     : { error_code: Nat; message: Text };
    #TooOld;
    #CreatedInFuture  : { ledger_time: Nat64 };
    #Duplicate        : { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #BadBurn          : { min_burn_amount: Nat };
    #InsufficientAllowance: { allowance: Nat };
  };
  type Icrc1TransferResult = { #Ok: Nat; #Err: Icrc1TransferError };

  type IcpLedger = actor {
    icrc1_transfer : ({
      from_subaccount: ?Blob; to: Account; amount: Nat;
      fee: ?Nat; memo: ?Blob; created_at_time: ?Nat64
    }) -> async Icrc1TransferResult;
    icrc2_transfer_from : ({
      spender_subaccount: ?Blob; from: Account; to: Account; amount: Nat;
      fee: ?Nat; memo: ?Blob; created_at_time: ?Nat64
    }) -> async Icrc1TransferResult;
  };

  let icpLedger : IcpLedger = actor("ryjl3-tyaaa-aaaaa-aaaba-cai");

  // ── Guards ────────────────────────────────────────────────
  func onlyOwner(caller: Principal) : Bool { caller == OWNER };
  func onlyOwnerOrMarketplace(caller: Principal) : Bool {
    caller == OWNER or (marketplaceCanister != "" and caller == Principal.fromText(marketplaceCanister))
  };
  func approvalKey(tokenId: Nat, spender: Account) : Text {
    Nat.toText(tokenId) # ":" # Principal.toText(spender.owner)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ICRC-7 CORE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func icrc7_collection_metadata() : async [(Text, MetadataValue)] {
    [
      ("icrc7:name",        #Text(collectionConf.name)),
      ("icrc7:symbol",      #Text(collectionConf.symbol)),
      ("icrc7:description", #Text(collectionConf.description)),
      ("icrc7:logo",        #Text(collectionConf.logo)),
      ("icrc7:total_supply",#Nat(tokens.size())),
      ("icrc7:royalty_bps", #Nat(collectionConf.royaltyBps)),
    ]
  };

  public query func icrc7_name() : async Text { collectionConf.name };
  public query func icrc7_symbol() : async Text { collectionConf.symbol };
  public query func icrc7_total_supply() : async Nat { tokens.size() };
  public query func icrc7_max_supply() : async ?Nat { collectionConf.maxSupply };

  public query func icrc7_owner_of(tokenIds: [Nat]) : async [?Account] {
    Array.map(tokenIds, func(id: Nat) : ?Account {
      Option.map(owners.get(id), func(p: Principal) : Account {
        { owner = p; subaccount = null }
      })
    })
  };

  public query func icrc7_balance_of(accounts: [Account]) : async [Nat] {
    Array.map(accounts, func(acc: Account) : Nat {
      var count : Nat = 0;
      for ((_, owner) in owners.entries()) {
        if (owner == acc.owner) count += 1;
      };
      count
    })
  };

  public query func icrc7_tokens(prev: ?Nat, take: ?Nat) : async [Nat] {
    let limit = Option.get(take, 100);
    let start = Option.get(prev, 0);
    var result = Buffer.Buffer<Nat>(limit);
    for ((id, _) in tokens.entries()) {
      if (id >= start and result.size() < limit) result.add(id);
    };
    Buffer.toArray(result)
  };

  public query func icrc7_tokens_of(account: Account, prev: ?Nat, take: ?Nat) : async [Nat] {
    let limit = Option.get(take, 100);
    var result = Buffer.Buffer<Nat>(limit);
    for ((id, owner) in owners.entries()) {
      if (owner == account.owner and result.size() < limit) result.add(id);
    };
    Buffer.toArray(result)
  };

  public query func icrc7_token_metadata(tokenIds: [Nat]) : async [?[(Text, MetadataValue)]] {
    Array.map(tokenIds, func(id: Nat) : ?[(Text, MetadataValue)] {
      Option.map(tokens.get(id), func(m: NFTMetadata) : [(Text, MetadataValue)] {
        let base : [(Text, MetadataValue)] = [
          ("icrc7:name",        #Text(m.name)),
          ("icrc7:description", #Text(m.description)),
          ("icrc7:image",       #Text(m.image)),
          ("icrc7:royalty_bps", #Nat(m.royaltyBps)),
          ("icrc7:creator",     #Text(Principal.toText(m.creator))),
          ("icrc7:minted_at",   #Int(m.mintedAt)),
        ];
        Array.append<(Text, MetadataValue)>(base, Array.map<(Text, MetadataValue), (Text, MetadataValue)>(m.attributes, func(kv: (Text, MetadataValue)): (Text, MetadataValue) {
          let (k, v) = kv;
          ("icrc7:attr:" # k, v)
        }))
      })
    })
  };

  public shared({ caller }) func icrc7_transfer(args: [TransferArg]) : async [?{ #Ok: Nat; #Err: TransferError }] {
    if (not collectionConf.transferable) {
      return Array.map(args, func(_: TransferArg): ?{ #Ok: Nat; #Err: TransferError } {
        ?#Err(#Unauthorized)
      });
    };
    var txIndex : Nat = 0;
    Array.map(args, func(arg: TransferArg) : ?{ #Ok: Nat; #Err: TransferError } {
      let currentOwner = switch (owners.get(arg.token_id)) {
        case null return ?#Err(#NonExistingTokenId);
        case (?o) o;
      };
      if (currentOwner != caller and currentOwner != arg.from.owner) {
        return ?#Err(#Unauthorized);
      };
      owners.put(arg.token_id, arg.to.owner);
      // Revoke all approvals on transfer
      for ((key, _) in approvals.entries()) {
        if (Text.startsWith(key, #text(Nat.toText(arg.token_id) # ":"))) {
          approvals.delete(key);
        };
      };
      txIndex += 1;
      ?#Ok(txIndex)
    })
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ICRC-37 APPROVALS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func icrc37_approve_tokens(args: [ApproveArg]) : async [?{ #Ok: Nat; #Err: ApproveError }] {
    var idx : Nat = 0;
    Array.map(args, func(arg: ApproveArg) : ?{ #Ok: Nat; #Err: ApproveError } {
      let owner = switch (owners.get(arg.token_id)) {
        case null return ?#Err(#NonExistingTokenId);
        case (?o) o;
      };
      if (owner != caller) return ?#Err(#Unauthorized);

      let key = approvalKey(arg.token_id, arg.spender);
      approvals.put(key, (arg.spender, arg.expires_at));
      idx += 1;
      ?#Ok(idx)
    })
  };

  public query func icrc37_is_approved(args: [IsApprovedArg]) : async [?Bool] {
    Array.map(args, func(arg: IsApprovedArg) : ?Bool {
      let key = approvalKey(arg.token_id, arg.spender);
      switch (approvals.get(key)) {
        case null ?false;
        case (?(_, ?expiry)) {
          if (Nat64.toNat(expiry) < Int.abs(Time.now())) ?false
          else ?true
        };
        case (?(_, null)) ?true;
      }
    })
  };

  public shared({ caller }) func icrc37_revoke_token_approvals(args: [{ from_subaccount: ?Blob; token_id: Nat; spender: ?Account; memo: ?Blob; created_at_time: ?Nat64 }]) : async [?{ #Ok: Nat; #Err: ApproveError }] {
    var idx : Nat = 0;
    Array.map(args, func(arg: { from_subaccount: ?Blob; token_id: Nat; spender: ?Account; memo: ?Blob; created_at_time: ?Nat64 }) : ?{ #Ok: Nat; #Err: ApproveError } {
      let owner = switch (owners.get(arg.token_id)) {
        case null return ?#Err(#NonExistingTokenId);
        case (?o) o;
      };
      if (owner != caller) return ?#Err(#Unauthorized);
      switch (arg.spender) {
        case (?sp) approvals.delete(approvalKey(arg.token_id, sp));
        case null {
          for ((key, _) in approvals.entries()) {
            if (Text.startsWith(key, #text(Nat.toText(arg.token_id) # ":"))) {
              approvals.delete(key);
            };
          };
        };
      };
      idx += 1;
      ?#Ok(idx)
    })
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  MINTING
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Public mint — charges mintPrice via ICRC-2 transfer_from if set.
  public shared({ caller }) func mint(arg: MintArg) : async Result.Result<Nat, Text> {
    switch (collectionConf.maxSupply) {
      case (?max) { if (tokens.size() >= max) return #err("Max supply reached") };
      case null {};
    };

    // Enforce mint price via ICRC-2 (caller must have pre-approved)
    if (collectionConf.mintPrice > 0) {
      let result = await icpLedger.icrc2_transfer_from({
        spender_subaccount = null;
        from = { owner = caller; subaccount = null };
        to   = TREASURY;
        amount = collectionConf.mintPrice;
        fee    = null;
        memo   = ?Text.encodeUtf8("CC:mint");
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch result {
        case (#Err e) return #err("Payment failed");
        case (#Ok _)  {};
      };
    };

    let tokenId = Option.get(arg.token_id, nextTokenId);
    if (tokens.get(tokenId) != null) return #err("Token ID already exists");

    if (tokenId >= nextTokenId) nextTokenId := tokenId + 1;

    let royalty = Nat.min(collectionConf.royaltyBps, MAX_ROYALTY_BPS);
    let meta : NFTMetadata = {
      tokenId;
      name        = arg.metadata.name;
      description = arg.metadata.description;
      image       = arg.metadata.image;
      attributes  = arg.metadata.attributes;
      royaltyBps  = royalty;
      creator     = caller;
      mintedAt    = Time.now();
      dynamicUrl  = arg.metadata.dynamicUrl;
    };

    tokens.put(tokenId, meta);
    owners.put(tokenId, arg.to.owner);
    #ok(tokenId)
  };

  /// Batch public mint with tiered pricing.
  /// Caller must ICRC-2 approve the collection canister for tierPrice(qty) before calling.
  public shared({ caller }) func batchMint(args: [MintArg]) : async Result.Result<[Nat], Text> {
    let qty = args.size();
    if (qty == 0) return #err("No tokens to mint");

    // Check supply cap
    switch (collectionConf.maxSupply) {
      case (?max) {
        if (tokens.size() + qty > max) return #err("Would exceed max supply");
      };
      case null {};
    };

    // Collect tiered fee
    let fee = tierPrice(qty);
    if (fee > 0) {
      let result = await icpLedger.icrc2_transfer_from({
        spender_subaccount = null;
        from = { owner = caller; subaccount = null };
        to   = TREASURY;
        amount = fee;
        fee    = null;
        memo   = ?Text.encodeUtf8("CC:batchMint:" # Nat.toText(qty));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch result {
        case (#Err _) return #err("Payment failed — approve " # Nat.toText(fee) # " e8s ICP first");
        case (#Ok _) {};
      };
    };

    let minted = Buffer.Buffer<Nat>(qty);
    let royalty = Nat.min(collectionConf.royaltyBps, MAX_ROYALTY_BPS);
    for (arg in args.vals()) {
      let tokenId = Option.get(arg.token_id, nextTokenId);
      if (tokens.get(tokenId) != null) return #err("Token ID " # Nat.toText(tokenId) # " already exists");
      if (tokenId >= nextTokenId) nextTokenId := tokenId + 1;
      let meta : NFTMetadata = {
        tokenId;
        name        = arg.metadata.name;
        description = arg.metadata.description;
        image       = arg.metadata.image;
        attributes  = arg.metadata.attributes;
        royaltyBps  = royalty;
        creator     = caller;
        mintedAt    = Time.now();
        dynamicUrl  = arg.metadata.dynamicUrl;
      };
      tokens.put(tokenId, meta);
      owners.put(tokenId, arg.to.owner);
      minted.add(tokenId);
    };
    #ok(Buffer.toArray(minted))
  };

  /// Get the tiered price for minting qty tokens (in e8s ICP)
  public query func getMintFee(qty: Nat) : async Nat { tierPrice(qty) };

  /// Owner/marketplace mint (can bypass payment for airdrops)
  public shared({ caller }) func adminMint(arg: MintArg, royaltyBps: Nat) : async Result.Result<Nat, Text> {
    if (not onlyOwnerOrMarketplace(caller)) return #err("Unauthorized");

    let tokenId = Option.get(arg.token_id, nextTokenId);
    if (tokens.get(tokenId) != null) return #err("Token ID already exists");
    if (tokenId >= nextTokenId) nextTokenId := tokenId + 1;

    let meta : NFTMetadata = {
      tokenId;
      name        = arg.metadata.name;
      description = arg.metadata.description;
      image       = arg.metadata.image;
      attributes  = arg.metadata.attributes;
      royaltyBps  = Nat.min(royaltyBps, MAX_ROYALTY_BPS);
      creator     = OWNER;
      mintedAt    = Time.now();
      dynamicUrl  = arg.metadata.dynamicUrl;
    };

    tokens.put(tokenId, meta);
    owners.put(tokenId, arg.to.owner);
    #ok(tokenId)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ADMIN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func updateConfig(config: CollectionConfig) : async Result.Result<(), Text> {
    if (not onlyOwner(caller)) return #err("Unauthorized");
    if (config.royaltyBps > MAX_ROYALTY_BPS) return #err("Royalty exceeds 15%");
    collectionConf := config;
    #ok(())
  };

  /// Admin-only: repair a token's image URL (e.g. replace broken blob: URLs with
  /// a permanent cc_asset_canister URL after the fact).
  public shared({ caller }) func adminUpdateImage(tokenId: Nat, newImageUrl: Text) : async Result.Result<(), Text> {
    if (not onlyOwner(caller)) return #err("Unauthorized");
    if (not Text.startsWith(newImageUrl, #text "https://")) return #err("Image URL must start with https://");
    switch (tokens.get(tokenId)) {
      case null return #err("Token not found");
      case (?m) {
        let updated : NFTMetadata = {
          tokenId     = m.tokenId;
          name        = m.name;
          description = m.description;
          image       = newImageUrl;
          attributes  = m.attributes;
          royaltyBps  = m.royaltyBps;
          creator     = m.creator;
          mintedAt    = m.mintedAt;
          dynamicUrl  = m.dynamicUrl;
        };
        tokens.put(tokenId, updated);
        #ok(())
      };
    }
  };

  public shared({ caller }) func setMarketplaceCanister(canId: Text) : async Result.Result<(), Text> {
    if (not onlyOwner(caller)) return #err("Unauthorized");
    marketplaceCanister := canId;
    #ok(())
  };

  public query func getConfig() : async CollectionConfig { collectionConf };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  UPGRADE HOOKS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  system func preupgrade() {
    tokenEntries    := Iter.toArray(tokens.entries());
    ownerEntries    := Iter.toArray(owners.entries());
    approvalEntries := Iter.toArray(approvals.entries());
  };

  system func postupgrade() {
    tokens    := HashMap.fromIter<Nat, NFTMetadata>          (tokenEntries.vals(),    100, Nat.equal, Hash.hash);
    owners    := HashMap.fromIter<Nat, Principal>            (ownerEntries.vals(),    100, Nat.equal, Hash.hash);
    approvals := HashMap.fromIter<Text, (Account, ?Nat64)>   (approvalEntries.vals(),  50, Text.equal, Text.hash);
    tokenEntries    := [];
    ownerEntries    := [];
    approvalEntries := [];
  };
}
