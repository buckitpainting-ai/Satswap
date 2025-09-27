/**
 * Fiat Ramp Integration Script
 * Automatically integrates fiat on/off ramp into existing ZenSwap and ZenWallet interfaces
 */

(function() {
  'use strict';
  
  console.log('🚀 Initializing Fiat Ramp Integration...');
  
  // Wait for core services to be available
  function waitForServices() {
    return new Promise((resolve) => {
      const checkServices = () => {
        if (window.ZenFiatRamp && window.FiatRampUI) {
          resolve();
        } else {
          setTimeout(checkServices, 100);
        }
      };
      checkServices();
    });
  }
  
  // Initialize fiat ramp integration
  async function initializeFiatRamp() {
    try {
      await waitForServices();
      
      console.log('✅ Fiat services ready, integrating into existing interfaces...');
      
      // Add to trading page
      await integrateTradingPage();
      
      // Add to wallet interface
      await integrateWalletInterface();
      
      // Add to main navigation
      await integrateNavigation();
      
      // Add global styles
      addGlobalStyles();
      
      // Setup global event listeners
      setupGlobalEventListeners();
      
      console.log('🎉 Fiat Ramp integration complete!');
      
    } catch (error) {
      console.error('❌ Failed to initialize fiat ramp:', error);
    }
  }
  
  /**
   * Integrate fiat ramp into trading page
   */
  async function integrateTradingPage() {
    // Add buy buttons to token selectors
    const tokenSelectors = document.querySelectorAll('.token-select, .token-selector');
    tokenSelectors.forEach(selector => {
      if (!selector.querySelector('.fiat-buy-btn')) {
        const buyBtn = document.createElement('button');
        buyBtn.className = 'fiat-buy-btn fiat-btn-compact';
        buyBtn.innerHTML = '<span class="btn-icon">💳</span>';
        buyBtn.title = 'Buy with Credit Card';
        
        buyBtn.addEventListener('click', (e) => {
          e.stopPropagation();
          const tokenSymbol = selector.querySelector('.token-symbol, .token-name')?.textContent || 'ETH';
          if (window.FiatRampUI) {
            window.FiatRampUI.openBuyModal(tokenSymbol);
          }
        });
        
        selector.appendChild(buyBtn);
      }
    });
    
    // Add main fiat section to trading container
    const tradingContainer = document.querySelector('.trading-container, .swap-container');
    if (tradingContainer && !tradingContainer.querySelector('.fiat-actions')) {
      const fiatSection = createMainFiatSection();
      tradingContainer.insertBefore(fiatSection, tradingContainer.firstChild);
    }
    
    // Add quick buy option to empty balance states
    const balanceElements = document.querySelectorAll('.token-balance, .balance-display');
    balanceElements.forEach(balance => {
      if (balance.textContent.includes('0.00') && !balance.querySelector('.quick-buy-btn')) {
        const quickBuy = document.createElement('button');
        quickBuy.className = 'quick-buy-btn';
        quickBuy.innerHTML = '+ Buy';
        quickBuy.addEventListener('click', () => {
          if (window.FiatRampUI) {
            window.FiatRampUI.openBuyModal();
          }
        });
        balance.appendChild(quickBuy);
      }
    });
  }
  
  /**
   * Integrate fiat ramp into wallet interface
   */
  async function integrateWalletInterface() {
    const walletContainer = document.querySelector('.wallet-container, .portfolio-container');
    if (!walletContainer) return;
    
    // Add fiat section after balance overview
    const balanceOverview = walletContainer.querySelector('.balance-overview, .total-balance');
    if (balanceOverview && !walletContainer.querySelector('.fiat-section')) {
      const fiatSection = createWalletFiatSection();
      balanceOverview.insertAdjacentElement('afterend', fiatSection);
    }
    
    // Add fiat quick actions to existing quick action sections
    const quickActions = walletContainer.querySelector('.quick-actions, .wallet-actions');
    if (quickActions && !quickActions.querySelector('.fiat-action')) {
      const buyAction = document.createElement('button');
      buyAction.className = 'action-btn fiat-action';
      buyAction.innerHTML = `
        <span class="action-icon">💳</span>
        <span class="action-label">Buy Crypto</span>
      `;
      buyAction.addEventListener('click', () => {
        if (window.FiatRampUI) {
          window.FiatRampUI.openBuyModal();
        }
      });
      
      const sellAction = document.createElement('button');
      sellAction.className = 'action-btn fiat-action';
      sellAction.innerHTML = `
        <span class="action-icon">🏦</span>
        <span class="action-label">Cash Out</span>
      `;
      sellAction.addEventListener('click', () => {
        if (window.FiatRampUI) {
          window.FiatRampUI.openSellModal();
        }
      });
      
      quickActions.appendChild(buyAction);
      quickActions.appendChild(sellAction);
    }
  }
  
  /**
   * Integrate fiat ramp into main navigation
   */
  async function integrateNavigation() {
    // Add to main menu
    const navMenu = document.querySelector('.nav-menu, .main-nav, .header-nav');
    if (navMenu && !navMenu.querySelector('.fiat-nav-item')) {
      const fiatNavItem = document.createElement('li');
      fiatNavItem.className = 'nav-item fiat-nav-item';
      fiatNavItem.innerHTML = `
        <a href="#" class="nav-link">
          <span class="nav-icon">💳</span>
          <span class="nav-text">Buy/Sell</span>
        </a>
      `;
      
      fiatNavItem.addEventListener('click', (e) => {
        e.preventDefault();
        if (window.FiatRampUI) {
          window.FiatRampUI.openBuyModal();
        }
      });
      
      navMenu.appendChild(fiatNavItem);
    }
    
    // Add to mobile bottom navigation
    const bottomNav = document.querySelector('.bottom-nav, .pwa-bottom-nav, .mobile-nav');
    if (bottomNav && !bottomNav.querySelector('.fiat-nav-btn')) {
      const fiatNavBtn = document.createElement('button');
      fiatNavBtn.className = 'nav-item fiat-nav-btn';
      fiatNavBtn.innerHTML = `
        <span class="nav-icon">💳</span>
        <span class="nav-label">Buy</span>
      `;
      
      fiatNavBtn.addEventListener('click', () => {
        if (window.FiatRampUI) {
          window.FiatRampUI.openBuyModal();
        }
      });
      
      bottomNav.appendChild(fiatNavBtn);
    }
  }
  
  /**
   * Create main fiat section for trading page
   */
  function createMainFiatSection() {
    const section = document.createElement('div');
    section.className = 'fiat-actions integrated-section';
    section.innerHTML = `
      <div class="section-header">
        <div class="header-content">
          <h3>💳 Fiat Gateway</h3>
          <p>Buy crypto instantly with your credit card</p>
        </div>
        <div class="header-badge">
          <span class="status-dot"></span>
          <span>Live</span>
        </div>
      </div>
      
      <div class="fiat-actions-buttons">
        <button class="fiat-action-btn buy-btn" data-action="buy">
          <div class="btn-content">
            <span class="action-icon">💳</span>
            <div class="action-text">
              <div class="action-title">Buy Crypto</div>
              <div class="action-subtitle">Credit/Debit Card • Bank Transfer</div>
            </div>
          </div>
          <div class="btn-arrow">→</div>
        </button>
        
        <button class="fiat-action-btn sell-btn" data-action="sell">
          <div class="btn-content">
            <span class="action-icon">🏦</span>
            <div class="action-text">
              <div class="action-title">Cash Out</div>
              <div class="action-subtitle">Sell to Bank Account</div>
            </div>
          </div>
          <div class="btn-arrow">→</div>
        </button>
      </div>
      
      <div class="fiat-stats">
        <div class="stat-item">
          <span class="stat-value" id="integrated-fiat-volume">$0</span>
          <span class="stat-label">24h Volume</span>
        </div>
        <div class="stat-item">
          <span class="stat-value" id="integrated-active-orders">0</span>
          <span class="stat-label">Active Orders</span>
        </div>
        <div class="stat-item">
          <span class="stat-value">5-15min</span>
          <span class="stat-label">Processing</span>
        </div>
      </div>
    `;
    
    // Bind events
    section.querySelector('.buy-btn').addEventListener('click', () => {
      if (window.FiatRampUI) {
        window.FiatRampUI.openBuyModal();
      }
    });
    
    section.querySelector('.sell-btn').addEventListener('click', () => {
      if (window.FiatRampUI) {
        window.FiatRampUI.openSellModal();
      }
    });
    
    return section;
  }
  
  /**
   * Create wallet fiat section
   */
  function createWalletFiatSection() {
    const section = document.createElement('div');
    section.className = 'fiat-section wallet-integrated';
    section.innerHTML = `
      <div class="section-header">
        <h3>💰 Fiat Gateway</h3>
        <div class="fiat-status">
          <span class="status-indicator">🟢</span>
          <span>Available</span>
        </div>
      </div>
      
      <div class="fiat-overview">
        <div class="overview-item">
          <div class="item-icon">📈</div>
          <div class="item-content">
            <div class="item-title">Easy On-Ramp</div>
            <div class="item-subtitle">Buy crypto with your card</div>
          </div>
          <button class="item-action" data-action="buy">Buy</button>
        </div>
        
        <div class="overview-item">
          <div class="item-icon">💰</div>
          <div class="item-content">
            <div class="item-title">Cash Out</div>
            <div class="item-subtitle">Sell crypto to bank</div>
          </div>
          <button class="item-action" data-action="sell">Sell</button>
        </div>
        
        <div class="overview-item">
          <div class="item-icon">📋</div>
          <div class="item-content">
            <div class="item-title">Transaction History</div>
            <div class="item-subtitle">Track your fiat orders</div>
          </div>
          <button class="item-action" data-action="history">View</button>
        </div>
      </div>
    `;
    
    // Bind events
    section.querySelectorAll('.item-action').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const action = e.target.dataset.action;
        if (window.FiatRampUI) {
          if (action === 'buy') window.FiatRampUI.openBuyModal();
          else if (action === 'sell') window.FiatRampUI.openSellModal();
          else if (action === 'history') window.FiatRampUI.openHistoryModal();
        }
      });
    });
    
    return section;
  }
  
  /**
   * Add global styles for integration
   */
  function addGlobalStyles() {
    if (document.getElementById('fiat-integration-styles')) return;
    
    const styles = document.createElement('style');
    styles.id = 'fiat-integration-styles';
    styles.textContent = `
      /* Integration Styles */
      .integrated-section {
        margin: 16px 0;
        animation: slideInUp 0.5s ease;
      }
      
      .section-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 16px;
        padding: 16px 20px;
        background: rgba(16, 185, 129, 0.05);
        border-radius: 12px;
        border: 1px solid rgba(16, 185, 129, 0.2);
      }
      
      .header-content h3 {
        margin: 0 0 4px 0;
        font-size: 18px;
        font-weight: 600;
        color: var(--text-primary);
      }
      
      .header-content p {
        margin: 0;
        font-size: 13px;
        color: var(--text-secondary);
      }
      
      .header-badge {
        display: flex;
        align-items: center;
        gap: 6px;
        background: rgba(16, 185, 129, 0.1);
        padding: 4px 12px;
        border-radius: 20px;
        font-size: 12px;
        color: #10B981;
        font-weight: 500;
      }
      
      .status-dot {
        width: 6px;
        height: 6px;
        background: #10B981;
        border-radius: 50%;
        animation: pulse 2s infinite;
      }
      
      .fiat-stats {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 16px;
        margin-top: 16px;
        padding: 16px;
        background: rgba(16, 185, 129, 0.03);
        border-radius: 8px;
        border: 1px solid rgba(16, 185, 129, 0.1);
      }
      
      .stat-item {
        text-align: center;
      }
      
      .stat-value {
        display: block;
        font-size: 16px;
        font-weight: 600;
        color: var(--text-primary);
        margin-bottom: 4px;
      }
      
      .stat-label {
        font-size: 11px;
        color: var(--text-secondary);
        text-transform: uppercase;
      }
      
      .wallet-integrated .overview-item {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 12px;
        background: rgba(16, 185, 129, 0.05);
        border: 1px solid rgba(16, 185, 129, 0.15);
        border-radius: 8px;
        margin-bottom: 8px;
        transition: all 0.2s ease;
      }
      
      .wallet-integrated .overview-item:hover {
        background: rgba(16, 185, 129, 0.1);
        transform: translateX(4px);
      }
      
      .item-icon {
        font-size: 20px;
        flex-shrink: 0;
      }
      
      .item-content {
        flex: 1;
      }
      
      .item-title {
        font-size: 14px;
        font-weight: 500;
        color: var(--text-primary);
        margin-bottom: 2px;
      }
      
      .item-subtitle {
        font-size: 12px;
        color: var(--text-secondary);
      }
      
      .item-action {
        background: rgba(16, 185, 129, 0.15);
        border: 1px solid rgba(16, 185, 129, 0.3);
        border-radius: 6px;
        color: #10B981;
        padding: 6px 12px;
        font-size: 12px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s ease;
      }
      
      .item-action:hover {
        background: rgba(16, 185, 129, 0.25);
        transform: scale(1.05);
      }
      
      .quick-buy-btn {
        background: linear-gradient(45deg, #10B981, #059669);
        border: none;
        border-radius: 4px;
        color: white;
        font-size: 10px;
        padding: 2px 6px;
        margin-left: 8px;
        cursor: pointer;
        opacity: 0.8;
        transition: all 0.2s ease;
      }
      
      .quick-buy-btn:hover {
        opacity: 1;
        transform: scale(1.1);
      }
      
      .fiat-nav-item .nav-icon {
        background: linear-gradient(45deg, #10B981, #059669);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
      }
      
      @keyframes slideInUp {
        from {
          opacity: 0;
          transform: translateY(20px);
        }
        to {
          opacity: 1;
          transform: translateY(0);
        }
      }
      
      @keyframes pulse {
        0%, 100% { opacity: 1; }
        50% { opacity: 0.5; }
      }
      
      @media (max-width: 768px) {
        .fiat-stats {
          grid-template-columns: repeat(2, 1fr);
        }
        
        .section-header {
          flex-direction: column;
          align-items: flex-start;
          gap: 8px;
        }
        
        .header-badge {
          align-self: flex-end;
        }
      }
    `;
    
    document.head.appendChild(styles);
  }
  
  /**
   * Setup global event listeners
   */
  function setupGlobalEventListeners() {
    // Listen for successful transactions
    document.addEventListener('fiat-transaction-complete', (e) => {
      const { orderId, amount, crypto } = e.detail;
      
      // Show success notification
      if (window.showSuccessNotification) {
        window.showSuccessNotification(
          `✅ Successfully purchased ${amount} ${crypto}! Transaction: ${orderId}`
        );
      }
      
      // Refresh balances
      if (window.WalletService && window.WalletService.refreshBalances) {
        window.WalletService.refreshBalances();
      }
      
      // Update trading interface
      if (window.TradingService && window.TradingService.refreshPrices) {
        window.TradingService.refreshPrices();
      }
      
      // Update stats
      updateIntegratedStats();
    });
    
    // Listen for failed transactions
    document.addEventListener('fiat-transaction-failed', (e) => {
      const { orderId, reason } = e.detail;
      
      if (window.showErrorNotification) {
        window.showErrorNotification(
          `❌ Fiat transaction failed: ${reason}. Order: ${orderId}`
        );
      }
    });
    
    // Periodic stats update
    setInterval(updateIntegratedStats, 30000); // Every 30 seconds
  }
  
  /**
   * Update integrated stats
   */
  async function updateIntegratedStats() {
    try {
      if (window.ZenFiatRamp && window.ZenFiatRamp.getStats) {
        const stats = await window.ZenFiatRamp.getStats();
        
        const volumeElement = document.getElementById('integrated-fiat-volume');
        const ordersElement = document.getElementById('integrated-active-orders');
        
        if (volumeElement) {
          volumeElement.textContent = `$${stats.volume24h.toLocaleString()}`;
        }
        
        if (ordersElement) {
          ordersElement.textContent = stats.activeOrders.toString();
        }
      }
    } catch (error) {
      console.error('Failed to update fiat stats:', error);
    }
  }
  
  // Auto-initialize when DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initializeFiatRamp);
  } else {
    initializeFiatRamp();
  }
  
  // Also initialize when services are dynamically loaded
  window.addEventListener('zenswap-services-ready', initializeFiatRamp);
  
  console.log('📦 Fiat Ramp Integration script loaded');
  
})();
