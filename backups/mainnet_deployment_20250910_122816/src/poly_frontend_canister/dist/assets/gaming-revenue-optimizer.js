// =========================================================================
// GAMING REVENUE OPTIMIZATION SYSTEM
// Maximizes platform revenue while providing value to players and NFT holders
// =========================================================================

class GamingRevenueOptimizer {
    constructor() {
        this.revenueStreams = {
            slots: { houseEdge: 0.05, volume: 0, profit: 0 },
            poker: { rake: 0.05, volume: 0, profit: 0 },
            crash: { houseEdge: 0.03, volume: 0, profit: 0 },
            dice: { houseEdge: 0.02, volume: 0, profit: 0 },
            roulette: { houseEdge: 0.027, volume: 0, profit: 0 },
            blackjack: { houseEdge: 0.005, volume: 0, profit: 0 }
        };

        this.jackpotPool = {
            current: 12.3456,
            contributions: 0.01, // 1% of each bet goes to jackpot
            maxSize: 100.0,
            lastWinner: null
        };

        this.vipSystem = {
            tiers: {
                'diamond': { feeDiscount: 0.50, minVolume: 100 },    // 50% fee discount
                'platinum': { feeDiscount: 0.35, minVolume: 50 },   // 35% fee discount  
                'gold': { feeDiscount: 0.25, minVolume: 25 },       // 25% fee discount
                'silver': { feeDiscount: 0.15, minVolume: 10 },     // 15% fee discount
                'standard': { feeDiscount: 0.00, minVolume: 0 }     // No discount
            }
        };

        this.tournamentRevenue = {
            buyInFees: 0.10, // 10% tournament fee
            totalCollected: 0,
            monthlyTournaments: 0
        };

        this.nftRevenueSharing = {
            totalShared: 0,
            monthlyBudget: 0.10, // 10% of profits for NFT holders
            holders: []
        };

        this.platformMetrics = {
            dailyActiveUsers: 0,
            averageSessionValue: 0,
            playerRetention: 0.65,
            newPlayerAcquisition: 0
        };

        this.initializeOptimization();
    }

    initializeOptimization() {
        this.startRevenueTracking();
        this.optimizeGameParameters();
        this.setupDynamicPricing();
        console.log('💰 Gaming Revenue Optimization System initialized');
    }

    startRevenueTracking() {
        // Track all gaming activity for revenue analysis
        setInterval(() => {
            this.calculateHourlyMetrics();
            this.adjustDynamicParameters();
            this.updateJackpotPool();
        }, 3600000); // Every hour

        // Daily revenue summary
        setInterval(() => {
            this.generateDailyReport();
            this.optimizeForNextDay();
        }, 86400000); // Daily
    }

    recordGameActivity(gameType, betAmount, isWin, playerVipLevel = 'standard') {
        const game = this.revenueStreams[gameType];
        if (!game) return;

        // Apply VIP discounts
        const vipDiscount = this.vipSystem.tiers[playerVipLevel]?.feeDiscount || 0;
        const effectiveHouseEdge = game.houseEdge * (1 - vipDiscount);

        // Calculate profit/loss
        let profit;
        if (gameType === 'poker') {
            // Poker rake (only when player wins pot)
            profit = isWin ? 0 : betAmount * effectiveHouseEdge;
        } else {
            // House edge games
            profit = isWin ? -betAmount : betAmount * effectiveHouseEdge;
        }

        // Update metrics
        game.volume += betAmount;
        game.profit += profit;

        // Contribute to jackpot
        const jackpotContribution = betAmount * this.jackpotPool.contributions;
        this.jackpotPool.current += jackpotContribution;
        game.profit -= jackpotContribution; // Reduce profit by jackpot contribution

        // Track for NFT revenue sharing
        if (profit > 0) {
            this.nftRevenueSharing.totalShared += profit * this.nftRevenueSharing.monthlyBudget;
        }

        console.log(`📊 ${gameType}: Bet ${betAmount} | Profit ${profit.toFixed(4)} | Volume ${game.volume.toFixed(2)}`);
    }

    recordTournamentEntry(buyIn, playerCount) {
        const fee = buyIn * this.tournamentRevenue.buyInFees;
        const totalFees = fee * playerCount;
        
        this.tournamentRevenue.totalCollected += totalFees;
        this.tournamentRevenue.monthlyTournaments++;

        console.log(`🏆 Tournament: ${playerCount} players, ${totalFees.toFixed(4)} ckBTC fees collected`);
    }

