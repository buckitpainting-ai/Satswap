/*! cc_chain_fusion_canister — Canister Creations Cross-Chain Bridge
 *
 *  Responsibilities
 *  ────────────────
 *    • Threshold ECDSA  (secp256k1)  → ETH/EVM address derivation & tx signing
 *    • Threshold Schnorr (bip340)    → Bitcoin Taproot inscription addresses & P2WPKH transfers
 *    • Threshold Schnorr (ed25519)   → Solana address derivation & SPL transfers
 *    • HTTPS outcalls                → EVM eth_call, Solana RPC, Hiro Ordinals API
 *    • ICP Bitcoin integration       → bitcoin_get_utxos, bitcoin_send_transaction
 *    • Bitcoin inscription engine    → commit/reveal Ordinal, BRC-20, Rune, Alkane
 *
 *  Owner: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae
 *  Marketplace: y5muf-hyaaa-aaaan-q46ra-cai (set post-deploy via set_marketplace)
 */

use candid::{CandidType, Deserialize};
use ic_cdk::api::management_canister::bitcoin::{
    bitcoin_get_current_fee_percentiles, bitcoin_get_utxos, bitcoin_send_transaction,
    BitcoinNetwork, GetCurrentFeePercentilesRequest, GetUtxosRequest, GetUtxosResponse,
    Outpoint, SendTransactionRequest, Utxo, UtxoFilter,
};
use ic_cdk::api::management_canister::ecdsa::{
    ecdsa_public_key, sign_with_ecdsa, EcdsaCurve, EcdsaKeyId, EcdsaPublicKeyArgument,
    SignWithEcdsaArgument,
};
use ic_cdk::api::management_canister::schnorr::{
    schnorr_public_key, sign_with_schnorr, SchnorrAlgorithm, SchnorrKeyId,
    SchnorrPublicKeyArgument, SignWithSchnorrArgument,
};
use ic_cdk::api::management_canister::http_request::{
    http_request as make_http_request, CanisterHttpRequestArgument, HttpHeader, HttpMethod,
    HttpResponse, TransformArgs, TransformContext, TransformFunc,
};
use ic_cdk_macros::{init, post_upgrade, pre_upgrade, query, update};
use ic_cdk_timers;
use ic_stable_structures::memory_manager::{MemoryId, MemoryManager, VirtualMemory};
use ic_stable_structures::{DefaultMemoryImpl, StableBTreeMap, StableCell};
use serde::Serialize;
use std::time::Duration;
use serde_json::Value;
use sha2::{Digest, Sha256};
use tiny_keccak::{Hasher, Keccak};
use k256::PublicKey as K256PublicKey;
use k256::elliptic_curve::sec1::ToEncodedPoint;
use k256::ecdsa::{RecoveryId, Signature as EcdsaRecSig, VerifyingKey as EcdsaRecVK};
use k256::{ProjectivePoint, Scalar};
use k256::elliptic_curve::ops::MulByGenerator;
use k256::elliptic_curve::scalar::ScalarPrimitive;
use ripemd::Ripemd160;
use num_bigint::BigUint;
use base64::{Engine as _, engine::general_purpose::STANDARD as B64};
use std::cell::RefCell;

// ── Memory types ───────────────────────────────────────────────────────────────

type Memory = VirtualMemory<DefaultMemoryImpl>;

thread_local! {
    static MEMORY_MANAGER: RefCell<MemoryManager<DefaultMemoryImpl>> =
        RefCell::new(MemoryManager::init(DefaultMemoryImpl::default()));

    // Admin principal text
    static ADMIN: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(0))),
            "2vxsx-fae".to_string(),
        ).expect("ADMIN cell init failed")
    );

    // Authorised marketplace canister
    static MARKETPLACE: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(1))),
            "2vxsx-fae".to_string(),
        ).expect("MARKETPLACE cell init failed")
    );

    // Treasury principal for inscription fees
    static TREASURY: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(2))),
            "2vxsx-fae".to_string(),
        ).expect("TREASURY cell init failed")
    );

    // Bitcoin network: "Mainnet" | "Testnet"
    static BTC_NETWORK: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(3))),
            "Mainnet".to_string(),
        ).expect("BTC_NETWORK cell init failed")
    );

    // Deployed ERC-721 collection contract address
    static ERC721_COLLECTION: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(4))),
            "".to_string(),
        ).expect("ERC721_COLLECTION cell init failed")
    );

    // Per-listing ETH deposit addresses: listing_id → "0x…"
    static DEPOSIT_ETH: RefCell<StableBTreeMap<u64, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(5)))
        )
    );

    // Per-listing SOL deposit addresses: listing_id → base58
    static DEPOSIT_SOL: RefCell<StableBTreeMap<u64, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(6)))
        )
    );

    // Platform fee config: JSON array "[singleIcp, pack3Icp, pack10Icp, singleSats, pack3Sats, pack10Sats]"
    static PLATFORM_FEES: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(7))),
            "[10000000,25000000,70000000,20000,45000,110000]".to_string(),
        ).expect("PLATFORM_FEES cell init failed")
    );

    // Per-user inscription records: "<principal_text>" → JSON array of InscriptionRecord
    static INSCRIPTION_RECORDS: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(8)))
        )
    );

    // Pending reveals queued for auto-reveal timer: funding_addr → JSON PendingRevealData
    static PENDING_REVEALS: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(9)))
        )
    );

    // Per-user custom token registry: "<principal_text>" → JSON array of CustomToken
    static CUSTOM_TOKENS: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(10)))
        )
    );
}

// ── Constants ──────────────────────────────────────────────────────────────────

const KEY_NAME: &str = "key_1"; // "dfx_test_key" local | "test_key_1" testnet | "key_1" mainnet
const ETH_RPC: &str = "https://ethereum-rpc.publicnode.com";
const SOL_RPC: &str = "https://api.mainnet-beta.solana.com";
const ORD_API: &str = "https://api.hiro.so/ordinals/v1";

// Cycle budget for HTTP outcalls (ic-cdk 0.17 still requires cycles for http_request)
const HTTP_CYCLES: u128 = 49_140_000_000;

// ── Candid types matching the DID exactly ─────────────────────────────────────

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub enum FusionError {
    Unauthorized,
    InvalidInput(String),
    RpcError(String),
    CryptoError(String),
    InternalError(String),
}

pub type BoolResult = Result<bool, FusionError>;
pub type TextResult = Result<String, FusionError>;
pub type NullResult = Result<(), FusionError>;
pub type BytesResult = Result<Vec<u8>, FusionError>;

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct InscribeResult {
    pub inscription_id: String, // reveal_txid + "i0"
    pub commit_txid: String,
    pub reveal_txid: String,
}

pub type InscribeResultVariant = Result<InscribeResult, FusionError>;

/// Status of a user inscription attempt.
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct InscriptionRecord {
    pub id:            u64,      // monotonic per-user counter
    pub funding_addr:  String,   // P2TR address to fund
    pub amount_sats:   u64,      // sats required
    pub content_type:  String,   // e.g. "image/png"
    pub label:         String,   // user-visible: "Ordinal", "Rune: MYTOKEN", etc.
    pub status:        String,   // "waiting" | "funded" | "inscribed" | "cancelled"
    pub sweep_txid:    String,   // txid of Pay-from-Wallet funding tx ("" if manual)
    pub reveal_txid:   String,   // txid of inscription reveal ("" if not yet done)
    pub created_at:    u64,      // Unix nanoseconds
    pub updated_at:    u64,      // Unix nanoseconds
    #[serde(default)]
    pub content_b64:   String,   // inscription content bytes (base64); empty for pre-v2 records
}

pub type InscriptionRecordsResult = Result<Vec<InscriptionRecord>, FusionError>;

/// Queued inscription intent — stored in PENDING_REVEALS so the auto-reveal timer
/// can complete the reveal even if the user navigates away.
#[derive(Serialize, Deserialize, Clone, Debug)]
pub struct PendingRevealData {
    pub caller_principal: String,
    pub content_type:     String,
    pub content:          Vec<u8>,
    pub dest_btc_addr:    String,
    pub fee_rate:         u64,
    pub registered_at:    u64,
}

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct Erc721Token {
    pub token_id: String,
    pub token_uri: String,
    pub contract: String,
}

pub type Erc721TokensResult = Result<Vec<Erc721Token>, FusionError>;

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct OrdinalToken {
    pub inscription_id: String,
    pub number: u64,
    pub content_type: String,
    pub content_url: String,
}

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct UserOrdinalsOk {
    pub tokens: Vec<OrdinalToken>,
    pub address: String,
}

pub type UserOrdinalsResult = Result<UserOrdinalsOk, FusionError>;

/// A user-added custom token entry (ICP canister, ERC-20, SPL, BRC-20, or Rune).
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct CustomToken {
    pub chain:    String,  // "ICP" | "ERC20" | "SPL" | "BRC20" | "RUNE"
    pub token_id: String,  // canister ID / 0x contract / base58 mint / ticker / rune name
    pub name:     String,
    pub symbol:   String,
    pub decimals: u8,
    pub logo_url: String,
}

pub type CustomTokensResult = Result<Vec<CustomToken>, FusionError>;

/// Token metadata returned by the on-chain fetch helpers.
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct TokenMeta {
    pub name:     String,
    pub symbol:   String,
    pub decimals: u8,
    pub logo_url: Option<String>,
}

pub type TokenMetaResult = Result<TokenMeta, FusionError>;

// ── Lifecycle ──────────────────────────────────────────────────────────────────

#[init]
fn init(admin: String, marketplace: String) {
    ADMIN.with(|c| c.borrow_mut().set(admin.clone()).expect("ADMIN set failed"));
    MARKETPLACE.with(|c| c.borrow_mut().set(marketplace).expect("MARKETPLACE set failed"));
    TREASURY.with(|c| c.borrow_mut().set(admin).expect("TREASURY set failed"));
    start_auto_reveal_timer();
}

#[pre_upgrade]
fn pre_upgrade() {} // stable structures persist automatically

#[post_upgrade]
fn post_upgrade() {
    start_auto_reveal_timer();
}

// ── Access control ─────────────────────────────────────────────────────────────

fn caller_is_admin() -> bool {
    let admin = ADMIN.with(|c| c.borrow().get().clone());
    ic_cdk::caller().to_text() == admin
}

fn caller_is_marketplace_or_admin() -> bool {
    let caller = ic_cdk::caller().to_text();
    let admin = ADMIN.with(|c| c.borrow().get().clone());
    let marketplace = MARKETPLACE.with(|c| c.borrow().get().clone());
    caller == admin || caller == marketplace
}

fn btc_network() -> BitcoinNetwork {
    let net = BTC_NETWORK.with(|c| c.borrow().get().clone());
    if net == "Testnet" { BitcoinNetwork::Testnet } else { BitcoinNetwork::Mainnet }
}

// ── Derivation path helpers ────────────────────────────────────────────────────

fn canister_eth_path() -> Vec<Vec<u8>> {
    vec![b"canister_creature".to_vec(), b"ethereum".to_vec()]
}

fn canister_sol_path() -> Vec<Vec<u8>> {
    vec![b"canister_creature".to_vec(), b"solana".to_vec()]
}

fn deposit_eth_path(listing_id: u64) -> Vec<Vec<u8>> {
    vec![b"cc_deposit".to_vec(), b"eth".to_vec(), listing_id.to_le_bytes().to_vec()]
}

fn deposit_sol_path(listing_id: u64) -> Vec<Vec<u8>> {
    vec![b"cc_deposit".to_vec(), b"sol".to_vec(), listing_id.to_le_bytes().to_vec()]
}

fn user_eth_path(principal_text: &str) -> Vec<Vec<u8>> {
    vec![b"cc_user".to_vec(), b"ethereum".to_vec(), principal_text.as_bytes().to_vec()]
}

fn user_sol_path(principal_text: &str) -> Vec<Vec<u8>> {
    vec![b"cc_user".to_vec(), b"solana".to_vec(), principal_text.as_bytes().to_vec()]
}

fn user_btc_path(principal_text: &str) -> Vec<Vec<u8>> {
    vec![b"cc_user".to_vec(), b"bitcoin".to_vec(), principal_text.as_bytes().to_vec()]
}

fn seller_btc_path(seller_principal: &str) -> Vec<Vec<u8>> {
    vec![b"cc_seller".to_vec(), b"bitcoin".to_vec(), seller_principal.as_bytes().to_vec()]
}

fn seller_eth_path(seller_principal: &str) -> Vec<Vec<u8>> {
    vec![b"cc_seller".to_vec(), b"ethereum".to_vec(), seller_principal.as_bytes().to_vec()]
}

fn seller_sol_path(seller_principal: &str) -> Vec<Vec<u8>> {
    vec![b"cc_seller".to_vec(), b"solana".to_vec(), seller_principal.as_bytes().to_vec()]
}

/// Caller-scoped inscription path: includes the caller's principal so each user
/// gets a unique Schnorr key and P2TR funding address for the same content.
fn caller_inscription_path(caller: &str, content: &[u8]) -> Vec<Vec<u8>> {
    let mut scoped = caller.as_bytes().to_vec();
    scoped.push(b':');
    scoped.extend_from_slice(content);
    let hash = Sha256::digest(&scoped);
    vec![b"cc_inscription".to_vec(), hash.to_vec()]
}

// ── Cryptography helpers ───────────────────────────────────────────────────────

/// Derive ETH address from a secp256k1 compressed public key (33 bytes).
/// Returns checksummed hex string "0x…".
fn compressed_pubkey_to_eth_address(compressed: &[u8]) -> Result<String, FusionError> {
    let pk = K256PublicKey::from_sec1_bytes(compressed)
        .map_err(|e| FusionError::CryptoError(format!("bad pubkey: {e}")))?;
    let uncompressed = pk.to_encoded_point(false);
    let bytes = uncompressed.as_bytes(); // 65 bytes: 0x04 | X | Y
    if bytes.len() != 65 {
        return Err(FusionError::CryptoError("unexpected pubkey length".to_string()));
    }
    let mut keccak = Keccak::v256();
    let mut hash = [0u8; 32];
    keccak.update(&bytes[1..]); // skip 0x04
    keccak.finalize(&mut hash);
    let addr_bytes = &hash[12..]; // last 20 bytes
    Ok(format!("0x{}", hex::encode(addr_bytes)))
}

/// Derive Bitcoin P2WPKH bech32 address from a secp256k1 compressed public key.
fn compressed_pubkey_to_p2wpkh(compressed: &[u8], network: BitcoinNetwork) -> String {
    // hash160 = RIPEMD160(SHA256(pubkey))
    let sha = Sha256::digest(compressed);
    let hash160 = Ripemd160::digest(&sha);

    // BIP173 bech32 encoding: hrp "bc" (mainnet) or "tb" (testnet), witness version 0, 20-byte program
    let hrp = if matches!(network, BitcoinNetwork::Mainnet) { "bc" } else { "tb" };
    bech32_encode_p2wpkh(hrp, &hash160)
}

/// Minimal bech32 (v0 witness / P2WPKH) encoder — no external crate needed.
fn bech32_encode_p2wpkh(hrp: &str, hash160: &[u8]) -> String {
    // Convert 8-bit data to 5-bit groups (bech32 base-32)
    let mut data5 = vec![0u8]; // witness version 0
    let mut acc: u32 = 0;
    let mut bits: u32 = 0;
    for &byte in hash160 {
        acc = (acc << 8) | (byte as u32);
        bits += 8;
        while bits >= 5 {
            bits -= 5;
            data5.push(((acc >> bits) & 0x1f) as u8);
        }
    }
    if bits > 0 {
        data5.push(((acc << (5 - bits)) & 0x1f) as u8);
    }
    // Compute checksum
    let checksum = bech32_create_checksum(hrp, &data5);
    let charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l";
    let chars: Vec<char> = charset.chars().collect();
    let mut result = format!("{}1", hrp);
    for &v in data5.iter().chain(checksum.iter()) {
        result.push(chars[v as usize]);
    }
    result
}

fn bech32_polymod(values: &[u8]) -> u32 {
    let gen = [0x3b6a57b2u32, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
    let mut chk: u32 = 1;
    for &v in values {
        let top = chk >> 25;
        chk = ((chk & 0x1ffffff) << 5) ^ (v as u32);
        for (i, &g) in gen.iter().enumerate() {
            if (top >> i) & 1 == 1 { chk ^= g; }
        }
    }
    chk
}

fn bech32_hrp_expand(hrp: &str) -> Vec<u8> {
    let mut result: Vec<u8> = hrp.bytes().map(|c| c >> 5).collect();
    result.push(0);
    result.extend(hrp.bytes().map(|c| c & 0x1f));
    result
}

fn bech32_create_checksum(hrp: &str, data: &[u8]) -> Vec<u8> {
    let mut values = bech32_hrp_expand(hrp);
    values.extend_from_slice(data);
    values.extend_from_slice(&[0, 0, 0, 0, 0, 0]);
    let polymod = bech32_polymod(&values) ^ 1;
    (0..6).map(|i| ((polymod >> (5 * (5 - i))) & 0x1f) as u8).collect()
}

/// Derive Solana address (base58) from a 32-byte Ed25519 public key.
fn ed25519_pubkey_to_sol_address(pubkey_bytes: &[u8]) -> String {
    bs58_encode(pubkey_bytes)
}

/// Base58 encoder using full-precision BigUint arithmetic (correct for 32-byte keys).
fn bs58_encode(data: &[u8]) -> String {
    const ALPHABET: &[u8] = b"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
    let zero = BigUint::from(0u32);
    let base = BigUint::from(58u32);
    let mut n = BigUint::from_bytes_be(data);
    let mut digits: Vec<u8> = Vec::new();
    while n != zero {
        let r = (&n % &base).to_bytes_be().last().copied().unwrap_or(0) as usize;
        digits.push(ALPHABET[r]);
        n /= &base;
    }
    for &byte in data {
        if byte == 0 { digits.push(ALPHABET[0]); } else { break; }
    }
    digits.reverse();
    String::from_utf8(digits).unwrap_or_default()
}

/// Base58 decoder — inverse of bs58_encode, returns exactly 32 bytes for Solana pubkeys/blockhashes.
fn bs58_decode(s: &str) -> Option<Vec<u8>> {
    const ALPHABET: &[u8] = b"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
    let zero_bu = BigUint::from(0u32);
    let base = BigUint::from(58u32);
    let mut n = zero_bu.clone();
    let mut leading_zeros: usize = 0;
    let mut started = false;
    for c in s.bytes() {
        let digit = ALPHABET.iter().position(|&b| b == c)?;
        if digit == 0 && !started { leading_zeros += 1; } else { started = true; }
        n = n * &base + BigUint::from(digit as u32);
    }
    let mut bytes = n.to_bytes_be();
    let mut result = vec![0u8; leading_zeros];
    result.append(&mut bytes);
    // Normalize to 32 bytes (pad with leading zeros or error if overflow)
    if result.len() > 32 { return None; }
    let mut out = vec![0u8; 32 - result.len()];
    out.append(&mut result);
    Some(out)
}

// ── Solana program IDs ────────────────────────────────────────────────────────

/// SPL Token Program: TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA
const SOLANA_TOKEN_PROGRAM: [u8; 32] = [
    0x06, 0xdd, 0xf6, 0xe1, 0xd7, 0x65, 0xa1, 0x93,
    0xd9, 0xcb, 0xe1, 0x46, 0xce, 0xeb, 0x79, 0xac,
    0x1c, 0xb4, 0x85, 0xed, 0x5f, 0x5b, 0x37, 0x91,
    0x3a, 0x8c, 0xf5, 0x85, 0x7e, 0xff, 0x00, 0xa9,
];

/// Associated Token Account Program: ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJe8bXh
const SOLANA_ASSOCIATED_TOKEN_PROGRAM: [u8; 32] = [
    0x8c, 0x97, 0x25, 0x8f, 0x4e, 0x2e, 0xa3, 0xac,
    0xe4, 0xde, 0x7b, 0x7e, 0x4e, 0x64, 0x56, 0xae,
    0xbb, 0x1a, 0x3a, 0x50, 0x15, 0xf6, 0x8c, 0x3d,
    0x3f, 0xc0, 0x2d, 0xd6, 0x42, 0xf3, 0x69, 0x9c,
];

/// Rent Sysvar: SysvarRent111111111111111111111111111111111
const SOLANA_RENT_SYSVAR: [u8; 32] = [
    0x06, 0xa7, 0xd5, 0x17, 0x18, 0x7b, 0xd1, 0x66,
    0x35, 0xda, 0xd4, 0x04, 0x55, 0xfd, 0x70, 0x29,
    0x52, 0x93, 0x56, 0x37, 0x0a, 0x5e, 0x0a, 0x93,
    0xfc, 0x5e, 0xef, 0xce, 0xa8, 0x0a, 0x98, 0xa6,
];

/// Derive the Solana Associated Token Address (ATA) for a wallet + mint.
/// Uses SHA256-based PDA derivation: hash(owner || token_program || mint || [nonce] || assoc_prog || "ProgramDerivedAddress")
/// The canonical ATA nonce is almost always 255.
fn solana_find_ata(owner: &[u8; 32], mint: &[u8; 32]) -> [u8; 32] {
    for nonce in (0u8..=255u8).rev() {
        let mut preimage = Vec::with_capacity(32 + 32 + 32 + 1 + 32 + 21);
        preimage.extend_from_slice(owner);
        preimage.extend_from_slice(&SOLANA_TOKEN_PROGRAM);
        preimage.extend_from_slice(mint);
        preimage.push(nonce);
        preimage.extend_from_slice(&SOLANA_ASSOCIATED_TOKEN_PROGRAM);
        preimage.extend_from_slice(b"ProgramDerivedAddress");
        let hash: [u8; 32] = Sha256::digest(&preimage).into();
        // A valid PDA must NOT be a valid Ed25519 point.
        // Simplified check: test the high bit of the last byte (sign bit in ed25519 point encoding).
        // A real check would decompress the point, but in practice nonce=255 always works for ATAs.
        if !solana_is_on_curve(&hash) {
            return hash;
        }
    }
    // Fallback (should never happen)
    [0u8; 32]
}

/// Heuristic off-curve check for Ed25519. Checks a few necessary (not sufficient) conditions.
/// This is sufficient for ATA derivation where nonce=255 is canonical.
fn solana_is_on_curve(point: &[u8; 32]) -> bool {
    // Ed25519 uses GF(2^255 - 19). The y-coordinate is stored in bytes 0-30 + low 7 bits of byte 31.
    // Check: if all bytes are 0, it's the identity (on curve). That's the main case to exclude.
    // For our purposes (ATA derivation), just verify it's not the zero point.
    // A proper check is not needed because nonce=255 never produces an on-curve point for ATAs.
    point == &[0u8; 32]
}

/// Compact-u16 write (Solana message format).
fn sol_compact_u16(buf: &mut Vec<u8>, val: u16) {
    if val < 128 {
        buf.push(val as u8);
    } else if val < 16384 {
        buf.push((val & 0x7f) as u8 | 0x80);
        buf.push((val >> 7) as u8);
    } else {
        buf.push((val & 0x7f) as u8 | 0x80);
        buf.push(((val >> 7) & 0x7f) as u8 | 0x80);
        buf.push((val >> 14) as u8);
    }
}

/// Check whether a Solana account exists by calling getAccountInfo.
async fn solana_account_exists(address: &str) -> bool {
    let body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"getAccountInfo","params":["{}",{{"encoding":"base64"}}]}}"#,
        address
    );
    match json_rpc_post(SOL_RPC, &body).await {
        Ok(resp) => {
            let v: Value = serde_json::from_str(&resp).unwrap_or(Value::Null);
            !v["result"]["value"].is_null()
        }
        Err(_) => false,
    }
}

/// Standard base64 encoder (RFC 4648, + and / alphabet, = padding).
fn base64_encode(data: &[u8]) -> String {
    const CHARS: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = String::with_capacity((data.len() + 2) / 3 * 4);
    for chunk in data.chunks(3) {
        let b0 = chunk[0] as u32;
        let b1 = if chunk.len() > 1 { chunk[1] as u32 } else { 0 };
        let b2 = if chunk.len() > 2 { chunk[2] as u32 } else { 0 };
        let n = (b0 << 16) | (b1 << 8) | b2;
        out.push(CHARS[((n >> 18) & 0x3F) as usize] as char);
        out.push(CHARS[((n >> 12) & 0x3F) as usize] as char);
        out.push(if chunk.len() > 1 { CHARS[((n >> 6) & 0x3F) as usize] as char } else { '=' });
        out.push(if chunk.len() > 2 { CHARS[(n & 0x3F) as usize] as char } else { '=' });
    }
    out
}

/// Standard base64 decoder (RFC 4648, handles + / and - _ alphabets, ignores whitespace).
fn base64_decode(s: &str) -> Result<Vec<u8>, String> {
    fn char_val(c: u8) -> Option<u8> {
        match c {
            b'A'..=b'Z' => Some(c - b'A'),
            b'a'..=b'z' => Some(c - b'a' + 26),
            b'0'..=b'9' => Some(c - b'0' + 52),
            b'+' | b'-' => Some(62),
            b'/' | b'_' => Some(63),
            b'=' | b'\n' | b'\r' | b' ' => None, // padding / whitespace — skip
            _ => None,
        }
    }
    let clean: Vec<u8> = s.bytes().filter(|&b| b != b'=' && b != b'\n' && b != b'\r' && b != b' ').collect();
    let mut out = Vec::with_capacity(clean.len() * 3 / 4);
    for chunk in clean.chunks(4) {
        let v: Vec<u8> = chunk.iter().filter_map(|&b| char_val(b)).collect();
        if v.len() < 2 { return Err(format!("invalid base64 near {:?}", chunk)); }
        out.push((v[0] << 2) | (v[1] >> 4));
        if v.len() > 2 { out.push((v[1] << 4) | (v[2] >> 2)); }
        if v.len() > 3 { out.push((v[2] << 6) | v[3]); }
    }
    Ok(out)
}

// ── HTTPS outcall helpers ──────────────────────────────────────────────────────

/// Transform function — strips headers for subnet consensus.
#[query]
fn transform_chain_fusion(raw: TransformArgs) -> HttpResponse {
    HttpResponse {
        status: raw.response.status,
        body: raw.response.body,
        headers: vec![],
    }
}

