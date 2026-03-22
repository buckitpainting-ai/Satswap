#!/usr/bin/env python3
"""
Mint Genesis Bull NFT using `dfx canister call`.
Steps: upload bull2.jpg → mint ICRC-7 NFT → verify ownership.
"""
import hashlib, os, subprocess, sys, tempfile

IDENTITY       = "builder_v2"
NETWORK        = "ic"
ASSET_CANISTER = "5iuf4-2yaaa-aaaan-q46pa-cai"
COLL_CANISTER  = "ytozn-4iaaa-aaaan-q46qa-cai"
RECIPIENT      = "tkswl-padja-vssmr-k2clq-taga7-e7pdu-lsxbp-st2e7-e3q6w-f6czm-oqe"
ASSET_KEY      = "genesis/tavern-bull-001.jpg"
BULL_PATH      = "/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots/bull2.jpg"
IMAGE_URL      = f"https://{ASSET_CANISTER}.raw.icp0.io/{ASSET_KEY}"

# ── Helpers ────────────────────────────────────────────────────────────────────

def dfx_call(canister, method, args="()", query=False):
    """Write args to a temp file and invoke dfx canister call --argument-file.
    No capture_output so dfx can prompt for the identity passphrase interactively.
    """
    with tempfile.NamedTemporaryFile(mode='w', suffix='.candid', delete=False, encoding='utf-8') as f:
        f.write(args)
        tmp = f.name
    try:
        cmd = [
            'dfx', 'canister', '--network', NETWORK,
            'call', canister, method,
            '--argument-file', tmp,
            '--identity', IDENTITY,
        ]
        if query:
            cmd.append('--query')
        result = subprocess.run(cmd, cwd="/Polyglot.fi")
        if result.returncode != 0:
            raise RuntimeError(f"dfx {method} returned exit code {result.returncode}")
    finally:
        os.unlink(tmp)

def to_blob(data: bytes) -> str:
    """Encode raw bytes as a Candid blob literal."""
    return 'blob "' + ''.join(f'\\{b:02x}' for b in data) + '"'

# ── Main ───────────────────────────────────────────────────────────────────────

def main():
    # Read image
    with open(BULL_PATH, 'rb') as f:
        image = f.read()
    sha256     = hashlib.sha256(image).digest()
    total_size = len(image)
    chunk_size = 1_990_000          # must be >= total_size (single-chunk upload)

    print(f"Image   : {BULL_PATH}")
    print(f"Size    : {total_size:,} bytes")
    print(f"SHA-256 : {sha256.hex()}")

    # ── [0/3] Pre-flight ─────────────────────────────────────────────────────
    print("\n[0/3] Pre-flight: current total supply...")
    dfx_call(COLL_CANISTER, "icrc7_total_supply", "()", query=True)

    # ── [1/3] Upload image ───────────────────────────────────────────────────
    print("\n[1/3] Uploading bull2.jpg to cc_asset_canister...")

    sha_blob = to_blob(sha256)
    img_blob = to_blob(image)

    print("  initUpload ...")
    dfx_call(ASSET_CANISTER, "initUpload",
             f'("{ASSET_KEY}", "image/jpeg", {total_size} : nat, {chunk_size} : nat, {sha_blob})')

    print(f"  uploadChunk 1 ({total_size:,} bytes) ...")
    dfx_call(ASSET_CANISTER, "uploadChunk",
             f'("{ASSET_KEY}", 1 : nat, {img_blob})')

    print("  finalizeUpload ...")
    dfx_call(ASSET_CANISTER, "finalizeUpload", f'("{ASSET_KEY}")')
    print(f"  Public URL: {IMAGE_URL}")

    # ── [2/3] Mint ────────────────────────────────────────────────────────────
    print("\n[2/3] Minting NFT...")

    description = (
        "The original Crypto Tavern Bull - the guardian mascot of Canister Creations. "
        "Minted at the platform's genesis on the Internet Computer, this 1-of-1 commemorates "
        "the first drop on a native multi-chain NFT marketplace. "
        "No intermediaries. No off-chain risk. Just raw, unstoppable art - "
        "living forever in a canister."
    )

    attrs = [
        ("Edition",     "Genesis"),
        ("Series",      "Crypto Tavern Originals"),
        ("Type",        "1/1 - One of One"),
        ("Rarity",      "Mythic"),
        ("Animal",      "Bull"),
        ("Mood",        "Charging"),
        ("Chain",       "Internet Computer"),
        ("Standard",    "ICRC-7 + ICRC-37"),
        ("Platform",    "Canister Creations"),
        ("Mint Date",   "2026-03-07"),
        ("Artist",      "Canister Creations Collective"),
        ("Utility",     "Platform Mascot Governance Symbol"),
        ("Background",  "Crypto Tavern"),
        ("Power Level", "Over 9000"),
    ]

    attrs_candid = "vec {\n" + "".join(
        f'      record {{ "{trait}"; variant {{ Text = "{val}" }} }};\n'
        for trait, val in attrs
    ) + "    }"

    mint_args = f"""(record {{
  to = record {{
    owner = principal "{RECIPIENT}";
    subaccount = null
  }};
  token_id = null;
  memo = null;
  metadata = record {{
    name = "Tavern Bull - Genesis #001";
    description = "{description}";
    image = "{IMAGE_URL}";
    attributes = {attrs_candid};
    dynamicUrl = null
  }}
}})"""

    print("  (output above — token ID shown in dfx response)")
    dfx_call(COLL_CANISTER, "mint", mint_args)

    # ── [3/3] Verify current total supply ────────────────────────────────────
    print("\n[3/3] Verifying collection total supply...")
    dfx_call(COLL_CANISTER, "icrc7_total_supply", "()", query=True)

    print(f"\nGenesis Bull NFT minted!")
    print(f"  Owner    : {RECIPIENT}")
    print(f"  Image    : {IMAGE_URL}")

if __name__ == "__main__":
    main()
