#!/usr/bin/env python3
"""
Gen2 CanisterCreatures Collection Generator — 994 Unique NFTs
Builds on the 6 original bear/bull photos with expanded traits, more aggressive
image transforms, and Gen2-exclusive metadata fields.
Output: ordinal-0501.png → ordinal-1494.png + matching JSON metadata
"""

import os
import json
import random
from PIL import Image, ImageEnhance, ImageFilter, ImageDraw, ImageChops
import colorsys

# ─── Configuration ────────────────────────────────────────────────────────────
ORIGINAL_IMAGES_DIR = "original-images"
OUTPUT_DIR          = "generated-variations"
METADATA_DIR        = "metadata"

GEN2_START     = 555   # resume from here (0501–0554 already done)
GEN2_COUNT     = 940   # remaining to generate (994 - 54 done)
GEN2_END       = GEN2_START + GEN2_COUNT - 1  # 1494
RESUME_FROM    = 555   # resume after last successful file (0501-0554 done)

os.makedirs(OUTPUT_DIR,   exist_ok=True)
os.makedirs(METADATA_DIR, exist_ok=True)

# ─── Trait tables ─────────────────────────────────────────────────────────────

# Shared with Gen1 (kept for continuity)
COLOR_VARIATIONS = [
    "Brown", "Black", "Golden", "Silver", "Copper", "Mahogany",
    "Chocolate", "Vanilla", "Crimson", "Emerald", "Sapphire", "Onyx",
]

OUTFIT_STYLES = [
    "Casual", "Business", "Punk", "Cyberpunk", "Retro", "Futuristic",
    "Steampunk", "Military", "Royal", "Wizard", "Ninja", "Trader",
]

# Expanded stances — Gen2 exclusives added
STANCE_TYPES = [
    "Standing", "Sitting", "Leaning", "Walking", "Power Pose", "Flexing",
    "Thinking", "Pointing", "Waving", "Meditating", "Alert", "Relaxed",
    "Charging", "Roaring", "Sprinting", "Hovering",  # Gen2-exclusive
]

# Gen1 tokens + Gen2-exclusive
CANISTER_TOKENS = [
    "ckBTC", "ckETH", "ICP", "ckSOL", "ckUSDC", "POLY",
    "BTC", "ETH", "SOL", "DOGE", "MATIC", "BNB",          # Gen2-exclusive
]

# Gen1 backgrounds + Gen2-exclusive
BACKGROUND_THEMES = [
    "Space", "Galaxy", "Nebula", "TradingFloor", "CryptoCity", "DeFiLab",
    "BullMarket", "BearMarket", "BlockchainGrid", "QuantumVault",
    "NeonCity", "MoonRise", "VolcanicForge", "QuantumRift", "IceCave",  # Gen2-exclusive
]

# Gen2-exclusive trait pools
AURA_TYPES = [
    "None", "Gold", "Silver", "Rainbow", "Dark", "Neon", "Plasma", "Void",
]

EYE_TYPES = [
    "Normal", "Laser", "Diamond", "Moon", "Degen", "Based", "Pizza", "Chad",
]

ACCESSORIES = [
    "Crown", "Diamond Hands", "Moon Boots", "Rocket", "HODL Sign",
    "Canister Shield", "Laser Gun", "Paper Bag",
]

MARKET_MOODS = [
    "HODL", "FOMO", "FUD", "Diamond Hands", "Ape", "WAGMI", "NGMI", "Degen",
]

CHAIN_AFFINITIES = [
    "ICP", "Bitcoin", "Ethereum", "Solana", "Cosmos", "Polygon", "BNB",
]

SPECIAL_ABILITIES = [
    "Yield Farming", "Liquidity Mining", "Flash Loan", "Arbitrage",
    "Staking", "Governance", "Bridging",
]

CHAOS_LEVELS = ["Low", "Medium", "High", "Extreme"]

# Rarity: same ratios as Gen1 scaled to 994
#   Common   60% → 597
#   Rare     25% → 249
#   Epic     12% → 119
#   Legendary 3% →  29
RARITY_THRESHOLDS = {
    "Common":    597,
    "Rare":      597 + 249,   # 846
    "Epic":      597 + 249 + 119,  # 965
    "Legendary": 994,
}


# ─── Generator ────────────────────────────────────────────────────────────────

