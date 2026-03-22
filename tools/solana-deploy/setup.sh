#!/usr/bin/env bash
# tools/solana-deploy/setup.sh
# ──────────────────────────────────────────────────────────────────────────────
# One-time environment setup:
#   - Installs Solana CLI (if absent)
#   - Installs Anchor CLI (if absent)
#   - Generates fresh program keypairs
#   - Patches declare_id!() in every lib.rs
#   - Patches Anchor.toml [programs.*] sections
# ──────────────────────────────────────────────────────────────────────────────
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PROGRAMS_DIR="$REPO_ROOT/programs"
ANCHOR_TOML="$REPO_ROOT/Anchor.toml"
SOLANA_VERSION="1.18.26"
ANCHOR_VERSION="0.30.1"

# ── Colours ───────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()  { echo -e "${GREEN}[setup]${NC} $*"; }
warn()  { echo -e "${YELLOW}[warn]${NC}  $*"; }
error() { echo -e "${RED}[error]${NC} $*" >&2; exit 1; }

# ── 1. Solana CLI ─────────────────────────────────────────────────────────────
if ! command -v solana &>/dev/null; then
    info "Installing Solana CLI v${SOLANA_VERSION}..."
    sh -c "$(curl -sSfL https://release.solana.com/v${SOLANA_VERSION}/install)"
    export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"
else
    INSTALLED_SOL=$(solana --version | awk '{print $2}')
    info "Solana CLI already installed: v${INSTALLED_SOL}"
fi

# ── 2. Anchor CLI ─────────────────────────────────────────────────────────────
if ! command -v anchor &>/dev/null; then
    info "Installing Anchor CLI v${ANCHOR_VERSION} via avm..."
    if ! command -v avm &>/dev/null; then
        cargo install --git https://github.com/coral-xyz/anchor avm --locked --force
    fi
    avm install "${ANCHOR_VERSION}"
    avm use "${ANCHOR_VERSION}"
else
    INSTALLED_ANC=$(anchor --version | awk '{print $2}')
    info "Anchor CLI already installed: v${INSTALLED_ANC}"
fi

# ── 3. Solana wallet ──────────────────────────────────────────────────────────
if [ ! -f "$HOME/.config/solana/id.json" ]; then
    info "Generating local Solana wallet keypair..."
    solana-keygen new --no-bip39-passphrase --outfile "$HOME/.config/solana/id.json"
fi

# ── 4. Program keypairs & declare_id! patching ───────────────────────────────
declare -A PROGRAMS=(
    ["nexus-solana-ico"]="nexus_solana_ico"
    ["nexus-solana-validator"]="nexus_solana_validator"
    ["nexus-solana-bridge"]="nexus_solana_bridge"
)

for DIR_NAME in "${!PROGRAMS[@]}"; do
    LIB_NAME="${PROGRAMS[$DIR_NAME]}"
    PROGRAM_DIR="$PROGRAMS_DIR/$DIR_NAME"
    KEYPAIR_DIR="$PROGRAM_DIR/target/deploy"
    KEYPAIR_FILE="$KEYPAIR_DIR/${LIB_NAME}-keypair.json"
    LIB_RS="$PROGRAM_DIR/src/lib.rs"

    mkdir -p "$KEYPAIR_DIR"

    if [ -f "$KEYPAIR_FILE" ]; then
        warn "Keypair already exists for $DIR_NAME, reusing: $KEYPAIR_FILE"
    else
        info "Generating keypair for program: $DIR_NAME"
        solana-keygen new --no-bip39-passphrase --outfile "$KEYPAIR_FILE" >/dev/null
    fi

    PROGRAM_ID=$(solana-keygen pubkey "$KEYPAIR_FILE")
    info "  $DIR_NAME => $PROGRAM_ID"

    # Patch declare_id! in lib.rs
    if [ -f "$LIB_RS" ]; then
        # Replace any existing declare_id!("...") line
        sed -i "s|declare_id!(\"[^\"]*\")|declare_id!(\"${PROGRAM_ID}\")|g" "$LIB_RS"
        info "  Patched declare_id! in $LIB_RS"
    fi

    # Patch Anchor.toml for all clusters
    for CLUSTER in localnet devnet mainnet; do
        sed -i "/^\[programs\.${CLUSTER}\]/,/^\[/{
            s|^${LIB_NAME}.*=.*|${LIB_NAME} = \"${PROGRAM_ID}\"|
        }" "$ANCHOR_TOML"
    done
done

info "Setup complete. Run tools/solana-deploy/deploy-localnet.sh to test locally."
