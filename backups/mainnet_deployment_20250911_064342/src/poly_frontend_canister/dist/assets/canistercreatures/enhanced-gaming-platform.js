// 🎮 ENHANCED GAMING PLATFORM - NEXT-GENERATION GAMES
// Advanced casino games with crypto themes and modern mechanics

class EnhancedGamingPlatform {
    constructor() {
        this.games = {
            cryptoSlots: new CryptoSlots(),
            cryptoPoker: new CryptoPoker(),
            cryptoBlackjack: new CryptoBlackjack(),
            chainWars: new ChainWars(),
            cryptoRoulette: new CryptoRoulette(),
            crashGame: new CrashGame(),
            diceRoll: new DiceRoll(),
            coinFlip: new CoinFlip(),
            cryptoLottery: new CryptoLottery()
        };
        
        this.supportedTokens = ['POLY', 'ckBTC', 'FUNNAI', 'ICP', 'ckETH', 'ckUSDC'];
        this.initializeEnhancedGaming();
    }
    
    initializeEnhancedGaming() {
        console.log('🚀 Enhanced Gaming Platform Loaded');
        console.log('🎮 Available Games:', Object.keys(this.games).length);
        console.log('💰 Supported Tokens:', this.supportedTokens.length);
    }
}

// ═══════════════════════════════════════════════════════════════
// 🎰 ENHANCED CRYPTO SLOTS - 5-REEL MODERN SLOT MACHINE
// ═══════════════════════════════════════════════════════════════
class CryptoSlots {
    constructor() {
        this.reelCount = 5;
        this.symbolSets = {
            crypto: ['₿', '⟡', '◊', '🚀', '💎', '⚡', '🌙', '⭐', '🔥', '💰'],
            polyglot: ['🐂', '🐻', '🎯', '🌐', '💜', '🎪', '🎭', '🏆', '👑', '💎'],
            space: ['🚀', '🌙', '⭐', '🌟', '🪐', '🛸', '☄️', '🌌', '💫', '🔮']
        };
        
        this.payoutTable = {
            '₿': { 5: 1000, 4: 100, 3: 25, 2: 5 },
            '💎': { 5: 500, 4: 50, 3: 15, 2: 3 },
            '🚀': { 5: 200, 4: 25, 3: 10, 2: 2 },
            '⚡': { 5: 150, 4: 20, 3: 8, 2: 2 },
            '🐂': { 5: 100, 4: 15, 3: 6, 2: 1 },
            'default': { 5: 50, 4: 10, 3: 4, 2: 1 }
        };
        
        this.specialFeatures = {
            wildSymbol: '🌟',
            scatterSymbol: '🎯',
            bonusSymbol: '🏆',
            jackpotSymbol: '👑'
        };
    }
    
    generateModernSlotHTML() {
        return `
        <div class="crypto-slots-enhanced">
            <div class="slot-header">
                <h3>🎰 CryptoSlots Deluxe</h3>
                <div class="jackpot-display">
                    <span class="jackpot-label">MEGA JACKPOT</span>
                    <span class="jackpot-amount">₿ 5.847</span>
                </div>
            </div>
            
            <div class="slot-machine-enhanced">
                <div class="slot-frame">
                    ${this.generateReels()}
                </div>
                
                <div class="paylines-display">
                    <div class="payline active" data-line="1"></div>
                    <div class="payline active" data-line="2"></div>
                    <div class="payline active" data-line="3"></div>
                </div>
            </div>
            
            <div class="game-controls-enhanced">
                <div class="bet-section">
                    <div class="token-selector">
                        <label>Token:</label>
                        <select class="token-select-enhanced">
                            <option value="ckBTC">₿ ckBTC</option>
                            <option value="POLY">💜 POLY</option>
                            <option value="FUNNAI">🎪 FUNNAI</option>
                        </select>
                    </div>
                    
                    <div class="bet-amount-section">
                        <label>Bet Amount:</label>
                        <div class="bet-controls">
                            <button class="bet-btn" onclick="adjustBet(-0.001)">-</button>
                            <input type="number" class="bet-input-enhanced" value="0.010" step="0.001">
                            <button class="bet-btn" onclick="adjustBet(0.001)">+</button>
                        </div>
                    </div>
                </div>
                
                <div class="action-buttons">
                    <button class="spin-button-enhanced" onclick="spinReels()">
                        <span class="spin-text">SPIN</span>
                        <span class="spin-cost">0.010 ckBTC</span>
                    </button>
                    <button class="max-bet-button" onclick="maxBet()">MAX BET</button>
                    <button class="auto-spin-button" onclick="toggleAutoSpin()">AUTO</button>
                </div>
            </div>
            
            <div class="game-stats-enhanced">
                <div class="stat-item">
                    <span class="stat-label">Balance:</span>
                    <span class="stat-value">₿ 2.847</span>
                </div>
                <div class="stat-item">
                    <span class="stat-label">Last Win:</span>
                    <span class="stat-value win">₿ 0.156</span>
                </div>
                <div class="stat-item">
                    <span class="stat-label">Total Won:</span>
                    <span class="stat-value">₿ 12.934</span>
                </div>
            </div>
        </div>
        `;
    }
    
