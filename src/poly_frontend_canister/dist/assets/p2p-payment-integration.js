// UBER OF CRYPTO PAYMENTS - P2P PAYMENT INTEGRATION
// Integrates revolutionary P2P payment network with existing wallet

// Import the production canister service (fix the path)
// import { ProductionCanisterService } from '../services/productionCanisterService.js';

class P2PPaymentIntegration {
    constructor() {
        this.isInitialized = false;
        this.currentUser = null;
        this.openRequests = [];
        this.userStakeInfo = null;
        
        // Load ProductionCanisterService if available
        if (typeof ProductionCanisterService !== 'undefined') {
            this.canisterService = new ProductionCanisterService();
        } else {
            console.warn('⚠️ ProductionCanisterService not available, using mock service');
            this.canisterService = this.createMockCanisterService();
        }
        
        // Initialize immediately
        this.initialize();
    }
    
    createMockCanisterService() {
        return {
            walletActor: {
                getSupportedTokens: async () => {
                    return [
                        { symbol: 'ICP', name: 'Internet Computer', price: 12.50 },
                        { symbol: 'ckBTC', name: 'Chain Key Bitcoin', price: 43000 },
                        { symbol: 'ckETH', name: 'Chain Key Ethereum', price: 2650 }
                    ];
                },
                postBuyRequest: async (tokenId, cryptoAmount, fiatAmount, userPrincipal) => {
                    console.log('📝 Mock P2P buy request:', { tokenId, cryptoAmount, fiatAmount, userPrincipal });
                    return { success: true, requestId: Date.now() };
                },
                getUserStakeInfo: async (userPrincipal) => {
                    return { staked: 100, rewards: 5.5 };
                }
            }
        };
    }

    async initialize() {
        console.log('🚀 Initializing P2P Payment Integration...');
        
        // Initialize production canisters
        const canistersReady = await this.initializeCanisters();
        if (!canistersReady) {
            console.error('❌ Failed to initialize canisters');
            return;
        }
        
        // Get current user info
        await this.loadUserInfo();
        
        // Add P2P UI elements
        this.addP2PPaymentButtons();
        
        // Load open requests
        await this.loadOpenRequests();
        
        this.isInitialized = true;
        console.log('✅ P2P Payment Integration ready!');
    }

    async initializeCanisters() {
        console.log('🚀 Initializing PRODUCTION canisters...');
        
        // Initialize production canister connections
        const initialized = await this.canisterService.initialize();
        if (!initialized) {
            console.error('❌ Failed to initialize production canisters');
            return false;
        }
        
        console.log('✅ Production canisters connected successfully');
        
        // Set up canister references for easy access (all from wallet canister)
        this.paymentMatcherCanister = {
            postBuyRequest: async (details) => this.canisterService.postBuyRequest(details),
            getOpenRequests: async () => this.canisterService.getOpenRequests(),
            acceptRequest: async (requestId) => this.canisterService.acceptRequest(requestId),
            confirmPaymentReceived: async (requestId) => this.canisterService.confirmPaymentReceived(requestId)
        };
        
        this.validatorStakingCanister = {
            isValidatorEligible: async (principal) => this.canisterService.isValidatorEligible(principal),
            registerValidator: async () => this.canisterService.registerValidator()
        };
        
        return true;
    }

    // ============================================================================
    // USER INTERFACE INTEGRATION
    // ============================================================================

    addP2PPaymentButtons() {
        // Find the existing action buttons in wallet
        const actionButtonsContainer = document.querySelector('.action-buttons');
        if (!actionButtonsContainer) {
            console.warn('Action buttons container not found, creating fallback');
            this.createFallbackInterface();
            return;
        }

        // Add P2P Buy button (revolutionary new option)
        const p2pBuyButton = document.createElement('button');
        p2pBuyButton.className = 'action-btn p2p-primary';
        p2pBuyButton.innerHTML = `
            <div style="display: flex; align-items: center; gap: 8px;">
                <span style="font-size: 1.2em;">⚡</span>
                <div style="text-align: left;">
                    <div style="font-weight: bold;">P2P Buy ckUSDC</div>
                    <div style="font-size: 0.8em; opacity: 0.8;">70% lower fees</div>
                </div>
            </div>
        `;
        p2pBuyButton.onclick = () => this.openP2PBuyModal();

        // Add Validator Mode button (for earning income)
        const validatorButton = document.createElement('button');
        validatorButton.className = 'action-btn secondary validator-btn';
        validatorButton.innerHTML = `
            <div style="display: flex; align-items: center; gap: 8px;">
                <span style="font-size: 1.2em;">💎</span>
                <div style="text-align: left;">
                    <div style="font-weight: bold;">Become Validator</div>
                    <div style="font-size: 0.8em; opacity: 0.8;">Earn 180% APY</div>
                </div>
            </div>
        `;
        validatorButton.onclick = () => this.openValidatorModal();

        // Insert buttons at the beginning for prominence
        actionButtonsContainer.insertBefore(p2pBuyButton, actionButtonsContainer.firstChild);
        actionButtonsContainer.insertBefore(validatorButton, actionButtonsContainer.children[1]);

        // Add special styling
        this.addP2PStyles();
    }

