// =========================================================================
// File: src/poly_frontend_canister/dist/assets/polyflow-integration.js
//
// Frontend JavaScript integration for PolyFlow staking platform
// Handles UI interactions, wallet connections, and real-time updates
//
// =========================================================================

class PolyFlowIntegration {
  constructor() {
    this.canisterId = 'YOUR_JACKPOT_NEST_CANISTER_ID'; // JackpotNest with PolyFlow integration
    this.polyTokenId = 'bkyz2-fmaaa-aaaah-qaaaq-cai'; // POLY token canister ID
    this.actor = null;
    this.userPositions = [];
    this.supportedTokens = [];
    this.isConnected = false;
    this.init();
  }

  async init() {
    try {
      // Initialize Internet Identity and create actor
      await this.initializeActor();
      
      // Load supported tokens
      await this.loadSupportedTokens();
      
      // Setup UI event listeners
      this.setupEventListeners();
      
      console.log('PolyFlow integration initialized successfully');
    } catch (error) {
      console.error('Failed to initialize PolyFlow:', error);
    }
  }

  async initializeActor() {
    try {
      console.log('Initializing PolyFlow actor with JackpotNest canister...');
      
      // Use existing Polyglot.fi authentication if available
      if (window.ic && window.ic.plug) {
        const connected = await window.ic.plug.isConnected();
        if (connected) {
          this.actor = await window.ic.plug.createActor({
            canisterId: this.canisterId,
            interfaceFactory: ({ IDL }) => {
              // Define the interface for JackpotNest with PolyFlow functions
              const StakingTier = IDL.Variant({
                'Bronze': IDL.Null,
                'Silver': IDL.Null,  
                'Gold': IDL.Null,
                'Diamond': IDL.Null
              });
              
              const StakingPosition = IDL.Record({
                id: IDL.Nat,
                stakingAmount: IDL.Nat,
                stakingToken: IDL.Text,
                tier: StakingTier,
                stakingStartTime: IDL.Int,
                stakingDuration: IDL.Int,
                currentRewards: IDL.Nat,
                isActive: IDL.Bool
              });
              
              return IDL.Service({
                polyFlowStake: IDL.Func([IDL.Text, IDL.Nat, StakingTier, IDL.Int], [IDL.Variant({'Ok': IDL.Nat, 'Err': IDL.Text})], []),
                polyFlowUnstake: IDL.Func([IDL.Nat], [IDL.Variant({'Ok': IDL.Nat, 'Err': IDL.Text})], []),
                polyFlowGetUserPositions: IDL.Func([], [IDL.Vec(StakingPosition)], ['query']),
                polyFlowGetPlatformStats: IDL.Func([], [IDL.Record({
                  totalValueLocked: IDL.Nat,
                  totalUsers: IDL.Nat,
                  averageAPY: IDL.Nat,
                  totalRewardsDistributed: IDL.Nat
                })], ['query'])
              });
            }
          });
          this.isConnected = true;
          this.updateConnectionStatus(true);
        }
      }
      
      console.log('PolyFlow actor initialized successfully');
    } catch (error) {
      console.error('Failed to initialize actor:', error);
      this.updateConnectionStatus(false);
    }
  }

  async loadSupportedTokens() {
    // Define supported tokens for PolyFlow staking
    this.supportedTokens = [
      { symbol: 'ICP', name: 'Internet Computer', decimals: 8 },
      { symbol: 'ckBTC', name: 'Chain-Key Bitcoin', decimals: 8 },
      { symbol: 'ckETH', name: 'Chain-Key Ethereum', decimals: 18 },
      { symbol: 'ckUSDC', name: 'Chain-Key USDC', decimals: 6 },
      { symbol: 'POLY', name: 'Polyglot Token', decimals: 8 },
      { symbol: 'CHAT', name: 'OpenChat Token', decimals: 8 }
    ];
    
    console.log('Supported tokens loaded:', this.supportedTokens.length);
    this.populateTokenDropdown();
  }

  populateTokenDropdown() {
    const tokenSelect = document.getElementById('stake-token-select');
    if (tokenSelect) {
      // Clear existing options except the first one
      tokenSelect.innerHTML = '<option value="">Choose a token to stake...</option>';
      
      this.supportedTokens.forEach(token => {
        const option = document.createElement('option');
        option.value = token.symbol;
        option.textContent = `${token.symbol} - ${token.name}`;
        tokenSelect.appendChild(option);
      });
    }
  }

