#!/usr/bin/env python3
"""
NEXUS ORDINALS - AI Parrots & Confucius Canisters Generator
Creates algorithmic variations of NFT characters with blockchain elements
"""

import random
import json
import os
from datetime import datetime

# Collection Configuration
COLLECTION_SIZE = 10000
PARROT_VARIANTS = 5
CONFUCIUS_VARIANTS = 5
CANISTER_TYPES = 7

# Rarity Configuration
RARITY_WEIGHTS = {
    'Bitcoin': 0.20,      # 20% - Common
    'Ethereum': 0.20,     # 20% - Common  
    'Solana': 0.20,       # 20% - Common
    'ChainKey': 0.15,     # 15% - Uncommon
    'ICP': 0.10,          # 10% - Uncommon
    'POLY': 0.12,         # 12% - Rare
    'NEXUS': 0.03         # 3% - Legendary
}

# Character Base Types
PARROT_TYPES = [
    {
        'name': 'NEXUS Parrot Alpha',
        'description': 'Cybernetic blue parrot with holographic feathers',
        'base_color': 'electric_blue',
        'special_effects': ['holographic_shimmer', 'data_streams'],
        'rarity_modifier': 1.0
    },
    {
        'name': 'NEXUS Parrot Beta', 
        'description': 'Golden parrot with blockchain circuit patterns',
        'base_color': 'golden_yellow',
        'special_effects': ['circuit_patterns', 'energy_pulses'],
        'rarity_modifier': 1.1
    },
    {
        'name': 'NEXUS Parrot Gamma',
        'description': 'Green parrot with AI neural network wings', 
        'base_color': 'neon_green',
        'special_effects': ['neural_networks', 'ai_particles'],
        'rarity_modifier': 1.2
    },
    {
        'name': 'NEXUS Parrot Delta',
        'description': 'Purple parrot with quantum computing elements',
        'base_color': 'quantum_purple', 
        'special_effects': ['quantum_effects', 'probability_clouds'],
        'rarity_modifier': 1.3
    },
    {
        'name': 'NEXUS Parrot Omega',
        'description': 'Rainbow parrot with multi-chain aura',
        'base_color': 'prismatic_rainbow',
        'special_effects': ['multi_chain_aura', 'cosmic_energy'],
        'rarity_modifier': 1.5
    }
]

CONFUCIUS_TYPES = [
    {
        'name': 'Digital Confucius',
        'description': 'Traditional robes with holographic elements',
        'clothing': 'traditional_robes',
        'special_effects': ['wisdom_glow', 'ancient_symbols'],
        'rarity_modifier': 1.0
    },
    {
        'name': 'Cyber Confucius', 
        'description': 'Futuristic armor with ancient wisdom symbols',
        'clothing': 'cyber_armor',
        'special_effects': ['tech_integration', 'data_flow'],
        'rarity_modifier': 1.1
    },
    {
        'name': 'Quantum Confucius',
        'description': 'Translucent form with particle effects',
        'clothing': 'quantum_robes',
        'special_effects': ['translucency', 'quantum_particles'],
        'rarity_modifier': 1.2
    },
    {
        'name': 'AI Confucius',
        'description': 'Neural network patterns integrated into robes',
        'clothing': 'ai_enhanced_robes', 
        'special_effects': ['neural_patterns', 'ai_consciousness'],
        'rarity_modifier': 1.3
    },
    {
        'name': 'NEXUS Confucius',
        'description': 'Supreme version with all blockchain elements',
        'clothing': 'nexus_supreme_robes',
        'special_effects': ['all_chain_mastery', 'cosmic_wisdom'],
        'rarity_modifier': 2.0
    }
]

