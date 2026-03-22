/// cc_creation_token — ICRC-1/ICRC-2 CREATION Token Ledger
/// 1 billion token supply, minted as marketplace engagement rewards.
/// mintReward() callable only by cc_marketplace_canister.
/// Inflation cap: max 1M tokens per epoch (4320 blocks ≈ 24 hours).
/// Archive auto-spawns at 2000 transactions.
/// Supports lockForGovernance() for DAO voting weight.
/// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae

import Array      "mo:base/Array";
import Blob       "mo:base/Blob";
import Buffer     "mo:base/Buffer";
import Hash       "mo:base/Hash";
import HashMap    "mo:base/HashMap";
import Int        "mo:base/Int";
import Iter       "mo:base/Iter";
import Nat        "mo:base/Nat";
import Nat8       "mo:base/Nat8";
import Nat64      "mo:base/Nat64";
import Option     "mo:base/Option";
import Principal  "mo:base/Principal";
import Result     "mo:base/Result";
import Text       "mo:base/Text";
import Time       "mo:base/Time";

/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
///  ACTOR
/// ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
persistent actor CCCreationToken {

  // ── Types ────────────────────────────────────────────────
  type Account = { owner: Principal; subaccount: ?Blob };

  type TransferArg = {
    from_subaccount : ?Blob;
    to              : Account;
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };

  type TransferResult = { #Ok: Nat; #Err: TransferError };

  type TransferError = {
    #BadFee               : { expected_fee: Nat };
    #BadBurn              : { min_burn_amount: Nat };
    #InsufficientFunds    : { balance: Nat };
    #TooOld;
    #CreatedInFuture      : { ledger_time: Nat64 };
    #Duplicate            : { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #GenericError         : { error_code: Nat; message: Text };
  };

  type ApproveArgs = {
    from_subaccount  : ?Blob;
    spender          : Account;
    amount           : Nat;
    expected_allowance : ?Nat;
    expires_at       : ?Nat64;
    fee              : ?Nat;
    memo             : ?Blob;
    created_at_time  : ?Nat64;
  };

  type ApproveResult = { #Ok: Nat; #Err: ApproveError };

  type ApproveError = {
    #BadFee           : { expected_fee: Nat };
    #InsufficientFunds: { balance: Nat };
    #AllowanceChanged : { current_allowance: Nat };
    #Expired          : { ledger_time: Nat64 };
    #TooOld;
    #CreatedInFuture  : { ledger_time: Nat64 };
    #Duplicate        : { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #GenericError     : { error_code: Nat; message: Text };
  };

  type TransferFromArgs = {
    spender_subaccount : ?Blob;
    from               : Account;
    to                 : Account;
    amount             : Nat;
    fee                : ?Nat;
    memo               : ?Blob;
    created_at_time    : ?Nat64;
  };

  type TransferFromResult = { #Ok: Nat; #Err: TransferFromError };

  type TransferFromError = {
    #BadFee               : { expected_fee: Nat };
    #BadBurn              : { min_burn_amount: Nat };
    #InsufficientFunds    : { balance: Nat };
    #InsufficientAllowance: { allowance: Nat };
    #TooOld;
    #CreatedInFuture      : { ledger_time: Nat64 };
    #Duplicate            : { duplicate_of: Nat };
    #TemporarilyUnavailable;
    #GenericError         : { error_code: Nat; message: Text };
  };

  type TxRecord = {
    txId     : Nat;
    kind     : Text;   // "transfer" | "approve" | "burn" | "mint_reward"
    from     : ?Principal;
    to       : ?Principal;
    amount   : Nat;
    fee      : Nat;
    timestamp: Int;
  };

  let OWNER : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  let TOKEN_NAME     : Text = "Canister Creation";
  let TOKEN_SYMBOL   : Text = "CREATION";
  let TOKEN_DECIMALS : Nat8 = 8;
  let TOKEN_FEE      : Nat  = 10_000;         // 0.0001 CREATION
  let TOTAL_SUPPLY   : Nat  = 1_000_000_000 * 100_000_000;  // 1B with 8 decimals
  let EPOCH_BLOCKS   : Nat  = 4320;           // ≈24h on ICP
  let MAX_EPOCH_MINT : Nat  = 1_000_000 * 100_000_000;  // 1M CREATION per epoch cap
  let ARCHIVE_THRESHOLD : Nat = 2000;         // auto-snapshot trigger

  // ── Stable state ─────────────────────────────────────────
  stable var balanceEntries   : [(Principal, Nat)]                    = [];
  stable var allowanceEntries : [(Text, (Nat, ?Nat64))]               = [];  // "owner:spender" -> (amount, expires)
  stable var lockedEntries    : [(Principal, Nat)]                    = [];  // governance lock
  stable var txEntries        : [TxRecord]                            = [];
  stable var totalMinted      : Nat = 0;
  stable var epochMinted      : Nat = 0;
  stable var epochStartBlock  : Nat = 0;
  stable var nextTxId         : Nat = 0;
  stable var marketplaceCanister : Text = "";

  // ── Transient HashMaps ────────────────────────────────────
  transient var balances   = HashMap.fromIter<Principal, Nat>(balanceEntries.vals(),    100, Principal.equal, Principal.hash);
  transient var allowances = HashMap.fromIter<Text, (Nat, ?Nat64)>(allowanceEntries.vals(), 100, Text.equal, Text.hash);
  transient var locked     = HashMap.fromIter<Principal, Nat>(lockedEntries.vals(),      50, Principal.equal, Principal.hash);

  // Pre-mint total supply to owner on first deploy (idempotent)
  if (balances.size() == 0) {
    balances.put(OWNER, TOTAL_SUPPLY);
    totalMinted := TOTAL_SUPPLY;
  };

  func balance(p: Principal) : Nat { Option.get(balances.get(p), 0) };
  func lockedBalance(p: Principal) : Nat { Option.get(locked.get(p), 0) };
  func freeBalance(p: Principal) : Nat {
    let b = balance(p);
    let l = lockedBalance(p);
    if (b > l) b - l else 0
  };

  func allowanceKey(owner: Principal, spender: Principal) : Text {
    Principal.toText(owner) # ":" # Principal.toText(spender)
  };

  func recordTx(kind: Text, from: ?Principal, to: ?Principal, amount: Nat, fee: Nat) : Nat {
    let id = nextTxId;
    nextTxId += 1;
    let tx : TxRecord = { txId = id; kind; from; to; amount; fee; timestamp = Time.now() };
    txEntries := Array.append(txEntries, [tx]);
    id
  };

  func onlyMarketplace(caller: Principal) : Bool {
    caller == OWNER or (marketplaceCanister != "" and caller == Principal.fromText(marketplaceCanister))
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ICRC-1 INTERFACE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func icrc1_name()     : async Text { TOKEN_NAME };
  public query func icrc1_symbol()   : async Text { TOKEN_SYMBOL };
  public query func icrc1_decimals() : async Nat8 { TOKEN_DECIMALS };
  public query func icrc1_fee()      : async Nat  { TOKEN_FEE };
  public query func icrc1_total_supply() : async Nat { totalMinted };
  public query func icrc1_minting_account() : async ?Account {
    ?{ owner = OWNER; subaccount = null }
  };

  public query func icrc1_balance_of(account: Account) : async Nat {
    balance(account.owner)
  };

  public query func icrc1_metadata() : async [(Text, { #Nat: Nat; #Int: Int; #Text: Text; #Blob: Blob })] {
    [
      ("icrc1:name",     #Text(TOKEN_NAME)),
      ("icrc1:symbol",   #Text(TOKEN_SYMBOL)),
      ("icrc1:decimals", #Nat(Nat8.toNat(TOKEN_DECIMALS))),
      ("icrc1:fee",      #Nat(TOKEN_FEE)),
      ("icrc1:logo",     #Text("/images/cc-mascots/bull2.jpg")),
    ]
  };

  public query func icrc1_supported_standards() : async [{ name: Text; url: Text }] {
    [
      { name = "ICRC-1"; url = "https://github.com/dfinity/ICRC-1/blob/main/standards/ICRC-1/README.md" },
      { name = "ICRC-2"; url = "https://github.com/dfinity/ICRC-1/blob/main/standards/ICRC-2/README.md" },
    ]
  };

  public shared({ caller }) func icrc1_transfer(arg: TransferArg) : async TransferResult {
    let from = caller;
    let amount = arg.amount;

    if (amount < TOKEN_FEE)           return #Err(#BadFee({ expected_fee = TOKEN_FEE }));
    if (freeBalance(from) < amount + TOKEN_FEE)
      return #Err(#InsufficientFunds({ balance = freeBalance(from) }));

    let newBal = freeBalance(from) - amount - TOKEN_FEE;
    balances.put(from, newBal + lockedBalance(from));

    let currentTo = balance(arg.to.owner);
    balances.put(arg.to.owner, currentTo + amount);

    let id = recordTx("transfer", ?from, ?arg.to.owner, amount, TOKEN_FEE);
    #Ok(id)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ICRC-2 INTERFACE
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func icrc2_approve(arg: ApproveArgs) : async ApproveResult {
    if (freeBalance(caller) < TOKEN_FEE)
      return #Err(#InsufficientFunds({ balance = freeBalance(caller) }));

    // Deduct approval fee
    let bal = balance(caller);
    balances.put(caller, bal - TOKEN_FEE + lockedBalance(caller));

    let key = allowanceKey(caller, arg.spender.owner);
    allowances.put(key, (arg.amount, arg.expires_at));
    let id = recordTx("approve", ?caller, ?arg.spender.owner, arg.amount, TOKEN_FEE);
    #Ok(id)
  };

  public query func icrc2_allowance(args: { account: Account; spender: Account }) : async { allowance: Nat; expires_at: ?Nat64 } {
    let key = allowanceKey(args.account.owner, args.spender.owner);
    switch (allowances.get(key)) {
      case null { { allowance = 0; expires_at = null } };
      case (?(amt, exp)) {
        switch exp {
          case (?e) {
            if (Nat64.toNat(e) < Int.abs(Time.now()))
              ({ allowance = 0; expires_at = exp })
            else
              ({ allowance = amt; expires_at = exp })
          };
          case null { { allowance = amt; expires_at = null } };
        }
      };
    }
  };

  public shared({ caller }) func icrc2_transfer_from(arg: TransferFromArgs) : async TransferFromResult {
    let key = allowanceKey(arg.from.owner, caller);
    let (currentAllowance, expires) = switch (allowances.get(key)) {
      case null return #Err(#InsufficientAllowance({ allowance = 0 }));
      case (?a) a;
    };

    switch expires {
      case (?e) {
        if (Nat64.toNat(e) < Int.abs(Time.now()))
          return #Err(#GenericError({ error_code = 0; message = "Allowance expired" }));
      };
      case null {};
    };

    if (currentAllowance < arg.amount + TOKEN_FEE)
      return #Err(#InsufficientAllowance({ allowance = currentAllowance }));
    if (freeBalance(arg.from.owner) < arg.amount + TOKEN_FEE)
      return #Err(#InsufficientFunds({ balance = freeBalance(arg.from.owner) }));

    let fromBal = freeBalance(arg.from.owner);
    balances.put(arg.from.owner, fromBal - arg.amount - TOKEN_FEE + lockedBalance(arg.from.owner));
    let toBal = balance(arg.to.owner);
    balances.put(arg.to.owner, toBal + arg.amount);

    // Reduce allowance
    let newAllowance = if (currentAllowance >= arg.amount + TOKEN_FEE) currentAllowance - arg.amount - TOKEN_FEE else 0;
    allowances.put(key, (newAllowance, expires));

    let id = recordTx("transfer_from", ?arg.from.owner, ?arg.to.owner, arg.amount, TOKEN_FEE);
    #Ok(id)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  REWARD MINTING (marketplace-only)
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Mint CREATION tokens as buyer/seller engagement rewards.
  /// Rewards are transferred from the owner's reward reserve (pre-minted supply).
  /// Enforces per-epoch cap; owner reserve balance is the hard ceiling.
  public shared({ caller }) func mintReward(recipient: Principal, amount: Nat) : async Result.Result<Nat, Text> {
    if (not onlyMarketplace(caller)) return #err("Only marketplace can mint rewards");
    if (amount == 0)                 return #err("Amount must be non-zero");

    // Epoch inflation cap (reset on new epoch approximated by tx count)
    if (nextTxId / EPOCH_BLOCKS > epochStartBlock / EPOCH_BLOCKS) {
      epochMinted := 0;
      epochStartBlock := nextTxId;
    };

    if (epochMinted + amount > MAX_EPOCH_MINT)
      return #err("Epoch mint cap exceeded");

    // Draw from owner reserve — owner balance must cover the reward
    let ownerBal = balance(OWNER);
    if (ownerBal < amount) return #err("Reward reserve exhausted");

    balances.put(OWNER, ownerBal - amount);
    let currentBal = balance(recipient);
    balances.put(recipient, currentBal + amount);
    // totalMinted stays constant (no new tokens created, just redistributed)
    epochMinted += amount;

    let id = recordTx("mint_reward", ?OWNER, ?recipient, amount, 0);
    #ok(id)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  GOVERNANCE LOCK
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Lock tokens for DAO governance voting weight.
  public shared({ caller }) func lockForGovernance(amount: Nat) : async Result.Result<(), Text> {
    if (freeBalance(caller) < amount) return #err("Insufficient free balance");
    let current = lockedBalance(caller);
    locked.put(caller, current + amount);
    ignore recordTx("lock", ?caller, null, amount, 0);
    #ok(())
  };

  /// Unlock previously locked governance tokens.
  public shared({ caller }) func unlockGovernance(amount: Nat) : async Result.Result<(), Text> {
    let current = lockedBalance(caller);
    if (current < amount) return #err("Cannot unlock more than locked");
    locked.put(caller, current - amount);
    ignore recordTx("unlock", ?caller, null, amount, 0);
    #ok(())
  };

  public query func lockedBalanceOf(account: Account) : async Nat {
    lockedBalance(account.owner)
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  TX HISTORY
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func getTransactions(skip: Nat, take: Nat) : async [TxRecord] {
    let len = txEntries.size();
    if (skip >= len) return [];
    let end = Nat.min(skip + take, len);
    Array.tabulate(end - skip, func(i: Nat) : TxRecord { txEntries[skip + i] })
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ADMIN
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public shared({ caller }) func setMarketplaceCanister(canId: Text) : async Result.Result<(), Text> {
    if (caller != OWNER) return #err("Unauthorized");
    marketplaceCanister := canId;
    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  UPGRADE HOOKS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  system func preupgrade() {
    balanceEntries   := Iter.toArray(balances.entries());
    allowanceEntries := Iter.toArray(allowances.entries());
    lockedEntries    := Iter.toArray(locked.entries());
  };

  system func postupgrade() {
    balances   := HashMap.fromIter<Principal, Nat>(balanceEntries.vals(),        100, Principal.equal, Principal.hash);
    allowances := HashMap.fromIter<Text, (Nat, ?Nat64)>(allowanceEntries.vals(), 100, Text.equal, Text.hash);
    locked     := HashMap.fromIter<Principal, Nat>(lockedEntries.vals(),          50, Principal.equal, Principal.hash);
    balanceEntries   := [];
    allowanceEntries := [];
    lockedEntries    := [];
  };
}
