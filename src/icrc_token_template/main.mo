/// ICRC-1/2 Dynamic Token Template
/// Deployed by Zenlaunch's graduateFairLaunch for Fair Launch pools.
/// All metadata is set at construction time; totalSupply is minted to owner.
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

persistent actor class IcrcToken(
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

  stable var balances_entries  : [(Text, Nat)] = [];
  stable var allowances_entries: [(Text, Nat)] = [];
  stable var txCount : Nat = 0;

  private transient var balances   = HashMap.fromIter<Text, Nat>(balances_entries.vals(),   32, Text.equal, Text.hash);
  private transient var allowances = HashMap.fromIter<Text, Nat>(allowances_entries.vals(), 8,  Text.equal, Text.hash);

  // ── Initialise: mint total supply to owner ────────────────────────────────
  do {
    let ownerKey = accountKey({ owner = _owner; subaccount = null });
    if (balances.size() == 0) { balances.put(ownerKey, _totalSupply) };
  };

  system func preupgrade() {
    balances_entries   := Iter.toArray(balances.entries());
    allowances_entries := Iter.toArray(allowances.entries());
  };

  system func postupgrade() {
    balances_entries   := [];
    allowances_entries := [];
  };

  // ── Helpers ───────────────────────────────────────────────────────────────
  private transient let FEE : Nat = 10_000; // 0.0001 token (at 8 decimals)

  private func getBalance(a : Account) : Nat {
    Option.get(balances.get(accountKey(a)), 0)
  };

  private func allowanceKey(owner : Account, spender : Account) : Text {
    accountKey(owner) # ">>" # accountKey(spender)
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

  public shared(msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
    let caller : Account = { owner = msg.caller; subaccount = args.from_subaccount };
    let fee             = Option.get(args.fee, FEE);
    let total           = args.amount + fee;
    let srcBal          = getBalance(caller);
    if (srcBal < total) return #err(#InsufficientFunds { balance = srcBal });
    if (fee < FEE) return #err(#BadFee { expected_fee = FEE });
    balances.put(accountKey(caller), srcBal - total);
    let dstBal = getBalance(args.to);
    balances.put(accountKey(args.to), dstBal + args.amount);
    txCount += 1;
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

    // Deduct fee from balance
    balances.put(accountKey(owner), bal - fee);
    allowances.put(key, args.amount);
    txCount += 1;
    #ok(txCount)
  };

  public query func icrc2_allowance(args : { account : Account; spender : Account }) : async Allowance {
    let key = allowanceKey(args.account, args.spender);
    { allowance = Option.get(allowances.get(key), 0); expires_at = null }
  };

  public shared(msg) func icrc2_transfer_from(args : TransferFromArgs) : async TransferFromResult {
    let spender = { owner = msg.caller; subaccount = args.spender_subaccount };
    let aKey    = allowanceKey(args.from, spender);
    let allowed = Option.get(allowances.get(aKey), 0);
    let fee     = Option.get(args.fee, FEE);
    let total   = args.amount + fee;
    if (allowed < args.amount) return #err(#InsufficientAllowance { allowance = allowed });
    let srcBal = getBalance(args.from);
    if (srcBal < total) return #err(#InsufficientFunds { balance = srcBal });
    allowances.put(aKey, allowed - args.amount);
    balances.put(accountKey(args.from), srcBal - total);
    let dstBal = getBalance(args.to);
    balances.put(accountKey(args.to), dstBal + args.amount);
    txCount += 1;
    #ok(txCount)
  };
}