# Blockchain Canister Definitions
CANISTER_TYPES_DEF = {
    'Bitcoin': {
        'symbol': '₿',
        'color_scheme': ['#f7931a', '#ffb74d', '#ff9800'],
        'effects': ['orange_glow', 'bitcoin_symbols', 'value_appreciation'],
        'rarity': 'Common',
        'description': 'The original blockchain canister, radiating digital gold energy'
    },
    'Ethereum': {
        'symbol': 'Ξ', 
        'color_scheme': ['#627eea', '#8c9eff', '#3f51b5'],
        'effects': ['blue_aura', 'smart_contract_runes', 'gas_flames'],
        'rarity': 'Common',
        'description': 'Smart contract powered canister with ethereal blue energy'
    },
    'Solana': {
        'symbol': '☀',
        'color_scheme': ['#9945ff', '#14f195', '#00bcd4'], 
        'effects': ['speed_streaks', 'sol_rays', 'fast_transactions'],
        'rarity': 'Common',
        'description': 'Lightning-fast canister with solar-powered efficiency'
    },
    'ChainKey': {
        'symbol': '⚡',
        'color_scheme': ['#00a7d4', '#0066ff', '#1976d2'],
        'effects': ['chain_key_locks', 'electric_bolts', 'security_shield'],
        'rarity': 'Uncommon', 
        'description': 'Advanced cryptographic canister with chain-key technology'
    },
    'ICP': {
        'symbol': '∞',
        'color_scheme': ['#3b00b9', '#7c4dff', '#9c27b0'],
        'effects': ['infinity_loops', 'internet_computer_grid', 'decentralized_glow'],
        'rarity': 'Uncommon',
        'description': 'Internet Computer canister with infinite scalability'
    },
    'POLY': {
        'symbol': '💎',
        'color_scheme': ['#00a7d4', '#0066ff', '#4fc3f7'],
        'effects': ['diamond_sparkles', 'poly_fractals', 'premium_shimmer'],
        'rarity': 'Rare',
        'description': 'Premium Polyglot canister with diamond-tier quality'
    },
    'NEXUS': {
        'symbol': '🌟',
        'color_scheme': ['#00ff88', '#00d4aa', '#4ade80'],
        'effects': ['nexus_portal', 'universal_connection', 'legendary_aura'],
        'rarity': 'Legendary',
        'description': 'Ultimate NEXUS canister connecting all blockchains'
    }
}

