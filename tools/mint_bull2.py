#!/usr/bin/env python3
"""
Mint a new Tavern Bull NFT (token #1) with a clean asset upload.
Uses a fresh asset key to avoid the broken genesis/tavern-bull-001 session.
"""
import hashlib, os, subprocess, sys, tempfile

IDENTITY       = "builder_v2"
NETWORK        = "ic"
ASSET_CANISTER = "5iuf4-2yaaa-aaaan-q46pa-cai"
COLL_CANISTER  = "ytozn-4iaaa-aaaan-q46qa-cai"
RECIPIENT      = "tkswl-padja-vssmr-k2clq-taga7-e7pdu-lsxbp-st2e7-e3q6w-f6czm-oqe"
ASSET_KEY      = "genesis/tavern-bull-002.jpg"   # fresh key — no conflict
BULL_PATH      = "/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots/bull2.jpg"
IMAGE_URL      = f"https://{ASSET_CANISTER}.raw.icp0.io/{ASSET_KEY}"


def dfx_call(canister, method, args="()", query=False):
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
    return 'blob "' + ''.join(f'\\{b:02x}' for b in data) + '"'


def main():
    with open(BULL_PATH, 'rb') as f:
        image = f.read()

    sha256     = hashlib.sha256(image).digest()
    total_size = len(image)

    print(f"Image   : {BULL_PATH}")
    print(f"Size    : {total_size:,} bytes")
    print(f"SHA-256 : {sha256.hex()}")
    print(f"Key     : {ASSET_KEY}")
    print()

    sha_blob = to_blob(sha256)
    img_blob = to_blob(image)

    # ── [1/3] Upload image ───────────────────────────────────────────────────
    print("[1/3] Uploading to cc_asset_canister ...")

    print("  initUpload ...")
    dfx_call(ASSET_CANISTER, "initUpload",
             f'("{ASSET_KEY}", "image/jpeg", {total_size} : nat, 1 : nat, {sha_blob})')

    print(f"  uploadChunk 0 ({total_size:,} bytes) ...")
    dfx_call(ASSET_CANISTER, "uploadChunk",
             f'("{ASSET_KEY}", 0 : nat, {img_blob})')

    print("  finalizeUpload ...")
    dfx_call(ASSET_CANISTER, "finalizeUpload", f'("{ASSET_KEY}")')
    print(f"  URL: {IMAGE_URL}")

    # ── [2/3] Mint ───────────────────────────────────────────────────────────
    print("\n[2/3] Minting NFT ...")

    description = (
        "The Crypto Tavern Bull - guardian mascot of Canister Creations. "
        "A 1-of-1 NFT living fully on-chain on the Internet Computer. "
        "No intermediaries. No off-chain risk. Pure on-chain art."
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
    name = "Tavern Bull - Genesis #002";
    description = "{description}";
    image = "{IMAGE_URL}";
    attributes = {attrs_candid};
    dynamicUrl = null
  }}
}})"""

    dfx_call(COLL_CANISTER, "mint", mint_args)

    # ── [3/3] Verify ─────────────────────────────────────────────────────────
    print("\n[3/3] Total supply ...")
    dfx_call(COLL_CANISTER, "icrc7_total_supply", "()", query=True)

    print(f"\nDone!")
    print(f"  Owner : {RECIPIENT}")
    print(f"  Image : {IMAGE_URL}")


if __name__ == "__main__":
    main()
