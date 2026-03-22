#!/usr/bin/env bash
# =============================================================================
# Batch Mint Gen2 CanisterCreatures (994 NFTs)
# Mints directly to the target wallet — no separate transfer needed.
#
# Prerequisites:
#   - dfx installed and authenticated (dfx identity whoami)
#   - Canister vzfue-giaaa-aaaao-a4oya-cai deployed with Gen2 functions
#   - Gen2 metadata JSON files present in:
#       /Polyglot.fi/authentic-ordinal-collection/metadata/ordinal-0501.json
#       ...through ordinal-1494.json
#   - Gen2 PNG images uploaded to asset canister (see upload_gen2_assets.sh)
#
# Usage:
#   bash batch_mint_gen2.sh
#   bash batch_mint_gen2.sh --dry-run    # print calls without executing
#   bash batch_mint_gen2.sh --start 650  # resume from file number 650
# =============================================================================
set -euo pipefail

# ─── Config ──────────────────────────────────────────────────────────────────
POLYART_CANISTER="vzfue-giaaa-aaaao-a4oya-cai"
TARGET_OWNER="lonq6-32j6z-tyojc-75pvg-tnpzi-oznur-aoohp-72mt3-k2bxz-oqsy6-bae"
NETWORK="ic"   # use "local" for testing against dfx start

METADATA_DIR="/Polyglot.fi/authentic-ordinal-collection/metadata"
# Base URL where Gen2 images are served after asset upload
ASSET_BASE_URL="https://$(dfx canister id poly_frontend_canister --network ${NETWORK} 2>/dev/null || echo 'ASSET_CANISTER_ID').raw.icp0.io/authentic-ordinal-collection/generated-variations"

GEN2_START=501
GEN2_END=1494

LOG_FILE="/tmp/gen2_mint_log.txt"
ERROR_FILE="/tmp/gen2_mint_errors.txt"
TOKEN_ID_LOG="/tmp/gen2_token_ids.txt"

DRY_RUN=false
RESUME_FROM=${GEN2_START}

# ─── Argument parsing ─────────────────────────────────────────────────────────
for arg in "$@"; do
  case $arg in
    --dry-run)   DRY_RUN=true ;;
    --start=*)   RESUME_FROM="${arg#*=}" ;;
    --network=*) NETWORK="${arg#*=}" ;;
  esac
done

# ─── Helpers ─────────────────────────────────────────────────────────────────
log()   { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG_FILE"; }
err()   { echo "[ERROR] $*" | tee -a "$ERROR_FILE" >&2; }

map_rarity() {
  # Maps JSON rarity string → Motoko variant text for dfx
  case "$1" in
    Common)    echo "variant { Common }" ;;
    Rare)      echo "variant { Rare }" ;;
    Epic)      echo "variant { Epic }" ;;
    Legendary) echo "variant { Legendary }" ;;
    *)         echo "variant { Common }" ;;
  esac
}

map_creature() {
  case "$1" in
    Bull) echo "variant { Bull }" ;;
    Bear) echo "variant { Bear }" ;;
    *)    echo "variant { Bull }" ;;
  esac
}

# json field extractor (no jq dependency)
json_field() {
  # $1 = JSON string, $2 = field name
  echo "$1" | python3 -c "
import sys, json
data = json.load(sys.stdin)
# Walk attributes array for trait_type match
for attr in data.get('attributes', []):
    if attr['trait_type'] == sys.argv[1]:
        print(attr['value'])
        sys.exit(0)
# Fallback: top-level field
print(data.get(sys.argv[1], ''))
" "$2" 2>/dev/null || echo ""
}

# ─── Pre-flight checks ────────────────────────────────────────────────────────
log "=== Gen2 CanisterCreatures Batch Mint ==="
log "Target wallet : $TARGET_OWNER"
log "Canister      : $POLYART_CANISTER"
log "Network       : $NETWORK"
log "Range         : $RESUME_FROM – $GEN2_END"
log "Dry run       : $DRY_RUN"
log ""

if ! command -v dfx &>/dev/null; then
  err "dfx not found. Install from https://internetcomputer.org/docs/current/developer-docs/setup/install/"
  exit 1
fi

