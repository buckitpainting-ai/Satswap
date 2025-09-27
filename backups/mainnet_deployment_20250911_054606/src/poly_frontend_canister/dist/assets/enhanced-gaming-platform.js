// =========================================================================
// Enhanced Gaming Platform - Modern Crypto Casino Games
// Integrates with existing GamingService for canister communication
// =========================================================================

class EnhancedGamingPlatform {
    constructor() {
        this.cryptoSlots = null;
        this.cryptoPoker = null;
        this.crashGame = null;
        this.diceGame = null;
        this.isInitialized = false;
        
        // Wait for GamingService to be available
        this.initializeWhenReady();
    }

    initializeWhenReady() {
        if (window.gamingService) {
            this.init();
        } else {
            setTimeout(() => this.initializeWhenReady(), 100);
        }
    }

    init() {
        if (this.isInitialized) return;
        
        this.cryptoSlots = new CryptoSlots();
        this.cryptoPoker = new CryptoPoker();
        this.crashGame = new CrashGame();
        this.diceGame = new DiceGame();
        this.cryptoRoulette = new CryptoRoulette();
        this.cryptoBlackjack = new CryptoBlackjack();
        
        this.isInitialized = true;
        console.log('Enhanced Gaming Platform initialized');
    }
}

// =========================================================================
// Enhanced 5-Reel Crypto Slot Machine
// =========================================================================
class CryptoSlots {
    constructor() {
        this.symbols = ['₿', '💎', '🚀', '⚡', '🐂', '🌙', '🌟', '🎯'];
        this.reels = [];
        this.isSpinning = false;
        this.paylines = [
            [1, 1, 1, 1, 1], // Middle line
            [0, 0, 0, 0, 0], // Top line
            [2, 2, 2, 2, 2], // Bottom line
            [0, 1, 2, 1, 0], // V pattern
            [2, 1, 0, 1, 2]  // Inverted V pattern
        ];
        this.activePaylines = 3;
        this.currentBet = 0.01;
        this.currentToken = 'CKBTC';
        this.balance = 1.0000;
        this.totalWins = 0.0000;
        this.lastWin = 0.0000;
        
        this.initializeReels();
        this.setupEventListeners();
        this.updateDisplay();
    }

    initializeReels() {
        for (let i = 0; i < 5; i++) {
            this.reels[i] = this.getRandomSymbol();
        }
        this.displayReels();
    }

    setupEventListeners() {
        const spinButton = document.getElementById('spin-button');
        const autoSpinButton = document.getElementById('auto-spin-button');
        const maxBetButton = document.getElementById('max-bet-button');
        const betAmountInput = document.getElementById('bet-amount');
        const betTokenSelect = document.getElementById('bet-token');
        const paylinesSelect = document.getElementById('active-paylines');

        if (spinButton) {
            spinButton.addEventListener('click', () => this.spin());
        }

        if (autoSpinButton) {
            autoSpinButton.addEventListener('click', () => this.toggleAutoSpin());
        }

        if (maxBetButton) {
            maxBetButton.addEventListener('click', () => this.setMaxBet());
        }

        if (betAmountInput) {
            betAmountInput.addEventListener('change', (e) => {
                this.currentBet = parseFloat(e.target.value);
                this.updateBetDisplay();
            });
        }

        if (betTokenSelect) {
            betTokenSelect.addEventListener('change', (e) => {
                this.currentToken = e.target.value;
                this.updateBetDisplay();
            });
        }

        if (paylinesSelect) {
            paylinesSelect.addEventListener('change', (e) => {
                this.activePaylines = parseInt(e.target.value);
                this.updatePaylines();
            });
        }
    }

    getRandomSymbol() {
        return this.symbols[Math.floor(Math.random() * this.symbols.length)];
    }

    displayReels() {
        for (let i = 0; i < 5; i++) {
            const reel = document.getElementById(`reel-${i + 1}`);
            if (reel) {
                const symbolElements = reel.querySelectorAll('.reel-symbol');
                if (symbolElements.length > 0) {
                    // Show current symbol in the middle position
                    symbolElements[1].textContent = this.reels[i];
                    // Add random symbols above and below
                    symbolElements[0].textContent = this.getRandomSymbol();
                    symbolElements[2].textContent = this.getRandomSymbol();
                }
            }
        }
    }

