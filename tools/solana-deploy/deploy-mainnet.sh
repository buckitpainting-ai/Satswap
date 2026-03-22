#!/usr/bin/env bash
# tools/solana-deploy/deploy-mainnet.sh
# ──────────────────────────────────────────────────────────────────────────────
# Production deployment to Solana mainnet-beta.
# Requires a funded wallet at ~/.config/solana/id.json
# The upgrade authority keypair must also be available.
# ──────────────────────────────────────────────────────────────────────────────
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROGRAMS_DIR="$REPO_ROOT/programs"
RPC_URL="${SOLANA_RPC_URL:-https://api.mainnet-beta.solana.com}"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()  { echo -e "${GREEN}[mainnet]${NC} $*"; }
warn()  { echo -e "${YELLOW}[warn]${NC}   $*"; }
error() { echo -e "${RED}[error]${NC}  $*" >&2; exit 1; }

# ── Preflight checks ──────────────────────────────────────────────────────────
[ -f "$HOME/.config/solana/id.json" ] || error "No wallet at ~/.config/solana/id.json"

PAYER=$(solana address)
BALANCE=$(solana balance "$PAYER" --url "$RPC_URL" | awk '{print $1}')
info "Deploying from wallet: $PAYER (balance: ${BALANCE} SOL)"

# Minimum balance: ~10 SOL covers deploy rent + fees for three programs
if (( $(echo "$BALANCE < 10" | bc -l) )); then
    error "Insufficient SOL balance ($BALANCE SOL). Need at least 10 SOL for deployment."
fi

# ── Confirm ───────────────────────────────────────────────────────────────────
echo ""
warn "You are about to deploy to MAINNET. This costs real SOL."
read -r -p "Type 'yes' to continue: " CONFIRM
[ "$CONFIRM" = "yes" ] || { info "Aborted."; exit 0; }

# ── Build ─────────────────────────────────────────────────────────────────────
info "Building all programs (anchor build --verifiable)..."
cd "$REPO_ROOT"
# --verifiable ensures the build is reproducible and can be verified on-chain
anchor build --verifiable

# ── Deploy bridge (most critical — deploy first) ──────────────────────────────
BRIDGE_KEYPAIR="$PROGRAMS_DIR/nexus-solana-bridge/target/deploy/nexus_solana_bridge-keypair.json"
BRIDGE_SO="$PROGRAMS_DIR/nexus-solana-bridge/target/deploy/nexus_solana_bridge.so"
BRIDGE_ID=$(solana-keygen pubkey "$BRIDGE_KEYPAIR")

info "Deploying nexus-solana-bridge ($BRIDGE_ID)..."
solana program deploy "$BRIDGE_SO" \
    --program-id "$BRIDGE_KEYPAIR" \
    --url "$RPC_URL" \
    --commitment finalized

# ── Deploy ICO ────────────────────────────────────────────────────────────────
ICO_KEYPAIR="$PROGRAMS_DIR/nexus-solana-ico/target/deploy/nexus_solana_ico-keypair.json"
ICO_SO="$PROGRAMS_DIR/nexus-solana-ico/target/deploy/nexus_solana_ico.so"
ICO_ID=$(solana-keygen pubkey "$ICO_KEYPAIR")

info "Deploying nexus-solana-ico ($ICO_ID)..."
solana program deploy "$ICO_SO" \
    --program-id "$ICO_KEYPAIR" \
    --url "$RPC_URL" \
    --commitment finalized

# ── Deploy validator network ──────────────────────────────────────────────────
VAL_KEYPAIR="$PROGRAMS_DIR/nexus-solana-validator/target/deploy/nexus_solana_validator-keypair.json"
VAL_SO="$PROGRAMS_DIR/nexus-solana-validator/target/deploy/nexus_solana_validator.so"
VAL_ID=$(solana-keygen pubkey "$VAL_KEYPAIR")

info "Deploying nexus-solana-validator ($VAL_ID)..."
solana program deploy "$VAL_SO" \
    --program-id "$VAL_KEYPAIR" \
    --url "$RPC_URL" \
    --commitment finalized

# ── Update Anchor.toml with real mainnet IDs ──────────────────────────────────
info "Updating Anchor.toml [programs.mainnet]..."
ANCHOR_TOML="$REPO_ROOT/Anchor.toml"
for LIB_NAME in nexus_solana_bridge nexus_solana_ico nexus_solana_validator; do
    KEYPAIR="$PROGRAMS_DIR/$(echo "$LIB_NAME" | tr '_' '-')/target/deploy/${LIB_NAME}-keypair.json"
    PID=$(solana-keygen pubkey "$KEYPAIR")
    sed -i "/^\[programs\.mainnet\]/,/^\[/{
        s|^${LIB_NAME}.*=.*|${LIB_NAME} = \"${PID}\"|
    }" "$ANCHOR_TOML"
done

# ── Initialize bridge vault on mainnet ────────────────────────────────────────
info "Initializing bridge vault on mainnet..."
ICP_CHAINKEY_CANISTER="qmm3m-jiaaa-aaaan-q4h4a-cai"

if command -v ts-node &>/dev/null && [ -f "$REPO_ROOT/tests/initialize-bridge.ts" ]; then
    cd "$REPO_ROOT"
    ANCHOR_PROVIDER_URL="$RPC_URL" ts-node tests/initialize-bridge.ts \
        --bridge-program "$BRIDGE_ID" \
        --icp-canister "$ICP_CHAINKEY_CANISTER" \
        --cluster mainnet
else
    warn "ts-node or initialize-bridge.ts not found — initialize the vault manually."
fi

echo ""
info "Mainnet deployment complete!"
info "nexus-solana-bridge:    $BRIDGE_ID"
info "nexus-solana-ico:       $ICO_ID"
info "nexus-solana-validator: $VAL_ID"
info "Explorer: https://solscan.io/account/$BRIDGE_ID"
