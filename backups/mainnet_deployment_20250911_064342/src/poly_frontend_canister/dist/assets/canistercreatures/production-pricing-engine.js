// 🐂🐻 CANISTER CREATURES BULLS & BEARS - PRODUCTION PRICING ENGINE
// Based on REAL trait distribution analysis of all 500 NFTs

class ProductionCanisterCreaturesPricing {
    constructor() {
        this.collectionSize = 500;
        this.baseFloorPrice = 0.003; // 0.003 ckBTC minimum (Phase 1 Conservative Launch)
        this.legendaryPrice = 2.0;   // 2.0 ckBTC legendary ceiling (Phase 1 Conservative Launch)
        
        // 🎯 REAL TRAIT DISTRIBUTION (analyzed from all 500 metadata files)
        this.realTraitData = {
            // CREATURE DISTRIBUTION (perfectly balanced)
            Creature: {
                'Bull': { count: 251, rarity: 0.502, baseMultiplier: 1.0 },
                'Bear': { count: 249, rarity: 0.498, baseMultiplier: 1.0 }
            },
            
            // COLOR RARITY (actual distribution from collection)
            Color: {
                'Golden': { count: 33, rarity: 0.066, baseMultiplier: 4.2 },     // Ultra rare
                'Vanilla': { count: 38, rarity: 0.076, baseMultiplier: 3.8 },    // Very rare
                'Silver': { count: 40, rarity: 0.080, baseMultiplier: 3.5 },     // Very rare
                'Copper': { count: 40, rarity: 0.080, baseMultiplier: 3.3 },     // Very rare
                'Brown': { count: 41, rarity: 0.082, baseMultiplier: 3.1 },      // Rare
                'Onyx': { count: 41, rarity: 0.082, baseMultiplier: 3.0 },       // Rare
                'Emerald': { count: 43, rarity: 0.086, baseMultiplier: 2.8 },    // Rare
                'Crimson': { count: 43, rarity: 0.086, baseMultiplier: 2.7 },    // Rare
                'Sapphire': { count: 43, rarity: 0.086, baseMultiplier: 2.6 },   // Rare
                'Mahogany': { count: 45, rarity: 0.090, baseMultiplier: 2.4 },   // Uncommon
                'Chocolate': { count: 46, rarity: 0.092, baseMultiplier: 2.2 },  // Uncommon
                'Black': { count: 47, rarity: 0.094, baseMultiplier: 2.0 }       // Uncommon
            },
            
            // OUTFIT RARITY (professional attire commands premium)
            Outfit: {
                'Futuristic': { count: 34, rarity: 0.068, baseMultiplier: 4.5 }, // Ultra rare tech
                'Trader': { count: 35, rarity: 0.070, baseMultiplier: 4.3 },     // Financial elite
                'Business': { count: 37, rarity: 0.074, baseMultiplier: 4.0 },   // Corporate power
                'Royal': { count: 38, rarity: 0.076, baseMultiplier: 3.8 },      // Nobility
                'Cyberpunk': { count: 39, rarity: 0.078, baseMultiplier: 3.5 },  // Tech rebel
                'Punk': { count: 42, rarity: 0.084, baseMultiplier: 3.2 },       // Counter-culture
                'Military': { count: 43, rarity: 0.086, baseMultiplier: 3.0 },   // Authority
                'Ninja': { count: 43, rarity: 0.086, baseMultiplier: 2.8 },      // Stealth
                'Steampunk': { count: 43, rarity: 0.086, baseMultiplier: 2.6 },  // Victorian tech
                'Retro': { count: 44, rarity: 0.088, baseMultiplier: 2.4 },      // Vintage
                'Casual': { count: 47, rarity: 0.094, baseMultiplier: 2.0 },     // Everyday
                'Wizard': { count: 55, rarity: 0.110, baseMultiplier: 1.8 }      // Mystical
            },
            
            // STANCE POWER (attitude affects value)
            Stance: {
                'Alert': { count: 26, rarity: 0.052, baseMultiplier: 4.8 },      // Ultra focused
                'Power Pose': { count: 30, rarity: 0.060, baseMultiplier: 4.5 }, // Dominant
                'Waving': { count: 33, rarity: 0.066, baseMultiplier: 4.2 },     // Friendly leader
                'Relaxed': { count: 40, rarity: 0.080, baseMultiplier: 3.8 },    // Confident
                'Thinking': { count: 42, rarity: 0.084, baseMultiplier: 3.5 },   // Strategic
                'Flexing': { count: 44, rarity: 0.088, baseMultiplier: 3.2 },    // Showing strength
                'Standing': { count: 44, rarity: 0.088, baseMultiplier: 3.0 },   // Steady
                'Leaning': { count: 46, rarity: 0.092, baseMultiplier: 2.8 },    // Casual power
                'Sitting': { count: 46, rarity: 0.092, baseMultiplier: 2.6 },    // Patient
                'Meditating': { count: 47, rarity: 0.094, baseMultiplier: 2.4 }, // Inner peace
                'Pointing': { count: 50, rarity: 0.100, baseMultiplier: 2.2 },   // Directive
                'Walking': { count: 52, rarity: 0.104, baseMultiplier: 2.0 }     // Moving forward
            },
            
            // CANISTER TOKEN HOLDINGS (DeFi wealth indicator)
            'Canister Token': {
                'ckBTC': { count: 68, rarity: 0.136, baseMultiplier: 3.8 },   // Bitcoin maximalist
                'ckUSDC': { count: 76, rarity: 0.152, baseMultiplier: 3.4 },  // Stable wealth
                'ckETH': { count: 84, rarity: 0.168, baseMultiplier: 3.0 },   // Ethereum power
                'ckSOL': { count: 84, rarity: 0.168, baseMultiplier: 2.8 },   // Solana speed
                'ICP': { count: 87, rarity: 0.174, baseMultiplier: 2.4 },     // Internet Computer native
                'POLY': { count: 101, rarity: 0.202, baseMultiplier: 2.0 }    // Platform token
            },
            
            // BACKGROUND ENVIRONMENTS (setting matters)
            Background: {
                'BullMarket': { count: 37, rarity: 0.074, baseMultiplier: 4.2 },      // Ultimate bull
                'DeFiLab': { count: 43, rarity: 0.086, baseMultiplier: 3.8 },         // Innovation hub
                'Space': { count: 44, rarity: 0.088, baseMultiplier: 3.6 },           // Cosmic scale
                'TradingFloor': { count: 46, rarity: 0.092, baseMultiplier: 3.4 },    // Finance center
                'Galaxy': { count: 49, rarity: 0.098, baseMultiplier: 3.2 },          // Universal
                'QuantumVault': { count: 50, rarity: 0.100, baseMultiplier: 3.0 },    // Secure wealth
                'BearMarket': { count: 54, rarity: 0.108, baseMultiplier: 2.8 },      // Surviving downturns
                'CryptoCity': { count: 54, rarity: 0.108, baseMultiplier: 2.6 },      // Digital metropolis
                'Nebula': { count: 57, rarity: 0.114, baseMultiplier: 2.4 },          // Stellar birth
                'BlockchainGrid': { count: 66, rarity: 0.132, baseMultiplier: 2.0 }   // Technical foundation
            },
            
            // OVERALL RARITY TIERS (exact distribution from collection) - PHASE 1 LAUNCH
            Rarity: {
                'Legendary': { count: 15, rarity: 0.030, baseMultiplier: 24.0 },  // 3% = Ultra exclusive (Phase 1: 0.50-2.0 ckBTC)
                'Epic': { count: 60, rarity: 0.120, baseMultiplier: 12.0 },        // 12% = Very rare (Phase 1: 0.20-0.50 ckBTC)
                'Rare': { count: 125, rarity: 0.250, baseMultiplier: 6.0 },       // 25% = Uncommon (Phase 1: 0.08-0.20 ckBTC)
                'Common': { count: 300, rarity: 0.600, baseMultiplier: 1.0 }      // 60% = Base tier (Phase 1: 0.003-0.08 ckBTC)
            }
        };
        
        this.initializeProductionPricing();
    }
    
