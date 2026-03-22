// NEXUS Chain-Key Manager — Real Cross-Chain Integration
// Uses IC Management Canister APIs for threshold ECDSA (Bitcoin/EVM)
// and threshold Schnorr (Bitcoin Taproot / Solana Ed25519)
// NO bridges — the canister IS the multi-chain wallet via chain-key cryptography

import Principal "mo:base/Principal";
import Blob "mo:base/Blob";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Nat64 "mo:base/Nat64";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Option "mo:base/Option";
import Cycles "mo:base/ExperimentalCycles";
import Error "mo:base/Error";

persistent actor NexusChainKeyManager {

  // =====================================================================
  //  MANAGEMENT CANISTER INTERFACE (IC System API)
  // =====================================================================

  // HTTP outcall types
  public type HttpMethod  = { #get; #post; #head };
  public type HttpHeader  = { name : Text; value : Text };
  public type TransformFn = shared query TransformArgs -> async HttpResponse;
  public type TransformArgs   = { response : HttpResponse; context : Blob };
  public type TransformContext = { function : TransformFn; context : Blob };

  public type HttpRequestArgs = {
    url : Text;
    max_response_bytes : ?Nat64;
    headers : [HttpHeader];
    body : ?[Nat8];
    method : HttpMethod;
    transform : ?TransformContext;
  };
  public type HttpResponse = {
    status : Nat;
    headers : [HttpHeader];
    body : [Nat8];
  };

  // Chain-key ECDSA types (Bitcoin legacy / EVM chains)
  public type EcdsaCurve = { #secp256k1 };
  public type EcdsaKeyId = { curve : EcdsaCurve; name : Text };

  public type EcdsaPublicKeyArgs = {
    canister_id : ?Principal;
    derivation_path : [Blob];
    key_id : EcdsaKeyId;
  };
  public type EcdsaPublicKeyResult = { public_key : Blob; chain_code : Blob };

  public type SignWithEcdsaArgs = {
    message_hash : Blob;       // must be exactly 32 bytes (SHA-256)
    derivation_path : [Blob];
    key_id : EcdsaKeyId;
  };
  public type SignWithEcdsaResult = { signature : Blob };

  // Chain-key Schnorr types (Bitcoin Taproot / Solana Ed25519)
  public type SchnorrAlgorithm = { #bip340secp256k1; #ed25519 };
  public type SchnorrKeyId = { algorithm : SchnorrAlgorithm; name : Text };

  public type SchnorrPublicKeyArgs = {
    canister_id : ?Principal;
    derivation_path : [Blob];
    key_id : SchnorrKeyId;
  };
  public type SchnorrPublicKeyResult = { public_key : Blob; chain_code : Blob };

  public type SignWithSchnorrArgs = {
    message : Blob;
    derivation_path : [Blob];
    key_id : SchnorrKeyId;
    aux : ?Blob;
  };
  public type SignWithSchnorrResult = { signature : Blob };

  // Bitcoin Integration API types
  public type BitcoinNetwork = { #mainnet; #testnet; #regtest };
  public type Utxo = { outpoint : { txid : Blob; vout : Nat32 }; value : Nat64; height : Nat32 };
  public type GetUtxosResponse = { utxos : [Utxo]; tip_block_hash : Blob; tip_height : Nat32; next_page : ?Blob };

  // The IC Management Canister — aaaaa-aa
  transient let ic : actor {
    // ECDSA (secp256k1) — Bitcoin P2PKH/P2WPKH, Ethereum, BSC, Polygon, etc.
    ecdsa_public_key   : EcdsaPublicKeyArgs   -> async EcdsaPublicKeyResult;
    sign_with_ecdsa    : SignWithEcdsaArgs     -> async SignWithEcdsaResult;

    // Schnorr — Bitcoin Taproot (bip340secp256k1) and Solana (ed25519)
    schnorr_public_key : SchnorrPublicKeyArgs  -> async SchnorrPublicKeyResult;
    sign_with_schnorr  : SignWithSchnorrArgs   -> async SignWithSchnorrResult;

    // Native Bitcoin integration
    bitcoin_get_balance               : { address : Text; network : BitcoinNetwork; min_confirmations : ?Nat32 } -> async Nat64;
    bitcoin_get_utxos                 : { address : Text; network : BitcoinNetwork; filter : ?{ #min_confirmations : Nat32; #page : Blob } } -> async GetUtxosResponse;
    bitcoin_send_transaction          : { transaction : Blob; network : BitcoinNetwork } -> async ();
    bitcoin_get_current_fee_percentiles : { network : BitcoinNetwork } -> async [Nat64];

    // HTTPS outcalls (for EVM JSON-RPC, Solana RPC, price feeds)
    http_request : HttpRequestArgs -> async HttpResponse;
  } = actor("aaaaa-aa");

  // =====================================================================
  //  CONFIGURATION
  // =====================================================================

  // Key names — use "dfx_test_key" for local, "test_key_1" for IC testnet, "key_1" for IC mainnet
  stable var ecdsaKeyName : Text = "key_1";
  stable var schnorrKeyName : Text = "key_1";
  stable var btcNetwork : BitcoinNetwork = #mainnet;

  // EVM RPC endpoints (use public or your own)
  stable var ethRpcUrl : Text = "https://ethereum-rpc.publicnode.com";
  stable var bscRpcUrl : Text = "https://bsc-rpc.publicnode.com";
  stable var polygonRpcUrl : Text = "https://polygon-bor-rpc.publicnode.com";
  stable var baseRpcUrl : Text = "https://base-rpc.publicnode.com";
  stable var arbitrumRpcUrl : Text = "https://arbitrum-one-rpc.publicnode.com";

  // Solana RPC
  stable var solanaRpcUrl : Text = "https://api.mainnet-beta.solana.com";

  // Authorization
  transient let OWNER : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  // crosschain_indexer_canister is authorized to request Solana/EVM signatures for bridge operations
  transient let CROSSCHAIN_INDEXER : Principal = Principal.fromText("hsqwr-aiaaa-aaaan-qz5vq-cai");

  // Cycles costs (conservative estimates)
  transient let ECDSA_SIGN_CYCLES   : Nat = 26_000_000_000;  // ~26B for ECDSA sign
  transient let ECDSA_PUBKEY_CYCLES  : Nat = 10_000_000_000;  // ~10B for public key
  transient let SCHNORR_SIGN_CYCLES  : Nat = 26_000_000_000;  // ~26B for Schnorr sign
  transient let SCHNORR_PUBKEY_CYCLES: Nat = 10_000_000_000;  // ~10B for public key
  transient let BTC_BALANCE_CYCLES   : Nat = 100_000_000;     // ~100M for balance
  transient let BTC_UTXO_CYCLES      : Nat = 10_000_000_000;  // ~10B for UTXOs
  transient let BTC_SEND_CYCLES      : Nat = 5_000_000_000;   // ~5B for send
  transient let BTC_FEE_CYCLES       : Nat = 100_000_000;     // ~100M for fee percentiles
  transient let HTTP_CYCLES          : Nat = 231_000_000_000;  // ~231B for HTTP outcall

  // =====================================================================
  //  CHAIN DERIVATION PATHS
  // =====================================================================

  // Each chain gets a unique derivation path so different keys are generated
  func chainPath(chain : Text) : [Blob] {
    [Text.encodeUtf8("nexus"), Text.encodeUtf8(chain)]
  };

  // =====================================================================
  //  1. BITCOIN — ECDSA (Legacy/SegWit) + Schnorr (Taproot)
  // =====================================================================

  /// Get this canister's Bitcoin ECDSA public key (for P2PKH / P2WPKH addresses)
  public func getBitcoinEcdsaPublicKey() : async Result.Result<Blob, Text> {
    try {
      Cycles.add(ECDSA_PUBKEY_CYCLES);
      let res = await ic.ecdsa_public_key({
        canister_id = null; // this canister
        derivation_path = chainPath("bitcoin");
        key_id = { curve = #secp256k1; name = ecdsaKeyName };
      });
      #ok(res.public_key)
    } catch (e) {
      #err("ECDSA public key failed: " # Error.message(e))
    }
  };

  /// Get this canister's Bitcoin Schnorr public key (for P2TR Taproot addresses)
  public func getBitcoinSchnorrPublicKey() : async Result.Result<Blob, Text> {
    try {
      Cycles.add(SCHNORR_PUBKEY_CYCLES);
      let res = await ic.schnorr_public_key({
        canister_id = null;
        derivation_path = chainPath("bitcoin_taproot");
        key_id = { algorithm = #bip340secp256k1; name = schnorrKeyName };
      });
      #ok(res.public_key) // 32-byte x-only pubkey for Taproot
    } catch (e) {
      #err("Schnorr public key failed: " # Error.message(e))
    }
  };

  /// Sign a 32-byte hash with Bitcoin ECDSA (for legacy/SegWit transactions)
  public shared(msg) func signBitcoinEcdsa(messageHash : Blob) : async Result.Result<Blob, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager) and msg.caller != CROSSCHAIN_INDEXER)
      return #err("Unauthorized");
    if (messageHash.size() != 32) return #err("Message hash must be exactly 32 bytes");
    try {
      Cycles.add(ECDSA_SIGN_CYCLES);
      let res = await ic.sign_with_ecdsa({
        message_hash = messageHash;
        derivation_path = chainPath("bitcoin");
        key_id = { curve = #secp256k1; name = ecdsaKeyName };
      });
      #ok(res.signature) // DER-encoded ECDSA signature
    } catch (e) {
      #err("ECDSA signing failed: " # Error.message(e))
    }
  };

  /// Sign a message with Bitcoin Schnorr/BIP-340 (for Taproot transactions)
  public shared(msg) func signBitcoinSchnorr(message : Blob) : async Result.Result<Blob, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager) and msg.caller != CROSSCHAIN_INDEXER)
      return #err("Unauthorized");
    try {
      Cycles.add(SCHNORR_SIGN_CYCLES);
      let res = await ic.sign_with_schnorr({
        message = message;
        derivation_path = chainPath("bitcoin_taproot");
        key_id = { algorithm = #bip340secp256k1; name = schnorrKeyName };
        aux = null;
      });
      #ok(res.signature) // 64-byte Schnorr signature
    } catch (e) {
      #err("Schnorr signing failed: " # Error.message(e))
    }
  };

  /// Get Bitcoin balance via IC's native Bitcoin integration
  public func getBitcoinBalance(address : Text) : async Result.Result<Nat64, Text> {
    try {
      Cycles.add(BTC_BALANCE_CYCLES);
      let satoshis = await ic.bitcoin_get_balance({
        address = address;
        network = btcNetwork;
        min_confirmations = ?1;
      });
      #ok(satoshis)
    } catch (e) {
      #err("Bitcoin balance query failed: " # Error.message(e))
    }
  };

  /// Get Bitcoin UTXOs for transaction construction
  public func getBitcoinUtxos(address : Text) : async Result.Result<GetUtxosResponse, Text> {
    try {
      Cycles.add(BTC_UTXO_CYCLES);
      let res = await ic.bitcoin_get_utxos({
        address = address;
        network = btcNetwork;
        filter = ?#min_confirmations(1);
      });
      #ok(res)
    } catch (e) {
      #err("Bitcoin UTXO query failed: " # Error.message(e))
    }
  };

  /// Broadcast a signed Bitcoin transaction
  public shared(msg) func sendBitcoinTransaction(signedTx : Blob) : async Result.Result<(), Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager))
      return #err("Unauthorized");
    try {
      Cycles.add(BTC_SEND_CYCLES);
      await ic.bitcoin_send_transaction({
        transaction = signedTx;
        network = btcNetwork;
      });
      #ok()
    } catch (e) {
      #err("Bitcoin send failed: " # Error.message(e))
    }
  };

  /// Get current Bitcoin fee percentiles (for fee estimation)
  public func getBitcoinFeePercentiles() : async Result.Result<[Nat64], Text> {
    try {
      Cycles.add(BTC_FEE_CYCLES);
      let fees = await ic.bitcoin_get_current_fee_percentiles({ network = btcNetwork });
      #ok(fees)
    } catch (e) {
      #err("Bitcoin fee query failed: " # Error.message(e))
    }
  };

  // =====================================================================
  //  2. ETHEREUM & EVM CHAINS — ECDSA + HTTP Outcalls
  // =====================================================================

  /// Get this canister's EVM public key (same key works for ETH, BSC, Polygon, etc.)
  public func getEvmPublicKey() : async Result.Result<Blob, Text> {
    try {
      Cycles.add(ECDSA_PUBKEY_CYCLES);
      let res = await ic.ecdsa_public_key({
        canister_id = null;
        derivation_path = chainPath("ethereum");
        key_id = { curve = #secp256k1; name = ecdsaKeyName };
      });
      #ok(res.public_key) // SEC1 compressed public key (33 bytes)
    } catch (e) {
      #err("EVM public key failed: " # Error.message(e))
    }
  };

  /// Sign a 32-byte EVM transaction hash (keccak256 of RLP-encoded tx)
  public shared(msg) func signEvmTransaction(txHash : Blob) : async Result.Result<Blob, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager))
      return #err("Unauthorized");
    if (txHash.size() != 32) return #err("Transaction hash must be exactly 32 bytes");
    try {
      Cycles.add(ECDSA_SIGN_CYCLES);
      let res = await ic.sign_with_ecdsa({
        message_hash = txHash;
        derivation_path = chainPath("ethereum");
        key_id = { curve = #secp256k1; name = ecdsaKeyName };
      });
      #ok(res.signature)
    } catch (e) {
      #err("EVM signing failed: " # Error.message(e))
    }
  };

  /// Query ETH balance via JSON-RPC eth_getBalance
  public func getEvmBalance(chain : Text, address : Text) : async Result.Result<Text, Text> {
    let rpcUrl = getEvmRpcUrl(chain);
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"method\":\"eth_getBalance\",\"params\":[\"" # address # "\",\"latest\"],\"id\":1}";
    await jsonRpcCall(rpcUrl, jsonBody)
  };

  /// Call any EVM JSON-RPC method
  public func evmJsonRpc(chain : Text, method : Text, params : Text) : async Result.Result<Text, Text> {
    let rpcUrl = getEvmRpcUrl(chain);
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"method\":\"" # method # "\",\"params\":[" # params # "],\"id\":1}";
    await jsonRpcCall(rpcUrl, jsonBody)
  };

  /// Send raw signed EVM transaction via eth_sendRawTransaction
  public shared(msg) func sendEvmTransaction(chain : Text, signedTxHex : Text) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager))
      return #err("Unauthorized");
    let rpcUrl = getEvmRpcUrl(chain);
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"method\":\"eth_sendRawTransaction\",\"params\":[\"0x" # signedTxHex # "\"],\"id\":1}";
    await jsonRpcCall(rpcUrl, jsonBody)
  };

  /// Get EVM chain gas price
  public func getEvmGasPrice(chain : Text) : async Result.Result<Text, Text> {
    let rpcUrl = getEvmRpcUrl(chain);
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"method\":\"eth_gasPrice\",\"params\":[],\"id\":1}";
    await jsonRpcCall(rpcUrl, jsonBody)
  };

  /// Get EVM transaction count (nonce)
  public func getEvmNonce(chain : Text, address : Text) : async Result.Result<Text, Text> {
    let rpcUrl = getEvmRpcUrl(chain);
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"method\":\"eth_getTransactionCount\",\"params\":[\"" # address # "\",\"latest\"],\"id\":1}";
    await jsonRpcCall(rpcUrl, jsonBody)
  };

  // =====================================================================
  //  3. SOLANA — Ed25519 via Schnorr + HTTP Outcalls
  // =====================================================================

  /// Get this canister's Solana public key (Ed25519 — the pubkey IS the address)
  public func getSolanaPublicKey() : async Result.Result<Blob, Text> {
    try {
      Cycles.add(SCHNORR_PUBKEY_CYCLES);
      let res = await ic.schnorr_public_key({
        canister_id = null;
        derivation_path = chainPath("solana");
        key_id = { algorithm = #ed25519; name = schnorrKeyName };
      });
      #ok(res.public_key) // 32-byte Ed25519 public key = Solana address
    } catch (e) {
      #err("Solana public key failed: " # Error.message(e))
    }
  };

  /// Sign a Solana transaction message with Ed25519
  public shared(msg) func signSolanaTransaction(message : Blob) : async Result.Result<Blob, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager) and msg.caller != CROSSCHAIN_INDEXER)
      return #err("Unauthorized");
    try {
      Cycles.add(SCHNORR_SIGN_CYCLES);
      let res = await ic.sign_with_schnorr({
        message = message;
        derivation_path = chainPath("solana");
        key_id = { algorithm = #ed25519; name = schnorrKeyName };
        aux = null;
      });
      #ok(res.signature) // 64-byte Ed25519 signature
    } catch (e) {
      #err("Solana signing failed: " # Error.message(e))
    }
  };

  /// Get Solana account balance via RPC
  public func getSolanaBalance(pubkeyBase58 : Text) : async Result.Result<Text, Text> {
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getBalance\",\"params\":[\"" # pubkeyBase58 # "\"]}";
    await jsonRpcCall(solanaRpcUrl, jsonBody)
  };

  /// Get Solana account info (for SPL token balances, etc.)
  public func getSolanaAccountInfo(pubkeyBase58 : Text) : async Result.Result<Text, Text> {
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getAccountInfo\",\"params\":[\"" # pubkeyBase58 # "\",{\"encoding\":\"base64\"}]}";
    await jsonRpcCall(solanaRpcUrl, jsonBody)
  };

  /// Get recent Solana blockhash (needed for transaction construction)
  public func getSolanaRecentBlockhash() : async Result.Result<Text, Text> {
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getLatestBlockhash\",\"params\":[]}";
    await jsonRpcCall(solanaRpcUrl, jsonBody)
  };

  /// Send signed Solana transaction
  public shared(msg) func sendSolanaTransaction(signedTxBase64 : Text) : async Result.Result<Text, Text> {
    if (msg.caller != OWNER and msg.caller != Principal.fromActor(NexusChainKeyManager))
      return #err("Unauthorized");
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"sendTransaction\",\"params\":[\"" # signedTxBase64 # "\",{\"encoding\":\"base64\"}]}";
    await jsonRpcCall(solanaRpcUrl, jsonBody)
  };

  /// Get Solana SPL token accounts by owner
  public func getSolanaTokenAccounts(ownerBase58 : Text, mintBase58 : Text) : async Result.Result<Text, Text> {
    let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getTokenAccountsByOwner\",\"params\":[\"" # ownerBase58 # "\",{\"mint\":\"" # mintBase58 # "\"},{\"encoding\":\"jsonParsed\"}]}";
    await jsonRpcCall(solanaRpcUrl, jsonBody)
  };

  // =====================================================================
  //  4. MULTI-CHAIN ADDRESS DERIVATION
  // =====================================================================

  public type ChainAddresses = {
    bitcoinEcdsa : ?Blob;    // compressed secp256k1 pubkey (derive P2WPKH address off-chain)
    bitcoinTaproot : ?Blob;  // x-only pubkey (derive P2TR address off-chain)
    ethereum : ?Blob;        // compressed secp256k1 pubkey (derive 0x address off-chain via keccak256)
    solana : ?Blob;          // Ed25519 pubkey = Solana address (base58 encode off-chain)
  };

  /// Get all public keys for this canister across supported chains
  public func getAllPublicKeys() : async ChainAddresses {
    var btcEcdsa : ?Blob = null;
    var btcSchnorr : ?Blob = null;
    var eth : ?Blob = null;
    var sol : ?Blob = null;

    // Fetch all four keys (sequential to manage cycles)
    switch (await getBitcoinEcdsaPublicKey()) { case (#ok(k)) btcEcdsa := ?k; case _ {} };
    switch (await getBitcoinSchnorrPublicKey()) { case (#ok(k)) btcSchnorr := ?k; case _ {} };
    switch (await getEvmPublicKey()) { case (#ok(k)) eth := ?k; case _ {} };
    switch (await getSolanaPublicKey()) { case (#ok(k)) sol := ?k; case _ {} };

    { bitcoinEcdsa = btcEcdsa; bitcoinTaproot = btcSchnorr; ethereum = eth; solana = sol }
  };

  // =====================================================================
  //  5. SUPPORTED CHAINS REGISTRY
  // =====================================================================

  public type SupportedChain = {
    name : Text;
    chainType : Text;       // "bitcoin" | "evm" | "solana"
    signatureScheme : Text;  // "ecdsa_secp256k1" | "schnorr_bip340" | "ed25519"
    rpcUrl : Text;
    chainId : ?Nat;          // EVM chain ID
    nativeSymbol : Text;
    explorerUrl : Text;
  };

  public query func getSupportedChains() : async [SupportedChain] {[
    { name = "Bitcoin";    chainType = "bitcoin"; signatureScheme = "schnorr_bip340";   rpcUrl = "";             chainId = null; nativeSymbol = "BTC";   explorerUrl = "https://mempool.space" },
    { name = "Bitcoin (Legacy)"; chainType = "bitcoin"; signatureScheme = "ecdsa_secp256k1"; rpcUrl = "";       chainId = null; nativeSymbol = "BTC";   explorerUrl = "https://mempool.space" },
    { name = "Ethereum";   chainType = "evm";     signatureScheme = "ecdsa_secp256k1";  rpcUrl = ethRpcUrl;      chainId = ?1;   nativeSymbol = "ETH";   explorerUrl = "https://etherscan.io" },
    { name = "BSC";        chainType = "evm";     signatureScheme = "ecdsa_secp256k1";  rpcUrl = bscRpcUrl;      chainId = ?56;  nativeSymbol = "BNB";   explorerUrl = "https://bscscan.com" },
    { name = "Polygon";    chainType = "evm";     signatureScheme = "ecdsa_secp256k1";  rpcUrl = polygonRpcUrl;  chainId = ?137; nativeSymbol = "MATIC"; explorerUrl = "https://polygonscan.com" },
    { name = "Base";       chainType = "evm";     signatureScheme = "ecdsa_secp256k1";  rpcUrl = baseRpcUrl;     chainId = ?8453; nativeSymbol = "ETH";  explorerUrl = "https://basescan.org" },
    { name = "Arbitrum";   chainType = "evm";     signatureScheme = "ecdsa_secp256k1";  rpcUrl = arbitrumRpcUrl; chainId = ?42161; nativeSymbol = "ETH"; explorerUrl = "https://arbiscan.io" },
    { name = "Solana";     chainType = "solana";  signatureScheme = "ed25519";          rpcUrl = solanaRpcUrl;   chainId = null; nativeSymbol = "SOL";   explorerUrl = "https://solscan.io" },
  ]};

  // =====================================================================
  //  6. ADMIN / CONFIG
  // =====================================================================

  /// Switch between mainnet and testnet keys
  public shared(msg) func setKeyConfig(ecdsa : Text, schnorr : Text, network : BitcoinNetwork) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    ecdsaKeyName := ecdsa;
    schnorrKeyName := schnorr;
    btcNetwork := network;
    #ok()
  };

  /// Update an EVM RPC endpoint
  public shared(msg) func setEvmRpc(chain : Text, url : Text) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    switch (chain) {
      case ("ethereum")  { ethRpcUrl := url };
      case ("bsc")       { bscRpcUrl := url };
      case ("polygon")   { polygonRpcUrl := url };
      case ("base")      { baseRpcUrl := url };
      case ("arbitrum")  { arbitrumRpcUrl := url };
      case _ { return #err("Unknown chain: " # chain) };
    };
    #ok()
  };

  /// Update Solana RPC endpoint
  public shared(msg) func setSolanaRpc(url : Text) : async Result.Result<(), Text> {
    if (msg.caller != OWNER) return #err("Unauthorized");
    solanaRpcUrl := url;
    #ok()
  };

  /// Get system status
  public query func getStatus() : async {
    ecdsaKeyName : Text;
    schnorrKeyName : Text;
    btcNetwork : BitcoinNetwork;
    ethRpc : Text;
    solanaRpc : Text;
    supportedChainCount : Nat;
  } {
    {
      ecdsaKeyName;
      schnorrKeyName;
      btcNetwork;
      ethRpc = ethRpcUrl;
      solanaRpc = solanaRpcUrl;
      supportedChainCount = 8;
    }
  };

  // =====================================================================
  //  INTERNAL HELPERS
  // =====================================================================

  /// Resolve EVM chain name to RPC URL
  private func getEvmRpcUrl(chain : Text) : Text {
    switch (chain) {
      case ("ethereum")  ethRpcUrl;
      case ("eth")       ethRpcUrl;
      case ("bsc")       bscRpcUrl;
      case ("polygon")   polygonRpcUrl;
      case ("base")      baseRpcUrl;
      case ("arbitrum")  arbitrumRpcUrl;
      case _             ethRpcUrl; // default to Ethereum
    }
  };

  /// Generic JSON-RPC call via HTTPS outcall
  private func jsonRpcCall(url : Text, body : Text) : async Result.Result<Text, Text> {
    let bodyBytes = Blob.toArray(Text.encodeUtf8(body));
    let request : HttpRequestArgs = {
      url = url;
      max_response_bytes = ?10240; // 10 KB max response
      headers = [
        { name = "Content-Type"; value = "application/json" },
        { name = "Accept"; value = "application/json" },
      ];
      body = ?bodyBytes;
      method = #post;
      transform = ?{
        function = transformResponse;
        context = Blob.fromArray([]);
      };
    };

    try {
      Cycles.add(HTTP_CYCLES);
      let response = await ic.http_request(request);
      if (response.status == 200) {
        let responseText = switch (Text.decodeUtf8(Blob.fromArray(response.body))) {
          case (?t) t;
          case null "(binary response)";
        };
        #ok(responseText)
      } else {
        #err("HTTP " # Nat.toText(response.status))
      }
    } catch (e) {
      #err("HTTP outcall failed: " # Error.message(e))
    }
  };

  /// Transform function for HTTP outcalls (required for consensus)
  public query func transformResponse(args : TransformArgs) : async HttpResponse {
    // Strip headers for deterministic consensus across replicas
    { status = args.response.status; headers = []; body = args.response.body }
  };
};