    generateReels() {
        let reelsHTML = '';
        for (let i = 1; i <= this.reelCount; i++) {
            reelsHTML += `
                <div class="reel-enhanced" id="reel-${i}">
                    <div class="reel-strip">
                        <div class="symbol-slot">💎</div>
                        <div class="symbol-slot">₿</div>
                        <div class="symbol-slot">🚀</div>
                        <div class="symbol-slot">⚡</div>
                        <div class="symbol-slot">🐂</div>
                    </div>
                </div>
            `;
        }
        return reelsHTML;
    }
}

// ═══════════════════════════════════════════════════════════════
// 🃏 CRYPTO POKER - TEXAS HOLD'EM WITH CRYPTO BETTING
// ═══════════════════════════════════════════════════════════════
class CryptoPoker {
    constructor() {
        this.gameType = 'Texas Hold\'em';
        this.maxPlayers = 6;
        this.blinds = { small: 0.001, big: 0.002 }; // ckBTC
        this.handRankings = [
            'High Card', 'Pair', 'Two Pair', 'Three of a Kind',
            'Straight', 'Flush', 'Full House', 'Four of a Kind',
            'Straight Flush', 'Royal Flush'
        ];
    }
    
    generatePokerHTML() {
        return `
        <div class="crypto-poker-table">
            <div class="poker-header">
                <h3>🃏 Crypto Poker - Texas Hold'em</h3>
                <div class="table-info">
                    <span>Blinds: ${this.blinds.small}/${this.blinds.big} ckBTC</span>
                    <span class="players-count">4/6 Players</span>
                </div>
            </div>
            
            <div class="poker-table-layout">
                <div class="community-cards">
                    <div class="card-slot" id="flop-1">🂠</div>
                    <div class="card-slot" id="flop-2">🂠</div>
                    <div class="card-slot" id="flop-3">🂠</div>
                    <div class="card-slot" id="turn">🂠</div>
                    <div class="card-slot" id="river">🂠</div>
                </div>
                
                <div class="pot-display">
                    <span class="pot-label">POT</span>
                    <span class="pot-amount">₿ 0.148</span>
                </div>
                
                <div class="player-positions">
                    ${this.generatePlayerSeats()}
                </div>
            </div>
            
            <div class="player-hand">
                <div class="hole-cards">
                    <div class="card" id="hole-1">🂠</div>
                    <div class="card" id="hole-2">🂠</div>
                </div>
                
                <div class="poker-actions">
                    <button class="poker-btn fold-btn">FOLD</button>
                    <button class="poker-btn check-btn">CHECK</button>
                    <button class="poker-btn call-btn">CALL 0.002</button>
                    <button class="poker-btn raise-btn">RAISE</button>
                    <button class="poker-btn all-in-btn">ALL IN</button>
                </div>
                
                <div class="bet-slider-container">
                    <input type="range" class="bet-slider" min="0.002" max="1.000" step="0.001" value="0.010">
                    <span class="bet-amount-display">₿ 0.010</span>
                </div>
            </div>
        </div>
        `;
    }
    