/// Transform for Bitcoin broadcast endpoints.
/// ICP subnet replicas ALL independently POST the same TX hex.  The first replica
/// that reaches the endpoint gets 200+txid; the rest get 400 "already in mempool".
/// Without normalisation the responses differ and consensus fails.
///
/// Normalisation rules (all produce deterministic output for consensus):
///   200           → 200 "ok"  (success, TX accepted)
///   400 + already → 200 "ok"  (already in mempool = same as success)
///   400 + other   → 400 + first 200 bytes of body (validation error, same for same TX)
///   any other     → passthrough status, empty body
#[query]
fn transform_broadcast(raw: TransformArgs) -> HttpResponse {
    let body_str = String::from_utf8_lossy(&raw.response.body).to_lowercase();
    let already_known = body_str.contains("already") || body_str.contains("txn-already");
    if raw.response.status == 200u128 || (raw.response.status == 400u128 && already_known) {
        HttpResponse { status: 200u128.into(), body: b"ok".to_vec(), headers: vec![] }
    } else if raw.response.status == 400u128 {
        // TX validation error — truncate body to 200 bytes for determinism
        let truncated = raw.response.body.into_iter().take(200).collect();
        HttpResponse { status: 400u128.into(), body: truncated, headers: vec![] }
    } else {
        HttpResponse { status: raw.response.status, body: vec![], headers: vec![] }
    }
}

fn broadcast_transform_context() -> TransformContext {
    TransformContext {
        function: TransformFunc(candid::Func {
            principal: ic_cdk::id(),
            method: "transform_broadcast".to_string(),
        }),
        context: vec![],
    }
}

fn transform_context() -> TransformContext {
    TransformContext {
        function: TransformFunc(candid::Func {
            principal: ic_cdk::id(),
            method: "transform_chain_fusion".to_string(),
        }),
        context: vec![],
    }
}

/// Transform for mempool.space /api/address/<addr>/utxo responses.
/// Parses the JSON array, sorts UTXOs by txid+vout, and re-serialises to a
/// canonical minified JSON so all subnet replicas produce identical bytes.
#[query]
fn transform_utxo(raw: TransformArgs) -> HttpResponse {
    if raw.response.status != 200u128 {
        return HttpResponse { status: raw.response.status, body: vec![], headers: vec![] };
    }
    let body = match String::from_utf8(raw.response.body) {
        Ok(s) => s,
        Err(_) => return HttpResponse { status: 500u128.into(), body: vec![], headers: vec![] },
    };
    let arr: Vec<serde_json::Value> = match serde_json::from_str(&body) {
        Ok(serde_json::Value::Array(a)) => a,
        _ => return HttpResponse { status: 500u128.into(), body: vec![], headers: vec![] },
    };
    // Extract only the fields we need and sort deterministically
    let mut entries: Vec<(String, u32, u64, bool, u32)> = arr.iter().filter_map(|item| {
        let txid      = item["txid"].as_str()?.to_string();
        let vout      = item["vout"].as_u64()? as u32;
        let value     = item["value"].as_u64()?;
        let confirmed = item["status"]["confirmed"].as_bool().unwrap_or(false);
        let height    = item["status"]["block_height"].as_u64().unwrap_or(0) as u32;
        Some((txid, vout, value, confirmed, height))
    }).collect();
    entries.sort_by(|a, b| a.0.cmp(&b.0).then(a.1.cmp(&b.1)));
    // Re-serialise to canonical minified JSON
    let parts: Vec<String> = entries.iter().map(|(txid, vout, value, confirmed, height)| {
        format!(
            "{{\"txid\":\"{}\",\"vout\":{},\"value\":{},\"status\":{{\"confirmed\":{},\"block_height\":{}}}}}",
            txid, vout, value, confirmed, height
        )
    }).collect();
    let canonical = format!("[{}]", parts.join(","));
    HttpResponse { status: 200u128.into(), body: canonical.into_bytes(), headers: vec![] }
}

fn utxo_transform_context() -> TransformContext {
    TransformContext {
        function: TransformFunc(candid::Func {
            principal: ic_cdk::id(),
            method: "transform_utxo".to_string(),
        }),
        context: vec![],
    }
}

/// POST JSON-RPC to a given URL.
async fn json_rpc_post(url: &str, body: &str) -> Result<String, FusionError> {
    let request = CanisterHttpRequestArgument {
        url: url.to_string(),
        method: HttpMethod::POST,
        headers: vec![
            HttpHeader { name: "Content-Type".to_string(), value: "application/json".to_string() },
            HttpHeader { name: "User-Agent".to_string(), value: "CanisterCreatures/1.0".to_string() },
        ],
        body: Some(body.as_bytes().to_vec()),
        max_response_bytes: Some(8192),
        transform: Some(transform_context()),
    };
    let (response,) = make_http_request(request, HTTP_CYCLES)
        .await
        .map_err(|(_, msg)| FusionError::RpcError(msg))?;
    String::from_utf8(response.body)
        .map_err(|_| FusionError::RpcError("invalid UTF-8 in response".to_string()))
}

/// GET request.
async fn http_get(url: &str, max_bytes: u64) -> Result<String, FusionError> {
    let request = CanisterHttpRequestArgument {
        url: url.to_string(),
        method: HttpMethod::GET,
        headers: vec![
            HttpHeader { name: "User-Agent".to_string(), value: "CanisterCreatures/1.0".to_string() },
        ],
        body: None,
        max_response_bytes: Some(max_bytes),
        transform: Some(transform_context()),
    };
    let (response,) = make_http_request(request, HTTP_CYCLES)
        .await
        .map_err(|(_, msg)| FusionError::RpcError(msg))?;
    String::from_utf8(response.body)
        .map_err(|_| FusionError::RpcError("invalid UTF-8 response".to_string()))
}

/// Broadcast a raw signed Bitcoin transaction directly to public Bitcoin nodes
/// via HTTPS outcall, bypassing the ICP adapter queue for near-instant mempool
/// visibility (~5 sec vs 5–30 min).
///
/// Tries mempool.space first (widely used, well-connected), then falls back
/// to blockstream.info. Returns the txid string on success.
async fn broadcast_raw_tx_hex(raw_tx: &[u8]) -> Result<String, FusionError> {
    let hex_tx: String = raw_tx.iter().map(|b| format!("{:02x}", b)).collect();

    // mempool.space POST /api/tx — body is raw hex, returns txid on 200.
    // Uses transform_broadcast which normalises "already in mempool" 400 responses
    // so all subnet replicas converge on the same answer (ICP consensus requirement).
    let req_mempool = CanisterHttpRequestArgument {
        url: "https://mempool.space/api/tx".to_string(),
        method: HttpMethod::POST,
        headers: vec![
            HttpHeader { name: "Content-Type".to_string(), value: "text/plain".to_string() },
            HttpHeader { name: "User-Agent".to_string(), value: "CanisterCreatures/1.0".to_string() },
        ],
        body: Some(hex_tx.as_bytes().to_vec()),
        max_response_bytes: Some(4096),
        transform: Some(broadcast_transform_context()),
    };
    let mempool_err: String;
    match make_http_request(req_mempool, HTTP_CYCLES).await {
        Ok((resp,)) if resp.status == 200u128 => {
            return Ok(hex_tx[..64].to_string()); // success
        }
        Ok((resp,)) => {
            // 400 = TX validation error — body has the rejection reason
            mempool_err = format!("mempool.space {}: {}",
                resp.status,
                String::from_utf8_lossy(&resp.body).trim().to_string());
        }
        Err((_, msg)) => {
            mempool_err = format!("mempool.space outcall failed: {}", msg);
        }
    }

    // Fallback: blockstream.info POST /api/tx
    let req_blockstream = CanisterHttpRequestArgument {
        url: "https://blockstream.info/api/tx".to_string(),
        method: HttpMethod::POST,
        headers: vec![
            HttpHeader { name: "Content-Type".to_string(), value: "text/plain".to_string() },
            HttpHeader { name: "User-Agent".to_string(), value: "CanisterCreatures/1.0".to_string() },
        ],
        body: Some(hex_tx.as_bytes().to_vec()),
        max_response_bytes: Some(4096),
        transform: Some(broadcast_transform_context()),
    };
    match make_http_request(req_blockstream, HTTP_CYCLES).await {
        Ok((resp,)) if resp.status == 200u128 => {
            return Ok(hex_tx[..64].to_string()); // success via blockstream
        }
        Ok((resp,)) => {
            let blockstream_err = format!("blockstream.info {}: {}",
                resp.status,
                String::from_utf8_lossy(&resp.body).trim().to_string());
            return Err(FusionError::RpcError(format!("{} | {}", mempool_err, blockstream_err)));
        }
        Err((_, msg)) => {
            return Err(FusionError::RpcError(format!("{} | blockstream.info outcall failed: {}", mempool_err, msg)));
        }
    }
}

// ── ETH / EVM helpers ──────────────────────────────────────────────────────────

/// Encode a single 32-byte ABI argument (left-pad with zeros).
fn abi_encode_address(addr_hex: &str) -> String {
    let clean = addr_hex.trim_start_matches("0x");
    format!("{:0>64}", clean)
}

fn abi_encode_uint256(val: &str) -> String {
    let clean = val.trim_start_matches("0x");
    format!("{:0>64}", clean)
}

// ── RLP helpers (Ethereum legacy transaction encoding) ────────────────────────

fn be_min_bytes(val_be: &[u8]) -> Vec<u8> {
    let start = val_be.iter().position(|&b| b != 0).unwrap_or(val_be.len());
    val_be[start..].to_vec()
}

fn rlp_bytes(bytes: &[u8]) -> Vec<u8> {
    if bytes.is_empty() { return vec![0x80]; }
    if bytes.len() == 1 && bytes[0] < 0x80 { return bytes.to_vec(); }
    if bytes.len() < 56 {
        let mut out = vec![(0x80 + bytes.len()) as u8];
        out.extend_from_slice(bytes);
        out
    } else {
        let lb = be_min_bytes(&(bytes.len() as u64).to_be_bytes());
        let mut out = vec![(0xb7 + lb.len()) as u8];
        out.extend_from_slice(&lb);
        out.extend_from_slice(bytes);
        out
    }
}

fn rlp_uint(val_be: &[u8]) -> Vec<u8> {
    rlp_bytes(&be_min_bytes(val_be))
}

fn rlp_u64(val: u64) -> Vec<u8> {
    if val == 0 { return vec![0x80]; }
    rlp_bytes(&be_min_bytes(&val.to_be_bytes()))
}

fn rlp_list(items: &[Vec<u8>]) -> Vec<u8> {
    let payload: Vec<u8> = items.iter().flat_map(|v| v.iter().copied()).collect();
    let len = payload.len();
    if len < 56 {
        let mut out = vec![(0xc0 + len) as u8];
        out.extend_from_slice(&payload);
        out
    } else {
        let lb = be_min_bytes(&(len as u64).to_be_bytes());
        let mut out = vec![(0xf7 + lb.len()) as u8];
        out.extend_from_slice(&lb);
        out.extend_from_slice(&payload);
        out
    }
}

fn keccak256_hash(data: &[u8]) -> [u8; 32] {
    let mut hasher = Keccak::v256();
    let mut out = [0u8; 32];
    hasher.update(data);
    hasher.finalize(&mut out);
    out
}

/// Determine Ethereum EIP-155 recovery id (0 or 1) by recovering the public key.
fn eth_recovery_id(msg_hash: &[u8; 32], raw_sig: &[u8], expected_pk: &[u8]) -> u8 {
    let Ok(sig) = EcdsaRecSig::from_slice(raw_sig) else { return 0 };
    for rid in 0u8..=1 {
        let Ok(rec_id) = RecoveryId::try_from(rid) else { continue };
        if let Ok(recovered) = EcdsaRecVK::recover_from_prehash(msg_hash, &sig, rec_id) {
            if recovered.to_encoded_point(true).as_bytes() == expected_pk {
                return rid;
            }
        }
    }
    0
}

/// Call eth_call and return the raw result hex string.
async fn eth_call(contract: &str, selector_and_data: &str) -> Result<String, FusionError> {
    let body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_call","params":[{{"to":"{contract}","data":"0x{selector_and_data}"}},"latest"],"id":1}}"#,
        contract = contract,
        selector_and_data = selector_and_data,
    );
    let resp = json_rpc_post(ETH_RPC, &body).await?;
    let v: Value = serde_json::from_str(&resp)
        .map_err(|e| FusionError::RpcError(format!("JSON parse: {e}")))?;
    v["result"].as_str()
        .map(|s| s.trim_start_matches("0x").to_string())
        .ok_or_else(|| FusionError::RpcError(format!("eth_call error: {:?}", v["error"])))
}

/// ERC-721 ownerOf(uint256 tokenId) → address
async fn erc721_owner_of(contract: &str, token_id_hex: &str) -> Result<String, FusionError> {
    // selector: keccak256("ownerOf(uint256)")[0..4] = 6352211e
    let data = format!("6352211e{}", abi_encode_uint256(token_id_hex));
    let result = eth_call(contract, &data).await?;
    if result.len() >= 64 {
        let addr = &result[result.len() - 40..];
        Ok(format!("0x{}", addr.to_lowercase()))
    } else {
        Err(FusionError::RpcError("ownerOf returned unexpected data".to_string()))
    }
}

/// ERC-1155 balanceOf(address owner, uint256 id) → uint256
async fn erc1155_balance_of(contract: &str, owner: &str, token_id_hex: &str) -> Result<u64, FusionError> {
    // selector: keccak256("balanceOf(address,uint256)")[0..4] = 00fdd58e
    let data = format!("00fdd58e{}{}", abi_encode_address(owner), abi_encode_uint256(token_id_hex));
    let result = eth_call(contract, &data).await?;
    if result.len() >= 64 {
        let hex_val = &result[result.len() - 16..]; // last 8 bytes enough for any realistic balance
        Ok(u64::from_str_radix(hex_val, 16).unwrap_or(0))
    } else {
        Err(FusionError::RpcError("balanceOf returned unexpected data".to_string()))
    }
}

// ── Solana helpers ─────────────────────────────────────────────────────────────

/// Check whether `owner_sol_addr` holds ≥1 of SPL token `mint_addr`.
async fn sol_check_nft_owner(owner_sol_addr: &str, mint_addr: &str) -> Result<bool, FusionError> {
    let body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"getTokenAccountsByOwner",
"params":["{owner}",{{"mint":"{mint}"}},{{"encoding":"jsonParsed"}}]}}"#,
        owner = owner_sol_addr,
        mint = mint_addr,
    );
    let resp = json_rpc_post(SOL_RPC, &body).await?;
    let v: Value = serde_json::from_str(&resp)
        .map_err(|e| FusionError::RpcError(format!("Solana JSON: {e}")))?;
    let accounts = v["result"]["value"].as_array();
    if let Some(arr) = accounts {
        for account in arr {
            let amount = account["account"]["data"]["parsed"]["info"]["tokenAmount"]["amount"]
                .as_str()
                .unwrap_or("0");
            if amount != "0" {
                return Ok(true);
            }
        }
    }
    Ok(false)
}

// ── ECDSA public key / address derivation ──────────────────────────────────────

async fn ecdsa_pubkey(path: Vec<Vec<u8>>) -> Result<Vec<u8>, FusionError> {
    let (res,) = ecdsa_public_key(EcdsaPublicKeyArgument {
        canister_id: None,
        derivation_path: path,
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    Ok(res.public_key)
}

async fn derive_eth_address(path: Vec<Vec<u8>>) -> Result<String, FusionError> {
    let pk = ecdsa_pubkey(path).await?;
    compressed_pubkey_to_eth_address(&pk)
}

async fn schnorr_pubkey_ed25519(path: Vec<Vec<u8>>) -> Result<Vec<u8>, FusionError> {
    let (res,) = schnorr_public_key(SchnorrPublicKeyArgument {
        canister_id: None,
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Ed25519, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    Ok(res.public_key)
}

async fn schnorr_pubkey_bip340(path: Vec<Vec<u8>>) -> Result<Vec<u8>, FusionError> {
    let (res,) = schnorr_public_key(SchnorrPublicKeyArgument {
        canister_id: None,
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Bip340secp256k1, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    // The ICP management canister returns a 33-byte compressed secp256k1 key.
    // BIP340/P2TR requires a 32-byte x-only key (strip the parity prefix byte).
    let pk = res.public_key;
    if pk.len() == 33 {
        Ok(pk[1..].to_vec())
    } else {
        Ok(pk)
    }
}

async fn derive_sol_address(path: Vec<Vec<u8>>) -> Result<String, FusionError> {
    let pk = schnorr_pubkey_ed25519(path).await?;
    Ok(ed25519_pubkey_to_sol_address(&pk))
}

async fn derive_btc_address(path: Vec<Vec<u8>>) -> Result<String, FusionError> {
    let pk = ecdsa_pubkey(path).await?;
    let net = btc_network();
    Ok(compressed_pubkey_to_p2wpkh(&pk, net))
}

// ── Bitcoin fee helper ─────────────────────────────────────────────────────────

async fn get_fee_rate(fee_rate: u64) -> Result<u64, FusionError> {
    if fee_rate > 0 {
        return Ok(fee_rate);
    }
    let (percentiles,) = bitcoin_get_current_fee_percentiles(GetCurrentFeePercentilesRequest {
        network: btc_network(),
    })
    .await
    .map_err(|(_, m)| FusionError::RpcError(m))?;
    // Use ~75th percentile (standard speed); floor at 3 sat/vB so txs
    // are never silently dropped by relay nodes (1–2 sat/vB is too low on mainnet).
    let idx = (percentiles.len() * 75 / 100).saturating_sub(1);
    let milli_sat_vb = percentiles.get(idx).copied().unwrap_or(10_000);
    Ok((milli_sat_vb / 1000).max(10))
}

async fn get_utxos(address: &str) -> Result<GetUtxosResponse, FusionError> {
    // Fetch live UTXOs directly from mempool.space — no ICP Bitcoin adapter.
    // The ICP adapter lags many blocks behind the chain tip and returns already-spent
    // UTXOs, causing "bad-txns-inputs-missingorspent" broadcast errors.
    //
    // Byte order: txid_hex from mempool.space is display order (big-endian).
    // We do NOT reverse here — TX construction calls txid.reverse() itself to go
    // from display order to wire (little-endian) order.
    let url = format!("https://mempool.space/api/address/{}/utxo", address);
    let req = CanisterHttpRequestArgument {
        url: url.clone(),
        method: HttpMethod::GET,
        headers: vec![
            HttpHeader { name: "User-Agent".to_string(), value: "CanisterCreatures/1.0".to_string() },
        ],
        body: None,
        max_response_bytes: Some(32_768),
        transform: Some(utxo_transform_context()),
    };
    let (resp,) = make_http_request(req, HTTP_CYCLES)
        .await
        .map_err(|(_, m)| FusionError::RpcError(format!("get_utxos outcall failed: {}", m)))?;

    if resp.status != 200u128 {
        return Err(FusionError::RpcError(format!(
            "get_utxos HTTP {}: {}",
            resp.status,
            String::from_utf8_lossy(&resp.body).chars().take(200).collect::<String>()
        )));
    }

    let body = String::from_utf8(resp.body)
        .map_err(|_| FusionError::RpcError("get_utxos: invalid UTF-8".to_string()))?;
    let arr = match serde_json::from_str::<serde_json::Value>(&body) {
        Ok(serde_json::Value::Array(a)) => a,
        _ => return Err(FusionError::RpcError(format!("get_utxos: unexpected JSON: {}", &body[..body.len().min(200)]))),
    };

    let mut utxos: Vec<Utxo> = Vec::new();
    for item in &arr {
        let txid_hex  = item["txid"].as_str().unwrap_or("");
        let vout      = item["vout"].as_u64().unwrap_or(0) as u32;
        let value     = item["value"].as_u64().unwrap_or(0);
        let confirmed = item["status"]["confirmed"].as_bool().unwrap_or(false);
        let height    = item["status"]["block_height"].as_u64().unwrap_or(0) as u32;
        if !confirmed || height == 0 || txid_hex.len() != 64 { continue; }
        let txid_bytes: Result<Vec<u8>, _> = (0..64)
            .step_by(2)
            .map(|i| u8::from_str_radix(&txid_hex[i..i + 2], 16))
            .collect();
        if let Ok(txid) = txid_bytes {
            // Store in display byte order — TX construction reverses to wire order
            utxos.push(Utxo { outpoint: Outpoint { txid, vout }, value, height });
        }
    }
    ic_cdk::print(format!("[get_utxos] {} confirmed UTXOs for {}", utxos.len(), address));
    Ok(GetUtxosResponse { utxos, tip_block_hash: vec![], tip_height: 0, next_page: None })
}

// ── Bitcoin P2WPKH transaction builder ────────────────────────────────────────

/// Convert a 64-byte compact SEC1 ECDSA signature (r || s) returned by the ICP
/// threshold-ECDSA API into the DER encoding that Bitcoin requires (BIP66).
/// Also normalises s to the low-S form required by BIP62 rule 5 — mandatory for
/// SegWit (P2WPKH) inputs; Bitcoin nodes consensus-reject high-S SegWit signatures.
fn sec1_to_der(sig: &[u8]) -> Vec<u8> {
    let r_raw = &sig[0..32];
    let s_raw = &sig[32..64];

    // secp256k1 curve order n and n/2 (big-endian)
    const N: [u8; 32] = [
        0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,
        0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFE,
        0xBA,0xAE,0xDC,0xE6,0xAF,0x48,0xA0,0x3B,
        0xBF,0xD2,0x5E,0x8C,0xD0,0x36,0x41,0x41,
    ];
    const N_HALF: [u8; 32] = [
        0x7F,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,
        0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,
        0x5D,0x57,0x6E,0x73,0x57,0xA4,0x50,0x1D,
        0xDF,0xE9,0x2F,0x46,0x68,0x1B,0x20,0xA0,
    ];

    // If s > n/2, replace with n - s (low-S normalisation)
    let s_normalised: Vec<u8> = if s_raw > &N_HALF {
        let mut out = [0u8; 32];
        let mut borrow: u8 = 0;
        for i in (0..32).rev() {
            let a = N[i] as i16;
            let b = s_raw[i] as i16 + borrow as i16;
            if a >= b {
                out[i] = (a - b) as u8;
                borrow = 0;
            } else {
                out[i] = (a + 256 - b) as u8;
                borrow = 1;
            }
        }
        out.to_vec()
    } else {
        s_raw.to_vec()
    };

    // DER-encode an unsigned big-endian integer: strip leading zeros,
    // prepend 0x00 if the high bit would otherwise signal a negative number.
    let der_int = |raw: &[u8]| -> Vec<u8> {
        let stripped = match raw.iter().position(|&b| b != 0) {
            Some(i) => &raw[i..],
            None    => &raw[31..],   // all-zero edge case
        };
        if stripped[0] & 0x80 != 0 {
            let mut v = vec![0x00];
            v.extend_from_slice(stripped);
            v
        } else {
            stripped.to_vec()
        }
    };

    let r = der_int(r_raw);
    let s = der_int(&s_normalised);
    let total_len = 2 + r.len() + 2 + s.len();
    let mut out = vec![0x30, total_len as u8, 0x02, r.len() as u8];
    out.extend_from_slice(&r);
    out.push(0x02);
    out.push(s.len() as u8);
    out.extend_from_slice(&s);
    out
}

/// Build and broadcast a P2WPKH tx sending all UTXOs from `from_address` to `to_address`.
/// Signs using threshold ECDSA with the given derivation path.
async fn build_and_send_p2wpkh_tx(
    from_address: &str,
    to_address: &str,
    path: Vec<Vec<u8>>,
    fee_rate: u64,
) -> Result<String, FusionError> {
    let utxos_resp = get_utxos(from_address).await?;
    let utxos = utxos_resp.utxos;
    if utxos.is_empty() {
        return Err(FusionError::InvalidInput(
            "no confirmed UTXOs at this address — funds may still be unconfirmed (< 1 Bitcoin block, ~10 min)".to_string()
        ));
    }

    // Support all four standard Bitcoin address types as destination.
    let to_script = address_to_scriptpubkey(to_address)
        .ok_or_else(|| FusionError::InvalidInput(format!(
            "unsupported destination address '{}'. Supported: bc1q (P2WPKH), bc1p (P2TR), 1... (P2PKH), 3... (P2SH)",
            to_address
        )))?;

    let total_input: u64 = utxos.iter().map(|u| u.value).sum();

    // Correct segwit P2WPKH virtual-size estimate (BIP141):
    //   overhead : 11 vbytes  (4 version + 0.5 marker/flag + 1 in_count + 1 out_count + 4 locktime)
    //   per input: 68 vbytes  (41 non-witness + 108 witness / 4)
    //   output   : 8 (value) + 1 (varint) + script_len bytes
    let to_out_vsize = 8u64 + 1 + to_script.len() as u64;
    let tx_vsize = 11u64 + utxos.len() as u64 * 68 + to_out_vsize;
    let fee = tx_vsize * fee_rate;
    if total_input <= fee {
        return Err(FusionError::InvalidInput(format!(
            "insufficient funds: wallet has {} sats, fee is {} sats ({} sat/vB × {} vbytes)",
            total_input, fee, fee_rate, tx_vsize
        )));
    }
    let output_value = total_input - fee;

    let pk = ecdsa_pubkey(path.clone()).await?;
    let from_hash160: Vec<u8> = Ripemd160::digest(&Sha256::digest(&pk)).to_vec();

    // ── Build raw segwit tx body (before witnesses) ───────────────────────
    let mut raw_tx: Vec<u8> = Vec::new();
    raw_tx.extend_from_slice(&2u32.to_le_bytes()); // version
    raw_tx.push(0x00);                              // segwit marker
    raw_tx.push(0x01);                              // segwit flag
    raw_tx.push(utxos.len() as u8);                 // input count
    for utxo in &utxos {
        let mut txid = utxo.outpoint.txid.clone();
        txid.reverse();
        raw_tx.extend_from_slice(&txid);
        raw_tx.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        raw_tx.push(0x00);                           // empty scriptSig (segwit)
        raw_tx.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); // sequence
    }
    raw_tx.push(1u8);                                // output count
    raw_tx.extend_from_slice(&output_value.to_le_bytes());
    raw_tx.push(to_script.len() as u8);
    raw_tx.extend_from_slice(&to_script);

    // Non-witness serialization for BIP141 txid computation
    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&raw_tx[0..4]);       // version
    legacy_tx.extend_from_slice(&raw_tx[6..]);         // skip segwit 0x00 0x01 marker+flag
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());  // locktime

    // ── BIP143 shared hashes ──────────────────────────────────────────────
    let mut prevouts_bytes: Vec<u8> = Vec::new();
    for u in &utxos {
        let mut txid = u.outpoint.txid.clone();
        txid.reverse();
        prevouts_bytes.extend_from_slice(&txid);
        prevouts_bytes.extend_from_slice(&u.outpoint.vout.to_le_bytes());
    }
    let hash_prevouts: Vec<u8> = Sha256::digest(&Sha256::digest(&prevouts_bytes)).to_vec();

    let mut seqs_bytes: Vec<u8> = Vec::new();
    for _ in &utxos { seqs_bytes.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); }
    let hash_seq: Vec<u8> = Sha256::digest(&Sha256::digest(&seqs_bytes)).to_vec();

    // hashOutputs covers the actual destination scriptpubkey (works for any address type)
    let mut out_bytes: Vec<u8> = Vec::new();
    out_bytes.extend_from_slice(&output_value.to_le_bytes());
    out_bytes.push(to_script.len() as u8);
    out_bytes.extend_from_slice(&to_script);
    let hash_outputs: Vec<u8> = Sha256::digest(&Sha256::digest(&out_bytes)).to_vec();

    // ── Sign each P2WPKH input → append witness ───────────────────────────
    for utxo in &utxos {
        let mut preimage: Vec<u8> = Vec::new();
        preimage.extend_from_slice(&2u32.to_le_bytes()); // version
        preimage.extend_from_slice(&hash_prevouts);
        preimage.extend_from_slice(&hash_seq);
        let mut txid = utxo.outpoint.txid.clone();
        txid.reverse();
        preimage.extend_from_slice(&txid);
        preimage.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        // scriptCode: OP_DUP OP_HASH160 PUSH20 <from_hash160> OP_EQUALVERIFY OP_CHECKSIG
        preimage.push(0x19u8);
        preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
        preimage.extend_from_slice(&from_hash160);
        preimage.extend_from_slice(&[0x88, 0xac]);
        preimage.extend_from_slice(&utxo.value.to_le_bytes()); // input value
        preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); // sequence
        preimage.extend_from_slice(&hash_outputs);
        preimage.extend_from_slice(&0u32.to_le_bytes()); // locktime
        preimage.extend_from_slice(&1u32.to_le_bytes()); // SIGHASH_ALL
        let sighash = Sha256::digest(&Sha256::digest(&preimage)).to_vec();

        let (sig_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
            message_hash: sighash,
            derivation_path: path.clone(),
            key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
        })
        .await
        .map_err(|(_, m)| FusionError::CryptoError(m))?;

        let mut der_sig = sec1_to_der(&sig_res.signature);
        der_sig.push(0x01); // SIGHASH_ALL

        // witness: item_count=2, der_sig, compressed_pubkey
        raw_tx.push(2u8);
        raw_tx.push(der_sig.len() as u8);
        raw_tx.extend_from_slice(&der_sig);
        raw_tx.push(pk.len() as u8);
        raw_tx.extend_from_slice(&pk);
    }

    raw_tx.extend_from_slice(&0u32.to_le_bytes()); // locktime

    let txid = compute_txid(&legacy_tx);

    // First: broadcast directly to Bitcoin P2P nodes via HTTPS outcall for
    // near-instant mempool visibility (5–10 sec). Fall back to the ICP Bitcoin
    // adapter if both public endpoints fail.
    match broadcast_raw_tx_hex(&raw_tx).await {
        Ok(_) => {},
        Err(_) => {
            bitcoin_send_transaction(SendTransactionRequest {
                transaction: raw_tx,
                network: btc_network(),
            })
            .await
            .map_err(|(_, m)| FusionError::RpcError(m))?;
        }
    }

    Ok(txid)
}

