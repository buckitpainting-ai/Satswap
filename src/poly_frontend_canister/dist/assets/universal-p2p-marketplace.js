// UNIVERSAL TOKEN P2P MARKETPLACE - Any Token, Any Payment Method
// Enhanced P2P system with ZenSwap integration

class UniversalP2PMarketplace {
    constructor() {
        this.supportedTokens = new Map();
        this.loadSupportedTokens();
    }

    async loadSupportedTokens() {
        try {
            // Get all tokens supported by ZenSwap
            const tokens = await window.p2pIntegration.canisterService.walletActor.getSupportedTokens();
            
            // Token metadata
            const tokenInfo = {
                'gw5zd-ziaaa-aaaan-qz5tq-cai': { symbol: 'ckBTC', name: 'Chain Key Bitcoin', decimals: 8 },
                'h3t5n-waaaa-aaaan-qz5ua-cai': { symbol: 'ckETH', name: 'Chain Key Ethereum', decimals: 18 },
                'h4s3z-3yaaa-aaaan-qz5uq-cai': { symbol: 'ckSOL', name: 'Chain Key Solana', decimals: 9 },
                'hvrqf-nqaaa-aaaan-qz5va-cai': { symbol: 'ckUSDC', name: 'Chain Key USDC', decimals: 6 },
                'xn3rq-diaaa-aaaao-a4owa-cai': { symbol: 'POLY', name: 'Polyglot Token', decimals: 8 },
                'hhxh4-baaaa-aaaan-qz5wa-cai': { symbol: 'FunnAI', name: 'Funny AI Token', decimals: 6 }
            };

            tokens.forEach(tokenId => {
                const info = tokenInfo[tokenId] || { symbol: 'UNKNOWN', name: 'Unknown Token', decimals: 6 };
                this.supportedTokens.set(tokenId, info);
            });

            console.log('✅ Loaded supported tokens:', this.supportedTokens);
        } catch (error) {
            console.error('❌ Error loading supported tokens:', error);
        }
    }

    // Enhanced P2P Buy Modal with token selection
    createUniversalBuyModal() {
        const modal = document.createElement('div');
        modal.className = 'p2p-modal-overlay';
        modal.innerHTML = `
            <div class="p2p-modal">
                <div class="p2p-modal-header">
                    <h2>🚀 Buy Any Crypto via P2P</h2>
                    <span class="p2p-close">&times;</span>
                </div>
                
                <div class="p2p-modal-content">
                    <div class="token-selection-section">
                        <h3>💎 Select Token to Buy</h3>
                        <div class="token-grid">
                            ${this.renderTokenGrid()}
                        </div>
                    </div>

                    <div class="amount-section">
                        <div class="input-group">
                            <label>💰 Fiat Amount</label>
                            <input type="number" id="fiatAmount" placeholder="1000" min="10" max="50000">
                            <select id="currency">
                                <option value="USD">USD 🇺🇸</option>
                                <option value="EUR">EUR 🇪🇺</option>
                                <option value="GBP">GBP 🇬🇧</option>
                                <option value="CAD">CAD 🇨🇦</option>
                                <option value="AUD">AUD 🇦🇺</option>
                            </select>
                        </div>
                        
                        <div class="estimated-crypto">
                            <span id="cryptoEstimate">Select token and enter amount</span>
                        </div>
                    </div>

                    <div class="payment-methods-section">
                        <h3>💳 Payment Methods</h3>
                        <div class="payment-methods-grid">
                            ${this.renderPaymentMethods()}
                        </div>
                    </div>

                    <div class="location-section">
                        <h3>📍 Your Location</h3>
                        <div class="location-inputs">
                            <input type="text" id="country" placeholder="Country">
                            <input type="text" id="region" placeholder="State/Region">  
                            <input type="text" id="city" placeholder="City">
                        </div>
                        <button id="detectLocation" class="detect-btn">📍 Auto-detect</button>
                    </div>

                    <div class="fee-section">
                        <label>⚡ Max Fee</label>
                        <input type="range" id="maxFee" min="0.1" max="3" step="0.1" value="1">
                        <span id="feeDisplay">1.0%</span>
                        <div class="fee-comparison">
                            <span class="traditional">Traditional: 3-5% 📈</span>
                            <span class="p2p">P2P: <span id="p2pFee">1.0%</span> 📉</span>
                            <span class="savings">Savings: <span id="savings">70%</span> 💰</span>
                        </div>
                    </div>

                    <div class="validator-preview">
                        <h3>💎 Available Validators</h3>
                        <div id="validatorPreview">Finding validators near you...</div>
                    </div>

                    <button id="postRequest" class="post-request-btn">
                        🚀 Post Buy Request
                    </button>
                </div>
            </div>
        `;

        document.body.appendChild(modal);
        this.setupUniversalModalEvents(modal);
        return modal;
    }

