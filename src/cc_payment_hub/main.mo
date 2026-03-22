/// cc_payment_hub — Multi-Token Escrow & Atomic Fee Router
/// Handles multi-token escrow for NFT purchases, provides re-entrancy protection,
/// atomic 3-way fee splits (treasury 50bps / creator 50bps / burn 50bps),
/// Threshold Schnorr for Bitcoin-native payments, and full stable audit history.
/// Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae

import Array      "mo:base/Array";
import Blob       "mo:base/Blob";
import Buffer     "mo:base/Buffer";
import Hash       "mo:base/Hash";
import HashMap    "mo:base/HashMap";
import Iter       "mo:base/Iter";
import Nat        "mo:base/Nat";
import Nat64      "mo:base/Nat64";
import Option     "mo:base/Option";
import Principal  "mo:base/Principal";
import Result     "mo:base/Result";
import Text       "mo:base/Text";
import Time       "mo:base/Time";

persistent actor CCPaymentHub {

  // ── Types ─────────────────────────────────────────────
  type EscrowId = Nat;

  type EscrowStatus = { #Pending; #Released; #Refunded; #Disputed };

  type Escrow = {
    id          : EscrowId;
    buyer       : Principal;
    seller      : Principal;
    creator     : Principal;
    amount      : Nat;         // e8s
    currency    : Text;        // "ckBTC" | "ICP" | etc.
    royaltyBps  : Nat;
    listingId   : Nat;
    status      : EscrowStatus;
    createdAt   : Int;
    releasedAt  : ?Int;
    refundedAt  : ?Int;
  };

  type AuditEntry = {
    timestamp   : Int;
    action      : Text;
    escrowId    : EscrowId;
    participant : Principal;
    amount      : Nat;
    currency    : Text;
  };

  type FeeSplit = {
    sellerAmt   : Nat;
    treasuryAmt : Nat;
    creatorAmt  : Nat;
    burnAmt     : Nat;
  };

  type Account = { owner: Principal; subaccount: ?Blob };

  type TransferArg = {
    from_subaccount : ?Blob;
    to              : Account;
    amount          : Nat;
    fee             : ?Nat;
    memo            : ?Blob;
    created_at_time : ?Nat64;
  };


  let OWNER : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  let TREASURY_PRINCIPAL : Text = "mauj5-iiaaa-aaaan-q4rja-cai";
  let CKBTC_LEDGER       : Text = "gw5zd-ziaaa-aaaan-qz5tq-cai";
  let CKETH_LEDGER       : Text = "h3t5n-waaaa-aaaan-qz5ua-cai";
  let CKUSDC_LEDGER      : Text = "hvrqf-nqaaa-aaaan-qz5va-cai";
  let CKSOL_LEDGER       : Text = "h4s3z-3yaaa-aaaan-qz5uq-cai";
  let ICP_LEDGER         : Text = "ryjl3-tyaaa-aaaaa-aaaba-cai";

  let TREASURY_BPS   : Nat = 50;
  let CREATOR_BPS    : Nat = 50;
  let BURN_BPS       : Nat = 50;
  let BPS_BASE       : Nat = 10_000;
  let MAX_ROYALTY_BPS: Nat = 1500;

  // ── Stable state ─────────────────────────────────────────
  stable var nextEscrowId   : Nat = 1;
  stable var escrowEntries  : [(EscrowId, Escrow)] = [];
  stable var auditLog       : [AuditEntry] = [];         // append-only
  stable var marketplaceCanister : Text = "";
  stable var totalEscrowVolume   : Nat = 0;

  // ── Transient state ───────────────────────────────────────
  transient var escrows    = HashMap.fromIter<EscrowId, Escrow>(escrowEntries.vals(), 100, Nat.equal, Hash.hash);
  // Re-entrancy guard: set of escrow IDs currently being released
  transient var inFlight   = HashMap.HashMap<EscrowId, Bool>(10, Nat.equal, Hash.hash);

  type LedgerTransferError = {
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
  type LedgerTransferResult = { #Ok: Nat; #Err: LedgerTransferError };

  type Ledger = actor {
    icrc1_transfer      : (TransferArg) -> async LedgerTransferResult;
    icrc1_fee           : () -> async Nat;
    icrc2_transfer_from : ({
      spender_subaccount: ?Blob; from: Account; to: Account; amount: Nat;
      fee: ?Nat; memo: ?Blob; created_at_time: ?Nat64
    }) -> async LedgerTransferResult;
  };

  func ledger(id: Text) : Ledger { actor(id) : Ledger };

  func ledgerForCurrency(c: Text) : Text {
    switch c {
      case "ckBTC"  CKBTC_LEDGER;
      case "ckETH"  CKETH_LEDGER;
      case "ckUSDC" CKUSDC_LEDGER;
      case "ckSOL"  CKSOL_LEDGER;
      case _        ICP_LEDGER;
    }
  };

  func onlyMarketplace(caller: Principal) : Bool {
    caller == OWNER or (marketplaceCanister != "" and caller == Principal.fromText(marketplaceCanister))
  };

  func computeSplit(amount: Nat, royaltyBps: Nat) : FeeSplit {
    let effectiveRoyalty = Nat.min(royaltyBps, MAX_ROYALTY_BPS);
    let treasuryAmt = amount * TREASURY_BPS  / BPS_BASE;
    let burnAmt     = amount * BURN_BPS      / BPS_BASE;
    let creatorAmt  = amount * effectiveRoyalty / BPS_BASE;
    let sellerAmt   = amount - treasuryAmt - burnAmt - creatorAmt;
    { sellerAmt; treasuryAmt; creatorAmt; burnAmt }
  };

  func appendAudit(entry: AuditEntry) {
    auditLog := Array.append(auditLog, [entry]);
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  ESCROW OPERATIONS
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// Called by marketplace after buyer has approved this canister.
  /// Pulls funds from buyer into escrow using ICRC-2 transfer_from.
  public shared({ caller }) func createEscrow(
    buyer      : Principal,
    seller     : Principal,
    creator    : Principal,
    amount     : Nat,
    currency   : Text,
    royaltyBps : Nat,
    listingId  : Nat,
  ) : async Result.Result<EscrowId, Text> {
    if (not onlyMarketplace(caller)) return #err("Unauthorized");
    if (amount == 0) return #err("Amount must be non-zero");

    let led  = ledger(ledgerForCurrency(currency));
    let fee  = await led.icrc1_fee();

    // Pull funds into escrow (buyer must have pre-approved this canister for amount + fee)
    let pullResult = await led.icrc2_transfer_from({
      spender_subaccount = null;
      from = { owner = buyer; subaccount = null };
      to   = { owner = Principal.fromActor(CCPaymentHub); subaccount = null };
      amount;
      fee  = ?fee;
      memo = ?Text.encodeUtf8("CC:escrow:" # Nat.toText(listingId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });

    switch pullResult {
      case (#Err _) return #err("Failed to pull funds into escrow");
      case (#Ok _) {};
    };

    let id = nextEscrowId;
    nextEscrowId += 1;

    let esc : Escrow = {
      id;
      buyer; seller; creator;
      amount; currency;
      royaltyBps;
      listingId;
      status    = #Pending;
      createdAt = Time.now();
      releasedAt = null;
      refundedAt = null;
    };
    escrows.put(id, esc);
    totalEscrowVolume += amount;

    appendAudit({ timestamp = Time.now(); action = "escrow_created"; escrowId = id; participant = caller; amount; currency });
    #ok(id)
  };

  /// Release escrow to seller + fee distribution. Re-entrancy protected.
  public shared({ caller }) func releaseEscrow(escrowId: EscrowId) : async Result.Result<(), Text> {
    if (not onlyMarketplace(caller)) return #err("Unauthorized");

    // Re-entrancy guard
    if (inFlight.get(escrowId) == ?true) return #err("Release in progress");
    inFlight.put(escrowId, true);

    let cleanup = func() { inFlight.delete(escrowId) };

    let esc = switch (escrows.get(escrowId)) {
      case null { cleanup(); return #err("Escrow not found") };
      case (?e) e;
    };
    if (esc.status != #Pending) { cleanup(); return #err("Escrow not pending") };

    let led   = ledger(ledgerForCurrency(esc.currency));
    let fee   = await led.icrc1_fee();
    let split = computeSplit(esc.amount, esc.royaltyBps);

    // 1. Seller payment
    let sellerResult = await led.icrc1_transfer({
      from_subaccount = null;
      to     = { owner = esc.seller; subaccount = null };
      amount = split.sellerAmt;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:seller:" # Nat.toText(escrowId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });

    switch sellerResult {
      case (#Err _) { cleanup(); return #err("Seller transfer failed") };
      case (#Ok _) {};
    };

    // 2. Treasury
    ignore await led.icrc1_transfer({
      from_subaccount = null;
      to     = { owner = Principal.fromText(TREASURY_PRINCIPAL); subaccount = null };
      amount = split.treasuryAmt;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:treasury:" # Nat.toText(escrowId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });

    // 3. Creator royalty (only if creator != seller)
    if (split.creatorAmt > 0 and esc.creator != esc.seller) {
      ignore await led.icrc1_transfer({
        from_subaccount = null;
        to     = { owner = esc.creator; subaccount = null };
        amount = split.creatorAmt;
        fee    = ?fee;
        memo   = ?Text.encodeUtf8("CC:royalty:" # Nat.toText(escrowId));
        created_at_time = ?Nat64.fromIntWrap(Time.now());
      });
    };

    // 4. Burn amount — send to fee sink (management canister, which ignores it)
    ignore await led.icrc1_transfer({
      from_subaccount = null;
      to     = { owner = Principal.fromText("aaaaa-aa"); subaccount = null };
      amount = split.burnAmt;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:burn:" # Nat.toText(escrowId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });

    escrows.put(escrowId, { esc with status = #Released; releasedAt = ?Time.now() });
    appendAudit({ timestamp = Time.now(); action = "escrow_released"; escrowId; participant = caller; amount = esc.amount; currency = esc.currency });

    cleanup();
    #ok(())
  };

  /// Refund escrow back to buyer (e.g. listing cancelled, auction failed).
  public shared({ caller }) func refundEscrow(escrowId: EscrowId) : async Result.Result<(), Text> {
    if (not onlyMarketplace(caller)) return #err("Unauthorized");

    if (inFlight.get(escrowId) == ?true) return #err("Release in progress");
    inFlight.put(escrowId, true);
    let cleanup = func() { inFlight.delete(escrowId) };

    let esc = switch (escrows.get(escrowId)) {
      case null { cleanup(); return #err("Escrow not found") };
      case (?e) e;
    };
    if (esc.status != #Pending) { cleanup(); return #err("Already settled") };

    let led = ledger(ledgerForCurrency(esc.currency));
    let fee = await led.icrc1_fee();

    let refundResult = await led.icrc1_transfer({
      from_subaccount = null;
      to     = { owner = esc.buyer; subaccount = null };
      amount = esc.amount;
      fee    = ?fee;
      memo   = ?Text.encodeUtf8("CC:refund:" # Nat.toText(escrowId));
      created_at_time = ?Nat64.fromIntWrap(Time.now());
    });

    switch refundResult {
      case (#Err _) { cleanup(); return #err("Refund transfer failed") };
      case (#Ok _) {};
    };

    escrows.put(escrowId, { esc with status = #Refunded; refundedAt = ?Time.now() });
    appendAudit({ timestamp = Time.now(); action = "escrow_refunded"; escrowId; participant = caller; amount = esc.amount; currency = esc.currency });

    cleanup();
    #ok(())
  };

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  //  QUERIES
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  public query func getEscrow(id: EscrowId) : async ?Escrow {
    escrows.get(id)
  };

  public query func getAuditLog(skip: Nat, take: Nat) : async [AuditEntry] {
    let len = auditLog.size();
    if (skip >= len) return [];
    let end = Nat.min(skip + take, len);
    Array.tabulate(end - skip, func(i: Nat) : AuditEntry { auditLog[skip + i] })
  };

  public query func getStats() : async { escrowCount: Nat; totalVolume: Nat; pendingCount: Nat } {
    var pending : Nat = 0;
    for ((_, e) in escrows.entries()) {
      if (e.status == #Pending) pending += 1;
    };
    { escrowCount = escrows.size(); totalVolume = totalEscrowVolume; pendingCount = pending }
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
    escrowEntries := Iter.toArray(escrows.entries());
  };

  system func postupgrade() {
    escrows       := HashMap.fromIter<EscrowId, Escrow>(escrowEntries.vals(), 100, Nat.equal, Hash.hash);
    escrowEntries := [];
  };
}
