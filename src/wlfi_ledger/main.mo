// WLFI — "Where Liars Find Inspiration"
// ICRC-1 + ICRC-2 Ledger with 5% transfer tax (2% burn + 3% marketing)
// 1 billion max supply, 8 decimals
// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae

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

persistent actor WLFILedger {

  // ===================== ICRC-1 TYPES =====================

  public type Subaccount = Blob;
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
    kind : Text;
    timestamp : Nat64;
    from : ?Account;
    to : ?Account;
    spender : ?Account;
    amount : Nat;
    fee : ?Nat;
    memo : ?Blob;
  };

  // ===================== CONSTANTS =====================

  transient let TOKEN_NAME    : Text = "Where Liars Find Inspiration";
  transient let TOKEN_SYMBOL  : Text = "WLFI";
  transient let TOKEN_DECIMALS : Nat8 = 8;
  transient let TOKEN_FEE     : Nat = 0;           // protocol fee = 0; tax is in logic
  transient let MAX_SUPPLY    : Nat = 200_000_000_000_000_000; // 2 billion × 10^8
  transient let PERMITTED_DRIFT : Nat64 = 60_000_000_000;
  transient let TX_WINDOW     : Nat64 = 86_400_000_000_000;

  // Tax constants in basis points (out of 10_000)
  transient let TAX_TOTAL_BPS      : Nat = 500;  // 5%
  transient let BURN_BPS           : Nat = 200;  // 2%
  transient let MARKETING_BPS      : Nat = 300;  // 3%

  transient let OWNER  : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  transient let ZENSWAP : Principal = Principal.fromText("gy7ul-cyaaa-aaaan-qz5sq-cai");

  // ===================== MUTABLE STATE =====================

  stable var totalSupply_      : Nat = 0;
  stable var txIndex_          : Nat = 0;
  stable var totalBurned_      : Nat = 0;        // cumulative tokens burned (tax + explicit)
  stable var taxPaused_        : Bool = false;   // pause tax during LP seeding
  stable var mintingDone_      : Bool = false;   // one-time initial mint guard
  stable var websiteUrl_       : Text = "https://ezwfs-hyaaa-aaaan-q44ra-cai.icp0.io";
  stable var logoUrl_          : Text = "https://ezwfs-hyaaa-aaaan-q44ra-cai.icp0.io/wlfi-logo-128.png";
  stable var marketingWallet_  : Principal = OWNER;
  stable var whitelistEntries_ : [Principal] = []; // tax-exempt principals (persisted)

  stable var balEntries_   : [(Account, Nat)] = [];
  stable var allowEntries_ : [((Account, Account), Allowance)] = [];
  stable var txEntries_    : [Transaction] = [];

  // ===================== HELPERS =====================

  transient let defaultSub : Blob = "\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00";
  func normSub(s : ?Blob) : Blob { switch s { case (?b) b; case null defaultSub } };
  func acctEq(a : Account, b : Account) : Bool {
    a.owner == b.owner and normSub(a.subaccount) == normSub(b.subaccount)
  };
  func acctHash(a : Account) : Nat32 {
    Principal.hash(a.owner) ^ Blob.hash(normSub(a.subaccount))
  };

  transient var balances   = HashMap.HashMap<Account, Nat>(1000, acctEq, acctHash);
  transient let pairEq     = func(a : (Account, Account), b : (Account, Account)) : Bool {
    acctEq(a.0, b.0) and acctEq(a.1, b.1)
  };
  transient let pairHash   = func(a : (Account, Account)) : Nat32 { acctHash(a.0) ^ acctHash(a.1) };
  transient var allowances = HashMap.HashMap<(Account, Account), Allowance>(100, pairEq, pairHash);
  transient var txLog      = Buffer.Buffer<Transaction>(1000);
  transient var whitelist  = HashMap.HashMap<Principal, Bool>(20, Principal.equal, Principal.hash);
  func now() : Nat64 { Nat64.fromNat(Int.abs(Time.now())) };
  func mintingAccount() : Account { { owner = Principal.fromActor(WLFILedger); subaccount = null } };
  func isMinting(a : Account) : Bool { acctEq(a, mintingAccount()) };
  func bal(a : Account) : Nat { Option.get(balances.get(a), 0) };
  func addTx(t : Transaction) : Nat { txLog.add(t); let i = txIndex_; txIndex_ += 1; i };

  // Returns true if this transfer should be tax-exempt
  func isTaxExempt(from : Account) : Bool {
    if (taxPaused_) return true;
    if (isMinting(from)) return true;
    switch (whitelist.get(from.owner)) { case (?_) true; case null false }
  };

  // Calculate tax split: returns (burnAmount, marketingAmount, netToRecipient)
  func calcTax(amount : Nat) : (Nat, Nat, Nat) {
    let burn = amount * BURN_BPS / 10_000;
    let marketing = amount * MARKETING_BPS / 10_000;
    let net = amount - burn - marketing;
    (burn, marketing, net)
  };

  func timeCheck(created_at_time : ?Nat64) : ?TransferError {
    switch (created_at_time) {
      case (?c) {
        let t = now();
        if (c + TX_WINDOW < t) return ?#TooOld;
        if (c > t + PERMITTED_DRIFT) return ?#CreatedInFuture { ledger_time = t };
        null
      };
      case null null;
    }
  };

  // ===================== ICRC-1 QUERIES =====================

  public query func icrc1_name()           : async Text { TOKEN_NAME };
  public query func icrc1_symbol()         : async Text { TOKEN_SYMBOL };
  public query func icrc1_decimals()       : async Nat8 { TOKEN_DECIMALS };
  public query func icrc1_fee()            : async Nat  { TOKEN_FEE };
  public query func icrc1_total_supply()   : async Nat  { totalSupply_ };
  public query func icrc1_minting_account(): async ?Account { ?mintingAccount() };
  public query func icrc1_balance_of(account : Account) : async Nat { bal(account) };

  public query func icrc1_metadata() : async [(Text, Value)] {[
    ("icrc1:name",             #Text TOKEN_NAME),
    ("icrc1:symbol",           #Text TOKEN_SYMBOL),
    ("icrc1:decimals",         #Nat(Nat8.toNat(TOKEN_DECIMALS))),
    ("icrc1:fee",              #Nat TOKEN_FEE),
    ("icrc1:max_supply",       #Nat MAX_SUPPLY),
    ("icrc1:logo",             #Text logoUrl_),
    ("description",            #Text "Meme token: Pinocchio with a golden wig holding a crypto chart that\u{2019}s mooning\u{2026} upside down. Inspired by political satire and \u{2018}where liars find inspiration\u{2019}."),
    ("tax_rate",               #Nat TAX_TOTAL_BPS),
    ("burn_fee_rate",          #Nat BURN_BPS),
    ("marketing_fee_rate",     #Nat MARKETING_BPS),
    ("website",                #Text websiteUrl_),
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

    // Fee check — protocol fee is 0
    switch (args.fee) {
      case (?f) { if (f != TOKEN_FEE) return #Err(#BadFee { expected_fee = TOKEN_FEE }) };
      case null {};
    };

    switch (timeCheck(args.created_at_time)) { case (?e) return #Err(e); case null {} };

    // ── Mint path (from == minting account) ──
    if (isMinting(from)) {
      if (caller != OWNER and caller != Principal.fromActor(WLFILedger)) {
        return #Err(#GenericError { error_code = 403; message = "Unauthorized minter" });
      };
      if (totalSupply_ + amount > MAX_SUPPLY) {
        return #Err(#GenericError { error_code = 1; message = "Exceeds max supply" });
      };
      balances.put(to, bal(to) + amount);
      totalSupply_ += amount;
      return #Ok(addTx({ kind = "mint"; timestamp = now(); from = null; to = ?to;
        spender = null; amount; fee = null; memo = args.memo }));
    };

    // ── Burn path (to == minting account) ──
    if (isMinting(to)) {
      let b = bal(from);
      if (b < amount) return #Err(#InsufficientFunds { balance = b });
      balances.put(from, b - amount);
      totalSupply_ -= amount;
      return #Ok(addTx({ kind = "burn"; timestamp = now(); from = ?from; to = null;
        spender = null; amount; fee = null; memo = args.memo }));
    };

    // ── Normal transfer ──
    let b = bal(from);
    if (isTaxExempt(from)) {
      // No tax — direct transfer
      if (b < amount) return #Err(#InsufficientFunds { balance = b });
      balances.put(from, b - amount);
      balances.put(to, bal(to) + amount);
      #Ok(addTx({ kind = "transfer"; timestamp = now(); from = ?from; to = ?to;
        spender = null; amount; fee = ?0; memo = args.memo }))
    } else {
      // Apply 5% tax: deduct full amount from sender, split to recipient/burn/marketing
      if (b < amount) return #Err(#InsufficientFunds { balance = b });
      let (burnAmt, mktAmt, netAmt) = calcTax(amount);
      balances.put(from, b - amount);
      balances.put(to, bal(to) + netAmt);
      // Burn: reduce totalSupply and track cumulative burned
      totalSupply_ -= burnAmt;
      totalBurned_ += burnAmt;
      // Marketing wallet receives its share
      let mktAcct : Account = { owner = marketingWallet_; subaccount = null };
      balances.put(mktAcct, bal(mktAcct) + mktAmt);
      #Ok(addTx({ kind = "transfer"; timestamp = now(); from = ?from; to = ?to;
        spender = null; amount = netAmt; fee = ?(burnAmt + mktAmt); memo = args.memo }))
    }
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
        let c = getAllowance(from, spender);
        if (c.allowance != exp) return #Err(#AllowanceChanged { current_allowance = c.allowance })
      };
      case null {};
    };

    allowances.put((from, spender), { allowance = args.amount; expires_at = args.expires_at });
    #Ok(addTx({ kind = "approve"; timestamp = t; from = ?from; to = null;
      spender = ?spender; amount = args.amount; fee = ?0; memo = args.memo }))
  };

  public query func icrc2_allowance(args : { account : Account; spender : Account }) : async Allowance {
    getAllowance(args.account, args.spender)
  };

  // ===================== ICRC-2 TRANSFER_FROM =====================

  public shared(msg) func icrc2_transfer_from(args : TransferFromArgs) : async TransferFromResult {
    let spender : Account = { owner = msg.caller; subaccount = args.spender_subaccount };
    let from = args.from;
    let to = args.to;
    let amount = args.amount;
    let t = now();

    switch (args.fee) {
      case (?f) { if (f != TOKEN_FEE) return #Err(#BadFee { expected_fee = TOKEN_FEE }) };
      case null {};
    };

    // Allowance must cover the gross amount (before tax)
    let a = getAllowance(from, spender);
    if (a.allowance < amount) return #Err(#InsufficientAllowance { allowance = a.allowance });
    switch (a.expires_at) {
      case (?e) { if (e < t) return #Err(#InsufficientAllowance { allowance = 0 }) };
      case null {};
    };

    let b = bal(from);
    if (b < amount) return #Err(#InsufficientFunds { balance = b });

    // Deduct allowance by gross amount
    let rem = a.allowance - amount;
    if (rem > 0) { allowances.put((from, spender), { allowance = rem; expires_at = a.expires_at }) }
    else { allowances.delete((from, spender)) };

    if (isTaxExempt(from)) {
      balances.put(from, b - amount);
      balances.put(to, bal(to) + amount);
      #Ok(addTx({ kind = "transfer"; timestamp = t; from = ?from; to = ?to;
        spender = ?spender; amount; fee = ?0; memo = args.memo }))
    } else {
      let (burnAmt, mktAmt, netAmt) = calcTax(amount);
      balances.put(from, b - amount);
      balances.put(to, bal(to) + netAmt);
      totalSupply_ -= burnAmt;
      let mktAcct : Account = { owner = marketingWallet_; subaccount = null };
      balances.put(mktAcct, bal(mktAcct) + mktAmt);
      #Ok(addTx({ kind = "transfer"; timestamp = t; from = ?from; to = ?to;
        spender = ?spender; amount = netAmt; fee = ?(burnAmt + mktAmt); memo = args.memo }))
    }
  };

  // ===================== MINT (owner-only, one-time initial) =====================

  public shared(msg) func mint(to : Account, amount : Nat, memo : ?Blob) : async Result.Result<Nat, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (totalSupply_ + amount > MAX_SUPPLY) return #err("Exceeds max supply of 1 000 000 000 WLFI");
    balances.put(to, bal(to) + amount);
    totalSupply_ += amount;
    #ok(addTx({ kind = "mint"; timestamp = now(); from = null; to = ?to;
      spender = null; amount; fee = null; memo }))
  };

  // ===================== BURN (self) =====================

  public shared(msg) func burn(args : { from_subaccount : ?Subaccount; amount : Nat; memo : ?Blob }) : async Result.Result<Nat, Text> {
    let from : Account = { owner = msg.caller; subaccount = args.from_subaccount };
    let b = bal(from);
    if (b < args.amount) return #err("Insufficient balance: " # Nat.toText(b));
    balances.put(from, b - args.amount);
    totalSupply_ -= args.amount;
    totalBurned_ += args.amount;
    #ok(addTx({ kind = "burn"; timestamp = now(); from = ?from; to = null;
      spender = null; amount = args.amount; fee = null; memo = args.memo }))
  };

  // ===================== OWNER MANAGEMENT =====================

  public shared(msg) func setMarketingWallet(p : Principal) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    marketingWallet_ := p;
    #ok()
  };

  public shared(msg) func setTaxPaused(paused : Bool) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    taxPaused_ := paused;
    #ok()
  };

  public shared(msg) func addWhitelist(p : Principal) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    whitelist.put(p, true);
    whitelistEntries_ := Array.append(whitelistEntries_, [p]);
    #ok()
  };

  public shared(msg) func removeWhitelist(p : Principal) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    whitelist.delete(p);
    whitelistEntries_ := Array.filter<Principal>(whitelistEntries_, func(x) { x != p });
    #ok()
  };

  public shared(msg) func updateWebsite(url : Text) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    websiteUrl_ := url;
    #ok()
  };

  public shared(msg) func updateLogo(url : Text) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    logoUrl_ := url;
    #ok()
  };

  // ===================== QUERY HELPERS =====================

  public query func getMarketingWallet() : async Principal { marketingWallet_ };
  public query func isTaxPaused()        : async Bool     { taxPaused_ };
  public query func getWhitelist()       : async [Principal] { whitelistEntries_ };
  public query func getTotalBurned()     : async Nat       { totalBurned_ };

  public query func get_transactions(req : { start : Nat; length : Nat }) : async { transactions : [Transaction]; total : Nat } {
    let total = txLog.size();
    let end = Nat.min(req.start + req.length, total);
    let size = if (end > req.start) { end - req.start } else { 0 };
    { transactions = Array.tabulate<Transaction>(size, func(i) { txLog.get(req.start + i) }); total }
  };

  public query func get_transaction(index : Nat) : async ?Transaction {
    if (index < txLog.size()) { ?txLog.get(index) } else { null }
  };

  // ===================== PRIVATE HELPERS =====================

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
    balEntries_   := Iter.toArray(balances.entries());
    allowEntries_ := Iter.toArray(allowances.entries());
    txEntries_    := Buffer.toArray(txLog);
    // whitelistEntries_ is already stable
  };

  system func postupgrade() {
    balances   := HashMap.fromIter<Account, Nat>(balEntries_.vals(), balEntries_.size(), acctEq, acctHash);
    allowances := HashMap.fromIter<(Account, Account), Allowance>(allowEntries_.vals(), allowEntries_.size(), pairEq, pairHash);
    for (tx in txEntries_.vals()) { txLog.add(tx) };
    // Rebuild whitelist hashmap from stable entries
    for (p in whitelistEntries_.vals()) { whitelist.put(p, true) };
    // Seed Zenswap as whitelisted by default
    whitelist.put(ZENSWAP, true);
    balEntries_ := []; allowEntries_ := []; txEntries_ := [];
  };

};
