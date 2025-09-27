// =========================================================================
// CANISTERCREATURES GAMING INTEGRATION
// NFT holders get exclusive bonuses, VIP features, and revenue sharing
// =========================================================================

class CanisterCreaturesGamingIntegration {
    constructor() {
        this.nftBonuses = {
            // NFT rarity-based multipliers from production pricing system
            'legendary': { multiplier: 3.0, vipLevel: 'diamond' },    // $766k annual value NFTs
            'ultra-rare': { multiplier: 2.5, vipLevel: 'platinum' },  // High-value NFTs  
            'rare': { multiplier: 2.0, vipLevel: 'gold' },           // Mid-tier NFTs
            'common': { multiplier: 1.5, vipLevel: 'silver' },       // Entry-level NFTs
            'none': { multiplier: 1.0, vipLevel: 'standard' }        // No NFT
        };
        
        this.exclusiveFeatures = {
            'diamond': ['progressive_jackpot_boost', 'exclusive_tournaments', 'revenue_sharing', 'private_tables'],
            'platinum': ['progressive_jackpot_boost', 'exclusive_tournaments', 'revenue_sharing'],
            'gold': ['progressive_jackpot_boost', 'exclusive_tournaments'],
            'silver': ['progressive_jackpot_boost'],
            'standard': []
        };

        this.revenueSharing = {
            'legendary': 0.15,    // 15% of gaming profits
            'ultra-rare': 0.10,   // 10% of gaming profits  
            'rare': 0.05,         // 5% of gaming profits
            'common': 0.02        // 2% of gaming profits
        };

        this.playerNFTs = [];
        this.userVipLevel = 'standard';
        this.totalRevenue = 0;
        this.monthlyPayouts = {};
        
        this.initializeIntegration();
    }

    async initializeIntegration() {
        // Check if user has CanisterCreatures NFTs
        await this.checkUserNFTs();
        this.applyNFTBonuses();
        this.setupExclusiveFeatures();
        console.log(`🎮 CanisterCreatures Gaming Integration initialized - VIP Level: ${this.userVipLevel}`);
    }

    async checkUserNFTs() {
        // In production, this would query the actual NFT canister
        // For now, simulate different user scenarios
        const mockNFTs = [
            { id: 'CC-001', rarity: 'legendary', traits: { type: 'Dragon', power: 95 } },
            { id: 'CC-042', rarity: 'rare', traits: { type: 'Phoenix', power: 78 } }
        ];

        this.playerNFTs = mockNFTs;
        this.userVipLevel = this.calculateVipLevel();
        
        // Update UI to show NFT benefits
        this.updateNFTDisplay();
    }

    calculateVipLevel() {
        if (this.playerNFTs.length === 0) return 'standard';
        
        // Get highest rarity NFT to determine VIP level
        const rarities = this.playerNFTs.map(nft => nft.rarity);
        
        if (rarities.includes('legendary')) return 'diamond';
        if (rarities.includes('ultra-rare')) return 'platinum'; 
        if (rarities.includes('rare')) return 'gold';
        return 'silver';
    }

    getWinMultiplier() {
        const highestRarity = this.getHighestRarity();
        return this.nftBonuses[highestRarity]?.multiplier || 1.0;
    }

    getHighestRarity() {
        if (this.playerNFTs.length === 0) return 'none';
        
        const rarityOrder = ['legendary', 'ultra-rare', 'rare', 'common'];
        for (let rarity of rarityOrder) {
            if (this.playerNFTs.some(nft => nft.rarity === rarity)) {
                return rarity;
            }
        }
        return 'common';
    }

    applyNFTBonuses() {
        const multiplier = this.getWinMultiplier();
        
        // Apply bonuses to all enhanced games
        if (window.enhancedGamingPlatform) {
            const games = window.enhancedGamingPlatform;
            
            // Enhanced Slots - NFT symbol bonuses
            if (games.cryptoSlots) {
                games.cryptoSlots.nftMultiplier = multiplier;
                this.addNFTSlotSymbols(games.cryptoSlots);
            }
            
            // Poker - VIP table access
            if (games.cryptoPoker) {
                games.cryptoPoker.vipLevel = this.userVipLevel;
                this.enableVipPokerFeatures(games.cryptoPoker);
            }
            
            // Crash Game - Higher multiplier caps
            if (games.crashGame) {
                games.crashGame.nftBonus = multiplier;
                games.crashGame.maxMultiplier *= multiplier;
            }
            
            // Dice Game - Better odds
            if (games.diceGame) {
                games.diceGame.nftBonus = multiplier;
                games.diceGame.houseEdge *= (2 - multiplier); // Reduce house edge
            }
        }
        
        this.showNFTBonusNotification(multiplier);
    }

