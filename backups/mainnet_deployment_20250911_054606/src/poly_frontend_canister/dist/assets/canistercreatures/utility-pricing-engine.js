// 🎯 CANISTERCREATURES UTILITY-DRIVEN PRICING ENGINE
// Premium pricing justified by ecosystem royalties and business utility

class UtilityCanisterCreaturesPricing {
    constructor() {
        this.collectionSize = 500;
        
        // 💰 ECOSYSTEM ROYALTY PROJECTIONS (Annual)
        this.ecosystemRoyalties = {
            domainSales: 250000,      // $250k from 29 TLD domain sales
            dexTrading: 36000,        // $36k from multi-chain DEX aggregator
            nftMarketplace: 300000,   // $300k from ordinals marketplace
            aiServices: 180000,       // $180k from AI trading tools
            total: 766000            // $766k total annual royalties
        };
        
        this.royaltiesPerNFT = this.ecosystemRoyalties.total / this.collectionSize; // $1,532 per NFT
        
        // 🏆 UTILITY-BASED PRICING TIERS
        this.utilityPricing = {
            Common: {
                count: 300,
                royaltyMultiplier: 0.8,    // 80% of base royalties
                annualYield: this.royaltiesPerNFT * 0.8,  // $1,226
                targetROI: 0.15,           // 15% ROI expectation
                basePrice: (this.royaltiesPerNFT * 0.8) / 0.15,  // $8,171
                btcPrice: 0.1257,          // At $65k BTC
                priceFloor: 0.08,          // Conservative floor
                priceCeiling: 0.20         // Growth ceiling
            },
            
            Rare: {
                count: 125,
                royaltyMultiplier: 1.2,    // 120% of base royalties  
                annualYield: this.royaltiesPerNFT * 1.2,  // $1,838
                targetROI: 0.12,           // 12% ROI (premium assets)
                basePrice: (this.royaltiesPerNFT * 1.2) / 0.12,  // $15,320
                btcPrice: 0.2357,          // At $65k BTC
                priceFloor: 0.18,          // Premium floor
                priceCeiling: 0.35         // Premium ceiling
            },
            
            Epic: {
                count: 60,
                royaltyMultiplier: 1.8,    // 180% of base royalties
                annualYield: this.royaltiesPerNFT * 1.8,  // $2,758
                targetROI: 0.10,           // 10% ROI (luxury assets)
                basePrice: (this.royaltiesPerNFT * 1.8) / 0.10,  // $27,576
                btcPrice: 0.4242,          // At $65k BTC
                priceFloor: 0.32,          // Luxury floor
                priceCeiling: 0.65         // Luxury ceiling
            },
            
            Legendary: {
                count: 15,
                royaltyMultiplier: 3.0,    // 300% of base royalties
                annualYield: this.royaltiesPerNFT * 3.0,  // $4,596
                targetROI: 0.08,           // 8% ROI (ultra premium)
                basePrice: (this.royaltiesPerNFT * 3.0) / 0.08,  // $57,450
                btcPrice: 0.8838,          // At $65k BTC
                priceFloor: 0.65,          // Ultra premium floor
                priceCeiling: 1.5          // Ultra premium ceiling
            }
        };
        
        // 🚀 ECOSYSTEM GROWTH MULTIPLIERS
        this.growthProjections = {
            year1: 1.0,     // Current baseline
            year2: 1.4,     // 40% ecosystem growth
            year3: 2.0,     // 100% ecosystem growth
            year5: 3.5      // 250% ecosystem growth
        };
        
        // 🎯 TRAIT RARITY MAPPING (from real collection data)
        this.realTraitData = {
            Creature: {
                'Bull': { count: 251, rarity: 0.502, utilityBonus: 1.05 },  // Bulls slightly more aggressive = +5%
                'Bear': { count: 249, rarity: 0.498, utilityBonus: 1.0 }
            },
            
            Color: {
                'Golden': { count: 33, rarity: 0.066, utilityBonus: 1.25 },   // Premium metals = wealth
                'Vanilla': { count: 38, rarity: 0.076, utilityBonus: 1.20 },
                'Silver': { count: 40, rarity: 0.080, utilityBonus: 1.18 },
                'Copper': { count: 40, rarity: 0.080, utilityBonus: 1.15 },
                'Brown': { count: 41, rarity: 0.082, utilityBonus: 1.12 },
                'Onyx': { count: 41, rarity: 0.082, utilityBonus: 1.10 },
                'Emerald': { count: 43, rarity: 0.086, utilityBonus: 1.08 },
                'Crimson': { count: 43, rarity: 0.086, utilityBonus: 1.06 },
                'Sapphire': { count: 43, rarity: 0.086, utilityBonus: 1.05 },
                'Mahogany': { count: 45, rarity: 0.090, utilityBonus: 1.03 },
                'Chocolate': { count: 46, rarity: 0.092, utilityBonus: 1.02 },
                'Black': { count: 47, rarity: 0.094, utilityBonus: 1.0 }
            },
            
            Outfit: {
                'Trader': { count: 35, rarity: 0.070, utilityBonus: 1.35 },     // Financial expertise = premium royalties
                'Business': { count: 37, rarity: 0.074, utilityBonus: 1.30 },   // Corporate connections
                'Futuristic': { count: 34, rarity: 0.068, utilityBonus: 1.25 }, // Tech innovation
                'Royal': { count: 38, rarity: 0.076, utilityBonus: 1.22 },      // Elite status
                'Cyberpunk': { count: 39, rarity: 0.078, utilityBonus: 1.18 },  // Crypto culture
                'Military': { count: 43, rarity: 0.086, utilityBonus: 1.15 },   // Strategic advantage
                'Ninja': { count: 43, rarity: 0.086, utilityBonus: 1.12 },      // Stealth operations
                'Punk': { count: 42, rarity: 0.084, utilityBonus: 1.10 },       // Rebel advantage
                'Steampunk': { count: 43, rarity: 0.086, utilityBonus: 1.08 },  // Innovation bonus
                'Retro': { count: 44, rarity: 0.088, utilityBonus: 1.05 },      // Classic value
                'Casual': { count: 47, rarity: 0.094, utilityBonus: 1.02 },     // Standard utility
                'Wizard': { count: 55, rarity: 0.110, utilityBonus: 1.0 }       // Baseline
            },
            
            'Canister Token': {
                'ckBTC': { count: 68, rarity: 0.136, utilityBonus: 1.30 },    // Bitcoin premium
                'ckUSDC': { count: 76, rarity: 0.152, utilityBonus: 1.22 },   // Stable wealth
                'ckETH': { count: 84, rarity: 0.168, utilityBonus: 1.18 },    // DeFi power
                'ckSOL': { count: 84, rarity: 0.168, utilityBonus: 1.15 },    // High performance
                'ICP': { count: 87, rarity: 0.174, utilityBonus: 1.10 },      // Native ecosystem
                'POLY': { count: 101, rarity: 0.202, utilityBonus: 1.05 }     // Platform token
            },
            
            Background: {
                'BullMarket': { count: 37, rarity: 0.074, utilityBonus: 1.35 },      // Peak performance
                'DeFiLab': { count: 43, rarity: 0.086, utilityBonus: 1.28 },         // Innovation hub
                'TradingFloor': { count: 46, rarity: 0.092, utilityBonus: 1.25 },    // Financial center
                'QuantumVault': { count: 50, rarity: 0.100, utilityBonus: 1.22 },    // Security premium
                'Space': { count: 44, rarity: 0.088, utilityBonus: 1.20 },           // Infinite potential
                'Galaxy': { count: 49, rarity: 0.098, utilityBonus: 1.18 },          // Cosmic scale
                'CryptoCity': { count: 54, rarity: 0.108, utilityBonus: 1.15 },      // Digital economy
                'BearMarket': { count: 54, rarity: 0.108, utilityBonus: 1.12 },      // Survival skills
                'Nebula': { count: 57, rarity: 0.114, utilityBonus: 1.08 },          // Star formation
                'BlockchainGrid': { count: 66, rarity: 0.132, utilityBonus: 1.05 }   // Technical foundation
            }
        };
        
        this.initializeUtilityEngine();
    }
    
