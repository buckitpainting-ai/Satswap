#!/usr/bin/env python3
"""
Gen2 Original 6 Minter
Mints the 6 original CanisterBear/CanisterBull NFTs (tokens 995-1000).

Usage:
    cd /Polyglot.fi && python3 scripts/mint_gen2_original6.py
"""
import subprocess
import sys

CANISTER = "PolyArt"
NETWORK = "ic"
IDENTITY = "builder_v2"
OWNER = "lonq6-32j6z-tyojc-75pvg-tnpzi-oznur-aoohp-72mt3-k2bxz-oqsy6-bae"
ARG_FILE = "/tmp/gen2_original6.did"
BASE_URL = "https://houma-xiaaa-aaaan-qz5xq-cai.raw.icp0.io/authentic-ordinal-collection/original-images"

ORIGINALS = [
    {
        "owner": OWNER,
        "creature_type": "Bear",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBear Original #1","gen":1,"id":"original-bear-1","description":"The original CanisterBear - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bear1.jpg",
        "aura": "Gold",
        "eyes": "Diamond",
        "accessory": "Crown",
        "market_mood": "Diamond Hands",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
    {
        "owner": OWNER,
        "creature_type": "Bear",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBear Original #2","gen":1,"id":"original-bear-2","description":"The original CanisterBear - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bear2.jpg",
        "aura": "Rainbow",
        "eyes": "Laser",
        "accessory": "Diamond Hands",
        "market_mood": "WAGMI",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
    {
        "owner": OWNER,
        "creature_type": "Bear",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBear Original #3","gen":1,"id":"original-bear-3","description":"The original CanisterBear - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bear3.jpg",
        "aura": "Plasma",
        "eyes": "Moon",
        "accessory": "Rocket",
        "market_mood": "FOMO",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
    {
        "owner": OWNER,
        "creature_type": "Bull",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBull Original #1","gen":1,"id":"original-bull-1","description":"The original CanisterBull - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bull1.jpg",
        "aura": "Gold",
        "eyes": "Diamond",
        "accessory": "Crown",
        "market_mood": "Diamond Hands",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
    {
        "owner": OWNER,
        "creature_type": "Bull",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBull Original #2","gen":1,"id":"original-bull-2","description":"The original CanisterBull - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bull2.jpg",
        "aura": "Rainbow",
        "eyes": "Laser",
        "accessory": "Diamond Hands",
        "market_mood": "WAGMI",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
    {
        "owner": OWNER,
        "creature_type": "Bull",
        "rarity": "Legendary",
        "metadata": '{"name":"CanisterBull Original #3","gen":1,"id":"original-bull-3","description":"The original CanisterBull - one of only 6 founding NFTs"}',
        "image_url": f"{BASE_URL}/bull3.jpg",
        "aura": "Plasma",
        "eyes": "Moon",
        "accessory": "Rocket",
        "market_mood": "FOMO",
        "chain_affinity": "ICP",
        "special_ability": "Genesis Power",
        "chaos_level": "Legendary",
        "psychedelic_level": 10,
        "power_level": 100,
    },
]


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


def main():
    print("Minting 6 original Legendary CanisterBear/Bull NFTs (tokens 995-1000)…\n")

    candid = build_candid(ORIGINALS)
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
        print(f"ERROR: mint failed (exit {result.returncode})", file=sys.stderr)
        sys.exit(1)

    print("\nAll 6 original Legendary NFTs minted! Collection is now 1000/1000.")


if __name__ == "__main__":
    main()
