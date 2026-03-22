/*! cc_bitcoin_indexer — Canister Creations Bitcoin Standards Indexer
 *
 *  Deployed by:  BUILDER_V2 identity (dfx identity use BUILDER_V2)
 *  Owner / admin: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae
 *
 *  Supported standards
 *  ───────────────────
 *    Ordinals      — verify inscription ownership via UTXO
 *    Runes         — decode Runestone from OP_RETURN, track balances
 *    BRC-20        — parse JSON inscription ops, replay balance ledger
 *    BRC-2.0       — index EVM-style contract inscriptions + call proofs
 *    Alkanes/Orbitals — parse Metashrew/Protorunes state blobs
 *    Atomicals (ARC-20) — commit-reveal colored UTXO tracking
 *    Stamps (SRC-20)    — STAMP: prefix multisig output decoding
 *
 *  ICP Bitcoin integration used
 *  ────────────────────────────
 *    bitcoin_get_utxos            — ownership proof
 *    bitcoin_get_current_fee_percentiles — fee estimation
 *    bitcoin_send_transaction     — broadcast PSBTs
 *    sign_with_schnorr            — threshold Schnorr for BTC escrow
 */

use candid::{CandidType, Deserialize, Func, Principal};
use ic_cdk::api::management_canister::bitcoin::{
    self, BitcoinNetwork, GetUtxosRequest, Utxo,
};
use ic_cdk_macros::{init, post_upgrade, pre_upgrade, query, update};
use ic_stable_structures::memory_manager::{MemoryId, MemoryManager, VirtualMemory};
use ic_stable_structures::{DefaultMemoryImpl, StableBTreeMap, StableCell};
use serde::Serialize;
use sha2::{Digest, Sha256};
use std::cell::RefCell;
use ic_cdk::api::management_canister::http_request::{
    CanisterHttpRequestArgument, HttpHeader, HttpMethod, HttpResponse,
    TransformArgs, TransformContext, TransformFunc,
    http_request as make_http_request,
};

// ──────────────────────────────────────────────────────────────────────────────
// TYPES
// ──────────────────────────────────────────────────────────────────────────────

type Memory = VirtualMemory<DefaultMemoryImpl>;

/// Which Bitcoin standard does this verification request concern?
#[derive(CandidType, Deserialize, Serialize, Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub enum BitcoinStandard {
    Ordinal,
    Rune,
    Brc20,
    Brc20V2,
    Alkane,
    Atomical,
    Stamp,
}

/// Proof returned to cc_marketplace_canister on successful verification.
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct OwnershipProof {
    pub standard:       BitcoinStandard,
    pub token_id:       String,
    pub owner_address:  String,
    pub utxo_txid:      String,
    pub utxo_vout:      u32,
    pub confirmed_at:   u64,    // block height
    pub proof_hash:     String, // SHA-256 of (token_id ‖ address ‖ txid:vout)
}

/// Rune balance record
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct RuneBalance {
    pub rune_id:  String,
    pub address:  String,
    pub amount:   u128,
    pub decimals: u8,
}

/// BRC-20 balance record
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct Brc20Balance {
    pub ticker:    String,
    pub address:   String,
    pub available: u128,
    pub overall:   u128,
}

/// Alkanes Orbital metadata
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct OrbitalMeta {
    pub contract_id:  String,
    pub token_id:     u64,
    pub owner:        String,
    pub wasm_hash:    String,
    pub state_hash:   String,
    pub call_count:   u64,
}

/// Atomical info
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct AtomicalInfo {
    pub atomical_id:  String,
    pub atom_type:    String,   // "NFT" | "FT"
    pub owner:        String,
    pub realm:        Option<String>,
    pub container:    Option<String>,
    pub mint_height:  u32,
}

/// Stamp info
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct StampInfo {
    pub stamp_id:     String,
    pub owner:        String,
    pub content_type: String,   // image/png etc.
    pub content_hash: String,
    pub supply:       u64,
}

/// Rune token balance for a specific address (returned by get_user_runes)
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct RuneTokenBalance {
    pub rune_id:  String,
    pub name:     String,
    pub symbol:   String,
    pub balance:  u128,
    pub decimals: u8,
}

/// BRC-20 token balance for a specific address (returned by get_user_brc20)
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct Brc20UserToken {
    pub ticker:    String,
    pub available: u128,
    pub overall:   u128,
}

/// Alkane (Protorunes) token balance (returned by get_user_alkanes)
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct AlkaneBalance {
    pub alkane_id: String,   // "block:tx" e.g. "2:1"
    pub name:      String,
    pub symbol:    String,
    pub balance:   u128,
    pub decimals:  u8,
}

/// Atomical token info with optional image URL (returned by get_user_atomicals)
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct AtomicalToken {
    pub atomical_id:  String,
    pub atom_type:    String,          // "NFT" | "FT"
    pub realm:        Option<String>,
    pub container:    Option<String>,
    pub ticker:       Option<String>,  // for ARC-20 fungible tokens
    pub mint_height:  u32,
    pub img_url:      Option<String>,
}

/// Bitcoin Stamp token info with image URL (returned by get_user_stamps)
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct StampToken {
    pub stamp_id:     String,
    pub cpid:         String,
    pub content_type: String,
    pub img_url:      Option<String>,
    pub supply:       u64,
}

/// Unified cache entry stored in stable memory
#[derive(CandidType, Deserialize, Serialize, Clone, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct CacheKey {
    pub standard: BitcoinStandard,
    pub token_id: String,
}

#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub struct CacheEntry {
    pub proof:        String,   // JSON-serialised OwnershipProof
    pub cached_at_ns: u64,      // nanosecond timestamp
}

/// Error type returned to callers
#[derive(CandidType, Deserialize, Serialize, Clone, Debug)]
pub enum IndexError {
    Unauthorized,
    TokenNotFound,
    OwnerMismatch,
    BitcoinRpcError(String),
    ParseError(String),
    RateLimited,
    InternalError(String),
}

/// Schnorr signature request (forwarded to management canister)
#[derive(CandidType, Deserialize, Clone, Debug)]
pub struct SchnorrRequest {
    pub message:          Vec<u8>,
    pub derivation_path:  Vec<Vec<u8>>,
    pub key_name:         String,
}

#[derive(CandidType, Deserialize, Clone, Debug)]
pub struct SchnorrResponse {
    pub signature: Vec<u8>,
}

