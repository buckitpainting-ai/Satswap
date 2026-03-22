#!/usr/bin/env bash
# =============================================================================
# Upload Gen2 CanisterCreature images to the ICP frontend asset canister
# Run this BEFORE batch_mint_gen2.sh so image URLs resolve correctly.
#
# Usage:
#   bash upload_gen2_assets.sh
#   bash upload_gen2_assets.sh --network local
# =============================================================================
set -euo pipefail

NETWORK="ic"
for arg in "$@"; do
  case $arg in --network=*) NETWORK="${arg#*=}" ;; esac
done

IMAGES_DIR="/Polyglot.fi/authentic-ordinal-collection/generated-variations"
DEST_PREFIX="authentic-ordinal-collection/generated-variations"
ASSET_CANISTER="poly_frontend_canister"

GEN2_START=501
GEN2_END=1494

echo "=== Uploading Gen2 images to asset canister ==="
echo "Network  : $NETWORK"
echo "Canister : $ASSET_CANISTER"
echo "Range    : ordinal-$(printf '%04d' $GEN2_START).png → ordinal-$(printf '%04d' $GEN2_END).png"
echo ""

success=0
errors=0

for file_num in $(seq "$GEN2_START" "$GEN2_END"); do
  padded=$(printf "%04d" "$file_num")
  src="${IMAGES_DIR}/ordinal-${padded}.jpg"

  if [[ ! -f "$src" ]]; then
    echo "[WARN] Missing: $src — skipping"
    (( errors++ )) || true
    continue
  fi

  # dfx asset store uploads a single file
  result=$(dfx canister call "$ASSET_CANISTER" store \
    "(record { key="/${DEST_PREFIX}/ordinal-${padded}.jpg"; content_type="image/jpeg"; content_encoding="identity"; content=blob "$(base64 -w0 "$src")"; sha256=null })" \
    --network "$NETWORK" 2>&1) || true

  if echo "$result" | grep -qv "error\|Error"; then
    (( success++ )) || true
  else
    echo "[ERROR] ordinal-${padded}.jpg: $result"
    (( errors++ )) || true
  fi

  if (( file_num % 100 == 0 )); then
    echo "Uploaded $success / $((file_num - GEN2_START + 1)) so far..."
  fi
done

echo ""
echo "=== Upload Complete ==="
echo "✅ Uploaded : $success"
echo "❌ Errors   : $errors"
echo ""
CANISTER_ID=$(dfx canister id "$ASSET_CANISTER" --network "$NETWORK" 2>/dev/null || echo "<canister-id>")
echo "Images served at:"
echo "  https://${CANISTER_ID}.raw.icp0.io/${DEST_PREFIX}/ordinal-0501.png"
echo "  …"
echo "  https://${CANISTER_ID}.raw.icp0.io/${DEST_PREFIX}/ordinal-1494.png"