    initializeProductionPricing() {
        console.log('🎯 PRODUCTION CanisterCreatures Pricing Engine Loaded - PHASE 1 LAUNCH');
        console.log('📈 Real Collection Analysis: 500 NFTs analyzed');
        console.log('💎 Phase 1 Price Range: 0.003 - 2.0 ckBTC ($326 - $217,374)');
        
        // Calculate collection value statistics
        this.calculateCollectionMetrics();
    }
    
    // 💰 CALCULATE PRECISE NFT PRICING
    calculateProductionPrice(nftMetadata) {
        let pricing = {
            basePrice: this.baseFloorPrice,
            traitMultipliers: [],
            compositeMultiplier: 1.0,
            rarityBonus: 1.0,
            marketAdjustment: 1.0,
            finalPrice: 0,
            priceUSD: 0,
            rarityTier: 'Common',
            rarityScore: 0
        };
        
        // Process each trait from metadata
        if (nftMetadata.attributes) {
            nftMetadata.attributes.forEach(attribute => {
                const traitType = attribute.trait_type;
                const traitValue = attribute.value;
                
                if (this.realTraitData[traitType] && this.realTraitData[traitType][traitValue]) {
                    const traitData = this.realTraitData[traitType][traitValue];
                    const traitMultiplier = traitData.baseMultiplier;
                    const traitRarity = (1 - traitData.rarity) * 100; // Convert to rarity score
                    
                    pricing.traitMultipliers.push({
                        trait: `${traitType}: ${traitValue}`,
                        count: traitData.count,
                        rarity: `${(traitData.rarity * 100).toFixed(1)}%`,
                        multiplier: traitMultiplier,
                        rarityScore: traitRarity
                    });
                    
                    pricing.compositeMultiplier *= traitMultiplier;
                    pricing.rarityScore += traitRarity;
                }
            });
        }
        
        // Apply diminishing returns for multiple rare traits
        const adjustedMultiplier = Math.pow(pricing.compositeMultiplier, 0.75);
        
        // Determine rarity tier based on overall score
        pricing.rarityTier = this.determineRarityTier(pricing.rarityScore);
        pricing.rarityBonus = this.realTraitData.Rarity[pricing.rarityTier].baseMultiplier;
        
        // Market adjustments based on trait combinations
        pricing.marketAdjustment = this.calculateMarketAdjustment(nftMetadata);
        
        // Final calculation
        pricing.finalPrice = pricing.basePrice * adjustedMultiplier * pricing.rarityBonus * pricing.marketAdjustment;
        pricing.finalPrice = Math.min(pricing.finalPrice, this.legendaryPrice);
        pricing.finalPrice = Math.max(pricing.finalPrice, this.baseFloorPrice);
        
        // USD conversion (1 ckBTC ≈ $108,687 - Updated Aug 31, 2025)
        pricing.priceUSD = pricing.finalPrice * 108687;
        
        // Round to reasonable precision
        pricing.finalPrice = Math.round(pricing.finalPrice * 10000) / 10000;
        pricing.priceUSD = Math.round(pricing.priceUSD);
        
        return pricing;
    }
    