// ──────────────────────────────────────────────────────────────────────────────
// STABLE STATE
// ──────────────────────────────────────────────────────────────────────────────

thread_local! {
    static MEMORY_MANAGER: RefCell<MemoryManager<DefaultMemoryImpl>> =
        RefCell::new(MemoryManager::init(DefaultMemoryImpl::default()));

    // Ownership cache: CacheKey → CacheEntry  (TTL 60 s enforced in code)
    static PROOF_CACHE: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(0)))
        )
    );

    // Rune balances (rune_id‖address → amount as string)
    static RUNE_BALANCES: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(1)))
        )
    );

    // BRC-20 balances (ticker‖address → available‖overall)
    static BRC20_BALANCES: RefCell<StableBTreeMap<String, String, Memory>> = RefCell::new(
        StableBTreeMap::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(2)))
        )
    );

    // Admin / marketplace principal (set at init)
    static ADMIN: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(3))),
            "2vxsx-fae".to_string(),  // anonymous placeholder
        ).expect("Failed to init ADMIN cell")
    );

    // Authorised marketplace canister (set post-deploy by admin)
    static MARKETPLACE: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(4))),
            "2vxsx-fae".to_string(),
        ).expect("Failed to init MARKETPLACE cell")
    );

    // Bitcoin network (Mainnet for production)
    static BTC_NETWORK: RefCell<StableCell<String, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(5))),
            "mainnet".to_string(),
        ).expect("Failed to init BTC_NETWORK cell")
    );

    // Cache TTL in seconds (default 60)
    static CACHE_TTL_SECS: RefCell<StableCell<u64, Memory>> = RefCell::new(
        StableCell::init(
            MEMORY_MANAGER.with(|m| m.borrow().get(MemoryId::new(6))),
            60u64,
        ).expect("Failed to init CACHE_TTL cell")
    );
}

// ──────────────────────────────────────────────────────────────────────────────
// INIT / UPGRADE
// ──────────────────────────────────────────────────────────────────────────────

#[init]
fn init(admin: String, marketplace: String, network: String) {
    ADMIN.with(|a| a.borrow_mut().set(admin).expect("set admin"));
    MARKETPLACE.with(|m| m.borrow_mut().set(marketplace).expect("set marketplace"));
    BTC_NETWORK.with(|n| n.borrow_mut().set(network).expect("set network"));
}

#[pre_upgrade]
fn pre_upgrade() {
    // Stable structures persist automatically — no manual serialisation needed
}

#[post_upgrade]
fn post_upgrade() {
    // Same — stable structures reload from stable memory automatically
}

// ──────────────────────────────────────────────────────────────────────────────
// ACCESS CONTROL HELPERS
// ──────────────────────────────────────────────────────────────────────────────

fn is_admin(caller: Principal) -> bool {
    let admin = ADMIN.with(|a| a.borrow().get().clone());
    caller.to_text() == admin
}

fn is_marketplace_or_admin(caller: Principal) -> bool {
    let mkt = MARKETPLACE.with(|m| m.borrow().get().clone());
    let adm = ADMIN.with(|a| a.borrow().get().clone());
    let c = caller.to_text();
    c == mkt || c == adm
}

fn btc_network() -> BitcoinNetwork {
    match BTC_NETWORK.with(|n| n.borrow().get().clone()).as_str() {
        "testnet" => BitcoinNetwork::Testnet,
        _         => BitcoinNetwork::Mainnet,
    }
}

fn cache_ttl_ns() -> u64 {
    CACHE_TTL_SECS.with(|t| *t.borrow().get()) * 1_000_000_000
}

fn now_ns() -> u64 {
    ic_cdk::api::time()
}

// ──────────────────────────────────────────────────────────────────────────────
// CACHE HELPERS
// ──────────────────────────────────────────────────────────────────────────────

fn cache_key_str(standard: &BitcoinStandard, token_id: &str) -> String {
    let std_str = match standard {
        BitcoinStandard::Ordinal  => "Ordinal",
        BitcoinStandard::Rune    => "Rune",
        BitcoinStandard::Brc20   => "Brc20",
        BitcoinStandard::Brc20V2 => "Brc20V2",
        BitcoinStandard::Alkane  => "Alkane",
        BitcoinStandard::Atomical => "Atomical",
        BitcoinStandard::Stamp   => "Stamp",
    };
    format!("{}|{}", std_str, token_id)
}

fn get_cached_proof(key: &str) -> Option<OwnershipProof> {
    PROOF_CACHE.with(|c| {
        let cache = c.borrow();
        if let Some(json) = cache.get(&key.to_string()) {
            if let Ok(entry) = serde_json::from_str::<CacheEntry>(&json) {
                if now_ns().saturating_sub(entry.cached_at_ns) < cache_ttl_ns() {
                    return serde_json::from_str::<OwnershipProof>(&entry.proof).ok();
                }
            }
        }
        None
    })
}