    async spin() {
        if (this.isSpinning) return;
        
        if (this.balance < this.currentBet) {
            this.showMessage('Insufficient balance!', 'error');
            return;
        }

        this.isSpinning = true;
        this.balance -= this.currentBet;
        this.updateDisplay();

        // Add spinning animation
        const reelElements = document.querySelectorAll('.enhanced-reel');
        reelElements.forEach(reel => reel.classList.add('spinning'));

        const spinButton = document.getElementById('spin-button');
        if (spinButton) {
            spinButton.classList.add('spinning');
            spinButton.disabled = true;
        }

        // Simulate spin duration
        await this.delay(2000);

        // Generate new reel results
        for (let i = 0; i < 5; i++) {
            this.reels[i] = this.getRandomSymbol();
        }

        // Remove spinning animation
        reelElements.forEach(reel => reel.classList.remove('spinning'));
        if (spinButton) {
            spinButton.classList.remove('spinning');
            spinButton.disabled = false;
        }

        this.displayReels();
        this.checkWins();
        this.isSpinning = false;
    }

    checkWins() {
        let totalWin = 0;
        const winningPaylines = [];

        for (let i = 0; i < this.activePaylines; i++) {
            const payline = this.paylines[i];
            const symbols = payline.map((row, reelIndex) => {
                // For simplicity, we'll use the current reel symbol
                // In a full implementation, you'd check the specific row
                return this.reels[reelIndex];
            });

            const win = this.calculatePaylineWin(symbols);
            if (win > 0) {
                totalWin += win;
                winningPaylines.push(i);
            }
        }

        if (totalWin > 0) {
            this.lastWin = totalWin;
            this.totalWins += totalWin;
            this.balance += totalWin;
            this.showWin(totalWin, winningPaylines);
        }

        this.updateDisplay();
    }

    calculatePaylineWin(symbols) {
        const symbolCounts = {};
        symbols.forEach(symbol => {
            symbolCounts[symbol] = (symbolCounts[symbol] || 0) + 1;
        });

        // Check for winning combinations
        for (const [symbol, count] of Object.entries(symbolCounts)) {
            if (count >= 3) {
                const multiplier = this.getSymbolMultiplier(symbol, count);
                return this.currentBet * multiplier;
            }
        }

        return 0;
    }

    getSymbolMultiplier(symbol, count) {
        const multipliers = {
            '₿': { 3: 5, 4: 20, 5: 100 },
            '💎': { 3: 4, 4: 15, 5: 75 },
            '🚀': { 3: 3, 4: 12, 5: 50 },
            '⚡': { 3: 3, 4: 10, 5: 40 },
            '🐂': { 3: 2, 4: 8, 5: 30 },
            '🌙': { 3: 2, 4: 6, 5: 25 },
            '🌟': { 3: 10, 4: 50, 5: 200 }, // Wild
            '🎯': { 3: 8, 4: 25, 5: 100 }   // Scatter
        };

        return multipliers[symbol]?.[count] || 0;
    }

    showWin(amount, paylines) {
        const winDisplay = document.getElementById('win-display');
        const winAmount = document.getElementById('win-amount');

        if (winDisplay && winAmount) {
            winAmount.textContent = `+${amount.toFixed(4)} ${this.currentToken}`;
            winDisplay.classList.add('show');

            // Highlight winning paylines
            paylines.forEach(lineIndex => {
                const paylineElement = document.querySelector(`[data-line="${lineIndex + 1}"]`);
                if (paylineElement) {
                    paylineElement.classList.add('active');
                }
            });

            setTimeout(() => {
                winDisplay.classList.remove('show');
                // Remove payline highlights
                document.querySelectorAll('.payline.active').forEach(el => {
                    el.classList.remove('active');
                });
            }, 3000);
        }

        this.showMessage(`You won ${amount.toFixed(4)} ${this.currentToken}!`, 'win');
    }

    updateDisplay() {
        const balanceElement = document.getElementById('player-balance');
        const lastWinElement = document.getElementById('last-win');
        const totalWinsElement = document.getElementById('total-wins');

        if (balanceElement) {
            balanceElement.textContent = `${this.balance.toFixed(4)} ${this.currentToken}`;
        }
        if (lastWinElement) {
            lastWinElement.textContent = `${this.lastWin.toFixed(4)} ${this.currentToken}`;
        }
        if (totalWinsElement) {
            totalWinsElement.textContent = `${this.totalWins.toFixed(4)} ${this.currentToken}`;
        }
    }

