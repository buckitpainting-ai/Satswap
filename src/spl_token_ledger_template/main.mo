/// spl_token_ledger_template/main.mo
///
/// Generic ICRC-1-compatible ledger for wrapped SPL tokens.
/// One canister is deployed per unique Solana SPL mint address via the
/// SPL canister factory in crosschain_indexer_canister/main.mo.
///
/// All configuration is provided through the `init` function which must be
/// called once immediately after installation (or via install_arg).

import Principal "mo:base/Principal";
import Result    "mo:base/Result";
import Nat       "mo:base/Nat";
import Nat8      "mo:base/Nat8";
import Nat64     "mo:base/Nat64";
import Int       "mo:base/Int";
import Time      "mo:base/Time";
import Text      "mo:base/Text";
import Array     "mo:base/Array";
import Iter      "mo:base/Iter";
import HashMap   "mo:base/HashMap";

persistent actor SplTokenLedger {

    // ── ICRC-1 standard types ─────────────────────────────────────────────────

    public type Account = {
        owner      : Principal;
        subaccount : ?Blob;
    };

    public type TransferArgs = {
        from_subaccount  : ?Blob;
        to               : Account;
        amount           : Nat;
        fee              : ?Nat;
        memo             : ?Blob;
        created_at_time  : ?Nat64;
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

    // ── ICRC-2 types ──────────────────────────────────────────────────────────

    public type ApproveArgs = {
        from_subaccount    : ?Blob;
        spender            : Account;
        amount             : Nat;
        expected_allowance : ?Nat;
        expires_at         : ?Nat64;
        fee                : ?Nat;
        memo               : ?Blob;
        created_at_time    : ?Nat64;
    };

    public type ApproveError = {
        #BadFee              : { expected_fee : Nat };
        #InsufficientFunds   : { balance : Nat };
        #AllowanceChanged    : { current_allowance : Nat };
        #Expired             : { ledger_time : Nat64 };
        #TooOld;
        #CreatedInFuture     : { ledger_time : Nat64 };
        #Duplicate           : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError        : { error_code : Nat; message : Text };
    };

    public type ApproveResult = Result.Result<Nat, ApproveError>;

    public type AllowanceArgs = {
        account : Account;
        spender : Account;
    };

    public type Allowance = {
        allowance  : Nat;
        expires_at : ?Nat64;
    };

    public type TransferFromArgs = {
        spender_subaccount : ?Blob;
        from               : Account;
        to                 : Account;
        amount             : Nat;
        fee                : ?Nat;
        memo               : ?Blob;
        created_at_time    : ?Nat64;
    };

    public type TransferFromError = {
        #BadFee                : { expected_fee : Nat };
        #BadBurn               : { min_burn_amount : Nat };
        #InsufficientFunds     : { balance : Nat };
        #InsufficientAllowance : { allowance : Nat };
        #TooOld;
        #CreatedInFuture       : { ledger_time : Nat64 };
        #Duplicate             : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError          : { error_code : Nat; message : Text };
    };

    public type TransferFromResult = Result.Result<Nat, TransferFromError>;

    // ── Canister configuration (set once via init) ────────────────────────────

    /// Human-readable token name (e.g. "Wrapped BONK")
    stable var tokenName   : Text    = "SPL Token";
    /// Ticker symbol (e.g. "wBONK")
    stable var tokenSymbol : Text    = "SPL";
    /// Decimal places (matches the Solana SPL mint — usually 6 or 9)
    stable var decimals    : Nat8    = 9;
    /// The Solana SPL mint address this ledger represents
    stable var mintAddress : Text    = "";
    /// Transfer fee in base units
    stable var transferFee : Nat     = 0;
    /// Optional logo URI
    stable var logoUrl     : Text    = "";

    // ── Authorization ─────────────────────────────────────────────────────────

    /// Primary authorized minter (set at init time to the platform canister)
    stable var authorizedMinter  : Principal = Principal.fromText("hsqwr-aiaaa-aaaan-qz5vq-cai");
    /// Optional secondary minter (e.g. crosschain_indexer_canister for deposits)
    stable var secondaryMinter   : ?Principal = null;
    /// Platform admin (can update config / change minter)
    stable var admin             : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
    /// Whether this ledger has been initialized
    stable var initialized       : Bool      = false;

    // ── Account helpers (must be defined before HashMap init) ────────────────

    private func accountEqual(a : Account, b : Account) : Bool {
        Principal.equal(a.owner, b.owner) and a.subaccount == b.subaccount
    };

    private func accountHash(a : Account) : Nat32 {
        Principal.hash(a.owner)
    };

    // ── State ─────────────────────────────────────────────────────────────────

    private transient var balances      = HashMap.HashMap<Account, Nat>(32, accountEqual, accountHash);
    private stable var balancesEntries : [(Account, Nat)] = [];

    private transient var nextTxId : Nat = 0;
    private stable var circulatingSupply : Nat = 0;

    // Allowances for ICRC-2: key = "owner|spender" -> (amount, expires_at)
    private transient var allowances = HashMap.HashMap<Text, (Nat, ?Nat64)>(16, Text.equal, Text.hash);
    private stable var allowancesEntries : [(Text, (Nat, ?Nat64))] = [];

    // ── Persistence hooks ─────────────────────────────────────────────────────

    system func preupgrade() {
        balancesEntries   := Iter.toArray(balances.entries());
        allowancesEntries := Iter.toArray(allowances.entries());
    };

    system func postupgrade() {
        balances          := HashMap.fromIter<Account, Nat>(
            balancesEntries.vals(), balancesEntries.size(), accountEqual, accountHash
        );
        balancesEntries   := [];
        allowances        := HashMap.fromIter<Text, (Nat, ?Nat64)>(
            allowancesEntries.vals(), allowancesEntries.size(), Text.equal, Text.hash
        );
        allowancesEntries := [];
    };

    // ── Init (called once by canister factory) ────────────────────────────────

    public shared(msg) func init(args : {
        name           : Text;
        symbol         : Text;
        decimalsArg    : Nat8;
        mintAddressArg : Text;
        feeArg         : Nat;
        logoUrlArg     : Text;
        minter         : Principal;
    }) : async Result.Result<(), Text> {
        if (initialized) return #err("Already initialized");
        if (msg.caller != admin and msg.caller != authorizedMinter) {
            return #err("Unauthorized: only admin or factory may init");
        };
        tokenName       := args.name;
        tokenSymbol     := args.symbol;
        decimals        := args.decimalsArg;
        mintAddress     := args.mintAddressArg;
        transferFee     := args.feeArg;
        logoUrl         := args.logoUrlArg;
        authorizedMinter:= args.minter;
        initialized     := true;
        #ok()
    };

    // ── ICRC-1 interface ──────────────────────────────────────────────────────

    public query func icrc1_name()     : async Text { tokenName   };
    public query func icrc1_symbol()   : async Text { tokenSymbol };
    public query func icrc1_decimals() : async Nat8 { decimals    };
    public query func icrc1_fee()      : async Nat  { transferFee };

    public query func icrc1_total_supply() : async Nat { circulatingSupply };

    public query func icrc1_balance_of(account : Account) : async Nat {
        getBalance(account)
    };

    public query func icrc1_minting_account() : async ?Account {
        ?{ owner = authorizedMinter; subaccount = null }
    };

    public query func icrc1_metadata() : async [(Text, { #Text : Text; #Nat : Nat; #Blob : Blob; #Int : Int })] {
        [
            ("icrc1:name",        #Text tokenName),
            ("icrc1:symbol",      #Text tokenSymbol),
            ("icrc1:decimals",    #Nat (Nat8.toNat(decimals))),
            ("icrc1:fee",         #Nat transferFee),
            ("icrc1:logo",        #Text logoUrl),
            ("polyglot:sol_mint", #Text mintAddress),
        ]
    };

    public shared(msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
        let from : Account = { owner = msg.caller; subaccount = args.from_subaccount };
        let fee = transferFee;

        // Validate fee
        switch (args.fee) {
            case (?f) {
                if (f != fee) {
                    return #err(#BadFee { expected_fee = fee });
                }
            };
            case null {};
        };

        let totalDebit = args.amount + fee;
        let fromBalance = getBalance(from);
        if (fromBalance < totalDebit) {
            return #err(#InsufficientFunds { balance = fromBalance });
        };

        setBalance(from, fromBalance - totalDebit);
        let toBalance = getBalance(args.to);
        setBalance(args.to, toBalance + args.amount);

        nextTxId += 1;
        #ok(nextTxId - 1)
    };

    // ── Mint / Burn (crosschain_indexer_canister only) ────────────────────────

    /// Mint wrapped SPL tokens to an ICP account when the user deposits on Solana
    public shared(msg) func mint(to : Account, amount : Nat) : async TransferResult {
        let isMinter = msg.caller == authorizedMinter or msg.caller == admin or
            (switch (secondaryMinter) { case (?sm) sm == msg.caller; case null false });
        if (not isMinter) {
            return #err(#GenericError { error_code = 401; message = "Unauthorized: only authorized minter can mint" });
        };
        let current = getBalance(to);
        setBalance(to, current + amount);
        circulatingSupply += amount;
        nextTxId += 1;
        #ok(nextTxId - 1)
    };

    /// Burn wrapped SPL tokens from an ICP account when the user withdraws to Solana
    public shared(msg) func burn(from : Account, amount : Nat) : async TransferResult {
        if (msg.caller != authorizedMinter and msg.caller != admin and msg.caller != from.owner) {
            return #err(#GenericError { error_code = 401; message = "Unauthorized: only token owner or minter can burn" });
        };
        let current = getBalance(from);
        if (current < amount) {
            return #err(#InsufficientFunds { balance = current });
        };
        setBalance(from, current - amount);
        if (circulatingSupply >= amount) { circulatingSupply -= amount };
        nextTxId += 1;
        #ok(nextTxId - 1)
    };

    // ── Admin ────────────────────────────────────────────────────────────────

    public shared(msg) func setAuthorizedMinter(newMinter : Principal) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        authorizedMinter := newMinter;
        #ok()
    };

    /// Set an optional secondary minter (e.g. crosschain_indexer_canister).
    /// Pass null to clear the secondary minter.
    public shared(msg) func setSecondaryMinter(minter : ?Principal) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        secondaryMinter := minter;
        #ok()
    };

    /// Update the ledger transfer fee (in base units).
    public shared(msg) func setTransferFee(newFee : Nat) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        transferFee := newFee;
        #ok()
    };

    public shared(msg) func setAdmin(newAdmin : Principal) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        admin := newAdmin;
        #ok()
    };

    public shared(msg) func setSymbol(newSymbol : Text) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        tokenSymbol := newSymbol;
        #ok()
    };

    public shared(msg) func setName(newName : Text) : async Result.Result<(), Text> {
        if (msg.caller != admin) return #err("Unauthorized");
        tokenName := newName;
        #ok()
    };

    // ── ICRC-2 interface ──────────────────────────────────────────────────────

    public shared(msg) func icrc2_approve(args : ApproveArgs) : async ApproveResult {
        let owner : Account = { owner = msg.caller; subaccount = args.from_subaccount };
        let fee = transferFee;

        // Validate fee
        switch (args.fee) {
            case (?f) { if (f != fee) return #err(#BadFee { expected_fee = fee }) };
            case null {};
        };

        // Caller must have enough to cover the fee
        let ownerBal = getBalance(owner);
        if (fee > 0 and ownerBal < fee) {
            return #err(#InsufficientFunds { balance = ownerBal });
        };

        let key = _allowanceKey(owner, args.spender);

        // Check expected_allowance matches current
        switch (args.expected_allowance) {
            case (?expected) {
                let current = switch (allowances.get(key)) {
                    case (?(amt, _)) amt;
                    case null        0;
                };
                if (current != expected) {
                    return #err(#AllowanceChanged { current_allowance = current });
                };
            };
            case null {};
        };

        // Deduct fee from owner
        if (fee > 0) { setBalance(owner, ownerBal - fee) };

        // Set or clear allowance
        if (args.amount == 0) {
            allowances.delete(key);
        } else {
            allowances.put(key, (args.amount, args.expires_at));
        };

        nextTxId += 1;
        #ok(nextTxId - 1)
    };

    public shared(msg) func icrc2_transfer_from(args : TransferFromArgs) : async TransferFromResult {
        let spender : Account = { owner = msg.caller; subaccount = args.spender_subaccount };
        let fee = transferFee;

        switch (args.fee) {
            case (?f) { if (f != fee) return #err(#BadFee { expected_fee = fee }) };
            case null {};
        };

        let key = _allowanceKey(args.from, spender);
        let (currentAllowance, expiresAt) = switch (allowances.get(key)) {
            case (?(a, e)) (a, e);
            case null      (0, null);
        };

        // Check expiry
        switch (expiresAt) {
            case (?exp) {
                let nowNs = Nat64.fromNat(Int.abs(Time.now()));
                if (nowNs > exp) {
                    return #err(#InsufficientAllowance { allowance = 0 });
                };
            };
            case null {};
        };

        let totalDebit = args.amount + fee;
        if (currentAllowance < totalDebit) {
            return #err(#InsufficientAllowance { allowance = currentAllowance });
        };

        let fromBal = getBalance(args.from);
        if (fromBal < totalDebit) {
            return #err(#InsufficientFunds { balance = fromBal });
        };

        // Update balances and allowance
        setBalance(args.from, fromBal - totalDebit);
        setBalance(args.to, getBalance(args.to) + args.amount);
        let newAllowance = currentAllowance - totalDebit;
        if (newAllowance == 0) { allowances.delete(key) }
        else { allowances.put(key, (newAllowance, expiresAt)) };

        nextTxId += 1;
        #ok(nextTxId - 1)
    };

    public query func icrc2_allowance(args : AllowanceArgs) : async Allowance {
        let key = _allowanceKey(args.account, args.spender);
        switch (allowances.get(key)) {
            case (?(amt, exp)) { { allowance = amt; expires_at = exp } };
            case null          { { allowance = 0;   expires_at = null } };
        }
    };

    public query func icrc1_supported_standards() : async [{ name : Text; url : Text }] {
        [
            { name = "ICRC-1"; url = "https://github.com/dfinity/ICRC-1/tree/main/standards/ICRC-1" },
            { name = "ICRC-2"; url = "https://github.com/dfinity/ICRC-1/tree/main/standards/ICRC-2" },
        ]
    };

    public query func getSolMintAddress() : async Text { mintAddress };

    public query func getStats() : async {
        name             : Text;
        symbol           : Text;
        decimals         : Nat8;
        circulatingSupply: Nat;
        mintAddress      : Text;
        initialized      : Bool;
    } {
        {
            name              = tokenName;
            symbol            = tokenSymbol;
            decimals;
            circulatingSupply;
            mintAddress;
            initialized;
        }
    };

    // ── Private helpers ───────────────────────────────────────────────────────

    private func getBalance(account : Account) : Nat {
        switch (balances.get(account)) {
            case (?b) { b };
            case null { 0 };
        }
    };

    private func setBalance(account : Account, amount : Nat) {
        if (amount == 0) { balances.delete(account) }
        else             { balances.put(account, amount) };
    };

    // Build a stable Text key from two Accounts for the allowances HashMap
    private func _allowanceKey(owner : Account, spender : Account) : Text {
        let ownerSub  = switch (owner.subaccount)  { case null ""; case (?b) debug_show(b) };
        let spenderSub = switch (spender.subaccount) { case null ""; case (?b) debug_show(b) };
        Principal.toText(owner.owner)  # ":" # ownerSub #
        "|" #
        Principal.toText(spender.owner) # ":" # spenderSub
    };
}
