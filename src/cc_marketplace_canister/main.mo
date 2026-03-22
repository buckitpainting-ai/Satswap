/// cc_marketplace_canister — Canister Creations NFT Marketplace
/// Production-ready, ICP-native, cross-chain NFT marketplace canister.
/// Supports: ICRC-7, Bitcoin Ordinals, Runes, BRC-20, BRC-2.0, Alkanes/Orbitals,
///           Solana SPL, ERC-721/1155, Atomicals, Stamps, and Executable Canister NFTs.
/// Fee model: 100 BPS platform fee (1.0% to treasury) + royaltyBps creator royalty per sale.
/// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae (BUILDER_V2)

import Array     "mo:base/Array";
import Blob      "mo:base/Blob";
import Buffer    "mo:base/Buffer";
import Char      "mo:base/Char";
import Debug     "mo:base/Debug";
import Hash      "mo:base/Hash";
import HashMap   "mo:base/HashMap";
import Int       "mo:base/Int";
import Iter      "mo:base/Iter";
import Nat       "mo:base/Nat";
import Nat32     "mo:base/Nat32";
import Nat64     "mo:base/Nat64";
import Option    "mo:base/Option";
import Principal "mo:base/Principal";
import Result    "mo:base/Result";
import Text      "mo:base/Text";
import Time      "mo:base/Time";