    renderTokenGrid() {
        let html = '';
        for (const [tokenId, info] of this.supportedTokens) {
            html += `
                <div class="token-card" data-token="${tokenId}">
                    <div class="token-icon">${this.getTokenIcon(info.symbol)}</div>
                    <div class="token-info">
                        <div class="token-symbol">${info.symbol}</div>
                        <div class="token-name">${info.name}</div>
                    </div>
                    <div class="token-stats">
                        <span class="available-validators">📊 Finding validators...</span>
                    </div>
                </div>
            `;
        }
        return html;
    }

    renderPaymentMethods() {
        const methods = [
            { id: 'Venmo', name: 'Venmo', icon: '📱', region: 'US' },
            { id: 'CashApp', name: 'CashApp', icon: '💰', region: 'US' },
            { id: 'Zelle', name: 'Zelle', icon: '⚡', region: 'US' },
            { id: 'SEPA', name: 'SEPA', icon: '🏦', region: 'EU' },
            { id: 'Revolut', name: 'Revolut', icon: '🔄', region: 'Global' },
            { id: 'Wise', name: 'Wise', icon: '🌍', region: 'Global' },
            { id: 'Alipay', name: 'Alipay', icon: '🔵', region: 'CN' },
            { id: 'UPI', name: 'UPI', icon: '🇮🇳', region: 'IN' },
            { id: 'PIX', name: 'PIX', icon: '🇧🇷', region: 'BR' },
            { id: 'MPesa', name: 'M-Pesa', icon: '📱', region: 'KE' }
        ];

        return methods.map(method => `
            <div class="payment-method" data-method="${method.id}">
                <span class="method-icon">${method.icon}</span>
                <span class="method-name">${method.name}</span>
                <span class="method-region">${method.region}</span>
            </div>
        `).join('');
    }

    getTokenIcon(symbol) {
        const icons = {
            'ckBTC': '₿',
            'ckETH': 'Ξ', 
            'ckSOL': '◎',
            'ckUSDC': '$',
            'POLY': '🔷',
            'FunnAI': '🤖'
        };
        return icons[symbol] || '🪙';
    }

    setupUniversalModalEvents(modal) {
        // Token selection
        modal.querySelectorAll('.token-card').forEach(card => {
            card.addEventListener('click', () => {
                modal.querySelectorAll('.token-card').forEach(c => c.classList.remove('selected'));
                card.classList.add('selected');
                this.updateEstimate(modal);
            });
        });

        // Payment method selection
        modal.querySelectorAll('.payment-method').forEach(method => {
            method.addEventListener('click', () => {
                method.classList.toggle('selected');
            });
        });

        // Amount changes
        modal.querySelector('#fiatAmount').addEventListener('input', () => this.updateEstimate(modal));
        modal.querySelector('#currency').addEventListener('change', () => this.updateEstimate(modal));

        // Fee slider
        const feeSlider = modal.querySelector('#maxFee');
        feeSlider.addEventListener('input', () => {
            const fee = parseFloat(feeSlider.value);
            modal.querySelector('#feeDisplay').textContent = fee.toFixed(1) + '%';
            modal.querySelector('#p2pFee').textContent = fee.toFixed(1) + '%';
            
            const traditionalFee = 4.0; // Average traditional fee
            const savings = Math.round(((traditionalFee - fee) / traditionalFee) * 100);
            modal.querySelector('#savings').textContent = Math.max(0, savings) + '%';
        });

        // Post request
        modal.querySelector('#postRequest').addEventListener('click', () => this.postUniversalRequest(modal));

        // Close modal
        modal.querySelector('.p2p-close').addEventListener('click', () => modal.remove());
        modal.addEventListener('click', (e) => {
            if (e.target === modal) modal.remove();
        });
    }

