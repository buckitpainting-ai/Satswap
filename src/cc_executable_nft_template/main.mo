// ============================================================
//  cc_executable_nft_template — Canister Creations
//  An NFT that IS a canister.  Deploy one instance per token.
//  Transfer == controller hand-off via management canister.
//
//  Template types (set once at init, immutable after):
//    #Generative  — generates unique art from a seed
//    #RevenueShare — holds ICP, distributes to holder list
//    #Dynamic      — live metadata via HTTP outcall
//    #Gaming       — on-chain mini-game state machine
//    #Evolve       — changes appearance based on BTC price oracle
//
//  Deployed by:  cc_marketplace_canister (BUILDER_V2 identity)
//  Owner:        u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae
// ============================================================

import Principal "mo:base/Principal";
import Result    "mo:base/Result";
import Text      "mo:base/Text";
import Nat       "mo:base/Nat";
import Int       "mo:base/Int";
import Time      "mo:base/Time";
import Blob      "mo:base/Blob";
import Array     "mo:base/Array";
import Buffer    "mo:base/Buffer";
import HashMap   "mo:base/HashMap";
import Iter      "mo:base/Iter";
import Nat32     "mo:base/Nat32";
import Nat64     "mo:base/Nat64";
import Char      "mo:base/Char";

persistent actor ExecutableNFT {

  // ── Types ─────────────────────────────────────────────
  // ──────────────────────────────────────────────────────────
  //  TYPES
  // ──────────────────────────────────────────────────────────

  type TemplateKind = {
    #Generative;
    #RevenueShare;
    #Dynamic;
    #Gaming;
    #Evolve;
  };

  // Generative
  type GenerativeState = {
    callCount    : Nat;
    lastSeed     : Nat;
    palette      : [Text];            // hex colour strings
    complexity   : Nat;               // 1-10
  };

  // RevenueShare
  type RevenueShareState = {
    totalDeposited  : Nat;
    totalDistributed: Nat;
    holders         : [Principal];    // updated by marketplace on transfer
  };

  // Dynamic
  type DynamicState = {
    sourceUrl   : Text;               // HTTP outcall target
    cachedMeta  : Text;               // last fetched JSON
    cachedAt    : Int;                // nanosecond timestamp
    cacheTtlSec : Nat;                // seconds before re-fetch
  };

  // Gaming  — simple 3-state puzzle
  type GameMove  = { #Left; #Right; #Up; #Down; #Action };
  type GamePhase = { #Idle; #InGame; #Completed };
  type GameState = {
    phase     : GamePhase;
    score     : Nat;
    moves     : Nat;
    boardHash : Text;                 // SHA-256 hex of current board
  };

  // Evolve — appearance tier by BTC price
  type AppearanceTier = { #Bronze; #Silver; #Gold; #Diamond; #Legendary };
  type EvolveState = {
    currentTier    : AppearanceTier;
    lastBtcPrice   : Nat;             // USD cents
    lastChecked    : Int;
    triggerCounts  : [Nat];           // how many times each tier hit
  };

  // Unified NFT metadata
  type NftMetadata = {
    name        : Text;
    description : Text;
    image       : Text;               // data-URL or canister asset URL
    attributes  : [{ key: Text; value: Text }];
    templateKind: Text;               // "Generative" | "RevenueShare" | ...
    version     : Nat;
  };

  // ICP/ICRC-1 ledger interface (used by RevenueShare)
  type Icrc1Account = { owner: Principal; subaccount: ?Blob };
  type Icrc1TransferArg = {
    from_subaccount : ?Blob;
    to              : Icrc1Account;
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };
  type Icrc1TransferResult = { #Ok: Nat; #Err: { #InsufficientFunds: { balance: Nat }; #BadFee: { expected_fee: Nat }; #GenericError: { error_code: Nat; message: Text }; #TemporarilyUnavailable; #Duplicate: { duplicate_of: Nat }; #BadBurn: { min_burn_amount: Nat }; #CreatedInFuture: { ledger_time: Nat64 }; #TooOld } };
  type Icrc1Ledger = actor {
    icrc1_balance_of : (Icrc1Account) -> async Nat;
    icrc1_fee        : ()            -> async Nat;
    icrc1_transfer   : (Icrc1TransferArg) -> async Icrc1TransferResult;
  };

  // ICP ledger canister ID (mainnet)
  let ICP_LEDGER : Icrc1Ledger = actor("ryjl3-tyaaa-aaaaa-aaaba-cai");

  // Management canister interface (subset)
  type CanisterSettings = {
    controllers : ?[Principal];
    compute_allocation : ?Nat;
    memory_allocation  : ?Nat;
    freezing_threshold : ?Nat;
  };
  type IC = actor {
    update_settings : ({ canister_id: Principal; settings: CanisterSettings }) -> async ();
    http_request    : ({
      url                : Text;
      max_response_bytes : ?Nat64;
      headers            : [{ name: Text; value: Text }];
      body               : ?Blob;
      method             : { #get; #head; #post };
      transform          : ?{ function: shared query ({ response: HttpResponse; context: Blob }) -> async HttpResponse; context: Blob };
    }) -> async HttpResponse;
  };

  type HttpResponse = {
    status  : Nat;
    headers : [{ name: Text; value: Text }];
    body    : Blob;
  };

  // ──────────────────────────────────────────────────────────
  //  ACTOR
  // ──────────────────────────────────────────────────────────


  // ── Immutable config (set at init, never changed) ──────
  private stable var owner         : Principal = Principal.fromText("2vxsx-fae"); // anonymous placeholder; set in init
  private stable var creator       : Principal = Principal.fromText("2vxsx-fae");
  private stable var marketplaceId : Principal = Principal.fromText("2vxsx-fae");
  private stable var collectionId  : Principal = Principal.fromText("2vxsx-fae");
  private stable var tokenId       : Nat       = 0;
  private stable var templateKind  : Text      = "Generative";  // locked after setTemplate
  private stable var templateLocked: Bool      = false;
  private stable var royaltyBps    : Nat       = 500;           // 5%
  private stable var initialized   : Bool      = false;

  // ── Generative state ───────────────────────────────────
  private stable var gen_callCount : Nat    = 0;
  private stable var gen_lastSeed  : Nat    = 0;
  private stable var gen_palette   : [Text] = ["#00A7D4","#F7931A","#14F195","#6B46C1","#FFD700"];
  private stable var gen_complexity: Nat    = 5;

  // ── RevenueShare state ─────────────────────────────────
  private stable var rev_totalDeposited  : Nat = 0;  // total ICP (e8s) deposited lifetime
  private stable var rev_totalDistributed: Nat = 0;  // total ICP (e8s) distributed lifetime
  private stable var rev_lastKnownBalance: Nat = 0;  // last observed ICP balance (e8s)
  private stable var rev_holder_entries  : [(Principal, Nat)] = []; // holder -> share bps
  private transient var rev_holders = HashMap.fromIter<Principal, Nat>(
    rev_holder_entries.vals(), 10, Principal.equal, Principal.hash
  );

  // ── Dynamic state ──────────────────────────────────────
  private stable var dyn_sourceUrl  : Text = "";
  private stable var dyn_cachedMeta : Text = "{}";
  private stable var dyn_cachedAt   : Int  = 0;
  private stable var dyn_cacheTtlSec: Nat  = 300; // 5 minutes

  // ── Gaming state ───────────────────────────────────────
  private stable var game_phase     : Text = "Idle"; // "Idle" | "InGame" | "Completed"
  private stable var game_score     : Nat  = 0;
  private stable var game_moves     : Nat  = 0;
  private stable var game_boardHash : Text = "";

  // ── Evolve state ───────────────────────────────────────
  private stable var evo_tier         : Text = "Bronze";
  private stable var evo_lastBtcPrice : Nat  = 0;
  private stable var evo_lastChecked  : Int  = 0;
  private stable var evo_triggerCounts: [Nat] = [0, 0, 0, 0, 0];

  // ── Revision counter (bumped on every state change) ────
  private stable var metaVersion : Nat = 0;

  // ── Management canister reference ──────────────────────
  private transient let ic : IC = actor("aaaaa-aa");

  // ──────────────────────────────────────────────────────
  //  INIT — called once by cc_marketplace_canister
  // ──────────────────────────────────────────────────────

  public shared(msg) func init(
    _owner      : Principal,
    _creator    : Principal,
    _marketplace: Principal,
    _collection : Principal,
    _tokenId    : Nat,
    _template   : Text,
    _royaltyBps : Nat,
  ) : async Result.Result<(), Text> {
    if (initialized)           return #err("Already initialized");
    if (_royaltyBps > 1500)    return #err("Royalty exceeds 15%");

    owner         := _owner;
    creator       := _creator;
    marketplaceId := _marketplace;
    collectionId  := _collection;
    tokenId       := _tokenId;
    templateKind  := _template;
    royaltyBps    := _royaltyBps;
    templateLocked:= true;
    initialized   := true;
    #ok()
  };

  // ──────────────────────────────────────────────────────
  //  ICRC-7 METADATA  (subset — full impl in cc_collection_canister)
  // ──────────────────────────────────────────────────────

  public shared func icrc7_token_metadata() : async NftMetadata {
    metaVersion += 1;
    switch (templateKind) {
      case "Dynamic"     { await _dynamicMeta()     };
      case "Generative"  { _generativeMeta()        };
      case "RevenueShare"{ _revenueMeta()           };
      case "Gaming"      { _gamingMeta()            };
      case "Evolve"      { _evolveMeta()            };
      case _             { _generativeMeta()        };
    }
  };

  // ──────────────────────────────────────────────────────
  //  TRANSFER  (owner hand-off via management canister)
  // ──────────────────────────────────────────────────────

  public shared(msg) func transfer(newOwner: Principal) : async Result.Result<(), Text> {
    if (msg.caller != owner and msg.caller != marketplaceId)
      return #err("Unauthorized: only owner or marketplace");
    if (Principal.isAnonymous(newOwner))
      return #err("Cannot transfer to anonymous principal");

    // Hand controller rights to new owner
    await ic.update_settings({
      canister_id = Principal.fromActor(ExecutableNFT);
      settings = {
        controllers        = ?[newOwner, marketplaceId];
        compute_allocation = null;
        memory_allocation  = null;
        freezing_threshold = null;
      };
    });

    // Update RevenueShare holder map if applicable
    if (templateKind == "RevenueShare") {
      let oldShare = switch (rev_holders.get(owner)) { case (?s) s; case null 10000 };
      rev_holders.delete(owner);
      rev_holders.put(newOwner, oldShare);
    };

    owner := newOwner;
    #ok()
  };

  // ──────────────────────────────────────────────────────
  //  GENERATIVE — deterministic art from seed
  // ──────────────────────────────────────────────────────

  public shared(msg) func generate(seed: Nat) : async Result.Result<Text, Text> {
    if (templateKind != "Generative") return #err("Wrong template type");
    gen_callCount += 1;
    gen_lastSeed  := seed;
    let svg = _buildGenerativeSvg(seed, gen_callCount);
    #ok(svg)
  };

  private func _generativeMeta() : NftMetadata {
    let svg = _buildGenerativeSvg(gen_lastSeed, gen_callCount);
    {
      name         = "CC Generative #" # Nat.toText(tokenId);
      description  = "A unique generative artwork that evolves with each generation call.";
      image        = "data:image/svg+xml," # _svgToBase64(svg);
      attributes   = [
        { key = "CallCount";  value = Nat.toText(gen_callCount)   },
        { key = "LastSeed";   value = Nat.toText(gen_lastSeed)    },
        { key = "Complexity"; value = Nat.toText(gen_complexity)  },
      ];
      templateKind = "Generative";
      version      = metaVersion;
    }
  };

  // Deterministic SVG from seed + callCount
  private func _buildGenerativeSvg(seed: Nat, _iter: Nat) : Text {
    let idx1  = seed  % gen_palette.size();
    let idx2  = (seed + 1) % gen_palette.size();
    let idx3  = (seed + 2) % gen_palette.size();
    let cx    = 50 + (seed % 100);
    let cy    = 50 + ((seed * 7) % 100);
    let r     = 20 + (gen_complexity * 5);
    let c1    = gen_palette[idx1];
    let c2    = gen_palette[idx2];
    let c3    = gen_palette[idx3];
    "<svg xmlns='http://www.w3.org/2000/svg' width='400' height='400' viewBox='0 0 300 300'>" #
    "<defs><radialGradient id='g'><stop offset='0%' stop-color='" # c1 # "'/>" #
    "<stop offset='100%' stop-color='" # c2 # "'/></radialGradient></defs>" #
    "<rect width='300' height='300' fill='#0A0A0F'/>" #
    "<circle cx='" # Nat.toText(cx) # "' cy='" # Nat.toText(cy) # "' r='" # Nat.toText(r) # "' fill='url(#g)'/>" #
    "<circle cx='" # Nat.toText(300-cx) # "' cy='" # Nat.toText(300-cy) # "' r='" # Nat.toText(r/2) # "' fill='" # c3 # "' opacity='0.7'/>" #
    "</svg>"
  };

  // URL-percent-encode the SVG bytes so it can be embedded as a data URI.
  // This avoids needing a base64 library while still producing a valid
  // "data:image/svg+xml,..." URI that browsers / wallets accept.
  private func _svgToBase64(_svg: Text) : Text {
    var out = "";
    for (c in _svg.chars()) {
      if (
        (c >= 'A' and c <= 'Z') or (c >= 'a' and c <= 'z') or
        (c >= '0' and c <= '9') or
        c == '-' or c == '_' or c == '.' or c == '~' or
        c == ':' or c == '/' or c == ',' or c == ';' or
        c == '#' or c == '%' or c == '=' or c == '+'
      ) {
        out := out # Text.fromChar(c);
      } else if (c == '<') {
        out := out # "%3C";
      } else if (c == '>') {
        out := out # "%3E";
      } else if (c == '\u{22}') {
        out := out # "%22";
      } else if (c == '\'' ) {
        out := out # "%27";
      } else if (c == ' ') {
        out := out # "%20";
      } else if (c == '\n') {
        out := out # "%0A";
      } else if (c == '{') {
        out := out # "%7B";
      } else if (c == '}') {
        out := out # "%7D";
      } else {
        out := out # Text.fromChar(c); // pass through known-safe chars
      };
    };
    out
  };

  // ──────────────────────────────────────────────────────
  //  REVENUE SHARE
  // ──────────────────────────────────────────────────────

  public shared(msg) func depositRevenue() : async Result.Result<(), Text> {
    if (templateKind != "RevenueShare") return #err("Wrong template type");
    // Caller has already transferred ICP to this canister via the ICP ledger.
    // We reconcile by comparing current balance against last known balance.
    let currentBal = await ICP_LEDGER.icrc1_balance_of({
      owner = Principal.fromActor(ExecutableNFT);
      subaccount = null;
    });
    if (currentBal > rev_lastKnownBalance) {
      let newDeposit = currentBal - rev_lastKnownBalance;
      rev_totalDeposited  += newDeposit;
      rev_lastKnownBalance := currentBal;
    };
    #ok()
  };

  public shared(msg) func distributeRevenue() : async Result.Result<Nat, Text> {
    if (templateKind != "RevenueShare") return #err("Wrong template type");
    if (msg.caller != owner and msg.caller != marketplaceId)
      return #err("Unauthorized");

    let holderList = Iter.toArray(rev_holders.entries());
    if (holderList.size() == 0) return #err("No holders registered");

    // Read current balance available to distribute
    let totalPool = await ICP_LEDGER.icrc1_balance_of({
      owner = Principal.fromActor(ExecutableNFT);
      subaccount = null;
    });
    if (totalPool == 0) return #err("No ICP balance to distribute");

    let fee = await ICP_LEDGER.icrc1_fee();

    // Distribute proportionally by shareBps
    let totalBps : Nat = Array.foldLeft<(Principal, Nat), Nat>(
      holderList, 0, func(acc, (_, bps)) { acc + bps }
    );
    if (totalBps == 0)       return #err("Total share BPS is zero");
    if (totalBps != 10_000) return #err("Holder BPS must sum to 10000 (got " # Nat.toText(totalBps) # ")");

    var distributed : Nat = 0;
    for ((holder, shareBps) in holderList.vals()) {
      let holderAmt = totalPool * shareBps / totalBps;
      if (holderAmt > fee) {
        ignore await ICP_LEDGER.icrc1_transfer({
          from_subaccount = null;
          to = { owner = holder; subaccount = null };
          amount = holderAmt - fee;
          fee = ?fee;
          memo = null;
          created_at_time = ?Nat64.fromIntWrap(Time.now());
        });
        distributed += holderAmt;
      };
    };

    rev_totalDistributed += distributed;
    rev_lastKnownBalance := 0; // balance drained
    #ok(holderList.size())
  };

  public shared(msg) func addHolder(holder: Principal, shareBps: Nat) : async Result.Result<(), Text> {
    if (msg.caller != marketplaceId and msg.caller != owner)
      return #err("Unauthorized");
    if (shareBps > 10000) return #err("Share exceeds 100%");
    rev_holders.put(holder, shareBps);
    #ok()
  };

  private func _revenueMeta() : NftMetadata {
    {
      name         = "CC RevenueShare #" # Nat.toText(tokenId);
      description  = "An NFT canister that auto-distributes revenue to holders.";
      image        = "/images/cc-mascots/bull2.jpg";
      attributes   = [
        { key = "TotalDeposited";   value = Nat.toText(rev_totalDeposited)   },
        { key = "TotalDistributed"; value = Nat.toText(rev_totalDistributed) },
        { key = "HolderCount";      value = Nat.toText(rev_holders.size())   },
      ];
      templateKind = "RevenueShare";
      version      = metaVersion;
    }
  };

  // ──────────────────────────────────────────────────────
  //  DYNAMIC — live metadata via HTTP outcall
  // ──────────────────────────────────────────────────────

  public shared(msg) func setSourceUrl(url: Text) : async Result.Result<(), Text> {
    if (msg.caller != creator and msg.caller != owner)
      return #err("Unauthorized");
    if (not _isHttpsUrl(url)) return #err("Only HTTPS URLs allowed");
    dyn_sourceUrl := url;
    #ok()
  };

  public shared func refreshMetadata() : async Result.Result<Text, Text> {
    if (templateKind != "Dynamic") return #err("Wrong template type");
    if (dyn_sourceUrl == "")       return #err("No source URL set");

    let now = Time.now();
    let ttlNanos : Int = dyn_cacheTtlSec * 1_000_000_000;
    if (now - dyn_cachedAt < ttlNanos) return #ok(dyn_cachedMeta); // still fresh

    try {
      let response = await ic.http_request({
        url                = dyn_sourceUrl;
        max_response_bytes = ?8192;
        headers            = [{ name = "Accept"; value = "application/json" }];
        body               = null;
        method             = #get;
        transform          = null;
      });

      if (response.status == 200) {
        dyn_cachedMeta := _blobToText(response.body);
        dyn_cachedAt   := now;
        #ok(dyn_cachedMeta)
      } else {
        #err("HTTP " # Nat.toText(response.status))
      }
    } catch (_) {
      #err("HTTP outcall failed — serving cached metadata")
    }
  };

  private func _dynamicMeta() : async NftMetadata {
    let _ = await refreshMetadata();
    {
      name         = "CC Dynamic #" # Nat.toText(tokenId);
      description  = "A live-data NFT that updates its metadata from the real world.";
      image        = "/images/cc-mascots/bull1.jpg";
      attributes   = [
        { key = "SourceUrl";  value = dyn_sourceUrl                           },
        { key = "CachedAt";   value = Int.toText(dyn_cachedAt / 1_000_000_000) },
        { key = "LiveData";   value = dyn_cachedMeta                          },
      ];
      templateKind = "Dynamic";
      version      = metaVersion;
    }
  };

  // ──────────────────────────────────────────────────────
  //  GAMING — on-chain state machine
  // ──────────────────────────────────────────────────────

  public shared(msg) func startGame() : async Result.Result<(), Text> {
    if (templateKind != "Gaming") return #err("Wrong template type");
    if (msg.caller != owner)      return #err("Only owner can start game");
    if (game_phase == "InGame")   return #err("Game already in progress");
    game_phase     := "InGame";
    game_score     := 0;
    game_moves     := 0;
    game_boardHash := "initial";
    #ok()
  };

  public shared(msg) func playMove(move: GameMove) : async Result.Result<GameState, Text> {
    if (templateKind != "Gaming")  return #err("Wrong template type");
    if (msg.caller != owner)       return #err("Only owner can play");
    if (game_phase != "InGame")    return #err("Game not active — call startGame() first");

    game_moves += 1;
    let moveText = switch move {
      case (#Left)   "L"; case (#Right) "R"; case (#Up)    "U";
      case (#Down)   "D"; case (#Action) "A";
    };

    // Simple scoring: each unique move direction adds different points
    let pts = switch move {
      case (#Action) 10; case (#Up) 5; case (#Down) 3;
      case (#Left)   2;  case (#Right) 2;
    };
    game_score     += pts;
    game_boardHash := game_boardHash # moveText # Nat.toText(game_moves);

    // Win condition: score >= 100
    if (game_score >= 100) {
      game_phase := "Completed";
    };

    #ok({
      phase     = if (game_phase == "InGame") #InGame else if (game_phase == "Completed") #Completed else #Idle;
      score     = game_score;
      moves     = game_moves;
      boardHash = game_boardHash;
    })
  };

  private func _gamingMeta() : NftMetadata {
    {
      name         = "CC Gaming #" # Nat.toText(tokenId);
      description  = "An on-chain mini-game NFT. Play to evolve your score.";
      image        = "/images/cc-mascots/bear3.jpg";
      attributes   = [
        { key = "Phase"; value = game_phase               },
        { key = "Score"; value = Nat.toText(game_score)   },
        { key = "Moves"; value = Nat.toText(game_moves)   },
      ];
      templateKind = "Gaming";
      version      = metaVersion;
    }
  };

  // ──────────────────────────────────────────────────────
  //  EVOLVE — appearance tier by BTC price oracle
  // ──────────────────────────────────────────────────────

  // Oracle URL: HTTP outcall to a public BTC price endpoint
  private stable var evo_oracleUrl : Text = "https://api.coindesk.com/v1/bpi/currentprice/BTC.json";

  public shared func checkEvolution() : async Result.Result<Text, Text> {
    if (templateKind != "Evolve") return #err("Wrong template type");

    let now = Time.now();
    // Throttle: max once per 10 minutes
    if (now - evo_lastChecked < 600_000_000_000) {
      return #ok("Rate limited — current tier: " # evo_tier)
    };

    try {
      let response = await ic.http_request({
        url                = evo_oracleUrl;
        max_response_bytes = ?4096;
        headers            = [];
        body               = null;
        method             = #get;
        transform          = null;
      });

      if (response.status != 200) return #err("Oracle HTTP " # Nat.toText(response.status));

      // Extract BTC price from CoinDesk JSON: {..."rate_float":95000.5...}
      let body = _blobToText(response.body);
      let priceUsdCents = _parseRateFloat(body);

      evo_lastChecked  := now;
      evo_lastBtcPrice := priceUsdCents;
      let oldTier = evo_tier;
      let newTier = _toCents(priceUsdCents);
      evo_tier := newTier;
      #ok("Tier: " # oldTier # " → " # newTier)
    } catch (_) {
      #err("Oracle fetch failed")
    }
  };

  public shared(msg) func setBtcPrice(priceUsdCents: Nat) : async Result.Result<(), Text> {
    // Called by a trusted oracle canister or manually by owner for testing
    if (msg.caller != owner and msg.caller != marketplaceId)
      return #err("Unauthorized");
    evo_lastBtcPrice := priceUsdCents;
    evo_tier         := _toCents(priceUsdCents);
    evo_lastChecked  := Time.now();
    #ok()
  };

  // Parse "rate_float":NNNN.NN from CoinDesk JSON and convert to integer cents.
  private func _parseRateFloat(json: Text) : Nat {
    let key = "\"rate_float\":"; // 14 chars
    // Find the key, then read digits + one optional decimal part
    let chars = Text.toArray(json);
    let keyChars = Text.toArray(key);
    let kLen = keyChars.size();
    let total = chars.size();
    var i = 0;
    label search while (i + kLen <= total) {
      var match = true;
      var k = 0;
      while (k < kLen) {
        if (chars[i + k] != keyChars[k]) { match := false };
        k += 1;
      };
      if (match) {
        // Found key — read the number starting at i+kLen
        var pos = i + kLen;
        // skip optional whitespace
        while (pos < total and (chars[pos] == ' ' or chars[pos] == '\t')) { pos += 1 };
        var intPart : Nat = 0;
        var fracPart : Nat = 0;
        var fracDiv  : Nat = 1;
        var inFrac = false;
        label numLoop while (pos < total) {
          let c = chars[pos];
          if (c == '.') {
            inFrac := true;
          } else if (c >= '0' and c <= '9') {
            let d = Nat32.toNat(Char.toNat32(c) - 48);
            if (inFrac) {
              if (fracDiv < 100) { // keep only 2 decimal places
                fracPart := fracPart * 10 + d;
                fracDiv  := fracDiv  * 10;
              };
            } else {
              intPart := intPart * 10 + d;
            };
          } else {
            break numLoop;
          };
          pos += 1;
        };
        // Normalise fracPart to exactly 2 decimal places → cents
        while (fracDiv < 100) { fracPart := fracPart * 10; fracDiv := fracDiv * 10 };
        return intPart * 100 + fracPart;
      };
      i += 1;
    };
    0 // key not found — return 0 (will stay at current tier)
  };

  private func _toCents(priceUsdCents: Nat) : Text {
    // Price thresholds in USD cents
    if      (priceUsdCents >= 100_000_00) "Legendary"  // $1M+
    else if (priceUsdCents >= 50_000_00)  "Diamond"    // $500k+
    else if (priceUsdCents >= 10_000_00)  "Gold"       // $100k+
    else if (priceUsdCents >= 5_000_00)   "Silver"     // $50k+
    else                                  "Bronze"
  };

  private func _evolveMeta() : NftMetadata {
    let img = switch evo_tier {
      case "Legendary" "/images/cc-mascots/bull2.jpg";
      case "Diamond"   "/images/cc-mascots/bull1.jpg";
      case "Gold"      "/images/cc-mascots/bear1.jpg";
      case "Silver"    "/images/cc-mascots/bear2.jpg";
      case _           "/images/cc-mascots/bear3.jpg";
    };
    {
      name         = "CC Evolve #" # Nat.toText(tokenId) # " [" # evo_tier # "]";
      description  = "An NFT that evolves its appearance as Bitcoin price climbs.";
      image        = img;
      attributes   = [
        { key = "Tier";         value = evo_tier                          },
        { key = "BTCPriceUSD";  value = Nat.toText(evo_lastBtcPrice / 100) },
        { key = "LastChecked";  value = Int.toText(evo_lastChecked / 1_000_000_000) },
      ];
      templateKind = "Evolve";
      version      = metaVersion;
    }
  };

  // ──────────────────────────────────────────────────────
  //  QUERY HELPERS
  // ──────────────────────────────────────────────────────

  public query func getOwner()        : async Principal  { owner        };
  public query func getCreator()      : async Principal  { creator      };
  public query func getTemplateKind() : async Text       { templateKind };
  public query func getTokenId()      : async Nat        { tokenId      };
  public query func getRoyaltyBps()   : async Nat        { royaltyBps   };
  public query func getVersion()      : async Nat        { metaVersion  };

  public query func getGameState() : async GameState {
    {
      phase     = if (game_phase == "InGame") #InGame
                  else if (game_phase == "Completed") #Completed
                  else #Idle;
      score     = game_score;
      moves     = game_moves;
      boardHash = game_boardHash;
    }
  };

  // ──────────────────────────────────────────────────────
  //  ADMIN
  // ──────────────────────────────────────────────────────

  public shared(msg) func setRoyaltyBps(bps: Nat) : async Result.Result<(), Text> {
    if (msg.caller != owner) return #err("Unauthorized");
    if (bps > 1500)          return #err("Max 15%");
    royaltyBps := bps;
    #ok()
  };

  public shared(msg) func setOracleUrl(url: Text) : async Result.Result<(), Text> {
    if (msg.caller != owner)    return #err("Unauthorized");
    if (not _isHttpsUrl(url))   return #err("HTTPS only");
    evo_oracleUrl := url;
    #ok()
  };

  public shared(msg) func setCacheTtl(seconds: Nat) : async Result.Result<(), Text> {
    if (msg.caller != owner)  return #err("Unauthorized");
    if (seconds < 60)         return #err("Minimum TTL is 60 seconds");
    dyn_cacheTtlSec := seconds;
    #ok()
  };

  // ──────────────────────────────────────────────────────
  //  PRIVATE UTILITIES
  // ──────────────────────────────────────────────────────

  private func _isHttpsUrl(url: Text) : Bool {
    Text.startsWith(url, #text "https://")
  };

  private func _blobToText(b: Blob) : Text {
    switch (Text.decodeUtf8(b)) {
      case (?t) t;
      case null "[binary data]";
    }
  };

  // ──────────────────────────────────────────────────────
  //  UPGRADE HOOKS
  // ──────────────────────────────────────────────────────

  system func preupgrade() {
    rev_holder_entries := Iter.toArray(rev_holders.entries());
  };

  system func postupgrade() {
    rev_holders := HashMap.fromIter<Principal, Nat>(
      rev_holder_entries.vals(), 10, Principal.equal, Principal.hash
    );
    rev_holder_entries := [];
  };
}
