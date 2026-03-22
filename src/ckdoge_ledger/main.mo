import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import _Array "mo:base/Array";
import _Iter "mo:base/Iter";
import _Buffer "mo:base/Buffer";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Nat32 "mo:base/Nat32";
import Int "mo:base/Int";
import Debug "mo:base/Debug";

/**
 * CHAIN-KEY DOGECOIN (ckDOGE) LEDGER
 * 
 * ICRC-1 compliant chain-key Dogecoin implementation
 * Built on proven ckBTC architecture for Polyglot.fi ecosystem
 * First-ever production ckDOGE token on Internet Computer
 */
persistent actor ckDOGE_Ledger {

    // ============== ICRC-1 STANDARD TYPES ==============
    
    public type Account = {
        owner: Principal;
        subaccount: ?[Nat8];
    };

    public type TransferArgs = {
        from_subaccount: ?[Nat8];
        to: Account;
        amount: Nat;
        fee: ?Nat;
        memo: ?[Nat8];
        created_at_time: ?Nat64;
    };

    public type TransferResult = {
        #Ok: Nat;
        #Err: TransferError;
    };

    public type TransferError = {
        #BadFee: { expected_fee: Nat };
        #BadBurn: { min_burn_amount: Nat };
        #InsufficientFunds: { balance: Nat };
        #TooOld;
        #CreatedInFuture: { ledger_time: Nat64 };
        #Duplicate: { duplicate_of: Nat };
        #TemporarilyUnavailable;
        #GenericError: { error_code: Nat; message: Text };
    };

    public type Metadata = {
        #Nat: Nat;
        #Int: Int;
        #Text: Text;
        #Blob: [Nat8];
    };

    // ============== CHAIN-KEY SPECIFIC TYPES ==============
    
    public type DOGEAddress = Text; // Native Dogecoin address (starts with D)
    
    public type MintRequest = {
        to: Account;
        amount: Nat;
        doge_txid: Text;
        vout: Nat;
        block_height: Nat;
    };

    public type BurnRequest = {
        from: Account;
        amount: Nat;
        doge_address: DOGEAddress;
    };

    public type ChainKeyStats = {
        total_supply: Nat;
        total_minted: Nat;
        total_burned: Nat;
        pending_burns: Nat;
        btc_network: Text; // "mainnet" or "testnet"
        fee_per_byte: Nat;
        min_confirmations: Nat;
    };

    // ============== STATE VARIABLES ==============
    
    private var name: Text = "Chain-Key Dogecoin";
    private var symbol: Text = "ckDOGE";
    private var decimals: Nat8 = 8; // Same as Dogecoin
    private var fee: Nat = 100_000; // 0.001 ckDOGE (10x cheaper than ckBTC)
    private var total_supply: Nat = 0;
    
    // Account balances (with stable serialization)
    private var balances_entries : [(Text, Nat)] = [];
    private transient var balances = HashMap.HashMap<Text, Nat>(1000, Text.equal, Text.hash);
    
    // Transaction history  
    private var transaction_count: Nat = 0;
    private var transactions_entries : [(Nat, TransferArgs)] = [];
    private transient var transactions = HashMap.HashMap<Nat, TransferArgs>(10000, func(a, b) = a == b, func(a) = Nat32.fromNat(a % 10000));
    
    // Chain-key bridge state
    private var pending_mints_entries : [(Text, MintRequest)] = [];
    private transient var pending_mints = HashMap.HashMap<Text, MintRequest>(100, Text.equal, Text.hash);
    private transient var pending_burns = HashMap.HashMap<Text, BurnRequest>(100, Text.equal, Text.hash);
    private var total_minted: Nat = 0;
    private var total_burned: Nat = 0;

    // Authorized minter (ecosystem owner)
    private let _authorizedMinter : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

    // ============== ICRC-1 STANDARD FUNCTIONS ==============
    
    /**
     * Get token metadata (ICRC-1)
     */
    public query func icrc1_metadata() : async [(Text, Metadata)] {
        [
            ("icrc1:name", #Text(name)),
            ("icrc1:symbol", #Text(symbol)),
            ("icrc1:decimals", #Nat(Nat8.toNat(decimals))),
            ("icrc1:fee", #Nat(fee)),
            ("icrc1:logo", #Text("https://polyglot.fi/assets/ckdoge-logo.png")),
            ("icrc1:description", #Text("Chain-Key Dogecoin - The first ckDOGE token on Internet Computer")),
            ("icrc1:max_memo_length", #Nat(80)),
            ("icrc1:max_accounts", #Nat(10_000_000))
        ]
    };

    /**
     * Get token name (ICRC-1)  
     */
    public query func icrc1_name() : async Text {
        name
    };

    /**
     * Get token symbol (ICRC-1)
     */
    public query func icrc1_symbol() : async Text {
        symbol
    };

    /**
     * Get token decimals (ICRC-1)
     */
    public query func icrc1_decimals() : async Nat8 {
        decimals
    };

    /**
     * Get transfer fee (ICRC-1)
     */
    public query func icrc1_fee() : async Nat {
        fee
    };

    /**
     * Get total supply (ICRC-1)
     */
    public query func icrc1_total_supply() : async Nat {
        total_supply
    };

    /**
     * Get account balance (ICRC-1)
     */
    public query func icrc1_balance_of(account: Account) : async Nat {
        let account_key = account_to_text(account);
        switch (balances.get(account_key)) {
            case (null) { 0 };
            case (?balance) { balance };
        }
    };

    /**
     * Transfer tokens (ICRC-1)
     */
    public shared(msg) func icrc1_transfer(args: TransferArgs) : async TransferResult {
        // Validate arguments
        if (args.amount == 0) {
            return #Err(#GenericError({ error_code = 1; message = "Amount must be greater than zero" }));
        };

        let _caller = Principal.toText(msg.caller);
        let from_account = { owner = msg.caller; subaccount = args.from_subaccount };
        let from_key = account_to_text(from_account);
        let to_key = account_to_text(args.to);

        // Check balance
        let from_balance = switch (balances.get(from_key)) {
            case (null) { 0 };
            case (?balance) { balance };
        };

        let total_amount = args.amount + fee;
        if (from_balance < total_amount) {
            return #Err(#InsufficientFunds({ balance = from_balance }));
        };

        // Execute transfer (safe due to balance check above)
        let new_from_balance = Nat.sub(from_balance, Nat.min(from_balance, total_amount));
        let to_balance = switch (balances.get(to_key)) {
            case (null) { 0 };
            case (?balance) { balance };
        };
        let new_to_balance = to_balance + args.amount;

        // Update balances
        balances.put(from_key, new_from_balance);
        balances.put(to_key, new_to_balance);

        // Record transaction
        transaction_count += 1;
        transactions.put(transaction_count, args);

        // Return transaction index
        #Ok(transaction_count)
    };

    // ============== CHAIN-KEY BRIDGE FUNCTIONS ==============
    
    /**
     * Mint ckDOGE from native DOGE deposit
     */
    public shared(msg) func mint_ckdoge(request: MintRequest) : async Result.Result<Nat, Text> {
        // Only authorized minter can mint
        if (msg.caller != _authorizedMinter) {
            return #err("Unauthorized: only authorized minter can mint ckDOGE");
        };
        let to_key = account_to_text(request.to);
        
        // Verify DOGE transaction (simplified - would verify via threshold ECDSA)
        if (Text.size(request.doge_txid) < 64) {
            return #err("Invalid DOGE transaction ID");
        };

        // Check for duplicate mint
        switch (pending_mints.get(request.doge_txid)) {
            case (?_existing) { return #err("DOGE transaction already processed") };
            case (null) { };
        };

        // Execute mint
        let current_balance = switch (balances.get(to_key)) {
            case (null) { 0 };
            case (?balance) { balance };
        };

        balances.put(to_key, current_balance + request.amount);
        total_supply += request.amount;
        total_minted += request.amount;

        // Record mint request
        pending_mints.put(request.doge_txid, request);

        #ok(request.amount)
    };

    /**
     * Burn ckDOGE to retrieve native DOGE
     */
    public shared(msg) func burn_ckdoge(request: BurnRequest) : async Result.Result<Text, Text> {
        let from_key = account_to_text(request.from);
        
        // Verify caller owns the account
        if (request.from.owner != msg.caller) {
            return #err("Unauthorized: can only burn from own account");
        };

        // Check balance
        let balance = switch (balances.get(from_key)) {
            case (null) { 0 };
            case (?bal) { bal };
        };

        if (balance < request.amount) {
            return #err("Insufficient balance for burn");
        };

        // Validate DOGE address format (simplified)
        if (not is_valid_doge_address(request.doge_address)) {
            return #err("Invalid Dogecoin address format");
        };

        // Execute burn
        balances.put(from_key, balance - request.amount);
        total_supply -= request.amount;
        total_burned += request.amount;

        // Generate burn ID
        let burn_id = "burn_" # Nat.toText(Int.abs(Time.now())) # "_" # Principal.toText(msg.caller);
        pending_burns.put(burn_id, request);

        #ok(burn_id)
    };

    /**
     * Get native DOGE address for ICP principal (via threshold ECDSA)
     */
    public func get_doge_address(owner: Principal) : async Text {
        // Simplified - in production would derive via threshold ECDSA
        "D" # Principal.toText(owner) # "DogecoinAddr"
    };

    /**
     * Get chain-key bridge statistics
     */
    public query func get_stats() : async ChainKeyStats {
        {
            total_supply = total_supply;
            total_minted = total_minted;
            total_burned = total_burned;
            pending_burns = pending_burns.size();
            btc_network = "mainnet"; // ckDOGE uses same infra as ckBTC
            fee_per_byte = 10; // Dogecoin fee rate
            min_confirmations = 6; // Dogecoin confirmation requirement
        }
    };

    // ============== HELPER FUNCTIONS ==============
    
    private func account_to_text(account: Account) : Text {
        Principal.toText(account.owner) # 
        (switch (account.subaccount) {
            case (null) { "" };
            case (?sub) { "#" # debug_show(sub) };
        })
    };

    private func is_valid_doge_address(address: Text) : Bool {
        // Simplified DOGE address validation
        Text.size(address) >= 34 and Text.size(address) <= 35 and 
        (Text.startsWith(address, #text("D")) or Text.startsWith(address, #text("A")))
    };

    // ============== SYSTEM FUNCTIONS ==============
    
    system func preupgrade() {
        balances_entries := _Iter.toArray(balances.entries());
        transactions_entries := _Iter.toArray(transactions.entries());
        pending_mints_entries := _Iter.toArray(pending_mints.entries());
        Debug.print("ckDOGE Ledger: Starting pre-upgrade");
    };

    system func postupgrade() {
        for ((k, v) in balances_entries.vals()) { balances.put(k, v) };
        for ((k, v) in transactions_entries.vals()) { transactions.put(k, v) };
        for ((k, v) in pending_mints_entries.vals()) { pending_mints.put(k, v) };
        balances_entries := [];
        transactions_entries := [];
        pending_mints_entries := [];
        Debug.print("ckDOGE Ledger: Completed post-upgrade. Total supply: " # Nat.toText(total_supply));
    };
}