  setupEventListeners() {
    // Stake button
    const stakeBtn = document.getElementById('polyflow-stake-btn');
    if (stakeBtn) {
      stakeBtn.addEventListener('click', () => this.handleStake());
    }

    // Unstake button  
    const unstakeBtn = document.getElementById('polyflow-unstake-btn');
    if (unstakeBtn) {
      unstakeBtn.addEventListener('click', () => this.handleUnstake());
    }

    // Refresh positions
    const refreshBtn = document.getElementById('polyflow-refresh-btn');
    if (refreshBtn) {
      refreshBtn.addEventListener('click', () => this.refreshUserData());
    }

    // Tier selection
    const tierSelect = document.getElementById('polyflow-tier-select');
    if (tierSelect) {
      tierSelect.addEventListener('change', () => this.updateYieldProjection());
    }
  }

  populateTokenDropdown() {
    const dropdown = document.getElementById('polyflow-token-select');
    if (!dropdown) return;

    dropdown.innerHTML = '<option value="">Select Token</option>';
    
    this.supportedTokens.forEach(token => {
      const option = document.createElement('option');
      option.value = token;
      option.textContent = token;
      dropdown.appendChild(option);
    });
  }

  async handleStake() {
    try {
      const token = document.getElementById('polyflow-token-select').value;
      const amount = document.getElementById('polyflow-amount-input').value;
      const tier = document.getElementById('polyflow-tier-select').value;

      if (!token || !amount || !tier) {
        this.showMessage('Please fill in all fields', 'error');
        return;
      }

      // Convert amount to proper format (assuming 8 decimal places)
      const amountNat = Math.floor(parseFloat(amount) * 100000000);

      this.showMessage('Processing stake transaction...', 'info');

      const result = await this.actor.stakeToken(token, amountNat, { [tier]: null });
      
      if (result.Ok) {
        this.showMessage(`Successfully staked ${amount} ${token}!`, 'success');
        await this.refreshUserData();
        this.clearForm();
      } else {
        this.showMessage(`Staking failed: ${result.Err}`, 'error');
      }

    } catch (error) {
      console.error('Stake error:', error);
      this.showMessage('Transaction failed. Please try again.', 'error');
    }
  }

  async handleUnstake() {
    try {
      const positionIndex = document.getElementById('polyflow-position-select').value;
      const token = document.getElementById('polyflow-unstake-token').value;

      if (positionIndex === '' || !token) {
        this.showMessage('Please select a position to unstake', 'error');
        return;
      }

      this.showMessage('Processing unstake transaction...', 'info');

      const result = await this.actor.unstakeToken(token, parseInt(positionIndex));
      
      if (result.Ok) {
        const amountReceived = result.Ok / 100000000; // Convert back to decimal
        this.showMessage(`Successfully unstaked! Received ${amountReceived} ${token}`, 'success');
        await this.refreshUserData();
      } else {
        this.showMessage(`Unstaking failed: ${result.Err}`, 'error');
      }

    } catch (error) {
      console.error('Unstake error:', error);
      this.showMessage('Transaction failed. Please try again.', 'error');
    }
  }

  async refreshUserData() {
    try {
      // Load user positions
      const positions = await this.actor.getUserPositions();
      this.userPositions = positions;
      this.updatePositionsDisplay();

      // Load current rewards
      const rewardsResult = await this.actor.calculateRewards();
      if (rewardsResult.Ok) {
        this.updateRewardsDisplay(rewardsResult.Ok);
      }

      // Load platform stats
      const stats = await this.actor.getPlatformStats();
      this.updateStatsDisplay(stats);

    } catch (error) {
      console.error('Failed to refresh user data:', error);
    }
  }

  updatePositionsDisplay() {
    const container = document.getElementById('polyflow-positions');
    if (!container) return;

    if (this.userPositions.length === 0) {
      container.innerHTML = '<p class="no-positions">No staking positions found.</p>';
      return;
    }

    let html = '<div class="positions-grid">';
    
    this.userPositions.forEach((position, index) => {
      const startDate = new Date(Number(position.stakingStartTime) / 1000000).toLocaleDateString();
      const originalAmount = position.originalAmount / 100000000;
      const polyAmount = position.polyEquivalent / 100000000;
      
      html += `
        <div class="position-card">
          <div class="position-header">
            <h4>${position.originalToken}</h4>
            <span class="tier-badge tier-${position.stakingTier.toLowerCase()}">${Object.keys(position.stakingTier)[0]}</span>
          </div>
          <div class="position-details">
            <p><strong>Amount:</strong> ${originalAmount} ${position.originalToken}</p>
            <p><strong>POLY Equivalent:</strong> ${polyAmount}</p>
            <p><strong>Start Date:</strong> ${startDate}</p>
            <p><strong>Rewards:</strong> ${position.totalRewards / 100000000} POLY</p>
          </div>
          <button class="unstake-btn" onclick="polyFlow.selectPositionForUnstake(${index}, '${position.originalToken}')">
            Unstake
          </button>
        </div>
      `;
    });
    
    html += '</div>';
    container.innerHTML = html;
  }

