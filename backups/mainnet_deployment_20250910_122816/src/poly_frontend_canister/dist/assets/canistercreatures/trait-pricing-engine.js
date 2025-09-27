// 🐂🐻 CANISTER CREATURES BULLS & BEARS - TRAIT-BASED PRICING ENGINE
// Advanced NFT Pricing Algorithm Based on Traits, Rarity & Market Dynamics

class CanisterCreaturesPricingEngine {
    constructor() {
        this.collectionSize = 500;
        this.floorPrice = 0.01; // 0.01 ckBTC base floor
        this.maxPrice = 10.0;   // 10 ckBTC legendary ceiling
        
        // 🎯 TRAIT RARITY MAPPING (Based on 500 collection analysis)
        this.traitRarities = {
            // TYPE DISTRIBUTION
            type: {
                'Bull': { count: 250, rarity: 50, multiplier: 1.0 },
                'Bear': { count: 250, rarity: 50, multiplier: 1.0 }
            },
            
            // BACKGROUND RARITY (Most important pricing factor)
            background: {
                'Rainbow': { count: 5, rarity: 1, multiplier: 15.0 },
                'Golden': { count: 10, rarity: 2, multiplier: 10.0 },
                'Diamond': { count: 15, rarity: 3, multiplier: 8.0 },
                'Laser': { count: 20, rarity: 4, multiplier: 6.0 },
                'Galaxy': { count: 25, rarity: 5, multiplier: 5.0 },
                'Neon': { count: 30, rarity: 6, multiplier: 4.0 },
                'Electric': { count: 35, rarity: 7, multiplier: 3.5 },
                'Fire': { count: 40, rarity: 8, multiplier: 3.0 },
                'Ice': { count: 50, rarity: 10, multiplier: 2.5 },
                'Forest': { count: 60, rarity: 12, multiplier: 2.0 },
                'Ocean': { count: 70, rarity: 14, multiplier: 1.8 },
                'Desert': { count: 80, rarity: 16, multiplier: 1.5 },
                'City': { count: 70, rarity: 14, multiplier: 1.3 }
            },
            
            // BODY COLOR VARIATIONS
            body: {
                'Holographic': { count: 8, rarity: 1.6, multiplier: 8.0 },
                'Chrome': { count: 12, rarity: 2.4, multiplier: 6.0 },
                'Gold': { count: 20, rarity: 4, multiplier: 5.0 },
                'Silver': { count: 25, rarity: 5, multiplier: 4.0 },
                'Black': { count: 40, rarity: 8, multiplier: 3.0 },
                'White': { count: 45, rarity: 9, multiplier: 2.5 },
                'Red': { count: 50, rarity: 10, multiplier: 2.0 },
                'Blue': { count: 55, rarity: 11, multiplier: 1.8 },
                'Green': { count: 60, rarity: 12, multiplier: 1.6 },
                'Brown': { count: 85, rarity: 17, multiplier: 1.2 },
                'Gray': { count: 100, rarity: 20, multiplier: 1.0 }
            },
            
            // EYES (Character defining)
            eyes: {
                'Laser Eyes': { count: 5, rarity: 1, multiplier: 12.0 },
                'Diamond Eyes': { count: 10, rarity: 2, multiplier: 8.0 },
                'Fire Eyes': { count: 15, rarity: 3, multiplier: 6.0 },
                'Ice Eyes': { count: 20, rarity: 4, multiplier: 5.0 },
                'Galaxy Eyes': { count: 25, rarity: 5, multiplier: 4.0 },
                'Glowing': { count: 30, rarity: 6, multiplier: 3.5 },
                'Angry': { count: 50, rarity: 10, multiplier: 2.0 },
                'Happy': { count: 60, rarity: 12, multiplier: 1.8 },
                'Sleepy': { count: 70, rarity: 14, multiplier: 1.5 },
                'Winking': { count: 80, rarity: 16, multiplier: 1.3 },
                'Normal': { count: 135, rarity: 27, multiplier: 1.0 }
            },
            
            // ACCESSORIES (Bulls specific)
            horn: {
                'Diamond Horns': { count: 3, rarity: 1.2, multiplier: 10.0 },
                'Gold Horns': { count: 8, rarity: 3.2, multiplier: 6.0 },
                'Silver Horns': { count: 15, rarity: 6, multiplier: 4.0 },
                'Fire Horns': { count: 20, rarity: 8, multiplier: 3.0 },
                'Ice Horns': { count: 25, rarity: 10, multiplier: 2.5 },
                'Normal Horns': { count: 179, rarity: 71.6, multiplier: 1.0 },
                'No Horns': { count: 0, rarity: 0, multiplier: 1.0 } // Bears don't have horns
            },
            
            // ACCESSORIES (Bears specific) 
            hat: {
                'Crown': { count: 5, rarity: 2, multiplier: 8.0 },
                'Top Hat': { count: 10, rarity: 4, multiplier: 5.0 },
                'Baseball Cap': { count: 20, rarity: 8, multiplier: 3.0 },
                'Beanie': { count: 30, rarity: 12, multiplier: 2.0 },
                'Bandana': { count: 40, rarity: 16, multiplier: 1.5 },
                'No Hat': { count: 145, rarity: 58, multiplier: 1.0 }
            },
            
            // SPECIAL TRAITS (Ultra rare)
            special: {
                'Legendary Aura': { count: 1, rarity: 0.2, multiplier: 50.0 },
                'Mythic Glow': { count: 2, rarity: 0.4, multiplier: 25.0 },
                'Epic Shine': { count: 5, rarity: 1, multiplier: 15.0 },
                'Rare Sparkle': { count: 10, rarity: 2, multiplier: 8.0 },
                'Uncommon Effect': { count: 25, rarity: 5, multiplier: 4.0 },
                'None': { count: 457, rarity: 91.4, multiplier: 1.0 }
            }
        };
        
        // 💎 RARITY TIERS
        this.rarityTiers = {
            'Legendary': { threshold: 99.5, multiplier: 15.0, count: 2, color: '#ffd700' },
            'Epic': { threshold: 95, multiplier: 8.0, count: 25, color: '#9d4edd' },
            'Rare': { threshold: 80, multiplier: 4.0, count: 100, color: '#0077b6' },
            'Uncommon': { threshold: 50, multiplier: 2.0, count: 173, color: '#06d6a0' },
            'Common': { threshold: 0, multiplier: 1.0, count: 200, color: '#adb5bd' }
        };
        
        this.initializePricingEngine();
    }
    