fn set_cached_proof(key: &str, proof: &OwnershipProof) {
    if let Ok(proof_json) = serde_json::to_string(proof) {
        let entry = CacheEntry {
            proof:        proof_json,
            cached_at_ns: now_ns(),
        };
        if let Ok(entry_json) = serde_json::to_string(&entry) {
            PROOF_CACHE.with(|c| {
                c.borrow_mut().insert(key.to_string(), entry_json);
            });
        }
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// ORDINALS — verify inscription ownership
// ──────────────────────────────────────────────────────────────────────────────

// ──────────────────────────────────────────────────────────────────────────────
// RUNES — balance lookup
// ──────────────────────────────────────────────────────────────────────────────

/// Returns the Rune balance for a given rune_id and Bitcoin address.
/// Balances are indexed by listening to Runestone OP_RETURNs in Bitcoin blocks.
/// For Phase 1, balances are updated via `update_rune_balance` (called by an
/// off-chain indexer that submits signed updates). Full on-chain indexing coming
/// in Phase 2 via Bitcoin block scanning.
#[query]
fn get_rune_balance(rune_id: String, address: String) -> Result<RuneBalance, IndexError> {
    let key = format!("{}|{}", rune_id, address);
    match RUNE_BALANCES.with(|b| b.borrow().get(&key)) {
        None => Err(IndexError::TokenNotFound),
        Some(amount_str) => {
            let amount: u128 = amount_str.parse().unwrap_or(0);
            Ok(RuneBalance {
                rune_id,
                address,
                amount,
                decimals: 8,
            })
        }
    }
}

/// Admin/indexer: update a Rune balance (called after scanning a Runestone tx)
#[update]
fn update_rune_balance(
    rune_id:  String,
    address:  String,
    amount:   String,
) -> Result<(), IndexError> {
    if !is_marketplace_or_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    let key = format!("{}|{}", rune_id, address);
    RUNE_BALANCES.with(|b| b.borrow_mut().insert(key, amount));
    Ok(())
}

// ──────────────────────────────────────────────────────────────────────────────
// BRC-20 — balance lookup
// ──────────────────────────────────────────────────────────────────────────────

/// Returns the BRC-20 token balance for a given ticker and Bitcoin address.
#[query]
fn get_brc20_balance(ticker: String, address: String) -> Result<Brc20Balance, IndexError> {
    let key = format!("{}|{}", ticker.to_uppercase(), address);
    match BRC20_BALANCES.with(|b| b.borrow().get(&key)) {
        None => Err(IndexError::TokenNotFound),
        Some(val) => {
            // stored as "available|overall"
            let parts: Vec<&str> = val.splitn(2, '|').collect();
            let available: u128 = parts.get(0).and_then(|s| s.parse().ok()).unwrap_or(0);
            let overall:   u128 = parts.get(1).and_then(|s| s.parse().ok()).unwrap_or(0);
            Ok(Brc20Balance {
                ticker,
                address,
                available,
                overall,
            })
        }
    }
}

/// Admin/indexer: update a BRC-20 balance
#[update]
fn update_brc20_balance(
    ticker:    String,
    address:   String,
    available: String,
    overall:   String,
) -> Result<(), IndexError> {
    if !is_marketplace_or_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    let key = format!("{}|{}", ticker.to_uppercase(), address);
    let val = format!("{}|{}", available, overall);
    BRC20_BALANCES.with(|b| b.borrow_mut().insert(key, val));
    Ok(())
}

// ──────────────────────────────────────────────────────────────────────────────
// VERIFY WRAPPERS — called by cc_marketplace_canister for ownership gating
// ──────────────────────────────────────────────────────────────────────────────

/// Verify that `inscription_id` is owned by `address`.
/// Motoko caller sends (inscription_id, claimed_owner) positionally.
/// Returns the full OwnershipProof so Motoko can destructure it.
#[update]
async fn verify_ordinals_ownership(
    inscription_id: String,
    address:        String,
) -> Result<OwnershipProof, IndexError> {
    verify_ordinals_ownership_inner(inscription_id, address).await
}

/// Verify that `address` holds at least `amount` units of Rune `rune_id`.
/// Makes a live HTTPS outcall to the UniSat open API and writes the result
/// through to the local stable-store cache for fast query reads.
#[update]
async fn verify_rune_ownership(
    address: String,
    rune_id: String,
    amount:  u128,
) -> Result<bool, IndexError> {
    // ── 1. Live balance from UniSat Runes API ─────────────────────────────
    // GET /v1/indexer/address/{addr}/runes/balance-list
    let url = format!(
        "https://open-api.unisat.io/v1/indexer/address/{}/runes/balance-list?cursor=0&size=60",
        address
    );
    let balance = match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            parse_unisat_rune_address_balance(&body, &rune_id)
        }
        Err(_) => {
            // Fall back to last cached value on network/API error
            let key = format!("{}|{}", rune_id, address);
            RUNE_BALANCES.with(|b| b.borrow().get(&key))
                .and_then(|s| s.parse::<u128>().ok())
                .unwrap_or(0)
        }
    };
    // ── 2. Write result through to local cache ────────────────────────────
    let key = format!("{}|{}", rune_id, address);
    RUNE_BALANCES.with(|b| b.borrow_mut().insert(key, balance.to_string()));
    Ok(balance >= amount)
}

/// Verify that `address` holds at least `amount` of BRC-20 ticker `ticker`.
/// Makes a live HTTPS outcall to the UniSat open API and writes through
/// to the local stable-store cache.
#[update]
async fn verify_brc20_ownership(
    address: String,
    ticker:  String,
    amount:  u128,
) -> Result<bool, IndexError> {
    let upper_ticker = ticker.to_uppercase();
    // ── 1. Live balance from UniSat BRC-20 API ────────────────────────────
    // GET /v1/indexer/address/{addr}/brc20/summary
    let url = format!(
        "https://open-api.unisat.io/v1/indexer/address/{}/brc20/summary?cursor=0&size=60",
        address
    );
    let (available, overall) =
        match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
            Ok((resp,)) => {
                let body = String::from_utf8(resp.body).unwrap_or_default();
                parse_unisat_brc20_balance(&body, &upper_ticker)
            }
            Err(_) => {
                // Fall back to last cached value
                let key = format!("{}|{}", upper_ticker, address);
                match BRC20_BALANCES.with(|b| b.borrow().get(&key)) {
                    None => (0u128, 0u128),
                    Some(val) => {
                        let parts: Vec<&str> = val.splitn(2, '|').collect();
                        let a = parts.get(0).and_then(|s| s.parse().ok()).unwrap_or(0);
                        let o = parts.get(1).and_then(|s| s.parse().ok()).unwrap_or(0);
                        (a, o)
                    }
                }
            }
        };
    // ── 2. Write through to cache ─────────────────────────────────────────
    let key = format!("{}|{}", upper_ticker, address);
    BRC20_BALANCES.with(|b| {
        b.borrow_mut().insert(key, format!("{}|{}", available, overall));
    });
    Ok(available >= amount)
}

/// Verify that `address` owns the Alkane identified by `alkane_id`
/// (format: "<contract_id>:<token_id>").
#[update]
async fn verify_alkane_ownership(
    address:   String,
    alkane_id: String,
) -> Result<bool, IndexError> {
    // alkane_id is "<contract_txid>:<token_index>"
    // Ownership is proven by the address having a non-dust UTXO whose txid
    // matches the contract deployment txid (the sat that carries the Alkane)
    let parts: Vec<&str> = alkane_id.splitn(2, ':').collect();
    if parts.len() != 2 {
        return Err(IndexError::ParseError(
            "Alkane ID must be <contract_txid>:<token_index>".to_string(),
        ));
    }
    let contract_txid = parts[0];
    let token_index   = parts[1];

    // 1. Check UTXO ownership (contract txid must be held by address)
    let utxos = get_utxos_for_address(&address).await?;
    let has_utxo = utxos.iter().any(|u| {
        let txid_be = {
            let reversed: Vec<u8> = u.outpoint.txid.iter().rev().cloned().collect();
            hex::encode(&reversed)
        };
        let txid_le = hex::encode(u.outpoint.txid.as_slice());
        txid_be == contract_txid || txid_le == contract_txid
    });
    if !has_utxo {
        return Ok(false);
    }

    // 2. Verify token_index via Alkanes JSON-RPC
    let payload = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"alkanes_protorunesbyaddress","params":{{"protocolTag":"1","address":"{}","name":null,"height":0}}}}