    addNFTSlotSymbols(slotsGame) {
        // Add exclusive NFT-themed symbols for holders
        const nftSymbols = ['🐉', '🦄', '🔥', '⚔️', '👑', '💎'];
        
        // Higher rarity NFTs get better symbols with higher payouts
        if (this.userVipLevel === 'diamond') {
            slotsGame.symbols = [...slotsGame.symbols, ...nftSymbols];
            slotsGame.exclusiveSymbols = nftSymbols;
        }
        
        // Progressive jackpot boost for NFT holders
        if (this.userVipLevel !== 'standard') {
            slotsGame.progressiveBoost = this.getWinMultiplier();
        }
    }

    enableVipPokerFeatures(pokerGame) {
        const features = this.exclusiveFeatures[this.userVipLevel] || [];
        
        if (features.includes('private_tables')) {
            pokerGame.hasPrivateTables = true;
        }
        
        if (features.includes('exclusive_tournaments')) {
            pokerGame.hasExclusiveTournaments = true;
            pokerGame.tournamentBuyInDiscount = 0.25; // 25% discount
        }
        
        // Reduced rake for NFT holders
        pokerGame.rakeReduction = (this.getWinMultiplier() - 1) * 0.1; // Up to 20% rake reduction
    }

    setupExclusiveFeatures() {
        const features = this.exclusiveFeatures[this.userVipLevel] || [];
        
        // Progressive Jackpot Boost
        if (features.includes('progressive_jackpot_boost')) {
            this.enableProgressiveBoost();
        }
        
        // Revenue Sharing
        if (features.includes('revenue_sharing')) {
            this.setupRevenueSharing();
        }
        
        // Exclusive Tournaments  
        if (features.includes('exclusive_tournaments')) {
            this.enableExclusiveTournaments();
        }
    }

    enableProgressiveBoost() {
        // NFT holders contribute more to progressive jackpot but have higher win chances
        const boost = this.getWinMultiplier() * 0.1; // 10-30% boost
        console.log(`🎰 Progressive Jackpot Boost: +${(boost * 100).toFixed(1)}%`);
    }

    setupRevenueSharing() {
        const rarity = this.getHighestRarity();
        const sharePercentage = this.revenueSharing[rarity] || 0;
        
        if (sharePercentage > 0) {
            console.log(`💰 Revenue Sharing Enabled: ${(sharePercentage * 100)}% of gaming profits`);
            this.monthlyRevenueShare = sharePercentage;
        }
    }

    enableExclusiveTournaments() {
        console.log('🏆 Exclusive Tournament Access Enabled');
        // Create exclusive tournaments for NFT holders
        this.exclusiveTournaments = [
            {
                name: 'CanisterCreatures High Roller',
                buyIn: 1.0, // 1 ckBTC
                prize: 50.0, // 50 ckBTC 
                requirement: 'NFT Holder',
                frequency: 'weekly'
            },
            {
                name: 'Legendary Dragons Tournament', 
                buyIn: 5.0, // 5 ckBTC
                prize: 100.0, // 100 ckBTC
                requirement: 'Legendary NFT',
                frequency: 'monthly'
            }
        ];
    }

    calculateRevenueShare(totalGamingRevenue) {
        const rarity = this.getHighestRarity();
        const sharePercentage = this.revenueSharing[rarity] || 0;
        return totalGamingRevenue * sharePercentage;
    }