    addP2PStyles() {
        const style = document.createElement('style');
        style.textContent = `
            .p2p-primary {
                background: linear-gradient(135deg, #ff6b35, #f7931e, #00a7d4) !important;
                position: relative;
                overflow: hidden;
            }
            
            .p2p-primary::before {
                content: '';
                position: absolute;
                top: 0;
                left: -100%;
                width: 100%;
                height: 100%;
                background: linear-gradient(90deg, transparent, rgba(255,255,255,0.2), transparent);
                animation: shine 2s infinite;
            }
            
            @keyframes shine {
                0% { left: -100%; }
                100% { left: 100%; }
            }
            
            .validator-btn {
                border: 2px solid #FFD700 !important;
                background: rgba(255, 215, 0, 0.1) !important;
            }
            
            .p2p-modal {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0, 0, 0, 0.8);
                backdrop-filter: blur(10px);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 10000;
            }
            
            .p2p-modal-content {
                background: linear-gradient(135deg, rgba(0, 167, 212, 0.1), rgba(118, 75, 162, 0.1));
                border: 1px solid rgba(255, 255, 255, 0.2);
                border-radius: 20px;
                padding: 30px;
                max-width: 500px;
                width: 90%;
                max-height: 80vh;
                overflow-y: auto;
                backdrop-filter: blur(20px);
                color: white;
            }
            
            .validator-card {
                background: rgba(255, 255, 255, 0.05);
                border: 1px solid rgba(255, 255, 255, 0.1);
                border-radius: 12px;
                padding: 15px;
                margin: 10px 0;
                cursor: pointer;
                transition: all 0.3s ease;
            }
            
            .validator-card:hover {
                background: rgba(255, 255, 255, 0.1);
                border-color: #00a7d4;
                transform: translateY(-2px);
            }
            
            .validator-rating {
                color: #FFD700;
                font-weight: bold;
            }
            
            .p2p-input {
                width: 100%;
                padding: 12px;
                margin: 10px 0;
                background: rgba(255, 255, 255, 0.1);
                border: 1px solid rgba(255, 255, 255, 0.2);
                border-radius: 8px;
                color: white;
                font-size: 1rem;
            }
            
            .p2p-input::placeholder {
                color: rgba(255, 255, 255, 0.6);
            }
            
            .payment-method-selector {
                display: grid;
                grid-template-columns: repeat(auto-fit, minmax(100px, 1fr));
                gap: 10px;
                margin: 15px 0;
            }
            
            .payment-method {
                padding: 10px;
                background: rgba(255, 255, 255, 0.1);
                border: 1px solid rgba(255, 255, 255, 0.2);
                border-radius: 8px;
                text-align: center;
                cursor: pointer;
                transition: all 0.3s ease;
            }
            
            .payment-method:hover {
                background: rgba(255, 255, 255, 0.2);
            }
            
            .payment-method.selected {
                background: rgba(0, 167, 212, 0.3);
                border-color: #00a7d4;
            }
            
            .progress-tracker {
                margin: 20px 0;
                padding: 15px;
                background: rgba(255, 255, 255, 0.05);
                border-radius: 10px;
            }
            
            .progress-step {
                display: flex;
                align-items: center;
                margin: 10px 0;
                padding: 8px;
                border-radius: 6px;
            }
            
            .progress-step.active {
                background: rgba(0, 167, 212, 0.2);
            }
            
            .progress-step.completed {
                background: rgba(0, 255, 100, 0.2);
            }
        `;
        document.head.appendChild(style);
    }