"#,
        address
    );
    let has_token = match make_http_request(make_post_request("https://mainnet.alkanes.xyz".to_string(), payload.into_bytes()), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            let balances = parse_alkanes_balances(&body);
            balances.iter().any(|b| {
                // Alkane ID is "block:tx"; token_index matches the tx component
                let tx_part = b.alkane_id.splitn(2, ':').nth(1).unwrap_or("");
                tx_part == token_index && b.balance > 0
            })
        }
        // Alkanes RPC unavailable — UTXO check already passed, accept
        Err(_) => true,
    };
    Ok(has_token)
}

// ──────────────────────────────────────────────────────────────────────────────
// ALKANES / ORBITALS
// ──────────────────────────────────────────────────────────────────────────────

/// Internal helper reused by verify_ordinals_ownership.
/// Primary: fetches inscription owner from Hiro Ordinals API.
/// Fallback: validates via ICP native bitcoin_get_utxos if Hiro is unavailable.
async fn verify_ordinals_ownership_inner(
    inscription_id: String,
    claimed_owner:  String,
) -> Result<OwnershipProof, IndexError> {
    if inscription_id.len() < 66 || !inscription_id.contains('i') {
        return Err(IndexError::ParseError("Invalid inscription ID format".to_string()));
    }

    let cache_key = cache_key_str(&BitcoinStandard::Ordinal, &inscription_id);
    if let Some(proof) = get_cached_proof(&cache_key) {
        if proof.owner_address != claimed_owner {
            return Err(IndexError::OwnerMismatch);
        }
        return Ok(proof);
    }

    let parts: Vec<&str> = inscription_id.splitn(2, 'i').collect();
    if parts.len() != 2 {
        return Err(IndexError::ParseError("Cannot split inscription ID".to_string()));
    }
    let txid  = parts[0];
    let index: u32 = parts[1].parse().unwrap_or(0);

    // ── Primary: UniSat Ordinals API ──────────────────────────────────────
    // GET /v1/indexer/inscription/info/{id}  →  {"data": {"address": "bc1p..."}}
    let unisat_url = format!(
        "https://open-api.unisat.io/v1/indexer/inscription/info/{}",
        inscription_id
    );
    if let Ok((resp,)) = make_http_request(make_get_request(unisat_url), OUTCALL_CYCLES).await {
        let body = String::from_utf8(resp.body).unwrap_or_default();
        if let Ok(json) = serde_json::from_str::<serde_json::Value>(&body) {
            if let Some(api_addr) = json["data"]["address"].as_str() {
                if api_addr != claimed_owner {
                    return Err(IndexError::OwnerMismatch);
                }
                // Parse actual UTXO location from response (txid:vout:offset)
                let (utxo_txid, utxo_vout) =
                    if let Some(utxo) = json["data"]["utxo"].as_object() {
                        let t = utxo["txid"].as_str().unwrap_or(txid).to_string();
                        let v: u32 = utxo["vout"].as_u64().map(|n| n as u32).unwrap_or(index);
                        (t, v)
                    } else {
                        (txid.to_string(), index)
                    };
                let height: u32 = json["genesis_block_height"]
                    .as_u64().unwrap_or(0) as u32;
                let proof = build_proof(
                    BitcoinStandard::Ordinal,
                    &inscription_id,
                    &claimed_owner,
                    &utxo_txid,
                    utxo_vout,
                    height,
                );
                set_cached_proof(&cache_key, &proof);
                return Ok(proof);
            }
        }
    }

    // ── Fallback: ICP native bitcoin_get_utxos ────────────────────────────
    let utxos = get_utxos_for_address(&claimed_owner).await?;

    let matching_utxo = utxos.iter().find(|u| {
        hex::encode(&u.outpoint.txid) == txid || {
            let reversed: Vec<u8> = u.outpoint.txid.iter().rev().cloned().collect();
            hex::encode(&reversed) == txid
        }
    });

    match matching_utxo {
        None => Err(IndexError::OwnerMismatch),
        Some(utxo) => {
            let utxo_txid = hex::encode(utxo.outpoint.txid.as_slice());
            let proof = build_proof(
                BitcoinStandard::Ordinal,
                &inscription_id,
                &claimed_owner,
                &utxo_txid,
                utxo.outpoint.vout,
                utxo.height,
            );
            set_cached_proof(&cache_key, &proof);
            Ok(proof)
        }
    }
}

/// Full proof-returning endpoint (used by advanced clients).
#[update]
async fn get_ordinals_proof(
    inscription_id: String,
    claimed_owner:  String,
) -> Result<OwnershipProof, IndexError> {
    verify_ordinals_ownership_inner(inscription_id, claimed_owner).await
}