    calculateHourlyMetrics() {
        const totalVolume = Object.values(this.revenueStreams).reduce((sum, game) => sum + game.volume, 0);
        const totalProfit = Object.values(this.revenueStreams).reduce((sum, game) => sum + game.profit, 0);
        
        const hourlyRevenue = {
            volume: totalVolume,
            profit: totalProfit,
            jackpotPool: this.jackpotPool.current,
            tournamentFees: this.tournamentRevenue.totalCollected,
            timestamp: new Date().toISOString()
        };

        console.log('⏰ Hourly Metrics:', hourlyRevenue);
        return hourlyRevenue;
    }

    optimizeGameParameters() {
        // Dynamic house edge optimization based on volume
        Object.entries(this.revenueStreams).forEach(([gameType, game]) => {
            if (game.volume > 100) {
                // High volume games can afford lower house edge for player retention
                game.optimizedEdge = game.houseEdge * 0.9;
            } else if (game.volume < 10) {
                // Low volume games need higher edge to remain profitable
                game.optimizedEdge = game.houseEdge * 1.1;
            } else {
                game.optimizedEdge = game.houseEdge;
            }
        });

        console.log('⚙️ Game parameters optimized for current volume');
    }

    setupDynamicPricing() {
        // Adjust tournament buy-ins based on demand
        const basePrice = 1.0; // 1 ckBTC base tournament
        const demandMultiplier = Math.min(2.0, 1 + (this.tournamentRevenue.monthlyTournaments * 0.1));
        
        this.dynamicTournamentPrice = basePrice * demandMultiplier;
        
        // Adjust VIP thresholds based on player distribution
        console.log(`🎯 Dynamic pricing updated: Tournament buy-in ${this.dynamicTournamentPrice.toFixed(2)} ckBTC`);
    }

    adjustDynamicParameters() {
        // Jackpot size affects contribution rate
        if (this.jackpotPool.current > 50) {
            this.jackpotPool.contributions = 0.005; // Reduce to 0.5% when jackpot is large
        } else {
            this.jackpotPool.contributions = 0.01; // Standard 1%
        }

        // Progressive jackpot trigger
        if (this.jackpotPool.current >= this.jackpotPool.maxSize) {
            this.triggerJackpotDraw();
        }
    }

    triggerJackpotDraw() {
        const winner = this.selectJackpotWinner();
        const winAmount = this.jackpotPool.current * 0.8; // 80% to winner, 20% seeds next jackpot
        
        console.log(`🎰 JACKPOT WON! ${winner} wins ${winAmount.toFixed(4)} ckBTC!`);
        
        // Reset jackpot with seed money
        this.jackpotPool.current = this.jackpotPool.current * 0.2;
        this.jackpotPool.lastWinner = { winner, amount: winAmount, timestamp: new Date() };
        
        // This is a major loss for the house, but drives engagement
        const totalLoss = winAmount;
        console.log(`💸 House loss: ${totalLoss.toFixed(4)} ckBTC (jackpot payout)`);
    }

    selectJackpotWinner() {
        // In production, this would be based on actual player activity
        // Weight selection by recent betting volume and NFT ownership
        const eligiblePlayers = [
            { id: 'player1', weight: 10, nfts: 2 },
            { id: 'player2', weight: 5, nfts: 0 },
            { id: 'player3', weight: 15, nfts: 1 }
        ];
        
        // NFT holders get higher chances
        const weightedPlayers = eligiblePlayers.map(p => ({
            ...p,
            finalWeight: p.weight * (1 + p.nfts * 0.5)
        }));
        
        const totalWeight = weightedPlayers.reduce((sum, p) => sum + p.finalWeight, 0);
        const random = Math.random() * totalWeight;
        let accumulated = 0;
        
        for (const player of weightedPlayers) {
            accumulated += player.finalWeight;
            if (random <= accumulated) {
                return player.id;
            }
        }
        
        return weightedPlayers[0].id; // Fallback
    }