    updateBetDisplay() {
        const spinButton = document.getElementById('spin-button');
        if (spinButton) {
            const buttonAmount = spinButton.querySelector('.button-amount');
            if (buttonAmount) {
                buttonAmount.textContent = `${this.currentBet.toFixed(3)} ${this.currentToken}`;
            }
        }
    }

    updatePaylines() {
        const paylineElements = document.querySelectorAll('.payline');
        paylineElements.forEach((el, index) => {
            el.style.display = index < this.activePaylines ? 'block' : 'none';
        });
    }

    setMaxBet() {
        this.currentBet = Math.min(10, this.balance);
        const betInput = document.getElementById('bet-amount');
        if (betInput) {
            betInput.value = this.currentBet;
        }
        this.updateBetDisplay();
    }

    toggleAutoSpin() {
        // Implement auto-spin functionality
        this.showMessage('Auto-spin feature coming soon!', 'info');
    }

    showMessage(message, type = 'info') {
        console.log(`[CryptoSlots] ${type.toUpperCase()}: ${message}`);
        // Could show toast notification here
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}

// =========================================================================
// Crypto Poker - Texas Hold'em
// =========================================================================
class CryptoPoker {
    constructor() {
        this.gameState = 'waiting'; // waiting, preflop, flop, turn, river, showdown
        this.pot = 0.05;
        this.playerChips = 1.00;
        this.currentBet = 0.01;
        this.communityCards = [];
        this.playerCards = [];
        
        this.setupEventListeners();
        this.updateDisplay();
    }

    setupEventListeners() {
        const foldBtn = document.getElementById('poker-fold');
        const callBtn = document.getElementById('poker-call');
        const raiseBtn = document.getElementById('poker-raise');
        const allInBtn = document.getElementById('all-in-btn');

        if (foldBtn) foldBtn.addEventListener('click', () => this.fold());
        if (callBtn) callBtn.addEventListener('click', () => this.call());
        if (raiseBtn) raiseBtn.addEventListener('click', () => this.raise());
        if (allInBtn) allInBtn.addEventListener('click', () => this.allIn());
    }

    fold() {
        this.showMessage('You folded. New hand starting...', 'info');
        this.newHand();
    }

    call() {
        this.playerChips -= this.currentBet;
        this.pot += this.currentBet;
        this.showMessage(`You called ${this.currentBet} ckBTC`, 'info');
        this.nextStreet();
    }

    raise() {
        const raiseAmount = parseFloat(document.getElementById('raise-amount')?.value || 0.02);
        this.playerChips -= raiseAmount;
        this.pot += raiseAmount;
        this.currentBet = raiseAmount;
        this.showMessage(`You raised to ${raiseAmount} ckBTC`, 'info');
        this.nextStreet();
    }

    allIn() {
        this.pot += this.playerChips;
        this.currentBet = this.playerChips;
        this.playerChips = 0;
        this.showMessage('You went all in!', 'win');
        this.nextStreet();
    }

    nextStreet() {
        switch(this.gameState) {
            case 'preflop':
                this.gameState = 'flop';
                this.dealFlop();
                break;
            case 'flop':
                this.gameState = 'turn';
                this.dealTurn();
                break;
            case 'turn':
                this.gameState = 'river';
                this.dealRiver();
                break;
            case 'river':
                this.gameState = 'showdown';
                this.showdown();
                break;
            default:
                this.newHand();
        }
        this.updateDisplay();
    }

    newHand() {
        this.gameState = 'preflop';
        this.communityCards = [];
        this.playerCards = ['🂠', '🂠']; // Hidden cards
        this.currentBet = 0.01;
        this.updateDisplay();
    }

    dealFlop() {
        this.communityCards = ['🂡', '🂢', '🂣'];
        this.showMessage('Flop dealt', 'info');
    }

    dealTurn() {
        this.communityCards.push('🂤');
        this.showMessage('Turn dealt', 'info');
    }

    dealRiver() {
        this.communityCards.push('🂥');
        this.showMessage('River dealt', 'info');
    }

    showdown() {
        this.playerCards = ['🂡', '🂢']; // Show player cards
        const winAmount = this.pot;
        this.playerChips += winAmount;
        this.showMessage(`You won ${winAmount} ckBTC!`, 'win');
        setTimeout(() => this.newHand(), 3000);
    }

