#!/usr/bin/env python3
"""
Auto-Generation Script for 500 Unique Bitcoin Ordinal CanisterCreatures
3 Bulls + 3 Bears holding canisters with different blockchain tokens (ckBTC, ckETH, ICP, ckSOL)
"""

import os
import json
import random
from PIL import Image, ImageEnhance, ImageFilter, ImageDraw
import colorsys

# Configuration
ORIGINAL_IMAGES_DIR = "original-images"
OUTPUT_DIR = "generated-variations"
METADATA_DIR = "metadata"
TOTAL_NFTS = 500

# Ensure output directories exist
os.makedirs(OUTPUT_DIR, exist_ok=True)
os.makedirs(METADATA_DIR, exist_ok=True)

class CanisterCreatureGenerator:
    def __init__(self):
        self.creature_types = ["Bull", "Bear"]  # Will be detected from filenames
        
        self.color_variations = [
            "Brown", "Black", "Golden", "Silver", "Copper", "Mahogany", 
            "Chocolate", "Vanilla", "Crimson", "Emerald", "Sapphire", "Onyx"
        ]
        
        self.outfit_styles = [
            "Casual", "Business", "Punk", "Cyberpunk", "Retro", "Futuristic",
            "Steampunk", "Military", "Royal", "Wizard", "Ninja", "Trader"
        ]
        
        self.stance_types = [
            "Standing", "Sitting", "Leaning", "Walking", "Power Pose", "Flexing",
            "Thinking", "Pointing", "Waving", "Meditating", "Alert", "Relaxed"
        ]
        
        self.canister_tokens = [
            "ckBTC", "ckETH", "ICP", "ckSOL", "ckUSDC", "POLY"
        ]
        
        self.background_themes = [
            "Space", "Galaxy", "Nebula", "TradingFloor", "CryptoCity", "DeFiLab",
            "BullMarket", "BearMarket", "BlockchainGrid", "QuantumVault"
        ]
        
        self.rarity_distribution = {
            "Common": 0.60,    # 300 NFTs
            "Rare": 0.25,      # 125 NFTs  
            "Epic": 0.12,      # 60 NFTs
            "Legendary": 0.03  # 15 NFTs
        }

    def detect_creature_type(self, filename):
        """Detect if image is a bull or bear from filename"""
        filename_lower = filename.lower()
        if 'bull' in filename_lower:
            return 'Bull'
        elif 'bear' in filename_lower:
            return 'Bear'
        else:
            # Default assignment if not clear from filename
            return random.choice(['Bull', 'Bear'])

    def determine_rarity(self, nft_number):
        """Determine rarity based on distribution"""
        if nft_number <= 300:
            return "Common"
        elif nft_number <= 425:
            return "Rare"
        elif nft_number <= 485:
            return "Epic"
        else:
            return "Legendary"

    def generate_color_variation(self, image, color_shift=0.1, saturation_boost=0.2):
        """Apply color variations to the bear"""
        # Convert to HSV for color manipulation
        pixels = image.load()
        width, height = image.size
        
        for x in range(width):
            for y in range(height):
                if pixels[x, y][3] > 0:  # If not transparent
                    r, g, b, a = pixels[x, y]
                    h, s, v = colorsys.rgb_to_hsv(r/255, g/255, b/255)
                    
                    # Apply color shift
                    h = (h + color_shift) % 1.0
                    s = min(1.0, s + saturation_boost)
                    
                    r, g, b = colorsys.hsv_to_rgb(h, s, v)
                    pixels[x, y] = (int(r*255), int(g*255), int(b*255), a)
        
        return image

    def apply_creature_specific_traits(self, image, creature_type, traits):
        """Apply creature-specific enhancements"""
        if creature_type == "Bull":
            # Bulls get more aggressive/powerful styling
            if traits["stance"] in ["Power Pose", "Flexing", "Alert"]:
                enhancer = ImageEnhance.Contrast(image)
                image = enhancer.enhance(1.3)
        
        elif creature_type == "Bear":
            # Bears get more mystical/wise styling  
            if traits["stance"] in ["Thinking", "Meditating", "Relaxed"]:
                enhancer = ImageEnhance.Brightness(image)
                image = enhancer.enhance(1.1)
        
        return image

    def apply_outfit_filter(self, image, outfit_style, rarity):
        """Apply outfit-based filters and enhancements"""
        if outfit_style == "Cyberpunk":
            # Neon glow effect
            image = image.filter(ImageFilter.EDGE_ENHANCE_MORE)
            enhancer = ImageEnhance.Contrast(image)
            image = enhancer.enhance(1.5)
        
        elif outfit_style == "Royal":
            # Golden tint for royal bears
            enhancer = ImageEnhance.Color(image)
            image = enhancer.enhance(1.3)
        
        elif outfit_style == "Steampunk":
            # Sepia-like filter
            enhancer = ImageEnhance.Color(image)
            image = enhancer.enhance(0.7)
        
        # Rarity-based enhancements
        if rarity == "Legendary":
            # Add magical glow
            enhancer = ImageEnhance.Brightness(image)
            image = enhancer.enhance(1.2)
        
        return image

    def create_background(self, width, height, theme, rarity):
        """Generate dynamic backgrounds"""
        background = Image.new('RGBA', (width, height), (0, 0, 0, 0))
        draw = ImageDraw.Draw(background)
        
        if theme == "BullMarket":
            # Green upward trending background
            for y in range(height):
                green_intensity = int(100 + (155 * (y / height)))
                draw.line([(0, y), (width, y)], fill=(0, green_intensity, 0, 128))
        
        elif theme == "BearMarket":
            # Red downward trending background
            for y in range(height):
                red_intensity = int(100 + (155 * ((height - y) / height)))
                draw.line([(0, y), (width, y)], fill=(red_intensity, 0, 0, 128))
        
        elif theme == "TradingFloor":
            # Grid pattern like trading charts
            for x in range(0, width, 20):
                draw.line([(x, 0), (x, height)], fill=(50, 50, 50, 100))
            for y in range(0, height, 20):
                draw.line([(0, y), (width, y)], fill=(50, 50, 50, 100))
        
        elif theme == "Space":
            # Starfield background
            for _ in range(100 if rarity == "Legendary" else 50):
                x = random.randint(0, width)
                y = random.randint(0, height)
                size = random.randint(1, 3)
                draw.ellipse([x-size, y-size, x+size, y+size], fill='white')
        
        elif theme == "Galaxy":
            # Gradient galaxy effect
            for y in range(height):
                color_intensity = int(255 * (y / height))
                draw.line([(0, y), (width, y)], fill=(color_intensity//3, color_intensity//2, color_intensity))
        
        return background

    def generate_metadata(self, nft_number, traits, creature_type):
        """Generate Bitcoin Ordinal compatible metadata"""
        metadata = {
            "name": f"Canister{creature_type} #{nft_number:03d}",
            "description": f"A unique {creature_type.lower()} holding a {traits['canister_token']} canister. Part of the authentic 500-piece CanisterCreatures Bitcoin Ordinal collection on Polyglot.fi",
            "image": f"ordinal-{nft_number:03d}.png",
            "attributes": [
                {"trait_type": "Creature", "value": creature_type},
                {"trait_type": "Color", "value": traits["color"]},
                {"trait_type": "Outfit", "value": traits["outfit"]}, 
                {"trait_type": "Stance", "value": traits["stance"]},
                {"trait_type": "Canister Token", "value": traits["canister_token"]},
                {"trait_type": "Background", "value": traits["background"]},
                {"trait_type": "Rarity", "value": traits["rarity"]}
            ],
            "ordinal_number": nft_number,
            "collection": "CanisterCreatures",
            "artist": "Polyglot.fi Original",
            "royalty_percentage": 5.0,
            "blockchain": "Bitcoin Ordinals",
            "minted": False,
            "inscription_ready": True
        }
        return metadata

    def generate_single_nft(self, base_image_path, nft_number):
        """Generate a single NFT variation"""
        try:
            # Load base image
            base_image = Image.open(base_image_path).convert('RGBA')
            
            # Detect creature type from filename
            creature_type = self.detect_creature_type(os.path.basename(base_image_path))
            
            # Determine traits
            rarity = self.determine_rarity(nft_number)
            traits = {
                "creature": creature_type,
                "color": random.choice(self.color_variations),
                "outfit": random.choice(self.outfit_styles),
                "stance": random.choice(self.stance_types),
                "canister_token": random.choice(self.canister_tokens),
                "background": random.choice(self.background_themes),
                "rarity": rarity
            }
            
            # Apply transformations
            color_shift = random.uniform(-0.3, 0.3)
            saturation_boost = random.uniform(-0.2, 0.4)
            
            # Generate variation
            varied_image = self.generate_color_variation(
                base_image.copy(), color_shift, saturation_boost
            )
            
            # Apply creature-specific traits
            styled_image = self.apply_creature_specific_traits(varied_image, creature_type, traits)
            
            # Apply outfit styling
            styled_image = self.apply_outfit_filter(styled_image, traits["outfit"], rarity)
            
            # Create background
            background = self.create_background(
                styled_image.width, styled_image.height, 
                traits["background"], rarity
            )
            
            # Composite final image
            final_image = Image.alpha_composite(background, styled_image)
            
            # Save image
            output_path = os.path.join(OUTPUT_DIR, f"ordinal-{nft_number:03d}.png")
            final_image.save(output_path, "PNG")
            
            # Generate and save metadata
            metadata = self.generate_metadata(nft_number, traits, creature_type)
            metadata_path = os.path.join(METADATA_DIR, f"ordinal-{nft_number:03d}.json")
            with open(metadata_path, 'w') as f:
                json.dump(metadata, f, indent=2)
            
            return True, traits
            
        except Exception as e:
            print(f"❌ Error generating NFT #{nft_number}: {e}")
            return False, None

    def generate_collection(self):
        """Generate the complete 500 NFT collection"""
        print("��🐻 Starting CanisterCreatures Collection Generation...")
        print(f"📁 Looking for images in: {ORIGINAL_IMAGES_DIR}")
        
        # Get base images
        base_images = []
        bull_images = []
        bear_images = []
        
        for file in os.listdir(ORIGINAL_IMAGES_DIR):
            if file.lower().endswith(('.png', '.jpg', '.jpeg')):
                file_path = os.path.join(ORIGINAL_IMAGES_DIR, file)
                base_images.append(file_path)
                
                # Categorize by creature type
                if 'bull' in file.lower():
                    bull_images.append(file_path)
                elif 'bear' in file.lower():
                    bear_images.append(file_path)
        
        if not base_images:
            print("❌ No images found! Please add your 3 bull + 3 bear images to the original-images folder.")
            return
        
        print(f"✅ Found {len(base_images)} total images")
        print(f"🐂 Bull images: {len(bull_images)}")
        print(f"🐻 Bear images: {len(bear_images)}")
        print("🎨 Generating 500 unique CanisterCreature variations...")
        
        generated_count = 0
        rarity_counts = {"Common": 0, "Rare": 0, "Epic": 0, "Legendary": 0}
        creature_counts = {"Bull": 0, "Bear": 0}
        
        for i in range(1, TOTAL_NFTS + 1):
            # Cycle through base images
            base_image = base_images[(i - 1) % len(base_images)]
            
            success, traits = self.generate_single_nft(base_image, i)
            
            if success:
                generated_count += 1
                rarity_counts[traits["rarity"]] += 1
                creature_counts[traits["creature"]] += 1
                
                if i % 50 == 0:
                    print(f"⚡ Generated {i}/500 NFTs...")
        
        print(f"\n🎉 CanisterCreatures Collection Generation Complete!")
        print(f"✅ Successfully generated: {generated_count}/500 NFTs")
        print(f"📊 Creature Distribution:")
        for creature, count in creature_counts.items():
            print(f"   {creature}: {count} NFTs")
        print(f"📊 Rarity Distribution:")
        for rarity, count in rarity_counts.items():
            print(f"   {rarity}: {count} NFTs")
        print(f"💾 Images saved to: {OUTPUT_DIR}")
        print(f"📝 Metadata saved to: {METADATA_DIR}")

def setup_embedded_images():
    """Check for images in original-images folder"""
    print("🔄 Checking for images in original-images folder...")
    
    image_files = []
    if os.path.exists(ORIGINAL_IMAGES_DIR):
        for file in os.listdir(ORIGINAL_IMAGES_DIR):
            if file.lower().endswith(('.png', '.jpg', '.jpeg')):
                image_files.append(file)
    
    if image_files:
        print(f"✅ Found {len(image_files)} images: {', '.join(image_files)}")
        return True
    else:
        print("❌ No images found in original-images folder!")
        print("💡 Please drag and drop your 6 images (3 bulls + 3 bears) into:")
        print(f"   {os.path.abspath(ORIGINAL_IMAGES_DIR)}")
        print("   Then run the script again.")
        return False
    
    print("🔄 Extracting embedded images...")
    
    for filename, base64_data in embedded_images.items():
        try:
            # Decode base64 data
            image_data = base64.b64decode(base64_data)
            
            # Save to original-images folder
            image_path = os.path.join(ORIGINAL_IMAGES_DIR, filename)
            with open(image_path, 'wb') as f:
                f.write(image_data)
            
            print(f"✅ Extracted: {filename}")
            
        except Exception as e:
            print(f"❌ Error extracting {filename}: {e}")
            return False
    
    print(f"🎉 Successfully extracted {len(embedded_images)} images!")
    return True

if __name__ == "__main__":
    # First, try to extract embedded images
    setup_embedded_images()
    
    # Then run the generator
    generator = CanisterCreatureGenerator()
    generator.generate_collection()