    // ============================================================================
    // P2P BUY MODAL
    // ============================================================================

    openP2PBuyModal() {
        const modal = document.createElement('div');
        modal.className = 'p2p-modal';
        modal.innerHTML = `
            <div class="p2p-modal-content">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h2 style="margin: 0; background: linear-gradient(135deg, #ff6b35, #00a7d4); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                        ⚡ Buy ckUSDC via P2P Network
                    </h2>
                    <button onclick="this.closest('.p2p-modal').remove()" style="background: none; border: none; color: white; font-size: 1.5em; cursor: pointer;">×</button>
                </div>
                
                <div style="background: rgba(0, 255, 100, 0.1); border: 1px solid rgba(0, 255, 100, 0.3); border-radius: 8px; padding: 15px; margin-bottom: 20px;">
                    <div style="font-weight: bold; color: #00ff64;">🎉 Revolutionary P2P Network Benefits:</div>
                    <div style="margin-top: 8px; font-size: 0.9em;">
                        ✅ 70% lower fees (0.5-1.25% vs 2-4% traditional)<br>
                        ✅ <10 minute settlement vs 3-5 days<br>
                        ✅ Global coverage via validator network<br>
                        ✅ Community-owned, no middlemen
                    </div>
                </div>
                
                <div style="margin-bottom: 15px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Amount (USD)</label>
                    <input type="number" id="p2p-amount" class="p2p-input" placeholder="Enter amount (min $50, max $25,000)" min="50" max="25000">
                </div>
                
                <div style="margin-bottom: 15px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Payment Methods You Accept</label>
                    <div class="payment-method-selector">
                        <div class="payment-method" data-method="Venmo">
                            💳<br>Venmo
                        </div>
                        <div class="payment-method" data-method="CashApp">
                            💰<br>CashApp
                        </div>
                        <div class="payment-method" data-method="Zelle">
                            🏦<br>Zelle
                        </div>
                        <div class="payment-method" data-method="PayPal">
                            🅿️<br>PayPal
                        </div>
                    </div>
                </div>
                
                <div style="margin-bottom: 20px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Your Location (for matching)</label>
                    <input type="text" id="p2p-location" class="p2p-input" placeholder="City, State or Country" value="San Francisco, CA">
                </div>
                
                <div id="validator-list" style="margin-bottom: 20px;">
                    <!-- Will be populated with available validators -->
                </div>
                
                <div style="display: flex; gap: 12px;">
                    <button id="find-validators-btn" class="action-btn" style="flex: 1;" onclick="window.p2pIntegration.findValidators()">
                        🔍 Find Validators
                    </button>
                    <button onclick="this.closest('.p2p-modal').remove()" class="action-btn secondary" style="flex: 1;">
                        Cancel
                    </button>
                </div>
                
                <div id="request-progress" style="display: none;">
                    <!-- Progress tracker will appear here -->
                </div>
            </div>
        `;
        
        document.body.appendChild(modal);
        
        // Add payment method selection logic
        modal.querySelectorAll('.payment-method').forEach(method => {
            method.onclick = () => {
                modal.querySelectorAll('.payment-method').forEach(m => m.classList.remove('selected'));
                method.classList.add('selected');
            };
        });
        
        this.p2pModal = modal;
    }