class NEXUSOrdinalsGenerator:
    def __init__(self):
        self.generated_nfts = []
        self.metadata_collection = []
        
    def generate_single_nft(self, token_id):
        """Generate a single NFT with randomized traits"""
        
        # Choose character type (50/50 split)
        is_parrot = random.choice([True, False])
        
        if is_parrot:
            character = random.choice(PARROT_TYPES)
            character_type = 'Parrot'
        else:
            character = random.choice(CONFUCIUS_TYPES)
            character_type = 'Confucius'
            
        # Select blockchain canister based on rarity weights
        canister_type = random.choices(
            list(RARITY_WEIGHTS.keys()),
            weights=list(RARITY_WEIGHTS.values()),
            k=1
        )[0]
        
        canister_info = CANISTER_TYPES_DEF[canister_type]
        
        # Determine special holding style for Confucius
        if character_type == 'Confucius':
            holding_styles = ['single_hold', 'dual_balance', 'stack_three', 'orbital_float']
            holding_weights = [0.60, 0.25, 0.12, 0.03]  # Rarity-based
            holding_style = random.choices(holding_styles, weights=holding_weights)[0]
        else:
            holding_style = 'companion_perch'  # Parrots perch with canisters
            
        # Calculate rarity score
        base_rarity = character['rarity_modifier']
        canister_rarity = 1.0
        if canister_info['rarity'] == 'Uncommon':
            canister_rarity = 1.2
        elif canister_info['rarity'] == 'Rare': 
            canister_rarity = 1.5
        elif canister_info['rarity'] == 'Legendary':
            canister_rarity = 2.0
            
        holding_rarity = 1.0
        if character_type == 'Confucius':
            if holding_style == 'dual_balance':
                holding_rarity = 1.3
            elif holding_style == 'stack_three':
                holding_rarity = 1.8
            elif holding_style == 'orbital_float':
                holding_rarity = 2.5
                
        total_rarity_score = base_rarity * canister_rarity * holding_rarity
        
        # Generate Confucius wisdom quote
        wisdom_quotes = [
            f"True DeFi wisdom flows through the {canister_type} canister",
            f"The superior trader masters all blockchains, starting with {canister_type}",
            f"In {canister_type} we trust, in NEXUS we unite",
            f"Patience in {canister_type} yields infinite rewards",
            f"The wise hodler knows {canister_type} is eternal"
        ]
        
        nft_metadata = {
            'token_id': token_id,
            'name': f"NEXUS ORDINALS #{token_id:04d}",
            'description': f"{character['name']} wielding the power of {canister_type}",
            'character_type': character_type,
            'character_name': character['name'],
            'character_description': character['description'],
            'canister_type': canister_type,
            'canister_symbol': canister_info['symbol'],
            'canister_rarity': canister_info['rarity'],
            'canister_description': canister_info['description'],
            'holding_style': holding_style,
            'rarity_score': round(total_rarity_score, 2),
            'special_effects': character['special_effects'] + canister_info['effects'],
            'color_palette': canister_info['color_scheme'],
            'wisdom_quote': random.choice(wisdom_quotes) if character_type == 'Confucius' else None,
            'generation_timestamp': datetime.now().isoformat(),
            'blockchain_compatibility': ['IC', 'Bitcoin', 'Ethereum', 'All_34_Chains'],
            'utility_features': [
                'NEXUS_STABLE_Staking',
                'Cross_Chain_Bridge', 
                'Governance_Voting',
                'Exclusive_Access'
            ]
        }
        
        return nft_metadata
        
    def generate_collection(self, size=1000):
        """Generate the full collection"""
        print(f"🚀 Generating NEXUS ORDINALS Collection ({size} pieces)...")
        
        for token_id in range(1, size + 1):
            nft = self.generate_single_nft(token_id)
            self.metadata_collection.append(nft)
            
            if token_id % 100 == 0:
                print(f"Generated {token_id}/{size} NFTs...")
                
        print("✅ Collection generation complete!")
        return self.metadata_collection
        
    def save_metadata(self, output_dir="metadata"):
        """Save all metadata to JSON files"""
        os.makedirs(output_dir, exist_ok=True)
        
        # Save individual metadata files
        for nft in self.metadata_collection:
            filename = f"{output_dir}/nexus_ordinal_{nft['token_id']:04d}.json"
            with open(filename, 'w') as f:
                json.dump(nft, f, indent=2)
                
        # Save collection summary
        collection_summary = {
            'collection_name': 'NEXUS ORDINALS - AI Parrots & Confucius Canisters',
            'total_supply': len(self.metadata_collection),
            'generation_date': datetime.now().isoformat(),
            'character_distribution': self.get_character_distribution(),
            'rarity_distribution': self.get_rarity_distribution(),
            'canister_distribution': self.get_canister_distribution()
        }
        
        with open(f"{output_dir}/collection_summary.json", 'w') as f:
            json.dump(collection_summary, f, indent=2)
            
        print(f"💾 Metadata saved to {output_dir}/ directory")
        
    def get_character_distribution(self):
        """Analyze character type distribution"""
        distribution = {}
        for nft in self.metadata_collection:
            char_name = nft['character_name']
            distribution[char_name] = distribution.get(char_name, 0) + 1
        return distribution
        
    def get_rarity_distribution(self):
        """Analyze rarity score distribution"""
        scores = [nft['rarity_score'] for nft in self.metadata_collection]
        return {
            'min_rarity': min(scores),
            'max_rarity': max(scores),
            'average_rarity': sum(scores) / len(scores),
            'legendary_count': len([s for s in scores if s >= 5.0])
        }
        
    def get_canister_distribution(self):
        """Analyze canister type distribution"""
        distribution = {}
        for nft in self.metadata_collection:
            canister = nft['canister_type']
            distribution[canister] = distribution.get(canister, 0) + 1
        return distribution

def main():
    """Main generation function"""
    print("🦜 NEXUS ORDINALS Generator Starting...")
    
    # Create generator instance
    generator = NEXUSOrdinalsGenerator()
    
    # Generate collection (start with 100 for testing)
    collection = generator.generate_collection(100)
    
    # Save metadata
    generator.save_metadata()
    
    # Print summary
    print("\n📊 Generation Summary:")
    print(f"Total NFTs: {len(collection)}")
    print(f"Character Distribution: {generator.get_character_distribution()}")
    print(f"Rarity Stats: {generator.get_rarity_distribution()}")
    print(f"Canister Distribution: {generator.get_canister_distribution()}")
    
    print("\n🌟 NEXUS ORDINALS Collection Ready for Minting!")

if __name__ == "__main__":
    main()