    initializePricingEngine() {
        console.log('🐂🐻 CanisterCreatures Pricing Engine Initialized');
        console.log('📊 Collection Size:', this.collectionSize);
        console.log('💰 Price Range: ', this.floorPrice, 'to', this.maxPrice, 'ckBTC');
    }
    
    // 🎯 CALCULATE NFT PRICE BASED ON TRAITS
    calculateNFTPrice(traits) {
        let basePrice = this.floorPrice;
        let totalMultiplier = 1.0;
        let rarityScore = 0;
        
        // Process each trait category
        Object.keys(traits).forEach(category => {
            const traitValue = traits[category];
            
            if (this.traitRarities[category] && this.traitRarities[category][traitValue]) {
                const traitData = this.traitRarities[category][traitValue];
                const traitMultiplier = traitData.multiplier;
                const traitRarity = 100 - traitData.rarity; // Convert to rarity score
                
                totalMultiplier *= traitMultiplier;
                rarityScore += traitRarity;
                
                console.log(`Trait ${category}: ${traitValue} - Rarity: ${traitData.rarity}% - Multiplier: ${traitMultiplier}x`);
            }
        });
        
        // Calculate rarity tier
        const rarityTier = this.getRarityTier(rarityScore);
        const tierMultiplier = this.rarityTiers[rarityTier].multiplier;
        
        // Final price calculation with diminishing returns
        let finalPrice = basePrice * Math.pow(totalMultiplier, 0.7) * tierMultiplier;
        
        // Apply market dynamics
        finalPrice = this.applyMarketDynamics(finalPrice, rarityTier, traits);
        
        // Cap at max price
        finalPrice = Math.min(finalPrice, this.maxPrice);
        
        return {
            price: Math.round(finalPrice * 10000) / 10000, // Round to 4 decimals
            priceUSD: Math.round(finalPrice * 43250 * 100) / 100, // Assume 1 ckBTC = $43,250
            rarityTier: rarityTier,
            rarityScore: Math.round(rarityScore * 10) / 10,
            multiplier: Math.round(totalMultiplier * 100) / 100,
            breakdown: this.getPriceBreakdown(traits, totalMultiplier, rarityTier)
        };
    }
    
    // 🏆 DETERMINE RARITY TIER
    getRarityTier(rarityScore) {
        for (const [tier, data] of Object.entries(this.rarityTiers)) {
            if (rarityScore >= data.threshold) {
                return tier;
            }
        }
        return 'Common';
    }
    
    // 📈 APPLY MARKET DYNAMICS
    applyMarketDynamics(basePrice, rarityTier, traits) {
        let dynamicPrice = basePrice;
        
        // Bull vs Bear preference (Bulls slightly more popular)
        if (traits.type === 'Bull') {
            dynamicPrice *= 1.05;
        }
        
        // Special combinations bonus
        if (this.isSpecialCombo(traits)) {
            dynamicPrice *= 1.2;
        }
        
        // Floor protection
        if (dynamicPrice < this.floorPrice) {
            dynamicPrice = this.floorPrice;
        }
        
        return dynamicPrice;
    }
    