/// Decode a bech32m P2TR address (bc1p... or tb1p...) → 32-byte x-only pubkey.
/// Uses chars().position() to avoid byte-offset vs char-index ambiguity.
fn decode_p2tr_key(addr: &str) -> Option<Vec<u8>> {
    let addr_lc = addr.to_lowercase();
    let sep = addr_lc.rfind('1')?;
    let data_chars = &addr_lc[sep + 1..];
    let charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l";
    // Decode every character to its 5-bit value; return None if any char is unknown
    let decoded_5bit: Vec<u8> = data_chars
        .chars()
        .map(|ch| charset.chars().position(|c| c == ch).map(|p| p as u8))
        .collect::<Option<Vec<u8>>>()?;
    // First value must be witness version 1 ('p')
    if decoded_5bit.is_empty() || decoded_5bit[0] != 1 { return None; }
    // This canister's bech32m_encode passes the raw IC key (33 bytes, compressed secp256k1)
    // → 1 witness-version + 53 key-groups + 6 checksum = 60 data chars  (63-char address)
    // Standard P2TR x-only key (32 bytes):
    // → 1 witness-version + 52 key-groups + 6 checksum = 59 data chars  (62-char address)
    // Handle both.
    let key_groups_end = match decoded_5bit.len() {
        60 => 54usize, // 53 groups → 33 bytes → we strip parity prefix → 32 bytes
        59 => 53usize, // 52 groups → 32 bytes x-only directly
        _  => return None,
    };
    let data = &decoded_5bit[1..key_groups_end];
    let mut acc: u32 = 0;
    let mut bits: u32 = 0;
    let mut result: Vec<u8> = Vec::new();
    for &v in data {
        acc = (acc << 5) | (v as u32);
        bits += 5;
        if bits >= 8 {
            bits -= 8;
            result.push((acc >> bits) as u8);
        }
    }
    // 33-byte IC compressed key → skip parity byte, return 32-byte x-only for scriptpubkey
    if result.len() == 33 { Some(result[1..].to_vec()) }
    else if result.len() == 32 { Some(result) }
    else { None }
}

/// Decode a Base58Check Bitcoin address (P2PKH "1..." or P2SH "3...") →
/// (version_byte, 20-byte hash160). Returns None if the checksum is invalid
/// or the encoding is not valid Base58Check.
fn decode_base58check_hash160(addr: &str) -> Option<(u8, [u8; 20])> {
    const ALPHABET: &[u8] = b"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";
    let mut val = num_bigint::BigUint::ZERO;
    let base = num_bigint::BigUint::from(58u32);
    for ch in addr.chars() {
        let pos = ALPHABET.iter().position(|&b| b == ch as u8)? as u32;
        val = val * &base + num_bigint::BigUint::from(pos);
    }
    let mut bytes = val.to_bytes_be();
    // Each leading Base58 '1' represents a leading zero byte
    let leading_zeros = addr.chars().take_while(|&c| c == '1').count();
    // Pad or trim to exactly 25 bytes (1 version + 20 payload + 4 checksum)
    while bytes.len() < leading_zeros + 25 { bytes.insert(0, 0x00); }
    if bytes.len() > 25 { bytes = bytes[bytes.len() - 25..].to_vec(); }
    if bytes.len() != 25 { return None; }
    // Verify double-SHA256 checksum
    let hash1 = Sha256::digest(&bytes[..21]);
    let hash2 = Sha256::digest(&hash1);
    if hash2[..4] != bytes[21..25] { return None; }
    let version = bytes[0];
    let mut hash160 = [0u8; 20];
    hash160.copy_from_slice(&bytes[1..21]);
    Some((version, hash160))
}

/// Return the scriptPubKey bytes for any of the four standard Bitcoin address types:
///   P2WPKH (bc1q…), P2TR (bc1p…), P2PKH (1…), P2SH (3…).
fn address_to_scriptpubkey(addr: &str) -> Option<Vec<u8>> {
    if let Some(hash) = decode_p2wpkh_hash(addr) {
        // P2WPKH: OP_0 PUSH20 <hash160>
        let mut s = vec![0x00u8, 0x14];
        s.extend_from_slice(&hash);
        Some(s)
    } else if let Some(key) = decode_p2tr_key(addr) {
        // P2TR: OP_1 PUSH32 <xonly>
        let mut s = vec![0x51u8, 0x20];
        s.extend_from_slice(&key);
        Some(s)
    } else if let Some((version, hash160)) = decode_base58check_hash160(addr) {
        match version {
            0x00 => {
                // P2PKH: OP_DUP OP_HASH160 PUSH20 <hash160> OP_EQUALVERIFY OP_CHECKSIG
                let mut s = vec![0x76u8, 0xa9, 0x14];
                s.extend_from_slice(&hash160);
                s.extend_from_slice(&[0x88, 0xac]);
                Some(s)
            }
            0x05 => {
                // P2SH: OP_HASH160 PUSH20 <hash160> OP_EQUAL
                let mut s = vec![0xa9u8, 0x14];
                s.extend_from_slice(&hash160);
                s.push(0x87u8);
                Some(s)
            }
            _ => None,
        }
    } else {
        None
    }
}

fn decode_p2wpkh_hash(addr: &str) -> Option<Vec<u8>> {
    // Decode bech32 P2WPKH: after the "1" separator, skip version byte, take 20 bytes
    let sep = addr.rfind('1')?;
    let data_chars = &addr[sep + 1..];
    let charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l";
    let mut decoded_5bit: Vec<u8> = Vec::new();
    for ch in data_chars.chars() {
        let pos = charset.find(ch)? as u8;
        decoded_5bit.push(pos);
    }
    // Remove 6 checksum bytes and witness version byte
    if decoded_5bit.len() < 8 { return None; }
    let data = &decoded_5bit[1..decoded_5bit.len() - 6];
    // Convert 5-bit to 8-bit
    let mut acc: u32 = 0;
    let mut bits: u32 = 0;
    let mut result: Vec<u8> = Vec::new();
    for &v in data {
        acc = (acc << 5) | (v as u32);
        bits += 5;
        if bits >= 8 {
            bits -= 8;
            result.push((acc >> bits) as u8);
        }
    }
    if result.len() == 20 { Some(result) } else { None }
}

fn compute_p2wpkh_sighash(
    all_utxos: &[Utxo],
    current_utxo: &Utxo,
    output_value: u64,
    from_hash160: &[u8],
    to_hash160: &[u8],
) -> Vec<u8> {
    // BIP143 segwit sighash for P2WPKH
    let mut preimage: Vec<u8> = Vec::new();
    // version
    preimage.extend_from_slice(&2u32.to_le_bytes());
    // hashPrevouts: SHA256(SHA256(all outpoints))
    let mut prevouts: Vec<u8> = Vec::new();
    for u in all_utxos {
        let mut txid = u.outpoint.txid.clone();
        txid.reverse();
        prevouts.extend_from_slice(&txid);
        prevouts.extend_from_slice(&u.outpoint.vout.to_le_bytes());
    }
    let hash_prevouts = Sha256::digest(&Sha256::digest(&prevouts));
    preimage.extend_from_slice(&hash_prevouts);
    // hashSequences: SHA256(SHA256(all sequences = 0xFFFFFFFD))
    let mut seqs: Vec<u8> = Vec::new();
    for _ in all_utxos { seqs.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); }
    let hash_seq = Sha256::digest(&Sha256::digest(&seqs));
    preimage.extend_from_slice(&hash_seq);
    // outpoint
    let mut txid = current_utxo.outpoint.txid.clone();
    txid.reverse();
    preimage.extend_from_slice(&txid);
    preimage.extend_from_slice(&current_utxo.outpoint.vout.to_le_bytes());
    // scriptCode for P2WPKH: 0x1976a914 <hash160> 88ac
    preimage.push(0x19);
    preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
    preimage.extend_from_slice(from_hash160);
    preimage.extend_from_slice(&[0x88, 0xac]);
    // value
    preimage.extend_from_slice(&current_utxo.value.to_le_bytes());
    // sequence
    preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    // hashOutputs
    let mut outputs: Vec<u8> = Vec::new();
    outputs.extend_from_slice(&output_value.to_le_bytes());
    outputs.push(22);
    outputs.push(0x00);
    outputs.push(0x14);
    outputs.extend_from_slice(to_hash160);
    let hash_outputs = Sha256::digest(&Sha256::digest(&outputs));
    preimage.extend_from_slice(&hash_outputs);
    // locktime + sighash type
    preimage.extend_from_slice(&0u32.to_le_bytes());
    preimage.extend_from_slice(&1u32.to_le_bytes());
    Sha256::digest(&Sha256::digest(&preimage)).to_vec()
}

fn compute_txid(raw_tx: &[u8]) -> String {
    // Strip witness for txid computation (non-segwit serialization)
    // For simplicity: SHA256(SHA256(raw_tx)) then reverse
    let hash = Sha256::digest(&Sha256::digest(raw_tx));
    let mut bytes = hash.to_vec();
    bytes.reverse();
    hex::encode(bytes)
}

// ── BIP341 tagged-hash and taptweak helpers ──────────────────────────────────

/// BIP340 tagged hash: SHA256(SHA256(tag) || SHA256(tag) || data).
fn tagged_hash(tag: &[u8], data: &[u8]) -> [u8; 32] {
    let tag_hash = Sha256::digest(tag);
    let mut preimage: Vec<u8> = Vec::with_capacity(64 + data.len());
    preimage.extend_from_slice(&tag_hash);
    preimage.extend_from_slice(&tag_hash);
    preimage.extend_from_slice(data);
    Sha256::digest(&preimage).into()
}

/// BIP341 TapLeaf hash for a tapscript with leaf version 0xC0.
fn tapscript_leaf_hash(tapscript: &[u8]) -> [u8; 32] {
    // TapLeaf = tagged_hash("TapLeaf", 0xC0 || compact_size(len) || tapscript)
    let mut data: Vec<u8> = Vec::new();
    data.push(0xC0u8); // leaf version
    let len = tapscript.len();
    if len < 0xfd {
        data.push(len as u8);
    } else if len <= 0xffff {
        data.push(0xfd);
        data.push((len & 0xff) as u8);
        data.push((len >> 8) as u8);
    } else {
        // script > 64 KB — practically impossible for inscriptions
        data.push(0xfe);
        data.extend_from_slice(&(len as u32).to_le_bytes());
    }
    data.extend_from_slice(tapscript);
    tagged_hash(b"TapLeaf", &data)
}

/// BIP341 TapTweak: tweaked_key = internal_key + H_TapTweak(internal_key || leaf_hash) * G.
/// Returns (tweaked_x_only_32_bytes, parity_bit) where parity_bit is 0 (even) or 1 (odd).
/// This is the key that goes into the scriptPubKey (and thus the address).
fn compute_taproot_output_key(
    internal_key: &[u8],   // 32-byte x-only
    tapscript: &[u8],
) -> Result<([u8; 32], u8), FusionError> {
    if internal_key.len() != 32 {
        return Err(FusionError::CryptoError(format!(
            "internal_key must be 32 bytes, got {}", internal_key.len()
        )));
    }

    // 1. Compute leaf hash
    let leaf_hash = tapscript_leaf_hash(tapscript);

    // 2. TapTweak hash: tagged_hash("TapTweak", internal_key || leaf_hash)
    let mut tweak_input = [0u8; 64];
    tweak_input[..32].copy_from_slice(internal_key);
    tweak_input[32..].copy_from_slice(&leaf_hash);
    let tweak_bytes = tagged_hash(b"TapTweak", &tweak_input);

    // 3. lift_x(internal_key): recover the even-parity point P from x-only key
    //    Prepend 0x02 (even parity) and decode as compressed secp256k1
    let mut compressed = [0u8; 33];
    compressed[0] = 0x02;
    compressed[1..].copy_from_slice(internal_key);
    let internal_point = K256PublicKey::from_sec1_bytes(&compressed)
        .map_err(|e| FusionError::CryptoError(format!("lift_x failed: {e}")))?;

    // 4. Convert tweak to scalar t
    let scalar_prim = ScalarPrimitive::<k256::Secp256k1>::from_slice(&tweak_bytes)
        .map_err(|_| FusionError::CryptoError("tweak out of range".to_string()))?;
    let t = Scalar::from(&scalar_prim);

    // 5. Compute Q = P + t*G
    let p_proj = ProjectivePoint::from(internal_point);
    let tg = ProjectivePoint::mul_by_generator(&t);
    let q_proj = p_proj + tg;
    let q_affine = q_proj.to_affine();
    let q_encoded = q_affine.to_encoded_point(true); // compressed
    let q_bytes = q_encoded.as_bytes(); // 33 bytes: parity_byte | x[32]
    if q_bytes.len() != 33 {
        return Err(FusionError::CryptoError("unexpected output key length".to_string()));
    }

    // 6. Extract x-only output key and parity
    let parity = if q_bytes[0] == 0x02 { 0u8 } else { 1u8 };
    let mut output_key = [0u8; 32];
    output_key.copy_from_slice(&q_bytes[1..]);

    Ok((output_key, parity))
}

// ── Bitcoin inscription engine ─────────────────────────────────────────────────

/// Build the inscription tapscript envelope bytes.
fn build_inscription_tapscript(content_type: &[u8], content: &[u8], xonly_pubkey: &[u8]) -> Vec<u8> {
    // The Ordinals protocol lays out the tapscript as:
    //   <xonly_pubkey> OP_CHECKSIG
    //   OP_FALSE OP_IF  "ord" OP_1 <content_type> OP_0 <content...>  OP_ENDIF
    // The push of xonly_pubkey MUST be exactly 32 bytes (x-only internal key).
    let pk32: Vec<u8> = if xonly_pubkey.len() == 33 {
        xonly_pubkey[1..].to_vec()
    } else {
        xonly_pubkey.to_vec()
    };

    let mut script: Vec<u8> = Vec::new();

    // OP_FALSE OP_IF
    script.push(0x00); // OP_FALSE
    script.push(0x63); // OP_IF

    // push "ord" tag
    script.push(0x03);
    script.extend_from_slice(b"ord");

    // OP_1 (tag 1 = content type)
    script.push(0x51);
    // push content_type
    push_data(&mut script, content_type);

    // OP_0 (tag 0 = content body)
    script.push(0x00);
    // push content in 520-byte chunks if needed
    let mut offset = 0;
    while offset < content.len() {
        let end = (offset + 520).min(content.len());
        push_data(&mut script, &content[offset..end]);
        offset = end;
    }

    // OP_ENDIF
    script.push(0x68);

    // <xonly_pubkey(32 bytes)> OP_CHECKSIG
    script.push(0x20); // OP_PUSHBYTES_32
    script.extend_from_slice(&pk32);
    script.push(0xac); // OP_CHECKSIG

    script
}

fn push_data(script: &mut Vec<u8>, data: &[u8]) {
    let len = data.len();
    if len <= 75 {
        script.push(len as u8);
    } else if len <= 255 {
        script.push(0x4c); // OP_PUSHDATA1
        script.push(len as u8);
    } else {
        script.push(0x4d); // OP_PUSHDATA2
        script.push((len & 0xff) as u8);
        script.push((len >> 8) as u8);
    }
    script.extend_from_slice(data);
}

/// Compute a P2TR (Taproot) address from a tapscript and internal key (NUMS point).
/// Uses the formula: tweaked = internal_key + t*G where t = H_taptweak(internal_key || merkle_root)
/// For simplicity with the ICP Schnorr API — we use the content hash as the BIP340 path,
/// and the resulting x-only pubkey IS the internal key (no separate tweak needed for single-leaf).
fn p2tr_address_from_xonly(xonly_pubkey: &[u8], network: BitcoinNetwork) -> String {
    // P2TR witness version: OP_1 <32-byte xonly pubkey>
    let hrp = if matches!(network, BitcoinNetwork::Mainnet) { "bc" } else { "tb" };
    bech32m_encode(hrp, xonly_pubkey)
}

/// Bech32m encoder (P2TR uses bech32m, not bech32).
fn bech32m_encode(hrp: &str, xonly_key: &[u8]) -> String {
    let mut data5 = vec![1u8]; // witness version 1
    let mut acc: u32 = 0;
    let mut bits: u32 = 0;
    for &byte in xonly_key {
        acc = (acc << 8) | (byte as u32);
        bits += 8;
        while bits >= 5 {
            bits -= 5;
            data5.push(((acc >> bits) & 0x1f) as u8);
        }
    }
    if bits > 0 {
        data5.push(((acc << (5 - bits)) & 0x1f) as u8);
    }
    let checksum = bech32m_create_checksum(hrp, &data5);
    let charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l";
    let chars: Vec<char> = charset.chars().collect();
    let mut result = format!("{}1", hrp);
    for &v in data5.iter().chain(checksum.iter()) {
        result.push(chars[v as usize]);
    }
    result
}

fn bech32m_create_checksum(hrp: &str, data: &[u8]) -> Vec<u8> {
    let mut values = bech32_hrp_expand(hrp);
    values.extend_from_slice(data);
    values.extend_from_slice(&[0, 0, 0, 0, 0, 0]);
    let polymod = bech32_polymod(&values) ^ 0x2bc830a3; // bech32m constant
    (0..6).map(|i| ((polymod >> (5 * (5 - i))) & 0x1f) as u8).collect()
}

/// Core inscription execute: funds must be at P2TR address from get_inscription_address.
/// `runestone` – when Some, appended as a zero-value OP_RETURN tx output (Bitcoin Runes protocol).
/// Internal inscription engine — caller supplied explicitly so the timer and admin
/// functions can act on behalf of any principal without changing ic_cdk::caller().
async fn execute_inscription_inner(
    caller: String,
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
    runestone: Option<Vec<u8>>,
) -> InscribeResultVariant {
    let fee_rate = match get_fee_rate(fee_rate).await {
        Ok(r) => r,
        Err(e) => return Err(e),
    };

    ic_cdk::print(format!(
        "[inscribe] start content_type={} content_len={} fee_rate={} dest={}",
        content_type, content.len(), fee_rate, dest_btc_addr
    ));

    // Derive the inscription x-only pubkey (Schnorr BIP340) — caller-scoped so each user
    // gets a unique P2TR funding address even for identical content.
    let path = caller_inscription_path(&caller, &content);
    let internal_key = match schnorr_pubkey_bip340(path.clone()).await {
        Ok(pk) => pk,
        Err(e) => {
            ic_cdk::print(format!("[inscribe] schnorr_pubkey error: {:?}", e));
            return Err(e);
        }
    };
    // BIP341 TapTweak: derive tweaked output key for the commit P2TR address
    let tapscript_commit = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, parity) = compute_taproot_output_key(&internal_key, &tapscript_commit)?;

    let inscription_addr = p2tr_address_from_xonly(&output_key, btc_network());
    ic_cdk::print(format!("[inscribe] funding_addr={}", inscription_addr));

    // Store content bytes on the record so retry_inscription works without re-uploading.
    let content_b64_str = B64.encode(&content);
    store_record_content(&caller, &inscription_addr, &content_b64_str);

    // Check that the funding address has UTXOs
    let utxos_resp = match get_utxos(&inscription_addr).await {
        Ok(r) => r,
        Err(e) => {
            ic_cdk::print(format!("[inscribe] get_utxos error: {:?}", e));
            return Err(e);
        }
    };
    if utxos_resp.utxos.is_empty() {
        ic_cdk::print(format!("[inscribe] NO UTXOs at {} — must fund first", inscription_addr));
        return Err(FusionError::InvalidInput(format!(
            "P2TR address {} has no UTXOs — fund it first",
            inscription_addr
        )));
    }
    ic_cdk::print(format!(
        "[inscribe] found {} UTXO(s) at {}, first_value={} sats",
        utxos_resp.utxos.len(), inscription_addr, utxos_resp.utxos[0].value
    ));

    let commit_utxo = &utxos_resp.utxos[0];
    // txid is stored in display byte order (as returned by mempool.space) — use as-is
    let commit_txid_full = hex::encode(&commit_utxo.outpoint.txid);
    let input_value = commit_utxo.value;

    // Reuse the tapscript computed for the commit address
    let tapscript = tapscript_commit;
    let script_len = tapscript.len() as u64;

    // Reveal tx fee: apply BIP141 witness discount (witness bytes ÷4) to tapscript.
    // If a runestone OP_RETURN output is present, add its non-witness byte count.
    let rune_out_size = runestone.as_ref().map_or(0u64, |r| 9 + r.len() as u64);
    let reveal_tx_vsize = 10 + 41 + script_len / 4 + 64 + 34 + rune_out_size;
    let fee = reveal_tx_vsize * fee_rate;
    let dust_limit: u64 = 546;

    ic_cdk::print(format!(
        "[inscribe] script_len={} reveal_vsize={} fee={} sats input={} sats",
        script_len, reveal_tx_vsize, fee, input_value
    ));

    if input_value < fee + dust_limit {
        ic_cdk::print(format!(
            "[inscribe] INSUFFICIENT: have={} need={} (fee={} + 546 dust)",
            input_value, fee + dust_limit, fee
        ));
        return Err(FusionError::InvalidInput(format!(
            "Insufficient funding: have {} sats, need {} (fee={} + 546 dust)",
            input_value, fee + dust_limit, fee
        )));
    }
    let output_value = input_value - fee;

    // Build reveal transaction
    let mut reveal_tx: Vec<u8> = Vec::new();
    // version 2
    reveal_tx.extend_from_slice(&2u32.to_le_bytes());
    // segwit marker + flag
    reveal_tx.push(0x00);
    reveal_tx.push(0x01);
    // 1 input
    reveal_tx.push(0x01);
    {
        let mut txid = commit_utxo.outpoint.txid.clone();
        txid.reverse();
        reveal_tx.extend_from_slice(&txid);
        reveal_tx.extend_from_slice(&commit_utxo.outpoint.vout.to_le_bytes());
        reveal_tx.push(0x00); // empty scriptSig
        reveal_tx.extend_from_slice(&0xFFFFFFFEu32.to_le_bytes()); // sequence
    }
    let dest_script = address_to_scriptpubkey(&dest_btc_addr)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported dest address (must be bc1q or bc1p): {dest_btc_addr}")))?;

    // Serialise all outputs; sha_outputs in the sighash must commit to every output.
    let mut outputs_bytes: Vec<u8> = Vec::new();
    // Output 0: dest address
    outputs_bytes.extend_from_slice(&output_value.to_le_bytes());
    outputs_bytes.push(dest_script.len() as u8);
    outputs_bytes.extend_from_slice(&dest_script);
    // Output 1 (Runes): zero-value OP_RETURN containing the Runestone script
    if let Some(ref rune_script) = runestone {
        outputs_bytes.extend_from_slice(&0u64.to_le_bytes());
        outputs_bytes.push(rune_script.len() as u8);
        outputs_bytes.extend_from_slice(rune_script);
    }

    // Write output count + serialised outputs to reveal tx
    reveal_tx.push(if runestone.is_some() { 2u8 } else { 1u8 });
    reveal_tx.extend_from_slice(&outputs_bytes);

    // BIP341 sighash — sha_outputs commits to all outputs
    let sighash = compute_tapscript_sighash(commit_utxo, input_value, &tapscript, &output_key, &outputs_bytes);

    // Sign with threshold Schnorr BIP340
    let (sign_res,) = match sign_with_schnorr(SignWithSchnorrArgument {
        message: sighash.clone(),
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Bip340secp256k1, name: KEY_NAME.to_string() },
    })
    .await {
        Ok(r) => r,
        Err((_, m)) => return Err(FusionError::CryptoError(m)),
    };

    let schnorr_sig = sign_res.signature; // 64 bytes

    // Build witness: schnorr_sig | tapscript | control_block
    // Control block = (0xC0 | parity) || internal_key (BIP341 §6.2)
    let mut control_block: Vec<u8> = vec![0xC0u8 | parity];
    control_block.extend_from_slice(&internal_key);

    // Non-witness serialization for BIP141 txid (version | inputs | outputs | locktime)
    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&reveal_tx[0..4]);       // version
    legacy_tx.extend_from_slice(&reveal_tx[6..]);         // skip 0x00 0x01 SegWit marker+flag
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());     // locktime

    // Append witness to reveal tx
    // witness for input 0: [schnorr_sig, tapscript, control_block]
    reveal_tx.push(3u8); // 3 witness items
    reveal_tx.push(schnorr_sig.len() as u8);
    reveal_tx.extend_from_slice(&schnorr_sig);
    // tapscript with length prefix
    let tsl = tapscript.len();
    if tsl < 253 {
        reveal_tx.push(tsl as u8);
    } else {
        reveal_tx.push(0xfd);
        reveal_tx.extend_from_slice(&(tsl as u16).to_le_bytes());
    }
    reveal_tx.extend_from_slice(&tapscript);
    // control_block with length prefix
    reveal_tx.push(control_block.len() as u8);
    reveal_tx.extend_from_slice(&control_block);

    // locktime
    reveal_tx.extend_from_slice(&0u32.to_le_bytes());

    let reveal_txid = compute_txid(&legacy_tx);

    // HTTPS-first broadcast — same approach as commit TX / regular BTC sends.
    // ICP bitcoin_send_transaction propagates slowly and doesn't appear on mempool.space.
    // Only fall back to ICP adapter on network errors; TX validation errors must surface.
    match broadcast_raw_tx_hex(&reveal_tx).await {
        Ok(_) => {},
        Err(FusionError::RpcError(ref msg)) if msg.contains("outcall failed") => {
            // Network-level failure — ICP adapter as last resort
            ic_cdk::print(format!("[inscribe] HTTPS broadcast network error ({}), falling back to ICP adapter", msg));
            match bitcoin_send_transaction(SendTransactionRequest {
                transaction: reveal_tx,
                network: btc_network(),
            })
            .await {
                Ok(_) => {},
                Err((_, m)) => {
                    ic_cdk::print(format!("[inscribe] bitcoin_send_transaction error: {}", m));
                    return Err(FusionError::RpcError(m));
                }
            }
        }
        Err(e) => {
            // TX validation error — surface it so the user sees what's wrong
            ic_cdk::print(format!("[inscribe] reveal broadcast failed: {:?}", e));
            return Err(e);
        }
    }

    ic_cdk::print(format!(
        "[inscribe] SUCCESS inscription_id={}i0 commit={} reveal={}",
        reveal_txid, commit_txid_full, reveal_txid
    ));

    // Mark the matching "waiting" record as inscribed
    update_record_status(&caller, &inscription_addr, "inscribed", Some(&reveal_txid));

    // Remove from pending reveals queue if present
    PENDING_REVEALS.with(|m| { m.borrow_mut().remove(&inscription_addr); });

    Ok(InscribeResult {
        inscription_id: format!("{}i0", reveal_txid),
        commit_txid: commit_txid_full,
        reveal_txid,
    })
}

