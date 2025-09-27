/**
 * ZenSwap/ZenWa  async initialize() {
    // Initialize the service
    await this.service.initialize();
    
    // Add buy buttons to existing interfaces
    this.addBuyButtonsToTrading();
    this.addFiatBalanceToWallet();
    
    // Listen for fiat events
    this.setupEventListeners();
  }
  
  /**
   * Check user verification status for onboarding flow
   */
  async checkUserVerificationStatus() {
    try {
      // Check if user has completed onboarding
      const userProfile = localStorage.getItem('zenFiatUserProfile');
      
      if (!userProfile) {
        return { 
          isVerified: false, 
          needsOnboarding: true,
          step: 1 
        };
      }
      
      const profile = JSON.parse(userProfile);
      
      // Check verification status via API
      const response = await fetch(`${this.service.apiBase}/user/status`, {
        headers: {
          'Authorization': `Bearer ${await this.service.getAuthToken()}`
        }
      });
      
      if (response.ok) {
        const status = await response.json();
        return {
          isVerified: status.verification_status === 'approved',
          needsOnboarding: false,
          verificationStep: status.current_step,
          accountLimits: status.limits
        };
      }
      
      // Fallback to local status
      return {
        isVerified: profile.verificationStatus === 'approved',
        needsOnboarding: false,
        verificationStep: profile.currentStep || 6
      };
      
    } catch (error) {
      console.error('Failed to check user verification status:', error);
      // Default to requiring onboarding if we can't verify
      return { 
        isVerified: false, 
        needsOnboarding: true,
        step: 1 
      };
    }
  }amp UI Components
 * Custom branded interface for fiat on/off ramp functionality
 */