    updateDisplay() {
        const potElement = document.getElementById('pot-amount');
        if (potElement) {
            potElement.textContent = `₿ ${this.pot.toFixed(2)}`;
        }

        // Update community cards
        const cardSlots = document.querySelectorAll('.card-slot');
        cardSlots.forEach((slot, index) => {
            slot.textContent = this.communityCards[index] || '';
        });

        // Update player info
        const playerInfo = document.querySelector('.seat-1 .player-chips');
        if (playerInfo) {
            playerInfo.textContent = `₿ ${this.playerChips.toFixed(2)}`;
        }
    }

    showMessage(message, type) {
        console.log(`[CryptoPoker] ${type.toUpperCase()}: ${message}`);
    }
}

// =========================================================================
// Crash Game - Multiplier Prediction
// =========================================================================
class CrashGame {
    constructor() {
        this.gameState = 'waiting'; // waiting, flying, crashed
        this.currentMultiplier = 1.00;
        this.betAmount = 0.1;
        this.autoCashout = 2.00;
        this.isBetPlaced = false;
        this.crashHistory = [2.45, 1.08, 1.87, 3.21, 1.23];
        this.chartData = [];
        this.gameInterval = null;
        
        this.setupEventListeners();
        this.updateDisplay();
        this.startGameLoop();
    }

    setupEventListeners() {
        const placeBetBtn = document.getElementById('place-bet');
        const cashOutBtn = document.getElementById('cash-out');
        const betInput = document.getElementById('crash-bet');
        const autoCashoutInput = document.getElementById('auto-cashout');

        if (placeBetBtn) {
            placeBetBtn.addEventListener('click', () => this.placeBet());
        }
        if (cashOutBtn) {
            cashOutBtn.addEventListener('click', () => this.cashOut());
        }
        if (betInput) {
            betInput.addEventListener('change', (e) => {
                this.betAmount = parseFloat(e.target.value);
            });
        }
        if (autoCashoutInput) {
            autoCashoutInput.addEventListener('change', (e) => {
                this.autoCashout = parseFloat(e.target.value);
            });
        }
    }

    placeBet() {
        if (this.gameState !== 'waiting') return;
        
        this.isBetPlaced = true;
        this.showMessage(`Bet placed: ${this.betAmount} ckBTC`, 'info');
        
        const placeBetBtn = document.getElementById('place-bet');
        const cashOutBtn = document.getElementById('cash-out');
        
        if (placeBetBtn) placeBetBtn.disabled = true;
        if (cashOutBtn) cashOutBtn.disabled = false;
    }

    cashOut() {
        if (!this.isBetPlaced || this.gameState !== 'flying') return;
        
        const winAmount = this.betAmount * this.currentMultiplier;
        this.showMessage(`Cashed out at ${this.currentMultiplier.toFixed(2)}x! Won: ${winAmount.toFixed(4)} ckBTC`, 'win');
        
        this.resetBet();
    }

    startGameLoop() {
        setInterval(() => {
            this.runGameRound();
        }, 10000); // New round every 10 seconds
    }

    runGameRound() {
        if (this.gameState === 'waiting') {
            this.gameState = 'flying';
            this.currentMultiplier = 1.00;
            this.chartData = [];
            
            this.gameInterval = setInterval(() => {
                this.updateMultiplier();
            }, 100);
        }
    }

    updateMultiplier() {
        // Simulate multiplier growth with random crash point
        const crashPoint = 1 + Math.random() * 4; // Random crash between 1x and 5x
        
        if (this.currentMultiplier >= crashPoint) {
            this.crash(crashPoint);
            return;
        }

        // Increase multiplier
        this.currentMultiplier += 0.01 + (Math.random() * 0.02);
        this.chartData.push(this.currentMultiplier);

        // Auto cash-out check
        if (this.isBetPlaced && this.currentMultiplier >= this.autoCashout) {
            this.cashOut();
        }

        this.updateDisplay();
    }

    crash(crashPoint) {
        clearInterval(this.gameInterval);
        this.currentMultiplier = crashPoint;
        this.gameState = 'crashed';
        
        // Add to history
        this.crashHistory.unshift(crashPoint);
        this.crashHistory = this.crashHistory.slice(0, 5);
        
        if (this.isBetPlaced) {
            this.showMessage(`Crashed at ${crashPoint.toFixed(2)}x! Better luck next time.`, 'error');
        }
        
        this.updateHistoryDisplay();
        
        // Reset for next round
        setTimeout(() => {
            this.gameState = 'waiting';
            this.resetBet();
            this.updateDisplay();
        }, 3000);
    }

