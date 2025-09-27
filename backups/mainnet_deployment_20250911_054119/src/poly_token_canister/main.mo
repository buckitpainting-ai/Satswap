import Principal "mo:base/Principal";
import Map "mo:base/HashMap";
import Nat32 "mo:base/Nat32";
import Result "mo:base/Result";
import Iter "mo:base/Iter";
import Float "mo:base/Float";
import Time "mo:base/Time";
import Int "mo:base/Int";

persistent actor PolyToken {
    // Define the profits principal directly
    private stable let profits_principal: Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");
    
    // DAO-related stable variables (for compatibility with live canister)
    private stable var LAUNCH_TIME: Int = 1625097600000000000; // July 1, 2021
    private stable var YEAR_1_ALLOCATION: Nat = 50000000000; // 50M POLY
    private stable var YEAR_IN_NANOSECONDS: Int = 31536000000000000; // 1 year
    private stable var daoApprovedReleases: [(Int, Nat)] = [];
    private stable var totalReleased: Nat = 0;

    public query func getProfitsPrincipal() : async Principal {
        return profits_principal;
    };

    // DAO Release function (required for compatibility)
    public shared(msg) func daoReleaseTokens(amount: Nat) : async Result.Result<Nat, Text> {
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
    private stable let TOKEN_NAME = "Polyglot.fi Token";
    private stable let TOKEN_SYMBOL = "POLY";
    private stable let DECIMALS : Nat8 = 8;
    private stable let FEE : Nat = 4000; // 0.04% fee
    private stable let TOTAL_SUPPLY : Nat = 535_000_000_00000000; // 535M POLY
    
    // Token metadata
    private stable let _name: Text = "Polyglot.fi Token";
    private stable let _symbol: Text = "POLY";
    private stable let _decimals: Nat8 = 8;

    // Account balances
    private stable var balances_entries: [(Account, Nat)] = [];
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
    private stable var next_tx_id: Nat = 0;

    // Minting schedule tracking
    private stable var _lastMintTime : Time.Time = 0;
    private stable var _yearlyMintAmount : Nat = 100_000_00000000; // 100,000 POLY

    // Initialize with profits allocation
    private func init() {
        let profits_account = { owner = profits_principal; subaccount = null };
        balances.put(profits_account, 1000_00000000); // 1,000 POLY initial allocation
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

    public query func icrc1_balance_of(account : Account) : async Nat {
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
        let caller_balance = await icrc1_balance_of(caller_account);
        
        let fee = calculateFee(args.amount);
        let total_amount = args.amount + fee;
        
        if (caller_balance < total_amount) {
            return #err(#InsufficientFunds({ balance = caller_balance }));
        };

        // Update balances
        balances.put(caller_account, caller_balance - total_amount);
        
        let to_balance = await icrc1_balance_of(args.to);
        balances.put(args.to, to_balance + args.amount);

        // Send fee to profits principal
        let profits_account = { owner = profits_principal; subaccount = null };
        let profits_balance = await icrc1_balance_of(profits_account);
        balances.put(profits_account, profits_balance + fee);

        next_tx_id += 1;
        #ok(next_tx_id - 1)
    };

    // Minting function with yearly schedule  
    public shared(msg) func mint(to : Account, amount : Nat) : async TransferResult {
        // Only allow minting from authorized principals
        let caller_text = Principal.toText(msg.caller);
        let profits_text = Principal.toText(profits_principal);
        if (caller_text != profits_text) {
            return #err(#GenericError({ error_code = 401; message = "Unauthorized" }));
        };

        let current_balance = await icrc1_balance_of(to);
        balances.put(to, current_balance + amount);
        next_tx_id += 1;
        #ok(next_tx_id - 1)
    };

    // Helper functions
    public query func getFee(amount : Nat) : async Nat {
        calculateFee(amount)
    };
};
