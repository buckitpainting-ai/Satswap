#!/usr/bin/env python3
"""
Gen2 NFT Final 174 Minter
Mints the last 174 NFTs (source records 820-993).
Two batches: 100 + 74.

Usage:
    cd /Polyglot.fi && python3 scripts/mint_gen2_final174.py
"""
import re
import subprocess
import sys

SCRIPT_PATH = "/Polyglot.fi/scripts/bulk_mint_gen2_final.sh"
BATCH_SIZE = 100
CANISTER = "PolyArt"
NETWORK = "ic"
IDENTITY = "builder_v2"
ARG_FILE = "/tmp/gen2_final174.did"

# Source records 820-993 (0-based indices)
TARGET_INDICES = list(range(820, 994))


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


def mint_batch(batch_num, total_batches, records, label_start, label_end):
    print(f"\n=== Batch {batch_num}/{total_batches} (records {label_start}–{label_end}) ===", flush=True)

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

    to_mint = [all_records[i] for i in TARGET_INDICES if i < len(all_records)]
    print(f"Records to mint: {len(to_mint)} (indices {TARGET_INDICES[0]}–{TARGET_INDICES[-1]})")

    batches = [to_mint[i:i + BATCH_SIZE] for i in range(0, len(to_mint), BATCH_SIZE)]
    total_batches = len(batches)
    print(f"Batching into {total_batches} group(s) of up to {BATCH_SIZE}")
    print("Enter your passphrase when prompted.\n")

    failed = []
    cursor = 0
    for i, batch in enumerate(batches, 1):
        start_label = TARGET_INDICES[cursor] + 1
        end_label = TARGET_INDICES[min(cursor + len(batch) - 1, len(TARGET_INDICES) - 1)] + 1
        ok = mint_batch(i, total_batches, batch, start_label, end_label)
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
        print(f"All {len(to_mint)} NFTs minted! Collection should now be at 994/994.")


if __name__ == "__main__":
    main()