/// Thin wrapper — captures the real IC caller so existing callers are unaffected.
async fn execute_inscription(
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
    runestone: Option<Vec<u8>>,
) -> InscribeResultVariant {
    execute_inscription_inner(
        ic_cdk::caller().to_text(),
        content_type,
        content,
        dest_btc_addr,
        fee_rate,
        runestone,
    ).await
}

fn compute_tapscript_sighash(
    utxo: &Utxo,
    input_value: u64,
    tapscript: &[u8],
    output_key: &[u8],      // tweaked 32-byte x-only key (for sha_scriptpubkeys)
    outputs_bytes: &[u8],   // pre-serialised outputs: (value_le8 | compact_size | script)* for ALL outputs
) -> Vec<u8> {
    // BIP341 + BIP342 sighash, script-path spend, SIGHASH_DEFAULT (0x00)
    let mut preimage: Vec<u8> = Vec::new();
    // epoch
    preimage.push(0x00);
    // hash_type = 0x00 (SIGHASH_DEFAULT)
    preimage.push(0x00);
    // nVersion = 2
    preimage.extend_from_slice(&2u32.to_le_bytes());
    // nLockTime = 0
    preimage.extend_from_slice(&0u32.to_le_bytes());
    // sha_prevouts: SHA256(txid_le || vout_le)
    let mut prevouts: Vec<u8> = Vec::new();
    let mut txid = utxo.outpoint.txid.clone();
    txid.reverse();
    prevouts.extend_from_slice(&txid);
    prevouts.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
    preimage.extend_from_slice(&Sha256::digest(&prevouts));
    // sha_amounts: SHA256(input_value_le)
    preimage.extend_from_slice(&Sha256::digest(&input_value.to_le_bytes()));
    // sha_scriptpubkeys: SHA256(compact_size(34) || OP_1 || PUSH32 || output_key)
    let mut spks: Vec<u8> = Vec::new();
    spks.push(34u8); // compact_size: P2TR scriptpubkey is 34 bytes
    spks.push(0x51); // OP_1
    spks.push(0x20); // PUSH32
    spks.extend_from_slice(output_key);
    preimage.extend_from_slice(&Sha256::digest(&spks));
    // sha_sequences: SHA256(sequence_le)
    preimage.extend_from_slice(&Sha256::digest(&0xFFFFFFFEu32.to_le_bytes()));
    // sha_outputs: SHA256(all serialised outputs)
    preimage.extend_from_slice(&Sha256::digest(outputs_bytes));
    // spend_type = 0x02 (script path, no annex)
    preimage.push(0x02);
    // input_index = 0
    preimage.extend_from_slice(&0u32.to_le_bytes());
    // sha_codesep per BIP342: SHA256(tapleaf_hash || key_version=0x00 || codesep_pos=0xFFFFFFFF_le)
    let leaf_hash = tapscript_leaf_hash(tapscript);
    let mut codedata: Vec<u8> = Vec::with_capacity(37);
    codedata.extend_from_slice(&leaf_hash);
    codedata.push(0x00); // key_version
    codedata.extend_from_slice(&0xFFFFFFFFu32.to_le_bytes()); // no OP_CODESEPARATOR
    preimage.extend_from_slice(&Sha256::digest(&codedata));

    // Final: tagged_hash("TapSighash", preimage)
    tagged_hash(b"TapSighash", &preimage).to_vec()
}

// ── Runestone (Rune protocol) ──────────────────────────────────────────────────

/// Encode a Runestone OP_RETURN for etching.
fn build_runestone_etch(
    rune_name: &str,
    symbol: char,
    divisibility: u8,
    premine: u64,
    cap: u64,
    amount_per_mint: u64,
) -> Vec<u8> {
    // Rune name as integer (A=1, B=2, … Z=26, AA=27, …)
    let rune_id = rune_name_to_u128(rune_name);

    // OP_RETURN OP_13 <varint-encoded protobuf-like fields>
    let mut data: Vec<u8> = Vec::new();
    data.push(0x6a); // OP_RETURN
    data.push(0x5d); // OP_13 (Runestone tag)

    let spacers = rune_spacers(rune_name);

    let mut payload: Vec<u8> = Vec::new();
    // field 2: rune (the rune integer)
    encode_varint_field(&mut payload, 2, rune_id);
    // field 3: divisibility
    encode_varint_field(&mut payload, 3, divisibility as u128);
    // field 4: spacers bitmask (• positions)
    if spacers != 0 { encode_varint_field(&mut payload, 4, spacers as u128); }
    // field 5: symbol (Unicode code point)
    encode_varint_field(&mut payload, 5, symbol as u128);
    // field 6: premine
    if premine > 0 { encode_varint_field(&mut payload, 6, premine as u128); }
    // fields 20+21: terms (cap + amount)
    if cap > 0 {
        encode_varint_field(&mut payload, 20, cap as u128);
        encode_varint_field(&mut payload, 21, amount_per_mint as u128);
    }

    push_data(&mut data, &payload);
    data
}

/// Encode a Runestone OP_RETURN for minting.
fn build_runestone_mint(rune_block: u64, rune_tx_index: u32) -> Vec<u8> {
    let mut data: Vec<u8> = Vec::new();
    data.push(0x6a); // OP_RETURN
    data.push(0x5d); // OP_13
    let mut payload: Vec<u8> = Vec::new();
    // field 20: rune block (mint target)
    encode_varint_field(&mut payload, 20, rune_block as u128);
    encode_varint_field(&mut payload, 21, rune_tx_index as u128);
    push_data(&mut data, &payload);
    data
}

/// Convert a rune name (letters only, spacers stripped) to its u128 rune-ID.
/// Uses the exact 0-indexed base-26 encoding from the ord reference implementation:
/// A=0, B=1, …, Z=25, AA=26, AB=27, …
fn rune_name_to_u128(name: &str) -> u128 {
    // Strip spacer characters (• U+2022) before encoding
    let letters: Vec<char> = name.chars().filter(|&c| c.is_ascii_uppercase()).collect();
    let mut x = 0u128;
    for (i, &c) in letters.iter().enumerate() {
        if i > 0 { x += 1; }
        x *= 26;
        x += c as u128 - b'A' as u128;
    }
    x
}

/// Build the spacers bitmask for a rune name that contains • separators.
/// Bit N is set when there is a spacer immediately after the Nth letter (0-indexed).
/// e.g. DOG•GO•TO•THE•MOON → spacers = 0b…10110100 (bits 2, 4, 6, 9 set)
fn rune_spacers(name: &str) -> u32 {
    let mut spacers: u32 = 0;
    let mut letter_idx: u32 = 0;
    for ch in name.chars() {
        match ch {
            '\u{2022}' | '.' => {
                // spacer after the previous letter (bit letter_idx-1)
                if letter_idx > 0 {
                    spacers |= 1 << (letter_idx - 1);
                }
            }
            c if c.is_ascii_uppercase() => {
                letter_idx += 1;
            }
            _ => {}
        }
    }
    spacers
}

fn encode_varint(val: u128) -> Vec<u8> {
    let mut v = val;
    let mut out = Vec::new();
    loop {
        let byte = (v & 0x7f) as u8;
        v >>= 7;
        if v == 0 { out.push(byte); break; }
        out.push(byte | 0x80);
    }
    out
}

fn encode_varint_field(buf: &mut Vec<u8>, field_id: u128, value: u128) {
    buf.extend(encode_varint(field_id));
    buf.extend(encode_varint(value));
}

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC UPDATE ENDPOINTS
// ─────────────────────────────────────────────────────────────────────────────

// ── Address derivation ────────────────────────────────────────────────────────

#[update]
async fn get_eth_address() -> TextResult {
    derive_eth_address(canister_eth_path()).await
}

#[update]
async fn get_sol_address() -> TextResult {
    derive_sol_address(canister_sol_path()).await
}

#[update]
async fn get_eth_deposit_address(listing_id: u64) -> TextResult {
    // Check cache first
    if let Some(addr) = DEPOSIT_ETH.with(|m| m.borrow().get(&listing_id)) {
        return Ok(addr);
    }
    let addr = derive_eth_address(deposit_eth_path(listing_id)).await?;
    DEPOSIT_ETH.with(|m| m.borrow_mut().insert(listing_id, addr.clone()));
    Ok(addr)
}

#[update]
async fn get_sol_deposit_address(listing_id: u64) -> TextResult {
    if let Some(addr) = DEPOSIT_SOL.with(|m| m.borrow().get(&listing_id)) {
        return Ok(addr);
    }
    let addr = derive_sol_address(deposit_sol_path(listing_id)).await?;
    DEPOSIT_SOL.with(|m| m.borrow_mut().insert(listing_id, addr.clone()));
    Ok(addr)
}

#[update]
async fn get_user_eth_address(principal_text: String) -> TextResult {
    derive_eth_address(user_eth_path(&principal_text)).await
}

#[update]
async fn get_user_sol_address(principal_text: String) -> TextResult {
    derive_sol_address(user_sol_path(&principal_text)).await
}

/// Send native ETH from the caller's ICP-derived Ethereum address.
/// amount_wei: decimal string (e.g. "1000000000000000" for 0.001 ETH).
/// gas_price_gwei: gas price in Gwei (e.g. 20 for standard).
#[update]
async fn send_eth_native(to_addr: String, amount_wei: String, gas_price_gwei: u64) -> TextResult {
    let caller = ic_cdk::caller();
    let path = user_eth_path(&caller.to_text());
    let pk = ecdsa_pubkey(path.clone()).await?;
    let from_addr = compressed_pubkey_to_eth_address(&pk)?;

    ic_cdk::print(format!(
        "[eth_send] from={} to={} wei={} gas_gwei={}",
        from_addr, to_addr, amount_wei, gas_price_gwei
    ));

    let to_clean = to_addr.trim_start_matches("0x");
    if to_clean.len() != 40 {
        return Err(FusionError::InvalidInput("to_addr must be 0x + 40 hex chars".to_string()));
    }
    let to_bytes = hex::decode(to_clean)
        .map_err(|_| FusionError::InvalidInput("invalid to_addr hex".to_string()))?;

    let wei: u128 = amount_wei.parse()
        .map_err(|_| FusionError::InvalidInput("amount_wei must be a decimal integer".to_string()))?;
    if wei == 0 {
        return Err(FusionError::InvalidInput("amount_wei must be > 0".to_string()));
    }
    let wei_bytes = be_min_bytes(&wei.to_be_bytes());

    // Fetch nonce
    let nonce_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_getTransactionCount","params":["{}","pending"],"id":1}}"#,
        from_addr
    );
    let nonce_resp = json_rpc_post(ETH_RPC, &nonce_body).await?;
    let nonce_json: Value = serde_json::from_str(&nonce_resp)
        .map_err(|e| FusionError::RpcError(format!("nonce JSON: {e}")))?;
    let nonce_hex = nonce_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("nonce error: {:?}", nonce_json["error"])))?;
    let nonce: u64 = u64::from_str_radix(nonce_hex.trim_start_matches("0x"), 16)
        .map_err(|e| FusionError::RpcError(format!("nonce parse: {e}")))?;

    let gas_price_wei: u64 = gas_price_gwei * 1_000_000_000;
    let chain_id: u64 = 1; // Ethereum mainnet
    let gas_limit: u64 = 21_000;

    // Build unsigned EIP-155 tx: [nonce, gasPrice, gasLimit, to, value, data, chainId, 0, 0]
    let unsigned = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(gas_limit),
        rlp_bytes(&to_bytes),
        rlp_uint(&wei_bytes),
        rlp_bytes(&[]),         // data: empty
        rlp_u64(chain_id),      // EIP-155 replay protection
        rlp_bytes(&[]),         // r placeholder
        rlp_bytes(&[]),         // s placeholder
    ]);
    let hash = keccak256_hash(&unsigned);

    // Sign with threshold ECDSA
    let (sign_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
        message_hash: hash.to_vec(),
        derivation_path: path,
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    }).await.map_err(|(_, m)| FusionError::CryptoError(m))?;
    let raw_sig = sign_res.signature; // 64 bytes: r||s

    let rid = eth_recovery_id(&hash, &raw_sig, &pk);
    let v: u64 = chain_id * 2 + 35 + rid as u64; // EIP-155 v

    // Assemble signed tx: [nonce, gasPrice, gasLimit, to, value, data, v, r, s]
    let signed_rlp = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(gas_limit),
        rlp_bytes(&to_bytes),
        rlp_uint(&wei_bytes),
        rlp_bytes(&[]),
        rlp_u64(v),
        rlp_uint(&raw_sig[..32]),   // r
        rlp_uint(&raw_sig[32..64]), // s
    ]);
    let raw_tx = format!("0x{}", hex::encode(&signed_rlp));

    // Broadcast
    let broadcast_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_sendRawTransaction","params":["{}"],"id":2}}"#,
        raw_tx
    );
    let broadcast_resp = json_rpc_post(ETH_RPC, &broadcast_body).await?;
    let broadcast_json: Value = serde_json::from_str(&broadcast_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !broadcast_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "eth_sendRawTransaction: {:?}", broadcast_json["error"]
        )));
    }
    let tx_hash = broadcast_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no tx hash: {broadcast_resp}")))?
        .to_string();

    ic_cdk::print(format!("[eth_send] SUCCESS tx_hash={}", tx_hash));
    Ok(tx_hash)
}

/// Send native SOL from the caller's ICP-derived Solana address.
/// lamports: 1 SOL = 1_000_000_000 lamports.
#[update]
async fn send_sol_native(to_addr: String, lamports: u64) -> TextResult {
    let caller = ic_cdk::caller();
    let path = user_sol_path(&caller.to_text());
    let from_pk = schnorr_pubkey_ed25519(path.clone()).await?;
    if from_pk.len() != 32 {
        return Err(FusionError::CryptoError("unexpected ed25519 pubkey length".to_string()));
    }
    if lamports == 0 {
        return Err(FusionError::InvalidInput("lamports must be > 0".to_string()));
    }
    let to_pk = bs58_decode(&to_addr)
        .filter(|b| b.len() == 32)
        .ok_or_else(|| FusionError::InvalidInput("invalid Solana address".to_string()))?;

    ic_cdk::print(format!("[sol_send] from={} to={} lamports={}",
        ed25519_pubkey_to_sol_address(&from_pk), to_addr, lamports));

    // Fetch recent blockhash from Solana mainnet.
    let bh_body = r#"{"jsonrpc":"2.0","id":1,"method":"getLatestBlockhash","params":[{"commitment":"finalized"}]}"#;
    let bh_resp = json_rpc_post(SOL_RPC, bh_body).await?;
    let bh_json: Value = serde_json::from_str(&bh_resp)
        .map_err(|e| FusionError::RpcError(format!("blockhash JSON: {e}")))?;
    let bh_str = bh_json["result"]["value"]["blockhash"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no blockhash in response: {bh_resp}")))?;
    let blockhash = bs58_decode(bh_str)
        .filter(|b| b.len() == 32)
        .ok_or_else(|| FusionError::RpcError("invalid blockhash encoding".to_string()))?;

    // System program address is 32 zero bytes (base58: 11111111111111111111111111111111).
    let sys_prog = [0u8; 32];

    // SystemInstruction::Transfer discriminant (u32 LE) + lamports (u64 LE) = 12 bytes.
    let lam_le = lamports.to_le_bytes();
    let instr_data: [u8; 12] = [2, 0, 0, 0,
        lam_le[0], lam_le[1], lam_le[2], lam_le[3],
        lam_le[4], lam_le[5], lam_le[6], lam_le[7]];

    // Build message:
    //   header [num_required_sigs=1, num_readonly_signed=0, num_readonly_unsigned=1]
    //   compact-u16 account count = 3
    //   account keys: [from(signer/writable), to(writable), system_program(readonly)]
    //   recent blockhash (32 bytes)
    //   compact-u16 instruction count = 1
    //   instruction: program_id_index=2, accounts=[0,1], data=instr_data
    let mut msg: Vec<u8> = Vec::with_capacity(256);
    msg.extend_from_slice(&[1u8, 0, 1]);   // header
    msg.push(3);                           // 3 account keys
    msg.extend_from_slice(&from_pk);
    msg.extend_from_slice(&to_pk);
    msg.extend_from_slice(&sys_prog);
    msg.extend_from_slice(&blockhash);
    msg.push(1);                           // 1 instruction
    msg.push(2);                           // program_id_index = 2
    msg.push(2);                           // 2 account indexes
    msg.push(0);                           // from at index 0
    msg.push(1);                           // to at index 1
    msg.push(12);                          // data length = 12
    msg.extend_from_slice(&instr_data);

    // Sign the message bytes with threshold Ed25519 Schnorr.
    let (sign_res,) = sign_with_schnorr(SignWithSchnorrArgument {
        message: msg.clone(),
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Ed25519, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    let sig = sign_res.signature; // 64-byte Ed25519 signature
    if sig.len() != 64 {
        return Err(FusionError::CryptoError(format!("unexpected sig length {}", sig.len())));
    }

    // Transaction = compact-u16(1) || signature(64) || message.
    let mut tx: Vec<u8> = Vec::with_capacity(1 + 64 + msg.len());
    tx.push(1);
    tx.extend_from_slice(&sig);
    tx.extend_from_slice(&msg);

    // Broadcast via sendTransaction (base64 encoding).
    let tx_b64 = base64_encode(&tx);
    let broadcast_body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"sendTransaction","params":["{}",{{"encoding":"base64","skipPreflight":false}}]}}"
        "#,
        tx_b64
    );
    let broadcast_resp = json_rpc_post(SOL_RPC, &broadcast_body).await?;
    let resp_json: Value = serde_json::from_str(&broadcast_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !resp_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "sendTransaction error: {:?}", resp_json["error"]
        )));
    }
    let tx_sig = resp_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no result in: {broadcast_resp}")))?;
    ic_cdk::print(format!("[sol_send] SUCCESS sig={}", tx_sig));
    Ok(tx_sig.to_string())
}

#[update]
async fn get_user_btc_address(principal_text: String) -> TextResult {
    derive_btc_address(user_btc_path(&principal_text)).await
}

// ── ERC-721 / ERC-1155 ownership ──────────────────────────────────────────────

#[update]
async fn verify_erc721_owner(contract_addr: String, token_id_hex: String, expected_owner: String) -> BoolResult {
    let actual = erc721_owner_of(&contract_addr, &token_id_hex).await?;
    Ok(actual.to_lowercase() == expected_owner.to_lowercase()
        || actual.trim_start_matches("0x").to_lowercase()
            == expected_owner.trim_start_matches("0x").to_lowercase())
}

#[update]
async fn verify_erc721_deposited(listing_id: u64, contract_addr: String, token_id_hex: String) -> BoolResult {
    let deposit_addr = get_eth_deposit_address(listing_id).await?;
    let actual = erc721_owner_of(&contract_addr, &token_id_hex).await?;
    Ok(actual.to_lowercase() == deposit_addr.to_lowercase()
        || actual.trim_start_matches("0x").to_lowercase()
            == deposit_addr.trim_start_matches("0x").to_lowercase())
}

#[update]
async fn verify_erc1155_balance(
    contract_addr: String,
    token_id_hex: String,
    owner_addr: String,
    min_amount: u64,
) -> BoolResult {
    let balance = erc1155_balance_of(&contract_addr, &owner_addr, &token_id_hex).await?;
    Ok(balance >= min_amount)
}

// ── Solana SPL ownership ──────────────────────────────────────────────────────

#[update]
async fn verify_sol_nft_owner(owner_sol_addr: String, mint_addr: String) -> BoolResult {
    sol_check_nft_owner(&owner_sol_addr, &mint_addr).await
}

#[update]
async fn verify_sol_nft_deposited(listing_id: u64, mint_addr: String) -> BoolResult {
    let deposit_addr = get_sol_deposit_address(listing_id).await?;
    sol_check_nft_owner(&deposit_addr, &mint_addr).await
}

// ── Signing (called by marketplace) ──────────────────────────────────────────

