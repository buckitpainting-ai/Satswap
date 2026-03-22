#!/usr/bin/env bash
# tools/solana-deploy/deploy-localnet.sh
# ──────────────────────────────────────────────────────────────────────────────
# Builds all three Anchor programs, starts solana-test-validator,
# deploys the programs, and seeds the bridge vault with a test deposit.
# ──────────────────────────────────────────────────────────────────────────────
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROGRAMS_DIR="$REPO_ROOT/programs"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
info() { echo -e "${GREEN}[localnet]${NC} $*"; }
warn() { echo -e "${YELLOW}[warn]${NC}    $*"; }

# ── 1. Build ──────────────────────────────────────────────────────────────────
info "Building all programs (anchor build)..."
cd "$REPO_ROOT"
anchor build

# ── 2. Start validator ────────────────────────────────────────────────────────
if pgrep -x "solana-test-val" >/dev/null 2>&1 || pgrep -f "solana-test-validator" >/dev/null 2>&1; then
    warn "solana-test-validator already running — skipping start."
else
    info "Starting solana-test-validator in background..."
    solana-test-validator \
        --reset \
        --quiet \
        --bpf-program TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA tests/fixtures/spl_token_program.so \
        &
    VALIDATOR_PID=$!
    echo "$VALIDATOR_PID" > /tmp/polyglot-validator.pid
    info "Validator PID: $VALIDATOR_PID — waiting for genesis block..."
    sleep 6
fi

solana config set --url http://127.0.0.1:8899

# ── 3. Airdrop SOL to payer ───────────────────────────────────────────────────
PAYER=$(solana address)
info "Airdropping 10 SOL to payer $PAYER..."
solana airdrop 10 "$PAYER" || warn "Airdrop throttled — wallet may already have SOL"

# ── 4. Deploy programs ────────────────────────────────────────────────────────
info "Deploying nexus-solana-bridge..."
BRIDGE_KEYPAIR="$PROGRAMS_DIR/nexus-solana-bridge/target/deploy/nexus_solana_bridge-keypair.json"
solana program deploy \
    "$PROGRAMS_DIR/nexus-solana-bridge/target/deploy/nexus_solana_bridge.so" \
    --program-id "$BRIDGE_KEYPAIR" \
    --url http://127.0.0.1:8899

info "Deploying nexus-solana-ico..."
ICO_KEYPAIR="$PROGRAMS_DIR/nexus-solana-ico/target/deploy/nexus_solana_ico-keypair.json"
solana program deploy \
    "$PROGRAMS_DIR/nexus-solana-ico/target/deploy/nexus_solana_ico.so" \
    --program-id "$ICO_KEYPAIR" \
    --url http://127.0.0.1:8899

info "Deploying nexus-solana-validator..."
VAL_KEYPAIR="$PROGRAMS_DIR/nexus-solana-validator/target/deploy/nexus_solana_validator-keypair.json"
solana program deploy \
    "$PROGRAMS_DIR/nexus-solana-validator/target/deploy/nexus_solana_validator.so" \
    --program-id "$VAL_KEYPAIR" \
    --url http://127.0.0.1:8899

# ── 5. Initialize bridge vault ────────────────────────────────────────────────
info "Initializing bridge vault state account..."
BRIDGE_ID=$(solana-keygen pubkey "$BRIDGE_KEYPAIR")

# The ICP nexus_chainkey_manager canister ID on mainnet — used as authorized
# bridge controller identifier stored in BridgeState on-chain.
ICP_CHAINKEY_CANISTER="qmm3m-jiaaa-aaaan-q4h4a-cai"

# Use anchor CLI to call initialize_bridge (requires ts-node or a simple script)
if command -v ts-node &>/dev/null && [ -f "$REPO_ROOT/tests/initialize-bridge.ts" ]; then
    info "Running bridge initialization script..."
    cd "$REPO_ROOT"
    ts-node tests/initialize-bridge.ts \
        --bridge-program "$BRIDGE_ID" \
        --icp-canister "$ICP_CHAINKEY_CANISTER"
else
    warn "ts-node not found or initialize-bridge.ts missing — skipping vault init."
    warn "Run manually:  anchor run initialize-bridge"
fi

# ── 6. Smoke test — deposit SOL ───────────────────────────────────────────────
info "Smoke test: depositing 0.01 SOL into bridge vault..."
if command -v ts-node &>/dev/null && [ -f "$REPO_ROOT/tests/smoke-deposit.ts" ]; then
    cd "$REPO_ROOT"
    ts-node tests/smoke-deposit.ts \
        --bridge-program "$BRIDGE_ID" \
        --amount 10000000 \
        --icp-principal "2vxsx-fae"
else
    warn "Skipping smoke test — ts-node or smoke-deposit.ts not found."
    warn "Run manually:  anchor test"
fi

info "Localnet deployment complete."
info "Bridge program ID: $BRIDGE_ID"
info "To stop validator: kill \$(cat /tmp/polyglot-validator.pid)"