class FiatRampUI {
  constructor() {
    this.currentModal = null;
    this.currentStep = 1;
    this.orderData = {};
    this.service = window.ZenFiatRamp;
    
    // Initialize when DOM is ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', () => this.initialize());
    } else {
      this.initialize();
    }
  }
  
  async initialize() {
    // Initialize the service
    await this.service.initialize();
    
    // Add buy buttons to existing interfaces
    this.addBuyButtonsToTrading();
    this.addFiatBalanceToWallet();
    
    // Listen for fiat events
    this.setupEventListeners();
    
    console.log('✅ Fiat Ramp UI initialized');
  }
  
  /**
   * Add "Buy with Card" buttons throughout ZenSwap
   */
  addBuyButtonsToTrading() {
    // Add to token selectors
    const tokenSelects = document.querySelectorAll('.token-select');
    tokenSelects.forEach(select => {
      if (!select.querySelector('.fiat-buy-btn')) {
        const buyBtn = this.createBuyButton('compact');
        buyBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          const tokenSymbol = select.querySelector('.token-symbol')?.textContent;
          this.openBuyModal(tokenSymbol);
        });
        select.appendChild(buyBtn);
      }
    });
    
    // Add to main trading interface
    const tradingContainer = document.querySelector('.trading-container');
    if (tradingContainer && !tradingContainer.querySelector('.fiat-actions')) {
      const fiatActions = this.createFiatActions();
      tradingContainer.insertBefore(fiatActions, tradingContainer.firstChild);
    }
  }
  
  /**
   * Add fiat balance and actions to ZenWallet
   */
  addFiatBalanceToWallet() {
    const walletContainer = document.querySelector('.wallet-container');
    if (walletContainer && !walletContainer.querySelector('.fiat-section')) {
      const fiatSection = this.createWalletFiatSection();
      const balanceOverview = walletContainer.querySelector('.balance-overview');
      if (balanceOverview) {
        balanceOverview.insertAdjacentElement('afterend', fiatSection);
      }
    }
  }
  
  /**
   * Create buy button element
   */
  createBuyButton(size = 'normal') {
    const button = document.createElement('button');
    button.className = `fiat-buy-btn fiat-btn-${size}`;
    button.innerHTML = size === 'compact' 
      ? '<span class="btn-icon">💳</span>' 
      : '<span class="btn-icon">💳</span><span class="btn-text">Buy with Card</span>';
    
    return button;
  }
  
  /**
   * Create fiat actions section for trading
   */
  createFiatActions() {
    const section = document.createElement('div');
    section.className = 'fiat-actions';
    section.innerHTML = `
      <div class="fiat-actions-header">
        <h3>💳 Fiat On/Off Ramp</h3>
        <p>Buy crypto with card or sell crypto to bank</p>
      </div>
      <div class="fiat-actions-buttons">
        <button class="fiat-action-btn buy-btn" data-action="buy">
          <span class="action-icon">💳</span>
          <div class="action-content">
            <div class="action-title">Buy Crypto</div>
            <div class="action-subtitle">Credit/Debit Card</div>
          </div>
        </button>
        <button class="fiat-action-btn sell-btn" data-action="sell">
          <span class="action-icon">🏦</span>
          <div class="action-content">
            <div class="action-title">Sell Crypto</div>
            <div class="action-subtitle">To Bank Account</div>
          </div>
        </button>
      </div>
    `;
    
    // Bind events
    section.querySelector('.buy-btn').addEventListener('click', () => this.openBuyModal());
    section.querySelector('.sell-btn').addEventListener('click', () => this.openSellModal());
    
    return section;
  }
  
  /**
   * Create fiat section for wallet
   */
  createWalletFiatSection() {
    const section = document.createElement('div');
    section.className = 'fiat-section wallet-section';
    section.innerHTML = `
      <div class="section-header">
        <h3>💰 Fiat Gateway</h3>
        <div class="fiat-status">
          <span class="status-indicator">🟢</span>
          <span>Available</span>
        </div>
      </div>
      <div class="fiat-quick-actions">
        <button class="fiat-quick-btn" data-action="buy">
          <span class="quick-icon">📥</span>
          <span class="quick-label">Buy</span>
        </button>
        <button class="fiat-quick-btn" data-action="sell">
          <span class="quick-icon">📤</span>
          <span class="quick-label">Sell</span>
        </button>
        <button class="fiat-quick-btn" data-action="history">
          <span class="quick-icon">📋</span>
          <span class="quick-label">History</span>
        </button>
      </div>
      <div class="fiat-summary" id="fiat-summary">
        <div class="summary-item">
          <span class="summary-label">24h Volume</span>
          <span class="summary-value" id="fiat-volume">$0</span>
        </div>
        <div class="summary-item">
          <span class="summary-label">Pending Orders</span>
          <span class="summary-value" id="fiat-pending">0</span>
        </div>
      </div>
    `;
    
    // Bind events
    section.querySelectorAll('.fiat-quick-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const action = e.currentTarget.dataset.action;
        if (action === 'buy') this.openBuyModal();
        else if (action === 'sell') this.openSellModal();
        else if (action === 'history') this.openHistoryModal();
      });
    });
    
    return section;
  }
  
  /**
   * Open buy crypto modal
   */
  async openBuyModal(preSelectedToken = 'ETH') {
    // Check if user needs to complete onboarding first
    const userStatus = await this.checkUserVerificationStatus();
    
    if (!userStatus.isVerified) {
      // Start onboarding flow instead of showing buy modal
      if (window.zenFiatOnboarding) {
        await window.zenFiatOnboarding.startOnboarding({
          returnAction: 'buy',
          preSelectedToken: preSelectedToken
        });
        return;
      } else {
        console.error('Onboarding system not available');
        return;
      }
    }
    
    const modalHTML = `
      <div class="fiat-modal-overlay" id="fiat-buy-modal">
        <div class="fiat-modal">
          <div class="fiat-modal-header">
            <h2>💳 Buy Crypto with ZenFiat</h2>
            <button class="modal-close">&times;</button>
          </div>
          
          <div class="fiat-modal-content">
            <!-- Step 1: Amount & Currency -->
            <div class="modal-step active" data-step="1">
              <div class="step-header">
                <h3>Choose Amount & Currency</h3>
                <div class="step-indicator">Step 1 of 3</div>
              </div>
              
              <div class="form-group">
                <label>You Pay (Fiat)</label>
                <div class="input-with-select">
                  <input type="number" id="fiat-amount" placeholder="100" min="50" max="50000" />
                  <select id="fiat-currency">
                    <option value="USD">USD</option>
                    <option value="EUR">EUR</option>
                    <option value="GBP">GBP</option>
                    <option value="CAD">CAD</option>
                  </select>
                </div>
              </div>
              
              <div class="form-group">
                <label>You Receive (Crypto)</label>
                <div class="input-with-select">
                  <input type="text" id="crypto-amount" placeholder="0.00" readonly />
                  <select id="crypto-currency">
                    <option value="ETH" ${preSelectedToken === 'ETH' ? 'selected' : ''}>ETH</option>
                    <option value="BTC" ${preSelectedToken === 'BTC' ? 'selected' : ''}>BTC</option>
                    <option value="USDC" ${preSelectedToken === 'USDC' ? 'selected' : ''}>USDC</option>
                    <option value="USDT" ${preSelectedToken === 'USDT' ? 'selected' : ''}>USDT</option>
                  </select>
                </div>
              </div>
              
              <div class="rate-display" id="rate-display" style="display: none;">
                <div class="rate-info">
                  <div class="rate-row">
                    <span>Exchange Rate:</span>
                    <span id="exchange-rate">-</span>
                  </div>
                  <div class="rate-row">
                    <span>Network Fee:</span>
                    <span id="network-fee">-</span>
                  </div>
                  <div class="rate-row">
                    <span>Processing Fee:</span>
                    <span id="processing-fee">-</span>
                  </div>
                  <div class="rate-row polyglot-fee">
                    <span>ZenFiat Service Fee:</span>
                    <span id="polyglot-fee">-</span>
                  </div>
                  <div class="rate-row total">
                    <span>Total Cost:</span>
                    <span id="total-cost">-</span>
                  </div>
                </div>
              </div>
              
              <button class="fiat-btn primary" id="continue-step-1">
                Get Quote
              </button>
            </div>
            
            <!-- Step 2: Payment Details -->
            <div class="modal-step" data-step="2">
              <div class="step-header">
                <h3>Payment & Delivery Details</h3>
                <div class="step-indicator">Step 2 of 3</div>
              </div>
              
              <div class="form-group">
                <label>Email Address</label>
                <input type="email" id="user-email" placeholder="your@email.com" required />
              </div>
              
              <div class="form-group">
                <label>Delivery Wallet Address</label>
                <div class="wallet-input">
                  <input type="text" id="wallet-address" placeholder="0x..." required />
                  <button class="use-connected-btn" id="use-connected">Use Connected</button>
                </div>
              </div>
              
              <div class="form-group">
                <label>Network</label>
                <select id="crypto-network">
                  <option value="ethereum">Ethereum</option>
                  <option value="polygon">Polygon</option>
                  <option value="bsc">BSC</option>
                  <option value="arbitrum">Arbitrum</option>
                </select>
              </div>
              
              <div class="order-summary">
                <h4>Order Summary</h4>
                <div class="summary-row">
                  <span>You Pay:</span>
                  <span id="summary-fiat">-</span>
                </div>
                <div class="summary-row">
                  <span>You Receive:</span>
                  <span id="summary-crypto">-</span>
                </div>
                <div class="summary-row">
                  <span>Delivery Time:</span>
                  <span>5-15 minutes</span>
                </div>
              </div>
              
              <div class="form-actions">
                <button class="fiat-btn secondary" id="back-step-1">Back</button>
                <button class="fiat-btn primary" id="continue-step-2">Continue</button>
              </div>
            </div>
            
            <!-- Step 3: Confirmation -->
            <div class="modal-step" data-step="3">
              <div class="step-header">
                <h3>Complete Purchase</h3>
                <div class="step-indicator">Step 3 of 3</div>
              </div>
              
              <div class="final-summary">
                <div class="summary-card">
                  <h4>Final Order Details</h4>
                  <div id="final-order-details">
                    <!-- Populated dynamically -->
                  </div>
                </div>
                
                <div class="terms-checkbox">
                  <label>
                    <input type="checkbox" id="accept-terms" required />
                    I agree to the <a href="#" target="_blank">Terms of Service</a> and <a href="#" target="_blank">Privacy Policy</a>
                  </label>
                </div>
                
                <div class="security-notice">
                  <div class="notice-icon">🔒</div>
                  <div class="notice-text">
                    <strong>Secure Payment</strong>
                    <p>Your payment is processed securely by our licensed payment partner.</p>
                  </div>
                </div>
              </div>
              
              <div class="form-actions">
                <button class="fiat-btn secondary" id="back-step-2">Back</button>
                <button class="fiat-btn primary large" id="complete-purchase">
                  <span class="btn-icon">💳</span>
                  Complete Purchase
                </button>
              </div>
            </div>
            
            <!-- Loading Step -->
            <div class="modal-step loading-step" data-step="loading">
              <div class="loading-content">
                <div class="loading-spinner"></div>
                <h3>Processing Your Order...</h3>
                <p>Please wait while we set up your payment.</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;
    
    // Add modal to DOM
    document.body.insertAdjacentHTML('beforeend', modalHTML);
    this.currentModal = document.getElementById('fiat-buy-modal');
    
    // Initialize modal
    this.initializeBuyModal();
    
    // Show modal
    requestAnimationFrame(() => {
      this.currentModal.classList.add('show');
    });
  }
  
  /**
   * Initialize buy modal functionality
   */
  initializeBuyModal() {
    const modal = this.currentModal;
    
    // Close modal
    modal.querySelector('.modal-close').addEventListener('click', () => this.closeModal());
    modal.addEventListener('click', (e) => {
      if (e.target === modal) this.closeModal();
    });
    
    // Step navigation
    modal.querySelector('#continue-step-1').addEventListener('click', () => this.handleStep1Continue());
    modal.querySelector('#continue-step-2').addEventListener('click', () => this.handleStep2Continue());
    modal.querySelector('#back-step-1').addEventListener('click', () => this.showStep(1));
    modal.querySelector('#back-step-2').addEventListener('click', () => this.showStep(2));
    modal.querySelector('#complete-purchase').addEventListener('click', () => this.handlePurchaseComplete());
    
    // Auto-populate connected wallet
    modal.querySelector('#use-connected').addEventListener('click', () => {
      const connectedAddress = this.getConnectedWalletAddress();
      if (connectedAddress) {
        modal.querySelector('#wallet-address').value = connectedAddress;
      }
    });
    
    // Rate updates
    const fiatAmount = modal.querySelector('#fiat-amount');
    const fiatCurrency = modal.querySelector('#fiat-currency');
    const cryptoCurrency = modal.querySelector('#crypto-currency');
    
    [fiatAmount, fiatCurrency, cryptoCurrency].forEach(element => {
      element.addEventListener('change', () => this.updateBuyQuote());
    });
    
    // Auto-populate email if available
    const userEmail = this.getUserEmail();
    if (userEmail) {
      modal.querySelector('#user-email').value = userEmail;
    }
    
    // Auto-populate wallet address if connected
    const connectedAddress = this.getConnectedWalletAddress();
    if (connectedAddress) {
      modal.querySelector('#wallet-address').value = connectedAddress;
    }
  }
  
  /**
   * Update buy quote in real-time
   */
  async updateBuyQuote() {
    const modal = this.currentModal;
    const fiatAmount = modal.querySelector('#fiat-amount').value;
    const fiatCurrency = modal.querySelector('#fiat-currency').value;
    const cryptoCurrency = modal.querySelector('#crypto-currency').value;
    
    if (!fiatAmount || fiatAmount < 50) {
      this.hideRateDisplay();
      return;
    }
    
    try {
      this.showLoadingRate();
      
      const quote = await this.service.getBuyQuote(
        parseFloat(fiatAmount),
        fiatCurrency,
        cryptoCurrency
      );
      
      // Update crypto amount
      modal.querySelector('#crypto-amount').value = this.formatCrypto(quote.cryptoAmount, cryptoCurrency);
      
      // Update rate display
      this.showRateDisplay(quote);
      
      // Store quote for later steps
      this.orderData.quote = quote;
      
    } catch (error) {
      this.showErrorRate(error.message);
    }
  }
  
  showRateDisplay(quote) {
    const modal = this.currentModal;
    const rateDisplay = modal.querySelector('#rate-display');
    
    modal.querySelector('#exchange-rate').textContent = `1 ${quote.fiatCurrency} = ${this.formatCrypto(quote.exchangeRate, quote.cryptoCurrency)}`;
    modal.querySelector('#network-fee').textContent = `${this.formatFiat(quote.fees.networkFee, quote.fiatCurrency)}`;
    modal.querySelector('#processing-fee').textContent = `${this.formatFiat(quote.fees.transakFee, quote.fiatCurrency)}`;
    modal.querySelector('#polyglot-fee').textContent = `${this.formatFiat(quote.fees.polyglotFee, quote.fiatCurrency)} (${quote.fees.polyglotFeePercentage.toFixed(2)}%)`;
    modal.querySelector('#total-cost').textContent = `${this.formatFiat(quote.totalCost, quote.fiatCurrency)}`;
    
    rateDisplay.style.display = 'block';
  }
  
  hideRateDisplay() {
    const rateDisplay = this.currentModal?.querySelector('#rate-display');
    if (rateDisplay) {
      rateDisplay.style.display = 'none';
    }
  }
  
  showLoadingRate() {
    const modal = this.currentModal;
    modal.querySelector('#crypto-amount').value = 'Loading...';
    // Could add loading spinner to rate display
  }
  
  showErrorRate(message) {
    const modal = this.currentModal;
    modal.querySelector('#crypto-amount').value = '';
    // Could show error message
    console.error('Quote error:', message);
  }
  
  /**
   * Handle step 1 continue (get quote)
   */
  async handleStep1Continue() {
    const modal = this.currentModal;
    const fiatAmount = modal.querySelector('#fiat-amount').value;
    
    if (!fiatAmount || fiatAmount < 50) {
      this.showError('Please enter a valid amount (minimum $50)');
      return;
    }
    
    if (!this.orderData.quote) {
      await this.updateBuyQuote();
    }
    
    if (this.orderData.quote) {
      this.showStep(2);
    }
  }
  
  /**
   * Handle step 2 continue
   */
  handleStep2Continue() {
    const modal = this.currentModal;
    const email = modal.querySelector('#user-email').value;
    const walletAddress = modal.querySelector('#wallet-address').value;
    
    if (!email || !this.isValidEmail(email)) {
      this.showError('Please enter a valid email address');
      return;
    }
    
    if (!walletAddress || !this.isValidWalletAddress(walletAddress)) {
      this.showError('Please enter a valid wallet address');
      return;
    }
    
    // Update order summary
    this.updateOrderSummary();
    this.showStep(3);
  }
  
  /**
   * Update order summary for final step
   */
  updateOrderSummary() {
    const modal = this.currentModal;
    const quote = this.orderData.quote;
    
    modal.querySelector('#summary-fiat').textContent = this.formatFiat(quote.fiatAmount, quote.fiatCurrency);
    modal.querySelector('#summary-crypto').textContent = this.formatCrypto(quote.cryptoAmount, quote.cryptoCurrency);
    
    // Final order details
    const finalDetails = modal.querySelector('#final-order-details');
    finalDetails.innerHTML = `
      <div class="detail-row">
        <span>Payment:</span>
        <span>${this.formatFiat(quote.fiatAmount, quote.fiatCurrency)}</span>
      </div>
      <div class="detail-row">
        <span>Receive:</span>
        <span>${this.formatCrypto(quote.cryptoAmount, quote.cryptoCurrency)}</span>
      </div>
      <div class="detail-row">
        <span>Network:</span>
        <span>${modal.querySelector('#crypto-network').value}</span>
      </div>
      <div class="detail-row">
        <span>Delivery:</span>
        <span>${modal.querySelector('#wallet-address').value.substring(0, 10)}...</span>
      </div>
      <div class="detail-row">
        <span>Processing Time:</span>
        <span>5-15 minutes</span>
      </div>
    `;
  }
  
  /**
   * Handle purchase completion
   */
  async handlePurchaseComplete() {
    const modal = this.currentModal;
    const acceptTerms = modal.querySelector('#accept-terms').checked;
    
    if (!acceptTerms) {
      this.showError('Please accept the terms and conditions');
      return;
    }
    
    try {
      this.showStep('loading');
      
      // Collect order data
      const orderData = {
        fiatAmount: parseFloat(modal.querySelector('#fiat-amount').value),
        fiatCurrency: modal.querySelector('#fiat-currency').value,
        cryptoCurrency: modal.querySelector('#crypto-currency').value,
        network: modal.querySelector('#crypto-network').value,
        walletAddress: modal.querySelector('#wallet-address').value,
        email: modal.querySelector('#user-email').value,
        quote: this.orderData.quote
      };
      
      // Create order
      const result = await this.service.buyWithFiat(orderData);
      
      if (result.success) {
        // Redirect to payment
        window.open(result.paymentURL, '_blank');
        
        // Close modal and show success
        this.closeModal();
        this.showSuccessNotification(`Purchase initiated! Check your email for updates.`);
        
        // Track the order
        this.trackOrder(result.orderId);
        
      } else {
        throw new Error(result.error || 'Failed to create order');
      }
      
    } catch (error) {
      this.showError(error.message);
      this.showStep(3); // Go back to confirmation step
    }
  }
  
  /**
   * Show specific step in modal
   */
  showStep(step) {
    const modal = this.currentModal;
    const steps = modal.querySelectorAll('.modal-step');
    
    steps.forEach(stepEl => {
      stepEl.classList.remove('active');
      if (stepEl.dataset.step === step.toString() || stepEl.dataset.step === step) {
        stepEl.classList.add('active');
      }
    });
    
    this.currentStep = step;
  }
  
  /**
   * Open sell crypto modal
   */
  async openSellModal() {
    // Similar structure to buy modal but for selling crypto
    // Implementation would be similar but reversed
    console.log('Opening sell modal... (Implementation similar to buy modal)');
    this.showInfoNotification('Sell functionality coming soon! 🚀');
  }
  
  /**
   * Open transaction history modal
   */
  async openHistoryModal() {
    const history = await this.service.getTransactionHistory(this.getConnectedWalletAddress());
    
    const modalHTML = `
      <div class="fiat-modal-overlay" id="fiat-history-modal">
        <div class="fiat-modal">
          <div class="fiat-modal-header">
            <h2>📋 Fiat Transaction History</h2>
            <button class="modal-close">&times;</button>
          </div>
          
          <div class="fiat-modal-content">
            <div class="history-list">
              ${history.length > 0 ? history.map(tx => this.createHistoryItem(tx)).join('') : 
                '<div class="empty-history">No fiat transactions yet</div>'}
            </div>
          </div>
        </div>
      </div>
    `;
    
    document.body.insertAdjacentHTML('beforeend', modalHTML);
    this.currentModal = document.getElementById('fiat-history-modal');
    
    // Bind close events
    this.currentModal.querySelector('.modal-close').addEventListener('click', () => this.closeModal());
    this.currentModal.addEventListener('click', (e) => {
      if (e.target === this.currentModal) this.closeModal();
    });
    
    requestAnimationFrame(() => {
      this.currentModal.classList.add('show');
    });
  }
  
  createHistoryItem(transaction) {
    const statusIcon = {
      'COMPLETED': '✅',
      'PENDING': '⏳',
      'FAILED': '❌',
      'PROCESSING': '🔄'
    }[transaction.status] || '⏳';
    
    return `
      <div class="history-item">
        <div class="history-main">
          <div class="history-type">${transaction.type === 'buy' ? '💳' : '🏦'} ${transaction.type.toUpperCase()}</div>
          <div class="history-amount">
            ${transaction.type === 'buy' 
              ? `${this.formatFiat(transaction.fiatAmount, transaction.fiatCurrency)} → ${this.formatCrypto(transaction.cryptoAmount, transaction.cryptoCurrency)}`
              : `${this.formatCrypto(transaction.cryptoAmount, transaction.cryptoCurrency)} → ${this.formatFiat(transaction.fiatAmount, transaction.fiatCurrency)}`
            }
          </div>
        </div>
        <div class="history-details">
          <div class="history-status">
            <span class="status-icon">${statusIcon}</span>
            <span class="status-text">${transaction.status}</span>
          </div>
          <div class="history-date">${new Date(transaction.createdAt).toLocaleDateString()}</div>
        </div>
      </div>
    `;
  }
  
  /**
   * Close current modal
   */
  closeModal() {
    if (this.currentModal) {
      this.currentModal.classList.remove('show');
      setTimeout(() => {
        this.currentModal.remove();
        this.currentModal = null;
        this.currentStep = 1;
        this.orderData = {};
      }, 300);
    }
  }
  
  /**
   * Setup event listeners
   */
  setupEventListeners() {
    // Listen for fiat order updates
    document.addEventListener('fiat-order-update', (e) => {
      const orderData = e.detail;
      this.handleOrderUpdate(orderData);
    });
    
    // Listen for wallet connection changes
    document.addEventListener('wallet-connected', () => {
      this.updateWalletDependentUI();
    });
    
    // Listen for network changes
    document.addEventListener('network-changed', () => {
      this.updateNetworkDependentUI();
    });
  }
  
  handleOrderUpdate(orderData) {
    // Show notification for order status changes
    if (orderData.status === 'COMPLETED') {
      this.showSuccessNotification(`✅ Fiat transaction completed! ${this.formatCrypto(orderData.cryptoAmount, orderData.cryptoCurrency)} received.`);
    } else if (orderData.status === 'FAILED') {
      this.showErrorNotification(`❌ Fiat transaction failed: ${orderData.failureReason || 'Unknown error'}`);
    }
    
    // Update UI if history modal is open
    if (this.currentModal && this.currentModal.id === 'fiat-history-modal') {
      // Refresh history modal
      this.closeModal();
      setTimeout(() => this.openHistoryModal(), 100);
    }
  }
  
  // Utility methods
  getConnectedWalletAddress() {
    // Get from wallet service or global state
    return window.WalletService?.getCurrentAddress() || window.userAddress || '';
  }
  
  getUserEmail() {
    // Get from user profile or stored data
    return localStorage.getItem('user_email') || '';
  }
  
  isValidEmail(email) {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  }
  
  isValidWalletAddress(address) {
    return /^0x[a-fA-F0-9]{40}$/.test(address);
  }
  
  formatFiat(amount, currency) {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: currency || 'USD'
    }).format(amount);
  }
  
  formatCrypto(amount, symbol) {
    return `${parseFloat(amount).toFixed(6)} ${symbol}`;
  }
  
  trackOrder(orderId) {
    // Add to localStorage for tracking
    const trackedOrders = JSON.parse(localStorage.getItem('tracked_fiat_orders') || '[]');
    trackedOrders.push({
      orderId,
      timestamp: Date.now()
    });
    localStorage.setItem('tracked_fiat_orders', JSON.stringify(trackedOrders));
  }
  
  updateWalletDependentUI() {
    // Update any UI that depends on wallet connection
    const connectedAddress = this.getConnectedWalletAddress();
    if (connectedAddress) {
      this.addBuyButtonsToTrading();
      this.updateFiatSummary();
    }
  }
  
  updateNetworkDependentUI() {
    // Update any UI that depends on network selection
    // This would update available tokens, fees, etc.
  }
  
  async updateFiatSummary() {
    const summaryElement = document.getElementById('fiat-summary');
    if (summaryElement) {
      try {
        const history = await this.service.getTransactionHistory(this.getConnectedWalletAddress());
        const volume24h = this.calculate24hVolume(history);
        const pendingCount = history.filter(tx => tx.status === 'PENDING' || tx.status === 'PROCESSING').length;
        
        summaryElement.querySelector('#fiat-volume').textContent = this.formatFiat(volume24h, 'USD');
        summaryElement.querySelector('#fiat-pending').textContent = pendingCount.toString();
      } catch (error) {
        console.error('Failed to update fiat summary:', error);
      }
    }
  }
  
  calculate24hVolume(history) {
    const yesterday = Date.now() - (24 * 60 * 60 * 1000);
    return history
      .filter(tx => new Date(tx.createdAt).getTime() > yesterday && tx.status === 'COMPLETED')
      .reduce((sum, tx) => sum + (tx.fiatAmount || 0), 0);
  }
  
  // Notification methods (integrate with existing notification system)
  showSuccessNotification(message) {
    if (window.showSuccessNotification) {
      window.showSuccessNotification(message);
    } else {
      console.log('✅', message);
    }
  }
  
  showErrorNotification(message) {
    if (window.showErrorNotification) {
      window.showErrorNotification(message);
    } else {
      console.error('❌', message);
    }
  }
  
  showInfoNotification(message) {
    if (window.showInfoNotification) {
      window.showInfoNotification(message);
    } else {
      console.log('ℹ️', message);
    }
  }
  
  showError(message) {
    this.showErrorNotification(message);
  }
}

// Initialize global UI service
window.FiatRampUI = new FiatRampUI();

// Export for module use
if (typeof module !== 'undefined' && module.exports) {
  module.exports = FiatRampUI;
}