  updateRewardsDisplay(rewards) {
    const container = document.getElementById('polyflow-rewards');
    if (!container) return;

    let html = '<div class="rewards-summary">';
    let totalValue = 0;

    rewards.forEach(([token, amount]) => {
      const displayAmount = amount / 100000000;
      html += `
        <div class="reward-item">
          <span class="token">${token}</span>
          <span class="amount">${displayAmount.toFixed(6)}</span>
        </div>
      `;
      totalValue += displayAmount; // Simplified - would need proper USD conversion
    });

    html += `
      <div class="total-rewards">
        <strong>Estimated Total: $${(totalValue * 50).toFixed(2)}</strong>
      </div>
    </div>`;

    container.innerHTML = html;
  }

  updateStatsDisplay(stats) {
    const elements = {
      'polyflow-tvl': `$${(stats.totalValueLocked * 50 / 100000000).toLocaleString()}`,
      'polyflow-users': stats.totalUsers.toLocaleString(),
      'polyflow-rewards': `${(stats.totalRewardsDistributed / 100000000).toFixed(2)} POLY`,
      'polyflow-age': `${Math.floor(stats.platformAge / (1000000 * 60 * 60 * 24))} days`
    };

    Object.entries(elements).forEach(([id, value]) => {
      const element = document.getElementById(id);
      if (element) element.textContent = value;
    });
  }

  selectPositionForUnstake(index, token) {
    document.getElementById('polyflow-position-select').value = index;
    document.getElementById('polyflow-unstake-token').value = token;
    
    // Scroll to unstake section
    document.getElementById('polyflow-unstake-section').scrollIntoView({ 
      behavior: 'smooth' 
    });
  }

  updateYieldProjection() {
    const tier = document.getElementById('polyflow-tier-select').value;
    const amount = parseFloat(document.getElementById('polyflow-amount-input').value) || 0;
    
    if (!tier || amount === 0) return;

    const yieldRates = {
      Conservative: { min: 8, max: 10 },
      Balanced: { min: 12, max: 16 },
      Aggressive: { min: 15, max: 25 }
    };

    const rate = yieldRates[tier];
    if (rate) {
      const minYield = (amount * rate.min) / 100;
      const maxYield = (amount * rate.max) / 100;
      
      const projectionElement = document.getElementById('polyflow-yield-projection');
      if (projectionElement) {
        projectionElement.innerHTML = `
          <div class="yield-projection">
            <h4>Annual Yield Projection</h4>
            <p class="yield-range">${minYield.toFixed(2)} - ${maxYield.toFixed(2)} tokens</p>
            <p class="yield-rate">${rate.min}% - ${rate.max}% APY</p>
          </div>
        `;
      }
    }
  }

  clearForm() {
    document.getElementById('polyflow-token-select').value = '';
    document.getElementById('polyflow-amount-input').value = '';
    document.getElementById('polyflow-tier-select').value = '';
    document.getElementById('polyflow-yield-projection').innerHTML = '';
  }

  showMessage(message, type) {
    const messageContainer = document.getElementById('polyflow-messages');
    if (!messageContainer) {
      console.log(`${type.toUpperCase()}: ${message}`);
      return;
    }

    const messageElement = document.createElement('div');
    messageElement.className = `message ${type}`;
    messageElement.textContent = message;
    
    messageContainer.appendChild(messageElement);
    
    // Remove message after 5 seconds
    setTimeout(() => {
      if (messageElement.parentNode) {
        messageElement.parentNode.removeChild(messageElement);
      }
    }, 5000);
  }
}

// Initialize PolyFlow when DOM is loaded
let polyFlow;
document.addEventListener('DOMContentLoaded', () => {
  polyFlow = new PolyFlowIntegration();
});

// Export for global access
window.PolyFlow = PolyFlowIntegration;
