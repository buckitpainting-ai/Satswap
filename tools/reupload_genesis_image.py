#!/usr/bin/env python3
"""
Re-upload bull2.jpg to cc_asset_canister with the correct chunkCount=1.
The Genesis Bull NFT (token 0) is already minted — this just fixes the image URL.

The bug: mint_genesis_dfx.py passed chunkSize (1_990_000) as the 4th initUpload arg
         but the canister expects chunkCount. It should be 1 for a file < 1.99 MB.
"""
import hashlib, os, subprocess, sys

IDENTITY       = "builder_v2"
NETWORK        = "ic"
ASSET_CANISTER = "5iuf4-2yaaa-aaaan-q46pa-cai"
ASSET_KEY      = "genesis/tavern-bull-001.jpg"
BULL_PATH      = "/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots/bull2.jpg"
IMAGE_URL      = f"https://{ASSET_CANISTER}.raw.icp0.io/{ASSET_KEY}"
ARG_FILE       = "/tmp/reupload_genesis.did"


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
    with open(BULL_PATH, "rb") as f:
        image = f.read()

    sha256      = hashlib.sha256(image).digest()
    total_size  = len(image)
    chunk_count = 1   # single chunk — this was the bug (was passing 1_990_000)

    print(f"Image      : {BULL_PATH}")
    print(f"Size       : {total_size:,} bytes")
    print(f"SHA-256    : {sha256.hex()}")
    print(f"ChunkCount : {chunk_count}  (fixed)")
    print(f"Asset key  : {ASSET_KEY}")

    sha_blob = to_blob(sha256)
    img_blob = to_blob(image)

    print("\n  initUpload ...")
    dfx_call(ASSET_CANISTER, "initUpload",
             f'("{ASSET_KEY}", "image/jpeg", {total_size} : nat, {chunk_count} : nat, {sha_blob})')

    print(f"  uploadChunk 0 ({total_size:,} bytes) ...")
    dfx_call(ASSET_CANISTER, "uploadChunk",
             f'("{ASSET_KEY}", 0 : nat, {img_blob})')

    print("  finalizeUpload ...")
    dfx_call(ASSET_CANISTER, "finalizeUpload", f'("{ASSET_KEY}")')

    print(f"\nImage upload fixed!")
    print(f"  URL: {IMAGE_URL}")


if __name__ == "__main__":
    main()