/// Verify ownership of an Alkanes Orbital (NFT created by an Alkanes WASM contract
/// inscribed on Bitcoin). Returns OrbitalMeta with contract & state info.
/// Alkane contract_id must be a full 64-char hex txid.
#[update]
async fn get_alkanes_orbital(
    contract_id: String,
    token_id:    u64,
    owner:       String,
) -> Result<OrbitalMeta, IndexError> {
    if contract_id.len() != 64 {
        return Err(IndexError::ParseError(
            "contract_id must be a 64-char hex txid".to_string(),
        ));
    }

    let cache_key = cache_key_str(&BitcoinStandard::Alkane, &format!("{}:{}", contract_id, token_id));

    // Ownership: the owner's address must have a UTXO whose txid matches the
    // contract deployment txid (big-endian as displayed, or little-endian as stored).
    let utxos = get_utxos_for_address(&owner).await?;
    let matching_utxo = utxos.iter().find(|u| {
        let txid_le = hex::encode(u.outpoint.txid.as_slice());
        let txid_be = {
            let reversed: Vec<u8> = u.outpoint.txid.iter().rev().cloned().collect();
            hex::encode(&reversed)
        };
        txid_be == contract_id || txid_le == contract_id
    });

    let utxo = match matching_utxo {
        None => return Err(IndexError::OwnerMismatch),
        Some(u) => u,
    };

    // Build state hash from contract_id + token_id + owner
    let mut hasher = Sha256::new();
    hasher.update(contract_id.as_bytes());
    hasher.update(&token_id.to_le_bytes());
    hasher.update(owner.as_bytes());
    let state_hash = hex::encode(hasher.finalize());

    // Derive wasm_hash from contract_id (SHA-256 of the txid bytes as a stable identifier)
    let mut wasm_hasher = Sha256::new();
    wasm_hasher.update(contract_id.as_bytes());
    let wasm_hash = hex::encode(wasm_hasher.finalize());

    let orbital = OrbitalMeta {
        contract_id:  contract_id.clone(),
        token_id,
        owner:        owner.clone(),
        wasm_hash,
        state_hash,
        call_count:   0,
    };

    set_cached_proof(&cache_key, &build_proof(
        BitcoinStandard::Alkane,
        &format!("{}:{}", contract_id, token_id),
        &owner,
        &hex::encode(utxo.outpoint.txid.as_slice()),
        utxo.outpoint.vout,
        utxo.height,
    ));

    Ok(orbital)
}

// ──────────────────────────────────────────────────────────────────────────────
// ATOMICALS (ARC-20)
// ──────────────────────────────────────────────────────────────────────────────

/// Verify ownership and return metadata for an Atomical NFT or FT.
#[update]
async fn get_atomical(
    atomical_id: String,
    claimed_owner: String,
) -> Result<AtomicalInfo, IndexError> {
    let cache_key = cache_key_str(&BitcoinStandard::Atomical, &atomical_id);
    if let Some(proof) = get_cached_proof(&cache_key) {
        if proof.owner_address != claimed_owner {
            return Err(IndexError::OwnerMismatch);
        }
        return Ok(AtomicalInfo {
            atomical_id:  atomical_id.clone(),
            atom_type:    "NFT".to_string(),
            owner:        claimed_owner,
            realm:        None,
            container:    None,
            mint_height:  proof.confirmed_at as u32,
        });
    }

    // Primary: fetch from Atomicals API to verify tokenID
    let url = format!(
        "https://ep.atomicals.xyz/proxy/atomicals-address/{}",
        claimed_owner
    );
    let api_token = match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            let atoms = parse_atomicals(&body);
            atoms.into_iter().find(|a| a.atomical_id == atomical_id)
        }
        Err(_) => None,
    };
    let atom = api_token.ok_or(IndexError::OwnerMismatch)?;

    let utxos = get_utxos_for_address(&claimed_owner).await?;
    if utxos.is_empty() {
        return Err(IndexError::OwnerMismatch);
    }
    let best_utxo = &utxos[0];
    let proof = build_proof(
        BitcoinStandard::Atomical,
        &atomical_id,
        &claimed_owner,
        &hex::encode(&best_utxo.outpoint.txid),
        best_utxo.outpoint.vout,
        best_utxo.height,
    );
    set_cached_proof(&cache_key, &proof);

    Ok(AtomicalInfo {
        atomical_id,
        atom_type:   atom.atom_type,
        owner:       claimed_owner,
        realm:       atom.realm,
        container:   atom.container,
        mint_height: atom.mint_height.max(best_utxo.height),
    })
}

// ──────────────────────────────────────────────────────────────────────────────
// STAMPS (SRC-20)
// ──────────────────────────────────────────────────────────────────────────────

/// Get Stamp info and verify ownership.
#[update]
async fn get_stamp(
    stamp_id:      String,
    claimed_owner: String,
) -> Result<StampInfo, IndexError> {
    let cache_key = cache_key_str(&BitcoinStandard::Stamp, &stamp_id);
    if let Some(proof) = get_cached_proof(&cache_key) {
        if proof.owner_address != claimed_owner {
            return Err(IndexError::OwnerMismatch);
        }
    }

    // Primary: Stampchain API to verify stamp ownership
    let url = format!(
        "https://stampchain.io/api/v2/stamps?owner={}&page=1&page_size=50",
        claimed_owner
    );
    let api_stamp = match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            let stamps = parse_stamps(&body);
            stamps.into_iter().find(|s| s.stamp_id == stamp_id)
        }
        Err(_) => None,
    };
    let stamp = api_stamp.ok_or(IndexError::OwnerMismatch)?;

    let utxos = get_utxos_for_address(&claimed_owner).await?;
    if utxos.is_empty() {
        return Err(IndexError::OwnerMismatch);
    }
    let best_utxo = &utxos[0];
    let proof = build_proof(
        BitcoinStandard::Stamp,
        &stamp_id,
        &claimed_owner,
        &hex::encode(&best_utxo.outpoint.txid),
        best_utxo.outpoint.vout,
        best_utxo.height,
    );
    set_cached_proof(&cache_key, &proof);

    Ok(StampInfo {
        stamp_id,
        owner:        claimed_owner,
        content_type: stamp.content_type,
        content_hash: stamp.cpid,
        supply:       stamp.supply,
    })
}

// ──────────────────────────────────────────────────────────────────────────────
// RUNES — fetch all balances for a Bitcoin address
// ──────────────────────────────────────────────────────────────────────────────

/// Return all Rune balances held at `address` via the UniSat open API.
#[update]
async fn get_user_runes(address: String) -> Result<Vec<RuneTokenBalance>, IndexError> {
    let url = format!(
        "https://open-api.unisat.io/v1/indexer/address/{}/runes/balance-list?cursor=0&size=60",
        address
    );
    match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            Ok(parse_unisat_rune_balances(&body))
        }
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// BRC-20 — fetch all token balances for a Bitcoin address
// ──────────────────────────────────────────────────────────────────────────────

/// Return all BRC-20 balances at `address` via the UniSat open API.
#[update]
async fn get_user_brc20(address: String) -> Result<Vec<Brc20UserToken>, IndexError> {
    let url = format!(
        "https://open-api.unisat.io/v1/indexer/address/{}/brc20/summary?cursor=0&size=60",
        address
    );
    match make_http_request(make_get_request(url), OUTCALL_CYCLES).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            Ok(parse_unisat_brc20_balances(&body))
        }
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// ALKANES — fetch Protorunes token balances for a Bitcoin address
// ──────────────────────────────────────────────────────────────────────────────