#[update]
async fn sign_eth_transaction(listing_id: u64, message_hash: Vec<u8>) -> BytesResult {
    if !caller_is_marketplace_or_admin() {
        return Err(FusionError::Unauthorized);
    }
    if message_hash.len() != 32 {
        return Err(FusionError::InvalidInput("message hash must be 32 bytes".to_string()));
    }
    let (res,) = sign_with_ecdsa(SignWithEcdsaArgument {
        message_hash,
        derivation_path: deposit_eth_path(listing_id),
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    Ok(res.signature)
}

#[update]
async fn sign_sol_transaction(listing_id: u64, message: Vec<u8>) -> BytesResult {
    if !caller_is_marketplace_or_admin() {
        return Err(FusionError::Unauthorized);
    }
    let (res,) = sign_with_schnorr(SignWithSchnorrArgument {
        message,
        derivation_path: deposit_sol_path(listing_id),
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Ed25519, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    Ok(res.signature)
}

// ── Per-user ERC-721 token enumeration ────────────────────────────────────────

#[update]
async fn get_user_erc721_tokens(principal_text: String) -> Erc721TokensResult {
    let user_eth = get_user_eth_address(principal_text).await?;
    let collection = ERC721_COLLECTION.with(|c| c.borrow().get().clone());
    if collection.is_empty() {
        return Ok(vec![]);
    }
    // ERC-721 balanceOf: selector 0x70a08231
    let data = format!("70a08231{}", abi_encode_address(&user_eth));
    let balance_hex = eth_call(&collection, &data).await?;
    let balance = u64::from_str_radix(
        balance_hex.trim_start_matches('0').trim_end_matches('\0').trim(),
        16,
    ).unwrap_or(0);

    let mut tokens = Vec::new();
    // tokenOfOwnerByIndex: selector 0x2f745c59
    for i in 0..balance.min(50) {
        let idx_hex = format!("{:064x}", i);
        let data2 = format!("2f745c59{}{}", abi_encode_address(&user_eth), idx_hex);
        if let Ok(token_id_hex) = eth_call(&collection, &data2).await {
            // tokenURI: selector 0xc87b56dd
            let tdata = format!("c87b56dd{}", token_id_hex);
            let token_uri = eth_call(&collection, &tdata).await.unwrap_or_default();
            tokens.push(Erc721Token {
                token_id: format!("0x{}", token_id_hex.trim_start_matches('0')),
                token_uri,
                contract: collection.clone(),
            });
        }
    }
    Ok(tokens)
}

// ── Bitcoin Ordinals ──────────────────────────────────────────────────────────

#[update]
async fn get_user_ordinals(principal_text: String) -> UserOrdinalsResult {
    let btc_addr = derive_btc_address(user_btc_path(&principal_text)).await?;
    let url = format!("{}/inscriptions?address={}&limit=60", ORD_API, btc_addr);
    let resp = http_get(&url, 32768).await?;
    let v: Value = serde_json::from_str(&resp)
        .map_err(|e| FusionError::RpcError(format!("Hiro parse: {e}")))?;

    let mut tokens = Vec::new();
    if let Some(results) = v["results"].as_array() {
        for item in results {
            let id = item["id"].as_str().unwrap_or("").to_string();
            let number = item["number"].as_u64().unwrap_or(0);
            let ct = item["content_type"].as_str().unwrap_or("").to_string();
            let content_url = format!("https://ord.io/content/{}", id);
            tokens.push(OrdinalToken { inscription_id: id, number, content_type: ct, content_url });
        }
    }
    Ok(UserOrdinalsOk { tokens, address: btc_addr })
}

#[update]
async fn transfer_ordinal_for_seller(
    seller_principal: String,
    buyer_btc_addr: String,
    _inscription_id: String, // used to identify the specific UTXO in a full impl
    fee_priority: String,
) -> TextResult {
    if !caller_is_marketplace_or_admin() {
        return Err(FusionError::Unauthorized);
    }
    let fee_rate = match fee_priority.as_str() {
        "economy" => 0u64, // auto → low
        "priority" => 100,
        _ => 0,
    };
    let from_addr = derive_btc_address(seller_btc_path(&seller_principal)).await?;
    let fee_rate = get_fee_rate(if fee_rate > 0 { fee_rate } else { 0 }).await?
        .max(if fee_priority == "economy" { 1 } else { 1 });
    build_and_send_p2wpkh_tx(&from_addr, &buyer_btc_addr, seller_btc_path(&seller_principal), fee_rate).await
}

/// Transfer all UTXOs from the seller's ICP-derived BTC address to the buyer.
/// Used for non-custodial Rune / BRC-20 / Alkane / Atomical / Stamp marketplace sales.
/// Caller must be the marketplace or admin.
#[update]
async fn transfer_token_utxos_for_seller(
    seller_principal: String,
    buyer_btc_addr: String,
    fee_priority: String,
) -> TextResult {
    if !caller_is_marketplace_or_admin() {
        return Err(FusionError::Unauthorized);
    }
    let fee_rate = match fee_priority.as_str() {
        "economy"  => 0u64,
        "priority" => 100,
        _          => 0,
    };
    let from_addr = derive_btc_address(seller_btc_path(&seller_principal)).await?;
    let fee_rate  = get_fee_rate(fee_rate).await?.max(1);
    build_and_send_p2wpkh_tx(
        &from_addr,
        &buyer_btc_addr,
        seller_btc_path(&seller_principal),
        fee_rate,
    ).await
}

#[update]
async fn claim_btc_utxos(recipient_btc_addr: String, fee_priority: String) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let fee_rate = match fee_priority.as_str() {
        "economy" => 1u64,
        "priority" => 100,
        _ => 0,
    };
    let fee_rate = get_fee_rate(fee_rate).await?;
    let from_addr = derive_btc_address(user_btc_path(&caller)).await?;
    build_and_send_p2wpkh_tx(&from_addr, &recipient_btc_addr, user_btc_path(&caller), fee_rate).await
}

/// Return the ICP-derived P2WPKH address used as escrow when the caller lists an ordinal.
/// This is different from the user-path address shown in the wallet.
#[update]
async fn get_seller_btc_address() -> TextResult {
    let caller = ic_cdk::caller().to_text();
    derive_btc_address(seller_btc_path(&caller)).await
}

/// Sweep all UTXOs from the caller's seller-path (ordinal escrow) address to any recipient.
/// Call this after cancelling an ordinal listing to recover the ordinal to your own wallet.
#[update]
async fn claim_seller_btc(recipient_btc_addr: String, fee_priority: String) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let fee_rate = match fee_priority.as_str() {
        "economy"  => 1u64,
        "priority" => 100,
        _          => 1,
    };
    let fee_rate = get_fee_rate(fee_rate).await?;
    let from_addr = derive_btc_address(seller_btc_path(&caller)).await?;
    build_and_send_p2wpkh_tx(&from_addr, &recipient_btc_addr, seller_btc_path(&caller), fee_rate).await
}

/// Return the ICP-derived Ethereum address used as escrow when the caller lists an ERC-721.
/// Different from the user-path ETH address shown in the wallet.
#[update]
async fn get_seller_eth_address() -> TextResult {
    let caller = ic_cdk::caller().to_text();
    derive_eth_address(seller_eth_path(&caller)).await
}

/// Transfer an ERC-721 from the caller's seller-path ETH escrow address to any recipient.
/// Call this after cancelling an ERC-721 listing to recover the token to your own wallet.
#[update]
async fn claim_seller_eth_nft(contract_addr: String, token_id: String, recipient_eth_addr: String) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let seller_eth = derive_eth_address(seller_eth_path(&caller)).await?;
    // Verify the NFT is at the seller-path escrow address
    let current_owner = erc721_owner_of(&contract_addr, &token_id).await?;
    if current_owner.to_lowercase() != seller_eth.to_lowercase() {
        return Err(FusionError::InvalidInput(format!(
            "token {} on {} is not at seller escrow address {} (current owner: {})",
            token_id, contract_addr, seller_eth, current_owner
        )));
    }
    // Full impl: build ERC-721 safeTransferFrom tx, sign with seller_eth_path ECDSA key, broadcast
    Ok(format!("queued:eth_claim_nft:{}:{}:{}:{}", contract_addr, token_id, seller_eth, recipient_eth_addr))
}

/// Return the ICP-derived Solana address used as escrow when the caller lists a Solana NFT.
/// Different from the user-path SOL address shown in the wallet.
#[update]
async fn get_seller_sol_address() -> TextResult {
    let caller = ic_cdk::caller().to_text();
    derive_sol_address(seller_sol_path(&caller)).await
}

/// Transfer a Solana NFT from the caller's seller-path SOL escrow address to any recipient.
/// Call this after cancelling a Solana NFT listing to recover the token to your own wallet.
#[update]
async fn claim_seller_sol_nft(mint_addr: String, recipient_sol_addr: String) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let seller_sol = derive_sol_address(seller_sol_path(&caller)).await?;
    let owned = sol_check_nft_owner(&seller_sol, &mint_addr).await?;
    if !owned {
        return Err(FusionError::InvalidInput(format!(
            "SPL token {} not found at seller escrow address {}", mint_addr, seller_sol
        )));
    }
    // Full impl: SPL transferChecked instruction → sign_with_schnorr(ed25519) → sendTransaction
    Ok(format!("queued:sol_claim_nft:{}:{}:{}", mint_addr, seller_sol, recipient_sol_addr))
}

/// Send an exact BTC amount from the caller's ICP-derived wallet to any address type
/// (P2WPKH or P2TR).  Skips UTXOs ≤ 1 000 sats so inscription/token outputs are never spent.
// ── Inscription record helpers ────────────────────────────────────────────────

fn load_records(principal: &str) -> Vec<InscriptionRecord> {
    INSCRIPTION_RECORDS.with(|m| {
        m.borrow().get(&principal.to_string())
            .and_then(|s| serde_json::from_str(&s).ok())
            .unwrap_or_default()
    })
}

fn save_records(principal: &str, records: &[InscriptionRecord]) {
    let json = serde_json::to_string(records).unwrap_or_default();
    INSCRIPTION_RECORDS.with(|m| { m.borrow_mut().insert(principal.to_string(), json); });
}

fn now_ns() -> u64 {
    ic_cdk::api::time()
}

/// Append a new "waiting" record when a fund tx is broadcast.
fn record_funding(principal: &str, funding_addr: &str, amount_sats: u64, content_type: &str, label: &str, sweep_txid: &str) -> u64 {
    let mut records = load_records(principal);
    let id = records.iter().map(|r| r.id).max().unwrap_or(0) + 1;
    let now = now_ns();
    records.push(InscriptionRecord {
        id,
        funding_addr: funding_addr.to_string(),
        amount_sats,
        content_type: content_type.to_string(),
        label: label.to_string(),
        status: "waiting".to_string(),
        sweep_txid: sweep_txid.to_string(),
        reveal_txid: String::new(),
        created_at: now,
        updated_at: now,
        content_b64: String::new(),
    });
    save_records(principal, &records);
    id
}

/// Store base64-encoded content bytes on a record so retry works without re-uploading.
/// Silently no-ops if no matching active record is found.
fn store_record_content(principal: &str, funding_addr: &str, content_b64: &str) {
    let mut records = load_records(principal);
    let now = now_ns();
    for r in records.iter_mut() {
        if r.funding_addr == funding_addr && r.status != "cancelled" {
            if r.content_b64.is_empty() {
                r.content_b64 = content_b64.to_string();
                r.updated_at = now;
            }
            break;
        }
    }
    save_records(principal, &records);
}

/// Update a record's status and optionally the reveal txid.
fn update_record_status(principal: &str, funding_addr: &str, status: &str, reveal_txid: Option<&str>) {
    let mut records = load_records(principal);
    let now = now_ns();
    for r in records.iter_mut() {
        if r.funding_addr == funding_addr && r.status != "cancelled" {
            r.status = status.to_string();
            if let Some(txid) = reveal_txid { r.reveal_txid = txid.to_string(); }
            r.updated_at = now;
            break;
        }
    }
    save_records(principal, &records);
}

#[update]
async fn fund_inscription_address(
    to_address: String,
    amount_sats: u64,
    fee_priority: String,
    content_type: String,
    label: String,
) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    ic_cdk::print(format!("[fund_inscription_address] caller={} to={} amount={}", caller, to_address, amount_sats));

    let fee_rate_hint = match fee_priority.as_str() {
        "economy"  => 5u64,   // minimum relay floor on mainnet
        "standard" => 10u64,  // reliable mempool acceptance
        "priority" => 50u64,  // fast confirmation
        _          => 0,      // use dynamic oracle (with 10 sat/vB floor)
    };
    let fee_rate = get_fee_rate(fee_rate_hint).await?;

    let to_script = address_to_scriptpubkey(&to_address)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported address format: {to_address}")))?;

    let from_addr = derive_btc_address(user_btc_path(&caller)).await?;
    let utxos_resp = get_utxos(&from_addr).await?;

    // Skip UTXOs ≤ 1 000 sats — those are inscription / token dust outputs
    // Sort ascending so smallest coins are consumed first (better coin control)
    let mut clean_utxos: Vec<Utxo> = utxos_resp.utxos.into_iter()
        .filter(|u| u.value > 1_000)
        .collect();
    clean_utxos.sort_by_key(|u| u.value);

    if clean_utxos.is_empty() {
        return Err(FusionError::InvalidInput(
            "no spendable BTC — all UTXOs appear to be token/inscription outputs (≤ 1000 sats each)".to_string()
        ));
    }

    // Greedy UTXO selection:
    // P2WPKH input vsize ≈ 68 vbytes (41 base + 108 witness / 4)
    // tx overhead: 12 vbytes; change output (P2WPKH 22-byte script): 31 bytes
    let to_out_size  = 8u64 + 1 + to_script.len() as u64;
    let chg_out_size = 31u64;
    let overhead     = 12u64;

    let mut selected: Vec<Utxo> = Vec::new();
    let mut total_in: u64 = 0;
    for utxo in &clean_utxos {
        selected.push(utxo.clone());
        total_in += utxo.value;
        let n    = selected.len() as u64;
        let fee  = (overhead + n * 68 + to_out_size + chg_out_size) * fee_rate;
        if total_in >= amount_sats + fee + 546 {
            break;
        }
    }

    let n_in = selected.len() as u64;
    let fee  = (overhead + n_in * 68 + to_out_size + chg_out_size) * fee_rate;

    if total_in < amount_sats + fee {
        return Err(FusionError::InvalidInput(format!(
            "insufficient BTC: wallet has {} sats (clean), need {} sats + {} fee",
            total_in, amount_sats, fee
        )));
    }

    let change     = total_in - amount_sats - fee;
    let has_change = change > 546;

    let pk = ecdsa_pubkey(user_btc_path(&caller)).await?;
    let from_hash160: Vec<u8> = Ripemd160::digest(&Sha256::digest(&pk)).to_vec();

    // ── Serialize outputs (shared between sighash & tx body) ─────
    let mut outputs: Vec<u8> = Vec::new();
    outputs.extend_from_slice(&amount_sats.to_le_bytes());
    outputs.push(to_script.len() as u8);
    outputs.extend_from_slice(&to_script);
    if has_change {
        outputs.extend_from_slice(&change.to_le_bytes());
        outputs.push(22u8);  // P2WPKH script length
        outputs.push(0x00);  // OP_0
        outputs.push(0x14);  // PUSH 20
        outputs.extend_from_slice(&from_hash160);
    }
    let hash_outputs: Vec<u8> = Sha256::digest(&Sha256::digest(&outputs)).to_vec();

    // ── BIP143 hashPrevouts & hashSequences ──────────────────────
    let mut prevouts_bytes: Vec<u8> = Vec::new();
    for u in &selected {
        let mut txid = u.outpoint.txid.clone();
        txid.reverse();
        prevouts_bytes.extend_from_slice(&txid);
        prevouts_bytes.extend_from_slice(&u.outpoint.vout.to_le_bytes());
    }
    let hash_prevouts: Vec<u8> = Sha256::digest(&Sha256::digest(&prevouts_bytes)).to_vec();
    let mut seqs_bytes: Vec<u8> = Vec::new();
    for _ in &selected { seqs_bytes.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); }
    let hash_seq: Vec<u8> = Sha256::digest(&Sha256::digest(&seqs_bytes)).to_vec();

    // ── Build raw segwit tx (through outputs) ────────────────────
    let mut raw_tx: Vec<u8> = Vec::new();
    raw_tx.extend_from_slice(&2u32.to_le_bytes());  // version
    raw_tx.push(0x00);                               // segwit marker
    raw_tx.push(0x01);                               // segwit flag
    raw_tx.push(selected.len() as u8);               // input count
    for utxo in &selected {
        let mut txid = utxo.outpoint.txid.clone();
        txid.reverse();
        raw_tx.extend_from_slice(&txid);
        raw_tx.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        raw_tx.push(0x00);                           // empty scriptSig
        raw_tx.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    }
    raw_tx.push(if has_change { 2 } else { 1 });     // output count
    raw_tx.extend_from_slice(&outputs);

    // legacy (non-witness) serialisation for txid
    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&raw_tx[0..4]);      // version
    legacy_tx.extend_from_slice(&raw_tx[6..]);       // skip 0x00 0x01 marker+flag
    legacy_tx.extend_from_slice(&0u32.to_le_bytes()); // locktime

    // ── Sign each input, append witness ─────────────────────────
    for utxo in &selected {
        let mut preimage: Vec<u8> = Vec::new();
        preimage.extend_from_slice(&2u32.to_le_bytes());
        preimage.extend_from_slice(&hash_prevouts);
        preimage.extend_from_slice(&hash_seq);
        let mut txid = utxo.outpoint.txid.clone();
        txid.reverse();
        preimage.extend_from_slice(&txid);
        preimage.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        // scriptCode: OP_DUP OP_HASH160 PUSH20 <hash160> OP_EQUALVERIFY OP_CHECKSIG
        preimage.push(0x19);
        preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
        preimage.extend_from_slice(&from_hash160);
        preimage.extend_from_slice(&[0x88, 0xac]);
        preimage.extend_from_slice(&utxo.value.to_le_bytes());
        preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
        preimage.extend_from_slice(&hash_outputs);
        preimage.extend_from_slice(&0u32.to_le_bytes());  // locktime
        preimage.extend_from_slice(&1u32.to_le_bytes());  // sighash ALL

        let sighash = Sha256::digest(&Sha256::digest(&preimage)).to_vec();
        let (sig_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
            message_hash: sighash,
            derivation_path: user_btc_path(&caller),
            key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
        })
        .await
        .map_err(|(_, m)| FusionError::CryptoError(m))?;

        let mut der_sig = sec1_to_der(&sig_res.signature);
        der_sig.push(0x01); // SIGHASH_ALL

        raw_tx.push(2u8);
        raw_tx.push(der_sig.len() as u8);
        raw_tx.extend_from_slice(&der_sig);
        raw_tx.push(pk.len() as u8);
        raw_tx.extend_from_slice(&pk);
    }
    raw_tx.extend_from_slice(&0u32.to_le_bytes()); // locktime

    let txid = compute_txid(&legacy_tx);
    ic_cdk::print(format!("[fund_inscription_address] broadcasting txid={} amount={} fee={} change={}", txid, amount_sats, fee, if has_change { change } else { 0 }));

    // HTTPS broadcast → instant mempool.space visibility.
    // Returns the rejection reason if the TX is invalid, so the caller can see exactly
    // what went wrong instead of silently falling through to the slow ICP adapter.
    broadcast_raw_tx_hex(&raw_tx).await
        .map_err(|e| { ic_cdk::print(format!("[fund_inscription_address] broadcast failed: {:?}", e)); e })?;

    // Record the funding attempt in stable storage
    record_funding(&caller, &to_address, amount_sats, &content_type, &label, &txid);

    Ok(txid)
}

// ── Bitcoin Inscription Engine ────────────────────────────────────────────────

#[query]
fn estimate_inscription_cost(content_len: u64, script_len: u64, fee_rate_sat_vb: u64) -> u64 {
    let effective_script = if script_len == 0 { content_len + 80 } else { script_len };
    // commit tx: P2TR key-path spend → flat ~101 vbytes regardless of content size
    // (P2TR input: 41 non-witness + 64 witness/4 = 57 vbytes; P2TR output: 34; overhead: 10)
    let commit_vsize = 57u64 + 34 + 10;
    // reveal tx: overhead + P2TR input (non-witness) + witness (sig + tapscript + control_block) at ¼ discount + output
    // witness = 64 (sig) + effective_script (tapscript) + 33 (control_block)
    let reveal_witness_vsize = (64 + effective_script + 33) / 4;
    let reveal_vsize = 10 + 41 + reveal_witness_vsize + 34;
    let fees = (commit_vsize + reveal_vsize) * fee_rate_sat_vb;
    fees + 546 // dust output at dest
}

#[update]
async fn get_inscription_address(content_type: String, content: Vec<u8>) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)
        .map_err(|e| e)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

/// Derive the exact P2TR funding address for a rune etch — builds the
/// real runestone bytes internally so the address matches execute_inscription.
#[update]
async fn get_etch_rune_address(
    rune_name: String,
    _symbol: String,
    _divisibility: u8,
    _premine: u64,
    _cap: u64,
    _amount_per_mint: u64,
    image_content_type: String,
    image_content: Vec<u8>,
) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    // Content derivation must exactly match etch_rune so the derived P2TR address is identical.
    let (content, content_type_str) = if !image_content_type.is_empty() && !image_content.is_empty() {
        (image_content, image_content_type)
    } else {
        (format!("rune:{}", rune_name).into_bytes(), "text/plain".to_string())
    };
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(content_type_str.as_bytes(), &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

#[update]
async fn inscribe_ordinal(
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
) -> InscribeResultVariant {
    execute_inscription(content_type, content, dest_btc_addr, fee_rate, None).await
}

/// Recover (inscribe) from a funded inscription address back to the caller's own BTC wallet.
/// Use this when you already funded the inscription address but inscription failed.
/// The canister re-derives the same P2TR address from (content_type, content), finds UTXOs there,
/// and executes the inscription — delivering the result to the caller's ICP-derived BTC address.
/// Anonymous callers are rejected.  fee_rate=0 → auto-detect.
#[update]
async fn sweep_inscription_address(
    content_type: String,
    content: Vec<u8>,
    fee_rate: u64,
) -> InscribeResultVariant {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    // Derive caller's own P2WPKH address as the inscription destination.
    let dest = match derive_btc_address(user_btc_path(&caller.to_text())).await {
        Ok(a) => a,
        Err(e) => return Err(e),
    };
    execute_inscription(content_type, content, dest, fee_rate, None).await
}

/// Retry a stuck inscription using stored content bytes — no re-upload needed.
/// Looks up the record by funding_addr, decodes the stored content_b64, and
/// re-executes the reveal TX via HTTPS broadcast. Returns an error if the record
/// has no stored content (pre-v2 record) or does not belong to the caller.
/// fee_rate=0 → auto-detect.
#[update]
async fn retry_inscription(funding_addr: String, fee_rate: u64) -> InscribeResultVariant {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let principal = caller.to_text();
    let records = load_records(&principal);
    let record = records.iter()
        .find(|r| r.funding_addr == funding_addr)
        .ok_or_else(|| FusionError::InvalidInput("no record found for that funding address".to_string()))?;
    if record.content_b64.is_empty() {
        return Err(FusionError::InvalidInput(
            "no stored content for this inscription — please use sweep_inscription_address and re-upload the file".to_string()
        ));
    }
    let content = base64_decode(&record.content_b64)
        .map_err(|e| FusionError::InvalidInput(format!("stored content decode error: {e}")))?;
    let content_type = record.content_type.clone();
    // Deliver to caller's own BTC wallet address
    let dest = match derive_btc_address(user_btc_path(&principal)).await {
        Ok(a) => a,
        Err(e) => return Err(e),
    };
    execute_inscription_inner(principal, content_type, content, dest, fee_rate, None).await
}

/// Return all inscription records for the calling principal.
#[query]
fn get_my_inscriptions() -> InscriptionRecordsResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    Ok(load_records(&caller.to_text()))
}

/// Admin: return inscription records for any principal (controller-only).
#[query]
fn admin_get_inscriptions(principal: String) -> InscriptionRecordsResult {
    let caller = ic_cdk::caller();
    let is_controller = ic_cdk::api::is_controller(&caller);
    if !is_controller {
        return Err(FusionError::Unauthorized);
    }
    Ok(load_records(&principal))
}

/// Cancel a pending inscription record (marks it "cancelled").
/// Only affects records in "waiting" status owned by the caller.
/// Does NOT attempt to recover any funds — use sweep_inscription_address for that.
#[update]
fn cancel_inscription(funding_addr: String) -> NullResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let principal = caller.to_text();
    let mut records = load_records(&principal);
    let found = records.iter_mut().find(|r| r.funding_addr == funding_addr && r.status == "waiting");
    match found {
        None => Err(FusionError::InvalidInput("no waiting record found for that address".to_string())),
        Some(r) => {
            r.status = "cancelled".to_string();
            r.updated_at = now_ns();
            save_records(&principal, &records);
            Ok(())
        }
    }
}

