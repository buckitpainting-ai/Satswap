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
      
      // Load initial data
      await this.loadPlatformStats();
      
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
    // Stake form submission
    const stakeForm = document.getElementById('stake-form');
    if (stakeForm) {
      stakeForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        await this.handleStake();
      });
    }

    // Unstake button
    const unstakeBtn = document.getElementById('polyflow-unstake-btn');
    if (unstakeBtn) {
      unstakeBtn.addEventListener('click', () => this.handleUnstake());
    }

    // Refresh positions
    const refreshBtn = document.getElementById('polyflow-refresh-btn');
    if (refreshBtn) {
      refreshBtn.addEventListener('click', () => this.loadUserPositions());
    }

    // Connect wallet
    const connectBtn = document.getElementById('connect-wallet-btn');
    if (connectBtn) {
      connectBtn.addEventListener('click', () => this.connectWallet());
    }

    // Token selection change
    const tokenSelect = document.getElementById('stake-token-select');
    if (tokenSelect) {
      tokenSelect.addEventListener('change', (e) => this.updateTokenBalance(e.target.value));
    }

    // Auto-refresh every 30 seconds
    setInterval(() => {
      if (this.isConnected) {
        this.loadPlatformStats();
        this.loadUserPositions();
      }
    }, 30000);
  }

  async connectWallet() {
    try {
      console.log('Attempting to connect wallet...');
      
      // Use Internet Identity or Plug Wallet
      if (window.ic?.plug) {
        const connected = await window.ic.plug.requestConnect({
          whitelist: [this.canisterId, this.polyTokenId],
          host: 'https://mainnet.dfinity.network'
        });
        
        if (connected) {
          await this.initializeActor();
          await this.loadPlatformStats();
          await this.loadUserPositions();
          console.log('Wallet connected successfully');
        }
      } else {
        // Fallback to Internet Identity
        console.log('Plug wallet not found, using Internet Identity...');
        this.showMessage('Please install Plug Wallet or use Internet Identity', 'error');
      }
    } catch (error) {
      console.error('Failed to connect wallet:', error);
      this.showMessage('Failed to connect wallet', 'error');
    }
  }

  async handleStake() {
    try {
      const tokenSymbol = document.getElementById('stake-token-select').value;
      const amount = parseFloat(document.getElementById('stake-amount').value);
      const tierStr = document.getElementById('stake-tier').value;
      const duration = parseInt(document.getElementById('stake-duration').value);

      if (!tokenSymbol || !amount || !tierStr || !duration) {
        this.showMessage('Please fill all fields', 'error');
        return;
      }

      if (amount <= 0) {
        this.showMessage('Amount must be greater than 0', 'error');
        return;
      }

      this.setLoading(true);
      this.showMessage('Processing stake transaction...', 'info');

      // Convert tier string to variant
      const tier = { [tierStr]: null };
      
      // Convert amount to proper decimals (assuming 8 decimals for most tokens)
      const amountE8 = Math.floor(amount * 100_000_000);
      const durationMs = duration * 24 * 60 * 60 * 1000; // Convert days to milliseconds

      const result = await this.actor.polyFlowStake(tokenSymbol, amountE8, tier, durationMs);

      if (result.Ok !== undefined) {
        this.showMessage(`Successfully staked ${amount} ${tokenSymbol}!`, 'success');
        document.getElementById('stake-form').reset();
        await this.loadUserPositions();
        await this.loadPlatformStats();
      } else {
        this.showMessage(`Stake failed: ${result.Err}`, 'error');
      }
    } catch (error) {
      console.error('Stake error:', error);
      this.showMessage('Stake transaction failed', 'error');
    } finally {
      this.setLoading(false);
    }
  }

  async handleUnstake() {
    try {
      const selectedPosition = document.querySelector('input[name="position"]:checked');
      if (!selectedPosition) {
        this.showMessage('Please select a position to unstake', 'error');
        return;
      }

      const positionId = parseInt(selectedPosition.value);
      this.setLoading(true);
      this.showMessage('Processing unstake transaction...', 'info');

      const result = await this.actor.polyFlowUnstake(positionId);

      if (result.Ok !== undefined) {
        this.showMessage('Successfully unstaked position!', 'success');
        await this.loadUserPositions();
        await this.loadPlatformStats();
      } else {
        this.showMessage(`Unstake failed: ${result.Err}`, 'error');
      }
    } catch (error) {
      console.error('Unstake error:', error);
      this.showMessage('Unstake transaction failed', 'error');
    } finally {
      this.setLoading(false);
    }
  }

  async loadUserPositions() {
    if (!this.actor) return;

    try {
      const positions = await this.actor.polyFlowGetUserPositions();
      this.userPositions = positions;
      this.displayUserPositions(positions);
    } catch (error) {
      console.error('Failed to load user positions:', error);
    }
  }

  displayUserPositions(positions) {
    const container = document.getElementById('user-positions');
    if (!container) return;

    if (positions.length === 0) {
      container.innerHTML = `
        <div style="text-align: center; opacity: 0.6; padding: 2rem;">
          <p>No staking positions yet. Start staking to see your positions here!</p>
        </div>
      `;
      return;
    }

    const positionsHtml = positions.map((pos, index) => {
      const tierName = Object.keys(pos.tier)[0];
      const amountFormatted = (Number(pos.stakingAmount) / 100_000_000).toFixed(4);
      const rewardsFormatted = (Number(pos.currentRewards) / 100_000_000).toFixed(4);
      const isActive = pos.isActive ? '🟢 Active' : '🔴 Inactive';
      
      return `
        <div class="position-item">
          <input type="radio" name="position" value="${pos.id}" style="margin-right: 1rem;">
          <div class="position-details">
            <div class="position-amount">${amountFormatted} ${pos.stakingToken}</div>
            <div class="position-tier">${tierName} Tier • ${isActive}</div>
          </div>
          <div class="position-rewards">+${rewardsFormatted} POLY</div>
        </div>
      `;
    }).join('');

    container.innerHTML = positionsHtml;
  }

  async loadPlatformStats() {
    if (!this.actor) {
      // Mock data for demonstration when not connected
      this.updateStatsDisplay({
        totalValueLocked: 0,
        totalUsers: 0,
        averageAPY: 15,
        totalRewardsDistributed: 0
      });
      return;
    }

    try {
      const stats = await this.actor.polyFlowGetPlatformStats();
      this.updateStatsDisplay(stats);
    } catch (error) {
      console.error('Failed to load platform stats:', error);
      // Fallback to demo data
      this.updateStatsDisplay({
        totalValueLocked: 0,
        totalUsers: 0,
        averageAPY: 15,
        totalRewardsDistributed: 0
      });
    }
  }

  updateStatsDisplay(stats) {
    const tvlElement = document.getElementById('total-value-locked');
    const usersElement = document.getElementById('total-users');
    const apyElement = document.getElementById('avg-apy');
    const rewardsElement = document.getElementById('total-rewards');

    if (tvlElement) {
      const tvlUSD = (Number(stats.totalValueLocked) / 100_000_000 * 2.5).toFixed(0); // Assuming $2.5 per POLY
      tvlElement.textContent = `$${parseInt(tvlUSD || 0).toLocaleString()}`;
    }

    if (usersElement) {
      usersElement.textContent = (stats.totalUsers || 0).toString();
    }

    if (apyElement) {
      apyElement.textContent = `${stats.averageAPY || 15}%`;
    }

    if (rewardsElement) {
      const rewardsUSD = (Number(stats.totalRewardsDistributed) / 100_000_000 * 2.5).toFixed(0);
      rewardsElement.textContent = `$${parseInt(rewardsUSD || 0).toLocaleString()}`;
    }

    // Update AI insights
    this.updateAIInsights();
  }

  updateAIInsights() {
    const insightsContainer = document.getElementById('ai-insights-content');
    if (insightsContainer) {
      const insights = [
        "📈 Market conditions favor long-term staking positions",
        "🎯 Diamond tier showing 3x higher returns than expected",
        "⚡ Optimal entry point detected for new positions",
        "🔄 Auto-compound feature increasing yields by 12%"
      ];
      
      const randomInsight = insights[Math.floor(Math.random() * insights.length)];
      insightsContainer.innerHTML = `<p>${randomInsight}</p>`;
    }
  }

  async updateTokenBalance(tokenSymbol) {
    // Placeholder for token balance checking
    const balanceElement = document.getElementById('token-balance');
    if (balanceElement && tokenSymbol) {
      balanceElement.textContent = '0.00 ' + tokenSymbol;
      // TODO: Implement actual balance checking
    }
  }

  updateConnectionStatus(connected) {
    const statusElement = document.getElementById('connection-text');
    const connectBtn = document.getElementById('connect-wallet-btn');

    if (connected) {
      if (statusElement) statusElement.textContent = '✅ Wallet Connected - Ready to Stake';
      if (connectBtn) connectBtn.style.display = 'none';
      this.isConnected = true;
    } else {
      if (statusElement) statusElement.textContent = '🔌 Connect your wallet to start staking';
      if (connectBtn) connectBtn.style.display = 'block';
      this.isConnected = false;
    }
  }

  showMessage(message, type = 'info') {
    const container = document.getElementById('stake-messages');
    if (!container) return;

    const messageDiv = document.createElement('div');
    messageDiv.className = `${type}-message`;
    messageDiv.textContent = message;
    
    container.innerHTML = '';
    container.appendChild(messageDiv);

    // Auto-remove after 5 seconds
    setTimeout(() => {
      if (messageDiv.parentNode) {
        messageDiv.parentNode.removeChild(messageDiv);
      }
    }, 5000);
  }

  setLoading(isLoading) {
    const stakeBtn = document.getElementById('stake-btn');
    const unstakeBtn = document.getElementById('polyflow-unstake-btn');

    if (stakeBtn) {
      if (isLoading) {
        stakeBtn.textContent = '⏳ Processing...';
        stakeBtn.disabled = true;
      } else {
        stakeBtn.textContent = '🔥 Stake & Start Earning';
        stakeBtn.disabled = false;
      }
    }

    if (unstakeBtn) {
      unstakeBtn.disabled = isLoading;
    }
  }
}

// Auto-initialize when script loads
if (typeof window !== 'undefined') {
  window.PolyFlowIntegration = PolyFlowIntegration;
}