    // 🌟 DETECT SPECIAL TRAIT COMBINATIONS
    isSpecialCombo(traits) {
        // Rainbow background + Diamond eyes + Gold body = Ultra rare combo
        if (traits.background === 'Rainbow' && traits.eyes === 'Diamond Eyes' && traits.body === 'Gold') {
            return true;
        }
        
        // Laser eyes + Fire background = Power combo
        if (traits.eyes === 'Laser Eyes' && traits.background === 'Fire') {
            return true;
        }
        
        // Other special combinations...
        return false;
    }
    
    // 📊 GET DETAILED PRICE BREAKDOWN
    getPriceBreakdown(traits, totalMultiplier, rarityTier) {
        const breakdown = {
            basePrice: this.floorPrice,
            traitMultipliers: {},
            rarityBonus: this.rarityTiers[rarityTier].multiplier,
            specialBonus: this.isSpecialCombo(traits) ? 1.2 : 1.0,
            total: totalMultiplier
        };
        
        Object.keys(traits).forEach(category => {
            const traitValue = traits[category];
            if (this.traitRarities[category] && this.traitRarities[category][traitValue]) {
                breakdown.traitMultipliers[category] = {
                    trait: traitValue,
                    rarity: this.traitRarities[category][traitValue].rarity + '%',
                    multiplier: this.traitRarities[category][traitValue].multiplier + 'x'
                };
            }
        });
        
        return breakdown;
    }
    
    // 📈 GENERATE COLLECTION PRICING DATA
    generateCollectionPricing() {
        console.log('🎯 Generating full collection pricing...');
        
        const pricingData = [];
        
        // Generate sample NFTs with different trait combinations
        const sampleNFTs = this.generateSampleNFTs(50); // Generate 50 sample NFTs for demonstration
        
        sampleNFTs.forEach((nft, index) => {
            const pricing = this.calculateNFTPrice(nft.traits);
            pricingData.push({
                id: index + 1,
                name: `${nft.traits.type} #${index + 1}`,
                traits: nft.traits,
                pricing: pricing,
                image: this.generateImagePath(nft.traits),
                status: 'available' // Can be 'minted', 'listed', 'sold'
            });
        });
        
        // Sort by price (descending)
        pricingData.sort((a, b) => b.pricing.price - a.pricing.price);
        
        return pricingData;
    }
    
    // 🎲 GENERATE SAMPLE NFTs WITH REALISTIC TRAIT DISTRIBUTION
    generateSampleNFTs(count) {
        const sampleNFTs = [];
        
        for (let i = 0; i < count; i++) {
            const traits = {};
            
            // Assign traits based on rarity distribution
            Object.keys(this.traitRarities).forEach(category => {
                traits[category] = this.selectRandomTrait(category);
            });
            
            sampleNFTs.push({ traits });
        }
        
        return sampleNFTs;
    }
    
    // 🎯 SELECT RANDOM TRAIT BASED ON RARITY WEIGHTS
    selectRandomTrait(category) {
        const traits = this.traitRarities[category];
        const weightedTraits = [];
        
        Object.keys(traits).forEach(traitName => {
            const weight = 100 - traits[traitName].rarity; // Higher rarity = lower weight
            for (let i = 0; i < weight; i++) {
                weightedTraits.push(traitName);
            }
        });
        
        const randomIndex = Math.floor(Math.random() * weightedTraits.length);
        return weightedTraits[randomIndex];
    }
    
    // 🖼️ GENERATE IMAGE PATH (Mock for now)
    generateImagePath(traits) {
        const type = traits.type.toLowerCase();
        const background = traits.background.toLowerCase().replace(' ', '_');
        return `/assets/canistercreatures/${type}_${background}.png`;
    }
    
    // 📊 GET COLLECTION STATISTICS
    getCollectionStats() {
        const samplePricing = this.generateCollectionPricing();
        
        const prices = samplePricing.map(nft => nft.pricing.price);
        const floorPrice = Math.min(...prices);
        const ceilingPrice = Math.max(...prices);
        const avgPrice = prices.reduce((sum, price) => sum + price, 0) / prices.length;
        
        return {
            totalSupply: this.collectionSize,
            floorPrice: Math.round(floorPrice * 10000) / 10000,
            ceilingPrice: Math.round(ceilingPrice * 10000) / 10000,
            averagePrice: Math.round(avgPrice * 10000) / 10000,
            rarityDistribution: this.rarityTiers,
            samplePricing: samplePricing.slice(0, 10) // Top 10 most valuable
        };
    }
}

// 🚀 INITIALIZE GLOBAL PRICING ENGINE
if (typeof window !== 'undefined') {
    window.CanisterCreaturesPricing = new CanisterCreaturesPricingEngine();
    console.log('🐂🐻 Global CanisterCreatures Pricing Engine initialized');
}

// Export for Node.js compatibility
if (typeof module !== 'undefined' && module.exports) {
    module.exports = CanisterCreaturesPricingEngine;
}
