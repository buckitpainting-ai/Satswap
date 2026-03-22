import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Buffer "mo:base/Buffer";
import Nat "mo:base/Nat";
import Nat64 "mo:base/Nat64";
import Int "mo:base/Int";
import Text "mo:base/Text";
import Blob "mo:base/Blob";
import Option "mo:base/Option";
import Error "mo:base/Error";
import Cycles "mo:base/ExperimentalCycles";

/**
 * NexusAI Miner Canister Template — Production
 *
 * Each user-purchased miner is an autonomous canister with:
 * - ICP wallet   (deposit / withdraw / balance via ICRC-1)
 * - NEXUS wallet (deposit / withdraw / balance via ICRC-1)
 * - Mining challenge/solution tracking
 * - Cycle health monitoring
 * - Pause/resume controls
 *
 * Tokens arrive via ICRC-1 transfers *to* this canister's principal.
 * The owner can withdraw tokens via ICRC-1 transfers *from* this canister.
 */
persistent actor MinerCanister {

  // ===================== INSTALL ARGS =====================
  // Set via post-deploy init call or Candid install argument.
  // The MCC passes (owner, controllerCanister) when installing code.
  stable var owner              : Principal = Principal.fromText("aaaaa-aa"); // set at install
  stable var controllerCanister : Principal = Principal.fromText("aaaaa-aa"); // set at install
  stable var initialized        : Bool = false;

  /// Called once by MCC right after install_code to set owner + controller.
  public shared (msg) func init(_owner : Principal, _controller : Principal) : async Result.Result<(), Text> {
    if (initialized and msg.caller != controllerCanister) {
      return #err("Already initialized");
    };
    owner              := _owner;
    controllerCanister := _controller;
    initialized        := true;
    #ok(())
  };

  // ===================== TYPES =====================

  public type MinerStatus = { #Active; #Paused; #Suspended; #LowCycles };

  public type ChallengeRecord = {
    challengeId : Text;
    difficulty  : Nat;
    receivedAt  : Int;
    solved      : Bool;
    solutionHash : ?Text;
    nonce        : ?Nat;
    reward       : Nat;
    solvedAt     : ?Int;
  };

  public type MinerStats = {
    canisterId        : Principal;
    owner             : Principal;
    status            : MinerStatus;
    totalChallenges   : Nat;
    totalSolved       : Nat;
    totalRewards      : Nat;
    cycleBalance      : Nat;
    createdAt         : Int;
    lastActivityAt    : Int;
    icpBalance        : Nat;
    nexusBalance      : Nat;
  };

  public type WalletTransaction = {
    tokenLedger : Principal;
    direction   : { #Deposit; #Withdrawal };
    amount      : Nat;
    counterparty : Principal;
    timestamp   : Int;
    txId        : ?Nat;
    memo        : ?Text;
  };

  // ICRC-1 types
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

  // ===================== CONFIGURATION =====================

  transient let ICP_LEDGER   : Principal = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
  transient let NEXUS_LEDGER : Principal = Principal.fromText("rpask-5qaaa-aaaan-q4h2q-cai");
  transient let ICP_FEE      : Nat = 10_000;       // 0.0001 ICP
  transient let NEXUS_FEE    : Nat = 1_000;         // 0.001 NEXUS (6 decimals)
  transient let LOW_CYCLE_THRESHOLD : Nat = 500_000_000_000; // 0.5T

  // ===================== ACTOR INTERFACES =====================

  let icpLedger : actor {
    icrc1_balance_of : (Account) -> async Nat;
    icrc1_transfer   : (TransferArgs) -> async TransferResult;
  } = actor ("ryjl3-tyaaa-aaaaa-aaaba-cai");

  let nexusLedger : actor {
    icrc1_balance_of : (Account) -> async Nat;
    icrc1_transfer   : (TransferArgs) -> async TransferResult;
  } = actor ("rpask-5qaaa-aaaan-q4h2q-cai");

  // ===================== STATE =====================

  stable var status             : MinerStatus = #Active;
  stable var createdAt          : Int = Time.now();
  stable var lastActivityAt     : Int = Time.now();

  // Mining stats
  stable var totalChallenges : Nat = 0;
  stable var totalSolved     : Nat = 0;
  stable var totalRewards    : Nat = 0;

  // Challenge history (stable array for persistence)
  stable var challengeHistory : [ChallengeRecord] = [];
  // Wallet transaction history
  stable var walletHistory : [WalletTransaction] = [];

  // ===================== WALLET — ICP =====================

  /**
   * Get ICP balance held by this miner canister.
   */
  public func getICPBalance() : async Nat {
    let self = Principal.fromActor(MinerCanister);
    await icpLedger.icrc1_balance_of({
      owner = self; subaccount = null;
    })
  };

  /**
   * Withdraw ICP from this miner canister to a destination.
   * Owner only.
   */
  public shared (msg) func withdrawICP(to : Principal, amount : Nat) : async Result.Result<Nat, Text> {
    if (msg.caller != owner) { return #err("Unauthorized — owner only") };

    let result = await icpLedger.icrc1_transfer({
      from_subaccount = null;
      to              = { owner = to; subaccount = null };
      amount          = amount;
      fee             = ?ICP_FEE;
      memo            = ?Text.encodeUtf8("NexusAI Miner ICP withdrawal");
      created_at_time = null;
    });

    switch (result) {
      case (#Ok(txId)) {
        recordWalletTx(ICP_LEDGER, #Withdrawal, amount, to, ?txId, ?"ICP withdrawal");
        #ok(txId)
      };
      case (#Err(e)) {
        #err("ICP withdrawal failed: " # debug_show(e))
      };
    }
  };

  // ===================== WALLET — NEXUS =====================

  /**
   * Get NEXUS balance held by this miner canister.
   * Mining rewards are minted directly here by the MCC.
   */
  public func getNexusBalance() : async Nat {
    let self = Principal.fromActor(MinerCanister);
    await nexusLedger.icrc1_balance_of({
      owner = self; subaccount = null;
    })
  };

  /**
   * Withdraw NEXUS tokens from this miner canister.
   * Owner only.
   */
  public shared (msg) func withdrawNexus(to : Principal, amount : Nat) : async Result.Result<Nat, Text> {
    if (msg.caller != owner) { return #err("Unauthorized — owner only") };

    let result = await nexusLedger.icrc1_transfer({
      from_subaccount = null;
      to              = { owner = to; subaccount = null };
      amount          = amount;
      fee             = ?NEXUS_FEE;
      memo            = ?Text.encodeUtf8("NexusAI Miner NEXUS withdrawal");
      created_at_time = null;
    });

    switch (result) {
      case (#Ok(txId)) {
        recordWalletTx(NEXUS_LEDGER, #Withdrawal, amount, to, ?txId, ?"NEXUS withdrawal");
        #ok(txId)
      };
      case (#Err(e)) {
        #err("NEXUS withdrawal failed: " # debug_show(e))
      };
    }
  };

  /**
   * Get wallet transaction history.
   */
  public query func getWalletHistory(limit : Nat) : async [WalletTransaction] {
    let len = walletHistory.size();
    if (len <= limit) { return walletHistory };
    let start = len - limit : Nat;
    let buf = Buffer.Buffer<WalletTransaction>(limit);
    var i = start;
    while (i < len) { buf.add(walletHistory[i]); i += 1 };
    Buffer.toArray(buf)
  };

  // ===================== MINING =====================

  /**
   * Called by MCC or frontend to record a challenge received.
   */
  public shared (msg) func receiveChallenge(
    challengeId : Text,
    difficulty  : Nat
  ) : async Result.Result<(), Text> {
    if (msg.caller != controllerCanister and msg.caller != owner) {
      return #err("Unauthorized");
    };

    let record : ChallengeRecord = {
      challengeId  = challengeId;
      difficulty   = difficulty;
      receivedAt   = Time.now();
      solved       = false;
      solutionHash = null;
      nonce        = null;
      reward       = 0;
      solvedAt     = null;
    };

    challengeHistory := appendRecord(challengeHistory, record);
    totalChallenges  += 1;
    lastActivityAt   := Time.now();

    #ok(())
  };

  /**
   * Record a solved challenge (called after submitProof succeeds).
   */
  public shared (msg) func recordSolution(
    challengeId  : Text,
    solutionHash : Text,
    nonce        : Nat,
    reward       : Nat
  ) : async Result.Result<(), Text> {
    if (msg.caller != controllerCanister and msg.caller != owner) {
      return #err("Unauthorized");
    };

    let updated = Buffer.Buffer<ChallengeRecord>(challengeHistory.size());
    for (rec in challengeHistory.vals()) {
      if (rec.challengeId == challengeId) {
        updated.add({
          rec with
          solved       = true;
          solutionHash = ?solutionHash;
          nonce        = ?nonce;
          reward       = reward;
          solvedAt     = ?Time.now();
        });
      } else {
        updated.add(rec);
      };
    };
    challengeHistory := Buffer.toArray(updated);

    totalSolved   += 1;
    totalRewards  += reward;
    lastActivityAt := Time.now();

    // Record as wallet deposit (NEXUS minted by MCC to this canister)
    recordWalletTx(NEXUS_LEDGER, #Deposit, reward, controllerCanister, null, ?"Mining reward");

    #ok(())
  };

  /**
   * Get recent challenge history.
   */
  public query func getChallengeHistory(limit : Nat) : async [ChallengeRecord] {
    let len = challengeHistory.size();
    if (len <= limit) { return challengeHistory };
    let start = len - limit : Nat;
    let buf = Buffer.Buffer<ChallengeRecord>(limit);
    var i = start;
    while (i < len) { buf.add(challengeHistory[i]); i += 1 };
    Buffer.toArray(buf)
  };

  // ===================== STATUS & HEALTH =====================

  public func getStats() : async MinerStats {
    let self = Principal.fromActor(MinerCanister);
    let icpBal = try { await icpLedger.icrc1_balance_of({ owner = self; subaccount = null }) } catch (_) { 0 };
    let nexBal = try { await nexusLedger.icrc1_balance_of({ owner = self; subaccount = null }) } catch (_) { 0 };

    {
      canisterId      = self;
      owner           = owner;
      status          = status;
      totalChallenges = totalChallenges;
      totalSolved     = totalSolved;
      totalRewards    = totalRewards;
      cycleBalance    = Cycles.balance();
      createdAt       = createdAt;
      lastActivityAt  = lastActivityAt;
      icpBalance      = icpBal;
      nexusBalance    = nexBal;
    }
  };

  public query func getStatus() : async MinerStatus {
    status
  };

  public query func getCycleBalance() : async Nat {
    Cycles.balance()
  };

  public query func getOwner() : async Principal {
    owner
  };

  public func getCanisterId() : async Principal {
    Principal.fromActor(MinerCanister)
  };

  /**
   * Check if cycles are running low.
   */
  public query func isHealthy() : async Bool {
    Cycles.balance() > LOW_CYCLE_THRESHOLD
  };

  // ===================== CONTROLS =====================

  public shared (msg) func pause() : async Result.Result<(), Text> {
    if (msg.caller != owner and msg.caller != controllerCanister) {
      return #err("Unauthorized");
    };
    status := #Paused;
    #ok(())
  };

  public shared (msg) func resume() : async Result.Result<(), Text> {
    if (msg.caller != owner and msg.caller != controllerCanister) {
      return #err("Unauthorized");
    };
    status := #Active;
    #ok(())
  };

  public shared (msg) func transferOwnership(newOwner : Principal) : async Result.Result<(), Text> {
    if (msg.caller != owner) { return #err("Unauthorized — owner only") };
    if (Principal.isAnonymous(newOwner)) { return #err("Cannot transfer to anonymous") };
    owner := newOwner;
    #ok(())
  };

  // ===================== CYCLE TOP-UP =====================

  /**
   * Accept cycles sent to this canister.
   */
  public func acceptCycles() : async Nat {
    let available = Cycles.available();
    let accepted = Cycles.accept<system>(available);
    accepted
  };

  // ===================== INTERNAL HELPERS =====================

  private func recordWalletTx(
    ledger       : Principal,
    direction    : { #Deposit; #Withdrawal },
    amount       : Nat,
    counterparty : Principal,
    txId         : ?Nat,
    memo         : ?Text
  ) {
    let tx : WalletTransaction = {
      tokenLedger  = ledger;
      direction    = direction;
      amount       = amount;
      counterparty = counterparty;
      timestamp    = Time.now();
      txId         = txId;
      memo         = memo;
    };
    walletHistory := appendTx(walletHistory, tx);
  };

  private func appendRecord(arr : [ChallengeRecord], item : ChallengeRecord) : [ChallengeRecord] {
    let buf = Buffer.Buffer<ChallengeRecord>(arr.size() + 1);
    for (r in arr.vals()) { buf.add(r) };
    buf.add(item);
    // Keep last 500 records
    if (buf.size() > 500) {
      let trimmed = Buffer.Buffer<ChallengeRecord>(500);
      let start = buf.size() - 500 : Nat;
      var i = start;
      while (i < buf.size()) { trimmed.add(buf.get(i)); i += 1 };
      return Buffer.toArray(trimmed);
    };
    Buffer.toArray(buf)
  };

  private func appendTx(arr : [WalletTransaction], item : WalletTransaction) : [WalletTransaction] {
    let buf = Buffer.Buffer<WalletTransaction>(arr.size() + 1);
    for (r in arr.vals()) { buf.add(r) };
    buf.add(item);
    // Keep last 500 transactions
    if (buf.size() > 500) {
      let trimmed = Buffer.Buffer<WalletTransaction>(500);
      let start = buf.size() - 500 : Nat;
      var i = start;
      while (i < buf.size()) { trimmed.add(buf.get(i)); i += 1 };
      return Buffer.toArray(trimmed);
    };
    Buffer.toArray(buf)
  };
};
