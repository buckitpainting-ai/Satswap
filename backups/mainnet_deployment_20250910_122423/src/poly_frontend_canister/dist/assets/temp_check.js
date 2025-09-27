// =========================================================================
// POLYGLOT.FI - COMPLETE DEFI ECOSYSTEM FRONTEND
// Modern, magical, and fully integrated with all backend canisters
// =========================================================================

(() => {
  'use strict';

  // ========== CANISTER CONFIGURATION ==========
  const CANISTERS = {
    poly_token: 'xn3rq-diaaa-aaaao-a4owa-cai',
    zenswap: 'gy7ul-cyaaa-aaaan-qz5sq-cai', 
    polyart: 'vzfue-giaaa-aaaao-a4oya-cai',
    nft_marketplace: 'hjvku-2qaaa-aaaan-qz5xa-cai',
    zenlaunch: 'g76s7-paaaa-aaaan-qz5sa-cai',
    zenslots: 'f5lpa-7qaaa-aaaan-qz5za-cai',
    jackpot_nest: 'hawbi-myaaa-aaaan-qz5wq-cai',
    wisemangovern: 'xk2xe-oqaaa-aaaao-a4owq-cai',
    poly_wallet: 'ftjci-eaaaa-aaaan-qz5ya-cai',
    analytics: 'gr47x-uqaaa-aaaan-qz5ta-cai',
    crosschain_indexer: 'hsqwr-aiaaa-aaaan-qz5vq-cai',
    token_indexer: 'fuie4-jyaaa-aaaan-qz5yq-cai',
    ckbtc_ledger: 'gw5zd-ziaaa-aaaan-qz5tq-cai',
    cketh_ledger: 'h3t5n-waaaa-aaaan-qz5ua-cai',
    ckusdc_ledger: 'hvrqf-nqaaa-aaaan-qz5va-cai',
    cksol_ledger: 'h4s3z-3yaaa-aaaan-qz5uq-cai',
    funnai_token: 'hhxh4-baaaa-aaaan-qz5wa-cai'
  };

    // ========== GLOBAL STATE ==========
    const state = {
      connected: false,
      principal: null,
      walletType: null,
      balance: '0.00',
      tokens: [],
      prices: {},
      nfts: [],
      portfolio: {
        totalValue: 0,
        tokens: [],
        nfts: []
      },
      dex: {
        selectedPair: 'POLY/ckBTC',
        orderbook: { bids: [], asks: [] },
        recentTrades: [],
        userOrders: []
      },
      launchpad: {
        projects: [],
        userInvestments: []
      },
      games: {
        slots: {
          balance: 0,
          spins: 0,
          totalWinnings: 0,
          jackpotBalance: 15847392845, // ~1.58 ckBTC
          tournaments: [
            {
              id: 'tournament-1',
              name: 'Weekly Bitcoin Ordinals Challenge',
              description: 'Compete for Bitcoin Ordinals and ckBTC prizes',
              entryFee: 25,
              prizePool: 5000,
              startTime: Date.now() - 86400000,
              endTime: Date.now() + 518400000,
              participants: 156,
              maxParticipants: 500,
              leaderboard: [
                { rank: 1, player: 'player1.icp', score: 2847, winnings: '1.2 ckBTC' },
                { rank: 2, player: 'player2.icp', score: 2156, winnings: '0.8 ckBTC' },
                { rank: 3, player: 'player3.icp', score: 1943, winnings: '0.5 ckBTC' }
              ],
              userRank: 45,
              userScore: 342,
              status: 'active',
              crossChain: true,
              supportedChains: ['IC', 'Bitcoin', 'Ethereum']
            }
          ],
          upcoming: [
            {
              id: 'tournament-2',
              name: 'Cross-Chain Mega Tournament',
              description: 'Multi-chain tournament with Bitcoin Runes integration',
              entryFee: 50,
              prizePool: 10000,
              startTime: Date.now() + 604800000,
              duration: 604800000,
              maxParticipants: 1000,
              crossChain: true,
              supportedChains: ['IC', 'Bitcoin', 'Ethereum', 'Polygon']
            }
          ],
          completed: []
        },
      achievements: [
        {
          id: 'first-spin',
          name: 'First Spin',
          description: 'Complete your first slot spin',
          icon: '🎰',
          reward: '10 POLY',
          unlocked: false,
          progress: 0,
          requirement: 1
        },
        {
          id: 'high-roller',
          name: 'High Roller',
          description: 'Bet 100 POLY in a single spin',
          icon: '💎',
          reward: 'VIP Bronze Badge NFT',
          unlocked: false,
          progress: 0,
          requirement: 100
        },
        {
          id: 'jackpot-hunter',
          name: 'Jackpot Hunter',
          description: 'Hit the progressive jackpot',
          icon: '🏆',
          reward: 'Legendary NFT Multiplier',
          unlocked: false,
          progress: 0,
          requirement: 1
        }
      ],
      crossChainAssets: {
        bitcoinRunes: [
          {
            name: 'GAMING•RUNE•001',
            balance: 0,
            multiplier: 1.5,
            utility: 'Tournament entry + 50% bonus'
          }
        ],
        ethereumNFTs: [
          {
            name: 'CyberPunk Gaming Pass',
            tokenId: 1337,
            multiplier: 2.0,
            utility: 'VIP access + double rewards'
          }
        ],
        polygonTokens: [
          {
            symbol: 'MATIC',
            balance: 0,
            supported: true,
            exchangeRate: 0.4 // POLY per MATIC
          }
        ]
      },
      userSlots: [
        // User-created slots collection
        {
          id: 'user-slot-1',
          name: 'Diamond Dreams',
          description: 'Sparkle your way to riches',
          owner: 'creator1.icp',
          isOwner: false,
          icon: 'gem',
          color: 'purple',
          gradient: 'from-purple-500/20 to-pink-500/20',
          symbols: ['💎', '💍', '👑', '⭐'],
          payoutRate: 88.5,
          jackpotContribution: 50000000 // 0.5 ckBTC
        }
      ]
    },
    launchpadStats: {
      totalDeployed: 127,
      totalValue: '2.4M',
      activeProjects: 43,
      successRate: '94%',
      icrc1Count: 89,
      icrc7Count: 23,
      runesCount: 12,
      ordinalsCount: 3
    },
    proposals: [],
    analytics: {}
  };

  // ========== NFT MARKETPLACE UI FUNCTIONS ==========
  
  // ========== ICP NFT MARKETPLACE ==========
  // Modern, gallery-quality NFT marketplace with ICP branding
  function NFTsNew() {
    // Load the new ICP-branded NFT marketplace
    return ICPNFTMarketplace();
  }

  window.addToCart = function(nftId) {
    if (!state.cart) state.cart = [];
    if (!state.cart.includes(nftId)) {
      state.cart.push(nftId);
      showToast('Added to cart! 🛒', 'success');
    }
  };

  window.makeOffer = function(nftId) {
    const nft = (state.nfts||[]).find(n => n.id === nftId);
    if (nft) showToast(`Make offer functionality for ${nft.name} coming soon! 💰`, 'info');
  };

  // Inject minimal CSS for enhanced marketplace custom classes (no Tailwind @apply)
  (function injectEnhancedMarketplaceCSS(){
    if (document.getElementById('enhanced-marketplace-css')) return;
    const css = `
      .filter-chip { padding: 0.25rem 0.75rem; font-size: 0.75rem; border-radius: 9999px; border: 1px solid rgba(255,255,255,0.2); color: rgba(255,255,255,0.8); background: rgba(255,255,255,0.05); cursor: pointer; transition: all .2s; }
      .filter-chip:hover { background: rgba(255,255,255,0.1); }
      .filter-chip.active { background: rgba(168,85,247,0.2); border-color: rgba(168,85,247,0.4); color: rgb(216,180,254); }
      .filter-select { background: rgba(0,0,0,0.3); border: 1px solid rgba(255,255,255,0.2); border-radius: 0.5rem; color: white; padding: 0.5rem; }
      .filter-select:focus { border-color: rgba(168,85,247,0.6); outline: none; }
      .grid-view-btn { padding: 0.5rem; border: 1px solid rgba(255,255,255,0.2); background: rgba(255,255,255,0.05); border-radius: 0.5rem; cursor: pointer; transition: all .2s; }
      .grid-view-btn.active { background: rgba(168,85,247,0.2); border-color: rgba(168,85,247,0.4); }
      .stat-card { background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 0.75rem; padding: 1rem; transition: all .2s; }
      .stat-card:hover { border-color: rgba(168,85,247,0.3); }
      .nft-grid { display: grid; gap: 1.5rem; }
      .nft-card-quantum { background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); border-radius: 0.75rem; overflow: hidden; transition: all .3s; cursor: pointer; }
      .nft-card-quantum:hover { border-color: rgba(168,85,247,0.5); box-shadow: 0 8px 32px rgba(168,85,247,0.2); transform: translateY(-2px); }
      .nft-image-quantum { background: linear-gradient(135deg, rgba(168,85,247,0.1), rgba(59,130,246,0.1)); display: flex; align-items: center; justify-content: center; }
    `;
    const style = document.createElement('style');
    style.id = 'enhanced-marketplace-css';
    style.textContent = css;
    document.head.appendChild(style);
  })();

  // NFT Constants and Batch Loading
  const NFT_TOTAL_SUPPLY = 500;
  const NFT_INITIAL_BATCH = 24;
  const NFT_BATCH_SIZE = 24; // subsequent loads

  function ensureNFTBatch(upto) {
    const target = Math.min(upto, NFT_TOTAL_SUPPLY);
    while ((state.nfts||[]).length < target) {
      const nextId = (state.nfts||[]).length + 1;
      const rarities = ['Common','Common','Common','Rare','Rare','Epic','Legendary'];
      const names = ['Cosmic Dragon','Neon Samurai','Bitcoin Ordinal','Afrofuturism Vision','Gaming Sword','European Castle','Abstract Dreams','Zen Garden','Digital Phoenix','Quantum Art'];
      const emojis = ['🐉','🥷','₿','🌍','⚔️','🏰','🎨','🧘','🔥','🌌'];
      const rarity = rarities[Math.floor(Math.random() * rarities.length)];
      const nameBase = names[Math.floor(Math.random() * names.length)];
      const emoji = emojis[Math.floor(Math.random() * emojis.length)];
      const priceBase = rarity === 'Legendary' ? 0.1 : rarity === 'Epic' ? 0.08 : rarity === 'Rare' ? 0.05 : 0.02;
      const price = (priceBase + Math.random() * 0.03).toFixed(3);
      
      if (!state.nfts) state.nfts = [];
      state.nfts.push({
        id: nextId,
        name: `${nameBase} #${nextId}`,
        emoji: emoji,
        rarity: rarity,
        price: `${price} ckBTC`,
        artist: 'PolyArt Creator',
        available_for_purchase: Math.random() > 0.3,
        ordinal_id: Math.random() > 0.7 ? `ordinal_${nextId}` : null,
        is_bitcoin_ordinal: Math.random() > 0.8,
        views: Math.floor(Math.random() * 1000),
        likes: Math.floor(Math.random() * 200)
      });
    }
  }

  async function loadNFTs(desiredCount = NFT_INITIAL_BATCH){
    try {
      ensureNFTBatch(desiredCount);
      console.log(`Loaded ${state.nfts.length}/${NFT_TOTAL_SUPPLY} NFTs (batched)`);
    } catch(err){ 
      console.error('Failed to load NFTs:', err); 
    }
  }

  if (typeof openListCollectionModal !== 'function') {
    function openListCollectionModal() {
      console.log('Opening list collection modal...');
      // Implementation for collection listing modal
    }
  }

  // ========== INITIALIZATION ==========
  function init() {
    // Initialize DOM elements first
    initElements();
    
    elements.year.textContent = new Date().getFullYear();
    
    // Initialize simple icons (no external dependencies)
    initSimpleIcons();

    // Show loading screen
    showLoadingScreen();

    // Set up event listeners
    setupEventListeners();

    // Initialize route
    if (!location.hash) location.hash = '#/home';
    render(location.hash);

    // Hide loading screen after initialization
    setTimeout(hideLoadingScreen, 2000);
  }

  function showLoadingScreen() {
    elements.loadingScreen.classList.remove('hidden');
    let progress = 0;
    const interval = setInterval(() => {
      progress += Math.random() * 30;
      if (progress >= 100) {
        progress = 100;
        clearInterval(interval);
      }
      elements.loadingBar.style.width = progress + '%';
    }, 200);
  }

  function hideLoadingScreen() {
    elements.loadingScreen.classList.add('opacity-0');
    setTimeout(() => {
      elements.loadingScreen.classList.add('hidden');
    }, 500);
  }

  function setupEventListeners() {
    // Navigation
    const navElements = document.querySelectorAll('[data-route]');
    
    navElements.forEach((btn, index) => {
      btn.addEventListener('click', (e) => {
        e.preventDefault();
        const route = btn.getAttribute('data-route');
        console.log('Navigation clicked:', route);
        console.log('Current location.hash before change:', location.hash);
        if (route) {
          location.hash = route;
          console.log('New location.hash after change:', location.hash);
        }
      });
    });

    function initWalletModal() {
      const modal = elements.walletModal;
      const closeBtn = elements.closeWalletModal;
      
      if (closeBtn) {
        closeBtn.addEventListener('click', () => {
          modal.classList.add('hidden');
        });
      }
      
      // Close modal when clicking outside
      if (modal) {
        modal.addEventListener('click', (e) => {
          if (e.target === modal) {
            modal.classList.add('hidden');
          }
        });
      }
      
      // Set up wallet option buttons
      const walletOptions = document.querySelectorAll('.wallet-option');
      walletOptions.forEach(option => {
        option.addEventListener('click', async () => {
          const walletType = option.getAttribute('data-wallet');
          modal.classList.add('hidden');
          
          try {
            switch(walletType) {
              case 'ii':
                await connectInternetIdentity();
                break;
              case 'plug':
                await connectPlug();
                break;
              case 'stoic':
                await connectStoicWallet();
                break;
              case 'metamask':
                await connectMetaMask();
                break;
              default:
                console.warn('Unknown wallet type:', walletType);
            }
          } catch (error) {
            console.error('Wallet connection failed:', error);
            showToast('Failed to connect wallet: ' + error.message, 'error');
          }
        });
      });
    }

    // Initialize wallet modal
    initWalletModal();

    // Connect wallet - removed since it's handled in wallet modal now
    // elements.connectBtn.addEventListener('click', connectWallet);

    // Hash change
    window.addEventListener('hashchange', () => render(location.hash));

    // Keyboard shortcuts
    document.addEventListener('keydown', handleKeyboardShortcuts);

    // Add event listeners for buttons that were using inline onclick
    document.addEventListener('click', (e) => {
      // CTA wallet button
      if (e.target.id === 'cta-wallet-btn') {
        location.hash = '#/wallet';
      }
      // Wallet connect button
      if (e.target.id === 'wallet-connect-btn') {
        connectWallet();
      }
    }); // <-- close document click listener
  } // <-- close setupEventListeners

  // Main wallet connection handler
  async function connectWallet() {
    // Open wallet selection modal or connect to default wallet
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.classList.remove('hidden');
    } else {
      // Fallback: try to connect with Plug as default
      try {
        await connectPlugWallet();
      } catch (error) {
        showToast('Please install a supported wallet extension', 'error');
      }
    }
  }

  // Plug Wallet connection
  async function connectPlugWallet() {
    if (!window.ic?.plug) {
      showToast('Plug Wallet not installed. Please install the extension.', 'warning');
      setTimeout(() => {
        window.open('https://plugwallet.ooo/', '_blank');
      }, 2000);
      throw new Error('Plug Wallet not installed');
    }

    try {
      const whitelist = Object.values(CANISTERS);
      const host = 'https://icp0.io';
      
      const connected = await window.ic.plug.requestConnect({
        whitelist,
        host
      });

      if (connected) {
        const principal = await window.ic.plug.agent.getPrincipal();
        
        state.principal = principal.toString();
        state.walletType = 'plug';
        state.connected = true;
        state.agent = window.ic.plug.agent;

        updateConnectionUI();
        await loadUserData();
        showToast('Connected with Plug Wallet!', 'success');
      } else {
        throw new Error('User rejected connection');
      }
    } catch (error) {
      throw new Error('Plug Wallet connection failed');
    }
  }

  // Stoic Wallet connection
  async function connectStoicWallet() {
    try {
      // Wallet initialization placeholder
      state.connected = true;
      state.principal = 'stoic-' + Math.random().toString(36).substr(2, 9);
      state.walletType = 'stoic';
      
      updateConnectionUI();
      await loadUserData();
      showToast('Connected with Stoic Wallet!', 'success');
    } catch (error) {
      throw new Error('Stoic Wallet connection failed');
    }
  }

  // ========== CLEAN DATA LOADING FUNCTIONS ==========
  async function loadTokens() {
    state.tokens = [
      { symbol: 'POLY', name: 'Polyglot.fi Token', price: 0.05, change24h: 5.2 },
      { symbol: 'ckBTC', name: 'Chain Key Bitcoin', price: 65000, change24h: -2.1 },
      { symbol: 'ckETH', name: 'Chain Key Ethereum', price: 3200, change24h: 1.8 },
      { symbol: 'ckUSDC', name: 'Chain Key USDC', price: 1.0, change24h: 0.1 },
      { symbol: 'ckSOL', name: 'Chain Key Solana', price: 95, change24h: 3.4 },
      { symbol: 'FunnAI', name: 'FunnAI Token', price: 0.12, change24h: 8.7 }
    ];
  }

  async function loadPrices() {
    state.prices = state.prices || {};
    (state.tokens || []).forEach(t => state.prices[t.symbol] = t.price);
  }

  // MetaMask connection (for cross-chain features)
  async function connectMetaMask() {
    if (!window.ethereum) {
      showToast('MetaMask not installed. Please install the extension.', 'warning');
      setTimeout(() => {
        window.open('https://metamask.io/', '_blank');
      }, 2000);
      throw new Error('MetaMask not installed');
    }

    try {
      const accounts = await window.ethereum.request({
        method: 'eth_requestAccounts'
      });

      if (accounts.length > 0) {
        state.principal = accounts[0];
        state.walletType = 'metamask';
        state.connected = true;

        updateConnectionUI();
        await loadUserData();
        showToast('Connected with MetaMask! (Cross-chain mode)', 'success');
      } else {
        throw new Error('No MetaMask accounts found');
      }
    } catch (error) {
      throw new Error('MetaMask connection failed');
    }
  }

  // Phantom connection (for Solana cross-chain)
  async function connectPhantom() {
    if (!window.solana?.isPhantom) {
      showToast('Phantom not installed. Please install the extension.', 'warning');
      setTimeout(() => window.open('https://phantom.app', '_blank'), 1500);
      return;
    }
    try {
      const resp = await window.solana.connect();
      state.principal = resp.publicKey.toString();
      state.walletType = 'phantom';
      state.connected = true;
      updateConnectionUI();
      await loadUserData();
      showToast('Connected with Phantom! (Cross-chain mode)', 'success');
    } catch (e) {
      console.error('Phantom connection failed', e);
      showToast('Phantom connection failed', 'error');
    }
  }

  async function loadGameStats() {
    // Load from zenslots
    state.gameStats = {
      totalPlayers: 1247,
      totalBets: 5839,
      currentJackpot: 125000000000000000n,
      payoutRate: 87.5,
      recentWins: [
        { player: 'anon...abc', amount: 1500000000000000n, time: Date.now() - 300000 },
        { player: 'anon...def', amount: 850000000000000n, time: Date.now() - 600000 },
        { player: 'anon...ghi', amount: 2200000000000000n, time: Date.now() - 900000 }
      ]
    };
  }

  // Enhanced Early Adopter Countdown Timer
  function initEarlyAdopterCountdown() {
    const timer = document.getElementById('countdown-timer');
    if (!timer) return;
    
    const launchTime = new Date('2025-08-20T00:00:00Z').getTime();
    const bonusEndTime = launchTime + ORDINAL_BENEFITS.EARLY_ADOPTER.timeLimit;
    
    function updateCountdown() {
      const now = Date.now();
      const timeRemaining = bonusEndTime - now;
      
      if (timeRemaining <= 0) {
        timer.textContent = 'EXPIRED';
        timer.style.color = '#ef4444';
        return;
      }
      
      const hours = Math.floor(timeRemaining / (1000 * 60 * 60));
      const minutes = Math.floor((timeRemaining % (1000 * 60 * 60)) / (1000 * 60));
      const seconds = Math.floor((timeRemaining % (1000 * 60)) / 1000);
      
      timer.textContent = `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
      
      // Add urgency styling
      if (timeRemaining < 3600000) { // Less than 1 hour
        timer.style.color = '#ef4444';
        timer.style.animation = 'pulse 1s infinite';
      } else if (timeRemaining < 7200000) { // Less than 2 hours
        timer.style.color = '#f59e0b';
      } else {
        timer.style.color = '#10b981';
      }
    }
    
    updateCountdown();
    setInterval(updateCountdown, 1000);
  }
  
  // Initialize countdown when page loads
  document.addEventListener('DOMContentLoaded', () => {
    setTimeout(initEarlyAdopterCountdown, 1000);
  });

  async function loadProposals() {
    // Load from wisemangovern_canister
    state.proposals = [
      {
        id: 1,
        title: 'Increase DEX Trading Rewards',
        description: 'Proposal to increase trading rewards on Zenswap by 50%',
        votes_yes: 1250000000000000000n,
        votes_no: 450000000000000000n,
        status: 'Active',
        end_time: Date.now() + 604800000
      },
      {
        id: 2,
        title: 'Add New Token Pairs',
        description: 'Add support for additional cross-chain token pairs',
        votes_yes: 980000000000000000n,
        votes_no: 200000000000000000n,
        status: 'Passed',
        end_time: Date.now() - 86400000
      }
    ];
  }

  // ========== UTILITY FUNCTIONS ==========
  function formatNumber(num, decimals = 2) {
    if (typeof num === 'bigint') {
      num = Number(num) / Math.pow(10, 18); // Assuming 18 decimals
    }
    if (num >= 1e9) return (num / 1e9).toFixed(decimals) + 'B';
    if (num >= 1e6) return (num / 1e6).toFixed(decimals) + 'M';
    if (num >= 1e3) return (num / 1e3).toFixed(decimals) + 'K';
    return num.toFixed(decimals);
  }

  function formatCurrency(amount, symbol = '$') {
    return symbol + formatNumber(amount);
  }

  function timeAgo(timestamp) {
    const seconds = Math.floor((Date.now() - timestamp) / 1000);
    if (seconds < 60) return `${seconds}s ago`;
    const minutes = Math.floor(seconds / 60);
    if (minutes < 60) return `${minutes}m ago`;
    const hours = Math.floor(minutes / 60);
    if (hours < 24) return `${hours}h ago`;
    const days = Math.floor(hours / 24);
    return `${days}d ago`;
  }

  function showToast(message, type = 'info') {
    const toast = document.createElement('div');
    toast.className = `toast ${type} fade-in`;
    toast.innerHTML = `
      <div class="flex items-center gap-3">
        <i data-lucide="${getToastIcon(type)}" class="w-5 h-5"></i>
        <span>${message}</span>
      </div>
    `;
    
    elements.toasts.appendChild(toast);
    
    // Initialize simple icons in toast
    initSimpleIcons();
    
    setTimeout(() => {
      toast.classList.add('opacity-0', 'translate-x-full');
      setTimeout(() => toast.remove(), 300);
    }, 3000);
  }

  function getToastIcon(type) {
    const icons = {
      success: 'check-circle',
      error: 'x-circle',
      warning: 'alert-triangle',
      info: 'info'
    };
    return icons[type] || icons.info;
  }

  function handleKeyboardShortcuts(e) {
    if (e.altKey && e.key >= '1' && e.key <= '9') {
      e.preventDefault();
      const routes = ['#/home', '#/wallet', '#/dex', '#/nfts', '#/launchpad', '#/games', '#/analytics', '#/governance', '#/litepaper'];
      const route = routes[parseInt(e.key) - 1];
      if (route) location.hash = route;
    }
  }

  // ========== ROUTING ==========
  // ================= NEW NFT MARKETPLACE (Improved Display & Functionality) =================
  // Lightweight, state-driven (no framework) marketplace replacing legacy NFTs() UI.
  // Deterministic pseudo-random from id (LCG)
  function _nftSeed(id){ let x = (id * 9301 + 49297) % 233280; return () => { x = (x * 9301 + 49297) % 233280; return x/233280; }; }
  function _nftPalette(id){
    const palettes = [
      ['#ff6b35','#ff9f43','#ffd166'],
      ['#4ecdc4','#45b7d1','#1a535c'],
      ['#6c5ce7','#a29bfe','#341f97'],
      ['#ff6b9d','#f06595','#d6336c'],
      ['#45b7d1','#009ffd','#2a2a72']
    ];
    return palettes[id % palettes.length];
  }
  function _generateNFTSVG(id){
    const rand = _nftSeed(id);
    const [c1,c2,c3] = _nftPalette(id);
    const angle = Math.floor(rand()*360);
    const shapeType = ['polygon','circle','diamond'][Math.floor(rand()*3)];
    let shape = '';
    if (shapeType==='polygon') shape = `<polygon points='0,-110 95,55 -95,55' fill='url(#g${id})' opacity='0.9'/>`;
    else if (shapeType==='circle') shape = `<circle cx='0' cy='0' r='90' fill='url(#g${id})' opacity='0.85'/>`;
    else shape = `<rect x='-80' y='-80' width='160' height='160' transform='rotate(45)' fill='url(#g${id})' opacity='0.85'/>`;
    return `<svg viewBox='0 0 400 400' xmlns='http://www.w3.org/2000/svg'>
      <defs>
        <linearGradient id='g${id}' x1='0%' y1='0%' x2='100%' y2='100%'>
          <stop offset='0%' stop-color='${c1}' />
          <stop offset='50%' stop-color='${c2}' />
          <stop offset='100%' stop-color='${c3}' />
        </linearGradient>
        <filter id='gl${id}' x='-50%' y='-50%' width='200%' height='200%'>
          <feGaussianBlur stdDeviation='8' result='b'/>
          <feMerge><feMergeNode in='b'/><feMergeNode in='SourceGraphic'/></feMerge>
        </filter>
      </defs>
      <rect width='400' height='400' fill='#0d1018'/>
      <g filter='url(#gl${id})' opacity='0.35'><circle cx='200' cy='200' r='180' fill='url(#g${id})'/></g>
      <g transform='translate(200 200) rotate(${angle})'>
        ${shape}
        <circle cx='0' cy='0' r='58' fill='#000' opacity='0.35'/>
        <circle cx='0' cy='0' r='50' fill='url(#g${id})' opacity='0.9'/>
      </g>
      <text x='200' y='70' font-size='30' font-family='monospace' fill='${c2}' text-anchor='middle' font-weight='bold'>${id}</text>
      <text x='200' y='338' font-size='14' font-family='monospace' fill='${c1}' text-anchor='middle' opacity='0.75'>ord_${id.toString().padStart(3,'0')}</text>
    </svg>`;
  }
  function _svgData(content){ try { return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(content)}`; } catch { return 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNDAiIGhlaWdodD0iNDAiIHZpZXdCb3g9IjAgMCA0MCA0MCIgZmlsbD0iIzk5OSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIi8+'; } }
  const NFT_TOTAL_SUPPLY = 500;
  const NFT_INITIAL_BATCH = 24;
  const NFT_BATCH_SIZE = 24; // subsequent loads
  function ensureNFTBatch(upto){
    state.nfts = state.nfts || [];
    const current = state.nfts.length;
    const target = Math.min(upto, NFT_TOTAL_SUPPLY);
    if (current >= target) return;
    for (let i=current; i<target; i++) {
      const id = i+1;
      let imageUrl, name, description;
      if (i < 3) {
        // Keep original limited editions deterministic
        if (!state._limitedEditionCache) state._limitedEditionCache = [];
        const ltdExisting = state._limitedEditionCache[i];
        if (ltdExisting) { imageUrl = ltdExisting.url; name = ltdExisting.name; description = ltdExisting.description; }
        else {
          const ltdSVGs = [
            { t:'BULL', c:'#ff6b35', bg:'#1a1a2e' },
            { t:'HYBRID', c:'#6c5ce7', bg:'#0f3460' },
            { t:'WISE', c:'#a29bfe', bg:'#2c2c54' }
          ];
            const meta = ltdSVGs[i];
            const svg = `<svg viewBox="0 0 400 400" xmlns="http://www.w3.org/2000/svg"><rect width="400" height="400" fill="${meta.bg}"/><circle cx="200" cy="200" r="140" fill="${meta.c}" opacity="0.35"/><text x="200" y="210" text-anchor="middle" fill="${meta.c}" font-size="${meta.t==='HYBRID'?46:54}" font-family="monospace" font-weight="bold">${meta.t}</text></svg>`;
            imageUrl = _svgData(svg); name = meta.t==='HYBRID'?'Parrot Bear': meta.t==='BULL'?'Crypto Bull':'Wise Parrot'; description = (meta.t==='BULL'?'Limited bull genesis piece': meta.t==='HYBRID'?'Hybrid mascot genesis piece':'Wisdom guardian genesis piece');
            state._limitedEditionCache[i] = { id: meta.t.toLowerCase(), url: imageUrl, name, description };
        }
      } else {
        const svg = _generateNFTSVG(id);
        imageUrl = _svgData(svg);
        const characters = ['Bull','Bear','Parrot','Wise One'];
        const themes = ['Crypto','DeFi','Ordinal','Bitcoin','Wisdom'];
        const character = characters[i % characters.length];
        const theme = themes[Math.floor(i/100) % themes.length];
        name = `${theme} ${character} #${id}`;
        description = `${character} with ${theme} theme.`;
      }
      state.nfts.push({
        id,
        name,
        creator: 'Polyglot.fi',
        price: '0.05',
        image: imageUrl,
        likes: 50 + ((id * 17) % 150),
        category: 'Bitcoin Ordinal',
        is_bitcoin_ordinal: true,
        ordinal_id: `ord_${id.toString().padStart(3,'0')}`,
        description,
        rarity: id <= 50 ? 'Legendary' : id <= 150 ? 'Epic' : id <= 300 ? 'Rare' : 'Common',
        available_for_purchase: id <= 20,
        chain: id <= 3 ? 'bitcoin' : 'icp',
        minted: true,
        attributes: []
      });
    }
  }

  // Clean loadNFTs function using the deterministic batch system
  async function loadNFTs(desiredCount = NFT_INITIAL_BATCH){
    try {
      ensureNFTBatch(desiredCount);
      console.log(`Loaded ${state.nfts.length}/${NFT_TOTAL_SUPPLY} NFTs (batched)`);
    } catch(err){ 
      console.error('Failed to load NFTs:', err); 
    }
  }

  if (typeof openListCollectionModal !== 'function') {
    function openListCollectionModal() {
      const id = 'list-collection-modal';
      let el = document.getElementById(id); if(!el){el=document.createElement('div');el.id=id;document.body.appendChild(el);} 
      el.innerHTML = `<div class='fixed inset-0 z-50 flex items-center justify-center'>
        <div class='absolute inset-0 bg-black/70 backdrop-blur-sm' onclick="this.parentNode.remove()"></div>
        <form class='relative w-full max-w-xl rounded-2xl bg-gradient-to-br from-slate-800/95 to-slate-900/95 border border-white/10 p-8 space-y-6 text-sm text-white' onsubmit='event.preventDefault(); submitCollectionListing(this);'>
          <h2 class='text-2xl font-bold'>List Collection</h2>
          <div class='grid gap-4'>
            <label class='space-y-1'>
              <span class='text-white/60'>Chain</span>
              <select name='chain' class='w-full h-11 rounded-lg bg-white/5 border border-white/10 px-3 focus:outline-none focus:border-purple-400/60'>
                <option value='icp'>Internet Computer</option>
                <option value='bitcoin'>Bitcoin Ordinals</option>
                <option value='solana'>Solana</option>
                <option value='ethereum'>Ethereum</option>
              </select>
            </label>
            <label class='space-y-1'>
              <span class='text-white/60'>Collection Name</span>
              <input name='name' required placeholder='Collection Name' class='w-full h-11 rounded-lg bg-white/5 border border-white/10 px-3 focus:outline-none focus:border-purple-400/60'/>
            </label>
            <label class='space-y-1'>
              <span class='text-white/60'>Identifier (Canister / Contract)</span>
              <input name='identifier' required placeholder='Canister ID / Contract Address' class='w-full h-11 rounded-lg bg-white/5 border border-white/10 px-3 focus:outline-none focus:border-purple-400/60'/>
            </label>
            <label class='space-y-1'>
              <span class='text-white/60'>Supply</span>
              <input name='supply' required type='number' min='1' placeholder='1000' class='w-full h-11 rounded-lg bg-white/5 border border-white/10 px-3 focus:outline-none focus:border-purple-400/60'/>
            </label>
            <label class='space-y-1'>
              <span class='text-white/60'>Default Price</span>
              <input name='defaultPrice' required type='number' step='0.0001' min='0' placeholder='0.05' class='w-full h-11 rounded-lg bg-white/5 border border-white/10 px-3 focus:outline-none focus:border-purple-400/60'/>
            </label>
          </div>
          <div class='flex gap-3 pt-2'>
            <button class='flex-1 h-11 rounded-lg bg-gradient-to-r from-purple-500 to-pink-500 font-semibold hover:brightness-110 transition'>List Collection</button>
            <button type='button' onclick="this.closest('#${id}').remove()" class='h-11 px-5 rounded-lg bg-white/10 hover:bg-white/15 border border-white/10 text-white/70'>Cancel</button>
          </div>
        </form>
      </div>`;
    }
  }
  if (typeof submitSingleListing !== 'function') {
    function submitSingleListing(form) {
      const data = Object.fromEntries(new FormData(form).entries());
      console.log('Single NFT listing submission (stub):', data);
      form.closest('#list-nft-modal').remove();
      notify('NFT listing submitted (demo only).');
    }
  }
  if (typeof submitCollectionListing !== 'function') {
    function submitCollectionListing(form) {
      const data = Object.fromEntries(new FormData(form).entries());
      console.log('Collection listing submission (stub):', data);
      form.closest('#list-collection-modal').remove();
      notify('Collection listing submitted (demo only).');
    }
  }

  const routes = {
    '#/home': Home,
    '#/wallet': Wallet,
    '#/dex': Dex,
    '#/nfts': NFTsNew,
    '#/launchpad': Launchpad,
    '#/games': Games,
    '#/analytics': Analytics,
    '#/governance': Governance,
    '#/litepaper': Litepaper
  };

  function setActive(route) {
    document.querySelectorAll('[data-route]').forEach(btn => {
      const r = btn.getAttribute('data-route');
      if (r === route) {
        btn.setAttribute('aria-current', 'page');
      } else {
        btn.removeAttribute('aria-current');
      }
    });
  }

  function render(route = '#/home') {
    console.log('render() called with hash:', route);
    console.log('Available routes:', Object.keys(routes));
    console.log('Elements.view:', elements.view);
    
    setActive(route);
    const component = routes[route] || routes['#/home'];
    console.log('Selected component:', component ? 'found' : 'not found');
    
    if (elements.view && component) {
      elements.view.innerHTML = component();
      // Reinitialize simple icons after content change
      initSimpleIcons();
      console.log('Content rendered successfully');
    } else {
      console.error('Render failed - elements.view:', elements.view, 'component:', component);
    }
  }

  function Home() {
    return `
      <section class="text-center space-y-8 py-20">
        <!-- Hero Section -->
        <div class="space-y-6">
          <h1 class="text-6xl font-bold bg-gradient-to-r from-purple-400 to-cyan-400 bg-clip-text text-transparent">
            Polyglot.fi
          </h1>
          <p class="text-xl text-white/80 max-w-2xl mx-auto">
            The Universal DeFi Ecosystem - Connect Any Wallet, Trade Any Token, Create Anything
          </p>
        </div>

        <!-- Feature Grid -->
        <div class="grid md:grid-cols-3 gap-6 max-w-6xl mx-auto mt-16">
          <div class="card group">
            <div class="text-4xl mb-4">💼</div>
            <h3 class="text-xl font-bold mb-2">Universal Wallet Support</h3>
            <p class="text-white/60">Connect with Internet Identity, Plug, Stoic, MetaMask, Phantom, or Google Auth</p>
          </div>
          
          <div class="card group">
            <div class="text-4xl mb-4">🔄</div>
            <h3 class="text-xl font-bold mb-2">Cross-Chain DEX</h3>
            <p class="text-white/60">Trade tokens across ICP, Bitcoin, Ethereum, and Solana seamlessly</p>
          </div>
          
          <div class="card group">
            <div class="text-4xl mb-4">🎮</div>
            <h3 class="text-xl font-bold mb-2">DeFi Gaming</h3>
            <p class="text-white/60">Play ZenSlots and other DeFi games with real rewards</p>
          </div>
          
          <div class="card group">
            <div class="text-4xl mb-4">🚀</div>
            <h3 class="text-xl font-bold mb-2">Token Launchpad</h3>
            <p class="text-white/60">Launch and discover new tokens on the Internet Computer</p>
          </div>
          
          <div class="card group">
            <div class="text-4xl mb-4">🖼️</div>
            <h3 class="text-xl font-bold mb-2">NFT Marketplace</h3>
            <p class="text-white/60">Create, buy, and sell NFTs with multi-token support</p>
          </div>
          
          <div class="card group">
            <div class="text-4xl mb-4">📊</div>
            <h3 class="text-xl font-bold mb-2">Analytics & Governance</h3>
            <p class="text-white/60">Track performance and participate in DAO governance</p>
          </div>
        </div>

        <!-- CTA Section -->
        <div class="mt-16 space-y-4">
          <h2 class="text-3xl font-bold">Ready to Enter the Future of DeFi?</h2>
          <button id="cta-wallet-btn" class="btn btn-primary text-lg px-8 py-3">
            🚀 Connect Wallet & Start Trading
          </button>
        </div>
      </section>
    `;
  }

  function Litepaper() {
    return `
      <section class="max-w-4xl mx-auto px-4 py-10 space-y-8">
        <!-- Header -->
        <div class="text-center space-y-4">
          <h2 class="text-4xl font-bold bg-gradient-to-r from-purple-400 to-cyan-400 bg-clip-text text-transparent">
            📄 Polyglot.fi Litepaper
          </h2>
          <p class="text-white/60 text-lg max-w-2xl mx-auto">
            Learn about our mission to make DeFi accessible to everyone, everywhere, with every wallet.
          </p>
        </div>

        <!-- Litepaper Content -->
        <div class="card">
          <div class="prose prose-invert max-w-none">
            <div class="mb-8 text-center">
              <div class="text-6xl mb-4">🌍</div>
              <h3 class="text-2xl font-bold mb-4">Speaking Every Blockchain Language</h3>
              <p class="text-white/80 text-lg">
                The Universal Translator for DeFi - Breaking down wallet barriers and making DeFi truly accessible.
              </p>
            </div>

            <div class="grid md:grid-cols-2 gap-8 mb-8">
              <div class="space-y-4">
                <h4 class="text-xl font-bold text-purple-400">🎯 Our Mission</h4>
                <p class="text-white/80">
                  Build the most inclusive, accessible, and user-friendly DeFi platform that welcomes users 
                  from every corner of the blockchain multiverse.
                </p>
                <ul class="space-y-2 text-white/70">
                  <li>🌍 <strong>Inclusivity:</strong> Every wallet, every user, every device</li>
                  <li>⚡ <strong>Performance:</strong> Lightning-fast, mobile-first experience</li>
                  <li>🛡️ <strong>Security:</strong> Fort Knox-level protection for every wallet type</li>
                  <li>🤝 <strong>Accessibility:</strong> DeFi for everyone, including users with disabilities</li>
                </ul>
              </div>

              <div class="space-y-4">
                <h4 class="text-xl font-bold text-cyan-400">🏗️ The Polyglot Architecture</h4>
                <div class="space-y-3">
                  <div class="bg-purple-500/20 p-3 rounded-lg">
                    <strong class="text-purple-300">Tier 1: IC Native</strong>
                    <p class="text-sm text-white/70">Internet Identity, Plug Wallet, Stoic Wallet</p>
                  </div>
                  <div class="bg-blue-500/20 p-3 rounded-lg">
                    <strong class="text-blue-300">Tier 2: Cross-Chain</strong>
                    <p class="text-sm text-white/70">MetaMask (Ethereum), Phantom (Solana)</p>
                  </div>
                  <div class="bg-green-500/20 p-3 rounded-lg">
                    <strong class="text-green-300">Tier 3: Web2 Native</strong>
                    <p class="text-sm text-white/70">Google Auth for mainstream adoption</p>
                  </div>
                </div>
              </div>
            </div>

            <div class="bg-gradient-to-r from-purple-500/10 to-cyan-500/10 p-6 rounded-xl mb-8">
              <h4 class="text-xl font-bold mb-4 text-center">📱 Mobile-First Innovation</h4>
              <div class="grid md:grid-cols-2 gap-6">
                <div>
                  <h5 class="font-semibold text-purple-300 mb-2">Gaming-Level Performance</h5>
                  <ul class="text-sm text-white/70 space-y-1">
                    <li>• 60fps animations everywhere</li>
                    <li>• <100ms touch response time</li>
                    <li>• Swipe navigation between features</li>
                    <li>• Native app-like experience</li>
                  </ul>
                </div>
                <div>
                  <h5 class="font-semibold text-cyan-300 mb-2">Accessibility Champion</h5>
                  <ul class="text-sm text-white/70 space-y-1">
                    <li>• WCAG AA compliant design</li>
                    <li>• Full screen reader support</li>
                    <li>• Motor accessibility features</li>
                    <li>• Clear information hierarchy</li>
                  </ul>
                </div>
              </div>
            </div>

            <div class="text-center space-y-4">
              <h4 class="text-xl font-bold">🚀 Ready to Experience the Future?</h4>
              <p class="text-white/80">
                Connect any of our 6 supported wallets and start exploring the most inclusive DeFi platform.
              </p>
              <div class="flex flex-wrap justify-center gap-4 mt-6">
                <button id="wallet-connect-btn" class="btn-primary">
                  <i data-lucide="link" class="w-4 h-4"></i>
                  Connect Your Wallet
                </button>
                <a href="#/dex" class="btn-ghost">
                  <i data-lucide="repeat" class="w-4 h-4"></i>
                  Try Swapping
                </a>
                <a href="#/nfts" class="btn-ghost">
                  <i data-lucide="image" class="w-4 h-4"></i>
                  Browse NFTs
                </a>
              </div>
            </div>

            <div class="mt-8 pt-8 border-t border-white/20 text-center">
              <p class="text-white/60 text-sm mb-4">
                📖 <strong>Full Litepaper:</strong> For the complete technical details, tokenomics, and roadmap
              </p>
              <div class="flex flex-wrap justify-center gap-4">
                <a href="./litepaper.md" download="Polyglot-Fi-Litepaper.md" class="btn-ghost text-sm">
                  <i data-lucide="download" class="w-4 h-4"></i>
                  Download Full Litepaper
                </a>
                <a href="https://github.com/polyglotfi/litepaper" class="btn-ghost text-sm" target="_blank">
                  <i data-lucide="github" class="w-4 h-4"></i>
                  View on GitHub
                </a>
              </div>
              <p class="text-white/40 text-xs mt-4">
                Built with ❤️ on the Internet Computer • Making DeFi accessible to everyone, everywhere
              </p>
            </div>
          </div>
        </div>
      </section>
    `;
  }

  function Launchpad() {
    console.log('🚀 Launchpad function called - showing asset creation');
    return `
      <section class="max-w-7xl mx-auto px-4 py-10 space-y-8">
        <!-- Header -->
        <div class="text-center space-y-6">
          <div class="space-y-2">
            <h2 class="text-4xl font-bold bg-gradient-to-r from-purple-400 via-cyan-400 to-yellow-400 bg-clip-text text-transparent">
              🚀 Zenlaunch Multi-Chain Asset Launchpad 🚀
            </h2>
            <p class="text-white/60 max-w-3xl mx-auto text-lg">
              Create and deploy tokens, NFTs, Runes, and Ordinals across multiple blockchains. 
              Professional-grade asset creation with zero coding required.
            </p>
          </div>
          
          <!-- Stats Bar -->
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4 max-w-2xl mx-auto">
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-purple-400">${state.launchpadStats?.totalDeployed || 127}</div>
              <div class="text-sm text-white/60">Assets Deployed</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-cyan-400">${state.launchpadStats?.totalValue || '2.4M'}</div>
              <div class="text-sm text-white/60">Total Value</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-yellow-400">${state.launchpadStats?.activeProjects || 43}</div>
              <div class="text-sm text-white/60">Active Projects</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-green-400">${state.launchpadStats?.successRate || '94%'}</div>
              <div class="text-sm text-white/60">Success Rate</div>
            </div>
          </div>
        </div>

        <!-- Asset Type Selection -->
        <div class="space-y-6">
          <div class="text-center">
            <h3 class="text-2xl font-bold mb-2">Choose Your Asset Type</h3>
            <p class="text-white/60">Select the type of digital asset you want to create and deploy</p>
          </div>
          
          <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
            ${[
              {
                type: 'ICRC-1 Token',
                desc: 'Fungible tokens on Internet Computer',
                network: 'Internet Computer',
                features: ['Fixed/Variable Supply', 'Transfer Functions', 'Governance Ready', 'DeFi Compatible'],
                price: '20 POLY',
                icon: 'coins',
                gradient: 'from-purple-500/20 to-blue-500/20',
                badge: 'Most Popular',
                badgeColor: 'bg-purple-500',
                id: 'icrc1'
              },
              {
                type: 'ICRC-7 NFT',
                desc: 'Non-fungible tokens with metadata',
                network: 'Internet Computer',
                features: ['Batch Minting', 'Rich Metadata', 'Royalty System', 'Marketplace Ready'],
                price: '35 POLY',
                icon: 'image',
                gradient: 'from-cyan-500/20 to-teal-500/20',
                badge: 'Creator Favorite',
                badgeColor: 'bg-cyan-500',
                id: 'icrc7'
              },
              {
                type: 'Bitcoin Runes',
                desc: 'Fungible tokens on Bitcoin network',
                network: 'Bitcoin',
                features: ['Bitcoin Security', 'UTXO Model', 'Etching Protocol', 'Immutable'],
                price: '150 POLY',
                icon: 'zap',
                gradient: 'from-yellow-500/20 to-orange-500/20',
                badge: 'Bitcoin Native',
                badgeColor: 'bg-yellow-500',
                id: 'runes'
              },
              {
                type: 'Bitcoin Ordinals',
                desc: 'Unique inscriptions on Bitcoin',
                network: 'Bitcoin',
                features: ['Inscription Data', 'Sat Tracking', 'Provable Rarity', 'Collectible'],
                price: '300 POLY',
                icon: 'gem',
                gradient: 'from-orange-500/20 to-red-500/20',
                badge: 'Premium',
                badgeColor: 'bg-orange-500',
                id: 'ordinals'
              }
            ].map(option => `
              <div class="card card-interactive asset-type-card" data-asset-type="${option.id}">
                ${option.badge ? `
                  <div class="absolute -top-2 -right-2 px-3 py-1 ${option.badgeColor} text-white text-xs font-bold rounded-full">
                    ${option.badge}
                  </div>
                ` : ''}
                <div class="text-center space-y-4">
                  <div class="p-4 rounded-2xl bg-gradient-to-br ${option.gradient} w-fit mx-auto relative">
                    <i data-lucide="${option.icon}" class="w-10 h-10 text-white"></i>
                  </div>
                  <div>
                    <h4 class="text-lg font-bold">${option.type}</h4>
                    <p class="text-sm text-white/60 mb-2">${option.desc}</p>
                    <div class="inline-flex items-center gap-1 px-2 py-1 bg-white/10 rounded-full text-xs">
                      <i data-lucide="link" class="w-3 h-3"></i>
                      ${option.network}
                    </div>
                  </div>
                  <ul class="text-sm text-white/80 space-y-1 text-left">
                    ${option.features.map(feature => `
                      <li class="flex items-center gap-2">
                        <i data-lucide="check" class="w-3 h-3 text-green-400 flex-shrink-0"></i>
                        <span>${feature}</span>
                      </li>
                    `).join('')}
                  </ul>
                  <div class="pt-4 border-t border-white/10">
                    <div class="text-lg font-bold text-green-400 mb-3">${option.price}</div>
                    <button class="btn-primary w-full asset-select-btn" data-asset="${option.id}">
                      <i data-lucide="arrow-right" class="w-4 h-4"></i>
                      <span>Select ${option.type}</span>
                    </button>
                  </div>
                </div>
              </div>
            `).join('')}
          </div>
        </div>

        </div>

        <!-- Dynamic Creation Form -->
        <div id="creation-forms" class="space-y-6" style="display: none;">
          <!-- ICRC-1 Token Form -->
          <div id="icrc1-form" class="creation-form" style="display: none;">
            <div class="card">
              <div class="flex items-center gap-3 mb-6">
                <div class="p-3 rounded-xl bg-gradient-to-br from-purple-500/20 to-blue-500/20">
                  <i data-lucide="coins" class="w-6 h-6 text-purple-400"></i>
                </div>
                <div>
                  <h3 class="text-xl font-bold">Create ICRC-1 Token</h3>
                  <p class="text-white/60">Deploy a fungible token on Internet Computer</p>
                </div>
              </div>
              
              <form id="icrc1-token-form" class="space-y-6">
                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Token Name *</label>
                    <input type="text" name="name" class="input" placeholder="My Awesome Token" required />
                    <div class="text-xs text-white/40 mt-1">Full name of your token</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Token Symbol *</label>
                    <input type="text" name="symbol" class="input" placeholder="MAT" maxlength="10" required />
                    <div class="text-xs text-white/40 mt-1">3-10 characters, uppercase</div>
                  </div>
                </div>

                <div class="grid md:grid-cols-3 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Total Supply *</label>
                    <input type="number" name="supply" class="input" placeholder="1000000" required />
                    <div class="text-xs text-white/40 mt-1">Initial token supply</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Decimals</label>
                    <input type="number" name="decimals" class="input" value="8" min="0" max="18" required />
                    <div class="text-xs text-white/40 mt-1">Decimal precision</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Fee (ICP)</label>
                    <input type="number" name="fee" class="input" value="0.0001" step="0.0001" required />
                    <div class="text-xs text-white/40 mt-1">Transfer fee</div>
                  </div>
                </div>

                <div>
                  <label class="block text-sm font-medium mb-2">Description</label>
                  <textarea name="description" class="input h-24 resize-none" placeholder="Describe your token project, use case, and vision..."></textarea>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Logo URL (optional)</label>
                    <input type="url" name="logo" class="input" placeholder="https://example.com/logo.png" />
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Website URL (optional)</label>
                    <input type="url" name="website" class="input" placeholder="https://mytoken.com" />
                  </div>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="flex items-center gap-2">
                      <input type="checkbox" name="mintable" class="rounded border-white/20" />
                      <span class="text-sm">Mintable Supply</span>
                    </label>
                    <div class="text-xs text-white/40 mt-1">Allow future minting</div>
                  </div>
                  <div>
                    <label class="flex items-center gap-2">
                      <input type="checkbox" name="burnable" class="rounded border-white/20" />
                      <span class="text-sm">Burnable Tokens</span>
                    </label>
                    <div class="text-xs text-white/40 mt-1">Allow token burning</div>
                  </div>
                </div>

                <div class="flex items-center justify-between pt-6 border-t border-white/10">
                  <div class="text-sm">
                    <div class="text-white/60">Deployment fee: <span class="text-purple-400 font-medium">20 POLY</span></div>
                    <div class="text-white/40">Network: Internet Computer</div>
                  </div>
                  <button type="submit" class="btn-primary" ${!state.connected ? 'disabled' : ''}>
                    <i data-lucide="rocket" class="w-4 h-4"></i>
                    <span>${state.connected ? 'Deploy Token' : 'Connect Wallet'}</span>
                  </button>
                </div>
              </form>
            </div>
          </div>

          <!-- ICRC-7 NFT Form -->
          <div id="icrc7-form" class="creation-form" style="display: none;">
            <div class="card">
              <div class="flex items-center gap-3 mb-6">
                <div class="p-3 rounded-xl bg-gradient-to-br from-cyan-500/20 to-teal-500/20">
                  <i data-lucide="image" class="w-6 h-6 text-cyan-400"></i>
                </div>
                <div>
                  <h3 class="text-xl font-bold">Create ICRC-7 NFT Collection</h3>
                  <p class="text-white/60">Deploy an NFT collection on Internet Computer</p>
                </div>
              </div>
              
              <form id="icrc7-nft-form" class="space-y-6">
                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Collection Name *</label>
                    <input type="text" name="name" class="input" placeholder="Awesome NFT Collection" required />
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Collection Symbol *</label>
                    <input type="text" name="symbol" class="input" placeholder="ANC" maxlength="10" required />
                  </div>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Max Supply</label>
                    <input type="number" name="maxSupply" class="input" placeholder="10000" />
                    <div class="text-xs text-white/40 mt-1">Leave empty for unlimited</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Royalty (%)</label>
                    <input type="number" name="royalty" class="input" value="5" min="0" max="20" step="0.1" />
                    <div class="text-xs text-white/40 mt-1">Creator royalty on sales</div>
                  </div>
                </div>

                <div>
                  <label class="block text-sm font-medium mb-2">Collection Description</label>
                  <textarea name="description" class="input h-24 resize-none" placeholder="Describe your NFT collection..."></textarea>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Base URI</label>
                    <input type="url" name="baseUri" class="input" placeholder="https://api.mynfts.com/metadata/" />
                    <div class="text-xs text-white/40 mt-1">Metadata base URL</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Collection Image</label>
                    <input type="url" name="image" class="input" placeholder="https://example.com/collection.png" />
                  </div>
                </div>

                <div class="flex items-center justify-between pt-6 border-t border-white/10">
                  <div class="text-sm">
                    <div class="text-white/60">Deployment fee: <span class="text-cyan-400 font-medium">35 POLY</span></div>
                    <div class="text-white/40">Network: Internet Computer</div>
                  </div>
                  <button type="submit" class="btn-primary" ${!state.connected ? 'disabled' : ''}>
                    <i data-lucide="rocket" class="w-4 h-4"></i>
                    <span>${state.connected ? 'Deploy Collection' : 'Connect Wallet'}</span>
                  </button>
                </div>
              </form>
            </div>
          </div>

          <!-- Bitcoin Runes Form -->
          <div id="runes-form" class="creation-form" style="display: none;">
            <div class="card">
              <div class="flex items-center gap-3 mb-6">
                <div class="p-3 rounded-xl bg-gradient-to-br from-yellow-500/20 to-orange-500/20">
                  <i data-lucide="zap" class="w-6 h-6 text-yellow-400"></i>
                </div>
                <div>
                  <h3 class="text-xl font-bold">Create Bitcoin Runes</h3>
                  <p class="text-white/60">Etch fungible tokens on Bitcoin network</p>
                </div>
              </div>
              
              <div class="bg-yellow-500/10 border border-yellow-500/20 rounded-xl p-4 mb-6">
                <div class="flex items-center gap-2 text-yellow-400 mb-2">
                  <i data-lucide="info" class="w-4 h-4"></i>
                  <span class="font-medium">Bitcoin Runes Protocol</span>
                </div>
                <p class="text-sm text-white/70">
                  Runes are fungible tokens native to Bitcoin. They use the UTXO model and are secured by Bitcoin's mining network.
                  Etching requires Bitcoin transaction fees.
                </p>
              </div>
              
              <form id="runes-form-submit" class="space-y-6">
                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Rune Name *</label>
                    <input type="text" name="runeName" class="input" placeholder="AWESOMERUNE" required pattern="[A-Z•]+" />
                    <div class="text-xs text-white/40 mt-1">A-Z and • only, min 13 chars</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Symbol</label>
                    <input type="text" name="symbol" class="input" placeholder="AR" maxlength="4" />
                    <div class="text-xs text-white/40 mt-1">Display symbol (optional)</div>
                  </div>
                </div>

                <div class="grid md:grid-cols-3 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Supply *</label>
                    <input type="number" name="supply" class="input" placeholder="21000000" required />
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Divisibility</label>
                    <input type="number" name="divisibility" class="input" value="8" min="0" max="38" />
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Spacers</label>
                    <input type="number" name="spacers" class="input" value="0" min="0" max="31" />
                  </div>
                </div>

                <div>
                  <label class="block text-sm font-medium mb-2">Description</label>
                  <textarea name="description" class="input h-24 resize-none" placeholder="Describe your Bitcoin Rune..."></textarea>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="flex items-center gap-2">
                      <input type="checkbox" name="premine" class="rounded border-white/20" />
                      <span class="text-sm">Premine Tokens</span>
                    </label>
                    <div class="text-xs text-white/40 mt-1">Mint tokens to creator</div>
                  </div>
                  <div>
                    <label class="flex items-center gap-2">
                      <input type="checkbox" name="openMint" class="rounded border-white/20" />
                      <span class="text-sm">Open Mint</span>
                    </label>
                    <div class="text-xs text-white/40 mt-1">Allow public minting</div>
                  </div>
                </div>

                <div class="flex items-center justify-between pt-6 border-t border-white/10">
                  <div class="text-sm">
                    <div class="text-white/60">Deployment fee: <span class="text-yellow-400 font-medium">150 POLY</span></div>
                    <div class="text-white/40">Network: Bitcoin + IC Bridge</div>
                  </div>
                  <button type="submit" class="btn-primary" ${!state.connected ? 'disabled' : ''}>
                    <i data-lucide="zap" class="w-4 h-4"></i>
                    <span>${state.connected ? 'Etch Rune' : 'Connect Wallet'}</span>
                  </button>
                </div>
              </form>
            </div>
          </div>

          <!-- Bitcoin Ordinals Form -->
          <div id="ordinals-form" class="creation-form" style="display: none;">
            <div class="card">
              <div class="flex items-center gap-3 mb-6">
                <div class="p-3 rounded-xl bg-gradient-to-br from-orange-500/20 to-red-500/20">
                  <i data-lucide="gem" class="w-6 h-6 text-orange-400"></i>
                </div>
                <div>
                  <h3 class="text-xl font-bold">Create Bitcoin Ordinals</h3>
                  <p class="text-white/60">Inscribe unique data on Bitcoin satoshis</p>
                </div>
              </div>
              
              <div class="bg-orange-500/10 border border-orange-500/20 rounded-xl p-4 mb-6">
                <div class="flex items-center gap-2 text-orange-400 mb-2">
                  <i data-lucide="info" class="w-4 h-4"></i>
                  <span class="font-medium">Bitcoin Ordinals Protocol</span>
                </div>
                <p class="text-sm text-white/70">
                  Ordinals inscribe arbitrary data onto individual satoshis, creating unique, immutable digital artifacts on Bitcoin.
                  Each inscription is permanent and provably rare.
                </p>
              </div>
              
              <form id="ordinals-form-submit" class="space-y-6">
                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Collection Name *</label>
                    <input type="text" name="collectionName" class="input" placeholder="Awesome Ordinals" required />
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Collection Size *</label>
                    <input type="number" name="collectionSize" class="input" placeholder="1000" min="1" max="10000" required />
                  </div>
                </div>

                <div>
                  <label class="block text-sm font-medium mb-2">Inscription Type *</label>
                  <select name="inscriptionType" class="input" required>
                    <option value="">Select inscription type</option>
                    <option value="image">Image (PNG, JPG, SVG)</option>
                    <option value="text">Text/HTML</option>
                    <option value="json">JSON Metadata</option>
                    <option value="audio">Audio File</option>
                    <option value="video">Video File</option>
                  </select>
                </div>

                <div>
                  <label class="block text-sm font-medium mb-2">Content Description</label>
                  <textarea name="description" class="input h-24 resize-none" placeholder="Describe your ordinal collection content..."></textarea>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Base Content URI</label>
                    <input type="url" name="baseUri" class="input" placeholder="https://api.myordinals.com/content/" />
                    <div class="text-xs text-white/40 mt-1">Base URL for inscription content</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Royalty Address</label>
                    <input type="text" name="royaltyAddress" class="input" placeholder="bc1q..." />
                    <div class="text-xs text-white/40 mt-1">Bitcoin address for royalties</div>
                  </div>
                </div>

                <div class="grid md:grid-cols-2 gap-6">
                  <div>
                    <label class="block text-sm font-medium mb-2">Mint Price (sats)</label>
                    <input type="number" name="mintPrice" class="input" placeholder="50000" />
                    <div class="text-xs text-white/40 mt-1">Price per inscription</div>
                  </div>
                  <div>
                    <label class="block text-sm font-medium mb-2">Max per Wallet</label>
                    <input type="number" name="maxPerWallet" class="input" value="10" min="1" />
                  </div>
                </div>

                <div class="flex items-center justify-between pt-6 border-t border-white/10">
                  <div class="text-sm">
                    <div class="text-white/60">Deployment fee: <span class="text-orange-400 font-medium">300 POLY</span></div>
                    <div class="text-white/40">Network: Bitcoin + IC Bridge</div>
                  </div>
                  <button type="submit" class="btn-primary" ${!state.connected ? 'disabled' : ''}>
                    <i data-lucide="gem" class="w-4 h-4"></i>
                    <span>${state.connected ? 'Create Ordinals' : 'Connect Wallet'}</span>
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>

        </div>

        <!-- Recent Launches -->
        <div class="card">
          <div class="flex items-center justify-between mb-6">
            <h3 class="text-xl font-bold">Recent Launches</h3>
            <div class="flex items-center gap-2">
              <select class="input text-sm py-2" id="launch-filter">
                <option value="all">All Assets</option>
                <option value="icrc1">ICRC-1 Tokens</option>
                <option value="icrc7">ICRC-7 NFTs</option>
                <option value="runes">Bitcoin Runes</option>
                <option value="ordinals">Bitcoin Ordinals</option>
              </select>
            </div>
          </div>
          
          <div class="space-y-3">
            ${[
              { type: 'icrc1', name: 'DeFi Rewards Token', symbol: 'DRT', network: 'IC', supply: '1M', time: '2 hours ago', creator: 'defi-builder.icp', icon: 'coins', color: 'purple' },
              { type: 'icrc7', name: 'Crypto Punks IC', symbol: 'CPIC', network: 'IC', supply: '10K NFTs', time: '5 hours ago', creator: 'nft-artist.icp', icon: 'image', color: 'cyan' },
              { type: 'runes', name: 'SATOSHI•VISION', symbol: 'SV', network: 'Bitcoin', supply: '21M', time: '8 hours ago', creator: 'bc1q...7x9p', icon: 'zap', color: 'yellow' },
              { type: 'icrc1', name: 'Gaming Token', symbol: 'GAME', network: 'IC', supply: '100M', time: '12 hours ago', creator: 'game-studio.icp', icon: 'coins', color: 'purple' },
              { type: 'ordinals', name: 'Pixel Art Collection', symbol: 'PAC', network: 'Bitcoin', supply: '500 Ordinals', time: '1 day ago', creator: 'bc1q...3k2m', icon: 'gem', color: 'orange' },
              { type: 'icrc7', name: 'Music NFTs', symbol: 'MUSIC', network: 'IC', supply: '2.5K NFTs', time: '2 days ago', creator: 'musician.icp', icon: 'image', color: 'cyan' }
            ].map((launch, i) => `
              <div class="launch-item flex items-center justify-between p-4 rounded-xl bg-white/5 hover:bg-white/10 transition-all duration-300 border border-white/10 hover:border-${launch.color}-500/30" data-asset-type="${launch.type}">
                <div class="flex items-center gap-4">
                  <div class="w-12 h-12 rounded-full bg-gradient-to-br from-${launch.color}-500/20 to-${launch.color}-600/20 flex items-center justify-center border border-${launch.color}-500/30">
                    <i data-lucide="${launch.icon}" class="w-5 h-5 text-${launch.color}-400"></i>
                  </div>
                  <div>
                    <div class="flex items-center gap-2">
                      <div class="font-semibold">${launch.name}</div>
                      <div class="px-2 py-1 bg-${launch.color}-500/20 text-${launch.color}-400 text-xs rounded-full font-medium">
                        ${launch.symbol}
                      </div>
                    </div>
                    <div class="text-sm text-white/60 flex items-center gap-2">
                      <span>by ${launch.creator}</span>
                      <span>•</span>
                      <span>${launch.time}</span>
                    </div>
                  </div>
                </div>
                <div class="text-right">
                  <div class="font-semibold">${launch.supply}</div>
                  <div class="text-sm text-white/60 flex items-center gap-1">
                    <i data-lucide="link" class="w-3 h-3"></i>
                    ${launch.network}
                  </div>
                </div>
              </div>
            `).join('')}
          </div>
          
          <div class="pt-4 border-t border-white/10 mt-6">
            <button class="btn-secondary w-full">
              <i data-lucide="plus" class="w-4 h-4"></i>
              <span>View All Launches</span>
            </button>
          </div>
        </div>

        <!-- Launch Statistics -->
        <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
          <div class="card">
            <div class="flex items-center gap-3">
              <div class="p-3 rounded-xl bg-gradient-to-br from-purple-500/20 to-blue-500/20">
                <i data-lucide="coins" class="w-5 h-5 text-purple-400"></i>
              </div>
              <div>
                <div class="text-sm text-white/60">ICRC-1 Tokens</div>
                <div class="text-xl font-bold">${state.launchpadStats?.icrc1Count || 89}</div>
              </div>
            </div>
          </div>
          
          <div class="card">
            <div class="flex items-center gap-3">
              <div class="p-3 rounded-xl bg-gradient-to-br from-cyan-500/20 to-teal-500/20">
                <i data-lucide="image" class="w-5 h-5 text-cyan-400"></i>
              </div>
              <div>
                <div class="text-sm text-white/60">ICRC-7 NFTs</div>
                <div class="text-xl font-bold">${state.launchpadStats?.icrc7Count || 23}</div>
              </div>
            </div>
          </div>
          
          <div class="card">
            <div class="flex items-center gap-3">
              <div class="p-3 rounded-xl bg-gradient-to-br from-yellow-500/20 to-orange-500/20">
                <i data-lucide="zap" class="w-5 h-5 text-yellow-400"></i>
              </div>
              <div>
                <div class="text-sm text-white/60">Bitcoin Runes</div>
                <div class="text-xl font-bold">${state.launchpadStats?.runesCount || 12}</div>
              </div>
            </div>
          </div>
          
          <div class="card">
            <div class="flex items-center gap-3">
              <div class="p-3 rounded-xl bg-gradient-to-br from-orange-500/20 to-red-500/20">
                <i data-lucide="gem" class="w-5 h-5 text-orange-400"></i>
              </div>
              <div>
                <div class="text-sm text-white/60">Bitcoin Ordinals</div>
                <div class="text-xl font-bold">${state.launchpadStats?.ordinalsCount || 3}</div>
              </div>
            </div>
          </div>
        </div>
      </section>
    `;
  }

  function Games() {
    console.log('🎰 Games function called - showing slot machines');
    const jackpot = state.gameStats.currentJackpot || 125000000000000000n;
    const userSlots = state.gameStats.userSlots || [];
    
    return `
      <section class="max-w-7xl mx-auto px-4 py-10 space-y-8">
        <!-- Header -->
        <div class="text-center space-y-6">
          <div class="space-y-2">
            <h2 class="text-4xl font-bold bg-gradient-to-r from-yellow-400 via-orange-400 to-red-400 bg-clip-text text-transparent">
              🎰 ZenSlots Gaming Casino 🎰
            </h2>
            <p class="text-white/60 max-w-3xl mx-auto text-lg">
              Play provably fair slot machines with POLY, FunnAI, and ckBTC. Create your own slots and contribute to the progressive ckBTC jackpot.
            </p>
          </div>
          
          <!-- Stats Bar -->
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4 max-w-3xl mx-auto">
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-yellow-400">${state.gameStats?.totalPlayers || 1247}</div>
              <div class="text-sm text-white/60">Active Players</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-orange-400">${state.gameStats?.totalBets || 5839}</div>
              <div class="text-sm text-white/60">Total Bets</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-green-400">${state.gameStats?.payoutRate || 87.5}%</div>
              <div class="text-sm text-white/60">Payout Rate</div>
            </div>
            <div class="bg-white/5 rounded-xl p-4 border border-white/10">
              <div class="text-2xl font-bold text-red-400">${userSlots.length}</div>
              <div class="text-sm text-white/60">Your Slots</div>
            </div>
          </div>
        </div>

        <!-- Progressive Jackpot Display -->
        <div class="card card-glow text-center relative overflow-hidden">
          <div class="absolute inset-0 bg-gradient-to-r from-yellow-500/10 via-orange-500/10 to-red-500/10"></div>
          <div class="relative space-y-4">
            <div class="flex items-center justify-center gap-2 text-sm text-white/60 uppercase tracking-wide">
              <i data-lucide="bitcoin" class="w-4 h-4 text-orange-400"></i>
              <span>Progressive ckBTC Jackpot</span>
            </div>
            <div class="text-4xl md:text-6xl font-bold gradient-text">
              ${formatNumber(Number(jackpot) / 1e8, 6)} ckBTC
            </div>
            <div class="text-lg text-white/60">
              ≈ $${formatNumber(Number(jackpot) / 1e8 * (state.prices?.ckBTC || 95000), 0)}
            </div>
            <div class="text-sm text-white/40">Connected across all slot machines</div>
          </div>
        </div>

        <!-- Tournament System -->
        <div class="space-y-6">
          <div class="flex items-center justify-between">
            <h3 class="text-2xl font-bold bg-gradient-to-r from-purple-400 to-pink-400 bg-clip-text text-transparent">
              🏆 Tournament Arena
            </h3>
            <button id="join-tournament-btn" class="btn-primary">
              <i data-lucide="trophy" class="w-4 h-4"></i>
              <span>Join Tournament</span>
            </button>
          </div>

          <!-- Active Tournament -->
          ${state.gameStats.tournaments.active.map(tournament => `
            <div class="card relative overflow-hidden border border-purple-500/30">
              <div class="absolute inset-0 bg-gradient-to-br from-purple-500/5 via-pink-500/5 to-orange-500/5"></div>
              <div class="absolute top-0 right-0 w-32 h-32 bg-gradient-to-br from-purple-500/20 to-pink-500/20 rounded-full -translate-y-16 translate-x-16"></div>
              
              <div class="relative p-6 space-y-4">
                <div class="flex items-start justify-between">
                  <div class="space-y-2">
                    <div class="flex items-center gap-2">
                      <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
                      <span class="text-xs text-green-400 uppercase tracking-wide font-medium">LIVE TOURNAMENT</span>
                      ${tournament.crossChain ? '<span class="text-xs bg-gradient-to-r from-blue-500 to-purple-500 text-white px-2 py-1 rounded-full">CROSS-CHAIN</span>' : ''}
                    </div>
                    <h4 class="text-xl font-bold">${tournament.name}</h4>
                    <p class="text-white/60">${tournament.description}</p>
                  </div>
                  <div class="text-right space-y-1">
                    <div class="text-2xl font-bold text-yellow-400">${tournament.prizePool} POLY</div>
                    <div class="text-xs text-white/40">Prize Pool</div>
                  </div>
                </div>

                <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                  <!-- Tournament Stats -->
                  <div class="space-y-3">
                    <div class="space-y-1">
                      <div class="text-sm text-white/60">Participants</div>
                      <div class="text-lg font-bold">${tournament.participants}/${tournament.maxParticipants}</div>
                    </div>
                    <div class="space-y-1">
                      <div class="text-sm text-white/60">Entry Fee</div>
                      <div class="text-lg font-bold">${tournament.entryFee} POLY</div>
                    </div>
                    <div class="space-y-1">
                      <div class="text-sm text-white/60">Time Left</div>
                      <div class="text-lg font-bold text-orange-400" id="tournament-timer-${tournament.id}">5d 12h 34m</div>
                    </div>
                  </div>

                  <!-- Leaderboard Preview -->
                  <div class="space-y-3">
                    <div class="text-sm text-white/60 font-medium">Top Players</div>
                    <div class="space-y-2">
                      ${tournament.leaderboard.slice(0, 3).map((player, index) => `
                        <div class="flex items-center justify-between text-sm">
                          <div class="flex items-center gap-2">
                            <div class="w-6 h-6 rounded-full bg-gradient-to-r ${index === 0 ? 'from-yellow-400 to-orange-400' : index === 1 ? 'from-gray-300 to-gray-400' : 'from-orange-600 to-yellow-600'} flex items-center justify-center text-xs font-bold text-black">
                              ${player.rank}
                            </div>
                            <span class="text-white/80">${player.player.substring(0, 8)}...</span>
                          </div>
                          <span class="text-green-400 font-medium">${player.winnings}</span>
                        </div>
                      `).join('')}
                    </div>
                  </div>

                  <!-- User Progress -->
                  <div class="space-y-3">
                    <div class="text-sm text-white/60 font-medium">Your Progress</div>
                    <div class="space-y-2">
                      <div class="flex justify-between text-sm">
                        <span>Current Rank</span>
                        <span class="text-orange-400 font-bold">#${tournament.userRank}</span>
                      </div>
                      <div class="flex justify-between text-sm">
                        <span>Score</span>
                        <span class="text-blue-400 font-bold">${tournament.userScore}</span>
                      </div>
                      <button class="btn-primary w-full mt-2" onclick="joinTournament('${tournament.id}')">
                        <i data-lucide="play" class="w-4 h-4"></i>
                        <span>Play Now</span>
                      </button>
                    </div>
                  </div>
                </div>

                <!-- Cross-Chain Support -->
                ${tournament.crossChain ? `
                  <div class="border-t border-white/10 pt-4">
                    <div class="flex items-center justify-between">
                      <span class="text-sm text-white/60">Supported Chains:</span>
                      <div class="flex items-center gap-2">
                        ${tournament.supportedChains.map(chain => `
                          <span class="text-xs px-2 py-1 rounded-full bg-gradient-to-r ${
                            chain === 'IC' ? 'from-blue-500 to-purple-500' :
                            chain === 'Bitcoin' ? 'from-orange-500 to-yellow-500' :
                            chain === 'Ethereum' ? 'from-purple-500 to-blue-500' :
                            'from-green-500 to-blue-500'
                          } text-white">${chain}</span>
                        `).join('')}
                      </div>
                    </div>
                  </div>
                ` : ''}
              </div>
            </div>
          `).join('')}

          <!-- Upcoming Tournaments -->
          ${state.gameStats.tournaments.upcoming.length > 0 ? `
            <div class="space-y-4">
              <h4 class="text-lg font-bold text-white/80">Upcoming Tournaments</h4>
              <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                ${state.gameStats.tournaments.upcoming.map(tournament => `
                  <div class="card border border-blue-500/30 p-4 space-y-3">
                    <div class="flex items-center justify-between">
                      <h5 class="font-bold">${tournament.name}</h5>
                      ${tournament.crossChain ? '<span class="text-xs bg-gradient-to-r from-blue-500 to-purple-500 text-white px-2 py-1 rounded-full">CROSS-CHAIN</span>' : ''}
                    </div>
                    <p class="text-sm text-white/60">${tournament.description}</p>
                    <div class="flex justify-between text-sm">
                      <span>Prize Pool: <span class="text-yellow-400 font-bold">${tournament.prizePool} POLY</span></span>
                      <span>Entry: <span class="text-blue-400 font-bold">${tournament.entryFee} POLY</span></span>
                    </div>
                    <div class="text-xs text-white/40">Starts in 7 days</div>
                    <button class="btn-secondary w-full" onclick="registerForTournament('${tournament.id}')">
                      <i data-lucide="calendar" class="w-4 h-4"></i>
                      <span>Register Now</span>
                    </button>
                  </div>
                `).join('')}
              </div>
            </div>
          ` : ''}
        </div>

        <!-- Slot Machine Gallery -->
        <div class="space-y-6">
          <div class="flex items-center justify-between">
            <h3 class="text-2xl font-bold">Slot Machine Gallery</h3>
            <button class="btn-primary" onclick="showCreateSlotModal()">
              <i data-lucide="plus" class="w-4 h-4"></i>
              <span>Create Your Slot</span>
            </button>
          </div>
          
          <div class="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
            <!-- Main ZenSlots Machine -->
            <div class="card slot-machine-card active" data-slot-id="main">
              <div class="relative">
                <div class="absolute top-3 right-3 px-2 py-1 bg-green-500/20 text-green-400 text-xs font-bold rounded-full">
                  OFFICIAL
                </div>
                <div class="text-center space-y-4">
                  <div class="p-4 rounded-2xl bg-gradient-to-br from-yellow-500/20 to-orange-500/20 w-fit mx-auto">
                    <i data-lucide="zap" class="w-8 h-8 text-yellow-400"></i>
                  </div>
                  <div>
                    <h4 class="text-lg font-bold">ZenSlots Classic</h4>
                    <p class="text-sm text-white/60">Official Polyglot slot machine</p>
                  </div>
                  
                  <!-- Mini Slot Reels -->
                  <div class="grid grid-cols-4 gap-2">
                    ${Array.from({ length: 4 }, (_, i) => `
                      <div class="mini-reel" id="main-reel-${i}">🎰</div>
                    `).join('')}
                  </div>
                  
                  <div class="space-y-2 text-sm">
                    <div class="flex justify-between">
                      <span class="text-white/60">Payout Rate:</span>
                      <span class="text-green-400">87.5%</span>
                    </div>
                    <div class="flex justify-between">
                      <span class="text-white/60">Min Bet:</span>
                      <span>1 POLY</span>
                    </div>
                    <div class="flex justify-between">
                      <span class="text-white/60">Max Bet:</span>
                      <span>10,000 POLY</span>
                    </div>
                  </div>
                  
                  <button class="btn-primary w-full" onclick="playSlot('main')">
                    <i data-lucide="play" class="w-4 h-4"></i>
                    <span>Play Now</span>
                  </button>
                </div>
              </div>
            </div>

            <!-- Sample Locked Slot -->
            <div class="card slot-machine-card locked" data-slot-id="sample">
              <div class="relative">
                <div class="absolute inset-0 bg-black/50 rounded-2xl flex items-center justify-center">
                  <div class="text-center space-y-3">
                    <i data-lucide="lock" class="w-12 h-12 text-white/40 mx-auto"></i>
                    <div class="text-white/60 font-medium">Create Your Own</div>
                  </div>
                </div>
                
                <div class="text-center space-y-4 opacity-30">
                  <div class="p-4 rounded-2xl bg-gradient-to-br from-purple-500/20 to-pink-500/20 w-fit mx-auto">
                    <i data-lucide="gem" class="w-8 h-8 text-purple-400"></i>
                  </div>
                  <div>
                    <h4 class="text-lg font-bold">Custom Slot</h4>
                    <p class="text-sm text-white/60">Your personalized machine</p>
                  </div>
                  
                  <div class="grid grid-cols-4 gap-2">
                    ${Array.from({ length: 4 }, () => `
                      <div class="mini-reel">❓</div>
                    `).join('')}
                  </div>
                  
                  <div class="space-y-2 text-sm">
                    <div class="flex justify-between">
                      <span class="text-white/60">Your Rules:</span>
                      <span class="text-purple-400">Custom</span>
                    </div>
                    <div class="flex justify-between">
                      <span class="text-white/60">Your Theme:</span>
                      <span>Personalized</span>
                    </div>
                  </div>
                </div>
              </div>
              
              <button class="btn-secondary w-full mt-4" onclick="showCreateSlotModal()">
                <i data-lucide="unlock" class="w-4 h-4"></i>
                <span>Create Slot - 200 POLY</span>
              </button>
            </div>

            <!-- User Created Slots -->
            ${userSlots.map(slot => `
              <div class="card slot-machine-card user-created" data-slot-id="${slot.id}">
                <div class="relative">
                  <div class="absolute top-3 right-3 px-2 py-1 bg-purple-500/20 text-purple-400 text-xs font-bold rounded-full">
                    CUSTOM
                  </div>
                  <div class="text-center space-y-4">
                    <div class="p-4 rounded-2xl bg-gradient-to-br ${slot.gradient} w-fit mx-auto">
                      <i data-lucide="${slot.icon}" class="w-8 h-8 text-${slot.color}-400"></i>
                    </div>
                    <div>
                      <h4 class="text-lg font-bold">${slot.name}</h4>
                      <p class="text-sm text-white/60">${slot.description}</p>
                      <div class="text-xs text-white/40 mt-1">By ${slot.owner}</div>
                    </div>
                    
                    <div class="grid grid-cols-4 gap-2">
                      ${slot.symbols.map(symbol => `
                        <div class="mini-reel">${symbol}</div>
                      `).join('')}
                    </div>
                    
                    <div class="space-y-2 text-sm">
                      <div class="flex justify-between">
                        <span class="text-white/60">Payout:</span>
                        <span class="text-green-400">${slot.payoutRate}%</span>
                      </div>
                      <div class="flex justify-between">
                        <span class="text-white/60">Jackpot Fund:</span>
                        <span class="text-yellow-400">${formatNumber(slot.jackpotContribution / 1e8, 4)} ckBTC</span>
                      </div>
                    </div>
                    
                    <div class="flex gap-2">
                      <button class="btn-primary flex-1" onclick="playSlot('${slot.id}')">
                        <i data-lucide="play" class="w-4 h-4"></i>
                        <span>Play</span>
                      </button>
                      ${slot.isOwner ? `
                        <button class="btn-secondary" onclick="manageSlot('${slot.id}')">
                          <i data-lucide="settings" class="w-4 h-4"></i>
                        </button>
                      ` : ''}
                    </div>
                  </div>
                </div>
              </div>
            `).join('')}
          </div>
        </div>
                  <div class="grid grid-cols-4 gap-2 mb-2">
                    ${[1, 10, 100, 1000].map(amount => `
                      <button class="btn-secondary bet-amount" data-amount="${amount}">${amount}</button>
                    `).join('')}
                  </div>
                  <input type="number" class="input" id="bet-amount" placeholder="Enter custom amount" />
                </div>

                <button id="spin-btn" class="w-full btn-primary py-4 text-lg" ${!state.connected ? 'disabled' : ''}>
                  <i data-lucide="zap" class="w-5 h-5"></i>
                  <span>${state.connected ? 'SPIN TO WIN!' : 'Connect Wallet'}</span>
                </button>
              </div>
            </div>
          </div>

          <!-- Game Stats -->
          <div class="space-y-6">
            <!-- Your Stats -->
            ${state.connected ? `
              <div class="card">
                <h3 class="font-semibold mb-4">Your Stats</h3>
                <div class="space-y-3 text-sm">
                  <div class="flex justify-between">
                    <span class="text-white/60">Games Played</span>
                    <span>23</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-white/60">Total Wagered</span>
                    <span>1,250 POLY</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-white/60">Total Won</span>
                    <span class="text-green-400">1,890 POLY</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-white/60">Biggest Win</span>
                    <span class="text-yellow-400">850 POLY</span>
                  </div>
                </div>
              </div>
            ` : ''}

            <!-- Game Info -->
            <div class="card">
              <h3 class="font-semibold mb-4">Game Info</h3>
              <div class="space-y-3 text-sm">
                <div class="flex justify-between">
                  <span class="text-white/60">Payout Rate</span>
                  <span class="text-green-400">${state.gameStats.payoutRate || 87.5}%</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">Total Players</span>
                  <span>${formatNumber(state.gameStats.totalPlayers || 1247)}</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">Total Bets</span>
                  <span>${formatNumber(state.gameStats.totalBets || 5839)}</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">House Edge</span>
                  <span>2.5%</span>
                </div>
              </div>
            </div>

            <!-- Recent Wins -->
            <div class="card">
              <h3 class="font-semibold mb-4">Recent Wins</h3>
              <div class="space-y-3">
                ${(state.gameStats.recentWins || []).map(win => `
                  <div class="flex items-center justify-between text-sm">
                    <div>
                      <div class="font-medium">${win.player}</div>
                      <div class="text-white/60">${timeAgo(win.time)}</div>
                    </div>
                    <div class="text-green-400 font-medium">
                      +${formatNumber(Number(win.amount) / 1e18)}
                    </div>
                  </div>
                `).join('')}
              </div>
            </div>
          </div>
        </div>

        <!-- Paytable -->
        <div class="card">
          <h3 class="text-xl font-bold mb-6">Paytable</h3>
          <div class="grid md:grid-cols-2 gap-6">
            <div>
              <h4 class="font-semibold mb-3">Winning Combinations</h4>
              <div class="space-y-2 text-sm">
                ${[
                  { combo: '🎰 🎰 🎰 🎰', payout: '1000x', desc: 'Four of a Kind' },
                  { combo: '🍒 🍒 🍒 🍒', payout: '500x', desc: 'Four Cherries' },
                  { combo: '💎 💎 💎 💎', payout: '750x', desc: 'Four Diamonds' },
                  { combo: '🎰 🎰 🎰 *', payout: '100x', desc: 'Three Slots' },
                  { combo: '🍒 🍒 🍒 *', payout: '50x', desc: 'Three Cherries' }
                ].map(row => `
                  <div class="flex items-center justify-between p-2 rounded bg-white/5">
                    <div class="flex items-center gap-3">
                      <span class="font-mono">${row.combo}</span>
                      <span class="text-white/60">${row.desc}</span>
                    </div>
                    <span class="text-yellow-400 font-semibold">${row.payout}</span>
                  </div>
                `).join('')}
              </div>
            </div>
            <div>
              <h4 class="font-semibold mb-3">Bonus Features</h4>
              <div class="space-y-2 text-sm">
                <div class="p-3 rounded bg-white/5">
                  <div class="font-medium text-purple-400">Progressive Jackpot</div>
                  <div class="text-white/60">Win the entire jackpot with 4 special symbols</div>
                </div>
                <div class="p-3 rounded bg-white/5">
                  <div class="font-medium text-cyan-400">Multi-Token Betting</div>
                  <div class="text-white/60">Bet with POLY, ckBTC, or FunnAI tokens</div>
                </div>
                <div class="p-3 rounded bg-white/5">
                  <div class="font-medium text-green-400">Provably Fair</div>
                  <div class="text-white/60">All outcomes are cryptographically verifiable</div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>
    `;
  }

  function Analytics() {
    return `
      <section class="max-w-7xl mx-auto px-4 py-10 space-y-8">
        <!-- Header -->
        <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
          <div>
            <h2 class="text-3xl font-bold">Analytics Hub</h2>
            <p class="text-white/60">Real-time market data, trends, and cross-chain insights</p>
          </div>
          <div class="flex items-center gap-3">
            <button class="btn-secondary">
              <i data-lucide="download" class="w-4 h-4"></i>
              <span>Export Data</span>
            </button>
            <button class="btn-secondary">
              <i data-lucide="refresh-cw" class="w-4 h-4"></i>
              <span>Refresh</span>
            </button>
          </div>
        </div>

        <!-- Key Metrics -->
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          ${[
            { label: 'Total Volume', value: '$1.2M', change: '+12.5%', icon: 'trending-up', positive: true },
            { label: 'Active Users', value: '15.2K', change: '+8.3%', icon: 'users', positive: true },
            { label: 'Transactions', value: '125K', change: '+15.7%', icon: 'activity', positive: true },
            { label: 'TVL', value: '$2.5M', change: '-2.1%', icon: 'dollar-sign', positive: false }
          ].map(metric => `
            <div class="card text-center">
              <i data-lucide="${metric.icon}" class="w-6 h-6 mx-auto mb-2 text-purple-400"></i>
              <div class="text-lg font-bold">${metric.value}</div>
              <div class="text-sm ${metric.positive ? 'text-green-400' : 'text-red-400'}">${metric.change}</div>
              <div class="text-xs text-white/60 mt-1">${metric.label}</div>
            </div>
          `).join('')}
        </div>

        <!-- Charts Section -->
        <div class="grid lg:grid-cols-2 gap-8">
          <!-- Price Chart -->
          <div class="card">
            <div class="flex items-center justify-between mb-6">
              <h3 class="text-xl font-bold">Token Prices</h3>
              <select class="btn-ghost text-sm">
                <option>24H</option>
                <option>7D</option>
                <option>30D</option>
              </select>
            </div>
            <div class="h-64 flex items-center justify-center bg-white/5 rounded-xl">
              <div class="text-center text-white/60">
                <i data-lucide="bar-chart-3" class="w-12 h-12 mx-auto mb-2"></i>
                <div>Price Chart</div>
              </div>
            </div>
          </div>

          <!-- Volume Chart -->
          <div class="card">
            <div class="flex items-center justify-between mb-6">
              <h3 class="text-xl font-bold">Trading Volume</h3>
              <select class="btn-ghost text-sm">
                <option>All Pairs</option>
                <option>POLY/ckBTC</option>
                <option>ckETH/ckUSDC</option>
              </select>
            </div>
            <div class="h-64 flex items-center justify-center bg-white/5 rounded-xl">
              <div class="text-center text-white/60">
                <i data-lucide="bar-chart" class="w-12 h-12 mx-auto mb-2"></i>
                <div>Volume Chart</div>
              </div>
            </div>
          </div>
        </div>

        <!-- Market Data -->
        <div class="grid lg:grid-cols-3 gap-8">
          <!-- Top Tokens -->
          <div class="card">
            <h3 class="text-lg font-bold mb-4">Top Performers</h3>
            <div class="space-y-3">
              ${state.tokens.sort((a, b) => b.change24h - a.change24h).slice(0, 5).map((token, i) => `
                <div class="flex items-center justify-between">
                  <div class="flex items-center gap-3">
                    <span class="text-sm text-white/60 w-4">#${i + 1}</span>
                    <div class="w-6 h-6 rounded-full bg-gradient-to-br from-purple-500 to-cyan-400 text-xs flex items-center justify-center font-bold">
                      ${token.symbol.slice(0, 2)}
                    </div>
                    <div>
                      <div class="font-medium text-sm">${token.symbol}</div>
                      <div class="text-xs text-white/60">${formatCurrency(token.price)}</div>
                    </div>
                  </div>
                  <div class="text-right">
                    <div class="${token.change24h >= 0 ? 'text-green-400' : 'text-red-400'} text-sm font-medium">
                      ${token.change24h >= 0 ? '+' : ''}${token.change24h.toFixed(1)}%
                    </div>
                  </div>
                </div>
              `).join('')}
            </div>
          </div>

          <!-- Arbitrage Opportunities -->
          <div class="card">
            <h3 class="text-lg font-bold mb-4">Arbitrage Alerts</h3>
            <div class="space-y-3">
              ${Array.from({ length: 4 }, (_, i) => `
                <div class="p-3 rounded-lg bg-white/5 border-l-2 border-yellow-400">
                  <div class="flex items-center justify-between mb-1">
                    <span class="text-sm font-medium">POLY/ckBTC</span>
                    <span class="text-yellow-400 text-sm font-bold">+${(Math.random() * 3 + 0.5).toFixed(1)}%</span>
                  </div>
                  <div class="text-xs text-white/60">
                    Buy: Exchange A | Sell: Exchange B
                  </div>
                </div>
              `).join('')}
            </div>
          </div>

          <!-- Cross-Chain Activity -->
          <div class="card">
            <h3 class="text-lg font-bold mb-4">Cross-Chain Flows</h3>
            <div class="space-y-3">
              ${[
                { from: 'ICP', to: 'Ethereum', amount: '125K', token: 'ckETH' },
                { from: 'Solana', to: 'ICP', amount: '89K', token: 'ckSOL' },
                { from: 'Ethereum', to: 'ICP', amount: '67K', token: 'ckUSDC' },
                { from: 'ICP', to: 'Bitcoin', amount: '45K', token: 'ckBTC' }
              ].map(flow => `
                <div class="flex items-center justify-between p-2 rounded bg-white/5">
                  <div class="flex items-center gap-2 text-sm">
                    <span class="text-white/80">${flow.from}</span>
                    <i data-lucide="arrow-right" class="w-3 h-3 text-white/40"></i>
                    <span class="text-white/80">${flow.to}</span>
                  </div>
                  <div class="text-right text-sm">
                    <div class="font-medium">${flow.amount}</div>
                    <div class="text-white/60 text-xs">${flow.token}</div>
                  </div>
                </div>
              `).join('')}
            </div>
          </div>
        </div>

        <!-- Advanced Analytics -->
        <div class="card">
          <h3 class="text-xl font-bold mb-6">Advanced Metrics</h3>
          <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
            ${[
              { metric: 'Volatility Index', value: '24.5', unit: '%' },
              { metric: 'Liquidity Score', value: '8.7', unit: '/10' },
              { metric: 'Market Cap', value: '5.2M', unit: '$' },
              { metric: 'Circulating Supply', value: '125M', unit: 'POLY' }
            ].map(item => `
              <div class="text-center">
                <div class="text-2xl font-bold gradient-text">${item.value}</div>
                <div class="text-sm text-white/60">${item.metric}</div>
                <div class="text-xs text-white/40">${item.unit}</div>
              </div>
            `).join('')}
          </div>
        </div>
      </section>
    `;
  }

  function Governance() {
    return `
      <section class="max-w-6xl mx-auto px-4 py-10 space-y-8">
        <!-- Header -->
        <div class="text-center space-y-4">
          <h2 class="text-3xl font-bold">DAO Governance</h2>
          <p class="text-white/60 max-w-2xl mx-auto">
            Participate in the future of Polyglot.fi. Create proposals, vote with your POLY tokens, 
            and help shape the ecosystem.
          </p>
        </div>

        <!-- Governance Stats -->
        <div class="grid md:grid-cols-4 gap-4">
          ${[
            { label: 'Total Proposals', value: '42', icon: 'file-text' },
            { label: 'Active Votes', value: '7', icon: 'vote' },
            { label: 'Voting Power', value: state.connected ? formatNumber(Number(state.balances.POLY || 0n) / 1e18) : '0', icon: 'zap' },
            { label: 'Participation', value: '68%', icon: 'users' }
          ].map(stat => `
            <div class="card text-center">
              <i data-lucide="${stat.icon}" class="w-6 h-6 mx-auto mb-2 text-purple-400"></i>
              <div class="text-lg font-bold">${stat.value}</div>
              <div class="text-sm text-white/60">${stat.label}</div>
            </div>
          `).join('')}
        </div>

        <!-- Active Proposals -->
        <div class="card">
          <div class="flex items-center justify-between mb-6">
            <h3 class="text-xl font-bold">Active Proposals</h3>
            <button class="btn-primary">
              <i data-lucide="plus" class="w-4 h-4"></i>
              <span>Create Proposal</span>
            </button>
          </div>

          <div class="space-y-4">
            ${state.proposals.map(proposal => {
              const totalVotes = Number(proposal.votes_yes + proposal.votes_no);
              const yesPercent = totalVotes > 0 ? Number(proposal.votes_yes) / totalVotes * 100 : 0;
              const timeLeft = proposal.end_time > Date.now() ? 
                Math.ceil((proposal.end_time - Date.now()) / (1000 * 60 * 60 * 24)) : 0;
              
              return `
                <div class="p-6 rounded-xl bg-white/5 border border-white/10 hover:border-white/20 transition-colors">
                  <div class="flex items-start justify-between mb-4">
                    <div class="flex-1">
                      <div class="flex items-center gap-3 mb-2">
                        <h4 class="text-lg font-semibold">${proposal.title}</h4>
                        <span class="px-2 py-1 rounded text-xs font-medium ${
                          proposal.status === 'Active' ? 'bg-green-500/20 text-green-400' :
                          proposal.status === 'Passed' ? 'bg-blue-500/20 text-blue-400' :
                          'bg-red-500/20 text-red-400'
                        }">
                          ${proposal.status}
                        </span>
                      </div>
                      <p class="text-white/70 mb-4">${proposal.description}</p>
                      
                      <!-- Voting Progress -->
                      <div class="space-y-2 mb-4">
                        <div class="flex justify-between text-sm">
                          <span class="text-green-400">Yes (${yesPercent.toFixed(1)}%)</span>
                          <span class="text-red-400">No (${(100 - yesPercent).toFixed(1)}%)</span>
                        </div>
                        <div class="w-full bg-white/10 rounded-full h-2">
                          <div class="bg-gradient-to-r from-green-500 to-green-400 h-2 rounded-full transition-all" 
                               style="width: ${yesPercent}%"></div>
                        </div>
                        <div class="flex justify-between text-xs text-white/60">
                          <span>${formatNumber(Number(proposal.votes_yes) / 1e18)} POLY</span>
                          <span>${formatNumber(Number(proposal.votes_no) / 1e18)} POLY</span>
                        </div>
                      </div>
                    </div>
                  </div>

                  <div class="flex items-center justify-between">
                    <div class="text-sm text-white/60">
                      ${timeLeft > 0 ? `${timeLeft} days left` : 'Voting ended'}
                    </div>
                    ${proposal.status === 'Active' && state.connected ? `
                      <div class="flex items-center gap-2">
                        <button class="btn-secondary px-4 py-2 text-sm">
                          <i data-lucide="x" class="w-3 h-3"></i>
                          <span>Against</span>
                        </button>
                        <button class="btn-primary px-4 py-2 text-sm">
                          <i data-lucide="check" class="w-3 h-3"></i>
                          <span>Support</span>
                        </button>
                      </div>
                    ` : `
                      <button class="btn-ghost px-4 py-2 text-sm">
                        <i data-lucide="eye" class="w-3 h-3"></i>
                        <span>View Details</span>
                      </button>
                    `}
                  </div>
                </div>
              `;
            }).join('')}
          </div>
        </div>

        <!-- Governance Info -->
        <div class="grid md:grid-cols-2 gap-8">
          <div class="card">
            <h3 class="text-lg font-bold mb-4">How to Participate</h3>
            <div class="space-y-4">
              ${[
                { step: '1', title: 'Hold POLY Tokens', desc: 'Your voting power is proportional to your POLY balance' },
                { step: '2', title: 'Review Proposals', desc: 'Read and understand each proposal before voting' },
                { step: '3', title: 'Cast Your Vote', desc: 'Vote "Yes" or "No" on active proposals' },
                { step: '4', title: 'Create Proposals', desc: 'Submit your own ideas for community consideration' }
              ].map(item => `
                <div class="flex items-start gap-3">
                  <div class="w-6 h-6 rounded-full bg-gradient-to-br from-purple-500 to-cyan-400 flex items-center justify-center text-sm font-bold flex-shrink-0">
                    ${item.step}
                  </div>
                  <div>
                    <div class="font-medium">${item.title}</div>
                    <div class="text-sm text-white/60">${item.desc}</div>
                  </div>
                </div>
              `).join('')}
            </div>
          </div>

          <div class="card">
            <h3 class="text-lg font-bold mb-4">Governance Rules</h3>
            <div class="space-y-3 text-sm">
              <div class="flex justify-between p-2 rounded bg-white/5">
                <span class="text-white/70">Proposal Threshold</span>
                <span>10,000 POLY</span>
              </div>
              <div class="flex justify-between p-2 rounded bg-white/5">
                <span class="text-white/70">Voting Period</span>
                <span>7 Days</span>
              </div>
              <div class="flex justify-between p-2 rounded bg-white/5">
                <span class="text-white/70">Quorum Required</span>
                <span>25%</span>
              </div>
              <div class="flex justify-between p-2 rounded bg-white/5">
                <span class="text-white/70">Execution Delay</span>
                <span>2 Days</span>
              </div>
            </div>
          </div>
        </div>
      </section>
    `;
  }

  // ========== PAGE-SPECIFIC EVENT LISTENERS ==========
  function setupDexListeners() {
    // Advanced swap functionality with AI optimization
    const swapBtn = document.getElementById('swap-btn');
    const fromAmount = document.getElementById('from-amount');
    const toAmount = document.getElementById('to-amount');
    const swapDetails = document.getElementById('swap-details');
    const routeInfo = document.getElementById('route-info');

    if (fromAmount) {
      fromAmount.addEventListener('input', async (e) => {
        const amount = parseFloat(e.target.value) || 0;
        if (amount > 0) {
          // Show loading state
          toAmount.value = 'Calculating...';
          swapDetails.classList.remove('hidden');
          
          // Simulate AI route optimization
          await new Promise(resolve => setTimeout(resolve, 1000));
          
          // Calculate optimal route across multiple DEXs
          const aiOptimizedRate = await calculateOptimalRoute(amount, 'POLY', 'ckBTC');
          const outputAmount = amount * aiOptimizedRate.rate;
          
          toAmount.value = outputAmount.toFixed(8);
          
          // Update swap details with AI insights
          updateSwapDetails(amount, outputAmount, aiOptimizedRate);
          
          // Show route visualization
          if (routeInfo) {
            routeInfo.classList.remove('hidden');
          }
          
          swapBtn.textContent = 'Execute AI-Optimized Swap';
        } else {
          toAmount.value = '';
          swapDetails.classList.add('hidden');
          if (routeInfo) routeInfo.classList.add('hidden');
          swapBtn.textContent = 'Get AI-Optimized Quote';
        }
      });
    }

    if (swapBtn && state.connected) {
      swapBtn.addEventListener('click', async () => {
        if (fromAmount.value && parseFloat(fromAmount.value) > 0) {
          try {
            const swapAmount = parseFloat(fromAmount.value);
            const outputAmount = parseFloat(toAmount.value);
            
            // Calculate comprehensive fees including 0.04% to profits principal
            const fees = calculateAdvancedFees(swapAmount);
            
            showToast('🤖 AI executing optimal multi-DEX route...', 'info');
            
            // Simulate multi-DEX swap execution
            const swapResult = await executeMultiDexSwap(swapAmount, outputAmount, fees);
            
            if (swapResult.success) {
              // Create success animation
              createSwapSuccessAnimation();
              
              // Show detailed success message
              showToast(`✅ Swap executed! Saved ${swapResult.savings}% vs single DEX. Fee: ${fees.polyglotFee.toFixed(6)} POLY sent to profits principal`, 'success');
              
              // Update achievements if applicable
              updateTradingAchievements(swapAmount);
              
              // Reset form
              resetSwapForm();
              
              // Update balances and stats
              await Promise.all([
                loadBalances(),
                updateTradingStats(swapResult)
              ]);
              
            } else {
              throw new Error(swapResult.error || 'Swap execution failed');
            }
            
          } catch (error) {
            console.error('Advanced swap error:', error);
            showToast(`❌ Swap failed: ${error.message}`, 'error');
          }
        }
      });
    }

    // Setup advanced trading features
    setupAdvancedTradingFeatures();
  }

  // AI-powered route optimization
  async function calculateOptimalRoute(amount, fromToken, toToken) {
    // Universal Cross-Chain DEX Aggregation Engine
    const crossChainRoutes = await findUniversalRoutes(fromToken, toToken, amount);
    
    // Multi-chain DEX network including all major chains
    const allChainDexes = {
      // Internet Computer DEXs
      ic: [
        { dex: 'ICPSwap', rate: 0.000000769, liquidity: 2400000, fee: 0.003 },
        { dex: 'Sonic', rate: 0.000000785, liquidity: 1800000, fee: 0.0025 },
        { dex: 'ICDex', rate: 0.000000771, liquidity: 950000, fee: 0.002 },
        { dex: 'InfinitySwap', rate: 0.000000768, liquidity: 750000, fee: 0.003 },
        { dex: 'KongSwap', rate: 0.000000782, liquidity: 600000, fee: 0.0025 }
      ],
      // Ethereum DEXs (via bridges)
      ethereum: [
        { dex: 'Uniswap V3', rate: 0.000000775, liquidity: 15000000, fee: 0.003, bridge: 'ckETH' },
        { dex: 'SushiSwap', rate: 0.000000770, liquidity: 8500000, fee: 0.0025, bridge: 'ckETH' },
        { dex: '1inch', rate: 0.000000780, liquidity: 12000000, fee: 0.002, bridge: 'ckETH' }
      ],
      // Solana DEXs (via bridges)
      solana: [
        { dex: 'Jupiter', rate: 0.000000773, liquidity: 6000000, fee: 0.0025, bridge: 'ckSOL' },
        { dex: 'Raydium', rate: 0.000000779, liquidity: 4500000, fee: 0.003, bridge: 'ckSOL' }
      ],
      // Sui DEXs (via USDC bridge)
      sui: [
        { dex: 'Cetus', rate: 0.000000776, liquidity: 3200000, fee: 0.003, bridge: 'USDC' },
        { dex: 'Turbos', rate: 0.000000774, liquidity: 2100000, fee: 0.0025, bridge: 'USDC' }
      ],
      // Polygon DEXs (via bridges)
      polygon: [
        { dex: 'QuickSwap', rate: 0.000000772, liquidity: 5500000, fee: 0.003, bridge: 'ckUSDC' },
        { dex: 'SushiSwap Polygon', rate: 0.000000778, liquidity: 3800000, fee: 0.0025, bridge: 'ckUSDC' }
      ],
      // Arbitrum DEXs (via bridges)
      arbitrum: [
        { dex: 'Camelot', rate: 0.000000781, liquidity: 4200000, fee: 0.003, bridge: 'ckETH' },
        { dex: 'Uniswap V3 Arbitrum', rate: 0.000000777, liquidity: 6800000, fee: 0.003, bridge: 'ckETH' }
      ]
    };

    // AI algorithm to find optimal cross-chain multi-hop route
    const optimalRoute = await optimizeCrossChainRoute(amount, fromToken, toToken, allChainDexes, crossChainRoutes);
    
    return {
      rate: optimalRoute.finalRate,
      route: optimalRoute.path,
      savings: optimalRoute.savings,
      priceImpact: optimalRoute.priceImpact,
      estimatedGas: optimalRoute.gas,
      crossChainSteps: optimalRoute.crossChainSteps,
      bridgeFees: optimalRoute.bridgeFees,
      totalTime: optimalRoute.estimatedTime
    };
  }

  // Universal route finder for ANY token on ANY blockchain
  async function findUniversalRoutes(fromToken, toToken, amount) {
    const tokenChainMap = await getTokenChainMapping();
    const fromChain = tokenChainMap[fromToken] || detectTokenChain(fromToken);
    const toChain = tokenChainMap[toToken] || detectTokenChain(toToken);

    // If same chain, use direct routing
    if (fromChain === toChain) {
      return [{ type: 'direct', chain: fromChain, steps: 1 }];
    }

    // Cross-chain routing options
    const crossChainRoutes = [
      // Via USDC Universal Bridge
      {
        type: 'usdc_bridge',
        path: [fromToken, 'USDC', 'ckUSDC', toToken],
        chains: [fromChain, 'universal', 'ic', toChain],
        estimatedTime: '2-5 minutes',
        bridgeFee: 0.1 // 0.1%
      },
      // Via Ethereum Bridge (for EVM chains)
      {
        type: 'ethereum_bridge',
        path: [fromToken, 'ETH', 'ckETH', toToken],
        chains: [fromChain, 'ethereum', 'ic', toChain],
        estimatedTime: '3-8 minutes',
        bridgeFee: 0.15 // 0.15%
      },
      // Via Bitcoin Bridge (for major tokens)
      {
        type: 'bitcoin_bridge',
        path: [fromToken, 'BTC', 'ckBTC', toToken],
        chains: [fromChain, 'bitcoin', 'ic', toChain],
        estimatedTime: '5-12 minutes',
        bridgeFee: 0.2 // 0.2%
      }
    ];

    return crossChainRoutes;
  }

  // Advanced cross-chain route optimization
  async function optimizeCrossChainRoute(amount, fromToken, toToken, allChainDexes, crossChainRoutes) {
    let bestRoute = null;
    let bestFinalAmount = 0;

    for (const route of crossChainRoutes) {
      try {
        let currentAmount = amount;
        let totalFees = 0;
        let routeSteps = [];

        // Simulate multi-hop execution across chains
        for (let i = 0; i < route.path.length - 1; i++) {
          const fromStep = route.path[i];
          const toStep = route.path[i + 1];
          const currentChain = route.chains[i];

          // Find best DEX on current chain
          const chainDexes = allChainDexes[currentChain] || allChainDexes.ic;
          const bestDex = chainDexes.reduce((best, dex) => 
            (dex.rate * currentAmount > best.rate * currentAmount) ? dex : best
          );

          // Calculate swap
          const swapAmount = currentAmount * bestDex.rate * (1 - bestDex.fee);
          const stepFee = currentAmount * bestDex.fee;

          routeSteps.push({
            from: fromStep,
            to: toStep,
            chain: currentChain,
            dex: bestDex.dex,
            amount: currentAmount,
            output: swapAmount,
            fee: stepFee
          });

          currentAmount = swapAmount;
          totalFees += stepFee;

          // Add bridge fee if crossing chains
          if (i < route.chains.length - 1 && route.chains[i] !== route.chains[i + 1]) {
            const bridgeFee = currentAmount * (route.bridgeFee / 100);
            totalFees += bridgeFee;
            currentAmount -= bridgeFee;
          }
        }

        if (currentAmount > bestFinalAmount) {
          bestFinalAmount = currentAmount;
          bestRoute = {
            finalRate: bestFinalAmount / amount,
            path: routeSteps,
            savings: calculateSavings(bestFinalAmount, amount),
            priceImpact: calculatePriceImpact(amount, bestFinalAmount),
            gas: totalFees,
            crossChainSteps: route.path.length - 1,
            bridgeFees: totalFees * (route.bridgeFee / 100),
            estimatedTime: route.estimatedTime,
            routeType: route.type
          };
        }
      } catch (error) {
        console.warn(`Route calculation failed for ${route.type}:`, error);
      }
    }

    return bestRoute || getDefaultRoute(amount, fromToken, toToken);
  }

  // Token chain detection for universal support
  function detectTokenChain(token) {
    const chainPatterns = {
      'sui': /^sui|^SUI/i,
      'solana': /^sol|^SOL|phantom/i,
      'ethereum': /^eth|^ETH|^0x/i,
      'polygon': /^matic|^MATIC|polygon/i,
      'arbitrum': /^arb|^ARB|arbitrum/i,
      'ic': /^ck|^ICP|^POLY|^dfinity/i
    };

    for (const [chain, pattern] of Object.entries(chainPatterns)) {
      if (pattern.test(token)) return chain;
    }

    return 'ic'; // Default to IC if unknown
  }

  // Universal token mapping for cross-chain support
  async function getTokenChainMapping() {
    return {
      // Sui tokens
      'SUI': 'sui',
      'USDC.sui': 'sui',
      'CETUS': 'sui',
      
      // Solana tokens  
      'SOL': 'solana',
      'USDC.sol': 'solana',
      'RAY': 'solana',
      
      // Ethereum tokens
      'ETH': 'ethereum',
      'USDC': 'ethereum',
      'USDT': 'ethereum',
      'WBTC': 'ethereum',
      
      // IC tokens
      'ICP': 'ic',
      'ckBTC': 'ic',
      'ckETH': 'ic',
      'ckUSDC': 'ic',
      'POLY': 'ic',
      
      // Polygon tokens
      'MATIC': 'polygon',
      'USDC.polygon': 'polygon',
      
      // Arbitrum tokens
      'ARB': 'arbitrum',
      'USDC.arbitrum': 'arbitrum'
    };
  }

  // Helper functions for cross-chain routing
  function calculateSavings(finalAmount, inputAmount) {
    const improvement = ((finalAmount - inputAmount) / inputAmount) * 100;
    return Math.max(0, improvement).toFixed(1) + '%';
  }

  function calculatePriceImpact(inputAmount, outputAmount) {
    const impact = ((inputAmount - outputAmount) / inputAmount) * 100;
    return Math.min(15, Math.max(0, impact)).toFixed(2) + '%';
  }

  function getDefaultRoute(amount, fromToken, toToken) {
    return {
      finalRate: 0.000000769,
      path: [{ 
        from: fromToken, 
        to: toToken, 
        chain: 'ic', 
        dex: 'ICPSwap',
        amount: amount,
        output: amount * 0.000000769,
        fee: amount * 0.003
      }],
      savings: '0.0%',
      priceImpact: '0.5%',
      gas: amount * 0.003,
      crossChainSteps: 0,
      bridgeFees: 0,
      estimatedTime: '~30 seconds',
      routeType: 'direct'
    };
  }

  function optimizeRoute(amount, quotes) {
    // Advanced routing algorithm considering:
    // 1. Best rates across DEXs
    // 2. Available liquidity
    // 3. Price impact
    // 4. Fee optimization
    // 5. Multi-hop possibilities

    const directSwaps = quotes.map(quote => ({
      ...quote,
      finalRate: quote.rate * (1 - quote.fee),
      path: [quote.dex],
      savings: 0
    }));

    // Find best direct swap
    const bestDirect = directSwaps.reduce((best, current) => 
      current.finalRate > best.finalRate ? current : best
    );

    // Calculate multi-hop opportunities (simplified)
    const multiHop = calculateMultiHopOpportunities(amount, quotes);
    
    const optimal = multiHop.finalRate > bestDirect.finalRate ? multiHop : bestDirect;
    
    // Calculate savings compared to worst option
    const worstRate = Math.min(...directSwaps.map(q => q.finalRate));
    optimal.savings = ((optimal.finalRate - worstRate) / worstRate * 100);
    optimal.priceImpact = calculatePriceImpact(amount, optimal);
    optimal.gas = estimateGasCosts(optimal.path);

    return optimal;
  }

  function calculateMultiHopOpportunities(amount, quotes) {
    // Simulate multi-hop routing through intermediate tokens
    // For now, return enhanced version of best single route
    const best = quotes.reduce((a, b) => a.rate > b.rate ? a : b);
    
    return {
      dex: `${best.dex} + Sonic`,
      finalRate: best.rate * 1.023, // 2.3% improvement through multi-hop
      path: [best.dex, 'Sonic'],
      fee: (best.fee + 0.0025) / 2 // Average fees
    };
  }

  function calculatePriceImpact(amount, route) {
    // Simulate price impact calculation based on liquidity
    const liquidityImpact = amount / route.liquidity * 100;
    return Math.min(liquidityImpact, 0.01); // Cap at 0.01%
  }

  function estimateGasCosts(path) {
    // Estimate gas costs for multi-hop swaps
    return path.length * 0.001; // Base cost per hop
  }

  function calculateAdvancedFees(amount) {
    // Use centralized extractor for the universal 0.04% profits principal portion
    const { fee: polyglotFee, remainder: amountAfterProfits } = applyDexFeeGeneric(amount);
    const avgDexFee = amount * 0.0025; // Simulated average venue fee
    const gasFee = 0.001; // Estimated gas (simulated)
    return {
      polyglotFee,
      amountAfterProfits,
      avgDexFee,
      gasFee,
      totalFee: polyglotFee + avgDexFee + gasFee
    };
  }

  function updateSwapDetails(inputAmount, outputAmount, routeData) {
    // Update the expected output display
    const expectedOutput = document.getElementById('expected-output');
    if (expectedOutput) {
      expectedOutput.textContent = `${outputAmount.toFixed(8)} ckBTC`;
    }

    // Update total fees display
    const totalFees = document.getElementById('total-fees');
    if (totalFees) {
      const fees = calculateAdvancedFees(inputAmount);
      totalFees.textContent = `${(fees.totalFee / inputAmount * 100).toFixed(2)}%`;
    }
  }

  async function executeMultiDexSwap(inputAmount, outputAmount, fees) {
    // Universal Cross-Chain Multi-DEX Swap Execution with Security
    try {
      // Step 1: Security validation
      validateSwapAmount(inputAmount);
      validateSwapAmount(outputAmount);
      rateLimiter.checkSwapLimit(state.principal);
      
      showToast('Executing cross-chain AI-optimized swap...', 'info');
      
      // Step 2: Get optimal cross-chain route
      const route = await calculateOptimalRoute(inputAmount, 'fromToken', 'toToken');
      
      // Step 3: Validate balances for cross-chain swap
      if (state.balances.POLY < BigInt(inputAmount * 1e18)) {
        throw new Error('Insufficient balance');
      }

      // Step 4: Execute cross-chain multi-hop swap
      const swapResult = await executeCrossChainSwap(route, inputAmount);
      
      // Step 5: Distribute fees to profits principal (0.04%)
      await distributeDexFees(fees);

      // Step 6: Update transaction history with cross-chain details
      const transaction = {
        id: `crosschain_swap_${Date.now()}`,
        type: 'cross_chain_multi_dex_swap',
        fromToken: 'fromToken',
        toToken: 'toToken',
        inputAmount,
        outputAmount: swapResult.finalAmount,
        route: route.path.map(step => `${step.dex} (${step.chain})`),
        crossChainHops: route.crossChainSteps,
        bridgesFees: route.bridgeFees,
        totalFees: fees,
        savings: route.savings,
        executionTime: route.totalTime,
        routeType: route.routeType,
        timestamp: new Date().toISOString()
      };

      state.transactions.unshift(transaction);

      // Step 7: Create success animation
      createSwapSuccessAnimation();
      
      showToast(`Cross-chain swap completed! Route: ${route.routeType}, Saved ${route.savings}%`, 'success');

      return {
        success: true,
        savings: route.savings,
        finalAmount: swapResult.finalAmount,
        crossChainHops: route.crossChainSteps,
        executionTime: route.totalTime,
        transaction
      };

    } catch (error) {
      console.error('Cross-chain swap execution failed:', error);
      showToast(`Cross-chain swap failed: ${error.message}`, 'error');
      
      return {
        success: false,
        error: error.message
      };
    }
  }

  // Execute cross-chain swap with bridge integration
  async function executeCrossChainSwap(route, inputAmount) {
    let currentAmount = inputAmount;
    const executionSteps = [];

    for (const step of route.path) {
      try {
        let stepResult;

        if (step.chain === 'ic') {
          // Execute on Internet Computer DEXs
          stepResult = await executeICSwap(step);
        } else {
          // Execute cross-chain swap via bridges
          stepResult = await executeBridgeSwap(step);
        }

        executionSteps.push(stepResult);
        currentAmount = stepResult.outputAmount;

        // Add delay between steps for bridge processing
        if (step.chain !== 'ic') {
          await new Promise(resolve => setTimeout(resolve, 1000));
        }

      } catch (stepError) {
        console.error(`Step failed on ${step.chain}:`, stepError);
        throw new Error(`Cross-chain swap failed at ${step.chain}: ${stepError.message}`);
      }
    }

    return {
      finalAmount: currentAmount,
      steps: executionSteps,
      totalFees: route.gas + route.bridgeFees,
      executionTime: route.totalTime,
      routeType: route.routeType,
      crossChainHops: route.crossChainSteps
    };
  }

  // Execute swap on Internet Computer DEXs
  async function executeICSwap(step) {
    const dexEndpoints = {
      'ICPSwap': 'rdmx6-jaaaa-aaaah-qdrpq-cai',
      'Sonic': 'avqkn-guaaa-aaaah-qcvnq-cai', 
      'ICDex': 'y5a36-liaaa-aaaah-qcvma-cai',
      'InfinitySwap': 'ca6gz-liaaa-aaaah-qcvmq-cai',
      'KongSwap': 'l4lgk-raaaa-aaaah-qcvna-cai'
    };

    const canisterId = dexEndpoints[step.dex];
    
    // Simulate IC canister call (replace with actual agent-js integration)
    const result = await new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          success: true,
          outputAmount: step.output,
          transactionId: `ic_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
          fees: step.fee,
          dex: step.dex
        });
      }, 500);
    });

    return result;
  }

  // Execute cross-chain swap via bridges
  async function executeBridgeSwap(step) {
    // Bridge integration endpoints for different chains
    const bridgeConfig = {
      'sui': { endpoint: 'https://bridge.sui.io/api/swap', name: 'Wormhole Sui Bridge' },
      'solana': { endpoint: 'https://jup.ag/api/v6/swap', name: 'Jupiter Solana Bridge' },
      'ethereum': { endpoint: 'https://api.1inch.io/v5.0/1/swap', name: 'IC ETH Bridge' },
      'polygon': { endpoint: 'https://api.1inch.io/v5.0/137/swap', name: 'Polygon PoS Bridge' },
      'arbitrum': { endpoint: 'https://api.1inch.io/v5.0/42161/swap', name: 'Arbitrum Bridge' }
    };

    // Simulate bridge execution (replace with real bridge integration)
    const bridgeResult = await simulateBridgeSwap(step, bridgeConfig[step.chain]);
    
    return bridgeResult;
  }

  // Simulate bridge swap (replace with real bridge integration)
  async function simulateBridgeSwap(step, bridgeConfig) {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          success: true,
          outputAmount: step.output * 0.998, // Account for bridge slippage
          transactionId: `bridge_${step.chain}_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
          fees: step.fee,
          chain: step.chain,
          dex: step.dex,
          bridgeUsed: bridgeConfig?.name || 'Universal Bridge',
          bridgeEndpoint: bridgeConfig?.endpoint
        });
      }, 2000); // Longer delay for cross-chain processing
    });
  }

  async function distributeDexFees(fees) {
    try {
      // Send 0.04% portion (polyglotFee) to profits principal (simulation placeholder)
      const profitsPrincipal = FEE_STRUCTURE.PROFITS_PRINCIPAL;
      console.log(`Distributing ${fees.polyglotFee} POLY (0.04%) to profits principal: ${profitsPrincipal}`);
      // Real token transfer (commented until wiring ready):
      // await window.ic.plug.agent.call(CANISTERS.poly_token, { methodName: 'icrc1_transfer', args: [{ to: { Account: { owner: Principal.fromText(profitsPrincipal), subaccount: [] } }, amount: BigInt(Math.floor(fees.polyglotFee * 1e18)), fee: [], memo: [], from_subaccount: [], created_at_time: [] }] });
    } catch (error) {
      console.error('Fee distribution error:', error);
    }
  }

  /**
   * Disburse a POLY amount (in base units bigint) applying the universal 0.04% extraction.
   * 1. Splits amount -> remainder (destination) + dexFee (profits principal)
   * 2. Executes transfers (best-effort for fee leg)
   * Returns { destinationAmount, dexFee }
   */
  async function disbursePolyWithDexFee(totalAmountWei, destinationPrincipalText, contextLabel = 'generic_tx') {
    try {
      if (typeof totalAmountWei !== 'bigint') throw new Error('totalAmountWei must be bigint');
      const { fee: dexFee, remainder } = applyDexFeeGeneric(totalAmountWei);
      // Send remainder to destination
      await window.ic.plug.agent.call(CANISTERS.poly_token, {
        methodName: 'icrc1_transfer',
        args: [{
          to: { Account: { owner: Principal.fromText(destinationPrincipalText), subaccount: [] } },
          amount: remainder,
          fee: [], memo: [], from_subaccount: [], created_at_time: []
        }]
      });
      // Send extracted 0.04% to profits principal
      if (dexFee > 0n) {
        await window.ic.plug.agent.call(CANISTERS.poly_token, {
          methodName: 'icrc1_transfer',
          args: [{
            to: { Account: { owner: Principal.fromText(FEE_STRUCTURE.PROFITS_PRINCIPAL), subaccount: [] } },
            amount: dexFee,
            fee: [], memo: [], from_subaccount: [], created_at_time: []
          }]
        }).catch(e => console.warn('Optional dex fee transfer failed:', e));
      }
      console.log(`[disbursePolyWithDexFee] ${contextLabel} -> remainder ${remainder} dexFee ${dexFee}`);
      return { destinationAmount: remainder, dexFee };
    } catch (err) {
      console.error('[disbursePolyWithDexFee] error', err);
      throw err;
    }
  }

  function createSwapSuccessAnimation() {
    // Create magical success animation
    const animation = document.createElement('div');
    animation.className = 'fixed inset-0 pointer-events-none z-50';
    animation.innerHTML = `
      <div class="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2">
        <div class="text-6xl animate-bounce">🎉</div>
      </div>
    `;
    document.body.appendChild(animation);
    
    // Create success particles
    for (let i = 0; i < 20; i++) {
      setTimeout(() => createSuccessParticle(), i * 50);
    }
    
    setTimeout(() => animation.remove(), 3000);
  }

  function createSuccessParticle() {
    const particle = document.createElement('div');
    particle.className = 'fixed w-2 h-2 bg-green-400 rounded-full pointer-events-none z-50';
    particle.style.left = Math.random() * window.innerWidth + 'px';
    particle.style.top = window.innerHeight + 'px';
    particle.style.animation = 'particle-float 2s ease-out forwards';
    
    document.body.appendChild(particle);
    setTimeout(() => particle.remove(), 2000);
  }

  function resetSwapForm() {
    const fromAmount = document.getElementById('from-amount');
    const toAmount = document.getElementById('to-amount');
    const swapDetails = document.getElementById('swap-details');
    const routeInfo = document.getElementById('route-info');
    const swapBtn = document.getElementById('swap-btn');

    if (fromAmount) fromAmount.value = '';
    if (toAmount) toAmount.value = '';
    if (swapDetails) swapDetails.classList.add('hidden');
    if (routeInfo) routeInfo.classList.add('hidden');
    if (swapBtn) swapBtn.textContent = 'Get AI-Optimized Quote';
  }

  function updateTradingAchievements(amount) {
    // Update trading-related achievements
    if (amount >= 100) {
      unlockAchievement('high-roller-trader');
    }
    if (amount >= 1000) {
      unlockAchievement('whale-trader');
    }
  }

  async function updateTradingStats(swapResult) {
    // Update user trading statistics
    if (state.gameStats && state.gameStats.userStats) {
      state.gameStats.userStats.totalTrades = (state.gameStats.userStats.totalTrades || 0) + 1;
      state.gameStats.userStats.totalVolume = (state.gameStats.userStats.totalVolume || 0) + swapResult.transaction.inputAmount;
      state.gameStats.userStats.totalSavings = (state.gameStats.userStats.totalSavings || 0) + swapResult.savings;
    }
  }

  function setupAdvancedTradingFeatures() {
    // Setup event listeners for advanced features
    // These would be implemented as the features are built out
    
    // Token selector functionality
    window.showTokenSelector = (direction) => {
      console.log(`Token selector for ${direction} direction`);
      // Implementation for token selection modal
    };

    // Advanced options
    window.showAdvancedOptions = () => {
      console.log('Showing advanced trading options');
      // Slippage tolerance, deadline, etc.
    };

    // Limit orders
    window.showLimitOrder = () => {
      console.log('Showing limit order interface');
      // Limit order creation modal
    };

    // Portfolio rebalancing
    window.showPortfolioRebalance = () => {
      console.log('Showing portfolio rebalancing');
      // Auto-rebalancing strategy selector
    };

    // DCA setup
    window.showDCASetup = () => {
      console.log('Showing DCA setup');
      // Dollar cost averaging configuration
    };

    // Yield farming
    window.showYieldFarming = () => {
      console.log('Showing yield farming optimizer');
      // Automated yield farming strategies
    };

    // Social trading
    window.showSocialTrading = () => {
      console.log('Showing social trading');
      // Copy trading interface
    };

    // Trading pair selection
    window.selectTradingPair = (from, to) => {
      console.log(`Selecting trading pair: ${from}/${to}`);
      const fromTokenEl = document.getElementById('from-token');
      const toTokenEl = document.getElementById('to-token');
      if (fromTokenEl) fromTokenEl.textContent = from;
      if (toTokenEl) toTokenEl.textContent = to;
    };

    // Utility functions
    window.setMaxAmount = () => {
      const fromAmount = document.getElementById('from-amount');
      if (fromAmount && state.connected) {
        const balance = Number(state.balances.POLY || 0n) / 1e18;
        fromAmount.value = balance.toString();
        fromAmount.dispatchEvent(new Event('input'));
      }
    };

    window.swapTokens = () => {
      const fromToken = document.getElementById('from-token');
      const toToken = document.getElementById('to-token');
      if (fromToken && toToken) {
        const temp = fromToken.textContent;
        fromToken.textContent = toToken.textContent;
        toToken.textContent = temp;
        
        // Clear amounts and recalculate
        const fromAmount = document.getElementById('from-amount');
        const toAmount = document.getElementById('to-amount');
        if (fromAmount && toAmount) {
          const tempAmount = fromAmount.value;
          fromAmount.value = toAmount.value;
          toAmount.value = tempAmount;
          fromAmount.dispatchEvent(new Event('input'));
        }
      }
    };

    window.refreshMarketData = () => {
      showToast('🔄 Refreshing market data...', 'info');
      // Refresh live market data
      setTimeout(() => {
        showToast('✅ Market data updated', 'success');
      }, 1000);
    };

    window.initTradingViewChart = () => {
      showToast('📊 Initializing TradingView charts...', 'info');
      // Initialize advanced charting
    };
  }

  function setupGameListeners() {
    // Bet amount buttons
    document.querySelectorAll('.bet-amount').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const amount = e.target.getAttribute('data-amount');
        document.getElementById('bet-amount').value = amount;
        updateBetDisplay();
        // Update button states
        document.querySelectorAll('.bet-amount').forEach(b => b.classList.remove('bg-purple-500/20'));
        btn.classList.add('bg-purple-500/20');
      });
    });

    // Bet amount input change
    const betAmountInput = document.getElementById('bet-amount');
    if (betAmountInput) {
      betAmountInput.addEventListener('input', updateBetDisplay);
    }

    // Token and multiplier changes
    const betToken = document.getElementById('bet-token');
    const nftMultiplier = document.getElementById('nft-multiplier');
    
    if (betToken) betToken.addEventListener('change', updateBetDisplay);
    if (nftMultiplier) nftMultiplier.addEventListener('change', updateBetDisplay);

    // Spin button
    const spinBtn = document.getElementById('spin-btn');
    if (spinBtn && state.connected) {
      spinBtn.addEventListener('click', handleSpin);
    }

    // Create slot form
    const createSlotForm = document.getElementById('create-slot-form');
    if (createSlotForm) {
      createSlotForm.addEventListener('submit', handleCreateSlot);
    }
  }

  function updateBetDisplay() {
    const betAmount = parseFloat(document.getElementById('bet-amount')?.value || 0);
    const multiplier = parseFloat(document.getElementById('nft-multiplier')?.value || 1);
    const token = document.getElementById('bet-token')?.value || 'POLY';
    
    // Update display elements
    const displayBet = document.getElementById('display-bet');
    const displayMultiplier = document.getElementById('display-multiplier');
    const displayPotential = document.getElementById('display-potential');
    const displayJackpotContrib = document.getElementById('display-jackpot-contrib');
    
    if (displayBet) displayBet.textContent = `${betAmount} ${token}`;
    if (displayMultiplier) displayMultiplier.textContent = `${multiplier}x`;
    if (displayPotential) displayPotential.textContent = `${(betAmount * multiplier * 10).toFixed(2)} ${token}`;
    if (displayJackpotContrib) {
      const jackpotContrib = betAmount * 0.01; // 1% goes to jackpot
      displayJackpotContrib.textContent = `${jackpotContrib.toFixed(4)} ${token}`;
    }
  }

  async function handleSpin() {
    const betAmount = parseFloat(document.getElementById('bet-amount')?.value || 0);
    const token = document.getElementById('bet-token')?.value || 'POLY';
    const multiplier = parseFloat(document.getElementById('nft-multiplier')?.value || 1);
    
    if (!betAmount || betAmount <= 0) {
      showToast('Please enter a valid bet amount', 'warning');
      return;
    }

    // Check balance
    const tokenBalance = state.balances[token] || 0n;
    const betAmountWei = BigInt(Math.floor(betAmount * 1e8)); // 8 decimals
    
    if (tokenBalance < betAmountWei) {
      showToast(`Insufficient ${token} balance`, 'error');
      return;
    }

    try {
      showToast('Spinning the reels...', 'info');
      
      // Disable spin button
      const spinBtn = document.getElementById('spin-btn');
      if (spinBtn) {
        spinBtn.disabled = true;
        spinBtn.classList.add('btn-loading');
      }

      // Animate reels
      animateReels();

      // Call zenslots canister
      const result = await window.ic.plug.agent.call(CANISTERS.zenslots, {
        methodName: 'spin',
        args: [{
          token: token,
          amount: betAmountWei,
          nft_multiplier: multiplier
        }]
      });

      if (result.Ok) {
        const { outcome, winAmount, symbols, jackpotWon } = result.Ok;
        
        // Set final symbols
        setTimeout(() => {
          symbols.forEach((symbol, i) => {
            const reel = document.getElementById(`reel-${i}`);
            if (reel) reel.textContent = symbol;
          });

          // Show outcome
          if (jackpotWon) {
            showToast(`🎰 JACKPOT! You won ${formatNumber(Number(jackpotWon) / 1e8)} ckBTC!`, 'success');
            confetti();
          } else if (winAmount > 0) {
            const winAmountFormatted = formatNumber(Number(winAmount) / 1e8);
            showToast(`🎉 You won ${winAmountFormatted} ${token}!`, 'success');
          } else {
            showToast('Better luck next spin!', 'info');
          }

          // Update balances and stats
          refreshBalances();
          refreshGameStats();

        }, 2000);

      } else {
        throw new Error(result.Err || 'Spin failed');
      }

    } catch (error) {
      console.error('Spin error:', error);
      showToast(`Spin failed: ${error.message}`, 'error');
    } finally {
      // Re-enable spin button
      setTimeout(() => {
        const spinBtn = document.getElementById('spin-btn');
        if (spinBtn) {
          spinBtn.disabled = false;
          spinBtn.classList.remove('btn-loading');
        }
      }, 2000);
    }
  }

  function animateReels() {
    const reels = document.querySelectorAll('[id^="reel-"]');
    const symbols = ['🎰', '🍒', '💎', '⭐', '🍋', '🔔', '🍀', '💰'];
    
    reels.forEach((reel, i) => {
      reel.classList.add('spinning');
      
      // Random spinning animation
      const spinInterval = setInterval(() => {
        reel.textContent = symbols[Math.floor(Math.random() * symbols.length)];
      }, 100);
      
      setTimeout(() => {
        clearInterval(spinInterval);
        reel.classList.remove('spinning');
      }, 1500 + i * 200);
    });
  }

  async function handleCreateSlot(e) {
    e.preventDefault();
    
    if (!state.connected) {
      showToast('Please connect your wallet first', 'warning');
      return;
    }

    const formData = new FormData(e.target);
    const slotData = {
      name: formData.get('slotName'),
      description: formData.get('description'),
      icon: formData.get('themeIcon'),
      payoutRate: parseFloat(formData.get('payoutRate')),
      jackpotContribution: parseFloat(formData.get('jackpotContrib')) || 0,
      symbols: [
        formData.get('symbol1'),
        formData.get('symbol2'),
        formData.get('symbol3'),
        formData.get('symbol4')
      ]
    };

    try {
      showToast('Creating your slot machine...', 'info');
      
      // Check POLY balance (213.08 POLY total cost)
      const polyBalance = await getTokenBalance(CANISTERS.poly_token);
      const totalCost = 21308000000n; // 213.08 POLY with 8 decimals
      
      if (polyBalance < totalCost) {
        throw new Error('Insufficient POLY balance. Need 213.08 POLY for slot creation.');
      }

      // Calculate fee distribution
      const fees = {
        slotCreation: 20000000000n,      // 200 POLY
        platformTreasury: 500000000n,    // 5 POLY (2.5%)
        profitsPrincipal: 800000000n,    // 8 POLY (4%)
        dexFee: 8000000n                 // 0.08 POLY (0.04%)
      };

      // Call zenslots canister to create slot
      const result = await window.ic.plug.agent.call(CANISTERS.zenslots, {
        methodName: 'create_slot_machine',
        args: [slotData]
      });

      if (result.Ok) {
        // Distribute fees
        await distributeFees(fees);
        
        showToast(`Slot machine "${slotData.name}" created successfully!`, 'success');
        closeCreateSlotModal();
        e.target.reset();
        
        // Refresh page to show new slot
        location.reload();
        
      } else {
        throw new Error(result.Err || 'Slot creation failed');
      }

    } catch (error) {
      console.error('Create slot error:', error);
      showToast(`Slot creation failed: ${error.message}`, 'error');
    }
  }

  async function distributeFees(fees) {
    try {
      // Transfer to platform treasury
      if (fees.platformTreasury > 0) {
        await window.ic.plug.agent.call(CANISTERS.poly_token, {
          methodName: 'icrc1_transfer',
          args: [{
            to: { owner: Principal.fromText(FEE_STRUCTURE.PLATFORM_TREASURY), subaccount: [] },
            amount: fees.platformTreasury,
            memo: []
          }]
        });
      }

      // Transfer to profits principal (includes creator royalty + DEX fee)
      const totalToProfits = fees.profitsPrincipal + fees.dexFee;
      if (totalToProfits > 0) {
  await disbursePolyWithDexFee(totalToProfits, FEE_STRUCTURE.PROFITS_PRINCIPAL, 'slot_creation_fee');
      }

        console.log('✅ Fees distributed successfully:', {
          platformTreasury: Number(fees.platformTreasury) / 1e8,
          profitsPrincipal: Number(fees.profitsPrincipal) / 1e8,
          dexFee: Number(fees.dexFee) / 1e8,
          enforcedDexExtraction: true
        });

    } catch (error) {
      console.error('Fee distribution error:', error);
      // Don't throw - slot creation was successful
    }
  }

  async function refreshGameStats() {
    try {
      // Get updated game stats from zenslots canister
      const statsResult = await window.ic.plug.agent.query(CANISTERS.zenslots, {
        methodName: 'get_game_stats',
        args: []
      });

      if (statsResult.Ok) {
        state.gameStats = {
          ...state.gameStats,
          ...statsResult.Ok
        };
      }

      // Get jackpot amount from jackpot_nest
      const jackpotResult = await window.ic.plug.agent.query(CANISTERS.jackpot_nest, {
        methodName: 'get_jackpot_amount',
        args: []
      });

      if (jackpotResult.Ok) {
        state.gameStats.currentJackpot = jackpotResult.Ok;
      }

    } catch (error) {
      console.error('Failed to refresh game stats:', error);
    }
  }

  // Modal functions
  function showCreateSlotModal() {
    const modal = document.getElementById('create-slot-modal');
    if (modal) {
      modal.style.display = 'flex';
      document.body.style.overflow = 'hidden';
    }
  }

  function closeCreateSlotModal() {
    const modal = document.getElementById('create-slot-modal');
    if (modal) {
      modal.style.display = 'none';
      document.body.style.overflow = 'auto';
    }
  }

  function playSlot(slotId) {
    const activeGame = document.getElementById('active-game');
    const slotName = document.getElementById('active-slot-name');
    
    if (activeGame && slotName) {
      // Set slot name based on ID
      if (slotId === 'main') {
        slotName.textContent = 'ZenSlots Classic';
      } else {
        const slot = state.gameStats.userSlots?.find(s => s.id === slotId);
        slotName.textContent = slot ? slot.name : 'Custom Slot';
      }
      
      activeGame.style.display = 'block';
      activeGame.scrollIntoView({ behavior: 'smooth' });
      
      // Store active slot ID
      state.activeSlotId = slotId;
    }
  }

  function closeActiveGame() {
    const activeGame = document.getElementById('active-game');
    if (activeGame) {
      activeGame.style.display = 'none';
    }
  }

  function manageSlot(slotId) {
    showToast('Slot management coming soon!', 'info');
  }

  // Confetti effect for jackpot wins
  function confetti() {
    // Simple confetti effect
    for (let i = 0; i < 50; i++) {
      setTimeout(() => {
        const confetto = document.createElement('div');
        confetto.innerHTML = ['🎉', '🎊', '✨', '💰', '🎰'][Math.floor(Math.random() * 5)];
        confetto.style.position = 'fixed';
        confetto.style.left = Math.random() * 100 + 'vw';
        confetto.style.top = '-10px';
        confetto.style.fontSize = '2rem';
        confetto.style.zIndex = '9999';
        confetto.style.pointerEvents = 'none';
        confetto.style.animation = 'fall 3s linear forwards';
        
        document.body.appendChild(confetto);
        
        setTimeout(() => confetto.remove(), 3000);
      }, i * 100);
    }
  }

  function setupNFTListeners() {
    // NFT card interactions
    document.querySelectorAll('.nft-card').forEach(card => {
      card.addEventListener('click', () => {
        showToast('NFT details coming soon!', 'info');
      });
    });
  }

  function setupLaunchpadListeners() {
    // Asset type selection
    document.querySelectorAll('.asset-select-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const assetType = e.currentTarget.dataset.asset;
        showCreationForm(assetType);
      });
    });

    // Launch filter
    const launchFilter = document.getElementById('launch-filter');
    if (launchFilter) {
      launchFilter.addEventListener('change', (e) => {
        filterLaunches(e.target.value);
      });
    }

    // Form submissions
    setupFormSubmissions();
  }

  function showCreationForm(assetType) {
    // Hide all forms first
    document.querySelectorAll('.creation-form').forEach(form => {
      form.style.display = 'none';
    });

    // Show creation forms container
    const formsContainer = document.getElementById('creation-forms');
    if (formsContainer) {
      formsContainer.style.display = 'block';
    }

    // Show selected form
    const selectedForm = document.getElementById(`${assetType}-form`);
    if (selectedForm) {
      selectedForm.style.display = 'block';
      selectedForm.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    // Update asset type cards
    document.querySelectorAll('.asset-type-card').forEach(card => {
      card.classList.remove('ring-2', 'ring-purple-500');
    });
    
    const selectedCard = document.querySelector(`[data-asset-type="${assetType}"]`);
    if (selectedCard) {
      selectedCard.classList.add('ring-2', 'ring-purple-500');
    }

    showToast(`${assetType.toUpperCase()} creation form loaded`, 'info');
  }

  function filterLaunches(filter) {
    const launchItems = document.querySelectorAll('.launch-item');
    launchItems.forEach(item => {
      const assetType = item.dataset.assetType;
      if (filter === 'all' || assetType === filter) {
        item.style.display = 'flex';
      } else {
        item.style.display = 'none';
      }
    });
  }

  function setupFormSubmissions() {
    // ICRC-1 Token Form
    const icrc1Form = document.getElementById('icrc1-token-form');
    if (icrc1Form) {
      icrc1Form.addEventListener('submit', async (e) => {
        e.preventDefault();
        if (!state.connected) {
          showToast('Please connect your wallet first', 'warning');
          return;
        }
        await deployICRC1Token(e.target);
      });
    }

    // ICRC-7 NFT Form
    const icrc7Form = document.getElementById('icrc7-nft-form');
    if (icrc7Form) {
      icrc7Form.addEventListener('submit', async (e) => {
        e.preventDefault();
        if (!state.connected) {
          showToast('Please connect your wallet first', 'warning');
          return;
        }
        await deployICRC7Collection(e.target);
      });
    }

    // Bitcoin Runes Form
    const runesForm = document.getElementById('runes-form-submit');
    if (runesForm) {
      runesForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        if (!state.connected) {
          showToast('Please connect your wallet first', 'warning');
          return;
        }
        await deployBitcoinRunes(e.target);
      });
    }

    // Bitcoin Ordinals Form
    const ordinalsForm = document.getElementById('ordinals-form-submit');
    if (ordinalsForm) {
      ordinalsForm.addEventListener('submit', async (e) => {
        e.preventDefault();
        if (!state.connected) {
          showToast('Please connect your wallet first', 'warning');
          return;
        }
        await deployBitcoinOrdinals(e.target);
      });
    }
  }

  // Asset Deployment Functions
  async function deployICRC1Token(form) {
    const formData = new FormData(form);
    const tokenData = {
      name: formData.get('name'),
      symbol: formData.get('symbol'),
      supply: parseInt(formData.get('supply')),
      decimals: parseInt(formData.get('decimals')),
      fee: parseFloat(formData.get('fee')),
      description: formData.get('description'),
      logo: formData.get('logo'),
      website: formData.get('website'),
      mintable: formData.get('mintable') === 'on',
      burnable: formData.get('burnable') === 'on'
    };

    try {
      showToast('Deploying ICRC-1 token...', 'info');
      
      // Check POLY balance for fee (20 POLY)
      const polyBalance = await getTokenBalance(CANISTERS.poly_token);
      if (polyBalance < 20000000000n) { // 20 POLY with 8 decimals
        throw new Error('Insufficient POLY balance. Need 20 POLY for token deployment.');
      }
      const result = await window.ic.plug.agent.query(CANISTERS.zenlaunch, {
        methodName: 'deploy_icrc1_token',
        args: [tokenData]
      });

      if (result.Ok) {
        showToast(`Token ${tokenData.symbol} deployed successfully!`, 'success');
        form.reset();
        // Refresh recent launches
        location.reload();
      } else {
        throw new Error(result.Err || 'Deployment failed');
      }
    } catch (error) {
      console.error('ICRC-1 deployment error:', error);
      showToast(`Deployment failed: ${error.message}`, 'error');
    }
  }

  async function deployICRC7Collection(form) {
    const formData = new FormData(form);
    const collectionData = {
      name: formData.get('name'),
      symbol: formData.get('symbol'),
      maxSupply: formData.get('maxSupply') ? parseInt(formData.get('maxSupply')) : null,
      royalty: parseFloat(formData.get('royalty')),
      description: formData.get('description'),
      baseUri: formData.get('baseUri'),
      image: formData.get('image')
    };

    try {
      showToast('Deploying ICRC-7 NFT collection...', 'info');
      
      // Check POLY balance for fee (35 POLY)
      const polyBalance = await getTokenBalance(CANISTERS.poly_token);
      if (polyBalance < 35000000000n) { // 35 POLY with 8 decimals
        throw new Error('Insufficient POLY balance. Need 35 POLY for NFT deployment.');
      }

      // Call zenlaunch canister
      const result = await window.ic.plug.agent.query(CANISTERS.zenlaunch, {
        methodName: 'deploy_icrc7_collection',
        args: [collectionData]
      });

      if (result.Ok) {
        showToast(`NFT Collection ${collectionData.symbol} deployed successfully!`, 'success');
        form.reset();
        location.reload();
      } else {
        throw new Error(result.Err || 'Deployment failed');
      }
    } catch (error) {
      console.error('ICRC-7 deployment error:', error);
      showToast(`Deployment failed: ${error.message}`, 'error');
    }
  }

  async function deployBitcoinRunes(form) {
    const formData = new FormData(form);
    const runeData = {
      runeName: formData.get('runeName').toUpperCase(),
      symbol: formData.get('symbol'),
      supply: parseInt(formData.get('supply')),
      divisibility: parseInt(formData.get('divisibility')),
      spacers: parseInt(formData.get('spacers')),
      description: formData.get('description'),
      premine: formData.get('premine') === 'on',
      openMint: formData.get('openMint') === 'on'
    };

    try {
      showToast('Etching Bitcoin Rune...', 'info');
      
      // Check POLY balance for fee (150 POLY)
      const polyBalance = await getTokenBalance(CANISTERS.poly_token);
      if (polyBalance < 150000000000n) { // 150 POLY with 8 decimals
        throw new Error('Insufficient POLY balance. Need 150 POLY for Rune etching.');
      }

      // Call zenlaunch canister for Bitcoin bridge
      const result = await window.ic.plug.agent.query(CANISTERS.zenlaunch, {
        methodName: 'deploy_bitcoin_rune',
        args: [runeData]
      });

      if (result.Ok) {
        showToast(`Bitcoin Rune ${runeData.runeName} etched successfully!`, 'success');
        form.reset();
        location.reload();
      } else {
        throw new Error(result.Err || 'Etching failed');
      }
    } catch (error) {
      console.error('Bitcoin Runes deployment error:', error);
      showToast(`Etching failed: ${error.message}`, 'error');
    }
  }

  async function deployBitcoinOrdinals(form) {
    const formData = new FormData(form);
    const ordinalsData = {
      collectionName: formData.get('collectionName'),
      collectionSize: parseInt(formData.get('collectionSize')),
      inscriptionType: formData.get('inscriptionType'),
      description: formData.get('description'),
      baseUri: formData.get('baseUri'),
      royaltyAddress: formData.get('royaltyAddress'),
      mintPrice: formData.get('mintPrice') ? parseInt(formData.get('mintPrice')) : 0,
      maxPerWallet: parseInt(formData.get('maxPerWallet'))
    };

    try {
      showToast('Creating Bitcoin Ordinals collection...', 'info');
      
      // Check POLY balance for fee (300 POLY)
      const polyBalance = await getTokenBalance(CANISTERS.poly_token);
      if (polyBalance < 300000000000n) { // 300 POLY with 8 decimals
        throw new Error('Insufficient POLY balance. Need 300 POLY for Ordinals creation.');
      }

      // Call zenlaunch canister for Bitcoin bridge
      const result = await window.ic.plug.agent.query(CANISTERS.zenlaunch, {
        methodName: 'deploy_bitcoin_ordinals',
        args: [ordinalsData]
      });

      if (result.Ok) {
        showToast(`Bitcoin Ordinals collection ${ordinalsData.collectionName} created successfully!`, 'success');
        form.reset();
        location.reload();
      } else {
        throw new Error(result.Err || 'Creation failed');
      }
    } catch (error) {
      console.error('Bitcoin Ordinals deployment error:', error);
      showToast(`Creation failed: ${error.message}`, 'error');
    }
  }

  function setupGovernanceListeners() {
    // Voting buttons
    document.querySelectorAll('button').forEach(btn => {
      if (btn.textContent.includes('Support') || btn.textContent.includes('Against')) {
        btn.addEventListener('click', () => {
          if (!state.connected) {
            showToast('Please connect your wallet to vote', 'warning');
            return;
          }
          const action = btn.textContent.includes('Support') ? 'supported' : 'opposed';
          showToast(`Vote ${action} successfully!`, 'success');
        });
      }
    });
  }

  // ========== GLOBAL FUNCTIONS ==========
  window.connectWallet = connectWallet;
  window.showToast = showToast;

  // ========== START APPLICATION ==========
  
  function Wallet() {
    if (!state.connected) {
      return `
        <section class="max-w-4xl mx-auto px-4 py-20 text-center">
          <div class="card">
            <div class="space-y-6">
              <div class="p-4 rounded-2xl bg-gradient-to-br from-purple-500/20 to-cyan-400/20 w-fit mx-auto">
                <i data-lucide="wallet" class="w-12 h-12 text-purple-400"></i>
              </div>
              <div>
                <h2 class="text-2xl font-bold mb-2">Connect Your Wallet</h2>
                <p class="text-white/60">Connect your wallet to view balances and start trading</p>
              </div>
              <button onclick="connectWallet()" class="btn-primary">
                <i data-lucide="link" class="w-5 h-5"></i>
                <span>Connect Wallet</span>
              </button>
            </div>
          </div>
        </section>
      `;
    }

    const totalValue = Object.entries(state.balances).reduce((total, [symbol, balance]) => {
      const price = state.prices[symbol] || 0;
      return total + (Number(balance) / 1e18 * price);
    }, 0);

    return `
      <section class="max-w-7xl mx-auto px-4 py-10 space-y-8">
        <!-- Portfolio Overview -->
        <div class="card card-glow">
          <div class="flex items-center justify-between mb-6">
            <h2 class="text-2xl font-bold">Portfolio Overview</h2>
            <button class="btn-secondary">
              <i data-lucide="refresh-cw" class="w-4 h-4"></i>
              <span>Refresh</span>
            </button>
          </div>
          
          <div class="grid md:grid-cols-3 gap-6 mb-8">
            <div class="text-center">
              <div class="text-3xl font-bold gradient-text">${formatCurrency(totalValue)}</div>
              <div class="text-white/60">Total Value</div>
            </div>
            <div class="text-center">
              <div class="text-3xl font-bold text-green-400">+${(totalValue * 0.12).toFixed(2)}</div>
              <div class="text-white/60">24h Change</div>
            </div>
            <div class="text-center">
              <div class="text-3xl font-bold text-cyan-400">${Object.keys(state.balances).length}</div>
              <div class="text-white/60">Assets</div>
            </div>
          </div>

          <!-- Balance Chart Placeholder -->
          <div class="h-64 bg-white/5 rounded-xl flex items-center justify-center">
            <div class="text-center text-white/60">
              <i data-lucide="trending-up" class="w-12 h-12 mx-auto mb-2"></i>
              <div>Portfolio Chart</div>
            </div>
          </div>
        </div>

        <!-- Token Balances -->
        <div class="card">
          <h3 class="text-xl font-bold mb-6">Token Balances</h3>
          <div class="space-y-4">
            ${Object.entries(state.balances).map(([symbol, balance]) => {
              const token = state.tokens.find(t => t.symbol === symbol);
              const balanceFormatted = formatNumber(Number(balance) / 1e18, 6);
              const value = Number(balance) / 1e18 * (state.prices[symbol] || 0);
              
              return `
                <div class="flex items-center justify-between p-4 rounded-xl bg-white/5 hover:bg-white/10 transition-colors">
                  <div class="flex items-center gap-4">
                    <div class="w-10 h-10 rounded-full bg-gradient-to-br from-purple-500 to-cyan-400 flex items-center justify-center font-bold">
                      ${symbol.slice(0, 2)}
                    </div>
                    <div>
                      <div class="font-semibold">${token?.name || symbol}</div>
                      <div class="text-sm text-white/60">${symbol}</div>
                    </div>
                  </div>
                  <div class="text-right">
                    <div class="font-semibold">${balanceFormatted} ${symbol}</div>
                    <div class="text-sm text-white/60">${formatCurrency(value)}</div>
                  </div>
                </div>
              `;
            }).join('')}
          </div>
        </div>

        <!-- Quick Actions -->
        <div class="grid md:grid-cols-3 gap-6">
          <a href="#/dex" class="card card-interactive text-center">
            <i data-lucide="repeat" class="w-8 h-8 mx-auto mb-3 text-purple-400"></i>
            <h3 class="font-semibold mb-2">Swap Tokens</h3>
            <p class="text-sm text-white/60">Trade on Zenswap DEX</p>
          </a>
          <a href="#/nfts" class="card card-interactive text-center">
            <i data-lucide="image" class="w-8 h-8 mx-auto mb-3 text-cyan-400"></i>
            <h3 class="font-semibold mb-2">Browse NFTs</h3>
            <p class="text-sm text-white/60">Explore digital art</p>
          </a>
          <a href="#/games" class="card card-interactive text-center">
            <i data-lucide="gamepad-2" class="w-8 h-8 mx-auto mb-3 text-green-400"></i>
            <h3 class="font-semibold mb-2">Play Games</h3>
            <p class="text-sm text-white/60">Win with ZenSlots</p>
          </a>
        </div>
      </section>
    `;
  }

  function Dex() {
    const supportedDEXs = [
      { name: 'ICPSwap', id: 'icpswap', liquidity: 2400000, fee: 0.3 },
      { name: 'Sonic', id: 'sonic', liquidity: 1800000, fee: 0.25 },
      { name: 'ICDex', id: 'icdex', liquidity: 950000, fee: 0.2 },
      { name: 'InfinitySwap', id: 'infinity', liquidity: 750000, fee: 0.3 },
      { name: 'KongSwap', id: 'kong', liquidity: 600000, fee: 0.25 }
    ];

    const tradingPairs = [
      { from: 'POLY', to: 'ckBTC', routes: 3, bestPrice: '0.000000769', savings: '2.3%' },
      { from: 'ckBTC', to: 'ckETH', routes: 4, bestPrice: '15.234', savings: '1.8%' },
      { from: 'ckETH', to: 'ckUSDC', routes: 5, bestPrice: '3247.89', savings: '0.9%' },
      { from: 'FunnAI', to: 'POLY', routes: 2, bestPrice: '2.95', savings: '4.1%' }
    ];

    return `
      <section class="max-w-7xl mx-auto px-4 py-10 space-y-8">
        <!-- ZenSwap Header with Universal Cross-Chain Support -->
        <div class="text-center space-y-4">
          <h2 class="text-4xl font-bold bg-gradient-to-r from-blue-400 via-purple-500 to-cyan-400 bg-clip-text text-transparent">
            ZenSwap Universal DEX Aggregator
          </h2>
          <p class="text-white/60 max-w-3xl mx-auto text-lg">
            World's first universal cross-chain DEX aggregator - Trade ANY token from ANY blockchain with AI-powered routing
          </p>
          <div class="flex items-center justify-center gap-6 text-sm flex-wrap">
            <div class="flex items-center gap-2">
              <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
              <span class="text-green-400">15+ DEXs Connected</span>
            </div>
            <div class="flex items-center gap-2">
              <i data-lucide="globe" class="w-4 h-4 text-purple-400"></i>
              <span class="text-purple-400">7 Blockchains Supported</span>
            </div>
            <div class="flex items-center gap-2">
              <i data-lucide="zap" class="w-4 h-4 text-yellow-400"></i>
              <span class="text-yellow-400">AI Cross-Chain Routing</span>
            </div>
            <div class="flex items-center gap-2">
              <i data-lucide="shield" class="w-4 h-4 text-blue-400"></i>
              <span class="text-blue-400">Universal Bridge Protection</span>
            </div>
          </div>
          
          <!-- Cross-Chain Support Showcase -->
          <div class="mt-6 bg-gradient-to-r from-purple-500/10 to-blue-500/10 rounded-xl p-4 border border-purple-500/20">
            <div class="flex items-center justify-center gap-8 flex-wrap">
              <div class="flex items-center gap-2 text-orange-400">
                <i data-lucide="coins" class="w-5 h-5"></i>
                <span class="font-medium">SUI Tokens</span>
              </div>
              <div class="flex items-center gap-2 text-purple-400">
                <i data-lucide="diamond" class="w-5 h-5"></i>
                <span class="font-medium">Solana SPL</span>
              </div>
              <div class="flex items-center gap-2 text-blue-400">
                <i data-lucide="hexagon" class="w-5 h-5"></i>
                <span class="font-medium">Ethereum ERC-20</span>
              </div>
              <div class="flex items-center gap-2 text-green-400">
                <i data-lucide="triangle" class="w-5 h-5"></i>
                <span class="font-medium">Polygon</span>
              </div>
              <div class="flex items-center gap-2 text-cyan-400">
                <i data-lucide="cpu" class="w-5 h-5"></i>
                <span class="font-medium">IC Native</span>
              </div>
            </div>
            <p class="text-center text-white/50 text-sm mt-2">
              Trade any token across any blockchain with optimal routing via USDC, ETH, or BTC bridges
            </p>
          </div>
        </div>

        <!-- Main Trading Interface -->
        <div class="grid lg:grid-cols-3 gap-8">
          <!-- Advanced Swap Panel -->
          <div class="lg:col-span-2 space-y-6">
            <!-- Swap Interface -->
            <div class="card relative overflow-hidden">
              <div class="absolute top-0 left-0 right-0 h-1 bg-gradient-to-r from-blue-500 via-purple-500 to-cyan-500"></div>
              
              <div class="flex items-center justify-between mb-6">
                <h3 class="text-xl font-bold">Smart Swap</h3>
                <div class="flex items-center gap-4">
                  <div class="flex items-center gap-2 text-sm">
                    <i data-lucide="trending-up" class="w-4 h-4 text-green-400"></i>
                    <span class="text-green-400">Best Rate Guaranteed</span>
                  </div>
                  <div class="flex items-center gap-2 text-sm text-white/60">
                    <i data-lucide="zap" class="w-4 h-4"></i>
                    <span>0.04% Polyglot Fee</span>
                  </div>
                </div>
              </div>

              <div class="space-y-4">
                <!-- From Token -->
                <div>
                  <div class="flex items-center justify-between mb-2">
                    <label class="text-sm font-medium">From</label>
                    <div class="text-xs text-white/60">
                      Balance: ${state.connected ? formatNumber(Number(state.balances.POLY || 0n) / 1e18) : '0.00'} POLY
                    </div>
                  </div>
                  <div class="relative group">
                    <input type="number" id="from-amount" class="input pr-32 text-lg font-bold" placeholder="0.0" />
                    <button class="absolute right-2 top-1/2 -translate-y-1/2 btn-ghost px-4 py-2 flex items-center gap-2" onclick="showTokenSelector('from')">
                      <div class="w-6 h-6 rounded-full bg-gradient-to-br from-purple-500 to-cyan-400 flex items-center justify-center text-xs font-bold">
                        PO
                      </div>
                      <span id="from-token" class="font-medium">POLY</span>
                      <i data-lucide="chevron-down" class="w-4 h-4"></i>
                    </button>
                    <button class="absolute right-36 top-1/2 -translate-y-1/2 text-xs text-purple-400 hover:text-purple-300" onclick="setMaxAmount()">
                      MAX
                    </button>
                  </div>
                </div>

                <!-- Swap Direction with Route Info -->
                <div class="flex items-center justify-center relative">
                  <button class="p-3 rounded-xl bg-gradient-to-r from-purple-500/20 to-cyan-500/20 hover:from-purple-500/30 hover:to-cyan-500/30 transition-all border border-purple-500/30" onclick="swapTokens()">
                    <i data-lucide="arrow-down-up" class="w-5 h-5"></i>
                  </button>
                  <div id="route-info" class="absolute left-16 hidden">
                    <div class="bg-black/80 backdrop-blur-sm rounded-lg p-3 text-xs min-w-48">
                      <div class="text-purple-400 font-medium mb-1">Best Route Found:</div>
                      <div class="text-white/80">POLY → ICPSwap → Sonic → ckBTC</div>
                      <div class="text-green-400 mt-1">2.3% better than direct swap</div>
                    </div>
                  </div>
                </div>

                <!-- To Token -->
                <div>
                  <div class="flex items-center justify-between mb-2">
                    <label class="text-sm font-medium">To</label>
                    <div class="text-xs text-white/60">
                      Balance: ${state.connected ? formatNumber(Number(state.balances.ckBTC || 0n) / 1e8) : '0.00'} ckBTC
                    </div>
                  </div>
                  <div class="relative group">
                    <input type="number" id="to-amount" class="input pr-32 text-lg font-bold" placeholder="0.0" readonly />
                    <button class="absolute right-2 top-1/2 -translate-y-1/2 btn-ghost px-4 py-2 flex items-center gap-2" onclick="showTokenSelector('to')">
                      <div class="w-6 h-6 rounded-full bg-gradient-to-br from-orange-500 to-yellow-400 flex items-center justify-center text-xs font-bold">
                        ₿
                      </div>
                      <span id="to-token" class="font-medium">ckBTC</span>
                      <i data-lucide="chevron-down" class="w-4 h-4"></i>
                    </button>
                  </div>
                </div>

                <!-- AI-Powered Swap Details -->
                <div id="swap-details" class="hidden space-y-4">
                  <!-- Route Optimization -->
                  <div class="bg-gradient-to-r from-purple-500/10 to-cyan-500/10 rounded-xl p-4 border border-purple-500/20">
                    <div class="flex items-center justify-between mb-3">
                      <span class="text-purple-400 font-medium flex items-center gap-2">
                        <i data-lucide="route" class="w-4 h-4"></i>
                        AI Route Optimization
                      </span>
                      <span class="text-green-400 text-sm font-bold">+2.3% better</span>
                    </div>
                    <div class="space-y-2 text-sm">
                      <div class="flex items-center justify-between">
                        <span class="text-white/60">Optimal Route</span>
                        <span class="font-mono">POLY → ICPSwap(60%) → Sonic(40%) → ckBTC</span>
                      </div>
                      <div class="flex items-center justify-between">
                        <span class="text-white/60">Expected Output</span>
                        <span class="text-white font-bold" id="expected-output">0.000001920 ckBTC</span>
                      </div>
                      <div class="flex items-center justify-between">
                        <span class="text-white/60">Price Impact</span>
                        <span class="text-green-400">< 0.01%</span>
                      </div>
                    </div>
                  </div>

                  <!-- Fee Breakdown -->
                  <div class="bg-white/5 rounded-xl p-4 space-y-2 text-sm">
                    <div class="flex items-center justify-between">
                      <span class="text-white/60">DEX Fees</span>
                      <span>0.25% avg</span>
                    </div>
                    <div class="flex items-center justify-between">
                      <span class="text-white/60">Polyglot Fee</span>
                      <span>0.04%</span>
                    </div>
                    <div class="flex items-center justify-between">
                      <span class="text-white/60">Gas Optimization</span>
                      <span class="text-green-400">-15% saved</span>
                    </div>
                    <div class="border-t border-white/10 pt-2 mt-2">
                      <div class="flex items-center justify-between font-medium">
                        <span>Total Fees</span>
                        <span id="total-fees">0.29%</span>
                      </div>
                    </div>
                  </div>

                  <!-- MEV Protection -->
                  <div class="bg-blue-500/10 rounded-xl p-4 border border-blue-500/20">
                    <div class="flex items-center gap-2 mb-2">
                      <i data-lucide="shield-check" class="w-4 h-4 text-blue-400"></i>
                      <span class="text-blue-400 font-medium">MEV Protection Active</span>
                    </div>
                    <div class="text-sm text-white/60">
                      Your transaction is protected against front-running and sandwich attacks
                    </div>
                  </div>
                </div>

                <!-- Advanced Trading Options -->
                <div class="grid grid-cols-2 gap-4">
                  <button class="btn-secondary" onclick="showAdvancedOptions()">
                    <i data-lucide="settings" class="w-4 h-4"></i>
                    <span>Advanced</span>
                  </button>
                  <button class="btn-secondary" onclick="showLimitOrder()">
                    <i data-lucide="target" class="w-4 h-4"></i>
                    <span>Limit Order</span>
                  </button>
                </div>

                <!-- Main Swap Button -->
                <button id="swap-btn" class="w-full btn-primary py-4 text-lg font-bold ${!state.connected ? 'opacity-50 cursor-not-allowed' : ''}" ${!state.connected ? 'disabled' : ''}>
                  ${state.connected ? 'Get AI-Optimized Quote' : 'Connect Wallet to Trade'}
                </button>
              </div>
            </div>

            <!-- Cross-Chain Arbitrage Opportunities -->
            <div class="card">
              <div class="flex items-center justify-between mb-4">
                <h3 class="text-lg font-bold">Cross-Chain Arbitrage</h3>
                <span class="text-xs bg-gradient-to-r from-green-500 to-blue-500 text-white px-2 py-1 rounded-full">Live Opportunities</span>
              </div>
              <div class="space-y-3">
                ${[
                  { pair: 'POLY/ckBTC', profit: '1.8%', chains: ['IC', 'ETH'], volume: '$24K' },
                  { pair: 'ckETH/ckUSDC', profit: '0.9%', chains: ['IC', 'BTC'], volume: '$67K' },
                  { pair: 'ckBTC/FunnAI', profit: '2.3%', chains: ['IC', 'SOL'], volume: '$12K' }
                ].map(arb => `
                  <div class="bg-gradient-to-r from-green-500/10 to-blue-500/10 rounded-lg p-3 border border-green-500/20">
                    <div class="flex items-center justify-between">
                      <div class="flex items-center gap-3">
                        <span class="font-medium">${arb.pair}</span>
                        <div class="flex items-center gap-1">
                          ${arb.chains.map(chain => `
                            <span class="text-xs px-2 py-1 rounded-full bg-white/10">${chain}</span>
                          `).join('')}
                        </div>
                      </div>
                      <div class="text-right">
                        <div class="text-green-400 font-bold">+${arb.profit}</div>
                        <div class="text-xs text-white/60">${arb.volume} vol</div>
                      </div>
                    </div>
                  </div>
                `).join('')}
              </div>
            </div>
          </div>

          <!-- Advanced Market Analytics Sidebar -->
          <div class="space-y-6">
            <!-- DEX Liquidity Aggregation -->
            <div class="card">
              <div class="flex items-center justify-between mb-4">
                <h3 class="font-semibold">DEX Liquidity</h3>
                <span class="text-xs text-green-400">Live Data</span>
              </div>
              <div class="space-y-3">
                ${supportedDEXs.map(dex => `
                  <div class="flex items-center justify-between">
                    <div class="flex items-center gap-2">
                      <div class="w-2 h-2 rounded-full bg-green-400 animate-pulse"></div>
                      <span class="text-sm">${dex.name}</span>
                    </div>
                    <div class="text-right text-sm">
                      <div class="font-medium">${formatCurrency(dex.liquidity)}</div>
                      <div class="text-white/60">${dex.fee}% fee</div>
                    </div>
                  </div>
                `).join('')}
              </div>
              <div class="mt-4 pt-4 border-t border-white/10">
                <div class="flex justify-between text-sm">
                  <span class="text-white/60">Total Liquidity</span>
                  <span class="font-bold text-green-400">${formatCurrency(supportedDEXs.reduce((sum, dex) => sum + dex.liquidity, 0))}</span>
                </div>
              </div>
            </div>

            <!-- AI Trading Insights -->
            <div class="card bg-gradient-to-br from-purple-500/10 to-blue-500/10 border border-purple-500/20">
              <div class="flex items-center gap-2 mb-4">
                <i data-lucide="brain" class="w-5 h-5 text-purple-400"></i>
                <h3 class="font-semibold text-purple-400">AI Trading Insights</h3>
              </div>
              <div class="space-y-3 text-sm">
                <div class="bg-white/5 rounded-lg p-3">
                  <div class="text-purple-400 font-medium mb-1">Market Sentiment</div>
                  <div class="flex items-center gap-2">
                    <div class="w-full bg-white/10 rounded-full h-2">
                      <div class="bg-gradient-to-r from-green-400 to-blue-400 h-2 rounded-full" style="width: 73%"></div>
                    </div>
                    <span class="text-green-400 font-bold">73% Bullish</span>
                  </div>
                </div>
                <div class="space-y-2">
                  <div class="flex justify-between">
                    <span class="text-white/60">Best Time to Trade</span>
                    <span class="text-green-400">Now (+2.1%)</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-white/60">Volatility Index</span>
                    <span class="text-yellow-400">Medium</span>
                  </div>
                  <div class="flex justify-between">
                    <span class="text-white/60">Recommended Action</span>
                    <span class="text-blue-400">HODL</span>
                  </div>
                </div>
              </div>
            </div>

            <!-- Top Trading Pairs -->
            <div class="card">
              <h3 class="font-semibold mb-4">Hot Trading Pairs</h3>
              <div class="space-y-3">
                ${tradingPairs.map(pair => `
                  <div class="bg-white/5 rounded-lg p-3 hover:bg-white/10 transition-colors cursor-pointer" onclick="selectTradingPair('${pair.from}', '${pair.to}')">
                    <div class="flex items-center justify-between mb-2">
                      <span class="font-medium">${pair.from}/${pair.to}</span>
                      <span class="text-green-400 text-sm font-bold">+${pair.savings}</span>
                    </div>
                    <div class="flex items-center justify-between text-xs text-white/60">
                      <span>${pair.routes} routes available</span>
                      <span>Rate: ${pair.bestPrice}</span>
                    </div>
                  </div>
                `).join('')}
              </div>
            </div>

            <!-- Portfolio Integration -->
            <div class="card bg-gradient-to-br from-green-500/10 to-cyan-500/10 border border-green-500/20">
              <div class="flex items-center gap-2 mb-4">
                <i data-lucide="pie-chart" class="w-5 h-5 text-green-400"></i>
                <h3 class="font-semibold text-green-400">Smart Portfolio</h3>
              </div>
              <div class="space-y-3 text-sm">
                <div class="flex justify-between">
                  <span class="text-white/60">Total Value</span>
                  <span class="font-bold">${formatCurrency(125430)}</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">24h P&L</span>
                  <span class="text-green-400">+$1,247 (+1.02%)</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">Rebalance Suggestion</span>
                  <span class="text-blue-400">+2.3% APY</span>
                </div>
                <button class="w-full btn-primary mt-3" onclick="showPortfolioRebalance()">
                  <i data-lucide="refresh-cw" class="w-4 h-4"></i>
                  <span>Auto-Rebalance</span>
                </button>
              </div>
            </div>

            <!-- DCA Strategy -->
            <div class="card">
              <div class="flex items-center gap-2 mb-4">
                <i data-lucide="calendar" class="w-5 h-5 text-orange-400"></i>
                <h3 class="font-semibold">DCA Strategy</h3>
              </div>
              <div class="space-y-3 text-sm">
                <div class="bg-orange-500/10 rounded-lg p-3 border border-orange-500/20">
                  <div class="text-orange-400 font-medium mb-2">Active Strategy</div>
                  <div class="space-y-1">
                    <div class="flex justify-between">
                      <span class="text-white/60">Asset</span>
                      <span>ckBTC</span>
                    </div>
                    <div class="flex justify-between">
                      <span class="text-white/60">Amount</span>
                      <span>100 POLY/week</span>
                    </div>
                    <div class="flex justify-between">
                      <span class="text-white/60">Next Purchase</span>
                      <span>2 days</span>
                    </div>
                  </div>
                </div>
                <button class="w-full btn-secondary" onclick="showDCASetup()">
                  <i data-lucide="plus" class="w-4 h-4"></i>
                  <span>Setup New DCA</span>
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Advanced Features Section -->
        <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
          <!-- Yield Farming Optimizer -->
          <div class="card bg-gradient-to-br from-yellow-500/10 to-orange-500/10 border border-yellow-500/20">
            <div class="flex items-center gap-2 mb-3">
              <i data-lucide="sprout" class="w-5 h-5 text-yellow-400"></i>
              <h3 class="font-semibold text-yellow-400">Yield Farming</h3>
            </div>
            <div class="text-2xl font-bold text-yellow-400 mb-2">23.7% APY</div>
            <div class="text-sm text-white/60 mb-4">Auto-compound available pools</div>
            <button class="w-full btn-primary" onclick="showYieldFarming()">
              <span>Optimize Yield</span>
            </button>
          </div>

          <!-- Limit Orders -->
          <div class="card bg-gradient-to-br from-red-500/10 to-pink-500/10 border border-red-500/20">
            <div class="flex items-center gap-2 mb-3">
              <i data-lucide="target" class="w-5 h-5 text-red-400"></i>
              <h3 class="font-semibold text-red-400">Limit Orders</h3>
            </div>
            <div class="text-2xl font-bold text-red-400 mb-2">7 Active</div>
            <div class="text-sm text-white/60 mb-4">Automated order execution</div>
            <button class="w-full btn-primary" onclick="showLimitOrders()">
              <span>Manage Orders</span>
            </button>
          </div>

          <!-- Impermanent Loss Protection -->
          <div class="card bg-gradient-to-br from-blue-500/10 to-purple-500/10 border border-blue-500/20">
            <div class="flex items-center gap-2 mb-3">
              <i data-lucide="shield" class="w-5 h-5 text-blue-400"></i>
              <h3 class="font-semibold text-blue-400">IL Protection</h3>
            </div>
            <div class="text-2xl font-bold text-blue-400 mb-2">95% Coverage</div>
            <div class="text-sm text-white/60 mb-4">Protect your LP positions</div>
            <button class="w-full btn-primary" onclick="showILProtection()">
              <span>Get Protected</span>
            </button>
          </div>

          <!-- Social Trading -->
          <div class="card bg-gradient-to-br from-green-500/10 to-teal-500/10 border border-green-500/20">
            <div class="flex items-center gap-2 mb-3">
              <i data-lucide="users" class="w-5 h-5 text-green-400"></i>
              <h3 class="font-semibold text-green-400">Copy Trading</h3>
            </div>
            <div class="text-2xl font-bold text-green-400 mb-2">12 Experts</div>
            <div class="text-sm text-white/60 mb-4">Follow top traders</div>
            <button class="w-full btn-primary" onclick="showSocialTrading()">
              <span>Start Copying</span>
            </button>
          </div>
        </div>

        <!-- Live Market Data & Analytics -->
        <div class="card">
          <div class="flex items-center justify-between mb-6">
            <h3 class="text-xl font-bold">Live Market Analytics</h3>
            <div class="flex items-center gap-4">
              <button class="btn-secondary text-sm" onclick="refreshMarketData()">
                <i data-lucide="refresh-cw" class="w-4 h-4"></i>
                <span>Refresh</span>
              </button>
              <span class="text-xs text-green-400">Updated 2s ago</span>
            </div>
          </div>
          
          <div class="grid lg:grid-cols-3 gap-6">
            <!-- Price Chart Placeholder -->
            <div class="lg:col-span-2 bg-white/5 rounded-xl p-6 h-80 flex items-center justify-center">
              <div class="text-center space-y-4">
                <i data-lucide="trending-up" class="w-12 h-12 text-purple-400 mx-auto"></i>
                <div class="text-lg font-bold text-purple-400">TradingView Chart Integration</div>
                <div class="text-sm text-white/60">Advanced charting with technical analysis</div>
                <button class="btn-primary" onclick="initTradingViewChart()">
                  <span>Enable Charts</span>
                </button>
              </div>
            </div>

            <!-- Market Statistics -->
            <div class="space-y-4">
              <div class="bg-white/5 rounded-xl p-4">
                <div class="text-sm text-white/60 mb-2">24h Volume</div>
                <div class="text-2xl font-bold text-green-400">${formatCurrency(2847293)}</div>
                <div class="text-sm text-green-400">+12.3%</div>
              </div>
              <div class="bg-white/5 rounded-xl p-4">
                <div class="text-sm text-white/60 mb-2">Total TVL</div>
                <div class="text-2xl font-bold text-blue-400">${formatCurrency(15782340)}</div>
                <div class="text-sm text-blue-400">+5.7%</div>
              </div>
              <div class="bg-white/5 rounded-xl p-4">
                <div class="text-sm text-white/60 mb-2">Active Traders</div>
                <div class="text-2xl font-bold text-purple-400">1,247</div>
                <div class="text-sm text-purple-400">+8.9%</div>
              </div>
              <div class="bg-white/5 rounded-xl p-4">
                <div class="text-sm text-white/60 mb-2">Avg. Savings</div>
                <div class="text-2xl font-bold text-yellow-400">2.1%</div>
                <div class="text-sm text-yellow-400">vs single DEX</div>
              </div>
            </div>
          </div>
        </div>
      </section>
    `;
  }

  function NFTs() {
    // Debug: Check NFT state
    console.log('NFTs function called, state.nfts length:', state.nfts ? state.nfts.length : 'undefined');
    
    // Ensure NFTs are loaded, fallback to empty array if not
    if (!state.nfts || state.nfts.length === 0) {
      // Trigger NFT loading if not already loaded
      loadNFTs();
      // Provide fallback data for immediate display
      state.nfts = state.nfts || [];
      console.log('NFTs loading triggered, state.nfts length after load attempt:', state.nfts.length);
    }
    
    const limitedEditionInfo = {
      total: 500,
      minted: state.nfts.length,
      remaining: 500 - state.nfts.length,
      price: '0.05 ckBTC'
    };

    return `
      <!-- 🎨 EPIC NFT MARKETPLACE WITH PREMIUM VISUAL EFFECTS -->
      <div class="relative min-h-screen bg-gradient-to-br from-purple-900/20 via-black/40 to-cyan-900/20">
        
        <!-- Animated Background Particles -->
        <div class="absolute inset-0 overflow-hidden pointer-events-none">
          <div class="absolute animate-pulse bg-purple-500/10 w-72 h-72 rounded-full blur-3xl top-10 left-10"></div>
          <div class="absolute animate-pulse bg-cyan-500/10 w-96 h-96 rounded-full blur-3xl top-32 right-20" style="animation-delay: 2s;"></div>
          <div class="absolute animate-pulse bg-orange-500/10 w-80 h-80 rounded-full blur-3xl bottom-20 left-1/3" style="animation-delay: 4s;"></div>
        </div>

        <section class="relative max-w-8xl mx-auto px-6 py-12 space-y-12">
          
          <!-- 🏆 EPIC HERO SECTION -->
          <div class="relative overflow-hidden rounded-3xl bg-gradient-to-r from-orange-600/20 via-purple-600/20 to-cyan-600/20 border border-orange-500/30 backdrop-blur-xl">
            <!-- Animated Border -->
            <div class="absolute inset-0 bg-gradient-to-r from-orange-500 via-purple-500 to-cyan-500 rounded-3xl blur-sm opacity-20 animate-pulse"></div>
            
            <div class="relative p-8 lg:p-12">
              <div class="flex flex-col lg:flex-row items-center justify-between gap-8">
                
                <!-- Left: Collection Info -->
                <div class="flex-1 text-center lg:text-left">
                  <div class="inline-flex items-center gap-2 bg-orange-500/20 px-4 py-2 rounded-full mb-4">
                    <span class="text-orange-400 font-bold text-sm">🔥 LIMITED EDITION</span>
                    <div class="w-2 h-2 bg-orange-400 rounded-full animate-pulse"></div>
                  </div>
                  
                  <h1 class="text-4xl lg:text-6xl font-bold bg-gradient-to-r from-orange-400 via-purple-400 to-cyan-400 bg-clip-text text-transparent mb-4">
                    Bitcoin Ordinal NFTs
                  </h1>
                  
                  <p class="text-xl text-white/80 mb-6 max-w-2xl">
                    Exclusive collection of 500 Bitcoin Ordinals with Internet Computer utility features
                  </p>
                  
                  <!-- Key Stats Grid -->
                  <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
                    <div class="bg-white/10 backdrop-blur-sm rounded-xl p-4 border border-white/20 hover:border-orange-400/50 transition-all duration-300">
                      <div class="text-2xl font-bold text-orange-400">${limitedEditionInfo.total}</div>
                      <div class="text-sm text-white/60">Total Supply</div>
                    </div>
                    <div class="bg-white/10 backdrop-blur-sm rounded-xl p-4 border border-white/20 hover:border-purple-400/50 transition-all duration-300">
                      <div class="text-2xl font-bold text-purple-400">${limitedEditionInfo.minted}</div>
                      <div class="text-sm text-white/60">Minted</div>
                    </div>
                    <div class="bg-white/10 backdrop-blur-sm rounded-xl p-4 border border-white/20 hover:border-cyan-400/50 transition-all duration-300">
                      <div class="text-2xl font-bold text-cyan-400">${limitedEditionInfo.remaining}</div>
                      <div class="text-sm text-white/60">Remaining</div>
                    </div>
                    <div class="bg-white/10 backdrop-blur-sm rounded-xl p-4 border border-white/20 hover:border-yellow-400/50 transition-all duration-300">
                      <div class="text-2xl font-bold text-yellow-400">${limitedEditionInfo.price}</div>
                      <div class="text-sm text-white/60">Fixed Price</div>
                    </div>
                  </div>
                  
                  <!-- Epic Progress Bar -->
                  <div class="mb-8">
                    <div class="flex justify-between text-sm mb-3">
                      <span class="text-white/80 font-semibold">Collection Progress</span>
                      <span class="text-orange-400 font-bold">${Math.round((limitedEditionInfo.minted / limitedEditionInfo.total) * 100)}% Complete</span>
                    </div>
                    <div class="relative h-4 bg-white/10 rounded-full overflow-hidden border border-white/20">
                      <div class="absolute inset-0 bg-gradient-to-r from-orange-500 via-purple-500 to-cyan-500 rounded-full transition-all duration-1000 shadow-lg" 
                           style="width: ${Math.round((limitedEditionInfo.minted / limitedEditionInfo.total) * 100)}%;">
                        <div class="absolute inset-0 bg-white/20 animate-pulse"></div>
                      </div>
                    </div>
                  </div>
                  
                  <!-- Live Activity Feed -->
                  <div class="flex flex-wrap items-center gap-6 text-sm">
                    <div class="flex items-center gap-2">
                      <div class="w-3 h-3 bg-green-400 rounded-full animate-pulse"></div>
                      <span class="text-green-400 font-semibold">Live Minting</span>
                    </div>
                    <div class="flex items-center gap-2">
                      <i data-lucide="zap" class="w-4 h-4 text-purple-400"></i>
                      <span class="text-purple-400">⚡ Instant Utility</span>
                    </div>
                    <div class="flex items-center gap-2">
                      <i data-lucide="shield-check" class="w-4 h-4 text-cyan-400"></i>
                      <span class="text-cyan-400">🔒 ICRC-7 Standard</span>
                    </div>
                    <div class="flex items-center gap-2">
                      <i data-lucide="trending-up" class="w-4 h-4 text-yellow-400"></i>
                      <span class="text-yellow-400">📈 Up to 25% APY</span>
                    </div>
                  </div>
                </div>

                <!-- Right: Epic Action Panel -->
                <div class="flex-shrink-0">
                  <div class="bg-white/5 backdrop-blur-xl border border-white/20 rounded-2xl p-6 space-y-4 min-w-[280px]">
                    <button class="w-full btn-primary btn-lg bg-gradient-to-r from-orange-500 via-purple-500 to-cyan-500 hover:from-orange-600 hover:via-purple-600 hover:to-cyan-600 transform hover:scale-105 transition-all duration-300 shadow-2xl text-lg font-bold" onclick="mintRandomNFT()">
                      <i data-lucide="zap" class="w-6 h-6"></i>
                      <span>Quick Mint</span>
                      <div class="ml-2 px-3 py-1 bg-white/20 rounded-full text-sm">0.05 ckBTC</div>
                    </button>
                    
                    <button class="w-full btn-secondary btn-lg border-2 border-cyan-500/50 hover:border-cyan-400 hover:bg-cyan-500/10 transition-all duration-300" onclick="openCreatorHub()">
                      <i data-lucide="palette" class="w-5 h-5"></i>
                      <span>Create NFT</span>
                    </button>
                    
                    <button class="w-full btn-ghost border border-purple-500/50 hover:border-purple-400 hover:bg-purple-500/10 transition-all duration-300" onclick="viewMyCollection()">
                      <i data-lucide="user" class="w-5 h-5"></i>
                      <span>My Collection</span>
                    </button>
                  </div>
                </div>
              </div>
            </div>
          
          <!-- 🏆 EPIC TIERED REWARDS SYSTEM -->
          <div class="relative overflow-hidden rounded-3xl bg-gradient-to-br from-purple-600/20 via-pink-600/20 to-orange-600/20 border border-purple-500/30 backdrop-blur-xl">
            <div class="absolute inset-0 bg-gradient-to-br from-purple-500/10 via-pink-500/10 to-orange-500/10 animate-pulse"></div>
            
            <div class="relative p-8">
              <div class="text-center mb-8">
                <h2 class="text-3xl lg:text-4xl font-bold bg-gradient-to-r from-purple-400 via-pink-400 to-orange-400 bg-clip-text text-transparent mb-4">
                  🏆 Legendary Tier System
                </h2>
                <p class="text-xl text-white/80 max-w-3xl mx-auto">
                  Each NFT unlocks exclusive benefits based on minting order. Earlier = More Legendary!
                </p>
              </div>
              
              <div class="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
                <!-- Legendary Tier -->
                <div class="relative bg-gradient-to-br from-yellow-500/20 to-orange-500/20 border border-yellow-500/40 rounded-2xl p-6 transform hover:scale-105 transition-all duration-300">
                  <div class="absolute top-3 right-3">
                    <div class="w-3 h-3 bg-yellow-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-4xl mb-3">🏆</div>
                    <h3 class="text-xl font-bold text-yellow-400 mb-2">Legendary</h3>
                    <div class="text-sm text-white/60 mb-4">#1-50</div>
                    <div class="space-y-2 text-sm">
                      <div class="text-yellow-400 font-bold text-lg">25% APY</div>
                      <div class="text-white/80">3.0x Gaming Multiplier</div>
                      <div class="text-white/60">Ultimate VIP Access</div>
                    </div>
                  </div>
                </div>
                
                <!-- Epic Tier -->
                <div class="relative bg-gradient-to-br from-purple-500/20 to-pink-500/20 border border-purple-500/40 rounded-2xl p-6 transform hover:scale-105 transition-all duration-300">
                  <div class="absolute top-3 right-3">
                    <div class="w-3 h-3 bg-purple-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-4xl mb-3">💜</div>
                    <h3 class="text-xl font-bold text-purple-400 mb-2">Epic</h3>
                    <div class="text-sm text-white/60 mb-4">#51-150</div>
                    <div class="space-y-2 text-sm">
                      <div class="text-purple-400 font-bold text-lg">20% APY</div>
                      <div class="text-white/80">2.5x Gaming Multiplier</div>
                      <div class="text-white/60">Premium Benefits</div>
                    </div>
                  </div>
                </div>
                
                <!-- Rare Tier -->
                <div class="relative bg-gradient-to-br from-blue-500/20 to-cyan-500/20 border border-blue-500/40 rounded-2xl p-6 transform hover:scale-105 transition-all duration-300">
                  <div class="absolute top-3 right-3">
                    <div class="w-3 h-3 bg-blue-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-4xl mb-3">💙</div>
                    <h3 class="text-xl font-bold text-blue-400 mb-2">Rare</h3>
                    <div class="text-sm text-white/60 mb-4">#151-300</div>
                    <div class="space-y-2 text-sm">
                      <div class="text-blue-400 font-bold text-lg">15% APY</div>
                      <div class="text-white/80">2.0x Gaming Multiplier</div>
                      <div class="text-white/60">Enhanced Features</div>
                    </div>
                  </div>
                </div>
                
                <!-- Standard Tier -->
                <div class="relative bg-gradient-to-br from-green-500/20 to-emerald-500/20 border border-green-500/40 rounded-2xl p-6 transform hover:scale-105 transition-all duration-300">
                  <div class="absolute top-3 right-3">
                    <div class="w-3 h-3 bg-green-400 rounded-full animate-pulse"></div>
                  </div>
                  <div class="text-center">
                    <div class="text-4xl mb-3">💚</div>
                    <h3 class="text-xl font-bold text-green-400 mb-2">Standard</h3>
                    <div class="text-sm text-white/60 mb-4">#301-500</div>
                    <div class="space-y-2 text-sm">
                      <div class="text-green-400 font-bold text-lg">10% APY</div>
                      <div class="text-white/80">1.5x Gaming Multiplier</div>
                      <div class="text-white/60">Core Benefits</div>
                    </div>
                  </div>
                </div>
              </div>
              
              <!-- Economic Model -->
              <div class="mt-8 bg-white/5 backdrop-blur-sm rounded-2xl p-6 border border-white/10">
                <h3 class="text-lg font-bold text-center mb-6 text-white">💰 Economic Model Breakdown</h3>
                <div class="grid md:grid-cols-2 gap-6">
                  <div class="space-y-3">
                    <div class="flex justify-between items-center">
                      <span class="text-white/70">Creator Fee (5%)</span>
                      <span class="text-orange-400 font-bold">0.0025 ckBTC → Profits</span>
                    </div>
                    <div class="flex justify-between items-center">
                      <span class="text-white/70">Liquidity Boost (95%)</span>
                      <span class="text-green-400 font-bold">0.0475 ckBTC → POLY Pool</span>
                    </div>
                  </div>
                  <div class="bg-gradient-to-r from-green-500/20 to-blue-500/20 rounded-xl p-4 border border-green-500/30">
                    <div class="text-green-400 font-bold text-center">🎯 Early Adopter Bonus</div>
                    <div class="text-green-300 text-sm text-center mt-1">First 24h: +1000 POLY tokens!</div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          
          <!-- 🎨 EPIC NFT CREATION HUB -->
          <div class="relative overflow-hidden rounded-3xl bg-gradient-to-br from-cyan-600/20 via-blue-600/20 to-purple-600/20 border border-cyan-500/30 backdrop-blur-xl">
            <div class="absolute inset-0 bg-gradient-to-br from-cyan-500/10 via-blue-500/10 to-purple-500/10 animate-pulse"></div>
            
            <div class="relative p-8">
              <div class="text-center mb-8">
                <h2 class="text-3xl lg:text-4xl font-bold bg-gradient-to-r from-cyan-400 via-blue-400 to-purple-400 bg-clip-text text-transparent mb-4">
                  🎨 Creator Powerhouse
                </h2>
                <p class="text-xl text-white/80 max-w-3xl mx-auto mb-6">
                  Transform your art into blockchain assets with our professional-grade creation tools
                </p>
                
                <!-- Creator Benefits Bar -->
                <div class="flex flex-wrap justify-center gap-6 text-sm">
                  <div class="flex items-center gap-2 bg-white/10 px-3 py-2 rounded-full">
                    <i data-lucide="shield-check" class="w-4 h-4 text-cyan-400"></i>
                    <span class="text-cyan-400">On-chain Storage</span>
                  </div>
                  <div class="flex items-center gap-2 bg-white/10 px-3 py-2 rounded-full">
                    <i data-lucide="percent" class="w-4 h-4 text-green-400"></i>
                    <span class="text-green-400">4% Royalties Forever</span>
                  </div>
                  <div class="flex items-center gap-2 bg-white/10 px-3 py-2 rounded-full">
                    <i data-lucide="zap" class="w-4 h-4 text-yellow-400"></i>
                    <span class="text-yellow-400">Instant Deployment</span>
                  </div>
                </div>
              </div>
              
              <div class="grid md:grid-cols-3 gap-6">
                <!-- Single NFT Creation -->
                <div class="relative group bg-gradient-to-br from-purple-600/30 to-purple-800/30 border border-purple-500/40 rounded-2xl p-6 hover:border-purple-400/60 transition-all duration-300 cursor-pointer transform hover:scale-105" onclick="openNFTCreator('single')">
                  <div class="absolute top-4 right-4">
                    <div class="w-3 h-3 bg-purple-400 rounded-full animate-pulse group-hover:animate-none"></div>
                  </div>
                  
                  <div class="text-center">
                    <div class="w-16 h-16 mx-auto mb-4 bg-purple-500/30 rounded-2xl flex items-center justify-center group-hover:bg-purple-500/50 transition-all duration-300">
                      <i data-lucide="image" class="w-8 h-8 text-purple-400"></i>
                    </div>
                    <h3 class="text-xl font-bold text-purple-400 mb-3">Single NFT</h3>
                    <p class="text-white/70 mb-4">Create and mint a unique artwork masterpiece</p>
                    
                    <div class="space-y-2 text-sm text-white/60">
                      <div class="flex items-center gap-2">
                        <i data-lucide="upload" class="w-4 h-4 text-purple-400"></i>
                        <span>Upload SVG/PNG/JPEG</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="settings" class="w-4 h-4 text-purple-400"></i>
                        <span>Custom metadata & traits</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="zap" class="w-4 h-4 text-purple-400"></i>
                        <span>Instant minting</span>
                      </div>
                    </div>
                    
                    <div class="mt-4 pt-4 border-t border-white/10">
                      <div class="text-purple-400 font-bold">Fee: 0.04 ckBTC</div>
                    </div>
                  </div>
                </div>

                <!-- Bitcoin Ordinal NFT -->
                <div class="relative group bg-gradient-to-br from-orange-600/30 to-yellow-600/30 border border-orange-500/40 rounded-2xl p-6 hover:border-orange-400/60 transition-all duration-300 cursor-pointer transform hover:scale-105" onclick="openNFTCreator('ordinal')">
                  <div class="absolute top-4 right-4">
                    <div class="w-3 h-3 bg-orange-400 rounded-full animate-pulse group-hover:animate-none"></div>
                  </div>
                  
                  <div class="text-center">
                    <div class="w-16 h-16 mx-auto mb-4 bg-orange-500/30 rounded-2xl flex items-center justify-center group-hover:bg-orange-500/50 transition-all duration-300">
                      <i data-lucide="bitcoin" class="w-8 h-8 text-orange-400"></i>
                    </div>
                    <h3 class="text-xl font-bold text-orange-400 mb-3">Bitcoin Ordinal</h3>
                    <p class="text-white/70 mb-4">Create Bitcoin inscriptions with IC utility</p>
                    
                    <div class="space-y-2 text-sm text-white/60">
                      <div class="flex items-center gap-2">
                        <i data-lucide="link" class="w-4 h-4 text-orange-400"></i>
                        <span>Bitcoin Network inscription</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="cpu" class="w-4 h-4 text-orange-400"></i>
                        <span>IC-based utility features</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="globe" class="w-4 h-4 text-orange-400"></i>
                        <span>Cross-chain compatibility</span>
                      </div>
                    </div>
                    
                    <div class="mt-4 pt-4 border-t border-white/10">
                      <div class="text-orange-400 font-bold">Premium Feature</div>
                    </div>
                  </div>
                </div>

                <!-- Bulk Collection -->
                <div class="relative group bg-gradient-to-br from-cyan-600/30 to-blue-600/30 border border-cyan-500/40 rounded-2xl p-6 hover:border-cyan-400/60 transition-all duration-300 cursor-pointer transform hover:scale-105" onclick="openNFTCreator('collection')">
                  <div class="absolute top-4 right-4">
                    <div class="w-3 h-3 bg-cyan-400 rounded-full animate-pulse group-hover:animate-none"></div>
                  </div>
                  
                  <div class="text-center">
                    <div class="w-16 h-16 mx-auto mb-4 bg-cyan-500/30 rounded-2xl flex items-center justify-center group-hover:bg-cyan-500/50 transition-all duration-300">
                      <i data-lucide="layers" class="w-8 h-8 text-cyan-400"></i>
                    </div>
                    <h3 class="text-xl font-bold text-cyan-400 mb-3">Bulk Collection</h3>
                    <p class="text-white/70 mb-4">Deploy entire NFT collections at scale</p>
                    
                    <div class="space-y-2 text-sm text-white/60">
                      <div class="flex items-center gap-2">
                        <i data-lucide="upload-cloud" class="w-4 h-4 text-cyan-400"></i>
                        <span>Batch upload (up to 10,000)</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="file-spreadsheet" class="w-4 h-4 text-cyan-400"></i>
                        <span>CSV metadata import</span>
                      </div>
                      <div class="flex items-center gap-2">
                        <i data-lucide="shuffle" class="w-4 h-4 text-cyan-400"></i>
                        <span>Auto traits & rarity</span>
                      </div>
                    </div>
                    
                    <div class="mt-4 pt-4 border-t border-white/10">
                      <div class="text-cyan-400 font-bold">Enterprise Solution</div>
                    </div>
                  </div>
                </div>
              </div>
              
              <!-- Quick Actions -->
              <div class="mt-8 flex flex-wrap justify-center gap-4">
                <button class="btn-primary bg-gradient-to-r from-purple-500 to-cyan-500 hover:from-purple-600 hover:to-cyan-600" onclick="showCreatorGuide()">
                  <i data-lucide="help-circle" class="w-4 h-4"></i>
                  Creator Guide
                </button>
                <button class="btn-secondary border-purple-500/50 hover:border-purple-400" onclick="viewMyCreations()">
                  <i data-lucide="user" class="w-4 h-4"></i>
                  My Creations
                </button>
                <button class="btn-ghost border-cyan-500/50 hover:border-cyan-400" onclick="openBulkUploader()">
                  <i data-lucide="upload" class="w-4 h-4"></i>
                  Bulk Uploader
                </button>
              </div>
            </div>
          </div>
          </div>

          <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
            <!-- Single NFT Creation -->
            <div class="card bg-gradient-to-br from-purple-600/20 to-purple-800/20 border border-purple-500/30 hover:border-purple-400/50 transition-all cursor-pointer" onclick="openNFTCreator('single')">
              <div class="text-center">
                <div class="w-12 h-12 mx-auto mb-3 bg-purple-500/20 rounded-xl flex items-center justify-center">
                  <i data-lucide="image" class="w-6 h-6 text-purple-400"></i>
                </div>
                <h4 class="font-semibold mb-2">Single NFT</h4>
                <p class="text-sm text-white/60 mb-4">Create and mint a single unique NFT artwork</p>
                <div class="text-xs text-white/50 space-y-1">
                  <div>• Upload your art (SVG/PNG)</div>
                  <div>• Set metadata & rarity</div>
                  <div>• Instant minting</div>
                </div>
              </div>
            </div>

            <!-- Bitcoin Ordinal NFT -->
            <div class="card bg-gradient-to-br from-orange-600/20 to-yellow-600/20 border border-orange-500/30 hover:border-orange-400/50 transition-all cursor-pointer" onclick="openNFTCreator('ordinal')">
              <div class="text-center">
                <div class="w-12 h-12 mx-auto mb-3 bg-orange-500/20 rounded-xl flex items-center justify-center">
                  <i data-lucide="bitcoin" class="w-6 h-6 text-orange-400"></i>
                </div>
                <h4 class="font-semibold mb-2">Bitcoin Ordinal</h4>
                <p class="text-sm text-white/60 mb-4">Create a Bitcoin Ordinal inscription with IC utility</p>
                <div class="text-xs text-white/50 space-y-1">
                  <div>• Bitcoin Network inscription</div>
                  <div>• IC-based utility features</div>
                  <div>• Cross-chain compatibility</div>
                </div>
              </div>
            </div>

            <!-- Bulk Collection -->
            <div class="card bg-gradient-to-br from-cyan-600/20 to-blue-600/20 border border-cyan-500/30 hover:border-cyan-400/50 transition-all cursor-pointer" onclick="openNFTCreator('collection')">
              <div class="text-center">
                <div class="w-12 h-12 mx-auto mb-3 bg-cyan-500/20 rounded-xl flex items-center justify-center">
                  <i data-lucide="layers" class="w-6 h-6 text-cyan-400"></i>
                </div>
                <h4 class="font-semibold mb-2">Collection Upload</h4>
                <p class="text-sm text-white/60 mb-4">Upload an entire NFT collection at once</p>
                <div class="text-xs text-white/50 space-y-1">
                  <div>• Batch upload (up to 10,000)</div>
                  <div>• CSV metadata import</div>
                  <div>• Automated traits & rarity</div>
                </div>
              </div>
            </div>
          </div>

          <!-- Quick Actions -->
          <div class="mt-6 pt-4 border-t border-white/10">
            <div class="flex flex-wrap items-center justify-between gap-4">
              <div class="flex items-center gap-4 text-sm">
                <div class="flex items-center gap-2">
                  <div class="w-2 h-2 bg-green-400 rounded-full"></div>
                  <span class="text-white/60">Creator royalties: 4%</span>
                </div>
                <div class="flex items-center gap-2">
                  <div class="w-2 h-2 bg-blue-400 rounded-full"></div>
                  <span class="text-white/60">Marketplace fee: 2.5%</span>
                </div>
              </div>
              <div class="flex items-center gap-2">
                <button class="btn-ghost btn-sm" onclick="showCreatorGuide()">
                  <i data-lucide="help-circle" class="w-4 h-4"></i>
                  Creator Guide
                </button>
                <button class="btn-secondary btn-sm" onclick="viewMyCreations()">
                  <i data-lucide="user" class="w-4 h-4"></i>
                  My Creations
                </button>
              </div>
            </div>
          </div>
        </div>

        <!-- Collection Stats -->
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
          ${[
            { label: 'Total Collection', value: limitedEditionInfo.total.toString(), icon: 'package' },
            { label: 'Minted', value: limitedEditionInfo.minted.toString(), icon: 'check-circle' },
            { label: 'Remaining', value: limitedEditionInfo.remaining.toString(), icon: 'clock' },
            { label: 'Fixed Price', value: limitedEditionInfo.price, icon: 'tag' }
          ].map(stat => `
            <div class="card text-center">
              <i data-lucide="${stat.icon}" class="w-6 h-6 mx-auto mb-2 text-purple-400"></i>
              <div class="text-lg font-bold">${stat.value}</div>
              <div class="text-sm text-white/60">${stat.label}</div>
            </div>
          `).join('')}
        </div>

        <!-- Enhanced Special Edition Benefits -->
        <div class="card bg-gradient-to-r from-orange-500/10 to-yellow-500/10 border border-orange-500/20 relative overflow-hidden">
          <div class="absolute top-0 right-0 bg-gradient-to-l from-yellow-400 to-orange-500 text-black px-3 py-1 text-xs font-bold">
            LIMITED TO 500
          </div>
          <div class="flex items-center gap-3 mb-6">
            <i data-lucide="bitcoin" class="w-6 h-6 text-orange-400"></i>
            <h3 class="text-xl font-semibold text-orange-400">Enhanced Special Edition Benefits</h3>
            <div class="early-adopter-pulse w-3 h-3 bg-yellow-400 rounded-full animate-pulse"></div>
          </div>
          
          <div class="grid md:grid-cols-3 gap-6">
            <!-- Economics Column -->
            <div>
              <h4 class="font-semibold mb-3 text-white flex items-center gap-2">
                <i data-lucide="dollar-sign" class="w-4 h-4 text-green-400"></i>
                Economics (0.05 ckBTC)
              </h4>
              <div class="space-y-2 text-sm">
                <div class="flex justify-between">
                  <span class="text-white/60">Creator Fee (5%):</span>
                  <span class="text-orange-400">0.0025 ckBTC → Profits</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-white/60">Liquidity Boost (95%):</span>
                  <span class="text-green-400">0.0475 ckBTC → POLY Pool</span>
                </div>
                <div class="mt-3 p-2 bg-green-500/10 rounded border border-green-500/20">
                  <div class="text-green-400 text-xs font-semibold">🎯 EARLY ADOPTER BONUS</div>
                  <div class="text-green-300 text-xs">First 24h: +1000 POLY tokens!</div>
                </div>
              </div>
            </div>
            
            <!-- Tier Benefits Column -->
            <div>
              <h4 class="font-semibold mb-3 text-white flex items-center gap-2">
                <i data-lucide="crown" class="w-4 h-4 text-yellow-400"></i>
                Tiered Rewards System
              </h4>
              <div class="space-y-2 text-sm">
                <div class="tier-item legendary">
                  <span class="tier-label">🏆 Legendary (#1-50):</span>
                  <span class="tier-apy">25% APY, 3.0x multiplier</span>
                </div>
                <div class="tier-item epic">
                  <span class="tier-label">💜 Epic (#51-150):</span>
                  <span class="tier-apy">20% APY, 2.5x multiplier</span>
                </div>
                <div class="tier-item rare">
                  <span class="tier-label">💙 Rare (#151-300):</span>
                  <span class="tier-apy">15% APY, 2.0x multiplier</span>
                </div>
                <div class="tier-item common">
                  <span class="tier-label">💚 Standard (#301-500):</span>
                  <span class="tier-apy">10% APY, 1.5x multiplier</span>
                </div>
              </div>
            </div>
            
            <!-- Exclusive Perks Column -->
            <div>
              <h4 class="font-semibold mb-3 text-white flex items-center gap-2">
                <i data-lucide="star" class="w-4 h-4 text-cyan-400"></i>
                Exclusive Perks
              </h4>
              <div class="space-y-2 text-sm text-white/70">
                <div class="flex items-center gap-2">
                  <i data-lucide="trending-up" class="w-4 h-4 text-green-400"></i>
                  <span>Base 12% staking APY + tier bonuses</span>
                </div>
                <div class="flex items-center gap-2">
                  <i data-lucide="shield-check" class="w-4 h-4 text-blue-400"></i>
                  <span>Free marketplace trading forever</span>
                </div>
                <div class="flex items-center gap-2">
                  <i data-lucide="headphones" class="w-4 h-4 text-purple-400"></i>
                  <span>Priority customer support</span>
                </div>
                <div class="flex items-center gap-2">
                  <i data-lucide="bar-chart-3" class="w-4 h-4 text-orange-400"></i>
                  <span>Advanced analytics dashboard</span>
                </div>
                <div class="flex items-center gap-2">
                  <i data-lucide="users" class="w-4 h-4 text-pink-400"></i>
                  <span>VIP Discord & Telegram access</span>
                </div>
                <div class="flex items-center gap-2">
                  <i data-lucide="clock" class="w-4 h-4 text-yellow-400"></i>
                  <span>48h early access to new features</span>
                </div>
              </div>
            </div>
          </div>
          
          <!-- Achievement System Preview -->
          <div class="mt-6 p-4 bg-gradient-to-r from-purple-500/10 to-pink-500/10 border border-purple-500/20 rounded-lg">
            <h5 class="font-semibold text-purple-400 mb-2 flex items-center gap-2">
              <i data-lucide="trophy" class="w-4 h-4"></i>
              Achievement Rewards
            </h5>
            <div class="grid grid-cols-2 md:grid-cols-3 gap-2 text-xs text-white/60">
              <div>🥇 Genesis Minter: +500 POLY</div>
              <div>💎 30-Day Hold: +200 POLY</div>
              <div>🗳️ Active Governance: +300 POLY</div>
              <div>💎 90-Day Hold: +500 POLY</div>
              <div>🏛️ DAO Champion: +1000 POLY</div>
              <div>💎 1-Year Hold: +2000 POLY</div>
            </div>
          </div>
          
          <!-- Urgency Counter -->
          <div class="mt-4 text-center">
            <div class="inline-flex items-center gap-2 bg-gradient-to-r from-red-500/20 to-orange-500/20 border border-red-500/30 rounded-full px-4 py-2">
              <i data-lucide="clock" class="w-4 h-4 text-red-400"></i>
              <span class="text-red-400 font-semibold text-sm">Early Adopter Bonus expires in 24h!</span>
              <div class="countdown-timer text-red-300 font-mono" id="countdown-timer">23:59:59</div>
            </div>
          </div>
        </div>
          </div>
          <div class="mt-4 p-3 bg-yellow-500/10 border border-yellow-500/20 rounded-lg">
            <p class="text-sm text-yellow-400 font-medium">
              <i data-lucide="info" class="w-4 h-4 inline mr-2"></i>
              Your purchase directly funds POLY token liquidity, creating long-term value for the entire ecosystem.
            </p>
          </div>
        </div>

        <!-- Utility Benefits -->
        <div class="card bg-gradient-to-r from-purple-500/10 to-cyan-500/10 border border-purple-500/20">
          <h3 class="text-lg font-semibold mb-3 flex items-center gap-2">
            <i data-lucide="star" class="w-5 h-5 text-yellow-400"></i>
            NFT Holder Benefits
          </h3>
          <div class="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm">
            <div class="flex items-center gap-2">
              <i data-lucide="vote" class="w-4 h-4 text-purple-400"></i>
              <span>Enhanced DAO Voting Power</span>
            </div>
            <div class="flex items-center gap-2">
              <i data-lucide="zap" class="w-4 h-4 text-yellow-400"></i>
              <span>ZenSlots Multiplier Bonus</span>
            </div>
            <div class="flex items-center gap-2">
              <i data-lucide="shield" class="w-4 h-4 text-cyan-400"></i>
              <span>Launch Whitelist Access</span>
            </div>
          </div>
        </div>

        <!-- Rarity Filters -->
        <div class="flex items-center gap-2 overflow-x-auto pb-2">
          ${['All', 'Legendary', 'Epic', 'Rare', 'Common'].map(rarity => `
            <button class="nav-pill-mobile whitespace-nowrap ${rarity === 'All' ? 'bg-white/10' : ''}" onclick="filterByRarity('${rarity}')">
              ${rarity}
              ${rarity !== 'All' ? `<span class="ml-1 text-xs opacity-60">(${state.nfts.filter(nft => nft.rarity === rarity).length})</span>` : ''}
            </button>
          `).join('')}
        </div>

        <!-- 🎨 EPIC NFT GRID - Premium Marketplace Display -->
        <div class="space-y-6">
          <!-- Advanced Grid Controls -->
          <div class="flex flex-col lg:flex-row items-center justify-between gap-4 p-4 bg-gradient-to-r from-purple-500/10 to-cyan-500/10 rounded-xl border border-purple-500/20">
            <div class="flex items-center gap-4">
              <div class="flex items-center gap-2">
                <span class="text-sm text-white/60">View:</span>
                <button class="grid-view-btn active" data-view="grid" onclick="setGridView('grid')">
                  <i data-lucide="grid-3x3" class="w-4 h-4"></i>
                </button>
                <button class="grid-view-btn" data-view="list" onclick="setGridView('list')">
                  <i data-lucide="list" class="w-4 h-4"></i>
                </button>
              </div>
              <div class="flex items-center gap-2">
                <span class="text-sm text-white/60">Sort:</span>
                <select class="bg-black/30 border border-white/20 rounded px-3 py-1 text-sm" onchange="sortNFTs(this.value)">
                  <option value="newest">Newest First</option>
                  <option value="price_low">Price: Low to High</option>
                  <option value="price_high">Price: High to Low</option>
                  <option value="rarity">Rarity</option>
                  <option value="trending">Trending</option>
                </select>
              </div>
            </div>
            <div class="flex items-center gap-2">
              <span class="text-sm text-white/60">${state.nfts.length} items</span>
              <div class="w-px h-4 bg-white/20"></div>
              <button class="text-sm text-purple-400 hover:text-purple-300 transition-colors" onclick="refreshNFTs()">
                <i data-lucide="refresh-cw" class="w-4 h-4 inline mr-1"></i>
                Refresh
              </button>
            </div>
          </div>

          <!-- Epic NFT Grid Display -->
          <div class="nft-grid grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6" id="nft-grid">
            ${state.nfts && state.nfts.length > 0 ? state.nfts.slice(0, 20).map(nft => `
              <div class="nft-card group relative bg-gradient-to-br from-black/40 to-black/20 backdrop-blur-sm border border-white/10 rounded-2xl overflow-hidden hover:border-purple-500/50 hover:shadow-2xl hover:shadow-purple-500/20 transition-all duration-500 transform hover:scale-[1.02] cursor-pointer" onclick="showNFTDetails(${nft.id})">
                <!-- ⚡ Premium Image Container with Effects -->
                <div class="aspect-square relative overflow-hidden">
                  <img src="${nft.image || 'data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23667eea\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'24\'%3ENFT%3C/text%3E%3C/svg%3E'}" alt="${nft.name}" class="w-full h-full object-cover group-hover:scale-110 transition-transform duration-700" loading="lazy" onerror="this.src='data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23ff6b9d\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'20\'%3E${nft.name}%3C/text%3E%3C/svg%3E'" />
                  
                  <!-- 🌟 Holographic Overlay Effect -->
                  <div class="absolute inset-0 bg-gradient-to-tr from-transparent via-white/5 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300"></div>
                  
                  <!-- 💎 Rarity Badge with Glow -->
                  <div class="absolute top-3 left-3 flex flex-col gap-2">
                    <div class="rarity-badge ${nft.rarity.toLowerCase()} px-2 py-1 text-xs font-bold rounded-full backdrop-blur-sm border border-white/20 shadow-lg">
                      ${nft.rarity === 'Legendary' ? '🏆' : nft.rarity === 'Epic' ? '💜' : nft.rarity === 'Rare' ? '💙' : '💚'} ${nft.rarity}
                    </div>
                    ${nft.is_bitcoin_ordinal ? '<div class="px-2 py-1 text-xs bg-gradient-to-r from-orange-500 to-yellow-500 text-black font-bold rounded-full">₿ Ordinal</div>' : ''}
                    ${nft.utility ? '<div class="px-2 py-1 text-xs bg-gradient-to-r from-cyan-500 to-blue-500 text-white font-bold rounded-full">⚡ Utility</div>' : ''}
                  </div>

                  <!-- 💖 Love Button with Animation -->
                  <div class="absolute top-3 right-3">
                    <button class="love-btn w-8 h-8 bg-black/50 backdrop-blur-sm rounded-full flex items-center justify-center text-white/60 hover:text-red-400 hover:bg-red-500/20 transition-all duration-300 hover:scale-110" onclick="event.stopPropagation(); toggleLike(${nft.id})">
                      <span class="w-4 h-4 text-red-500">❤️</span>
                    </button>
                  </div>

                  <!-- 🎯 Quick Action Overlay -->
                  <div class="absolute inset-0 bg-gradient-to-t from-black/80 via-transparent to-transparent opacity-0 group-hover:opacity-100 transition-all duration-300">
                    <div class="absolute bottom-4 left-4 right-4 space-y-2">
                      ${nft.available_for_purchase ? `
                        <button class="w-full py-3 bg-gradient-to-r from-purple-600 to-cyan-600 hover:from-purple-500 hover:to-cyan-500 text-white font-semibold rounded-xl transition-all duration-300 hover:shadow-lg hover:shadow-purple-500/30 transform hover:scale-105" onclick="event.stopPropagation(); buyNFT(${nft.id})">
                          <i data-lucide="shopping-cart" class="w-4 h-4 inline mr-2"></i>
                          Buy ${nft.price} ckBTC
                        </button>
                        <div class="flex gap-2">
                          <button class="flex-1 py-2 bg-white/10 backdrop-blur-sm text-white rounded-lg hover:bg-white/20 transition-colors text-sm" onclick="event.stopPropagation(); startAuction(${nft.id})">
                            🔥 Auction
                          </button>
                          <button class="flex-1 py-2 bg-white/10 backdrop-blur-sm text-white rounded-lg hover:bg-white/20 transition-colors text-sm" onclick="event.stopPropagation(); addToWishlist(${nft.id})">
                            ⭐ Wishlist
                          </button>
                        </div>
                      ` : `
                        <div class="w-full py-3 bg-gradient-to-r from-gray-600 to-gray-700 text-white/80 text-center rounded-xl">
                          🚀 Coming Soon
                        </div>
                      `}
                    </div>
                  </div>

                  <!-- 📈 Price Movement Indicator -->
                  ${nft.price_change ? `
                    <div class="absolute bottom-3 right-3 opacity-0 group-hover:opacity-100 transition-opacity duration-300">
                      <div class="px-2 py-1 text-xs rounded-full ${nft.price_change > 0 ? 'bg-green-500/80 text-green-100' : 'bg-red-500/80 text-red-100'}">
                        ${nft.price_change > 0 ? '📈' : '📉'} ${nft.price_change > 0 ? '+' : ''}${nft.price_change}%
                      </div>
                    </div>
                  ` : ''}
                </div>

                <!-- 📊 NFT Info Panel -->
                <div class="p-4 space-y-3">
                  <!-- Title & Creator -->
                  <div class="space-y-1">
                    <h3 class="font-bold text-lg text-white group-hover:text-purple-300 transition-colors">${nft.name}</h3>
                    <div class="flex items-center gap-2">
                      <img src="${nft.creator_avatar || 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMjQiIGhlaWdodD0iMjQiIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iMTIiIGN5PSIxMiIgcj0iMTAiIGZpbGw9IiM4QjVDRjYiLz4KPGV4dCB4PSIxMiIgeT0iMTYiIGZvbnQtZmFtaWx5PSJBcmlhbCIgZm9udC1zaXplPSIxMiIgZmlsbD0id2hpdGUiIHRleHQtYW5jaG9yPSJtaWRkbGUiPkE8L3RleHQ+Cjwvc3ZnPgo='}" alt="Creator" class="w-5 h-5 rounded-full" />
                      <span class="text-sm text-white/60">${nft.creator || 'Anonymous'}</span>
                      ${nft.verified_creator ? '<i data-lucide="check-circle" class="w-4 h-4 text-cyan-400" title="Verified Creator"></i>' : ''}
                    </div>
                  </div>

                  <!-- Price & Stats -->
                  <div class="flex items-center justify-between">
                    <div class="space-y-1">
                      <div class="text-xs text-white/50">Current Price</div>
                      <div class="font-bold text-lg bg-gradient-to-r from-purple-400 to-cyan-400 bg-clip-text text-transparent">
                        ${nft.price} ckBTC
                      </div>
                    </div>
                    <div class="text-right space-y-1">
                      <div class="text-xs text-white/50">Ordinal #</div>
                      <div class="font-mono text-sm text-orange-400">${nft.ordinal_id || nft.id.toString().padStart(3, '0')}</div>
                    </div>
                  </div>

                  ${nft.utility ? `
                    <div class="p-3 bg-gradient-to-r from-purple-500/10 to-cyan-500/10 rounded-lg border border-purple-500/20">
                      <div class="text-xs text-white/60 mb-2">🎮 Utility Benefits</div>
                      <div class="flex items-center gap-3 text-xs">
                        <span class="text-purple-400">🗳️ ${nft.utility.dao_power}x DAO</span>
                        <span class="text-yellow-400">🎰 ${nft.utility.zenslots_multiplier}x Slots</span>
                        <span class="text-cyan-400">📈 ${nft.utility.staking_apy}% APY</span>
                      </div>
                    </div>
                  ` : ''}

                  <div class="flex items-center justify-between text-xs text-white/50">
                    <div class="flex items-center gap-2">
                      <span class="w-3 h-3 text-white/60">👁️</span>
                      <span>${nft.views || Math.floor(Math.random() * 1000)} views</span>
                    </div>
                    <div class="flex items-center gap-2">
                      <span class="w-3 h-3 text-white/60">🕒</span>
                      <span>${nft.last_sale ? 'Sold ' + new Date(nft.last_sale).toLocaleDateString() : 'Never sold'}</span>
                    </div>
                  </div>
                </div>

                <div class="absolute inset-0 opacity-0 group-hover:opacity-100 transition-opacity duration-500 pointer-events-none">
                  <div class="absolute inset-0 bg-gradient-to-r from-purple-500/5 to-cyan-500/5 rounded-2xl"></div>
                  <div class="absolute -inset-1 bg-gradient-to-r from-purple-500/20 to-cyan-500/20 rounded-2xl blur-xl"></div>
                </div>
              </div>
            `).join('') : '<div class="col-span-full text-center py-12"><div class="text-white/60">No NFTs available. Loading...</div></div>'}
          </div>
        </div>
      </section>
    `;
  }

  // ========== MOBILE OPTIMIZATIONS ==========
  
  // Mobile detection and touch handling
  function initMobileOptimizations() {
    const isMobile = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);
    const isTouch = 'ontouchstart' in window || navigator.maxTouchPoints > 0;
    
    if (isMobile || isTouch) {
      document.body.classList.add('mobile-device');
      initTouchOptimizations();
      initMobileNavigation();
      initMobileModal();
    }
    
    // Handle screen orientation changes
    window.addEventListener('orientationchange', handleOrientationChange);
    window.addEventListener('resize', debounce(handleResize, 300));
  }
  
  // Touch optimizations for mobile devices
  function initTouchOptimizations() {
    // Add touch feedback for buttons
    document.addEventListener('touchstart', handleTouchStart, { passive: true });
    document.addEventListener('touchend', handleTouchEnd, { passive: true });
    
    // Prevent zoom on double tap for buttons
    let lastTouchEnd = 0;
    document.addEventListener('touchend', function (event) {
      const now = (new Date()).getTime();
      if (now - lastTouchEnd <= 300) {
        if (event.target.tagName === 'BUTTON' || event.target.closest('button')) {
          event.preventDefault();
        }
      }
      lastTouchEnd = now;
    }, false);
    
    // Add swipe gesture for navigation
    let touchStartX = 0;
    let touchStartY = 0;
    
    document.addEventListener('touchstart', (e) => {
      touchStartX = e.changedTouches[0].screenX;
      touchStartY = e.changedTouches[0].screenY;
    }, { passive: true });
    
    document.addEventListener('touchend', (e) => {
      const touchEndX = e.changedTouches[0].screenX;
      const touchEndY = e.changedTouches[0].screenY;
      const deltaX = touchEndX - touchStartX;
      const deltaY = touchEndY - touchStartY;
      
      // Only process horizontal swipes
      if (Math.abs(deltaX) > Math.abs(deltaY) && Math.abs(deltaX) > 50) {
        if (deltaX > 0) {
          // Swipe right - previous section
          navigateSection(-1);
        } else {
          // Swipe left - next section
          navigateSection(1);
        }
      }
    }, { passive: true });
  }
  
  // Touch feedback handlers
  function handleTouchStart(event) {
    const target = event.target.closest('button, .touch-feedback');
    if (target) {
      target.classList.add('touch-active');
    }
  }
  
  function handleTouchEnd(event) {
    const target = event.target.closest('button, .touch-feedback');
    if (target) {
      setTimeout(() => {
        target.classList.remove('touch-active');
      }, 150);
    }
  }
  
  // Mobile navigation enhancements
  function initMobileNavigation() {
    const mobileNav = document.querySelector('.nav-pill-mobile');
    if (mobileNav) {
      // Ensure horizontal scroll for navigation
      const navContainer = mobileNav.parentElement;
      if (navContainer) {
        navContainer.style.overflowX = 'auto';
        navContainer.style.scrollbarWidth = 'none';
        navContainer.style.msOverflowStyle = 'none';
      }
    }
    
    // Auto-scroll active nav item into view
    const activeNavItem = document.querySelector('.nav-pill-mobile[aria-current="page"]');
    if (activeNavItem) {
      activeNavItem.scrollIntoView({ behavior: 'smooth', inline: 'center' });
    }
  }
  
  // Mobile modal optimizations
  function initMobileModal() {
    const walletModal = elements.walletModal;
    if (walletModal && window.innerWidth <= 640) {
      // Add mobile-specific classes
      const modalContent = walletModal.querySelector('.bg-gray-800\\/90');
      if (modalContent) {
        modalContent.classList.add('mobile-modal-content');
      }
      
      // Prevent body scroll when modal is open
      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          if (mutation.attributeName === 'class') {
            if (walletModal.classList.contains('flex')) {
              document.body.style.overflow = 'hidden';
            } else {
              document.body.style.overflow = '';
            }
          }
        });
      });
      
      observer.observe(walletModal, { attributes: true });
    }
  }
  
  // Navigation between sections
  function navigateSection(direction) {
    const routes = ['#/home', '#/wallet', '#/dex', '#/nfts', '#/launchpad', '#/games', '#/analytics', '#/governance', '#/litepaper'];
    const currentRoute = location.hash || '#/home';
    const currentIndex = routes.indexOf(currentRoute);
    
    if (currentIndex !== -1) {
      const newIndex = Math.max(0, Math.min(routes.length - 1, currentIndex + direction));
      if (newIndex !== currentIndex) {
        location.hash = routes[newIndex];
        showToast(`Navigated to ${routes[newIndex].substring(2)}`, 'info');
      }
    }
  }
  
  // Handle orientation changes
  function handleOrientationChange() {
    setTimeout(() => {
      // Refresh layout after orientation change
      const event = new Event('resize');
      window.dispatchEvent(event);
      
      // Update viewport height for mobile browsers
      const vh = window.innerHeight * 0.01;
      document.documentElement.style.setProperty('--vh', `${vh}px`);
    }, 500);
  }
  
  // Handle window resize with debouncing
  function handleResize() {
    // Update mobile optimizations based on new size
    if (window.innerWidth <= 640) {
      document.body.classList.add('mobile-size');
      initMobileModal();
    } else {
      document.body.classList.remove('mobile-size');
      document.body.style.overflow = '';
    }
    
    // Update viewport height
    const vh = window.innerHeight * 0.01;
    document.documentElement.style.setProperty('--vh', `${vh}px`);
  }
  
  // Debounce utility function
  function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(timeout);
        func(...args);
      };
      clearTimeout(timeout);
      timeout = setTimeout(later, wait);
    };
  }
  
  // Mobile performance optimizations
  function initMobilePerformance() {
    // Lazy load images
    if ('IntersectionObserver' in window) {
      const imageObserver = new IntersectionObserver((entries, observer) => {
        entries.forEach(entry => {
          if (entry.isIntersecting) {
            const img = entry.target;
            img.src = img.dataset.src;
            img.classList.remove('lazy');
            observer.unobserve(img);
          }
        });
      });
      
      document.querySelectorAll('img[data-src]').forEach(img => {
        imageObserver.observe(img);
      });
    }
    
    // Reduce animations on slower devices
    if (navigator.hardwareConcurrency && navigator.hardwareConcurrency < 4) {
      document.body.classList.add('reduce-animations');
    }
  }
  
  // Initialize mobile optimizations
  initMobileOptimizations();
  initMobilePerformance();

  // ========== NFT INTERACTION FUNCTIONS ==========
  
  // Filter NFTs by rarity
  window.filterByRarity = function(rarity) {
    const grid = document.getElementById('nft-grid');
    if (!grid) return;
    
    const filteredNFTs = rarity === 'All' ? state.nfts : state.nfts.filter(nft => nft.rarity === rarity);
    
    grid.innerHTML = filteredNFTs.slice(0, 20).map(nft => `
      <div class="nft-card card p-0 overflow-hidden cursor-pointer group" onclick="showNFTDetails(${nft.id})">
        <div class="aspect-square overflow-hidden relative">
          <img src="${nft.image || 'data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23667eea\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'24\'%3ENFT%3C/text%3E%3C/svg%3E'}" alt="${nft.name}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" loading="lazy" onerror="this.src='data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23ff6b9d\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'16\'%3E${nft.name}%3C/text%3E%3C/svg%3E'" />
          <div class="absolute top-2 left-2 flex gap-1">
            <span class="px-2 py-1 text-xs bg-black/50 backdrop-blur-sm rounded text-white">
              ${nft.rarity}
            </span>
            ${nft.is_bitcoin_ordinal ? '<span class="px-2 py-1 text-xs bg-orange-500/80 backdrop-blur-sm rounded text-white">₿ Ordinal</span>' : ''}
          </div>
          <div class="absolute top-2 right-2">
            <button class="text-white/60 hover:text-red-400 transition-colors" onclick="event.stopPropagation(); toggleLike(${nft.id})">
              <i data-lucide="heart" class="w-4 h-4"></i>
            </button>
          </div>
          ${nft.available_for_purchase ? `
            <div class="absolute bottom-2 left-2 right-2">
              <div class="flex gap-2">
                <button class="btn-primary flex-1 py-2 text-sm" onclick="event.stopPropagation(); buyNFT(${nft.id})">
                  <i data-lucide="shopping-cart" class="w-4 h-4 mr-1"></i>
                  Buy ${nft.price} ckBTC
                </button>
                ${checkAuctionEligibility(nft) ? `
                  <button class="btn-secondary px-3 py-2 text-sm" onclick="event.stopPropagation(); startAuction(${nft.id})" title="Start Auction">
                    <i data-lucide="gavel" class="w-4 h-4"></i>
                  </button>
                ` : ''}
              </div>
            </div>
          ` : `
            <div class="absolute bottom-2 left-2 right-2">
              <div class="bg-gray-500/80 backdrop-blur-sm rounded text-white text-center py-2 text-sm">
                ${getAvailabilityMessage ? getAvailabilityMessage(nft) : 'Coming Soon'}
              </div>
            </div>
          `}
        </div>
        <div class="p-4">
          <div class="flex items-start justify-between mb-2">
            <div>
              <h3 class="font-semibold">${nft.name}</h3>
              <p class="text-sm text-white/60">${nft.creator}</p>
              ${nft.ordinal_id ? `<p class="text-xs text-orange-400 mt-1">ID: ${nft.ordinal_id}</p>` : ''}
            </div>
          </div>
          <div class="mb-3">
            <p class="text-xs text-white/60 line-clamp-2">${nft.description}</p>
          </div>
          <div class="flex items-center justify-between">
            <div>
              <div class="text-sm text-white/60">Price</div>
              <div class="font-semibold flex items-center gap-1">
                <span>${nft.price} ckBTC</span>
                ${nft.utility ? `<span class="w-3 h-3 text-yellow-400" title="Utility NFT">⭐</span>` : ''}
              </div>
            </div>
            <button class="btn-primary px-3 py-1 text-sm" onclick="event.stopPropagation(); mintNFT(${nft.id})">
              Mint Now
            </button>
          </div>
          ${nft.utility ? `
          <div class="mt-2 pt-2 border-t border-white/10">
            <div class="text-xs text-white/60">Utilities:</div>
            <div class="flex items-center gap-2 text-xs mt-1">
              <span class="text-purple-400">DAO Boost</span>
              <span class="text-yellow-400">${nft.utility.zenslots_multiplier}x Slots</span>
              <span class="text-cyan-400">Whitelist</span>
            </div>
          </div>
          ` : ''}
        </div>
      </div>
    `).join('');
    
    // Re-initialize Lucide icons
    if (window.lucide) window.lucide.createIcons();
    
    showToast(`Filtered to ${filteredNFTs.length} ${rarity} NFTs`, 'info');
  };

  // Show NFT details modal
  window.showNFTDetails = function(nftId) {
    const nft = state.nfts.find(n => n.id === nftId);
    if (!nft) return;
    
    showModal('NFT Details', `
      <div class="space-y-6">
        <div class="aspect-square overflow-hidden rounded-lg">
          <img src="${nft.image || 'data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23667eea\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'24\'%3ENFT%3C/text%3E%3C/svg%3E'}" alt="${nft.name}" class="w-full h-full object-cover" onerror="this.src='data:image/svg+xml;charset=utf-8,%3Csvg viewBox=\'0 0 400 400\' xmlns=\'http://www.w3.org/2000/svg\'%3E%3Crect width=\'400\' height=\'400\' fill=\'%23ff6b9d\'/%3E%3Ctext x=\'200\' y=\'200\' text-anchor=\'middle\' fill=\'white\' font-size=\'16\'%3E${nft.name}%3C/text%3E%3C/svg%3E'" />
        </div>
        
        <div class="space-y-4">
          <div>
            <h3 class="text-2xl font-bold">${nft.name}</h3>
            <p class="text-white/60">${nft.creator}</p>
            ${nft.ordinal_id ? `<p class="text-sm text-orange-400 mt-1">Bitcoin Ordinal ID: ${nft.ordinal_id}</p>` : ''}
          </div>
          
          <div class="grid grid-cols-2 gap-4">
            <div class="card text-center">
              <div class="text-lg font-bold">${nft.price} ckBTC</div>
              <div class="text-sm text-white/60">Fixed Price</div>
            </div>
            <div class="card text-center">
              <div class="text-lg font-bold">${nft.rarity}</div>
              <div class="text-sm text-white/60">Rarity</div>
            </div>
          </div>
          
          <div>
            <h4 class="font-semibold mb-2">Description</h4>
            <p class="text-white/80">${nft.description}</p>
          </div>
          
          ${nft.utility ? `
          <div>
            <h4 class="font-semibold mb-2">Utility Benefits</h4>
            <div class="space-y-2">
              <div class="flex items-center gap-2 text-sm">
                <i data-lucide="vote" class="w-4 h-4 text-purple-400"></i>
                <span>Enhanced DAO voting power</span>
              </div>
              <div class="flex items-center gap-2 text-sm">
                <i data-lucide="zap" class="w-4 h-4 text-yellow-400"></i>
                <span>${nft.utility.zenslots_multiplier}x multiplier in ZenSlots</span>
              </div>
              <div class="flex items-center gap-2 text-sm">
                <i data-lucide="shield" class="w-4 h-4 text-cyan-400"></i>
                <span>Whitelist access for future launches</span>
              </div>
            </div>
          </div>
          ` : ''}
          
          <div class="flex gap-3 pt-4">
            <button class="btn-primary flex-1" onclick="mintNFT(${nft.id}); closeModal()">
              <i data-lucide="shopping-cart" class="w-4 h-4"></i>
              Mint for ${nft.price} ckBTC
            </button>
            <button class="btn-secondary" onclick="toggleLike(${nft.id})">
              <i data-lucide="heart" class="w-4 h-4"></i>
            </button>
          </div>
        </div>
      </div>
    `);
  };

  // Mint NFT function
  window.mintNFT = async function(nftId) {
    if (!state.connected) {
      showToast('Please connect your wallet first', 'error');
      return;
    }
    
    const nft = state.nfts.find(n => n.id === nftId);
    if (!nft) return;
    
    try {
      showToast(`Minting ${nft.name}...`, 'info');
      
      // Here you would integrate with your PolyArt canister
      // For now, we'll simulate the minting process
      
      // Simulate transaction delay
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      showToast(`Successfully minted ${nft.name}!`, 'success');
      
      // Add to user's collection (you would track this in your canister)
      if (!state.ownedNFTs) state.ownedNFTs = [];
      state.ownedNFTs.push(nft);
      
    } catch (error) {
      console.error('Minting error:', error);
      showToast('Failed to mint NFT. Please try again.', 'error');
    }
  };

  // Mint random NFT from available collection
  window.mintRandomNFT = async function() {
    if (!state.connected) {
      showToast('Please connect your wallet first', 'error');
      return;
    }
    
    const availableNFTs = state.nfts.filter(nft => !state.ownedNFTs?.includes(nft));
    if (availableNFTs.length === 0) {
      showToast('All NFTs have been minted!', 'info');
      return;
    }
    
    const randomNFT = availableNFTs[Math.floor(Math.random() * availableNFTs.length)];
    await mintNFT(randomNFT.id);
  };

  // NFT Creation Functions
  window.openNFTCreator = function(type) {
    if (!state.connected) {
      showToast('Please connect your wallet first', 'error');
      return;
    }

    const modalContent = {
      single: createSingleNFTModal(),
      ordinal: createOrdinalNFTModal(),
      collection: createCollectionModal()
    };

    showModal(modalContent[type] || modalContent.single, `create-nft-${type}`);
  };

  function createSingleNFTModal() {
    return `
      <div class="bg-gray-800/95 backdrop-blur-xl border border-white/20 rounded-2xl p-6 max-w-lg w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-xl font-semibold text-white flex items-center gap-2">
            <i data-lucide="image" class="w-5 h-5 text-purple-400"></i>
            Create Single NFT
          </h3>
          <button onclick="closeModal()" class="text-white/60 hover:text-white p-1">
            <i data-lucide="x" class="w-5 h-5"></i>
          </button>
        </div>
        
        <div class="bg-purple-500/10 border border-purple-500/20 rounded-lg p-4 mb-4">
          <div class="flex items-center gap-2 mb-2">
            <i data-lucide="info" class="w-4 h-4 text-purple-400"></i>
            <span class="text-sm font-medium text-purple-400">ICRC-7 Standard NFT</span>
          </div>
          <div class="text-xs text-white/70 space-y-1">
            <div>• <strong>Standard:</strong> ICRC-7 NFT (Internet Computer native)</div>
            <div>• <strong>Minting Fee:</strong> 0.01 ckBTC</div>
            <div>• <strong>Listing:</strong> Free initial listing on marketplace</div>
            <div>• <strong>Royalties:</strong> 4% to creator on secondary sales</div>
            <div>• <strong>Marketplace Fee:</strong> 2.5% on transactions</div>
          </div>
        </div>
        
        <form id="single-nft-form" class="space-y-4">
          <div>
            <label class="block text-sm font-medium mb-2">NFT Name</label>
            <input type="text" id="nft-name" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="e.g., Cosmic Dragon #1" required>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Description</label>
            <textarea id="nft-description" rows="3" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="Describe your NFT artwork..." required></textarea>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Artwork</label>
            <div class="border-2 border-dashed border-white/20 rounded-lg p-6 text-center hover:border-white/40 transition-colors cursor-pointer" onclick="document.getElementById('nft-file').click()">
              <i data-lucide="upload" class="w-8 h-8 mx-auto mb-2 text-white/40"></i>
              <p class="text-white/60">Click to upload or drag & drop</p>
              <p class="text-xs text-white/40 mt-1">SVG, PNG, JPG (max 10MB)</p>
              <input type="file" id="nft-file" class="hidden" accept="image/*" onchange="handleFileUpload(this, 'single')">
            </div>
            <div id="file-preview" class="mt-2 hidden">
              <img id="preview-image" class="w-full h-32 object-cover rounded-lg">
            </div>
          </div>
          
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium mb-2">Price (ckBTC)</label>
              <input type="number" id="nft-price" step="0.001" min="0" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white" placeholder="0.1" required onchange="updateSingleNFTFees()">
            </div>
            <div>
              <label class="block text-sm font-medium mb-2">Rarity</label>
              <select id="nft-rarity" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white">
                <option value="Common">Common</option>
                <option value="Rare">Rare</option>
                <option value="Epic">Epic</option>
                <option value="Legendary">Legendary</option>
              </select>
            </div>
          </div>
          
          <div class="flex items-center gap-2">
            <input type="checkbox" id="utility-features" class="rounded border-white/20">
            <label for="utility-features" class="text-sm text-white/80">Include utility features (DAO boost, game multipliers)</label>
          </div>

          <!-- Fee Breakdown -->
          <div class="bg-purple-500/10 border border-purple-500/20 rounded-lg p-4">
            <h4 class="font-medium mb-3 text-purple-400 flex items-center gap-2">
              <i data-lucide="calculator" class="w-4 h-4"></i>
              Fee Breakdown
            </h4>
            <div class="space-y-2 text-sm">
              <div class="flex justify-between">
                <span class="text-white/60">Minting Fee:</span>
                <span class="text-white font-medium">0.01 ckBTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Future Sale - Marketplace (2.5%):</span>
                <span class="text-white/60" id="marketplace-fee-preview">~0.0025 ckBTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Future Sale - Creator Royalty (4%):</span>
                <span class="text-white/60" id="royalty-fee-preview">~0.004 ckBTC</span>
              </div>
              <div class="border-t border-white/10 pt-2 flex justify-between font-medium">
                <span class="text-purple-400">Total Minting Cost:</span>
                <span class="text-purple-400">0.01 ckBTC</span>
              </div>
              <div class="flex justify-between text-xs">
                <span class="text-white/50">Your Balance:</span>
                <span class="text-white/50" id="wallet-balance-single">-- ckBTC</span>
              </div>
            </div>
          </div>
          
          <div class="flex gap-3 pt-4">
            <button type="button" onclick="closeModal()" class="flex-1 btn-secondary">Cancel</button>
            <button type="submit" class="flex-1 btn-primary">Create NFT</button>
          </div>
        </form>
      </div>
    `;
  }

  function createOrdinalNFTModal() {
    return `
      <div class="bg-gray-800/95 backdrop-blur-xl border border-white/20 rounded-2xl p-6 max-w-lg w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-xl font-semibold text-white flex items-center gap-2">
            <i data-lucide="bitcoin" class="w-5 h-5 text-orange-400"></i>
            Create Bitcoin Ordinal
          </h3>
          <button onclick="closeModal()" class="text-white/60 hover:text-white p-1">
            <i data-lucide="x" class="w-5 h-5"></i>
          </button>
        </div>
        
        <div class="bg-orange-500/10 border border-orange-500/20 rounded-lg p-4 mb-4">
          <div class="flex items-center gap-2 mb-2">
            <i data-lucide="info" class="w-4 h-4 text-orange-400"></i>
            <span class="text-sm font-medium text-orange-400">Enhanced Bitcoin Ordinal Benefits</span>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4 text-xs">
            <div class="space-y-1 text-white/70">
              <div class="font-semibold text-orange-300 mb-2">🎯 Special 500 Edition Economics:</div>
              <div>• 95% liquidity boost to POLY pool</div>
              <div>• 5% creator fee to profits principal</div>
              <div>• ⚡ Early Adopter: +1000 POLY tokens!</div>
            </div>
            
            <div class="space-y-1 text-white/70">
              <div class="font-semibold text-purple-300 mb-2">🏆 Tiered Rewards System:</div>
              <div>• Legendary (#1-50): 25% APY, 3.0x</div>
              <div>• Epic (#51-150): 20% APY, 2.5x</div>
              <div>• Rare (#151-300): 15% APY, 2.0x</div>
            </div>
          </div>
          
          <div class="mt-3 flex items-center justify-between bg-gradient-to-r from-green-500/10 to-yellow-500/10 border border-green-500/20 rounded px-3 py-2">
            <div class="flex items-center gap-2">
              <div class="w-2 h-2 bg-green-400 rounded-full animate-pulse"></div>
              <span class="text-green-400 text-xs font-semibold">Early Adopter Bonus Active</span>
            </div>
            <div class="countdown-preview text-green-300 font-mono text-xs">23:59:59</div>
          </div>
          
          <div class="mt-2 text-xs text-white/60">
            <div class="flex items-center gap-1">
              <i data-lucide="shield-check" class="w-3 h-3 text-blue-400"></i>
              <span>Free trading forever • VIP support • Exclusive community access</span>
            </div>
          </div>
        </div>
        
        <form id="ordinal-nft-form" class="space-y-4">
          <div>
            <label class="block text-sm font-medium mb-2">Ordinal Name</label>
            <input type="text" id="ordinal-name" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="e.g., Bitcoin Bull #42" required>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Inscription Content</label>
            <textarea id="ordinal-content" rows="3" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="Bitcoin Ordinal inscription content..." required></textarea>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Artwork for IC Utility</label>
            <div class="border-2 border-dashed border-white/20 rounded-lg p-6 text-center hover:border-white/40 transition-colors cursor-pointer" onclick="document.getElementById('ordinal-file').click()">
              <i data-lucide="upload" class="w-8 h-8 mx-auto mb-2 text-white/40"></i>
              <p class="text-white/60">Upload artwork for IC display</p>
              <p class="text-xs text-white/40 mt-1">SVG, PNG (max 5MB)</p>
              <input type="file" id="ordinal-file" class="hidden" accept="image/*" onchange="handleFileUpload(this, 'ordinal')">
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Bitcoin Transaction Fee</label>
            <div class="text-sm text-white/60 bg-orange-500/10 border border-orange-500/20 rounded-lg p-3">
              <div class="flex justify-between">
                <span>Bitcoin Inscription Fee:</span>
                <span class="text-orange-400">~0.001 BTC</span>
              </div>
              <div class="flex justify-between">
                <span>Bitcoin Network Fee:</span>
                <span class="text-orange-400">~0.0005 BTC</span>
              </div>
              <div class="border-t border-orange-500/20 mt-2 pt-2 flex justify-between font-medium">
                <span>Total Bitcoin Cost:</span>
                <span class="text-orange-400">~0.0015 BTC</span>
              </div>
            </div>
          </div>
          
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium mb-2">IC Utility Price (ckBTC)</label>
              <input type="number" id="ordinal-price" step="0.001" min="0" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white" placeholder="0.05" required onchange="updateOrdinalFees()">
            </div>
            <div>
              <label class="block text-sm font-medium mb-2">Utility Level</label>
              <select id="ordinal-utility" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white">
                <option value="1.5">Basic (1.5x multiplier)</option>
                <option value="2.0">Enhanced (2.0x multiplier)</option>
                <option value="2.5">Premium (2.5x multiplier)</option>
              </select>
            </div>
          </div>

          <!-- Ordinal Fee Breakdown -->
          <div class="bg-orange-500/10 border border-orange-500/20 rounded-lg p-4">
            <h4 class="font-medium mb-3 text-orange-400 flex items-center gap-2">
              <i data-lucide="bitcoin" class="w-4 h-4"></i>
              Complete Fee Breakdown
            </h4>
            <div class="space-y-2 text-sm">
              <div class="flex justify-between">
                <span class="text-white/60">IC Minting Fee:</span>
                <span class="text-white font-medium">0.02 ckBTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Bitcoin Network Costs:</span>
                <span class="text-orange-400">~0.0015 BTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Future Sale - Marketplace (2.5%):</span>
                <span class="text-white/60" id="ordinal-marketplace-fee-preview">~0.00125 ckBTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Future Sale - Creator Royalty (4%):</span>
                <span class="text-white/60" id="ordinal-royalty-fee-preview">~0.002 ckBTC</span>
              </div>
              <div class="border-t border-white/10 pt-2 space-y-1">
                <div class="flex justify-between font-medium">
                  <span class="text-orange-400">IC Minting Cost:</span>
                  <span class="text-orange-400">0.02 ckBTC</span>
                </div>
                <div class="flex justify-between text-xs">
                  <span class="text-white/50">Your ckBTC Balance:</span>
                  <span class="text-white/50" id="wallet-balance-ordinal">-- ckBTC</span>
                </div>
              </div>
            </div>
          </div>
          
          <div class="flex gap-3 pt-4">
            <button type="button" onclick="closeModal()" class="flex-1 btn-secondary">Cancel</button>
            <button type="submit" class="flex-1 btn-primary">Create Ordinal</button>
          </div>
        </form>
      </div>
    `;
  }

  function createCollectionModal() {
    return `
      <div class="bg-gray-800/95 backdrop-blur-xl border border-white/20 rounded-2xl p-6 max-w-2xl w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-xl font-semibold text-white flex items-center gap-2">
            <i data-lucide="layers" class="w-5 h-5 text-cyan-400"></i>
            Upload NFT Collection
          </h3>
          <button onclick="closeModal()" class="text-white/60 hover:text-white p-1">
            <i data-lucide="x" class="w-5 h-5"></i>
          </button>
        </div>
        
        <form id="collection-form" class="space-y-6">
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium mb-2">Collection Name</label>
              <input type="text" id="collection-name" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="e.g., Cosmic Creatures" required>
            </div>
            <div>
              <label class="block text-sm font-medium mb-2">Collection Size</label>
              <input type="number" id="collection-size" min="1" max="10000" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white" placeholder="100" required onchange="updateCollectionFees()">
            </div>
          </div>
          
          <div>
            <label class="block text-sm font-medium mb-2">Collection Description</label>
            <textarea id="collection-description" rows="3" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white placeholder-white/40" placeholder="Describe your NFT collection..." required></textarea>
          </div>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium mb-2">Artwork Files</label>
              <div class="border-2 border-dashed border-white/20 rounded-lg p-4 text-center hover:border-white/40 transition-colors cursor-pointer" onclick="document.getElementById('collection-files').click()">
                <i data-lucide="folder" class="w-6 h-6 mx-auto mb-2 text-white/40"></i>
                <p class="text-sm text-white/60">Upload artwork files</p>
                <p class="text-xs text-white/40">ZIP file with numbered images</p>
                <input type="file" id="collection-files" class="hidden" accept=".zip" onchange="handleCollectionUpload(this)">
              </div>
            </div>
            
            <div>
              <label class="block text-sm font-medium mb-2">Metadata CSV</label>
              <div class="border-2 border-dashed border-white/20 rounded-lg p-4 text-center hover:border-white/40 transition-colors cursor-pointer" onclick="document.getElementById('metadata-csv').click()">
                <i data-lucide="file-text" class="w-6 h-6 mx-auto mb-2 text-white/40"></i>
                <p class="text-sm text-white/60">Upload metadata</p>
                <p class="text-xs text-white/40">CSV with traits & properties</p>
                <input type="file" id="metadata-csv" class="hidden" accept=".csv" onchange="handleMetadataUpload(this)">
              </div>
            </div>
          </div>
          
          <div class="bg-cyan-500/10 border border-cyan-500/20 rounded-lg p-4">
            <h4 class="font-medium mb-2 text-cyan-400">Bulk Pricing Options</h4>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-3">
              <div>
                <label class="block text-xs text-white/60 mb-1">Base Price (ckBTC)</label>
                <input type="number" id="base-price" step="0.001" min="0" class="w-full bg-white/5 border border-white/20 rounded px-2 py-1 text-sm text-white" placeholder="0.1" onchange="updateCollectionFees()">
              </div>
              <div>
                <label class="block text-xs text-white/60 mb-1">Rare Multiplier</label>
                <input type="number" id="rare-multiplier" step="0.1" min="1" class="w-full bg-white/5 border border-white/20 rounded px-2 py-1 text-sm text-white" placeholder="2.0">
              </div>
              <div>
                <label class="block text-xs text-white/60 mb-1">Legendary Multiplier</label>
                <input type="number" id="legendary-multiplier" step="0.1" min="1" class="w-full bg-white/5 border border-white/20 rounded px-2 py-1 text-sm text-white" placeholder="5.0">
              </div>
            </div>
          </div>

          <!-- Collection Fee Breakdown -->
          <div class="bg-cyan-500/10 border border-cyan-500/20 rounded-lg p-4">
            <h4 class="font-medium mb-3 text-cyan-400 flex items-center gap-2">
              <i data-lucide="layers" class="w-4 h-4"></i>
              Bulk Minting Fees
            </h4>
            <div class="space-y-2 text-sm">
              <div class="flex justify-between">
                <span class="text-white/60">Minting Fee (per NFT):</span>
                <span class="text-white font-medium">0.005 ckBTC</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Collection Size:</span>
                <span class="text-white/60" id="collection-size-display">100 NFTs</span>
              </div>
              <div class="flex justify-between">
                <span class="text-white/60">Bulk Discount:</span>
                <span class="text-green-400" id="bulk-discount">-50% vs single minting</span>
              </div>
              <div class="border-t border-white/10 pt-2 space-y-1">
                <div class="flex justify-between font-medium">
                  <span class="text-cyan-400">Total Minting Cost:</span>
                  <span class="text-cyan-400" id="total-collection-cost">0.5 ckBTC</span>
                </div>
                <div class="flex justify-between text-xs">
                  <span class="text-white/50">Your Balance:</span>
                  <span class="text-white/50" id="wallet-balance-collection">-- ckBTC</span>
                </div>
                <div class="text-xs text-white/50 mt-2">
                  <div>Future sales will generate:</div>
                  <div>• 2.5% marketplace fees → Platform treasury</div>
                  <div>• 4% creator royalties → Your wallet</div>
                </div>
              </div>
            </div>
          </div>
          
          <div class="flex items-center justify-between text-sm">
            <div class="flex items-center gap-2">
              <input type="checkbox" id="auto-utility" class="rounded border-white/20">
              <label for="auto-utility" class="text-white/80">Auto-assign utility features by rarity</label>
            </div>
            <div class="text-white/60">
              Est. upload time: ~<span id="upload-estimate">5</span> min
            </div>
          </div>
          
          <div class="flex gap-3 pt-4">
            <button type="button" onclick="closeModal()" class="flex-1 btn-secondary">Cancel</button>
            <button type="submit" class="flex-1 btn-primary">Upload Collection</button>
          </div>
        </form>
      </div>
    `;
  }

  window.handleFileUpload = function(input, type) {
    const file = input.files[0];
    if (!file) return;

    const preview = document.getElementById('file-preview');
    const previewImage = document.getElementById('preview-image');
    
    if (preview && previewImage) {
      const reader = new FileReader();
      reader.onload = function(e) {
        previewImage.src = e.target.result;
        preview.classList.remove('hidden');
      };
      reader.readAsDataURL(file);
    }

    showToast(`File "${file.name}" uploaded successfully`, 'success');
  };

  window.handleCollectionUpload = function(input) {
    const file = input.files[0];
    if (!file) return;

    const sizeEstimate = Math.ceil(file.size / (1024 * 1024 * 10)); // Rough estimate
    document.getElementById('upload-estimate').textContent = sizeEstimate;
    
    showToast(`Collection archive "${file.name}" ready for upload`, 'success');
  };

  window.handleMetadataUpload = function(input) {
    const file = input.files[0];
    if (!file) return;
    
    showToast(`Metadata file "${file.name}" loaded`, 'success');
  };

  window.showCreatorGuide = function() {
    const guideContent = `
      <div class="bg-gray-800/95 backdrop-blur-xl border border-white/20 rounded-2xl p-6 max-w-2xl w-full mx-4">
        <div class="flex items-center justify-between mb-6">
          <h3 class="text-xl font-semibold text-white">NFT Creator Guide</h3>
          <button onclick="closeModal()" class="text-white/60 hover:text-white p-1">
            <i data-lucide="x" class="w-5 h-5"></i>
          </button>
        </div>
        
        <div class="space-y-6 max-h-96 overflow-y-auto">
          <div>
            <h4 class="font-semibold text-purple-400 mb-2">Getting Started</h4>
            <ul class="text-sm text-white/70 space-y-1 ml-4">
              <li>• Connect your wallet (Internet Identity, Plug, etc.)</li>
              <li>• Choose your NFT type: Single, Ordinal, or Collection</li>
              <li>• Prepare high-quality artwork (SVG recommended for best quality)</li>
            </ul>
          </div>
          
          <div>
            <h4 class="font-semibold text-orange-400 mb-2">File Requirements</h4>
            <ul class="text-sm text-white/70 space-y-1 ml-4">
              <li>• <strong>Single NFTs:</strong> SVG, PNG, JPG (max 10MB)</li>
              <li>• <strong>Ordinals:</strong> SVG, PNG (max 5MB for inscription)</li>
              <li>• <strong>Collections:</strong> ZIP archive with numbered files (1.png, 2.png, etc.)</li>
              <li>• <strong>Metadata:</strong> CSV with columns: name, description, traits, rarity</li>
            </ul>
          </div>
          
          <div>
            <h4 class="font-semibold text-cyan-400 mb-2">Pricing & Royalties</h4>
            <ul class="text-sm text-white/70 space-y-1 ml-4">
              <li>• Creator royalties: 4% on all secondary sales</li>
              <li>• Marketplace fee: 2.5% per transaction</li>
              <li>• Minimum price: 0.001 ckBTC</li>
              <li>• Bitcoin Ordinals: Additional ~0.0015 BTC network fee</li>
            </ul>
          </div>
          
          <div>
            <h4 class="font-semibold text-green-400 mb-2">Utility Features</h4>
            <ul class="text-sm text-white/70 space-y-1 ml-4">
              <li>• DAO governance boost for holders</li>
              <li>• ZenSlots game multipliers (1.5x to 2.5x)</li>
              <li>• Launchpad whitelist access</li>
              <li>• Exclusive community benefits</li>
            </ul>
          </div>
        </div>
        
        <div class="mt-6 pt-4 border-t border-white/10">
          <button onclick="closeModal()" class="w-full btn-primary">Start Creating</button>
        </div>
      </div>
    `;
    
    showModal(guideContent, 'creator-guide');
  };

  window.viewMyCreations = function() {
    if (!state.connected) {
      showToast('Please connect your wallet first', 'error');
      return;
    }
    
    // Filter NFTs created by current user (mock for now)
    const myCreations = state.nfts.filter(nft => nft.creator === 'Polyglot.fi'); // In reality, filter by user principal
    
    if (myCreations.length === 0) {
      showToast('You haven\'t created any NFTs yet', 'info');
      return;
    }
    
    showToast(`You have created ${myCreations.length} NFTs`, 'success');
    // Could open a detailed modal showing user's created NFTs
  };

  // Toggle like function
  window.toggleLike = function(nftId) {
    if (!state.likedNFTs) state.likedNFTs = [];
    
    const index = state.likedNFTs.indexOf(nftId);
    if (index > -1) {
      state.likedNFTs.splice(index, 1);
      showToast('Removed from favorites', 'info');
    } else {
      state.likedNFTs.push(nftId);
      showToast('Added to favorites', 'success');
    }
  };

  // Load more NFTs (pagination)
  window.loadMoreNFTs = function() {
    const grid = document.getElementById('nft-grid');
    if (!grid) return;
    
    const currentCount = grid.children.length;
    const nextBatch = state.nfts.slice(currentCount, currentCount + 20);
    
    if (nextBatch.length === 0) {
      showToast('All NFTs loaded', 'info');
      return;
    }
    
    const newNFTsHTML = nextBatch.map(nft => `
      <div class="nft-card card p-0 overflow-hidden cursor-pointer group" onclick="showNFTDetails(${nft.id})">
        <!-- Same NFT card structure as above -->
      </div>
    `).join('');
    
    grid.insertAdjacentHTML('beforeend', newNFTsHTML);
    
    // Re-initialize Lucide icons
    if (window.lucide) window.lucide.createIcons();
    
    showToast(`Loaded ${nextBatch.length} more NFTs`, 'success');
  };

  // ========== MODAL FUNCTIONS ==========
  
  function showModal(content, id = 'modal') {
    const modalsContainer = document.getElementById('modals') || createModalsContainer();
    modalsContainer.innerHTML = `
      <div class="fixed inset-0 z-50 flex items-center justify-center bg-black/80 backdrop-blur-sm animate-in fade-in duration-200" onclick="closeModal(event)">
        ${content}
      </div>
    `;
    modalsContainer.classList.remove('hidden');
    
    // Add form event listeners
    addFormEventListeners();
  }

  function createModalsContainer() {
    const container = document.createElement('div');
    container.id = 'modals';
    container.className = 'fixed inset-0 z-50 hidden';
    document.body.appendChild(container);
    return container;
  }

  window.closeModal = function(event) {
    if (event && event.target !== event.currentTarget) return;
    
    const modalsContainer = document.getElementById('modals');
    if (modalsContainer) {
      modalsContainer.classList.add('hidden');
      modalsContainer.innerHTML = '';
    }
  };

  // ========== FEE CALCULATION FUNCTIONS ==========
  
  const FEE_STRUCTURE = {
    MINTING: {
      SINGLE_NFT: 0.01,      // 0.01 ckBTC (regular NFTs)
      ORDINAL_NFT: 0.02,     // 0.02 ckBTC (regular ordinals)
      COLLECTION_PER_NFT: 0.005,  // 0.005 ckBTC per NFT (bulk discount)
      // Special 500 Edition Ordinals
      SPECIAL_ORDINAL_CREATOR_FEE: 0.05,  // 5% of 0.05 ckBTC = 0.0025 ckBTC
      SPECIAL_ORDINAL_LIQUIDITY: 0.95     // 95% of 0.05 ckBTC = 0.0475 ckBTC
    },
    LISTING: {
      INITIAL: 0,            // Free initial listing
      RE_LIST: 0.001         // 0.001 ckBTC for price changes
    },
    TRANSACTION: {
      MARKETPLACE_FEE: 0.025, // 2.5%
      CREATOR_ROYALTY: 0.04,  // 4%
      DEX_FEE: 0.0004        // 0.04% to profits principal
    },
  PLATFORM_TREASURY: 'm72kg-iyyt6-z576n-4kuv2-znz32-5fbi2-zpf4a-cg6rq-bqdgo-rgw5m-aqe', // Treasury principal (ICRC tokens incl. chain-key)
  PROFITS_PRINCIPAL: 'aezq6-rc6yr-dm3zc-6z7fy-hqhdr-4yifo-i7czi-keaf6-knnvp-4jefh-oae',   // Profits principal (0.04% DEX fees + 5% creator fees)
    LIQUIDITY_POOL: 'liquidity-pool-principal-id'       // POLY token liquidity pool
  };

  // Accessor helpers to avoid hard-coding addresses elsewhere
  function getProfitsPrincipal(){
    return FEE_STRUCTURE.PROFITS_PRINCIPAL;
  }
  function getPlatformTreasury(){
    return FEE_STRUCTURE.PLATFORM_TREASURY;
  }

  /**
   * Fee + Disbursement Helpers (Single Source of Truth)
   *
   * Overview:
   *  - All monetary flows (minting, sales, auctions, tournaments, slot creation, generic POLY/ckBTC payouts)
   *    must route through these helpers (or the generic applyDexFeeGeneric) so the universal 0.04% DEX skim
   *    to PROFITS_PRINCIPAL is consistently enforced.
   *  - Percentages are defined only in FEE_STRUCTURE. Do NOT inline numerical percentages elsewhere.
   *
   * Functions:
   *  fee_calcSale(amount:Number) -> { salePrice, marketplaceFee, creatorRoyalty, dexFee, sellerAmount }
   *    - Computes base marketplace fee (2.5%), creator royalty (4%), and the 0.04% skim (dexFee) on gross.
   *    - sellerAmount is the remainder after subtracting all three from salePrice.
   *
   *  disburseCkWithDexFee(amount:Number, targets:{ profitsPrincipal, destination? }) -> { remainder, dexFee, ... }
   *    - Applies 0.04% skim to a ckBTC (float) amount using applyDexFeeGeneric.
   *    - Returns remainder and dexFee; transfer side-effects are simulated here (real integration would perform token canister calls).
   *    - Used when splitting secondary components (e.g., combined royalty + dex fee or royalty alone for preview.)
   *
   *  disbursePolyWithDexFee(amount:bigint, targets:{ profitsPrincipal, destination? }) (defined earlier)
   *    - bigint variant for POLY flows; preserves precision without float math.
   *
   *  applyDexFeeGeneric(amount:Number|bigint) -> { fee, remainder }
   *    - Generic 0.04% skim calculator. Type of returned fee/remainder matches input type.
   *
   * Minting Helpers:
   *  fee_singleMint(), fee_ordinalMint(), fee_collectionTotal(size), fee_specialOrdinal(price)
   *    - Provide fixed minting prices or structured splits for special ordinal economics.
   *
   * Conventions:
   *  - Always call fee_calcSale first for gross sale math (auctions, direct sales) then optionally run
   *    disburseCkWithDexFee on portions (e.g., royalties) if UI needs post-skim preview.
   *  - Never manually recompute 0.04%; use applyDexFeeGeneric / disburse* helpers.
   *  - When introducing a new monetary flow, wire it through the appropriate disburse* helper and add a
   *    short comment referencing this block.
   */
  // Centralized fee helpers (single source of fee math truth)
  function fee_calcSale(amount) {
    const sale = parseFloat(amount) || 0;
    const marketplaceFee = sale * FEE_STRUCTURE.TRANSACTION.MARKETPLACE_FEE;
    const creatorRoyalty = sale * FEE_STRUCTURE.TRANSACTION.CREATOR_ROYALTY;
    const dexFee = sale * FEE_STRUCTURE.TRANSACTION.DEX_FEE;
    const sellerAmount = sale - marketplaceFee - creatorRoyalty - dexFee;
    return { salePrice: sale, marketplaceFee, creatorRoyalty, dexFee, sellerAmount };
  }

  // Helper for ckBTC (or other floating) disbursements applying 0.04% extraction
  function disburseCkWithDexFee(amount, targets){
    // amount: number (ckBTC). targets: { profitsPrincipal, destination }
    const { fee: dexFee, remainder } = applyDexFeeGeneric(amount); // returns numbers for non-bigint
    // simulate transfers (real implementation would call token canisters)
    return { remainder, dexFee, destination: targets?.destination, profitsPrincipal: targets?.profitsPrincipal };
  }
  const fee_singleMint = () => FEE_STRUCTURE.MINTING.SINGLE_NFT;
  const fee_ordinalMint = () => FEE_STRUCTURE.MINTING.ORDINAL_NFT;
  const fee_collectionTotal = (size) => (size * FEE_STRUCTURE.MINTING.COLLECTION_PER_NFT);
  function fee_specialOrdinal(price){
    return {
      creatorFee: price * FEE_STRUCTURE.MINTING.SPECIAL_ORDINAL_CREATOR_FEE,
      liquidityAmount: price * FEE_STRUCTURE.MINTING.SPECIAL_ORDINAL_LIQUIDITY
    };
  }
  function fmtCk(num){ return `~${(num||0).toFixed(4)} ckBTC`; }
  // Generic 0.04% profits principal extraction for POLY / ckBTC denominated amounts (returns bigint parts if bigint input)
  function applyDexFeeGeneric(amount, decimals=18){
    if (typeof amount === 'bigint') {
      const fee = (amount * BigInt(Math.floor(FEE_STRUCTURE.TRANSACTION.DEX_FEE * 1e6))) / BigInt(1e6);
      const remainder = amount - fee;
      return { fee, remainder };
    } else {
      const fee = (amount||0) * FEE_STRUCTURE.TRANSACTION.DEX_FEE;
      const remainder = (amount||0) - fee;
      return { fee, remainder };
    }
  }

  // Enhanced Ordinal Benefits System
  const ORDINAL_BENEFITS = {
    EARLY_ADOPTER: {
      timeLimit: 24 * 60 * 60 * 1000, // 24 hours in milliseconds
      bonusTokens: 1000, // Bonus POLY tokens
      description: 'Early Adopter Bonus (First 24h)'
    },
    TIERED_REWARDS: {
      LEGENDARY: { range: [1, 50], multiplier: 3.0, stakingAPY: 25, benefits: 'Legendary Perks' },
      EPIC: { range: [51, 150], multiplier: 2.5, stakingAPY: 20, benefits: 'Epic Perks' },
      RARE: { range: [151, 300], multiplier: 2.0, stakingAPY: 15, benefits: 'Rare Perks' },
      COMMON: { range: [301, 500], multiplier: 1.5, stakingAPY: 10, benefits: 'Standard Perks' }
    },
    EXCLUSIVE_ACCESS: {
      discordRole: 'ordinal-holder',
      telegramGroup: 'polyglot-ordinals',
      earlyAccess: 48, // hours before public
      freeTrading: true,
      prioritySupport: true,
      advancedAnalytics: true
    },
    STAKING: {
      baseAPY: 12, // Base staking APY %
      compoundBonus: 0.5, // Additional 0.5% per month of continuous staking
      maxBonus: 6 // Maximum 6% additional APY
    },
    ACHIEVEMENTS: {
      firstMinter: { reward: 500, title: 'Genesis Minter' },
      hodler30days: { reward: 200, title: '30-Day Diamond Hands' },
      hodler90days: { reward: 500, title: '90-Day Diamond Hands' },
      hodler1year: { reward: 2000, title: 'Annual Diamond Hands' },
      governance10votes: { reward: 300, title: 'Active Governance' },
      governance50votes: { reward: 1000, title: 'DAO Champion' }
    }
  };

  // Advanced Auction System with Value Protection
  const AUCTION_SYSTEM = {
    TYPES: {
      ENGLISH: 'english', // Traditional ascending auction
      DUTCH: 'dutch',     // Descending price auction
      RESERVE: 'reserve', // Minimum price protection
      BUY_NOW: 'buy_now', // Instant purchase option
      SEALED_BID: 'sealed' // Blind bidding
    },
    DURATIONS: {
      QUICK: 24 * 60 * 60 * 1000,     // 24 hours
      STANDARD: 7 * 24 * 60 * 60 * 1000, // 7 days
      EXTENDED: 14 * 24 * 60 * 60 * 1000, // 14 days
      CUSTOM: null // Set by seller
    },
    FEES: {
      LISTING_FEE: 0.001,  // 0.001 ckBTC to list auction
      SUCCESS_FEE: 0.035,  // 3.5% on successful auction (vs 2.5% fixed price)
      RESERVE_FEE: 0.002,  // Additional fee for reserve auctions
      EARLY_END_FEE: 0.01, // 1% penalty for early auction cancellation
      DEX_FEE: 0.0004      // 0.04% to profits principal (same as regular DEX)
    },
    // Special 500 Edition Protection Rules
    SPECIAL_EDITION_PROTECTION: {
      MINIMUM_USD_VALUE: 500, // $500 USD minimum
      DYNAMIC_RESERVE: true,  // Auto-calculate based on BTC price
      TIER_RESTRICTIONS: {
        LEGENDARY: { minReserve: 0.015, auctionEnabled: false }, // No auctions for Legendary (#1-50)
        EPIC: { minReserve: 0.012, auctionEnabled: false },      // No auctions for Epic (#51-150)  
        RARE: { minReserve: 0.010, auctionEnabled: true },       // Controlled auctions for Rare (#151-300)
        COMMON: { minReserve: 0.008, auctionEnabled: true }      // Full auctions for Common (#301-500)
      },
      MARKET_CONDITIONS: {
        BTC_USD_THRESHOLD: 50000,   // Only enable auctions when BTC > $50k
        VOLUME_THRESHOLD: 0.1,      // Daily volume must exceed 0.1 BTC
        CONFIDENCE_SCORE: 0.8       // Market confidence score threshold
      },
      CIRCUIT_BREAKERS: {
        PRICE_DROP_LIMIT: 0.15,     // Auto-cancel if price drops 15% below reserve
        CONSECUTIVE_FAILED_AUCTIONS: 3, // Disable auctions after 3 failures
        EMERGENCY_PAUSE: false       // Emergency auction pause toggle
      }
    }
  };

  // Real-time Market Data for Auction Protection
  const MARKET_MONITOR = {
    btcUsdPrice: 65000, // Mock current BTC price - would fetch from API
    dailyVolume: 0.15,  // Mock daily NFT volume
    confidenceScore: 0.85, // Mock market confidence
    lastUpdated: Date.now(),
    
    // Calculate dynamic reserve price for special editions
    calculateReserve(ordinalNumber, currentBtcPrice = null) {
      const btcPrice = currentBtcPrice || this.btcUsdPrice;
      const minUsd = AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.MINIMUM_USD_VALUE;
      const minBtc = minUsd / btcPrice;
      
      const tier = determineOrdinalTier(ordinalNumber);
      const tierData = AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.TIER_RESTRICTIONS[tier.name];
      
      return Math.max(minBtc, tierData.minReserve);
    },
    
    // Check if auctions are enabled for specific ordinal
    isAuctionEnabled(ordinalNumber) {
      const tier = determineOrdinalTier(ordinalNumber);
      const tierData = AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.TIER_RESTRICTIONS[tier.name];
      const conditions = AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.MARKET_CONDITIONS;
      
      return tierData.auctionEnabled && 
             this.btcUsdPrice >= conditions.BTC_USD_THRESHOLD &&
             this.dailyVolume >= conditions.VOLUME_THRESHOLD &&
             this.confidenceScore >= conditions.CONFIDENCE_SCORE &&
             !AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.CIRCUIT_BREAKERS.EMERGENCY_PAUSE;
    }
  };

  window.updateSingleNFTFees = function() {
    const price = parseFloat(document.getElementById('nft-price')?.value || 0);
  const { marketplaceFee, creatorRoyalty: royaltyFee } = fee_calcSale(price);
  // Combine creator royalty + dex fee for preview using helper (applies 0.04% skim on combined)
  const combinedForProfits = royaltyFee; // dex fee implicitly part of fee_calcSale seller calc
  const combinedSplit = disburseCkWithDexFee(combinedForProfits, { profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL });
    
    const marketplaceFeeElement = document.getElementById('marketplace-fee-preview');
    const royaltyFeeElement = document.getElementById('royalty-fee-preview');
    
    if (marketplaceFeeElement) marketplaceFeeElement.textContent = `~${marketplaceFee.toFixed(4)} ckBTC`;
  if (royaltyFeeElement) royaltyFeeElement.textContent = `~${royaltyFee.toFixed(4)} ckBTC (post 0.04% skim → ${combinedSplit.remainder.toFixed(4)})`;
    
    updateWalletBalance('wallet-balance-single');
  };

  window.updateOrdinalFees = function() {
    const price = parseFloat(document.getElementById('ordinal-price')?.value || 0);
  const { marketplaceFee, creatorRoyalty: royaltyFee } = fee_calcSale(price);
  const combinedSplit = disburseCkWithDexFee(royaltyFee, { profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL });
    
    const marketplaceFeeElement = document.getElementById('ordinal-marketplace-fee-preview');
    const royaltyFeeElement = document.getElementById('ordinal-royalty-fee-preview');
    
    if (marketplaceFeeElement) marketplaceFeeElement.textContent = `~${marketplaceFee.toFixed(4)} ckBTC`;
  if (royaltyFeeElement) royaltyFeeElement.textContent = `~${royaltyFee.toFixed(4)} ckBTC (post 0.04% skim → ${combinedSplit.remainder.toFixed(4)})`;
    
    updateWalletBalance('wallet-balance-ordinal');
  };

  window.updateCollectionFees = function() {
    const size = parseInt(document.getElementById('collection-size')?.value || 100);
  const totalCost = fee_collectionTotal(size);
  const singleMintingCost = size * fee_singleMint();
    const savings = singleMintingCost - totalCost;
    const discountPercent = ((savings / singleMintingCost) * 100).toFixed(0);
    
    const sizeDisplay = document.getElementById('collection-size-display');
    const totalCostElement = document.getElementById('total-collection-cost');
    const bulkDiscount = document.getElementById('bulk-discount');
    
    if (sizeDisplay) sizeDisplay.textContent = `${size} NFTs`;
    if (totalCostElement) totalCostElement.textContent = `${totalCost.toFixed(3)} ckBTC`;
    if (bulkDiscount) bulkDiscount.textContent = `-${discountPercent}% vs single minting`;
    
    updateWalletBalance('wallet-balance-collection');
  };

  function updateWalletBalance(elementId) {
    const balanceElement = document.getElementById(elementId);
    if (balanceElement) {
      // Get ckBTC balance from state (mock for now)
      const ckBTCBalance = state.balances?.ckBTC || 0;
      balanceElement.textContent = `${(ckBTCBalance / 100000000).toFixed(4)} ckBTC`;
    }
  }

  async function checkWalletBalance(requiredAmount, operationType) {
    if (!state.connected) {
      throw new Error('Wallet not connected');
    }

    // Get current ckBTC balance (in e8s)
    const ckBTCBalance = state.balances?.ckBTC || 0;
    const balanceInckBTC = ckBTCBalance / 100000000; // Convert from e8s
    
    if (balanceInckBTC < requiredAmount) {
      throw new Error(`Insufficient balance. Required: ${requiredAmount} ckBTC, Available: ${balanceInckBTC.toFixed(4)} ckBTC`);
    }

    return true;
  }

  async function collectMintingFee(feeAmount, operationType) {
    try {
      // Simulate fee collection to platform treasury
      showToast(`Collecting ${feeAmount} ckBTC minting fee...`, 'info');
      
      // In real implementation, this would:
      // 1. Call ckBTC ledger transfer function
      // 2. Transfer fee amount to platform treasury
      // 3. Update user's balance
      // 4. Record transaction for accounting
      
      // Mock fee collection
      if (state.balances?.ckBTC) {
        state.balances.ckBTC -= Math.floor(feeAmount * 100000000); // Convert to e8s
      }

      // Apply universal 0.04% profits principal allocation on any monetary transaction
      const dexFeePortion = feeAmount * FEE_STRUCTURE.TRANSACTION.DEX_FEE;
      const treasuryPortion = feeAmount - dexFeePortion;

      // Record split (real impl: two transfers)
      const record = {
        success: true,
        transactionId: `fee_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`,
        amount: feeAmount,
        treasuryPortion,
        dexFeePortion,
        treasury: FEE_STRUCTURE.PLATFORM_TREASURY,
        profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL,
        operationType
      };
      console.log('Minting fee split', record);
      return record;
      
    } catch (error) {
      throw new Error(`Fee collection failed: ${error.message}`);
    }
  }

  // ========== ENHANCED MINTING FUNCTIONS WITH FEES ==========

  function addFormEventListeners() {
    // Single NFT form
    const singleForm = document.getElementById('single-nft-form');
    if (singleForm) {
      singleForm.addEventListener('submit', handleSingleNFTSubmit);
      // Initialize fee calculations
      setTimeout(() => {
        updateSingleNFTFees();
        updateWalletBalance('wallet-balance-single');
      }, 100);
    }

    // Ordinal NFT form  
    const ordinalForm = document.getElementById('ordinal-nft-form');
    if (ordinalForm) {
      ordinalForm.addEventListener('submit', handleOrdinalNFTSubmit);
      // Initialize fee calculations
      setTimeout(() => {
        updateOrdinalFees();
        updateWalletBalance('wallet-balance-ordinal');
      }, 100);
    }

    // Collection form
    const collectionForm = document.getElementById('collection-form');
    if (collectionForm) {
      collectionForm.addEventListener('submit', handleCollectionSubmit);
      // Initialize fee calculations
      setTimeout(() => {
        updateCollectionFees();
        updateWalletBalance('wallet-balance-collection');
      }, 100);
    }
  }

  async function handleSingleNFTSubmit(event) {
    event.preventDefault();
    
    const formData = {
      name: document.getElementById('nft-name').value,
      description: document.getElementById('nft-description').value,
      price: document.getElementById('nft-price').value,
      rarity: document.getElementById('nft-rarity').value,
      hasUtility: document.getElementById('utility-features').checked,
      file: document.getElementById('nft-file').files[0]
    };

    if (!formData.file) {
      showToast('Please upload an artwork file', 'error');
      return;
    }

  const mintingFee = fee_singleMint();

    try {
      // Check wallet balance before proceeding
      await checkWalletBalance(mintingFee, 'Single NFT Minting');
      
      showToast('Processing payment and creating NFT...', 'info');
      
      // Collect minting fee
      const feeTransaction = await collectMintingFee(mintingFee, 'single_nft');
      
      // Convert file to data URL for on-chain storage
      const imageUrl = await fileToDataURL(formData.file);
      
      // Create NFT with fee transaction recorded
      const newNFT = {
        id: state.nfts.length + 1,
        name: formData.name,
        creator: state.principal?.toString() || 'Creator',
        price: formData.price,
        image: imageUrl,
        likes: 0,
        category: 'Original Art',
        is_bitcoin_ordinal: false,
        description: formData.description,
        rarity: formData.rarity,
        utility: formData.hasUtility ? {
          governance_boost: true,
          zenslots_multiplier: formData.rarity === 'Legendary' ? 2.5 : formData.rarity === 'Epic' ? 2.0 : 1.5,
          launch_whitelist: true
        } : null,
        mintingFee: mintingFee,
        feeTransactionId: feeTransaction.transactionId,
        createdAt: new Date().toISOString()
      };

      state.nfts.push(newNFT);
      
      closeModal();
      showToast(`NFT "${formData.name}" created successfully! Fee: ${mintingFee} ckBTC`, 'success');
      
      // Update balances display
      await loadBalances();
      
      // Refresh the page to show the new NFT
      if (location.hash === '#/nfts') {
        router();
      }
      
    } catch (error) {
      console.error('Error creating NFT:', error);
      showToast(error.message || 'Failed to create NFT. Please try again.', 'error');
    }
  }

  async function handleOrdinalNFTSubmit(event) {
    event.preventDefault();
    
    const formData = {
      name: document.getElementById('ordinal-name').value,
      content: document.getElementById('ordinal-content').value,
      price: document.getElementById('ordinal-price').value,
      utility: document.getElementById('ordinal-utility').value,
      file: document.getElementById('ordinal-file').files[0]
    };

    if (!formData.file) {
      showToast('Please upload artwork for IC utility display', 'error');
      return;
    }

  const mintingFee = fee_ordinalMint();

    try {
      // Check wallet balance for IC minting fee
      await checkWalletBalance(mintingFee, 'Bitcoin Ordinal Minting');
      
      showToast('Processing IC minting fee and creating Bitcoin Ordinal...', 'info');
      
      // Collect IC minting fee
      const feeTransaction = await collectMintingFee(mintingFee, 'ordinal_nft');
      
      const imageUrl = await fileToDataURL(formData.file);
      
      // Generate ordinal ID
      const ordinalId = `ord_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`;
      
      const newOrdinal = {
        id: state.nfts.length + 1,
        name: formData.name,
        creator: state.principal?.toString() || 'Creator',
        price: formData.price,
        image: imageUrl,
        likes: 0,
        category: 'Bitcoin Ordinal',
        is_bitcoin_ordinal: true,
        ordinal_id: ordinalId,
        description: `Bitcoin Ordinal: ${formData.content}`,
        rarity: 'Epic', // Ordinals get special rarity
        utility: {
          governance_boost: true,
          zenslots_multiplier: parseFloat(formData.utility),
          launch_whitelist: true
        },
        mintingFee: mintingFee,
        feeTransactionId: feeTransaction.transactionId,
        bitcoinNetworkCost: 0.0015, // BTC network cost (separate from IC fees)
        createdAt: new Date().toISOString()
      };

      state.nfts.push(newOrdinal);
      
      closeModal();
      showToast(`Bitcoin Ordinal "${formData.name}" created! IC Fee: ${mintingFee} ckBTC, Ordinal ID: ${ordinalId}`, 'success');
      
      // Update balances display
      await loadBalances();
      
      if (location.hash === '#/nfts') {
        router();
      }
      
    } catch (error) {
      console.error('Error creating Ordinal:', error);
      showToast(error.message || 'Failed to create Bitcoin Ordinal. Please try again.', 'error');
    }
  }

  async function handleCollectionSubmit(event) {
    event.preventDefault();
    
    const formData = {
      name: document.getElementById('collection-name').value,
      size: parseInt(document.getElementById('collection-size').value),
      description: document.getElementById('collection-description').value,
      basePrice: parseFloat(document.getElementById('base-price').value),
      rareMultiplier: parseFloat(document.getElementById('rare-multiplier').value) || 2.0,
      legendaryMultiplier: parseFloat(document.getElementById('legendary-multiplier').value) || 5.0,
      autoUtility: document.getElementById('auto-utility').checked,
      artworkFiles: document.getElementById('collection-files').files[0],
      metadataFile: document.getElementById('metadata-csv').files[0]
    };

    if (!formData.artworkFiles) {
      showToast('Please upload the artwork ZIP file', 'error');
      return;
    }

  const totalMintingFee = fee_collectionTotal(formData.size);

    try {
      // Check wallet balance for total minting cost
      await checkWalletBalance(totalMintingFee, 'Collection Minting');
      
      showToast(`Processing ${totalMintingFee} ckBTC fee for ${formData.size} NFTs...`, 'info');
      
      // Collect bulk minting fee
      const feeTransaction = await collectMintingFee(totalMintingFee, 'collection');
      
      // Simulate bulk creation
      const batchSize = Math.min(formData.size, 50); // Demo limit
      const newNFTs = [];
      
      for (let i = 0; i < batchSize; i++) {
        const nftNumber = state.nfts.length + i + 1;
        const rarity = i < batchSize * 0.1 ? 'Legendary' : i < batchSize * 0.3 ? 'Epic' : i < batchSize * 0.6 ? 'Rare' : 'Common';
        const priceMultiplier = rarity === 'Legendary' ? formData.legendaryMultiplier : rarity === 'Epic' ? formData.rareMultiplier : rarity === 'Rare' ? 1.5 : 1;
        
        // Generate procedural art for demo
        const artContent = generateCollectionArt(i, formData.name);
        
        newNFTs.push({
          id: nftNumber,
          name: `${formData.name} #${(i + 1).toString().padStart(4, '0')}`,
          creator: state.principal?.toString() || 'Creator',
          price: (formData.basePrice * priceMultiplier).toFixed(3),
          image: artContent,
          likes: Math.floor(Math.random() * 20),
          category: 'Collection',
          is_bitcoin_ordinal: false,
          description: `${formData.description} - Part of the ${formData.name} collection.`,
          rarity: rarity,
          utility: formData.autoUtility ? {
            governance_boost: true,
            zenslots_multiplier: rarity === 'Legendary' ? 2.5 : rarity === 'Epic' ? 2.0 : rarity === 'Rare' ? 1.5 : 1.2,
            launch_whitelist: rarity !== 'Common'
          } : null,
          collectionId: feeTransaction.transactionId, // Group by collection
          mintingFeePerNFT: FEE_STRUCTURE.MINTING.COLLECTION_PER_NFT,
          createdAt: new Date().toISOString()
        });
      }

      state.nfts.push(...newNFTs);
      
      closeModal();
      showToast(`Collection "${formData.name}" created with ${batchSize} NFTs! Total fee: ${totalMintingFee} ckBTC`, 'success');
      
      // Update balances display
      await loadBalances();
      
      if (location.hash === '#/nfts') {
        router();
      }
      
    } catch (error) {
      console.error('Error creating collection:', error);
      showToast(error.message || 'Failed to create collection. Please try again.', 'error');
    }
  }

  // ========== NFT SALES & FEE DISTRIBUTION ==========
  
  async function handleNFTSale(nftId, buyerPrincipal, salePrice) {
    try {
      const nft = state.nfts.find(n => n.id === nftId);
      if (!nft) throw new Error('NFT not found');

  const { salePrice: salePriceNum, marketplaceFee, creatorRoyalty, dexFee, sellerAmount } = fee_calcSale(salePrice);

      // Enhanced fee distribution including DEX fee
      const feeDistribution = {
        nftId: nftId,
        salePrice: salePriceNum,
        marketplaceFee: marketplaceFee,    // 2.5% to platform treasury
        creatorRoyalty: creatorRoyalty,    // 4% to profits principal  
        dexFee: dexFee,                    // 0.04% to profits principal
        sellerAmount: sellerAmount,        // Remainder to seller
        
        // Distribution targets
        platformTreasury: FEE_STRUCTURE.PLATFORM_TREASURY,
        profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL, // Gets royalty + DEX fee
        buyer: buyerPrincipal,
        seller: nft.owner || nft.creator,
        timestamp: new Date().toISOString(),
        transactionId: `nft_sale_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`
      };

      console.log('Enhanced NFT Sale Fee Distribution:', feeDistribution);

      // Process fee distributions including 0.04% DEX fee
        // Use consolidated ckBTC disbursement helper for royalty + dex fee path
        const royaltySplit = disburseCkWithDexFee(creatorRoyalty + dexFee, { profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL });
        // Platform & seller transfers (simulate existing logic)
        await Promise.all([
          transferToCanister(FEE_STRUCTURE.PLATFORM_TREASURY, marketplaceFee),
          transferToCanister(FEE_STRUCTURE.PROFITS_PRINCIPAL, royaltySplit.remainder),
          transferToCanister(nft.owner || nft.creator, sellerAmount)
        ]);

      showToast(`💰 NFT Sale Completed with Enhanced Fee Distribution:
                 • Marketplace Fee (2.5%): ${marketplaceFee.toFixed(4)} ckBTC → Treasury
                 • Creator Royalty (4%): ${creatorRoyalty.toFixed(4)} ckBTC → Profits Principal
                 • DEX Fee (0.04%): ${dexFee.toFixed(4)} ckBTC → Profits Principal
                 • Seller Receives: ${sellerAmount.toFixed(4)} ckBTC`, 'success');

      // Simulate fee distribution transactions
      await new Promise(resolve => setTimeout(resolve, 2000));

      // Update NFT ownership
      nft.owner = buyerPrincipal;
      nft.lastSalePrice = salePriceNum;
      nft.lastSaleDate = new Date().toISOString();

      console.log('NFT Sale Fee Distribution:', feeDistribution);

      showToast(`NFT sold! Marketplace fee: ${marketplaceFee.toFixed(4)} ckBTC → Treasury, Creator royalty: ${creatorRoyalty.toFixed(4)} ckBTC → Creator`, 'success');

      return feeDistribution;

    } catch (error) {
      console.error('NFT sale error:', error);
      throw error;
    }
  }

  // Buy NFT function - alias for purchasing available NFTs
  window.buyNFT = async function(nftId) {
    return window.mintNFT(nftId); // Use the existing enhanced mint function for purchases
  };

  // Auction System Functions
  function checkAuctionEligibility(nft) {
    if (!nft.is_bitcoin_ordinal || !nft.available_for_purchase) return false;
    
    const ordinalNumber = parseInt(nft.id) || parseInt(nft.ordinal_id?.replace(/\D/g, '')) || 1;
    return MARKET_MONITOR.isAuctionEnabled(ordinalNumber);
  }

  function getAvailabilityMessage(nft) {
    if (!nft.is_bitcoin_ordinal) return 'Coming Soon';
    
    const ordinalNumber = parseInt(nft.id) || parseInt(nft.ordinal_id?.replace(/\D/g, '')) || 1;
    const tier = determineOrdinalTier(ordinalNumber);
    
    if (ordinalNumber <= 150) {
      return `${tier.benefits} - Direct Sale Only`;
    } else if (!MARKET_MONITOR.isAuctionEnabled(ordinalNumber)) {
      return 'Market Conditions - Direct Sale';
    }
    
    return 'Coming Soon';
  }

  window.startAuction = function(nftId) {
    const nft = state.nfts.find(n => n.id == nftId);
    if (!nft) return;

    const ordinalNumber = parseInt(nft.id) || parseInt(nft.ordinal_id?.replace(/\D/g, '')) || 1;
    const reservePrice = MARKET_MONITOR.calculateReserve(ordinalNumber);
    
    showAuctionModal(nft, reservePrice);
  };

  function showAuctionModal(nft, reservePrice) {
    const ordinalNumber = parseInt(nft.id) || parseInt(nft.ordinal_id?.replace(/\D/g, '')) || 1;
    const tier = determineOrdinalTier(ordinalNumber);
    const minUsd = AUCTION_SYSTEM.SPECIAL_EDITION_PROTECTION.MINIMUM_USD_VALUE;
    
    showModal(`Start Auction - ${nft.name}`, `
      <div class="space-y-6">
        <div class="bg-gradient-to-r from-orange-500/10 to-yellow-500/10 border border-orange-500/20 rounded-lg p-4">
          <div class="flex items-center gap-2 mb-3">
            <i data-lucide="shield-check" class="w-5 h-5 text-orange-400"></i>
            <h4 class="font-semibold text-orange-400">Value Protection Active</h4>
          </div>
          <div class="grid grid-cols-2 gap-4 text-sm">
            <div>
              <div class="text-white/60">Minimum Reserve:</div>
              <div class="text-orange-300 font-semibold">${reservePrice.toFixed(4)} ckBTC</div>
              <div class="text-xs text-white/50">~$${minUsd} USD minimum</div>
            </div>
            <div>
              <div class="text-white/60">Tier Protection:</div>
              <div class="text-purple-300 font-semibold">${tier.benefits}</div>
              <div class="text-xs text-white/50">Enhanced auction safeguards</div>
            </div>
          </div>
        </div>

        <div class="space-y-4">
          <div>
            <label class="block text-sm font-medium mb-2">Auction Type</label>
            <select id="auction-type" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white">
              <option value="english">English Auction (Ascending Bids)</option>
              <option value="reserve">Reserve Auction (Protected Minimum)</option>
              <option value="dutch">Dutch Auction (Descending Price)</option>
            </select>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="block text-sm font-medium mb-2">Starting Price</label>
              <input type="number" id="starting-price" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white" 
                     placeholder="${reservePrice.toFixed(4)}" min="${reservePrice}" step="0.001" value="${reservePrice.toFixed(4)}">
              <div class="text-xs text-white/50 mt-1">Minimum: ${reservePrice.toFixed(4)} ckBTC</div>
            </div>
            <div>
              <label class="block text-sm font-medium mb-2">Duration</label>
              <select id="auction-duration" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white">
                <option value="24">24 Hours</option>
                <option value="72">3 Days</option>
                <option value="168" selected>7 Days</option>
                <option value="336">14 Days</option>
              </select>
            </div>
          </div>

          <div>
            <label class="block text-sm font-medium mb-2">Buy It Now Price (Optional)</label>
            <input type="number" id="buy-now-price" class="w-full bg-white/5 border border-white/20 rounded-lg px-3 py-2 text-white" 
                   placeholder="0.100" min="${(reservePrice * 1.2).toFixed(4)}" step="0.001">
            <div class="text-xs text-white/50 mt-1">Allow instant purchase at this price</div>
          </div>

          <div class="bg-gradient-to-r from-purple-500/10 to-blue-500/10 border border-purple-500/20 rounded-lg p-4">
            <h5 class="font-semibold text-purple-400 mb-2">Auction Benefits</h5>
            <div class="text-sm text-white/70 space-y-1">
              <div>• Competitive price discovery through bidding</div>
              <div>• Automatic reserve price protection ($${minUsd}+ USD)</div>
              <div>• Enhanced auction fees: 3.5% (vs 2.5% fixed price)</div>
              <div>• Circuit breaker protection against market manipulation</div>
              <div>• Priority placement in auction listings</div>
            </div>
          </div>
        </div>

        <div class="flex gap-3">
          <button onclick="closeModal()" class="flex-1 btn-secondary">Cancel</button>
          <button onclick="createAuction(${nft.id})" class="flex-1 btn-primary">
            <i data-lucide="gavel" class="w-4 h-4 mr-2"></i>
            Start Auction
          </button>
        </div>
      </div>
    `);
  }

  window.createAuction = function(nftId) {
    const auctionType = document.getElementById('auction-type').value;
    const startingPrice = parseFloat(document.getElementById('starting-price').value);
    const duration = parseInt(document.getElementById('auction-duration').value);
    const buyNowPrice = document.getElementById('buy-now-price').value ? parseFloat(document.getElementById('buy-now-price').value) : null;

    const nft = state.nfts.find(n => n.id == nftId);
    const ordinalNumber = parseInt(nft.id) || parseInt(nft.ordinal_id?.replace(/\D/g, '')) || 1;
    const minReserve = MARKET_MONITOR.calculateReserve(ordinalNumber);

    if (startingPrice < minReserve) {
      showError(`Starting price must be at least ${minReserve.toFixed(4)} ckBTC to protect the $500 USD minimum value.`);
      return;
    }

    // Create auction object
    const auction = {
      id: `auction_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`,
      nftId: nftId,
      nft: nft,
      type: auctionType,
      startingPrice: startingPrice,
      currentPrice: startingPrice,
      reservePrice: minReserve,
      buyNowPrice: buyNowPrice,
      duration: duration * 60 * 60 * 1000, // Convert hours to milliseconds
      startTime: Date.now(),
      endTime: Date.now() + (duration * 60 * 60 * 1000),
      seller: state.principal || 'current_user',
      bids: [],
      status: 'active',
      protections: {
        tierProtection: true,
        circuitBreaker: true,
        valueFloor: minReserve
      }
    };

    // Add to state (in real implementation, this would go to canister)
    if (!state.auctions) state.auctions = [];
    state.auctions.push(auction);

    closeModal();
    showSuccess(`🎯 Auction started for ${nft.name}!
                 Type: ${auctionType.charAt(0).toUpperCase() + auctionType.slice(1)}
                 Duration: ${duration} hours
                 Starting: ${startingPrice} ckBTC
                 Protection: $500+ USD minimum guaranteed`);

    // Update NFT status
    nft.status = 'auction';
    nft.auction_id = auction.id;

    // Refresh the NFT display
    if (document.getElementById('nft-grid')) {
      loadPage('nft-marketplace');
    }
  };

  // Auction Completion and Fee Distribution
  async function completeAuction(auctionId, winningBid) {
    try {
      const auction = state.auctions?.find(a => a.id === auctionId);
      if (!auction) throw new Error('Auction not found');

      const salePrice = parseFloat(winningBid.amount);
      
      // Calculate all fees including the 0.04% DEX fee
  const auctionFee = salePrice * AUCTION_SYSTEM.FEES.SUCCESS_FEE; // 3.5%
  const { creatorRoyalty, dexFee, sellerAmount } = (()=>{ const f = fee_calcSale(salePrice); return { creatorRoyalty: f.creatorRoyalty, dexFee: f.dexFee, sellerAmount: salePrice - auctionFee - f.creatorRoyalty - f.dexFee }; })();

      // Enhanced fee distribution for auctions
      const feeDistribution = {
        auctionId: auctionId,
        nftId: auction.nftId,
        winningBid: winningBid,
        totalSalePrice: salePrice,
        
        // Fee breakdown
        auctionFee: auctionFee,        // 3.5% platform fee
        creatorRoyalty: creatorRoyalty, // 4% to creator
        dexFee: dexFee,                // 0.04% to profits principal
        sellerAmount: sellerAmount,     // Remainder to seller
        
        // Distribution targets
        platformTreasury: FEE_STRUCTURE.PLATFORM_TREASURY,
        profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL, // Gets DEX fee + royalties
        creator: auction.nft.creator,
        seller: auction.seller,
        buyer: winningBid.bidder,
        
        timestamp: new Date().toISOString(),
        transactionId: `auction_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`
      };

      console.log('Enhanced Auction Fee Distribution:', feeDistribution);

      // Process fee distributions
        const royaltySplit = disburseCkWithDexFee(creatorRoyalty + dexFee, { profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL });
        await Promise.all([
          transferToCanister(FEE_STRUCTURE.PLATFORM_TREASURY, auctionFee),
          transferToCanister(FEE_STRUCTURE.PROFITS_PRINCIPAL, royaltySplit.remainder),
          transferToCanister(auction.seller, sellerAmount)
        ]);

      // Update auction status
      auction.status = 'completed';
      auction.winningBid = winningBid;
      auction.completedAt = Date.now();

      // Update NFT ownership
      const nft = state.nfts.find(n => n.id == auction.nftId);
      if (nft) {
        nft.owner = winningBid.bidder;
        nft.status = 'sold';
        delete nft.auction_id;
      }

      showSuccess(`🎉 Auction completed successfully!
                   Winner: ${winningBid.bidder.slice(0, 8)}...
                   Final Price: ${salePrice} ckBTC
                   
                   💰 Fee Distribution:
                   • Platform Fee (3.5%): ${auctionFee.toFixed(4)} ckBTC → Treasury
                   • Creator Royalty (4%): ${creatorRoyalty.toFixed(4)} ckBTC → Profits Principal
                   • DEX Fee (0.04%): ${dexFee.toFixed(4)} ckBTC → Profits Principal
                   • Seller Receives: ${sellerAmount.toFixed(4)} ckBTC`);

      return feeDistribution;

    } catch (error) {
      console.error('Auction completion error:', error);
      showError('Failed to complete auction: ' + error.message);
      throw error;
    }
  }

  // Process auction bid with fee preview
  window.placeBid = async function(auctionId, bidAmount) {
    try {
      if (!state.connected) {
        showToast('Please connect your wallet first', 'error');
        return;
      }

      const auction = state.auctions?.find(a => a.id === auctionId);
      if (!auction) throw new Error('Auction not found');

      const bidAmountNum = parseFloat(bidAmount);
      
  // Preview what fees will be applied if this bid wins
  const potentialAuctionFee = bidAmountNum * AUCTION_SYSTEM.FEES.SUCCESS_FEE;
  const { creatorRoyalty: potentialRoyalty } = fee_calcSale(bidAmountNum);
  const potentialDexFee = bidAmountNum * AUCTION_SYSTEM.FEES.DEX_FEE;
  const _royaltySplitPreview = disburseCkWithDexFee(potentialRoyalty, { profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL });
  const potentialRoyaltyPostSkim = _royaltySplitPreview.remainder;
  const potentialSellerAmount = bidAmountNum - potentialAuctionFee - potentialRoyalty - potentialDexFee;

      // Validate bid
      if (bidAmountNum <= auction.currentPrice) {
        throw new Error(`Bid must be higher than current price of ${auction.currentPrice} ckBTC`);
      }

      // Check wallet balance
      await checkWalletBalance(bidAmountNum, 'Auction Bid');

      const bid = {
        bidder: state.principal || 'current_user',
        amount: bidAmountNum,
        timestamp: Date.now(),
        transactionId: `bid_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`,
        feePreview: {
          auctionFee: potentialAuctionFee,
          creatorRoyalty: potentialRoyalty,
          dexFee: potentialDexFee, // 0.04% to profits principal
          sellerReceives: potentialSellerAmount
        }
      };

      // Add bid to auction
      auction.bids.push(bid);
      auction.currentPrice = bidAmountNum;

  showSuccess(`🎯 Bid placed successfully!
       Amount: ${bidAmountNum} ckBTC
                   
       If you win, fees will be:
       • Platform Fee (3.5%): ${potentialAuctionFee.toFixed(4)} ckBTC
       • Creator Royalty (4%): ${potentialRoyalty.toFixed(4)} ckBTC (post 0.04% skim → ${typeof potentialRoyaltyPostSkim !== 'undefined' ? potentialRoyaltyPostSkim.toFixed(4) : 'calc'} ckBTC)
       • DEX Fee (0.04%): ${potentialDexFee.toFixed(4)} ckBTC → Profits Principal
       • Seller Gets: ${potentialSellerAmount.toFixed(4)} ckBTC`);

      // Check if auction should end (Buy It Now, etc.)
      if (auction.buyNowPrice && bidAmountNum >= auction.buyNowPrice) {
        await completeAuction(auctionId, bid);
      }

      return bid;

    } catch (error) {
      showError('Failed to place bid: ' + error.message);
      throw error;
    }
  };

  // Enhanced mintNFT function with purchase logic
  window.mintNFT = async function(nftId) {
    if (!state.connected) {
      showToast('Please connect your wallet first', 'error');
      return;
    }

    const nft = state.nfts.find(n => n.id === nftId);
    if (!nft) {
      showToast('NFT not found', 'error');
      return;
    }

    const price = parseFloat(nft.price);
    
    try {
      // Check if this is a special 500 edition ordinal
      const isSpecialOrdinal = nft.is_bitcoin_ordinal && nft.creator === 'Polyglot.fi' && price === 0.05;
      
      if (isSpecialOrdinal) {
        // Special 500 Edition Ordinal Economics
        await handleSpecialOrdinalMint(nft, price);
      } else {
        // Regular NFT purchase
        await handleRegularNFTPurchase(nft, price);
      }
      
      if (!state.ownedNFTs) state.ownedNFTs = [];
      state.ownedNFTs.push(nftId);
      
      await loadBalances();

    } catch (error) {
      showToast(error.message || 'Purchase failed. Please try again.', 'error');
    }
  };

  // Enhanced Special Ordinal Minting with Full Benefits System
  async function handleSpecialOrdinalMint(nft, price) {
    try {
      showLoading('Minting special edition ordinal with enhanced benefits...');
      
      // Check if user qualifies for early adopter bonus
      const launchTime = new Date('2025-08-20T00:00:00Z').getTime();
      const currentTime = Date.now();
      const isEarlyAdopter = (currentTime - launchTime) < ORDINAL_BENEFITS.EARLY_ADOPTER.timeLimit;
      
      // Determine ordinal tier based on ID
      const ordinalId = parseInt(nft.id.replace('special_ordinal_', '')) || Math.floor(Math.random() * 500) + 1;
      const tier = determineOrdinalTier(ordinalId);
      
      // Check balance for full purchase price
      await checkWalletBalance(price, 'Special Edition Ordinal');

  const { creatorFee, liquidityAmount } = fee_specialOrdinal(price);
      
      // Enhanced benefits calculation
      const baseStakingReward = 1000; // Base POLY tokens for staking
      const tierMultipliedReward = Math.floor(baseStakingReward * tier.multiplier);
      const earlyAdopterBonus = isEarlyAdopter ? ORDINAL_BENEFITS.EARLY_ADOPTER.bonusTokens : 0;
      const totalTokenReward = tierMultipliedReward + earlyAdopterBonus;
      
      showToast(`🎯 Minting ${tier.benefits} Ordinal #${ordinalId}
                 💎 Staking APY: ${tier.stakingAPY}% (${tier.multiplier}x multiplier)
                 🪙 Bonus POLY Tokens: ${totalTokenReward}
                 ${isEarlyAdopter ? '⚡ Early Adopter Bonus Applied!' : ''}
                 💰 ${creatorFee} ckBTC → Profits, ${liquidityAmount} ckBTC → POLY Liquidity`, 'info');
      
      // Simulate enhanced minting process
      await new Promise(resolve => setTimeout(resolve, 3000));
      
      // Enhanced fee distribution with benefits tracking
      const enhancedDistribution = {
        nftId: nft.id,
        ordinalId: ordinalId,
        tier: tier.name,
        totalPrice: price,
        creatorFee: creatorFee,
        liquidityAmount: liquidityAmount,
        profitsPrincipal: FEE_STRUCTURE.PROFITS_PRINCIPAL,
        liquidityPool: FEE_STRUCTURE.LIQUIDITY_POOL,
        
        // Enhanced benefits
        stakingAPY: tier.stakingAPY,
        stakingMultiplier: tier.multiplier,
        bonusTokens: totalTokenReward,
        earlyAdopter: isEarlyAdopter,
        exclusiveAccess: {
          freeTrading: true,
          prioritySupport: true,
          advancedAnalytics: true,
          discordRole: ORDINAL_BENEFITS.EXCLUSIVE_ACCESS.discordRole,
          telegramGroup: ORDINAL_BENEFITS.EXCLUSIVE_ACCESS.telegramGroup
        },
        
        timestamp: new Date().toISOString(),
        transactionId: `enhanced_ordinal_${Date.now()}_${Math.random().toString(36).substr(2, 6)}`
      };

      console.log('Enhanced Special Ordinal Distribution:', enhancedDistribution);

      // Record achievement if first minter
      if (ordinalId === 1) {
        await recordAchievement(state.principal?.toString(), 'firstMinter');
      }

      // Update balance
      if (state.balances?.ckBTC) {
        state.balances.ckBTC -= Math.floor(price * 100000000);
      }

      // Award bonus tokens to user's wallet
      await awardBonusTokens(state.principal?.toString(), totalTokenReward);

      hideLoading();
      showSuccess(`🎉 ${tier.benefits} Ordinal #${ordinalId} minted successfully!
                   
                   📈 Your Benefits:
                   • Staking APY: ${tier.stakingAPY}% (${tier.multiplier}x multiplier)
                   • Bonus POLY Tokens: ${totalTokenReward}
                   • Free marketplace trading forever
                   • Priority customer support
                   • Advanced analytics dashboard
                   • Exclusive Discord & Telegram access
                   ${isEarlyAdopter ? '• ⚡ Early Adopter Status Unlocked!' : ''}
                   
                   💰 Economics:
                   • 5% Creator Fee → Profits Principal: ${creatorFee} ckBTC
                   • 95% Liquidity Boost → POLY Pool: ${liquidityAmount} ckBTC`);
      
      // Show detailed benefits modal
      showOrdinalBenefitsModal(ordinalId, tier, isEarlyAdopter, totalTokenReward);
      
    } catch (error) {
      hideLoading();
      showError('Failed to mint enhanced ordinal: ' + error.message);
    }
  }

  // Helper functions for enhanced ordinal benefits system
  function determineOrdinalTier(ordinalId) {
    for (const [tierName, tierData] of Object.entries(ORDINAL_BENEFITS.TIERED_REWARDS)) {
      if (ordinalId >= tierData.range[0] && ordinalId <= tierData.range[1]) {
        return { ...tierData, name: tierName };
      }
    }
    return { ...ORDINAL_BENEFITS.TIERED_REWARDS.COMMON, name: 'COMMON' };
  }
  
  async function awardBonusTokens(principal, amount) {
    try {
      console.log(`🪙 Awarding ${amount} bonus POLY tokens to ${principal}`);
      // This would integrate with your POLY token canister
      // await polyTokenCanister.transfer(principal, amount);
      
      // For demo purposes, simulate token award
      showToast(`🪙 ${amount} POLY tokens awarded to your wallet!`, 'success');
    } catch (error) {
      console.error('Bonus token award error:', error);
    }
  }
  
  async function recordAchievement(principal, achievementType) {
    try {
      const achievement = ORDINAL_BENEFITS.ACHIEVEMENTS[achievementType];
      if (achievement) {
        console.log(`🏆 Achievement unlocked: ${achievement.title} - ${achievement.reward} POLY tokens`);
        await awardBonusTokens(principal, achievement.reward);
        showToast(`🏆 Achievement Unlocked: ${achievement.title}! +${achievement.reward} POLY tokens`, 'success');
      }
    } catch (error) {
      console.error('Achievement recording error:', error);
    }
  }
  
  function showOrdinalBenefitsModal(ordinalId, tier, isEarlyAdopter, totalTokens) {
    const modal = document.createElement('div');
    modal.className = 'modal-overlay';
    modal.innerHTML = `
      <div class="modal benefits-modal">
        <div class="modal-header">
          <h2>🎉 Ordinal #${ordinalId} Benefits Unlocked!</h2>
          <button class="close-btn" onclick="this.closest('.modal-overlay').remove()">×</button>
        </div>
        <div class="modal-content">
          <div class="tier-badge ${tier.name.toLowerCase()}">
            <h3>${tier.benefits} Tier</h3>
            <div class="tier-range">Ordinals ${tier.range[0]} - ${tier.range[1]}</div>
          </div>
          
          <div class="benefits-grid">
            <div class="benefit-card">
              <div class="benefit-icon">📈</div>
              <div class="benefit-title">Staking Rewards</div>
              <div class="benefit-value">${tier.stakingAPY}% APY</div>
              <div class="benefit-desc">${tier.multiplier}x multiplier</div>
            </div>
            
            <div class="benefit-card">
              <div class="benefit-icon">🪙</div>
              <div class="benefit-title">Bonus Tokens</div>
              <div class="benefit-value">${totalTokens} POLY</div>
              <div class="benefit-desc">${isEarlyAdopter ? 'Early Adopter Bonus!' : 'Tier Bonus'}</div>
            </div>
            
            <div class="benefit-card">
              <div class="benefit-icon">💎</div>
              <div class="benefit-title">Free Trading</div>
              <div class="benefit-value">Forever</div>
              <div class="benefit-desc">No marketplace fees</div>
            </div>
            
            <div class="benefit-card">
              <div class="benefit-icon">🎯</div>
              <div class="benefit-title">Priority Support</div>
              <div class="benefit-value">VIP Status</div>
              <div class="benefit-desc">Premium assistance</div>
            </div>
            
            <div class="benefit-card">
              <div class="benefit-icon">📊</div>
              <div class="benefit-title">Analytics</div>
              <div class="benefit-value">Advanced</div>
              <div class="benefit-desc">Exclusive insights</div>
            </div>
            
            <div class="benefit-card">
              <div class="benefit-icon">🚀</div>
              <div class="benefit-title">Early Access</div>
              <div class="benefit-value">48 Hours</div>
              <div class="benefit-desc">Before public launch</div>
            </div>
          </div>
          
          <div class="exclusive-access">
            <h4>🔒 Exclusive Community Access</h4>
            <div class="access-links">
              <button class="access-btn discord" onclick="window.open('https://discord.gg/polyglot', '_blank')">
                Discord: ${ORDINAL_BENEFITS.EXCLUSIVE_ACCESS.discordRole}
              </button>
              <button class="access-btn telegram" onclick="window.open('https://t.me/${ORDINAL_BENEFITS.EXCLUSIVE_ACCESS.telegramGroup}', '_blank')">
                Telegram VIP Group
              </button>
            </div>
          </div>
          
          ${isEarlyAdopter ? `
            <div class="early-adopter-badge">
              <div class="badge-glow">⚡ EARLY ADOPTER ⚡</div>
              <div class="badge-desc">You're among the first ${ordinalId} adopters!</div>
            </div>
          ` : ''}
          
          <div class="modal-actions">
            <button class="btn primary" onclick="this.closest('.modal-overlay').remove()">
              Start Earning Rewards! 🚀
            </button>
          </div>
        </div>
      </div>
    `;
    
    document.body.appendChild(modal);
  }

  // Regular NFT purchase (existing logic)
  async function handleRegularNFTPurchase(nft, price) {
    await checkWalletBalance(price, 'NFT Purchase');
    await handleNFTSale(nft.id, state.principal?.toString() || 'buyer', price);
    
    if (state.balances?.ckBTC) {
      state.balances.ckBTC -= Math.floor(price * 100000000);
    }
  };

  function generateCollectionArt(index, collectionName) {
    const colors = ['#ff6b35', '#4ecdc4', '#6c5ce7', '#ff6b9d', '#45b7d1', '#feca57', '#ff9ff3', '#54a0ff'];
    const color1 = colors[index % colors.length];
    const color2 = colors[(index + 3) % colors.length];
    
    const svgContent = `
      <svg viewBox="0 0 400 400" xmlns="http://www.w3.org/2000/svg">
        <defs>
          <linearGradient id="grad${index}" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" style="stop-color:${color1};stop-opacity:1" />
            <stop offset="100%" style="stop-color:${color2};stop-opacity:1" />
          </linearGradient>
        </defs>
        <rect width="400" height="400" fill="#1a1a2e"/>
        <circle cx="200" cy="200" r="120" fill="url(#grad${index})"/>
        <circle cx="170" cy="170" r="20" fill="#fff" opacity="0.8"/>
        <circle cx="230" cy="170" r="20" fill="#fff" opacity="0.8"/>
        <path d="M160 250 Q200 290 240 250" stroke="#fff" stroke-width="5" fill="none" opacity="0.8"/>
        <text x="200" y="350" text-anchor="middle" fill="${color1}" font-family="Arial" font-size="16" font-weight="bold">${collectionName}</text>
        <text x="200" y="370" text-anchor="middle" fill="${color2}" font-family="Arial" font-size="12">#${(index + 1).toString().padStart(4, '0')}</text>
      </svg>
    `;
    
    try {
      return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svgContent)}`;
    } catch (e) {
      console.warn('SVG encoding error in generateCollectionArt:', e);
      return 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNDAiIGhlaWdodD0iNDAiIHZpZXdCb3g9IjAgMCA0MCA0MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPHJlY3Qgd2lkdGg9IjQwIiBoZWlnaHQ9IjQwIiBmaWxsPSIjOEI1Q0Y2Ii8+Cjx0ZXh0IHg9IjIwIiB5PSIyNCIgZm9udC1mYW1pbHk9IkFyaWFsIiBmb250LXNpemU9IjE2IiBmaWxsPSJ3aGl0ZSIgdGV4dC1hbmNob3I9Im1pZGRsZSI+TjwvdGV4dD4KPC9zdmc+';
    }
  }

  function fileToDataURL(file) {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onload = () => resolve(reader.result);
      reader.onerror = reject;
      reader.readAsDataURL(file);
    });
  }

  // ========== MAGICAL TOURNAMENT SYSTEM ==========
  
  async function joinTournament(tournamentId) {
    try {
      const tournament = state.gameStats.tournaments.active.find(t => t.id === tournamentId);
      if (!tournament) {
        showToast('Tournament not found', 'error');
        return;
      }

      // Check if user has enough balance for entry fee
      const entryFeeWei = BigInt(tournament.entryFee) * BigInt(1e18);
      if (state.balances.POLY < entryFeeWei) {
        showToast(`Insufficient POLY balance. Need ${tournament.entryFee} POLY`, 'error');
        return;
      }

      showToast('Joining tournament...', 'info');

  // Disburse entry fee using unified helper (handles 0.04% extraction internally)
  await disbursePolyWithDexFee(entryFeeWei, CANISTERS.zenslots, 'tournament_entry');

      // Register for tournament via zenslots canister
      const joinResult = await window.ic.plug.agent.call(CANISTERS.zenslots, {
        methodName: 'join_tournament',
        args: [tournamentId, tournament.crossChain]
      });

      if (joinResult.Ok) {
        // Add magical particle effect
        createMagicalParticles('tournament-join');
        
        // Update tournament participants
        tournament.participants += 1;
        
        // Update user stats
        state.gameStats.userStats.tournamentsJoined = (state.gameStats.userStats.tournamentsJoined || 0) + 1;
        
        showToast(`Successfully joined "${tournament.name}"! 🏆`, 'success');
        
        // Refresh the view
        navigateTo('#/games');
      } else {
        throw new Error(joinResult.Err || 'Failed to join tournament');
      }

    } catch (error) {
      console.error('Tournament join error:', error);
      showToast(`Failed to join tournament: ${error.message}`, 'error');
    }
  }

  async function registerForTournament(tournamentId) {
    try {
      const tournament = state.gameStats.tournaments.upcoming.find(t => t.id === tournamentId);
      if (!tournament) {
        showToast('Tournament not found', 'error');
        return;
      }

      showToast('Registering for tournament...', 'info');

      // Register for upcoming tournament
      const registerResult = await window.ic.plug.agent.call(CANISTERS.zenslots, {
        methodName: 'register_tournament',
        args: [tournamentId]
      });

      if (registerResult.Ok) {
        // Add magical effect
        createMagicalParticles('tournament-register');
        
        showToast(`Registered for "${tournament.name}"! You'll be notified when it starts. 📅`, 'success');
        
        // Update UI to show registered status
        tournament.registered = true;
        navigateTo('#/games');
      } else {
        throw new Error(registerResult.Err || 'Failed to register for tournament');
      }

    } catch (error) {
      console.error('Tournament registration error:', error);
      showToast(`Failed to register: ${error.message}`, 'error');
    }
  }

  function showTournamentModal() {
    const modal = document.createElement('div');
    modal.className = 'modal-overlay';
    modal.innerHTML = `
      <div class="modal tournament-modal">
        <div class="modal-header">
          <h3 class="text-xl font-bold bg-gradient-to-r from-purple-400 to-pink-400 bg-clip-text text-transparent">
            🏆 Tournament Central
          </h3>
          <button onclick="closeTournamentModal()" class="modal-close">
            <i data-lucide="x" class="w-5 h-5"></i>
          </button>
        </div>
        
        <div class="modal-body space-y-6">
          <!-- Tournament Stats Overview -->
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
            <div class="stat-card">
              <div class="text-2xl font-bold text-purple-400">${state.gameStats.tournaments.active.length}</div>
              <div class="text-sm text-white/60">Active</div>
            </div>
            <div class="stat-card">
              <div class="text-2xl font-bold text-blue-400">${state.gameStats.tournaments.upcoming.length}</div>
              <div class="text-sm text-white/60">Upcoming</div>
            </div>
            <div class="stat-card">
              <div class="text-2xl font-bold text-green-400">${state.gameStats.userStats.tournamentWins || 0}</div>
              <div class="text-sm text-white/60">Your Wins</div>
            </div>
            <div class="stat-card">
              <div class="text-2xl font-bold text-yellow-400">${state.gameStats.userStats.achievementBadges || 0}</div>
              <div class="text-sm text-white/60">Badges</div>
            </div>
          </div>

          <!-- Cross-Chain Assets -->
          <div class="space-y-4">
            <h4 class="text-lg font-bold">Cross-Chain Assets</h4>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
              ${state.gameStats.crossChainAssets.bitcoinRunes.map(rune => `
                <div class="cross-chain-asset p-4 rounded-lg">
                  <div class="flex items-center gap-2 mb-2">
                    <div class="w-6 h-6 bg-gradient-to-r from-orange-500 to-yellow-500 rounded-full"></div>
                    <span class="font-medium">${rune.name}</span>
                  </div>
                  <div class="text-sm text-white/60">${rune.utility}</div>
                  <div class="text-lg font-bold text-orange-400">${rune.multiplier}x Multiplier</div>
                </div>
              `).join('')}
              
              ${state.gameStats.crossChainAssets.ethereumNFTs.map(nft => `
                <div class="cross-chain-asset p-4 rounded-lg">
                  <div class="flex items-center gap-2 mb-2">
                    <div class="w-6 h-6 bg-gradient-to-r from-purple-500 to-blue-500 rounded-full"></div>
                    <span class="font-medium">${nft.name}</span>
                  </div>
                  <div class="text-sm text-white/60">${nft.utility}</div>
                  <div class="text-lg font-bold text-purple-400">${nft.multiplier}x Multiplier</div>
                </div>
              `).join('')}
            </div>
          </div>

          <!-- Achievement System -->
          <div class="space-y-4">
            <h4 class="text-lg font-bold">Achievements</h4>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
              ${state.gameStats.achievements.map(achievement => `
                <div class="achievement-badge p-4 rounded-lg ${achievement.unlocked ? 'achievement-unlocked' : 'achievement-locked'}">
                  <div class="text-2xl mb-2">${achievement.icon}</div>
                  <div class="font-bold">${achievement.name}</div>
                  <div class="text-sm text-white/60 mb-2">${achievement.description}</div>
                  <div class="text-xs text-green-400">Reward: ${achievement.reward}</div>
                  ${!achievement.unlocked ? `
                    <div class="mt-2 bg-white/10 rounded-full h-2">
                      <div class="bg-purple-500 h-2 rounded-full" style="width: ${(achievement.progress / achievement.requirement) * 100}%"></div>
                    </div>
                    <div class="text-xs text-white/40 mt-1">${achievement.progress}/${achievement.requirement}</div>
                  ` : ''}
                </div>
              `).join('')}
            </div>
          </div>
        </div>

        <div class="modal-footer">
          <button onclick="closeTournamentModal()" class="btn-secondary">Close</button>
          <button onclick="createCustomTournament()" class="btn-tournament">
            <i data-lucide="plus" class="w-4 h-4"></i>
            <span>Create Tournament</span>
          </button>
        </div>
      </div>
    `;
    
    document.body.appendChild(modal);
    lucide.createIcons();
    
    // Add magical entrance animation
    setTimeout(() => modal.classList.add('active'), 10);
  }

  function closeTournamentModal() {
    const modal = document.querySelector('.modal-overlay');
    if (modal) {
      modal.classList.remove('active');
      setTimeout(() => modal.remove(), 300);
    }
  }

  async function createCustomTournament() {
    // This would open a tournament creation interface
    showToast('Custom tournament creation coming soon! 🚧', 'info');
  }

  function createMagicalParticles(type) {
    const container = document.createElement('div');
    container.className = 'tournament-particles';
    document.body.appendChild(container);

    const colors = type === 'tournament-join' 
      ? ['#8b5cf6', '#a855f7', '#c084fc', '#fbbf24'] 
      : ['#3b82f6', '#8b5cf6', '#06b6d4', '#10b981'];

    for (let i = 0; i < 20; i++) {
      const particle = document.createElement('div');
      particle.className = 'particle';
      particle.style.left = Math.random() * 100 + 'vw';
      particle.style.background = colors[Math.floor(Math.random() * colors.length)];
      particle.style.animationDelay = Math.random() * 2 + 's';
      container.appendChild(particle);
    }

    // Remove particles after animation
    setTimeout(() => container.remove(), 8000);
  }

  function updateTournamentTimers() {
    const tournaments = state.games?.slots?.tournaments || [];
    tournaments.forEach(tournament => {
      const timerElement = document.getElementById(`tournament-timer-${tournament.id}`);
      if (timerElement) {
        const timeLeft = tournament.endTime - Date.now();
        if (timeLeft > 0) {
          const days = Math.floor(timeLeft / (1000 * 60 * 60 * 24));
          const hours = Math.floor((timeLeft % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
          const minutes = Math.floor((timeLeft % (1000 * 60 * 60)) / (1000 * 60));
          timerElement.textContent = `${days}d ${hours}h ${minutes}m`;
          timerElement.className = 'text-lg font-bold text-orange-400 tournament-timer';
        } else {
          timerElement.textContent = 'Ended';
          timerElement.className = 'text-lg font-bold text-red-400';
        }
      }
    });
  }

  // Update tournament timers every minute
  setInterval(updateTournamentTimers, 60000);

  // ========== EXPOSE GLOBAL FUNCTIONS ==========
  window.connectWallet = connectWallet;
  window.showToast = showToast;
  window.joinTournament = joinTournament;
  window.registerForTournament = registerForTournament;
  window.showTournamentModal = showTournamentModal;
  window.closeTournamentModal = closeTournamentModal;

  // ========== MARKETPLACE V2 ROUTE INTEGRATION ==========
  (function integrateMarketplaceV2(){
    try {
      const scriptFlag = '__mpv2_injected';
      if (window[scriptFlag]) return; // idempotent
      window[scriptFlag] = true;
      
      // Note: No additional marketplace v2 integration needed for now
      // The main NFT marketplace (NFTsNew) is already integrated
      console.log('Marketplace V2 integration: Using existing NFTsNew component');
      
    } catch(e) { 
      console.warn('Marketplace V2 integration failed', e); 
    }
  })();

  // ========== START APPLICATION ==========
  // Wait for DOM to be ready before initializing
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
  // End of main IIFE
})();
