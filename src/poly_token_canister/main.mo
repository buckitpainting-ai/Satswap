import Principal "mo:base/Principal";
import Map "mo:base/HashMap";
import Nat32 "mo:base/Nat32";
import Result "mo:base/Result";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Int "mo:base/Int";

persistent actor PolyToken {
    // ============== ACCESS CONTROL ==============

    // Ecosystem owner — can admin-mint and configure treasury
    private let OWNER : Principal = Principal.fromText(
        "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
    );

    // Legacy profits principal (external wallet — DEPRECATED)
    // Kept for EOP upgrade compatibility; fees now route to treasuryPrincipal
    private var profits_principal: Principal = Principal.fromText(
        "b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae"
    );

    // Treasury principal — where all POLY transfer fees are collected.
    // Defaults to OWNER until the ecosystem_treasury canister is deployed,
    // then call setTreasuryPrincipal() to update.
    private var treasuryPrincipal : Principal = Principal.fromText(
        "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
    );

    // DAO-related variables (for compatibility with live canister)
    private var _LAUNCH_TIME: Int = 1625097600000000000; // July 1, 2021
    private var _YEAR_1_ALLOCATION: Nat = 50000000000; // 50M POLY
    private var _YEAR_IN_NANOSECONDS: Int = 31536000000000000; // 1 year
    private var _daoApprovedReleases: [(Int, Nat)] = [];
    private var _totalReleased: Nat = 0;

    /// Returns the current treasury principal (where fees are routed)
    public query func getTreasuryPrincipal() : async Principal {
        return treasuryPrincipal;
    };

    /// OWNER-only: Update the treasury principal (e.g. after treasury canister deployment)
    public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
        if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
        treasuryPrincipal := newTreasury;
        #ok()
    };

    /// Legacy compatibility — returns the deprecated profits principal
    public query func getProfitsPrincipal() : async Principal {
        return profits_principal;
    };

    // DAO Release function (required for compatibility)
    public shared(_msg) func daoReleaseTokens(_amount: Nat) : async Result.Result<Nat, Text> {
        // Legacy function - kept for compatibility
        // Returns error since DAO releases are no longer active
        #err("DAO token releases have been discontinued")
    };
    
    // Account type
    public type Account = {
        owner : Principal;
        subaccount : ?Blob;
    };

    // Transfer arguments
    public type TransferArgs = {
        from_subaccount : ?Blob;
        to : Account;
        amount : Nat;
        fee : ?Nat;
        memo : ?Blob;
        created_at_time : ?Nat64;
    };

    // Transfer result
    public type TransferResult = Result.Result<Nat, TransferError>;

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

    // Token metadata
    private let TOKEN_NAME = "Polyglot.fi Token";
    private let TOKEN_SYMBOL = "POLY";
    private let DECIMALS : Nat8 = 8;
    private let FEE : Nat = 4000; // 0.04% fee
    private let TOTAL_SUPPLY : Nat = 535_000_000_00000000; // 535M POLY
    
    // Token metadata
    private let _name: Text = "Polyglot.fi Token";
    private let _symbol: Text = "POLY";
    private let _decimals: Nat8 = 8;

    // Account balances
    private var balances_entries: [(Account, Nat)] = [];
    private transient var balances = Map.fromIter<Account, Nat>(
        balances_entries.vals(), 
        10, 
        func(a: Account, b: Account): Bool { 
            Principal.equal(a.owner, b.owner) and a.subaccount == b.subaccount 
        }, 
        func(a: Account): Nat32 { 
            Nat32.fromNat(Nat32.toNat(Principal.hash(a.owner)) % (2**32 - 1))
        }
    );

    // Transaction counter
    private var next_tx_id: Nat = 0;

    // Minting schedule tracking
    private var _lastMintTime : Time.Time = 0;
    private var _yearlyMintAmount : Nat = 100_000_00000000; // 100,000 POLY

    // Initialize with treasury allocation
    private func init() {
        let treasury_account = { owner = treasuryPrincipal; subaccount = null };
        balances.put(treasury_account, 1000_00000000); // 1,000 POLY initial allocation
    };

    init();

    // Upgrade hooks
    system func preupgrade() {
        balances_entries := Iter.toArray(balances.entries());
    };

    system func postupgrade() {
        balances_entries := [];
    };

    // ICRC-1 Standard Functions
    public query func icrc1_name() : async Text { TOKEN_NAME };
    public query func icrc1_symbol() : async Text { TOKEN_SYMBOL };
    public query func icrc1_decimals() : async Nat8 { DECIMALS };
    public query func icrc1_fee() : async Nat { FEE };
    public query func icrc1_total_supply() : async Nat { TOTAL_SUPPLY };

    public query func icrc1_metadata() : async [(Text, { #Nat : Nat; #Int : Int; #Text : Text; #Blob : Blob })] {
        [
            ("icrc1:name", #Text(TOKEN_NAME)),
            ("icrc1:symbol", #Text(TOKEN_SYMBOL)),
            ("icrc1:decimals", #Nat(8)),
            ("icrc1:fee", #Nat(FEE))
        ]
    };

    public query func icrc1_balance_of(account : Account) : async Nat {
        _getBalance(account)
    };

    // Synchronous balance lookup to avoid race conditions
    private func _getBalance(account : Account) : Nat {
        switch (balances.get(account)) {
            case (?balance) { balance };
            case null { 0 };
        }
    };

    // Calculate dynamic fee (0.04% of amount)
    private func calculateFee(amount : Nat) : Nat {
        (amount * 4) / 10000 // 0.04%
    };

    public shared(msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
        let caller_account = { owner = msg.caller; subaccount = args.from_subaccount };
        let caller_balance = _getBalance(caller_account);
        
        let fee = calculateFee(args.amount);
        let total_amount = args.amount + fee;
        
        if (caller_balance < total_amount) {
            return #err(#InsufficientFunds({ balance = caller_balance }));
        };

        // Update balances
        balances.put(caller_account, caller_balance - total_amount);
        
        let to_balance = _getBalance(args.to);
        balances.put(args.to, to_balance + args.amount);

        // Send fee to ecosystem treasury
        let treasury_account = { owner = treasuryPrincipal; subaccount = null };
        let treasury_balance = _getBalance(treasury_account);
        balances.put(treasury_account, treasury_balance + fee);

        next_tx_id += 1;
        #ok(next_tx_id - 1)
    };

    // Minting function — authorized callers: OWNER or treasury
    public shared(msg) func mint(to : Account, amount : Nat) : async TransferResult {
        if (msg.caller != OWNER and msg.caller != treasuryPrincipal) {
            return #err(#GenericError({ error_code = 401; message = "Unauthorized: OWNER or treasury only" }));
        };

        let current_balance = _getBalance(to);
        balances.put(to, current_balance + amount);
        next_tx_id += 1;
        #ok(next_tx_id - 1)
    };

    /// Admin mint — OWNER-only, no collateral required.
    /// Use for ecosystem rewards, strategic distribution, etc.
    public shared(msg) func adminMint(to : Account, amount : Nat, _purpose : Text) : async TransferResult {
        if (msg.caller != OWNER) {
            return #err(#GenericError({ error_code = 401; message = "Unauthorized: Owner only" }));
        };

        let current_balance = _getBalance(to);
        balances.put(to, current_balance + amount);
        next_tx_id += 1;
        #ok(next_tx_id - 1)
    };

    // Helper functions
    public query func getFee(amount : Nat) : async Nat {
        calculateFee(amount)
    };

    /// Get the OWNER principal
    public query func getOwner() : async Principal { OWNER };
};
