// NEXUS AI Token — Production ICRC-1/2 Ledger
// Standalone canister for exchange listing, DEX integration, and cross-chain use
// Canister ID will be assigned on first deploy

import Principal "mo:base/Principal";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Nat64 "mo:base/Nat64";
import Int "mo:base/Int";
import Blob "mo:base/Blob";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Option "mo:base/Option";
import Iter "mo:base/Iter";
import Text "mo:base/Text";
import Result "mo:base/Result";

persistent actor NexusAILedger {

  // ===================== ICRC-1 TYPES =====================

  public type Subaccount = Blob; // 32 bytes
  public type Account = { owner : Principal; subaccount : ?Subaccount };

  public type Value = { #Nat : Nat; #Int : Int; #Text : Text; #Blob : Blob };

  public type TransferArgs = {
    from_subaccount : ?Subaccount;
    to : Account;
    amount : Nat;
    fee : ?Nat;
    memo : ?Blob;
    created_at_time : ?Nat64;
  };

  public type TransferError = {
    #BadFee : { expected_fee : Nat };
    #BadBurn : { min_burn_amount : Nat };
    #InsufficientFunds : { balance : Nat };
    #TooOld;
    #CreatedInFuture : { ledger_time : Nat64 };
    #Duplicate : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError : { error_code : Nat; message : Text };
  };

  public type TransferResult = { #Ok : Nat; #Err : TransferError };

  // ===================== ICRC-2 TYPES =====================

  public type ApproveArgs = {
    from_subaccount : ?Subaccount;
    spender : Account;
    amount : Nat;
    expected_allowance : ?Nat;
    expires_at : ?Nat64;
    fee : ?Nat;
    memo : ?Blob;
    created_at_time : ?Nat64;
  };

  public type ApproveError = {
    #BadFee : { expected_fee : Nat };
    #InsufficientFunds : { balance : Nat };
    #AllowanceChanged : { current_allowance : Nat };
    #Expired : { ledger_time : Nat64 };
    #TooOld;
    #CreatedInFuture : { ledger_time : Nat64 };
    #Duplicate : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError : { error_code : Nat; message : Text };
  };

  public type ApproveResult = { #Ok : Nat; #Err : ApproveError };

  public type Allowance = { allowance : Nat; expires_at : ?Nat64 };

  public type TransferFromArgs = {
    spender_subaccount : ?Subaccount;
    from : Account;
    to : Account;
    amount : Nat;
    fee : ?Nat;
    memo : ?Blob;
    created_at_time : ?Nat64;
  };

  public type TransferFromError = {
    #BadFee : { expected_fee : Nat };
    #BadBurn : { min_burn_amount : Nat };
    #InsufficientFunds : { balance : Nat };
    #InsufficientAllowance : { allowance : Nat };
    #TooOld;
    #CreatedInFuture : { ledger_time : Nat64 };
    #Duplicate : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError : { error_code : Nat; message : Text };
  };

  public type TransferFromResult = { #Ok : Nat; #Err : TransferFromError };

  // ===================== TRANSACTION LOG =====================

  public type Transaction = {
    kind : Text; // "mint" | "burn" | "transfer" | "approve"
    timestamp : Nat64;
    from : ?Account;
    to : ?Account;
    spender : ?Account;
    amount : Nat;
    fee : ?Nat;
    memo : ?Blob;
  };

  // ===================== TOKEN CONFIGURATION =====================

  transient let TOKEN_NAME : Text = "NEXUS AI Token";
  transient let TOKEN_SYMBOL : Text = "NEXUS";
  transient let TOKEN_DECIMALS : Nat8 = 6;
  transient let TOKEN_FEE : Nat = 1_000;              // 0.001 NEXUS
  transient let MAX_SUPPLY : Nat = 21_000_000_000_000;    // 21 million × 10^6
  transient let PERMITTED_DRIFT : Nat64 = 60_000_000_000;  // 60 s in nanos
  transient let TX_WINDOW : Nat64 = 86_400_000_000_000;    // 24 h in nanos

  // Authorized minters — only these principals may call mint()
  transient let POLYART  : Principal = Principal.fromText("vzfue-giaaa-aaaao-a4oya-cai");
  transient let ZENSWAP  : Principal = Principal.fromText("gy7ul-cyaaa-aaaan-qz5sq-cai");
  transient let DAO      : Principal = Principal.fromText("rqva3-vaaaa-aaaan-qz6oa-cai");
  transient let OWNER    : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  // NexusAI Mining Controller — authorized to mint mining rewards
  // NOTE: Replace with actual MCC canister ID after first deploy
  stable var MCC_PRINCIPAL : Principal = Principal.fromText("aaaaa-aa");

  // ===================== HELPERS =====================

  transient let defaultSub : Blob = "\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00";

  func normSub(s : ?Blob) : Blob { switch (s) { case (?b) b; case null defaultSub } };

  func acctEq(a : Account, b : Account) : Bool {
    a.owner == b.owner and normSub(a.subaccount) == normSub(b.subaccount)
  };

  func acctHash(a : Account) : Nat32 { Principal.hash(a.owner) ^ Blob.hash(normSub(a.subaccount)) };

  func now() : Nat64 { Nat64.fromNat(Int.abs(Time.now())) };

  func isMinting(a : Account) : Bool {
    acctEq(a, { owner = Principal.fromActor(NexusAILedger); subaccount = null })
  };

  func isAuthorized(p : Principal) : Bool {
    p == POLYART or p == ZENSWAP or p == DAO or p == OWNER or p == MCC_PRINCIPAL or p == Principal.fromActor(NexusAILedger)
  };

  /// Set the MCC principal (owner only). Call after deploying the MCC.
  public shared (msg) func setMCCPrincipal(mcc : Principal) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) { return #err("Unauthorized") };
    MCC_PRINCIPAL := mcc;
    #ok(())
  };

  // ===================== STATE =====================

  stable var totalSupply_ : Nat = 0;
  stable var txIndex_ : Nat = 0;
  stable var balEntries_ : [(Account, Nat)] = [];
  stable var allowEntries_ : [((Account, Account), Allowance)] = [];
  stable var txEntries_ : [Transaction] = [];

  transient var balances = HashMap.HashMap<Account, Nat>(1000, acctEq, acctHash);

  transient let pairEq = func(a : (Account, Account), b : (Account, Account)) : Bool {
    acctEq(a.0, b.0) and acctEq(a.1, b.1)
  };
  transient let pairHash = func(a : (Account, Account)) : Nat32 { acctHash(a.0) ^ acctHash(a.1) };
  transient var allowances = HashMap.HashMap<(Account, Account), Allowance>(100, pairEq, pairHash);

  transient var txLog = Buffer.Buffer<Transaction>(1000);

  func bal(a : Account) : Nat { Option.get(balances.get(a), 0) };

  func addTx(t : Transaction) : Nat {
    txLog.add(t);
    let idx = txIndex_;
    txIndex_ += 1;
    idx
  };

  // ===================== ICRC-1 QUERIES =====================

  public query func icrc1_name() : async Text { TOKEN_NAME };
  public query func icrc1_symbol() : async Text { TOKEN_SYMBOL };
  public query func icrc1_decimals() : async Nat8 { TOKEN_DECIMALS };
  public query func icrc1_fee() : async Nat { TOKEN_FEE };
  public query func icrc1_total_supply() : async Nat { totalSupply_ };

  public query func icrc1_minting_account() : async ?Account {
    ?{ owner = Principal.fromActor(NexusAILedger); subaccount = null }
  };

  public query func icrc1_balance_of(account : Account) : async Nat { bal(account) };

  public query func icrc1_metadata() : async [(Text, Value)] {[
    ("icrc1:name",       #Text TOKEN_NAME),
    ("icrc1:symbol",     #Text TOKEN_SYMBOL),
    ("icrc1:decimals",   #Nat(Nat8.toNat(TOKEN_DECIMALS))),
    ("icrc1:fee",        #Nat TOKEN_FEE),
    ("icrc1:max_supply", #Nat MAX_SUPPLY),
    ("icrc1:logo",       #Text "https://polyglot.fi/assets/nexus-ai-logo.png"),
  ]};

  public query func icrc1_supported_standards() : async [{ name : Text; url : Text }] {[
    { name = "ICRC-1"; url = "https://github.com/dfinity/ICRC-1/tree/main/standards/ICRC-1" },
    { name = "ICRC-2"; url = "https://github.com/dfinity/ICRC-1/tree/main/standards/ICRC-2" },
  ]};

  // ===================== ICRC-1 TRANSFER =====================

  public shared(msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
    let caller = msg.caller;
    let from : Account = { owner = caller; subaccount = args.from_subaccount };
    let to = args.to;
    let amount = args.amount;

    // Fee validation
    switch (args.fee) {
      case (?f) { if (f != TOKEN_FEE) return #Err(#BadFee { expected_fee = TOKEN_FEE }) };
      case null {};
    };

    // Time-window check
    let t = now();
    switch (args.created_at_time) {
      case (?c) {
        if (c + TX_WINDOW < t) return #Err(#TooOld);
        if (c > t + PERMITTED_DRIFT) return #Err(#CreatedInFuture { ledger_time = t });
      };
      case null {};
    };

    // ---- Mint (from minting account) ----
    if (isMinting(from)) {
      if (not isAuthorized(caller)) {
        return #Err(#GenericError { error_code = 403; message = "Unauthorized minter" });
      };
      if (totalSupply_ + amount > MAX_SUPPLY) {
        return #Err(#GenericError { error_code = 1; message = "Exceeds max supply" });
      };
      balances.put(to, bal(to) + amount);
      totalSupply_ += amount;
      return #Ok(addTx({ kind = "mint"; timestamp = t; from = null; to = ?to; spender = null; amount; fee = null; memo = args.memo }));
    };

    // ---- Burn (to minting account) ----
    if (isMinting(to)) {
      let b = bal(from);
      if (b < amount) return #Err(#InsufficientFunds { balance = b });
      balances.put(from, b - amount);
      totalSupply_ -= amount;
      return #Ok(addTx({ kind = "burn"; timestamp = t; from = ?from; to = null; spender = null; amount; fee = null; memo = args.memo }));
    };

    // ---- Regular transfer ----
    let fee = TOKEN_FEE;
    let b = bal(from);
    if (b < amount + fee) return #Err(#InsufficientFunds { balance = b });
    balances.put(from, b - amount - fee);
    balances.put(to, bal(to) + amount);
    totalSupply_ -= fee; // fees burned
    #Ok(addTx({ kind = "transfer"; timestamp = t; from = ?from; to = ?to; spender = null; amount; fee = ?fee; memo = args.memo }))
  };

  // ===================== ICRC-2 APPROVE =====================

  public shared(msg) func icrc2_approve(args : ApproveArgs) : async ApproveResult {
    let from : Account = { owner = msg.caller; subaccount = args.from_subaccount };
    let spender = args.spender;
    let t = now();

    switch (args.fee) {
      case (?f) { if (f != TOKEN_FEE) return #Err(#BadFee { expected_fee = TOKEN_FEE }) };
      case null {};
    };
    switch (args.expires_at) {
      case (?e) { if (e < t) return #Err(#Expired { ledger_time = t }) };
      case null {};
    };
    switch (args.expected_allowance) {
      case (?exp) {
        let cur = getAllowance(from, spender);
        if (cur.allowance != exp) return #Err(#AllowanceChanged { current_allowance = cur.allowance });
      };
      case null {};
    };

    // Charge fee
    let b = bal(from);
    if (b < TOKEN_FEE) return #Err(#InsufficientFunds { balance = b });
    balances.put(from, b - TOKEN_FEE);
    totalSupply_ -= TOKEN_FEE;

    allowances.put((from, spender), { allowance = args.amount; expires_at = args.expires_at });
    #Ok(addTx({ kind = "approve"; timestamp = t; from = ?from; to = null; spender = ?spender; amount = args.amount; fee = ?TOKEN_FEE; memo = args.memo }))
  };

  public query func icrc2_allowance(args : { account : Account; spender : Account }) : async Allowance {
    getAllowance(args.account, args.spender)
  };

  // ===================== ICRC-2 TRANSFER-FROM =====================

  public shared(msg) func icrc2_transfer_from(args : TransferFromArgs) : async TransferFromResult {
    let spender : Account = { owner = msg.caller; subaccount = args.spender_subaccount };
    let from = args.from;
    let to = args.to;
    let amount = args.amount;
    let fee = TOKEN_FEE;
    let t = now();

    switch (args.fee) {
      case (?f) { if (f != TOKEN_FEE) return #Err(#BadFee { expected_fee = TOKEN_FEE }) };
      case null {};
    };

    // Check allowance
    let a = getAllowance(from, spender);
    if (a.allowance < amount + fee) return #Err(#InsufficientAllowance { allowance = a.allowance });
    switch (a.expires_at) {
      case (?e) { if (e < t) return #Err(#InsufficientAllowance { allowance = 0 }) };
      case null {};
    };

    // Check balance
    let b = bal(from);
    if (b < amount + fee) return #Err(#InsufficientFunds { balance = b });

    // Execute
    balances.put(from, b - amount - fee);
    balances.put(to, bal(to) + amount);
    totalSupply_ -= fee;

    // Reduce allowance
    let remaining = a.allowance - amount - fee;
    if (remaining > 0) {
      allowances.put((from, spender), { allowance = remaining; expires_at = a.expires_at });
    } else {
      allowances.delete((from, spender));
    };

    #Ok(addTx({ kind = "transfer"; timestamp = t; from = ?from; to = ?to; spender = ?spender; amount; fee = ?fee; memo = args.memo }))
  };

  // ===================== MINT / BURN (authorized) =====================

  /// Authorized mint — called by PolyArt, ZenSwap, DAO, or ecosystem owner
  public shared(msg) func mint(to : Account, amount : Nat, memo : ?Blob) : async Result.Result<Nat, Text> {
    if (not isAuthorized(msg.caller)) return #err("Unauthorized minter");
    if (totalSupply_ + amount > MAX_SUPPLY) return #err("Exceeds max supply of 21 000 000 NEXUS");
    balances.put(to, bal(to) + amount);
    totalSupply_ += amount;
    #ok(addTx({ kind = "mint"; timestamp = now(); from = null; to = ?to; spender = null; amount; fee = null; memo }))
  };

  /// Any holder can burn their own tokens
  public shared(msg) func burn(args : { from_subaccount : ?Subaccount; amount : Nat; memo : ?Blob }) : async Result.Result<Nat, Text> {
    let from : Account = { owner = msg.caller; subaccount = args.from_subaccount };
    let b = bal(from);
    if (b < args.amount) return #err("Insufficient balance: " # Nat.toText(b));
    balances.put(from, b - args.amount);
    totalSupply_ -= args.amount;
    #ok(addTx({ kind = "burn"; timestamp = now(); from = ?from; to = null; spender = null; amount = args.amount; fee = null; memo = args.memo }))
  };

  // ===================== TRANSACTION LOG (simplified ICRC-3) =====================

  public query func get_transactions(req : { start : Nat; length : Nat }) : async { transactions : [Transaction]; total : Nat } {
    let total = txLog.size();
    let end = Nat.min(req.start + req.length, total);
    let size = if (end > req.start) { end - req.start } else { 0 };
    { transactions = Array.tabulate<Transaction>(size, func(i) { txLog.get(req.start + i) }); total }
  };

  public query func get_transaction(index : Nat) : async ?Transaction {
    if (index < txLog.size()) { ?txLog.get(index) } else { null }
  };

  // ===================== HELPERS =====================

  func getAllowance(from : Account, spender : Account) : Allowance {
    switch (allowances.get((from, spender))) {
      case (?a) {
        switch (a.expires_at) {
          case (?e) { if (e < now()) { { allowance = 0; expires_at = null } } else a };
          case null a;
        }
      };
      case null { { allowance = 0; expires_at = null } };
    }
  };

  // ===================== UPGRADE HOOKS =====================

  system func preupgrade() {
    balEntries_ := Iter.toArray(balances.entries());
    allowEntries_ := Iter.toArray(allowances.entries());
    txEntries_ := Buffer.toArray(txLog);
  };

  system func postupgrade() {
    balances := HashMap.fromIter<Account, Nat>(balEntries_.vals(), balEntries_.size(), acctEq, acctHash);
    allowances := HashMap.fromIter<(Account, Account), Allowance>(allowEntries_.vals(), allowEntries_.size(), pairEq, pairHash);
    for (tx in txEntries_.vals()) { txLog.add(tx) };
    balEntries_ := [];
    allowEntries_ := [];
    txEntries_ := [];
  };
};