if ! command -v python3 &>/dev/null; then
  err "python3 required for JSON parsing"
  exit 1
fi

mkdir -p "$(dirname "$LOG_FILE")"
> "$ERROR_FILE"

# ─── Mint loop ────────────────────────────────────────────────────────────────
success_count=0
error_count=0

for file_num in $(seq "$RESUME_FROM" "$GEN2_END"); do
  padded=$(printf "%04d" "$file_num")
  meta_file="${METADATA_DIR}/ordinal-${padded}.json"

  if [[ ! -f "$meta_file" ]]; then
    err "Metadata not found: $meta_file — skipping"
    (( error_count++ )) || true
    continue
  fi

  meta_json=$(cat "$meta_file")

  # Parse traits from metadata
  creature_raw=$(json_field <(echo "$meta_json") "Creature")
  rarity_raw=$(json_field <(echo "$meta_json") "Rarity")
  aura=$(json_field <(echo "$meta_json") "Aura")
  eyes=$(json_field <(echo "$meta_json") "Eyes")
  accessory=$(json_field <(echo "$meta_json") "Accessory")
  market_mood=$(json_field <(echo "$meta_json") "Market Mood")
  chain_affinity=$(json_field <(echo "$meta_json") "Chain Affinity")
  special_ability=$(json_field <(echo "$meta_json") "Special Ability")
  chaos_level=$(json_field <(echo "$meta_json") "Chaos Level")
  psychedelic_level=$(json_field <(echo "$meta_json") "Psychedelic Level")
  power_level=$(json_field <(echo "$meta_json") "Power Level")

  creature_arg=$(map_creature "$creature_raw")
  rarity_arg=$(map_rarity "$rarity_raw")
  image_url="${ASSET_BASE_URL}/ordinal-${padded}.jpg"

  # Escape the metadata JSON string for Candid
  metadata_escaped=$(echo "$meta_json" | python3 -c "
import sys, json
raw = sys.stdin.read()
# Compact + escape for Candid text arg
compact = json.dumps(json.loads(raw), separators=(',',':'))
print(compact.replace('\\\\', '\\\\\\\\').replace('\"', '\\\\\"'))
")

  dfx_args="(
    principal \"${TARGET_OWNER}\",
    ${creature_arg},
    ${rarity_arg},
    \"${metadata_escaped}\",
    \"${image_url}\",
    \"${aura:-None}\",
    \"${eyes:-Normal}\",
    \"${accessory:-Crown}\",
    \"${market_mood:-HODL}\",
    \"${chain_affinity:-ICP}\",
    \"${special_ability:-Staking}\",
    \"${chaos_level:-Low}\",
    ${psychedelic_level:-1} : nat,
    ${power_level:-10} : nat
  )"

  if [[ "$DRY_RUN" == "true" ]]; then
    log "[DRY RUN] #${padded}: ${creature_raw} ${rarity_raw} → ${TARGET_OWNER}"
    continue
  fi

  result=$(dfx canister call "$POLYART_CANISTER" mintGen2Creature "$dfx_args" \
    --network "$NETWORK" 2>&1) || true

  if echo "$result" | grep -q "#ok"; then
    token_id=$(echo "$result" | grep -oP '(?<=#ok\()[0-9]+' | head -1)
    echo "file:${padded} token:${token_id}" >> "$TOKEN_ID_LOG"
    (( success_count++ )) || true
    if (( file_num % 50 == 0 )); then
      log "Progress: $success_count minted, $error_count errors (current: #${padded})"
    fi
  else
    err "Mint failed for ordinal-${padded}: $result"
    (( error_count++ )) || true
  fi

  # Small delay to avoid rate limits
  sleep 0.2

done

log ""
log "=== Mint Complete ==="
log "✅ Minted      : $success_count"
log "❌ Errors      : $error_count"
log "📋 Token IDs   : $TOKEN_ID_LOG"
log "🔍 Error log   : $ERROR_FILE"
log ""
log "Verify with:"
log "  dfx canister call $POLYART_CANISTER getGen2CollectionInfo --network $NETWORK"
log "  dfx canister call $POLYART_CANISTER getGen2CreaturesByOwner '(principal \"$TARGET_OWNER\")' --network $NETWORK"