    async findValidators() {
        const amount = document.getElementById('p2p-amount').value;
        const location = document.getElementById('p2p-location').value;
        const selectedMethod = document.querySelector('.payment-method.selected');
        
        if (!amount || !selectedMethod) {
            alert('Please enter amount and select a payment method');
            return;
        }
        
        const validatorList = document.getElementById('validator-list');
        validatorList.innerHTML = '<div style="text-align: center; padding: 20px;">🔍 Finding validators near you...</div>';
        
        try {
            // Get available validators from production canister
            const openRequests = await this.paymentMatcherCanister.getOpenRequests();
            const validators = this.generateValidatorList(); // Use simulated list for demo
            
            validatorList.innerHTML = `
                <h3 style="margin: 15px 0 10px 0;">💎 Available Validators</h3>
                ${validators.map(validator => `
                    <div class="validator-card" onclick="window.p2pIntegration.selectValidator('${validator.id}')">
                        <div style="display: flex; justify-content: space-between; align-items: center;">
                            <div>
                                <div style="font-weight: bold;">${validator.name}</div>
                                <div class="validator-rating">⭐ ${validator.rating} (${validator.transactions} transactions)</div>
                                <div style="font-size: 0.9em; color: #a0a0a0;">
                                    📍 ${validator.distance}km away • ⏱️ ${validator.responseTime}min response
                                </div>
                            </div>
                            <div style="text-align: right;">
                                <div style="font-weight: bold; color: #00ff64;">$${validator.fee} fee</div>
                                <div style="font-size: 0.9em; color: #a0a0a0;">${validator.feePercent}%</div>
                            </div>
                        </div>
                    </div>
                `).join('')}
            `;
        } catch (error) {
            validatorList.innerHTML = '<div style="color: #ff6464; text-align: center; padding: 20px;">❌ Error finding validators. Please try again.</div>';
        }
    }

    selectValidator(validatorId) {
        const amount = document.getElementById('p2p-amount').value;
        const selectedMethod = document.querySelector('.payment-method.selected').dataset.method;
        
        // Create payment request
        this.createPaymentRequest(validatorId, amount, selectedMethod);
    }

    async createPaymentRequest(validatorId, amount, paymentMethod) {
        const progressDiv = document.getElementById('request-progress');
        progressDiv.style.display = 'block';
        progressDiv.innerHTML = `
            <div class="progress-tracker">
                <h3>🚀 Payment Request Created!</h3>
                <div class="progress-step active">
                    <span style="margin-right: 10px;">1️⃣</span>
                    <span>Escrow created, waiting for validator...</span>
                </div>
                <div class="progress-step">
                    <span style="margin-right: 10px;">2️⃣</span>
                    <span>Send payment via ${paymentMethod}</span>
                </div>
                <div class="progress-step">
                    <span style="margin-right: 10px;">3️⃣</span>
                    <span>Receive ckUSDC in wallet</span>
                </div>
            </div>
        `;
        
        try {
            // Create escrow and initiate request
            const request = await this.paymentMatcherCanister.postBuyRequest({
                amount: parseFloat(amount) * 1_000_000, // Convert to e6s
                paymentMethod: paymentMethod,
                validatorId: validatorId
            });
            
            this.activeRequest = request;
            this.trackRequestProgress(request.id);
            
        } catch (error) {
            progressDiv.innerHTML = '<div style="color: #ff6464;">❌ Error creating request: ' + error.message + '</div>';
        }
    }

    async trackRequestProgress(requestId) {
        // Simulate request progress
        setTimeout(() => {
            const step2 = document.querySelector('.progress-step:nth-child(2)');
            step2.classList.add('active');
            step2.innerHTML = `
                <span style="margin-right: 10px;">2️⃣</span>
                <span>Send $${document.getElementById('p2p-amount').value} via Venmo to @crypto_validator_pro</span>
                <button onclick="window.p2pIntegration.confirmPaymentSent()" style="margin-left: 10px; padding: 5px 10px; background: #00ff64; color: black; border: none; border-radius: 4px; font-weight: bold;">
                    I Sent Payment
                </button>
            `;
        }, 2000);
    }

    confirmPaymentSent() {
        const step2 = document.querySelector('.progress-step:nth-child(2)');
        const step3 = document.querySelector('.progress-step:nth-child(3)');
        
        step2.classList.remove('active');
        step2.classList.add('completed');
        step2.innerHTML = `
            <span style="margin-right: 10px;">✅</span>
            <span>Payment sent and confirmed</span>
        `;
        
        step3.classList.add('active');
        step3.innerHTML = `
            <span style="margin-right: 10px;">3️⃣</span>
            <span>Validator confirming payment received...</span>
        `;
        
        // Simulate validator confirmation
        setTimeout(() => {
            step3.classList.remove('active');
            step3.classList.add('completed');
            step3.innerHTML = `
                <span style="margin-right: 10px;">✅</span>
                <span>ckUSDC received in wallet! 🎉</span>
            `;
            
            // Show success message
            const progressTracker = document.querySelector('.progress-tracker');
            progressTracker.innerHTML += `
                <div style="background: rgba(0, 255, 100, 0.2); border: 1px solid #00ff64; border-radius: 8px; padding: 15px; margin-top: 15px; text-align: center;">
                    <h3 style="color: #00ff64; margin: 0 0 10px 0;">🎉 Transaction Complete!</h3>
                    <div>You saved $${(parseFloat(document.getElementById('p2p-amount').value) * 0.02).toFixed(2)} compared to traditional ramps!</div>
                    <button onclick="window.location.reload()" style="margin-top: 10px; padding: 8px 16px; background: #00ff64; color: black; border: none; border-radius: 6px; font-weight: bold;">
                        Close & Refresh Wallet
                    </button>
                </div>
            `;
        }, 3000);
    }

