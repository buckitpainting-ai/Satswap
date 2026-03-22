import Array     "mo:base/Array";
import Blob      "mo:base/Blob";
import Buffer    "mo:base/Buffer";
import Char      "mo:base/Char";
import Cycles    "mo:base/ExperimentalCycles";
import Debug     "mo:base/Debug";
import Error     "mo:base/Error";
import Int       "mo:base/Int";
import Iter      "mo:base/Iter";
import Nat       "mo:base/Nat";
import Nat8      "mo:base/Nat8";
import Nat32     "mo:base/Nat32";
import Nat64     "mo:base/Nat64";
import Option    "mo:base/Option";
import Principal "mo:base/Principal";
import Result    "mo:base/Result";
import Text      "mo:base/Text";
import Time      "mo:base/Time";
import Timer     "mo:base/Timer";
import Sol       "SolanaTransaction";

/// Sol Token Creator on Internet Computer — Platform Backend
/// Handles token creation payments, ICP canister deployment, treasury routing,
/// and SPL token registry via crosschain_indexer_canister.
persistent actor SolTokenPlatform {

    // ====================================================================
    // TYPES
    // ====================================================================

    public type Tier = { #Starter; #Standard; #Premium };

    public type PaymentToken = {
        #ICP; #ckSOL; #ckBTC; #ckUSDC; #ckETH;
        #NEXUS_AI; #NEXUS_STABLE; #POLY; #SYNAPSES;
    };

    public type TokenMeta = {
        name          : Text;
        symbol        : Text;
        totalSupply   : Nat;
        decimals      : Nat8;
        description   : Text;
        websiteUrl    : Text;
        twitterHandle : Text;
        telegramLink  : Text;
        discordLink   : Text;
        logoUrl       : Text;
    };

    public type TokenRecord = {
        id                 : Nat;
        meta               : TokenMeta;
        tier               : Tier;
        creatorPrincipal   : Principal;
        solMintAddress     : Text;
        icpCanisterId      : ?Principal;   // null for Starter
        zenswapListed      : Bool;
        createdAt          : Int;
        paymentToken       : PaymentToken;
        paymentAmountRaw   : Nat;          // raw token units collected
    };

    public type CreatorSettings = {
        transferFeeBps : Nat;       // ledger transfer fee in basis points (0 = free)
        buyFeeBps      : Nat;       // extra platform fee on marketplace buys (0 = none)
        sellFeeBps     : Nat;       // extra platform fee on marketplace sells (0 = none)
        feeRecipient   : Principal; // who receives the creator portion of fees
        locked         : Bool;      // once true, settings cannot be changed
    };

    public type TicketStatus = { #Open; #InProgress; #Resolved };
    public type SupportTicket = {
        id         : Nat;
        caller     : Principal;
        subject    : Text;
        message    : Text;
        tokenId    : ?Nat;
        status     : TicketStatus;
        createdAt  : Int;
        adminNotes : Text;
    };

    public type FeeQuote = {
        paymentToken : PaymentToken;
        amount       : Nat;              // raw units of the payment token
        usdCents     : Nat;              // approximate USD value × 100
        validForSecs : Nat;
    };

    public type CreateResult = { #ok : TokenRecord; #err : Text };

    // ====================================================================
    // TYPES — MARKETPLACE
    // ====================================================================

    /// An on-chain listing: creator deposits ICP-side tokens and sets a price per unit.
    /// Works for Standard / Premium tokens only (need an ICRC-1 ledger to escrow).
    /// Listing fee = max(listingValue * LIST_FEE_BPS / 10000, LIST_FEE_MIN_E8S) ICP.
    public type Listing = {
        id               : Nat;
        tokenId          : Nat;           // references TokenRecord.id
        seller           : Principal;
        tokenLedger      : Principal;     // the ICRC-1 canister holding the listed token
        tokensDeposited  : Nat;           // total raw token units deposited into escrow
        tokensRemaining  : Nat;           // units still available for purchase
        pricePerUnitE8s  : Nat;           // ICP e8s per 1 display token (10^token decimals raw units)
        listedAt         : Int;           // Time.now() ns timestamp
        active           : Bool;
        totalIcpRaised   : Nat;           // cumulative ICP e8s received from buyers
        tradeCount       : Nat;
    };

    /// A single completed trade.
    public type Trade = {
        id          : Nat;
        listingId   : Nat;
        buyer       : Principal;
        tokenAmount : Nat;               // raw token units purchased
        icpPaid     : Nat;               // total ICP e8s paid by buyer
        platformFee : Nat;               // ICP e8s kept by platform (1%)
        timestamp   : Int;
    };

    public type ListResult   = { #ok : Listing; #err : Text };
    public type BuyResult    = { #ok : Trade;   #err : Text };
    public type DelistResult = Result.Result<Nat, Text>; // returns tokens returned

    // ====================================================================
    // PRINCIPALS & CONFIGURATION
    // ====================================================================

    private let OWNER : Principal =
        Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

    private let TREASURY : Principal =
        Principal.fromText("mauj5-iiaaa-aaaan-q4rja-cai");

    private let CROSSCHAIN_INDEXER : Principal =
        Principal.fromText("hsqwr-aiaaa-aaaan-qz5vq-cai");

    private let CMC : Principal =
        Principal.fromText("rkp4c-7iaaa-aaaaa-aaaca-cai");

    // Ledger principals
    private let ICP_LEDGER      : Principal = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
    private let CKUSDC_LEDGER   : Principal = Principal.fromText("hvrqf-nqaaa-aaaan-qz5va-cai");
    private let CKSOL_LEDGER    : Principal = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai");
    private let CKBTC_LEDGER    : Principal = Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai");
    private let CKETH_LEDGER    : Principal = Principal.fromText("h3t5n-waaaa-aaaan-qz5ua-cai");
    private let NEXUS_AI_LEDGER : Principal = Principal.fromText("rpask-5qaaa-aaaan-q4h2q-cai");
    private let NEXUS_ST_LEDGER : Principal = Principal.fromText("rgdzw-lyaaa-aaaan-q4h3a-cai");
    private let POLY_LEDGER     : Principal = Principal.fromText("xn3rq-diaaa-aaaao-a4owa-cai");
    private let SYNAPSES_LEDGER : Principal = Principal.fromText("rbc7c-gaaaa-aaaan-q4h3q-cai");

    // Cycles allocated to each new ICRC-1 ledger canister.
    // IC requires a minimum 500B fee to create a canister; send 1.5T total:
    //   500B creation fee + 1T remaining to cover WASM install_code cost.
    private let LEDGER_INIT_CYCLES : Nat = 1_500_000_000_000; // 1.5T cycles

    // ICP ledger fee
    private let ICP_FEE_E8S : Nat = 10_000;

    // Tier prices in USD cents ($25 = 2500, $65 = 6500, $130 = 13000)
    private let STARTER_USD_CENTS  : Nat = 2_500;
    private let STANDARD_USD_CENTS : Nat = 6_500;
    private let PREMIUM_USD_CENTS  : Nat = 13_000;
    private let ZENSWAP_USD_CENTS  : Nat = 6_500;

    // Treasury receives 85% of fee; 15% stays in platform for cycle operations
    private let TREASURY_BPS : Nat = 8_500;

    // ── Solana on-chain mint creation ──────────────────────────────────────
    // Schnorr key name: "key_1" on mainnet, "dfx_test_key" locally.
    private let SCHNORR_KEY_NAME : Text = "key_1";

    // Solana mainnet JSON-RPC endpoint (public, no API key needed for low volume).
    private let SOLANA_RPC_URL : Text = "https://api.mainnet-beta.solana.com";

    // Minimum lamports to make an 82-byte SPL mint account rent-exempt.
    // = accountSize(82) × epochsPerYear × lamportsPerBytePerEpoch × safetyFactor
    // Conservative value taken from `spl-token create-token` output (~0.00145 SOL).
    private let SOL_MINT_RENT_LAMPORTS : Nat64 = 1_461_600;

    // Cycles reserved for each http_request outcall.
    // 3B covers the per-byte fee on the largest (34-node) Application subnets
    // with room to spare.  ~0.003 ICP per Solana RPC call — acceptable.
    private let HTTP_OUTCALL_CYCLES : Nat = 3_000_000_000;  // 3B

    // Cycles reserved for each sign_with_schnorr call (Ed25519, key_1 mainnet).
    private let SCHNORR_SIGN_CYCLES  : Nat = 30_000_000_000; // 30B

    // Marketplace fee config
    // Listing fee = proportional: LIST_FEE_BPS basis points of (tokens × pricePerUnit)
    // Enforces a minimum so even cheap tokens pay a fair listing cost.
    private let LIST_FEE_BPS     : Nat = 10;          // 0.10% of listing value
    private let LIST_FEE_MIN_E8S : Nat = 100_000_000; // 1 ICP minimum (~$10)

    /// Integer power of 10 (for decimal scaling).
    private func _pow10(n : Nat8) : Nat {
        var result : Nat = 1;
        var i : Nat8 = 0;
        while (i < n) { result *= 10; i += 1 };
        result
    };
    private let TRADE_FEE_BPS    : Nat = 100;          // 1% platform cut per trade
    // When a listing raises this much ICP, it auto-graduates to Zenswap
    private let GRAD_THRESHOLD_E8S : Nat = 50_000_000_000; // 500 ICP (~$5 000)

    // ====================================================================
    // HTTP-OUTCALL & THRESHOLD-SCHNORR TYPES
    // ====================================================================

    type HttpHeader   = { name : Text; value : Text };
    type HttpResponse = { status : Nat; headers : [HttpHeader]; body : Blob };
    type TransformArgs = { response : HttpResponse; context : Blob };

    // ====================================================================
    // ACTOR INTERFACES
    // ====================================================================

    type ICRC1Account = { owner : Principal; subaccount : ?Blob };
    type ICRC1TransferArgs = {
        from_subaccount : ?Blob;
        to              : ICRC1Account;
        amount          : Nat;
        fee             : ?Nat;
        memo            : ?Blob;
        created_at_time : ?Nat64;
    };
    type ICRC2TransferFromArgs = {
        spender_subaccount : ?Blob;
        from               : ICRC1Account;
        to                 : ICRC1Account;
        amount             : Nat;
        fee                : ?Nat;
        memo               : ?Blob;
        created_at_time    : ?Nat64;
    };
    // ICRC-1/2 result for Rust-based ledgers (NNS ICP, ck-tokens) — uppercase Ok/Err
    type ICRC1TransferResult = { #Ok : Nat; #Err : { #InsufficientFunds : { balance : Nat }; #GenericError : { error_code : Nat; message : Text }; #TemporarilyUnavailable; #BadBurn : { min_burn_amount : Nat }; #Duplicate : { duplicate_of : Nat }; #BadFee : { expected_fee : Nat }; #CreatedInFuture : { ledger_time : Nat64 }; #TooOld } };

    // ICRC-1/2 result for Motoko-based spl_token_ledger_template canisters — lowercase ok/err
    type MotokoTransferResult = { #ok : Nat; #err : { #InsufficientFunds : { balance : Nat }; #GenericError : { error_code : Nat; message : Text }; #TemporarilyUnavailable; #BadBurn : { min_burn_amount : Nat }; #Duplicate : { duplicate_of : Nat }; #BadFee : { expected_fee : Nat }; #CreatedInFuture : { ledger_time : Nat64 }; #TooOld; #AllowanceChanged : { current_allowance : Nat }; #Expired : { ledger_time : Nat64 } } };

    private func ledgerActor(p : Principal) : actor {
        icrc1_balance_of    : (ICRC1Account) -> async Nat;
        icrc1_transfer      : (ICRC1TransferArgs) -> async ICRC1TransferResult;
        icrc2_transfer_from : (ICRC2TransferFromArgs) -> async ICRC1TransferResult;
        icrc1_fee           : () -> async Nat;
    } { actor(Principal.toText(p)) };

    // Actor for platform-created Motoko token canisters (spl_token_ledger_template).
    // These return Result.Result<Nat, E> which compiles to lowercase #ok/#err.
    private func motokoLedgerActor(p : Principal) : actor {
        icrc1_balance_of    : (ICRC1Account) -> async Nat;
        icrc1_transfer      : (ICRC1TransferArgs) -> async MotokoTransferResult;
        icrc2_transfer_from : (ICRC2TransferFromArgs) -> async MotokoTransferResult;
        icrc1_fee           : () -> async Nat;
    } { actor(Principal.toText(p)) };

    private let treasuryActor : actor {
        registerDeposit : (Principal, Nat, Text) -> async Result.Result<(), Text>;
    } = actor(Principal.toText(TREASURY));

    private let crosschainIndexer : actor {
        registerSplToken : (Text, Text, Text, Nat8, Text) -> async { #ok : Principal; #err : Text };
    } = actor(Principal.toText(CROSSCHAIN_INDEXER));

    private let cmcActor : actor {
        notify_top_up               : ({ canister_id : Principal; block_index : Nat64 }) -> async { #Ok : Nat; #Err : { #Refunded : { block_index : ?Nat64; reason : Text }; #InvalidTransaction : Text; #NotificationAlreadyProcessed; #Subscribed : { subscriber : Principal }; #TransactionTooOld : Nat64; #Other : { error_message : Text; error_code : Nat64 } } };
        get_icp_xdr_conversion_rate : () -> async { data : { timestamp_seconds : Nat64; xdr_permyriad_per_icp : Nat64 } };
    } = actor(Principal.toText(CMC));

    // Original mgmtCanister — only the 3 methods used before the Schnorr/HTTP
    // additions.  This type MUST stay bit-for-bit identical to the previously
    // deployed stable snapshot so upgrades succeed without data loss.
    private let mgmtCanister : actor {
        create_canister  : ({ settings : ?{ controllers : ?[Principal]; compute_allocation : ?Nat; memory_allocation : ?Nat; freezing_threshold : ?Nat } }) -> async { canister_id : Principal };
        install_code     : ({ mode : { #install; #reinstall; #upgrade }; canister_id : Principal; wasm_module : Blob; arg : Blob }) -> async ();
        canister_status  : ({ canister_id : Principal }) -> async { cycles : Nat; status : { #running; #stopping; #stopped }; memory_size : Nat; idle_cycles_burned_per_day : Nat };
    } = actor "aaaaa-aa";

    // icApi() returns a *local* (non-stable) actor reference to the IC management
    // canister with the Schnorr + HTTPS-outcall methods added in this version.
    // Being a function rather than a let, it is NOT serialised as a stable
    // variable — so changing its type in future upgrades is always safe.
    private func icApi() : actor {
        schnorr_public_key : ({
            canister_id     : ?Principal;
            derivation_path : [Blob];
            key_id          : { algorithm : { #ed25519; #bip340secp256k1 }; name : Text };
        }) -> async { public_key : Blob; chain_code : Blob };
        sign_with_schnorr : ({
            message         : Blob;
            derivation_path : [Blob];
            key_id          : { algorithm : { #ed25519; #bip340secp256k1 }; name : Text };
            aux             : ?{ #random_bytes : Blob };
        }) -> async { signature : Blob };
        http_request : ({
            url                : Text;
            max_response_bytes : ?Nat64;
            method             : { #get; #head; #post };
            headers            : [HttpHeader];
            body               : ?Blob;
            transform          : ?{ function : shared query (TransformArgs) -> async HttpResponse; context : Blob };
        }) -> async HttpResponse;
        deposit_cycles : ({ canister_id : Principal }) -> async ();
    } { actor "aaaaa-aa" };

    // ====================================================================
    // STATE
    // ====================================================================

    private var tokenCounter  : Nat          = 0;
    private var tokenRecords  : [TokenRecord] = [];

    /// Price table: usd_cents → units of each payment token
    /// Key: PaymentToken variant tag as Text ("ICP","ckUSDC","ckSOL",...)
    /// Value: units per 100 USD cents (i.e., units per $1)
    ///   ICP @ $10 → 1 ICP = 1e8 e8s → $1 = 1e8/10 = 10_000_000 e8s
    ///   ckUSDC (6 dec) @ $1 → $1 = 1_000_000 units
    ///   ckSOL (9 dec) @ $150 → $1 = 1e9/150 = 6_666_667 units
    private var priceTable : [(Text, Nat)] = [
        ("ICP",         10_000_000),  // $1 = ~0.1 ICP at $10/ICP — admin updates this
        ("ckUSDC",       1_000_000),  // $1 = 1 ckUSDC (6 dec, stablecoin)
        ("ckSOL",        6_666_667),  // $1 = ~0.0067 SOL at $150/SOL (9 dec)
        ("ckBTC",            1_000),  // $1 = ~0.00001 BTC at $100k/BTC (8 dec)
        ("ckETH",    400_000_000_000),// $1 = ~4e11 wei at $2500/ETH (18 dec)
        ("NEXUS_AI",     5_000_000),  // $1 = 5 NEXUS AI at $0.20/token (6 dec)
        ("NEXUS_STABLE", 1_000_000),  // $1 = 1 NEXUS STABLE — stablecoin (6 dec)
        ("POLY",        50_000_000),  // $1 = 50 POLY at $0.02/token (6 dec)
        ("SYNAPSES",     2_000_000),  // $1 = 2 SYNAPSES at $0.50/token (6 dec)
    ];

    /// SPL template WASM — uploaded by admin, used to deploy ICRC-1 ledger canisters
    private var splTemplateWasm : Blob = Blob.fromArray([]);

    /// Cached XDR/ICP rate for cycle conversion estimates
    private var cachedXdrRate : Nat64 = 30_000; // default ~3 XDR/ICP

    // Marketplace state
    private var listingCounter : Nat     = 0;
    private var listings       : [Listing] = [];
    private var tradeCounter   : Nat     = 0;
    private var trades         : [Trade]   = [];

    // Creator fee settings per token (tokenId → CreatorSettings)
    private var creatorSettingsMap : [(Nat, CreatorSettings)] = [];

    // USD-pegged listing prices: listingId → nanodollars per display token
    // (1 nanodollar = $0.000000001 USD).
    // Example: $0.000001 per token = 1_000 nanodollars.
    // Recalculated every 5 min by refreshXdrRate() using the live ICP/XDR rate.
    private var listingUsdPegs : [(Nat, Nat)] = [];

    // Metaplex metadata PDA per token (tokenId → base58 PDA address)
    private var metadataPdaMap : [(Nat, Text)] = [];

    // Support tickets
    private var supportTickets : [SupportTicket] = [];
    private var ticketCounter  : Nat = 0;

    // Cached platform Solana public key (32 raw bytes).
    // Populated on first use and persisted across upgrades.
    private var platformSolPubkey : ?[Nat8] = null;

    // cachedSolBlockhash kept as [Nat8] — matches the previously-deployed
    // stable type so upgrades succeed without data loss.
    private var cachedSolBlockhash : [Nat8] = [];

    // Cached blockhash as base58 Text (new variable, any type allowed).
    // Set by setManualBlockhash() or the 20s timer.
    private var cachedBlockhashB58 : ?Text = null;
    private var cachedBlockhashAt  : Int   = 0;

    // ====================================================================
    // HELPERS
    // ====================================================================

    private func isOwner(caller : Principal) : Bool { caller == OWNER };

    // ====================================================================
    // HTTP OUTCALL TRANSFORM (strips non-deterministic response headers so
    // all replicas agree on the same response body during consensus).
    // ====================================================================

    // Generic transform — strips headers only (used as fallback).
    public query func httpTransform(raw : TransformArgs) : async HttpResponse {
        { raw.response with headers = [] }
    };

    /// Owner-only: directly set the cached Solana blockhash fetched externally.
    /// Use this instead of refreshSolanaBlockhash() to avoid HTTP-outcall
    /// consensus issues (different replicas see different slots).
    /// Fetch with:
    ///   curl -s -X POST https://api.mainnet-beta.solana.com \
    ///     -H "Content-Type: application/json" \
    ///     -d '{"jsonrpc":"2.0","id":1,"method":"getLatestBlockhash","params":[{"commitment":"finalized"}]}'
    public shared(msg) func setManualBlockhash(blockhash : Text) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        if (Text.size(blockhash) < 32) { return #err("Blockhash too short") };
        cachedBlockhashB58 := ?blockhash;
        cachedBlockhashAt  := Time.now();
        #ok()
    };

    // Blockhash transform — extract ONLY the blockhash string so that
    // all replicas produce byte-identical output even if Solana nodes return
    // different slot numbers, apiVersions, or lastValidBlockHeight values.
    public query func blockHashTransform(raw : TransformArgs) : async HttpResponse {
        let bodyText = switch (Text.decodeUtf8(raw.response.body)) {
            case null  { "" };
            case (?t)  t;
        };
        let normalized = switch (Sol.jsonExtractString(bodyText, "blockhash")) {
            case null  { "{\"result\":{\"value\":{\"blockhash\":\"\"}}}" };
            case (?h)  { "{\"result\":{\"value\":{\"blockhash\":\"" # h # "\"}}}" };
        };
        { status = raw.response.status; headers = []; body = Text.encodeUtf8(normalized) }
    };

    // SendTransaction transform — return a FIXED constant body regardless of
    // what Solana's RPC replies.  Different Solana nodes behind the load-balancer
    // can return different responses (success sig vs "already processed" vs rate
    // limit) for the same transaction, which caused 5-vs-5 consensus splits.
    // Since the SPL mint address is derived deterministically from threshold
    // Schnorr keys (not from the RPC reply), we don't need to read Solana's
    // response — we just need all 13 replicas to agree on *something*.
    public query func sendTxTransform(raw : TransformArgs) : async HttpResponse {
        ignore raw; // suppress unused-variable warning
        { status = 200; headers = []; body = Text.encodeUtf8("{\"r\":\"ok\"}") }
    };

    // Debug-only transform: strips headers but preserves the full Solana RPC
    // response body so callers can read the actual error / result.
    // NOT used in production paths (those use sendTxTransform for consensus safety).
    public query func passthruTransform(raw : TransformArgs) : async HttpResponse {
        { status = raw.response.status; headers = []; body = raw.response.body }
    };

    private func tierUsdCents(tier : Tier) : Nat {
        switch (tier) {
            case (#Starter)  { STARTER_USD_CENTS  };
            case (#Standard) { STANDARD_USD_CENTS };
            case (#Premium)  { PREMIUM_USD_CENTS  };
        }
    };

    private func tokenKey(t : PaymentToken) : Text {
        switch (t) {
            case (#ICP)          "ICP";
            case (#ckSOL)        "ckSOL";
            case (#ckBTC)        "ckBTC";
            case (#ckUSDC)       "ckUSDC";
            case (#ckETH)        "ckETH";
            case (#NEXUS_AI)     "NEXUS_AI";
            case (#NEXUS_STABLE) "NEXUS_STABLE";
            case (#POLY)         "POLY";
            case (#SYNAPSES)     "SYNAPSES";
        }
    };

    private func ledgerPrincipal(t : PaymentToken) : Principal {
        switch (t) {
            case (#ICP)          ICP_LEDGER;
            case (#ckSOL)        CKSOL_LEDGER;
            case (#ckBTC)        CKBTC_LEDGER;
            case (#ckUSDC)       CKUSDC_LEDGER;
            case (#ckETH)        CKETH_LEDGER;
            case (#NEXUS_AI)     NEXUS_AI_LEDGER;
            case (#NEXUS_STABLE) NEXUS_ST_LEDGER;
            case (#POLY)         POLY_LEDGER;
            case (#SYNAPSES)     SYNAPSES_LEDGER;
        }
    };

    private func unitsPerDollar(t : PaymentToken) : Nat {
        let key = tokenKey(t);
        for ((k, v) in priceTable.vals()) {
            if (k == key) { return v };
        };
        10_000_000 // fallback: treat as ICP
    };

    private func feeAmount(tier : Tier, token : PaymentToken) : Nat {
        let usdCents    = tierUsdCents(tier);
        let unitsPerUsd = unitsPerDollar(token);
        // amount = (usdCents / 100) * unitsPerUsd
        usdCents * unitsPerUsd / 100
    };

    /// Convert a Principal to a 32-byte subaccount blob (for CMC topology)
    private func principalToSubaccount(p : Principal) : Blob {
        let bytes = Blob.toArray(Principal.toBlob(p));
        let padded = Array.tabulate<Nat8>(32, func(i) {
            if (i == 0) { Nat8.fromNat(bytes.size()) }
            else if (i <= bytes.size()) { bytes[i - 1] }
            else { 0 }
        });
        Blob.fromArray(padded)
    };

    // ====================================================================
    // PUBLIC: FEE QUOTES
    // ====================================================================

    /// Get the exact fee amount for a given tier and payment token.
    public query func quoteFee(tier : Tier, token : PaymentToken) : async FeeQuote {
        {
            paymentToken = token;
            amount       = feeAmount(tier, token);
            usdCents     = tierUsdCents(tier);
            validForSecs = 300; // prices valid for 5 minutes
        }
    };

    /// Get all quotes for a tier (all payment tokens at once, for the wizard UI).
    public query func quoteAllTokens(tier : Tier) : async [FeeQuote] {
        let tokens : [PaymentToken] = [
            #ICP, #ckUSDC, #ckSOL, #ckBTC, #ckETH,
            #NEXUS_AI, #NEXUS_STABLE, #POLY, #SYNAPSES
        ];
        Array.map<PaymentToken, FeeQuote>(tokens, func(t) {
            {
                paymentToken = t;
                amount       = feeAmount(tier, t);
                usdCents     = tierUsdCents(tier);
                validForSecs = 300;
            }
        })
    };

    // ====================================================================
    // PUBLIC: TOKEN CREATION (TWO-PHASE)
    // ====================================================================

    /// Create token record, pull ICRC-2 payment, mint the SPL token on Solana,
    /// and deploy the ICP ICRC-1 ledger canister.
    ///
    /// Prerequisites:
    ///   - Caller has called `approve(sol_token_platform_canister, feeAmount)` on the
    ///     selected token's ledger (ICRC-2 approve).
    ///   - For Standard/Premium: splTemplateWasm must have been uploaded by admin.
    ///
    /// The Solana SPL mint is created on-chain automatically by the platform
    /// using ICP threshold Ed25519 signatures — no need for the user to create
    /// the SPL token themselves.
    ///
    /// mintAuthority (optional): the user's Solana wallet address (base58).
    ///   If provided, that wallet will be set as the SPL mint authority so the
    ///   user can call MintTo directly from their Solana wallet.  If omitted,
    ///   the platform treasury key is the mint authority.
    public shared(msg) func createToken(
        meta           : TokenMeta,
        tier           : Tier,
        paymentToken   : PaymentToken,
        mintAuthority  : ?Text,
        metadataPdaB58 : ?Text,   // optional: auto-create Metaplex metadata after SPL mint
    ) : async CreateResult {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous callers not allowed") };

        // Validate metadata
        if (Text.size(meta.name)   == 0) { return #err("Token name required") };
        if (Text.size(meta.symbol) == 0) { return #err("Token symbol required") };
        if (meta.decimals > 18)          { return #err("Decimals must be 0-18") };

        // Check WASM is loaded for Standard/Premium
        switch (tier) {
            case (#Standard) {
                if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not yet loaded by admin") };
            };
            case (#Premium) {
                if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not yet loaded by admin") };
            };
            case _ {};
        };

        // ── Create SPL mint on Solana BEFORE charging any fees ──────────────
        // If this fails (RPC down, insufficient SOL treasury, etc.) we abort
        // cleanly — user is never charged for a failed creation.
        let callerPriorTokens = Array.filter<TokenRecord>(tokenRecords, func(r) { r.creatorPrincipal == caller });
        let tokenIdx = tokenCounter; // use current counter as unique derivation index

        let solMintAddress = switch (await _createSolanaMint(caller, tokenIdx, meta.decimals, mintAuthority)) {
            case (#err(e)) { return #err("Solana mint creation failed: " # e) };
            case (#ok(addr)) addr;
        };

        // First token per user is FREE — platform covers creation from accumulated fees
        let isFirstTokenFree  = callerPriorTokens.size() == 0;

        let requiredAmount = if (isFirstTokenFree) { 0 } else { feeAmount(tier, paymentToken) };
        let lp = ledgerPrincipal(paymentToken);
        let ledger = ledgerActor(lp);

        // Pull payment via ICRC-2 transfer_from (skip if first token is free)
        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        if (not isFirstTokenFree) {
            let pullResult = try {
                await ledger.icrc2_transfer_from({
                    spender_subaccount = null;
                    from               = { owner = caller; subaccount = null };
                    to                 = { owner = selfPrincipal; subaccount = null };
                    amount             = requiredAmount;
                    fee                = null; // ledger calculates
                    memo               = ?Text.encodeUtf8("SolTokenPlatform fee");
                    created_at_time    = null;
                })
            } catch (e) {
                return #err("Payment pull failed: " # Error.message(e));
            };
            switch (pullResult) {
                case (#Err(e)) { return #err("Payment failed: " # debug_show(e)) };
                case (#Ok(_)) {};
            };
        };

        // Forward treasury portion
        let treasuryPortion = requiredAmount * TREASURY_BPS / 10_000;
        if (treasuryPortion > 0) {
            try {
                let fee = try { await ledger.icrc1_fee() } catch (_) { 10_000 };
                if (treasuryPortion > fee) {
                    let xfer = await ledger.icrc1_transfer({
                        from_subaccount = null;
                        to              = { owner = TREASURY; subaccount = null };
                        amount          = treasuryPortion - fee;
                        fee             = ?fee;
                        memo            = ?Text.encodeUtf8("SolTokenPlatform treasury");
                        created_at_time = null;
                    });
                    switch (xfer) {
                        case (#Ok(_)) {
                            try {
                                ignore await treasuryActor.registerDeposit(
                                    lp, treasuryPortion - fee,
                                    "Sol Token Platform fee from " # Principal.toText(caller)
                                );
                            } catch (_) {};
                        };
                        case (#Err(_)) {}; // non-fatal — fee stays in platform
                    };
                };
            } catch (_) {}; // treasury forward is best-effort
        };

        // Deploy ICP ICRC-1 ledger canister for Standard / Premium
        var icpCanisterId : ?Principal = null;
        switch (tier) {
            case (#Standard) {
                icpCanisterId := await deployIcpLedger(meta, solMintAddress, caller);
            };
            case (#Premium) {
                icpCanisterId := await deployIcpLedger(meta, solMintAddress, caller);
            };
            case _ {};
        };

        // Register SPL token in crosschain_indexer (Standard/Premium only)
        switch (icpCanisterId) {
            case (?_) {
                try {
                    ignore await crosschainIndexer.registerSplToken(
                        solMintAddress, meta.name, meta.symbol, meta.decimals, meta.logoUrl
                    );
                } catch (_) {}; // non-fatal — can be registered manually later
            };
            case null {};
        };

        // Zenswap listing for Premium
        var zenswapListed = false;
        switch (tier) {
            case (#Premium) {
                // Zenswap integration — stub; will be wired when Zenswap API is available
                zenswapListed := false;
            };
            case _ {};
        };

        // Auto-create Metaplex metadata on Solana (non-fatal — fails silently, can retry via adminCreateTokenMetadata)
        var autoPdaAddr : ?Text = null;
        switch (metadataPdaB58) {
            case null {};
            case (?pdaB58) {
                try {
                    await _autoCreateMetadata(solMintAddress, pdaB58, meta.name, meta.symbol, meta.logoUrl);
                    autoPdaAddr := ?pdaB58;
                } catch (_) {}; // non-fatal
            };
        };

        // Persist record
        let record : TokenRecord = {
            id                 = tokenCounter;
            meta               = meta;
            tier               = tier;
            creatorPrincipal   = caller;
            solMintAddress     = solMintAddress;
            icpCanisterId      = icpCanisterId;
            zenswapListed      = zenswapListed;
            createdAt          = Time.now();
            paymentToken       = paymentToken;
            paymentAmountRaw   = requiredAmount;
        };
        tokenCounter  += 1;
        tokenRecords  := Array.append(tokenRecords, [record]);
        switch (autoPdaAddr) {
            case (?pda) { metadataPdaMap := Array.append(metadataPdaMap, [(record.id, pda)]) };
            case null {};
        };

        #ok(record)
    };

    // ====================================================================
    // ADMIN: CREATE TOKEN (no fee, any recipient)
    // ====================================================================

    /// Owner-only: create a token on behalf of any principal, fee-free.
    /// Useful for platform genesis tokens, giveaways, and testing.
    /// All Solana mint + ICP ledger logic runs identically to createToken.
    public shared(msg) func adminCreateToken(
        recipient     : Principal,
        meta          : TokenMeta,
        tier          : Tier,
        mintAuthority : ?Text,
    ) : async CreateResult {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        if (Principal.isAnonymous(recipient)) { return #err("Recipient cannot be anonymous") };

        if (Text.size(meta.name)   == 0) { return #err("Token name required") };
        if (Text.size(meta.symbol) == 0) { return #err("Token symbol required") };
        if (meta.decimals > 18)          { return #err("Decimals must be 0-18") };

        switch (tier) {
            case (#Standard) {
                if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not yet loaded") };
            };
            case (#Premium) {
                if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not yet loaded") };
            };
            case _ {};
        };

        let tokenIdx = tokenCounter;

        let solMintAddress = switch (await _createSolanaMint(recipient, tokenIdx, meta.decimals, mintAuthority)) {
            case (#err(e)) { return #err("Solana mint creation failed: " # e) };
            case (#ok(addr)) addr;
        };

        var icpCanisterId : ?Principal = null;
        switch (tier) {
            case (#Standard) { icpCanisterId := await deployIcpLedger(meta, solMintAddress, recipient) };
            case (#Premium)  { icpCanisterId := await deployIcpLedger(meta, solMintAddress, recipient) };
            case _ {};
        };

        switch (icpCanisterId) {
            case (?_) {
                try {
                    ignore await crosschainIndexer.registerSplToken(
                        solMintAddress, meta.name, meta.symbol, meta.decimals, meta.logoUrl
                    );
                } catch (_) {};
            };
            case null {};
        };

        let record : TokenRecord = {
            id                 = tokenCounter;
            meta               = meta;
            tier               = tier;
            creatorPrincipal   = recipient;
            solMintAddress     = solMintAddress;
            icpCanisterId      = icpCanisterId;
            zenswapListed      = false;
            createdAt          = Time.now();
            paymentToken       = #ICP;      // no fee — record ICP as nominal token
            paymentAmountRaw   = 0;
        };
        tokenCounter += 1;
        tokenRecords := Array.append(tokenRecords, [record]);

        #ok(record)
    };

    /// Register an already-existing token (Solana mint + optional ICP ledger) without
    /// creating anything new. Used to restore records lost after a replace-upgrade.
    public shared(msg) func adminImportToken(
        recipient      : Principal,
        meta           : TokenMeta,
        tier           : Tier,
        solMintAddress : Text,
        icpCanisterId  : ?Principal,
        paymentToken   : PaymentToken,
        paymentAmountRaw : Nat,
    ) : async CreateResult {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let record : TokenRecord = {
            id                 = tokenCounter;
            meta               = meta;
            tier               = tier;
            creatorPrincipal   = recipient;
            solMintAddress     = solMintAddress;
            icpCanisterId      = icpCanisterId;
            zenswapListed      = false;
            createdAt          = Time.now();
            paymentToken       = paymentToken;
            paymentAmountRaw   = paymentAmountRaw;
        };
        tokenCounter += 1;
        tokenRecords := Array.append(tokenRecords, [record]);
        #ok(record)
    };

    /// Update the metadata of an existing token in the registry.
    public shared(msg) func adminUpdateTokenMeta(
        tokenId : Nat,
        meta    : TokenMeta,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        var found = false;
        tokenRecords := Array.map<TokenRecord, TokenRecord>(tokenRecords, func(r) {
            if (r.id == tokenId) { found := true; { r with meta = meta } }
            else r
        });
        if (found) #ok() else #err("Token not found")
    };

    /// Call init() on an existing ledger canister owned by the platform.
    /// Used to initialize a ledger whose init call previously failed.
    public shared(msg) func adminInitLedger(
        canisterId     : Principal,
        name           : Text,
        symbol         : Text,
        decimalsArg    : Nat8,
        mintAddressArg : Text,
        logoUrlArg     : Text,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        let ledgerInit : actor {
            init : ({ name : Text; symbol : Text; decimalsArg : Nat8; mintAddressArg : Text; feeArg : Nat; logoUrlArg : Text; minter : Principal }) -> async Result.Result<(), Text>
        } = actor(Principal.toText(canisterId));
        try {
            let r = await ledgerInit.init({
                name;
                symbol;
                decimalsArg;
                mintAddressArg;
                feeArg      = 0;
                logoUrlArg;
                minter      = selfPrincipal;
            });
            switch r {
                case (#ok())   { #ok() };
                case (#err(e)) { #err(e) };
            }
        } catch (e) { #err("init call failed: " # Error.message(e)) }
    };

    /// Mint SPL tokens on Solana directly to an Associated Token Account.
    /// Creates the ATA if it doesn't exist (idempotent), then calls mintTo.
    /// amount = raw SPL units (display × 10^decimals).
    public shared(msg) func adminSolMintTo(
        mintAddrB58 : Text,   // SPL mint: e.g. "6AyXRBd..."
        walletB58   : Text,   // recipient wallet: e.g. Phantom address
        ataB58      : Text,   // recipient ATA (pre-computed off-chain)
        amount      : Nat64,  // raw units
    ) : async Result.Result<Text, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };

        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) { return #err("Platform Solana key invalid") };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        let mintBytes : [Nat8] = switch (Sol.base58Decode(mintAddrB58)) {
            case null { return #err("Invalid mint address") };
            case (?b) { if (b.size() < 32) { return #err("Mint key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let walletBytes : [Nat8] = switch (Sol.base58Decode(walletB58)) {
            case null { return #err("Invalid wallet address") };
            case (?b) { if (b.size() < 32) { return #err("Wallet key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let ataBytes : [Nat8] = switch (Sol.base58Decode(ataB58)) {
            case null { return #err("Invalid ATA address") };
            case (?b) { if (b.size() < 32) { return #err("ATA key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let blockhashB58 = switch (cachedBlockhashB58) {
            case null { return #err("Blockhash not cached — call setManualBlockhash() first") };
            case (?h) h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) {
            return #err("Blockhash is " # Int.toText(cacheAge) # "s old — refresh with setManualBlockhash()") };
        let blockhash : [Nat8] = switch (Sol.base58Decode(blockhashB58)) {
            case null { return #err("Blockhash decode failed") };
            case (?b) { Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let message = Sol.buildMintToMessage(payerBytes, mintBytes, ataBytes, walletBytes, amount, blockhash);
        let messageBlob = Blob.fromArray(message);

        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sigBlob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig = Blob.toArray(sigBlob);
        if (sig.size() < 64) { return #err("Signature too short") };

        let wireTx = Sol.assembleSingleSig(Array.tabulate<Nat8>(64, func(i) { sig[i] }), message);
        let txBase64 = Sol.base64Encode(wireTx);
        switch (await _sendSolanaTransaction(txBase64)) {
            case (#err(e)) { return #err("sendTransaction failed: " # e) };
            case (#ok(txSig)) { return #ok(txSig) };
        };
    };

    /// Set on-chain Metaplex token metadata (name, symbol, URI) for an SPL mint
    /// so wallets like Phantom display GROK ICP instead of "Unknown Token".
    ///
    /// Pre-compute the metadata PDA off-chain:
    ///   seeds = ["metadata", META_PROGRAM, mint]
    ///   program = META_PROGRAM = metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s
    ///
    /// Example for GROKICP:
    ///   mintAddrB58    = "6AyXRBdZkiByfDpnD48kLyUyonKmLRXLjNvbYtG9Ffpm"
    ///   metadataPDAB58 = "A2AYFFf1AKDSQAwwLm49f9Qt8pCcTKtReQpNrjyjrj2U"
    ///   name           = "GROK ICP"
    ///   symbol         = "GROK"
    ///   uri            = ""  (or a JSON metadata URL for logo/description)
    public shared(msg) func adminCreateTokenMetadata(
        mintAddrB58    : Text,
        metadataPDAB58 : Text,
        name           : Text,
        symbol         : Text,
        uri            : Text,
    ) : async Result.Result<Text, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };

        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) { return #err("Platform Solana key invalid") };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        let mintBytes : [Nat8] = switch (Sol.base58Decode(mintAddrB58)) {
            case null { return #err("Invalid mint address") };
            case (?b) { if (b.size() < 32) { return #err("Mint key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let pdaBytes : [Nat8] = switch (Sol.base58Decode(metadataPDAB58)) {
            case null { return #err("Invalid metadata PDA") };
            case (?b) { if (b.size() < 32) { return #err("PDA key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let blockhashB58 = switch (cachedBlockhashB58) {
            case null { return #err("Blockhash not cached — call setManualBlockhash() first") };
            case (?h) h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) {
            return #err("Blockhash is " # Int.toText(cacheAge) # "s old — refresh with setManualBlockhash()") };
        let blockhash : [Nat8] = switch (Sol.base58Decode(blockhashB58)) {
            case null { return #err("Blockhash decode failed") };
            case (?b) { Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let message = Sol.buildCreateMetadataV3Message(
            payerBytes, mintBytes, pdaBytes, name, symbol, uri, blockhash
        );
        let messageBlob = Blob.fromArray(message);

        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sigBlob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig = Blob.toArray(sigBlob);
        if (sig.size() < 64) { return #err("Signature too short") };

        let wireTx = Sol.assembleSingleSig(
            Array.tabulate<Nat8>(64, func(i) { sig[i] }), message
        );
        let txBase64 = Sol.base64Encode(wireTx);
        switch (await _sendSolanaTransaction(txBase64)) {
            case (#err(e)) { return #err("sendTransaction failed: " # e) };
            case (#ok(_))  { return #ok("submitted") };
        };
    };

    /// Debug variant — returns the raw Solana RPC JSON response so we can
    /// see the actual error if the transaction is rejected.
    public shared(msg) func adminSolMintToVerbose(
        mintAddrB58 : Text,
        walletB58   : Text,
        ataB58      : Text,
        amount      : Nat64,
    ) : async Result.Result<Text, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };

        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) { return #err("Platform Solana key invalid") };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        let mintBytes : [Nat8] = switch (Sol.base58Decode(mintAddrB58)) {
            case null { return #err("Invalid mint address") };
            case (?b) { if (b.size() < 32) { return #err("Mint key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let walletBytes : [Nat8] = switch (Sol.base58Decode(walletB58)) {
            case null { return #err("Invalid wallet address") };
            case (?b) { if (b.size() < 32) { return #err("Wallet key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let ataBytes : [Nat8] = switch (Sol.base58Decode(ataB58)) {
            case null { return #err("Invalid ATA address") };
            case (?b) { if (b.size() < 32) { return #err("ATA key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let blockhashB58 = switch (cachedBlockhashB58) {
            case null { return #err("Blockhash not cached") };
            case (?h) h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) {
            return #err("Blockhash is " # Int.toText(cacheAge) # "s old — refresh first") };
        let blockhash : [Nat8] = switch (Sol.base58Decode(blockhashB58)) {
            case null { return #err("Blockhash decode failed") };
            case (?b) { Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let message = Sol.buildMintToMessage(payerBytes, mintBytes, ataBytes, walletBytes, amount, blockhash);
        let messageBlob = Blob.fromArray(message);

        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sigBlob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig = Blob.toArray(sigBlob);
        if (sig.size() < 64) { return #err("Signature too short") };

        let wireTx = Sol.assembleSingleSig(Array.tabulate<Nat8>(64, func(i) { sig[i] }), message);
        let txBase64 = Sol.base64Encode(wireTx);

        // Send and return the raw RPC response body for debugging
        let body = Blob.fromArray(
            Blob.toArray(Text.encodeUtf8(
                "{\"jsonrpc\":\"2.0\",\"id\":1," #
                "\"method\":\"sendTransaction\"," #
                "\"params\":[\"" # txBase64 # "\"," #
                "{\"encoding\":\"base64\"," #
                "\"skipPreflight\":false," #
                "\"preflightCommitment\":\"confirmed\"}]}"
            ))
        );
        Cycles.add<system>(HTTP_OUTCALL_CYCLES);
        try {
            let resp = await icApi().http_request({
                url                = SOLANA_RPC_URL;
                max_response_bytes = ?4096;
                method             = #post;
                headers            = [{ name = "Content-Type"; value = "application/json" }];
                body               = ?body;
                transform          = ?{ function = passthruTransform; context = Blob.fromArray([]) };
            });
            let respText = switch (Text.decodeUtf8(resp.body)) {
                case null { "non-utf8 response" };
                case (?t) t;
            };
            #ok(respText)
        } catch (e) {
            #err("HTTP outcall failed: " # Error.message(e))
        }
    };

    /// Mint tokens on an existing ledger canister owned by the platform.
    /// Used to set initial supply after adminInitLedger.
    public shared(msg) func adminMintTokens(
        canisterId : Principal,
        to         : Principal,
        amount     : Nat,         // raw token units (display amount × 10^decimals)
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let ledger : actor {
            mint : (ICRC1Account, Nat) -> async ICRC1TransferResult
        } = actor(Principal.toText(canisterId));
        try {
            let r = await ledger.mint({ owner = to; subaccount = null }, amount);
            switch r {
                case (#Ok(_))  { #ok() };
                case (#Err(e)) { #err("Mint failed: " # debug_show(e)) };
            }
        } catch (e) { #err("mint call failed: " # Error.message(e)) }
    };

    // ====================================================================
    // PUBLIC: SOLANA PLATFORM ADDRESS QUERIES
    // ====================================================================

    /// Return the platform's treasury Solana address (base58).
    /// Fund this address with SOL so the platform can pay rent for new mint
    /// accounts (~0.00145 SOL per token creation).
    public func getPlatformSolanaAddress() : async Result.Result<Text, Text> {
        let key = try { await _getPlatformSolKey() }
                  catch (e) { return #err(Error.message(e)) };
        #ok(Sol.base58Encode(key))
    };

    /// Preview the Solana mint address that WILL be created for a given
    /// user principal and token sequence index (= their current token count).
    /// The frontend can call this before the user submits payment so they
    /// can see the mint address ahead of time.
    public func previewMintAddress(
        userPrincipal : Principal,
        tokenIdx      : Nat,
    ) : async Result.Result<Text, Text> {
        let derivPath : [Blob] = [
            Principal.toBlob(userPrincipal),
            Text.encodeUtf8(Nat.toText(tokenIdx)),
        ];
        let { public_key } = try {
            await icApi().schnorr_public_key({
                canister_id     = null;
                derivation_path = derivPath;
                key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            })
        } catch (e) { return #err(Error.message(e)) };
        let arr = Blob.toArray(public_key);
        if (arr.size() < 32) { return #err("Key too short") };
        #ok(Sol.base58Encode(Array.tabulate<Nat8>(32, func(i) { arr[i] })))
    };

    /// Request Zenswap listing for an existing token (paid add-on).
    public shared(msg) func addZenswapListing(
        tokenId      : Nat,
        paymentToken : PaymentToken,
    ) : async Result.Result<(), Text> {
        let caller = msg.caller;
        let recordOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let record = switch (recordOpt) {
            case null { return #err("Token not found") };
            case (?r) { r };
        };
        if (record.creatorPrincipal != caller) { return #err("Not token creator") };
        if (record.zenswapListed) { return #err("Already listed on Zenswap") };

        let requiredAmount = feeAmount(#Starter, paymentToken); // Zenswap add-on = same as Starter price
        let lp = ledgerPrincipal(paymentToken);
        let ledger = ledgerActor(lp);
        let selfPrincipal = Principal.fromActor(SolTokenPlatform);

        let pull = try {
            await ledger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = requiredAmount;
                fee                = null;
                memo               = ?Text.encodeUtf8("Zenswap listing fee");
                created_at_time    = null;
            })
        } catch (e) { return #err("Payment failed: " # Error.message(e)) };

        switch (pull) {
            case (#Err(e)) { return #err("Payment failed: " # debug_show(e)) };
            case (#Ok(_))  {};
        };

        // Update record
        tokenRecords := Array.map<TokenRecord, TokenRecord>(tokenRecords, func(r) {
            if (r.id == tokenId) {
                { r with zenswapListed = true }
            } else { r }
        });

        // TODO: call Zenswap canister API when available
        #ok()
    };

    // ====================================================================
    // PUBLIC: CANISTER CYCLE TOP-UP
    // ====================================================================

    /// Top up an ICP canister's cycle balance using ICP.
    /// User must have approved this canister via ICRC-2 on the ICP ledger first.
    /// Amount is in ICP e8s. 5% fee to treasury; 95% converted to cycles via CMC.
    public shared(msg) func topUpCanister(
        targetCanister : Principal,
        icpE8s         : Nat,
    ) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous not allowed") };
        if (icpE8s < 1_000_000) { return #err("Minimum top-up is 0.01 ICP") };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        let ledger = ledgerActor(ICP_LEDGER);

        // Pull ICP from caller via ICRC-2
        let pull = try {
            await ledger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = icpE8s;
                fee                = null;
                memo               = ?Text.encodeUtf8("Canister top-up");
                created_at_time    = null;
            })
        } catch (e) { return #err("ICP pull failed: " # Error.message(e)) };

        switch (pull) {
            case (#Err(e)) { return #err("Payment failed: " # debug_show(e)) };
            case (#Ok(_))  {};
        };

        let treasuryFee   = icpE8s * 500 / 10_000;            // 5%
        let cyclePortion  = icpE8s - treasuryFee;

        // Send treasury fee
        if (treasuryFee > ICP_FEE_E8S) {
            try {
                ignore await ledger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = TREASURY; subaccount = null };
                    amount          = treasuryFee - ICP_FEE_E8S;
                    fee             = ?ICP_FEE_E8S;
                    memo            = ?Text.encodeUtf8("topup fee");
                    created_at_time = null;
                });
            } catch (_) {};
        };

        // Transfer ICP to CMC subaccount derived from targetCanister
        let cmcXfer = try {
            await ledger.icrc1_transfer({
                from_subaccount = null;
                to = { owner = CMC; subaccount = ?principalToSubaccount(targetCanister) };
                amount             = cyclePortion - ICP_FEE_E8S;
                fee                = ?ICP_FEE_E8S;
                memo               = ?Text.encodeUtf8("cycles via CMC");
                created_at_time    = null;
            })
        } catch (e) { return #err("CMC ICP transfer failed: " # Error.message(e)) };

        let blockIdx = switch (cmcXfer) {
            case (#Err(e)) { return #err("CMC transfer failed: " # debug_show(e)) };
            case (#Ok(i))  { i };
        };

        let cyclesResult = try {
            await cmcActor.notify_top_up({
                block_index = Nat64.fromNat(blockIdx);
                canister_id = targetCanister;
            })
        } catch (e) { return #err("CMC notify failed: " # Error.message(e)) };

        switch (cyclesResult) {
            case (#Ok(cycles)) { #ok(cycles) };
            case (#Err(e))     { #err("CMC topup error: " # debug_show(e)) };
        }
    };

    // ====================================================================
    // PUBLIC: QUERIES
    // ====================================================================

    public query func getUserTokens(principal : Principal) : async [TokenRecord] {
        Array.filter<TokenRecord>(tokenRecords, func(r) { r.creatorPrincipal == principal })
    };

    public query func getAllTokens(offset : Nat, limit : Nat) : async [TokenRecord] {
        let total = tokenRecords.size();
        if (offset >= total) { return [] };
        let end = Nat.min(offset + limit, total);
        Array.tabulate<TokenRecord>(end - offset, func(i) { tokenRecords[offset + i] })
    };

    public query func getToken(id : Nat) : async ?TokenRecord {
        Array.find<TokenRecord>(tokenRecords, func(r) { r.id == id })
    };

    public query func getStats() : async {
        totalTokens   : Nat;
        starterCount  : Nat;
        standardCount : Nat;
        premiumCount  : Nat;
        cyclesBalance : Nat;
        splTemplateSet : Bool;
        totalListings : Nat;
    } {
        var starter = 0; var standard = 0; var premium = 0;
        for (r in tokenRecords.vals()) {
            switch (r.tier) {
                case (#Starter)  { starter  += 1 };
                case (#Standard) { standard += 1 };
                case (#Premium)  { premium  += 1 };
            }
        };
        {
            totalTokens    = tokenRecords.size();
            starterCount   = starter;
            standardCount  = standard;
            premiumCount   = premium;
            cyclesBalance  = Cycles.balance();
            splTemplateSet = splTemplateWasm.size() > 0;
            totalListings  = listings.size();
        }
    };

    /// Get cycle balance of any deployed ICRC-1 canister
    public func getCanisterCycles(canisterId : Principal) : async Result.Result<Nat, Text> {
        try {
            let status = await mgmtCanister.canister_status({ canister_id = canisterId });
            #ok(status.cycles)
        } catch (e) { #err(Error.message(e)) }
    };

    // ====================================================================
    // ADMIN
    // ====================================================================

    /// Upload the SPL token ledger template WASM (required before Standard/Premium creation).
    public shared(msg) func setSplTemplateWasm(wasm : Blob) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        splTemplateWasm := wasm;
        #ok()
    };

    /// Update price table: list of (tokenKey, unitsPerDollar) pairs.
    /// tokenKey values: "ICP","ckUSDC","ckSOL","ckBTC","ckETH","NEXUS_AI","NEXUS_STABLE","POLY","SYNAPSES"
    public shared(msg) func setPrices(prices : [(Text, Nat)]) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        priceTable := prices;
        #ok()
    };

    /// Refresh ICP/XDR cache from CMC (call periodically to keep fee quotes accurate).
    /// Also auto-recalculates pricePerUnitE8s for all USD-pegged listings.
    public func refreshXdrRate() : async Result.Result<Nat64, Text> {
        try {
            let resp = await cmcActor.get_icp_xdr_conversion_rate();
            cachedXdrRate := resp.data.xdr_permyriad_per_icp;
            // Auto-update ICP price from XDR rate
            // 1 XDR ≈ $1.33; unitsPerDollar(ICP) = 1e8 / (xdrRate/10000 * 1.33)
            let icpPriceUsdCents : Nat = Nat64.toNat(cachedXdrRate) * 133 / 10_000; // approx ¢
            if (icpPriceUsdCents > 0) {
                let newIcpUnitsPerDollar = 100_000_000 * 100 / icpPriceUsdCents;
                priceTable := Array.map<(Text, Nat), (Text, Nat)>(priceTable, func((k, v)) {
                    if (k == "ICP") { ("ICP", newIcpUnitsPerDollar) } else { (k, v) }
                });
                // Recalculate pricePerUnitE8s for all USD-pegged active listings.
                // Formula: pricePerUnitE8s = nanodollarsPerDisplayToken * 10 / icpUsdCents
                //   $0.000001/token = 1_000 nanodollars, ICP=$2.51 (251 cents)
                //   → 1000 * 10 / 251 = 39 e8s ✓
                if (listingUsdPegs.size() > 0) {
                    listings := Array.map<Listing, Listing>(listings, func(l) {
                        if (not l.active) { return l };
                        let pegOpt = Array.find<(Nat, Nat)>(listingUsdPegs, func((lid, _)) { lid == l.id });
                        switch (pegOpt) {
                            case null { l };
                            case (?(_, nanodollars)) {
                                let newPrice = nanodollars * 10 / icpPriceUsdCents;
                                if (newPrice > 0) { { l with pricePerUnitE8s = newPrice } }
                                else { l }
                            };
                        }
                    });
                };
            };
            #ok(cachedXdrRate)
        } catch (e) { #err("CMC rate fetch failed: " # Error.message(e)) }
    };

    /// Admin: peg a listing price to a fixed USD target — auto-updates with ICP oracle.
    /// nanodollarsPerDisplayToken: target price in nanodollars (10^-9 USD) per display token.
    ///   $0.000001  = 1_000 nanodollars
    ///   $0.00001   = 10_000 nanodollars
    ///   $0.0001    = 100_000 nanodollars
    ///   $0.001     = 1_000_000 nanodollars
    /// Pass 0 to remove the peg (price becomes static again).
    /// Takes effect immediately using cached XDR rate, then auto-updates every ~5 min.
    public shared(msg) func adminSetListingUsdPeg(
        listingId                  : Nat,
        nanodollarsPerDisplayToken : Nat,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let listingOpt = Array.find<Listing>(listings, func(l) { l.id == listingId });
        switch (listingOpt) {
            case null { return #err("Listing not found") };
            case _ {};
        };
        // Remove any existing peg entry for this listing
        listingUsdPegs := Array.filter<(Nat, Nat)>(listingUsdPegs, func((lid, _)) { lid != listingId });
        if (nanodollarsPerDisplayToken == 0) {
            return #ok(); // peg removed — price is now static
        };
        listingUsdPegs := Array.append(listingUsdPegs, [(listingId, nanodollarsPerDisplayToken)]);
        // Apply immediately using current cached XDR rate
        let icpPriceUsdCents : Nat = Nat64.toNat(cachedXdrRate) * 133 / 10_000;
        if (icpPriceUsdCents > 0) {
            let newPrice = nanodollarsPerDisplayToken * 10 / icpPriceUsdCents;
            if (newPrice > 0) {
                listings := Array.map<Listing, Listing>(listings, func(l) {
                    if (l.id == listingId) { { l with pricePerUnitE8s = newPrice } } else l
                });
            };
        };
        #ok()
    };

    /// Query the USD peg for a listing (null = not pegged, price is static).
    public query func getListingUsdPeg(listingId : Nat) : async ?Nat {
        switch (Array.find<(Nat, Nat)>(listingUsdPegs, func((lid, _)) { lid == listingId })) {
            case (?(_, nanodollars)) { ?nanodollars };
            case null { null };
        }
    };

    /// Admin: create a marketplace listing for a user without charging the listing fee.
    /// Use this to recover from a failed listing where the fee was already collected but
    /// the token pull failed (e.g. after a bug fix). The user's ICRC-2 token approval
    /// must still be valid. Tokens are pulled from `seller`; listing is credited to them.
    public shared(msg) func adminListToken(
        tokenId         : Nat,
        seller          : Principal,
        tokensToDeposit : Nat,
        pricePerUnitE8s : Nat,
    ) : async ListResult {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        if (tokensToDeposit == 0) { return #err("Amount must be > 0") };

        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let tokenRecord = switch (tokenOpt) {
            case null { return #err("Token not found") };
            case (?r) r;
        };
        let tokenLedgerId = switch (tokenRecord.icpCanisterId) {
            case null { return #err("Token has no ICP ledger") };
            case (?p) p;
        };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        let tokenLedger   = motokoLedgerActor(tokenLedgerId);
        let tokenLedgerFee = try { await tokenLedger.icrc1_fee() } catch (_) { 0 };

        // Pull tokens from seller's wallet using their existing ICRC-2 approval
        let tokenPull = try {
            await tokenLedger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = seller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = tokensToDeposit;
                fee                = ?tokenLedgerFee;
                memo               = ?Text.encodeUtf8("Admin marketplace listing");
                created_at_time    = null;
            })
        } catch (e) { return #err("Token pull failed: " # Error.message(e)) };

        switch (tokenPull) {
            case (#err(e)) { return #err("Token pull failed: " # debug_show(e)) };
            case (#ok(_))  {};
        };

        let listing : Listing = {
            id               = listingCounter;
            tokenId          = tokenId;
            seller           = seller;
            tokenLedger      = tokenLedgerId;
            tokensDeposited  = tokensToDeposit;
            tokensRemaining  = tokensToDeposit;
            pricePerUnitE8s  = pricePerUnitE8s;
            listedAt         = Time.now();
            active           = true;
            totalIcpRaised   = 0;
            tradeCount       = 0;
        };
        listingCounter += 1;
        listings := Array.append(listings, [listing]);
        #ok(listing)
    };

    /// Admin: peg a listing's price to a live USD target.
    /// The ICP e8s price is automatically recalculated every ~5 minutes by refreshXdrRate()
    /// so the USD cost stays constant as ICP price fluctuates.
    ///
    /// usdNanoPerToken = target USD × 10⁹ per display token:
    ///   $0.000001  →  1_000
    ///   $0.00001   →  10_000
    ///   $0.001     →  1_000_000
    ///   $1.00      →  1_000_000_000
    ///   Pass 0 to remove the peg (price becomes static).
    ///
    /// For GROKICP $GROK at $0.000001: adminSetListingPricePeg(0, 1_000)
    public shared(msg) func adminSetListingPricePeg(
        listingId       : Nat,
        usdNanoPerToken : Nat,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let listingOpt = Array.find<Listing>(listings, func(l) { l.id == listingId });
        switch (listingOpt) {
            case null { return #err("Listing not found") };
            case _ {};
        };
        // Remove existing peg for this listing
        listingPriceTargetsNano := Array.filter<(Nat, Nat)>(
            listingPriceTargetsNano, func((lid, _)) { lid != listingId }
        );
        if (usdNanoPerToken > 0) {
            listingPriceTargetsNano := Array.append(listingPriceTargetsNano, [(listingId, usdNanoPerToken)]);
            // Immediately apply at the current cached ICP rate
            for ((k, v) in priceTable.vals()) {
                if (k == "ICP") {
                    let newPriceE8s : Nat = usdNanoPerToken * v / 1_000_000_000;
                    if (newPriceE8s > 0) {
                        listings := Array.map<Listing, Listing>(listings, func(l) {
                            if (l.id == listingId and l.active) {
                                { l with pricePerUnitE8s = newPriceE8s }
                            } else l
                        });
                    };
                };
            };
        };
        #ok()
    };

    /// Admin: update the price of an existing active listing without requiring a delist/re-list.
    /// newPricePerUnitE8s = ICP e8s charged to buyer per 1 display token.
    ///
    /// Price guide (approximate, adjust as ICP/USD fluctuates):
    ///   $0.000001 / token  →  pricePerUnitE8s =  10   (at $10 / ICP)
    ///   $0.00001  / token  →  pricePerUnitE8s = 100
    ///   $0.0001   / token  →  pricePerUnitE8s = 1_000
    ///   $0.001    / token  →  pricePerUnitE8s = 10_000
    ///
    /// For GROKICP $GROK at $0.000001 launch price: pass newPricePerUnitE8s = 10
    public shared(msg) func adminUpdateListingPrice(
        listingId          : Nat,
        newPricePerUnitE8s : Nat,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        if (newPricePerUnitE8s == 0)  { return #err("Price must be > 0") };
        var found = false;
        listings := Array.map<Listing, Listing>(listings, func(l) {
            if (l.id == listingId) {
                found := true;
                { l with pricePerUnitE8s = newPricePerUnitE8s }
            } else l
        });
        if (found) #ok() else #err("Listing not found")
    };

    /// Emergency: withdraw platform token balance to owner.
    public shared(msg) func adminWithdraw(
        ledgerPrincipalArg : Principal,
        to                 : Principal,
        amount             : Nat,
    ) : async Result.Result<Nat, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        let ledger = ledgerActor(ledgerPrincipalArg);
        let fee = try { await ledger.icrc1_fee() } catch (_) { 10_000 };
        let xfer = try {
            await ledger.icrc1_transfer({
                from_subaccount = null;
                to              = { owner = to; subaccount = null };
                amount          = amount;
                fee             = ?fee;
                memo            = null;
                created_at_time = null;
            })
        } catch (e) { return #err(Error.message(e)) };
        switch (xfer) {
            case (#Ok(i)) { #ok(i) };
            case (#Err(e)) { #err(debug_show(e)) };
        }
    };

    // ====================================================================
    // INTERNAL: SOLANA MINT CREATION (ICP → Solana via Schnorr + RPC)
    // ====================================================================

    /// Return the platform's derived Solana Ed25519 public key (32 bytes).
    /// Cached after the first call so subsequent token creations are faster.
    private func _getPlatformSolKey() : async [Nat8] {
        switch (platformSolPubkey) {
            case (?k) k;
            case null {
                let { public_key } = await icApi().schnorr_public_key({
                    canister_id     = null;
                    derivation_path = [];
                    key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
                });
                let k = Blob.toArray(public_key);
                platformSolPubkey := ?k;
                k
            };
        }
    };

    /// Refresh the cached Solana blockhash.
    /// Called by the 20-second recurring timer AND can be called manually.
    /// Returns the base58-encoded blockhash on success.
    /// Uses the blockHashTransform so all replicas produce identical output,
    /// but this ONLY works reliably when the finalized blockhash is stable
    /// (i.e. called outside of the ~400ms window where it flips).
    public func refreshSolanaBlockhash() : async Result.Result<Text, Text> {
        let result = await _fetchSolanaBlockhash();
        switch (result) {
            case (#ok(bytes)) {
                cachedBlockhashB58 := ?Sol.base58Encode(bytes);
                cachedBlockhashAt  := Time.now();
                #ok(Sol.base58Encode(bytes))
            };
            case (#err(e)) { #err(e) };
        }
    };

    /// Fetch the latest Solana blockhash via HTTP outcall.
    /// Returns the 32-byte decoded blockhash or an error string.
    private func _fetchSolanaBlockhash() : async Result.Result<[Nat8], Text> {
        let body = Blob.fromArray(
            Blob.toArray(Text.encodeUtf8(
                "{\"jsonrpc\":\"2.0\",\"id\":1," #
                "\"method\":\"getLatestBlockhash\"" #
                ",\"params\":[{\"commitment\":\"finalized\"}]}"
            ))
        );
        Cycles.add<system>(HTTP_OUTCALL_CYCLES);
        let resp = try {
            await icApi().http_request({
                url                = SOLANA_RPC_URL;
                max_response_bytes = ?2048;
                method             = #post;
                headers            = [{ name = "Content-Type"; value = "application/json" }];
                body               = ?body;
                transform          = ?{ function = blockHashTransform; context = Blob.fromArray([]) };
            })
        } catch (e) { return #err("RPC http_request failed: " # Error.message(e)) };

        if (resp.status < 200 or resp.status > 299) {
            return #err("RPC bad status: " # Nat.toText(resp.status))
        };

        let jsonText = switch (Text.decodeUtf8(resp.body)) {
            case null  { return #err("RPC response not UTF-8") };
            case (?t)  t;
        };
        let hashB58 = switch (Sol.jsonExtractString(jsonText, "blockhash")) {
            case null  { return #err("blockhash not found in RPC response: " # jsonText) };
            case (?h)  h;
        };
        let hashBytes = switch (Sol.base58Decode(hashB58)) {
            case null  { return #err("blockhash base58 decode failed") };
            case (?b)  b;
        };
        if (hashBytes.size() < 32) { return #err("blockhash too short") };
        // Take exactly 32 bytes (in case of leading-zero padding differences).
        #ok(Array.tabulate<Nat8>(32, func(i) { hashBytes[i] }))
    };

    /// Submit a base64-encoded signed transaction to Solana.
    /// Uses skipPreflight=true to avoid simulation-based rejections, and the
    /// sendTxTransform returns a fixed body so all replicas always agree.
    /// The mint address is derived from Schnorr keys deterministically, so we
    /// don't need to read Solana's reply — just fire-and-forget.
    private func _sendSolanaTransaction(txBase64 : Text) : async Result.Result<Text, Text> {
        let body = Blob.fromArray(
            Blob.toArray(Text.encodeUtf8(
                "{\"jsonrpc\":\"2.0\",\"id\":1," #
                "\"method\":\"sendTransaction\"," #
                "\"params\":[\"" # txBase64 # "\"," #
                "{\"encoding\":\"base64\"," #
                "\"skipPreflight\":true," #
                "\"preflightCommitment\":\"confirmed\"}]}"
            ))
        );
        Cycles.add<system>(HTTP_OUTCALL_CYCLES);
        // Fire-and-forget: ignore the response.  The fixed transform ensures
        // all replicas agree.  If the HTTP call itself fails entirely, that is
        // non-fatal — the tx may already be in Solana's mempool from an earlier
        // replica's attempt, OR we can retry with a fresh blockhash.
        try {
            ignore await icApi().http_request({
                url                = SOLANA_RPC_URL;
                max_response_bytes = ?2048;
                method             = #post;
                headers            = [{ name = "Content-Type"; value = "application/json" }];
                body               = ?body;
                transform          = ?{ function = sendTxTransform; context = Blob.fromArray([]) };
            });
        } catch (e) {
            Debug.print("sendTransaction outcall failed: " # Error.message(e));
        };
        // Always return ok — mint address is deterministic.
        #ok("submitted")
    };

    /// Full on-chain Solana mint creation.
    ///
    /// 1. Fetches a recent Solana blockhash via HTTP outcall.
    /// 2. Derives a unique mint public key for (userPrincipal, tokenIdx).
    /// 3. Builds the CreateAccount + InitializeMint2 transaction.
    /// 4. Signs it twice via threshold Ed25519 (payer path + mint path).
    /// 5. Submits via HTTP outcall to Solana mainnet.
    ///
    /// Returns:  #ok(mintAddressBase58)   on success.
    ///           #err(reason)             if anything fails (caller should abort token creation).
    ///
    /// mintAuthority : optional user Solana wallet (base58); if null the
    ///                 platform's treasury key becomes the mint authority.
    private func _createSolanaMint(
        userPrincipal : Principal,
        tokenIdx      : Nat,
        decimals      : Nat8,
        mintAuthority : ?Text,
    ) : async Result.Result<Text, Text> {

        // ── 1. Platform treasury Solana public key ───────────────────────
        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) { return #err("Platform Solana key invalid") };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        // ── 2. Unique mint public key for this token ─────────────────────
        let mintDerivPath : [Blob] = [
            Principal.toBlob(userPrincipal),
            Text.encodeUtf8(Nat.toText(tokenIdx)),
        ];
        let { public_key = mintKeyBlob } = await icApi().schnorr_public_key({
            canister_id     = null;
            derivation_path = mintDerivPath;
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
        });
        let mintKeyArr = Blob.toArray(mintKeyBlob);
        if (mintKeyArr.size() < 32) { return #err("Mint key derivation returned < 32 bytes") };
        let mintBytes = Array.tabulate<Nat8>(32, func(i) { mintKeyArr[i] });
        let mintAddressB58 = Sol.base58Encode(mintBytes);

        // ── 3. Resolve mint authority ────────────────────────────────────
        let authorityBytes : [Nat8] = switch (mintAuthority) {
            case null { payerBytes }; // platform is mint authority
            case (?addrB58) {
                switch (Sol.base58Decode(addrB58)) {
                    case null    { payerBytes }; // invalid base58 → fall back to payer
                    case (?arr) {
                        if (arr.size() >= 32) {
                            Array.tabulate<Nat8>(32, func(i) { arr[i] })
                        } else { payerBytes };
                    };
                };
            };
        };

        // ── 4. Use cached blockhash (set by 20s timer / refreshSolanaBlockhash).
        // All replicas read the same in-memory value → no consensus failure.
        // Blockhash is valid for ~150 Solana blocks (~60-70 s).  If cache is
        // empty, abort with a clear message — admin must call
        // refreshSolanaBlockhash() once to seed it.
        let blockhashB58 = switch (cachedBlockhashB58) {
            case null { return #err("Solana blockhash not set — call setManualBlockhash() first") };
            case (?h) h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) {
            return #err("Cached blockhash is " # Int.toText(cacheAge) # "s old — call setManualBlockhash() to refresh")
        };
        let blockhashDecoded = switch (Sol.base58Decode(blockhashB58)) {
            case null { return #err("Blockhash base58 decode failed: " # blockhashB58) };
            case (?b) b;
        };
        if (blockhashDecoded.size() < 32) { return #err("Blockhash too short: " # Nat.toText(blockhashDecoded.size())) };
        let blockhash = Array.tabulate<Nat8>(32, func(i) { blockhashDecoded[i] });

        // ── 5. Build transaction message ─────────────────────────────────
        let message = Sol.buildCreateMintMessage(
            payerBytes, mintBytes, authorityBytes,
            decimals, blockhash, SOL_MINT_RENT_LAMPORTS
        );
        let messageBlob = Blob.fromArray(message);

        // ── 6. Sign with platform (payer) key ────────────────────────────
        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sig1Blob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig1 = Blob.toArray(sig1Blob);
        if (sig1.size() < 64) { return #err("Payer signature too short") };

        // ── 7. Sign with mint key ─────────────────────────────────────────
        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sig2Blob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = mintDerivPath;
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig2 = Blob.toArray(sig2Blob);
        if (sig2.size() < 64) { return #err("Mint signature too short") };

        // ── 8. Assemble and submit ────────────────────────────────────────
        let wireTx = Sol.assembleTransaction(
            Array.tabulate<Nat8>(64, func(i) { sig1[i] }),
            Array.tabulate<Nat8>(64, func(i) { sig2[i] }),
            message
        );
        let txBase64 = Sol.base64Encode(wireTx);
        switch (await _sendSolanaTransaction(txBase64)) {
            case (#err(e)) { return #err("sendTransaction failed: " # e) };
            case (#ok(_))  {}; // tx submitted; mint address is deterministic
        };

        #ok(mintAddressB58)
    };

    // ====================================================================
    // INTERNAL: ICP CANISTER DEPLOYMENT
    // ====================================================================

    private func deployIcpLedger(
        meta           : TokenMeta,
        solMintAddress : Text,
        creator        : Principal,
    ) : async ?Principal {
        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        // Create canister with initial cycles
        let newCanisterId : Principal = try {
            Cycles.add<system>(LEDGER_INIT_CYCLES);
            let { canister_id } = await mgmtCanister.create_canister({
                settings = ?{
                    controllers        = ?[selfPrincipal, OWNER, creator];
                    compute_allocation = null;
                    memory_allocation  = null;
                    freezing_threshold = null;
                };
            });
            canister_id
        } catch (_) { return null };

        // Install WASM
        if (splTemplateWasm.size() > 0) {
            try {
                await mgmtCanister.install_code({
                    mode        = #install;
                    canister_id = newCanisterId;
                    wasm_module = splTemplateWasm;
                    arg         = Blob.fromArray([]);
                });
                // Initialize the ledger
                let ledgerInit : actor {
                    init : ({ name : Text; symbol : Text; decimalsArg : Nat8; mintAddressArg : Text; feeArg : Nat; logoUrlArg : Text; minter : Principal }) -> async Result.Result<(), Text>
                } = actor(Principal.toText(newCanisterId));
                try {
                    ignore await ledgerInit.init({
                        name           = meta.name;
                        symbol         = meta.symbol;
                        decimalsArg    = meta.decimals;
                        mintAddressArg = solMintAddress;
                        feeArg         = 0;
                        logoUrlArg     = meta.logoUrl;
                        minter         = selfPrincipal;
                    });
                } catch (_) {};
            } catch (_) {};
        };
        ?newCanisterId
    };

    /// Owner-only: deposit cycles into an existing (empty) canister, then
    /// install the SPL template WASM and initialise it as the ICRC-1 ledger
    /// for the given token.  Use this to salvage a half-created canister after
    /// adminRetryLedger fails at install_code due to insufficient cycles.
    public shared(msg) func adminFinalizeLedger(
        tokenId             : Nat,
        existingCanisterId  : Principal,
    ) : async Result.Result<Principal, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };

        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let record = switch (tokenOpt) {
            case null  { return #err("Token not found: " # Nat.toText(tokenId)) };
            case (?r)  r;
        };
        if (record.icpCanisterId != null) { return #err("Token already has an ICP canister") };
        if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not loaded") };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);

        // Deposit 1T cycles so install_code has plenty of room
        try {
            Cycles.add<system>(1_000_000_000_000);
            await icApi().deposit_cycles({ canister_id = existingCanisterId });
        } catch (e) { return #err("deposit_cycles failed: " # Error.message(e)) };

        // Install WASM
        try {
            await mgmtCanister.install_code({
                mode        = #install;
                canister_id = existingCanisterId;
                wasm_module = splTemplateWasm;
                arg         = Blob.fromArray([]);
            });
        } catch (e) { return #err("install_code failed: " # Error.message(e)) };

        // Init
        let ledgerInit : actor {
            init : ({ name : Text; symbol : Text; decimalsArg : Nat8; mintAddressArg : Text; feeArg : Nat; logoUrlArg : Text; minter : Principal }) -> async Result.Result<(), Text>
        } = actor(Principal.toText(existingCanisterId));
        try {
            ignore await ledgerInit.init({
                name           = record.meta.name;
                symbol         = record.meta.symbol;
                decimalsArg    = record.meta.decimals;
                mintAddressArg = record.solMintAddress;
                feeArg         = 0;
                logoUrlArg     = record.meta.logoUrl;
                minter         = selfPrincipal;
            });
        } catch (e) { return #err("init failed: " # Error.message(e)) };

        // Save
        tokenRecords := Array.map<TokenRecord, TokenRecord>(tokenRecords, func(r) {
            if (r.id == tokenId) { { r with icpCanisterId = ?existingCanisterId } } else r
        });

        // Register in indexer (best effort)
        try {
            ignore await crosschainIndexer.registerSplToken(
                record.solMintAddress, record.meta.name, record.meta.symbol,
                record.meta.decimals, record.meta.logoUrl
            );
        } catch (_) {};

        #ok(existingCanisterId)
    };

    /// Owner-only diagnostic: try to create+install+init an ICP ledger for a
    /// specific token ID that currently has icpCanisterId = null.
    /// Returns a descriptive error string so you can diagnose failures.
    public shared(msg) func adminRetryLedger(tokenId : Nat) : async Result.Result<Principal, Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };

        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let record = switch (tokenOpt) {
            case null  { return #err("Token not found: " # Nat.toText(tokenId)) };
            case (?r)  r;
        };
        if (record.icpCanisterId != null) { return #err("Token already has an ICP canister") };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);

        // Step 1: create canister — surface error if it fails
        // IC minimum is 500B; send 1.5T so 1T remains for install_code.
        let newCanisterId : Principal = try {
            Cycles.add<system>(1_500_000_000_000);
            let { canister_id } = await mgmtCanister.create_canister({
                settings = ?{
                    controllers        = ?[selfPrincipal, OWNER, record.creatorPrincipal];
                    compute_allocation = null;
                    memory_allocation  = null;
                    freezing_threshold = null;
                };
            });
            canister_id
        } catch (e) { return #err("create_canister failed: " # Error.message(e)) };

        // Step 2: install WASM
        if (splTemplateWasm.size() == 0) { return #err("SPL template WASM not loaded") };
        try {
            await mgmtCanister.install_code({
                mode        = #install;
                canister_id = newCanisterId;
                wasm_module = splTemplateWasm;
                arg         = Blob.fromArray([]);
            });
        } catch (e) { return #err("install_code failed: " # Error.message(e)) };

        // Step 3: init
        let ledgerInit : actor {
            init : ({ name : Text; symbol : Text; decimalsArg : Nat8; mintAddressArg : Text; feeArg : Nat; logoUrlArg : Text; minter : Principal }) -> async Result.Result<(), Text>
        } = actor(Principal.toText(newCanisterId));
        try {
            ignore await ledgerInit.init({
                name           = record.meta.name;
                symbol         = record.meta.symbol;
                decimalsArg    = record.meta.decimals;
                mintAddressArg = record.solMintAddress;
                feeArg         = 0;
                logoUrlArg     = record.meta.logoUrl;
                minter         = selfPrincipal;
            });
        } catch (e) { return #err("init failed: " # Error.message(e)) };

        // Step 4: update the token record
        tokenRecords := Array.map<TokenRecord, TokenRecord>(tokenRecords, func(r) {
            if (r.id == tokenId) {
                { r with icpCanisterId = ?newCanisterId }
            } else { r }
        });

        // Step 5: register in crosschain indexer (best effort)
        try {
            ignore await crosschainIndexer.registerSplToken(
                record.solMintAddress, record.meta.name, record.meta.symbol,
                record.meta.decimals, record.meta.logoUrl
            );
        } catch (_) {};

        #ok(newCanisterId)
    };

    // ====================================================================
    // PUBLIC: MARKETPLACE — LIST
    // ====================================================================

    /// List existing ICP-side tokens for sale on the platform marketplace.
    ///
    /// Prerequisites (caller must do both ICRC-2 approves BEFORE calling this):
    ///  1. On the ICP ledger:
    ///       icrc2_approve({ spender = platform, amount = listingFee + icpLedgerFee })
    ///  2. On the TOKEN's ICRC-1 ledger:
    ///       icrc2_approve({ spender = platform, amount = tokensToDeposit + tokenLedgerFee })
    ///
    /// Use `getListingFeeQuote` to preview the listing fee before approving.
    ///
    /// Only Standard / Premium tokens (those with an icpCanisterId) can be listed.
    public shared(msg) func listTokenForSale(
        tokenId         : Nat,
        tokensToDeposit : Nat,  // raw token units (smallest denomination)
        pricePerUnitE8s : Nat,  // ICP e8s charged to buyer per 1 raw token unit
    ) : async ListResult {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous not allowed") };
        if (tokensToDeposit == 0)  { return #err("Must deposit at least 1 token unit") };
        if (pricePerUnitE8s == 0)  { return #err("Price must be > 0") };

        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let tokenRecord = switch (tokenOpt) {
            case null { return #err("Token not found") };
            case (?r) r;
        };
        let tokenLedgerId = switch (tokenRecord.icpCanisterId) {
            case null { return #err("Standard or Premium tier required — token needs an ICP ledger to list on marketplace") };
            case (?p) p;
        };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        let tokenLedger   = motokoLedgerActor(tokenLedgerId);  // Motoko template → lowercase ok/err
        let icpLedger     = ledgerActor(ICP_LEDGER);

        // Calculate listing fee (price is per display token, so scale by decimals)
        let tokenDecimals = tokenRecord.meta.decimals;
        let listingValueE8s = tokensToDeposit * pricePerUnitE8s / _pow10(tokenDecimals);
        let listFee = Nat.max(listingValueE8s * LIST_FEE_BPS / 10_000, LIST_FEE_MIN_E8S);

        // Pull listing fee in ICP
        let feePull = try {
            await icpLedger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = listFee;
                fee                = null;
                memo               = ?Text.encodeUtf8("Marketplace listing fee");
                created_at_time    = null;
            })
        } catch (e) { return #err("Listing fee payment failed: " # Error.message(e)) };

        switch (feePull) {
            case (#Err(e)) { return #err("Listing fee failed: " # debug_show(e)) };
            case (#Ok(_))  {};
        };

        // Forward fee to treasury (best-effort; fee already collected)
        try {
            let icpFee = try { await icpLedger.icrc1_fee() } catch (_) { ICP_FEE_E8S };
            if (listFee > icpFee * 2) {
                ignore await icpLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = TREASURY; subaccount = null };
                    amount          = listFee - icpFee;
                    fee             = ?icpFee;
                    memo            = ?Text.encodeUtf8("Marketplace listing fee");
                    created_at_time = null;
                });
            };
        } catch (_) {};

        // Pull the tokens into platform escrow
        let tokenLedgerFee = try { await tokenLedger.icrc1_fee() } catch (_) { 0 };
        let tokenPull = try {
            await tokenLedger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = tokensToDeposit;
                fee                = ?tokenLedgerFee;
                memo               = ?Text.encodeUtf8("Marketplace escrow deposit");
                created_at_time    = null;
            })
        } catch (e) {
            // Refund listing fee on token pull failure
            try {
                ignore await icpLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = caller; subaccount = null };
                    amount          = listFee - ICP_FEE_E8S;
                    fee             = ?ICP_FEE_E8S;
                    memo            = ?Text.encodeUtf8("Listing fee refund");
                    created_at_time = null;
                });
            } catch (_) {};
            return #err("Token deposit failed: " # Error.message(e));
        };

        switch (tokenPull) {
            case (#err(e)) {
                try {
                    ignore await icpLedger.icrc1_transfer({
                        from_subaccount = null;
                        to              = { owner = caller; subaccount = null };
                        amount          = listFee - ICP_FEE_E8S;
                        fee             = ?ICP_FEE_E8S;
                        memo            = ?Text.encodeUtf8("Listing fee refund");
                        created_at_time = null;
                    });
                } catch (_) {};
                return #err("Token deposit failed: " # debug_show(e));
            };
            case (#ok(_)) {};
        };

        let listing : Listing = {
            id               = listingCounter;
            tokenId          = tokenId;
            seller           = caller;
            tokenLedger      = tokenLedgerId;
            tokensDeposited  = tokensToDeposit;
            tokensRemaining  = tokensToDeposit;
            pricePerUnitE8s  = pricePerUnitE8s;
            listedAt         = Time.now();
            active           = true;
            totalIcpRaised   = 0;
            tradeCount       = 0;
        };
        listingCounter += 1;
        listings := Array.append(listings, [listing]);
        #ok(listing)
    };

    // ====================================================================
    // PUBLIC: MARKETPLACE — BUY
    // ====================================================================

    /// Buy tokens from an active listing.
    ///
    /// Prerequisite: caller has approved the platform to spend ICP via ICRC-2:
    ///   icrc2_approve({ spender = platform, amount = tokenAmount * pricePerUnitE8s + icpFee })
    ///
    /// Fee split: 1% to platform treasury, 99% (minus ledger fee) to seller.
    public shared(msg) func buyTokens(
        listingId   : Nat,
        tokenAmount : Nat,   // raw token units to buy
    ) : async BuyResult {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous not allowed") };
        if (tokenAmount == 0) { return #err("Amount must be > 0") };

        let listingOpt = Array.find<Listing>(listings, func(l) { l.id == listingId });
        let listing = switch (listingOpt) {
            case null { return #err("Listing not found") };
            case (?l) l;
        };
        if (not listing.active)                   { return #err("Listing is not active") };
        if (tokenAmount > listing.tokensRemaining) { return #err("Not enough tokens available. Available: " # Nat.toText(listing.tokensRemaining)) };
        if (caller == listing.seller)             { return #err("Cannot buy your own listing") };

        let icpLedger     = ledgerActor(ICP_LEDGER);
        let tokenLedger   = motokoLedgerActor(listing.tokenLedger);  // Motoko template → lowercase ok/err
        let selfPrincipal = Principal.fromActor(SolTokenPlatform);

        // Look up token decimals from the token record for correct ICP pricing
        let tokenDecimalsForBuy : Nat8 = switch (Array.find<TokenRecord>(tokenRecords, func(r) { r.id == listing.tokenId })) {
            case (?tr) { tr.meta.decimals };
            case null  { 8 };
        };
        let totalIcpCost = tokenAmount * listing.pricePerUnitE8s / _pow10(tokenDecimalsForBuy);
        let platformFee  = totalIcpCost * TRADE_FEE_BPS / 10_000;
        let sellerAmount = totalIcpCost - platformFee;

        // Pull ICP from buyer
        let icpPull = try {
            await icpLedger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = totalIcpCost;
                fee                = null;
                memo               = ?Text.encodeUtf8("Marketplace buy");
                created_at_time    = null;
            })
        } catch (e) { return #err("ICP payment failed: " # Error.message(e)) };

        switch (icpPull) {
            case (#Err(e)) { return #err("ICP payment failed: " # debug_show(e)) };
            case (#Ok(_))  {};
        };

        // Transfer tokens from escrow to buyer
        let tokenFee = try { await tokenLedger.icrc1_fee() } catch (_) { 0 };
        let tokensNet = if (tokenAmount > tokenFee) { tokenAmount - tokenFee } else { return #err("Token amount too small to cover ledger fee") };

        let tokenXfer = try {
            await tokenLedger.icrc1_transfer({
                from_subaccount = null;
                to              = { owner = caller; subaccount = null };
                amount          = tokensNet;
                fee             = ?tokenFee;
                memo            = ?Text.encodeUtf8("Marketplace sale");
                created_at_time = null;
            })
        } catch (e) {
            // Refund buyer ICP
            try {
                ignore await icpLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = caller; subaccount = null };
                    amount          = totalIcpCost - ICP_FEE_E8S;
                    fee             = ?ICP_FEE_E8S;
                    memo            = ?Text.encodeUtf8("Buy refund");
                    created_at_time = null;
                });
            } catch (_) {};
            return #err("Token transfer to buyer failed: " # Error.message(e));
        };

        switch (tokenXfer) {
            case (#err(e)) {
                try {
                    ignore await icpLedger.icrc1_transfer({
                        from_subaccount = null;
                        to              = { owner = caller; subaccount = null };
                        amount          = totalIcpCost - ICP_FEE_E8S;
                        fee             = ?ICP_FEE_E8S;
                        memo            = ?Text.encodeUtf8("Buy refund");
                        created_at_time = null;
                    });
                } catch (_) {};
                return #err("Token transfer failed: " # debug_show(e));
            };
            case (#ok(_)) {};
        };

        // Pay seller (99% of sale, minus ledger transfer fee — best-effort)
        try {
            ignore await icpLedger.icrc1_transfer({
                from_subaccount = null;
                to              = { owner = listing.seller; subaccount = null };
                amount          = sellerAmount - ICP_FEE_E8S;
                fee             = ?ICP_FEE_E8S;
                memo            = ?Text.encodeUtf8("Marketplace proceeds");
                created_at_time = null;
            });
        } catch (_) {};

        // Platform fee → treasury
        if (platformFee > ICP_FEE_E8S * 2) {
            try {
                ignore await icpLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = TREASURY; subaccount = null };
                    amount          = platformFee - ICP_FEE_E8S;
                    fee             = ?ICP_FEE_E8S;
                    memo            = ?Text.encodeUtf8("Trade fee");
                    created_at_time = null;
                });
            } catch (_) {};
        };

        // Update listing state
        let newRemaining = listing.tokensRemaining - tokenAmount;
        let newRaised    = listing.totalIcpRaised + totalIcpCost;
        let nowExhausted = newRemaining == 0;

        listings := Array.map<Listing, Listing>(listings, func(l) {
            if (l.id == listingId) {
                { l with
                    tokensRemaining = newRemaining;
                    totalIcpRaised  = newRaised;
                    tradeCount      = l.tradeCount + 1;
                    active          = not nowExhausted;
                }
            } else l
        });

        let trade : Trade = {
            id          = tradeCounter;
            listingId   = listingId;
            buyer       = caller;
            tokenAmount = tokenAmount;
            icpPaid     = totalIcpCost;
            platformFee = platformFee;
            timestamp   = Time.now();
        };
        tradeCounter += 1;
        trades := Array.append(trades, [trade]);

        // Auto-graduate to Zenswap when threshold is reached
        if (newRaised >= GRAD_THRESHOLD_E8S) {
            let tOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == listing.tokenId });
            switch (tOpt) {
                case (?t) {
                    if (not t.zenswapListed) {
                        tokenRecords := Array.map<TokenRecord, TokenRecord>(tokenRecords, func(r) {
                            if (r.id == listing.tokenId) { { r with zenswapListed = true } } else r
                        });
                        // TODO: call Zenswap canister when its API is published
                    };
                };
                case _ {};
            };
        };

        #ok(trade)
    };

    // ====================================================================
    // PUBLIC: MARKETPLACE — DELIST
    // ====================================================================

    /// Cancel a listing and return unsold tokens to the seller.
    /// Callable by the seller or the platform owner.
    public shared(msg) func delistToken(listingId : Nat) : async DelistResult {
        let caller = msg.caller;
        let listingOpt = Array.find<Listing>(listings, func(l) { l.id == listingId });
        let listing = switch (listingOpt) {
            case null { return #err("Listing not found") };
            case (?l) l;
        };
        if (listing.seller != caller and not isOwner(caller)) { return #err("Not authorized") };
        if (not listing.active) { return #err("Listing already closed") };

        let tokenLedger = motokoLedgerActor(listing.tokenLedger);  // Motoko template → lowercase ok/err
        let tokenFee    = try { await tokenLedger.icrc1_fee() } catch (_) { 0 };
        let remaining   = listing.tokensRemaining;

        if (remaining > tokenFee) {
            try {
                ignore await tokenLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = listing.seller; subaccount = null };
                    amount          = remaining - tokenFee;
                    fee             = ?tokenFee;
                    memo            = ?Text.encodeUtf8("Delist return");
                    created_at_time = null;
                });
            } catch (_) {};
        };

        listings := Array.map<Listing, Listing>(listings, func(l) {
            if (l.id == listingId) { { l with active = false; tokensRemaining = 0 } } else l
        });
        #ok(remaining)
    };

    // ====================================================================
    // PUBLIC: MARKETPLACE QUERIES
    // ====================================================================

    /// Paginated active listings, newest first.
    public query func getActiveListings(offset : Nat, limit : Nat) : async [Listing] {
        let active = Array.filter<Listing>(listings, func(l) { l.active });
        let n = active.size();
        if (offset >= n or limit == 0) { return [] };
        let rev = Array.tabulate<Listing>(n, func(i) { active[n - 1 - i] });
        let end = Nat.min(offset + limit, n);
        Array.tabulate<Listing>(end - offset, func(i) { rev[offset + i] })
    };

    /// All listings for a specific token (includes delisted / sold-out history).
    public query func getListingsByToken(tokenId : Nat) : async [Listing] {
        Array.filter<Listing>(listings, func(l) { l.tokenId == tokenId })
    };

    /// Single listing lookup.
    public query func getListing(id : Nat) : async ?Listing {
        Array.find<Listing>(listings, func(l) { l.id == id })
    };

    /// Trade history for a listing.
    public query func getTradeHistory(listingId : Nat, offset : Nat, limit : Nat) : async [Trade] {
        let filtered = Array.filter<Trade>(trades, func(t) { t.listingId == listingId });
        let n = filtered.size();
        if (offset >= n or limit == 0) { return [] };
        let end = Nat.min(offset + limit, n);
        Array.tabulate<Trade>(end - offset, func(i) { filtered[offset + i] })
    };

    /// All tokens a buyer has purchased.
    public query func getBuyHistory(buyer : Principal, offset : Nat, limit : Nat) : async [Trade] {
        let filtered = Array.filter<Trade>(trades, func(t) { t.buyer == buyer });
        let n = filtered.size();
        if (offset >= n or limit == 0) { return [] };
        let end = Nat.min(offset + limit, n);
        Array.tabulate<Trade>(end - offset, func(i) { filtered[offset + i] })
    };

    /// Top listings sorted by total ICP raised (trending).
    public query func getTrendingListings(limit : Nat) : async [Listing] {
        let active = Array.filter<Listing>(listings, func(l) { l.active });
        let sorted = Array.sort<Listing>(active, func(a, b) {
            if      (a.totalIcpRaised > b.totalIcpRaised) { #less }
            else if (a.totalIcpRaised < b.totalIcpRaised) { #greater }
            else                                           { #equal }
        });
        let n = Nat.min(sorted.size(), limit);
        Array.tabulate<Listing>(n, func(i) { sorted[i] })
    };

    /// Preview the listing fee (ICP e8s) before approving.
    public query func getListingFeeQuote(tokensToDeposit : Nat, pricePerUnitE8s : Nat, tokenDecimals : Nat8) : async Nat {
        Nat.max(tokensToDeposit * pricePerUnitE8s / _pow10(tokenDecimals) * LIST_FEE_BPS / 10_000, LIST_FEE_MIN_E8S)
    };

    /// Aggregate platform stats including marketplace volume.
    public query func getMarketplaceStats() : async {
        totalListings  : Nat;
        activeListings : Nat;
        totalTrades    : Nat;
        totalIcpVolume : Nat;
    } {
        var vol : Nat = 0;
        for (t in trades.vals()) { vol += t.icpPaid };
        let active = Array.filter<Listing>(listings, func(l) { l.active });
        {
            totalListings  = listings.size();
            activeListings = active.size();
            totalTrades    = trades.size();
            totalIcpVolume = vol;
        }
    };
    // ====================================================================
    // INTERNAL: AUTO METAPLEX METADATA CREATION
    // ====================================================================

    /// Internal: create Metaplex V3 metadata for a freshly-minted SPL token.
    /// Called from createToken — non-fatal (failures swallowed by caller).
    private func _autoCreateMetadata(
        mintAddrB58 : Text,
        pdaB58      : Text,
        name        : Text,
        symbol      : Text,
        uri         : Text,
    ) : async () {
        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) { return };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        let mintBytes : [Nat8] = switch (Sol.base58Decode(mintAddrB58)) {
            case null  { return };
            case (?b)  { if (b.size() < 32) { return }; Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let pdaBytes : [Nat8] = switch (Sol.base58Decode(pdaB58)) {
            case null  { return };
            case (?b)  { if (b.size() < 32) { return }; Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let blockhashB58 = switch (cachedBlockhashB58) {
            case null  { return };
            case (?h)  h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) { return };
        let blockhash : [Nat8] = switch (Sol.base58Decode(blockhashB58)) {
            case null  { return };
            case (?b)  { Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let message = Sol.buildCreateMetadataV3Message(
            payerBytes, mintBytes, pdaBytes, name, symbol, uri, blockhash
        );
        let messageBlob = Blob.fromArray(message);
        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sigBlob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig = Blob.toArray(sigBlob);
        if (sig.size() < 64) { return };
        let wireTx = Sol.assembleSingleSig(
            Array.tabulate<Nat8>(64, func(i) { sig[i] }), message
        );
        ignore await _sendSolanaTransaction(Sol.base64Encode(wireTx));
    };

    // ====================================================================
    // PUBLIC: ICP → SOLANA BRIDGE
    // ====================================================================

    /// Bridge ICP-side tokens to Solana: burns tokens from the caller's ICP
    /// ledger account and mints the equivalent SPL amount to their Solana wallet.
    ///
    /// Prerequisites:
    ///   - Call icrc2_approve on the token's ICRC-1 ledger for `amount` (platform as spender)
    ///   - Provide the Solana wallet address and its pre-computed ATA for the mint
    ///
    /// The ICP tokens are held in the platform account as backing reserve.
    /// To bridge back (Solana → ICP), deposit SPL to the platform's Solana
    /// treasury and the crosschain indexer will mint ICP tokens to your account.
    public shared(msg) func bridgeToSolana(
        tokenId       : Nat,
        amount        : Nat,
        phantomWallet : Text,   // base58 Solana wallet address
        ataAddress    : Text,   // pre-computed Associated Token Account for this wallet
    ) : async Result.Result<Text, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous not allowed") };
        if (amount == 0) { return #err("Amount must be > 0") };

        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let tokenRecord = switch (tokenOpt) {
            case null { return #err("Token not found") };
            case (?r) r;
        };
        let tokenLedgerId = switch (tokenRecord.icpCanisterId) {
            case null { return #err("Token has no ICP ledger (Starter tier not bridgeable)") };
            case (?p) p;
        };

        let selfPrincipal = Principal.fromActor(SolTokenPlatform);
        let tokenLedger   = motokoLedgerActor(tokenLedgerId);  // Motoko template → lowercase ok/err
        let tokenFee      = try { await tokenLedger.icrc1_fee() } catch (_) { 0 };

        // Pull tokens from caller via ICRC-2 transfer_from
        let pullResult = try {
            await tokenLedger.icrc2_transfer_from({
                spender_subaccount = null;
                from               = { owner = caller; subaccount = null };
                to                 = { owner = selfPrincipal; subaccount = null };
                amount             = amount;
                fee                = ?tokenFee;
                memo               = ?Text.encodeUtf8("Bridge to Solana");
                created_at_time    = null;
            })
        } catch (e) { return #err("Token pull failed: " # Error.message(e)) };

        switch (pullResult) {
            case (#err(e)) { return #err("Token pull failed: " # debug_show(e)) };
            case (#ok(_))  {};
        };

        // Validate Solana addresses
        let payerKey = await _getPlatformSolKey();
        if (payerKey.size() < 32) {
            // Refund ICP tokens
            try {
                ignore await tokenLedger.icrc1_transfer({
                    from_subaccount = null;
                    to              = { owner = caller; subaccount = null };
                    amount          = amount - tokenFee;
                    fee             = ?tokenFee;
                    memo            = ?Text.encodeUtf8("Bridge refund – Solana key error");
                    created_at_time = null;
                });
            } catch (_) {};
            return #err("Platform Solana key unavailable");
        };
        let payerBytes = Array.tabulate<Nat8>(32, func(i) { payerKey[i] });

        let mintBytes : [Nat8] = switch (Sol.base58Decode(tokenRecord.solMintAddress)) {
            case null { return #err("Invalid mint address in token record") };
            case (?b) { if (b.size() < 32) { return #err("Mint key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let walletBytes : [Nat8] = switch (Sol.base58Decode(phantomWallet)) {
            case null { return #err("Invalid Solana wallet address") };
            case (?b) { if (b.size() < 32) { return #err("Wallet key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };
        let ataBytes : [Nat8] = switch (Sol.base58Decode(ataAddress)) {
            case null { return #err("Invalid ATA address") };
            case (?b) { if (b.size() < 32) { return #err("ATA key too short") };
                        Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let blockhashB58 = switch (cachedBlockhashB58) {
            case null { return #err("Blockhash not cached — try again in a moment") };
            case (?h) h;
        };
        let cacheAge = (Time.now() - cachedBlockhashAt) / 1_000_000_000;
        if (cacheAge > 120) {
            return #err("Blockhash expired — try again in a moment") };
        let blockhash : [Nat8] = switch (Sol.base58Decode(blockhashB58)) {
            case null { return #err("Blockhash decode failed") };
            case (?b) { Array.tabulate<Nat8>(32, func(i) { b[i] }) };
        };

        let amountU64 : Nat64 = Nat64.fromNat(amount);
        let message = Sol.buildMintToMessage(payerBytes, mintBytes, ataBytes, walletBytes, amountU64, blockhash);
        let messageBlob = Blob.fromArray(message);

        Cycles.add<system>(SCHNORR_SIGN_CYCLES);
        let { signature = sigBlob } = await icApi().sign_with_schnorr({
            message         = messageBlob;
            derivation_path = [];
            key_id          = { algorithm = #ed25519; name = SCHNORR_KEY_NAME };
            aux             = null;
        });
        let sig = Blob.toArray(sigBlob);
        if (sig.size() < 64) { return #err("Signature too short") };

        let wireTx = Sol.assembleSingleSig(Array.tabulate<Nat8>(64, func(i) { sig[i] }), message);
        let txBase64 = Sol.base64Encode(wireTx);
        let txResult = await _sendSolanaTransaction(txBase64);
        switch (txResult) {
            case (#err(e)) {
                // Refund ICP tokens on Solana failure
                try {
                    ignore await tokenLedger.icrc1_transfer({
                        from_subaccount = null;
                        to              = { owner = caller; subaccount = null };
                        amount          = amount - tokenFee;
                        fee             = ?tokenFee;
                        memo            = ?Text.encodeUtf8("Bridge refund – Solana error");
                        created_at_time = null;
                    });
                } catch (_) {};
                return #err("Solana mint failed: " # e);
            };
            case (#ok(_)) {};
        };

        #ok("submitted")
    };

    // ====================================================================
    // PUBLIC: CREATOR FEE CONTROLS
    // ====================================================================

    /// Token creator: update per-token marketplace fee settings.
    /// Locked settings can only be unlocked by the platform owner.
    public shared(msg) func updateTokenSettings(
        tokenId  : Nat,
        settings : CreatorSettings,
    ) : async Result.Result<(), Text> {
        let caller = msg.caller;
        let tokenOpt = Array.find<TokenRecord>(tokenRecords, func(r) { r.id == tokenId });
        let tokenRecord = switch (tokenOpt) {
            case null { return #err("Token not found") };
            case (?r) r;
        };
        if (tokenRecord.creatorPrincipal != caller and not isOwner(caller)) {
            return #err("Only the token creator or platform owner can update settings");
        };
        // Respect existing lock (only owner can override)
        let existing = Array.find<(Nat, CreatorSettings)>(creatorSettingsMap, func((k, _)) { k == tokenId });
        switch (existing) {
            case (?(_, s)) {
                if (s.locked and not isOwner(caller)) {
                    return #err("Token settings are locked — contact platform support");
                };
            };
            case null {};
        };
        // Upsert the settings
        if (existing == null) {
            creatorSettingsMap := Array.append(creatorSettingsMap, [(tokenId, settings)]);
        } else {
            creatorSettingsMap := Array.map<(Nat, CreatorSettings), (Nat, CreatorSettings)>(
                creatorSettingsMap, func((k, v)) {
                    if (k == tokenId) { (k, settings) } else { (k, v) }
                }
            );
        };
        #ok()
    };

    /// Get creator settings for a token (null if none set — defaults apply).
    public query func getCreatorSettings(tokenId : Nat) : async ?CreatorSettings {
        switch (Array.find<(Nat, CreatorSettings)>(creatorSettingsMap, func((k, _)) { k == tokenId })) {
            case (?(_, s)) { ?s };
            case null      { null };
        }
    };

    // ====================================================================
    // PUBLIC: SUPPORT TICKETS
    // ====================================================================

    /// Submit a support ticket. Anonymous callers are rejected.
    public shared(msg) func submitSupportTicket(
        subject : Text,
        message : Text,
        tokenId : ?Nat,
    ) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        if (Principal.isAnonymous(caller)) { return #err("Anonymous not allowed") };
        if (Text.size(subject) == 0) { return #err("Subject required") };
        if (Text.size(message) == 0) { return #err("Message required") };
        if (Text.size(message) > 5_000) { return #err("Message too long (max 5000 chars)") };
        let ticket : SupportTicket = {
            id         = ticketCounter;
            caller     = caller;
            subject    = subject;
            message    = message;
            tokenId    = tokenId;
            status     = #Open;
            createdAt  = Time.now();
            adminNotes = "";
        };
        ticketCounter  += 1;
        supportTickets := Array.append(supportTickets, [ticket]);
        #ok(ticket.id)
    };

    /// Owner-only: list all support tickets.
    public shared query(msg) func adminListTickets() : async [SupportTicket] {
        if (not isOwner(msg.caller)) { return [] };
        supportTickets
    };

    /// Get your own support tickets.
    public shared query(msg) func getMyTickets() : async [SupportTicket] {
        Array.filter<SupportTicket>(supportTickets, func(t) { t.caller == msg.caller })
    };

    /// Owner-only: update a support ticket's status and add admin notes.
    public shared(msg) func adminUpdateTicket(
        ticketId   : Nat,
        status     : TicketStatus,
        adminNotes : Text,
    ) : async Result.Result<(), Text> {
        if (not isOwner(msg.caller)) { return #err("Unauthorized") };
        var found = false;
        supportTickets := Array.map<SupportTicket, SupportTicket>(supportTickets, func(t) {
            if (t.id == ticketId) {
                found := true;
                { t with status = status; adminNotes = adminNotes }
            } else t
        });
        if (found) #ok() else #err("Ticket not found")
    };

    system func postupgrade() {
        // Refresh Solana blockhash every 20 seconds so _createSolanaMint
        // always has a fresh cached value without making a live RPC call
        // during the consensus-sensitive token creation path.
        ignore Timer.recurringTimer<system>(#seconds(20), func() : async () {
            ignore await refreshSolanaBlockhash();
        });
        // Auto-refresh ICP/XDR exchange rate every 5 minutes to keep fee quotes accurate.
        ignore Timer.recurringTimer<system>(#seconds(300), func() : async () {
            ignore await refreshXdrRate();
        });
    };


}
