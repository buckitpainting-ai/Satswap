#!/usr/bin/env python3
"""
Gen2 NFT Remaining Batch Minter
Mints the 674 NFTs not yet minted:
  - Records 161-180  (batch 9 was skipped due to wrong password)
  - Records 341-994  (terminal froze before these could run)

Batches of 100 to reduce the number of password prompts.

Usage:
    cd /Polyglot.fi && python3 scripts/mint_gen2_remaining.py
"""
import re
import subprocess
import sys

SCRIPT_PATH = "/Polyglot.fi/scripts/bulk_mint_gen2_final.sh"
BATCH_SIZE = 100
CANISTER = "PolyArt"
NETWORK = "ic"
IDENTITY = "builder_v2"
ARG_FILE = "/tmp/gen2_remaining_batch.did"

# 0-based indices of records NOT yet minted
# Records 0-159 (NFTs 1-160): already minted
# Records 160-179 (NFTs 161-180): skipped (wrong password)
# Records 180-339 (NFTs 181-340): already minted
# Records 340-993 (NFTs 341-994): froze before completion
REMAINING_INDICES = list(range(160, 180)) + list(range(340, 994))


def parse_records(path):
    with open(path, "r") as f:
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
    return s.replace("\\", "\\\\").replace('"', '\\"')


def build_candid(records):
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


def mint_batch(batch_num, total_batches, records, start_nft):
    end_nft = start_nft + len(records) - 1
    print(f"\n=== Batch {batch_num}/{total_batches} (source records {start_nft}–{end_nft}) ===", flush=True)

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
    print("Parsing NFT records…")
    all_records = parse_records(SCRIPT_PATH)
    print(f"Total records in source: {len(all_records)}")

    remaining = [all_records[i] for i in REMAINING_INDICES if i < len(all_records)]
    print(f"Remaining to mint: {len(remaining)}")

    batches = [remaining[i:i + BATCH_SIZE] for i in range(0, len(remaining), BATCH_SIZE)]
    total_batches = len(batches)
    print(f"Batching into {total_batches} groups of up to {BATCH_SIZE}")
    print("Enter your passphrase when prompted.\n")

    failed = []
    cursor = 0
    for i, batch in enumerate(batches, 1):
        ok = mint_batch(i, total_batches, batch, REMAINING_INDICES[cursor] + 1)
        cursor += len(batch)
        if not ok:
            failed.append(i)

    print(f"\n{'='*50}")
    succeeded = total_batches - len(failed)
    print(f"Done: {succeeded}/{total_batches} batches succeeded")
    if failed:
        print(f"Failed batches: {failed}")
        sys.exit(1)
    else:
        print(f"All {len(remaining)} remaining Gen2 NFTs minted!")


if __name__ == "__main__":
    main()