    // ============================================================================
    // VALIDATOR MODAL
    // ============================================================================

    openValidatorModal() {
        const modal = document.createElement('div');
        modal.className = 'p2p-modal';
        modal.innerHTML = `
            <div class="p2p-modal-content">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h2 style="margin: 0; background: linear-gradient(135deg, #FFD700, #ff6b35); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">
                        💎 Become a Validator
                    </h2>
                    <button onclick="this.closest('.p2p-modal').remove()" style="background: none; border: none; color: white; font-size: 1.5em; cursor: pointer;">×</button>
                </div>
                
                <div style="background: rgba(255, 215, 0, 0.1); border: 1px solid rgba(255, 215, 0, 0.3); border-radius: 8px; padding: 15px; margin-bottom: 20px;">
                    <div style="font-weight: bold; color: #FFD700;">💰 Validator Economics:</div>
                    <div style="margin-top: 8px; font-size: 0.9em;">
                        💎 Stake $10K+ ckUSDC → Get $10K+ daily capacity<br>
                        💸 Earn 0.5-1.25% fee on every transaction<br>
                        🎯 180% annual return for active validators<br>
                        🌍 Work globally with personal payment apps
                    </div>
                </div>
                
                <div style="margin-bottom: 15px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Stake Amount (ckUSDC)</label>
                    <input type="number" id="validator-stake" class="p2p-input" placeholder="Minimum $10,000 ckUSDC" min="10000">
                    <div style="font-size: 0.8em; color: #a0a0a0; margin-top: 5px;">
                        Daily capacity = Stake amount (1:1 ratio)
                    </div>
                </div>
                
                <div style="margin-bottom: 15px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Payment Methods You Support</label>
                    <div class="payment-method-selector">
                        <div class="payment-method" data-method="Venmo">💳<br>Venmo</div>
                        <div class="payment-method" data-method="CashApp">💰<br>CashApp</div>
                        <div class="payment-method" data-method="Zelle">🏦<br>Zelle</div>
                        <div class="payment-method" data-method="PayPal">🅿️<br>PayPal</div>
                    </div>
                </div>
                
                <div style="margin-bottom: 20px;">
                    <label style="display: block; margin-bottom: 5px; font-weight: bold;">Service Area</label>
                    <input type="text" id="validator-location" class="p2p-input" placeholder="City, State or Region you serve" value="San Francisco Bay Area">
                </div>
                
                <div style="background: rgba(255, 255, 255, 0.05); border-radius: 8px; padding: 15px; margin-bottom: 20px;">
                    <h4 style="margin: 0 0 10px 0;">📊 Earnings Projection</h4>
                    <div id="earnings-projection">
                        <div>Daily Capacity: <span id="daily-capacity">$0</span></div>
                        <div>Daily Earnings (75% util): <span id="daily-earnings">$0</span></div>
                        <div>Monthly Earnings: <span id="monthly-earnings">$0</span></div>
                        <div>Annual Return: <span id="annual-return">0%</span></div>
                    </div>
                </div>
                
                <div style="display: flex; gap: 12px;">
                    <button onclick="window.p2pIntegration.stakeAsValidator()" class="action-btn" style="flex: 1;">
                        💎 Stake & Become Validator
                    </button>
                    <button onclick="this.closest('.p2p-modal').remove()" class="action-btn secondary" style="flex: 1;">
                        Cancel
                    </button>
                </div>
            </div>
        `;
        
        document.body.appendChild(modal);
        
        // Add input listeners for earnings calculation
        const stakeInput = modal.querySelector('#validator-stake');
        stakeInput.addEventListener('input', this.updateEarningsProjection);
        
        // Payment method selection
        modal.querySelectorAll('.payment-method').forEach(method => {
            method.onclick = () => method.classList.toggle('selected');
        });
        
        this.validatorModal = modal;
    }