    generatePlayerSeats() {
        let seatsHTML = '';
        for (let i = 1; i <= 6; i++) {
            seatsHTML += `
                <div class="player-seat seat-${i}">
                    <div class="player-avatar">👤</div>
                    <div class="player-info">
                        <span class="player-name">Player ${i}</span>
                        <span class="player-stack">₿ 2.456</span>
                    </div>
                    <div class="player-cards">
                        <div class="card-back"></div>
                        <div class="card-back"></div>
                    </div>
                </div>
            `;
        }
        return seatsHTML;
    }
}

// ═══════════════════════════════════════════════════════════════
// 🎯 CRASH GAME - MULTIPLIER PREDICTION GAME
// ═══════════════════════════════════════════════════════════════
class CrashGame {
    constructor() {
        this.maxMultiplier = 100;
        this.minMultiplier = 1.01;
        this.gameHistory = [];
    }
    
    generateCrashGameHTML() {
        return `
        <div class="crash-game-container">
            <div class="crash-header">
                <h3>🚀 Crash - Multiplier Game</h3>
                <div class="game-status">
                    <span class="status-indicator starting">Starting in 5s...</span>
                </div>
            </div>
            
            <div class="crash-chart-container">
                <canvas id="crash-chart" width="600" height="300"></canvas>
                <div class="multiplier-display">
                    <span class="current-multiplier">1.00x</span>
                </div>
            </div>
            
            <div class="crash-controls">
                <div class="bet-section-crash">
                    <input type="number" class="crash-bet-input" value="0.010" step="0.001" min="0.001">
                    <select class="crash-token-select">
                        <option value="ckBTC">ckBTC</option>
                        <option value="POLY">POLY</option>
                    </select>
                </div>
                
                <div class="crash-actions">
                    <button class="place-bet-btn">PLACE BET</button>
                    <button class="cash-out-btn" disabled>CASH OUT</button>
                    <button class="auto-cash-btn">AUTO @ 2.00x</button>
                </div>
            </div>
            
            <div class="crash-history">
                <h4>Recent Crashes:</h4>
                <div class="crash-history-list">
                    <span class="crash-result high">15.67x</span>
                    <span class="crash-result low">1.23x</span>
                    <span class="crash-result medium">4.89x</span>
                    <span class="crash-result low">1.08x</span>
                    <span class="crash-result high">12.34x</span>
                </div>
            </div>
        </div>
        `;
    }
}

// ═══════════════════════════════════════════════════════════════
// 🎲 ENHANCED DICE GAME
// ═══════════════════════════════════════════════════════════════
class DiceRoll {
    constructor() {
        this.minRoll = 1;
        this.maxRoll = 100;
        this.defaultWinChance = 50;
    }
    
    generateDiceGameHTML() {
        return `
        <div class="dice-game-enhanced">
            <div class="dice-header">
                <h3>🎲 Crypto Dice - Provably Fair</h3>
                <div class="fairness-info">
                    <span>🔐 Provably Fair</span>
                    <button class="verify-btn">VERIFY</button>
                </div>
            </div>
            
            <div class="dice-main-area">
                <div class="dice-visual">
                    <div class="dice-container">
                        <div class="dice-result">42</div>
                        <div class="dice-animation">🎲</div>
                    </div>
                </div>
                
                <div class="dice-controls">
                    <div class="prediction-section">
                        <label>Roll Under:</label>
                        <input type="range" class="roll-slider" min="2" max="98" value="50">
                        <span class="roll-value">50</span>
                    </div>
                    
                    <div class="win-chance-display">
                        <span>Win Chance: <strong>50%</strong></span>
                        <span>Payout: <strong>1.98x</strong></span>
                    </div>
                    
                    <div class="bet-controls-dice">
                        <input type="number" class="dice-bet-input" value="0.010" step="0.001">
                        <button class="roll-dice-btn">ROLL DICE</button>
                    </div>
                </div>
            </div>
        </div>
        `;
    }
}

// Export for use in gaming platform
if (typeof module !== 'undefined' && module.exports) {
    module.exports = EnhancedGamingPlatform;
}