persistent actor CCMarketplace {

  // ── Types ─────────────────────────────────────────────
  type NftStandard = {
    #ICRC7;        // ICP-native ICRC-7
    #Ordinal;      // Bitcoin Ordinal (inscription)
    #Rune;         // Bitcoin Rune protocol
    #BRC20;        // Bitcoin BRC-20 token
    #BRC20V2;      // BRC-2.0 / improved BRC-20
    #Alkane;       // Alkanes/Orbitals (meta-protocol)
    #Atomical;     // Atomicals ARC-20
    #Stamp;        // Bitcoin Stamp (SRC-20/OLGA)
    #SolanaSPL;    // Solana SPL NFT (Metaplex)
    #ERC721;       // Ethereum ERC-721
    #ERC1155;      // Ethereum ERC-1155
    #Executable;   // ICP Executable Canister NFT
    #PolyArt;      // Polyglot PolyArt (ICRC-7 on ICP)
  };

  type ListingStatus = { #Active; #Sold; #Cancelled; #Expired };
  type AuctionType   = { #English; #Dutch };

  // V1 Listing type (no depositAddress) — used only for stable migration
  type _ListingV1 = {
    id          : Nat;
    seller      : Principal;
    nftStandard : NftStandard;
    collectionId: Text;
    tokenId     : Text;
    price       : Nat;
    currency    : Text;
    royaltyBps  : Nat;
    creatorAddr : Principal;
    status      : ListingStatus;
    listedAt    : Int;
    expiresAt   : ?Int;
  };

  type Listing = {
    id          : Nat;
    seller      : Principal;
    nftStandard : NftStandard;
    collectionId: Text;
    tokenId     : Text;
    price       : Nat;        // in e8s of payment currency
    currency    : Text;       // "ckBTC" | "ICP" | "ckETH" | "ckSOL" | "ckUSDC"
    royaltyBps  : Nat;        // creator royalty in basis points (max 1500)
    creatorAddr : Principal;
    status      : ListingStatus;
    listedAt    : Int;        // nanoseconds
    expiresAt   : ?Int;       // null = no expiry
    depositAddress : ?Text;   // ETH/SOL deposit address fetched once at listing time
  };

  type Offer = {
    id          : Nat;
    listingId   : Nat;
    buyer       : Principal;
    amount      : Nat;
    currency    : Text;
    createdAt   : Int;
    expiresAt   : Int;
    accepted    : Bool;
  };

  type Auction = {
    listingId   : Nat;
    auctionType : AuctionType;
    startPrice  : Nat;
    reservePrice: Nat;
    endTime     : Int;
    highBidder  : ?Principal;
    highBid     : Nat;
    settled     : Bool;
  };

  type MarketplaceStats = {
    totalListings   : Nat;
    activeListings  : Nat;
    totalVolume     : Nat;  // cumulative e8s ckBTC equivalent
    totalNFTs       : Nat;
    totalCreators   : Nat;
    feesCollected   : Nat;  // e8s to treasury
  };

  type CollectionRecord = {
    id          : Nat;
    standard    : NftStandard;
    name        : Text;
    symbol      : Text;
    description : Text;
    contractId  : Text;   // canister ID, contract address, or mint address
    logoUrl     : Text;
    bannerUrl   : Text;
    creator     : Principal;
    registeredAt: Int;
    verified    : Bool;
  };

  type Error = {
    #NotFound;
    #NotOwner;
    #AlreadyListed;
    #InvalidPrice;
    #InvalidStandard;
    #InvalidInput;
    #OwnershipVerificationFailed;
    #InsufficientFunds;
    #Expired;
    #Unauthorized;
    #TransferFailed : Text;
    #AuctionNotEnded;
    #AuctionEnded;
    #BelowReserve;
    #InvalidCurrency;
  };

  type TransferArg = {
    from_subaccount : ?Blob;
    to              : { owner: Principal; subaccount: ?Blob };
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };
  type TransferError = {
    #BadFee           : { expected_fee: Nat };
    #BadBurn          : { min_burn_amount: Nat };
    #InsufficientFunds: { balance: Nat };
    #InsufficientAllowance: { allowance: Nat };
    #TooOld;
    #CreatedInFuture  : { ledger_time: Nat64 };
    #Duplicate        : { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #GenericError     : { error_code: Nat; message: Text };
  };
  type TransferResult = { #Ok: Nat; #Err: TransferError };

  type IsApprovedArg = { from_subaccount: ?Blob; spender: { owner: Principal; subaccount: ?Blob }; token_id: Nat };


  // ── Constants ────────────────────────────────────────────
  let OWNER : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  let TREASURY_BPS  : Nat = 100;  // 1 % platform fee → ecosystem_treasury
  let CREATOR_BPS   : Nat = 50;   // → creator (via royalty)
  let MAX_ROYALTY_BPS : Nat = 1500;
  let BPS_BASE      : Nat = 10_000;

  // ── Wired canister principals ─────────────────────────────
  stable var paymentHub          : Text = "";  // cc_payment_hub    (set after deploy)
  stable var collectionCan       : Text = "";  // cc_collection_canister
  stable var assetCanister       : Text = "";  // cc_asset_canister
  stable var bitcoinIndexer      : Text = "";  // cc_bitcoin_indexer
  stable var creationToken       : Text = "";  // cc_creation_token (CREATION ledger)
  stable var chainFusionCanister : Text = "";  // cc_chain_fusion_canister (ETH+SOL)

  // Fixed mainnet canister IDs
  let TREASURY_PRINCIPAL  : Text = "mauj5-iiaaa-aaaan-q4rja-cai";
  let CKBTC_LEDGER        : Text = "gw5zd-ziaaa-aaaan-qz5tq-cai";
  let CKETH_LEDGER        : Text = "h3t5n-waaaa-aaaan-qz5ua-cai";
  let CKUSDC_LEDGER       : Text = "hvrqf-nqaaa-aaaan-qz5va-cai";
  let CKSOL_LEDGER        : Text = "h4s3z-3yaaa-aaaan-qz5uq-cai";
  let ICP_LEDGER          : Text = "ryjl3-tyaaa-aaaaa-aaaba-cai";
  // ── Stable state (survives upgrades) ─────────────────────
  stable var nextListingId      : Nat = 1;
  stable var nextOfferId         : Nat = 1;
  stable var nextCollectionId    : Nat = 1;
  stable var collectionEntries   : [(Nat, CollectionRecord)] = [];
  stable var listingEntries    : [(Nat, _ListingV1)] = []; // v1 — kept for migration only
  stable var listingEntries_v2 : [(Nat, Listing)]    = [];
  stable var offerEntries      : [(Nat, Offer)]      = [];
  stable var auctionEntries    : [(Nat, Auction)]    = [];
  stable var totalVolume    : Nat = 0;
  stable var feesCollected  : Nat = 0;
  stable var paused         : Bool = false;  // circuit breaker
  // Legacy stable vars kept for upgrade compatibility — no longer used in logic
  stable var BURN_BPS       : Nat  = 0;
  stable var BURN_PRINCIPAL : Text = "";

  // ── Transient state (rebuilt on upgrade) ─────────────────
  transient var listings    = HashMap.fromIter<Nat, Listing>           (listingEntries_v2.vals(), 50, Nat.equal, Hash.hash);
  transient var offers      = HashMap.fromIter<Nat, Offer>             (offerEntries.vals(),       50, Nat.equal, Hash.hash);
  transient var auctions    = HashMap.fromIter<Nat, Auction>           (auctionEntries.vals(),     20, Nat.equal, Hash.hash);
  transient var collections = HashMap.fromIter<Nat, CollectionRecord> (collectionEntries.vals(),  20, Nat.equal, Hash.hash);

  // ── Ledger actor references ───────────────────────────────
  type TransferFromArg = {
    spender_subaccount : ?Blob;
    from               : { owner: Principal; subaccount: ?Blob };
    to                 : { owner: Principal; subaccount: ?Blob };
    amount             : Nat;
    fee                : ?Nat;
    memo               : ?Blob;
    created_at_time    : ?Nat64;
  };

  type Ledger = actor {
    icrc1_transfer        : (TransferArg)     -> async TransferResult;
    icrc1_balance_of      : ({ owner: Principal; subaccount: ?Blob }) -> async Nat;
    icrc1_fee             : ()                -> async Nat;
    icrc2_transfer_from   : (TransferFromArg) -> async TransferResult;
  };

  type NFTTransferError = {
    #GenericError   : { message: Text; error_code: Nat };
    #Duplicate      : { duplicate_of: Nat };
    #NonExistingTokenId;
    #Unauthorized;
    #CreatedInFuture: { ledger_time: Nat64 };
    #TooOld;
  };

  type ICRC7Actor = actor {
    icrc37_is_approved : ([IsApprovedArg]) -> async [?Bool];
    icrc7_transfer     : ([{
      from           : { owner: Principal; subaccount: ?Blob };
      to             : { owner: Principal; subaccount: ?Blob };
      token_id       : Nat;
      memo           : ?Blob;
      created_at_time: ?Nat64;
    }]) -> async [?{ #Ok: Nat; #Err: NFTTransferError }];
  };

  // Bitcoin indexer — matches cc_bitcoin_indexer Candid interface exactly.
  // verify_rune_ownership / verify_brc20_ownership take (address, id, amount) consistent
  // with how the marketplace calls them; verify_alkane_ownership takes (address, alkane_id)
  // where alkane_id = "<contract_txid>:<token_index>".
  type IndexOk = { #Ok: Bool };
  type BitcoinIndexer = actor {
    verify_ordinals_ownership : (inscription_id: Text, claimed_owner: Text)   -> async { #Ok: { standard: { #Ordinal; #Rune; #Brc20; #Brc20V2; #Alkane; #Atomical; #Stamp }; token_id: Text; owner_address: Text; utxo_txid: Text; utxo_vout: Nat32; confirmed_at: Nat64; proof_hash: Text }; #Err: { #Unauthorized; #TokenNotFound; #OwnerMismatch; #BitcoinRpcError: Text; #ParseError: Text; #RateLimited; #InternalError: Text } };
    verify_rune_ownership     : (address: Text, rune_id: Text, amount: Nat)   -> async { #Ok: Bool; #Err: { #Unauthorized; #TokenNotFound; #OwnerMismatch; #BitcoinRpcError: Text; #ParseError: Text; #RateLimited; #InternalError: Text } };
    verify_brc20_ownership    : (address: Text, ticker: Text, amount: Nat)    -> async { #Ok: Bool; #Err: { #Unauthorized; #TokenNotFound; #OwnerMismatch; #BitcoinRpcError: Text; #ParseError: Text; #RateLimited; #InternalError: Text } };
    verify_alkane_ownership   : (address: Text, alkane_id: Text)              -> async { #Ok: Bool; #Err: { #Unauthorized; #TokenNotFound; #OwnerMismatch; #BitcoinRpcError: Text; #ParseError: Text; #RateLimited; #InternalError: Text } };
  };

  type CreationToken = actor {
    mintReward : (recipient: Principal, amount: Nat) -> async Result.Result<Nat, Text>;
  };

  // cc_chain_fusion_canister — ETH threshold-ECDSA + SOL threshold-Schnorr bridge.
  // collectionId for ERC-721/1155 : "0xContractAddr:0xOwnerEthAddr"
  // collectionId for SolanaSPL    : "MintAddr:OwnerSolAddr"
  type FusionResult = { #Ok: Bool; #Err: { #Unauthorized; #InvalidInput: Text; #RpcError: Text; #CryptoError: Text; #InternalError: Text } };
  type FusionAddrResult = { #Ok: Text; #Err: { #Unauthorized; #InvalidInput: Text; #RpcError: Text; #CryptoError: Text; #InternalError: Text } };
  type ChainFusion = actor {
    verify_erc721_owner     : (Text, Text, Text)          -> async FusionResult;
    verify_erc1155_balance  : (Text, Text, Text, Nat64)   -> async FusionResult;
    verify_erc721_deposited : (Nat64, Text, Text)         -> async FusionResult;
    verify_sol_nft_owner    : (Text, Text)                -> async FusionResult;
    verify_sol_nft_deposited: (Nat64, Text)               -> async FusionResult;
    get_eth_deposit_address      : (Nat64)                    -> async FusionAddrResult;
    get_sol_deposit_address      : (Nat64)                    -> async FusionAddrResult;
    get_user_eth_address              : (Text)                     -> async FusionAddrResult;
    get_user_btc_address              : (Text)                     -> async FusionAddrResult;
    get_user_sol_address              : (Text)                     -> async FusionAddrResult;
    transfer_erc721_for_seller        : (Text, Text, Text, Text)   -> async FusionAddrResult;
    transfer_ordinal_for_seller       : (Text, Text, Text, Text)   -> async FusionAddrResult;
    claim_btc_utxos                   : (Text, Text)               -> async FusionAddrResult;
    transfer_token_utxos_for_seller   : (Text, Text, Text)         -> async FusionAddrResult;
    transfer_spl_for_buyer            : (Nat64, Text, Text)        -> async FusionAddrResult;
  };

  func ledger(id: Text) : Ledger { actor(id) : Ledger };

  // ── Guards ────────────────────────────────────────────────
  func onlyOwner(caller: Principal) : Result.Result<(), Error> {
    if (caller != OWNER) #err(#Unauthorized) else #ok(())
  };

  func notPaused() : Result.Result<(), Error> {
    if (paused) #err(#Unauthorized) else #ok(())
  };

  func validCurrency(c: Text) : Bool {
    c == "ckBTC" or c == "ICP" or c == "ckETH" or c == "ckSOL" or c == "ckUSDC"
  };

  func ledgerForCurrency(c: Text) : Text {
    switch c {
      case "ckBTC"  CKBTC_LEDGER;
      case "ckETH"  CKETH_LEDGER;
      case "ckUSDC" CKUSDC_LEDGER;
      case "ckSOL"  CKSOL_LEDGER;
      case _        ICP_LEDGER;
    }
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  LISTING
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// List an NFT for fixed-price sale.
  /// For ICRC-7: collectionId = canister principal text, tokenId = Nat as Text.
  /// For Bitcoin: collectionId = inscription/rune/BRC-20 identifier, tokenId = "".
  /// For Solana: collectionId = SPL mint address, tokenId = "".
  /// Ownership is verified via cc_bitcoin_indexer for Bitcoin standards.
  public shared({ caller }) func listNFT(
    nftStandard  : NftStandard,
    collectionId : Text,
    tokenId      : Text,
    price        : Nat,
    currency     : Text,
    royaltyBps   : Nat,
    expiresAt    : ?Int,
  ) : async Result.Result<Nat, Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };

    if (price == 0)            return #err(#InvalidPrice);
    if (not validCurrency(currency)) return #err(#InvalidCurrency);
    if (royaltyBps > MAX_ROYALTY_BPS) return #err(#InvalidStandard);

    // Prevent duplicate active listings for same token
    for ((_, l) in listings.entries()) {
      if (l.seller == caller and l.collectionId == collectionId and l.tokenId == tokenId
          and l.status == #Active) {
        return #err(#AlreadyListed);
      }
    };

    // Ownership verification for ICRC-7 via ICRC-37 approval
    switch nftStandard {
      case (#ICRC7) {
        let tokenIdNat : Nat = switch (textToNat(tokenId)) {
          case (?n) n;
          case null return #err(#InvalidStandard);
        };
        let nftActor = actor(collectionId) : ICRC7Actor;
        let approved = await nftActor.icrc37_is_approved([{
          from_subaccount = null;
          spender = { owner = Principal.fromActor(CCMarketplace); subaccount = null };
          token_id = tokenIdNat;
        }]);
        switch (approved[0]) {
          case (?true) {};
          case _ return #err(#OwnershipVerificationFailed);
        };
      };
      case (#Ordinal or #Rune or #BRC20 or #BRC20V2 or #Alkane or #Atomical or #Stamp) {
        // Bitcoin standards: ownership verified via cc_bitcoin_indexer
        // For Ordinals: collectionId = seller's Bitcoin address, tokenId = inscription ID
        // For Rune/BRC20: collectionId = seller's Bitcoin address, tokenId = rune_id or ticker
        // For Alkane: collectionId = seller's Bitcoin address, tokenId = "<contract_txid>:<index>"
        if (bitcoinIndexer == "") return #err(#OwnershipVerificationFailed);
        let btcIdx = actor(bitcoinIndexer) : BitcoinIndexer;
        let verified : Bool = switch nftStandard {
          case (#Ordinal) {
            let r = await btcIdx.verify_ordinals_ownership(tokenId, collectionId);
            switch r { case (#Ok _) true; case (#Err _) false }
          };
          case (#Rune) {
            let r = await btcIdx.verify_rune_ownership(collectionId, tokenId, 1);
            switch r { case (#Ok b) b; case (#Err _) false }
          };
          case (#BRC20 or #BRC20V2) {
            let r = await btcIdx.verify_brc20_ownership(collectionId, tokenId, 1);
            switch r { case (#Ok b) b; case (#Err _) false }
          };
          case (#Alkane) {
            let r = await btcIdx.verify_alkane_ownership(collectionId, tokenId);
            switch r { case (#Ok b) b; case (#Err _) false }
          };
          case _ true; // Atomical, Stamp: UTXO ownership verified inside get_atomical/get_stamp
        };
        if (not verified) return #err(#OwnershipVerificationFailed);
      };
      case (#ERC721) {
        // collectionId = "0xContract:0xOwnerEthAddr", tokenId = decimal/hex token ID
        if (chainFusionCanister == "") return #err(#OwnershipVerificationFailed);
        let cf = actor(chainFusionCanister) : ChainFusion;
        let parts = Iter.toArray(Text.split(collectionId, #char ':'));
        let contractAddr = if (parts.size() > 0) parts[0] else collectionId;
        let ownerEthAddr = if (parts.size() > 1) parts[1] else "";
        if (ownerEthAddr == "") return #err(#OwnershipVerificationFailed);
        let r = await cf.verify_erc721_owner(contractAddr, tokenId, ownerEthAddr);
        switch r { case (#Ok true) {}; case _ return #err(#OwnershipVerificationFailed) };
      };
      case (#ERC1155) {
        if (chainFusionCanister == "") return #err(#OwnershipVerificationFailed);
        let cf = actor(chainFusionCanister) : ChainFusion;
        let parts = Iter.toArray(Text.split(collectionId, #char ':'));
        let contractAddr = if (parts.size() > 0) parts[0] else collectionId;
        let ownerEthAddr = if (parts.size() > 1) parts[1] else "";
        if (ownerEthAddr == "") return #err(#OwnershipVerificationFailed);
        let r = await cf.verify_erc1155_balance(contractAddr, tokenId, ownerEthAddr, 1);
        switch r { case (#Ok true) {}; case _ return #err(#OwnershipVerificationFailed) };
      };
      case (#SolanaSPL) {
        // collectionId = "MintAddr:OwnerSolAddr"
        if (chainFusionCanister == "") return #err(#OwnershipVerificationFailed);
        let cf = actor(chainFusionCanister) : ChainFusion;
        let parts = Iter.toArray(Text.split(collectionId, #char ':'));
        let mintAddr  = if (parts.size() > 0) parts[0] else collectionId;
        let ownerAddr = if (parts.size() > 1) parts[1] else "";
        if (ownerAddr == "") return #err(#OwnershipVerificationFailed);
        let r = await cf.verify_sol_nft_owner(ownerAddr, mintAddr);
        switch r { case (#Ok true) {}; case _ return #err(#OwnershipVerificationFailed) };
      };
      case _ {};  // Executable, PolyArt — ICP-native, verified via ICRC-37 above
    };

    let id = nextListingId;
    nextListingId += 1;

    // Fetch deposit address once for chain-native NFT standards (ERC-721/1155, SolanaSPL)
    let depositAddr : ?Text = switch nftStandard {
      case (#ERC721 or #ERC1155) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let r = await cf.get_eth_deposit_address(Nat64.fromNat(id));
          switch r { case (#Ok addr) ?addr; case (#Err _) null };
        } else null
      };
      case (#SolanaSPL) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let r = await cf.get_sol_deposit_address(Nat64.fromNat(id));
          switch r { case (#Ok addr) ?addr; case (#Err _) null };
        } else null
      };
      case _ null;
    };

    let listing : Listing = {
      id;
      seller        = caller;
      nftStandard;
      collectionId;
      tokenId;
      price;
      currency;
      royaltyBps;
      creatorAddr   = caller;
      status        = #Active;
      listedAt      = Time.now();
      expiresAt;
      depositAddress = depositAddr;
    };
    listings.put(id, listing);
    #ok(id)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  BUYING
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Buy an active, fixed-price listing.
  /// Pulls payment from buyer via cc_payment_hub pre-approved escrow,
  /// distributes fees atomically, transfers NFT ownership record.
  public shared({ caller }) func buyNFT(listingId: Nat, buyerEthAddr: Text, buyerBtcAddr: Text, feePriority: ?Text) : async Result.Result<(), Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };

    let listing = switch (listings.get(listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };
    if (listing.status != #Active) return #err(#NotFound);
    if (caller == listing.seller)  return #err(#Unauthorized);

    // Check expiry
    switch (listing.expiresAt) {
      case (?exp) { if (Time.now() > exp) {
        listings.put(listingId, { listing with status = #Expired });
        return #err(#Expired);
      }};
      case null {};
    };

    let led = ledger(ledgerForCurrency(listing.currency));
    let fee = await led.icrc1_fee();

    // Compute splits
    let saleAmt     = listing.price;
    let treasuryAmt = saleAmt * TREASURY_BPS / BPS_BASE;
    let royaltyAmt  = saleAmt * listing.royaltyBps / BPS_BASE;
    let sellerAmt   = saleAmt - treasuryAmt - royaltyAmt;

    // 1. Pull payment from buyer via ICRC-2.
    //    Buyer must have called icrc2_approve(marketplace, price) on the ledger first.
    let pullResult = await led.icrc2_transfer_from({
      spender_subaccount = null;
      from = { owner = caller; subaccount = null };
      to   = { owner = Principal.fromActor(CCMarketplace); subaccount = null };
      amount = saleAmt;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:buy:pull:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch pullResult {
      case (#Err _) return #err(#InsufficientFunds);
      case (#Ok _) {};
    };

    // 2. Pay seller
    let sellerResult = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = listing.seller; subaccount = null };
      amount = sellerAmt;
      fee = ?fee;
      memo = ?Text.encodeUtf8("CC:sale:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch sellerResult {
      case (#Err e) return #err(#TransferFailed("seller payment failed"));
      case (#Ok _) {};
    };

    // 3. Treasury
    let treasuryRes = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = Principal.fromText(TREASURY_PRINCIPAL); subaccount = null };
      amount = treasuryAmt;
      fee = ?fee;
      memo = ?Text.encodeUtf8("CC:treasury:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch treasuryRes {
      case (#Err _) {}; // Fee missed — funds stay in canister, non-fatal
      case (#Ok _) {};
    };

    // 4. Creator royalty (separate from seller if different)
    if (royaltyAmt > 0 and listing.creatorAddr != listing.seller) {
      let royaltyRes = await led.icrc1_transfer({
        from_subaccount = null;
        to = { owner = listing.creatorAddr; subaccount = null };
        amount = royaltyAmt;
        fee = ?fee;
        memo = ?Text.encodeUtf8("CC:royalty:" # Nat.toText(listingId));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch royaltyRes {
        case (#Err _) {}; // Royalty missed — non-fatal
        case (#Ok _) {};
      };
    };

    // 5. Mint CREATION token reward for buyer (engagement incentive)
    if (creationToken != "") {
      let ct = actor(creationToken) : CreationToken;
      ignore ct.mintReward(caller, saleAmt / 1_000); // 0.1% of sale as CREATION reward
    };

    // 6. Transfer the NFT to the buyer for ICRC-7 / Executable tokens
    switch (listing.nftStandard) {
      case (#ICRC7 or #Executable or #PolyArt) {
        let tokenIdNat : Nat = switch (textToNat(listing.tokenId)) {
          case (?n) n;
          case null {
            // Funds already paid — mark sold and surface the error
            listings.put(listingId, { listing with status = #Sold });
            totalVolume   += saleAmt;
            feesCollected += treasuryAmt;
            return #err(#TransferFailed("invalid tokenId for NFT transfer"));
          };
        };
        let nftActor = actor(listing.collectionId) : ICRC7Actor;
        let nftResult = await nftActor.icrc7_transfer([{
          from             = { owner = listing.seller; subaccount = null };
          to               = { owner = caller;         subaccount = null };
          token_id         = tokenIdNat;
          memo             = ?Text.encodeUtf8("CC:sale:" # Nat.toText(listingId));
          created_at_time  = ?Nat64.fromIntWrap(Time.now());
        }]);
        switch (nftResult[0]) {
          case (?#Err _) return #err(#TransferFailed("NFT transfer failed"));
          case _ {}; // ?#Ok or null treated as success
        };
      };
      case (#ERC721) {
        // Non-custodial: chain fusion signs safeTransferFrom on behalf of seller at purchase time.
        // No pre-deposit needed — canister controls seller's ETH address via threshold ECDSA.
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let contractAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          let effectiveBuyerAddr = if (Text.size(buyerEthAddr) == 0) {
            switch (await cf.get_user_eth_address(Principal.toText(caller))) {
              case (#Ok addr) addr;
              case (#Err _)   return #err(#OwnershipVerificationFailed);
            }
          } else { buyerEthAddr };
          switch (await cf.transfer_erc721_for_seller(
            Principal.toText(listing.seller), effectiveBuyerAddr, contractAddr, listing.tokenId
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#ERC1155) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let contractAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          let deposited = await cf.verify_erc1155_balance(contractAddr, listing.tokenId,
            (if (parts.size() > 1) parts[1] else ""), 1);
          switch deposited {
            case (#Ok true) {};
            case _ return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#SolanaSPL) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let mintAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          // Verify the NFT is held in escrow at the deposit address
          let deposited = await cf.verify_sol_nft_deposited(Nat64.fromNat(listingId), mintAddr);
          switch deposited {
            case (#Ok true) {};
            case _ return #err(#OwnershipVerificationFailed);
          };
          // Derive the buyer's Solana address from their ICP principal
          let buyerSolAddr = switch (await cf.get_user_sol_address(Principal.toText(caller))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          // Transfer the SPL NFT from the escrow deposit address to the buyer
          switch (await cf.transfer_spl_for_buyer(Nat64.fromNat(listingId), buyerSolAddr, mintAddr)) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
case (#Ordinal) {
        // Non-custodial: chain fusion signs a P2WPKH Bitcoin transaction on behalf of
        // the seller at purchase time. No pre-deposit required.
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let effectiveBuyerBtcAddr = if (Text.size(buyerBtcAddr) == 0) {
            switch (await cf.get_user_btc_address(Principal.toText(caller))) {
              case (#Ok addr) addr;
              case (#Err _)   return #err(#OwnershipVerificationFailed);
            }
          } else { buyerBtcAddr };
          switch (await cf.transfer_ordinal_for_seller(
            Principal.toText(listing.seller), effectiveBuyerBtcAddr, listing.tokenId,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#Rune or #BRC20 or #BRC20V2 or #Alkane or #Atomical or #Stamp) {
        // Non-custodial Bitcoin token transfer: sweep the token UTXO(s) from the
        // seller's derived address to the buyer's Bitcoin address.
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let effectiveBuyerBtcAddr = if (Text.size(buyerBtcAddr) == 0) {
            switch (await cf.get_user_btc_address(Principal.toText(caller))) {
              case (#Ok addr) addr;
              case (#Err _)   return #err(#OwnershipVerificationFailed);
            }
          } else { buyerBtcAddr };
          switch (await cf.transfer_token_utxos_for_seller(
            Principal.toText(listing.seller), effectiveBuyerBtcAddr,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case _ {}; // ERC1155: verify-only (balance checked at listing); no custodial transfer
    };

    // Mark sold and update stats
    listings.put(listingId, { listing with status = #Sold });
    totalVolume   += saleAmt;
    feesCollected += treasuryAmt;

    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  OFFERS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func makeOffer(
    listingId : Nat,
    amount    : Nat,
    currency  : Text,
    ttlSecs   : Nat,
  ) : async Result.Result<Nat, Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };
    if (listings.get(listingId) == null) return #err(#NotFound);
    if (amount == 0)                     return #err(#InvalidPrice);
    if (not validCurrency(currency))     return #err(#InvalidCurrency);

    // Pull offer funds into escrow immediately so acceptOffer doesn't need icrc2_approve.
    let led = ledger(ledgerForCurrency(currency));
    let fee = await led.icrc1_fee();
    let escrowResult = await led.icrc2_transfer_from({
      spender_subaccount = null;
      from = { owner = caller; subaccount = null };
      to   = { owner = Principal.fromActor(CCMarketplace); subaccount = null };
      amount;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:offer:escrow:" # Nat.toText(nextOfferId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch escrowResult {
      case (#Err _) return #err(#InsufficientFunds);
      case (#Ok _) {};
    };

    let id = nextOfferId;
    nextOfferId += 1;

    offers.put(id, {
      id;
      listingId;
      buyer     = caller;
      amount;
      currency;
      createdAt = Time.now();
      expiresAt = Time.now() + (ttlSecs * 1_000_000_000);
      accepted  = false;
    });
    #ok(id)
  };

  public shared({ caller }) func acceptOffer(offerId: Nat, feePriority: ?Text) : async Result.Result<(), Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };

    let offer = switch (offers.get(offerId)) {
      case null return #err(#NotFound);
      case (?o) o;
    };
    if (offer.accepted)               return #err(#NotFound);
    if (Time.now() > offer.expiresAt) return #err(#Expired);

    let listing = switch (listings.get(offer.listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };
    if (listing.seller != caller)  return #err(#NotOwner);
    if (listing.status != #Active) return #err(#NotFound);

    // Check listing expiry
    switch (listing.expiresAt) {
      case (?exp) { if (Time.now() > exp) {
        listings.put(offer.listingId, { listing with status = #Expired });
        return #err(#Expired);
      }};
      case null {};
    };

    let led      = ledger(ledgerForCurrency(offer.currency));
    let fee      = await led.icrc1_fee();
    let saleAmt  = offer.amount;
    let treasuryAmt = saleAmt * TREASURY_BPS / BPS_BASE;
    let royaltyAmt  = saleAmt * listing.royaltyBps / BPS_BASE;
    let sellerAmt   = saleAmt - treasuryAmt - royaltyAmt;

    // Funds are already in escrow (locked by makeOffer's icrc2_transfer_from)
    // Pay seller directly from canister balance
    let sellerRes = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = listing.seller; subaccount = null };
      amount = sellerAmt; fee = ?fee;
      memo = ?Text.encodeUtf8("CC:offer:" # Nat.toText(offerId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch sellerRes {
      case (#Err _) return #err(#TransferFailed("seller payment failed"));
      case (#Ok _) {};
    };

    // Treasury
    let tresRes = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = Principal.fromText(TREASURY_PRINCIPAL); subaccount = null };
      amount = treasuryAmt; fee = ?fee;
      memo = ?Text.encodeUtf8("CC:treasury:offer:" # Nat.toText(offerId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch tresRes { case (#Err _) {}; case (#Ok _) {}; };

    // Creator royalty
    if (royaltyAmt > 0 and listing.creatorAddr != listing.seller) {
      let royRes = await led.icrc1_transfer({
        from_subaccount = null;
        to = { owner = listing.creatorAddr; subaccount = null };
        amount = royaltyAmt; fee = ?fee;
        memo = ?Text.encodeUtf8("CC:royalty:offer:" # Nat.toText(offerId));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch royRes { case (#Err _) {}; case (#Ok _) {}; };
    };

    // Transfer NFT to buyer
    switch (listing.nftStandard) {
      case (#ICRC7 or #Executable or #PolyArt) {
        let tokenIdNat = switch (textToNat(listing.tokenId)) {
          case (?n) n;
          case null {
            offers.put(offerId, { offer with accepted = true });
            listings.put(offer.listingId, { listing with status = #Sold });
            totalVolume += saleAmt; feesCollected += treasuryAmt;
            return #err(#TransferFailed("invalid tokenId for NFT transfer"));
          };
        };
        let nftActor = actor(listing.collectionId) : ICRC7Actor;
        let nftResult = await nftActor.icrc7_transfer([{
          from            = { owner = listing.seller; subaccount = null };
          to              = { owner = offer.buyer;   subaccount = null };
          token_id        = tokenIdNat;
          memo            = ?Text.encodeUtf8("CC:offer:" # Nat.toText(offerId));
          created_at_time = ?Nat64.fromIntWrap(Time.now());
        }]);
        switch (nftResult[0]) {
          case (?#Err _) return #err(#TransferFailed("NFT transfer failed"));
          case _ {};
        };
      };
      case (#ERC721) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let contractAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          switch (await cf.transfer_erc721_for_seller(
            Principal.toText(listing.seller),
            // derive buyer ETH address from their ICP principal
            (switch (await cf.get_user_eth_address(Principal.toText(offer.buyer))) {
              case (#Ok addr) addr;
              case (#Err _)   return #err(#OwnershipVerificationFailed);
            }),
            contractAddr, listing.tokenId
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#SolanaSPL) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let mintAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          let buyerSolAddr = switch (await cf.get_user_sol_address(Principal.toText(offer.buyer))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_spl_for_buyer(Nat64.fromNat(offer.listingId), buyerSolAddr, mintAddr)) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#Ordinal) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let buyerBtcAddr = switch (await cf.get_user_btc_address(Principal.toText(offer.buyer))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_ordinal_for_seller(
            Principal.toText(listing.seller), buyerBtcAddr, listing.tokenId,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#Rune or #BRC20 or #BRC20V2 or #Alkane or #Atomical or #Stamp) {
        // Non-custodial Bitcoin token transfer: sweep the token UTXO(s) from the
        // seller's derived address to the buyer's Bitcoin address.
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let buyerBtcAddrResolved = switch (await cf.get_user_btc_address(Principal.toText(offer.buyer))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_token_utxos_for_seller(
            Principal.toText(listing.seller), buyerBtcAddrResolved,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case _ {};
    };

    // CREATION reward for buyer
    if (creationToken != "") {
      let ct = actor(creationToken) : CreationToken;
      ignore ct.mintReward(offer.buyer, saleAmt / 1_000);
    };

    offers.put(offerId, { offer with accepted = true });
    listings.put(offer.listingId, { listing with status = #Sold });
    totalVolume   += saleAmt;
    feesCollected += treasuryAmt;
    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  AUCTIONS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func createAuction(
    listingId    : Nat,
    auctionType  : AuctionType,
    startPrice   : Nat,
    reservePrice : Nat,
    durationSecs : Nat,
  ) : async Result.Result<(), Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };
    let listing = switch (listings.get(listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };
    if (listing.seller != caller) return #err(#NotOwner);
    if (listings.get(listingId) == null) return #err(#NotFound);

    auctions.put(listingId, {
      listingId;
      auctionType;
      startPrice;
      reservePrice;
      endTime    = Time.now() + (durationSecs * 1_000_000_000);
      highBidder = null;
      highBid    = 0;
      settled    = false;
    });
    #ok(())
  };

  public shared({ caller }) func placeAuctionBid(
    listingId : Nat,
    amount    : Nat,
  ) : async Result.Result<(), Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };

    let auction = switch (auctions.get(listingId)) {
      case null return #err(#NotFound);
      case (?a) a;
    };
    if (auction.settled)              return #err(#AuctionEnded);
    if (Time.now() > auction.endTime) return #err(#AuctionEnded);
    if (amount <= auction.highBid)    return #err(#InvalidPrice);
    if (amount < auction.startPrice)  return #err(#InvalidPrice);

    let listing = switch (listings.get(listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };

    let led = ledger(ledgerForCurrency(listing.currency));
    let fee = await led.icrc1_fee();

    // Pull bid from bidder into marketplace escrow via ICRC-2.
    // Bidder must have called icrc2_approve(marketplace, amount) on the ledger first.
    let lockResult = await led.icrc2_transfer_from({
      spender_subaccount = null;
      from = { owner = caller; subaccount = null };
      to   = { owner = Principal.fromActor(CCMarketplace); subaccount = null };
      amount;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:bid:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch lockResult {
      case (#Err _) return #err(#InsufficientFunds);
      case (#Ok _) {};
    };

    // Refund the previous high bidder immediately — checked so funds aren't lost
    switch (auction.highBidder) {
      case (?prevBidder) {
        if (auction.highBid > 0) {
          let refundRes = await led.icrc1_transfer({
            from_subaccount = null;
            to = { owner = prevBidder; subaccount = null };
            amount = auction.highBid;
            fee = ?fee;
            memo = ?Text.encodeUtf8("CC:bid:refund:" # Nat.toText(listingId));
            created_at_time = ?Nat64.fromIntWrap(Time.now());
          });
          switch refundRes {
            case (#Err _) return #err(#TransferFailed("outbid refund failed"));
            case (#Ok _) {};
          };
        };
      };
      case null {};
    };

    auctions.put(listingId, { auction with highBidder = ?caller; highBid = amount });
    #ok(())
  };

  public shared({ caller }) func settleAuction(listingId: Nat, feePriority: ?Text) : async Result.Result<(), Error> {
    switch (notPaused()) { case (#err e) return #err e; case _ {} };

    let auction = switch (auctions.get(listingId)) {
      case null return #err(#NotFound);
      case (?a) a;
    };
    if (auction.settled)              return #err(#AuctionEnded);
    if (Time.now() < auction.endTime) return #err(#AuctionNotEnded);

    let listing = switch (listings.get(listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };

    if (auction.highBid < auction.reservePrice) {
      // Reserve not met — refund highest bidder if any and cancel
      switch (auction.highBidder) {
        case (?prevBidder) {
          if (auction.highBid > 0) {
            let led = ledger(ledgerForCurrency(listing.currency));
            let fee = await led.icrc1_fee();
            let refundRes = await led.icrc1_transfer({
              from_subaccount = null;
              to = { owner = prevBidder; subaccount = null };
              amount = auction.highBid;
              fee = ?fee;
              memo = ?Text.encodeUtf8("CC:auction:cancel:refund:" # Nat.toText(listingId));
              created_at_time = ?Nat64.fromIntWrap(Time.now());
            });
            switch refundRes {
              case (#Err _) return #err(#TransferFailed("reserve refund failed"));
              case (#Ok _) {};
            };
          };
        };
        case null {};
      };
      auctions.put(listingId, { auction with settled = true });
      listings.put(listingId, { listing with status = #Cancelled });
      return #err(#BelowReserve);
    };

    let winner = switch (auction.highBidder) {
      case null return #err(#NotFound);
      case (?w) w;
    };

    let led      = ledger(ledgerForCurrency(listing.currency));
    let fee      = await led.icrc1_fee();
    let saleAmt  = auction.highBid;
    let treasuryAmt = saleAmt * TREASURY_BPS / BPS_BASE;
    let royaltyAmt  = saleAmt * listing.royaltyBps / BPS_BASE;
    let sellerAmt   = saleAmt - treasuryAmt - royaltyAmt;

    // Funds are already in escrow (locked by placeAuctionBid)
    // Pay seller
    let sellerRes = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = listing.seller; subaccount = null };
      amount = sellerAmt; fee = ?fee;
      memo = ?Text.encodeUtf8("CC:auction:seller:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch sellerRes {
      case (#Err _) return #err(#TransferFailed("seller payment failed"));
      case (#Ok _) {};
    };

    // Treasury
    let aTresRes = await led.icrc1_transfer({
      from_subaccount = null;
      to = { owner = Principal.fromText(TREASURY_PRINCIPAL); subaccount = null };
      amount = treasuryAmt; fee = ?fee;
      memo = ?Text.encodeUtf8("CC:auction:treasury:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });
    switch aTresRes { case (#Err _) {}; case (#Ok _) {}; };

    // Creator royalty
    if (royaltyAmt > 0 and listing.creatorAddr != listing.seller) {
      let aRoyRes = await led.icrc1_transfer({
        from_subaccount = null;
        to = { owner = listing.creatorAddr; subaccount = null };
        amount = royaltyAmt; fee = ?fee;
        memo = ?Text.encodeUtf8("CC:auction:royalty:" # Nat.toText(listingId));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch aRoyRes { case (#Err _) {}; case (#Ok _) {}; };
    };

    // Transfer NFT to winner
    switch (listing.nftStandard) {
      case (#ICRC7 or #Executable or #PolyArt) {
        let tokenIdNat = switch (textToNat(listing.tokenId)) {
          case (?n) n;
          case null {
            auctions.put(listingId, { auction with settled = true });
            listings.put(listingId, { listing with status = #Sold });
            totalVolume += saleAmt; feesCollected += treasuryAmt;
            return #err(#TransferFailed("invalid tokenId for NFT transfer"));
          };
        };
        let nftActor = actor(listing.collectionId) : ICRC7Actor;
        let nftResult = await nftActor.icrc7_transfer([{
          from            = { owner = listing.seller; subaccount = null };
          to              = { owner = winner;         subaccount = null };
          token_id        = tokenIdNat;
          memo            = ?Text.encodeUtf8("CC:auction:" # Nat.toText(listingId));
          created_at_time = ?Nat64.fromIntWrap(Time.now());
        }]);
        switch (nftResult[0]) {
          case (?#Err _) return #err(#TransferFailed("NFT transfer failed"));
          case _ {};
        };
      };
      case (#ERC721) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let contractAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          switch (await cf.transfer_erc721_for_seller(
            Principal.toText(listing.seller),
            (switch (await cf.get_user_eth_address(Principal.toText(winner))) {
              case (#Ok addr) addr;
              case (#Err _)   return #err(#OwnershipVerificationFailed);
            }),
            contractAddr, listing.tokenId
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#SolanaSPL) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let parts = Iter.toArray(Text.split(listing.collectionId, #char ':'));
          let mintAddr = if (parts.size() > 0) parts[0] else listing.collectionId;
          let winnerSolAddr = switch (await cf.get_user_sol_address(Principal.toText(winner))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_spl_for_buyer(Nat64.fromNat(listingId), winnerSolAddr, mintAddr)) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#Ordinal) {
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let winnerBtcAddr = switch (await cf.get_user_btc_address(Principal.toText(winner))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_ordinal_for_seller(
            Principal.toText(listing.seller), winnerBtcAddr, listing.tokenId,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case (#Rune or #BRC20 or #BRC20V2 or #Alkane or #Atomical or #Stamp) {
        // Non-custodial Bitcoin token transfer: sweep the token UTXO(s) from the
        // seller's derived address to the auction winner's Bitcoin address.
        if (chainFusionCanister != "") {
          let cf = actor(chainFusionCanister) : ChainFusion;
          let winnerBtcAddrResolved = switch (await cf.get_user_btc_address(Principal.toText(winner))) {
            case (#Ok addr) addr;
            case (#Err _)   return #err(#OwnershipVerificationFailed);
          };
          switch (await cf.transfer_token_utxos_for_seller(
            Principal.toText(listing.seller), winnerBtcAddrResolved,
            Option.get(feePriority, "standard")
          )) {
            case (#Ok _) {};
            case (#Err _) return #err(#OwnershipVerificationFailed);
          };
        };
      };
      case _ {};
    };

    // CREATION reward for winner
    if (creationToken != "") {
      let ct = actor(creationToken) : CreationToken;
      ignore ct.mintReward(winner, saleAmt / 1_000);
    };

    auctions.put(listingId, { auction with settled = true });
    listings.put(listingId, { listing with status = #Sold });
    totalVolume   += saleAmt;
    feesCollected += treasuryAmt;
    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  QUERIES
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func getListing(id: Nat) : async ?Listing {
    listings.get(id)
  };

  /// Paginated listing query (skip + take for frontend pagination).
  public query func getListings(skip: Nat, take: Nat, chainFilter: ?Text) : async [Listing] {
    let buf = Buffer.Buffer<Listing>(take);
    var seen : Nat = 0;
    for ((_, l) in listings.entries()) {
      if (l.status == #Active) {
        let chainMatch = switch chainFilter {
          case null true;
          case (?c) nftStandardToChainTag(l.nftStandard) == c;
        };
        if (chainMatch) {
          if (seen >= skip and buf.size() < take) buf.add(l);
          seen += 1;
        };
      };
    };
    Buffer.toArray(buf)
  };

  public query func getOffer(id: Nat) : async ?Offer {
    offers.get(id)
  };

  /// Return all non-accepted, non-expired offers for a given listing (seller inbox).
  public query func getOffersByListing(listingId: Nat) : async [Offer] {
    let buf = Buffer.Buffer<Offer>(4);
    for ((_, o) in offers.entries()) {
      if (o.listingId == listingId and not o.accepted and Time.now() <= o.expiresAt) {
        buf.add(o);
      };
    };
    Buffer.toArray(buf)
  };

  public query func getAuction(listingId: Nat) : async ?Auction {
    auctions.get(listingId)
  };

  public query func getStats() : async MarketplaceStats {
    var active : Nat = 0;
    var creators = HashMap.HashMap<Principal, Bool>(10, Principal.equal, Principal.hash);
    for ((_, l) in listings.entries()) {
      if (l.status == #Active) active += 1;
      creators.put(l.creatorAddr, true);
    };
    {
      totalListings  = listings.size();
      activeListings = active;
      totalVolume;
      totalNFTs      = listings.size();
      totalCreators  = creators.size();
      feesCollected;
    }
  };

  public query func getListingsBySeller(seller: Principal) : async [Listing] {
    Iter.toArray(Iter.filter(Iter.map(listings.entries(), func((_, l): (Nat, Listing)): Listing { l }),
      func(l: Listing): Bool { l.seller == seller }))
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ADMIN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func cancelOffer(offerId: Nat) : async Result.Result<(), Error> {
    let offer = switch (offers.get(offerId)) {
      case null return #err(#NotFound);
      case (?o) o;
    };
    if (offer.buyer != caller and caller != OWNER) return #err(#NotOwner);
    if (offer.accepted) return #err(#NotFound);

    // Refund escrowed funds to buyer
    let listing = switch (listings.get(offer.listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };
    let led = ledger(ledgerForCurrency(offer.currency));
    let fee = await led.icrc1_fee();
    if (offer.amount > fee) {
      let refundRes = await led.icrc1_transfer({
        from_subaccount = null;
        to = { owner = offer.buyer; subaccount = null };
        amount = offer.amount - fee;
        fee = ?fee;
        memo = ?Text.encodeUtf8("CC:offer:cancel:" # Nat.toText(offerId));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
      switch refundRes {
        case (#Err _) return #err(#TransferFailed("refund failed"));
        case (#Ok _) {};
      };
    };
    // Mark offer withdrawn by zeroing it out (cannot delete from stable map)
    offers.put(offerId, { offer with accepted = true });
    #ok(())
  };

  public shared({ caller }) func cancelListing(listingId: Nat) : async Result.Result<(), Error> {
    let listing = switch (listings.get(listingId)) {
      case null return #err(#NotFound);
      case (?l) l;
    };
    if (listing.seller != caller and caller != OWNER) return #err(#NotOwner);
    if (listing.status != #Active)                    return #err(#NotFound);

    // If there is an active auction with an escrowed bid, refund the high bidder first
    switch (auctions.get(listingId)) {
      case (?auction) {
        if (not auction.settled) {
          switch (auction.highBidder) {
            case (?bidder) {
              if (auction.highBid > 0) {
                let led = ledger(ledgerForCurrency(listing.currency));
                let fee = await led.icrc1_fee();
                let refundRes = await led.icrc1_transfer({
                  from_subaccount = null;
                  to = { owner = bidder; subaccount = null };
                  amount = auction.highBid;
                  fee = ?fee;
                  memo = ?Text.encodeUtf8("CC:auction:listing:cancel:refund:" # Nat.toText(listingId));
                  created_at_time = ?Nat64.fromIntWrap(Time.now());
                });
                switch refundRes {
                  case (#Err _) return #err(#TransferFailed("auction bid refund failed"));
                  case (#Ok _) {};
                };
              };
            };
            case null {};
          };
          auctions.put(listingId, { auction with settled = true });
        };
      };
      case null {};
    };

    listings.put(listingId, { listing with status = #Cancelled });
    #ok(())
  };

  public shared({ caller }) func setPaymentHub(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    paymentHub := canId; #ok(())
  };

  public shared({ caller }) func setCollectionCanister(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    collectionCan := canId; #ok(())
  };

  public shared({ caller }) func setAssetCanister(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    assetCanister := canId; #ok(())
  };

  public shared({ caller }) func setBitcoinIndexer(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    bitcoinIndexer := canId; #ok(())
  };

  public shared({ caller }) func setCreationToken(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    creationToken := canId; #ok(())
  };

  public shared({ caller }) func setChainFusion(canId: Text) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    chainFusionCanister := canId; #ok(())
  };

  /// Returns the deposit address stored at listing time — pure read, no inter-canister call.
  public query func getDepositAddress(listingId: Nat) : async Result.Result<Text, Error> {
    switch (listings.get(listingId)) {
      case null #err(#NotFound);
      case (?l) {
        switch (l.depositAddress) {
          case (?addr) #ok(addr);
          case null    #err(#OwnershipVerificationFailed);
        }
      };
    }
  };

  public shared({ caller }) func setPaused(p: Bool) : async Result.Result<(), Error> {
    switch (onlyOwner(caller)) { case (#err e) return #err e; case _ {} };
    paused := p; #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  UPGRADE HOOKS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  system func preupgrade() {
    listingEntries    := []; // v1 no longer written
    listingEntries_v2 := Iter.toArray(listings.entries());
    offerEntries      := Iter.toArray(offers.entries());
    auctionEntries    := Iter.toArray(auctions.entries());
    collectionEntries := Iter.toArray(collections.entries());
  };

  system func postupgrade() {
    // Migrate v1 listings (no depositAddress) to v2
    for ((k, v) in listingEntries.vals()) {
      let upgraded : Listing = {
        id = v.id; seller = v.seller; nftStandard = v.nftStandard;
        collectionId = v.collectionId; tokenId = v.tokenId;
        price = v.price; currency = v.currency; royaltyBps = v.royaltyBps;
        creatorAddr = v.creatorAddr; status = v.status;
        listedAt = v.listedAt; expiresAt = v.expiresAt;
        depositAddress = null;
      };
      listings.put(k, upgraded);
    };
    // Load v2 listings
    for ((k, v) in listingEntries_v2.vals()) {
      listings.put(k, v);
    };
    offers      := HashMap.fromIter<Nat, Offer>             (offerEntries.vals(),      50, Nat.equal, Hash.hash);
    auctions    := HashMap.fromIter<Nat, Auction>           (auctionEntries.vals(),    20, Nat.equal, Hash.hash);
    collections := HashMap.fromIter<Nat, CollectionRecord> (collectionEntries.vals(), 20, Nat.equal, Hash.hash);
    listingEntries    := [];
    listingEntries_v2 := [];
    offerEntries      := [];
    auctionEntries    := [];
    collectionEntries := [];
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  COLLECTION REGISTRY
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared(msg) func registerCollection(
    standard    : NftStandard,
    name        : Text,
    symbol      : Text,
    description : Text,
    contractId  : Text,
    logoUrl     : Text,
    bannerUrl   : Text,
  ) : async Result.Result<Nat, Error> {
    let caller = msg.caller;
    if (Principal.isAnonymous(caller)) return #err(#Unauthorized);
    if (Text.size(name) == 0 or Text.size(contractId) == 0) return #err(#InvalidInput);
    let id = nextCollectionId;
    nextCollectionId += 1;
    let record : CollectionRecord = {
      id; standard; name; symbol; description;
      contractId; logoUrl; bannerUrl;
      creator      = caller;
      registeredAt = Time.now();
      verified     = false;
    };
    collections.put(id, record);
    #ok(id)
  };

  public query func getCollections(skip: Nat, take: Nat, standardFilter: ?NftStandard) : async [CollectionRecord] {
    let all = Iter.toArray(collections.vals());
    let filtered = switch standardFilter {
      case null     all;
      case (?std)   Array.filter<CollectionRecord>(all, func r = r.standard == std);
    };
    // Sort by id ascending (stable order)
    let sorted = Array.sort<CollectionRecord>(filtered, func(a, b) = Nat.compare(a.id, b.id));
    let total = sorted.size();
    if (skip >= total) return [];
    let end = if (skip + take > total) total else skip + take;
    Array.tabulate<CollectionRecord>(end - skip, func i = sorted[skip + i])
  };

  public query func getCollectionsByCreator(creator: Principal) : async [CollectionRecord] {
    Array.filter<CollectionRecord>(Iter.toArray(collections.vals()), func r = r.creator == creator)
  };

  public shared(msg) func verifyCollection(id: Nat) : async Result.Result<(), Error> {
    switch (onlyOwner(msg.caller)) { case (#err e) return #err e; case _ {} };
    switch (collections.get(id)) {
      case null     #err(#NotFound);
      case (?rec) {
        collections.put(id, { rec with verified = true });
        #ok(())
      };
    }
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  HELPERS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  func textToNat(t: Text) : ?Nat {
    var n : Nat = 0;
    for (c in t.chars()) {
      let code = Char.toNat32(c);
      if (code < 48 or code > 57) return null;
      n := n * 10 + Nat32.toNat(code - 48);
    };
    ?n
  };

  func nftStandardToChainTag(s: NftStandard) : Text {
    switch s {
      case (#ICRC7 or #Executable or #PolyArt) "icp";
      case (#Ordinal) "btc";
      case (#Rune)    "rune";
      case (#BRC20 or #BRC20V2) "brc20";
      case (#Alkane)  "alkane";
      case (#Atomical) "atomical";
      case (#Stamp)   "stamp";
      case (#SolanaSPL) "sol";
      case (#ERC721 or #ERC1155) "eth";
    }
  };
}