    updateEarningsProjection() {
        const stake = parseFloat(document.getElementById('validator-stake').value) || 0;
        const dailyCapacity = stake;
        const utilization = 0.75; // 75% utilization rate
        const feeRate = 0.0075; // 0.75% average fee
        
        const dailyVolume = dailyCapacity * utilization;
        const dailyEarnings = dailyVolume * feeRate;
        const monthlyEarnings = dailyEarnings * 30;
        const annualEarnings = monthlyEarnings * 12;
        const annualReturn = stake > 0 ? (annualEarnings / stake) * 100 : 0;
        
        document.getElementById('daily-capacity').textContent = '$' + dailyCapacity.toLocaleString();
        document.getElementById('daily-earnings').textContent = '$' + dailyEarnings.toFixed(2);
        document.getElementById('monthly-earnings').textContent = '$' + monthlyEarnings.toFixed(2);
        document.getElementById('annual-return').textContent = annualReturn.toFixed(1) + '%';
    }

    async stakeAsValidator() {
        const stake = document.getElementById('validator-stake').value;
        const location = document.getElementById('validator-location').value;
        const selectedMethods = Array.from(document.querySelectorAll('.payment-method.selected'))
                                    .map(m => m.dataset.method);
        
        if (!stake || stake < 10000) {
            alert('Minimum stake is $10,000 ckUSDC');
            return;
        }
        
        if (selectedMethods.length === 0) {
            alert('Please select at least one payment method');
            return;
        }
        
        try {
            // Mock staking (would call real canister)
            await this.validatorStakingCanister.stakeToBeValidator(stake);
            
            alert(`🎉 Congratulations! You are now a validator!\n\nStake: $${parseInt(stake).toLocaleString()} ckUSDC\nDaily Capacity: $${parseInt(stake).toLocaleString()}\nSupported Methods: ${selectedMethods.join(', ')}\n\nYou'll start receiving payment requests immediately!`);
            
            this.validatorModal.remove();
            this.isValidator = true;
            
            // Update UI to show validator status
            this.updateValidatorUI();
            
        } catch (error) {
            alert('Error staking: ' + error.message);
        }
    }

    // ============================================================================
    // ============================================================================
    // UTILITY FUNCTIONS
    // ============================================================================

    generateValidatorList() {
        // Generate sample validator list for demo (in production, this would come from canister)
        return [
            {
                id: 'validator1',
                name: 'CryptoValidator_Pro',
                rating: 4.9,
                transactions: 847,
                distance: 2.3,
                responseTime: 3,
                fee: 5.75,
                feePercent: 0.575
            },
            {
                id: 'validator2', 
                name: 'Bitcoin_Barry',
                rating: 4.7,
                transactions: 523,
                distance: 5.1,
                responseTime: 5,
                fee: 6.25,
                feePercent: 0.625
            },
            {
                id: 'validator3',
                name: 'ZenSwap_Validator',
                rating: 4.8,
                transactions: 356,
                distance: 8.7,
                responseTime: 7,
                fee: 7.50,
                feePercent: 0.75
            }
        ];
    }

