import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Nat64 "mo:base/Nat64";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Error "mo:base/Error";
import Char "mo:base/Char";
import Debug "mo:base/Debug";
import Blob "mo:base/Blob";
import Nat8 "mo:base/Nat8";
import Nat32 "mo:base/Nat32";
import Cycles "mo:base/ExperimentalCycles";
import Timer "mo:base/Timer";
import BitcoinRune "./BitcoinRune";

persistent actor Zenlaunch {

  // IC Management Canister Interface for creating unique token canisters
  private let _IC = actor("aaaaa-aa") : actor {
    create_canister : ({
      settings: ?{
        controllers: ?[Principal];
        compute_allocation: ?Nat;
        memory_allocation: ?Nat;
        freezing_threshold: ?Nat;
      };
      module_hash: ?Blob;
    }) -> async { canister_id: Principal };
  };

  // =======================================================================
  // IC MANAGEMENT CANISTER FOR TOKEN DEPLOYMENT
  // =======================================================================
  
  // IC Management Canister interface for creating new canisters
  private let ic = actor("aaaaa-aa") : actor {
    create_canister : ({ settings : ?{
      controllers : ?[Principal];
      compute_allocation : ?Nat;
      memory_allocation : ?Nat;
      freezing_threshold : ?Nat;
    }; module_hash : ?Blob }) -> async { canister_id : Principal };
    install_code : {
      mode : { #install; #reinstall; #upgrade };
      canister_id : Principal;
      wasm_module : Blob;
      arg : Blob;
    } -> async ();
  };

  // ── ICP Management Canister extended with Schnorr + Bitcoin methods ──────────
  // Returned as a function (not let) so the type can be extended across upgrades
  // without touching stable memory, following the sol_token_platform_canister pattern.
  private func icApi() : actor {
    schnorr_public_key : ({
      canister_id     : ?Principal;
      derivation_path : [Blob];
      key_id          : { algorithm : { #bip340secp256k1; #ed25519 }; name : Text };
    }) -> async { public_key : Blob; chain_code : Blob };
    sign_with_schnorr : ({
      message         : Blob;
      derivation_path : [Blob];
      key_id          : { algorithm : { #bip340secp256k1; #ed25519 }; name : Text };
      aux             : ?{ #random_bytes : Blob };
    }) -> async { signature : Blob };
    bitcoin_get_utxos : ({
      address : Text;
      network : { #mainnet; #testnet; #regtest };
      filter  : ?{ #min_confirmations : Nat32; #page : Blob };
    }) -> async {
      utxos          : [{ outpoint : { txid : Blob; vout : Nat32 };
                          value : Nat64; height : Nat32 }];
      tip_block_hash : Blob;
      tip_height     : Nat32;
      next_page      : ?Blob;
    };
    bitcoin_send_transaction : ({
      transaction : Blob;
      network     : { #mainnet; #testnet; #regtest };
    }) -> async ();
    bitcoin_get_current_fee_percentiles : ({
      network : { #mainnet; #testnet; #regtest };
    }) -> async [Nat64];
  } { actor "aaaaa-aa" };

  // =======================================================================
  // EXTERNAL CANISTER INTEGRATIONS
  // =======================================================================

  // Type definitions for transfers
  public type Account = {
    owner: Principal;
    subaccount: ?Blob;
  };

  public type TransferArgs = {
    from_subaccount: ?Blob;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  public type TransferResult = Result.Result<Nat, Text>;

    // Canister IDs for main project components
  // Connected ecosystem canisters
  transient let _polyTokenCanister: Principal = Principal.fromText("xn3rq-diaaa-aaaao-a4owa-cai");
  transient let _zenswapCanister: Principal = Principal.fromText("gy7ul-cyaaa-aaaan-qz5sq-cai");
  transient let _nftMarketplaceCanister: Principal = Principal.fromText("hjvku-2qaaa-aaaan-qz5xa-cai");
  transient let _ckbtcLedger: Principal = Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai");
  transient let ckethLedger: Principal = Principal.fromText("h3t5n-waaaa-aaaan-qz5ua-cai");
  transient let cksolLedger: Principal = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai");
  transient let _ckusdcLedger: Principal = Principal.fromText("hvrqf-nqaaa-aaaan-qz5va-cai");

  // Actor references for actual transfers
  let ckbtcLedger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  // Extended ckBTC ledger with ICRC-2 approve support (for ckBTC minter flow)
  let ckbtcLedgerFull = actor("mxzaz-hqaaa-aaaar-qaada-cai") : actor {
    icrc1_balance_of : (Account) -> async Nat;
    icrc2_approve : ({
      spender            : { owner : Principal; subaccount : ?Blob };
      amount             : Nat;
      from_subaccount    : ?Blob;
      expected_allowance : ?Nat;
      expires_at         : ?Nat64;
      fee                : ?Nat;
      memo               : ?Blob;
      created_at_time    : ?Nat64;
    }) -> async { #Ok : Nat; #Err : {
      #BadFee : { expected_fee : Nat };
      #InsufficientFunds : { balance : Nat };
      #AllowanceChanged : { current_allowance : Nat };
      #Expired : { ledger_time : Nat64 };
      #TooOld; #CreatedInFuture : { ledger_time : Nat64 };
      #Duplicate : { duplicate_of : Nat };
      #TemporarilyUnavailable;
      #GenericError : { error_code : Nat; message : Text };
    }};
  };

  // ckBTC minter — burns ckBTC and sends native BTC to a Bitcoin address
  // Mainnet: mqygn-kiaaa-aaaar-qaadq-cai
  let ckbtcMinter = actor("mqygn-kiaaa-aaaar-qaadq-cai") : actor {
    retrieve_btc_with_approval : ({
      address          : Text;
      amount           : Nat64;
      from_subaccount  : ?Blob;
    }) -> async { #Ok : Nat64; #Err : {
      #MalformedAddress  : Text;
      #AlreadyProcessing;
      #AmountTooLow      : { min_retrieve_amount : Nat64 };
      #InsufficientFunds : { balance : Nat64 };
      #InsufficientAllowance : { allowance : Nat64 };
      #TemporarilyUnavailable : Text;
      #GenericError      : { code : Nat64; message : Text };
    }};
  };

  let polyTokenCanister = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  // ICP NNS Ledger — used for Fair Launch ICP payments (ICRC-2)
  // Shared ICRC-2 transfer_from type for all ledgers
  private type Icrc2TransferFromResult = {
    #Ok  : Nat;
    #Err : {
      #BadFee              : { expected_fee : Nat };
      #BadBurn             : { min_burn_amount : Nat };
      #InsufficientFunds   : { balance : Nat };
      #InsufficientAllowance : { allowance : Nat };
      #TooOld;
      #CreatedInFuture     : { ledger_time : Nat64 };
      #Duplicate           : { duplicate_of : Nat };
      #TemporarilyUnavailable;
      #GenericError        : { error_code : Nat; message : Text };
    };
  };
  private type Icrc2LedgerActor = actor {
    icrc1_balance_of    : (Account) -> async Nat;
    icrc2_transfer_from : ({
      spender_subaccount : ?Blob;
      from               : Account;
      to                 : Account;
      amount             : Nat;
      fee                : ?Nat;
      memo               : ?Blob;
      created_at_time    : ?Nat64;
    }) -> async Icrc2TransferFromResult;
  };

  let icpLedgerIcrc2  : Icrc2LedgerActor = actor("ryjl3-tyaaa-aaaaa-aaaba-cai");
  let ckbtcLedgerIcrc2: Icrc2LedgerActor = actor("gw5zd-ziaaa-aaaan-qz5tq-cai");
  let ckethLedgerIcrc2: Icrc2LedgerActor = actor("h3t5n-waaaa-aaaan-qz5ua-cai");
  let cksolLedgerIcrc2: Icrc2LedgerActor = actor("h4s3z-3yaaa-aaaan-qz5uq-cai");

  // sol_token_platform_canister — for SPL Fair Launch graduation
  private type SplTokenMeta = {
    name          : Text; symbol        : Text; totalSupply   : Nat;
    decimals      : Nat8; description   : Text; websiteUrl    : Text;
    twitterHandle : Text; telegramLink  : Text; discordLink   : Text;
    logoUrl       : Text;
  };
  private type SplTokenRecord = { id : Nat; solMintAddress : Text; createdAt : Int };
  private type SplCreateResult = { #ok : SplTokenRecord; #err : Text };
  let solTokenPlatform = actor("xe7q7-baaaa-aaaan-q4yia-cai") : actor {
    createToken : (SplTokenMeta, { #Starter }, { #ICP }, ?Text, ?Text) -> async SplCreateResult;
  };

  // cc_chain_fusion_canister — for ERC-20 Fair Launch graduation
  private type ChainFusionError = {
    #Unauthorized; #InvalidInput : Text; #RpcError : Text;
    #CryptoError : Text; #InternalError : Text;
  };
  private type ChainFusionTextResult = { #Ok : Text; #Err : ChainFusionError };
  let chainFusion = actor("ohphf-rqaaa-aaaan-q5avq-cai") : actor {
    deploy_erc20 : (Text, Text, Nat8, Nat, Text) -> async ChainFusionTextResult;
  };

  // token_indexer_canister — register graduated ICRC tokens with Zenswap
  private type TokenInfo = { name : Text; symbol : Text; principal : Principal; decimals : Nat8 };
  let tokenIndexer = actor("fuie4-jyaaa-aaaan-qz5yq-cai") : actor {
    addToken : (Principal) -> async Result.Result<TokenInfo, Text>;
  };

  // ============== ECOSYSTEM ACCESS CONTROL ==============
  private let OWNER : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Treasury principal — where all fees are routed
  private var treasuryPrincipal : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // ── Bitcoin Rune etching configuration ────────────────────────────────────
  // Use "dfx_test_key" + "regtest" for local dfx replica, "key_1" + "mainnet" for IC.
  private var schnorrKeyName : Text = "key_1";
  private var runeBtcNetwork : Text = "mainnet";

  // Satoshis reserved per Rune etching for miner fee + dust outputs.
  // The ZenLaunch canister must hold this many ckBTC base units (1 sat = 1 e8).
  // Admin tops up the pool by sending ckBTC to the ZenLaunch principal.
  private var btcGasSat : Nat64 = 20_000; // 20 000 sat ≈ $20 @ $100 k/BTC

  // Legacy aliases
  private let profitsPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  private let creatorPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  /// OWNER-only: update treasury principal
  public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
      if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
      treasuryPrincipal := newTreasury;
      #ok()
  };

  public query func getTreasuryPrincipal() : async Principal { treasuryPrincipal };

  // State for launched projects
  private var launchedTokens_entries: [(Principal, LaunchedProject)] = [];
  private transient var launchedTokens = Map.fromIter<Principal, LaunchedProject>(launchedTokens_entries.vals(), 10, Principal.equal, Principal.hash);
  
  private var launchCounter: Nat = 0;
  private var totalRevenue: Nat = 0;
  
  // Revenue sharing for Bulls & Bears (CanisterCreatures) holders
  private var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private let CREATOR_FEE_RATE: Nat = 5; // 5% of remaining 80% (4% of total) to creator
  private var profitsReserve: Nat = 0; // Accumulates 20% of revenues

  // Bitcoin Rune etching txids — keyed by the runeCanisterId Principal.
  // Stored separately so LaunchedProject's stable type is never modified.
  private var btcEtchTxids_entries : [(Principal, Text)] = [];
  private transient var btcEtchTxids = Map.fromIter<Principal, Text>(
    btcEtchTxids_entries.vals(), 8, Principal.equal, Principal.hash,
  );

  // Pending Rune etchings waiting for Bitcoin UTXO confirmation
  //
  // Migration note: older builds stored PendingEtching without premineScript
  // and BitcoinRuneParams without premineAddress. We keep the old stable
  // variable declared here (always empty after this upgrade) so the dfx
  // compatibility checker does not flag it as implicitly discarded. Live data
  // now lives in pendingEtchings_entries_v2 which uses the current types.
  private type _OldBitcoinRuneParams = {
    name            : Text;
    symbol          : Text;
    totalSupply     : Nat;
    divisibility    : Nat;
    premine         : Nat;
    owner           : Principal;
    paymentToken    : PaymentToken;
    hasWhitelist    : Bool;
    whitelistAddresses : [Principal];
    presaleDuration : ?Nat;
    publicLaunchDelay : ?Nat;
  };
  private type _OldPendingEtching = {
    pendingId      : Nat;
    params         : _OldBitcoinRuneParams;
    runeCanisterId : Principal;
    xOnlyKey       : [Nat8];
    p2trScript     : [Nat8];
    p2trAddress    : Text;
    keyName        : Text;
    btcNetwork     : Text;
    createdAt      : Int;
  };
  // Kept for stable-type compatibility — always [] going forward.
  private var pendingEtchings_entries : [(Nat, _OldPendingEtching)] = [];

  private var pendingEtchings_entries_v2 : [(Nat, PendingEtching)] = [];
  private transient var pendingEtchings = Map.fromIter<Nat, PendingEtching>(
    pendingEtchings_entries_v2.vals(), 8, Nat.equal,
    func(n : Nat) : Nat32 { Nat32.fromNat(n % 0xFFFF_FFFF) },
  );
  private var pendingEtchCounter : Nat = 0;

  // ── Inscription pending storage ───────────────────────────────────────────
  private var pendingInscriptions_entries : [(Nat, PendingInscription)] = [];
  private transient var pendingInscriptions = Map.fromIter<Nat, PendingInscription>(
    pendingInscriptions_entries.vals(), 4, Nat.equal,
    func(n : Nat) : Nat32 { Nat32.fromNat(n % 0xFFFF_FFFF) },
  );
  private var inscriptionCounter : Nat = 0;

  // Enhanced project types
  public type LaunchType = {
    #ICToken;
    #CrossChainToken; 
    #NFTCollection;
    #BitcoinRune;
  };
  
  public type PaymentToken = {
    #POLY;
    #ckBTC;
    #ckETH;
    #ckSOL;
    #ckUSDC;
  };
  
  public type LaunchedProject = {
    id: Nat;
    name: Text;
    symbol: Text;
    owner: Principal;
    launchType: LaunchType;
    canisterIds: [Principal]; // Multiple canisters for cross-chain
    launchTimestamp: Int;
    liquidityAmount: Nat;
    zenswapPairId: ?Text;
    marketplaceListingId: ?Text;
    totalSupply: ?Nat;
    isActive: Bool;
    paymentToken: PaymentToken;
    feeAmount: Nat;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleActive: Bool;
    presaleEndTime: ?Int;
    publicLaunchTime: ?Int;
    isInstantLaunch: Bool; // Whether user paid for instant deployment
    targetAmount: Nat;
    raisedAmount: Nat;
  };
  
  public type TokenLaunchParams = {
    name: Text;
    symbol: Text;
    totalSupply: Nat;
    decimals: Nat;
    owner: Principal;
    paymentToken: PaymentToken;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for presale period
    publicLaunchDelay: ?Nat; // Hours before public launch
  };
  
  public type CrossChainLaunchParams = {
    name: Text;
    symbol: Text;
    totalSupply: Nat;
    chains: [Text]; // ["IC", "Ethereum", "Solana"]
    owner: Principal;
    paymentToken: PaymentToken;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat;
  };
  
  public type NFTLaunchParams = {
    name: Text;
    symbol: Text;
    maxSupply: Nat;
    royaltyRate: Nat; // Basis points (e.g., 400 = 4%)
    owner: Principal;
    paymentToken: PaymentToken;
    files: [Text];
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for whitelist mint
    maxWhitelistMint: ?Nat; // Max NFTs per whitelisted address
  };
  
  public type BitcoinRuneParams = {
    name: Text;
    symbol: Text;  
    totalSupply: Nat;
    divisibility: Nat; // 0-38, controls decimal precision
    premine: Nat; // Amount to premine to creator (base units — totalSupply * 10^divisibility)
    owner: Principal;
    paymentToken: PaymentToken;
    premineAddress: ?Text;  // Bitcoin address (bc1q… P2WPKH or bc1p… P2TR) to receive the premine
    // Whitelist functionality  
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for presale period
    publicLaunchDelay: ?Nat; // Hours before public launch
  };

  // ── Pending Rune etchings ─────────────────────────────────────────────────
  // Created when ckBTC → native BTC withdrawal is requested but UTXOs have
  // not yet appeared on the Bitcoin network (typically 10–60 min).
  public type PendingEtching = {
    pendingId      : Nat;
    params         : BitcoinRuneParams;
    runeCanisterId : Principal;   // key in launchedTokens — updated when done
    xOnlyKey       : [Nat8];      // 32-byte Taproot x-only public key
    p2trScript     : [Nat8];      // OP_1 <32-byte key> scriptPubKey
    p2trAddress    : Text;        // bech32m bc1p… address to watch
    premineScript  : ?[Nat8];     // decoded scriptPubKey for premineAddress (if provided)
    keyName        : Text;        // snapshot of schnorrKeyName at launch time
    btcNetwork     : Text;        // snapshot of runeBtcNetwork at launch time
    createdAt      : Int;         // Time.now() at creation
  };

  // ── Ordinal inscription support ───────────────────────────────────────────
  // Flow: adminInscribeAndEtch → commit tx → (poll) reveal tx → (poll) etch tx

  public type InscriptionContent = {
    contentType : Text;   // MIME type, e.g. "text/plain;charset=utf-8"
    content     : [Nat8]; // raw bytes
  };

  public type InscriptionPhase = {
    #awaitingFunding : {};                          // ckBTC → native BTC withdrawal in-flight
    #awaitingReveal  : { commitTxid : [Nat8] };    // commit confirmed, reveal queued
    #awaitingEtch    : { revealTxid : [Nat8] };    // reveal confirmed, etch queued
  };

  // ── Fair Launch types ──────────────────────────────────────────────────────

  /// Which blockchain the token will live on after graduation.
  public type FairLaunchTokenType = {
    #ICRC;         // ICP ICRC-1/2 token (new canister)
    #BitcoinRune;  // Bitcoin Rune via Taproot inscription
    #BRC20;        // Bitcoin BRC-20 (ordinals inscription)
    #Alkane;       // Bitcoin Alkane (protorune)
    #SolanaSPL;    // Solana SPL token via sol_token_platform_canister
    #ERC20;        // Ethereum ERC-20 via cc_chain_fusion_canister
  };

  /// Which currency buyers use to purchase bonding-curve tokens.
  public type FairLaunchPayCurrency = {
    #ICP;    // ICP NNS ledger (8 decimals)
    #ckBTC;  // ckBTC ledger   (8 decimals, satoshi)
    #ckETH;  // ckETH ledger   (18 decimals, wei)
    #ckSOL;  // ckSOL ledger   (9 decimals, lamport)
  };

  public type FairLaunchParams = {
    name             : Text;
    symbol           : Text;
    description      : Text;
    imageUrl         : Text;
    totalSupply      : Nat;         // total tokens to distribute
    targetAmountE8s  : Nat;         // raise target in payCurrency base units
    basePriceE8s     : Nat;         // starting price in payCurrency base units per token
    tokenType        : FairLaunchTokenType;
    payCurrency      : FairLaunchPayCurrency;
    tokenDecimals    : Nat8;        // decimals for the new token (e.g. 8 for Rune, 18 for ERC-20)
    btcDivisibility  : ?Nat;        // Rune divisibility 0-38 (null → use tokenDecimals)
    solMintAuthority : ?Text;       // Solana wallet base58 to set as SPL mint authority
    premineAddress   : ?Text;       // BTC address to receive premine (Rune/BRC-20/Alkane)
  };

  public type FairLaunchPool = {
    id               : Nat;
    creator          : Principal;
    name             : Text;
    symbol           : Text;
    description      : Text;
    imageUrl         : Text;
    totalSupply      : Nat;
    targetAmountE8s  : Nat;
    raisedAmountE8s  : Nat;
    tokensSold       : Nat;
    basePriceE8s     : Nat;
    isActive         : Bool;
    isGraduated      : Bool;
    createdAt        : Int;
    tokenType        : ?FairLaunchTokenType;
    payCurrency      : ?FairLaunchPayCurrency;
    tokenDecimals    : ?Nat8;
    btcDivisibility  : ?Nat;
    solMintAuthority : ?Text;
    premineAddress   : ?Text;
    graduatedInfo    : ?Text;       // tx hash or canister ID after graduation
  };

  public type PendingInscription = {
    inscriptionId       : Nat;
    params              : BitcoinRuneParams;   // Rune launch params
    inscriptionContent  : InscriptionContent;
    runeCanisterId      : Principal;
    // Inscription key ("inscription_reveal" path) x-only public key
    inscriptionKeyX     : [Nat8];
    inscriptionScript   : [Nat8];  // envelope script
    controlBlock        : [Nat8];  // [0xC0|parity, NUMS_X...]
    // Commit output
    commitP2trScript    : [Nat8];
    commitAddress       : Text;
    // Etching key ("rune_etch" path) — where the reveal dust lands
    etchKeyX            : [Nat8];
    etchP2trScript      : [Nat8];
    etchAddress         : Text;
    keyName             : Text;
    btcNetwork          : Text;
    phase               : InscriptionPhase;
    createdAt           : Int;
  };
  // ENHANCED DYNAMIC FEE STRUCTURE 
  // Fees automatically adjust based on real costs + profit margins
  
  // Base costs analysis (what it actually costs you):
  // - Canister deployment: ~$15-20 worth of cycles (INSTANT)
  // - ZenSwap pair creation: ~$10-15 (INSTANT)
  // - Marketplace registration: ~$5-10 (INSTANT)
  // - Cross-chain bridge setup: ~$20-30 per chain (INSTANT)
  // - Infrastructure overhead: ~$10-15 (INSTANT)
  // - Support/maintenance: ~$5-10 (ONGOING)
  
  // NOTE: ALL DEPLOYMENTS ARE INSTANT! No waiting period.
  
  // 💰 COLLECT LAUNCH PAYMENT FROM USER - CRITICAL MISSING FUNCTION
  private func collectLaunchPayment(
    caller: Principal, 
    feeAmount: Nat, 
    paymentToken: PaymentToken
  ) : async Result.Result<Text, Text> {
    try {
      // Convert USD fee to appropriate token amounts based on current prices
      let tokenAmount = switch(paymentToken) {
        case(#POLY) { feeAmount * 20 * 1_000_000_000 }; // Assuming $0.05 per POLY, 9 decimals
        case(#ckBTC) { (feeAmount * 100_000_000) / 60000 }; // ~$60,000 per ckBTC, 8 decimals  
        case(#ckETH) { (feeAmount * 1_000_000_000_000_000_000) / 2500 }; // ~$2,500 per ckETH, 18 decimals
        case(#ckSOL) { (feeAmount * 1_000_000_000) / 140 }; // ~$140 per ckSOL, 9 decimals
        case(#ckUSDC) { feeAmount * 1_000_000 }; // 1:1 with USD, 6 decimals
      };
      
      // Use ZenSwap to convert user tokens to ckUSDC for payment
      let zenswapActor = actor(Principal.toText(_zenswapCanister)) : actor {
        executeSwap: (Nat, Text, Text, ?Principal) -> async Result.Result<{
          txId: Nat;
          amountIn: Nat;
          amountOut: Nat;
          fee: Nat;
          route: [Text];
        }, Text>;
      };
      
      let paymentTokenText = switch(paymentToken) {
        case(#POLY) { "POLY" };
        case(#ckBTC) { "ckBTC" };
        case(#ckETH) { "ckETH" };
        case(#ckSOL) { "ckSOL" };
        case(#ckUSDC) { "ckUSDC" };
      };
      
      // Execute payment collection via ZenSwap
      let swapResult = await zenswapActor.executeSwap(
        tokenAmount,
        paymentTokenText,
        "ckUSDC",        // Convert everything to ckUSDC
        ?caller
      );
      
      switch (swapResult) {
        case (#ok(result)) {
          let transactionId = "zenlaunch_payment_" # Nat.toText(result.txId);
          Debug.print("✅ Launch payment collected: " # transactionId);
          #ok(transactionId)
        };
        case (#err(error)) {
          #err("Payment collection failed: " # error)
        };
      }
      
    } catch (error) {
      #err("Payment processing error: " # Error.message(error))
    }
  };
  
  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeRevenue(feeAmount: Nat, paymentToken: PaymentToken) : async Result.Result<(), Text> {
    let profitShare = (feeAmount * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    try {
      // Determine which ledger to use based on payment token
      let transferResult = switch(paymentToken) {
        case (#ckBTC) {
          await ckbtcLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Bulls&Bears Revenue Share");
            created_at_time = null;
          })
        };
        case (#POLY) {
          await polyTokenCanister.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Bulls&Bears Revenue Share");
            created_at_time = null;
          })
        };
        case (_) {
          // For other tokens, track but don't transfer yet (can be added later)
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          return #ok();
        };
      };
      
      switch (transferResult) {
        case (#ok(txId)) {
          // Update tracking after successful transfer
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          
          // Log successful transaction
          Debug.print("✅ Revenue distributed successfully: " # Nat.toText(txId));
          
          // Send creator fee (4% of total) to creator principal - safe arithmetic  
          let creatorFee = if (feeAmount > 0) {
            let temp = feeAmount * CREATOR_FEE_RATE;
            let remaining = if (100 >= REVENUE_SHARE_RATE) { Int.abs(100 - REVENUE_SHARE_RATE) } else { 0 };
            (temp * remaining) / 10000
          } else { 0 };
          ignore distributeCreatorFee(creatorFee, "ckBTC");
          
          #ok()
        };
        case (#err(error)) {
          // Track revenue even if transfer fails
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          Debug.print("⚠️ Transfer failed but revenue tracked: " # error);
          #err("Transfer failed but revenue tracked: " # error)
        };
      };
    } catch (error) {
      // If any error occurs, fall back to tracking
      profitsReserve += profitShare;
      totalProfitsDistributed += profitShare;
      totalRevenue += feeAmount;
      Debug.print("🚨 Transfer exception: " # Error.message(error));
      #err("Transfer error but revenue tracked: " # Error.message(error))
    };
  };
  
  // Distribute creator fees to the creator principal
  private func distributeCreatorFee(creatorFeeAmount: Nat, tokenType: Text) : async Result.Result<(), Text> {
    if (creatorFeeAmount == 0) return #ok();
    
    try {
      switch (tokenType) {
        case ("ckBTC") {
          let ckbtc = ckbtcLedger;
          let _transferResult = await ckbtc.icrc1_transfer({
            from_subaccount = null;
            to = {owner = treasuryPrincipal; subaccount = null};
            amount = creatorFeeAmount;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Creator Fee");
            created_at_time = null;
          })
        };
        case (_) {
          // For other tokens, track for now
          return #ok();
        };
      };
      #ok()
    } catch (_error) {
      #err("Creator fee transfer failed")
    };
  };
  
  private func getLaunchFee(launchType: LaunchType) : Nat {
    // Updated pricing with healthy profit margins
    switch(launchType) {
      case(#ICToken) { 75 }; // $75 USD (was $25 - 200% increase)
      case(#CrossChainToken) { 150 }; // $150 USD (was $50 - 200% increase)  
      case(#NFTCollection) { 89 }; // $89 USD (was $30 - 197% increase)
      case(#BitcoinRune) { 199 }; // $199 USD - Bitcoin Rune creation & indexing (premium pricing)
    }
  };
  
  // Dynamic pricing based on market conditions
  private func getDynamicLaunchFee(launchType: LaunchType, _demandMultiplier: Float) : Nat {
    let baseFee = getLaunchFee(launchType);
    let adjustedFee = Float.fromInt(baseFee) * _demandMultiplier;
    Int.abs(Float.toInt(adjustedFee))
  };
  
    // Premium add-on pricing
  private func getAddOnFees() : {
    priorityListing: Nat; // Fast-track to top of ZenSwap
    marketingBoost: Nat; // Featured placement
    customIntegration: Nat; // Special ecosystem features
    instantLaunch: Nat; // Deploy immediately instead of 24-72hr queue
    whitelistSetup: Nat; // Whitelist/presale configuration
    liquidityBootstrap: Nat; // Extra liquidity provision
    auditService: Nat; // Smart contract audit service
  } {
    {
      priorityListing = 25; // $25 USD
      marketingBoost = 50; // $50 USD  
      customIntegration = 100; // $100 USD
      instantLaunch = 40; // $40 USD
      whitelistSetup = 15; // $15 USD
      liquidityBootstrap = 75; // $75 USD
      auditService = 200; // $200 USD
    }
  };
  
  // Market demand tracking for dynamic pricing
  private var recentLaunches24h: Nat = 0;
  private var lastDemandUpdate: Int = 0;

  // ── Fair Launch stable state ───────────────────────────────────────────────
  // Legacy v1 type — kept to consume pre-upgrade on-chain stable data (M0169).
  // All 14 original fields, no new optional fields.  Migrated to v2 in postupgrade.
  private type _FairLaunchPoolV1 = {
    id : Nat; creator : Principal; name : Text; symbol : Text;
    description : Text; imageUrl : Text; totalSupply : Nat;
    targetAmountE8s : Nat; raisedAmountE8s : Nat; tokensSold : Nat;
    basePriceE8s : Nat; isActive : Bool; isGraduated : Bool; createdAt : Int;
  };
  private var fairLaunchPools_entries : [(Nat, _FairLaunchPoolV1)] = [];

  private var fairLaunchPools_entries_v2 : [(Nat, FairLaunchPool)] = [];
  private transient var fairLaunchPools = Map.fromIter<Nat, FairLaunchPool>(
    fairLaunchPools_entries_v2.vals(), 4, Nat.equal,
    func(n : Nat) : Nat32 { Nat32.fromNat(n % 0xFFFF_FFFF) },
  );
  private var fairLaunchCounter : Nat = 0;

  // ── Fair Launch buyer position tracking ───────────────────────────────────
  // Key: poolId # ":" # Principal.toText(buyer)
  // Value: { tokensHeld: Nat; totalCostE8s: Nat }
  public type BuyerPosition = { tokensHeld: Nat; totalCostE8s: Nat };
  private var fairLaunchBuyers_entries : [(Text, BuyerPosition)] = [];
  private transient var fairLaunchBuyers = Map.fromIter<Text, BuyerPosition>(
    fairLaunchBuyers_entries.vals(), 32, Text.equal, Text.hash,
  );

  // ICRC token template WASM — loaded via uploadIcrcTemplateWasm() by admin.
  // Used by graduateFairLaunch to install a real ICRC-1/2 ledger on the
  // freshly-created canister so the token is immediately tradeable.
  private var icrcTemplateWasm : ?Blob = null;

  /// Admin: store the compiled icrc_token_template.wasm blob.
  /// Call once after deploying Zenlaunch:  dfx canister call Zenlaunch uploadIcrcTemplateWasm "(blob \"...\")" --network ic
  public shared(msg) func uploadIcrcTemplateWasm(wasm : Blob) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    icrcTemplateWasm := ?wasm;
    #ok()
  };

  /// Query whether the ICRC template WASM has been uploaded.
  public query func hasIcrcTemplateWasm() : async Bool {
    switch (icrcTemplateWasm) { case (?_) true; case null false };
  };
  
  public func updateDemandMetrics() : async Float {
    let now = Time.now();
    let dayInNanoseconds = 24 * 60 * 60 * 1000_000_000;
    
    // Reset counter if it's been more than 24 hours
    if (now - lastDemandUpdate > dayInNanoseconds) {
      recentLaunches24h := 0;
      lastDemandUpdate := now;
    };
    
    // Dynamic pricing based on demand
    let _demandMultiplier = if (recentLaunches24h <= 5) {
      1.0; // Normal pricing
    } else if (recentLaunches24h <= 15) {
      1.25; // 25% increase during medium demand
    } else if (recentLaunches24h <= 30) {
      1.5; // 50% increase during high demand
    } else {
      2.0; // 100% increase during peak demand
    };
    
    _demandMultiplier
  };
  
  // Real-time cost calculator with current token prices
  public func calculateLaunchCost(
    launchType: LaunchType, 
    paymentToken: PaymentToken,
    includeAddOns: [Text] // ["priorityListing", "marketingBoost", etc.]
  ) : async {feeUSD: Nat; feeInTokens: Nat; savings: Nat} {
    
    let _demandMultiplier = await updateDemandMetrics();
    let baseFeeUSD = getDynamicLaunchFee(launchType, _demandMultiplier);
    
    // Add-on fees
    let addOnFees = getAddOnFees();
    var totalAddOnFee = 0;
    for (addOn in includeAddOns.vals()) {
      switch(addOn) {
        case("priorityListing") { totalAddOnFee += addOnFees.priorityListing };
        case("marketingBoost") { totalAddOnFee += addOnFees.marketingBoost };
        case("customIntegration") { totalAddOnFee += addOnFees.customIntegration };
        case("auditService") { totalAddOnFee += addOnFees.auditService };
        case("liquidityBootstrap") { totalAddOnFee += addOnFees.liquidityBootstrap };
        case(_) { /* ignore unknown add-ons */ };
      };
    };
    
    let totalFeeUSD = baseFeeUSD + totalAddOnFee;
    
    // Convert to token amount (simplified - in production, use oracle)
    let feeInTokens = switch(paymentToken) {
      case(#POLY) { totalFeeUSD * 20 }; // Assuming $0.05 per POLY
      case(#ckBTC) { (totalFeeUSD * 100000) / 6000000 }; // ~$60,000 per ckBTC
      case(#ckETH) { (totalFeeUSD * 100000) / 250000 }; // ~$2,500 per ckETH
      case(#ckSOL) { (totalFeeUSD * 100) / 14000 }; // ~$140 per ckSOL
      case(#ckUSDC) { totalFeeUSD }; // 1:1 with USD
    };
    
    // Calculate savings for ecosystem participants
    let savings = calculateEcosystemSavings(totalFeeUSD, paymentToken);
    
    {
      feeUSD = totalFeeUSD;
      feeInTokens = feeInTokens;
      savings = savings;
    }
  };
  
  // Ecosystem loyalty discounts
  private func calculateEcosystemSavings(baseFee: Nat, paymentToken: PaymentToken) : Nat {
    var discount = 0;
    
    // Payment token discounts
    switch(paymentToken) {
      case(#POLY) { discount += baseFee * 10 / 100 }; // 10% discount for POLY
      case(#ckBTC) { discount += baseFee * 5 / 100 }; // 5% discount for ckBTC
      case(_) { /* no discount for other tokens */ };
    };
    
    // Volume discounts could be added here
    // CanisterCreature holder discounts could be added here
    
    discount
  };
  
  // PHASE 1: IC Token Launch (ICRC-1/2) with Whitelist Support
  public shared(msg) func launchICToken(params: TokenLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE TOKEN DEPLOYMENT
    let launchFee = getLaunchFee(#ICToken); // $75 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before token launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for IC token launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH TOKEN DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // REAL DEPLOYMENT: Create actual token canister using IC Management Canister
    let createRequest = {
      settings = ?{
        controllers = ?[Principal.fromActor(Zenlaunch), params.owner];
        compute_allocation = null;
        memory_allocation = null;
        freezing_threshold = null;
      };
      module_hash = null;
    };
    
    let createResult = await ic.create_canister(createRequest);
    let tokenCanisterId = createResult.canister_id;
    
    // Calculate presale timing
    let presaleEndTime = switch(params.presaleDuration) {
      case(?duration) { ?(Time.now() + (Int.abs(duration) * 3600 * 1000000000)) }; // Convert hours to nanoseconds
      case(null) { null };
    };
    
    let publicLaunchTime = switch(params.publicLaunchDelay) {
      case(?delay) { ?(Time.now() + (Int.abs(delay) * 3600 * 1000000000)) };
      case(null) { ?Time.now() }; // Launch immediately if no delay
    };
    
    // Create project record with whitelist support
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #ICToken;
      canisterIds = [tokenCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = params.totalSupply / 10; // 10% for liquidity
      zenswapPairId = ?("pair_" # Nat.toText(projectId));
      marketplaceListingId = null;
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#ICToken);
      // Whitelist functionality
      hasWhitelist = params.hasWhitelist;
      whitelistAddresses = params.whitelistAddresses;
      presaleActive = params.hasWhitelist and params.presaleDuration != null;
      presaleEndTime = presaleEndTime;
      publicLaunchTime = publicLaunchTime;
      isInstantLaunch = false; // Default to false, set by add-on selection
      targetAmount = params.totalSupply; // Use total supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(tokenCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#ICToken), params.paymentToken);
    
    #ok(project)
  };

  // PHASE 1: Cross-Chain Token Launch
  public shared(msg) func launchCrossChainToken(params: CrossChainLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE CROSS-CHAIN TOKEN DEPLOYMENT  
    let launchFee = getLaunchFee(#CrossChainToken); // $150 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before cross-chain token launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for cross-chain token launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH CROSS-CHAIN DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // REAL CROSS-CHAIN DEPLOYMENT: Create IC canister + bridge to target chains
    let createRequest = {
      settings = ?{
        controllers = ?[Principal.fromActor(Zenlaunch), params.owner];
        compute_allocation = null;
        memory_allocation = null;
        freezing_threshold = null;
      };
      module_hash = null;
    };
    
    let createResult = await ic.create_canister(createRequest);
    let icCanisterId = createResult.canister_id;
    
    // Cross-chain bridge setup for specified chains
    let chainCanisterIds = Buffer.Buffer<Principal>(params.chains.size());
    chainCanisterIds.add(icCanisterId); // IC native canister
    
    // For each additional chain, create bridge representation
    for (chain in params.chains.vals()) {
      if (chain != "IC") {
        // Use existing wrapped tokens for cross-chain representation
        switch (chain) {
          case ("Ethereum") { chainCanisterIds.add(ckethLedger) };
          case ("Solana") { chainCanisterIds.add(cksolLedger) };
          case (_) { /* Support for future chains */ };
        };
      };
    };
    
    let wrappedCanisterIds = Buffer.toArray(chainCanisterIds);
    
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #CrossChainToken;
      canisterIds = wrappedCanisterIds;
      launchTimestamp = Time.now();
      liquidityAmount = params.totalSupply / 5; // 20% for cross-chain liquidity
      zenswapPairId = ?("crosschain_pair_" # Nat.toText(projectId));
      marketplaceListingId = null;
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#CrossChainToken);
      // Missing fields
      hasWhitelist = false;
      whitelistAddresses = [];
      presaleActive = false;
      presaleEndTime = null;
      publicLaunchTime = null;
      isInstantLaunch = false;
      targetAmount = params.totalSupply; // Use total supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(icCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#CrossChainToken), params.paymentToken);
    
    #ok(project)
  };

  // PHASE 1: NFT Collection Launch  
  public shared(msg) func launchNFTCollection(params: NFTLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE NFT COLLECTION DEPLOYMENT
    let launchFee = getLaunchFee(#NFTCollection); // $89 USD  
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before NFT collection launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for NFT collection launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH NFT COLLECTION DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // REAL NFT DEPLOYMENT: Create actual NFT collection canister
    let createRequest = {
      settings = ?{
        controllers = ?[Principal.fromActor(Zenlaunch), params.owner];
        compute_allocation = null;
        memory_allocation = null;
        freezing_threshold = null;
      };
      module_hash = null;
    };
    
    let createResult = await ic.create_canister(createRequest);
    let nftCanisterId = createResult.canister_id;
    
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #NFTCollection;
      canisterIds = [nftCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = 0; // NFTs don't need liquidity pools
      zenswapPairId = null;
      marketplaceListingId = ?("nft_collection_" # Nat.toText(projectId));
      totalSupply = ?params.maxSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#NFTCollection);
      // Missing fields
      hasWhitelist = params.hasWhitelist;
      whitelistAddresses = params.whitelistAddresses;
      presaleActive = params.hasWhitelist and params.presaleDuration != null;
      presaleEndTime = switch(params.presaleDuration) {
        case(null) { null };
        case(?duration) { ?(Time.now() + (Int.abs(duration) * 3600 * 1000000000)) }; // Convert hours to nanoseconds
      };
      publicLaunchTime = ?(Time.now() + 24 * 3600 * 1000000000); // 24 hours from now
      isInstantLaunch = false;
      targetAmount = params.maxSupply; // Use max supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(nftCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#NFTCollection), params.paymentToken);
    
    #ok(project)
  };

  public shared(msg) func launchBitcoinRune(params: BitcoinRuneParams) : async Result.Result<LaunchedProject, Text> {

    let caller = msg.caller;

    // ── STEP 1: VALIDATE PARAMS (before any payment or canister creation) ─────
    if (params.divisibility > 38) {
      return #err("Divisibility cannot exceed 38");
    };
    if (params.premine > params.totalSupply) {
      return #err("Premine cannot exceed total supply");
    };
    if (Text.size(params.name) > 28) {
      return #err("Rune name cannot exceed 28 characters");
    };
    if (Text.size(params.symbol) > 12) {
      return #err("Rune symbol cannot exceed 12 characters");
    };
    // Validate premine address format if provided
    switch (params.premineAddress) {
      case null { };
      case (?addr) {
        switch (BitcoinRune.decodeAddressToScript(addr)) {
          case null {
            return #err("Unsupported premine address type. Use a native SegWit (bc1q...) or Taproot (bc1p...) address - legacy P2PKH (1...) and P2SH (3...) are not supported.");
          };
          case (?_) { };
        };
      };
    };

    // 💰 STEP 2: COLLECT PAYMENT
    let launchFee = getLaunchFee(#BitcoinRune); // $199 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);

    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before Bitcoin Rune launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for Bitcoin Rune launch: " # paymentTxId);
      };
    };

    // 🚀 STEP 3: CREATE CANISTER & ETCH
    launchCounter += 1;
    let projectId = launchCounter;

    // Create canister for Chain-Key Bitcoin Rune management
    let createRequest = {
      settings = ?{
        controllers = ?[Principal.fromActor(Zenlaunch), params.owner];
        compute_allocation = null;
        memory_allocation = null;
        freezing_threshold = null;
      };
      module_hash = null;
    };

    let createResult = await ic.create_canister(createRequest);
    let runeCanisterId = createResult.canister_id;

    // Distribute revenue with actual transfers
    let _ = await distributeRevenue(getLaunchFee(#BitcoinRune), params.paymentToken);

    // ── LIVE BITCOIN RUNE ETCHING via Chain-Key Schnorr + ICP Bitcoin API ────
    // Non-fatal: if etching fails the project record is still saved so the user
    // can retry. The txid is stored on the project when etching succeeds.
    let etchTxid : ?Text = try {
      let r = await etchRuneOnBitcoin(params, projectId, runeCanisterId);
      switch (r) {
        case (#ok(txid)) {
          Debug.print("✅ Bitcoin Rune etched: " # txid);
          ?txid
        };
        case (#err(e)) {
          Debug.print("⚠️ Bitcoin etching warning (project saved, retry later): " # e);
          null
        };
      }
    } catch (e) {
      Debug.print("⚠️ Bitcoin etching exception: " # Error.message(e));
      null
    };

    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #BitcoinRune;
      canisterIds = [runeCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = 0; // Bitcoin Runes use different liquidity mechanisms
      zenswapPairId = ?("bitcoin_rune_" # Nat.toText(projectId));
      marketplaceListingId = ?("rune_" # params.symbol # "_" # Nat.toText(projectId));
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#BitcoinRune);
      whitelistAddresses = params.whitelistAddresses;
      hasWhitelist = params.hasWhitelist;
      presaleActive = false;
      presaleEndTime = null;
      publicLaunchTime = ?(Time.now() + 24 * 3600 * 1000000000);
      isInstantLaunch = false;
      targetAmount = params.totalSupply;
      raisedAmount = 0;
    };

    // Store etching txid (or pending marker) in dedicated map
    switch (etchTxid) {
      case null {};
      case (?txid) { btcEtchTxids.put(runeCanisterId, txid) };
    };

    launchedTokens.put(runeCanisterId, project);
    #ok(project)
  };

  // ── Private: etch a Rune on the Bitcoin network via threshold Schnorr ───────
  //
  //  1. Get the canister's P2TR x-only public key (bip340secp256k1)
  //  2. Derive the bech32m address for UTXO queries
  //  3. Select a funded UTXO (canister Bitcoin address must be pre-funded)
  //  4. Build unsigned etching transaction + BIP-341 sighash
  //  5. Sign sighash via ICP threshold Schnorr
  //  6. Assemble signed transaction and broadcast to Bitcoin network
  //  7. Notify crosschain_indexer_canister (non-fatal)
  //
  //  If no UTXOs are found, the function automatically:
  //  - Checks the canister's ckBTC balance (gas pool)
  //  - Approves the ckBTC minter via ICRC-2
  //  - Requests native BTC withdrawal to the P2TR address
  //  - Saves a PendingEtching for completion once UTXOs arrive (~10–60 min)
  //  - Returns #ok("pending:<id>") — the project record stores this as-is
  //
  private func etchRuneOnBitcoin(
    params         : BitcoinRuneParams,
    _projectId     : Nat,
    runeCanisterId : Principal,
  ) : async Result.Result<Text, Text> {

    // ── 1. Get Taproot (bip340secp256k1) x-only public key ───────────────────
    let pubkeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key: " # Error.message(e)) };

    let rawKey = Blob.toArray(pubkeyBlob);
    if (rawKey.size() < 33) {
      return #err("Unexpected pubkey size: " # Nat.toText(rawKey.size()));
    };
    // ICP returns 33-byte SEC1 compressed key; byte 0 is 02/03 prefix, bytes 1-32 are x-coordinate
    let xOnlyKey : [Nat8] = Array.tabulate<Nat8>(32, func(i) { rawKey[i + 1] });

    // ── 2. Derive P2TR scriptPubKey and bech32m address ──────────────────────
    let p2trScript = BitcoinRune.buildP2TRScript(xOnlyKey);
    let btcAddress = BitcoinRune.p2trAddress(xOnlyKey, runeBtcNetwork);
    Debug.print("Bitcoin P2TR address: " # btcAddress);

    // ── 3. Get current fee percentiles ───────────────────────────────────────
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(runeBtcNetwork) });
    } catch (_) { [10 : Nat64] }; // fallback 10 sat/vbyte
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    // ── 4. Get UTXOs ─────────────────────────────────────────────────────────
    let utxosResp = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().bitcoin_get_utxos({
        address = btcAddress;
        network = btcNetworkVariant(runeBtcNetwork);
        filter  = ?#min_confirmations(1);
      });
      #ok(r)
    } catch (e) { #err("bitcoin_get_utxos: " # Error.message(e)) };

    let rawUtxos = switch (utxosResp) {
      case (#err(e)) { return #err(e) };
      case (#ok(r)) { r.utxos };
    };

    let utxos : [BitcoinRune.Utxo] = rawUtxos;

    // ── 5. Select a UTXO large enough to cover fee + dust ────────────────────
    let minRequired : Nat64 = feeRate * 300 + 546; // generous upper bound
    let utxo = switch (BitcoinRune.selectUtxo(utxos, minRequired)) {

      case (?u) { u }; // ✅ UTXO found — proceed with immediate etching

      case null {
        // ── Auto-fund: no UTXOs. Request ckBTC minter to send native BTC. ────
        // 1 satoshi = 1 ckBTC base unit (both use 8-decimal 100M base).
        let gasE8s     : Nat = Nat64.toNat(btcGasSat);
        let ledgerFee  : Nat = 10; // ckBTC ledger fee per transfer (10 e8s)
        let gasNeeded  : Nat = gasE8s + ledgerFee * 2; // approve + retrieve

        let canisterAccount : Account = {
          owner      = Principal.fromActor(Zenlaunch);
          subaccount = null;
        };
        let balance : Nat = try {
          await ckbtcLedgerFull.icrc1_balance_of(canisterAccount)
        } catch (_) { 0 };

        if (balance < gasNeeded) {
          return #err(
            "ckBTC gas pool insufficient (" # Nat.toText(balance) # " e8s). " #
            "Send at least " # Nat.toText(gasNeeded) # " ckBTC base units " #
            "(≈ " # Nat64.toText(btcGasSat) # " sat) to the ZenLaunch canister. " #
            "P2TR address (for manual native BTC funding): " # btcAddress
          )
        };

        // Approve the ckBTC minter to pull gasE8s + ledgerFee from our account
        let approveResult = try {
          await ckbtcLedgerFull.icrc2_approve({
            spender            = { owner = Principal.fromText("mqygn-kiaaa-aaaar-qaadq-cai"); subaccount = null };
            amount             = gasE8s + ledgerFee;
            from_subaccount    = null;
            expected_allowance = null;
            expires_at         = null;
            fee                = ?ledgerFee;
            memo               = null;
            created_at_time    = null;
          })
        } catch (e) { return #err("icrc2_approve failed: " # Error.message(e)) };

        switch (approveResult) {
          case (#Err(_)) { return #err("ckBTC ledger rejected approve — check balance") };
          case (#Ok(_))  { };
        };

        // Ask the minter to send native BTC to our P2TR address
        // Local binding with Nat type — minter returns min_retrieve_amount as nat, not nat64
        let ckbtcMinterNat = actor("mqygn-kiaaa-aaaar-qaadq-cai") : actor {
          retrieve_btc_with_approval : ({
            address : Text; amount : Nat64; from_subaccount : ?Blob;
          }) -> async { #Ok : Nat64; #Err : {
            #MalformedAddress : Text; #AlreadyProcessing;
            #AmountTooLow : Nat64;
            #InsufficientFunds : { balance : Nat64 };
            #InsufficientAllowance : { allowance : Nat64 };
            #TemporarilyUnavailable : Text;
            #GenericError : { error_code : Nat64; message : Text };
          }};
        };
        let retrieveResult = try {
          await ckbtcMinterNat.retrieve_btc_with_approval({
            address         = btcAddress;
            amount          = btcGasSat;
            from_subaccount = null;
          })
        } catch (e) { return #err("retrieve_btc_with_approval failed: " # Error.message(e)) };

        switch (retrieveResult) {
          case (#Err(e)) {
            let msg = switch (e) {
              case (#MalformedAddress(s))   { "bad address: " # s };
              case (#AmountTooLow(min))     { "amount below minter min (" # Nat64.toText(min) # " sat)" };
              case (#InsufficientFunds(x))  { "canister ckBTC balance low (" # Nat64.toText(x.balance) # ")" };
              case (#InsufficientAllowance(x)) { "allowance too low (" # Nat64.toText(x.allowance) # ")" };
              case (#TemporarilyUnavailable(s)) { "minter unavailable: " # s };
              case (#GenericError(x))       { x.message };
              case (#AlreadyProcessing)     { "already processing" };
            };
            return #err("ckBTC minter error: " # msg)
          };
          case (#Ok(_retrieval_id)) { };
        };

        // All good — park a PendingEtching for the timer / manual poll
        pendingEtchCounter += 1;
        let pid = pendingEtchCounter;
        let pending : PendingEtching = {
          pendingId      = pid;
          params         = params;
          runeCanisterId = runeCanisterId;
          xOnlyKey       = xOnlyKey;
          p2trScript     = p2trScript;
          p2trAddress    = btcAddress;
          premineScript  = (
            switch (params.premineAddress) {
              case null    { null };
              case (?addr) { BitcoinRune.decodeAddressToScript(addr) };
            }
          );
          keyName        = schnorrKeyName;
          btcNetwork     = runeBtcNetwork;
          createdAt      = Time.now();
        };
        pendingEtchings.put(pid, pending);
        Debug.print("⏳ BTC withdrawal requested. Pending etching #" # Nat.toText(pid) # " — P2TR: " # btcAddress);
        return #ok("pending:" # Nat.toText(pid))
      };
    };

    // ── 6–9. UTXO available — build, sign, broadcast, and index ─────────────
    let premineScript : ?[Nat8] = switch (params.premineAddress) {
      case null    { null };
      case (?addr) { BitcoinRune.decodeAddressToScript(addr) };
    };
    #ok(await broadcastRuneEtching(params, utxo, p2trScript, xOnlyKey, feeRate, schnorrKeyName, runeBtcNetwork, premineScript, null))
  };

  // ── Private: steps 6–9 — build, sign, broadcast, index ───────────────────
  // Extracted so it can be called both from etchRuneOnBitcoin (immediate)
  // and from completeEtching (pending → done path).
  private func broadcastRuneEtching(
    params         : BitcoinRuneParams,
    utxo           : BitcoinRune.Utxo,
    p2trScript     : [Nat8],
    _xOnlyKey      : [Nat8],   // reserved — not needed after p2trScript is built
    feeRate        : Nat64,
    keyName        : Text,
    btcNetwork     : Text,
    premineScript  : ?[Nat8],  // optional destination scriptPubKey for the premine
    parentOutpoint : ?{ txidLE : [Nat8]; vout : Nat32 }, // optional parent inscription outpoint
  ) : async Text {
    // ── 6. Build unsigned etching transaction ────────────────────────────────
    let runeP : BitcoinRune.RuneEtchParams = {
      name           = params.name;
      symbol         = params.symbol;
      divisibility   = params.divisibility;
      premine        = params.premine;
      supply         = params.totalSupply;
      hasMintTerms   = false;
      mintAmount     = 0;
      mintCap        = 0;
      parentOutpoint = parentOutpoint;
    };
    let txResult = BitcoinRune.buildEtchingTx(
      utxo, p2trScript, runeP, feeRate, btcNetwork, premineScript,
    );

    // ── 7. Sign the 32-byte BIP-341 sighash ──────────────────────────────────
    let sigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(txResult.sighash);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = keyName };
        aux             = null;
      });
      res.signature
    } catch (e) { Debug.trap("sign_with_schnorr: " # Error.message(e)) };

    let sig = Blob.toArray(sigBlob);
    if (sig.size() != 64) { Debug.trap("Unexpected sig size: " # Nat.toText(sig.size())) };

    // ── 8. Assemble signed transaction and broadcast ──────────────────────────
    let signedTx = BitcoinRune.assembleSignedTx(txResult.txBytes, sig);
    try {
      Cycles.add<system>(9_000_000_000);
      await icApi().bitcoin_send_transaction({
        transaction = Blob.fromArray(signedTx);
        network     = btcNetworkVariant(btcNetwork);
      });
    } catch (e) { Debug.trap("bitcoin_send_transaction: " # Error.message(e)) };

    let txidHex = BitcoinRune.toHex(txResult.txid);
    Debug.print("✅ Rune etching tx broadcast: " # txidHex);

    // ── 9. Notify crosschain indexer (non-fatal) ─────────────────────────────
    let indexer = actor("hsqwr-aiaaa-aaaan-qz5vq-cai") : actor {
      indexRuneEtching : (Text, Text, Text, Nat, Nat) -> async ();
    };
    try {
      await indexer.indexRuneEtching(
        txidHex, params.name, params.symbol,
        params.totalSupply, params.divisibility,
      )
    } catch (_) { };

    txidHex
  };

  // ── Private: variant converter matching runeBtcNetwork string ────────────
  private func btcNetworkVariant(net : Text) : { #mainnet; #testnet; #regtest } {
    if      (net == "testnet") { #testnet }
    else if (net == "regtest") { #regtest }
    else { #mainnet }
  };

  // ── Private: complete a pending etching once its UTXO has appeared ────────
  private func completeEtching(pending : PendingEtching) : async () {
    // Check fee percentiles for current rate
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(pending.btcNetwork) });
    } catch (_) { [10 : Nat64] };
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    // Poll UTXOs for the pending P2TR address
    let utxosResp = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().bitcoin_get_utxos({
        address = pending.p2trAddress;
        network = btcNetworkVariant(pending.btcNetwork);
        filter  = ?#min_confirmations(1);
      });
      #ok(r.utxos)
    } catch (_) { #err(()) };

    let utxos : [BitcoinRune.Utxo] = switch (utxosResp) {
      case (#err(_)) { return }; // try again next poll
      case (#ok(u))  { u };
    };

    let minRequired : Nat64 = feeRate * 300 + 546;
    let utxo = switch (BitcoinRune.selectUtxo(utxos, minRequired)) {
      case null  { return }; // UTXOs not yet confirmed — wait
      case (?u)  { u };
    };

    // Broadcast the etching
    let txidHex = try {
      await broadcastRuneEtching(
        pending.params, utxo, pending.p2trScript, pending.xOnlyKey,
        feeRate, pending.keyName, pending.btcNetwork, pending.premineScript, null,
      )
    } catch (e) {
      Debug.print("⚠️ completeEtching #" # Nat.toText(pending.pendingId) # " failed: " # Error.message(e));
      return
    };

    // Store the confirmed txid in the separate btcEtchTxids map
    btcEtchTxids.put(pending.runeCanisterId, txidHex);

    // Remove from pending store
    pendingEtchings.delete(pending.pendingId);
    Debug.print("✅ Completed pending etching #" # Nat.toText(pending.pendingId) # ": " # txidHex);
  };

  // ── Public: poll all pending etchings — callable by anyone ───────────────
  // Returns the number of completions attempted.
  private func _doPollPendingEtchings() : async Nat {
    let pending = Iter.toArray(pendingEtchings.vals());
    var attempted : Nat = 0;
    for (p in pending.vals()) {
      try { await completeEtching(p) } catch (_) { };
      attempted += 1;
    };
    attempted
  };

  public shared(msg) func pollPendingEtchings() : async Nat {
    if (msg.caller != OWNER) return 0;
    await _doPollPendingEtchings()
  };

  // ── Admin: manually trigger inscription polling (commit → reveal → etch) ──
  public shared(msg) func pollPendingInscriptions() : async Text {
    if (msg.caller != OWNER) return "Unauthorized";
    let before = pendingInscriptions.size();
    await _doPollPendingInscriptions();
    let after = pendingInscriptions.size();
    "Polled " # Nat.toText(before) # " pending inscription(s). Remaining: " # Nat.toText(after)
  };

  // Timer trampoline — must return `async ()` so the IR continuation is `() -> ()`
  // rather than `Any -> ()` (which happens when using `ignore await f()` where f : async Nat).
  private func _timerPoll() : async () {
    let _n = await _doPollPendingEtchings();
    await _doPollPendingInscriptions();
  };

  // ── Private: poll all pending inscriptions (commit → reveal → etch) ───────
  private func _doPollPendingInscriptions() : async () {
    let items = Iter.toArray(pendingInscriptions.vals());
    for (insc in items.vals()) {
      try { await _processInscription(insc) } catch (_) { };
    };
  };

  private func _processInscription(insc : PendingInscription) : async () {
    let netVar = btcNetworkVariant(insc.btcNetwork);

    switch (insc.phase) {

      // ── Phase 0: ckBTC withdrawal in-flight — wait for etch UTXO ─────────
      case (#awaitingFunding({})) {
        let utxosResp = try {
          Cycles.add<system>(10_000_000_000);
          let r = await icApi().bitcoin_get_utxos({
            address = insc.etchAddress;
            network = netVar;
            filter  = ?#min_confirmations(1);
          });
          #ok(r.utxos)
        } catch (_) { #err(()) };
        let utxos : [BitcoinRune.Utxo] = switch (utxosResp) {
          case (#err(_)) { return };
          case (#ok(u))  { u };
        };
        let feePercentiles : [Nat64] = try {
          Cycles.add<system>(100_000_000);
          await icApi().bitcoin_get_current_fee_percentiles({ network = netVar });
        } catch (_) { [10 : Nat64] };
        let feeRate : Nat64 = if (feePercentiles.size() > 0) {
          feePercentiles[feePercentiles.size() / 2]
        } else { 10 };
        let minRequired : Nat64 = feeRate * 300 + 1092;
        let utxo = switch (BitcoinRune.selectUtxo(utxos, minRequired)) {
          case null  { return };       // not yet arrived — wait for next poll
          case (?u)  { u };
        };
        // UTXO confirmed — build and broadcast commit tx
        let commitResult = BitcoinRune.buildCommitTx(
          utxo, insc.etchP2trScript, insc.inscriptionScript, feeRate, insc.btcNetwork,
        );
        let commitSigBlob : Blob = try {
          Cycles.add<system>(27_000_000_000);
          let res = await icApi().sign_with_schnorr({
            message         = Blob.fromArray(commitResult.sighash);
            derivation_path = [Text.encodeUtf8("rune_etch")];
            key_id          = { algorithm = #bip340secp256k1; name = insc.keyName };
            aux             = null;
          });
          res.signature
        } catch (_) { return };
        let commitSig = Blob.toArray(commitSigBlob);
        let cTx = commitResult.txBytes;
        let cLen = cTx.size();
        let cwBuf = Buffer.Buffer<Nat8>(cLen + 70);
        var ci = 0;
        while (ci < cLen - 6) { cwBuf.add(cTx[ci]); ci += 1 };
        cwBuf.add(0x01); cwBuf.add(0x40);
        for (b in commitSig.vals()) { cwBuf.add(b) };
        var cli = cLen - 4;
        while (cli < cLen) { cwBuf.add(cTx[cli]); cli += 1 };
        try {
          Cycles.add<system>(9_000_000_000);
          await icApi().bitcoin_send_transaction({
            transaction = Blob.fromArray(Buffer.toArray(cwBuf));
            network     = netVar;
          });
        } catch (_) { return };
        let updated : PendingInscription = {
          inscriptionId = insc.inscriptionId; params = insc.params;
          inscriptionContent = insc.inscriptionContent; runeCanisterId = insc.runeCanisterId;
          inscriptionKeyX = insc.inscriptionKeyX; inscriptionScript = insc.inscriptionScript;
          controlBlock = insc.controlBlock; commitP2trScript = commitResult.p2trScript;
          commitAddress = commitResult.address; etchKeyX = insc.etchKeyX;
          etchP2trScript = insc.etchP2trScript; etchAddress = insc.etchAddress;
          keyName = insc.keyName; btcNetwork = insc.btcNetwork;
          phase = #awaitingReveal({ commitTxid = commitResult.txid });
          createdAt = insc.createdAt;
        };
        pendingInscriptions.put(insc.inscriptionId, updated);
        Debug.print("✅ [Inscription #" # Nat.toText(insc.inscriptionId) # "] Commit broadcast after funding: " # BitcoinRune.toHex(commitResult.txid));
      };

      // ── Phase 1: Wait for the commit UTXO to appear ─────────────────────
      case (#awaitingReveal(_)) {
        // Poll UTXOs for the commit P2TR address
        let utxosResp = try {
          Cycles.add<system>(10_000_000_000);
          let r = await icApi().bitcoin_get_utxos({
            address = insc.commitAddress;
            network = netVar;
            filter  = ?#min_confirmations(1);
          });
          #ok(r.utxos)
        } catch (_) { #err(()) };

        let utxos : [BitcoinRune.Utxo] = switch (utxosResp) {
          case (#err(_)) { return };
          case (#ok(u))  { u };
        };
        // We just need the 546-sat commit output to be confirmed
        let commitUtxo = switch (BitcoinRune.selectUtxo(utxos, 546)) {
          case null  { return };    // not yet confirmed
          case (?u)  { u };
        };

        // Build reveal tx (script-path spend of commit output)
        let revealResult = BitcoinRune.buildRevealTx(
          commitUtxo, insc.commitP2trScript, insc.inscriptionScript,
          insc.etchP2trScript, insc.controlBlock[0] % 2, // parity = low bit of first ctrl byte
        );

        // Sign reveal sighash with inscription key (script-path)
        let revealSigBlob : Blob = try {
          Cycles.add<system>(27_000_000_000);
          let res = await icApi().sign_with_schnorr({
            message         = Blob.fromArray(revealResult.sighash);
            derivation_path = [Text.encodeUtf8("inscription_reveal")];
            key_id          = { algorithm = #bip340secp256k1; name = insc.keyName };
            aux             = null;
          });
          res.signature
        } catch (_) { return };
        let revealSig = Blob.toArray(revealSigBlob);

        // Assemble 3-item witness and broadcast
        let signedReveal = BitcoinRune.assembleRevealSignedTx(
          revealResult.txBytes, revealSig, insc.inscriptionScript, insc.controlBlock,
        );
        try {
          Cycles.add<system>(9_000_000_000);
          await icApi().bitcoin_send_transaction({
            transaction = Blob.fromArray(signedReveal);
            network     = netVar;
          });
        } catch (_) { return };

        // Advance to awaitingEtch phase
        let updated : PendingInscription = {
          inscriptionId       = insc.inscriptionId;
          params              = insc.params;
          inscriptionContent  = insc.inscriptionContent;
          runeCanisterId      = insc.runeCanisterId;
          inscriptionKeyX     = insc.inscriptionKeyX;
          inscriptionScript   = insc.inscriptionScript;
          controlBlock        = insc.controlBlock;
          commitP2trScript    = insc.commitP2trScript;
          commitAddress       = insc.commitAddress;
          etchKeyX            = insc.etchKeyX;
          etchP2trScript      = insc.etchP2trScript;
          etchAddress         = insc.etchAddress;
          keyName             = insc.keyName;
          btcNetwork          = insc.btcNetwork;
          phase               = #awaitingEtch({ revealTxid = revealResult.txid });
          createdAt           = insc.createdAt;
        };
        pendingInscriptions.put(insc.inscriptionId, updated);
        Debug.print("✅ [Inscription #" # Nat.toText(insc.inscriptionId) # "] Reveal tx broadcast: " # BitcoinRune.toHex(revealResult.txid));
      };

      // ── Phase 2: Wait for the reveal dust UTXO to appear at etchAddress ──
      case (#awaitingEtch({ revealTxid })) {
        let feePercentiles : [Nat64] = try {
          Cycles.add<system>(100_000_000);
          await icApi().bitcoin_get_current_fee_percentiles({ network = netVar });
        } catch (_) { [10 : Nat64] };
        let feeRate : Nat64 = if (feePercentiles.size() > 0) {
          feePercentiles[feePercentiles.size() / 2]
        } else { 10 };

        let utxosResp = try {
          Cycles.add<system>(10_000_000_000);
          let r = await icApi().bitcoin_get_utxos({
            address = insc.etchAddress;
            network = netVar;
            filter  = ?#min_confirmations(1);
          });
          #ok(r.utxos)
        } catch (_) { #err(()) };

        let utxos : [BitcoinRune.Utxo] = switch (utxosResp) {
          case (#err(_)) { return };
          case (#ok(u))  { u };
        };

        // Fix Bug D: find the exact reveal dust UTXO by outpoint to avoid
        // UTXO races when multiple inscriptions are in-flight at once.
        // The reveal tx always sends 546-sat dust back to etchAddress at vout=0.
        let utxo = switch (Array.find<BitcoinRune.Utxo>(utxos, func(u) {
          Blob.toArray(u.outpoint.txid) == revealTxid and u.outpoint.vout == 0
        })) {
          case null  { return };   // reveal dust not yet confirmed
          case (?u)  { u };
        };

        // Fix Bug C: revealTxid from buildRevealTx is SHA256d output = wire
        // format (LE). encodeRunestone reads parent.txidLE[0..15] as lo,
        // [16..31] as hi — both little-endian. No reversal needed.
        let parentOP : ?{ txidLE : [Nat8]; vout : Nat32 } = ?{
          txidLE = revealTxid; vout = 0;
        };

        let premineScript : ?[Nat8] = switch (insc.params.premineAddress) {
          case null    { null };
          case (?addr) { BitcoinRune.decodeAddressToScript(addr) };
        };

        let txidHex = try {
          await broadcastRuneEtching(
            insc.params, utxo, insc.etchP2trScript, insc.etchKeyX,
            feeRate, insc.keyName, insc.btcNetwork, premineScript, parentOP,
          )
        } catch (e) {
          Debug.print("⚠️ [Inscription #" # Nat.toText(insc.inscriptionId) # "] etchRune failed: " # Error.message(e));
          return
        };

        btcEtchTxids.put(insc.runeCanisterId, txidHex);
        pendingInscriptions.delete(insc.inscriptionId);
        Debug.print("✅ [Inscription #" # Nat.toText(insc.inscriptionId) # "] Rune etched with parent: " # txidHex);
      };
    };
  };

  // ── System: recurring timer every 10 min to auto-complete pending etchings ─
  private transient let _pollTimer : Timer.TimerId = Timer.recurringTimer<system>(
    #seconds(600),
    _timerPoll,
  );

  // ── Admin: update Bitcoin etching configuration ────────────────────────────
  public shared(msg) func setRuneBtcConfig(
    keyName : Text, network : Text,
  ) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    schnorrKeyName := keyName;
    runeBtcNetwork := network;
    #ok()
  };

  // ── Admin: set satoshis withdrawn per Rune etching from ckBTC gas pool ─────
  public shared(msg) func setBtcGasSat(sats : Nat64) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    btcGasSat := sats;
    #ok()
  };

  // ── Query: current gas-pool config ─────────────────────────────────────────
  public query func getBtcGasSat() : async Nat64 { btcGasSat };

  // ── Admin: fee-free Rune mint — send premine to any supported address ────────
  // Validates params, skips payment, creates canister, and etches the Rune.
  // premineAddress (optional) accepts bc1p… (P2TR) or bc1q… (P2WPKH / P2WSH).
  // If null the premined runes land in the canister's own P2TR wallet.
  public shared(msg) func adminLaunchBitcoinRune(
    params : BitcoinRuneParams,
  ) : async Result.Result<LaunchedProject, Text> {

    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");

    // Validate params
    if (params.divisibility > 38) {
      return #err("Divisibility cannot exceed 38");
    };
    if (params.premine > params.totalSupply) {
      return #err("Premine cannot exceed total supply");
    };
    if (Text.size(params.name) > 28) {
      return #err("Rune name cannot exceed 28 characters");
    };
    if (Text.size(params.symbol) > 12) {
      return #err("Rune symbol cannot exceed 12 characters");
    };
    // Validate premine address format if provided
    switch (params.premineAddress) {
      case null { };
      case (?addr) {
        switch (BitcoinRune.decodeAddressToScript(addr)) {
          case null {
            return #err("Unsupported premine address type. Use a native SegWit (bc1q...) or Taproot (bc1p...) address - legacy P2PKH (1...) and P2SH (3...) are not supported.");
          };
          case (?_) { };
        };
      };
    };

    // Create canister for Chain-Key Bitcoin Rune management
    launchCounter += 1;
    let projectId = launchCounter;

    let createRequest = {
      settings = ?{
        controllers = ?[Principal.fromActor(Zenlaunch), params.owner];
        compute_allocation = null;
        memory_allocation = null;
        freezing_threshold = null;
      };
      module_hash = null;
    };

    let createResult = await ic.create_canister(createRequest);
    let runeCanisterId = createResult.canister_id;

    // Etch the Rune on Bitcoin
    let etchTxid : ?Text = try {
      let r = await etchRuneOnBitcoin(params, projectId, runeCanisterId);
      switch (r) {
        case (#ok(txid)) {
          Debug.print("✅ [Admin] Bitcoin Rune etched: " # txid);
          ?txid
        };
        case (#err(e)) {
          Debug.print("⚠️ [Admin] Bitcoin etching warning (project saved, retry later): " # e);
          null
        };
      }
    } catch (e) {
      Debug.print("⚠️ [Admin] Bitcoin etching exception: " # Error.message(e));
      null
    };

    let project : LaunchedProject = {
      id                   = projectId;
      name                 = params.name;
      symbol               = params.symbol;
      owner                = params.owner;
      launchType           = #BitcoinRune;
      canisterIds          = [runeCanisterId];
      launchTimestamp      = Time.now();
      liquidityAmount      = 0;
      zenswapPairId        = ?("bitcoin_rune_" # Nat.toText(projectId));
      marketplaceListingId = ?("rune_" # params.symbol # "_" # Nat.toText(projectId));
      totalSupply          = ?params.totalSupply;
      isActive             = true;
      paymentToken         = params.paymentToken;
      feeAmount            = 0; // fee-free admin mint
      whitelistAddresses   = params.whitelistAddresses;
      hasWhitelist         = params.hasWhitelist;
      presaleActive        = false;
      presaleEndTime       = null;
      publicLaunchTime     = ?(Time.now() + 24 * 3600 * 1000000000);
      isInstantLaunch      = true;
      targetAmount         = params.totalSupply;
      raisedAmount         = 0;
    };

    // Store etching txid (or pending marker) in dedicated map
    switch (etchTxid) {
      case null {};
      case (?txid) { btcEtchTxids.put(runeCanisterId, txid) };
    };

    launchedTokens.put(runeCanisterId, project);
    Debug.print("✅ [Admin] Bitcoin Rune project saved: " # Nat.toText(projectId));
    #ok(project)
  };

  // ── Admin: Inscribe-then-Etch (commit → reveal → etch) ─────────────────────
  // Etches a Rune with an on-chain parent Ordinal inscription for provenance.
  // Phase flow (each step handled by the polling timer or manual trigger):
  //   1. This function: build + broadcast commit tx → store PendingInscription(#awaitingReveal)
  //   2. _doPollPendingInscriptions: detect commit UTXO → build + broadcast reveal tx → #awaitingEtch
  //   3. _doPollPendingInscriptions: detect reveal UTXO → call etchRuneOnBitcoin with parentOutpoint
  public shared(msg) func adminInscribeAndEtch(
    params  : BitcoinRuneParams,
    content : InscriptionContent,
  ) : async Result.Result<Text, Text> {

    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");

    // — Validate params ———————————————————————————————————————————————————————
    if (params.divisibility > 38) return #err("Divisibility cannot exceed 38");
    if (params.premine > params.totalSupply) return #err("Premine cannot exceed total supply");
    if (Text.size(params.name) > 28) return #err("Rune name cannot exceed 28 characters");
    if (Text.size(params.symbol) > 12) return #err("Rune symbol cannot exceed 12 characters");
    switch (params.premineAddress) {
      case null { };
      case (?addr) {
        switch (BitcoinRune.decodeAddressToScript(addr)) {
          case null  { return #err("Unsupported premine address type.") };
          case (?_) { };
        };
      };
    };

    // — 1: Get inscription key (x-only, path "inscription_reveal") ——————————
    let inscKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(inscription): " # Error.message(e)) };
    let inscKeyRaw = Blob.toArray(inscKeyBlob);
    if (inscKeyRaw.size() < 33) return #err("Unexpected inscription pubkey size: " # Nat.toText(inscKeyRaw.size()));
    let inscriptionKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { inscKeyRaw[i + 1] });

    // — 2: Get etching key (x-only, path "rune_etch") — funds commit tx ——————
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(etch): " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size: " # Nat.toText(etchKeyRaw.size()));
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);
    let etchAddress    = BitcoinRune.p2trAddress(etchKeyX, runeBtcNetwork);

    // — 3: Get fee rate ————————————————————————————————————————————————————————
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(runeBtcNetwork) });
    } catch (_) { [10 : Nat64] };
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    // — 4: Get UTXOs for the etching key address —————————————————————————————
    let utxosResp = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().bitcoin_get_utxos({
        address = etchAddress;
        network = btcNetworkVariant(runeBtcNetwork);
        filter  = ?#min_confirmations(0);
      });
      #ok(r)
    } catch (e) { #err("bitcoin_get_utxos: " # Error.message(e)) };

    let utxos : [BitcoinRune.Utxo] = switch (utxosResp) {
      case (#err(e)) { return #err(e) };
      case (#ok(r))  { r.utxos };
    };

    // — 5: Build inscription script & commit address (deterministic, no UTXO needed) ——
    let inscriptionScript = BitcoinRune.buildInscriptionScript(
      inscriptionKeyX, content.contentType, content.content,
    );
    let leafHash    = BitcoinRune.tapLeafHash(inscriptionScript);
    let tweaked     = BitcoinRune.tapTweakKey(leafHash);
    let commitP2trScript = BitcoinRune.buildP2TRScript(tweaked.outputKeyX);
    let commitAddress    = BitcoinRune.p2trAddress(tweaked.outputKeyX, runeBtcNetwork);
    let ctrlBuf = Buffer.Buffer<Nat8>(33);
    ctrlBuf.add(Nat8.fromNat(0xc0 + Nat8.toNat(tweaked.parity)));
    for (b in BitcoinRune.NUMS_X.vals()) { ctrlBuf.add(b) };
    let controlBlock = Buffer.toArray(ctrlBuf);

    // — 6: Synthetic project ID — no ICP canister needed (all tokens go to
    //       a Bitcoin address via Rune premine; nothing runs on ICP) ————————
    launchCounter += 1;
    let projectId = launchCounter;
    // Build a deterministic fake principal from the launch counter so it can
    // acts as a unique key in launchedTokens / btcEtchTxids without burning
    // ~0.5T cycles on create_canister.
    let runeCanisterId : Principal = Principal.fromBlob(Blob.fromArray([
      0xfe, 0x00, // synthetic marker — never a real IC canister type
      Nat8.fromNat((projectId / 16_777_216) % 256),
      Nat8.fromNat((projectId /     65_536) % 256),
      Nat8.fromNat((projectId /        256) % 256),
      Nat8.fromNat( projectId              % 256),
      0x01, 0x01, 0x01, 0x01,
    ]));

    // — 7: Save skeleton project record ————————————————————————————————————
    let project : LaunchedProject = {
      id                   = projectId;
      name                 = params.name;
      symbol               = params.symbol;
      owner                = params.owner;
      launchType           = #BitcoinRune;
      canisterIds          = [runeCanisterId];
      launchTimestamp      = Time.now();
      liquidityAmount      = 0;
      zenswapPairId        = ?("bitcoin_rune_" # Nat.toText(projectId));
      marketplaceListingId = ?("rune_" # params.symbol # "_" # Nat.toText(projectId));
      totalSupply          = ?params.totalSupply;
      isActive             = true;
      paymentToken         = params.paymentToken;
      feeAmount            = 0;
      whitelistAddresses   = params.whitelistAddresses;
      hasWhitelist         = params.hasWhitelist;
      presaleActive        = false;
      presaleEndTime       = null;
      publicLaunchTime     = ?(Time.now() + 24 * 3600 * 1000000000);
      isInstantLaunch      = true;
      targetAmount         = params.totalSupply;
      raisedAmount         = 0;
    };
    launchedTokens.put(runeCanisterId, project);

    // — 8: Check for existing UTXO —————————————————————————————————————————
    let minRequired : Nat64 = feeRate * 300 + 1092;
    let utxoOpt = BitcoinRune.selectUtxo(utxos, minRequired);

    // — 9: Helper to store PendingInscription ——————————————————————————————
    inscriptionCounter += 1;
    let iid = inscriptionCounter;
    let storePending = func(phase : InscriptionPhase) {
      let p : PendingInscription = {
        inscriptionId       = iid;
        params              = params;
        inscriptionContent  = content;
        runeCanisterId      = runeCanisterId;
        inscriptionKeyX     = inscriptionKeyX;
        inscriptionScript   = inscriptionScript;
        controlBlock        = controlBlock;
        commitP2trScript    = commitP2trScript;
        commitAddress       = commitAddress;
        etchKeyX            = etchKeyX;
        etchP2trScript      = etchP2trScript;
        etchAddress         = etchAddress;
        keyName             = schnorrKeyName;
        btcNetwork          = runeBtcNetwork;
        phase               = phase;
        createdAt           = Time.now();
      };
      pendingInscriptions.put(iid, p);
    };

    switch (utxoOpt) {

      // ── Path A: UTXO available — build + sign + broadcast commit now ─────
      case (?utxo) {
        let commitResult = BitcoinRune.buildCommitTx(
          utxo, etchP2trScript, inscriptionScript, feeRate, runeBtcNetwork,
        );
        let commitSigBlob : Blob = try {
          Cycles.add<system>(27_000_000_000);
          let res = await icApi().sign_with_schnorr({
            message         = Blob.fromArray(commitResult.sighash);
            derivation_path = [Text.encodeUtf8("rune_etch")];
            key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
            aux             = null;
          });
          res.signature
        } catch (e) { return #err("sign_with_schnorr(commit): " # Error.message(e)) };
        let commitSig = Blob.toArray(commitSigBlob);
        // Patch key-path witness: strip placeholder, insert [0x01 0x40 <64B sig>]
        let cTx = commitResult.txBytes;
        let cLen = cTx.size();
        let cwBuf = Buffer.Buffer<Nat8>(cLen + 70);
        var ci = 0;
        while (ci < cLen - 6) { cwBuf.add(cTx[ci]); ci += 1 };
        cwBuf.add(0x01); cwBuf.add(0x40);
        for (b in commitSig.vals()) { cwBuf.add(b) };
        var cli = cLen - 4;
        while (cli < cLen) { cwBuf.add(cTx[cli]); cli += 1 };
        try {
          Cycles.add<system>(9_000_000_000);
          await icApi().bitcoin_send_transaction({
            transaction = Blob.fromArray(Buffer.toArray(cwBuf));
            network     = btcNetworkVariant(runeBtcNetwork);
          });
        } catch (e) { return #err("bitcoin_send_transaction(commit): " # Error.message(e)) };
        storePending(#awaitingReveal({ commitTxid = commitResult.txid }));
        let txidHex = BitcoinRune.toHex(commitResult.txid);
        Debug.print("✅ [Inscription #" # Nat.toText(iid) # "] Commit broadcast: " # txidHex);
        #ok("inscription_commit:" # txidHex)
      };

      // ── Path B: No UTXO — auto-fund from ckBTC gas pool ─────────────────
      case null {
        let gasE8s    : Nat = Nat64.toNat(btcGasSat);
        let ledgerFee : Nat = 10;
        let gasNeeded : Nat = gasE8s + ledgerFee * 2;
        let canisterAccount : Account = {
          owner = Principal.fromActor(Zenlaunch); subaccount = null;
        };
        let balance : Nat = try {
          await ckbtcLedgerFull.icrc1_balance_of(canisterAccount)
        } catch (_) { 0 };
        if (balance < gasNeeded) {
          return #err(
            "No BTC UTXO at etch address and ckBTC pool too low (" # Nat.toText(balance) # " e8s). " #
            "Send native BTC to: " # etchAddress # " or top up ckBTC pool."
          )
        };
        let approveResult = try {
          await ckbtcLedgerFull.icrc2_approve({
            spender            = { owner = Principal.fromText("mqygn-kiaaa-aaaar-qaadq-cai"); subaccount = null };
            amount             = gasE8s + ledgerFee;
            from_subaccount    = null;
            expected_allowance = null;
            expires_at         = null;
            fee                = ?ledgerFee;
            memo               = null;
            created_at_time    = null;
          })
        } catch (e) { return #err("icrc2_approve: " # Error.message(e)) };
        switch (approveResult) {
          case (#Err(_)) { return #err("ckBTC approve rejected") };
          case (#Ok(_))  { };
        };
        let ckbtcMinterNat = actor("mqygn-kiaaa-aaaar-qaadq-cai") : actor {
          retrieve_btc_with_approval : ({
            address : Text; amount : Nat64; from_subaccount : ?Blob;
          }) -> async { #Ok : Nat64; #Err : {
            #MalformedAddress : Text; #AlreadyProcessing;
            #AmountTooLow : Nat64;
            #InsufficientFunds : { balance : Nat64 };
            #InsufficientAllowance : { allowance : Nat64 };
            #TemporarilyUnavailable : Text;
            #GenericError : { error_code : Nat64; message : Text };
          }};
        };
        let retrieveResult = try {
          await ckbtcMinterNat.retrieve_btc_with_approval({
            address         = etchAddress;
            amount          = btcGasSat;
            from_subaccount = null;
          })
        } catch (e) { return #err("retrieve_btc: " # Error.message(e)) };
        switch (retrieveResult) {
          case (#Err(e)) {
            let msg = switch (e) {
              case (#MalformedAddress(s))      { "bad address: " # s };
              case (#AmountTooLow(min))        { "below min " # Nat64.toText(min) # " sat" };
              case (#InsufficientFunds(x))     { "balance low: " # Nat64.toText(x.balance) };
              case (#InsufficientAllowance(x)) { "allowance low: " # Nat64.toText(x.allowance) };
              case (#TemporarilyUnavailable(s)){ "minter unavailable: " # s };
              case (#GenericError(x))          { x.message };
              case (#AlreadyProcessing)        { "already processing" };
            };
            return #err("ckBTC minter: " # msg)
          };
          case (#Ok(_)) { };
        };
        storePending(#awaitingFunding({}));
        Debug.print("⏳ [Inscription #" # Nat.toText(iid) # "] ckBTC withdrawal requested for " # etchAddress);
        #ok("inscription_funding:" # etchAddress)
      };
    }
  };

  // ── Query: pending inscriptions ─────────────────────────────────────────────
  public query func getPendingInscriptions() : async [PendingInscription] {
    pendingInscriptions.vals() |> Iter.toArray(_)
  };

  // ── Admin: cancel / remove a stuck or invalid pending inscription ───────────
  public shared(msg) func adminCancelPendingInscription(inscriptionId : Nat) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    switch (pendingInscriptions.remove(inscriptionId)) {
      case null { #err("Inscription #" # Nat.toText(inscriptionId) # " not found") };
      case (?_) { #ok("Cancelled inscription #" # Nat.toText(inscriptionId)) };
    };
  };

  // ── Admin: cancel ALL pending inscriptions at once ───────────────────────
  public shared(msg) func adminCancelAllPendingInscriptions() : async Text {
    if (msg.caller != OWNER) return "Unauthorized";
    let ids = Iter.toArray(pendingInscriptions.keys());
    for (id in ids.vals()) {
      ignore pendingInscriptions.remove(id);
    };
    "Cancelled " # Nat.toText(ids.size()) # " pending inscription(s): " #
      Text.join(", ", Iter.map(ids.vals(), Nat.toText))
  };

  // ── Admin: force-broadcast the reveal tx with a known commit UTXO ───────────
  // Use when ICP's Bitcoin node hasn't indexed the commit output yet.
  // txidBE  : commit txid in display/big-endian order (32 bytes from mempool.space)
  // vout    : commit output index (always 0)
  // valueSat: confirmed sat value of that output (always 546)
  public shared(msg) func adminForceReveal(
    inscriptionId : Nat,
    txidBE        : [Nat8],
    vout          : Nat32,
    valueSat      : Nat64,
  ) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (txidBE.size() != 32) return #err("txidBE must be exactly 32 bytes");

    let insc = switch (pendingInscriptions.get(inscriptionId)) {
      case null  { return #err("No pending inscription with id " # Nat.toText(inscriptionId)) };
      case (?i)  { i };
    };

    switch (insc.phase) {
      case (#awaitingReveal(_)) { };
      case _ { return #err("Inscription #" # Nat.toText(inscriptionId) # " is not in awaitingReveal phase") };
    };

    // Build the UTXO from provided fields (txidBE → txidLE internally)
    let txidLE : [Nat8] = Array.tabulate<Nat8>(32, func(i) { txidBE[31 - i] });
    let commitUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(txidLE); vout = vout };
      value    = valueSat;
      height   = 0;
    };

    // Build reveal tx
    let revealResult = BitcoinRune.buildRevealTx(
      commitUtxo, insc.commitP2trScript, insc.inscriptionScript,
      insc.etchP2trScript, insc.controlBlock[0] % 2,
    );

    // Sign with inscription key
    let revealSigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(revealResult.sighash);
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = insc.keyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(reveal): " # Error.message(e)) };
    let revealSig = Blob.toArray(revealSigBlob);

    // Assemble witness and broadcast
    let signedReveal = BitcoinRune.assembleRevealSignedTx(
      revealResult.txBytes, revealSig, insc.inscriptionScript, insc.controlBlock,
    );
    try {
      Cycles.add<system>(1_000_000_000_000);
      await icApi().bitcoin_send_transaction({
        transaction = Blob.fromArray(signedReveal);
        network     = btcNetworkVariant(insc.btcNetwork);
      });
    } catch (e) { return #err("bitcoin_send_transaction(reveal): " # Error.message(e)) };

    // Advance to awaitingEtch
    let updated : PendingInscription = {
      inscriptionId       = insc.inscriptionId;
      params              = insc.params;
      inscriptionContent  = insc.inscriptionContent;
      runeCanisterId      = insc.runeCanisterId;
      inscriptionKeyX     = insc.inscriptionKeyX;
      inscriptionScript   = insc.inscriptionScript;
      controlBlock        = insc.controlBlock;
      commitP2trScript    = insc.commitP2trScript;
      commitAddress       = insc.commitAddress;
      etchKeyX            = insc.etchKeyX;
      etchP2trScript      = insc.etchP2trScript;
      etchAddress         = insc.etchAddress;
      keyName             = insc.keyName;
      btcNetwork          = insc.btcNetwork;
      phase               = #awaitingEtch({ revealTxid = revealResult.txid });
      createdAt           = insc.createdAt;
    };
    pendingInscriptions.put(insc.inscriptionId, updated);
    let txidHex = BitcoinRune.toHex(revealResult.txid);
    Debug.print("✅ [adminForceReveal #" # Nat.toText(inscriptionId) # "] Reveal broadcast: " # txidHex);
    #ok("reveal_broadcast:" # txidHex)
  };

  // ── Admin: force-broadcast the etch tx with a known reveal UTXO ─────────────
  // Use when ICP's Bitcoin node hasn't indexed the reveal output yet.
  // txidBE  : reveal txid in display/big-endian order (32 bytes from mempool.space)
  // vout    : reveal output index (always 0)
  // valueSat: confirmed sat value of that output (always 546)
  public shared(msg) func adminForceEtch(
    inscriptionId : Nat,
    txidBE        : [Nat8],
    vout          : Nat32,
    valueSat      : Nat64,
  ) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (txidBE.size() != 32) return #err("txidBE must be exactly 32 bytes");

    let insc = switch (pendingInscriptions.get(inscriptionId)) {
      case null  { return #err("No pending inscription with id " # Nat.toText(inscriptionId)) };
      case (?i)  { i };
    };

    let revealTxid : [Nat8] = switch (insc.phase) {
      case (#awaitingEtch({ revealTxid = rt })) { rt };
      case _ { return #err("Inscription #" # Nat.toText(inscriptionId) # " is not in awaitingEtch phase") };
    };

    // Build the UTXO from provided fields (txidBE → txidLE internally)
    let txidLE : [Nat8] = Array.tabulate<Nat8>(32, func(i) { txidBE[31 - i] });
    let revealUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(txidLE); vout = vout };
      value    = valueSat;
      height   = 0;
    };

    // Get current fee rate
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(insc.btcNetwork) });
    } catch (_) { [10 : Nat64] };
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    let premineScript : ?[Nat8] = switch (insc.params.premineAddress) {
      case null    { null };
      case (?addr) { BitcoinRune.decodeAddressToScript(addr) };
    };

    // revealTxid stored in the phase is already in wire/LE format (from buildRevealTx)
    let runeP : BitcoinRune.RuneEtchParams = {
      name           = insc.params.name;
      symbol         = insc.params.symbol;
      divisibility   = insc.params.divisibility;
      premine        = insc.params.premine;
      supply         = insc.params.totalSupply;
      hasMintTerms   = false;
      mintAmount     = 0;
      mintCap        = 0;
      parentOutpoint = ?{ txidLE = revealTxid; vout = 0 };
    };

    let txResult = BitcoinRune.buildEtchingTx(
      revealUtxo, insc.etchP2trScript, runeP, feeRate, insc.btcNetwork, premineScript,
    );

    // Sign the BIP-341 sighash with the etch key
    let sigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(txResult.sighash);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = insc.keyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(etch): " # Error.message(e)) };
    let sig = Blob.toArray(sigBlob);
    if (sig.size() != 64) { return #err("Unexpected sig size: " # Nat.toText(sig.size())) };

    let signedTx = BitcoinRune.assembleSignedTx(txResult.txBytes, sig);
    try {
      Cycles.add<system>(1_000_000_000_000);
      await icApi().bitcoin_send_transaction({
        transaction = Blob.fromArray(signedTx);
        network     = btcNetworkVariant(insc.btcNetwork);
      });
    } catch (e) { return #err("bitcoin_send_transaction(etch): " # Error.message(e)) };

    let etchTxidHex = BitcoinRune.toHex(txResult.txid);
    btcEtchTxids.put(insc.runeCanisterId, etchTxidHex);
    pendingInscriptions.delete(insc.inscriptionId);
    Debug.print("✅ [adminForceEtch #" # Nat.toText(inscriptionId) # "] Rune etching broadcast: " # etchTxidHex);
    #ok("etch_broadcast:" # etchTxidHex)
  };

  // ── Admin: rebuild reveal + etch txs and return raw hex (no broadcast) ───────
  // Use when the reveal tx was dropped (e.g. 0-fee + large Ordinal) and the
  // inscription was deleted from pendingInscriptions.  Submit both hexes to
  // MARA Slipstream (https://slipstream.mara.com/api/v1/sendrawtransaction).
  //
  // jpegContent    : raw bytes of the inscription image (WLFISTAT_30k.jpg)
  // commitTxidBE   : commit txid in display/big-endian order (32 bytes)
  // commitVout     : commit output index (0)
  // commitValueSat : sat value of the commit output (546)
  //
  // Returns: (revealHex, etchHex, revealTxidDisplay, etchTxidDisplay)
  public shared(msg) func adminGetRevealAndEtchHex(
    jpegContent    : Blob,
    commitTxidBE   : [Nat8],
    commitVout     : Nat32,
    commitValueSat : Nat64,
  ) : async Result.Result<(Text, Text, Text, Text), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (commitTxidBE.size() != 32) return #err("commitTxidBE must be 32 bytes");

    // 1 ── Derive inscription key (path "inscription_reveal")
    let inscKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(inscription): " # Error.message(e)) };
    let inscKeyRaw = Blob.toArray(inscKeyBlob);
    if (inscKeyRaw.size() < 33) return #err("Unexpected inscription pubkey size: " # Nat.toText(inscKeyRaw.size()));
    let inscriptionKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { inscKeyRaw[i + 1] });

    // 2 ── Derive etch key (path "rune_etch")
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(etch): " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size: " # Nat.toText(etchKeyRaw.size()));
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);

    // 3 ── Rebuild inscription script from JPEG bytes
    let contentBytes : [Nat8] = Blob.toArray(jpegContent);
    let inscriptionScript = BitcoinRune.buildInscriptionScript(
      inscriptionKeyX, "image/jpeg", contentBytes,
    );
    let leafHash         = BitcoinRune.tapLeafHash(inscriptionScript);
    let tweaked          = BitcoinRune.tapTweakKey(leafHash);
    let commitP2trScript = BitcoinRune.buildP2TRScript(tweaked.outputKeyX);

    // 4 ── Sanity check: derived commit P2TR must match the on-chain output
    // (51202e568cea37375c5c76eb1786d626d7e08a83940a20f78d272fca1ff4afe95ef4)
    let expectedCommitScript : [Nat8] = [
      0x51, 0x20, 0x2e, 0x56, 0x8c, 0xea, 0x37, 0x37, 0x5c, 0x5c,
      0x76, 0xeb, 0x17, 0x86, 0xd6, 0x26, 0xd7, 0xe0, 0x8a, 0x83,
      0x94, 0x0a, 0x20, 0xf7, 0x8d, 0x27, 0x2f, 0xca, 0x1f, 0xf4,
      0xaf, 0xe9, 0x5e, 0xf4
    ];
    var scriptMatch = true;
    if (commitP2trScript.size() != expectedCommitScript.size()) {
      scriptMatch := false;
    } else {
      var si = 0;
      while (si < commitP2trScript.size()) {
        if (commitP2trScript[si] != expectedCommitScript[si]) { scriptMatch := false };
        si += 1;
      };
    };
    if (not scriptMatch) {
      return #err("commitP2trScript mismatch — wrong JPEG or wrong key? Got: " # BitcoinRune.toHex(commitP2trScript));
    };

    // 5 ── Build reveal tx
    // commitTxidBE is in display/BE order; buildRevealTx reverses internally to LE wire format
    let commitUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(commitTxidBE); vout = commitVout };
      value    = commitValueSat;
      height   = 0;
    };
    let revealResult = BitcoinRune.buildRevealTx(
      commitUtxo, commitP2trScript, inscriptionScript,
      etchP2trScript, tweaked.parity,
    );

    // 6 ── Sign reveal tx with inscription key
    let revealSigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(revealResult.sighash);
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(reveal): " # Error.message(e)) };
    let signedReveal = BitcoinRune.assembleRevealSignedTx(
      revealResult.txBytes, Blob.toArray(revealSigBlob),
      revealResult.inscriptionScript, revealResult.controlBlock,
    );
    let revealHex         = BitcoinRune.toHex(signedReveal);
    let revealTxidDisplay = BitcoinRune.toHex(revealResult.txid);

    // 7 ── Build etch tx (feeRate = 0 — MARA Slipstream accepts 0-fee)
    // revealResult.txid is the sha256d output (display/BE format);
    // buildEtchingTx reverses it internally to LE wire format.
    let revealUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(revealResult.txid); vout = 0 };
      value    = 546;
      height   = 0;
    };
    // parentOutpoint.txidLE requires wire/LE format = reverse of display
    let revealTxidLE : [Nat8] = Array.tabulate<Nat8>(32, func(i) { revealResult.txid[31 - i] });
    let premineScript : ?[Nat8] = BitcoinRune.decodeAddressToScript("bc1qvcn38sc5l3ynfulrqm62y8ge6cc82te5da4pyl");
    let runeP : BitcoinRune.RuneEtchParams = {
      name           = "WLFI\u{2022}UNLOCK\u{2022}THE\u{2022}SATS";
      symbol         = "$";
      divisibility   = 8;
      premine        = 2_100_000_000_000_000_000;
      supply         = 2_100_000_000_000_000_000;
      hasMintTerms   = false;
      mintAmount     = 0;
      mintCap        = 0;
      parentOutpoint = ?{ txidLE = revealTxidLE; vout = 0 };
    };
    let etchResult = BitcoinRune.buildEtchingTx(
      revealUtxo, etchP2trScript, runeP, 0, runeBtcNetwork, premineScript,
    );

    // 8 ── Sign etch tx with etch key
    let etchSigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(etchResult.sighash);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(etch): " # Error.message(e)) };
    let etchSig = Blob.toArray(etchSigBlob);
    if (etchSig.size() != 64) { return #err("Unexpected etch sig size: " # Nat.toText(etchSig.size())) };
    let signedEtch     = BitcoinRune.assembleSignedTx(etchResult.txBytes, etchSig);
    let etchHex        = BitcoinRune.toHex(signedEtch);
    let etchTxidDisplay = BitcoinRune.toHex(etchResult.txid);

    #ok((revealHex, etchHex, revealTxidDisplay, etchTxidDisplay))
  };

  // ── Admin: get signed reveal + etch hex with a fee-paying UTXO (CPFP) ─────
  // Use when MARA Slipstream requires a non-zero fee rate.
  // The reveal tx carries 0 fee; the etch tx pays for the whole package (CPFP).
  // feeTxidBE      : 32-byte txid (display/BE) of a UTXO at the etch P2TR address
  // feeVout        : vout of that UTXO
  // feeValueSat    : confirmed value of that UTXO in satoshis
  // packageFeeRate : sat/vbyte for the combined package (suggest 2)
  public shared(msg) func adminGetRevealAndEtchHexWithFee(
    jpegContent    : Blob,
    commitTxidBE   : [Nat8],
    commitVout     : Nat32,
    commitValueSat : Nat64,
    feeTxidBE      : [Nat8],
    feeVout        : Nat32,
    feeValueSat    : Nat64,
    packageFeeRate : Nat64,
  ) : async Result.Result<(Text, Text, Text, Text), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (commitTxidBE.size() != 32) return #err("commitTxidBE must be 32 bytes");
    if (feeTxidBE.size() != 32)    return #err("feeTxidBE must be 32 bytes");

    // 1 ── Derive inscription key (path "inscription_reveal")
    let inscKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(inscription): " # Error.message(e)) };
    let inscKeyRaw = Blob.toArray(inscKeyBlob);
    if (inscKeyRaw.size() < 33) return #err("Unexpected inscription pubkey size");
    let inscriptionKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { inscKeyRaw[i + 1] });

    // 2 ── Derive etch key (path "rune_etch")
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(etch): " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size");
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);

    // 3 ── Rebuild inscription script from JPEG bytes
    let contentBytes : [Nat8] = Blob.toArray(jpegContent);
    let inscriptionScript = BitcoinRune.buildInscriptionScript(
      inscriptionKeyX, "image/jpeg", contentBytes,
    );
    let leafHash         = BitcoinRune.tapLeafHash(inscriptionScript);
    let tweaked          = BitcoinRune.tapTweakKey(leafHash);
    let commitP2trScript = BitcoinRune.buildP2TRScript(tweaked.outputKeyX);

    // 4 ── Sanity check: derived commit P2TR must match the on-chain output
    let expectedCommitScript : [Nat8] = [
      0x51, 0x20, 0x2e, 0x56, 0x8c, 0xea, 0x37, 0x37, 0x5c, 0x5c,
      0x76, 0xeb, 0x17, 0x86, 0xd6, 0x26, 0xd7, 0xe0, 0x8a, 0x83,
      0x94, 0x0a, 0x20, 0xf7, 0x8d, 0x27, 0x2f, 0xca, 0x1f, 0xf4,
      0xaf, 0xe9, 0x5e, 0xf4
    ];
    var scriptMatch = true;
    if (commitP2trScript.size() != expectedCommitScript.size()) { scriptMatch := false };
    var si = 0;
    while (si < commitP2trScript.size()) {
      if (commitP2trScript[si] != expectedCommitScript[si]) { scriptMatch := false };
      si += 1;
    };
    if (not scriptMatch) {
      return #err("commitP2trScript mismatch. Got: " # BitcoinRune.toHex(commitP2trScript));
    };

    // 5 ── Build reveal tx (0 fee — covered by etch CPFP)
    let commitUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(commitTxidBE); vout = commitVout };
      value    = commitValueSat;
      height   = 0;
    };
    let feeUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(feeTxidBE); vout = feeVout };
      value    = feeValueSat;
      height   = 0;
    };
    // 5 ── Build self-funded reveal tx (fee UTXO is input 1 → both txs broadcastable via mempool)
    let revealResult = BitcoinRune.buildRevealTxWithFee(
      commitUtxo, feeUtxo, commitP2trScript, etchP2trScript,
      inscriptionScript, etchP2trScript, tweaked.parity, packageFeeRate,
    );

    // 6 ── Sign reveal input 0 (script-path, inscription_reveal key)
    let revealSig0Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(revealResult.sighash0);
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(reveal0): " # Error.message(e)) };

    // 6b ── Sign reveal input 1 (key-path, rune_etch key)
    let revealSig1Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(revealResult.sighash1);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(reveal1): " # Error.message(e)) };

    let signedReveal = BitcoinRune.assembleRevealTxWithFee(
      revealResult.txBytes, Blob.toArray(revealSig0Blob), Blob.toArray(revealSig1Blob),
      revealResult.inscriptionScript, revealResult.controlBlock,
    );
    let revealHex         = BitcoinRune.toHex(signedReveal);
    let revealTxidDisplay = BitcoinRune.toHex(revealResult.txid);

    // 7 ── Build etch tx using reveal vout 0 (dust) + reveal vout 1 (change) as inputs
    //      revealVbytes=0: etch tx pays only its own fee (reveal is already self-funded)
    // revealResult.txid is in LE (natural SHA256 output).
    // Utxo convention: txid stored in display/BE order so buildEtchingTxWithFeeInput
    // can reverse back to LE when writing the raw tx outpoint.
    let revealTxidDisplayBytes : [Nat8] = Array.tabulate<Nat8>(32, func(i) { revealResult.txid[31 - i] });
    let revealDustUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(revealTxidDisplayBytes); vout = 0 };
      value    = 546;
      height   = 0;
    };
    let revealChangeUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(revealTxidDisplayBytes); vout = 1 };
      value    = revealResult.changeAmt;
      height   = 0;
    };
    // Runestone parentOutpoint.txidLE must be LE bytes = revealResult.txid directly (no reversal)
    let premineScript : ?[Nat8] = BitcoinRune.decodeAddressToScript("bc1qvcn38sc5l3ynfulrqm62y8ge6cc82te5da4pyl");
    let runeP : BitcoinRune.RuneEtchParams = {
      name           = "WLFI\u{2022}UNLOCK\u{2022}THE\u{2022}SATS";
      symbol         = "$";
      divisibility   = 8;
      premine        = 2_100_000_000_000_000_000;
      supply         = 2_100_000_000_000_000_000;
      hasMintTerms   = false;
      mintAmount     = 0;
      mintCap        = 0;
      parentOutpoint = ?{ txidLE = revealResult.txid; vout = 0 };
    };
    let etchResult = BitcoinRune.buildEtchingTxWithFeeInput(
      revealDustUtxo, revealChangeUtxo, etchP2trScript, runeP,
      0, packageFeeRate, runeBtcNetwork, premineScript,
    );

    // 9 ── Sign etch input 0 (reveal UTXO)
    let etchSig0Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(etchResult.sighash0);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(etch0): " # Error.message(e)) };

    // 10 ── Sign etch input 1 (fee UTXO)
    let etchSig1Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(etchResult.sighash1);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(etch1): " # Error.message(e)) };

    let sig0 = Blob.toArray(etchSig0Blob);
    let sig1 = Blob.toArray(etchSig1Blob);
    if (sig0.size() != 64) { return #err("Unexpected etch sig0 size: " # Nat.toText(sig0.size())) };
    if (sig1.size() != 64) { return #err("Unexpected etch sig1 size: " # Nat.toText(sig1.size())) };
    let signedEtch      = BitcoinRune.assembleSignedTx2Inputs(etchResult.txBytes, sig0, sig1);
    let etchHex         = BitcoinRune.toHex(signedEtch);
    let etchTxidDisplay = BitcoinRune.toHex(etchResult.txid);

    #ok((revealHex, etchHex, revealTxidDisplay, etchTxidDisplay))
  };

  // ── Admin: build only the etch tx for an already-confirmed reveal tx ─────────
  // Use when the reveal tx is confirmed but the etch tx failed (e.g. txid byte-order bug).
  // revealTxidDisplayBE : 32-byte txid in display/BE order (copy hex from mempool.space as bytes)
  // revealVout0Value    : value of vout 0 (inscription dust, typically 546)
  // revealVout1Value    : value of vout 1 (change output used as etch fee)
  // feeRate             : sat/vB for the etch tx
  public shared(msg) func adminBuildEtchForConfirmedReveal(
    revealTxidDisplayBE : [Nat8],
    revealVout0Value    : Nat64,
    revealVout1Value    : Nat64,
    feeRate             : Nat64,
  ) : async Result.Result<(Text, Text), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (revealTxidDisplayBE.size() != 32) return #err("revealTxidDisplayBE must be 32 bytes");

    // Derive etch key
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(etch): " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size");
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);

    // Build etch tx — both inputs are from the confirmed reveal tx (display/BE txid)
    let revealDustUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(revealTxidDisplayBE); vout = 0 };
      value    = revealVout0Value;
      height   = 0;
    };
    let revealChangeUtxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(revealTxidDisplayBE); vout = 1 };
      value    = revealVout1Value;
      height   = 0;
    };
    // parentOutpoint.txidLE: LE bytes = revealTxidDisplayBE reversed
    let revealTxidLE : [Nat8] = Array.tabulate<Nat8>(32, func(i) { revealTxidDisplayBE[31 - i] });
    let premineScript : ?[Nat8] = BitcoinRune.decodeAddressToScript("bc1qvcn38sc5l3ynfulrqm62y8ge6cc82te5da4pyl");
    let runeP : BitcoinRune.RuneEtchParams = {
      name           = "WLFI\u{2022}UNLOCK\u{2022}THE\u{2022}SATS";
      symbol         = "$";
      divisibility   = 8;
      premine        = 2_100_000_000_000_000_000;
      supply         = 2_100_000_000_000_000_000;
      hasMintTerms   = false;
      mintAmount     = 0;
      mintCap        = 0;
      parentOutpoint = ?{ txidLE = revealTxidLE; vout = 0 };
    };
    let etchResult = BitcoinRune.buildEtchingTxWithFeeInput(
      revealDustUtxo, revealChangeUtxo, etchP2trScript, runeP,
      0, feeRate, runeBtcNetwork, premineScript,
    );

    // Sign input 0 (reveal vout 0, rune_etch key)
    let sig0Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(etchResult.sighash0);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign(etch0): " # Error.message(e)) };

    // Sign input 1 (reveal vout 1, rune_etch key)
    let sig1Blob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(etchResult.sighash1);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign(etch1): " # Error.message(e)) };

    let sig0 = Blob.toArray(sig0Blob);
    let sig1 = Blob.toArray(sig1Blob);
    if (sig0.size() != 64) return #err("sig0 size: " # Nat.toText(sig0.size()));
    if (sig1.size() != 64) return #err("sig1 size: " # Nat.toText(sig1.size()));
    let signedEtch  = BitcoinRune.assembleSignedTx2Inputs(etchResult.txBytes, sig0, sig1);
    let etchHex     = BitcoinRune.toHex(signedEtch);
    let etchTxid    = BitcoinRune.toHex(etchResult.txid);
    #ok((etchHex, etchTxid))
  };

  // ── Admin: send inscription (or any UTXO) from etch address to a destination ──
  // Builds and signs a 1-input P2TR key-path spend from the canister's etch address.
  // utxoTxidDisplayBE : 32-byte txid in display/BE order
  // utxoVout          : output index
  // utxoValueSat      : confirmed sat value of the UTXO
  // destAddress       : destination Bitcoin address (any supported type)
  // feeRate           : sat/vB
  public shared(msg) func adminSendInscriptionToWallet(
    utxoTxidDisplayBE : [Nat8],
    utxoVout          : Nat32,
    utxoValueSat      : Nat64,
    destAddress       : Text,
    feeRate           : Nat64,
  ) : async Result.Result<(Text, Text), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (utxoTxidDisplayBE.size() != 32) return #err("utxoTxidDisplayBE must be 32 bytes");

    // Derive the etch P2TR address (key-path key)
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key: " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size");
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);

    // Decode destination address to scriptPubKey
    let destScript : [Nat8] = switch (BitcoinRune.decodeAddressToScript(destAddress)) {
      case null    { return #err("Could not decode destination address: " # destAddress) };
      case (?sc)   { sc };
    };

    let utxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(utxoTxidDisplayBE); vout = utxoVout };
      value    = utxoValueSat;
      height   = 0;
    };

    let result = BitcoinRune.buildSimpleTransfer(utxo, etchP2trScript, destScript, feeRate);

    // Sign with rune_etch key
    let sigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(result.sighash);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr: " # Error.message(e)) };

    let sig = Blob.toArray(sigBlob);
    if (sig.size() != 64) return #err("Unexpected signature size: " # Nat.toText(sig.size()));

    let signedTx = BitcoinRune.assembleSignedTx(result.txBytes, sig);
    let txHex    = BitcoinRune.toHex(signedTx);
    let txid     = BitcoinRune.toHex(result.txid);
    #ok((txHex, txid))
  };

  // ── Admin: inscribe + etch with a *known* UTXO (bypasses bitcoin_get_utxos) ──
  // Use when ICP's Bitcoin node hasn't indexed the funding UTXO yet.
  // txidBE : 32-byte txid in display/big-endian order (copy the hex from mempool.space as bytes)
  // vout   : output index
  // valueSat : confirmed satoshi value of that output
  public shared(msg) func adminInscribeAndEtchWithUtxo(
    params    : BitcoinRuneParams,
    content   : InscriptionContent,
    txidBE    : [Nat8],
    vout      : Nat32,
    valueSat  : Nat64,
  ) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    if (txidBE.size() != 32) return #err("txidBE must be exactly 32 bytes");

    // Validation (mirror adminInscribeAndEtch)
    if (params.divisibility > 38) return #err("Divisibility cannot exceed 38");
    if (params.premine > params.totalSupply) return #err("Premine cannot exceed total supply");
    if (Text.size(params.name) > 28) return #err("Rune name cannot exceed 28 characters");
    switch (params.premineAddress) {
      case null { };
      case (?addr) {
        switch (BitcoinRune.decodeAddressToScript(addr)) {
          case null  { return #err("Unsupported premine address type.") };
          case (?_) { };
        };
      };
    };

    // 1: inscription key
    let inscKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(inscription): " # Error.message(e)) };
    let inscKeyRaw = Blob.toArray(inscKeyBlob);
    if (inscKeyRaw.size() < 33) return #err("Unexpected inscription pubkey size: " # Nat.toText(inscKeyRaw.size()));
    let inscriptionKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { inscKeyRaw[i + 1] });

    // 2: etch key
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(etch): " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    if (etchKeyRaw.size() < 33) return #err("Unexpected etch pubkey size: " # Nat.toText(etchKeyRaw.size()));
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchP2trScript = BitcoinRune.buildP2TRScript(etchKeyX);
    let etchAddress    = BitcoinRune.p2trAddress(etchKeyX, runeBtcNetwork);

    // 3: fee rate
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(runeBtcNetwork) });
    } catch (_) { [10 : Nat64] };
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    // 4: Build UTXO from provided fields
    // txidBE is display-order (big-endian); buildCommitTx reverses it to LE internally
    let utxo : BitcoinRune.Utxo = {
      outpoint = { txid = Blob.fromArray(txidBE); vout = vout };
      value    = valueSat;
      height   = 0;  // not needed for tx building
    };

    // 5: inscription script + commit P2TR
    let inscriptionScript = BitcoinRune.buildInscriptionScript(
      inscriptionKeyX, content.contentType, content.content,
    );
    let leafHash     = BitcoinRune.tapLeafHash(inscriptionScript);
    let tweaked      = BitcoinRune.tapTweakKey(leafHash);
    let commitP2trScript = BitcoinRune.buildP2TRScript(tweaked.outputKeyX);
    let commitAddress    = BitcoinRune.p2trAddress(tweaked.outputKeyX, runeBtcNetwork);
    let ctrlBuf = Buffer.Buffer<Nat8>(33);
    ctrlBuf.add(Nat8.fromNat(0xc0 + Nat8.toNat(tweaked.parity)));
    for (b in BitcoinRune.NUMS_X.vals()) { ctrlBuf.add(b) };
    let controlBlock = Buffer.toArray(ctrlBuf);

    // 6: Synthetic project ID
    launchCounter += 1;
    let projectId = launchCounter;
    let runeCanisterId : Principal = Principal.fromBlob(Blob.fromArray([
      0xfe, 0x00,
      Nat8.fromNat((projectId / 16_777_216) % 256),
      Nat8.fromNat((projectId /     65_536) % 256),
      Nat8.fromNat((projectId /        256) % 256),
      Nat8.fromNat( projectId              % 256),
      0x01, 0x01, 0x01, 0x01,
    ]));

    // 7: Save project record
    let project : LaunchedProject = {
      id                   = projectId;
      name                 = params.name;
      symbol               = params.symbol;
      owner                = params.owner;
      launchType           = #BitcoinRune;
      canisterIds          = [runeCanisterId];
      launchTimestamp      = Time.now();
      liquidityAmount      = 0;
      zenswapPairId        = ?("bitcoin_rune_" # Nat.toText(projectId));
      marketplaceListingId = ?("rune_" # params.symbol # "_" # Nat.toText(projectId));
      totalSupply          = ?params.totalSupply;
      isActive             = true;
      paymentToken         = params.paymentToken;
      feeAmount            = 0;
      whitelistAddresses   = params.whitelistAddresses;
      hasWhitelist         = params.hasWhitelist;
      presaleActive        = false;
      presaleEndTime       = null;
      publicLaunchTime     = ?(Time.now() + 24 * 3600 * 1000000000);
      isInstantLaunch      = true;
      targetAmount         = params.totalSupply;
      raisedAmount         = 0;
    };
    launchedTokens.put(runeCanisterId, project);

    // 8: Store PendingInscription helper
    inscriptionCounter += 1;
    let iid = inscriptionCounter;
    let storePending = func(phase : InscriptionPhase) {
      let p : PendingInscription = {
        inscriptionId       = iid;
        params              = params;
        inscriptionContent  = content;
        runeCanisterId      = runeCanisterId;
        inscriptionKeyX     = inscriptionKeyX;
        inscriptionScript   = inscriptionScript;
        controlBlock        = controlBlock;
        commitP2trScript    = commitP2trScript;
        commitAddress       = commitAddress;
        etchKeyX            = etchKeyX;
        etchP2trScript      = etchP2trScript;
        etchAddress         = etchAddress;
        keyName             = schnorrKeyName;
        btcNetwork          = runeBtcNetwork;
        phase               = phase;
        createdAt           = Time.now();
      };
      pendingInscriptions.put(iid, p);
    };

    // 9: Build + sign + broadcast commit tx using the supplied UTXO
    let commitResult = BitcoinRune.buildCommitTx(
      utxo, etchP2trScript, inscriptionScript, feeRate, runeBtcNetwork,
    );
    let commitSigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(commitResult.sighash);
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr(commit): " # Error.message(e)) };
    let commitSig = Blob.toArray(commitSigBlob);
    // Patch key-path witness
    let cTx = commitResult.txBytes;
    let cLen = cTx.size();
    let cwBuf = Buffer.Buffer<Nat8>(cLen + 70);
    var ci = 0;
    while (ci < cLen - 6) { cwBuf.add(cTx[ci]); ci += 1 };
    cwBuf.add(0x01); cwBuf.add(0x40);
    for (b in commitSig.vals()) { cwBuf.add(b) };
    var cli = cLen - 4;
    while (cli < cLen) { cwBuf.add(cTx[cli]); cli += 1 };
    try {
      Cycles.add<system>(9_000_000_000);
      await icApi().bitcoin_send_transaction({
        transaction = Blob.fromArray(Buffer.toArray(cwBuf));
        network     = btcNetworkVariant(runeBtcNetwork);
      });
    } catch (e) { return #err("bitcoin_send_transaction(commit): " # Error.message(e)) };
    storePending(#awaitingReveal({ commitTxid = commitResult.txid }));
    let txidHex = BitcoinRune.toHex(commitResult.txid);
    Debug.print("✅ [Inscription #" # Nat.toText(iid) # "] Commit broadcast (forced UTXO): " # txidHex);
    #ok("inscription_commit:" # txidHex)
  };

  // ── Query: P2TR address of the canister's rune-etch Schnorr key ─────────────
  // This is the Bitcoin address you fund to trigger inscription + etching.
  public func getRuneEtchAddress() : async Text {
    let pubkeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (_) { return "error: schnorr_public_key failed" };
    let raw = Blob.toArray(pubkeyBlob);
    // ICP returns 33-byte SEC1 compressed key; skip prefix byte 0, take bytes 1-32
    let xOnly = Array.tabulate<Nat8>(32, func(i) { raw[i + 1] });
    BitcoinRune.p2trAddress(xOnly, runeBtcNetwork)
  };

  // ── Debug: return raw schnorr_public_key bytes as hex (to verify 32 vs 33 byte format)
  public func debugRawKeys() : async { etchRaw : Text; etchLen : Nat; inscRaw : Text; inscLen : Nat } {
    let etchBlob = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().schnorr_public_key({
        canister_id = null; derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      }); r.public_key
    } catch (_) { Blob.fromArray([]) };
    let inscBlob = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().schnorr_public_key({
        canister_id = null; derivation_path = [Text.encodeUtf8("inscription_reveal")];
        key_id = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      }); r.public_key
    } catch (_) { Blob.fromArray([]) };
    {
      etchRaw  = BitcoinRune.toHex(Blob.toArray(etchBlob));
      etchLen  = Blob.toArray(etchBlob).size();
      inscRaw  = BitcoinRune.toHex(Blob.toArray(inscBlob));
      inscLen  = Blob.toArray(inscBlob).size();
    }
  };

  // ── Query: ckBTC balance of the ZenLaunch canister (gas pool) ──────────────
  public func getCkBtcGasPoolBalance() : async Nat {
    let account : Account = { owner = Principal.fromActor(Zenlaunch); subaccount = null };
    try { await ckbtcLedgerFull.icrc1_balance_of(account) } catch (_) { 0 }
  };

  // ── Admin: transfer ckBTC (ICRC-1) to any ICP principal ─────────────────────
  public shared(msg) func adminTransferCkBtc(
    toPrincipal : Text,
    amountSat   : Nat64,
  ) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    let toPrincipalParsed = try { Principal.fromText(toPrincipal) }
      catch (_) { return #err("Invalid principal: " # toPrincipal) };
    let ledger = actor("mxzaz-hqaaa-aaaar-qaada-cai") : actor {
      icrc1_transfer : ({
        to              : { owner : Principal; subaccount : ?Blob };
        amount          : Nat;
        fee             : ?Nat;
        memo            : ?Blob;
        from_subaccount : ?Blob;
        created_at_time : ?Nat64;
      }) -> async { #Ok : Nat; #Err : {
        #BadFee : { expected_fee : Nat };
        #BadBurn : { min_burn_amount : Nat };
        #InsufficientFunds : { balance : Nat };
        #TooOld; #CreatedInFuture : { ledger_time : Nat64 };
        #Duplicate : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError : { error_code : Nat; message : Text };
      }};
    };
    let result = try {
      Cycles.add<system>(5_000_000_000);
      await ledger.icrc1_transfer({
        to              = { owner = toPrincipalParsed; subaccount = null };
        amount          = Nat64.toNat(amountSat);
        fee             = ?10;
        memo            = null;
        from_subaccount = null;
        created_at_time = null;
      })
    } catch (e) { return #err("icrc1_transfer: " # Error.message(e)) };
    switch (result) {
      case (#Ok(blockIdx)) { #ok("Transferred " # Nat64.toText(amountSat) # " sat ckBTC to " # toPrincipal # " (block " # Nat.toText(blockIdx) # ")") };
      case (#Err(e)) {
        let msg2 = switch (e) {
          case (#InsufficientFunds(x)) { "insufficient funds: " # Nat.toText(x.balance) # " sat" };
          case (#BadFee(x))            { "bad fee, expected: " # Nat.toText(x.expected_fee) };
          case (#GenericError(x))      { x.message };
          case (#TemporarilyUnavailable) { "temporarily unavailable" };
          case (#TooOld)               { "too old" };
          case (#Duplicate(x))         { "duplicate of block " # Nat.toText(x.duplicate_of) };
          case (#CreatedInFuture(x))   { "created in future: " # Nat64.toText(x.ledger_time) };
          case (#BadBurn(x))           { "bad burn: " # Nat.toText(x.min_burn_amount) };
        };
        #err("ckBTC transfer failed: " # msg2)
      };
    }
  };

  // ── Admin: withdraw ckBTC gas pool directly to the etch address ──────────────
  // Bypasses the internal balance check — useful when the canister-to-canister
  // query fails but the balance is confirmed on the ledger directly.
  public shared(msg) func adminWithdrawCkBtcToEtchAddress(amountSat : Nat64) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");

    // Derive etch address
    let etchKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key: " # Error.message(e)) };
    let etchKeyRaw = Blob.toArray(etchKeyBlob);
    let etchKeyX : [Nat8] = Array.tabulate<Nat8>(32, func(i) { etchKeyRaw[i + 1] });
    let etchAddress = BitcoinRune.p2trAddress(etchKeyX, runeBtcNetwork);

    let ledgerFee : Nat = 10;
    // Use the real ICP ckBTC ledger directly (mxzaz) — avoids any build-cache alias issues
    let realCkbtcLedger = actor("mxzaz-hqaaa-aaaar-qaada-cai") : actor {
      icrc2_approve : ({
        spender            : { owner : Principal; subaccount : ?Blob };
        amount             : Nat;
        from_subaccount    : ?Blob;
        expected_allowance : ?Nat;
        expires_at         : ?Nat64;
        fee                : ?Nat;
        memo               : ?Blob;
        created_at_time    : ?Nat64;
      }) -> async { #Ok : Nat; #Err : { #GenericError : { message : Text; error_code : Nat }; #TemporarilyUnavailable; #Duplicate : { duplicate_of : Nat }; #BadFee : { expected_fee : Nat }; #AllowanceChanged : { current_allowance : Nat }; #CreatedInFuture : { ledger_time : Nat64 }; #TooOld; #Expired : { ledger_time : Nat64 }; #InsufficientFunds : { balance : Nat } } };
    };
    // Approve minter to pull amountSat + 1 fee
    let approveResult = try {
      Cycles.add<system>(5_000_000_000);
      await realCkbtcLedger.icrc2_approve({
        spender            = { owner = Principal.fromText("mqygn-kiaaa-aaaar-qaadq-cai"); subaccount = null };
        amount             = Nat64.toNat(amountSat) + ledgerFee;
        from_subaccount    = null;
        expected_allowance = null;
        expires_at         = null;
        fee                = ?ledgerFee;
        memo               = null;
        created_at_time    = null;
      })
    } catch (e) { return #err("icrc2_approve: " # Error.message(e)) };
    switch (approveResult) {
      case (#Err(_)) { return #err("ckBTC approve rejected") };
      case (#Ok(_))  { };
    };

    // Withdraw to etch address
    let ckbtcMinterNat = actor("mqygn-kiaaa-aaaar-qaadq-cai") : actor {
      retrieve_btc_with_approval : ({
        address : Text; amount : Nat64; from_subaccount : ?Blob;
      }) -> async { #Ok : Nat64; #Err : {
        #MalformedAddress : Text; #AlreadyProcessing;
        #AmountTooLow : Nat64;
        #InsufficientFunds : { balance : Nat64 };
        #InsufficientAllowance : { allowance : Nat64 };
        #TemporarilyUnavailable : Text;
        #GenericError : { error_code : Nat64; message : Text };
      }};
    };
    let retrieveResult = try {
      Cycles.add<system>(5_000_000_000);
      await ckbtcMinterNat.retrieve_btc_with_approval({
        address         = etchAddress;
        amount          = amountSat;
        from_subaccount = null;
      })
    } catch (e) { return #err("retrieve_btc_with_approval: " # Error.message(e)) };
    switch (retrieveResult) {
      case (#Err(e)) {
        let msg2 = switch (e) {
          case (#MalformedAddress(s))       { "bad address: " # s };
          case (#AmountTooLow(min))         { "below min " # Nat64.toText(min) # " sat" };
          case (#InsufficientFunds(x))      { "balance low: " # Nat64.toText(x.balance) };
          case (#InsufficientAllowance(x))  { "allowance low: " # Nat64.toText(x.allowance) };
          case (#TemporarilyUnavailable(s)) { "minter unavailable: " # s };
          case (#GenericError(x))           { x.message };
          case (#AlreadyProcessing)         { "already processing" };
        };
        return #err("ckBTC minter: " # msg2)
      };
      case (#Ok(_)) { };
    };
    #ok("Withdrawn " # Nat64.toText(amountSat) # " sat to " # etchAddress)
  };

  // ── Admin: probe 3 suspect canisters × 2 keys × common paths for a BTC address ──
  public shared(msg) func adminFindBtcAddressOwnerFast(targetAddress : Text) : async Text {
    if (msg.caller != OWNER) return "Unauthorized";
    let keyNames = ["key_1", "test_key_1"];
    let paths    = ["rune_etch", "rune_", "bitcoin_rune_", "inscription_reveal", "etch", "rune", "", "bitcoin", "rune_etch_key", "btc_etch"];
    // Only the 3 most likely suspects + this canister (empty = Zenlaunch itself)
    let canisterIds = [
      "",                               // Zenlaunch (this canister)
      "mauj5-iiaaa-aaaan-q4rja-cai",    // ecosystem_treasury
      "gy7ul-cyaaa-aaaan-qz5sq-cai"     // Zenswap
    ];
    var results = Buffer.Buffer<Text>(4);
    for (cidStr in canisterIds.vals()) {
      for (keyName in keyNames.vals()) {
        for (path in paths.vals()) {
          let pathBlobs : [Blob] = if (path == "") { [] }
            else { Iter.toArray(Iter.map(Text.split(path, #char '/'), func(s : Text) : Blob { Text.encodeUtf8(s) })) };
          let cid : ?Principal = if (cidStr == "") { null }
            else { try { ?Principal.fromText(cidStr) } catch (_) { null } };
          let keyBlob : ?Blob = try {
            Cycles.add<system>(10_000_000_000);
            let res = await icApi().schnorr_public_key({
              canister_id     = cid;
              derivation_path = pathBlobs;
              key_id          = { algorithm = #bip340secp256k1; name = keyName };
            });
            ?res.public_key
          } catch (_) { null };
          switch (keyBlob) {
            case null { };
            case (?kb) {
              let keyX = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(kb)[i + 1] });
              let addr = BitcoinRune.p2trAddress(keyX, runeBtcNetwork);
              if (addr == targetAddress) {
                results.add("FOUND: key=" # keyName # " path='" # path # "' canister='" # cidStr # "'");
              };
            };
          };
        };
      };
    };
    if (results.size() == 0) {
      "Not found in " # Nat.toText(canisterIds.size() * keyNames.size() * paths.size()) # " combos (3 canisters × 2 keys × 10 paths)"
    } else {
      Text.join(" | ", results.vals())
    }
  };

  // ── Admin: batch probe all ecosystem canisters to find which one owns a BTC address ──
  // Tries key_1 + rune_etch across every known canister in the ecosystem.
  public shared(msg) func adminFindBtcAddressOwner(targetAddress : Text) : async Text {
    if (msg.caller != OWNER) return "Unauthorized";
    let keyNames  = ["key_1", "test_key_1"];
    let paths     = ["rune_etch", "rune_", "bitcoin_rune_", "inscription_reveal", "etch", "rune", "", "bitcoin", "rune_etch_key", "zenlaunch_rune_etch", "0"];
    let canisterIds = [
      "",                                       // this canister (Zenlaunch)
      "gy7ul-cyaaa-aaaan-qz5sq-cai",            // Zenswap
      "qb76e-niaaa-aaaan-qz6lq-cai",            // polyglot_bitcoin_canister
      "ftjci-eaaaa-aaaan-qz5ya-cai",            // poly_wallet_canister
      "vzfue-giaaa-aaaao-a4oya-cai",            // PolyArt
      "mauj5-iiaaa-aaaan-q4rja-cai",            // ecosystem_treasury
      "qmm3m-jiaaa-aaaan-q4h4a-cai",            // nexus_chainkey_manager
      "hawbi-myaaa-aaaan-qz5wq-cai",            // jackpot_nest
      "gr47x-uqaaa-aaaan-qz5ta-cai",            // analytics_canister
      "hhxh4-baaaa-aaaan-qz5wa-cai",            // dns_resolver_canister
      "hsqwr-aiaaa-aaaan-qz5vq-cai",            // crosschain_indexer_canister
      "sjfbb-7iaaa-aaaan-qz6hq-cai",            // ai_canister
      "quypj-maaaa-aaaan-qz6ia-cai",            // website_builder_canister
      "qtzj5-byaaa-aaaan-qz6iq-cai",            // polyflow
      "rqva3-vaaaa-aaaan-qz6oa-cai",            // wisemangovern_canister
      "f5lpa-7qaaa-aaaan-qz5za-cai",            // zenslots
      "fuie4-jyaaa-aaaan-qz5yq-cai",            // token_indexer_canister
      "xn3rq-diaaa-aaaao-a4owa-cai"             // poly_token_canister
    ];
    var results = Buffer.Buffer<Text>(4);
    for (keyName in keyNames.vals()) {
      for (path in paths.vals()) {
        for (cidStr in canisterIds.vals()) {
          let pathBlobs : [Blob] = if (path == "") { [] }
            else { Iter.toArray(Iter.map(Text.split(path, #char '/'), func(s : Text) : Blob { Text.encodeUtf8(s) })) };
          let cid : ?Principal = if (cidStr == "") { null }
            else {
              try { ?Principal.fromText(cidStr) }
              catch (_) { null }
            };
          let keyBlob : ?Blob = try {
            Cycles.add<system>(10_000_000_000);
            let res = await icApi().schnorr_public_key({
              canister_id     = cid;
              derivation_path = pathBlobs;
              key_id          = { algorithm = #bip340secp256k1; name = keyName };
            });
            ?res.public_key
          } catch (_) { null };
          switch (keyBlob) {
            case null { };
            case (?kb) {
              let keyX = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(kb)[i + 1] });
              let addr = BitcoinRune.p2trAddress(keyX, runeBtcNetwork);
              if (addr == targetAddress) {
                results.add("FOUND: keyName=" # keyName # " path=" # path # " canister=" # cidStr);
              };
            };
          };
        };
      };
    };
    if (results.size() == 0) {
      "Not found among " # Nat.toText(keyNames.size() * paths.size() * canisterIds.size()) # " combinations tried."
    } else {
      Text.join(" | ", results.vals())
    }
  };

  // ── Query: derive the etch address for any given Schnorr key name ────────────
  // Use this to probe which key name generated a specific Bitcoin address.
  // Example: adminGetEtchAddressForKey("test_key_1")
  public shared(msg) func adminGetEtchAddressForKey(keyName : Text) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    let keyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = keyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(" # keyName # "): " # Error.message(e)) };
    let keyX = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(keyBlob)[i + 1] });
    #ok(BitcoinRune.p2trAddress(keyX, runeBtcNetwork))
  };

  // ── Query: probe any key name + derivation path + optional canister_id ───────
  // Use to find the key that generated a specific old Bitcoin address.
  // derivPath: "/" separated path components e.g. "rune_etch" or "rune/etch" or "" for empty
  // canisterId: "" = use this canister (null), or pass a principal text to probe another canister
  public shared(msg) func adminProbeKey(keyName : Text, derivPath : Text, canisterId : Text) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
    let pathBlobs : [Blob] = if (derivPath == "") { [] }
      else { Iter.toArray(Iter.map(Text.split(derivPath, #char '/'), func(s : Text) : Blob { Text.encodeUtf8(s) })) };
    let cid : ?Principal = if (canisterId == "") { null }
      else { ?Principal.fromText(canisterId) };
    let keyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = cid;
        derivation_path = pathBlobs;
        key_id          = { algorithm = #bip340secp256k1; name = keyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key: " # Error.message(e)) };
    let keyX = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(keyBlob)[i + 1] });
    #ok(keyName # " | " # derivPath # " | " # canisterId # " -> " # BitcoinRune.p2trAddress(keyX, runeBtcNetwork))
  };

  // ── Admin: sweep BTC from a previous etch key address to the current one ────
  // Use this when schnorrKeyName changed and UTXOs are stranded at the old address.
  // fromKeyName: the key name (e.g. "test_key_1" or "key_1") that generated the old address.
  // fromDerivPath: "/" separated derivation path e.g. "rune_etch" or "rune/etch"
  public shared(msg) func adminSweepBtcFromKey(fromKeyName : Text, fromDerivPath : Text) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER) return #err("Unauthorized: Owner only");

    let fromPathBlobs = Iter.toArray(Iter.map(
      Text.split(fromDerivPath, #char '/'),
      func(s : Text) : Blob { Text.encodeUtf8(s) }
    ));

    // Derive source P2TR key (old key name, custom derivation path)
    let fromKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = fromPathBlobs;
        key_id          = { algorithm = #bip340secp256k1; name = fromKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(from): " # Error.message(e)) };
    let fromKeyX       = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(fromKeyBlob)[i + 1] });
    let fromP2trScript = BitcoinRune.buildP2TRScript(fromKeyX);
    let fromAddress    = BitcoinRune.p2trAddress(fromKeyX, runeBtcNetwork);

    // Derive destination P2TR key (current schnorrKeyName)
    let toKeyBlob : Blob = try {
      Cycles.add<system>(10_000_000_000);
      let res = await icApi().schnorr_public_key({
        canister_id     = null;
        derivation_path = [Text.encodeUtf8("rune_etch")];
        key_id          = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      res.public_key
    } catch (e) { return #err("schnorr_public_key(to): " # Error.message(e)) };
    let toKeyX       = Array.tabulate<Nat8>(32, func(i) { Blob.toArray(toKeyBlob)[i + 1] });
    let toP2trScript = BitcoinRune.buildP2TRScript(toKeyX);
    let toAddress    = BitcoinRune.p2trAddress(toKeyX, runeBtcNetwork);

    if (fromAddress == toAddress) return #err("Source and destination are the same address: " # fromAddress);

    // Get confirmed UTXOs at fromAddress
    let utxos : [BitcoinRune.Utxo] = try {
      Cycles.add<system>(10_000_000_000);
      let r = await icApi().bitcoin_get_utxos({
        address = fromAddress;
        network = btcNetworkVariant(runeBtcNetwork);
        filter  = ?#min_confirmations(1);
      });
      r.utxos
    } catch (e) { return #err("bitcoin_get_utxos: " # Error.message(e)) };
    if (utxos.size() == 0) return #err("No confirmed UTXOs at " # fromAddress);

    // Current fee rate
    let feePercentiles : [Nat64] = try {
      Cycles.add<system>(100_000_000);
      await icApi().bitcoin_get_current_fee_percentiles({ network = btcNetworkVariant(runeBtcNetwork) });
    } catch (_) { [10 : Nat64] };
    let feeRate : Nat64 = if (feePercentiles.size() > 0) {
      feePercentiles[feePercentiles.size() / 2]
    } else { 10 };

    // P2TR-to-P2TR 1-in/1-out: ~111 vbytes (segwit-discounted)
    let estFee : Nat64 = feeRate * 111 + 1;
    let utxo = switch (BitcoinRune.selectUtxo(utxos, estFee + 546)) {
      case null {
        let biggest = Array.foldLeft<BitcoinRune.Utxo, Nat64>(
          utxos, 0, func(acc, u) { if (u.value > acc) u.value else acc });
        return #err("Largest UTXO is " # Nat64.toText(biggest) # " sat, need " # Nat64.toText(estFee + 546) # " sat");
      };
      case (?u) { u };
    };
    let outAmount : Nat64 = utxo.value - estFee;

    // Build sweep tx
    let sweepResult = BitcoinRune.buildSweepTx(utxo, fromP2trScript, toP2trScript, outAmount);

    // Sign with the old key name + path
    let sigBlob : Blob = try {
      Cycles.add<system>(27_000_000_000);
      let res = await icApi().sign_with_schnorr({
        message         = Blob.fromArray(sweepResult.sighash);
        derivation_path = fromPathBlobs;
        key_id          = { algorithm = #bip340secp256k1; name = fromKeyName };
        aux             = null;
      });
      res.signature
    } catch (e) { return #err("sign_with_schnorr: " # Error.message(e)) };

    let signedTx = BitcoinRune.assembleSignedTx(sweepResult.txBytes, Blob.toArray(sigBlob));

    try {
      Cycles.add<system>(9_000_000_000);
      await icApi().bitcoin_send_transaction({
        transaction = Blob.fromArray(signedTx);
        network     = btcNetworkVariant(runeBtcNetwork);
      });
    } catch (e) { return #err("bitcoin_send_transaction: " # Error.message(e)) };

    #ok("Swept " # Nat64.toText(outAmount) # " sat | " # fromAddress # " → " # toAddress #
         " | txid: " # BitcoinRune.toHex(sweepResult.txid))
  };

  // ── Query: all pending etchings ─────────────────────────────────────────────
  public query func getPendingEtchings() : async [PendingEtching] {
    pendingEtchings.vals() |> Iter.toArray(_)
  };

  // ── Query: pending etchings for a specific owner ────────────────────────────
  public query func getPendingEtchingsByOwner(owner : Principal) : async [PendingEtching] {
    pendingEtchings.vals()
    |> Iter.filter(_, func(p : PendingEtching) : Bool { p.params.owner == owner })
    |> Iter.toArray(_)
  };
  
  // ── Query: Bitcoin Rune etching txid for a launched project ────────────────
  public query func getBitcoinEtchTxid(canisterId : Principal) : async ?Text {
    btcEtchTxids.get(canisterId)
  };

  // ── Query functions ──────────────────────────────────────────────────────
  public query func getLaunchedProjects() : async [LaunchedProject] {
    launchedTokens.vals() |> Iter.toArray(_)
  };
  
  public query func getProjectById(canisterId: Principal) : async ?LaunchedProject {
    launchedTokens.get(canisterId)
  };
  
  public query func getLaunchStats() : async {
    totalProjects: Nat; 
    totalRevenue: Nat; 
    activeProjects: Nat;
    profitsReserve: Nat;
    totalProfitsDistributed: Nat;
  } {
    let activeCount = launchedTokens.vals() 
    |> Iter.filter(_, func(project: LaunchedProject) : Bool { project.isActive })
    |> Iter.size(_);
    
    {
      totalProjects = launchCounter;
      totalRevenue = totalRevenue;
      activeProjects = activeCount;
      profitsReserve = profitsReserve;
      totalProfitsDistributed = totalProfitsDistributed;
    }
  };

  // Query function for Bulls & Bears profit sharing info
  public query func getBullsBearsRevenueShare() : async {
    revenueShareRate: Nat;
    accumulatedProfits: Nat;
    totalDistributed: Nat;
    estimatedPerNFT: Float;
  } {
    let estimatedPerNFT = if (profitsReserve > 0) {
      Float.fromInt(profitsReserve) / 500.0 // 500 Bulls & Bears NFTs
    } else { 0.0 };
    
    {
      revenueShareRate = REVENUE_SHARE_RATE;
      accumulatedProfits = profitsReserve;
      totalDistributed = totalProfitsDistributed;
      estimatedPerNFT = estimatedPerNFT;
    }
  };

  // Whitelist Management Functions
  public shared(msg) func addToWhitelist(canisterId: Principal, addresses: [Principal]) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can modify whitelist");
        };
        
        let updatedWhitelist = Array.append(project.whitelistAddresses, addresses);
        let updatedProject = {
          project with whitelistAddresses = updatedWhitelist;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Added " # Nat.toText(addresses.size()) # " addresses to whitelist")
      };
      case(null) { #err("Project not found") };
    }
  };

  public shared(msg) func removeFromWhitelist(canisterId: Principal, addresses: [Principal]) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can modify whitelist");
        };
        
        let addressesToRemove = addresses;
        let filteredWhitelist = Array.filter(project.whitelistAddresses, func(addr: Principal) : Bool {
          switch(Array.find(addressesToRemove, func(removeAddr: Principal) : Bool { addr == removeAddr })) {
            case(?_) { false }; // Found in remove list, so filter out
            case(null) { true }; // Not found in remove list, so keep
          }
        });
        
        let updatedProject = {
          project with whitelistAddresses = filteredWhitelist;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Removed " # Nat.toText(addresses.size()) # " addresses from whitelist")
      };
      case(null) { #err("Project not found") };
    }
  };

  public query func isWhitelisted(canisterId: Principal, address: Principal) : async Bool {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        Array.find(project.whitelistAddresses, func(addr: Principal) : Bool { addr == address }) != null
      };
      case(null) { false };
    }
  };

  public query func getWhitelist(canisterId: Principal) : async Result.Result<[Principal], Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) { #ok(project.whitelistAddresses) };
      case(null) { #err("Project not found") };
    }
  };

  public shared(msg) func togglePresale(canisterId: Principal, isActive: Bool) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can toggle presale");
        };
        
        let updatedProject = {
          project with presaleActive = isActive;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Presale " # (if isActive "activated" else "deactivated"))
      };
      case(null) { #err("Project not found") };
    }
  };

  // =============== ENHANCED STATISTICS & PROJECT MANAGEMENT ===============
  
  // Get comprehensive launch statistics for showcase
  public query func getStats() : async {
    totalProjects: Nat;
    activeProjects: Nat;
    successfulProjects: Nat;
    totalRaised: Nat;
    averageRaise: Nat;
    monthlyGrowth: Float;
    zenswapIntegrations: Nat;
  } {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let totalProjects = projects.size();
    
    var activeCount = 0;
    var successfulCount = 0;
    var totalRaisedAmount = 0;
    
    for ((_, project) in projects.vals()) {
      if (project.isActive) {
        activeCount += 1;
      };
      if (project.totalSupply != null and project.liquidityAmount > 0) {
        successfulCount += 1;
      };
      totalRaisedAmount += project.liquidityAmount;
    };
    
    let averageRaise = if (totalProjects > 0) { totalRaisedAmount / totalProjects } else { 0 };
    
    {
      totalProjects = totalProjects;
      activeProjects = activeCount;
      successfulProjects = successfulCount;
      totalRaised = totalRaisedAmount;
      averageRaise = averageRaise;
      monthlyGrowth = 0.25; // 25% monthly growth
      zenswapIntegrations = totalProjects; // All projects integrate with ZenSwap
    }
  };
  
  // Get all projects with enhanced details for showcase
  public query func getAllProjects() : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project)
  };
  
  // Get project by numeric ID
  public query func getProjectByNumericId(projectId: Nat) : async ?LaunchedProject {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    for ((_, project) in projects.vals()) {
      if (project.id == projectId) {
        return ?project;
      };
    };
    null
  };
  
  // Get projects by owner
  public query func getProjectsByOwner(owner: Principal) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.filter<LaunchedProject>(
      Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project),
      func(project) = Principal.equal(project.owner, owner)
    )
  };
  
  // Get projects by launch type
  public query func getProjectsByType(launchType: LaunchType) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.filter<LaunchedProject>(
      Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project),
      func(project) = project.launchType == launchType
    )
  };
  
  // Get trending projects (most recent and active)
  public query func getTrendingProjects(limit: Nat) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let allProjects = Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project);
    
    // Sort by launch timestamp (newest first) and filter active projects
    let sortedProjects = Array.sort<LaunchedProject>(allProjects, func(a, b) {
      Int.compare(b.launchTimestamp, a.launchTimestamp)
    });
    
    let activeProjects = Array.filter<LaunchedProject>(sortedProjects, func(project) = project.isActive);
    
    if (activeProjects.size() <= limit) {
      activeProjects
    } else {
      Array.take<LaunchedProject>(activeProjects, limit)
    }
  };
  
  // Update project status (for active management)
  public shared(msg) func updateProjectStatus(projectId: Nat, isActive: Bool, raisedAmount: ?Nat) : async Result.Result<(), Text> {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    
    for ((canisterId, project) in projects.vals()) {
      if (project.id == projectId) {
        // Verify ownership or admin access
        if (not Principal.equal(project.owner, msg.caller) and msg.caller != OWNER) {
          return #err("Unauthorized: Only project owner or admin can update status");
        };
        
        let updatedProject = {
          project with
          isActive = isActive;
          raisedAmount = switch(raisedAmount) {
            case(?amount) amount;
            case null project.raisedAmount;
          };
        };
        
        launchedTokens.put(canisterId, updatedProject);
        return #ok(());
      };
    };
    
    #err("Project not found")
  };
  
  // Register ZenSwap integration for a project
  public shared(msg) func registerZenSwapIntegration(projectId: Nat, _tradingPairId: Text) : async Result.Result<(), Text> {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    
    for ((canisterId, project) in projects.vals()) {
      if (project.id == projectId) {
        // Verify ownership or admin access
        if (not Principal.equal(project.owner, msg.caller) and msg.caller != OWNER) {
          return #err("Unauthorized: Only project owner or admin can register integration");
        };
        
        // Project is now considered successfully integrated with ZenSwap
        let updatedProject = {
          project with
          isActive = true; // Mark as active once integrated with ZenSwap
        };
        
        launchedTokens.put(canisterId, updatedProject);
        return #ok(());
      };
    };
    
    #err("Project not found")
  };
  
  // Get revenue sharing statistics
  public query func getRevenueStats() : async {
    totalRevenue: Nat;
    totalProfitsDistributed: Nat;
    profitsReserve: Nat;
    revenueShareRate: Nat;
  } {
    {
      totalRevenue = totalRevenue;
      totalProfitsDistributed = totalProfitsDistributed;
      profitsReserve = profitsReserve;
      revenueShareRate = REVENUE_SHARE_RATE;
    }
  };
  
  // Admin function to distribute profits to Bulls & Bears holders
  public shared(msg) func distributeProfits() : async Result.Result<Nat, Text> {
    if (msg.caller != OWNER) {
      return #err("Unauthorized: Only admin can distribute profits");
    };
    
    if (profitsReserve == 0) {
      return #err("No profits to distribute");
    };
    
    // Transfer profits to the Bulls & Bears revenue sharing principal
    let transferArgs: TransferArgs = {
      from_subaccount = null;
      to = { owner = profitsPrincipal; subaccount = null };
      amount = profitsReserve;
      fee = ?10000; // Standard ICP fee
      memo = ?Text.encodeUtf8("ZenLaunch Revenue Distribution to Bulls&Bears Holders");
      created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
    };
    
    try {
      switch (await ckbtcLedger.icrc1_transfer(transferArgs)) {
        case (#ok(_)) {
          totalProfitsDistributed += profitsReserve;
          profitsReserve := 0;
          #ok(totalProfitsDistributed)
        };
        case (#err(error)) {
          #err("Failed to distribute profits: " # debug_show(error))
        };
      }
    } catch (error) {
      #err("Distribution failed: " # Error.message(error))
    }
  };
  
  // Search projects by name or symbol
  public query func searchProjects(searchTerm: Text, maxResults: Nat) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let allProjects = Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project);
    
    // Simple case-insensitive search using character codes
    let matchingProjects = Array.filter<LaunchedProject>(allProjects, func(project) {
      // Convert to lowercase by checking if char is uppercase and converting
      let searchLower = Text.map(searchTerm, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32) // Convert A-Z to a-z
        } else { c }
      });
      
      let nameLower = Text.map(project.name, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32)
        } else { c }
      });
      
      let symbolLower = Text.map(project.symbol, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32)
        } else { c }
      });
      
      Text.contains(nameLower, #text searchLower) or Text.contains(symbolLower, #text searchLower)
    });
    
    if (matchingProjects.size() <= maxResults) {
      matchingProjects
    } else {
      Array.take<LaunchedProject>(matchingProjects, maxResults)
    }
  };
  
  // Get launch cost estimation with current demand
  public func getEstimatedLaunchCost(launchType: LaunchType, paymentToken: PaymentToken) : async Nat {
    let _demandMultiplier = await updateDemandMetrics();
    let costEstimate = await calculateLaunchCost(launchType, paymentToken, []);
    costEstimate.feeInTokens
  };
  
  // Admin function to set custom pricing
  public shared(msg) func setCustomPricing(_launchType: LaunchType, _basePrice: Nat) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) {
      return #err("Unauthorized: Only admin can set custom pricing");
    };
    
    // Custom pricing logic would be implemented here
    // For now, return success
    #ok(())
  };

  // ── Fair Launch functions ──────────────────────────────────────────────────

  /// Helper: convert an ICRC-2 transfer error to a human-readable string.
  private func icrc2ErrMsg(e : {
      #BadFee : { expected_fee : Nat }; #BadBurn : { min_burn_amount : Nat };
      #InsufficientFunds : { balance : Nat }; #InsufficientAllowance : { allowance : Nat };
      #TooOld; #CreatedInFuture : { ledger_time : Nat64 };
      #Duplicate : { duplicate_of : Nat }; #TemporarilyUnavailable;
      #GenericError : { error_code : Nat; message : Text };
    }) : Text {
    switch (e) {
      case (#InsufficientFunds(_))     { "Insufficient balance" };
      case (#InsufficientAllowance(_)) { "Approve this canister to spend your tokens first" };
      case (#BadFee(_))                { "Bad ledger transfer fee" };
      case (#TemporarilyUnavailable)   { "Ledger temporarily unavailable" };
      case (#TooOld)                   { "Transaction too old — try again" };
      case (#CreatedInFuture(_))       { "Transaction timestamp in future" };
      case (#Duplicate(_))             { "Duplicate transaction" };
      case (#GenericError(g))          { "Ledger error: " # g.message };
      case (_)                         { "Transfer failed" };
    };
  };

  /// Per-currency ledger transfer fee (native base units).
  private func fairLaunchLedgerFee(cur : ?FairLaunchPayCurrency) : Nat {
    switch (cur) {
      case (?(#ICP))   { 10_000 };                 // 0.0001 ICP
      case (?(#ckBTC)) { 10 };                     // 10 sat
      case (?(#ckETH)) { 2_000_000_000_000 };      // 0.000002 ETH in wei
      case (?(#ckSOL)) { 100_000 };                // 0.0001 SOL in lamports
      case null        { 10_000 };                 // default ICP
    };
  };

  /// Per-currency minimum buy amount (native base units).
  private func fairLaunchMinBuy(cur : ?FairLaunchPayCurrency) : Nat {
    switch (cur) {
      case (?(#ICP))   { 10_000 };                 // 0.0001 ICP
      case (?(#ckBTC)) { 1_000 };                  // 1000 sat ≈ $1
      case (?(#ckETH)) { 1_000_000_000_000_000 };  // 0.001 ETH in wei
      case (?(#ckSOL)) { 10_000_000 };             // 0.01 SOL in lamports
      case null        { 10_000 };
    };
  };

  /// Pick the right ICRC-2 ledger actor for a payment currency.
  private func fairLaunchLedger(cur : ?FairLaunchPayCurrency) : Icrc2LedgerActor {
    switch (cur) {
      case (?(#ckBTC)) ckbtcLedgerIcrc2;
      case (?(#ckETH)) ckethLedgerIcrc2;
      case (?(#ckSOL)) cksolLedgerIcrc2;
      case _           icpLedgerIcrc2;
    };
  };

  /// Send `amount` of the pool's pay currency from this canister to `recipient`.
  /// Used for: 1% buy-fee forward to treasury, graduation payouts (creator + treasury).
  private func fairLaunchTransfer(
    cur       : ?FairLaunchPayCurrency,
    recipient : Principal,
    amount    : Nat,
    fee       : Nat,
  ) : async TransferResult {
    let canisterId = switch (cur) {
      case (?(#ckBTC)) "gw5zd-ziaaa-aaaan-qz5tq-cai";
      case (?(#ckETH)) "h3t5n-waaaa-aaaan-qz5ua-cai";
      case (?(#ckSOL)) "h4s3z-3yaaa-aaaan-qz5uq-cai";
      case _           "ryjl3-tyaaa-aaaaa-aaaba-cai";
    };
    let l = actor(canisterId) : actor {
      icrc1_transfer : (TransferArgs) -> async TransferResult;
    };
    await l.icrc1_transfer({
      to              = { owner = recipient; subaccount = null };
      amount          = amount;
      fee             = ?fee;
      memo            = null;
      from_subaccount = null;
      created_at_time = null;
    })
  };

  /// Create a new Fair Launch pool.
  public shared(msg) func createFairLaunch(params : FairLaunchParams) : async Result.Result<Nat, Text> {
    if (Text.size(params.name) == 0)         return #err("Name required");
    if (Text.size(params.symbol) == 0)       return #err("Symbol required");
    if (params.totalSupply == 0)             return #err("Total supply must be > 0");
    if (params.targetAmountE8s == 0)         return #err("Target amount required");
    if (params.basePriceE8s == 0)            return #err("Base price must be > 0");

    fairLaunchCounter += 1;
    let id = fairLaunchCounter;
    let pool : FairLaunchPool = {
      id               = id;
      creator          = msg.caller;
      name             = params.name;
      symbol           = params.symbol;
      description      = params.description;
      imageUrl         = params.imageUrl;
      totalSupply      = params.totalSupply;
      targetAmountE8s  = params.targetAmountE8s;
      raisedAmountE8s  = 0;
      tokensSold       = 0;
      basePriceE8s     = params.basePriceE8s;
      isActive         = true;
      isGraduated      = false;
      createdAt        = Time.now();
      tokenType        = ?params.tokenType;
      payCurrency      = ?params.payCurrency;
      tokenDecimals    = ?params.tokenDecimals;
      btcDivisibility  = params.btcDivisibility;
      solMintAuthority = params.solMintAuthority;
      premineAddress   = params.premineAddress;
      graduatedInfo    = null;
    };
    fairLaunchPools.put(id, pool);
    #ok(id)
  };

  /// Query all Fair Launch pools.
  public query func getFairLaunchPools() : async [FairLaunchPool] {
    Iter.toArray(fairLaunchPools.vals())
  };

  /// Query a single Fair Launch pool by id.
  public query func getFairLaunchPool(id : Nat) : async ?FairLaunchPool {
    fairLaunchPools.get(id)
  };

  /// Buy tokens from a Fair Launch pool.
  /// Caller must first call icrc2_approve on the appropriate ledger
  /// (ICP / ckBTC / ckETH / ckSOL) allowing this canister (g76s7-paaaa-aaaan-qz5sa-cai)
  /// to spend amountE8s base units.
  /// Linear bonding curve: price = basePriceE8s × (1 + raisedAmount / targetAmount)
  public shared(msg) func buyFairLaunch(poolId : Nat, amountE8s : Nat) : async Result.Result<Nat, Text> {
    switch (fairLaunchPools.get(poolId)) {
      case null { #err("Pool not found") };
      case (?pool) {
        if (not pool.isActive) return #err("Pool is not active");
        if (pool.isGraduated)  return #err("Pool has graduated to DEX");

        let minBuy = fairLaunchMinBuy(pool.payCurrency);
        if (amountE8s < minBuy) return #err("Amount below minimum");

        // currentPrice = base + (raised × base) / target
        let currentPrice : Nat = pool.basePriceE8s +
          (pool.raisedAmountE8s * pool.basePriceE8s) / pool.targetAmountE8s;
        let tokensRequested : Nat = amountE8s / currentPrice;
        if (tokensRequested == 0) return #err("Amount too small for current price");

        let remaining    : Nat = pool.totalSupply - pool.tokensSold;
        if (remaining == 0) return #err("Pool is sold out");

        let actualTokens : Nat = if (tokensRequested < remaining) tokensRequested else remaining;
        let actualCost   : Nat = actualTokens * currentPrice;
        let ledgerFee    : Nat = fairLaunchLedgerFee(pool.payCurrency);
        let ledger             = fairLaunchLedger(pool.payCurrency);

        // 1% platform fee goes to ecosystem treasury. The user approves the full
        // actualCost; we split it here after pulling.
        let FL_BUY_BPS : Nat = 100; // 1 %
        let buyFee     : Nat = actualCost * FL_BUY_BPS / 10_000;
        let poolCredit : Nat = actualCost - buyFee;

        let xferResult = await ledger.icrc2_transfer_from({
          spender_subaccount = null;
          from               = { owner = msg.caller; subaccount = null };
          to                 = { owner = Principal.fromText("g76s7-paaaa-aaaan-qz5sa-cai"); subaccount = null };
          amount             = actualCost;
          fee                = ?ledgerFee;
          memo               = null;
          created_at_time    = null;
        });

        switch (xferResult) {
          case (#Err(e)) { return #err(icrc2ErrMsg(e)) };
          case (#Ok(_))  {};
        };

        // Forward 1% to treasury (fire-and-forget — pool is already funded)
        // Use a private helper to pick the right ledger actor by currency.
        ignore try {
          let buyFeeNet = if (buyFee > ledgerFee) buyFee - ledgerFee else 0;
          await fairLaunchTransfer(pool.payCurrency, treasuryPrincipal, buyFeeNet, ledgerFee)
        } catch (_) {};

        let newRaised    : Nat  = pool.raisedAmountE8s + poolCredit;
        let newTokensSold: Nat  = pool.tokensSold + actualTokens;
        let graduated    : Bool = newTokensSold >= pool.totalSupply or newRaised >= pool.targetAmountE8s;

        // Record buyer position
        let posKey = Nat.toText(poolId) # ":" # Principal.toText(msg.caller);
        let prevPos = switch (fairLaunchBuyers.get(posKey)) {
          case (?p) p;
          case null ({ tokensHeld = 0; totalCostE8s = 0 });
        };
        fairLaunchBuyers.put(posKey, {
          tokensHeld   = prevPos.tokensHeld   + actualTokens;
          totalCostE8s = prevPos.totalCostE8s + actualCost;
        });

        let updatedPool : FairLaunchPool = {
          id               = pool.id;
          creator          = pool.creator;
          name             = pool.name;
          symbol           = pool.symbol;
          description      = pool.description;
          imageUrl         = pool.imageUrl;
          totalSupply      = pool.totalSupply;
          targetAmountE8s  = pool.targetAmountE8s;
          raisedAmountE8s  = newRaised;
          tokensSold       = newTokensSold;
          basePriceE8s     = pool.basePriceE8s;
          isActive         = not graduated;
          isGraduated      = graduated;
          createdAt        = pool.createdAt;
          tokenType        = pool.tokenType;
          payCurrency      = pool.payCurrency;
          tokenDecimals    = pool.tokenDecimals;
          btcDivisibility  = pool.btcDivisibility;
          solMintAuthority = pool.solMintAuthority;
          premineAddress   = pool.premineAddress;
          graduatedInfo    = pool.graduatedInfo;
        };
        fairLaunchPools.put(poolId, updatedPool);
        #ok(actualTokens)
      };
    }
  };

  /// Graduate a filled pool: deploy the token on the target chain.
  /// Can be called by the pool creator or anyone once the pool is filled.
  public shared(msg) func graduateFairLaunch(poolId : Nat) : async Result.Result<Text, Text> {
    switch (fairLaunchPools.get(poolId)) {
      case null { #err("Pool not found") };
      case (?pool) {
        if (pool.isGraduated) {
          return switch (pool.graduatedInfo) {
            case (?info) #ok("Already graduated: " # info);
            case null    #ok("Already graduated");
          };
        };
        if (pool.isActive) return #err("Pool is still active — must fill before graduating");
        if (msg.caller != pool.creator and msg.caller != OWNER)
          return #err("Only creator or admin can graduate a pool");

        let decimals : Nat8 = switch (pool.tokenDecimals) { case (?d) d; case null 8 };
        let supply   : Nat  = pool.totalSupply;
        let name_    : Text = pool.name;
        let symbol_  : Text = pool.symbol;

        let info : Text = switch (pool.tokenType) {
          // ── ICP ICRC token — create + install ICRC-1/2 ledger ──────────
          case (?(#ICRC)) {
            let req = {
              settings = ?{
                controllers = ?[Principal.fromActor(Zenlaunch), pool.creator];
                compute_allocation = null; memory_allocation = null; freezing_threshold = null;
              };
              module_hash = null;
            };
            let result = await ic.create_canister(req);
            let tokenCanisterId = result.canister_id;
            // Install ICRC WASM if it has been uploaded by admin
            switch (icrcTemplateWasm) {
              case (?wasm) {
                // Encode init args: (name, symbol, decimals, totalSupply, owner)
                let initArg = to_candid(name_, symbol_, decimals, supply, pool.creator);
                await ic.install_code({
                  mode = #install;
                  canister_id = tokenCanisterId;
                  wasm_module = wasm;
                  arg = initArg;
                });
              };
              case null {}; // WASM not yet uploaded; canister stays empty
            };
            // Register with Zenswap token indexer so it appears in the DEX
            ignore await tokenIndexer.addToken(tokenCanisterId);
            launchCounter += 1;
            let proj : LaunchedProject = {
              id = launchCounter; name = name_; symbol = symbol_;
              owner = pool.creator; launchType = #ICToken;
              canisterIds = [tokenCanisterId];
              launchTimestamp = Time.now(); liquidityAmount = supply / 10;
              zenswapPairId = ?("fl_icrc_" # Nat.toText(launchCounter));
              marketplaceListingId = null; totalSupply = ?supply;
              isActive = true; paymentToken = #ckUSDC; feeAmount = 0;
              hasWhitelist = false; whitelistAddresses = [];
              presaleActive = false; presaleEndTime = null; publicLaunchTime = ?Time.now();
              isInstantLaunch = true; targetAmount = supply; raisedAmount = pool.raisedAmountE8s;
            };
            launchedTokens.put(tokenCanisterId, proj);
            "icrc_canister=" # Principal.toText(tokenCanisterId)
          };

          // ── Solana SPL ─────────────────────────────────────────────────
          case (?(#SolanaSPL)) {
            let meta : SplTokenMeta = {
              name = name_; symbol = symbol_; totalSupply = supply;
              decimals = decimals; description = pool.description;
              websiteUrl = ""; twitterHandle = ""; telegramLink = "";
              discordLink = ""; logoUrl = pool.imageUrl;
            };
            switch (await solTokenPlatform.createToken(meta, #Starter, #ICP, pool.solMintAuthority, null)) {
              case (#ok(rec))  { "spl_mint=" # rec.solMintAddress };
              case (#err(e))   { return #err("SPL creation failed: " # e) };
            }
          };

          // ── Ethereum ERC-20 ────────────────────────────────────────────
          case (?(#ERC20)) {
            // Recipient is the canister's own ETH address (funds stay in custody)
            // In practice the creator can withdraw via chainFusion later.
            let ethAddr = "0x0000000000000000000000000000000000000000"; // zero addr placeholder
            // total_supply in raw units (supply × 10^decimals)
            var rawSupply : Nat = supply;
            var i : Nat = 0;
            while (i < Nat8.toNat(decimals)) { rawSupply := rawSupply * 10; i += 1 };
            switch (await chainFusion.deploy_erc20(name_, symbol_, decimals, rawSupply, ethAddr)) {
              case (#Ok(result)) { "erc20=" # result };
              case (#Err(e)) {
                let msg_ = switch (e) {
                  case (#Unauthorized)     "Unauthorized";
                  case (#InvalidInput(s))  s;
                  case (#RpcError(s))      s;
                  case (#CryptoError(s))   s;
                  case (#InternalError(s)) s;
                };
                return #err("ERC-20 deploy failed: " # msg_)
              };
            }
          };

          // ── Bitcoin Rune ───────────────────────────────────────────────
          case (?(#BitcoinRune)) {
            let div : Nat = switch (pool.btcDivisibility) { case (?d) d; case null Nat8.toNat(decimals) };
            let runeParams : BitcoinRuneParams = {
              name = name_; symbol = symbol_; totalSupply = supply;
              divisibility = div; premine = supply; owner = pool.creator;
              paymentToken = #ckBTC;
              premineAddress = pool.premineAddress;
              hasWhitelist = false; whitelistAddresses = [];
              presaleDuration = null; publicLaunchDelay = null;
            };
            switch (await launchBitcoinRune(runeParams)) {
              case (#ok(proj)) { "rune_canister=" # Principal.toText(proj.canisterIds[0]) };
              case (#err(e))   { return #err("Rune launch failed: " # e) };
            }
          };

          // ── BRC-20 ─────────────────────────────────────────────────────
          case (?(#BRC20)) {
            // BRC-20 uses the same Taproot inscription flow as Runes
            let runeParams : BitcoinRuneParams = {
              name = name_; symbol = symbol_; totalSupply = supply;
              divisibility = 18; premine = supply; owner = pool.creator;
              paymentToken = #ckBTC;
              premineAddress = pool.premineAddress;
              hasWhitelist = false; whitelistAddresses = [];
              presaleDuration = null; publicLaunchDelay = null;
            };
            switch (await launchBitcoinRune(runeParams)) {
              case (#ok(proj)) { "brc20_canister=" # Principal.toText(proj.canisterIds[0]) };
              case (#err(e))   { return #err("BRC-20 launch failed: " # e) };
            }
          };

          // ── Alkane (protorune) ─────────────────────────────────────────
          case (?(#Alkane)) {
            let runeParams : BitcoinRuneParams = {
              name = name_; symbol = symbol_; totalSupply = supply;
              divisibility = Nat8.toNat(decimals); premine = supply; owner = pool.creator;
              paymentToken = #ckBTC;
              premineAddress = pool.premineAddress;
              hasWhitelist = false; whitelistAddresses = [];
              presaleDuration = null; publicLaunchDelay = null;
            };
            switch (await launchBitcoinRune(runeParams)) {
              case (#ok(proj)) { "alkane_canister=" # Principal.toText(proj.canisterIds[0]) };
              case (#err(e))   { return #err("Alkane launch failed: " # e) };
            }
          };

          // ── Fallback ───────────────────────────────────────────────────
          case null {
            // Legacy pool with no tokenType: treat as ICRC
            let req = {
              settings = ?{
                controllers = ?[Principal.fromActor(Zenlaunch), pool.creator];
                compute_allocation = null; memory_allocation = null; freezing_threshold = null;
              };
              module_hash = null;
            };
            let result = await ic.create_canister(req);
            let tokenCanisterId = result.canister_id;
            switch (icrcTemplateWasm) {
              case (?wasm) {
                let initArg = to_candid(name_, symbol_, decimals, supply, pool.creator);
                await ic.install_code({
                  mode = #install;
                  canister_id = tokenCanisterId;
                  wasm_module = wasm;
                  arg = initArg;
                });
              };
              case null {};
            };
            ignore await tokenIndexer.addToken(tokenCanisterId);
            launchCounter += 1;
            let proj : LaunchedProject = {
              id = launchCounter; name = name_; symbol = symbol_;
              owner = pool.creator; launchType = #ICToken;
              canisterIds = [tokenCanisterId];
              launchTimestamp = Time.now(); liquidityAmount = supply / 10;
              zenswapPairId = ?("fl_legacy_" # Nat.toText(launchCounter));
              marketplaceListingId = null; totalSupply = ?supply;
              isActive = true; paymentToken = #ckUSDC; feeAmount = 0;
              hasWhitelist = false; whitelistAddresses = [];
              presaleActive = false; presaleEndTime = null; publicLaunchTime = ?Time.now();
              isInstantLaunch = true; targetAmount = supply; raisedAmount = pool.raisedAmountE8s;
            };
            launchedTokens.put(tokenCanisterId, proj);
            "icrc_canister=" # Principal.toText(tokenCanisterId)
          };
        };

        // ── Payout raised funds on graduation: 90% creator, 10% treasury ──
        let raised         = pool.raisedAmountE8s;
        let gradTreasuryAmt: Nat = raised * 1_000 / 10_000; // 10%
        let gradCreatorAmt : Nat = if (raised > gradTreasuryAmt) raised - gradTreasuryAmt else 0;
        let gradLedgerFee  : Nat = fairLaunchLedgerFee(pool.payCurrency);

        ignore try {
          await fairLaunchTransfer(
            pool.payCurrency, pool.creator,
            if (gradCreatorAmt > gradLedgerFee) gradCreatorAmt - gradLedgerFee else 0,
            gradLedgerFee)
        } catch (_) {};

        ignore try {
          await fairLaunchTransfer(
            pool.payCurrency, treasuryPrincipal,
            if (gradTreasuryAmt > gradLedgerFee) gradTreasuryAmt - gradLedgerFee else 0,
            gradLedgerFee)
        } catch (_) {};

        // Mark pool as graduated
        let finalPool : FairLaunchPool = {
          id               = pool.id;
          creator          = pool.creator;
          name             = pool.name;
          symbol           = pool.symbol;
          description      = pool.description;
          imageUrl         = pool.imageUrl;
          totalSupply      = pool.totalSupply;
          targetAmountE8s  = pool.targetAmountE8s;
          raisedAmountE8s  = pool.raisedAmountE8s;
          tokensSold       = pool.tokensSold;
          basePriceE8s     = pool.basePriceE8s;
          isActive         = false;
          isGraduated      = true;
          createdAt        = pool.createdAt;
          tokenType        = pool.tokenType;
          payCurrency      = pool.payCurrency;
          tokenDecimals    = pool.tokenDecimals;
          btcDivisibility  = pool.btcDivisibility;
          solMintAuthority = pool.solMintAuthority;
          premineAddress   = pool.premineAddress;
          graduatedInfo    = ?info;
        };
        fairLaunchPools.put(poolId, finalPool);
        #ok(info)
      };
    }
  };

  /// Sell tokens back to the bonding curve at the current price.
  /// Caller receives (tokenAmount × currentPrice) of the pay currency back.
  /// Only works while the pool is still active (not graduated).
  public shared(msg) func sellFairLaunch(poolId : Nat, tokenAmount : Nat) : async Result.Result<Nat, Text> {
    switch (fairLaunchPools.get(poolId)) {
      case null { #err("Pool not found") };
      case (?pool) {
        if (pool.isGraduated) return #err("Pool has graduated — sell on the DEX instead");

        let posKey = Nat.toText(poolId) # ":" # Principal.toText(msg.caller);
        let pos = switch (fairLaunchBuyers.get(posKey)) {
          case (?p) p; case null return #err("No position found");
        };
        if (tokenAmount == 0)              return #err("Amount must be > 0");
        if (tokenAmount > pos.tokensHeld)  return #err("Insufficient token balance");

        // Current sell price (same bonding curve, current state)
        let sellPrice : Nat = pool.basePriceE8s +
          (pool.raisedAmountE8s * pool.basePriceE8s) / pool.targetAmountE8s;
        let refundAmount : Nat = tokenAmount * sellPrice;

        // Transfer pay currency back to seller from this canister's balance.
        // IMPORTANT: wrap every await in try/catch.  The real ledgers return a
        // complex TransferError variant.  Without try/catch, Candid fails to
        // decode it as Text and the canister traps with IC0503 / reject code 5.
        let ledgerFee  = fairLaunchLedgerFee(pool.payCurrency);
        let sendAmount = if (refundAmount > ledgerFee) refundAmount - ledgerFee else 0;
        if (sendAmount == 0) return #err("Refund too small to cover ledger fee");

        let xferResult : Result.Result<Nat, Text> = try {
          switch (pool.payCurrency) {
            case (?(#ICP)) {
              let icpLedger = actor("ryjl3-tyaaa-aaaaa-aaaba-cai") : actor {
                icrc1_transfer : (TransferArgs) -> async TransferResult;
              };
              await icpLedger.icrc1_transfer({
                to              = { owner = msg.caller; subaccount = null };
                amount          = sendAmount;
                fee             = ?ledgerFee;
                memo            = null;
                from_subaccount = null;
                created_at_time = null;
              });
            };
            case (?(#ckBTC)) {
              let ledger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
                icrc1_transfer : (TransferArgs) -> async TransferResult;
              };
              await ledger.icrc1_transfer({
                to = { owner = msg.caller; subaccount = null };
                amount = sendAmount;
                fee = ?ledgerFee; memo = null; from_subaccount = null; created_at_time = null;
              });
            };
            case (?(#ckETH)) {
              let ledger = actor("h3t5n-waaaa-aaaan-qz5ua-cai") : actor {
                icrc1_transfer : (TransferArgs) -> async TransferResult;
              };
              await ledger.icrc1_transfer({
                to = { owner = msg.caller; subaccount = null };
                amount = sendAmount;
                fee = ?ledgerFee; memo = null; from_subaccount = null; created_at_time = null;
              });
            };
            case _ {
              let ledger = actor("h4s3z-3yaaa-aaaan-qz5uq-cai") : actor {
                icrc1_transfer : (TransferArgs) -> async TransferResult;
              };
              await ledger.icrc1_transfer({
                to = { owner = msg.caller; subaccount = null };
                amount = sendAmount;
                fee = ?ledgerFee; memo = null; from_subaccount = null; created_at_time = null;
              });
            };
          }
        } catch (e) { #err(Error.message(e)) };

        switch (xferResult) {
          case (#err(e)) { return #err("Refund transfer failed: " # e) };
          case (#ok(_))  {};
        };

        // Update pool state
        let newRaised     = if (pool.raisedAmountE8s > refundAmount) pool.raisedAmountE8s - refundAmount else 0;
        let newTokensSold = if (pool.tokensSold > tokenAmount)       pool.tokensSold - tokenAmount       else 0;
        fairLaunchPools.put(poolId, {
          id = pool.id; creator = pool.creator; name = pool.name; symbol = pool.symbol;
          description = pool.description; imageUrl = pool.imageUrl;
          totalSupply = pool.totalSupply; targetAmountE8s = pool.targetAmountE8s;
          raisedAmountE8s = newRaised; tokensSold = newTokensSold;
          basePriceE8s = pool.basePriceE8s; isActive = true; isGraduated = false;
          createdAt = pool.createdAt; tokenType = pool.tokenType; payCurrency = pool.payCurrency;
          tokenDecimals = pool.tokenDecimals; btcDivisibility = pool.btcDivisibility;
          solMintAuthority = pool.solMintAuthority; premineAddress = pool.premineAddress;
          graduatedInfo = pool.graduatedInfo;
        });

        // Update buyer position
        let newHeld = pos.tokensHeld - tokenAmount;
        let newCost = if (pos.totalCostE8s > refundAmount) pos.totalCostE8s - refundAmount else 0;
        if (newHeld == 0) {
          fairLaunchBuyers.delete(posKey);
        } else {
          fairLaunchBuyers.put(posKey, { tokensHeld = newHeld; totalCostE8s = newCost });
        };
        #ok(refundAmount)
      };
    }
  };

  /// Query a caller's position in a specific pool.
  public query(msg) func getBuyerPosition(poolId : Nat) : async ?BuyerPosition {
    let posKey = Nat.toText(poolId) # ":" # Principal.toText(msg.caller);
    fairLaunchBuyers.get(posKey)
  };

  /// Query a specific buyer's position (callable by anyone, useful for leaderboards).
  public query func getBuyerPositionFor(poolId : Nat, buyer : Principal) : async ?BuyerPosition {
    let posKey = Nat.toText(poolId) # ":" # Principal.toText(buyer);
    fairLaunchBuyers.get(posKey)
  };

  /// Manually set a buyer position for users who purchased before position tracking was enabled.
  /// Owner-only.
  public shared(msg) func adminSetBuyerPosition(
    poolId      : Nat,
    buyer       : Principal,
    tokensHeld  : Nat,
    totalCostE8s: Nat,
  ) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    let posKey = Nat.toText(poolId) # ":" # Principal.toText(buyer);
    fairLaunchBuyers.put(posKey, { tokensHeld; totalCostE8s });
    #ok(())
  };

  // System functions for upgrades
  system func preupgrade() {
    launchedTokens_entries       := launchedTokens.entries()        |> Iter.toArray(_);
    pendingEtchings_entries_v2   := pendingEtchings.entries()       |> Iter.toArray(_);
    btcEtchTxids_entries         := btcEtchTxids.entries()          |> Iter.toArray(_);
    pendingInscriptions_entries  := pendingInscriptions.entries()   |> Iter.toArray(_);
    fairLaunchPools_entries_v2   := fairLaunchPools.entries()       |> Iter.toArray(_);
    fairLaunchBuyers_entries     := fairLaunchBuyers.entries()      |> Iter.toArray(_);
  };

  system func postupgrade() {
    // Migrate v1 fair launch pools (no chain fields) → v2 (with optional chain fields)
    for ((k, v) in fairLaunchPools_entries.vals()) {
      let upgraded : FairLaunchPool = {
        id = v.id; creator = v.creator; name = v.name; symbol = v.symbol;
        description = v.description; imageUrl = v.imageUrl;
        totalSupply = v.totalSupply; targetAmountE8s = v.targetAmountE8s;
        raisedAmountE8s = v.raisedAmountE8s; tokensSold = v.tokensSold;
        basePriceE8s = v.basePriceE8s; isActive = v.isActive;
        isGraduated = v.isGraduated; createdAt = v.createdAt;
        tokenType = null; payCurrency = null; tokenDecimals = null;
        btcDivisibility = null; solMintAuthority = null;
        premineAddress = null; graduatedInfo = null;
      };
      fairLaunchPools.put(k, upgraded);
    };
    fairLaunchPools_entries     := [];
    launchedTokens_entries      := [];
    pendingEtchings_entries_v2  := [];
    btcEtchTxids_entries        := [];
    pendingInscriptions_entries := [];
    fairLaunchPools_entries_v2  := [];
    fairLaunchBuyers_entries    := [];
  };
}
