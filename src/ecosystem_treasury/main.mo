import Principal "mo:base/Principal";
import HashMap "mo:base/HashMap";
import Result "mo:base/Result";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Option "mo:base/Option";
import Nat64 "mo:base/Nat64";
import Error "mo:base/Error";

/**
 * 🏦 ECOSYSTEM TREASURY CANISTER 🏦
 *
 * Central on-chain treasury for the Polyglot.fi ecosystem.
 * All ecosystem fees (ICP, ckBTC, POLY, etc.) are routed here.
 *
 * Architecture:
 * - Multi-token vault with ICRC-1 compatibility
 * - OWNER-only withdrawals and configuration
 * - Deposit tracking by source canister with full audit trail
 * - Balance queries for transparency
 * - Emergency functions for ecosystem management
 * - Dual actor interfaces for Candid-level type compatibility
 *
 * Token Interface Groups:
 *   Group A (lowercase ok/err via Motoko Result.Result):
 *     POLY, ckBTC, ckETH, ckUSDC, ckSOL, ckLTC, DOGNX, LTCNX
 *   Group B (uppercase Ok/Err via standard ICRC-1):
 *     ICP, ckDOGE, NEXUS AI, NEXUS Stable, Synapses
 *
 * Fee Collection Strategy (2026):
 * - Primary fee token: ICP (low friction, converts to cycles)
 * - Secondary: ckBTC/ckETH for DeFi operations
 * - POLY token reserved for governance/staking/discounts
 */