    // 🏆 DETERMINE RARITY TIER FROM SCORE
    determineRarityTier(rarityScore) {
        if (rarityScore >= 480) return 'Legendary';  // Ultra rare combination
        if (rarityScore >= 400) return 'Epic';       // Very rare combination
        if (rarityScore >= 320) return 'Rare';       // Rare combination
        return 'Common';                             // Standard combination
    }
    
    // 📈 CALCULATE MARKET ADJUSTMENTS
    calculateMarketAdjustment(nftMetadata) {
        let adjustment = 1.0;
        const traits = {};
        
        // Build trait lookup
        if (nftMetadata.attributes) {
            nftMetadata.attributes.forEach(attr => {
                traits[attr.trait_type] = attr.value;
            });
        }
        
        // Premium combinations
        if (this.isPremiumCombo(traits)) {
            adjustment *= 1.25; // 25% bonus for premium combinations
        }
        
        // DeFi focus bonus (Financial themes get premium)
        if (this.isFinancialTheme(traits)) {
            adjustment *= 1.15; // 15% bonus for DeFi/finance themes
        }
        
        // Technology innovation bonus
        if (this.isTechInnovator(traits)) {
            adjustment *= 1.12; // 12% bonus for tech innovation themes
        }
        
        return adjustment;
    }
    
    // 🌟 PREMIUM COMBINATION DETECTION
    isPremiumCombo(traits) {
        // Golden + Legendary combinations
        if (traits.Color === 'Golden' && traits.Rarity === 'Legendary') return true;
        
        // Financial power combinations
        if (traits.Outfit === 'Trader' && traits['Canister Token'] === 'ckBTC') return true;
        if (traits.Outfit === 'Business' && traits.Background === 'TradingFloor') return true;
        
        // Ultimate bull market combo
        if (traits.Creature === 'Bull' && traits.Background === 'BullMarket') return true;
        
        return false;
    }
    
    // 💼 FINANCIAL THEME DETECTION
    isFinancialTheme(traits) {
        const financialOutfits = ['Trader', 'Business', 'Royal'];
        const financialBackgrounds = ['TradingFloor', 'BullMarket', 'BearMarket', 'DeFiLab'];
        const premiumTokens = ['ckBTC', 'ckETH', 'ckUSDC'];
        
        return financialOutfits.includes(traits.Outfit) ||
               financialBackgrounds.includes(traits.Background) ||
               premiumTokens.includes(traits['Canister Token']);
    }
    