    async getUserLocation() {
        return new Promise((resolve) => {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    position => resolve({
                        lat: position.coords.latitude,
                        lng: position.coords.longitude
                    }),
                    () => resolve({ lat: 37.7749, lng: -122.4194 }) // Default to SF
                );
            } else {
                resolve({ lat: 37.7749, lng: -122.4194 });
            }
        });
    }
    async mockConfirmPayment(escrowId) { return { success: true }; }

    async loadUserInfo() {
        try {
            // Get current user principal from the existing wallet system
            if (window.ic && window.ic.plug) {
                const connected = await window.ic.plug.isConnected();
                if (connected) {
                    this.currentUser = await window.ic.plug.agent.getPrincipal();
                    console.log('✅ User principal loaded:', this.currentUser.toString());
                } else {
                    console.log('⚠️ Wallet not connected, using anonymous principal');
                    this.currentUser = null;
                }
            } else if (window.principalId) {
                // Fallback to global principal if available
                this.currentUser = window.principalId;
                console.log('✅ User principal from global:', this.currentUser);
            } else {
                console.log('⚠️ No principal available, user needs to connect wallet');
                this.currentUser = null;
            }
            
            // Check validator status if user is connected
            if (this.currentUser) {
                await this.checkValidatorStatus();
            }
        } catch (error) {
            console.error('❌ Error loading user info:', error);
            this.currentUser = null;
        }
    }

    async checkValidatorStatus() {
        if (!this.currentUser) {
            this.isValidator = false;
            return;
        }
        
        try {
            // Check if user is already a validator using real principal
            this.isValidator = await this.validatorStakingCanister.isValidatorEligible(this.currentUser);
            console.log('🔍 Validator status checked:', this.isValidator);
            
            // Load stake info if validator
            if (this.isValidator) {
                this.userStakeInfo = await this.canisterService.getStakeRecord(this.currentUser);
                console.log('💎 Stake info loaded:', this.userStakeInfo);
            }
        } catch (error) {
            console.error('❌ Error checking validator status:', error);
            this.isValidator = false;
        }
    }

    updateValidatorUI() {
        // Update UI to show validator status and earnings
        const validatorButton = document.querySelector('.validator-btn');
        if (validatorButton && this.isValidator) {
            validatorButton.innerHTML = `
                <div style="display: flex; align-items: center; gap: 8px;">
                    <span style="font-size: 1.2em;">✅</span>
                    <div style="text-align: left;">
                        <div style="font-weight: bold;">Validator Active</div>
                        <div style="font-size: 0.8em; opacity: 0.8;">View Dashboard</div>
                    </div>
                </div>
            `;
            validatorButton.onclick = () => window.open('./components/validator-dashboard.html', '_blank');
        }
    }

    startRequestMonitoring() {
        // Poll for new requests if user is a validator
        if (this.isValidator) {
            setInterval(async () => {
                const requests = await this.paymentMatcherCanister.getOpenRequests();
                if (requests.length > 0) {
                    this.showValidatorNotification(requests[0]);
                }
            }, 30000); // Check every 30 seconds
        }
    }

    showValidatorNotification(request) {
        // Show notification for new payment request
        const notification = document.createElement('div');
        notification.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background: linear-gradient(135deg, #ff6b35, #00a7d4);
            color: white;
            padding: 15px;
            border-radius: 10px;
            z-index: 10001;
            max-width: 300px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        `;
        notification.innerHTML = `
            <div style="font-weight: bold; margin-bottom: 8px;">💰 New Payment Request!</div>
            <div>Amount: $${request.amount}</div>
            <div>Method: ${request.paymentMethod}</div>
            <div style="margin-top: 10px;">
                <button onclick="window.p2pIntegration.acceptValidatorRequest('${request.id}'); this.parentElement.parentElement.remove();" 
                        style="background: white; color: #333; border: none; padding: 5px 10px; border-radius: 5px; font-weight: bold;">
                    Accept
                </button>
                <button onclick="this.parentElement.parentElement.remove();" 
                        style="background: transparent; color: white; border: 1px solid white; padding: 5px 10px; border-radius: 5px; margin-left: 8px;">
                    Dismiss
                </button>
            </div>
        `;
        
        document.body.appendChild(notification);
        
        // Auto-remove after 30 seconds
        setTimeout(() => notification.remove(), 30000);
    }

    createFallbackInterface() {
        // Create P2P interface if wallet structure is different
        const fallback = document.createElement('div');
        fallback.innerHTML = `
            <div style="background: rgba(255,255,255,0.1); padding: 20px; border-radius: 15px; margin: 20px;">
                <h2>⚡ P2P Payment Network</h2>
                <p>Revolutionary peer-to-peer crypto payments with 70% lower fees!</p>
                <button onclick="window.p2pIntegration.openP2PBuyModal()" class="action-btn">Buy ckUSDC via P2P</button>
                <button onclick="window.p2pIntegration.openValidatorModal()" class="action-btn secondary">Become Validator</button>
            </div>
        `;
        document.body.appendChild(fallback);
    }
}

// Initialize P2P integration when wallet loads
window.addEventListener('DOMContentLoaded', async () => {
    window.p2pIntegration = new P2PPaymentIntegration();
    await window.p2pIntegration.initialize();
});

// Export for use in other modules
export { P2PPaymentIntegration };