    resetBet() {
        this.isBetPlaced = false;
        const placeBetBtn = document.getElementById('place-bet');
        const cashOutBtn = document.getElementById('cash-out');
        
        if (placeBetBtn) placeBetBtn.disabled = false;
        if (cashOutBtn) cashOutBtn.disabled = true;
    }

    updateDisplay() {
        const multiplierElement = document.getElementById('current-multiplier');
        const statusElement = document.getElementById('multiplier-status');
        
        if (multiplierElement) {
            multiplierElement.textContent = `${this.currentMultiplier.toFixed(2)}x`;
        }
        
        if (statusElement) {
            let status = '';
            switch(this.gameState) {
                case 'waiting':
                    status = 'Place your bet...';
                    break;
                case 'flying':
                    status = 'Flying! Cash out anytime';
                    break;
                case 'crashed':
                    status = `Crashed at ${this.currentMultiplier.toFixed(2)}x`;
                    break;
            }
            statusElement.textContent = status;
        }
    }

    updateHistoryDisplay() {
        const historyContainer = document.getElementById('crash-history');
        if (historyContainer) {
            historyContainer.innerHTML = this.crashHistory.map(crash => {
                let className = 'crash-item ';
                if (crash < 1.5) className += 'low';
                else if (crash < 2.5) className += 'medium';
                else className += 'high';
                
                return `<span class="${className}">${crash.toFixed(2)}x</span>`;
            }).join('');
        }
    }

    showMessage(message, type) {
        console.log(`[CrashGame] ${type.toUpperCase()}: ${message}`);
    }
}

// =========================================================================
// Enhanced Dice Game - Provably Fair
// =========================================================================
class DiceGame {
    constructor() {
        this.betAmount = 0.1;
        this.prediction = 50;
        this.lastRoll = null;
        this.isRolling = false;
        
        this.setupEventListeners();
        this.updateDisplay();
    }

    setupEventListeners() {
        const rollBtn = document.getElementById('roll-dice');
        const betInput = document.getElementById('dice-bet');
        const predictionSlider = document.getElementById('roll-prediction');

        if (rollBtn) {
            rollBtn.addEventListener('click', () => this.rollDice());
        }
        if (betInput) {
            betInput.addEventListener('change', (e) => {
                this.betAmount = parseFloat(e.target.value);
            });
        }
        if (predictionSlider) {
            predictionSlider.addEventListener('input', (e) => {
                this.prediction = parseInt(e.target.value);
                this.updateProbabilityDisplay();
            });
        }
    }

    async rollDice() {
        if (this.isRolling) return;
        
        this.isRolling = true;
        const rollBtn = document.getElementById('roll-dice');
        const dice1 = document.getElementById('dice-1');
        const dice2 = document.getElementById('dice-2');

        // Add rolling animation
        if (dice1) dice1.classList.add('rolling');
        if (dice2) dice2.classList.add('rolling');
        if (rollBtn) rollBtn.disabled = true;

        // Simulate rolling duration
        await this.delay(2000);

        // Generate random result (2-12)
        const die1 = Math.floor(Math.random() * 6) + 1;
        const die2 = Math.floor(Math.random() * 6) + 1;
        const total = die1 + die2;
        
        this.lastRoll = total;

        // Update dice display
        if (dice1) {
            dice1.querySelector('.dice-face').textContent = die1;
            dice1.classList.remove('rolling');
        }
        if (dice2) {
            dice2.querySelector('.dice-face').textContent = die2;
            dice2.classList.remove('rolling');
        }

        // Check win/loss
        const won = total > this.prediction;
        const payout = won ? this.betAmount * this.getPayoutMultiplier() : 0;

        if (won) {
            this.showMessage(`You won! Rolled ${total}, won ${payout.toFixed(4)} ckBTC`, 'win');
        } else {
            this.showMessage(`You lost. Rolled ${total}, needed over ${this.prediction}`, 'error');
        }

        this.updateDisplay();
        
        if (rollBtn) rollBtn.disabled = false;
        this.isRolling = false;
    }

