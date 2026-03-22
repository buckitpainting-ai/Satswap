/// UPbit ICRC-1/2 Token Ledger
/// Supply: 1,000,000,000 UPbit (1B) minted to owner at init.
/// 2% sell fee on every transfer and transfer_from, routed to owner treasury.
import Array     "mo:base/Array";
import Blob      "mo:base/Blob";
import Buffer    "mo:base/Buffer";
import HashMap   "mo:base/HashMap";
import Int       "mo:base/Int";
import Iter      "mo:base/Iter";
import Nat       "mo:base/Nat";
import Nat8      "mo:base/Nat8";
import Nat64     "mo:base/Nat64";
import Option    "mo:base/Option";
import Principal "mo:base/Principal";
import Result    "mo:base/Result";
import Text      "mo:base/Text";
import Time      "mo:base/Time";

persistent actor class UPbitToken(
  _name        : Text,
  _symbol      : Text,
  _decimals    : Nat8,
  _totalSupply : Nat,
  _owner       : Principal
) {
  // ── ICRC-1 Types ──────────────────────────────────────────────────────────
  public type Subaccount = Blob;
  public type Account    = { owner : Principal; subaccount : ?Subaccount };
  public type Value      = { #Nat : Nat; #Int : Int; #Text : Text; #Blob : Blob };

  public type TransferArgs = {
    from_subaccount : ?Subaccount;
    to              : Account;
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };
  public type TransferError = {
    #BadFee          : { expected_fee : Nat };
    #BadBurn         : { min_burn_amount : Nat };
    #InsufficientFunds : { balance : Nat };
    #TooOld;
    #CreatedInFuture : { ledger_time : Nat64 };
    #Duplicate       : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError    : { error_code : Nat; message : Text };
  };
  public type TransferResult = Result.Result<Nat, TransferError>;

  // ── ICRC-2 Types ──────────────────────────────────────────────────────────
  public type ApproveArgs = {
    from_subaccount    : ?Subaccount;
    spender            : Account;
    amount             : Nat;
    expected_allowance : ?Nat;
    expires_at         : ?Nat64;
    fee                : ?Nat;
    memo               : ?Blob;
    created_at_time    : ?Nat64;
  };
  public type ApproveError = {
    #BadFee            : { expected_fee : Nat };
    #InsufficientFunds : { balance : Nat };
    #AllowanceChanged  : { current_allowance : Nat };
    #Expired           : { ledger_time : Nat64 };
    #TooOld;
    #CreatedInFuture   : { ledger_time : Nat64 };
    #Duplicate         : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError      : { error_code : Nat; message : Text };
  };
  public type ApproveResult = Result.Result<Nat, ApproveError>;
  public type Allowance     = { allowance : Nat; expires_at : ?Nat64 };

  public type TransferFromArgs = {
    spender_subaccount : ?Subaccount;
    from               : Account;
    to                 : Account;
    amount             : Nat;
    fee                : ?Nat;
    memo               : ?Blob;
    created_at_time    : ?Nat64;
  };
  public type TransferFromError = {
    #BadFee               : { expected_fee : Nat };
    #BadBurn              : { min_burn_amount : Nat };
    #InsufficientFunds    : { balance : Nat };
    #InsufficientAllowance: { allowance : Nat };
    #TooOld;
    #CreatedInFuture      : { ledger_time : Nat64 };
    #Duplicate            : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError         : { error_code : Nat; message : Text };
  };
  public type TransferFromResult = Result.Result<Nat, TransferFromError>;

  // ── Storage ───────────────────────────────────────────────────────────────
  private func accountKey(a : Account) : Text {
    Principal.toText(a.owner) # (
      switch (a.subaccount) {
        case null  { "" };
        case (?sa) { ":" # debug_show(sa) };
      }
    );
  };

  stable var balances_entries  : [(Text, Nat)]        = [];
  stable var allowances_entries: [(Text, Nat)]        = [];
  stable var dedup_entries     : [(Text, (Nat, Nat))] = []; // key -> (txIndex, createdAt as Nat ns)
  stable var txCount : Nat = 0;

  private transient var balances   = HashMap.fromIter<Text, Nat>(balances_entries.vals(),           32, Text.equal, Text.hash);
  private transient var allowances = HashMap.fromIter<Text, Nat>(allowances_entries.vals(),         8,  Text.equal, Text.hash);
  private transient var dedup      = HashMap.fromIter<Text, (Nat, Nat)>(dedup_entries.vals(),       32, Text.equal, Text.hash);

  // ── Initialise: mint total supply to owner ────────────────────────────────
  do {
    let ownerKey = accountKey({ owner = _owner; subaccount = null });
    if (balances.size() == 0) { balances.put(ownerKey, _totalSupply) };
  };

  system func preupgrade() {
    balances_entries   := Iter.toArray(balances.entries());
    allowances_entries := Iter.toArray(allowances.entries());
    dedup_entries      := Iter.toArray(dedup.entries());
  };

  system func postupgrade() {
    balances_entries   := [];
    allowances_entries := [];
    dedup_entries      := [];
  };


  // ── Helpers ───────────────────────────────────────────────────────────────
  private transient let FEE : Nat = 10_000; // 0.0001 UPbit (8 decimals)
  private transient let SELL_FEE_PCT : Nat = 2; // 2% of transfer amount to treasury

  private let PERMITTED_DRIFT_NS    : Nat64 = 60_000_000_000;       // 1 minute
  private let TRANSACTION_WINDOW_NS : Nat64 = 86_400_000_000_000;   // 24 hours
  private let WINDOW_NS_NAT         : Nat   = 86_400_000_000_000;   // same as Nat for comparison

  private func dedupKey(from : Account, to : Account, amount : Nat, memo : ?Blob, ts : Nat64) : Text {
    accountKey(from) # "|" # accountKey(to) # "|" # Nat.toText(amount) # "|" # debug_show(memo) # "|" # Nat64.toText(ts)
  };

  private func pruneDedup(nowNat : Nat) {
    let toDelete = Buffer.Buffer<Text>(4);
    for ((k, (_, createdAt)) in dedup.entries()) {
      if (createdAt + WINDOW_NS_NAT < nowNat) { toDelete.add(k) };
    };
    for (k in toDelete.vals()) { dedup.delete(k) };
  };

  private func getBalance(a : Account) : Nat {
    Option.get(balances.get(accountKey(a)), 0)
  };

  private func allowanceKey(owner : Account, spender : Account) : Text {
    accountKey(owner) # ">>" # accountKey(spender)
  };

  private func ownerAccount() : Account {
    { owner = _owner; subaccount = null }
  };

  // ── ICRC-1 interface ──────────────────────────────────────────────────────
  public query func icrc1_name()     : async Text  { _name };
  public query func icrc1_symbol()   : async Text  { _symbol };
  public query func icrc1_decimals() : async Nat8  { _decimals };
  public query func icrc1_fee()      : async Nat   { FEE };
  public query func icrc1_total_supply() : async Nat { _totalSupply };

  public query func icrc1_minting_account() : async ?Account {
    ?{ owner = _owner; subaccount = null }
  };

  public query func icrc1_metadata() : async [(Text, Value)] {
    [
      ("icrc1:name",     #Text(_name)),
      ("icrc1:symbol",   #Text(_symbol)),
      ("icrc1:decimals", #Nat(Nat8.toNat(_decimals))),
      ("icrc1:fee",      #Nat(FEE)),
    ]
  };

  public query func icrc1_supported_standards() : async [{ name : Text; url : Text }] {
    [
      { name = "ICRC-1"; url = "https://github.com/dfinity/ICRC-1" },
      { name = "ICRC-2"; url = "https://github.com/dfinity/ICRC-1/tree/main/standards/ICRC-2" },
    ]
  };

  public query func icrc1_balance_of(account : Account) : async Nat {
    getBalance(account)
  };

  // icrc1_transfer: deducts 2% sell fee to treasury from every transfer
  public shared(msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
    let caller : Account = { owner = msg.caller; subaccount = args.from_subaccount };
    let nowNs  : Nat64   = Nat64.fromIntWrap(Time.now());
    let nowNat : Nat     = Nat64.toNat(nowNs);

    // ── created_at_time validation & deduplication ──────────────────────────
    switch (args.created_at_time) {
      case (?ts) {
        if (ts + TRANSACTION_WINDOW_NS < nowNs) return #err(#TooOld);
        if (ts > nowNs + PERMITTED_DRIFT_NS)    return #err(#CreatedInFuture { ledger_time = nowNs });
        let dk = dedupKey(caller, args.to, args.amount, args.memo, ts);
        switch (dedup.get(dk)) {
          case (?(dup_tx, _)) return #err(#Duplicate { duplicate_of = dup_tx });
          case null            {};
        };
      };
      case null {};
    };

    let fee       = Option.get(args.fee, FEE);
    if (fee < FEE) return #err(#BadFee { expected_fee = FEE });
    let sellFee   = args.amount * SELL_FEE_PCT / 100;
    let netAmount = args.amount - sellFee;
    let total     = args.amount + fee; // sender pays amount + protocol fee
    let srcBal    = getBalance(caller);
    if (srcBal < total) return #err(#InsufficientFunds { balance = srcBal });
    balances.put(accountKey(caller), srcBal - total);
    // Route 2% to owner treasury
    let treasury    = ownerAccount();
    let treasuryBal = getBalance(treasury);
    balances.put(accountKey(treasury), treasuryBal + sellFee);
    // Send net amount to recipient
    let dstBal = getBalance(args.to);
    balances.put(accountKey(args.to), dstBal + netAmount);
    txCount += 1;
    // Store dedup entry after successful commit
    switch (args.created_at_time) {
      case (?ts) {
        pruneDedup(nowNat);
        dedup.put(dedupKey(caller, args.to, args.amount, args.memo, ts), (txCount, Nat64.toNat(ts)));
      };
      case null {};
    };
    #ok(txCount)
  };

  // ── ICRC-2 interface ──────────────────────────────────────────────────────
  public shared(msg) func icrc2_approve(args : ApproveArgs) : async ApproveResult {
    let owner = { owner = msg.caller; subaccount = args.from_subaccount };
    let key   = allowanceKey(owner, args.spender);
    let fee   = Option.get(args.fee, FEE);
    let bal   = getBalance(owner);
    if (bal < fee) return #err(#InsufficientFunds { balance = bal });

    switch (args.expected_allowance) {
      case (?exp) {
        let cur = Option.get(allowances.get(key), 0);
        if (cur != exp) return #err(#AllowanceChanged { current_allowance = cur });
      };
      case null {};
    };

    balances.put(accountKey(owner), bal - fee);
    allowances.put(key, args.amount);
    txCount += 1;
    #ok(txCount)
  };

  public query func icrc2_allowance(args : { account : Account; spender : Account }) : async Allowance {
    let key = allowanceKey(args.account, args.spender);
    { allowance = Option.get(allowances.get(key), 0); expires_at = null }
  };

  // icrc2_transfer_from: also applies 2% sell fee to treasury
  public shared(msg) func icrc2_transfer_from(args : TransferFromArgs) : async TransferFromResult {
    let spender : Account = { owner = msg.caller; subaccount = args.spender_subaccount };
    let nowNs   : Nat64   = Nat64.fromIntWrap(Time.now());
    let nowNat  : Nat     = Nat64.toNat(nowNs);

    // ── created_at_time validation & deduplication ──────────────────────────
    switch (args.created_at_time) {
      case (?ts) {
        if (ts + TRANSACTION_WINDOW_NS < nowNs) return #err(#TooOld);
        if (ts > nowNs + PERMITTED_DRIFT_NS)    return #err(#CreatedInFuture { ledger_time = nowNs });
        let dk = dedupKey(args.from, args.to, args.amount, args.memo, ts);
        switch (dedup.get(dk)) {
          case (?(dup_tx, _)) return #err(#Duplicate { duplicate_of = dup_tx });
          case null            {};
        };
      };
      case null {};
    };

    let aKey    = allowanceKey(args.from, spender);
    let allowed = Option.get(allowances.get(aKey), 0);
    let fee     = Option.get(args.fee, FEE);
    if (fee < FEE) return #err(#BadFee { expected_fee = FEE });
    let sellFee   = args.amount * SELL_FEE_PCT / 100;
    let netAmount = args.amount - sellFee;
    let total     = args.amount + fee;
    if (allowed < args.amount) return #err(#InsufficientAllowance { allowance = allowed });
    let srcBal = getBalance(args.from);
    if (srcBal < total) return #err(#InsufficientFunds { balance = srcBal });
    allowances.put(aKey, allowed - args.amount);
    balances.put(accountKey(args.from), srcBal - total);
    // Route 2% to owner treasury
    let treasury    = ownerAccount();
    let treasuryBal = getBalance(treasury);
    balances.put(accountKey(treasury), treasuryBal + sellFee);
    // Send net amount to recipient
    let dstBal = getBalance(args.to);
    balances.put(accountKey(args.to), dstBal + netAmount);
    txCount += 1;
    // Store dedup entry after successful commit
    switch (args.created_at_time) {
      case (?ts) {
        pruneDedup(nowNat);
        dedup.put(dedupKey(args.from, args.to, args.amount, args.memo, ts), (txCount, Nat64.toNat(ts)));
      };
      case null {};
    };
    #ok(txCount)
  };
}