persistent actor EcosystemTreasury {

    // ============== TYPES ==============

    public type Account = {
        owner : Principal;
        subaccount : ?Blob;
    };

    public type TransferArgs = {
        from_subaccount : ?Blob;
        to : Account;
        amount : Nat;
        fee : ?Nat;
        memo : ?Blob;
        created_at_time : ?Nat64;
    };

    // Standard ICRC-1 TransferError (all ecosystem ledgers use this variant)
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

    // Normalized result used within treasury functions
    public type TransferResult = Result.Result<Nat, Text>;

    // Token interface classification
    public type TokenInterface = { #GroupA; #GroupB };

    public type TokenInfo = {
        symbol : Text;
        ledger : Principal;
        decimals : Nat8;
        iface : TokenInterface;
    };

    public type DepositRecord = {
        source : Principal;      // Which canister sent the deposit
        token : Principal;       // Which token was deposited
        amount : Nat;            // Amount deposited (raw units)
        timestamp : Int;         // IC time in nanoseconds
        memo : Text;             // Human-readable description
    };

    public type TreasuryStats = {
        totalDepositCount : Nat;
        authorizedDepositorCount : Nat;
        tokenTypesTracked : Nat;
        uptimeSince : Int;
    };

    // ============== CONSTANTS ==============

    // Ecosystem owner — the only principal that can withdraw or configure
    private let OWNER : Principal = Principal.fromText(
        "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
    );

    // ============== TOKEN REGISTRY ==============
    // All 13 ecosystem tokens with their interface group

    // --- Token Ledger Principals ---
    private let ICP_LEDGER     : Principal = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
    private let WLFI_LEDGER    : Principal = Principal.fromText("eqvoo-rqaaa-aaaan-q44qq-cai");
    private let POLY_LEDGER    : Principal = Principal.fromText("xn3rq-diaaa-aaaao-a4owa-cai");
    private let CKBTC_LEDGER   : Principal = Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai");
    private let CKETH_LEDGER   : Principal = Principal.fromText("h3t5n-waaaa-aaaan-qz5ua-cai");
    private let CKUSDC_LEDGER  : Principal = Principal.fromText("hvrqf-nqaaa-aaaan-qz5va-cai");
    private let CKSOL_LEDGER   : Principal = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai");
    private let CKDOGE_LEDGER  : Principal = Principal.fromText("7a67z-jqaaa-aaaan-qz7na-cai");
    private let CKLTC_LEDGER   : Principal = Principal.fromText("7syia-faaaa-aaaan-qz7oa-cai");
    private let DOGNX_LEDGER   : Principal = Principal.fromText("7h7zn-eiaaa-aaaan-qz7nq-cai");
    private let LTCNX_LEDGER   : Principal = Principal.fromText("7vzou-iyaaa-aaaan-qz7oq-cai");
    private let NEXUS_AI_LEDGER    : Principal = Principal.fromText("rpask-5qaaa-aaaan-q4h2q-cai");
    private let NEXUS_STABLE_LEDGER: Principal = Principal.fromText("rgdzw-lyaaa-aaaan-q4h3a-cai");
    private let SYNAPSES_LEDGER    : Principal = Principal.fromText("rbc7c-gaaaa-aaaan-q4h3q-cai");

    // Registry array: { symbol, ledger principal, decimals, interface group }
    private let TOKEN_REGISTRY : [TokenInfo] = [
        { symbol = "ICP";          ledger = ICP_LEDGER;          decimals = 8;   iface = #GroupB },
        { symbol = "WLFI";         ledger = WLFI_LEDGER;         decimals = 8;   iface = #GroupB },
        { symbol = "POLY";         ledger = POLY_LEDGER;         decimals = 8;   iface = #GroupA },
        { symbol = "ckBTC";        ledger = CKBTC_LEDGER;        decimals = 8;   iface = #GroupA },
        { symbol = "ckETH";        ledger = CKETH_LEDGER;        decimals = 18;  iface = #GroupA },
        { symbol = "ckUSDC";       ledger = CKUSDC_LEDGER;       decimals = 6;   iface = #GroupA },
        { symbol = "ckSOL";        ledger = CKSOL_LEDGER;        decimals = 9;   iface = #GroupA },
        { symbol = "ckDOGE";       ledger = CKDOGE_LEDGER;       decimals = 8;   iface = #GroupB },
        { symbol = "ckLTC";        ledger = CKLTC_LEDGER;        decimals = 8;   iface = #GroupA },
        { symbol = "DOGNX";        ledger = DOGNX_LEDGER;        decimals = 8;   iface = #GroupA },
        { symbol = "LTCNX";        ledger = LTCNX_LEDGER;        decimals = 8;   iface = #GroupA },
        { symbol = "NEXUS_AI";     ledger = NEXUS_AI_LEDGER;     decimals = 8;   iface = #GroupB },
        { symbol = "NEXUS_STABLE"; ledger = NEXUS_STABLE_LEDGER; decimals = 8;   iface = #GroupB },
        { symbol = "SYNAPSES";     ledger = SYNAPSES_LEDGER;     decimals = 8;   iface = #GroupB },
    ];

    // ============== ICRC-1 ACTOR INTERFACES ==============

    // Group A: Motoko Result.Result style — lowercase ok/err in Candid
    // Used by: POLY, ckBTC, ckETH, ckUSDC, ckSOL, ckLTC, DOGNX, LTCNX
    private type ICRC1ActorGroupA = actor {
        icrc1_transfer : (TransferArgs) -> async Result.Result<Nat, TransferError>;
        icrc1_balance_of : (Account) -> async Nat;
    };

    // Group B: Standard ICRC-1 style — uppercase Ok/Err in Candid
    // Used by: ICP, ckDOGE, NEXUS AI, NEXUS Stable, Synapses
    private type ICRC1ActorGroupB = actor {
        icrc1_transfer : (TransferArgs) -> async { #Ok : Nat; #Err : TransferError };
        icrc1_balance_of : (Account) -> async Nat;
    };

    // ============== STATE ==============

    // Deposit history (append-only audit log)
    private var depositLog : [DepositRecord] = [];
    private var totalDepositCount : Nat = 0;
    private var createdAt : Int = Time.now();

    // Authorized depositor canisters — ecosystem canisters that can register deposits
    private var authorizedDepositors : [Principal] = [];

    // Aggregated totals per token (Principal text → cumulative amount)
    private var tokenTotals_entries : [(Text, Nat)] = [];
    private transient var tokenTotals = HashMap.fromIter<Text, Nat>(
        tokenTotals_entries.vals(), 16,
        Text.equal, Text.hash
    );

    // Per-source deposit totals: "source:token" → cumulative amount
    private var sourceTotals_entries : [(Text, Nat)] = [];
    private transient var sourceTotals = HashMap.fromIter<Text, Nat>(
        sourceTotals_entries.vals(), 32,
        Text.equal, Text.hash
    );

    // ============== UPGRADE HOOKS ==============

    system func preupgrade() {
        tokenTotals_entries := Iter.toArray(tokenTotals.entries());
        sourceTotals_entries := Iter.toArray(sourceTotals.entries());
    };

    system func postupgrade() {
        tokenTotals_entries := [];
        sourceTotals_entries := [];
    };

    // ============== HELPERS ==============

    private func isOwner(caller : Principal) : Bool { caller == OWNER };

    private func isAuthorizedDepositor(caller : Principal) : Bool {
        caller == OWNER or
        Array.find<Principal>(authorizedDepositors, func(p) { p == caller }) != null
    };

    /// Look up token interface group from the registry
    private func getTokenInterface(ledger : Principal) : TokenInterface {
        for (info in TOKEN_REGISTRY.vals()) {
            if (info.ledger == ledger) return info.iface;
        };
        // Default to GroupA (most ecosystem canisters use Motoko Result)
        #GroupA
    };

    /// Format a TransferError variant into a readable string
    private func transferErrorToText(err : TransferError) : Text {
        switch (err) {
            case (#BadFee(e))             { "BadFee: expected " # Nat.toText(e.expected_fee) };
            case (#BadBurn(e))            { "BadBurn: min " # Nat.toText(e.min_burn_amount) };
            case (#InsufficientFunds(e))  { "InsufficientFunds: balance " # Nat.toText(e.balance) };
            case (#TooOld)                { "TooOld" };
            case (#CreatedInFuture(e))    { "CreatedInFuture: ledger_time " # Nat64.toText(e.ledger_time) };
            case (#Duplicate(e))          { "Duplicate: of " # Nat.toText(e.duplicate_of) };
            case (#TemporarilyUnavailable) { "TemporarilyUnavailable" };
            case (#GenericError(e))       { "GenericError(" # Nat.toText(e.error_code) # "): " # e.message };
        }
    };

    /// Universal ICRC-1 transfer — selects the correct actor interface based on token group
    private func doTransfer(
        tokenLedger : Principal,
        args : TransferArgs
    ) : async TransferResult {
        let iface = getTokenInterface(tokenLedger);

        switch (iface) {
            case (#GroupA) {
                // Motoko Result.Result style: lowercase ok/err
                let ledger : ICRC1ActorGroupA = actor(Principal.toText(tokenLedger));
                let result = await ledger.icrc1_transfer(args);
                switch (result) {
                    case (#ok(blockIdx))  { #ok(blockIdx) };
                    case (#err(tfErr))    { #err(transferErrorToText(tfErr)) };
                };
            };
            case (#GroupB) {
                // Standard ICRC-1 style: uppercase Ok/Err
                let ledger : ICRC1ActorGroupB = actor(Principal.toText(tokenLedger));
                let result = await ledger.icrc1_transfer(args);
                switch (result) {
                    case (#Ok(blockIdx))  { #ok(blockIdx) };
                    case (#Err(tfErr))    { #err(transferErrorToText(tfErr)) };
                };
            };
        }
    };

    /// Universal ICRC-1 balance query (icrc1_balance_of returns Nat for all groups)
    private func doBalanceOf(tokenLedger : Principal, account : Account) : async Nat {
        // Balance return type is just Nat — same for both groups
        let ledger : ICRC1ActorGroupA = actor(Principal.toText(tokenLedger));
        await ledger.icrc1_balance_of(account)
    };

    // ============== OWNER: CONFIGURATION ==============

    /// Add an ecosystem canister as an authorized depositor
    public shared(msg) func addAuthorizedDepositor(canister : Principal) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        if (Array.find<Principal>(authorizedDepositors, func(p) { p == canister }) != null) {
            return #err("Already authorized");
        };
        authorizedDepositors := Array.append(authorizedDepositors, [canister]);
        #ok()
    };

    /// Remove an authorized depositor
    public shared(msg) func removeAuthorizedDepositor(canister : Principal) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        authorizedDepositors := Array.filter<Principal>(authorizedDepositors, func(p) { p != canister });
        #ok()
    };

    /// Batch-add multiple authorized depositors at once
    public shared(msg) func addAuthorizedDepositors(canisters : [Principal]) : async Result.Result<Nat, Text> {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        var added : Nat = 0;
        for (c in canisters.vals()) {
            if (Array.find<Principal>(authorizedDepositors, func(p) { p == c }) == null) {
                authorizedDepositors := Array.append(authorizedDepositors, [c]);
                added += 1;
            };
        };
        #ok(added)
    };

    // ============== OWNER: WITHDRAWALS ==============

    /// Withdraw tokens from treasury to any account (OWNER only)
    public shared(msg) func withdraw(
        tokenLedger : Principal,
        to : Account,
        amount : Nat,
        memo : ?Text
    ) : async TransferResult {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");

        try {
            let memoBlob = switch (memo) {
                case (?m) { ?Text.encodeUtf8(m) };
                case null { ?Text.encodeUtf8("Treasury withdrawal") };
            };

            await doTransfer(tokenLedger, {
                from_subaccount = null;
                to = to;
                amount = amount;
                fee = null;
                memo = memoBlob;
                created_at_time = null;
            })
        } catch (error) {
            #err("Withdrawal error: " # Error.message(error))
        };
    };

    /// Withdraw to the OWNER's own account (convenience shortcut)
    public shared(msg) func withdrawToOwner(
        tokenLedger : Principal,
        amount : Nat
    ) : async TransferResult {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        await withdraw(tokenLedger, { owner = OWNER; subaccount = null }, amount, ?"Treasury → Owner withdrawal")
    };

    /// Withdraw a known token by symbol (e.g., "ICP", "POLY", "ckBTC")
    public shared(msg) func withdrawBySymbol(
        symbol : Text,
        to : Account,
        amount : Nat,
        memo : ?Text
    ) : async TransferResult {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        switch (lookupLedger(symbol)) {
            case (?ledger) { await withdraw(ledger, to, amount, memo) };
            case null { #err("Unknown token symbol: " # symbol) };
        }
    };

    /// Batch withdraw to multiple recipients (OWNER only)
    public shared(msg) func batchWithdraw(
        tokenLedger : Principal,
        transfers : [{ to : Account; amount : Nat; memo : ?Text }]
    ) : async Result.Result<{ succeeded : Nat; failed : Nat }, Text> {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");

        var succeeded : Nat = 0;
        var failed : Nat = 0;

        for (t in transfers.vals()) {
            try {
                let result = await doTransfer(tokenLedger, {
                    from_subaccount = null;
                    to = t.to;
                    amount = t.amount;
                    fee = null;
                    memo = switch (t.memo) {
                        case (?m) { ?Text.encodeUtf8(m) };
                        case null { ?Text.encodeUtf8("Treasury batch withdrawal") };
                    };
                    created_at_time = null;
                });
                switch (result) {
                    case (#ok(_)) { succeeded += 1 };
                    case (#err(_)) { failed += 1 };
                };
            } catch (_) { failed += 1 };
        };

        #ok({ succeeded; failed })
    };

    // ============== OWNER: CONVERT ICP → CYCLES ==============

    /// Burn ICP into cycles (self-sustaining ecosystem)
    /// Note: Requires the cycles-minting canister integration
    public shared(msg) func convertICPtoCycles(_amount : Nat) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");
        // TODO: Implement ICP → cycles conversion via CMC
        // This would call the Cycles Minting Canister to top up canisters
        #err("Not yet implemented — requires CMC integration")
    };

    // ============== DEPOSIT TRACKING ==============

    /// Register a deposit from an authorized ecosystem canister.
    /// Call this AFTER transferring tokens to the treasury's principal.
    public shared(msg) func registerDeposit(
        token : Principal,
        amount : Nat,
        memo : Text
    ) : async Result.Result<(), Text> {
        if (not isAuthorizedDepositor(msg.caller)) {
            return #err("Unauthorized: Not an authorized depositor");
        };

        let record : DepositRecord = {
            source = msg.caller;
            token = token;
            amount = amount;
            timestamp = Time.now();
            memo = memo;
        };

        depositLog := Array.append(depositLog, [record]);
        totalDepositCount += 1;

        // Update per-token totals
        let tokenKey = Principal.toText(token);
        let currentToken = Option.get(tokenTotals.get(tokenKey), 0);
        tokenTotals.put(tokenKey, currentToken + amount);

        // Update per-source totals
        let sourceKey = Principal.toText(msg.caller) # ":" # tokenKey;
        let currentSource = Option.get(sourceTotals.get(sourceKey), 0);
        sourceTotals.put(sourceKey, currentSource + amount);

        #ok()
    };

    // ============== QUERIES: BALANCES ==============

    /// Look up a ledger principal by token symbol
    private func lookupLedger(symbol : Text) : ?Principal {
        for (info in TOKEN_REGISTRY.vals()) {
            if (info.symbol == symbol) return ?info.ledger;
        };
        null
    };

    /// Get the treasury's live balance of a specific token
    public func getBalance(tokenLedger : Principal) : async Nat {
        let self = Principal.fromActor(EcosystemTreasury);
        await doBalanceOf(tokenLedger, { owner = self; subaccount = null })
    };

    /// Get balance by token symbol (e.g., "ICP", "POLY", "ckBTC")
    public func getBalanceBySymbol(symbol : Text) : async Result.Result<Nat, Text> {
        switch (lookupLedger(symbol)) {
            case (?ledger) { #ok(await getBalance(ledger)) };
            case null { #err("Unknown token symbol: " # symbol) };
        }
    };

    /// Get ICP balance specifically
    public func getICPBalance() : async Nat {
        await getBalance(ICP_LEDGER)
    };

    /// Get ALL known token balances in one call
    public func getAllBalances() : async [{ symbol : Text; ledger : Principal; balance : Nat }] {
        var results : [{ symbol : Text; ledger : Principal; balance : Nat }] = [];
        let self = Principal.fromActor(EcosystemTreasury);

        for (info in TOKEN_REGISTRY.vals()) {
            try {
                let bal = await doBalanceOf(info.ledger, { owner = self; subaccount = null });
                results := Array.append(results, [{
                    symbol = info.symbol;
                    ledger = info.ledger;
                    balance = bal;
                }]);
            } catch (_) {
                results := Array.append(results, [{
                    symbol = info.symbol;
                    ledger = info.ledger;
                    balance = 0;
                }]);
            };
        };
        results
    };

    /// Get the token registry (list all known tokens with metadata)
    public query func getTokenRegistry() : async [TokenInfo] { TOKEN_REGISTRY };

    /// Get all tracked cumulative deposit totals per token
    public query func getDepositTotals() : async [(Text, Nat)] {
        Iter.toArray(tokenTotals.entries())
    };

    /// Get deposit totals per source canister
    public query func getSourceTotals() : async [(Text, Nat)] {
        Iter.toArray(sourceTotals.entries())
    };

    // ============== QUERIES: AUDIT LOG ==============

    /// Get recent deposit records (newest first)
    public query func getRecentDeposits(limit : Nat) : async [DepositRecord] {
        let total = depositLog.size();
        if (total == 0) return [];
        let count = Nat.min(limit, total);
        let start = total - count;
        Array.tabulate<DepositRecord>(count, func(i) { depositLog[start + i] })
    };

    /// Get deposit records in a range
    public query func getDeposits(offset : Nat, limit : Nat) : async {
        records : [DepositRecord];
        total : Nat;
    } {
        let total = depositLog.size();
        if (offset >= total) return { records = []; total };
        let end = Nat.min(offset + limit, total);
        let count = end - offset;
        {
            records = Array.tabulate<DepositRecord>(count, func(i) { depositLog[offset + i] });
            total;
        }
    };

    // ============== QUERIES: STATUS ==============

    /// Get treasury statistics
    public query func getStats() : async TreasuryStats {
        {
            totalDepositCount;
            authorizedDepositorCount = authorizedDepositors.size();
            tokenTypesTracked = tokenTotals.size();
            uptimeSince = createdAt;
        }
    };

    /// List all authorized depositors
    public query func getAuthorizedDepositors() : async [Principal] { authorizedDepositors };

    /// Get the owner principal (public knowledge)
    public query func getOwner() : async Principal { OWNER };

    /// Get the treasury's own principal (for configuring other canisters)
    public query func getTreasuryPrincipal() : async Principal {
        Principal.fromActor(EcosystemTreasury)
    };

    /// Health check — returns key info for monitoring
    public query func healthCheck() : async {
        owner : Principal;
        self : Principal;
        depositorCount : Nat;
        totalDeposits : Nat;
        tokenTypes : Nat;
    } {
        {
            owner = OWNER;
            self = Principal.fromActor(EcosystemTreasury);
            depositorCount = authorizedDepositors.size();
            totalDeposits = totalDepositCount;
            tokenTypes = tokenTotals.size();
        }
    };

    // ============== EMERGENCY ==============

    /// Emergency: transfer all of a token out to OWNER (circuit breaker)
    public shared(msg) func emergencyDrain(tokenLedger : Principal) : async TransferResult {
        if (not isOwner(msg.caller)) return #err("Unauthorized: Owner only");

        let self = Principal.fromActor(EcosystemTreasury);
        let balance = await doBalanceOf(tokenLedger, { owner = self; subaccount = null });

        if (balance == 0) return #err("Nothing to drain — balance is 0");

        // Leave 10000 units to cover potential fees
        let drainAmount = if (balance > 10000) { balance - 10000 } else { balance };

        try {
            await doTransfer(tokenLedger, {
                from_subaccount = null;
                to = { owner = OWNER; subaccount = null };
                amount = drainAmount;
                fee = null;
                memo = ?Text.encodeUtf8("EMERGENCY DRAIN");
                created_at_time = null;
            })
        } catch (error) {
            #err("Emergency drain failed: " # Error.message(error))
        };
    };

    /// Emergency: drain ALL known tokens to OWNER at once
    public shared(msg) func emergencyDrainAll() : async [{ symbol : Text; result : TransferResult }] {
        if (not isOwner(msg.caller)) return [{
            symbol = "AUTH";
            result = #err("Unauthorized: Owner only");
        }];

        var results : [{ symbol : Text; result : TransferResult }] = [];

        for (info in TOKEN_REGISTRY.vals()) {
            try {
                let r = await emergencyDrain(info.ledger);
                results := Array.append(results, [{ symbol = info.symbol; result = r }]);
            } catch (error) {
                results := Array.append(results, [{
                    symbol = info.symbol;
                    result = #err("Drain failed: " # Error.message(error));
                }]);
            };
        };
        results
    };
};