    // 🚀 TECHNOLOGY INNOVATOR DETECTION
    isTechInnovator(traits) {
        const techOutfits = ['Futuristic', 'Cyberpunk', 'Steampunk'];
        const techBackgrounds = ['Space', 'Galaxy', 'QuantumVault', 'CryptoCity'];
        
        return techOutfits.includes(traits.Outfit) ||
               techBackgrounds.includes(traits.Background);
    }
    
    // 📊 CALCULATE COLLECTION METRICS
    calculateCollectionMetrics() {
        console.log('\n📈 PRODUCTION COLLECTION METRICS:');
        console.log('═══════════════════════════════════');
        
        // Rarity distribution
        Object.entries(this.realTraitData.Rarity).forEach(([tier, data]) => {
            const percentage = (data.rarity * 100).toFixed(1);
            console.log(`${tier}: ${data.count} NFTs (${percentage}%)`);
        });
        
        // Value estimation
        const estimatedFloor = this.baseFloorPrice;
        const estimatedCeiling = this.legendaryPrice;
        const estimatedAverage = 0.15; // Conservative estimate
        
        console.log('\n💰 ESTIMATED VALUE RANGES:');
        console.log(`Floor: ${estimatedFloor} ckBTC ($${(estimatedFloor * 108687).toLocaleString()})`);
        console.log(`Average: ${estimatedAverage} ckBTC ($${(estimatedAverage * 108687).toLocaleString()})`);
        console.log(`Ceiling: ${estimatedCeiling} ckBTC ($${(estimatedCeiling * 108687).toLocaleString()})`);
        
        const totalValue = estimatedAverage * this.collectionSize;
        console.log(`Total Collection Value: ${totalValue} ckBTC ($${(totalValue * 108687).toLocaleString()})`);
    }
    
    // 🎯 BATCH PRICING FOR COLLECTION
    priceBatchNFTs(metadataArray) {
        return metadataArray.map((metadata, index) => {
            const pricing = this.calculateProductionPrice(metadata);
            
            return {
                ordinalId: index + 1,
                name: metadata.name || `CanisterCreature #${index + 1}`,
                description: metadata.description,
                image: metadata.image,
                attributes: metadata.attributes,
                pricing: pricing,
                timestamp: new Date().toISOString()
            };
        });
    }
    
    // 📋 GENERATE PRICING REPORT
    generatePricingReport(pricedNFTs) {
        const report = {
            collectionSize: pricedNFTs.length,
            timestamp: new Date().toISOString(),
            priceStatistics: {},
            rarityBreakdown: {},
            topValueNFTs: [],
            pricingDistribution: []
        };
        
        // Calculate statistics
        const prices = pricedNFTs.map(nft => nft.pricing.finalPrice);
        report.priceStatistics = {
            floor: Math.min(...prices),
            ceiling: Math.max(...prices),
            average: prices.reduce((sum, price) => sum + price, 0) / prices.length,
            median: this.calculateMedian(prices),
            totalValue: prices.reduce((sum, price) => sum + price, 0)
        };
        
        // Top 10 most valuable
        report.topValueNFTs = pricedNFTs
            .sort((a, b) => b.pricing.finalPrice - a.pricing.finalPrice)
            .slice(0, 10)
            .map(nft => ({
                ordinalId: nft.ordinalId,
                name: nft.name,
                price: nft.pricing.finalPrice,
                priceUSD: nft.pricing.priceUSD,
                rarityTier: nft.pricing.rarityTier,
                rarityScore: nft.pricing.rarityScore
            }));
        
        return report;
    }
    
    calculateMedian(numbers) {
        const sorted = [...numbers].sort((a, b) => a - b);
        const middle = Math.floor(sorted.length / 2);
        return sorted.length % 2 === 0 
            ? (sorted[middle - 1] + sorted[middle]) / 2 
            : sorted[middle];
    }
}

// 🚀 INITIALIZE PRODUCTION PRICING ENGINE
if (typeof window !== 'undefined') {
    window.ProductionCanisterCreaturesPricing = new ProductionCanisterCreaturesPricing();
    console.log('🎯 Production CanisterCreatures Pricing Engine Ready for Deployment');
}

// Export for Node.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = ProductionCanisterCreaturesPricing;
}