    initializeUtilityEngine() {
        console.log('🎯 CanisterCreatures UTILITY Pricing Engine Loaded');
        console.log('💰 Annual Ecosystem Royalties: $' + this.ecosystemRoyalties.total.toLocaleString());
        console.log('💎 Royalties Per NFT: $' + this.royaltiesPerNFT.toLocaleString());
        console.log('🚀 Pricing Based on BUSINESS VALUE, not speculation');
    }
    
    // 💰 CALCULATE UTILITY-BASED PRICE
    calculateUtilityPrice(nftMetadata) {
        let pricing = {
            baseUtilityValue: 0,
            traitBonuses: [],
            rarityTier: 'Common',
            annualRoyalties: 0,
            purchasePrice: 0,
            btcPrice: 0,
            roi: 0,
            growthProjection: {},
            justification: []
        };
        
        // Determine rarity tier from metadata
        const rarityAttr = nftMetadata.attributes?.find(attr => attr.trait_type === 'Rarity');
        pricing.rarityTier = rarityAttr ? rarityAttr.value : 'Common';
        
        // Get base utility pricing for tier
        const tierData = this.utilityPricing[pricing.rarityTier];
        pricing.baseUtilityValue = tierData.basePrice;
        pricing.annualRoyalties = tierData.annualYield;
        pricing.roi = tierData.targetROI;
        
        // Calculate trait utility bonuses
        let utilityMultiplier = 1.0;
        
        if (nftMetadata.attributes) {
            nftMetadata.attributes.forEach(attribute => {
                const traitType = attribute.trait_type;
                const traitValue = attribute.value;
                
                if (this.realTraitData[traitType] && this.realTraitData[traitType][traitValue]) {
                    const traitData = this.realTraitData[traitType][traitValue];
                    const bonus = traitData.utilityBonus;
                    
                    utilityMultiplier *= bonus;
                    
                    pricing.traitBonuses.push({
                        trait: `${traitType}: ${traitValue}`,
                        rarity: `${(traitData.rarity * 100).toFixed(1)}%`,
                        utilityBonus: `${((bonus - 1) * 100).toFixed(1)}%`,
                        count: `${traitData.count}/500`
                    });
                }
            });
        }
        
        // Apply trait bonuses to pricing
        pricing.purchasePrice = pricing.baseUtilityValue * utilityMultiplier;
        pricing.annualRoyalties = tierData.annualYield * utilityMultiplier;
        pricing.btcPrice = pricing.purchasePrice / 65000; // Convert to BTC
        
        // Ensure within tier boundaries
        const minPrice = tierData.priceFloor * 65000;
        const maxPrice = tierData.priceCeiling * 65000;
        pricing.purchasePrice = Math.max(minPrice, Math.min(maxPrice, pricing.purchasePrice));
        pricing.btcPrice = pricing.purchasePrice / 65000;
        
        // Growth projections
        Object.entries(this.growthProjections).forEach(([year, multiplier]) => {
            pricing.growthProjection[year] = {
                royalties: pricing.annualRoyalties * multiplier,
                value: pricing.purchasePrice * multiplier,
                roi: ((pricing.annualRoyalties * multiplier) / pricing.purchasePrice * 100).toFixed(1) + '%'
            };
        });
        
        // Build justification
        pricing.justification = [
            `Revenue-generating NFT with ${pricing.rarityTier} tier royalties`,
            `Annual passive income: $${pricing.annualRoyalties.toLocaleString()}`,
            `Target ROI: ${(pricing.roi * 100)}% annually`,
            `Diversified across 4 revenue streams`,
            `Limited supply: Only ${tierData.count} ${pricing.rarityTier} tier NFTs`,
            `Utility traits provide ${((utilityMultiplier - 1) * 100).toFixed(1)}% bonus`
        ];
        
        return pricing;
    }
    
