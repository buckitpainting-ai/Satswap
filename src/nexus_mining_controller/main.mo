import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Timer "mo:base/Timer";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Buffer "mo:base/Buffer";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Nat32 "mo:base/Nat32";
import Nat64 "mo:base/Nat64";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Blob "mo:base/Blob";
import Random "mo:base/Random";
import Option "mo:base/Option";
import Error "mo:base/Error";
import Cycles "mo:base/ExperimentalCycles";

/**
 * NexusAI Mining Controller Canister (MCC) — Production
 *
 * Central authority of the NexusAI mining network:
 * - Verifies ICP payment (10 ICP) for miner canister purchase
 * - Creates miner canisters via IC Management Canister
 * - Issues mining challenges (PoW puzzles)
 * - Verifies proof-of-work solutions
 * - Mints NEXUS rewards via authorized call to NEXUS AI Ledger
 * - Tracks global difficulty, block height, and miner registry
 * - Enforces max 10 miners per Internet Identity user
 *
 * Fee split: 10 ICP total
 *   - 1.5 ICP → cycles for the new miner canister (~15T cycles)
 *   - 8.5 ICP → ecosystem treasury
 *
 * Reward: 50 NEXUS base, halving every 210,000 blocks (21M total supply)
 */
persistent actor NexusMiningController {

  // ===================== TYPES =====================

  public type MinerStatus = { #Active; #Inactive; #Suspended };

  public type MiningTier = { #Low; #Medium; #High };

  public type MinerRegistration = {
    minerCanisterId : Principal;
    ownerPrincipal  : Principal;
    registeredAt    : Int;
    status          : MinerStatus;
    totalRewards    : Nat;
    blocksFound     : Nat;
    currentStake    : Nat;
    miningTier      : MiningTier;
  };

  public type MiningChallenge = {
    challengeId  : Text;
    previousHash : Text;
    seed         : Blob;
    difficulty   : Nat;
    blockHeight  : Nat;
    issuedAt     : Nat64;
    expiresAt    : Nat64;
  };

  public type ProofOfWork = {
    challengeId   : Text;
    nonce         : Nat;
    hash          : Text;
    minerCanister : Principal;
    computeTimeMs : Nat;
  };

  public type BlockReward = {
    blockHeight    : Nat;
    reward         : Nat;
    minerCanister  : Principal;
    minerPrincipal : Principal;
    difficulty     : Nat;
    timestamp      : Int;
  };

  public type NetworkStats = {
    totalMiners              : Nat;
    activeMiners             : Nat;
    totalBlocks              : Nat;
    currentDifficulty        : Nat;
    averageBlockTime         : Float;
    totalNexusMinted         : Nat;
    currentBlockReward       : Nat;
    halvingCountdown         : Nat;
    networkHashRate          : Nat;
    nextDifficultyAdjustment : Nat;
    maxSupply                : Nat;
    minerCreationCostICP     : Nat;
    maxMinersPerUser         : Nat;
  };

  public type PurchaseResult = {
    minerCanisterId : Principal;
    cyclesAllocated : Nat;
    paymentTxId     : Nat;
  };

  public type TopUpResult = {
    minerCanisterId : Principal;
    icpReceived     : Nat;
    treasuryFee     : Nat;
    cyclePortion    : Nat;
    cyclesDeposited : Nat;
  };

  // CMC (Cycles Minting Canister) types
  public type NotifyError = {
    #Refunded         : { reason : Text; block_index : ?Nat64 };
    #InvalidTransaction : Text;
    #TransactionTooOld : Nat64;
    #Processing;
    #Other            : { error_code : Nat64; error_message : Text };
  };
  public type NotifyTopUpResult = { #Ok : Nat; #Err : NotifyError };

  // CMC ICP/XDR conversion rate types
  public type IcpXdrConversionRate = {
    xdr_permyriad_per_icp : Nat64;
    timestamp_seconds     : Nat64;
  };
  public type IcpXdrConversionRateResponse = {
    data      : IcpXdrConversionRate;
    hash_tree : Blob;
  };

  // Live purchase quote
  public type PurchaseQuote = {
    icpE8s        : Nat;
    tier          : Text;
    usdApprox     : Text;
    foundersSlots : Nat;
    xdrPermyriad  : Nat64;
  };

  // Support ticket
  public type TicketStatus = { #Open; #Resolved };
  public type SupportTicket = {
    id            : Text;
    owner         : Principal;
    subject       : Text;
    body          : Text;
    submittedAt   : Int;
    status        : TicketStatus;
    adminResponse : ?Text;
    respondedAt   : ?Int;
  };

  // ICP Ledger ICRC-1 types
  public type Account = { owner : Principal; subaccount : ?Blob };
  public type TransferArgs = {
    from_subaccount : ?Blob;
    to              : Account;
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };
  public type TransferResult = { #Ok : Nat; #Err : TransferError };
  public type TransferError = {
    #BadFee             : { expected_fee : Nat };
    #BadBurn            : { min_burn_amount : Nat };
    #InsufficientFunds  : { balance : Nat };
    #TooOld;
    #CreatedInFuture    : { ledger_time : Nat64 };
    #Duplicate          : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError       : { error_code : Nat; message : Text };
  };

  // NEXUS AI Ledger mint type
  public type NexusAccount = { owner : Principal; subaccount : ?Blob };

  // IC Management Canister types
  public type CanisterId = { canister_id : Principal };
  public type CreateCanisterSettings = {
    controllers        : ?[Principal];
    compute_allocation : ?Nat;
    memory_allocation  : ?Nat;
    freezing_threshold : ?Nat;
  };
  public type CreateCanisterArgs = { settings : ?CreateCanisterSettings };
  public type InstallCodeMode = { #install; #reinstall; #upgrade };
  public type InstallCodeArgs = {
    mode        : InstallCodeMode;
    canister_id : Principal;
    wasm_module : Blob;
    arg         : Blob;
  };
  public type UpdateSettingsArgs = {
    canister_id : Principal;
    settings    : CreateCanisterSettings;
  };

  // ===================== CONFIGURATION =====================

  // Canister principals
  transient let NEXUS_LEDGER : Principal = Principal.fromText("rpask-5qaaa-aaaan-q4h2q-cai");
  transient let ICP_LEDGER   : Principal = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
  transient let TREASURY     : Principal = Principal.fromText("mauj5-iiaaa-aaaan-q4rja-cai");
  transient let OWNER        : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  // Mining parameters
  transient let BASE_BLOCK_REWARD            : Nat     = 50_000_000;         // 50 NEXUS (6 decimals)
  transient let HALVING_INTERVAL             : Nat     = 210_000;
  transient let MAX_SUPPLY                   : Nat     = 21_000_000_000_000; // 21M NEXUS (6 decimals)
  transient let TARGET_BLOCK_TIME            : Float   = 10.0;               // seconds
  transient let DIFFICULTY_ADJUSTMENT_INTERVAL : Nat   = 100;
  transient let CHALLENGE_EXPIRY_NS          : Nat64   = 120_000_000_000;    // 120s
  transient let MAX_MINERS_GLOBAL            : Nat     = 100_000;
  transient let MAX_MINERS_PER_USER          : Nat     = 10;
  transient let STARTING_DIFFICULTY          : Nat     = 4;

  // ICP ledger fee
  transient let ICP_FEE_E8S : Nat = 10_000; // 0.0001 ICP

  // USD-pegged pricing tiers (amounts in XDR — 1T cycles = 1 XDR by CMC definition)
  // Early-bird (miners 0–2): legacy 2 ICP flat — 3 slots exhausted
  // Founders   (miners 3–24): ~$35 = 26 XDR  (22 slots)
  // Standard   (miners 25+):  ~$50 = 38 XDR
  transient let FOUNDERS_THRESHOLD : Nat   = 25;
  transient let FOUNDERS_XDR       : Nat64 = 26;   // ~$35 at $1.33/XDR
  transient let STANDARD_XDR       : Nat64 = 38;   // ~$50 at $1.33/XDR
  transient let CYCLES_XDR         : Nat64 = 14;   // 14 XDR → ~14T starting cycles

  // Cycles allocated to each new miner canister (14T ≈ 2.5 days at Medium tier)
  transient let INITIAL_MINER_CYCLES : Nat = 14_000_000_000_000;

  // Top-up fee: 5% (500 basis points)
  transient let TOPUP_FEE_BPS : Nat = 500;
  // Estimated cycles per e8s (10T cycles / 1 ICP = 100 cycles per e8s)
  transient let CYCLES_PER_ICP_E8S : Nat = 100_000;

  // ===================== ACTOR INTERFACES =====================

  let icpLedger : actor {
    icrc1_balance_of : (Account) -> async Nat;
    icrc1_transfer   : (TransferArgs) -> async TransferResult;
  } = actor ("ryjl3-tyaaa-aaaaa-aaaba-cai");

  let nexusLedger : actor {
    mint             : (NexusAccount, Nat, ?Blob) -> async Result.Result<Nat, Text>;
    icrc1_balance_of : (NexusAccount) -> async Nat;
  } = actor ("rpask-5qaaa-aaaan-q4h2q-cai");

  let treasuryActor : actor {
    registerDeposit : (Principal, Nat, Text) -> async Result.Result<(), Text>;
  } = actor ("mauj5-iiaaa-aaaan-q4rja-cai");

  let ic : actor {
    create_canister : (CreateCanisterArgs) -> async CanisterId;
    install_code    : (InstallCodeArgs) -> async ();
    deposit_cycles  : (CanisterId) -> async ();
  } = actor ("aaaaa-aa");

  // Separate reference for update_settings (adding this as a new binding avoids changing ic's stable type)
  let icManagement : actor {
    update_settings : (UpdateSettingsArgs) -> async ();
  } = actor ("aaaaa-aa");

  // Retained as a stable variable to satisfy upgrade compatibility with the previously
  // deployed version which had `cmc` as a stable let-binding. Do not remove until the
  // next upgrade after this one (once the old stable slot is cleanly discarded).
  stable var cmc : actor {
    notify_top_up : shared { block_index : Nat64; canister_id : Principal } -> async NotifyTopUpResult;
  } = actor ("rkp4c-7iaaa-aaaaa-aaaca-cai");

  // Full CMC interface used for actual calls (includes get_icp_xdr_conversion_rate).
  private func cmcActor() : actor {
    notify_top_up               : ({ canister_id : Principal; block_index : Nat64 }) -> async NotifyTopUpResult;
    get_icp_xdr_conversion_rate : () -> async IcpXdrConversionRateResponse;
  } { actor ("rkp4c-7iaaa-aaaaa-aaaca-cai") };

  // ===================== STATE =====================

  stable var blockHeight            : Nat   = 0;
  stable var currentDifficulty      : Nat   = STARTING_DIFFICULTY;
  stable var totalNexusMinted       : Nat   = 0;
  stable var totalMinersRegistered  : Nat   = 0;
  stable var lastBlockTimestamp     : Int   = 0;
  stable var blockTimeAccumulator   : Float = 0.0;
  stable var previousBlockHash      : Text  = "0000000000000000000000000000000000000000000000000000000000000000";
  // Cached ICP/XDR rate from CMC (permyriad). Default ~3 XDR/ICP ($4 ICP price).
  // Updated by refreshXdrRate() and on each purchaseMiner call.
  stable var cachedXdrRate          : Nat64 = 30_000;

  // Miner Wasm module blob (uploaded by admin, installed on new canisters)
  stable var minerWasmModule : Blob = "";

  // Stable arrays for upgrade persistence
  stable var minerEntries          : [(Principal, MinerRegistration)] = [];
  stable var ownerMinerEntries     : [(Principal, [Principal])]       = [];
  stable var challengeEntries      : [(Text, MiningChallenge)]        = [];
  stable var blockEntries          : [(Nat, BlockReward)]             = [];
  stable var pendingPaymentEntries : [(Text, PendingPayment)]         = [];
  stable var processedBlockEntries : [(Nat, Bool)]                    = [];

  // Support ticket state
  stable var ticketCounter     : Nat                     = 0;
  stable var ticketEntries     : [(Text, SupportTicket)] = [];
  stable var lastTicketEntries : [(Principal, Int)]      = [];

  type PendingPayment = {
    buyer     : Principal;
    amount    : Nat;
    timestamp : Int;
    status    : { #Pending; #Verified; #Failed : Text };
  };

  // Transient working maps
  transient var miners           = HashMap.HashMap<Principal, MinerRegistration>(1000, Principal.equal, Principal.hash);

  // Miner canister interface for post-install init
  type MinerActor = actor {
    init : (Principal, Principal) -> async Result.Result<(), Text>;
  };
  transient var ownerMiners      = HashMap.HashMap<Principal, [Principal]>(1000, Principal.equal, Principal.hash);
  transient var activeChallenges = HashMap.HashMap<Text, MiningChallenge>(1000, Text.equal, Text.hash);
  transient var recentBlocks     = HashMap.HashMap<Nat, BlockReward>(200, Nat.equal, func(n : Nat) : Nat32 = Nat32.fromNat(n % (2 ** 32)));
  transient var pendingPayments  = HashMap.HashMap<Text, PendingPayment>(100, Text.equal, Text.hash);
  transient var processedBlocks  = HashMap.HashMap<Nat, Bool>(100, Nat.equal, func(n : Nat) : Nat32 = Nat32.fromNat(n % (2 ** 32)));
  transient var tickets        = HashMap.HashMap<Text, SupportTicket>(100, Text.equal, Text.hash);
  transient var lastTicketTime = HashMap.HashMap<Principal, Int>(100, Principal.equal, Principal.hash);

  // ===================== MINER PURCHASE (ICP PAYMENT) =====================

  /**
   * Purchase a new miner canister.
   *
   * Flow:
   *   1. User does icrc1_transfer of 10 ICP to this canister's principal.
   *   2. User calls purchaseMiner(blockIndex) with the resulting tx block index.
   *   3. MCC verifies payment via balance check + replay protection,
   *      forwards 8.5 ICP → treasury, converts 1.5 ICP → cycles via CMC,
   *      creates a new canister, installs the miner Wasm, and registers the miner.
   */
  public shared (msg) func purchaseMiner(icpTxBlockIndex : Nat) : async Result.Result<PurchaseResult, Text> {
    let caller = msg.caller;

    if (Principal.isAnonymous(caller)) {
      return #err("Anonymous callers cannot purchase miners");
    };

    // Replay protection — each block index can only be used once
    switch (processedBlocks.get(icpTxBlockIndex)) {
      case (?_) { return #err("Block index " # Nat.toText(icpTxBlockIndex) # " already processed") };
      case null {};
    };

    // Enforce per-user miner limit
    let existingMiners = Option.get(ownerMiners.get(caller), []);
    if (existingMiners.size() >= MAX_MINERS_PER_USER) {
      return #err("Maximum miner limit reached (" # Nat.toText(MAX_MINERS_PER_USER) # " miners per user)");
    };

    // Enforce global cap
    if (totalMinersRegistered >= MAX_MINERS_GLOBAL) {
      return #err("Maximum network miner limit reached");
    };

    // Fetch live ICP/XDR rate from CMC for USD-pegged pricing
    let selfPrincipal = Principal.fromActor(NexusMiningController);
    let xdrRate : Nat64 = try {
      let rateResp = await cmcActor().get_icp_xdr_conversion_rate();
      rateResp.data.xdr_permyriad_per_icp
    } catch (_) {
      30_000 // fallback: ~3.0 XDR/ICP (conservative)
    };
    cachedXdrRate := xdrRate; // warm the cache so getPurchaseQuote() stays fresh

    // Determine tier: Founders (~$35) for miners 3–24; Standard (~$50) for 25+
    let tierXdr : Nat64     = if (totalMinersRegistered < FOUNDERS_THRESHOLD) FOUNDERS_XDR else STANDARD_XDR;
    let requiredCost : Nat  = Nat64.toNat(tierXdr    * 1_000_000_000_000 / xdrRate);
    let cyclesPortion : Nat = Nat64.toNat(CYCLES_XDR * 1_000_000_000_000 / xdrRate);
    let treasuryPortion : Nat = if (requiredCost > cyclesPortion + 2 * ICP_FEE_E8S) {
      requiredCost - cyclesPortion - 2 * ICP_FEE_E8S
    } else { 0 };

    // Verify MCC received payment — allow ±2% tolerance for rate drift between transfer and canister call
    let mccBalance = await icpLedger.icrc1_balance_of({
      owner = selfPrincipal; subaccount = null;
    });
    let minRequired : Nat = requiredCost * 98 / 100;
    if (mccBalance + ICP_FEE_E8S < minRequired) {
      return #err("ICP payment not received or insufficient. Call getPurchaseQuote for the current exact amount, transfer that ICP to MCC, then call purchaseMiner.");
    };

    // Ensure MCC has enough cycles for inter-canister overhead.
    // The CMC top-up below replenishes ~14T used for the new miner, so only 2T overhead needed.
    if (Cycles.balance() < 2_000_000_000_000) {
      return #err("Miner network is temporarily at capacity. Your ICP has not been spent. Please try again in a few minutes or contact support.");
    };

    // Mark block as processed (prevents replay)
    processedBlocks.put(icpTxBlockIndex, true);

    // Forward treasury portion to ecosystem treasury
    let treasuryXfer = await icpLedger.icrc1_transfer({
      from_subaccount = null;
      to              = { owner = TREASURY; subaccount = null };
      amount          = treasuryPortion;
      fee             = ?ICP_FEE_E8S;
      memo            = ?Text.encodeUtf8("NexusAI miner purchase – treasury");
      created_at_time = null;
    });
    switch (treasuryXfer) {
      case (#Err(e)) { return #err("Treasury transfer failed: " # debug_show(e)) };
      case (#Ok(_))  {};
    };

    // Notify treasury of deposit (non-critical)
    try {
      ignore await treasuryActor.registerDeposit(
        ICP_LEDGER, treasuryPortion,
        "NexusAI Miner Purchase by " # Principal.toText(caller)
      );
    } catch (_) {};

    // Convert cycles portion ICP → cycles via CMC to replenish MCC cycle balance
    try {
      let cmcXfer = await icpLedger.icrc1_transfer({
        from_subaccount = null;
        to              = { owner = Principal.fromText("rkp4c-7iaaa-aaaaa-aaaca-cai"); subaccount = ?principalToSubaccount(selfPrincipal) };
        amount          = cyclesPortion - ICP_FEE_E8S;
        fee             = ?ICP_FEE_E8S;
        memo            = ?Text.encodeUtf8("MCC cycle replenishment");
        created_at_time = null;
      });
      switch (cmcXfer) {
        case (#Ok(idx)) {
          ignore await cmcActor().notify_top_up({
            block_index = Nat64.fromNat(idx);
            canister_id = selfPrincipal;
          });
        };
        case (#Err(_)) {};
      };
    } catch (_) {};

    // Create miner canister with 14T starting cycles
    let initialCycles = INITIAL_MINER_CYCLES;
    let canisterResult = try {
      Cycles.add<system>(initialCycles);
      let { canister_id } = await ic.create_canister({
        settings = ?{
          controllers        = ?[selfPrincipal, caller, OWNER];
          compute_allocation = null;
          memory_allocation  = null;
          freezing_threshold = null;
        };
      });
      #ok(canister_id)
    } catch (e) {
      #err("Canister creation failed: " # Error.message(e))
    };

    let newCanisterId = switch (canisterResult) {
      case (#err(e)) { return #err(e) };
      case (#ok(id)) { id };
    };

    // Install miner Wasm if uploaded
    if (minerWasmModule.size() > 0) {
      try {
        await ic.install_code({
          mode        = #install;
          canister_id = newCanisterId;
          wasm_module = minerWasmModule;
          arg         = "";
        });
        // Initialize miner with owner + controller
        let minerActor : MinerActor = actor (Principal.toText(newCanisterId));
        ignore await minerActor.init(caller, selfPrincipal);
      } catch (_) {};
    };

    // Register miner
    let registration : MinerRegistration = {
      minerCanisterId = newCanisterId;
      ownerPrincipal  = caller;
      registeredAt    = Time.now();
      status          = #Active;
      totalRewards    = 0;
      blocksFound     = 0;
      currentStake    = 0;
      miningTier      = #Medium;
    };

    miners.put(newCanisterId, registration);
    ownerMiners.put(caller, Array.append(existingMiners, [newCanisterId]));
    totalMinersRegistered += 1;

    #ok({
      minerCanisterId = newCanisterId;
      cyclesAllocated = initialCycles;
      paymentTxId     = icpTxBlockIndex;
    })
  };

  /// Returns the live USD-pegged purchase price for a new miner canister.
  /// Calls CMC for the current ICP/XDR rate. Use this before transferring ICP.
  /// Instant query — returns the current purchase quote using the cached XDR rate.
  /// Call refreshXdrRate() first if you need a guaranteed fresh rate.
  public query func getPurchaseQuote() : async Result.Result<PurchaseQuote, Text> {
    let xdrRate = cachedXdrRate;
    if (xdrRate == 0) { return #err("XDR rate not yet cached. Call refreshXdrRate() first.") };
    let isFounders = totalMinersRegistered < FOUNDERS_THRESHOLD;
    let tierXdr    = if (isFounders) FOUNDERS_XDR else STANDARD_XDR;
    let icpE8s     = Nat64.toNat(tierXdr * 1_000_000_000_000 / xdrRate);
    #ok({
      icpE8s        = icpE8s;
      tier          = if (isFounders) "founders" else "standard";
      usdApprox     = if (isFounders) "~$35" else "~$50";
      foundersSlots = if (isFounders) FOUNDERS_THRESHOLD - totalMinersRegistered else 0;
      xdrPermyriad  = xdrRate;
    })
  };

  /// Update call — fetches live XDR/ICP rate from CMC and caches it.
  /// Call this once after deploy and periodically from the frontend to keep the quote fresh.
  public func refreshXdrRate() : async Result.Result<Nat64, Text> {
    try {
      let rateResp = await cmcActor().get_icp_xdr_conversion_rate();
      cachedXdrRate := rateResp.data.xdr_permyriad_per_icp;
      #ok(cachedXdrRate)
    } catch (e) {
      #err("CMC rate fetch failed: " # Error.message(e))
    }
  };

  // ===================== CYCLE TOP-UP (WITH 2% FEE) =====================

  /**
   * Top up a miner canister with cycles.
   *
   * Flow:
   *   1. User transfers ICP to this canister (MCC).
   *   2. User calls topUpMiner(blockIndex, minerCanisterId, expectedAmount).
   *   3. MCC deducts 5% fee → treasury, converts remaining 95% → cycles via CMC.
   *   4. CMC deposits cycles into the target miner canister.
   *
   * @param icpTxBlockIndex — ICP ledger block index of the transfer.
   * @param minerCanisterId — Target miner canister to receive cycles.
   * @param expectedAmount  — ICP amount (e8s) the user transferred (scoped to this top-up).
   */
  public shared (msg) func topUpMiner(icpTxBlockIndex : Nat, minerCanisterId : Principal, expectedAmount : Nat) : async Result.Result<TopUpResult, Text> {
    let caller = msg.caller;

    if (Principal.isAnonymous(caller)) {
      return #err("Anonymous callers cannot top up miners");
    };

    // Replay protection
    switch (processedBlocks.get(icpTxBlockIndex)) {
      case (?_) { return #err("Block index " # Nat.toText(icpTxBlockIndex) # " already processed") };
      case null {};
    };

    // Verify caller owns this miner
    switch (miners.get(minerCanisterId)) {
      case null { return #err("Miner canister not registered") };
      case (?miner) {
        if (miner.ownerPrincipal != caller) {
          return #err("You do not own this miner");
        };
      };
    };

    // Verify MCC has at least the expected amount
    let selfPrincipal = Principal.fromActor(NexusMiningController);
    let mccBalance = await icpLedger.icrc1_balance_of({
      owner = selfPrincipal; subaccount = null;
    });

    if (mccBalance < expectedAmount) {
      return #err("ICP payment not received. Transfer ICP to MCC first, then call topUpMiner.");
    };

    // Mark block as processed
    processedBlocks.put(icpTxBlockIndex, true);

    // Calculate fee split: 2% to treasury, 98% to cycles (scoped to expectedAmount)
    let totalDeposit = expectedAmount;
    let treasuryFee  = totalDeposit * TOPUP_FEE_BPS / 10_000;
    let cyclePortion = totalDeposit - treasuryFee;

    // Transfer 2% fee to treasury
    if (treasuryFee > ICP_FEE_E8S) {
      let feeXfer = await icpLedger.icrc1_transfer({
        from_subaccount = null;
        to              = { owner = TREASURY; subaccount = null };
        amount          = treasuryFee - ICP_FEE_E8S;  // minus ledger fee
        fee             = ?ICP_FEE_E8S;
        memo            = ?Text.encodeUtf8("NexusAI top-up fee");
        created_at_time = null;
      });
      switch (feeXfer) {
        case (#Err(e)) { return #err("Treasury fee transfer failed: " # debug_show(e)) };
        case (#Ok(_))  {};
      };

      // Notify treasury (non-critical)
      try {
        ignore await treasuryActor.registerDeposit(
          ICP_LEDGER, treasuryFee - ICP_FEE_E8S,
          "NexusAI top-up fee from " # Principal.toText(caller)
        );
      } catch (_) {};
    };

    // Convert remaining 98% ICP → cycles via CMC and deposit to miner canister
    let cyclePortionForCmc = if (cyclePortion > ICP_FEE_E8S) { cyclePortion - ICP_FEE_E8S } else { 0 };
    if (cyclePortionForCmc == 0) {
      return #err("Top-up amount too small after fees");
    };

    let cmcXfer = await icpLedger.icrc1_transfer({
      from_subaccount = null;
      to              = { owner = Principal.fromText("rkp4c-7iaaa-aaaaa-aaaca-cai"); subaccount = ?principalToSubaccount(minerCanisterId) };
      amount          = cyclePortionForCmc;
      fee             = ?ICP_FEE_E8S;
      memo            = ?Text.encodeUtf8("NexusAI cycles via CMC");
      created_at_time = null;
    });

    let cmcBlockIdx = switch (cmcXfer) {
      case (#Err(e)) { return #err("CMC ICP transfer failed: " # debug_show(e)) };
      case (#Ok(idx)) { idx };
    };

    let cyclesDeposited = switch (await cmcActor().notify_top_up({ block_index = Nat64.fromNat(cmcBlockIdx); canister_id = minerCanisterId })) {
      case (#Err(e)) { return #err("CMC notify_top_up failed: " # debug_show(e)) };
      case (#Ok(c))  { c };
    };

    #ok({
      minerCanisterId = minerCanisterId;
      icpReceived     = totalDeposit;
      treasuryFee     = treasuryFee;
      cyclePortion    = cyclePortion;
      cyclesDeposited = cyclesDeposited;
    })
  };

  // ===================== MINER REGISTRY =====================

  /**
   * Manually register an existing miner canister (admin / migration).
   */
  public shared (msg) func registerMiner(minerCanisterId : Principal) : async Result.Result<MinerRegistration, Text> {
    let caller = msg.caller;
    if (Principal.isAnonymous(caller)) { return #err("Anonymous callers cannot register miners") };
    if (totalMinersRegistered >= MAX_MINERS_GLOBAL) { return #err("Maximum miner limit reached") };

    let existingMiners = Option.get(ownerMiners.get(caller), []);
    if (existingMiners.size() >= MAX_MINERS_PER_USER) {
      return #err("Maximum miner limit per user reached (" # Nat.toText(MAX_MINERS_PER_USER) # ")");
    };

    switch (miners.get(minerCanisterId)) {
      case (?_)  { return #err("Miner canister already registered") };
      case null {};
    };

    let registration : MinerRegistration = {
      minerCanisterId = minerCanisterId;
      ownerPrincipal  = caller;
      registeredAt    = Time.now();
      status          = #Active;
      totalRewards    = 0;
      blocksFound     = 0;
      currentStake    = 0;
      miningTier      = #Medium;
    };

    miners.put(minerCanisterId, registration);
    ownerMiners.put(caller, Array.append(existingMiners, [minerCanisterId]));
    totalMinersRegistered += 1;

    #ok(registration)
  };

  public query func getMinersByOwner(owner : Principal) : async [MinerRegistration] {
    let minerIds = Option.get(ownerMiners.get(owner), []);
    Array.mapFilter<Principal, MinerRegistration>(minerIds, func (id : Principal) : ?MinerRegistration {
      miners.get(id)
    })
  };

  public query func getMinerInfo(minerCanisterId : Principal) : async ?MinerRegistration {
    miners.get(minerCanisterId)
  };

  public query func getMinerCount(owner : Principal) : async Nat {
    Option.get(ownerMiners.get(owner), []).size()
  };

  // ===================== MINING CHALLENGES =====================

  public shared (msg) func requestChallenge(minerCanisterId : Principal) : async Result.Result<MiningChallenge, Text> {
    let caller = msg.caller;

    switch (miners.get(minerCanisterId)) {
      case null { return #err("Miner not registered") };
      case (?miner) {
        if (miner.ownerPrincipal != caller) { return #err("You do not own this miner") };
        if (miner.status != #Active)       { return #err("Miner is not active") };
      };
    };

    let now  = Nat64.fromNat(Int.abs(Time.now()));
    let seed = await Random.blob();

    let challengeId = "ch_" # Nat.toText(blockHeight + 1) # "_" # Nat64.toText(now);

    let challenge : MiningChallenge = {
      challengeId  = challengeId;
      previousHash = previousBlockHash;
      seed         = seed;
      difficulty   = currentDifficulty;
      blockHeight  = blockHeight + 1;
      issuedAt     = now;
      expiresAt    = now + CHALLENGE_EXPIRY_NS;
    };

    activeChallenges.put(challengeId, challenge);
    #ok(challenge)
  };

  /**
   * Submit a proof-of-work solution.
   * On-chain check: hash prefix has `difficulty` hex zeros, length = 64.
   * On valid proof: mints NEXUS reward to the miner canister.
   */
  public shared (msg) func submitProof(proof : ProofOfWork) : async Result.Result<?BlockReward, Text> {
    let caller = msg.caller;

    // Check supply cap
    let reward = calculateCurrentReward();
    if (totalNexusMinted + reward > MAX_SUPPLY) {
      return #err("Maximum NEXUS supply reached. Mining has ended.");
    };

    switch (activeChallenges.get(proof.challengeId)) {
      case null { return #err("Challenge not found or expired") };
      case (?challenge) {
        let now = Nat64.fromNat(Int.abs(Time.now()));
        if (now > challenge.expiresAt) {
          activeChallenges.delete(proof.challengeId);
          return #err("Challenge expired");
        };

        // Verify difficulty prefix
        let prefix = textRepeat("0", challenge.difficulty);
        if (not Text.startsWith(proof.hash, #text prefix)) {
          return #err("Invalid proof — hash does not meet difficulty");
        };
        if (Text.size(proof.hash) != 64) {
          return #err("Invalid hash length — expected 64 hex characters");
        };

        // Verify miner ownership
        switch (miners.get(proof.minerCanister)) {
          case null { return #err("Miner canister not registered") };
          case (?miner) {
            if (miner.ownerPrincipal != caller) {
              return #err("Proof submitter does not own this miner");
            };

            let newBlockHeight = blockHeight + 1;

            let blockReward : BlockReward = {
              blockHeight    = newBlockHeight;
              reward         = reward;
              minerCanister  = proof.minerCanister;
              minerPrincipal = caller;
              difficulty     = challenge.difficulty;
              timestamp      = Time.now();
            };

            // Mint NEXUS tokens to the miner canister wallet
            let mintResult = try {
              await nexusLedger.mint(
                { owner = proof.minerCanister; subaccount = null },
                reward,
                ?Text.encodeUtf8("Mining reward block #" # Nat.toText(newBlockHeight))
              )
            } catch (e) {
              #err("Mint call failed: " # Error.message(e))
            };

            switch (mintResult) {
              case (#err(e)) { return #err("Failed to mint NEXUS reward: " # e) };
              case (#ok(_)) {
                // Update blockchain state
                blockHeight       := newBlockHeight;
                totalNexusMinted  += reward;
                previousBlockHash := proof.hash;
                recentBlocks.put(newBlockHeight, blockReward);

                // Update miner stats
                miners.put(proof.minerCanister, {
                  miner with
                  totalRewards = miner.totalRewards + reward;
                  blocksFound  = miner.blocksFound + 1;
                });

                // Track block times for difficulty adjustment
                if (lastBlockTimestamp > 0) {
                  let blockTime = Float.fromInt(Int.abs(Time.now() - lastBlockTimestamp)) / 1_000_000_000.0;
                  blockTimeAccumulator += blockTime;
                };
                lastBlockTimestamp := Time.now();

                // Adjust difficulty every N blocks
                if (newBlockHeight > 0 and newBlockHeight % DIFFICULTY_ADJUSTMENT_INTERVAL == 0) {
                  adjustDifficulty();
                };

                activeChallenges.delete(proof.challengeId);
                #ok(?blockReward)
              };
            };
          };
        };
      };
    };
  };

  // ===================== NETWORK STATS =====================

  public query func getNetworkStats() : async NetworkStats {
    {
      totalMiners              = totalMinersRegistered;
      activeMiners             = totalMinersRegistered;
      totalBlocks              = blockHeight;
      currentDifficulty        = currentDifficulty;
      averageBlockTime         = if (blockHeight > 0 and blockTimeAccumulator > 0.0) {
        blockTimeAccumulator / Float.fromInt(blockHeight)
      } else { TARGET_BLOCK_TIME };
      totalNexusMinted         = totalNexusMinted;
      currentBlockReward       = calculateCurrentReward();
      halvingCountdown         = HALVING_INTERVAL - (blockHeight % HALVING_INTERVAL);
      networkHashRate          = 0;
      nextDifficultyAdjustment = DIFFICULTY_ADJUSTMENT_INTERVAL - (blockHeight % DIFFICULTY_ADJUSTMENT_INTERVAL);
      maxSupply                = MAX_SUPPLY;
      minerCreationCostICP     = 0; // dynamic — call getPurchaseQuote() for live USD-pegged price
      maxMinersPerUser         = MAX_MINERS_PER_USER;
    }
  };

  public query func getRecentBlocks(limit : Nat) : async [BlockReward] {
    let blocks = Buffer.Buffer<BlockReward>(limit);
    var height = blockHeight;
    var count  = 0;
    while (count < limit and height > 0) {
      switch (recentBlocks.get(height)) {
        case (?block) { blocks.add(block); count += 1 };
        case null {};
      };
      height -= 1;
    };
    Buffer.toArray(blocks)
  };

  public func getMCCBalance() : async Nat {
    await icpLedger.icrc1_balance_of({
      owner = Principal.fromActor(NexusMiningController); subaccount = null;
    })
  };

  /**
   * Admin-only: transfer ICP out of MCC to any principal.
   * Used to honour fee splits for admin-created miners or to refund stuck funds.
   */
  public shared (msg) func adminTransferICP(
    to     : Principal,
    amount : Nat,
    memo   : Text
  ) : async Result.Result<Nat, Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    let xfer = await icpLedger.icrc1_transfer({
      from_subaccount = null;
      to              = { owner = to; subaccount = null };
      amount          = amount;
      fee             = ?ICP_FEE_E8S;
      memo            = ?Text.encodeUtf8(memo);
      created_at_time = null;
    });
    switch (xfer) {
      case (#Ok(idx)) { #ok(idx) };
      case (#Err(e))  { #err("Transfer failed: " # debug_show(e)) };
    }
  };

  public query func getMCCCycles() : async Nat {
    Cycles.balance()
  };

  // ===================== ADMIN =====================

  public shared (msg) func setMinerWasm(wasm : Blob) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    minerWasmModule := wasm;
    #ok(())
  };

  public query func getMCCPrincipal() : async Principal {
    Principal.fromActor(NexusMiningController)
  };

  public shared (msg) func suspendMiner(minerCanisterId : Principal) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    switch (miners.get(minerCanisterId)) {
      case null    { #err("Miner not found") };
      case (?miner) { miners.put(minerCanisterId, { miner with status = #Suspended }); #ok(()) };
    }
  };

  public shared (msg) func setDifficulty(newDifficulty : Nat) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    if (newDifficulty < 1 or newDifficulty > 32) { return #err("Difficulty must be 1-32") };
    currentDifficulty := newDifficulty;
    #ok(())
  };

  /**
   * Admin: Create a free miner canister for a recipient (no ICP payment).
   * Used for marketing giveaways, partnerships, and promotions.
   * Cycles are drawn from the MCC's own cycle balance.
   * Still enforces per-user and global miner limits.
   */
  public shared (msg) func adminCreateMiner(recipient : Principal) : async Result.Result<PurchaseResult, Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized — owner only") };
    if (Principal.isAnonymous(recipient)) { return #err("Cannot create miner for anonymous principal") };

    let existingMiners = Option.get(ownerMiners.get(recipient), []);
    if (existingMiners.size() >= MAX_MINERS_PER_USER) {
      return #err("Recipient already has max miners (" # Nat.toText(MAX_MINERS_PER_USER) # ")");
    };
    if (totalMinersRegistered >= MAX_MINERS_GLOBAL) {
      return #err("Maximum network miner limit reached");
    };

    // Create canister with 14T cycles from MCC balance
    let selfPrincipal = Principal.fromActor(NexusMiningController);
    let adminInitialCycles = INITIAL_MINER_CYCLES;
    let canisterResult = try {
      Cycles.add<system>(adminInitialCycles);
      let { canister_id } = await ic.create_canister({
        settings = ?{
          controllers        = ?[selfPrincipal, recipient, OWNER];
          compute_allocation = null;
          memory_allocation  = null;
          freezing_threshold = null;
        };
      });
      #ok(canister_id)
    } catch (e) {
      #err("Canister creation failed: " # Error.message(e))
    };

    let newCanisterId = switch (canisterResult) {
      case (#err(e)) { return #err(e) };
      case (#ok(id)) { id };
    };

    // Install miner Wasm if uploaded
    if (minerWasmModule.size() > 0) {
      try {
        await ic.install_code({
          mode        = #install;
          canister_id = newCanisterId;
          wasm_module = minerWasmModule;
          arg         = "";
        });
        // Initialize miner with recipient + controller
        let minerActor : MinerActor = actor (Principal.toText(newCanisterId));
        ignore await minerActor.init(recipient, selfPrincipal);
      } catch (_) {};
    };

    // Register miner under recipient
    let registration : MinerRegistration = {
      minerCanisterId = newCanisterId;
      ownerPrincipal  = recipient;
      registeredAt    = Time.now();
      status          = #Active;
      totalRewards    = 0;
      blocksFound     = 0;
      currentStake    = 0;
      miningTier      = #Medium;
    };

    miners.put(newCanisterId, registration);
    ownerMiners.put(recipient, Array.append(existingMiners, [newCanisterId]));
    totalMinersRegistered += 1;

    #ok({
      minerCanisterId = newCanisterId;
      cyclesAllocated = INITIAL_MINER_CYCLES;
      paymentTxId     = 0; // No payment — admin grant
    })
  };

  /// Add OWNER (builder_v2) as a controller of any child miner canister.
  /// Needed to recover miners created before OWNER was included in the controller list.
  public shared (msg) func adminAddController(canisterId : Principal) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized — owner only") };
    let selfPrincipal = Principal.fromActor(NexusMiningController);
    try {
      await icManagement.update_settings({
        canister_id = canisterId;
        settings = {
          controllers        = ?[selfPrincipal, OWNER];
          compute_allocation = null;
          memory_allocation  = null;
          freezing_threshold = null;
        };
      });
      #ok("Controller added to " # Principal.toText(canisterId))
    } catch (e) {
      #err("update_settings failed: " # Error.message(e))
    }
  };

  /// Install (or reinstall) the stored miner Wasm on any child miner canister.
  /// Use this to recover miners created before Wasm was uploaded, or after template upgrades.
  public shared (msg) func adminInstallWasm(canisterId : Principal, owner : Principal) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized — owner only") };
    if (minerWasmModule.size() == 0) { return #err("No Wasm uploaded — call uploadMinerWasm first") };
    let selfPrincipal = Principal.fromActor(NexusMiningController);
    try {
      await ic.install_code({
        mode        = #install;
        canister_id = canisterId;
        wasm_module = minerWasmModule;
        arg         = "";
      });
      let minerActor : MinerActor = actor (Principal.toText(canisterId));
      ignore await minerActor.init(owner, selfPrincipal);
      #ok("Wasm installed and miner initialised for " # Principal.toText(owner))
    } catch (e) {
      #err("Install failed: " # Error.message(e))
    }
  };

  // ===================== SUPPORT TICKETS =====================

  /// Submit a support ticket. Rate-limited to 1 per hour per principal.
  public shared (msg) func submitTicket(subject : Text, body : Text) : async Result.Result<Text, Text> {
    let caller = msg.caller;
    if (Principal.isAnonymous(caller)) {
      return #err("Must be authenticated to submit a support ticket");
    };
    if (Text.size(subject) == 0 or Text.size(subject) > 100) {
      return #err("Subject must be 1\u{2013}100 characters");
    };
    if (Text.size(body) == 0 or Text.size(body) > 1000) {
      return #err("Message must be 1\u{2013}1000 characters");
    };
    let now = Time.now();
    switch (lastTicketTime.get(caller)) {
      case (?last) {
        if (now - last < 3_600_000_000_000) {
          return #err("You can only open one ticket per hour. Please wait before submitting again.");
        };
      };
      case null {};
    };
    ticketCounter += 1;
    let ticketId = "TKT-" # Nat.toText(ticketCounter);
    let ticket : SupportTicket = {
      id            = ticketId;
      owner         = caller;
      subject       = subject;
      body          = body;
      submittedAt   = now;
      status        = #Open;
      adminResponse = null;
      respondedAt   = null;
    };
    tickets.put(ticketId, ticket);
    lastTicketTime.put(caller, now);
    #ok(ticketId)
  };

  /// Get the caller's own support tickets including any admin responses.
  public shared query (msg) func getMyTickets() : async [SupportTicket] {
    let caller = msg.caller;
    let buf = Buffer.Buffer<SupportTicket>(4);
    for ((_, ticket) in tickets.entries()) {
      if (ticket.owner == caller) { buf.add(ticket) };
    };
    Buffer.toArray(buf)
  };

  /// Admin: Get all tickets, optionally filtered by status.
  public shared (msg) func adminGetAllTickets(statusFilter : ?TicketStatus) : async Result.Result<[SupportTicket], Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    let buf = Buffer.Buffer<SupportTicket>(tickets.size());
    for ((_, ticket) in tickets.entries()) {
      switch (statusFilter) {
        case null         { buf.add(ticket) };
        case (?#Open)     { if (ticket.status == #Open)     { buf.add(ticket) } };
        case (?#Resolved) { if (ticket.status == #Resolved) { buf.add(ticket) } };
      };
    };
    #ok(Buffer.toArray(buf))
  };

  /// Admin: Respond to a ticket and mark it Resolved.
  public shared (msg) func adminRespondTicket(ticketId : Text, response : Text) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    switch (tickets.get(ticketId)) {
      case null { return #err("Ticket not found: " # ticketId) };
      case (?ticket) {
        let updated : SupportTicket = {
          id            = ticket.id;
          owner         = ticket.owner;
          subject       = ticket.subject;
          body          = ticket.body;
          submittedAt   = ticket.submittedAt;
          status        = #Resolved;
          adminResponse = ?response;
          respondedAt   = ?Time.now();
        };
        tickets.put(ticketId, updated);
        #ok(())
      };
    }
  };

  // ===================== INTERNAL HELPERS =====================

  /// Encode a Principal as a 32-byte subaccount (used for CMC deposits).
  private func principalToSubaccount(p : Principal) : Blob {
    let bytes = Blob.toArray(Principal.toBlob(p));
    Blob.fromArray(Array.tabulate<Nat8>(32, func(i : Nat) : Nat8 {
      if (i == 0) { Nat8.fromNat(bytes.size()) }
      else if (i <= bytes.size()) { bytes[i - 1] }
      else { 0 }
    }))
  };

  private func calculateCurrentReward() : Nat {
    let halvings = blockHeight / HALVING_INTERVAL;
    var reward = BASE_BLOCK_REWARD;
    var i = 0;
    while (i < halvings) { reward := reward / 2; i += 1 };
    if (reward == 0) { reward := 1 };
    reward
  };

  private func adjustDifficulty() {
    let blocksInPeriod = Float.fromInt(DIFFICULTY_ADJUSTMENT_INTERVAL);
    let avgTime = blockTimeAccumulator / blocksInPeriod;
    if (avgTime < TARGET_BLOCK_TIME * 0.8) {
      currentDifficulty += 1;
    } else if (avgTime > TARGET_BLOCK_TIME * 1.5 and currentDifficulty > 1) {
      currentDifficulty -= 1;
    };
    blockTimeAccumulator := 0.0;
  };

  private func textRepeat(char : Text, count : Nat) : Text {
    var result = "";
    var i = 0;
    while (i < count) { result := result # char; i += 1 };
    result
  };

  // ===================== UPGRADE HOOKS =====================

  system func preupgrade() {
    minerEntries      := Iter.toArray(miners.entries());
    ownerMinerEntries := Iter.toArray(ownerMiners.entries());
    challengeEntries  := Iter.toArray(activeChallenges.entries());
    let blockBuf = Buffer.Buffer<(Nat, BlockReward)>(200);
    for ((k, v) in recentBlocks.entries()) { blockBuf.add((k, v)) };
    blockEntries          := Buffer.toArray(blockBuf);
    pendingPaymentEntries := Iter.toArray(pendingPayments.entries());
    processedBlockEntries := Iter.toArray(processedBlocks.entries());
    ticketEntries         := Iter.toArray(tickets.entries());
    lastTicketEntries     := Iter.toArray(lastTicketTime.entries());
  };

  system func postupgrade() {
    miners           := HashMap.fromIter<Principal, MinerRegistration>(minerEntries.vals(), minerEntries.size(), Principal.equal, Principal.hash);
    ownerMiners      := HashMap.fromIter<Principal, [Principal]>(ownerMinerEntries.vals(), ownerMinerEntries.size(), Principal.equal, Principal.hash);
    activeChallenges := HashMap.fromIter<Text, MiningChallenge>(challengeEntries.vals(), challengeEntries.size(), Text.equal, Text.hash);
    for ((k, v) in blockEntries.vals()) { recentBlocks.put(k, v) };
    pendingPayments  := HashMap.fromIter<Text, PendingPayment>(pendingPaymentEntries.vals(), pendingPaymentEntries.size(), Text.equal, Text.hash);
    processedBlocks  := HashMap.fromIter<Nat, Bool>(processedBlockEntries.vals(), processedBlockEntries.size(), Nat.equal, func(n : Nat) : Nat32 = Nat32.fromNat(n % (2 ** 32)));
    tickets          := HashMap.fromIter<Text, SupportTicket>(ticketEntries.vals(), ticketEntries.size(), Text.equal, Text.hash);
    lastTicketTime   := HashMap.fromIter<Principal, Int>(lastTicketEntries.vals(), lastTicketEntries.size(), Principal.equal, Principal.hash);
    minerEntries          := [];
    ownerMinerEntries     := [];
    challengeEntries      := [];
    blockEntries          := [];
    pendingPaymentEntries := [];
    processedBlockEntries := [];
    ticketEntries         := [];
    lastTicketEntries     := [];
    // Restart the recurring XDR rate refresh timer after every upgrade
    ignore Timer.recurringTimer<system>(#seconds(21_600), func() : async () {
      ignore await refreshXdrRate();
    });
  };
};