    updateJackpotPool() {
        // Simulate organic growth from game contributions
        const hourlyContributions = Object.values(this.revenueStreams)
            .reduce((sum, game) => sum + (game.volume * this.jackpotPool.contributions), 0);
            
        this.jackpotPool.current += hourlyContributions * 0.01; // Small hourly growth
        
        // Update UI
        const jackpotElements = document.querySelectorAll('#progressive-jackpot, #current-jackpot');
        jackpotElements.forEach(el => {
            if (el) el.textContent = `₿ ${this.jackpotPool.current.toFixed(4)}`;
        });
    }

    generateDailyReport() {
        const report = {
            date: new Date().toISOString().split('T')[0],
            totalVolume: Object.values(this.revenueStreams).reduce((sum, game) => sum + game.volume, 0),
            totalProfit: Object.values(this.revenueStreams).reduce((sum, game) => sum + game.profit, 0),
            jackpotPool: this.jackpotPool.current,
            tournamentRevenue: this.tournamentRevenue.totalCollected,
            nftPayouts: this.nftRevenueSharing.totalShared,
            gameBreakdown: this.revenueStreams,
            playerMetrics: {
                dau: this.platformMetrics.dailyActiveUsers,
                avgSession: this.platformMetrics.averageSessionValue,
                retention: this.platformMetrics.playerRetention
            }
        };

        console.log('📈 Daily Revenue Report:', report);
        
        // In production, send to analytics dashboard
        return report;
    }

    optimizeForNextDay() {
        // AI-driven optimization based on yesterday's performance
        const bestPerformingGame = Object.entries(this.revenueStreams)
            .sort((a, b) => b[1].profit - a[1].profit)[0][0];
            
        console.log(`🎯 Tomorrow's focus: Promote ${bestPerformingGame} (highest profit game)`);
        
        // Adjust promotional bonuses
        this.promotionalBonuses = {
            [bestPerformingGame]: { bonus: 0.1, duration: '24h' },
            'tournament': { discount: 0.15, minPlayers: 10 }
        };
    }

    getRevenueProjection(days = 30) {
        const dailyAvg = Object.values(this.revenueStreams).reduce((sum, game) => sum + game.profit, 0);
        const tournamentDaily = this.tournamentRevenue.totalCollected / Math.max(1, this.tournamentRevenue.monthlyTournaments) * 2; // 2 tournaments per day
        
        const projectedRevenue = {
            gaming: dailyAvg * days,
            tournaments: tournamentDaily * days,
            jackpotSeed: days * 2.0, // 2 ckBTC daily seed money
            nftPayouts: dailyAvg * days * this.nftRevenueSharing.monthlyBudget,
            total: (dailyAvg + tournamentDaily - (dailyAvg * this.nftRevenueSharing.monthlyBudget) - 2.0) * days
        };
        
        console.log(`📊 ${days}-day revenue projection:`, projectedRevenue);
        return projectedRevenue;
    }

    // Integration with CanisterCreatures
    calculateNFTValue() {
        const monthlyGamingRevenue = this.getRevenueProjection(30).total;
        const nftRevenueShare = monthlyGamingRevenue * this.nftRevenueSharing.monthlyBudget;
        const annualNFTValue = nftRevenueShare * 12;
        
        // This justifies the high NFT prices from the pricing system
        console.log(`💎 NFT Annual Value from Gaming: ${annualNFTValue.toFixed(0)} ckBTC`);
        return annualNFTValue;
    }

    // Revenue optimization dashboard data
    getDashboardData() {
        return {
            revenueStreams: this.revenueStreams,
            jackpotPool: this.jackpotPool,
            vipSystem: this.vipSystem,
            tournamentRevenue: this.tournamentRevenue,
            nftRevenueSharing: this.nftRevenueSharing,
            projections: this.getRevenueProjection(),
            nftAnnualValue: this.calculateNFTValue()
        };
    }
}

// Initialize revenue optimization
document.addEventListener('DOMContentLoaded', () => {
    setTimeout(() => {
        window.gamingRevenueOptimizer = new GamingRevenueOptimizer();
        console.log('💰 Gaming Revenue Optimization loaded!');
        
        // Example usage - track some sample activity
        const optimizer = window.gamingRevenueOptimizer;
        
        // Simulate daily activity
        setTimeout(() => {
            optimizer.recordGameActivity('slots', 0.1, false, 'gold');
            optimizer.recordGameActivity('poker', 1.0, true, 'diamond'); 
            optimizer.recordGameActivity('crash', 0.5, false, 'silver');
            optimizer.recordTournamentEntry(2.0, 25);
        }, 2000);
    }, 1500);
});