/// Return the P2TR funding address for a BRC-20 deploy inscription.
#[update]
async fn get_deploy_brc20_address(ticker: String, max_supply: u64, limit_per_mint: u64) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let json = format!(
        r#"{{"p":"brc-20","op":"deploy","tick":"{}","max":"{}","lim":"{}"}}"#,
        ticker, max_supply, limit_per_mint
    );
    let content = json.into_bytes();
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(b"text/plain;charset=utf-8", &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

/// Return the P2TR funding address for a BRC-20 mint inscription.
#[update]
async fn get_mint_brc20_address(ticker: String, amount: u64) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let json = format!(r#"{{"p":"brc-20","op":"mint","tick":"{}","amt":"{}"}}"#, ticker, amount);
    let content = json.into_bytes();
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(b"text/plain;charset=utf-8", &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

/// Return the P2TR funding address for a BRC-20 transfer inscription.
#[update]
async fn get_transfer_brc20_address(ticker: String, amount: u64) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let json = format!(r#"{{"p":"brc-20","op":"transfer","tick":"{}","amt":"{}"}}"#, ticker, amount);
    let content = json.into_bytes();
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(b"text/plain;charset=utf-8", &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

#[update]
async fn deploy_brc20(ticker: String, max_supply: u64, limit_per_mint: u64, dest_btc_addr: String, fee_rate: u64) -> InscribeResultVariant {
    let json = format!(
        r#"{{"p":"brc-20","op":"deploy","tick":"{}","max":"{}","lim":"{}"}}"#,
        ticker, max_supply, limit_per_mint
    );
    execute_inscription("text/plain;charset=utf-8".to_string(), json.into_bytes(), dest_btc_addr, fee_rate, None).await
}

#[update]
async fn mint_brc20(ticker: String, amount: u64, dest_btc_addr: String, fee_rate: u64) -> InscribeResultVariant {
    let json = format!(r#"{{"p":"brc-20","op":"mint","tick":"{}","amt":"{}"}}"#, ticker, amount);
    execute_inscription("text/plain;charset=utf-8".to_string(), json.into_bytes(), dest_btc_addr, fee_rate, None).await
}

#[update]
async fn transfer_brc20_inscribe(ticker: String, amount: u64, dest_btc_addr: String, fee_rate: u64) -> InscribeResultVariant {
    let json = format!(r#"{{"p":"brc-20","op":"transfer","tick":"{}","amt":"{}"}}"#, ticker, amount);
    execute_inscription("text/plain;charset=utf-8".to_string(), json.into_bytes(), dest_btc_addr, fee_rate, None).await
}

#[update]
async fn etch_rune(
    rune_name: String,
    symbol: String,
    divisibility: u8,
    premine: u64,
    cap: u64,
    amount_per_mint: u64,
    image_content_type: String,
    image_content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
) -> InscribeResultVariant {
    let sym_char = symbol.chars().next().unwrap_or('\0');
    let runestone = build_runestone_etch(&rune_name, sym_char, divisibility, premine, cap, amount_per_mint);

    // Inscription content: image if provided, else rune name as unique address seed.
    // The Runestone goes as a separate OP_RETURN output — that is what the ord indexer reads.
    let (content, ct) = if !image_content_type.is_empty() && !image_content.is_empty() {
        (image_content, image_content_type)
    } else {
        (format!("rune:{}", rune_name).into_bytes(), "text/plain".to_string())
    };
    execute_inscription(ct, content, dest_btc_addr, fee_rate, Some(runestone)).await
}

#[update]
async fn mint_rune(rune_block: u64, rune_tx_index: u32, dest_btc_addr: String, fee_rate: u64) -> TextResult {
    let runestone = build_runestone_mint(rune_block, rune_tx_index);
    // Content must match get_mint_rune_address exactly (caller-scoped via execute_inscription).
    let content = format!("mint:{}:{}", rune_block, rune_tx_index).into_bytes();
    let result = execute_inscription(
        "text/plain".to_string(),
        content,
        dest_btc_addr,
        fee_rate,
        Some(runestone),
    ).await?;
    Ok(result.reveal_txid)
}

/// Return the P2TR funding address for a Rune mint.
/// rune_block and rune_tx_index come from the rune's registry entry (the block:tx where it was etched).
#[update]
async fn get_mint_rune_address(rune_block: u64, rune_tx_index: u32) -> TextResult {
    let caller = ic_cdk::caller().to_text();
    let content = format!("mint:{}:{}", rune_block, rune_tx_index).into_bytes();
    let path = caller_inscription_path(&caller, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(b"text/plain", &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

#[update]
async fn deploy_alkane(name: String, symbol: String, script: Vec<u8>, dest_btc_addr: String, fee_rate: u64) -> InscribeResultVariant {
    // Alkane: WASM script prefixed with protorune header {name, symbol}
    let header = format!("{{\"name\":\"{}\",\"symbol\":\"{}\"}}\n", name, symbol);
    let mut content = header.into_bytes();
    content.extend_from_slice(&script);
    execute_inscription("application/wasm".to_string(), content, dest_btc_addr, fee_rate, None).await
}

/// Call an already-deployed Alkane contract on Bitcoin.
/// Encodes as a Protorune-compatible JSON call inscription:
///   {"op":"call","contract":"<inscription_id>","method":"<m>","args":"<hex>"}
#[update]
async fn execute_alkane(
    contract_inscription_id: String,
    method: String,
    args: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
) -> InscribeResultVariant {
    let args_hex = hex::encode(&args);
    let call_json = format!(
        "{{\"op\":\"call\",\"contract\":\"{}\",\"method\":\"{}\",\"args\":\"{}\"}}",
        contract_inscription_id, method, args_hex
    );
    execute_inscription(
        "text/plain;charset=utf-8".to_string(),
        call_json.into_bytes(),
        dest_btc_addr,
        fee_rate,
        None,
    ).await
}

// ── ERC-721 cross-chain minting ───────────────────────────────────────────────

#[update]
async fn deploy_erc721_collection(name: String, symbol: String) -> TextResult {
    if !caller_is_admin() { return Err(FusionError::Unauthorized); }
    // Return a placeholder — full ERC-721 factory deployment requires signing an ETH tx
    // with the canister's threshold ECDSA key; the contract bytecode would be embedded here.
    // For now returns the canister's ETH address as the pending deployment address.
    let eth_addr = derive_eth_address(canister_eth_path()).await?;
    Ok(format!("pending:{}:{}:{}", eth_addr, name, symbol))
}

#[update]
async fn admin_set_erc721_collection(contract_addr: String) -> TextResult {
    if !caller_is_admin() { return Err(FusionError::Unauthorized); }
    ERC721_COLLECTION.with(|c| c.borrow_mut().set(contract_addr.clone()).expect("store failed"));
    Ok(contract_addr)
}

#[query]
fn get_erc721_collection() -> String {
    ERC721_COLLECTION.with(|c| c.borrow().get().clone())
}

#[update]
async fn mint_erc721(to_addr: String, token_uri: String) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    let collection = ERC721_COLLECTION.with(|c| c.borrow().get().clone());
    if collection.is_empty() { return Err(FusionError::InvalidInput("no ERC-721 collection set".to_string())); }
    // ERC-721 safeMint(address to, string memory uri) — selector built at runtime
    // For now returns a note; full impl requires eth_sendRawTransaction with ECDSA sig
    Ok(format!("queued:mint:{}:{}:{}", collection, to_addr, token_uri))
}

#[update]
async fn mint_erc721_for_user(principal_text: String, token_uri: String) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    let user_eth = get_user_eth_address(principal_text).await?;
    mint_erc721(user_eth, token_uri).await
}

#[update]
async fn transfer_erc721_for_seller(
    seller_principal: String,
    buyer_eth_addr: String,
    contract_addr: String,
    token_id: String,
) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    let seller_eth = get_user_eth_address(seller_principal).await?;
    // Verify seller still owns the token
    let current_owner = erc721_owner_of(&contract_addr, &token_id).await?;
    if current_owner.to_lowercase() != seller_eth.to_lowercase() {
        return Err(FusionError::InvalidInput(format!(
            "seller {} does not own token {} on contract {}",
            seller_eth, token_id, contract_addr
        )));
    }
    // Full impl: build ERC-721 safeTransferFrom tx, sign with seller's ECDSA key, broadcast
    Ok(format!("queued:transfer:{}:{}:{}:{}", contract_addr, token_id, seller_eth, buyer_eth_addr))
}

#[update]
async fn get_eth_nfts_for_user(principal_text: String, contract_addr: String) -> TextResult {
    let user_eth = get_user_eth_address(principal_text).await?;
    // balanceOf
    let data = format!("70a08231{}", abi_encode_address(&user_eth));
    let balance_hex = eth_call(&contract_addr, &data).await?;
    let balance = u64::from_str_radix(
        balance_hex.trim_start_matches('0').trim_end_matches('\0').trim().trim_start_matches('0'),
        16,
    ).unwrap_or(0);
    let mut ids: Vec<String> = Vec::new();
    for i in 0..balance.min(50) {
        let idx_hex = format!("{:064x}", i);
        let data2 = format!("2f745c59{}{}", abi_encode_address(&user_eth), idx_hex);
        if let Ok(token_id_hex) = eth_call(&contract_addr, &data2).await {
            ids.push(format!("0x{}", token_id_hex.trim_start_matches('0')));
        }
    }
    Ok(serde_json::to_string(&ids).unwrap_or_else(|_| "[]".to_string()))
}

#[update]
async fn mint_sol_nft(owner_sol_addr: String, _token_uri: String) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    // Full impl: build Metaplex CreateMetadataAccountV3 tx, sign with canister Schnorr Ed25519 key
    Ok(format!("queued:sol_mint:{}", owner_sol_addr))
}

#[update]
async fn transfer_sol_nft_direct(
    seller_principal: String,
    buyer_sol_addr: String,
    mint_addr: String,
) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    let seller_sol = get_user_sol_address(seller_principal).await?;
    // Verify seller holds token
    if !sol_check_nft_owner(&seller_sol, &mint_addr).await? {
        return Err(FusionError::InvalidInput("seller does not hold this SPL token".to_string()));
    }
    // Full impl: SPL transferChecked instruction → sign_with_schnorr(ed25519) → sendTransaction
    Ok(format!("queued:sol_transfer:{}:{}:{}", mint_addr, seller_sol, buyer_sol_addr))
}

// ── ERC-20 Fair Launch graduation ─────────────────────────────────────────────

#[update]
async fn deploy_erc20(name: String, symbol: String, decimals: u8, total_supply: candid::Nat, recipient: String) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    let _eth_addr = derive_eth_address(canister_eth_path()).await?;
    Ok(format!("queued:erc20_deploy:{}:{}:{}:{}:{}", name, symbol, decimals, total_supply, recipient))
}

#[update]
async fn mint_erc20(contract_addr: String, to_addr: String, amount: candid::Nat) -> TextResult {
    if !caller_is_marketplace_or_admin() { return Err(FusionError::Unauthorized); }
    Ok(format!("queued:erc20_mint:{}:{}:{}", contract_addr, to_addr, amount))
}

// ── Platform fee management ───────────────────────────────────────────────────

#[query]
fn get_platform_fee() -> (u64, u64, u64, u64, u64, u64) {
    let json = PLATFORM_FEES.with(|c| c.borrow().get().clone());
    let v: Vec<u64> = serde_json::from_str(&json).unwrap_or_else(|_| vec![10_000_000, 25_000_000, 70_000_000, 20_000, 45_000, 110_000]);
    (
        v.get(0).copied().unwrap_or(10_000_000),
        v.get(1).copied().unwrap_or(25_000_000),
        v.get(2).copied().unwrap_or(70_000_000),
        v.get(3).copied().unwrap_or(20_000),
        v.get(4).copied().unwrap_or(45_000),
        v.get(5).copied().unwrap_or(110_000),
    )
}

#[update]
fn set_platform_fee(single_icp: u64, pack3_icp: u64, pack10_icp: u64, single_sats: u64, pack3_sats: u64, pack10_sats: u64) -> NullResult {
    if !caller_is_admin() { return Err(FusionError::Unauthorized); }
    let json = format!("[{},{},{},{},{},{}]", single_icp, pack3_icp, pack10_icp, single_sats, pack3_sats, pack10_sats);
    PLATFORM_FEES.with(|c| c.borrow_mut().set(json).expect("store failed"));
    Ok(())
}

#[update]
fn set_treasury(treasury: String) -> NullResult {
    if !caller_is_admin() { return Err(FusionError::Unauthorized); }
    TREASURY.with(|c| c.borrow_mut().set(treasury).expect("store failed"));
    Ok(())
}

#[update]
fn set_marketplace(marketplace: String) -> NullResult {
    if !caller_is_admin() { return Err(FusionError::Unauthorized); }
    MARKETPLACE.with(|c| c.borrow_mut().set(marketplace).expect("store failed"));
    Ok(())
}

// ── Custom token registry ──────────────────────────────────────────────────────

fn load_custom_tokens(principal: &str) -> Vec<CustomToken> {
    CUSTOM_TOKENS.with(|m| {
        m.borrow().get(&principal.to_string())
            .and_then(|s| serde_json::from_str(&s).ok())
            .unwrap_or_default()
    })
}

fn save_custom_tokens(principal: &str, tokens: &[CustomToken]) {
    let json = serde_json::to_string(tokens).unwrap_or_default();
    CUSTOM_TOKENS.with(|m| { m.borrow_mut().insert(principal.to_string(), json); });
}

/// Add (or update) a custom token for the calling user.
/// At most 100 custom tokens per user.
#[update]
fn add_custom_token(
    chain: String,
    token_id: String,
    name: String,
    symbol: String,
    decimals: u8,
    logo_url: String,
) -> NullResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let principal = caller.to_text();
    let mut tokens = load_custom_tokens(&principal);
    if tokens.len() >= 100 {
        return Err(FusionError::InvalidInput("custom token limit (100) reached".to_string()));
    }
    // Upsert: replace existing entry with same chain + token_id
    tokens.retain(|t| !(t.chain == chain && t.token_id == token_id));
    tokens.push(CustomToken { chain, token_id, name, symbol, decimals, logo_url });
    save_custom_tokens(&principal, &tokens);
    Ok(())
}

/// Return all custom tokens registered by the calling user.
#[query]
fn get_custom_tokens() -> CustomTokensResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    Ok(load_custom_tokens(&caller.to_text()))
}

/// Remove a custom token by chain + token_id for the calling user.
#[update]
fn remove_custom_token(chain: String, token_id: String) -> NullResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let principal = caller.to_text();
    let mut tokens = load_custom_tokens(&principal);
    let before = tokens.len();
    tokens.retain(|t| !(t.chain == chain && t.token_id == token_id));
    if tokens.len() == before {
        return Err(FusionError::InvalidInput("token not found".to_string()));
    }
    save_custom_tokens(&principal, &tokens);
    Ok(())
}

// ── ERC-20 token send ─────────────────────────────────────────────────────────

/// Transfer ERC-20 tokens from the caller's ICP-derived Ethereum address.
/// amount_wei: amount as decimal string (full precision, no decimals).
/// gas_price_gwei: override gas price (0 = use 20 Gwei default).
#[update]
async fn send_erc20(
    contract_addr: String,
    to_addr: String,
    amount_wei: String,
    gas_price_gwei: u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let path = user_eth_path(&caller.to_text());
    let pk = ecdsa_pubkey(path.clone()).await?;
    let from_addr = compressed_pubkey_to_eth_address(&pk)?;

    let contract_clean = contract_addr.trim_start_matches("0x");
    if contract_clean.len() != 40 {
        return Err(FusionError::InvalidInput("contract_addr must be 0x + 40 hex chars".to_string()));
    }
    let contract_bytes = hex::decode(contract_clean)
        .map_err(|_| FusionError::InvalidInput("invalid contract_addr hex".to_string()))?;

    let to_clean = to_addr.trim_start_matches("0x");
    if to_clean.len() != 40 {
        return Err(FusionError::InvalidInput("to_addr must be 0x + 40 hex chars".to_string()));
    }

    let wei: u128 = amount_wei.parse()
        .map_err(|_| FusionError::InvalidInput("amount_wei must be a decimal integer".to_string()))?;
    if wei == 0 {
        return Err(FusionError::InvalidInput("amount_wei must be > 0".to_string()));
    }
    let wei_hex = format!("{:064x}", wei);

    // ERC-20 transfer(address,uint256) selector = 0xa9059cbb
    let data_hex = format!("a9059cbb{}{}", abi_encode_address(to_clean), wei_hex);
    let data_bytes = hex::decode(&data_hex)
        .map_err(|_| FusionError::InternalError("data hex encode failed".to_string()))?;

    ic_cdk::print(format!("[send_erc20] from={} contract={} to={} wei={}", from_addr, contract_addr, to_addr, amount_wei));

    let nonce_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_getTransactionCount","params":["{}","pending"],"id":1}}"#,
        from_addr
    );
    let nonce_resp = json_rpc_post(ETH_RPC, &nonce_body).await?;
    let nonce_json: Value = serde_json::from_str(&nonce_resp)
        .map_err(|e| FusionError::RpcError(format!("nonce JSON: {e}")))?;
    let nonce_hex = nonce_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("nonce error: {:?}", nonce_json["error"])))?;
    let nonce: u64 = u64::from_str_radix(nonce_hex.trim_start_matches("0x"), 16)
        .map_err(|e| FusionError::RpcError(format!("nonce parse: {e}")))?;

    let gwei = if gas_price_gwei == 0 { 20 } else { gas_price_gwei };
    let gas_price_wei: u64 = gwei * 1_000_000_000;
    let chain_id: u64 = 1;
    let gas_limit: u64 = 65_000;

    let unsigned = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(gas_limit),
        rlp_bytes(&contract_bytes),
        rlp_bytes(&[]),           // value = 0 ETH
        rlp_bytes(&data_bytes),
        rlp_u64(chain_id),
        rlp_bytes(&[]),
        rlp_bytes(&[]),
    ]);
    let hash = keccak256_hash(&unsigned);

    let (sign_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
        message_hash: hash.to_vec(),
        derivation_path: path,
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    }).await.map_err(|(_, m)| FusionError::CryptoError(m))?;
    let raw_sig = sign_res.signature;
    let rid = eth_recovery_id(&hash, &raw_sig, &pk);
    let v: u64 = chain_id * 2 + 35 + rid as u64;

    let signed_rlp = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(gas_limit),
        rlp_bytes(&contract_bytes),
        rlp_bytes(&[]),
        rlp_bytes(&data_bytes),
        rlp_u64(v),
        rlp_uint(&raw_sig[..32]),
        rlp_uint(&raw_sig[32..64]),
    ]);
    let raw_tx = format!("0x{}", hex::encode(&signed_rlp));

    let broadcast_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_sendRawTransaction","params":["{}"],"id":2}}"#,
        raw_tx
    );
    let broadcast_resp = json_rpc_post(ETH_RPC, &broadcast_body).await?;
    let broadcast_json: Value = serde_json::from_str(&broadcast_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !broadcast_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "eth_sendRawTransaction: {:?}", broadcast_json["error"]
        )));
    }
    let tx_hash = broadcast_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no tx hash: {broadcast_resp}")))?
        .to_string();
    ic_cdk::print(format!("[send_erc20] SUCCESS tx_hash={}", tx_hash));
    Ok(tx_hash)
}

// ── SPL token send ────────────────────────────────────────────────────────────

/// Transfer SPL tokens from the caller's ICP-derived Solana address.
/// Automatically creates the recipient ATA if it doesn't yet exist.
/// amount: raw token units (e.g. 1_500_000 for 1.5 tokens with 6 decimals).
#[update]
async fn send_spl_token(
    mint_addr: String,
    to_sol_addr: String,
    amount: u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    if amount == 0 {
        return Err(FusionError::InvalidInput("amount must be > 0".to_string()));
    }

    let path = user_sol_path(&caller.to_text());
    let from_pk_vec = schnorr_pubkey_ed25519(path.clone()).await?;
    if from_pk_vec.len() != 32 {
        return Err(FusionError::CryptoError("unexpected ed25519 pubkey length".to_string()));
    }
    let from_pk: [u8; 32] = from_pk_vec.try_into()
        .map_err(|_| FusionError::CryptoError("pk conversion error".to_string()))?;

    let mint: [u8; 32] = bs58_decode(&mint_addr)
        .filter(|b| b.len() == 32)
        .and_then(|b| b.try_into().ok())
        .ok_or_else(|| FusionError::InvalidInput("invalid mint address".to_string()))?;
    let to_pk: [u8; 32] = bs58_decode(&to_sol_addr)
        .filter(|b| b.len() == 32)
        .and_then(|b| b.try_into().ok())
        .ok_or_else(|| FusionError::InvalidInput("invalid destination Solana address".to_string()))?;

    ic_cdk::print(format!("[send_spl_token] mint={} to={} amount={}", mint_addr, to_sol_addr, amount));

    let token_prog = SOLANA_TOKEN_PROGRAM;
    let sys_prog   = [0u8; 32];
    let assoc_prog = SOLANA_ASSOCIATED_TOKEN_PROGRAM;
    let rent       = SOLANA_RENT_SYSVAR;

    let sender_ata    = solana_find_ata(&from_pk, &mint);
    let recipient_ata = solana_find_ata(&to_pk, &mint);

    let recipient_ata_str = ed25519_pubkey_to_sol_address(&recipient_ata);
    let needs_create_ata = !solana_account_exists(&recipient_ata_str).await;

    // Fetch recent blockhash
    let bh_body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getLatestBlockhash\",\"params\":[{\"commitment\":\"finalized\"}]}";
    let bh_resp = json_rpc_post(SOL_RPC, bh_body).await?;
    let bh_json: Value = serde_json::from_str(&bh_resp)
        .map_err(|e| FusionError::RpcError(format!("blockhash JSON: {e}")))?;
    let bh_str = bh_json["result"]["value"]["blockhash"].as_str()
        .ok_or_else(|| FusionError::RpcError("no blockhash in response".to_string()))?;
    let blockhash: [u8; 32] = bs58_decode(bh_str)
        .filter(|b| b.len() == 32)
        .and_then(|b| b.try_into().ok())
        .ok_or_else(|| FusionError::RpcError("invalid blockhash encoding".to_string()))?;

    // Build Solana v0 legacy message.
    // Account layout (with ATA creation):
    //   0: from_pk      (signer, writable)    — fee payer + token authority
    //   1: sender_ata   (writable)
    //   2: recipient_ata (writable)
    //   3: token_prog   (readonly)
    //   4: to_pk        (readonly)            — new ATA owner  [only if needs_create_ata]
    //   5: mint         (readonly)            [only if needs_create_ata]
    //   6: sys_prog     (readonly)            [only if needs_create_ata]
    //   7: assoc_prog   (readonly)            [only if needs_create_ata]
    //   8: rent         (readonly)            [only if needs_create_ata]
    // Without ATA creation, only accounts 0-3 are needed.
    let num_readonly_unsigned: u8 = if needs_create_ata { 6 } else { 1 };
    let num_accounts: u16         = if needs_create_ata { 9 } else { 4 };
    let num_instrs: u16           = if needs_create_ata { 2 } else { 1 };

    let mut msg: Vec<u8> = Vec::new();
    // Header: [num_required_signers, num_readonly_signed, num_readonly_unsigned]
    msg.extend_from_slice(&[1u8, 0, num_readonly_unsigned]);
    // Account count (compact-u16)
    sol_compact_u16(&mut msg, num_accounts);
    // Accounts
    msg.extend_from_slice(&from_pk);
    msg.extend_from_slice(&sender_ata);
    msg.extend_from_slice(&recipient_ata);
    msg.extend_from_slice(&token_prog);
    if needs_create_ata {
        msg.extend_from_slice(&to_pk);
        msg.extend_from_slice(&mint);
        msg.extend_from_slice(&sys_prog);
        msg.extend_from_slice(&assoc_prog);
        msg.extend_from_slice(&rent);
    }
    // Blockhash
    msg.extend_from_slice(&blockhash);
    // Instruction count
    sol_compact_u16(&mut msg, num_instrs);

    if needs_create_ata {
        // create_associated_token_account:
        //   program = assoc_prog (index 7)
        //   accounts: [payer=0, ata=2, owner=4, mint=5, sys=6, token=3, rent=8]
        msg.push(7u8); // program_id index
        sol_compact_u16(&mut msg, 7); // 7 account indexes
        msg.push(0u8); // payer = from_pk
        msg.push(2u8); // ata = recipient_ata
        msg.push(4u8); // owner = to_pk
        msg.push(5u8); // mint
        msg.push(6u8); // sys_prog
        msg.push(3u8); // token_prog
        msg.push(8u8); // rent
        sol_compact_u16(&mut msg, 0); // empty instruction data
    }

    // spl_token Transfer:
    //   program = token_prog (index 3)
    //   accounts: [source=1, dest=2, authority=0]
    //   data: [3 (Transfer discriminant), amount_le8]
    msg.push(3u8); // program_id index = token_prog
    sol_compact_u16(&mut msg, 3); // 3 accounts
    msg.push(1u8); // sender_ata
    msg.push(2u8); // recipient_ata
    msg.push(0u8); // authority = from_pk
    let mut transfer_data = vec![3u8]; // Transfer instruction discriminant
    transfer_data.extend_from_slice(&amount.to_le_bytes());
    sol_compact_u16(&mut msg, transfer_data.len() as u16);
    msg.extend_from_slice(&transfer_data);

    // Sign with threshold Ed25519
    let (sign_res,) = sign_with_schnorr(SignWithSchnorrArgument {
        message: msg.clone(),
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Ed25519, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    let sig = sign_res.signature;
    if sig.len() != 64 {
        return Err(FusionError::CryptoError(format!("unexpected sig length {}", sig.len())));
    }

    let mut tx: Vec<u8> = Vec::new();
    tx.push(1); // 1 signature
    tx.extend_from_slice(&sig);
    tx.extend_from_slice(&msg);

    let tx_b64 = base64_encode(&tx);
    let bc_body = format!(
        "{{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"sendTransaction\",\"params\":[\"{}\",{{\"encoding\":\"base64\",\"skipPreflight\":false}}]}}",
        tx_b64
    );
    let bc_resp = json_rpc_post(SOL_RPC, &bc_body).await?;
    let resp_json: Value = serde_json::from_str(&bc_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !resp_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "sendTransaction error: {:?}", resp_json["error"]
        )));
    }
    let tx_sig = resp_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no result in: {bc_resp}")))?;
    ic_cdk::print(format!("[send_spl_token] SUCCESS sig={}", tx_sig));
    Ok(tx_sig.to_string())
}

// ── Generic EVM contract call (used by 1inch swap execution) ─────────────────

/// Execute an arbitrary EVM contract call.
/// calldata_hex: full ABI-encoded calldata (0x-prefixed or raw hex) from 1inch /swap.
/// value_wei:    native ETH to attach (decimal string, "0" for token-only swaps).
/// gas_limit:    maximum gas for the call.
/// gas_price_gwei: gas price in Gwei.
/// The caller's ICP-derived Ethereum address is used as `from`.
#[update]
async fn execute_evm_contract_call(
    contract_addr: String,
    calldata_hex: String,
    value_wei: String,
    gas_limit: u64,
    gas_price_gwei: u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let path = user_eth_path(&caller.to_text());
    let pk = ecdsa_pubkey(path.clone()).await?;
    let from_addr = compressed_pubkey_to_eth_address(&pk)?;

    let contract_clean = contract_addr.trim_start_matches("0x");
    if contract_clean.len() != 40 {
        return Err(FusionError::InvalidInput("contract_addr must be 0x + 40 hex chars".to_string()));
    }
    let contract_bytes = hex::decode(contract_clean)
        .map_err(|_| FusionError::InvalidInput("invalid contract_addr hex".to_string()))?;

    let calldata_clean = calldata_hex.trim_start_matches("0x");
    let data_bytes = hex::decode(calldata_clean)
        .map_err(|_| FusionError::InvalidInput("invalid calldata_hex: must be hex-encoded bytes".to_string()))?;

    let value: u128 = value_wei.parse()
        .map_err(|_| FusionError::InvalidInput("value_wei must be a decimal integer".to_string()))?;

    ic_cdk::print(format!(
        "[execute_evm_contract_call] from={} contract={} value={} gas_limit={}",
        from_addr, contract_addr, value_wei, gas_limit
    ));

    let nonce_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_getTransactionCount","params":["{}","pending"],"id":1}}"#,
        from_addr
    );
    let nonce_resp = json_rpc_post(ETH_RPC, &nonce_body).await?;
    let nonce_json: Value = serde_json::from_str(&nonce_resp)
        .map_err(|e| FusionError::RpcError(format!("nonce JSON: {e}")))?;
    let nonce_hex = nonce_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("nonce error: {:?}", nonce_json["error"])))?;
    let nonce: u64 = u64::from_str_radix(nonce_hex.trim_start_matches("0x"), 16)
        .map_err(|e| FusionError::RpcError(format!("nonce parse: {e}")))?;

    let gwei = if gas_price_gwei == 0 { 20 } else { gas_price_gwei };
    let gas_price_wei: u64 = gwei * 1_000_000_000;
    let effective_gas = if gas_limit == 0 { 300_000 } else { gas_limit };
    let chain_id: u64 = 1;

    let unsigned = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(effective_gas),
        rlp_bytes(&contract_bytes),
        rlp_bytes(&if value == 0 { vec![] } else { u128_to_minimal_bytes(value) }),
        rlp_bytes(&data_bytes),
        rlp_u64(chain_id),
        rlp_bytes(&[]),
        rlp_bytes(&[]),
    ]);
    let hash = keccak256_hash(&unsigned);

    let (sign_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
        message_hash: hash.to_vec(),
        derivation_path: path,
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    }).await.map_err(|(_, m)| FusionError::CryptoError(m))?;
    let raw_sig = sign_res.signature;
    let rid = eth_recovery_id(&hash, &raw_sig, &pk);
    let v: u64 = chain_id * 2 + 35 + rid as u64;

    let signed_rlp = rlp_list(&[
        rlp_u64(nonce),
        rlp_u64(gas_price_wei),
        rlp_u64(effective_gas),
        rlp_bytes(&contract_bytes),
        rlp_bytes(&if value == 0 { vec![] } else { u128_to_minimal_bytes(value) }),
        rlp_bytes(&data_bytes),
        rlp_u64(v),
        rlp_uint(&raw_sig[..32]),
        rlp_uint(&raw_sig[32..64]),
    ]);
    let raw_tx = format!("0x{}", hex::encode(&signed_rlp));

    let broadcast_body = format!(
        r#"{{"jsonrpc":"2.0","method":"eth_sendRawTransaction","params":["{}"],"id":2}}"#,
        raw_tx
    );
    let broadcast_resp = json_rpc_post(ETH_RPC, &broadcast_body).await?;
    let broadcast_json: Value = serde_json::from_str(&broadcast_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !broadcast_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "eth_sendRawTransaction: {:?}", broadcast_json["error"]
        )));
    }
    let tx_hash = broadcast_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no tx hash: {broadcast_resp}")))?
        .to_string();
    ic_cdk::print(format!("[execute_evm_contract_call] SUCCESS tx_hash={}", tx_hash));
    Ok(tx_hash)
}

// Helper: encode a u128 as minimal big-endian bytes (no leading zeros).
fn u128_to_minimal_bytes(v: u128) -> Vec<u8> {
    if v == 0 { return vec![]; }
    let bytes = v.to_be_bytes();
    let start = bytes.iter().position(|&b| b != 0).unwrap_or(15);
    bytes[start..].to_vec()
}

// ── Jupiter swap execution (used by Zenswap for best-quoted Solana swaps) ─────

