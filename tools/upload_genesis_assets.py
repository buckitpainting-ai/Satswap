#!/usr/bin/env python3
"""
Upload genesis NFT images to cc_asset_canister.
Removes any existing (broken) entries first, then does a clean upload.

Token #0 → genesis/tavern-bull-001.jpg  (source: bull1.jpg)
Token #1 → genesis/tavern-bull-002.jpg  (source: bull2.jpg)

Run interactively — dfx will prompt for the builder_v2 passphrase.
"""
import hashlib, os, subprocess, sys, tempfile

IDENTITY        = "builder_v2"
NETWORK         = "ic"
ASSET_CANISTER  = "5iuf4-2yaaa-aaaan-q46pa-cai"
ASSETS_DIR      = "/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots"

UPLOADS = [
    {
        "asset_key": "genesis/tavern-bull-001.jpg",
        "source":    os.path.join(ASSETS_DIR, "bull1.jpg"),
    },
    {
        "asset_key": "genesis/tavern-bull-002.jpg",
        "source":    os.path.join(ASSETS_DIR, "bull2.jpg"),
    },
]


def dfx(canister, method, args="()"):
    """Run a dfx canister call, inheriting stdin so passphrase prompts work."""
    with tempfile.NamedTemporaryFile(mode="w", suffix=".candid", delete=False, encoding="utf-8") as f:
        f.write(args)
        tmp = f.name
    try:
        result = subprocess.run(
            ["dfx", "canister", "--network", NETWORK,
             "call", canister, method,
             "--argument-file", tmp,
             "--identity", IDENTITY],
            cwd="/Polyglot.fi",
            # NO stdin redirect — inherits terminal so passphrase prompt works
        )
        return result.returncode
    finally:
        os.unlink(tmp)


def to_blob(data: bytes) -> str:
    return 'blob "' + "".join(f"\\{b:02x}" for b in data) + '"'


def upload_one(asset_key, source_path):
    print(f"\n{'='*60}")
    print(f"Asset key : {asset_key}")
    print(f"Source    : {source_path}")

    with open(source_path, "rb") as f:
        image = f.read()

    sha256      = hashlib.sha256(image).digest()
    total_size  = len(image)
    sha_blob    = to_blob(sha256)
    img_blob    = to_blob(image)

    print(f"Size      : {total_size:,} bytes")
    print(f"SHA-256   : {sha256.hex()}")

    # ── Step 1: Remove any existing (possibly broken) entry ──────────────────
    print("\n[1/4] removeAsset (clears any broken state) ...")
    rc = dfx(ASSET_CANISTER, "removeAsset", f'("{asset_key}")')
    if rc == 0:
        print("      removed OK (or didn't exist)")
    else:
        print("      removeAsset failed — continuing anyway (may not have existed)")

    # ── Step 2: initUpload ────────────────────────────────────────────────────
    print("\n[2/4] initUpload ...")
    rc = dfx(ASSET_CANISTER, "initUpload",
             f'("{asset_key}", "image/jpeg", {total_size} : nat, 1 : nat, {sha_blob})')
    if rc != 0:
        print("  ERROR: initUpload failed — aborting this asset", file=sys.stderr)
        return False

    # ── Step 3: uploadChunk ───────────────────────────────────────────────────
    print(f"\n[3/4] uploadChunk ({total_size:,} bytes) ...")
    rc = dfx(ASSET_CANISTER, "uploadChunk",
             f'("{asset_key}", 0 : nat, {img_blob})')
    if rc != 0:
        print("  ERROR: uploadChunk failed — aborting this asset", file=sys.stderr)
        return False

    # ── Step 4: finalizeUpload ────────────────────────────────────────────────
    print("\n[4/4] finalizeUpload ...")
    rc = dfx(ASSET_CANISTER, "finalizeUpload", f'("{asset_key}")')
    if rc != 0:
        print("  ERROR: finalizeUpload failed", file=sys.stderr)
        return False

    url = f"https://{ASSET_CANISTER}.raw.icp0.io/{asset_key}"
    print(f"\n  ✓ Uploaded! URL: {url}")
    return True


def main():
    print("Genesis NFT Asset Uploader")
    print("This will prompt for the builder_v2 passphrase on the first dfx call.\n")

    results = []
    for u in UPLOADS:
        ok = upload_one(u["asset_key"], u["source"])
        results.append((u["asset_key"], ok))

    print(f"\n{'='*60}")
    print("Summary:")
    for key, ok in results:
        status = "✓ OK" if ok else "✗ FAILED"
        print(f"  {status}  {key}")

    if all(ok for _, ok in results):
        print("\nAll uploads succeeded! Open the site and check My NFTs.")
    else:
        print("\nSome uploads failed — check the errors above.", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
