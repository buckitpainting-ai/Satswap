#!/usr/bin/env python3
"""
WLFI NFT Minter
Mints 100 WLFI commemorative NFTs (tokens 1001-1100) to a Plug wallet.

Usage:
    cd /Polyglot.fi && python3 scripts/mint_wlfi_nfts.py
"""
import subprocess
import sys

CANISTER = "PolyArt"
NETWORK = "ic"
IDENTITY = "builder_v2"
OWNER = "oqmwk-joxtl-7k7is-oitsz-f7vh3-gl5hj-tytcy-5lztc-sg6vl-adb5x-fqe"
ARG_FILE = "/tmp/wlfi_nfts.did"
LOGO_URL = "https://ezwfs-hyaaa-aaaan-q44ra-cai.raw.icp0.io/wlfi-logo-512.png"
BATCH_SIZE = 25  # 4 batches of 25 = 100 total

MOODS = ["Diamond Hands", "WAGMI", "FOMO", "Bullish", "To The Moon",
         "Stacking Sats", "HODL", "Degen", "Based", "Wen Lambo"]
AURAS = ["Gold", "Silver", "Neon", "Plasma", "Rainbow",
         "Fire", "Ice", "Shadow", "Emerald", "Violet"]
ABILITIES = ["DeFi Magic", "Yield Farming", "Liquidity Mining", "Stake and Earn",
             "Flash Loan", "Arbitrage", "Governance Vote", "Token Burn",
             "Airdrop Power", "Bridge Crossing"]


def candid_str(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def build_record(i):
    num = f"{i:03d}"
    mood = MOODS[(i - 1) % len(MOODS)]
    aura = AURAS[(i - 1) % len(AURAS)]
    ability = ABILITIES[(i - 1) % len(ABILITIES)]
    meta = (
        f'{{"name":"WLFI #{num}",'
        f'"collection":"WLFI",'
        f'"id":"wlfi-{num}",'
        f'"description":"Where Liars Find Inspiration - NFT #{num} on Polyglot.fi"}}'
    )
    return {
        "owner": OWNER,
        "creature_type": "Bull",
        "rarity": "Legendary",
        "metadata": meta,
        "image_url": LOGO_URL,
        "aura": aura,
        "eyes": "Diamond",
        "accessory": "WLFI Badge",
        "market_mood": mood,
        "chain_affinity": "ICP",
        "special_ability": ability,
        "chaos_level": "Maximum",
        "psychedelic_level": 10,
        "power_level": 100,
    }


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


def mint_batch(batch_num, records):
    start = (batch_num - 1) * BATCH_SIZE + 1
    end = start + len(records) - 1
    print(f"  Batch {batch_num}: minting WLFI #{start:03d}–#{end:03d}…")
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
        print(f"ERROR: batch {batch_num} failed (exit {result.returncode})", file=sys.stderr)
        sys.exit(1)
    print(f"  Batch {batch_num} done.\n")


def main():
    print("=" * 60)
    print("WLFI NFT Mint — 100 tokens (1001–1100)")
    print(f"Recipient: {OWNER}")
    print("=" * 60)
    print()

    all_records = [build_record(i) for i in range(1, 101)]
    batches = [all_records[i:i + BATCH_SIZE] for i in range(0, len(all_records), BATCH_SIZE)]

    print(f"Minting in {len(batches)} batches of {BATCH_SIZE}…\n")
    for idx, batch in enumerate(batches, 1):
        mint_batch(idx, batch)

    print("=" * 60)
    print(f"All 100 WLFI NFTs minted successfully!")
    print(f"Recipient: {OWNER}")
    print("Collection supply: 1100 / 1100")
    print("=" * 60)


if __name__ == "__main__":
    main()