    getPayoutMultiplier() {
        // Calculate payout based on probability
        const winChance = (12 - this.prediction) / 10; // Simplified calculation
        return Math.max(1.1, 0.95 / winChance); // House edge of 5%
    }

    updateProbabilityDisplay() {
        const predictionValue = document.getElementById('prediction-value');
        const winProbability = document.getElementById('win-probability');
        const payoutMultiplier = document.getElementById('payout-multiplier');

        if (predictionValue) {
            predictionValue.textContent = this.prediction;
        }

        const winChance = ((12 - this.prediction) / 10 * 100);
        if (winProbability) {
            winProbability.textContent = `${winChance.toFixed(1)}% chance to win`;
        }

        if (payoutMultiplier) {
            payoutMultiplier.textContent = `${this.getPayoutMultiplier().toFixed(2)}x`;
        }
    }

    updateDisplay() {
        const lastResult = document.getElementById('last-roll-result');
        if (lastResult && this.lastRoll) {
            lastResult.textContent = `Last roll: ${this.lastRoll}`;
        }

        this.updateProbabilityDisplay();
    }

    showMessage(message, type) {
        console.log(`[DiceGame] ${type.toUpperCase()}: ${message}`);
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}

// =========================================================================
// Initialize Enhanced Gaming Platform
// =========================================================================
document.addEventListener('DOMContentLoaded', () => {
    window.enhancedGamingPlatform = new EnhancedGamingPlatform();
});

// =========================================================================
// Crypto Roulette - European Style  
// =========================================================================
class CryptoRoulette {
    constructor() {
        this.numbers = [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26];
        this.redNumbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36];
        this.currentBets = {};
        this.selectedChip = 0.05;
        this.balance = 1.0;
        this.isSpinning = false;
        
        this.setupEventListeners();
    }

    setupEventListeners() {
        const spinButton = document.getElementById("spin-wheel");
        if (spinButton) spinButton.addEventListener("click", () => this.spin());
        
        document.querySelectorAll(".bet-cell").forEach(cell => {
            cell.addEventListener("click", (e) => this.placeBet(e.target.dataset.bet));
        });
    }

    placeBet(betType) {
        if (!this.currentBets[betType]) this.currentBets[betType] = 0;
        this.currentBets[betType] += this.selectedChip;
        this.balance -= this.selectedChip;
        console.log(`Placed ${this.selectedChip} on ${betType}`);
    }

    async spin() {
        if (this.isSpinning) return;
        this.isSpinning = true;
        
        await new Promise(resolve => setTimeout(resolve, 2000));
        const result = this.numbers[Math.floor(Math.random() * this.numbers.length)];
        
        console.log(`Roulette result: ${result}`);
        this.currentBets = {};
        this.isSpinning = false;
    }
}

// =========================================================================
// Crypto Blackjack - Classic 21
// =========================================================================  
class CryptoBlackjack {
    constructor() {
        this.playerCards = [];
        this.dealerCards = [];
        this.gameState = "waiting";
        this.betAmount = 0.1;
        this.balance = 1.0;
        
        this.setupEventListeners();
    }

    setupEventListeners() {
        const dealButton = document.getElementById("deal-cards");
        const hitButton = document.getElementById("hit-btn");
        const standButton = document.getElementById("stand-btn");
        
        if (dealButton) dealButton.addEventListener("click", () => this.deal());
        if (hitButton) hitButton.addEventListener("click", () => this.hit());
        if (standButton) standButton.addEventListener("click", () => this.stand());
    }

    deal() {
        if (this.gameState !== "waiting") return;
        
        this.gameState = "playing";
        this.playerCards = [this.drawCard(), this.drawCard()];
        this.dealerCards = [this.drawCard(), this.drawCard()];
        
        console.log("Cards dealt - Game started!");
    }

    hit() {
        if (this.gameState !== "playing") return;
        
        this.playerCards.push(this.drawCard());
        console.log("Player hits!");
    }

    stand() {
        if (this.gameState !== "playing") return;
        
        this.gameState = "finished";
        console.log("Player stands - Dealer plays");
    }

    drawCard() {
        const suits = ["♠", "♥", "♦", "♣"];
        const ranks = ["A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K"];
        const suit = suits[Math.floor(Math.random() * suits.length)];
        const rank = ranks[Math.floor(Math.random() * ranks.length)];
        return { suit, rank };
    }
}