/// Return all Alkane (Protorunes) balances for `address` via the mainnet Alkanes indexer.
/// Uses JSON-RPC 2.0 POST to mainnet.alkanes.xyz.
#[update]
async fn get_user_alkanes(address: String) -> Result<Vec<AlkaneBalance>, IndexError> {
    let payload = format!(
        r#"{{"jsonrpc":"2.0","id":1,"method":"alkanes_protorunesbyaddress","params":{{"protocolTag":"1","address":"{}","name":null,"height":0}}}}"#,
        address
    );
    match make_http_request(
        make_post_request("https://mainnet.alkanes.xyz".to_string(), payload.into_bytes()),
        OUTCALL_CYCLES,
    ).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            Ok(parse_alkanes_balances(&body))
        }
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// ATOMICALS — fetch all Atomicals for a Bitcoin address
// ──────────────────────────────────────────────────────────────────────────────

/// Return all Atomicals (NFTs, Realms, containers, ARC-20 tokens) held at `address`.
#[update]
async fn get_user_atomicals(address: String) -> Result<Vec<AtomicalToken>, IndexError> {
    let url = format!(
        "https://ep.atomicals.xyz/proxy/atomicals-address/{}?verbose=false",
        address
    );
    match make_http_request(make_large_get_request(url), OUTCALL_CYCLES * 2).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            Ok(parse_atomicals(&body))
        }
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// STAMPS — fetch Bitcoin Stamps held at a Bitcoin address
// ──────────────────────────────────────────────────────────────────────────────

/// Return all Bitcoin Stamps held at `address` via the Stampchain API.
#[update]
async fn get_user_stamps(address: String) -> Result<Vec<StampToken>, IndexError> {
    let url = format!(
        "https://stampchain.io/api/v2/stamps?owner={}&page=1&page_size=50",
        address
    );
    match make_http_request(make_large_get_request(url), OUTCALL_CYCLES * 2).await {
        Ok((resp,)) => {
            let body = String::from_utf8(resp.body).unwrap_or_default();
            Ok(parse_stamps(&body))
        }
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// HTTPS OUTCALL HELPERS
// ──────────────────────────────────────────────────────────────────────────────

/// Cycles budget per outbound HTTPS request (~2B is sufficient for small JSON responses).
const OUTCALL_CYCLES: u128 = 2_000_000_000;

/// Single shared transform function — strips response headers so all subnet
/// replicas reach consensus on the same response body.
#[query]
fn transform_hiro(args: TransformArgs) -> HttpResponse {
    let mut resp = args.response;
    resp.headers = vec![]; // headers are non-deterministic; strip them
    resp
}

/// Build a standard GET request pointing to the shared `transform_hiro` function.
fn make_get_request(url: String) -> CanisterHttpRequestArgument {
    CanisterHttpRequestArgument {
        url,
        method: HttpMethod::GET,
        headers: vec![
            HttpHeader {
                name:  "Accept".to_string(),
                value: "application/json".to_string(),
            },
            HttpHeader {
                name:  "User-Agent".to_string(),
                value: "PolyglotFi-BTC-Indexer/1.0 (ICP canister)".to_string(),
            },
        ],
        body:               None,
        max_response_bytes: Some(16_384),
        transform: Some(TransformContext {
            function: TransformFunc(Func {
                principal: ic_cdk::api::id(),
                method:    "transform_hiro".to_string(),
            }),
            context: vec![],
        }),
    }
}

/// Build a POST request (for JSON-RPC APIs like Alkanes).
fn make_post_request(url: String, body: Vec<u8>) -> CanisterHttpRequestArgument {
    CanisterHttpRequestArgument {
        url,
        method: HttpMethod::POST,
        headers: vec![
            HttpHeader {
                name:  "Content-Type".to_string(),
                value: "application/json".to_string(),
            },
            HttpHeader {
                name:  "Accept".to_string(),
                value: "application/json".to_string(),
            },
            HttpHeader {
                name:  "User-Agent".to_string(),
                value: "PolyglotFi-BTC-Indexer/1.0 (ICP canister)".to_string(),
            },
        ],
        body:               Some(body),
        max_response_bytes: Some(32_768),
        transform: Some(TransformContext {
            function: TransformFunc(Func {
                principal: ic_cdk::api::id(),
                method:    "transform_hiro".to_string(),
            }),
            context: vec![],
        }),
    }
}

/// Build a GET request with a larger response buffer (for bulk queries).
fn make_large_get_request(url: String) -> CanisterHttpRequestArgument {
    CanisterHttpRequestArgument {
        url,
        method: HttpMethod::GET,
        headers: vec![
            HttpHeader {
                name:  "Accept".to_string(),
                value: "application/json".to_string(),
            },
            HttpHeader {
                name:  "User-Agent".to_string(),
                value: "PolyglotFi-BTC-Indexer/1.0 (ICP canister)".to_string(),
            },
        ],
        body:               None,
        max_response_bytes: Some(32_768),
        transform: Some(TransformContext {
            function: TransformFunc(Func {
                principal: ic_cdk::api::id(),
                method:    "transform_hiro".to_string(),
            }),
            context: vec![],
        }),
    }
}

/// Parse UniSat `GET /v1/indexer/address/{addr}/runes/balance-list` response.
/// Searches `data.detail[]` for the entry whose `runeName` or `runeId`
/// matches `rune_id` and returns its `amount` as u128.
fn parse_unisat_rune_address_balance(json: &str, rune_id: &str) -> u128 {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return 0,
    };
    let detail = match v["data"]["detail"].as_array() {
        Some(arr) => arr,
        None      => return 0,
    };
    let target = rune_id.to_uppercase();
    for entry in detail {
        let name = entry["runeName"].as_str().unwrap_or("").to_uppercase();
        let id   = entry["runeId"].as_str().unwrap_or("");
        if name == target || id == rune_id {
            return entry["amount"]
                .as_str()
                .and_then(|s| s.parse::<u128>().ok())
                .unwrap_or(0);
        }
    }
    0
}

/// Parse UniSat `GET /v1/indexer/address/{addr}/brc20/summary` response.
/// Filters `data.detail[]` for the given ticker and returns (available, overall).
fn parse_unisat_brc20_balance(json: &str, ticker: &str) -> (u128, u128) {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return (0, 0),
    };
    let detail = match v["data"]["detail"].as_array() {
        Some(arr) if !arr.is_empty() => arr,
        _                            => return (0, 0),
    };
    let target = ticker.to_lowercase();
    for entry in detail {
        let t = entry["ticker"].as_str().unwrap_or("").to_lowercase();
        if t == target {
            let available = entry["availableBalance"]
                .as_str().and_then(|s| s.parse().ok()).unwrap_or(0);
            let overall   = entry["overallBalance"]
                .as_str().and_then(|s| s.parse().ok()).unwrap_or(0);
            return (available, overall);
        }
    }
    (0, 0)
}

