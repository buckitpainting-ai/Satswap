#!/usr/bin/env python3
"""
Re-seed all 994 Gen2 creature records into the PolyArt canister.
The data was lost because gen2_creatures was declared as transient.
This script parses the original mint data and calls admin_seedGen2Creatures.
"""
import re
import subprocess
import sys

CANISTER_ID = "vzfue-giaaa-aaaao-a4oya-cai"
IDENTITY = "builder_v2"
NETWORK = "ic"
BATCH_SIZE = 50
SHELL_SCRIPT = "/Polyglot.fi/scripts/bulk_mint_gen2_final.sh"
ARG_FILE = "/tmp/reseed_batch.did"
START_FROM_TOKEN = 851  # Resume from here — set to 1 to start from beginning

def parse_records(path):
    with open(path, "r") as f:
        content = f.read()

    # Each record is on one long line in the script
    # Pattern: record { owner=principal "..."; creature_type=variant { ... }; ... power_level=N : nat }
    rec_pattern = re.compile(
        r'record\s*\{\s*'
        r'owner=principal\s*"([^"]+)";\s*'
        r'creature_type=variant\s*\{\s*(\w+)\s*\};\s*'
        r'rarity=variant\s*\{\s*(\w+)\s*\};\s*'
        r"metadata='([^']+)';\s*"
        r'image_url="([^"]+)";\s*'
        r'aura="([^"]*)";\s*'
        r'eyes="([^"]*)";\s*'
        r'accessory="([^"]*)";\s*'
        r'market_mood="([^"]*)";\s*'
        r'chain_affinity="([^"]*)";\s*'
        r'special_ability="([^"]*)";\s*'
        r'chaos_level="([^"]*)";\s*'
        r'psychedelic_level=(\d+)\s*:\s*nat;\s*'
        r'power_level=(\d+)\s*:\s*nat\s*\}',
        re.DOTALL
    )

    records = []
    for m in rec_pattern.finditer(content):
        records.append({
            "owner": m.group(1),
            "creature_type": m.group(2),
            "rarity": m.group(3),
            "metadata": m.group(4),
            "image_url": m.group(5),
            "aura": m.group(6),
            "eyes": m.group(7),
            "accessory": m.group(8),
            "market_mood": m.group(9),
            "chain_affinity": m.group(10),
            "special_ability": m.group(11),
            "chaos_level": m.group(12),
            "psychedelic_level": int(m.group(13)),
            "power_level": int(m.group(14)),
        })
    return records

def escape_text(s):
    return s.replace('\\', '\\\\').replace('"', '\\"')

def build_candid(batch_with_ids):
    """Build Candid argument for admin_seedGen2Creatures([Gen2SeedRecord])"""
    entries = []
    for token_id, r in batch_with_ids:
        entry = (
            f'record {{ '
            f'token_id = {token_id} : nat; '
            f'owner = principal "{r["owner"]}"; '
            f'creature_type = variant {{ {r["creature_type"]} }}; '
            f'rarity = variant {{ {r["rarity"]} }}; '
            f'metadata = "{escape_text(r["metadata"])}"; '
            f'image_url = "{escape_text(r["image_url"])}"; '
            f'aura = "{escape_text(r["aura"])}"; '
            f'eyes = "{escape_text(r["eyes"])}"; '
            f'accessory = "{escape_text(r["accessory"])}"; '
            f'market_mood = "{escape_text(r["market_mood"])}"; '
            f'chain_affinity = "{escape_text(r["chain_affinity"])}"; '
            f'special_ability = "{escape_text(r["special_ability"])}"; '
            f'chaos_level = "{escape_text(r["chaos_level"])}"; '
            f'psychedelic_level = {r["psychedelic_level"]} : nat; '
            f'power_level = {r["power_level"]} : nat '
            f'}}'
        )
        entries.append(entry)
    return f'(vec {{ {"; ".join(entries)} }})'

def call_seed(batch_with_ids, batch_num, total_batches):
    candid = build_candid(batch_with_ids)
    with open(ARG_FILE, "w") as f:
        f.write(candid)
    cmd = [
        "dfx", "canister", "--network", NETWORK,
        "call", CANISTER_ID,
        "admin_seedGen2Creatures",
        "--argument-file", ARG_FILE,
        "--identity", IDENTITY,
    ]
    result = subprocess.run(cmd, cwd="/Polyglot.fi")
    if result.returncode == 0:
        print(f"Batch {batch_num}/{total_batches}: OK")
    else:
        print(f"Batch {batch_num}/{total_batches} FAILED (exit {result.returncode})")
        sys.exit(1)

def main():
    print("Parsing original mint data...")
    records = parse_records(SHELL_SCRIPT)
    print(f"Found {len(records)} records")

    if len(records) != 994:
        print(f"WARNING: Expected 994 records, got {len(records)}")

    # Assign token IDs 1..N in the order they appear in the script
    indexed = [(i + 1, r) for i, r in enumerate(records)]

    # Filter to only records from START_FROM_TOKEN onwards
    indexed = [(tid, r) for tid, r in indexed if tid >= START_FROM_TOKEN]
    print(f"Starting from token {START_FROM_TOKEN} ({len(indexed)} records remaining)")

    # Split into batches
    batches = [indexed[i:i+BATCH_SIZE] for i in range(0, len(indexed), BATCH_SIZE)]
    total = len(batches)
    print(f"Sending {total} batches of up to {BATCH_SIZE} each...")

    for batch_num, batch in enumerate(batches, 1):
        ids = f"{batch[0][0]}-{batch[-1][0]}"
        print(f"Processing tokens {ids}...", end=" ", flush=True)
        call_seed(batch, batch_num, total)

    print(f"\nDone. Re-seeded {len(records)} creatures.")
    print("Now verify:")
    print(f"  dfx canister call {CANISTER_ID} icrc7_owner_of '(vec {{1}})' --network ic --query")

if __name__ == "__main__":
    main()