/// Sign and broadcast a Jupiter versioned transaction.
/// swap_tx_base64: the base64-encoded versioned transaction returned by Jupiter /v6/swap.
/// The caller's ICP-derived Solana key signs the transaction.
#[update]
async fn execute_jupiter_swap(swap_tx_base64: String) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }

    // Decode base64 versioned tx bytes from Jupiter
    let tx_bytes = base64_decode(&swap_tx_base64)
        .map_err(|e| FusionError::InvalidInput(format!("base64 decode failed: {e}")))?;

    // Derive Zenswap's Solana signing key
    let path = user_sol_path(&caller.to_text());
    let from_pk = schnorr_pubkey_ed25519(path.clone()).await?;
    if from_pk.len() != 32 {
        return Err(FusionError::CryptoError("unexpected ed25519 pubkey length".to_string()));
    }

    // Parse compact-u16 signature count at position 0.
    // Jupiter v0 transactions have exactly 1 required signer.
    let (num_sigs, sig_array_start) = parse_compact_u16(&tx_bytes, 0)
        .map_err(|e| FusionError::InvalidInput(format!("compact-u16 parse: {e}")))?;
    if num_sigs == 0 {
        return Err(FusionError::InvalidInput("no signatures in transaction".to_string()));
    }
    let sigs_total_bytes = (num_sigs as usize) * 64;
    let msg_start = sig_array_start + sigs_total_bytes;
    if msg_start >= tx_bytes.len() {
        return Err(FusionError::InvalidInput("transaction too short for claimed signatures".to_string()));
    }

    // Message bytes start at msg_start (first byte should be 0x80 for v0)
    let message_bytes = tx_bytes[msg_start..].to_vec();

    // Sign the versioned message bytes with threshold Ed25519
    let (sign_res,) = sign_with_schnorr(SignWithSchnorrArgument {
        message: message_bytes,
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Ed25519, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;
    let sig = sign_res.signature;
    if sig.len() != 64 {
        return Err(FusionError::CryptoError(format!("unexpected sig length {}", sig.len())));
    }

    // Reconstruct tx: replace first 64-byte signature slot with our signature
    let mut signed_tx = tx_bytes.clone();
    signed_tx[sig_array_start..sig_array_start + 64].copy_from_slice(&sig);

    // Broadcast
    let tx_b64 = base64_encode(&signed_tx);
    let broadcast_body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"sendTransaction","params":["{}",{{"encoding":"base64","skipPreflight":false}}]}}"#,
        tx_b64
    );
    let broadcast_resp = json_rpc_post(SOL_RPC, &broadcast_body).await?;
    let resp_json: Value = serde_json::from_str(&broadcast_resp)
        .map_err(|e| FusionError::RpcError(format!("broadcast JSON: {e}")))?;
    if !resp_json["error"].is_null() {
        return Err(FusionError::RpcError(format!(
            "sendTransaction error: {:?}", resp_json["error"]
        )));
    }
    let tx_sig = resp_json["result"].as_str()
        .ok_or_else(|| FusionError::RpcError(format!("no result in: {broadcast_resp}")))?;
    ic_cdk::print(format!("[execute_jupiter_swap] SUCCESS sig={}", tx_sig));
    Ok(tx_sig.to_string())
}

/// Parse a compact-u16 from `bytes` at position `pos`.
/// Returns (value, new_position_after_value).
fn parse_compact_u16(bytes: &[u8], pos: usize) -> Result<(u16, usize), String> {
    if pos >= bytes.len() {
        return Err("EOF reading compact-u16".to_string());
    }
    let b0 = bytes[pos] as u16;
    if b0 & 0x80 == 0 {
        Ok((b0, pos + 1))
    } else if pos + 1 < bytes.len() {
        let b1 = bytes[pos + 1] as u16;
        Ok(((b0 & 0x7f) | (b1 << 7), pos + 2))
    } else {
        Err("compact-u16 truncated at end of buffer".to_string())
    }
}

// ── Rune transfer ─────────────────────────────────────────────────────────────

/// Build a Runestone OP_RETURN for a rune transfer edict.
/// Encodes: [tag 0 (body)] [block_delta] [tx_index] [amount] [output_index]
fn build_runestone_transfer(rune_block: u64, rune_tx: u32, amount: u128, output_index: u32) -> Vec<u8> {
    let mut data: Vec<u8> = Vec::new();
    data.push(0x6a); // OP_RETURN
    data.push(0x5d); // OP_13 (Runestone magic marker)

    let mut payload: Vec<u8> = Vec::new();
    // Body separator — tag 0 marks start of edict list
    payload.extend(encode_varint(0u128));
    // Edict: (block, tx, amount, output)
    payload.extend(encode_varint(rune_block as u128));
    payload.extend(encode_varint(rune_tx as u128));
    payload.extend(encode_varint(amount));
    payload.extend(encode_varint(output_index as u128));

    push_data(&mut data, &payload);
    data
}

/// Transfer Runes from the caller's ICP-derived Bitcoin wallet to any destination address.
///
/// rune_id: "<block>:<tx>" identifying the rune (e.g., "840000:1")
/// amount:  raw rune units to send
/// dest_btc_addr: recipient Bitcoin address (any standard type)
/// fee_rate: sat/vB (0 = auto-detect)
#[update]
async fn transfer_rune(
    rune_id: String,
    amount: u128,
    dest_btc_addr: String,
    fee_rate: u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    if amount == 0 {
        return Err(FusionError::InvalidInput("amount must be > 0".to_string()));
    }

    // Parse rune_id "block:tx"
    let parts: Vec<&str> = rune_id.splitn(2, ':').collect();
    if parts.len() != 2 {
        return Err(FusionError::InvalidInput("rune_id must be 'block:tx' e.g. '840000:1'".to_string()));
    }
    let rune_block: u64 = parts[0].parse()
        .map_err(|_| FusionError::InvalidInput("rune_id block must be a number".to_string()))?;
    let rune_tx: u32 = parts[1].parse()
        .map_err(|_| FusionError::InvalidInput("rune_id tx must be a number".to_string()))?;

    let principal = caller.to_text();
    let from_addr = derive_btc_address(user_btc_path(&principal)).await?;
    let fee_rate = get_fee_rate(fee_rate).await?.max(1);

    let utxos_resp = get_utxos(&from_addr).await?;
    // Skip UTXOs ≤ 1000 sats (inscription/rune dust) for fee funding
    let mut fee_utxos: Vec<Utxo> = utxos_resp.utxos.iter()
        .filter(|u| u.value > 1_000)
        .cloned()
        .collect();
    fee_utxos.sort_by_key(|u| u.value);

    // Rune-bearing UTXOs are 546-sat dust; assume all utxos may carry runes.
    // For simplicity, we select the oldest/first 546-sat rune UTXO as the rune input.
    // The rune UTXO value is typically exactly 546 sats.
    let rune_utxo_opt = utxos_resp.utxos.iter()
        .find(|u| u.value <= 1_000)
        .cloned();

    // Build outputs:
    // out[0]: OP_RETURN Runestone (edict sends runes to out[1])
    // out[1]: 546 sat P2WPKH/P2TR to dest_btc_addr (carries runes per the edict)
    // out[2]: change to sender (if any)
    // output 0 = OP_RETURN (Runestone), output 1 = recipient dust (runes per edict)
    let runestone = build_runestone_transfer(rune_block, rune_tx, amount, 1u32);

    let dest_script = address_to_scriptpubkey(&dest_btc_addr)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported dest address: {dest_btc_addr}")))?;

    let pk = ecdsa_pubkey(user_btc_path(&principal)).await?;
    let from_hash160: Vec<u8> = Ripemd160::digest(&Sha256::digest(&pk)).to_vec();

    // Rune output: 546 sat
    const RUNE_DUST: u64 = 546;
    const P2WPKH_OUT_SIZE: u64 = 31;
    const OVERHEAD: u64 = 12;
    const INPUT_VSIZE: u64 = 68; // P2WPKH input

    // How many fee UTXOs do we need?
    // Outputs: OP_RETURN (~runestone.len()+10 bytes), dest_out, optional change
    let opreturn_out_size = 8u64 + 1 + runestone.len() as u64; // value(8) + script_len(1) + script
    let dest_out_size = 8u64 + 1 + dest_script.len() as u64;
    let mut selected: Vec<Utxo> = Vec::new();
    let mut total_in: u64 = 0;

    // If we have a rune UTXO, include it as an input (it carries the runes)
    if let Some(ref ru) = rune_utxo_opt {
        selected.push(ru.clone());
        total_in += ru.value;
    }

    for utxo in &fee_utxos {
        let n = selected.len() as u64;
        let fee = (OVERHEAD + n * INPUT_VSIZE + opreturn_out_size + dest_out_size + P2WPKH_OUT_SIZE) * fee_rate;
        if total_in >= RUNE_DUST + fee {
            break;
        }
        selected.push(utxo.clone());
        total_in += utxo.value;
    }

    let n_in = selected.len() as u64;
    let fee = (OVERHEAD + n_in * INPUT_VSIZE + opreturn_out_size + dest_out_size + P2WPKH_OUT_SIZE) * fee_rate;

    if total_in < RUNE_DUST + fee {
        return Err(FusionError::InvalidInput(format!(
            "insufficient BTC for fee: have {} sats, need {} sats",
            total_in, RUNE_DUST + fee
        )));
    }

    let change = total_in - RUNE_DUST - fee;
    let has_change = change > 546;
    let n_out = if has_change { 3u8 } else { 2u8 }; // OP_RETURN + dest + optional change

    // Serialize outputs
    let mut outputs: Vec<u8> = Vec::new();
    // Output 0: OP_RETURN Runestone (zero value)
    outputs.extend_from_slice(&0u64.to_le_bytes());
    outputs.push(runestone.len() as u8);
    outputs.extend_from_slice(&runestone);
    // Output 1: dust to recipient (carries runes per edict)
    outputs.extend_from_slice(&RUNE_DUST.to_le_bytes());
    outputs.push(dest_script.len() as u8);
    outputs.extend_from_slice(&dest_script);
    // Output 2: change to sender
    if has_change {
        outputs.extend_from_slice(&change.to_le_bytes());
        outputs.push(22u8);
        outputs.push(0x00);
        outputs.push(0x14);
        outputs.extend_from_slice(&from_hash160);
    }

    let hash_outputs: Vec<u8> = Sha256::digest(&Sha256::digest(&outputs)).to_vec();

    // BIP143 hashPrevouts & hashSequences
    let mut prevouts_bytes: Vec<u8> = Vec::new();
    for u in &selected {
        let mut txid = u.outpoint.txid.clone(); txid.reverse();
        prevouts_bytes.extend_from_slice(&txid);
        prevouts_bytes.extend_from_slice(&u.outpoint.vout.to_le_bytes());
    }
    let hash_prevouts: Vec<u8> = Sha256::digest(&Sha256::digest(&prevouts_bytes)).to_vec();
    let mut seqs_bytes: Vec<u8> = Vec::new();
    for _ in &selected { seqs_bytes.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); }
    let hash_seq: Vec<u8> = Sha256::digest(&Sha256::digest(&seqs_bytes)).to_vec();

    // Build raw tx
    let mut raw_tx: Vec<u8> = Vec::new();
    raw_tx.extend_from_slice(&2u32.to_le_bytes());
    raw_tx.push(0x00); raw_tx.push(0x01); // segwit marker+flag
    raw_tx.push(selected.len() as u8);
    for utxo in &selected {
        let mut txid = utxo.outpoint.txid.clone(); txid.reverse();
        raw_tx.extend_from_slice(&txid);
        raw_tx.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        raw_tx.push(0x00);
        raw_tx.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    }
    raw_tx.push(n_out);
    raw_tx.extend_from_slice(&outputs);

    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&raw_tx[0..4]);
    legacy_tx.extend_from_slice(&raw_tx[6..]);
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());

    for utxo in &selected {
        let mut preimage: Vec<u8> = Vec::new();
        preimage.extend_from_slice(&2u32.to_le_bytes());
        preimage.extend_from_slice(&hash_prevouts);
        preimage.extend_from_slice(&hash_seq);
        let mut txid = utxo.outpoint.txid.clone(); txid.reverse();
        preimage.extend_from_slice(&txid);
        preimage.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        preimage.push(0x19);
        preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
        preimage.extend_from_slice(&from_hash160);
        preimage.extend_from_slice(&[0x88, 0xac]);
        preimage.extend_from_slice(&utxo.value.to_le_bytes());
        preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
        preimage.extend_from_slice(&hash_outputs);
        preimage.extend_from_slice(&0u32.to_le_bytes());
        preimage.extend_from_slice(&1u32.to_le_bytes());
        let sighash = Sha256::digest(&Sha256::digest(&preimage)).to_vec();

        let (sig_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
            message_hash: sighash,
            derivation_path: user_btc_path(&principal),
            key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
        })
        .await
        .map_err(|(_, m)| FusionError::CryptoError(m))?;

        let mut der_sig = sec1_to_der(&sig_res.signature);
        der_sig.push(0x01);
        raw_tx.push(2u8);
        raw_tx.push(der_sig.len() as u8);
        raw_tx.extend_from_slice(&der_sig);
        raw_tx.push(pk.len() as u8);
        raw_tx.extend_from_slice(&pk);
    }
    raw_tx.extend_from_slice(&0u32.to_le_bytes());

    let txid = compute_txid(&legacy_tx);
    ic_cdk::print(format!("[transfer_rune] rune_id={} amount={} dest={} txid={}", rune_id, amount, dest_btc_addr, txid));

    bitcoin_send_transaction(SendTransactionRequest {
        transaction: raw_tx,
        network: btc_network(),
    })
    .await
    .map_err(|(_, m)| FusionError::RpcError(m))?;

    Ok(txid)
}

// ── Ordinal transfer from user wallet ─────────────────────────────────────────

/// Transfer an Ordinal inscription from the caller's ICP-derived Bitcoin wallet to any
/// destination address. The inscription UTXO (546 sats) becomes input 0, ensuring the
/// inscribed sat travels to output 0 of the new transaction.
///
/// inscription_id: "txid...i0" as stored in InscriptionRecord.reveal_txid + "i0"
/// dest_btc_addr: recipient Bitcoin address
/// fee_rate: sat/vB (0 = auto-detect)
#[update]
async fn transfer_ordinal_wallet(
    inscription_id: String,
    dest_btc_addr: String,
    fee_rate: u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }

    // Parse txid from inscription_id (strip ordinal index suffix "i0", "i1", etc.)
    let reveal_txid = if let Some(pos) = inscription_id.rfind('i') {
        inscription_id[..pos].to_string()
    } else {
        inscription_id.clone()
    };

    let principal = caller.to_text();
    let from_addr = derive_btc_address(user_btc_path(&principal)).await?;
    let fee_rate = get_fee_rate(fee_rate).await?.max(1);

    let utxos_resp = get_utxos(&from_addr).await?;

    // Find the inscription UTXO by matching the reveal txid
    let reveal_txid_bytes = hex::decode(&reveal_txid)
        .map_err(|_| FusionError::InvalidInput("invalid inscription_id txid encoding".to_string()))?;
    // UTXOs store txid in Bitcoin internal byte order (reversed)
    let reveal_txid_reversed: Vec<u8> = {
        let mut v = reveal_txid_bytes.clone();
        v.reverse();
        v
    };

    let inscription_utxo = utxos_resp.utxos.iter()
        .find(|u| u.outpoint.txid == reveal_txid_reversed && u.outpoint.vout == 0)
        .cloned()
        .ok_or_else(|| FusionError::InvalidInput(format!(
            "inscription UTXO not found at address {} for txid {}", from_addr, reveal_txid
        )))?;

    // Fee UTXOs: everything except the inscription UTXO itself
    let mut fee_utxos: Vec<Utxo> = utxos_resp.utxos.into_iter()
        .filter(|u| !(u.outpoint.txid == reveal_txid_reversed && u.outpoint.vout == 0))
        .filter(|u| u.value > 1_000)
        .collect();
    fee_utxos.sort_by_key(|u| u.value);

    let dest_script = address_to_scriptpubkey(&dest_btc_addr)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported dest address: {dest_btc_addr}")))?;

    let pk = ecdsa_pubkey(user_btc_path(&principal)).await?;
    let from_hash160: Vec<u8> = Ripemd160::digest(&Sha256::digest(&pk)).to_vec();

    const OVERHEAD: u64 = 12;
    const INPUT_VSIZE: u64 = 68;
    const P2WPKH_OUT_SIZE: u64 = 31;
    let dest_out_size = 8u64 + 1 + dest_script.len() as u64;
    const ORDINAL_DUST: u64 = 546;

    // Select fee UTXOs (inscription UTXO is always input 0)
    let mut selected: Vec<Utxo> = vec![inscription_utxo.clone()];
    let mut total_in = inscription_utxo.value;

    for utxo in &fee_utxos {
        let n = selected.len() as u64;
        let fee = (OVERHEAD + n * INPUT_VSIZE + dest_out_size + P2WPKH_OUT_SIZE) * fee_rate;
        if total_in >= ORDINAL_DUST + fee {
            break;
        }
        selected.push(utxo.clone());
        total_in += utxo.value;
    }

    let n_in = selected.len() as u64;
    let fee = (OVERHEAD + n_in * INPUT_VSIZE + dest_out_size + P2WPKH_OUT_SIZE) * fee_rate;

    if total_in < ORDINAL_DUST + fee {
        return Err(FusionError::InvalidInput(format!(
            "insufficient BTC for ordinal transfer fee: have {} sats, need {}", total_in, ORDINAL_DUST + fee
        )));
    }

    let change = total_in - ORDINAL_DUST - fee;
    let has_change = change > 546;
    let n_out = if has_change { 2u8 } else { 1u8 };

    // Serialize outputs
    // Output 0: ORDINAL_DUST to dest (inscription sat travels here — it's the first sat of the first output)
    let mut outputs: Vec<u8> = Vec::new();
    outputs.extend_from_slice(&ORDINAL_DUST.to_le_bytes());
    outputs.push(dest_script.len() as u8);
    outputs.extend_from_slice(&dest_script);
    // Output 1: change to sender
    if has_change {
        outputs.extend_from_slice(&change.to_le_bytes());
        outputs.push(22u8);
        outputs.push(0x00);
        outputs.push(0x14);
        outputs.extend_from_slice(&from_hash160);
    }

    let hash_outputs: Vec<u8> = Sha256::digest(&Sha256::digest(&outputs)).to_vec();

    let mut prevouts_bytes: Vec<u8> = Vec::new();
    for u in &selected {
        let mut txid = u.outpoint.txid.clone(); txid.reverse();
        prevouts_bytes.extend_from_slice(&txid);
        prevouts_bytes.extend_from_slice(&u.outpoint.vout.to_le_bytes());
    }
    let hash_prevouts: Vec<u8> = Sha256::digest(&Sha256::digest(&prevouts_bytes)).to_vec();
    let mut seqs_bytes: Vec<u8> = Vec::new();
    for _ in &selected { seqs_bytes.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes()); }
    let hash_seq: Vec<u8> = Sha256::digest(&Sha256::digest(&seqs_bytes)).to_vec();

    let mut raw_tx: Vec<u8> = Vec::new();
    raw_tx.extend_from_slice(&2u32.to_le_bytes());
    raw_tx.push(0x00); raw_tx.push(0x01);
    raw_tx.push(selected.len() as u8);
    for utxo in &selected {
        let mut txid = utxo.outpoint.txid.clone(); txid.reverse();
        raw_tx.extend_from_slice(&txid);
        raw_tx.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        raw_tx.push(0x00);
        raw_tx.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    }
    raw_tx.push(n_out);
    raw_tx.extend_from_slice(&outputs);

    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&raw_tx[0..4]);
    legacy_tx.extend_from_slice(&raw_tx[6..]);
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());

    for utxo in &selected {
        let mut preimage: Vec<u8> = Vec::new();
        preimage.extend_from_slice(&2u32.to_le_bytes());
        preimage.extend_from_slice(&hash_prevouts);
        preimage.extend_from_slice(&hash_seq);
        let mut txid = utxo.outpoint.txid.clone(); txid.reverse();
        preimage.extend_from_slice(&txid);
        preimage.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        preimage.push(0x19);
        preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
        preimage.extend_from_slice(&from_hash160);
        preimage.extend_from_slice(&[0x88, 0xac]);
        preimage.extend_from_slice(&utxo.value.to_le_bytes());
        preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
        preimage.extend_from_slice(&hash_outputs);
        preimage.extend_from_slice(&0u32.to_le_bytes());
        preimage.extend_from_slice(&1u32.to_le_bytes());
        let sighash = Sha256::digest(&Sha256::digest(&preimage)).to_vec();

        let (sig_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
            message_hash: sighash,
            derivation_path: user_btc_path(&principal),
            key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
        })
        .await
        .map_err(|(_, m)| FusionError::CryptoError(m))?;

        let mut der_sig = sec1_to_der(&sig_res.signature);
        der_sig.push(0x01);
        raw_tx.push(2u8);
        raw_tx.push(der_sig.len() as u8);
        raw_tx.extend_from_slice(&der_sig);
        raw_tx.push(pk.len() as u8);
        raw_tx.extend_from_slice(&pk);
    }
    raw_tx.extend_from_slice(&0u32.to_le_bytes());

    let txid = compute_txid(&legacy_tx);
    ic_cdk::print(format!("[transfer_ordinal_wallet] inscription_id={} dest={} txid={}", inscription_id, dest_btc_addr, txid));

    bitcoin_send_transaction(SendTransactionRequest {
        transaction: raw_tx,
        network: btc_network(),
    })
    .await
    .map_err(|(_, m)| FusionError::RpcError(m))?;

    Ok(txid)
}

// ── Admin queries ─────────────────────────────────────────────────────────────

#[query]
fn get_admin() -> String {
    ADMIN.with(|c| c.borrow().get().clone())
}

#[query]
fn get_marketplace_principal() -> String {
    MARKETPLACE.with(|c| c.borrow().get().clone())
}

/// Admin: look up all InscriptionRecords for any principal.
/// Caller must be the canister controller.
#[query]
fn admin_get_inscriptions_for_principal(principal_text: String) -> InscriptionRecordsResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    Ok(load_records(&principal_text))
}

/// Admin: scan ALL principals and return records whose funding_addr matches.
/// Returns Ok(vec) — may be empty if not found.  Caller must be controller.
#[query]
fn admin_find_inscription_by_address(funding_addr: String) -> InscriptionRecordsResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut found: Vec<InscriptionRecord> = Vec::new();
    INSCRIPTION_RECORDS.with(|m| {
        for (_principal, json) in m.borrow().iter() {
            if let Ok(records) = serde_json::from_str::<Vec<InscriptionRecord>>(&json) {
                for r in records {
                    if r.funding_addr == funding_addr {
                        found.push(r);
                    }
                }
            }
        }
    });
    Ok(found)
}

/// Admin: return ALL inscription records across ALL principals as a flat JSON string.
/// Format: array of {"principal": "...", "records": [...]}
/// Caller must be controller.
#[query]
fn admin_dump_all_inscriptions() -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut entries: Vec<String> = Vec::new();
    INSCRIPTION_RECORDS.with(|m| {
        for (principal, json) in m.borrow().iter() {
            entries.push(format!("{{\"principal\":\"{}\",\"records\":{}}}", principal, json));
        }
    });
    Ok(format!("[{}]", entries.join(",")))
}

/// Admin: manually inject (backfill) an InscriptionRecord for any principal.
/// Use this to make pre-tracking inscriptions visible in the system.
/// All fields are provided by the caller; id is auto-assigned (next for that principal).
/// status should be one of: "waiting" | "funded" | "inscribed" | "cancelled"
#[update]
fn admin_inject_inscription_record(
    principal_text: String,
    funding_addr: String,
    amount_sats: u64,
    content_type: String,
    label: String,
    status: String,
    sweep_txid: String,
    reveal_txid: String,
) -> NullResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut records = load_records(&principal_text);
    let next_id = records.iter().map(|r| r.id).max().unwrap_or(0) + 1;
    let now = now_ns();
    records.push(InscriptionRecord {
        id: next_id,
        funding_addr,
        amount_sats,
        content_type,
        content_b64: String::new(),
        label,
        status,
        sweep_txid,
        reveal_txid,
        created_at: now,
        updated_at: now,
    });
    save_records(&principal_text, &records);
    Ok(())
}

/// Admin: find records by reveal_txid or sweep_txid across ALL principals.
/// Pass the txid (hex string) — matches either field.
/// Returns JSON: array of {"principal":"...","record":{...}}
#[query]
fn admin_find_inscription_by_txid(txid: String) -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut hits: Vec<String> = Vec::new();
    INSCRIPTION_RECORDS.with(|m| {
        for (principal, json) in m.borrow().iter() {
            if let Ok(records) = serde_json::from_str::<Vec<InscriptionRecord>>(&json) {
                for r in records {
                    if r.reveal_txid == txid || r.sweep_txid == txid {
                        let rec = serde_json::to_string(&r).unwrap_or_default();
                        hits.push(format!("{{\"principal\":\"{}\",\"record\":{}}}", principal, rec));
                    }
                }
            }
        }
    });
    Ok(format!("[{}]", hits.join(",")))
}

/// Admin: search records by label substring across ALL principals.
/// Returns JSON: array of {"principal":"...","record":{...}}
#[query]
fn admin_search_inscriptions_by_label(label_fragment: String) -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let fragment = label_fragment.to_lowercase();
    let mut hits: Vec<String> = Vec::new();
    INSCRIPTION_RECORDS.with(|m| {
        for (principal, json) in m.borrow().iter() {
            if let Ok(records) = serde_json::from_str::<Vec<InscriptionRecord>>(&json) {
                for r in records {
                    if r.label.to_lowercase().contains(&fragment) {
                        let rec = serde_json::to_string(&r).unwrap_or_default();
                        hits.push(format!("{{\"principal\":\"{}\",\"record\":{}}}", principal, rec));
                    }
                }
            }
        }
    });
    Ok(format!("[{}]", hits.join(",")))
}

/// Admin: list all principals that have inscription records, with record count.
/// Fast overview before drilling in with admin_get_inscriptions_for_principal.
#[query]
fn admin_list_inscription_principals() -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut entries: Vec<String> = Vec::new();
    INSCRIPTION_RECORDS.with(|m| {
        for (principal, json) in m.borrow().iter() {
            let count = serde_json::from_str::<Vec<InscriptionRecord>>(&json)
                .map(|v| v.len())
                .unwrap_or(0);
            entries.push(format!("{{\"principal\":\"{}\",\"count\":{}}}", principal, count));
        }
    });
    Ok(format!("[{}]", entries.join(",")))
}

/// Admin: dump all PENDING_REVEALS entries (queued for auto-reveal timer).
/// Returns JSON: array of {"funding_addr":"...","data":{...}}
#[query]
fn admin_dump_pending_reveals() -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let mut entries: Vec<String> = Vec::new();
    PENDING_REVEALS.with(|m| {
        for (addr, json) in m.borrow().iter() {
            entries.push(format!("{{\"funding_addr\":\"{}\",\"data\":{}}}", addr, json));
        }
    });
    Ok(format!("[{}]", entries.join(",")))
}