    async updateEstimate(modal) {
        const selectedToken = modal.querySelector('.token-card.selected');
        const fiatAmount = parseFloat(modal.querySelector('#fiatAmount').value) || 0;
        
        if (!selectedToken || !fiatAmount) {
            modal.querySelector('#cryptoEstimate').textContent = 'Select token and enter amount';
            return;
        }

        const tokenId = selectedToken.dataset.token;
        const tokenInfo = this.supportedTokens.get(tokenId);
        
        // Mock price calculation (would be real price from oracle)
        const mockPrices = {
            'ckBTC': 65000,
            'ckETH': 3500,
            'ckSOL': 150,
            'ckUSDC': 1,
            'POLY': 0.50,
            'FunnAI': 0.001
        };

        const price = mockPrices[tokenInfo.symbol] || 1;
        const cryptoAmount = (fiatAmount / price).toFixed(6);
        
        modal.querySelector('#cryptoEstimate').innerHTML = `
            ≈ ${cryptoAmount} ${tokenInfo.symbol}
            <span class="price-note">@ $${price.toLocaleString()}</span>
        `;
    }

    async postUniversalRequest(modal) {
        try {
            const selectedToken = modal.querySelector('.token-card.selected');
            if (!selectedToken) {
                alert('Please select a token');
                return;
            }

            const tokenId = selectedToken.dataset.token;
            const fiatAmount = parseFloat(modal.querySelector('#fiatAmount').value) * 100; // Convert to cents
            const currency = modal.querySelector('#currency').value;
            
            const selectedMethods = Array.from(modal.querySelectorAll('.payment-method.selected'))
                .map(method => method.dataset.method);
            
            if (selectedMethods.length === 0) {
                alert('Please select at least one payment method');
                return;
            }

            // Calculate crypto amount (mock calculation)
            const tokenInfo = this.supportedTokens.get(tokenId);
            const mockPrice = 65000; // Would get real price
            const cryptoAmount = Math.floor((fiatAmount / 100) / mockPrice * Math.pow(10, tokenInfo.decimals));

            const location = {
                country: modal.querySelector('#country').value || 'Unknown',
                region: modal.querySelector('#region').value || 'Unknown', 
                city: modal.querySelector('#city').value || 'Unknown',
                latitude: null,
                longitude: null
            };

            const maxFeePercent = Math.floor(parseFloat(modal.querySelector('#maxFee').value) * 100);

            console.log('🚀 Posting universal buy request:', {
                tokenId, cryptoAmount, fiatAmount, currency, selectedMethods, location, maxFeePercent
            });

            // Post to enhanced P2P system
            const result = await window.p2pIntegration.canisterService.walletActor.postBuyRequest(
                tokenId,
                cryptoAmount,
                fiatAmount,
                currency,
                selectedMethods,
                location,
                maxFeePercent,
                60, // 1 hour timeout
                [['requestType', 'universal'], ['tokenSymbol', tokenInfo.symbol]]
            );

            alert(`✅ Universal buy request posted! Request ID: ${result.id}`);
            modal.remove();

        } catch (error) {
            console.error('❌ Error posting universal request:', error);
            alert('Error posting request: ' + error.message);
        }
    }
}

// Initialize Universal P2P Marketplace
window.addEventListener('DOMContentLoaded', () => {
    // Wait for dependencies to load
    const initializeP2P = () => {
        if (window.p2pIntegration || window.canisterService) {
            window.universalP2P = new UniversalP2PMarketplace();
            console.log('🚀 Universal P2P Marketplace initialized!');
        } else {
            console.log('⏳ Waiting for dependencies...');
            setTimeout(initializeP2P, 100);
        }
    };
    
    initializeP2P();
});

// Backup initialization for when p2pIntegration loads later
window.initializeUniversalP2P = () => {
    if (!window.universalP2P) {
        window.universalP2P = new UniversalP2PMarketplace();
        console.log('🚀 Universal P2P Marketplace initialized (backup)!');
    }
};

export { UniversalP2PMarketplace };