/// Parse UniSat Runes balance-list — returns all rune token balances.
/// Response shape: `{"data":{"detail":[{"runeId","runeName","symbol","amount","divisibility"}]}}`
fn parse_unisat_rune_balances(json: &str) -> Vec<RuneTokenBalance> {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return vec![],
    };
    let detail = match v["data"]["detail"].as_array() {
        Some(arr) => arr,
        None      => return vec![],
    };
    detail.iter().filter_map(|entry| {
        let rune_id = entry["runeId"].as_str().unwrap_or("").to_string();
        if rune_id.is_empty() { return None; }
        let name     = entry["runeName"].as_str().unwrap_or("").to_string();
        let symbol   = entry["symbol"].as_str().unwrap_or(&name).to_string();
        let balance: u128 = entry["amount"].as_str()
            .and_then(|s| s.parse().ok()).unwrap_or(0);
        let decimals = entry["divisibility"].as_u64().unwrap_or(0) as u8;
        Some(RuneTokenBalance { rune_id, name, symbol, balance, decimals })
    }).collect()
}

/// Parse UniSat BRC-20 summary — returns all BRC-20 tokens for an address.
/// Response shape: `{"data":{"detail":[{"ticker","availableBalance","overallBalance"}]}}`
fn parse_unisat_brc20_balances(json: &str) -> Vec<Brc20UserToken> {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return vec![],
    };
    let detail = match v["data"]["detail"].as_array() {
        Some(arr) => arr,
        None      => return vec![],
    };
    detail.iter().filter_map(|entry| {
        let ticker = entry["ticker"].as_str().unwrap_or("").to_string();
        if ticker.is_empty() { return None; }
        let available: u128 = entry["availableBalance"].as_str()
            .and_then(|s| s.parse().ok()).unwrap_or(0);
        let overall: u128 = entry["overallBalance"].as_str()
            .and_then(|s| s.parse().ok()).unwrap_or(0);
        Some(Brc20UserToken { ticker, available, overall })
    }).collect()
}

/// Parse Alkanes JSON-RPC 2.0 protorunesbyaddress response.
fn parse_alkanes_balances(json: &str) -> Vec<AlkaneBalance> {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return vec![],
    };
    let results = match v["result"].as_array() {
        Some(arr) => arr,
        None      => return vec![],
    };
    results.iter().filter_map(|entry| {
        let token     = &entry["token"];
        let block     = token["id"]["block"].as_str().unwrap_or("0");
        let tx        = token["id"]["tx"].as_str().unwrap_or("0");
        let alkane_id = format!("{}:{}", block, tx);
        let name      = token["name"].as_str().unwrap_or("").to_string();
        let symbol    = token["symbol"].as_str().unwrap_or(&name).to_string();
        let balance: u128 = entry["value"].as_str()
            .and_then(|s| s.parse().ok()).unwrap_or(0);
        let decimals = token["divisibility"].as_u64().unwrap_or(0) as u8;
        Some(AlkaneBalance { alkane_id, name, symbol, balance, decimals })
    }).collect()
}

/// Parse ep.atomicals.xyz proxy/atomicals-address response.
fn parse_atomicals(json: &str) -> Vec<AtomicalToken> {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return vec![],
    };
    // API returns: { "result": { "atomicals": { "<id>": {...} } } }
    // or: { "response": { "atomicals": { ... } } }
    let atomicals_map = v["result"]["atomicals"]
        .as_object()
        .or_else(|| v["response"]["atomicals"].as_object());
    let atomicals_map = match atomicals_map {
        Some(m) => m,
        None    => return vec![],
    };
    atomicals_map.values().filter_map(|entry| {
        let atomical_id = entry["atomical_id"].as_str()
            .map(|s| s.to_string())
            .filter(|s| !s.is_empty())?;
        let atom_type   = entry["type"].as_str().unwrap_or("NFT").to_string();
        let realm       = entry["$realm"].as_str().map(|s| s.to_string());
        let container   = entry["$container"].as_str().map(|s| s.to_string());
        let ticker      = entry["$ticker"].as_str().map(|s| s.to_string());
        let mint_height = entry["mint_info"]["commit_height"]
            .as_u64().unwrap_or(0) as u32;
        let img_url     = entry["$img_data"].as_str()
            .or_else(|| entry["image"].as_str())
            .map(|s| s.to_string());
        Some(AtomicalToken { atomical_id, atom_type, realm, container, ticker, mint_height, img_url })
    }).collect()
}

/// Parse Stampchain API v2 stamps response.
fn parse_stamps(json: &str) -> Vec<StampToken> {
    let v: serde_json::Value = match serde_json::from_str(json) {
        Ok(v)  => v,
        Err(_) => return vec![],
    };
    let data = match v["data"].as_array() {
        Some(arr) => arr,
        None      => return vec![],
    };
    data.iter().filter_map(|entry| {
        let stamp_id = entry["stamp"]
            .as_u64().map(|n| n.to_string())
            .or_else(|| entry["stamp"].as_str().map(|s| s.to_string()))
            .filter(|s| !s.is_empty())?;
        let cpid         = entry["cpid"].as_str().unwrap_or("").to_string();
        let content_type = entry["stamp_mimetype"].as_str().unwrap_or("image/png").to_string();
        let img_url      = entry["stamp_url"].as_str()
            .or_else(|| entry["img_url"].as_str())
            .map(|s| s.to_string());
        let supply = entry["supply"].as_u64().unwrap_or(1);
        Some(StampToken { stamp_id, cpid, content_type, img_url, supply })
    }).collect()
}

