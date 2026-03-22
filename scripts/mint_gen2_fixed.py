#!/usr/bin/env python3
"""
Gen2 NFT Bulk Minter - Fixed
Parses bulk_mint_gen2_final.sh and mints all NFTs via dfx --argument-file
to avoid all shell quoting issues with JSON metadata fields.

Usage:
    cd /Polyglot.fi && python3 scripts/mint_gen2_fixed.py

You will be prompted for your identity passphrase on the first batch.
"""
import re
import subprocess
import sys
import os

SCRIPT_PATH = "/Polyglot.fi/scripts/bulk_mint_gen2_final.sh"
BATCH_SIZE = 20
CANISTER = "PolyArt"
NETWORK = "ic"
IDENTITY = "builder_v2"
ARG_FILE = "/tmp/gen2_batch.did"


def parse_records(path):
    """Extract all NFT record fields from the bash script."""
    with open(path, "r") as f:
        # Join all lines into one string to handle any line-wrapping
        content = f.read().replace("\n", " ")

    pattern = re.compile(
        r'record\s*\{'
        r'[^{]*?owner=principal\s*"([^"]+)"'
        r'[^{]*?creature_type=variant\s*\{\s*(\w+)\s*\}'
        r'[^{]*?rarity=variant\s*\{\s*(\w+)\s*\}'
        r"""[^{]*?metadata='(\{[^']+\})'"""
        r'[^{]*?image_url="([^"]+)"'
        r'[^{]*?aura="([^"]+)"'
        r'[^{]*?eyes="([^"]+)"'
        r'[^{]*?accessory="([^"]+)"'
        r'[^{]*?market_mood="([^"]+)"'
        r'[^{]*?chain_affinity="([^"]+)"'
        r'[^{]*?special_ability="([^"]+)"'
        r'[^{]*?chaos_level="([^"]+)"'
        r'[^{]*?psychedelic_level=(\d+)\s*:\s*nat'
        r'[^{]*?power_level=(\d+)\s*:\s*nat'
    )

    records = []
    for m in pattern.finditer(content):
        (owner, creature_type, rarity, metadata, image_url,
         aura, eyes, accessory, market_mood, chain_affinity,
         special_ability, chaos_level, psychedelic_level, power_level) = m.groups()
        records.append({
            "owner": owner,
            "creature_type": creature_type,
            "rarity": rarity,
            "metadata": metadata,
            "image_url": image_url,
            "aura": aura,
            "eyes": eyes,
            "accessory": accessory,
            "market_mood": market_mood,
            "chain_affinity": chain_affinity,
            "special_ability": special_ability,
            "chaos_level": chaos_level,
            "psychedelic_level": int(psychedelic_level),
            "power_level": int(power_level),
        })

    return records


def candid_str(s):
    """Escape a string value for Candid text format."""
    return s.replace("\\", "\\\\").replace('"', '\\"')


def build_candid(records):
    """Build a Candid argument block for a batch of Gen2MintRequest records."""
    lines = ["(", "  vec {"]
    for r in records:
        lines.append(
            f'    record {{'
            f' owner=principal "{r["owner"]}";'
            f' creature_type=variant {{ {r["creature_type"]} }};'
            f' rarity=variant {{ {r["rarity"]} }};'
            f' metadata="{candid_str(r["metadata"])}";'
            f' image_url="{candid_str(r["image_url"])}";'
            f' aura="{candid_str(r["aura"])}";'
            f' eyes="{candid_str(r["eyes"])}";'
            f' accessory="{candid_str(r["accessory"])}";'
            f' market_mood="{candid_str(r["market_mood"])}";'
            f' chain_affinity="{candid_str(r["chain_affinity"])}";'
            f' special_ability="{candid_str(r["special_ability"])}";'
            f' chaos_level="{candid_str(r["chaos_level"])}";'
            f' psychedelic_level={r["psychedelic_level"]} : nat;'
            f' power_level={r["power_level"]} : nat'
            f' }};'
        )
    lines.append("  }")
    lines.append(")")
    return "\n".join(lines)


def mint_batch(batch_num, total_batches, records):
    start = (batch_num - 1) * BATCH_SIZE + 1
    end = start + len(records) - 1
    print(f"\n=== Batch {batch_num}/{total_batches} (NFTs {start}–{end}) ===", flush=True)

    candid = build_candid(records)
    with open(ARG_FILE, "w") as f:
        f.write(candid)

    cmd = [
        "dfx", "canister", "--network", NETWORK,
        "call", CANISTER, "mintGen2CreatureBulk",
        "--argument-file", ARG_FILE,
        "--identity", IDENTITY,
    ]

    result = subprocess.run(cmd, cwd="/Polyglot.fi")
    if result.returncode != 0:
        print(f"  ERROR: batch {batch_num} failed (exit {result.returncode})", file=sys.stderr)
        return False

    print(f"  OK — {len(records)} NFTs minted", flush=True)
    return True


def main():
    print("Parsing NFT records from bulk mint script…")
    records = parse_records(SCRIPT_PATH)
    total = len(records)
    print(f"Found {total} NFT records to mint")

    if total == 0:
        print("ERROR: No records found. Check the script path.", file=sys.stderr)
        sys.exit(1)

    batches = [records[i:i + BATCH_SIZE] for i in range(0, total, BATCH_SIZE)]
    total_batches = len(batches)
    print(f"Minting in {total_batches} batches of up to {BATCH_SIZE}")
    print("You will be prompted for your identity passphrase on the first batch.\n")

    failed = []
    for i, batch in enumerate(batches, 1):
        ok = mint_batch(i, total_batches, batch)
        if not ok:
            failed.append(i)

    print(f"\n{'='*50}")
    succeeded = total_batches - len(failed)
    print(f"Done: {succeeded}/{total_batches} batches succeeded")
    if failed:
        print(f"Failed batches: {failed}")
        sys.exit(1)
    else:
        print(f"All {total} Gen2 NFTs minted successfully!")


if __name__ == "__main__":
    main()