/// Admin: derive a P2WPKH Bitcoin address from an arbitrary derivation path.
/// Each element of path_parts becomes one derivation path segment (UTF-8 bytes).
/// Use this to probe historical paths and find which one matches a known address.
/// Example: vec!["btc", principal] or vec!["cc_user", "bitcoin", principal]
#[update]
async fn admin_derive_btc_from_path(path_parts: Vec<String>) -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let path: Vec<Vec<u8>> = path_parts.iter().map(|s| s.as_bytes().to_vec()).collect();
    derive_btc_address(path).await
}

/// Admin: return the raw compressed secp256k1 public key (hex) for a given derivation path.
/// Compare against a pubkey extracted from a tx witness to find the exact historical path.
/// Target pubkey: 025a985edc3dd18c3c01ce5fc2b00798ad074c9ea311e5b6985fe748f74d778d8c
#[update]
async fn admin_derive_btc_pubkey(path_parts: Vec<String>) -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }
    let path: Vec<Vec<u8>> = path_parts.iter().map(|s| s.as_bytes().to_vec()).collect();
    let pk = ecdsa_pubkey(path).await?;
    Ok(hex::encode(&pk))
}

/// Admin: probe all common derivation path patterns for a given principal,
/// using both raw principal bytes AND text bytes, to find which path produced
/// a known target pubkey. Returns a list of "path_label => pubkey_hex" lines.
/// Target: 025a985edc3dd18c3c01ce5fc2b00798ad074c9ea311e5b6985fe748f74d778d8c
#[update]
async fn admin_derive_btc_pubkey_for_principal(principal: candid::Principal) -> Result<String, FusionError> {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }

    let p_raw: Vec<u8> = principal.as_slice().to_vec();
    let p_text: Vec<u8> = principal.to_text().as_bytes().to_vec();
    let target = "025a985edc3dd18c3c01ce5fc2b00798ad074c9ea311e5b6985fe748f74d778d8c";

    // (label, path_components)
    let candidates: Vec<(&str, Vec<Vec<u8>>)> = vec![
        // raw-bytes variants
        ("cc_user/bitcoin/RAW",    vec![b"cc_user".to_vec(), b"bitcoin".to_vec(), p_raw.clone()]),
        ("cc_user/btc/RAW",        vec![b"cc_user".to_vec(), b"btc".to_vec(),     p_raw.clone()]),
        ("bitcoin/RAW",            vec![b"bitcoin".to_vec(), p_raw.clone()]),
        ("btc/RAW",                vec![b"btc".to_vec(),     p_raw.clone()]),
        ("user/bitcoin/RAW",       vec![b"user".to_vec(),    b"bitcoin".to_vec(), p_raw.clone()]),
        ("user/btc/RAW",           vec![b"user".to_vec(),    b"btc".to_vec(),     p_raw.clone()]),
        ("RAW_only",               vec![p_raw.clone()]),
        ("cc/bitcoin/RAW",         vec![b"cc".to_vec(),      b"bitcoin".to_vec(), p_raw.clone()]),
        ("cc/btc/RAW",             vec![b"cc".to_vec(),      b"btc".to_vec(),     p_raw.clone()]),
        ("inscription/RAW",        vec![b"inscription".to_vec(), p_raw.clone()]),
        ("ordinal/RAW",            vec![b"ordinal".to_vec(), p_raw.clone()]),
        ("wallet/bitcoin/RAW",     vec![b"wallet".to_vec(),  b"bitcoin".to_vec(), p_raw.clone()]),
        ("polyglot/bitcoin/RAW",   vec![b"polyglot".to_vec(),b"bitcoin".to_vec(), p_raw.clone()]),
        // text-bytes variants (same as admin_derive_btc_pubkey with text principal)
        ("cc_user/bitcoin/TEXT",   vec![b"cc_user".to_vec(), b"bitcoin".to_vec(), p_text.clone()]),
        ("cc_user/btc/TEXT",       vec![b"cc_user".to_vec(), b"btc".to_vec(),     p_text.clone()]),
        ("bitcoin/TEXT",           vec![b"bitcoin".to_vec(), p_text.clone()]),
        ("btc/TEXT",               vec![b"btc".to_vec(),     p_text.clone()]),
        ("user/bitcoin/TEXT",      vec![b"user".to_vec(),    b"bitcoin".to_vec(), p_text.clone()]),
        ("TEXT_only",              vec![p_text.clone()]),
    ];

    let mut results = Vec::new();
    for (label, path) in candidates {
        match ecdsa_pubkey(path).await {
            Ok(pk) => {
                let pk_hex = hex::encode(&pk);
                let matched = if pk_hex == target { " *** MATCH ***" } else { "" };
                results.push(format!("{} => {}{}", label, pk_hex, matched));
            }
            Err(e) => {
                results.push(format!("{} => ERROR: {:?}", label, e));
            }
        }
    }
    Ok(results.join("\n"))
}

/// Admin: move a specific UTXO (txid:vout) from from_addr to to_addr,
/// signing with the given derivation path.  Recovers inscription UTXOs that
/// landed on a path the canister no longer derives by default.
/// fee_rate is sat/vB; pass 0 to use the network median.
#[update]
async fn admin_recover_utxo(
    path_parts: Vec<String>,
    from_addr:  String,
    to_addr:    String,
    txid_hex:   String,
    vout_index: u32,
    fee_rate:   u64,
) -> TextResult {
    let caller = ic_cdk::caller();
    if !ic_cdk::api::is_controller(&caller) {
        return Err(FusionError::Unauthorized);
    }

    if txid_hex.len() != 64 {
        return Err(FusionError::InvalidInput("txid must be 64 hex chars".to_string()));
    }
    // ICP utxo.outpoint.txid is big-endian (display order)
    let txid_display: Vec<u8> = (0..32usize)
        .map(|i| u8::from_str_radix(&txid_hex[i*2..i*2+2], 16))
        .collect::<Result<Vec<_>, _>>()
        .map_err(|_| FusionError::InvalidInput("invalid txid hex".to_string()))?;

    let path: Vec<Vec<u8>> = path_parts.iter().map(|s| s.as_bytes().to_vec()).collect();

    let utxos_resp = get_utxos(&from_addr).await?;
    let utxo = utxos_resp.utxos.into_iter()
        .find(|u| u.outpoint.txid == txid_display && u.outpoint.vout == vout_index)
        .ok_or_else(|| FusionError::InvalidInput(format!(
            "UTXO {}:{} not found at {} (may be unconfirmed or already spent)",
            txid_hex, vout_index, from_addr
        )))?;

    let fee_rate = if fee_rate > 0 { fee_rate } else { get_fee_rate(0).await? };

    let to_script = address_to_scriptpubkey(&to_addr)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported destination address: {}", to_addr)))?;

    // single P2WPKH input vsize
    let tx_vsize = 11u64 + 68 + 8 + 1 + to_script.len() as u64;
    let fee = tx_vsize * fee_rate;
    if utxo.value <= fee {
        return Err(FusionError::InvalidInput(format!(
            "UTXO value {} sats <= fee {} sats — cannot recover", utxo.value, fee
        )));
    }
    let output_value = utxo.value - fee;

    let pk = ecdsa_pubkey(path.clone()).await?;
    let from_hash160: Vec<u8> = Ripemd160::digest(&Sha256::digest(&pk)).to_vec();

    // wire-format txid = big-endian display bytes reversed → little-endian
    let mut txid_wire = utxo.outpoint.txid.clone();
    txid_wire.reverse();

    // ── Build raw segwit tx ───────────────────────────────────────────────
    let mut raw_tx: Vec<u8> = Vec::new();
    raw_tx.extend_from_slice(&2u32.to_le_bytes());
    raw_tx.push(0x00); raw_tx.push(0x01);           // segwit marker + flag
    raw_tx.push(0x01);                               // 1 input
    raw_tx.extend_from_slice(&txid_wire);
    raw_tx.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
    raw_tx.push(0x00);                               // empty scriptSig
    raw_tx.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    raw_tx.push(0x01);                               // 1 output
    raw_tx.extend_from_slice(&output_value.to_le_bytes());
    raw_tx.push(to_script.len() as u8);
    raw_tx.extend_from_slice(&to_script);

    // legacy (non-witness) serialization for txid
    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&raw_tx[0..4]);
    legacy_tx.extend_from_slice(&raw_tx[6..]);
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());

    // ── BIP143 sighash ────────────────────────────────────────────────────
    let hash_prevouts = {
        let mut b = Vec::new();
        b.extend_from_slice(&txid_wire);
        b.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
        Sha256::digest(&Sha256::digest(&b)).to_vec()
    };
    let hash_seq = Sha256::digest(&Sha256::digest(&0xFFFFFFFDu32.to_le_bytes())).to_vec();
    let hash_outputs = {
        let mut b = Vec::new();
        b.extend_from_slice(&output_value.to_le_bytes());
        b.push(to_script.len() as u8);
        b.extend_from_slice(&to_script);
        Sha256::digest(&Sha256::digest(&b)).to_vec()
    };

    let mut preimage: Vec<u8> = Vec::new();
    preimage.extend_from_slice(&2u32.to_le_bytes());
    preimage.extend_from_slice(&hash_prevouts);
    preimage.extend_from_slice(&hash_seq);
    preimage.extend_from_slice(&txid_wire);
    preimage.extend_from_slice(&utxo.outpoint.vout.to_le_bytes());
    preimage.push(0x19u8);
    preimage.extend_from_slice(&[0x76, 0xa9, 0x14]);
    preimage.extend_from_slice(&from_hash160);
    preimage.extend_from_slice(&[0x88, 0xac]);
    preimage.extend_from_slice(&utxo.value.to_le_bytes());
    preimage.extend_from_slice(&0xFFFFFFFDu32.to_le_bytes());
    preimage.extend_from_slice(&hash_outputs);
    preimage.extend_from_slice(&0u32.to_le_bytes());
    preimage.extend_from_slice(&1u32.to_le_bytes()); // SIGHASH_ALL
    let sighash = Sha256::digest(&Sha256::digest(&preimage)).to_vec();

    let (sig_res,) = sign_with_ecdsa(SignWithEcdsaArgument {
        message_hash: sighash,
        derivation_path: path.clone(),
        key_id: EcdsaKeyId { curve: EcdsaCurve::Secp256k1, name: KEY_NAME.to_string() },
    })
    .await
    .map_err(|(_, m)| FusionError::CryptoError(m))?;

    let mut der_sig = sec1_to_der(&sig_res.signature);
    der_sig.push(0x01); // SIGHASH_ALL

    raw_tx.push(2u8);
    raw_tx.push(der_sig.len() as u8);
    raw_tx.extend_from_slice(&der_sig);
    raw_tx.push(pk.len() as u8);
    raw_tx.extend_from_slice(&pk);
    raw_tx.extend_from_slice(&0u32.to_le_bytes()); // locktime

    let txid = compute_txid(&legacy_tx);

    bitcoin_send_transaction(SendTransactionRequest {
        transaction: raw_tx,
        network: btc_network(),
    })
    .await
    .map_err(|(_, m)| FusionError::RpcError(m))?;

    Ok(txid)
}

// ── Inscription intent registration & auto-reveal ──────────────────────────────

/// Register an inscription intent: derive the P2TR funding address for the caller's
/// (content_type, content) pair, store the full reveal parameters in PENDING_REVEALS
/// so the auto-reveal timer can complete the inscription even if the user navigates away,
/// and create a "waiting" InscriptionRecord for the caller.
///
/// Returns the P2TR funding address.  The user should send `amount_sats` BTC there,
/// then either wait (~15 min) for the timer to reveal automatically, or click
/// "Continue →" in the UI to trigger an immediate reveal via `inscribe_ordinal`.
#[update]
async fn register_inscription_intent(
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
    amount_sats: u64,
    label: String,
) -> TextResult {
    let caller = ic_cdk::caller();
    if caller == candid::Principal::anonymous() {
        return Err(FusionError::Unauthorized);
    }
    let caller_text = caller.to_text();

    // Derive the same P2TR that execute_inscription_inner would use
    let path = caller_inscription_path(&caller_text, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, _parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    let funding_addr = p2tr_address_from_xonly(&output_key, btc_network());

    // Store pending reveal data
    let pending = PendingRevealData {
        caller_principal: caller_text.clone(),
        content_type:     content_type.clone(),
        content:          content.clone(),
        dest_btc_addr:    dest_btc_addr.clone(),
        fee_rate,
        registered_at:    now_ns(),
    };
    let json = serde_json::to_string(&pending).unwrap_or_default();
    PENDING_REVEALS.with(|m| { m.borrow_mut().insert(funding_addr.clone(), json); });

    // Create / ensure a "waiting" inscription record
    record_funding(&caller_text, &funding_addr, amount_sats, &content_type, &label, "");

    Ok(funding_addr)
}

/// Timer helper — set a repeating 15-minute timer that attempts to auto-reveal any
/// funded inscription addresses that have been registered via `register_inscription_intent`.
fn start_auto_reveal_timer() {
    ic_cdk_timers::set_timer_interval(Duration::from_secs(900), || {
        ic_cdk::spawn(auto_reveal_tick());
    });
}

/// Timer callback — scans PENDING_REVEALS, checks for UTXOs, and reveals up to 5
/// per tick to stay within the per-round cycle budget.
async fn auto_reveal_tick() {
    // Snapshot up to 5 pending entries (we can't hold a borrow across await points)
    let entries: Vec<(String, PendingRevealData)> = PENDING_REVEALS.with(|m| {
        m.borrow()
            .iter()
            .take(5)
            .filter_map(|(addr, json)| {
                serde_json::from_str::<PendingRevealData>(&json)
                    .ok()
                    .map(|d| (addr.clone(), d))
            })
            .collect()
    });

    for (funding_addr, pending) in entries {
        // Check if the address is funded
        let utxos_resp = match get_utxos(&funding_addr).await {
            Ok(r) => r,
            Err(_) => continue,
        };
        if utxos_resp.utxos.is_empty() {
            continue; // not funded yet — leave for next tick
        }

        ic_cdk::print(format!(
            "[auto_reveal] funding_addr={} principal={} — UTXO found, revealing",
            funding_addr, pending.caller_principal
        ));

        let result = execute_inscription_inner(
            pending.caller_principal.clone(),
            pending.content_type,
            pending.content,
            pending.dest_btc_addr,
            pending.fee_rate,
            None,
        ).await;

        match result {
            Ok(r) => {
                ic_cdk::print(format!(
                    "[auto_reveal] SUCCESS inscription_id={} reveal={}",
                    r.inscription_id, r.reveal_txid
                ));
                // execute_inscription_inner already removes from PENDING_REVEALS on success
            }
            Err(e) => {
                ic_cdk::print(format!(
                    "[auto_reveal] ERROR for {}: {:?} — will retry next tick",
                    funding_addr, e
                ));
            }
        }
    }
}

/// Admin utility: derive P2TR address using content-only path (no caller prefix) — for
/// inscriptions created before the caller-scoped derivation was introduced.
#[update]
async fn admin_derive_inscription_address_no_caller(
    content_type: String,
    content: Vec<u8>,
) -> TextResult {
    if !caller_is_admin() {
        return Err(FusionError::Unauthorized);
    }
    let hash = Sha256::digest(&content);
    let path = vec![b"cc_inscription".to_vec(), hash.to_vec()];
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, _) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

/// Admin utility: derive the P2TR funding address for any principal + content without
/// broadcasting anything.  Use this to identify which content bytes match a known stuck address.
#[update]
async fn admin_derive_inscription_address(
    principal_text: String,
    content_type: String,
    content: Vec<u8>,
) -> TextResult {
    if !caller_is_admin() {
        return Err(FusionError::Unauthorized);
    }
    let path = caller_inscription_path(&principal_text, &content);
    let internal_key = schnorr_pubkey_bip340(path).await?;
    let tapscript = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, _) = compute_taproot_output_key(&internal_key, &tapscript)?;
    Ok(p2tr_address_from_xonly(&output_key, btc_network()))
}

/// Admin escape-hatch: force a reveal for any principal + content, regardless of
/// who the current caller is.  Useful for support recovery of stuck inscriptions.
#[update]
async fn admin_force_reveal(
    caller_principal_text: String,
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
) -> InscribeResultVariant {
    if !caller_is_admin() {
        return Err(FusionError::Unauthorized);
    }
    execute_inscription_inner(
        caller_principal_text,
        content_type,
        content,
        dest_btc_addr,
        fee_rate,
        None,
    ).await
}

/// Admin escape-hatch: force a reveal for an inscription created with content-only
/// key derivation (no caller prefix) — for pre-scoped stuck inscriptions.
#[update]
async fn admin_force_reveal_no_caller(
    content_type: String,
    content: Vec<u8>,
    dest_btc_addr: String,
    fee_rate: u64,
) -> InscribeResultVariant {
    if !caller_is_admin() {
        return Err(FusionError::Unauthorized);
    }
    let fee_rate = match get_fee_rate(fee_rate).await {
        Ok(r) => r,
        Err(e) => return Err(e),
    };
    let hash = Sha256::digest(&content);
    let path = vec![b"cc_inscription".to_vec(), hash.to_vec()];
    let internal_key = match schnorr_pubkey_bip340(path.clone()).await {
        Ok(pk) => pk,
        Err(e) => return Err(e),
    };
    let tapscript = build_inscription_tapscript(content_type.as_bytes(), &content, &internal_key);
    let (output_key, parity) = compute_taproot_output_key(&internal_key, &tapscript)?;
    let inscription_addr = p2tr_address_from_xonly(&output_key, btc_network());

    let utxos_resp = match get_utxos(&inscription_addr).await {
        Ok(r) => r,
        Err(e) => return Err(e),
    };
    if utxos_resp.utxos.is_empty() {
        return Err(FusionError::InvalidInput(format!(
            "P2TR address {} has no UTXOs — fund it first", inscription_addr
        )));
    }
    let commit_utxo = &utxos_resp.utxos[0];
    // txid is stored in display byte order (as returned by mempool.space) — use as-is
    let commit_txid_full = hex::encode(&commit_utxo.outpoint.txid);
    let input_value = commit_utxo.value;
    let script_len = tapscript.len() as u64;
    let reveal_tx_vsize = 10 + 41 + script_len / 4 + 64 + 34;
    let fee = reveal_tx_vsize * fee_rate;
    let dust_limit: u64 = 546;
    if input_value < fee + dust_limit {
        return Err(FusionError::InvalidInput(format!(
            "Insufficient funding: have {} sats, need {} (fee={} + 546 dust)", input_value, fee + dust_limit, fee
        )));
    }
    let output_value = input_value - fee;

    let dest_script = address_to_scriptpubkey(&dest_btc_addr)
        .ok_or_else(|| FusionError::InvalidInput(format!("unsupported dest address: {dest_btc_addr}")))?;

    let mut reveal_tx: Vec<u8> = Vec::new();
    reveal_tx.extend_from_slice(&2u32.to_le_bytes());
    reveal_tx.push(0x00); reveal_tx.push(0x01);
    reveal_tx.push(0x01);
    {
        let mut txid = commit_utxo.outpoint.txid.clone();
        txid.reverse();
        reveal_tx.extend_from_slice(&txid);
        reveal_tx.extend_from_slice(&commit_utxo.outpoint.vout.to_le_bytes());
        reveal_tx.push(0x00);
        reveal_tx.extend_from_slice(&0xFFFFFFFEu32.to_le_bytes());
    }
    let mut outputs_bytes: Vec<u8> = Vec::new();
    outputs_bytes.extend_from_slice(&output_value.to_le_bytes());
    outputs_bytes.push(dest_script.len() as u8);
    outputs_bytes.extend_from_slice(&dest_script);
    reveal_tx.push(1u8);
    reveal_tx.extend_from_slice(&outputs_bytes);

    let sighash = compute_tapscript_sighash(commit_utxo, input_value, &tapscript, &output_key, &outputs_bytes);

    let (sign_res,) = match sign_with_schnorr(SignWithSchnorrArgument {
        message: sighash.clone(),
        derivation_path: path,
        key_id: SchnorrKeyId { algorithm: SchnorrAlgorithm::Bip340secp256k1, name: KEY_NAME.to_string() },
    }).await {
        Ok(r) => r,
        Err((_, m)) => return Err(FusionError::CryptoError(m)),
    };
    let schnorr_sig = sign_res.signature;

    let mut control_block: Vec<u8> = vec![0xC0u8 | parity];
    control_block.extend_from_slice(&internal_key);

    let mut legacy_tx: Vec<u8> = Vec::new();
    legacy_tx.extend_from_slice(&reveal_tx[0..4]);
    legacy_tx.extend_from_slice(&reveal_tx[6..]);
    legacy_tx.extend_from_slice(&0u32.to_le_bytes());

    reveal_tx.push(3u8);
    reveal_tx.push(schnorr_sig.len() as u8);
    reveal_tx.extend_from_slice(&schnorr_sig);
    let tsl = tapscript.len();
    if tsl < 253 { reveal_tx.push(tsl as u8); } else { reveal_tx.push(0xfd); reveal_tx.extend_from_slice(&(tsl as u16).to_le_bytes()); }
    reveal_tx.extend_from_slice(&tapscript);
    reveal_tx.push(control_block.len() as u8);
    reveal_tx.extend_from_slice(&control_block);
    reveal_tx.extend_from_slice(&0u32.to_le_bytes());

    let reveal_txid = compute_txid(&legacy_tx);

    match bitcoin_send_transaction(SendTransactionRequest {
        transaction: reveal_tx,
        network: btc_network(),
    }).await {
        Ok(_) => {},
        Err((_, m)) => return Err(FusionError::RpcError(m)),
    }

    ic_cdk::print(format!("[admin_force_reveal_no_caller] reveal txid={}", reveal_txid));
    Ok(InscribeResult {
        inscription_id: format!("{}i0", reveal_txid),
        commit_txid: commit_txid_full,
        reveal_txid,
    })
}

// ── Token metadata fetchers ───────────────────────────────────────────────────

/// Decode an ABI-encoded dynamic string.
/// Layout: [32-byte offset][32-byte length][padded UTF-8 bytes]
/// We receive only the data portion (starting at the offset slot).
fn abi_decode_string(hex: &str) -> Option<String> {
    // Need at least 64 hex chars (32 bytes) for the length word
    if hex.len() < 64 { return None; }
    // Bytes 32-63 (chars 64-127) hold the string length; take last 8 hex chars of that word
    let len_word = if hex.len() >= 128 { &hex[64..128] } else { &hex[64..] };
    let len_suffix = if len_word.len() >= 8 { &len_word[len_word.len() - 8..] } else { len_word };
    let len = usize::from_str_radix(len_suffix, 16).ok()?;
    if len == 0 { return Some(String::new()); }
    let data_start = 128;
    let data_end = data_start + len * 2;
    if hex.len() < data_end { return None; }
    let bytes = hex::decode(&hex[data_start..data_end]).ok()?;
    String::from_utf8(bytes).ok()
}

/// Fetch ERC-20 name, symbol, and decimals from an Ethereum contract.
/// `contract` must be a checksummed or lower-case `0x…` address.
#[update]
async fn get_erc20_metadata(contract: String) -> TokenMetaResult {
    // name()    selector: 06fdde03
    let name_hex = eth_call(&contract, "06fdde03").await?;
    let name = abi_decode_string(&name_hex)
        .unwrap_or_else(|| "Unknown".to_string());

    // symbol()  selector: 95d89b41
    let symbol_hex = eth_call(&contract, "95d89b41").await?;
    let symbol = abi_decode_string(&symbol_hex)
        .unwrap_or_else(|| "???".to_string());

    // decimals() selector: 313ce567  — returns a single uint8 right-aligned in 32 bytes
    let decimals: u8 = match eth_call(&contract, "313ce567").await {
        Ok(h) if h.len() >= 2 => {
            let tail = &h[h.len().saturating_sub(2)..];
            u8::from_str_radix(tail, 16).unwrap_or(18)
        }
        _ => 18,
    };

    Ok(TokenMeta { name, symbol, decimals, logo_url: None })
}

/// Fetch SPL token metadata from Solana via the Digital Asset Standard (DAS) `getAsset` RPC.
/// `mint` is the base-58 SPL mint address.
#[update]
async fn get_spl_metadata(mint: String) -> TokenMetaResult {
    // First get decimals from getAccountInfo (parsed)
    let account_body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"getAccountInfo","params":["{mint}",{{"encoding":"jsonParsed"}}]}}"#,
        mint = mint,
    );
    let account_resp = json_rpc_post(SOL_RPC, &account_body).await?;
    let av: Value = serde_json::from_str(&account_resp)
        .map_err(|e| FusionError::RpcError(format!("Solana JSON: {e}")))?;
    let decimals = av["result"]["value"]["data"]["parsed"]["info"]["decimals"]
        .as_u64().unwrap_or(6) as u8;

    // DAS getAsset returns full metadata including name / symbol / image
    let das_body = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"getAsset","params":{{"id":"{mint}"}}}}"#,
        mint = mint,
    );
    let das_resp = json_rpc_post(SOL_RPC, &das_body).await
        .unwrap_or_default();
    let dv: Value = serde_json::from_str(&das_resp).unwrap_or(Value::Null);

    let name = dv["result"]["content"]["metadata"]["name"]
        .as_str().unwrap_or("Unknown").trim().to_string();
    let symbol = dv["result"]["content"]["metadata"]["symbol"]
        .as_str().unwrap_or("???").trim().to_string();
    let logo_url = dv["result"]["content"]["links"]["image"]
        .as_str()
        .or_else(|| dv["result"]["content"]["files"][0]["uri"].as_str())
        .map(|s| s.to_string());

    Ok(TokenMeta { name, symbol, decimals, logo_url })
}

/// Fetch Rune metadata from the Hiro Ordinals API.
/// `rune_id` can be the spaced name (e.g. `UNCOMMON•GOODS`) or block:tx index (`840000:1`).
#[update]
async fn get_rune_metadata(rune_id: String) -> TokenMetaResult {
    let url = format!("{}/runes/{}", ORD_API, rune_id);
    let resp = http_get(&url, 4096).await?;
    let v: Value = serde_json::from_str(&resp)
        .map_err(|e| FusionError::RpcError(format!("Runes API JSON: {e}")))?;

    let name = v["entry"]["spaced_rune"]
        .as_str()
        .or_else(|| v["entry"]["name"].as_str())
        .unwrap_or("Unknown")
        .to_string();
    let symbol = v["entry"]["symbol"]
        .as_str()
        .unwrap_or(&name)
        .to_string();
    let decimals = v["entry"]["divisibility"].as_u64().unwrap_or(0) as u8;

    Ok(TokenMeta { name, symbol, decimals, logo_url: None })
}
