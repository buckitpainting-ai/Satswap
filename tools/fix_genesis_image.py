#!/usr/bin/env python3
"""
Re-uploads bull2.jpg to cc_asset_canister with the correct chunkCount=1.
No re-mint needed — the NFT is already on-chain.
"""
import hashlib, os, subprocess, sys

IDENTITY       = "builder_v2"
NETWORK        = "ic"
ASSET_CANISTER = "5iuf4-2yaaa-aaaan-q46pa-cai"
ASSET_KEY      = "genesis/tavern-bull-001.jpg"
BULL_PATH      = "/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots/bull2.jpg"
IMAGE_URL      = f"https://{ASSET_CANISTER}.raw.icp0.io/{ASSET_KEY}"
ARG_FILE       = "/tmp/fix_genesis_image.did"


def dfx_call(canister, method, args="()"):
    with open(ARG_FILE, "w", encoding="utf-8") as f:
        f.write(args)
    cmd = [
        "dfx", "canister", "--network", NETWORK,
        "call", canister, method,
        "--argument-file", ARG_FILE,
        "--identity", IDENTITY,
    ]
    result = subprocess.run(cmd, cwd="/Polyglot.fi")
    if result.returncode != 0:
        print(f"  ERROR: dfx {method} failed (exit {result.returncode})", file=sys.stderr)
        sys.exit(1)


def to_blob(data: bytes) -> str:
    return 'blob "' + ''.join(f'\\{b:02x}' for b in data) + '"'


def main():
    with open(BULL_PATH, 'rb') as f:
        image = f.read()

    sha256      = hashlib.sha256(image).digest()
    total_bytes = len(image)
    chunk_count = 1   # single chunk — this was the bug (we passed 1_990_000 before)

    print(f"Image      : {BULL_PATH}")
    print(f"Size       : {total_bytes:,} bytes")
    print(f"SHA-256    : {sha256.hex()}")
    print(f"ChunkCount : {chunk_count}")
    print()

    sha_blob = to_blob(sha256)
    img_blob = to_blob(image)

    print("initUpload ...")
    dfx_call(ASSET_CANISTER, "initUpload",
             f'("{ASSET_KEY}", "image/jpeg", {total_bytes} : nat, {chunk_count} : nat, {sha_blob})')

    print(f"uploadChunk 0 ({total_bytes:,} bytes) ...")
    dfx_call(ASSET_CANISTER, "uploadChunk",
             f'("{ASSET_KEY}", 0 : nat, {img_blob})')

    print("finalizeUpload ...")
    dfx_call(ASSET_CANISTER, "finalizeUpload", f'("{ASSET_KEY}")')

    print()
    print("Image upload fixed!")
    print(f"  URL: {IMAGE_URL}")


if __name__ == "__main__":
    main()