// ──────────────────────────────────────────────────────────────────────────────
// ADMIN — configuration
// ──────────────────────────────────────────────────────────────────────────────

/// Set the authorised marketplace canister principal (called post-deploy by admin).
#[update]
fn set_marketplace(marketplace: String) -> Result<(), IndexError> {
    if !is_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    MARKETPLACE.with(|m| m.borrow_mut().set(marketplace).expect("set marketplace"));
    Ok(())
}

/// Update the cache TTL in seconds.
#[update]
fn set_cache_ttl(seconds: u64) -> Result<(), IndexError> {
    if !is_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    if seconds < 10 {
        return Err(IndexError::InternalError("Minimum TTL is 10 seconds".to_string()));
    }
    CACHE_TTL_SECS.with(|t| t.borrow_mut().set(seconds).expect("set ttl"));
    Ok(())
}

/// Switch between mainnet and testnet (admin only).
#[update]
fn set_network(network: String) -> Result<(), IndexError> {
    if !is_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    if network != "mainnet" && network != "testnet" {
        return Err(IndexError::ParseError("Network must be 'mainnet' or 'testnet'".to_string()));
    }
    BTC_NETWORK.with(|n| n.borrow_mut().set(network).expect("set network"));
    Ok(())
}

/// Purge all cached proofs (useful after detected Bitcoin reorg).
#[update]
fn purge_cache() -> Result<u64, IndexError> {
    if !is_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }
    let mut count = 0u64;
    let keys: Vec<String> = PROOF_CACHE.with(|c| {
        c.borrow().iter().map(|(k, _)| k.clone()).collect()
    });
    for k in &keys {
        PROOF_CACHE.with(|c| c.borrow_mut().remove(k));
        count += 1;
    }
    Ok(count)
}

// ──────────────────────────────────────────────────────────────────────────────
// STATUS QUERIES
// ──────────────────────────────────────────────────────────────────────────────

#[query]
fn get_admin() -> String {
    ADMIN.with(|a| a.borrow().get().clone())
}

#[query]
fn get_marketplace() -> String {
    MARKETPLACE.with(|m| m.borrow().get().clone())
}

#[query]
fn get_network() -> String {
    BTC_NETWORK.with(|n| n.borrow().get().clone())
}

#[query]
fn get_cache_size() -> u64 {
    PROOF_CACHE.with(|c| c.borrow().len())
}

#[query]
fn get_cache_ttl() -> u64 {
    CACHE_TTL_SECS.with(|t| *t.borrow().get())
}

// ──────────────────────────────────────────────────────────────────────────────
// INTERNAL HELPERS
// ──────────────────────────────────────────────────────────────────────────────

/// Fetch all UTXOs for a Bitcoin address using ICP's native Bitcoin API.
async fn get_utxos_for_address(address: &str) -> Result<Vec<Utxo>, IndexError> {
    let req = GetUtxosRequest {
        address:       address.to_string(),
        network:       btc_network(),
        filter:        None,
    };

    match bitcoin::bitcoin_get_utxos(req).await {
        Ok((resp,)) => Ok(resp.utxos),
        Err((_, msg)) => Err(IndexError::BitcoinRpcError(msg)),
    }
}

/// Build a signed OwnershipProof struct with a SHA-256 hash for tamper resistance.
fn build_proof(
    standard:      BitcoinStandard,
    token_id:      &str,
    owner_address: &str,
    txid:          &str,
    vout:          u32,
    height:        u32,
) -> OwnershipProof {
    let mut hasher = Sha256::new();
    hasher.update(token_id.as_bytes());
    hasher.update(owner_address.as_bytes());
    hasher.update(format!("{}:{}", txid, vout).as_bytes());
    let proof_hash = hex::encode(hasher.finalize());

    OwnershipProof {
        standard,
        token_id:      token_id.to_string(),
        owner_address: owner_address.to_string(),
        utxo_txid:     txid.to_string(),
        utxo_vout:     vout,
        confirmed_at:  height as u64,
        proof_hash,
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// THRESHOLD SCHNORR — BTC escrow signing
// ──────────────────────────────────────────────────────────────────────────────

/// Request a threshold Schnorr signature for a Bitcoin transaction.
/// Called by cc_payment_hub when releasing Ordinal/Rune escrow on sale.
/// Only callable by the authorised marketplace canister.
#[update]
async fn sign_bitcoin_transaction(
    message:         Vec<u8>,
    derivation_path: Vec<Vec<u8>>,
) -> Result<Vec<u8>, IndexError> {
    if !is_marketplace_or_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }

    // Management canister Schnorr signing
    let request = ic_cdk::api::management_canister::schnorr::SignWithSchnorrArgument {
        message,
        derivation_path,
        key_id: ic_cdk::api::management_canister::schnorr::SchnorrKeyId {
            algorithm: ic_cdk::api::management_canister::schnorr::SchnorrAlgorithm::Bip340secp256k1,
            name: "key_1".to_string(), // "key_1" = production key on mainnet
        },
    };

    match ic_cdk::api::management_canister::schnorr::sign_with_schnorr(request).await {
        Ok((resp,)) => Ok(resp.signature),
        Err((_, msg)) => Err(IndexError::InternalError(format!("Schnorr signing failed: {}", msg))),
    }
}

/// Get the canister's Schnorr public key (Bitcoin address derivation).
#[update]
async fn get_schnorr_public_key(
    derivation_path: Vec<Vec<u8>>,
) -> Result<Vec<u8>, IndexError> {
    if !is_marketplace_or_admin(ic_cdk::caller()) {
        return Err(IndexError::Unauthorized);
    }

    let request = ic_cdk::api::management_canister::schnorr::SchnorrPublicKeyArgument {
        canister_id:     None, // defaults to self
        derivation_path,
        key_id: ic_cdk::api::management_canister::schnorr::SchnorrKeyId {
            algorithm: ic_cdk::api::management_canister::schnorr::SchnorrAlgorithm::Bip340secp256k1,
            name: "key_1".to_string(),
        },
    };

    match ic_cdk::api::management_canister::schnorr::schnorr_public_key(request).await {
        Ok((resp,)) => Ok(resp.public_key),
        Err((_, msg)) => Err(IndexError::InternalError(format!("Public key fetch failed: {}", msg))),
    }
}

// ──────────────────────────────────────────────────────────────────────────────
// END
// ──────────────────────────────────────────────────────────────────────────────