    // 📊 GENERATE UTILITY PRICING REPORT
    generateUtilityReport() {
        console.log('\n🎯 CANISTERCREATURES UTILITY PRICING REPORT');
        console.log('═══════════════════════════════════════════════════');
        
        // Ecosystem overview
        console.log('\n💰 ECOSYSTEM REVENUE SOURCES:');
        Object.entries(this.ecosystemRoyalties).forEach(([source, amount]) => {
            if (source !== 'total') {
                const percentage = ((amount / this.ecosystemRoyalties.total) * 100).toFixed(1);
                console.log(`   ${source}: $${amount.toLocaleString()} (${percentage}%)`);
            }
        });
        
        // Pricing tiers
        console.log('\n🏆 UTILITY-BASED PRICING TIERS:');
        Object.entries(this.utilityPricing).forEach(([tier, data]) => {
            console.log(`\n   ${tier.toUpperCase()} TIER (${data.count} NFTs):`);
            console.log(`      Price Range: ${data.priceFloor} - ${data.priceCeiling} BTC`);
            console.log(`      Annual Yield: $${data.annualYield.toLocaleString()}`);
            console.log(`      Target ROI: ${(data.targetROI * 100)}%`);
        });
        
        // Investment comparison
        console.log('\n📈 INVESTMENT COMPARISON:');
        console.log('   Traditional Assets:');
        console.log('      S&P 500: ~10% annually (no utility)');
        console.log('      Real Estate: ~8-12% annually');
        console.log('      Bonds: ~3-5% annually');
        console.log('   CanisterCreatures:');
        console.log('      ROI: 8-15% + ecosystem growth');
        console.log('      Utility: Multi-platform revenue sharing');
        console.log('      Scarcity: Limited to 500 total supply');
        
        console.log('\n🚀 KEY DIFFERENTIATORS:');
        console.log('   ❤️  Revenue-generating utility NFTs');
        console.log('   💎 Passive income through ecosystem royalties');
        console.log('   🌐 Exposure to growing DeFi/Web3 ecosystem');
        console.log('   🔒 Limited supply with real business backing');
        console.log('   📈 Growth potential tied to platform success');
    }
}

// 🚀 INITIALIZE UTILITY PRICING ENGINE
if (typeof window !== 'undefined') {
    window.UtilityCanisterCreaturesPricing = new UtilityCanisterCreaturesPricing();
    console.log('🎯 Utility-Based CanisterCreatures Pricing Engine Ready');
}

// Export for Node.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = UtilityCanisterCreaturesPricing;
}