class Gen2CreatureGenerator:

    def detect_creature_type(self, filename: str) -> str:
        fn = filename.lower()
        if "bull" in fn:
            return "Bull"
        if "bear" in fn:
            return "Bear"
        return random.choice(["Bull", "Bear"])

    def determine_rarity(self, gen2_seq: int) -> str:
        """gen2_seq is 1-based position within the Gen2 run (1–994)."""
        if gen2_seq <= RARITY_THRESHOLDS["Common"]:
            return "Common"
        if gen2_seq <= RARITY_THRESHOLDS["Rare"]:
            return "Rare"
        if gen2_seq <= RARITY_THRESHOLDS["Epic"]:
            return "Epic"
        return "Legendary"

    # ── Image transforms ──────────────────────────────────────────────────────

    def apply_hue_shift(self, image: Image.Image, shift: float) -> Image.Image:
        """Fast color tinting via alpha-composite overlay — no per-pixel loop."""
        if image.mode != "RGBA":
            image = image.convert("RGBA")
        # Map shift (0.0–1.0) to a rainbow tint colour at moderate saturation
        r, g, b = colorsys.hsv_to_rgb(shift, 0.55, 1.0)
        opacity = random.randint(40, 110)
        tint = Image.new("RGBA", image.size, (int(r * 255), int(g * 255), int(b * 255), opacity))
        return Image.alpha_composite(image, tint)

    def apply_saturation(self, image: Image.Image, factor: float) -> Image.Image:
        """factor < 1 desaturates, > 1 supersaturates."""
        enhancer = ImageEnhance.Color(image.convert("RGB"))
        rgb = enhancer.enhance(factor)
        if image.mode == "RGBA":
            r, g, b = rgb.split()
            a = image.split()[3]
            return Image.merge("RGBA", (r, g, b, a))
        return rgb

    def apply_random_transforms(self, image: Image.Image, seed: int) -> Image.Image:
        """Rotation, optional flip, scale crop — makes each output visually distinct."""
        rng = random.Random(seed)

        # Rotation ±15°
        angle = rng.uniform(-15, 15)
        image = image.rotate(angle, resample=Image.BICUBIC, expand=False)

        # Horizontal flip ~40% of the time
        if rng.random() < 0.4:
            image = image.transpose(Image.FLIP_LEFT_RIGHT)

        # Scale 0.80 – 1.15 (crop to original size)
        scale = rng.uniform(0.80, 1.15)
        w, h = image.size
        new_w, new_h = int(w * scale), int(h * scale)
        image = image.resize((new_w, new_h), Image.LANCZOS)
        # Re-crop / pad back to original dimensions
        result = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        paste_x = (w - new_w) // 2
        paste_y = (h - new_h) // 2
        result.paste(image, (paste_x, paste_y))
        return result

    def create_background(
        self, width: int, height: int, theme: str, rarity: str
    ) -> Image.Image:
        bg = Image.new("RGBA", (width, height), (0, 0, 0, 255))
        draw = ImageDraw.Draw(bg)

        if theme == "BullMarket":
            for y in range(height):
                g = int(60 + 195 * (y / height))
                draw.line([(0, y), (width, y)], fill=(0, g, 30, 255))

        elif theme == "BearMarket":
            for y in range(height):
                r = int(60 + 195 * ((height - y) / height))
                draw.line([(0, y), (width, y)], fill=(r, 0, 30, 255))

        elif theme == "Space":
            star_count = 200 if rarity == "Legendary" else 80
            for _ in range(star_count):
                sx = random.randint(0, width - 1)
                sy = random.randint(0, height - 1)
                sz = random.randint(1, 3)
                draw.ellipse([sx - sz, sy - sz, sx + sz, sy + sz], fill="white")

        elif theme == "Galaxy":
            for y in range(height):
                c = int(255 * y / height)
                draw.line([(0, y), (width, y)], fill=(c // 4, c // 3, c, 255))

        elif theme == "Nebula":
            for y in range(height):
                r2 = int(120 * abs(y / height - 0.5) * 2)
                b2 = int(200 * (1 - y / height))
                draw.line([(0, y), (width, y)], fill=(r2, 0, b2, 255))

        elif theme == "TradingFloor":
            draw.rectangle([0, 0, width, height], fill=(15, 15, 25, 255))
            for x in range(0, width, 20):
                draw.line([(x, 0), (x, height)], fill=(40, 40, 60, 180))
            for y in range(0, height, 20):
                draw.line([(0, y), (width, y)], fill=(40, 40, 60, 180))

        elif theme == "CryptoCity":
            for y in range(height):
                darkness = int(10 + 40 * (y / height))
                draw.line([(0, y), (width, y)], fill=(darkness, darkness, darkness + 20, 255))

        elif theme == "DeFiLab":
            draw.rectangle([0, 0, width, height], fill=(5, 20, 40, 255))
            for x in range(0, width, 30):
                draw.line([(x, 0), (x, height)], fill=(0, 100, 180, 60))
            for y in range(0, height, 30):
                draw.line([(0, y), (width, y)], fill=(0, 100, 180, 60))

        elif theme == "BlockchainGrid":
            draw.rectangle([0, 0, width, height], fill=(5, 5, 15, 255))
            for x in range(0, width, 40):
                draw.line([(x, 0), (x, height)], fill=(0, 200, 100, 80))
            for y in range(0, height, 40):
                draw.line([(0, y), (width, y)], fill=(0, 200, 100, 80))

        elif theme == "QuantumVault":
            for y in range(height):
                hh = y / height
                r3 = int(80 * hh)
                b3 = int(180 * (1 - hh))
                draw.line([(0, y), (width, y)], fill=(r3, 0, b3, 255))

        # Gen2-exclusive backgrounds
        elif theme == "NeonCity":
            draw.rectangle([0, 0, width, height], fill=(5, 0, 20, 255))
            colors = [(255, 0, 120), (0, 255, 200), (255, 80, 0), (80, 0, 255)]
            for i, x in enumerate(range(0, width, width // 6)):
                col = colors[i % len(colors)]
                draw.line([(x, 0), (x, height)], fill=(*col, 60))

        elif theme == "MoonRise":
            for y in range(height):
                darkness = int(5 + 30 * (y / height))
                draw.line([(0, y), (width, y)], fill=(darkness, darkness, darkness + 15, 255))
            cx, cy, cr = width // 2, int(height * 0.3), int(min(width, height) * 0.15)
            draw.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], fill=(240, 230, 180, 220))

        elif theme == "VolcanicForge":
            for y in range(height):
                r4 = int(180 * ((height - y) / height))
                draw.line([(0, y), (width, y)], fill=(r4, r4 // 6, 0, 255))

        elif theme == "QuantumRift":
            for y in range(height):
                hh2 = y / height
                r5 = int(100 * abs(hh2 - 0.5) * 2)
                g5 = int(200 * hh2)
                b5 = int(255 * (1 - hh2))
                draw.line([(0, y), (width, y)], fill=(r5, g5, b5, 255))

        elif theme == "IceCave":
            for y in range(height):
                brightness = int(160 + 60 * (y / height))
                draw.line([(0, y), (width, y)], fill=(brightness, brightness, 255, 255))

        # Legendary sparkle overlay
        if rarity == "Legendary":
            for _ in range(40):
                sx = random.randint(0, width - 1)
                sy = random.randint(0, height - 1)
                draw.ellipse([sx - 2, sy - 2, sx + 2, sy + 2], fill=(255, 255, 180, 200))

        return bg

    def apply_rarity_enhancement(self, image: Image.Image, rarity: str) -> Image.Image:
        if rarity == "Legendary":
            image = ImageEnhance.Brightness(image).enhance(1.25)
            image = ImageEnhance.Color(image).enhance(1.4)
        elif rarity == "Epic":
            image = ImageEnhance.Brightness(image).enhance(1.15)
            image = ImageEnhance.Color(image).enhance(1.25)
            image = image.filter(ImageFilter.EDGE_ENHANCE)
        elif rarity == "Rare":
            image = ImageEnhance.Contrast(image).enhance(1.2)
            image = ImageEnhance.Color(image).enhance(1.1)
        return image

    def apply_outfit_filter(self, image: Image.Image, outfit: str) -> Image.Image:
        if outfit == "Cyberpunk":
            image = image.filter(ImageFilter.EDGE_ENHANCE_MORE)
            image = ImageEnhance.Contrast(image).enhance(1.4)
        elif outfit == "Royal":
            image = ImageEnhance.Color(image).enhance(1.35)
        elif outfit == "Steampunk":
            image = ImageEnhance.Color(image).enhance(0.65)
            image = ImageEnhance.Contrast(image).enhance(1.1)
        elif outfit == "Wizard":
            image = ImageEnhance.Brightness(image).enhance(1.1)
        elif outfit == "Military":
            image = ImageEnhance.Color(image).enhance(0.75)
        elif outfit == "Futuristic":
            image = image.filter(ImageFilter.SHARPEN)
            image = ImageEnhance.Color(image).enhance(1.2)
        return image

    def generate_metadata(
        self, file_number: int, gen2_seq: int, traits: dict, creature_type: str
    ) -> dict:
        power_level = (
            {"Common": 1, "Rare": 2, "Epic": 3, "Legendary": 4}[traits["rarity"]]
            * random.randint(10, 25)
        )

        return {
            "name": f"Canister{creature_type} Gen2 #{gen2_seq:03d}",
            "description": (
                f"A second-generation {creature_type.lower()} holding a "
                f"{traits['canister_token']} canister. Part of the authentic "
                f"994-piece CanisterCreatures Gen2 Bitcoin Ordinal collection on Polyglot.fi"
            ),
            "image": f"ordinal-{file_number:04d}.png",
            "generation": 2,
            "attributes": [
                {"trait_type": "Generation",      "value": "Gen2"},
                {"trait_type": "Creature",         "value": creature_type},
                {"trait_type": "Color",            "value": traits["color"]},
                {"trait_type": "Outfit",           "value": traits["outfit"]},
                {"trait_type": "Stance",           "value": traits["stance"]},
                {"trait_type": "Canister Token",   "value": traits["canister_token"]},
                {"trait_type": "Background",       "value": traits["background"]},
                {"trait_type": "Rarity",           "value": traits["rarity"]},
                {"trait_type": "Aura",             "value": traits["aura"]},
                {"trait_type": "Eyes",             "value": traits["eyes"]},
                {"trait_type": "Accessory",        "value": traits["accessory"]},
                {"trait_type": "Market Mood",      "value": traits["market_mood"]},
                {"trait_type": "Chain Affinity",   "value": traits["chain_affinity"]},
                {"trait_type": "Special Ability",  "value": traits["special_ability"]},
                {"trait_type": "Chaos Level",      "value": traits["chaos_level"]},
                {"trait_type": "Power Level",      "value": power_level},
                {"trait_type": "Psychedelic Level","value": traits["psychedelic_level"]},
            ],
            "ordinal_number": file_number,
            "gen2_sequence":  gen2_seq,
            "collection":     "CanisterCreatures Gen2",
            "artist":         "Polyglot.fi Original",
            "royalty_percentage": 5.0,
            "blockchain":     "Bitcoin Ordinals",
            "minted":         False,
            "inscription_ready": True,
        }

    def generate_single_nft(
        self, base_image_path: str, file_number: int, gen2_seq: int
    ) -> tuple:
        try:
            base_image = Image.open(base_image_path).convert("RGBA")
            creature_type = self.detect_creature_type(os.path.basename(base_image_path))
            rarity = self.determine_rarity(gen2_seq)

            traits = {
                "creature":         creature_type,
                "color":            random.choice(COLOR_VARIATIONS),
                "outfit":           random.choice(OUTFIT_STYLES),
                "stance":           random.choice(STANCE_TYPES),
                "canister_token":   random.choice(CANISTER_TOKENS),
                "background":       random.choice(BACKGROUND_THEMES),
                "rarity":           rarity,
                "aura":             random.choice(AURA_TYPES),
                "eyes":             random.choice(EYE_TYPES),
                "accessory":        random.choice(ACCESSORIES),
                "market_mood":      random.choice(MARKET_MOODS),
                "chain_affinity":   random.choice(CHAIN_AFFINITIES),
                "special_ability":  random.choice(SPECIAL_ABILITIES),
                "chaos_level":      random.choice(CHAOS_LEVELS),
                "psychedelic_level": random.randint(1, 10),
            }

            # --- Apply transforms (more aggressive than Gen1) ---
            img = base_image.copy()

            # Full-range hue shift (0.0–1.0 vs Gen1's ±0.3)
            img = self.apply_hue_shift(img, random.uniform(0.0, 1.0))

            # Independent saturation (0.4 – 2.0)
            img = self.apply_saturation(img, random.uniform(0.4, 2.0))

            # Brightness + contrast vary independently
            img = ImageEnhance.Brightness(img).enhance(random.uniform(0.65, 1.5))
            img = ImageEnhance.Contrast(img).enhance(random.uniform(0.75, 1.6))

            # Geometric transforms (rotation, flip, scale)
            img = self.apply_random_transforms(img, seed=file_number)

            # Creature/outfit/rarity styling
            img = self.apply_outfit_filter(img, traits["outfit"])
            img = self.apply_rarity_enhancement(img, rarity)

            # Composite over background
            bg = self.create_background(img.width, img.height, traits["background"], rarity)
            final = Image.alpha_composite(bg, img)

            # Save image
            out_path = os.path.join(OUTPUT_DIR, f"ordinal-{file_number:04d}.png")
            final.save(out_path, "PNG")

            # Save metadata
            meta = self.generate_metadata(file_number, gen2_seq, traits, creature_type)
            meta_path = os.path.join(METADATA_DIR, f"ordinal-{file_number:04d}.json")
            with open(meta_path, "w") as f:
                json.dump(meta, f, indent=2)

            return True, traits

        except Exception as e:
            print(f"❌ Error generating NFT #{file_number}: {e}")
            import traceback; traceback.print_exc()
            return False, None

    def generate_collection(self):
        print("🐂🐻 Starting CanisterCreatures Gen2 Collection Generation...")
        print(f"📁 Looking for images in: {ORIGINAL_IMAGES_DIR}")

        base_images = []
        for fn in sorted(os.listdir(ORIGINAL_IMAGES_DIR)):
            if fn.lower().endswith((".png", ".jpg", ".jpeg")):
                base_images.append(os.path.join(ORIGINAL_IMAGES_DIR, fn))

        if not base_images:
            print("❌ No source images found in original-images/")
            return

        bull_images = [p for p in base_images if "bull" in os.path.basename(p).lower()]
        bear_images = [p for p in base_images if "bear" in os.path.basename(p).lower()]

        print(f"✅ Found {len(base_images)} total source images")
        print(f"🐂 Bull images: {len(bull_images)}")
        print(f"🐻 Bear images: {len(bear_images)}")
        print(f"🎨 Generating {GEN2_COUNT} unique Gen2 CanisterCreature variations (#{GEN2_START:04d}–#{GEN2_END:04d})...")
        print(f"▶  Resuming from file #{RESUME_FROM:04d} ({GEN2_END - RESUME_FROM + 1} remaining)...")

        generated = 0
        rarity_counts   = {"Common": 0, "Rare": 0, "Epic": 0, "Legendary": 0}
        creature_counts = {"Bull": 0, "Bear": 0}

        for gen2_seq in range(1, GEN2_COUNT + 1):
            file_number = GEN2_START + gen2_seq - 1  # 501–1494
            if file_number < RESUME_FROM:
                continue  # skip already-generated files

            # Cycle through source images with deterministic but varied selection
            # Bulls get even gen2_seq, Bears get odd (roughly 50/50)
            if gen2_seq % 2 == 0:
                pool = bull_images if bull_images else base_images
            else:
                pool = bear_images if bear_images else base_images
            base_image = pool[(gen2_seq - 1) % len(pool)]

            success, traits = self.generate_single_nft(base_image, file_number, gen2_seq)

            if success:
                generated += 1
                rarity_counts[traits["rarity"]] += 1
                creature_counts[traits["creature"]] += 1

            if gen2_seq % 100 == 0:
                print(f"⚡ Generated {gen2_seq}/{GEN2_COUNT} Gen2 NFTs...")

        print(f"\n🎉 CanisterCreatures Gen2 Generation Complete!")
        print(f"✅ Successfully generated: {generated}/{GEN2_COUNT}")
        print(f"📊 Creature Distribution:")
        for k, v in creature_counts.items():
            print(f"   {k}: {v}")
        print(f"📊 Rarity Distribution:")
        for k, v in rarity_counts.items():
            print(f"   {k}: {v}")
        print(f"💾 Images:   {OUTPUT_DIR}/ordinal-{GEN2_START:04d}.png → ordinal-{GEN2_END:04d}.png")
        print(f"📝 Metadata: {METADATA_DIR}/ordinal-{GEN2_START:04d}.json → ordinal-{GEN2_END:04d}.json")


if __name__ == "__main__":
    gen = Gen2CreatureGenerator()
    gen.generate_collection()