    updateNFTDisplay() {
        // Create NFT status display in gaming UI
        const nftStatusHTML = `
            <div class="nft-gaming-status">
                <div class="vip-badge ${this.userVipLevel}">
                    ${this.getVipBadge()} ${this.userVipLevel.toUpperCase()} VIP
                </div>
                <div class="nft-bonuses">
                    <div class="bonus-item">
                        <span class="bonus-icon">🎰</span>
                        <span class="bonus-text">${this.getWinMultiplier()}x Win Multiplier</span>
                    </div>
                    ${this.monthlyRevenueShare ? `
                        <div class="bonus-item">
                            <span class="bonus-icon">💰</span>
                            <span class="bonus-text">${(this.monthlyRevenueShare * 100)}% Revenue Share</span>
                        </div>
                    ` : ''}
                    <div class="bonus-item">
                        <span class="bonus-icon">🏆</span>
                        <span class="bonus-text">Exclusive Tournaments</span>
                    </div>
                </div>
                <div class="nft-collection">
                    <span class="collection-title">Your CanisterCreatures:</span>
                    <div class="nft-grid">
                        ${this.playerNFTs.map(nft => `
                            <div class="nft-card ${nft.rarity}">
                                <div class="nft-id">#${nft.id}</div>
                                <div class="nft-type">${nft.traits.type}</div>
                                <div class="nft-power">⚡${nft.traits.power}</div>
                            </div>
                        `).join('')}
                    </div>
                </div>
            </div>
        `;
        
        // Insert into gaming sidebar or create floating panel
        const gamingSidebar = document.querySelector('.gaming-sidebar');
        if (gamingSidebar) {
            const nftSection = document.createElement('div');
            nftSection.className = 'sidebar-section nft-integration';
            nftSection.innerHTML = `<h3 class="sidebar-title">🐲 CanisterCreatures VIP</h3>${nftStatusHTML}`;
            gamingSidebar.insertBefore(nftSection, gamingSidebar.firstChild);
        }
    }

    getVipBadge() {
        const badges = {
            'diamond': '💎',
            'platinum': '🏆', 
            'gold': '🥇',
            'silver': '🥈',
            'standard': '⭐'
        };
        return badges[this.userVipLevel] || '⭐';
    }

    showNFTBonusNotification(multiplier) {
        if (multiplier > 1.0) {
            console.log(`🎉 CanisterCreatures Bonus Active! ${multiplier}x win multiplier`);
            
            // Show toast notification
            if (typeof window !== 'undefined') {
                const notification = document.createElement('div');
                notification.className = 'nft-bonus-notification';
                notification.innerHTML = `
                    <div class="notification-content">
                        <div class="notification-icon">🐲</div>
                        <div class="notification-text">
                            <div class="notification-title">CanisterCreatures Bonus Active!</div>
                            <div class="notification-subtitle">${multiplier}x win multiplier + VIP features</div>
                        </div>
                    </div>
                `;
                
                document.body.appendChild(notification);
                
                // Auto-remove after 5 seconds
                setTimeout(() => {
                    if (notification.parentNode) {
                        notification.parentNode.removeChild(notification);
                    }
                }, 5000);
            }
        }
    }

    // Revenue optimization - Option C implementation
    trackRevenue(gameType, amount, isWin) {
        this.totalRevenue += isWin ? -amount : amount; // House profit
        
        // Calculate monthly NFT payouts
        const currentMonth = new Date().toISOString().slice(0, 7); // YYYY-MM
        if (!this.monthlyPayouts[currentMonth]) {
            this.monthlyPayouts[currentMonth] = 0;
        }
        
        // Add to monthly revenue for sharing calculation
        if (!isWin) {
            const revenueShare = this.calculateRevenueShare(amount);
            this.monthlyPayouts[currentMonth] += revenueShare;
        }
        
        console.log(`📊 Revenue tracked: ${gameType} - ${isWin ? 'Payout' : 'Profit'}: ${amount} ckBTC`);
    }

    getMonthlyPayout() {
        const currentMonth = new Date().toISOString().slice(0, 7);
        return this.monthlyPayouts[currentMonth] || 0;
    }

    // Gaming analytics for revenue optimization
    getGamingAnalytics() {
        return {
            totalRevenue: this.totalRevenue,
            monthlyPayout: this.getMonthlyPayout(),
            vipLevel: this.userVipLevel,
            nftCount: this.playerNFTs.length,
            bonusMultiplier: this.getWinMultiplier(),
            exclusiveFeatures: this.exclusiveFeatures[this.userVipLevel] || []
        };
    }
}

// Initialize integration when gaming platform loads
document.addEventListener('DOMContentLoaded', () => {
    setTimeout(() => {
        if (window.enhancedGamingPlatform) {
            window.canisterCreaturesGaming = new CanisterCreaturesGamingIntegration();
            console.log('🐲 CanisterCreatures Gaming Integration loaded!');
        }
    }, 1000);
});
