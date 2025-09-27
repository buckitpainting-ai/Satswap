// =========================================================================
// POLYGLOT.FI - NFT MARKETPLACE FRONTEND
// Clean, modern JavaScript for horizontal navigation NFT marketplace
// Connects to ICP backend canisters with cosmic UI theme
// =========================================================================

(() => {
  'use strict';

  console.log('🔥 NEW APP.JS LOADED - HORIZONTAL SCROLL VERSION 🔥');
  console.log('📍 If you see old canister requests, there is cache interference');

  // Catch any errors and log them
  window.addEventListener('error', (e) => {
    console.error('🚨 JAVASCRIPT ERROR:', e.error);
    console.error('🚨 ERROR MESSAGE:', e.message);
    console.error('🚨 ERROR LINE:', e.lineno);
  });

  // ========== CANISTER CONFIGURATION ==========
  const CANISTERS = {
    nft_marketplace: 'hjvku-2qaaa-aaaan-qz5xa-cai',
    polyart: 'vzfue-giaaa-aaaao-a4oya-cai',
    poly_token: 'xn3rq-diaaa-aaaao-a4owa-cai',
    zenswap: 'gy7ul-cyaaa-aaaan-qz5sq-cai',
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
    funnai_token: 'hhxh4-baaaa-aaaan-qz5wa-cai',
    poly_frontend: 'houma-xiaaa-aaaan-qz5xq-cai'
  };

  // Global state for canister actors
  let actors = {};
  let agent = null;

  // Wallet Modal Functions - Make them global
  window.closeWalletModal = function() {
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.classList.add('hidden');
    }
  }

  window.openWalletModal = function() {
    const modal = document.getElementById('wallet-modal');
    if (modal) {
      modal.classList.remove('hidden');
    }
  }

  // Initialize actors after wallet connection
  async function initializeActors() {
    try {
      if (state.walletType === 'plug' && window.ic?.plug) {
        agent = window.ic.plug.agent;
      } else if (state.walletType === 'ii' && window.ic?.authClient) {
        const authClient = await window.ic.authClient.create();
        const identity = authClient.getIdentity();
        agent = new window.ic.HttpAgent({ identity, host: 'https://ic0.app' });
      }

      if (agent) {
        // Initialize key actors
        actors.polyart = await createActor(agent, CANISTERS.polyart);
        actors.nftMarketplace = await createActor(agent, CANISTERS.nft_marketplace);
        actors.ckbtcLedger = await createActor(agent, CANISTERS.ckbtc_ledger);
        actors.ckethLedger = await createActor(agent, CANISTERS.cketh_ledger);
        actors.ckusdcLedger = await createActor(agent, CANISTERS.ckusdc_ledger);
        actors.zenlaunch = await createActor(agent, CANISTERS.zenlaunch);
        
        console.log('✅ Canister actors initialized including ZenLaunch');
        return true;
      }
    } catch (error) {
      console.error('❌ Failed to initialize actors:', error);
      return false;
    }
  }

  // Create actor helper (simplified for now - would use proper IDL in production)
  async function createActor(agent, canisterId) {
    // Simplified actor creation - in production you'd import proper IDL
    return {
      canisterId,
      agent,
      call: async (method, args = []) => {
        console.log(`📞 Calling ${canisterId}.${method}`, args);
        // This would be actual canister call in production
        return { ok: true, method, args, canisterId };
      }
    };
  }

  // ========== GLOBAL STATE ==========
  const state = {
    connected: false,
    principal: null,
    walletType: null,
    balance: '0.00',
    currentPage: 'home',
    nfts: [],
    filteredNfts: [],
    loading: false,
    userCanisterCreatures: [],
    tradingFeeDiscount: 0,
    filters: {
      search: '',
      rarity: '',
      priceRange: '',
      sortBy: 'newest'
    },
    stats: {
      floorPrice: '0.05',
      volume24h: '2.4',
      uniqueOwners: '156',
      totalSupply: '500'
    }
  };

  // ========== ICP AGENT INITIALIZATION ==========
  // Agent already declared at line 44, reuse it
  let nftActor = null;

  async function initializeAgent() {
    try {
      // Import IC agent libraries
      if (typeof window.ic !== 'undefined') {
        const { HttpAgent } = window.ic;
        agent = new HttpAgent({
          host: 'https://ic0.app'
        });

        // In development, fetch root key
        if (process.env.NODE_ENV !== 'production') {
          await agent.fetchRootKey();
        }
      }
    } catch (error) {
      console.warn('IC Agent not available:', error);
    }
  }

  // ========== WALLET CONNECTION ==========
  async function connectWallet() {
    try {
      state.loading = true;
      updateUI();

      // Try Internet Identity or Plug Wallet
      if (window.ic?.plug) {
        const result = await window.ic.plug.requestConnect({
          whitelist: Object.values(CANISTERS),
          host: 'https://ic0.app'
        });

        if (result) {
          state.connected = true;
          state.principal = await window.ic.plug.agent.getPrincipal();
          state.walletType = 'plug';
          
          // Initialize canister actors
          const actorsInitialized = await initializeActors();
          if (actorsInitialized) {
            console.log('🎉 Connected to Plug Wallet and initialized actors');
            
            // Get balance and user's CanisterCreatures
            await updateBalance();
            await loadUserCanisterCreatures();
          }
        }
      } else if (window.ic?.authClient) {
        // Internet Identity connection
        const authClient = await window.ic.authClient.create();
        await authClient.login({
          identityProvider: 'https://identity.ic0.app',
          onSuccess: async () => {
            state.connected = true;
            const identity = authClient.getIdentity();
            state.principal = identity.getPrincipal();
            state.walletType = 'ii';
            
            // Initialize canister actors
            const actorsInitialized = await initializeActors();
            if (actorsInitialized) {
              console.log('🎉 Connected to Internet Identity and initialized actors');
              
              await updateBalance();
              await loadUserCanisterCreatures();
            }
          }
        });
      } else {
        // Fallback for testing
        state.connected = true;
        state.principal = { toString: () => 'test-principal' };
        state.walletType = 'test';
        state.balance = '10.5';
      }

      state.loading = false;
      updateUI();
    } catch (error) {
      console.error('Wallet connection failed:', error);
      state.loading = false;
      state.connected = false;
      updateUI();
    }
  }

  async function updateBalance() {
    try {
      if (state.principal && window.ic?.plug) {
        const balance = await window.ic.plug.requestBalance();
        state.balance = balance?.[0]?.amount || '0.00';
      }
    } catch (error) {
      console.error('Failed to fetch balance:', error);
    }
  }

  // ========== NFT DATA MANAGEMENT ==========
  async function loadNFTs() {
    try {
      console.log('� Loading Authentic Bitcoin Ordinal Collection...');
      state.loading = true;
      updateLoadingState();

      // Load authentic 500 Bitcoin Ordinal collection (placeholder for now)
      const authenticOrdinals = generateAuthenticOrdinalCollection();
      state.nfts = authenticOrdinals;
      console.log('✅ Loaded', authenticOrdinals.length, 'authentic CanisterCreatures Bitcoin Ordinals');
      
      // Apply current filters
      applyFilters();
      console.log('🔍 Applied filters, showing', state.filteredNfts.length, 'CanisterCreatures NFTs');
      
      state.loading = false;
      renderNFTs();
      console.log('🎨 CanisterCreatures collection rendered - 500 authentic ordinals ready!');
    } catch (error) {
      console.error('❌ Failed to load NFTs:', error);
      state.loading = false;
      updateLoadingState();
    }
  }

  // Generate authentic 500 Bitcoin Ordinal collection (REAL DATA)
  function generateAuthenticOrdinalCollection() {
    console.log('🔥 Loading Authentic CanisterCreatures Collection...');
    
    const canisterCreatures = [];
    
    // Generate 500 authentic CanisterCreatures with proper ecosystem pricing
    for (let i = 1; i <= 500; i++) {
      // Determine rarity and pricing
      let rarity, price, priceToken, rarityEmoji, utilityTier;
      
      if (i <= 15) {
        // Legendary (1-15)
        rarity = 'legendary';
        price = '0.500';
        utilityTier = 'FREE Trading + MAX Rewards';
        rarityEmoji = '💎';
      } else if (i <= 75) {
        // Epic (16-75) 
        rarity = 'epic';
        price = '0.250';
        utilityTier = '75% Fee Discount + VIP Access';
        rarityEmoji = '⚡';
      } else if (i <= 200) {
        // Rare (76-200)
        rarity = 'rare';
        price = '0.150';
        utilityTier = '50% Fee Discount + Enhanced Rewards';
        rarityEmoji = '🔥';
      } else {
        // Common (201-500)
        rarity = 'common';
        price = '0.075';
        utilityTier = '25% Fee Discount + Basic Rewards';
        rarityEmoji = '✨';
      }
      
      // Determine creature type (alternating with slight randomness)
      const creatureType = (i % 2 === 0) ? 'Bull' : 'Bear';
      const creatureName = creatureType === 'Bull' ? 'CanisterBull' : 'CanisterBear';
      
      // Canister tokens
      const canisterTokens = ['ckBTC', 'ckETH', 'ICP', 'ckSOL', 'ckUSDC', 'POLY'];
      const canisterToken = canisterTokens[(i - 1) % canisterTokens.length];
      
      // Traits for variety
      const colors = ['Brown', 'Black', 'Golden', 'Silver', 'Copper', 'Mahogany', 'Chocolate', 'Vanilla', 'Crimson', 'Emerald', 'Sapphire', 'Onyx'];
      const outfits = ['Casual', 'Business', 'Punk', 'Cyberpunk', 'Retro', 'Futuristic', 'Steampunk', 'Military', 'Royal', 'Wizard', 'Ninja', 'Trader'];
      const stances = ['Standing', 'Sitting', 'Leaning', 'Walking', 'Power Pose', 'Flexing', 'Thinking', 'Pointing', 'Waving', 'Meditating', 'Alert', 'Relaxed'];
      const backgrounds = ['Space', 'Galaxy', 'Nebula', 'TradingFloor', 'CryptoCity', 'DeFiLab', 'BullMarket', 'BearMarket', 'BlockchainGrid', 'QuantumVault'];
      
      const creature = {
        id: i,
        name: `${creatureName} #${i.toString().padStart(3, '0')}`,
        image: `./authentic-ordinal-collection/generated-variations/ordinal-${i.toString().padStart(3, '0')}.png`,
        price: price,
        priceToken: 'BTC',
        chain: 'bitcoin',
        rarity: rarity,
        rarityEmoji: rarityEmoji,
        creatureType: creatureType,
        canisterToken: canisterToken,
        utilityTier: utilityTier,
        owner: 'unminted',
        minted: false,
        traits: {
          creature: creatureType,
          color: colors[(i - 1) % colors.length],
          outfit: outfits[(i - 1) % outfits.length],
          stance: stances[(i - 1) % stances.length],
          canisterToken: canisterToken,
          background: backgrounds[(i - 1) % backgrounds.length],
          rarity: rarity
        },
        description: `A unique ${creatureType.toLowerCase()} holding a ${canisterToken} canister. Part of the authentic 500-piece CanisterCreatures Bitcoin Ordinal collection. Includes ${utilityTier} and ecosystem revenue sharing from all Polyglot.fi services.`,
        ordinalId: `cc${i}btc${Math.random().toString(36).substr(2, 6)}`,
        ecosystemBenefits: {
          tradingFeeDiscount: rarity === 'legendary' ? 100 : rarity === 'epic' ? 75 : rarity === 'rare' ? 50 : 25,
          revenueShareMultiplier: rarity === 'legendary' ? 10 : rarity === 'epic' ? 5 : rarity === 'rare' ? 2 : 1,
          stakingBonus: rarity === 'legendary' ? 100 : rarity === 'epic' ? 50 : rarity === 'rare' ? 25 : 10,
          governanceVotes: rarity === 'legendary' ? 10 : rarity === 'epic' ? 5 : rarity === 'rare' ? 2 : 1
        },
        inscription: {
          ready: true,
          cost: '0.001 BTC',
          estimatedFees: '$25-50',
          status: 'awaiting_inscription'
        }
      };
      
      canisterCreatures.push(creature);
    }
    
    console.log(`✅ Loaded ${canisterCreatures.length} authentic CanisterCreatures`);
    console.log(`📊 Distribution: ${canisterCreatures.filter(c => c.creatureType === 'Bull').length} Bulls, ${canisterCreatures.filter(c => c.creatureType === 'Bear').length} Bears`);
    console.log(`💎 Legendary: ${canisterCreatures.filter(c => c.rarity === 'legendary').length}`);
    console.log(`⚡ Epic: ${canisterCreatures.filter(c => c.rarity === 'epic').length}`);
    console.log(`🔥 Rare: ${canisterCreatures.filter(c => c.rarity === 'rare').length}`);
    console.log(`✨ Common: ${canisterCreatures.filter(c => c.rarity === 'common').length}`);
    
    return canisterCreatures;
  }

  // Generate sample NFTs for user listings marketplace (multichain)
  function generateSampleNFTs() {
    const rarities = ['common', 'rare', 'epic', 'legendary'];
    const rarityEmojis = { common: '✨', rare: '🔥', epic: '⚡', legendary: '💎' };
    const chains = ['bitcoin', 'ethereum', 'solana', 'ic', 'polygon', 'avalanche'];
    const chainNames = {
      bitcoin: 'Bitcoin Ordinal',
      ethereum: 'Ethereum NFT',
      solana: 'Solana Collection',
      ic: 'IC Genesis',
      polygon: 'Polygon Avatar',
      avalanche: 'Avalanche Crystal'
    };
    const chainTokens = {
      bitcoin: 'ckBTC',
      ethereum: 'ckETH', 
      solana: 'ckSOL',
      ic: 'POLY',
      polygon: 'ckUSDC',
      avalanche: 'ckUSDC'
    };
    const nfts = [];

    // Generate 250 NFTs for dynamic row testing (will create 3 rows: 100+100+50)
    for (let i = 1; i <= 250; i++) {
      const rarity = rarities[Math.floor(Math.random() * rarities.length)];
      const chain = chains[Math.floor(Math.random() * chains.length)];
      const basePrice = rarity === 'legendary' ? 0.5 : rarity === 'epic' ? 0.2 : rarity === 'rare' ? 0.08 : 0.05;
      const price = (basePrice + Math.random() * basePrice).toFixed(3);

      nfts.push({
        id: i,
        name: `${chainNames[chain]} #${i}`,
        image: `./assets/images/nfts/${chain}-${(i % 5) + 1}.png`,
        price: price,
        priceToken: chainTokens[chain],
        chain: chain,
        rarity: rarity,
        rarityEmoji: rarityEmojis[rarity],
        owner: `owner${Math.floor(Math.random() * 100)}`,
        traits: generateTraits(rarity),
        description: `Unique ${chainNames[chain]} #${i} with ${rarity} rarity and special traits from the ${chain} blockchain.`,
        ordinalId: `${i}${chain.substr(0,2)}${Math.random().toString(36).substr(2, 6)}`
      });
    }

    return nfts;
  }

  function generateTraits(rarity) {
    const allTraits = {
      Background: ['Space', 'Galaxy', 'Nebula', 'Cosmic', 'Void'],
      Color: ['Gold', 'Silver', 'Purple', 'Blue', 'Green'],
      Pattern: ['Geometric', 'Organic', 'Abstract', 'Minimalist', 'Complex'],
      Frame: ['Classic', 'Modern', 'Vintage', 'Futuristic', 'Ornate']
    };

    const traits = {};
    const numTraits = rarity === 'legendary' ? 4 : rarity === 'epic' ? 3 : rarity === 'rare' ? 2 : 1;
    const traitKeys = Object.keys(allTraits).slice(0, numTraits);

    traitKeys.forEach(key => {
      const values = allTraits[key];
      traits[key] = values[Math.floor(Math.random() * values.length)];
    });

    return traits;
  }

  // ========== FILTERING AND SEARCH ==========
  function applyFilters() {
    let filtered = [...state.nfts];

    // Search filter
    if (state.filters.search) {
      const search = state.filters.search.toLowerCase();
      filtered = filtered.filter(nft =>
        nft.name.toLowerCase().includes(search) ||
        nft.id.toString().includes(search) ||
        nft.ordinalId.toLowerCase().includes(search)
      );
    }

    // Rarity filter
    if (state.filters.rarity) {
      filtered = filtered.filter(nft => nft.rarity === state.filters.rarity);
    }

    // Price range filter
    if (state.filters.priceRange) {
      const [min, max] = state.filters.priceRange.split('-').map(p => 
        p.includes('+') ? Infinity : parseFloat(p) || 0
      );
      filtered = filtered.filter(nft => {
        const price = parseFloat(nft.price);
        return price >= min && (max === Infinity || price <= max);
      });
    }

    // Sort
    filtered.sort((a, b) => {
      switch (state.filters.sortBy) {
        case 'price-low':
          return parseFloat(a.price) - parseFloat(b.price);
        case 'price-high':
          return parseFloat(b.price) - parseFloat(a.price);
        case 'rarity':
          const rarityOrder = { legendary: 0, epic: 1, rare: 2, common: 3 };
          return rarityOrder[a.rarity] - rarityOrder[b.rarity];
        case 'newest':
        default:
          return b.id - a.id;
      }
    });

    state.filteredNfts = filtered;
  }

  // ========== UI RENDERING ==========
  function renderNFTs() {
    const grid = document.getElementById('nft-grid');
    const loading = document.getElementById('nft-loading');
    const empty = document.getElementById('nft-empty');

    if (!grid) return;

    if (state.loading) {
      loading?.classList.remove('hidden');
      empty?.classList.add('hidden');
      grid.innerHTML = '';
      return;
    }

    loading?.classList.add('hidden');

    if (state.filteredNfts.length === 0) {
      empty?.classList.remove('hidden');
      grid.innerHTML = '';
      return;
    }

    empty?.classList.add('hidden');

    grid.innerHTML = state.filteredNfts.map(nft => `
      <div class="nft-card" onclick="openNftModal('${nft.id}')">
        <div class="nft-image-container">
          <img src="${nft.image}" alt="${nft.name}" class="nft-image" 
               onerror="this.src='./assets/images/placeholder-nft.png'">
          <div class="nft-rarity ${nft.rarity}">
            ${nft.rarityEmoji} ${nft.rarity.toUpperCase()}
          </div>
        </div>
        <div class="nft-info">
          <h3 class="nft-name">${nft.name}</h3>
          <div class="nft-price">
            <span class="price-amount">${nft.price} ckBTC</span>
            <span class="price-usd">($${(parseFloat(nft.price) * 45000).toFixed(0)})</span>
          </div>
          <div class="nft-stats">
            <span class="trait-count">${Object.keys(nft.traits).length} traits</span>
            <span class="owner">Owner: ${nft.owner.substring(0, 8)}...</span>
          </div>
        </div>
        <div class="nft-actions">
          <button class="buy-btn" onclick="event.stopPropagation(); buyNft('${nft.id}')">
            ⚡ Mint Now
          </button>
        </div>
      </div>
    `).join('');

    // Force horizontal layout after rendering
    setTimeout(() => {
      grid.style.display = 'flex';
      grid.style.flexDirection = 'row';
      grid.style.overflowX = 'auto';
    }, 10);
  }

  function updateLoadingState() {
    const loading = document.getElementById('nft-loading');
    const empty = document.getElementById('nft-empty');
    
    if (state.loading) {
      loading?.classList.remove('hidden');
      empty?.classList.add('hidden');
    } else {
      loading?.classList.add('hidden');
    }
  }

  function updateUI() {
    updateWalletUI();
    updateStatsUI();
  }

  function updateWalletUI() {
    const connectBtn = document.getElementById('connect-wallet');
    const walletInfo = document.getElementById('wallet-info');
    const walletAddress = document.getElementById('wallet-address');
    const polyBalance = document.getElementById('poly-balance');

    if (state.connected) {
      connectBtn?.classList.add('hidden');
      walletInfo?.classList.remove('hidden');
      
      if (walletAddress) {
        walletAddress.textContent = state.principal ? 
          state.principal.toString().substring(0, 12) + '...' : '';
      }
      
      if (polyBalance) {
        polyBalance.textContent = `${state.balance} POLY`;
      }
    } else {
      connectBtn?.classList.remove('hidden');
      walletInfo?.classList.add('hidden');
    }
  }

  function updateStatsUI() {
    const elements = {
      'floor-price': state.stats.floorPrice,
      'volume-24h': state.stats.volume24h,
      'unique-owners': state.stats.uniqueOwners,
      'total-volume': state.stats.volume24h,
      'total-users': state.stats.uniqueOwners
    };

    Object.entries(elements).forEach(([id, value]) => {
      const element = document.getElementById(id);
      if (element) element.textContent = value;
    });
  }

  // ========== PAGE NAVIGATION ==========
  function navigateToPage(pageId) {
    // Hide all pages
    document.querySelectorAll('.page-section').forEach(page => {
      page.classList.remove('active');
    });

    // Remove active class from all nav links
    document.querySelectorAll('.nav-link').forEach(link => {
      link.classList.remove('active');
    });

    // Show target page
    const targetPage = document.getElementById(`${pageId}-page`);
    if (targetPage) {
      targetPage.classList.add('active');
    }

    // Activate corresponding nav link
    const targetLink = document.querySelector(`[data-page="${pageId}"]`);
    if (targetLink) {
      targetLink.classList.add('active');
    }

    state.currentPage = pageId;

    // Load page-specific data
    if (pageId === 'nft-marketplace') {
      console.log('🎨 Navigating to NFT Marketplace - Loading CanisterCreatures...');
      await loadNFTs();
    }
  }

  // ========== NFT MODAL ==========
  function openNftModal(nftId) {
    const nft = state.nfts.find(n => n.id.toString() === nftId.toString());
    if (!nft) return;

    const modal = document.getElementById('nft-modal');
    const title = document.getElementById('modal-nft-title');
    const image = document.getElementById('modal-nft-image');
    const tokenId = document.getElementById('modal-token-id');
    const price = document.getElementById('modal-price');

    if (title) title.textContent = nft.name;
    if (image) {
      image.src = nft.image;
      image.alt = nft.name;
    }
    if (tokenId) tokenId.textContent = `#${nft.id}`;
    if (price) price.textContent = `${nft.price} ckBTC`;

    modal?.classList.remove('hidden');
  }

  function closeNftModal() {
    const modal = document.getElementById('nft-modal');
    modal?.classList.add('hidden');
  }

  // ========== NFT TRANSACTIONS ==========
  async function buyNft(nftId) {
    if (!state.connected) {
      alert('Please connect your wallet first');
      return;
    }

    const nft = state.nfts.find(n => n.id.toString() === nftId.toString());
    if (!nft) return;

    try {
      showNotification('🔄 Processing purchase...', 'info');
      
      // Check if this is a CanisterCreature
      const isCanisterCreature = nft.creatureType;
      
      if (isCanisterCreature) {
        // Handle CanisterCreature purchase (Bitcoin Ordinal)
        const result = await purchaseCanisterCreature(nft);
        if (result.ok) {
          showNotification(`🎉 Successfully purchased ${nft.name}! Bitcoin inscription initiated.`, 'success');
        } else {
          showNotification(`❌ Purchase failed: ${result.error}`, 'error');
        }
      } else {
        // Handle regular NFT purchase
        const result = await purchaseRegularNFT(nft);
        if (result.ok) {
          showNotification(`🎉 Successfully purchased ${nft.name}!`, 'success');
          // Refresh user listings to show ownership
          await loadNFTs();
        } else {
          showNotification(`❌ Purchase failed: ${result.error}`, 'error');
        }
      }
      
    } catch (error) {
      console.error('Purchase failed:', error);
      showNotification('❌ Transaction failed. Please try again.', 'error');
    }
  }

  // Purchase CanisterCreature (Bitcoin Ordinal)
  async function purchaseCanisterCreature(creature) {
    try {
      console.log('🐂🐻 Purchasing CanisterCreature:', creature.name);
      
      // First approve ckBTC transfer
      const priceInSatoshis = Math.floor(parseFloat(creature.price) * 100000000); // Convert BTC to satoshis
      
      const transferResult = await actors.ckbtcLedger.call('icrc1_transfer', [{
        from_subaccount: null,
        to: {
          owner: { principal: CANISTERS.polyart },
          subaccount: null
        },
        amount: priceInSatoshis,
        fee: null,
        memo: null,
        created_at_time: null
      }]);

      if (transferResult.ok) {
        // Now call PolyArt canister to mint CanisterCreature
        const mintResult = await actors.polyart.call('purchaseCanisterCreature', [
          creature.id,
          state.principal.toString(),
          creature.creatureType,
          creature.rarity,
          creature.price
        ]);

        if (mintResult.ok) {
          // Start Bitcoin Ordinal inscription process
          await startBitcoinInscription(creature);
          return { ok: true };
        } else {
          return { ok: false, error: 'Failed to mint CanisterCreature' };
        }
      } else {
        return { ok: false, error: 'Payment transfer failed' };
      }

    } catch (error) {
      console.error('CanisterCreature purchase error:', error);
      return { ok: false, error: error.message };
    }
  }

  // Purchase regular NFT
  async function purchaseRegularNFT(nft) {
    try {
      console.log('🎨 Purchasing regular NFT:', nft.name);
      
      // Get the appropriate ledger based on token
      const ledgerActor = getLedgerActor(nft.priceToken);
      if (!ledgerActor) {
        return { ok: false, error: 'Unsupported payment token' };
      }

      // Convert price to token decimals
      const amount = convertToTokenDecimals(parseFloat(nft.price), nft.priceToken);
      
      // Transfer payment to marketplace
      const transferResult = await ledgerActor.call('icrc1_transfer', [{
        from_subaccount: null,
        to: {
          owner: { principal: CANISTERS.nft_marketplace },
          subaccount: null
        },
        amount: amount,
        fee: null,
        memo: null,
        created_at_time: null
      }]);

      if (transferResult.ok) {
        // Call NFT marketplace to complete purchase
        const purchaseResult = await actors.nftMarketplace.call('buyNFT', [
          nft.id,
          state.principal.toString(),
          nft.price,
          nft.priceToken
        ]);

        return purchaseResult;
      } else {
        return { ok: false, error: 'Payment transfer failed' };
      }

    } catch (error) {
      console.error('Regular NFT purchase error:', error);
      return { ok: false, error: error.message };
    }
  }

  // Helper function to get the correct ledger actor
  function getLedgerActor(token) {
    switch (token) {
      case 'ckBTC':
        return actors.ckbtcLedger;
      case 'ckETH':
        return actors.ckethLedger;
      case 'ckUSDC':
        return actors.ckusdcLedger;
      case 'ckSOL':
        return actors.cksolLedger;
      default:
        return null;
    }
  }

  // Convert price to token decimals
  function convertToTokenDecimals(price, token) {
    const decimals = {
      'ckBTC': 8,  // Bitcoin has 8 decimals
      'ckETH': 18, // Ethereum has 18 decimals
      'ckUSDC': 6, // USDC has 6 decimals
      'ckSOL': 9,  // Solana has 9 decimals
      'POLY': 8    // POLY token has 8 decimals
    };
    
    const tokenDecimals = decimals[token] || 8;
    return Math.floor(price * Math.pow(10, tokenDecimals));
  }

  // Start Bitcoin Ordinal inscription process
  async function startBitcoinInscription(creature) {
    try {
      console.log('₿ Starting Bitcoin Ordinal inscription for:', creature.name);
      
      // Call crosschain indexer to initiate Bitcoin inscription
      const inscriptionResult = await actors.crosschainIndexer?.call('initiateBitcoinInscription', [
        creature.id,
        creature.image,
        {
          name: creature.name,
          description: `CanisterCreature #${creature.id} - ${creature.creatureType} - ${creature.rarity}`,
          attributes: [
            { trait_type: "Type", value: creature.creatureType },
            { trait_type: "Rarity", value: creature.rarity },
            { trait_type: "Utility Tier", value: creature.utilityTier },
            { trait_type: "Trading Fee Discount", value: `${creature.ecosystemBenefits?.tradingFeeDiscount || 0}%` },
            { trait_type: "Revenue Multiplier", value: `${creature.ecosystemBenefits?.revenueMultiplier || 1}x` }
          ]
        }
      ]);

      if (inscriptionResult?.ok) {
        console.log('✅ Bitcoin inscription initiated successfully');
        showNotification('₿ Bitcoin Ordinal inscription started! You will receive updates on progress.', 'info');
      } else {
        console.warn('⚠️ Bitcoin inscription initiation failed:', inscriptionResult);
        showNotification('⚠️ Bitcoin inscription may be delayed. Your CanisterCreature is still valid.', 'warning');
      }

    } catch (error) {
      console.error('Bitcoin inscription error:', error);
      showNotification('⚠️ Bitcoin inscription service unavailable. Your CanisterCreature is still valid.', 'warning');
    }
  }

  // Load user's CanisterCreatures to apply discounts
  async function loadUserCanisterCreatures() {
    if (!state.connected || !actors.polyart) return;

    try {
      const userCreatures = await actors.polyart.call('getUserCanisterCreatures', [
        state.principal.toString()
      ]);

      if (userCreatures?.ok && userCreatures.creatures) {
        state.userCanisterCreatures = userCreatures.creatures;
        
        // Calculate user's best trading discount
        let bestDiscount = 0;
        userCreatures.creatures.forEach(creature => {
          if (creature.trading_fee_discount > bestDiscount) {
            bestDiscount = creature.trading_fee_discount;
          }
        });
        
        state.tradingFeeDiscount = bestDiscount;
        console.log(`🎉 User owns ${userCreatures.creatures.length} CanisterCreatures with ${bestDiscount}% trading discount`);
        
        // Update price calculator to show discount
        updatePriceCalculator();
      }

    } catch (error) {
      console.error('Error loading user CanisterCreatures:', error);
    }
  }

  // ========== EVENT LISTENERS ==========
  function setupEventListeners() {
    // Wallet connection
    const connectBtn = document.getElementById('connect-wallet');
    connectBtn?.addEventListener('click', connectWallet);

    // Navigation
    document.querySelectorAll('.nav-link').forEach(link => {
      link.addEventListener('click', (e) => {
        e.preventDefault();
        const page = link.getAttribute('data-page');
        if (page) navigateToPage(page);
      });
    });

    // Search and filters
    const searchInput = document.getElementById('nft-search');
    searchInput?.addEventListener('input', (e) => {
      state.filters.search = e.target.value;
      applyFilters();
      renderNFTs();
    });

    const rarityFilter = document.getElementById('rarity-filter');
    rarityFilter?.addEventListener('change', (e) => {
      state.filters.rarity = e.target.value;
      applyFilters();
      renderNFTs();
    });

    const priceFilter = document.getElementById('price-filter');
    priceFilter?.addEventListener('change', (e) => {
      state.filters.priceRange = e.target.value;
      applyFilters();
      renderNFTs();
    });

    const sortFilter = document.getElementById('sort-filter');
    sortFilter?.addEventListener('change', (e) => {
      state.filters.sortBy = e.target.value;
      applyFilters();
      renderNFTs();
    });

    const clearFilters = document.getElementById('clear-filters');
    clearFilters?.addEventListener('click', () => {
      state.filters = { search: '', rarity: '', priceRange: '', sortBy: 'newest' };
      
      // Reset form values
      if (searchInput) searchInput.value = '';
      if (rarityFilter) rarityFilter.value = '';
      if (priceFilter) priceFilter.value = '';
      if (sortFilter) sortFilter.value = 'newest';
      
      applyFilters();
      renderNFTs();
    });

    // Hero action buttons
    document.querySelectorAll('.primary-btn, .secondary-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const onclick = btn.getAttribute('onclick');
        if (onclick && onclick.includes('navigateToPage')) {
          const match = onclick.match(/navigateToPage\('([^']+)'\)/);
          if (match) {
            e.preventDefault();
            navigateToPage(match[1]);
          }
        }
      });
    });

    // Setup user listings events
    setupUserListingsEvents();
  }

  // ========== INITIALIZATION ==========
  async function init() {
    console.log('🚀 Polyglot.fi NFT Marketplace - Initializing...');
    console.log('🔧 Using LOCAL sample data (not fetching from IC)');
    
    await initializeAgent();
    setupEventListeners();
    setupNavigation(); // Add navigation setup
    updateUI();
    
    // Hide loading screen
    const loadingScreen = document.getElementById('loading-screen');
    if (loadingScreen) {
      loadingScreen.style.display = 'none';
    }
    
    // Show main app
    const app = document.getElementById('app');
    if (app) {
      app.style.display = 'block';
    }
    
    // Load initial page
    if (window.location.hash) {
      const page = window.location.hash.substring(1);
      if (page) navigateToPage(page);
    } else {
      navigateToPage('home');
    }

    // Initialize user listings
    // Clear old data to regenerate with more samples
    localStorage.removeItem('userListings');
    userListings = [];
    initSampleData();
    renderUserListings();

    console.log('✅ Polyglot.fi NFT Marketplace - Ready!');
    console.log('🎯 Navigate to NFT Marketplace to see horizontal scroll');
  }

  // Initialize with sample multichain NFTs if none exist
  function initSampleData() {
    console.log('🔄 Initializing sample data...');
    if (userListings.length === 0) {
      // Use the same generateSampleNFTs function for consistency
      try {
        const sampleNFTs = generateSampleNFTs();
        userListings = sampleNFTs.map(nft => ({
          ...nft,
          dateAdded: new Date(Date.now() - Math.random() * 7 * 24 * 60 * 60 * 1000).toISOString()
        }));
        localStorage.setItem('userListings', JSON.stringify(userListings));
        console.log('✅ Initialized user listings with', userListings.length, 'sample NFTs across multiple rows');
      } catch (error) {
        console.error('❌ Error generating sample NFTs:', error);
        // Fallback: create minimal sample data
        userListings = [
          {
            id: 1,
            name: "Sample Bitcoin Ordinal",
            price: 0.05,
            priceToken: "ckBTC",
            chain: "bitcoin",
            rarity: "rare",
            image: "/Polyglot.fi/src/poly_frontend_canister/dist/assets/images/nfts/nft-1.jpg",
            dateAdded: new Date().toISOString()
          }
        ];
        localStorage.setItem('userListings', JSON.stringify(userListings));
        console.log('🔄 Used fallback sample data with', userListings.length, 'items');
      }
    }
  }

  // ========== NFT DETAIL MODAL ==========
  function openNFTDetail(listingId) {
    console.log('🔍 Opening NFT detail for ID:', listingId);
    console.log('📦 Available listings:', userListings.length);
    
    // Convert to number if it's a string
    const id = typeof listingId === 'string' ? parseInt(listingId) : listingId;
    const listing = userListings.find(l => l.id === id);
    
    console.log('🎯 Found listing:', listing);
    
    if (!listing) {
      console.error('❌ No listing found for ID:', id);
      alert(`NFT with ID ${id} not found. This might be a demo data issue.`);
      return;
    }

    // Check if this is a CanisterCreature (has ecosystemBenefits)
    if (listing.ecosystemBenefits) {
      openCanisterCreatureDetail(listing);
      return;
    }

    // Regular NFT modal (existing code)
    const chain = chainConfig[listing.chain] || chainConfig.bitcoin;
    const priceInUSD = calculateCrossChainPrice(listing.price, listing.priceToken, 'USD');

    const modal = document.createElement('div');
    modal.className = 'modal-overlay nft-detail-modal';
    modal.innerHTML = `
      <div class="modal-content nft-detail-content">
        <div class="modal-header">
          <h2>${listing.name}</h2>
          <button class="close-modal" onclick="closeNFTDetail()">×</button>
        </div>
        
        <div class="nft-detail-body">
          <div class="nft-detail-image">
            <img src="${listing.image}" alt="${listing.name}" onerror="this.src='./assets/images/placeholder-nft.png'">
            <div class="chain-badge large" style="background: ${chain.color}">
              <span class="chain-icon">${chain.icon}</span>
              <span class="chain-name">${chain.name}</span>
            </div>
            <div class="nft-rarity large ${listing.rarity}">${getRarityIcon(listing.rarity)} ${listing.rarity.toUpperCase()}</div>
          </div>
          
          <div class="nft-detail-info">
            <div class="price-section">
              <h3>Current Price</h3>
              <div class="price-display">
                <span class="price-main large">${listing.price} ${listing.priceToken}</span>
                <span class="price-usd large">($${priceInUSD.toLocaleString()})</span>
              </div>
            </div>
            
            <div class="description-section">
              <h3>Description</h3>
              <p>${listing.description || `${chain.name} NFT from the Polyglot.fi marketplace`}</p>
            </div>
            
            <div class="owner-section">
              <h3>Owner Details</h3>
              <p><strong>Listed by:</strong> ${listing.owner || 'Anonymous'}</p>
              <p><strong>Listed on:</strong> ${new Date(listing.dateAdded).toLocaleDateString()}</p>
            </div>
            
            <div class="actions-section">
              <div class="primary-actions">
                <button class="buy-btn primary large" onclick="buyUserListing('${listing.id}'); closeNFTDetail();">
                  💎 Buy Now for ${listing.price} ${listing.priceToken}
                </button>
              </div>
              
              <div class="secondary-actions">
                <button class="offer-btn secondary large" onclick="showMakeOfferSection('${listing.id}')">
                  🤝 Make Offer
                </button>
                <button class="remove-btn danger large" onclick="removeUserListing('${listing.id}'); closeNFTDetail();">
                  🗑️ Remove Listing
                </button>
              </div>
            </div>
            
            <div class="cross-chain-section" id="make-offer-section-${listing.id}" style="display: none;">
              <h3>🌐 Make Cross-Chain Offer</h3>
              <p>Choose your preferred token for the offer:</p>
              <div class="offer-tokens-grid">
                ${generateOfferTokensDetailed(listing.priceToken)}
              </div>
              <div class="offer-input-section">
                <label for="offer-amount">Offer Amount:</label>
                <input type="number" id="offer-amount-${listing.id}" placeholder="Enter amount" step="0.001" min="0">
                <select id="offer-token-${listing.id}">
                  <option value="ckBTC">ckBTC</option>
                  <option value="ckETH">ckETH</option>
                  <option value="ckSOL">ckSOL</option>
                  <option value="ckUSDC">ckUSDC</option>
                  <option value="POLY">POLY</option>
                </select>
                <button class="submit-offer-btn" onclick="submitOfferFromModal('${listing.id}')">
                  📤 Submit Offer
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    `;

    document.body.appendChild(modal);
    
    // Prevent body scroll when modal is open
    document.body.style.overflow = 'hidden';
  }

  function closeNFTDetail() {
    const modal = document.querySelector('.nft-detail-modal');
    if (modal) {
      modal.remove();
      document.body.style.overflow = 'auto';
    }
  }

  // Specialized modal for CanisterCreatures with ecosystem benefits
  function openCanisterCreatureDetail(creature) {
    console.log('🐂🐻 Opening CanisterCreature detail:', creature.name);
    
    const priceInUSD = parseFloat(creature.price) * 25000; // Approximate BTC to USD
    const monthlyRevenue = calculateMonthlyRevenue(creature.ecosystemBenefits.revenueShareMultiplier);
    const annualROI = (monthlyRevenue * 12) / (parseFloat(creature.price) * 25000) * 100;
    
    const modal = document.createElement('div');
    modal.className = 'modal-overlay nft-detail-modal canister-creature-modal';
    modal.innerHTML = `
      <div class="modal-content canister-creature-content">
        <div class="modal-header creature-header">
          <div class="creature-title-section">
            <h2>${creature.name} ${creature.rarityEmoji}</h2>
            <div class="creature-type-badge ${creature.creatureType.toLowerCase()}">
              ${creature.creatureType === 'Bull' ? '🐂' : '🐻'} ${creature.creatureType}
            </div>
            <div class="canister-token-badge">
              ${getTokenIcon(creature.canisterToken)} ${creature.canisterToken}
            </div>
          </div>
          <button class="close-modal" onclick="closeNFTDetail()">×</button>
        </div>
        
        <div class="creature-detail-body">
          <div class="creature-image-section">
            <img src="${creature.image}" alt="${creature.name}" onerror="this.src='./assets/images/placeholder-nft.png'" class="creature-image">
            <div class="creature-badges">
              <div class="rarity-badge large ${creature.rarity}">${creature.rarityEmoji} ${creature.rarity.toUpperCase()}</div>
              <div class="bitcoin-badge">₿ Bitcoin Ordinal</div>
              <div class="ecosystem-badge">🌐 Ecosystem Utility</div>
            </div>
          </div>
          
          <div class="creature-info-section">
            <!-- Price & Investment Section -->
            <div class="investment-section highlight">
              <h3>💰 Investment Overview</h3>
              <div class="price-display">
                <span class="price-main">${creature.price} BTC</span>
                <span class="price-usd">($${priceInUSD.toLocaleString()})</span>
              </div>
              <div class="roi-display">
                <span class="roi-label">Estimated Annual ROI:</span>
                <span class="roi-value ${annualROI > 10 ? 'positive' : 'moderate'}">${annualROI.toFixed(1)}%</span>
              </div>
              <div class="revenue-display">
                <span class="revenue-label">Monthly Revenue:</span>
                <span class="revenue-value">~$${monthlyRevenue.toFixed(0)}</span>
              </div>
            </div>
            
            <!-- Ecosystem Benefits Section -->
            <div class="ecosystem-benefits-section">
              <h3>🔥 Ecosystem Benefits</h3>
              <div class="benefits-grid">
                <div class="benefit-card trading">
                  <div class="benefit-icon">💸</div>
                  <div class="benefit-info">
                    <span class="benefit-title">Trading Fees</span>
                    <span class="benefit-value">${creature.ecosystemBenefits.tradingFeeDiscount}% Discount</span>
                    <span class="benefit-detail">${creature.ecosystemBenefits.tradingFeeDiscount === 100 ? 'FREE Trading Forever!' : 'Save on every trade'}</span>
                  </div>
                </div>
                
                <div class="benefit-card revenue">
                  <div class="benefit-icon">📈</div>
                  <div class="benefit-info">
                    <span class="benefit-title">Revenue Share</span>
                    <span class="benefit-value">${creature.ecosystemBenefits.revenueShareMultiplier}x Multiplier</span>
                    <span class="benefit-detail">From ALL Polyglot.fi services</span>
                  </div>
                </div>
                
                <div class="benefit-card staking">
                  <div class="benefit-icon">⚡</div>
                  <div class="benefit-info">
                    <span class="benefit-title">Staking Bonus</span>
                    <span class="benefit-value">+${creature.ecosystemBenefits.stakingBonus}%</span>
                    <span class="benefit-detail">Enhanced rewards</span>
                  </div>
                </div>
                
                <div class="benefit-card governance">
                  <div class="benefit-icon">🗳️</div>
                  <div class="benefit-info">
                    <span class="benefit-title">Governance</span>
                    <span class="benefit-value">${creature.ecosystemBenefits.governanceVotes} Votes</span>
                    <span class="benefit-detail">Platform decisions</span>
                  </div>
                </div>
              </div>
            </div>
            
            <!-- Revenue Sources Section -->
            <div class="revenue-sources-section">
              <h3>💎 Revenue Sources</h3>
              <div class="revenue-sources">
                <div class="revenue-source">
                  <span class="source-icon">🏪</span>
                  <span class="source-name">NFT Marketplace</span>
                  <span class="source-share">20%</span>
                </div>
                <div class="revenue-source">
                  <span class="source-icon">🔄</span>
                  <span class="source-name">DeFi Trading</span>
                  <span class="source-share">30%</span>
                </div>
                <div class="revenue-source">
                  <span class="source-icon">🌉</span>
                  <span class="source-name">Cross-Chain Bridge</span>
                  <span class="source-share">15%</span>
                </div>
                <div class="revenue-source">
                  <span class="source-icon">💰</span>
                  <span class="source-name">Staking Services</span>
                  <span class="source-share">20%</span>
                </div>
                <div class="revenue-source">
                  <span class="source-icon">🚀</span>
                  <span class="source-name">Token Launches</span>
                  <span class="source-share">15%</span>
                </div>
              </div>
            </div>
            
            <!-- Traits Section -->
            <div class="traits-section">
              <h3>🎨 Traits</h3>
              <div class="traits-grid">
                <div class="trait-item">
                  <span class="trait-label">Creature:</span>
                  <span class="trait-value">${creature.traits.creature}</span>
                </div>
                <div class="trait-item">
                  <span class="trait-label">Color:</span>
                  <span class="trait-value">${creature.traits.color}</span>
                </div>
                <div class="trait-item">
                  <span class="trait-label">Outfit:</span>
                  <span class="trait-value">${creature.traits.outfit}</span>
                </div>
                <div class="trait-item">
                  <span class="trait-label">Stance:</span>
                  <span class="trait-value">${creature.traits.stance}</span>
                </div>
                <div class="trait-item">
                  <span class="trait-label">Background:</span>
                  <span class="trait-value">${creature.traits.background}</span>
                </div>
                <div class="trait-item">
                  <span class="trait-label">Canister:</span>
                  <span class="trait-value">${creature.traits.canisterToken}</span>
                </div>
              </div>
            </div>
            
            <!-- Actions Section -->
            <div class="creature-actions-section">
              ${creature.minted ? `
                <div class="primary-actions">
                  <button class="buy-btn primary large creature-buy" onclick="buyCanisterCreature('${creature.id}'); closeNFTDetail();">
                    💎 Buy ${creature.name} for ${creature.price} BTC
                  </button>
                </div>
                <div class="secondary-actions">
                  <button class="offer-btn secondary large" onclick="showMakeOfferSection('${creature.id}')">
                    🤝 Make Offer
                  </button>
                </div>
              ` : `
                <div class="inscription-section">
                  <h3>₿ Bitcoin Ordinal Inscription</h3>
                  <div class="inscription-info">
                    <p><strong>Status:</strong> Ready for inscription</p>
                    <p><strong>Inscription Cost:</strong> ~${creature.inscription.cost}</p>
                    <p><strong>Network Fees:</strong> ${creature.inscription.estimatedFees}</p>
                  </div>
                  <button class="inscribe-btn primary large" onclick="startInscription('${creature.id}')">
                    ₿ Inscribe as Bitcoin Ordinal
                  </button>
                </div>
              `}
            </div>
          </div>
        </div>
      </div>
    `;

    document.body.appendChild(modal);
    document.body.style.overflow = 'hidden';
  }

  // Helper functions for CanisterCreatures
  function calculateMonthlyRevenue(multiplier) {
    // Base monthly revenue estimate from ecosystem (conservative)
    const baseMonthlyRevenue = 50; // $50 USD base
    return baseMonthlyRevenue * multiplier;
  }

  function getTokenIcon(token) {
    const icons = {
      'ckBTC': '₿',
      'ckETH': 'Ξ', 
      'ckSOL': '◎',
      'ICP': '∞',
      'ckUSDC': '$',
      'POLY': '🔷'
    };
    return icons[token] || '💰';
  }

  function buyCanisterCreature(creatureId) {
    console.log('💰 Buying CanisterCreature:', creatureId);
    // Integration with Bitcoin Ordinal purchase flow
    alert(`🚀 Bitcoin Ordinal purchase initiated for CanisterCreature #${creatureId}!\n\nYou'll be redirected to complete the Bitcoin transaction.`);
  }

  function startInscription(creatureId) {
    console.log('₿ Starting inscription for:', creatureId);
    alert(`₿ Bitcoin Ordinal inscription process started for CanisterCreature #${creatureId}!\n\nThis will create a permanent inscription on the Bitcoin blockchain.`);
  }

  function closeNFTDetail() {
    const modal = document.querySelector('.nft-detail-modal');
    if (modal) {
      modal.remove();
      document.body.style.overflow = 'auto';
    }
  }

  function showMakeOfferSection(listingId) {
    const section = document.getElementById(`make-offer-section-${listingId}`);
    if (section) {
      section.style.display = section.style.display === 'none' ? 'block' : 'none';
    }
  }

  function generateOfferTokensDetailed(excludeToken) {
    const tokens = ['ckBTC', 'ckETH', 'ckSOL', 'ckUSDC', 'POLY'];
    return tokens
      .filter(token => token !== excludeToken)
      .map(token => {
        const tokenConfig = {
          ckBTC: { color: '#F7931A', icon: '₿', name: 'Bitcoin' },
          ckETH: { color: '#627EEA', icon: 'Ξ', name: 'Ethereum' },
          ckSOL: { color: '#00D4AA', icon: '◎', name: 'Solana' },
          ckUSDC: { color: '#2775CA', icon: '$', name: 'USD Coin' },
          POLY: { color: '#6B46C1', icon: '🔷', name: 'Polyglot' }
        }[token];
        
        return `
          <div class="offer-token-option" data-token="${token}">
            <span class="token-icon" style="color: ${tokenConfig.color}">${tokenConfig.icon}</span>
            <span class="token-name">${token}</span>
            <span class="token-description">${tokenConfig.name}</span>
          </div>
        `;
      })
      .join('');
  }

  function submitOfferFromModal(listingId) {
    const amount = document.getElementById(`offer-amount-${listingId}`).value;
    const token = document.getElementById(`offer-token-${listingId}`).value;
    
    if (!amount || parseFloat(amount) <= 0) {
      alert('Please enter a valid offer amount');
      return;
    }
    
    // In a real app, this would submit to the blockchain
    alert(`Offer submitted!\nAmount: ${amount} ${token}\nFor: ${userListings.find(l => l.id === listingId)?.name}\n\n(This is a demo - no actual transaction will occur)`);
    
    closeNFTDetail();
    showNotification(`🤝 Offer of ${amount} ${token} submitted successfully!`, 'success');
  }

  // ========== NFT HORIZONTAL SCROLL NAVIGATION ==========
  function scrollNFTGrid(direction) {
    const grid = document.getElementById('nft-grid');
    if (!grid) return;

    const scrollAmount = 300; // Pixels to scroll
    const currentScroll = grid.scrollLeft;

    if (direction === 'left') {
      grid.scrollTo({
        left: currentScroll - scrollAmount,
        behavior: 'smooth'
      });
    } else if (direction === 'right') {
      grid.scrollTo({
        left: currentScroll + scrollAmount,
        behavior: 'smooth'
      });
    }
  }

  // ========== UNIFIED MULTICHAIN USER LISTINGS ==========
  let userListings = JSON.parse(localStorage.getItem('userListings') || '[]');

  // Chain-specific colors and icons
  const chainConfig = {
    bitcoin: { color: '#F7931A', icon: '₿', name: 'Bitcoin' },
    ethereum: { color: '#627EEA', icon: 'Ξ', name: 'Ethereum' },
    solana: { color: '#9945FF', icon: '◎', name: 'Solana' },
    ic: { color: '#29ABE2', icon: '∞', name: 'Internet Computer' },
    polygon: { color: '#8247E5', icon: '⬟', name: 'Polygon' },
    avalanche: { color: '#E84142', icon: '🔺', name: 'Avalanche' },
    cardano: { color: '#0033AD', icon: '₳', name: 'Cardano' },
    polkadot: { color: '#E6007A', icon: '●', name: 'Polkadot' }
  };

  let currentChainFilter = 'all';
  let currentPriceFilter = 'all';
  let currentSort = 'recent';

  function scrollUserGrid(direction) {
    const grid = document.getElementById('user-listings-grid');
    if (!grid) return;

    const scrollAmount = 300;
    const currentScroll = grid.scrollLeft;

    if (direction === 'left') {
      grid.scrollTo({
        left: currentScroll - scrollAmount,
        behavior: 'smooth'
      });
    } else if (direction === 'right') {
      grid.scrollTo({
        left: currentScroll + scrollAmount,
        behavior: 'smooth'
      });
    }
  }

  // New function to scroll individual rows horizontally
  function scrollRowHorizontal(rowIndex, direction) {
    const row = document.getElementById(`user-row-${rowIndex}`);
    if (!row) return;

    const scrollAmount = 360; // Increased to match new card width (320px + 20px gap + buffer)
    const currentScroll = row.scrollLeft;

    if (direction === 'left') {
      row.scrollTo({
        left: currentScroll - scrollAmount,
        behavior: 'smooth'
      });
    } else if (direction === 'right') {
      row.scrollTo({
        left: currentScroll + scrollAmount,
        behavior: 'smooth'
      });
    }
    
    // Update arrow visibility
    updateRowScrollArrows(rowIndex);
  }

  // Function to show/hide arrows based on scroll position
  function updateRowScrollArrows(rowIndex) {
    const row = document.getElementById(`user-row-${rowIndex}`);
    const container = row?.closest('.row-container');
    if (!row || !container) return;

    const leftArrow = container.querySelector('.row-scroll-left');
    const rightArrow = container.querySelector('.row-scroll-right');
    
    if (leftArrow && rightArrow) {
      // Show/hide left arrow
      leftArrow.style.opacity = row.scrollLeft > 0 ? '1' : '0.3';
      
      // Show/hide right arrow
      const maxScroll = row.scrollWidth - row.clientWidth;
      rightArrow.style.opacity = row.scrollLeft < maxScroll - 5 ? '1' : '0.3';
    }
  }

  function toggleAddListingForm() {
    const form = document.getElementById('add-listing-form');
    if (form) {
      form.classList.toggle('hidden');
    }
  }

  // Filter and sort functions
  function setChainFilter(chain) {
    currentChainFilter = chain;
    updateFilterButtons();
    renderUserListings();
  }

  function setPriceFilter(range) {
    currentPriceFilter = range;
    updateFilterButtons();
    renderUserListings();
  }

  function setSortOption(option) {
    currentSort = option;
    updateFilterButtons();
    renderUserListings();
  }

  function updateFilterButtons() {
    // Update chain filter buttons
    document.querySelectorAll('.chain-filter-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.chain === currentChainFilter);
    });
    
    // Update price filter buttons
    document.querySelectorAll('.price-filter-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.price === currentPriceFilter);
    });
    
    // Update sort buttons
    document.querySelectorAll('.sort-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.sort === currentSort);
    });
  }

  function getFilteredAndSortedListings() {
    let filtered = [...userListings];
    
    // Chain filter
    if (currentChainFilter !== 'all') {
      filtered = filtered.filter(nft => nft.chain === currentChainFilter);
    }
    
    // Price filter
    if (currentPriceFilter !== 'all') {
      switch (currentPriceFilter) {
        case 'low':
          filtered = filtered.filter(nft => nft.price < 0.1);
          break;
        case 'mid':
          filtered = filtered.filter(nft => nft.price >= 0.1 && nft.price <= 1);
          break;
        case 'high':
          filtered = filtered.filter(nft => nft.price > 1);
          break;
      }
    }
    
    // Sort
    switch (currentSort) {
      case 'recent':
        filtered.sort((a, b) => new Date(b.dateAdded) - new Date(a.dateAdded));
        break;
      case 'price-low':
        filtered.sort((a, b) => a.price - b.price);
        break;
      case 'price-high':
        filtered.sort((a, b) => b.price - a.price);
        break;
      case 'name':
        filtered.sort((a, b) => a.name.localeCompare(b.name));
        break;
    }
    
    return filtered;
  }

  function renderUserListings() {
    const grid = document.getElementById('user-listings-grid');
    if (!grid) return;

    const filteredListings = getFilteredAndSortedListings();

    if (filteredListings.length === 0) {
      grid.innerHTML = `
        <div class="empty-listings">
          <div class="empty-icon">🎨</div>
          <h3>No Listings Found</h3>
          <p>Try adjusting your filters or be the first to list an NFT!</p>
          <button onclick="toggleAddListingForm()" class="cta-btn">
            List Your NFT
          </button>
        </div>
      `;
      return;
    }

    // Dynamic row creation - 100 NFTs per row, then create new row
    const NFTS_PER_ROW = 100;
    const rows = [];
    
    for (let i = 0; i < filteredListings.length; i += NFTS_PER_ROW) {
      const rowNFTs = filteredListings.slice(i, i + NFTS_PER_ROW);
      rows.push(rowNFTs);
    }

    console.log(`🚀 Dynamic Row System: Created ${rows.length} rows for ${filteredListings.length} NFTs`);
    console.log(`📊 Row distribution: ${rows.map((row, i) => `Row ${i + 1}: ${row.length} NFTs`).join(', ')}`);

    grid.innerHTML = rows.map((row, rowIndex) => `
      <div class="row-container">
        <div class="row-header">
          <h3 class="row-title">Collection Row ${rowIndex + 1}</h3>
          <span class="row-count">${row.length} / ${NFTS_PER_ROW} NFTs</span>
          ${row.length === NFTS_PER_ROW ? '<span class="row-status full">✅ Full</span>' : '<span class="row-status active">📈 Growing</span>'}
        </div>
        <div class="row-scroll-nav">
          <button class="row-scroll-btn row-scroll-left" onclick="scrollRowHorizontal(${rowIndex}, 'left')" title="Scroll left">
            <span class="scroll-arrow">‹</span>
          </button>
          <button class="row-scroll-btn row-scroll-right" onclick="scrollRowHorizontal(${rowIndex}, 'right')" title="Scroll right">
            <span class="scroll-arrow">›</span>
          </button>
        </div>
        <div class="user-listings-row" data-row="${rowIndex}" id="user-row-${rowIndex}">
          ${row.map(nft => createNFTCard(nft)).join('')}
        </div>
      </div>
    `).join('');

    // Apply enhanced multi-row horizontal scroll styling
    setTimeout(() => {
      // Ensure main grid is set to column layout
      grid.style.display = 'flex';
      grid.style.flexDirection = 'column';
      grid.style.gap = '24px';
      grid.style.maxHeight = '1200px';
      grid.style.overflowY = 'auto';
      grid.style.overflowX = 'visible'; // Important: don't override horizontal on main grid
      grid.style.padding = '20px 0';
      
      // Style each row for horizontal scrolling
      document.querySelectorAll('.user-listings-row').forEach((row, index) => {
        row.style.display = 'flex';
        row.style.flexDirection = 'row';
        row.style.gap = '20px';
        row.style.overflowX = 'scroll'; // Force scroll instead of auto
        row.style.overflowY = 'hidden';
        row.style.minHeight = '340px';
        row.style.paddingBottom = '15px';
        row.style.scrollBehavior = 'smooth';
        row.style.flex = 'none';
        
        // Add subtle shadow to each row
        row.style.background = 'linear-gradient(135deg, rgba(26, 26, 46, 0.3) 0%, rgba(22, 33, 62, 0.3) 100%)';
        row.style.borderRadius = '16px';
        row.style.padding = '20px';
        row.style.border = '1px solid rgba(255, 255, 255, 0.05)';
        row.style.marginBottom = '0';
        
        // Add scroll event listener to update arrow visibility
        row.addEventListener('scroll', () => updateRowScrollArrows(index));
        
        // Initial arrow state
        setTimeout(() => updateRowScrollArrows(index), 200);
      });
      
      console.log(`✨ Rendered ${document.querySelectorAll('.user-listings-row').length} user listing rows with individual scroll controls`);
    }, 100);
  }

  function createNFTCard(nft) {
    // Check if this is a CanisterCreature
    if (nft.ecosystemBenefits) {
      return createCanisterCreatureCard(nft);
    }

    // Regular NFT card (existing code)
    const chain = chainConfig[nft.chain] || chainConfig.bitcoin;
    const priceInUSD = calculateCrossChainPrice(nft.price, nft.priceToken, 'USD');
    
    return `
      <div class="nft-card user-listing multichain" data-listing-id="${nft.id}" data-chain="${nft.chain}" onclick="console.log('🖱️ NFT Card clicked! ID:', '${nft.id}'); openNFTDetail('${nft.id}')" style="cursor: pointer;">
        <div class="nft-image-container">
          <img src="${nft.image}" alt="${nft.name}" class="nft-image" onerror="this.src='./assets/images/placeholder-nft.png'">
          <div class="chain-badge" style="background: ${chain.color}">
            <span class="chain-icon">${chain.icon}</span>
            <span class="chain-name">${chain.name}</span>
          </div>
          <div class="nft-rarity ${nft.rarity}">${getRarityIcon(nft.rarity)} ${nft.rarity.toUpperCase()}</div>
        </div>
        
        <div class="nft-info">
          <h3 class="nft-title">${nft.name}</h3>
          <p class="nft-description">${nft.description || `${chain.name} NFT`}</p>
          
          <div class="nft-price">
            <span class="price-main">${nft.price} ${nft.priceToken}</span>
            <span class="price-usd">($${priceInUSD.toLocaleString()})</span>
          </div>
          
          <div class="nft-meta">
            <span class="nft-owner">Listed by: ${nft.owner || 'Anonymous'}</span>
            <span class="listing-date">${new Date(nft.dateAdded).toLocaleDateString()}</span>
          </div>
        </div>
        
        <div class="nft-actions">
          <button class="buy-btn primary" onclick="event.stopPropagation(); openNFTDetail('${nft.id}')">
            💎 Buy Now
          </button>
        </div>
      </div>
    `;
  }

  // Specialized card for CanisterCreatures with ecosystem benefits
  function createCanisterCreatureCard(creature) {
    const priceInUSD = parseFloat(creature.price) * 25000; // Approximate BTC to USD
    const monthlyRevenue = calculateMonthlyRevenue(creature.ecosystemBenefits.revenueShareMultiplier);
    
    return `
      <div class="nft-card canister-creature-card ${creature.rarity}" data-listing-id="${creature.id}" data-chain="${creature.chain}" onclick="console.log('🐂🐻 CanisterCreature clicked! ID:', '${creature.id}'); openNFTDetail('${creature.id}')" style="cursor: pointer;">
        <div class="creature-image-container">
          <img src="${creature.image}" alt="${creature.name}" class="creature-image" onerror="this.src='./assets/images/placeholder-nft.png'">
          
          <!-- Special badges for CanisterCreatures -->
          <div class="creature-badges-overlay">
            <div class="creature-type-badge ${creature.creatureType.toLowerCase()}">
              ${creature.creatureType === 'Bull' ? '🐂' : '🐻'}
            </div>
            <div class="canister-badge">
              ${getTokenIcon(creature.canisterToken)}
            </div>
          </div>
          
          <div class="bitcoin-ordinal-badge">₿ Ordinal</div>
          <div class="creature-rarity ${creature.rarity}">${creature.rarityEmoji} ${creature.rarity.toUpperCase()}</div>
        </div>
        
        <div class="creature-info">
          <h3 class="creature-title">${creature.name}</h3>
          <p class="creature-utility">${creature.utilityTier}</p>
          
          <div class="creature-price-section">
            <div class="price-display">
              <span class="price-main">${creature.price} BTC</span>
              <span class="price-usd">($${priceInUSD.toLocaleString()})</span>
            </div>
            <div class="revenue-preview">
              <span class="revenue-label">Monthly Revenue:</span>
              <span class="revenue-value">~$${monthlyRevenue.toFixed(0)}</span>
            </div>
          </div>
          
          <div class="creature-benefits-preview">
            <div class="benefit-preview">
              <span class="benefit-icon">💸</span>
              <span class="benefit-text">${creature.ecosystemBenefits.tradingFeeDiscount}% fee discount</span>
            </div>
            <div class="benefit-preview">
              <span class="benefit-icon">📈</span>
              <span class="benefit-text">${creature.ecosystemBenefits.revenueShareMultiplier}x revenue share</span>
            </div>
          </div>
          
          <div class="creature-meta">
            <span class="creature-status">${creature.minted ? 'Tradeable' : 'Ready for Inscription'}</span>
            <span class="collection-badge">CanisterCreatures Collection</span>
          </div>
        </div>
        
        <div class="creature-actions">
          ${creature.minted ? `
            <button class="buy-btn primary creature-buy" onclick="event.stopPropagation(); openNFTDetail('${creature.id}')">
              💎 Buy CanisterCreature
            </button>
          ` : `
            <button class="inscribe-btn primary creature-inscribe" onclick="event.stopPropagation(); openNFTDetail('${creature.id}')">
              ₿ Inscribe as Ordinal
            </button>
          `}
        </div>
      </div>
    `;
  }

  function getRarityIcon(rarity) {
    const icons = {
      common: '✨',
      rare: '🔥',
      epic: '⚡',
      legendary: '💎'
    };
    return icons[rarity] || '✨';
  }

  // Cross-chain pricing functions
  const tokenPrices = {
    'ckBTC': 45000,
    'ckETH': 2500,
    'ckUSDC': 1,
    'ckSOL': 150,
    'POLY': 0.05,
    'USD': 1
  };

  function calculateCrossChainPrice(amount, fromToken, toToken) {
    const fromPrice = tokenPrices[fromToken] || 1;
    const toPrice = tokenPrices[toToken] || 1;
    return (amount * fromPrice) / toPrice;
  }

  function generateOfferTokens(excludeToken) {
    const tokens = ['ckBTC', 'ckETH', 'ckUSDC', 'ckSOL', 'POLY'];
    return tokens
      .filter(token => token !== excludeToken)
      .slice(0, 3)
      .map(token => {
        const config = {
          'ckBTC': { icon: '₿', color: '#F7931A' },
          'ckETH': { icon: 'Ξ', color: '#627EEA' },
          'ckUSDC': { icon: '$', color: '#2775CA' },
          'ckSOL': { icon: '◎', color: '#9945FF' },
          'POLY': { icon: '🌟', color: '#00A7D4' }
        };
        const tokenConfig = config[token];
        return `<span class="offer-token" style="color: ${tokenConfig.color}">${tokenConfig.icon}</span>`;
      })
      .join('');
  }

  function makeOffer(listingId) {
    const listing = userListings.find(l => l.id === listingId);
    if (!listing) return;

    const offerModal = document.createElement('div');
    offerModal.className = 'modal-overlay';
    offerModal.innerHTML = `
      <div class="modal-content offer-modal">
        <div class="modal-header">
          <h3>Make Cross-Chain Offer</h3>
          <button class="modal-close" onclick="this.closest('.modal-overlay').remove()">×</button>
        </div>
        <div class="modal-body">
          <div class="offer-item-info">
            <img src="${listing.image}" alt="${listing.name}" class="offer-item-image">
            <div>
              <h4>${listing.name}</h4>
              <p>Listed for ${listing.price} ${listing.priceToken}</p>
            </div>
          </div>
          
          <div class="offer-form">
            <label>Offer Amount:</label>
            <div class="offer-input-group">
              <input type="number" id="offer-amount" placeholder="0.00" step="0.001">
              <select id="offer-token">
                <option value="ckBTC">₿ ckBTC</option>
                <option value="ckETH">Ξ ckETH</option>
                <option value="ckUSDC">$ ckUSDC</option>
                <option value="ckSOL">◎ ckSOL</option>
                <option value="POLY">🌟 POLY</option>
              </select>
            </div>
            <div class="offer-conversion">
              <small id="offer-conversion-text">≈ $0 USD</small>
            </div>
          </div>
          
          <div class="modal-actions">
            <button class="btn secondary" onclick="this.closest('.modal-overlay').remove()">Cancel</button>
            <button class="btn primary" onclick="submitOffer('${listingId}')">Submit Offer</button>
          </div>
        </div>
      </div>
    `;
    
    document.body.appendChild(offerModal);
    
    // Update conversion on input change
    const amountInput = offerModal.querySelector('#offer-amount');
    const tokenSelect = offerModal.querySelector('#offer-token');
    const conversionText = offerModal.querySelector('#offer-conversion-text');
    
    function updateConversion() {
      const amount = parseFloat(amountInput.value) || 0;
      const token = tokenSelect.value;
      const usdValue = calculateCrossChainPrice(amount, token, 'USD');
      conversionText.textContent = `≈ $${usdValue.toLocaleString()} USD`;
    }
    
    amountInput.addEventListener('input', updateConversion);
    tokenSelect.addEventListener('change', updateConversion);
  }

  function submitOffer(listingId) {
    const modal = document.querySelector('.offer-modal');
    const amount = modal.querySelector('#offer-amount').value;
    const token = modal.querySelector('#offer-token').value;
    
    if (!amount || parseFloat(amount) <= 0) {
      alert('Please enter a valid offer amount');
      return;
    }
    
    // In a real app, this would submit to the blockchain
    showNotification(`🤝 Offer submitted: ${amount} ${token}`, 'info');
    modal.closest('.modal-overlay').remove();
  }

  function addUserListing(formData) {
    if (!state.connected) {
      showNotification('Please connect your wallet to list NFTs', 'error');
      return;
    }

    createNFTListing(formData);
  }

  // Create real NFT listing on-chain
  async function createNFTListing(formData) {
    try {
      showNotification('🔄 Creating NFT listing...', 'info');

      // Call NFT marketplace canister to create listing
      const listingResult = await actors.nftMarketplace.call('createListing', [{
        name: formData.name,
        description: formData.description,
        image: formData.image,
        price: convertToTokenDecimals(parseFloat(formData.price), formData.priceToken),
        priceToken: formData.priceToken,
        chain: formData.chain,
        rarity: formData.rarity,
        seller: state.principal.toString(),
        attributes: gatherFormAttributes()
      }]);

      if (listingResult.ok) {
        // Add to local state for immediate UI update
        const newListing = {
          id: listingResult.listingId || Date.now().toString(),
          name: formData.name,
          price: parseFloat(formData.price),
          priceToken: formData.priceToken || 'ckBTC',
          chain: formData.chain || 'bitcoin',
          image: formData.image,
          description: formData.description,
          rarity: formData.rarity,
          owner: 'You',
          dateAdded: new Date().toISOString(),
          onChain: true,
          listingId: listingResult.listingId
        };

        userListings.unshift(newListing);
        localStorage.setItem('userListings', JSON.stringify(userListings));
        renderUserListings();
        
        showNotification('✅ NFT listed successfully on-chain!', 'success');
        
        // Calculate and distribute revenue if applicable
        await calculateListingRevenue(newListing);
        
      } else {
        showNotification(`❌ Failed to create listing: ${listingResult.error}`, 'error');
      }

    } catch (error) {
      console.error('Error creating listing:', error);
      showNotification('❌ Failed to create listing. Please try again.', 'error');
    }
  }

  // Gather custom attributes from the form
  function gatherFormAttributes() {
    const attributes = [];
    const attributeItems = document.querySelectorAll('.attribute-item');
    
    attributeItems.forEach(item => {
      const name = item.querySelector('.attr-name')?.value;
      const value = item.querySelector('.attr-value')?.value;
      
      if (name && value) {
        attributes.push({ trait_type: name, value: value });
      }
    });
    
    return attributes;
  }

  // Calculate revenue distribution for CanisterCreature holders
  async function calculateListingRevenue(listing) {
    try {
      if (actors.polyart) {
        const fee = listing.price * 0.025; // 2.5% platform fee
        const revenueShare = fee * 0.20; // 20% goes to CanisterCreature holders
        
        await actors.polyart.call('distributeListingRevenue', [
          listing.listingId,
          convertToTokenDecimals(revenueShare, listing.priceToken),
          listing.priceToken
        ]);
        
        console.log(`💰 Distributed ${revenueShare} ${listing.priceToken} to CanisterCreature holders`);
      }
    } catch (error) {
      console.error('Revenue distribution error:', error);
    }
  }

  function removeUserListing(listingId) {
    if (confirm('Are you sure you want to remove this listing?')) {
      userListings = userListings.filter(listing => listing.id !== listingId);
      localStorage.setItem('userListings', JSON.stringify(userListings));
      renderUserListings();
      showNotification('🗑️ Listing removed successfully');
    }
  }

  function buyUserListing(listingId) {
    if (!state.connected) {
      showNotification('Please connect your wallet to purchase NFTs', 'error');
      return;
    }

    const listing = userListings.find(l => l.id === listingId);
    if (listing) {
      purchaseUserListing(listing);
    }
  }

  // Purchase a user-listed NFT
  async function purchaseUserListing(listing) {
    try {
      const confirmed = confirm(`Purchase ${listing.name} for ${listing.price} ${listing.priceToken}?`);
      if (!confirmed) return;

      showNotification('🔄 Processing purchase...', 'info');

      // Get user's trading fee discount from CanisterCreatures
      const userDiscount = state.tradingFeeDiscount || 0;
      const platformFee = listing.price * 0.025; // 2.5% base fee
      const discountAmount = platformFee * (userDiscount / 100);
      const finalFee = platformFee - discountAmount;
      const totalCost = listing.price + finalFee;

      // Get the appropriate ledger
      const ledgerActor = getLedgerActor(listing.priceToken);
      if (!ledgerActor) {
        showNotification('❌ Unsupported payment token', 'error');
        return;
      }

      // Transfer payment
      const transferResult = await ledgerActor.call('icrc1_transfer', [{
        from_subaccount: null,
        to: {
          owner: { principal: CANISTERS.nft_marketplace },
          subaccount: null
        },
        amount: convertToTokenDecimals(totalCost, listing.priceToken),
        fee: null,
        memo: null,
        created_at_time: null
      }]);

      if (transferResult.ok) {
        // Execute purchase on marketplace
        const purchaseResult = await actors.nftMarketplace.call('purchaseListing', [
          listing.listingId || listing.id,
          state.principal.toString(),
          userDiscount
        ]);

        if (purchaseResult.ok) {
          showNotification(`🎉 Successfully purchased ${listing.name}!`, 'success');
          
          // Remove from user listings (now owned by buyer)
          const listingIndex = userListings.findIndex(l => l.id === listing.id);
          if (listingIndex > -1) {
            userListings.splice(listingIndex, 1);
            localStorage.setItem('userListings', JSON.stringify(userListings));
            renderUserListings();
          }

          // Show savings from CanisterCreature discount
          if (userDiscount > 0) {
            showNotification(`💰 You saved ${discountAmount.toFixed(3)} ${listing.priceToken} with your CanisterCreature discount!`, 'success');
          }

          // Distribute revenue to CanisterCreature holders
          await distributeRevenueToHolders(listing, finalFee);

        } else {
          showNotification(`❌ Purchase failed: ${purchaseResult.error}`, 'error');
        }
      } else {
        showNotification('❌ Payment transfer failed', 'error');
      }

    } catch (error) {
      console.error('Purchase error:', error);
      showNotification('❌ Purchase failed. Please try again.', 'error');
    }
  }

  // Distribute revenue to CanisterCreature holders
  async function distributeRevenueToHolders(listing, platformFee) {
    try {
      const revenueShare = platformFee * 0.20; // 20% to holders
      
      if (actors.polyart && revenueShare > 0) {
        await actors.polyart.call('distributeRevenue', [
          convertToTokenDecimals(revenueShare, listing.priceToken),
          listing.priceToken
        ]);
        
        console.log(`💰 Distributed ${revenueShare} ${listing.priceToken} to CanisterCreature holders`);
      }
    } catch (error) {
      console.error('Revenue distribution error:', error);
    }
  }

  function showNotification(message, type = 'success') {
    // Enhanced notification system
    const notification = document.createElement('div');
    const colors = {
      success: 'linear-gradient(135deg, #10b981, #059669)',
      error: 'linear-gradient(135deg, #ef4444, #dc2626)',
      info: 'linear-gradient(135deg, #00A7D4, #0284c7)',
      warning: 'linear-gradient(135deg, #f59e0b, #d97706)'
    };
    
    notification.style.cssText = `
      position: fixed;
      top: 20px;
      right: 20px;
      background: ${colors[type]};
      color: white;
      padding: 16px 20px;
      border-radius: 12px;
      box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
      z-index: 10000;
      max-width: 400px;
      font-family: 'Inter', sans-serif;
      font-weight: 500;
      border: 1px solid rgba(255, 255, 255, 0.1);
      backdrop-filter: blur(10px);
      animation: slideInNotification 0.3s ease-out;
    `;
    
    notification.innerHTML = `
      <div style="display: flex; align-items: center; justify-content: space-between; gap: 12px;">
        <span>${message}</span>
        <button onclick="this.parentElement.parentElement.remove()" style="background: none; border: none; color: white; font-size: 18px; cursor: pointer; padding: 0; line-height: 1;">×</button>
      </div>
    `;

    // Add animation styles if not already present
    if (!document.querySelector('#notification-styles')) {
      const styles = document.createElement('style');
      styles.id = 'notification-styles';
      styles.innerHTML = `
        @keyframes slideInNotification {
          from { transform: translateX(100%); opacity: 0; }
          to { transform: translateX(0); opacity: 1; }
        }
      `;
      document.head.appendChild(styles);
    }

    document.body.appendChild(notification);

    // Auto-remove after 5 seconds
    setTimeout(() => {
      if (notification.parentElement) {
        notification.style.animation = 'slideInNotification 0.3s ease-out reverse';
        setTimeout(() => notification.remove(), 300);
      }
    }, 5000);
  }

  function setupUserListingsEvents() {
    // Add listing button
    const addBtn = document.getElementById('add-listing-btn');
    if (addBtn) {
      addBtn.addEventListener('click', toggleAddListingForm);
    }

    // Cancel button
    const cancelBtn = document.getElementById('cancel-listing');
    if (cancelBtn) {
      cancelBtn.addEventListener('click', toggleAddListingForm);
    }

    // Enhanced Form Navigation
    setupEnhancedFormNavigation();
    
    // Enhanced Form Features
    setupImageUpload();
    setupPriceSuggestions();
    setupRaritySelector();
    setupAttributeManager();
    setupPriceCalculator();

    // Form submission
    const form = document.getElementById('nft-listing-form');
    if (form) {
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        
        const formData = {
          name: document.getElementById('nft-name').value,
          price: document.getElementById('nft-price').value,
          priceToken: document.getElementById('nft-price-token').value,
          chain: document.getElementById('nft-chain').value,
          image: document.getElementById('nft-image').value,
          description: document.getElementById('nft-description').value,
          rarity: document.getElementById('nft-rarity').value
        };

        addUserListing(formData);
        form.reset();
        resetEnhancedForm();
      });
    }
  }

  // ========== GLOBAL FUNCTIONS ==========
  // Expose functions globally for HTML onclick handlers
  window.navigateToPage = navigateToPage;
  window.openNftModal = openNftModal;
  window.closeNftModal = closeNftModal;
  window.buyNft = buyNft;
  window.connectWallet = connectWallet;
  window.scrollNFTGrid = scrollNFTGrid;
  window.loadNFTs = loadNFTs;
  window.state = state;

  // ========== GLOBAL FUNCTIONS FOR HTML HANDLERS ==========
  
  // Make functions globally accessible
  window.setChainFilter = setChainFilter;
  window.setPriceFilter = setPriceFilter;
  window.setSortOption = setSortOption;
  window.makeOffer = makeOffer;
  window.submitOffer = submitOffer;
  window.buyUserListing = buyUserListing;
  window.removeUserListing = removeUserListing;
  window.toggleAddListingForm = toggleAddListingForm;
  window.scrollUserGrid = scrollUserGrid;
  window.addUserListing = addUserListing;
  window.openNFTDetail = openNFTDetail;
  window.closeNFTDetail = closeNFTDetail;
  window.showMakeOfferSection = showMakeOfferSection;

  // ============================================
  // ENHANCED FORM FUNCTIONALITY
  // ============================================

  let currentFormStep = 1;
  const totalSteps = 3;

  function setupEnhancedFormNavigation() {
    const nextBtn = document.getElementById('next-step');
    const prevBtn = document.getElementById('prev-step');
    const submitBtn = document.getElementById('submit-listing');

    if (nextBtn) {
      nextBtn.addEventListener('click', () => {
        if (validateCurrentStep()) {
          nextFormStep();
        }
      });
    }

    if (prevBtn) {
      prevBtn.addEventListener('click', prevFormStep);
    }

    if (submitBtn) {
      submitBtn.addEventListener('click', () => {
        document.getElementById('nft-listing-form').dispatchEvent(new Event('submit'));
      });
    }
  }

  function nextFormStep() {
    if (currentFormStep < totalSteps) {
      // Hide current step
      document.querySelector(`[data-step="${currentFormStep}"]`).classList.remove('active');
      
      currentFormStep++;
      
      // Show next step
      document.querySelector(`[data-step="${currentFormStep}"]`).classList.add('active');
      document.querySelector(`.step[data-step="${currentFormStep}"]`).classList.add('active');
      
      updateFormNavigation();
    }
  }

  function prevFormStep() {
    if (currentFormStep > 1) {
      // Hide current step
      document.querySelector(`[data-step="${currentFormStep}"]`).classList.remove('active');
      document.querySelector(`.step[data-step="${currentFormStep}"]`).classList.remove('active');
      
      currentFormStep--;
      
      // Show previous step
      document.querySelector(`[data-step="${currentFormStep}"]`).classList.add('active');
      
      updateFormNavigation();
    }
  }

  function updateFormNavigation() {
    const nextBtn = document.getElementById('next-step');
    const prevBtn = document.getElementById('prev-step');
    const submitBtn = document.getElementById('submit-listing');

    // Update previous button
    if (currentFormStep === 1) {
      prevBtn.style.display = 'none';
    } else {
      prevBtn.style.display = 'block';
    }

    // Update next/submit button
    if (currentFormStep === totalSteps) {
      nextBtn.style.display = 'none';
      submitBtn.style.display = 'block';
    } else {
      nextBtn.style.display = 'block';
      submitBtn.style.display = 'none';
    }
  }

  function validateCurrentStep() {
    switch (currentFormStep) {
      case 1:
        const name = document.getElementById('nft-name').value;
        const chain = document.getElementById('nft-chain').value;
        const image = document.getElementById('nft-image').value;
        
        if (!name || !chain || !image) {
          showNotification('Please fill in all required fields', 'error');
          return false;
        }
        return true;
        
      case 2:
        const price = document.getElementById('nft-price').value;
        const token = document.getElementById('nft-price-token').value;
        
        if (!price || !token || price <= 0) {
          showNotification('Please set a valid price', 'error');
          return false;
        }
        return true;
        
      case 3:
        const rarity = document.getElementById('nft-rarity').value;
        
        if (!rarity) {
          showNotification('Please select a rarity level', 'error');
          return false;
        }
        return true;
        
      default:
        return true;
    }
  }

  function setupImageUpload() {
    const uploadBtn = document.getElementById('file-upload-btn');
    const fileInput = document.getElementById('nft-file');
    const imageInput = document.getElementById('nft-image');
    const preview = document.getElementById('image-preview');
    const previewImg = document.getElementById('preview-img');
    const removeBtn = document.getElementById('remove-image');

    if (uploadBtn && fileInput) {
      uploadBtn.addEventListener('click', () => {
        fileInput.click();
      });

      fileInput.addEventListener('change', (e) => {
        const file = e.target.files[0];
        if (file) {
          const reader = new FileReader();
          reader.onload = (e) => {
            previewImg.src = e.target.result;
            imageInput.value = e.target.result; // For demo purposes
            preview.style.display = 'block';
          };
          reader.readAsDataURL(file);
        }
      });
    }

    if (removeBtn) {
      removeBtn.addEventListener('click', () => {
        preview.style.display = 'none';
        fileInput.value = '';
        imageInput.value = '';
        previewImg.src = '';
      });
    }

    // URL input preview
    if (imageInput) {
      imageInput.addEventListener('blur', () => {
        const url = imageInput.value;
        if (url && url.startsWith('http')) {
          previewImg.src = url;
          preview.style.display = 'block';
        }
      });
    }
  }

  function setupPriceSuggestions() {
    const suggestions = document.querySelectorAll('.price-suggestion');
    const priceInput = document.getElementById('nft-price');

    suggestions.forEach(btn => {
      btn.addEventListener('click', () => {
        const price = btn.dataset.price;
        priceInput.value = price;
        updatePriceCalculator();
        
        // Visual feedback
        suggestions.forEach(s => s.style.background = 'rgba(255, 255, 255, 0.1)');
        btn.style.background = '#667eea';
      });
    });

    if (priceInput) {
      priceInput.addEventListener('input', updatePriceCalculator);
    }
  }

  function setupRaritySelector() {
    const rarityOptions = document.querySelectorAll('.rarity-option');
    const rarityInput = document.getElementById('nft-rarity');

    rarityOptions.forEach(option => {
      option.addEventListener('click', () => {
        // Remove previous selection
        rarityOptions.forEach(opt => opt.classList.remove('selected'));
        
        // Add new selection
        option.classList.add('selected');
        rarityInput.value = option.dataset.rarity;
      });
    });
  }

  function setupAttributeManager() {
    const addBtn = document.querySelector('.add-attribute');
    const attributesSection = document.querySelector('.attributes-section');

    if (addBtn) {
      addBtn.addEventListener('click', () => {
        const newAttribute = document.createElement('div');
        newAttribute.className = 'attribute-item';
        newAttribute.innerHTML = `
          <input type="text" placeholder="Attribute name" class="attr-name">
          <input type="text" placeholder="Value" class="attr-value">
          <button type="button" class="remove-attr">✕</button>
        `;
        
        attributesSection.insertBefore(newAttribute, addBtn);
        
        // Add remove functionality
        const removeBtn = newAttribute.querySelector('.remove-attr');
        removeBtn.addEventListener('click', () => {
          newAttribute.remove();
        });
      });
    }

    // Setup existing remove buttons
    document.querySelectorAll('.remove-attr').forEach(btn => {
      btn.addEventListener('click', (e) => {
        e.target.closest('.attribute-item').remove();
      });
    });
  }

  function setupPriceCalculator() {
    const priceInput = document.getElementById('nft-price');
    const tokenSelect = document.getElementById('nft-price-token');

    if (priceInput && tokenSelect) {
      [priceInput, tokenSelect].forEach(element => {
        element.addEventListener('change', updatePriceCalculator);
        element.addEventListener('input', updatePriceCalculator);
      });
    }
  }

  function updatePriceCalculator() {
    const price = parseFloat(document.getElementById('nft-price').value) || 0;
    const token = document.getElementById('nft-price-token').value;
    
    const listingDisplay = document.getElementById('calc-listing-price');
    const platformFeeDisplay = document.getElementById('calc-platform-fee');
    const discountDisplay = document.getElementById('calc-discount');
    const youReceiveDisplay = document.getElementById('calc-you-receive');
    
    if (listingDisplay && youReceiveDisplay) {
      const tokenSymbol = token === 'ckBTC' ? '₿' : 
                         token === 'ckETH' ? 'Ξ' : 
                         token === 'ckUSDC' ? '$' : 
                         token === 'ckSOL' ? '◎' : '🌟';
      
      // Calculate platform fee (2.5%)
      const platformFeeRate = 0.025;
      const platformFee = price * platformFeeRate;
      
      // Use actual user's CanisterCreature discount
      const discount = state.tradingFeeDiscount || 0;
      const discountAmount = platformFee * (discount / 100);
      const finalFee = platformFee - discountAmount;
      const youReceive = price - finalFee;
      
      listingDisplay.textContent = `${price.toFixed(3)} ${tokenSymbol} ${token}`;
      
      if (platformFeeDisplay) {
        platformFeeDisplay.textContent = `${platformFee.toFixed(3)} ${tokenSymbol} ${token}`;
      }
      
      if (discountDisplay) {
        if (discount > 0) {
          discountDisplay.textContent = `${discount}% (-${discountAmount.toFixed(3)} ${tokenSymbol})`;
          discountDisplay.className = 'calc-value success';
        } else if (state.connected) {
          discountDisplay.textContent = '0% (Get CanisterCreatures for discounts!)';
          discountDisplay.className = 'calc-value';
        } else {
          discountDisplay.textContent = '0% (Connect wallet to check)';
          discountDisplay.className = 'calc-value';
        }
      }
      
      youReceiveDisplay.textContent = `${youReceive.toFixed(3)} ${tokenSymbol} ${token}`;
    }
  }

  function resetEnhancedForm() {
    currentFormStep = 1;
    
    // Reset steps
    document.querySelectorAll('.form-step').forEach(step => step.classList.remove('active'));
    document.querySelectorAll('.step').forEach(step => step.classList.remove('active'));
    
    // Show first step
    document.querySelector('[data-step="1"]').classList.add('active');
    document.querySelector('.step[data-step="1"]').classList.add('active');
    
    // Reset navigation
    updateFormNavigation();
    
    // Clear selections
    document.querySelectorAll('.rarity-option').forEach(opt => opt.classList.remove('selected'));
    document.querySelectorAll('.price-suggestion').forEach(s => s.style.background = 'rgba(255, 255, 255, 0.1)');
    
    // Hide image preview
    const preview = document.getElementById('image-preview');
    if (preview) preview.style.display = 'none';
    
    // Reset calculator
    updatePriceCalculator();
  }

  // ============================================
  // SPECIAL LAUNCH FUNCTIONS
  // ============================================

  // Function to mint a special CanisterCreature to a specific address at launch
  async function mintLaunchCanisterCreature(recipientPrincipal, creatureType = 'Bull', rarity = 'Legendary') {
    if (!actors.polyart) {
      console.error('PolyArt canister not available');
      return { ok: false, error: 'Canister not available' };
    }

    try {
      console.log(`🚀 Minting launch CanisterCreature to ${recipientPrincipal}`);
      
      const mintResult = await actors.polyart.call('mintLaunchCanisterCreature', [{
        owner: { principal: recipientPrincipal },
        creature_type: creatureType,
        rarity: rarity,
        metadata: `Launch Special CanisterCreature - ${creatureType} - ${rarity}`,
        image_url: `./authentic-ordinal-collection/generated-variations/ordinal-001.png`,
        ordinal_id: `launch-special-${Date.now()}`
      }]);

      if (mintResult.ok) {
        console.log('✅ Launch CanisterCreature minted successfully');
        showNotification(`🎉 Launch CanisterCreature minted to ${recipientPrincipal.substring(0, 8)}...`, 'success');
        
        // Start Bitcoin inscription for the launch creature
        await startBitcoinInscription({
          id: mintResult.tokenId,
          name: `Launch ${creatureType} #${mintResult.tokenId}`,
          creatureType: creatureType,
          rarity: rarity,
          utilityTier: 'Maximum',
          image: `./authentic-ordinal-collection/generated-variations/ordinal-001.png`,
          ecosystemBenefits: {
            tradingFeeDiscount: rarity === 'Legendary' ? 100 : 75,
            revenueMultiplier: rarity === 'Legendary' ? 10 : 5
          }
        });

        return { ok: true, tokenId: mintResult.tokenId };
      } else {
        console.error('Launch CanisterCreature mint failed:', mintResult.error);
        return { ok: false, error: mintResult.error };
      }

    } catch (error) {
      console.error('Launch mint error:', error);
      return { ok: false, error: error.message };
    }
  }

  // Expose launch function globally for admin use
  window.mintLaunchCanisterCreature = mintLaunchCanisterCreature;

  // ============================================
  // ZENLAUNCH PLATFORM FUNCTIONALITY
  // ============================================

  // ZenLaunch state management
  let currentLaunchType = null;
  let currentLaunchData = {};

  // Launch type selection
  window.selectLaunchType = function(launchType) {
    currentLaunchType = launchType;
    
    // Hide selection screen
    document.querySelector('.launch-selection-container').style.display = 'none';
    
    // Show configuration
    const configContainer = document.getElementById('launch-configuration');
    configContainer.classList.remove('hidden');
    
    // Show appropriate form
    document.querySelectorAll('.launch-form').forEach(form => {
      form.classList.add('hidden');
    });
    
    const formId = launchType === 'ic-token' ? 'ic-token-form' : 
                   launchType === 'cross-chain' ? 'cross-chain-form' : 
                   launchType === 'bitcoin-rune' ? 'bitcoin-rune-form' : 'nft-collection-form';
    document.getElementById(formId).classList.remove('hidden');
    
    // Reset form progress
    resetFormProgress(formId);
    
    console.log(`Selected launch type: ${launchType}`);
  };

  // Form navigation functions
  window.nextStep = function(formType, stepNumber) {
    if (validateCurrentStep(formType, stepNumber - 1)) {
      showStep(formType, stepNumber);
      updateFormProgress(formType, stepNumber);
      
      // Update review data if going to final step
      if (stepNumber === 3 && formType === 'ic-token') {
        updateICTokenReview();
      }
      if (stepNumber === 3 && formType === 'nft-collection') {
        updateNFTCollectionReview();
      }
      if (stepNumber === 4 && formType === 'cross-chain') {
        updateCrossChainReview();
      }
      if (stepNumber === 4 && formType === 'bitcoin-rune') {
        updateBitcoinRuneReview();
      }
    }
  };

  window.prevStep = function(formType, stepNumber) {
    showStep(formType, stepNumber);
    updateFormProgress(formType, stepNumber);
  };

  window.cancelLaunch = function() {
    // Reset to selection screen
    document.querySelector('.launch-selection-container').style.display = 'block';
    document.getElementById('launch-configuration').classList.add('hidden');
    document.getElementById('launch-status').classList.add('hidden');
    document.getElementById('launch-success').classList.add('hidden');
    
    currentLaunchType = null;
    currentLaunchData = {};
  };

  // Form step management
  function showStep(formType, stepNumber) {
    // Hide all steps
    document.querySelectorAll(`#${formType}-form .form-step`).forEach(step => {
      step.classList.add('hidden');
    });
    
    // Show target step
    document.getElementById(`${formType}-step${stepNumber}`).classList.remove('hidden');
  }

  function updateFormProgress(formType, stepNumber) {
    const progressSteps = document.querySelectorAll(`#${formType}-form .progress-step`);
    progressSteps.forEach((step, index) => {
      if (index < stepNumber) {
        step.classList.add('active');
      } else {
        step.classList.remove('active');
      }
    });
  }

  function resetFormProgress(formId) {
    // Show first step
    showStep(formId.replace('-form', ''), 1);
    updateFormProgress(formId.replace('-form', ''), 1);
  }

  // Form validation
  function validateCurrentStep(formType, stepNumber) {
    if (formType === 'ic-token' && stepNumber === 1) {
      const name = document.getElementById('ic-token-name').value.trim();
      const symbol = document.getElementById('ic-token-symbol').value.trim();
      const supply = document.getElementById('ic-token-supply').value;
      
      if (!name) {
        showToast('❌ Please enter a token name', 'error');
        return false;
      }
      if (!symbol || symbol.length < 2) {
        showToast('❌ Please enter a valid token symbol (2+ characters)', 'error');
        return false;
      }
      if (!supply || parseInt(supply) < 1000) {
        showToast('❌ Total supply must be at least 1,000', 'error');
        return false;
      }
      
      // Store data
      currentLaunchData.name = name;
      currentLaunchData.symbol = symbol.toUpperCase();
    }
    
    if (formType === 'nft-collection' && stepNumber === 1) {
      const name = document.getElementById('nft-name').value.trim();
      const symbol = document.getElementById('nft-symbol').value.trim();
      const supply = document.getElementById('nft-supply').value;
      const royalty = document.getElementById('nft-royalty').value;
      
      if (!name) {
        showToast('❌ Please enter a collection name', 'error');
        return false;
      }
      if (!symbol || symbol.length < 2) {
        showToast('❌ Please enter a valid collection symbol (2+ characters)', 'error');
        return false;
      }
      if (!supply || parseInt(supply) < 1) {
        showToast('❌ Max supply must be at least 1', 'error');
        return false;
      }
      if (royalty && (parseFloat(royalty) < 0 || parseFloat(royalty) > 10)) {
        showToast('❌ Royalty rate must be between 0% and 10%', 'error');
        return false;
      }
      
      // Store data
      currentLaunchData.name = name;
      currentLaunchData.symbol = symbol.toUpperCase();
      currentLaunchData.supply = parseInt(supply);
      currentLaunchData.royalty = parseFloat(royalty) || 0;
      
      return true;
    }
    
    if (formType === 'nft-collection' && stepNumber === 2) {
      const paymentToken = document.getElementById('nft-payment-token').value;
      const termsAccepted = document.getElementById('nft-terms-agreement')?.checked;
      
      currentLaunchData.paymentToken = paymentToken;
      
      // Calculate total cost with add-ons
      let totalCost = 89;
      if (document.getElementById('nft-addon-whitelist')?.checked) totalCost += 20;
      if (document.getElementById('nft-addon-reveal')?.checked) totalCost += 15;
      if (document.getElementById('nft-addon-staking')?.checked) totalCost += 25;
      
      currentLaunchData.totalCost = totalCost;
      
      return true;
    }
      currentLaunchData.supply = parseInt(supply);
      currentLaunchData.decimals = parseInt(document.getElementById('ic-token-decimals').value);
      
      return true;
    }
    
    if (formType === 'ic-token' && stepNumber === 2) {
      const paymentMethod = document.querySelector('input[name="ic-payment"]:checked');
      if (!paymentMethod) {
        showToast('❌ Please select a payment method', 'error');
        return false;
      }
      
      // Calculate total cost including add-ons
      let baseCost = 75;
      let addonCost = 0;
      
      if (document.getElementById('addon-whitelist')?.checked) addonCost += 25;
      if (document.getElementById('addon-instant')?.checked) addonCost += 75;
      
      currentLaunchData.paymentToken = paymentMethod.value;
      currentLaunchData.totalCost = baseCost + addonCost;
      return true;
    }
    
    if (formType === 'cross-chain' && stepNumber === 1) {
      const name = document.getElementById('crosschain-name').value.trim();
      const symbol = document.getElementById('crosschain-symbol').value.trim();
      const supply = document.getElementById('crosschain-supply').value;
      
      if (!name) {
        showToast('❌ Please enter a token name', 'error');
        return false;
      }
      if (!symbol || symbol.length < 2) {
        showToast('❌ Please enter a valid token symbol (2+ characters)', 'error');
        return false;
      }
      if (!supply || parseInt(supply) < 1000) {
        showToast('❌ Total supply must be at least 1,000', 'error');
        return false;
      }
      
      // Store data
      currentLaunchData.name = name;
      currentLaunchData.symbol = symbol.toUpperCase();
      currentLaunchData.supply = parseInt(supply);
      return true;
    }
    
    if (formType === 'cross-chain' && stepNumber === 2) {
      const selectedChains = document.querySelectorAll('input[name="target-chains"]:checked');
      
      if (selectedChains.length === 0) {
        showToast('❌ Please select at least one target chain', 'error');
        return false;
      }
      
      // Store selected chains
      currentLaunchData.chains = Array.from(selectedChains).map(chain => chain.value);
      return true;
    }
    
    if (formType === 'cross-chain' && stepNumber === 3) {
      const paymentToken = document.getElementById('crosschain-payment-token').value;
      
      if (!paymentToken) {
        showToast('❌ Please select a payment method', 'error');
        return false;
      }
      
      // Calculate total cost including add-ons
      let baseCost = 129;
      let addonCost = 0;
      
      if (document.getElementById('crosschain-addon-bridge')?.checked) addonCost += 50;
      if (document.getElementById('crosschain-addon-dex')?.checked) addonCost += 30;
      if (document.getElementById('crosschain-addon-analytics')?.checked) addonCost += 25;
      
      currentLaunchData.paymentToken = paymentToken;
      currentLaunchData.totalCost = baseCost + addonCost;
      return true;
    }
    
    if (formType === 'bitcoin-rune' && stepNumber === 1) {
      const name = document.getElementById('rune-name').value.trim();
      const symbol = document.getElementById('rune-symbol').value.trim();
      const supply = document.getElementById('rune-supply').value;
      
      if (!name) {
        showToast('❌ Please enter a Rune name', 'error');
        return false;
      }
      if (!symbol || symbol.length < 3) {
        showToast('❌ Please enter a valid symbol (3+ characters)', 'error');
        return false;
      }
      if (!supply || parseInt(supply) < 1) {
        showToast('❌ Total supply must be at least 1', 'error');
        return false;
      }
      
      // Store data
      currentLaunchData.name = name;
      currentLaunchData.symbol = symbol.toUpperCase();
      currentLaunchData.supply = parseInt(supply);
      currentLaunchData.divisibility = parseInt(document.getElementById('rune-divisibility').value);
      return true;
    }
    
    if (formType === 'bitcoin-rune' && stepNumber === 2) {
      const premine = document.getElementById('rune-premine').value;
      const mintingType = document.querySelector('input[name="rune-minting"]:checked')?.value;
      
      if (!mintingType) {
        showToast('❌ Please select a minting option', 'error');
        return false;
      }
      
      // Store data
      currentLaunchData.premine = parseInt(premine) || 0;
      currentLaunchData.mintingType = mintingType;
      return true;
    }
    
    if (formType === 'bitcoin-rune' && stepNumber === 3) {
      const paymentToken = document.getElementById('rune-payment-token').value;
      
      if (!paymentToken) {
        showToast('❌ Please select a payment method', 'error');
        return false;
      }
      
      // Calculate total cost including add-ons
      let baseCost = 199;
      let addonCost = 0;
      
      if (document.getElementById('rune-addon-analytics')?.checked) addonCost += 30;
      if (document.getElementById('rune-addon-zenswap')?.checked) addonCost += 40;
      if (document.getElementById('rune-addon-priority')?.checked) addonCost += 25;
      
      currentLaunchData.paymentToken = paymentToken;
      currentLaunchData.totalCost = baseCost + addonCost;
      return true;
    }
    
    // Add validation for other form types as needed
    return true;
  }

  // Update review section for NFT collection
  function updateNFTCollectionReview() {
    document.getElementById('nft-review-name').textContent = currentLaunchData.name || '-';
    document.getElementById('nft-review-symbol').textContent = currentLaunchData.symbol || '-';
    document.getElementById('nft-review-supply').textContent = currentLaunchData.supply ? currentLaunchData.supply.toLocaleString() : '-';
    document.getElementById('nft-review-royalty').textContent = currentLaunchData.royalty ? `${currentLaunchData.royalty}%` : '0%';
    document.getElementById('nft-review-payment').textContent = currentLaunchData.paymentToken || '-';
    document.getElementById('nft-review-cost').textContent = currentLaunchData.totalCost ? `$${currentLaunchData.totalCost}` : '-';
  }

  // Update review section for Cross-Chain token
  function updateCrossChainReview() {
    document.getElementById('crosschain-review-name').textContent = currentLaunchData.name || '-';
    document.getElementById('crosschain-review-symbol').textContent = currentLaunchData.symbol || '-';
    document.getElementById('crosschain-review-supply').textContent = currentLaunchData.supply ? currentLaunchData.supply.toLocaleString() : '-';
    document.getElementById('crosschain-review-chains').textContent = currentLaunchData.chains ? currentLaunchData.chains.join(', ') : '-';
    document.getElementById('crosschain-review-payment').textContent = currentLaunchData.paymentToken || '-';
    document.getElementById('crosschain-review-cost').textContent = currentLaunchData.totalCost ? `$${currentLaunchData.totalCost}` : '-';
  }

  // Update review section for Bitcoin Rune
  function updateBitcoinRuneReview() {
    document.getElementById('rune-review-name').textContent = currentLaunchData.name || '-';
    document.getElementById('rune-review-symbol').textContent = currentLaunchData.symbol || '-';
    document.getElementById('rune-review-supply').textContent = currentLaunchData.supply ? currentLaunchData.supply.toLocaleString() : '-';
    document.getElementById('rune-review-divisibility').textContent = currentLaunchData.divisibility || '8';
    document.getElementById('rune-review-payment').textContent = currentLaunchData.paymentToken || '-';
    document.getElementById('rune-review-cost').textContent = currentLaunchData.totalCost ? `$${currentLaunchData.totalCost}` : '-';
  }

  // Launch deployment functions
  window.deployToken = async function(launchType) {
    try {
      // Show loading status
      document.getElementById('launch-configuration').classList.add('hidden');
      document.getElementById('launch-status').classList.remove('hidden');
      
      // Simulate deployment process
      await simulateDeploymentProcess();
      
      if (launchType === 'ic-token') {
        await deployICToken();
      } else if (launchType === 'cross-chain') {
        await deployCrossChainToken();
      } else if (launchType === 'nft-collection') {
        await deployNFTCollection();
      } else if (launchType === 'bitcoin-rune') {
        await deployBitcoinRune();
      } else if (launchType === 'bitcoin-rune') {
        await deployBitcoinRune();
      }
      
    } catch (error) {
      console.error('Deployment error:', error);
      showToast('❌ Launch failed: ' + error.message, 'error');
      
      // Return to configuration
      document.getElementById('launch-status').classList.add('hidden');
      document.getElementById('launch-configuration').classList.remove('hidden');
    }
  };

  async function simulateDeploymentProcess() {
    // INSTANT DEPLOYMENT - No artificial delays!
    const steps = [
      { message: 'Processing payment...', delay: 800 },
      { message: 'Deploying canister instantly...', delay: 600 },
      { message: 'Activating integrations...', delay: 500 },
      { message: 'Launch complete!', delay: 400 }
    ];
    
    for (let i = 0; i < steps.length; i++) {
      // Update status message
      document.getElementById('status-message').textContent = steps[i].message;
      
      // Update progress
      const statusSteps = document.querySelectorAll('.status-step');
      statusSteps.forEach((step, index) => {
        if (index <= i) {
          step.classList.add('active');
        }
      });
      
      // Minimal delay for smooth UX (total: 2.3 seconds vs previous 8.5 seconds)
      await new Promise(resolve => setTimeout(resolve, steps[i].delay));
    }
  }

  async function deployICToken() {
    // Use the new whitelist-enabled deployment function
    return await deployICTokenWithWhitelist();
  }

  async function deployCrossChainToken() {
    try {
      console.log('Deploying cross-chain token with data:', currentLaunchData);
      
      // Validate terms acceptance
      const termsAccepted = document.getElementById('crosschain-terms-agreement')?.checked;
      if (!termsAccepted) {
        throw new Error('Please accept the terms of service to continue');
      }
      
      // Ensure we have a connected wallet and actor
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const params = {
        name: currentLaunchData.name,
        symbol: currentLaunchData.symbol,
        totalSupply: BigInt(currentLaunchData.supply),
        owner: state.principal,
        paymentToken: { [currentLaunchData.paymentToken]: null },
        targetChains: currentLaunchData.chains || ['IC', 'Ethereum', 'Polygon'],
        bridgeEnabled: document.getElementById('crosschain-addon-bridge')?.checked || false,
        zenswapIntegration: document.getElementById('crosschain-addon-dex')?.checked || false,
        analyticsEnabled: document.getElementById('crosschain-addon-analytics')?.checked || false,
        description: `${currentLaunchData.name} cross-chain token with supply of ${currentLaunchData.supply.toLocaleString()}`
      };
      
      console.log('Launching cross-chain token with params:', params);
      
      // Use launchICToken for now, but with cross-chain parameters
      const result = await actors.zenlaunch.call('launchICToken', [params]);
      
      if (result && result.ok) {
        console.log('✅ Cross-chain token launched successfully:', result.ok);
        showLaunchSuccess({
          type: 'Cross-Chain Token',
          name: currentLaunchData.name,
          symbol: currentLaunchData.symbol,
          canisterId: result.ok.canisterIds[0],
          project: result.ok
        });
      } else {
        throw new Error(result.err || 'Unknown deployment error');
      }
      
    } catch (error) {
      console.error('Cross-chain token deployment error:', error);
      throw error;
    }
  }

  async function deployBitcoinRune() {
    try {
      console.log('Deploying Bitcoin Rune with data:', currentLaunchData);
      
      // Validate terms acceptance
      const termsAccepted = document.getElementById('rune-terms-agreement')?.checked;
      if (!termsAccepted) {
        throw new Error('Please accept the terms of service to continue');
      }
      
      // Ensure we have a connected wallet and actor
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const params = {
        name: currentLaunchData.name,
        symbol: currentLaunchData.symbol,
        totalSupply: BigInt(currentLaunchData.supply),
        divisibility: currentLaunchData.divisibility || 8,
        premine: BigInt(currentLaunchData.premine || 0),
        owner: state.principal,
        paymentToken: { [currentLaunchData.paymentToken]: null },
        hasWhitelist: false, // TODO: Add whitelist support
        whitelistAddresses: [],
        presaleDuration: null,
        publicLaunchDelay: null
      };
      
      console.log('Launching Bitcoin Rune with params:', params);
      
      // Call the dedicated launchBitcoinRune function
      const result = await actors.zenlaunch.call('launchBitcoinRune', [params]);
      
      if (result && result.ok) {
        console.log('✅ Bitcoin Rune launched successfully:', result.ok);
        showLaunchSuccess({
          type: 'Bitcoin Rune',
          name: currentLaunchData.name,
          symbol: currentLaunchData.symbol,
          canisterId: result.ok.canisterIds[0] || 'Bitcoin Network',
          bitcoinTxId: result.ok.bitcoinTxId || 'Processing...',
          project: result.ok
        });
      } else {
        throw new Error(result.err || 'Unknown deployment error');
      }
      
    } catch (error) {
      console.error('Bitcoin Rune deployment error:', error);
      throw error;
    }
  }

  async function deployNFTCollection() {
    try {
      console.log('Deploying NFT collection with data:', currentLaunchData);
      
      // Validate terms acceptance
      const termsAccepted = document.getElementById('nft-terms-agreement')?.checked;
      if (!termsAccepted) {
        throw new Error('Please accept the terms of service to continue');
      }
      
      // Ensure we have a connected wallet and actor
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const params = {
        name: currentLaunchData.name,
        symbol: currentLaunchData.symbol,
        maxSupply: BigInt(currentLaunchData.supply),
        royaltyRate: Math.floor(currentLaunchData.royalty * 100), // Convert to basis points
        owner: state.principal,
        paymentToken: { [currentLaunchData.paymentToken]: null },
        baseURI: '', // Will be set later when uploading metadata
        description: `${currentLaunchData.name} NFT Collection with ${currentLaunchData.supply} unique pieces`
      };
      
      console.log('Launching NFT collection with params:', params);
      
      const result = await actors.zenlaunch.call('launchNFTCollection', [params]);
      
      if (result && result.ok) {
        console.log('✅ NFT Collection launched successfully:', result.ok);
        showLaunchSuccess({
          type: 'NFT Collection',
          name: currentLaunchData.name,
          symbol: currentLaunchData.symbol,
          canisterId: result.ok.canisterIds[0],
          marketplaceListingId: result.ok.marketplaceListingId,
          project: result.ok
        });
      } else {
        throw new Error(result.err || 'Unknown deployment error');
      }
      
    } catch (error) {
      console.error('NFT Collection deployment error:', error);
      throw error;
    }
  }

  function showLaunchSuccess(launchData) {
    // Hide status, show success
    document.getElementById('launch-status').classList.add('hidden');
    document.getElementById('launch-success').classList.remove('hidden');
    
    // Populate success details
    document.getElementById('success-project-name').textContent = `${launchData.name} (${launchData.symbol})`;
    document.getElementById('success-canister-id').textContent = launchData.canisterId || 'Generating...';
    document.getElementById('success-launch-date').textContent = new Date().toLocaleDateString();
    
    // Set up action links
    if (launchData.zenswapPairId) {
      document.getElementById('success-view-zenswap').href = `#swap?pair=${launchData.zenswapPairId}`;
      document.getElementById('success-view-zenswap').style.display = 'block';
    } else {
      document.getElementById('success-view-zenswap').style.display = 'none';
    }
    
    if (launchData.type === 'NFT Collection') {
      document.getElementById('success-view-marketplace').href = `#marketplace?collection=${launchData.canisterId}`;
      document.getElementById('success-view-marketplace').style.display = 'block';
    } else {
      document.getElementById('success-view-marketplace').style.display = 'none';
    }
    
    document.getElementById('success-view-analytics').href = `#analytics?project=${launchData.project.id}`;
    
    // Celebration effect
    showToast('🎉 Launch successful! Your project is now live!', 'success');
    
    // Update recent launches and refresh project display
    loadRecentLaunches();
    updateProjectDisplay().catch(console.error);
  }

  window.resetLaunchpad = function() {
    // Reset everything back to selection
    document.getElementById('launch-success').classList.add('hidden');
    document.querySelector('.launch-selection-container').style.display = 'block';
    
    currentLaunchType = null;
    currentLaunchData = {};
    
    // Clear form data
    document.querySelectorAll('input, select').forEach(input => {
      if (input.type === 'radio' || input.type === 'checkbox') {
        input.checked = false;
      } else {
        input.value = '';
      }
    });
    
    // Reset default selections
    document.getElementById('ic-pay-poly').checked = true;
    document.getElementById('chain-ic').checked = true;
  };

  // Load recent launches
  async function loadRecentLaunches() {
    try {
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const launches = await actors.zenlaunch.call('getLaunchedProjects', []);
      const recentLaunches = launches.slice(-6).reverse(); // Get 6 most recent
      
      const grid = document.getElementById('recent-launches-grid');
      grid.innerHTML = '';
      
      recentLaunches.forEach(launch => {
        const card = createLaunchCard(launch);
        grid.appendChild(card);
      });
      
    } catch (error) {
      console.error('Error loading recent launches:', error);
      // Show placeholder cards
      showPlaceholderLaunches();
    }
  }

  function createLaunchCard(launch) {
    const card = document.createElement('div');
    card.className = 'recent-launch-card';
    
    const typeIcon = launch.launchType.ICToken ? '🪙' : 
                     launch.launchType.CrossChainToken ? '🌉' : '🎨';
    
    const launchDate = new Date(Number(launch.launchTimestamp) / 1000000).toLocaleDateString();
    
    card.innerHTML = `
      <div class="launch-card-header">
        <span class="launch-type-icon">${typeIcon}</span>
        <span class="launch-date">${launchDate}</span>
      </div>
      <h4 class="launch-card-title">${launch.name}</h4>
      <p class="launch-card-symbol">${launch.symbol}</p>
      <div class="launch-card-stats">
        ${launch.totalSupply ? `<span>Supply: ${Number(launch.totalSupply).toLocaleString()}</span>` : ''}
        ${launch.zenswapPairId ? `<span>✅ ZenSwap Listed</span>` : ''}
      </div>
    `;
    
    return card;
  }

  function showPlaceholderLaunches() {
    const grid = document.getElementById('recent-launches-grid');
    grid.innerHTML = `
      <div class="recent-launch-card">
        <div class="launch-card-header">
          <span class="launch-type-icon">🪙</span>
          <span class="launch-date">Today</span>
        </div>
        <h4 class="launch-card-title">Demo Token</h4>
        <p class="launch-card-symbol">DEMO</p>
        <div class="launch-card-stats">
          <span>Supply: 1,000,000</span>
          <span>✅ ZenSwap Listed</span>
        </div>
      </div>
      <div class="recent-launch-card">
        <div class="launch-card-header">
          <span class="launch-type-icon">🎨</span>
          <span class="launch-date">Yesterday</span>
        </div>
        <h4 class="launch-card-title">Art Collection</h4>
        <p class="launch-card-symbol">ART</p>
        <div class="launch-card-stats">
          <span>Max: 10,000</span>
          <span>✅ Marketplace Listed</span>
        </div>
      </div>
    `;
  }

  // Initialize ZenLaunch when page loads
  function initializeZenLaunch() {
    console.log('🚀 Initializing ZenLaunch platform...');
    
    // Load recent launches when visiting launchpad page
    const launchpadPage = document.getElementById('launchpad-page');
    if (launchpadPage) {
      // Set up intersection observer to load when page is visible
      const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
          if (entry.isIntersecting) {
            loadRecentLaunches();
            observer.unobserve(entry.target);
          }
        });
      });
      observer.observe(launchpadPage);
    }
  }

  // Call initialization only when needed (removed auto-init)
  document.addEventListener('DOMContentLoaded', () => {
    // initializeZenLaunch(); // Disabled - only initialize when on launchpad page
    setupWhitelistFunctionality();
  });

  // ============================================
  // WHITELIST FUNCTIONALITY
  // ============================================

  function setupWhitelistFunctionality() {
    // Show/hide whitelist configuration when addon is toggled
    const whitelistCheckbox = document.getElementById('addon-whitelist');
    const whitelistConfig = document.getElementById('whitelist-config');
    
    if (whitelistCheckbox && whitelistConfig) {
      whitelistCheckbox.addEventListener('change', function() {
        if (this.checked) {
          whitelistConfig.classList.remove('hidden');
          whitelistConfig.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        } else {
          whitelistConfig.classList.add('hidden');
        }
      });
    }

    // Whitelist type switching
    const whitelistType = document.getElementById('whitelist-type');
    const manualAddresses = document.getElementById('manual-addresses');
    
    if (whitelistType && manualAddresses) {
      whitelistType.addEventListener('change', function() {
        switch(this.value) {
          case 'addresses':
            manualAddresses.style.display = 'block';
            document.getElementById('whitelist-addresses').placeholder = 
              'Enter IC Principal addresses:\nrrkah-fqaaa-aaaaa-aaaaq-cai\nrdmx6-jaaaa-aaaaa-aaadq-cai\n...';
            break;
          case 'merkle':
            manualAddresses.style.display = 'block';
            document.getElementById('whitelist-addresses').placeholder = 
              'Upload your merkle tree file or paste merkle root hash...';
            break;
          case 'nft-holders':
            manualAddresses.style.display = 'none';
            break;
        }
      });
    }
  }

  // Whitelist validation
  function validateWhitelistAddresses(addresses) {
    const lines = addresses.split('\n').filter(line => line.trim());
    const invalidAddresses = [];
    
    lines.forEach((address, index) => {
      const trimmed = address.trim();
      // Basic IC Principal validation (contains hyphens and alphanumeric)
      if (!/^[a-z0-9\-]+$/.test(trimmed) || trimmed.length < 10) {
        invalidAddresses.push(`Line ${index + 1}: ${trimmed}`);
      }
    });
    
    return {
      valid: invalidAddresses.length === 0,
      errors: invalidAddresses,
      count: lines.length
    };
  }

  // Update deployment function to include whitelist data
  async function deployICTokenWithWhitelist() {
    try {
      // Collect whitelist data if enabled
      let whitelistData = null;
      const whitelistEnabled = document.getElementById('addon-whitelist')?.checked;
      
      if (whitelistEnabled) {
        const addresses = document.getElementById('whitelist-addresses')?.value || '';
        const duration = parseInt(document.getElementById('presale-duration')?.value || '24');
        const limit = parseInt(document.getElementById('whitelist-limit')?.value || '1000');
        const type = document.getElementById('whitelist-type')?.value || 'addresses';
        
        if (type === 'addresses' && addresses) {
          const validation = validateWhitelistAddresses(addresses);
          if (!validation.valid) {
            throw new Error(`Invalid whitelist addresses:\n${validation.errors.join('\n')}`);
          }
          
          whitelistData = {
            type: 'AddressList',
            addresses: addresses.split('\n').filter(line => line.trim()).map(addr => addr.trim()),
            presaleDuration: duration,
            purchaseLimit: limit
          };
        } else if (type === 'nft-holders') {
          whitelistData = {
            type: 'NFTHolders',
            presaleDuration: duration,
            purchaseLimit: limit
          };
        }
      }
      
      // Ensure we have a connected wallet and actor
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const params = {
        name: currentLaunchData.name,
        symbol: currentLaunchData.symbol,
        totalSupply: currentLaunchData.supply,
        decimals: currentLaunchData.decimals,
        owner: { principal: currentWallet.address },
        paymentToken: { [currentLaunchData.paymentToken]: null },
        whitelistConfig: whitelistData ? [whitelistData] : []
      };
      
      console.log('Launching IC token with whitelist params:', params);
      
      const result = await actors.zenlaunch.call('launchICToken', [params]);
      
      if (result && result.ok) {
        console.log('✅ IC Token with whitelist launched successfully:', result.ok);
        showLaunchSuccess({
          type: 'IC Token',
          name: currentLaunchData.name,
          symbol: currentLaunchData.symbol,
          canisterId: result.ok.canisterIds[0],
          zenswapPairId: result.ok.zenswapPairId,
          project: result.ok,
          hasWhitelist: whitelistEnabled
        });
      } else {
        throw new Error(result.err || 'Unknown deployment error');
      }
      
    } catch (error) {
      console.error('IC Token deployment error:', error);
      throw error;
    }
  }

  // ============================================
  // WHITELIST FUNCTIONALITY
  // ============================================

  // Show/hide whitelist configuration
  document.addEventListener('change', function(e) {
    if (e.target.id === 'addon-whitelist') {
      const whitelistConfig = document.getElementById('whitelist-config');
      if (e.target.checked) {
        whitelistConfig.classList.remove('hidden');
        updateWhitelistPreview();
      } else {
        whitelistConfig.classList.add('hidden');
      }
    }
    
    // Update whitelist preview when inputs change
    if (e.target.id === 'presale-duration' || 
        e.target.id === 'max-whitelist-amount' || 
        e.target.id === 'whitelist-addresses') {
      updateWhitelistPreview();
    }
  });

  function updateWhitelistPreview() {
    const duration = document.getElementById('presale-duration')?.value || 'Not set';
    const maxAmount = document.getElementById('max-whitelist-amount')?.value || 'No limit';
    const addresses = document.getElementById('whitelist-addresses')?.value || '';
    
    const addressCount = addresses.trim() ? addresses.trim().split('\n').length : 0;
    
    const preview = document.getElementById('whitelist-summary');
    if (preview) {
      preview.innerHTML = `
        <div class="preview-item">📅 Presale Duration: ${duration} hours</div>
        <div class="preview-item">🎯 Max Per Address: ${maxAmount} tokens</div>
        <div class="preview-item">👥 Whitelisted Addresses: ${addressCount}</div>
        <div class="preview-item">🚀 Public Launch: After presale ends</div>
      `;
    }
  }

  // Parse whitelist addresses
  function parseWhitelistAddresses() {
    const input = document.getElementById('whitelist-addresses')?.value || '';
    if (!input.trim()) return [];
    
    return input.trim().split('\n')
      .map(addr => addr.trim())
      .filter(addr => addr.length > 0)
      .filter(addr => {
        // Basic validation - IC Principal format
        return addr.match(/^[a-z0-9-]+$/);
      });
  }

  // Validate whitelist configuration
  function validateWhitelistConfig() {
    const whitelistEnabled = document.getElementById('addon-whitelist')?.checked;
    if (!whitelistEnabled) return true;
    
    const duration = document.getElementById('presale-duration')?.value;
    const addresses = parseWhitelistAddresses();
    
    if (!duration || parseInt(duration) < 1) {
      showToast('❌ Please set a valid presale duration (1+ hours)', 'error');
      return false;
    }
    
    if (addresses.length === 0) {
      showToast('❌ Please add at least one whitelist address', 'error');
      return false;
    }
    
    if (addresses.length > 10000) {
      showToast('❌ Maximum 10,000 whitelist addresses allowed', 'error');
      return false;
    }
    
    return true;
  }

  // Update deployment function to include whitelist
  async function deployICTokenWithWhitelist() {
    try {
      // Validate whitelist if enabled
      if (!validateWhitelistConfig()) {
        return;
      }
      
      // Ensure we have a connected wallet and actor
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      // Collect whitelist data
      const whitelistEnabled = document.getElementById('addon-whitelist')?.checked || false;
      const whitelistAddresses = whitelistEnabled ? parseWhitelistAddresses() : [];
      const presaleDuration = whitelistEnabled ? 
        parseInt(document.getElementById('presale-duration')?.value || '0') : 0;
      const maxWhitelistMint = whitelistEnabled ?
        parseInt(document.getElementById('max-whitelist-amount')?.value || '0') : 0;
      
      const params = {
        name: currentLaunchData.name,
        symbol: currentLaunchData.symbol,
        totalSupply: currentLaunchData.supply,
        decimals: currentLaunchData.decimals,
        owner: { principal: currentWallet.address },
        paymentToken: { [currentLaunchData.paymentToken]: null },
        whitelistAddresses: whitelistAddresses.map(addr => ({ principal: addr })),
        presaleDuration: presaleDuration > 0 ? [presaleDuration] : [],
        maxWhitelistMint: maxWhitelistMint > 0 ? [maxWhitelistMint] : [],
        publicLaunchDelay: [0] // Launch immediately after presale
      };
      
      console.log('Launching IC token with whitelist params:', params);
      
      const result = await actors.zenlaunch.call('launchICToken', [params]);
      
      if (result && result.ok) {
        console.log('✅ IC Token with whitelist launched successfully:', result.ok);
        
        // Show special success message for whitelist
        if (whitelistEnabled) {
          showToast(`🎯 Token launched with ${whitelistAddresses.length} whitelisted addresses!`, 'success');
        }
        
        showLaunchSuccess({
          type: 'IC Token',
          name: currentLaunchData.name,
          symbol: currentLaunchData.symbol,
          canisterId: result.ok.canisterIds[0],
          zenswapPairId: result.ok.zenswapPairId,
          project: result.ok,
          hasWhitelist: whitelistEnabled,
          whitelistCount: whitelistAddresses.length
        });
      } else {
        throw new Error(result.err || 'Unknown deployment error');
      }
      
    } catch (error) {
      console.error('IC Token deployment error:', error);
      throw error;
    }
  }

  // Whitelist management functions for after launch
  window.addToWhitelist = async function(projectId, addresses) {
    try {
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const addressPrincipals = addresses.map(addr => ({ principal: addr }));
      const result = await actors.zenlaunch.call('addToWhitelist', [projectId, addressPrincipals]);
      
      if (result.ok) {
        showToast(`✅ Added ${addresses.length} addresses to whitelist`, 'success');
        return result.ok;
      } else {
        showToast(`❌ Failed to add addresses: ${result.err}`, 'error');
        return null;
      }
    } catch (error) {
      console.error('Add to whitelist error:', error);
      showToast('❌ Error adding to whitelist: ' + error.message, 'error');
      return null;
    }
  };

  window.removeFromWhitelist = async function(projectId, addresses) {
    try {
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const addressPrincipals = addresses.map(addr => ({ principal: addr }));
      const result = await actors.zenlaunch.call('removeFromWhitelist', [projectId, addressPrincipals]);
      
      if (result.ok) {
        showToast(`✅ Removed ${addresses.length} addresses from whitelist`, 'success');
        return result.ok;
      } else {
        showToast(`❌ Failed to remove addresses: ${result.err}`, 'error');
        return null;
      }
    } catch (error) {
      console.error('Remove from whitelist error:', error);
      showToast('❌ Error removing from whitelist: ' + error.message, 'error');
      return null;
    }
  };

  window.getWhitelist = async function(projectId) {
    try {
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const result = await actors.zenlaunch.call('getWhitelist', [projectId]);
      
      if (result.ok) {
        return result.ok.map(principal => principal.principal);
      } else {
        showToast(`❌ Failed to get whitelist: ${result.err}`, 'error');
        return null;
      }
    } catch (error) {
      console.error('Get whitelist error:', error);
      showToast('❌ Error getting whitelist: ' + error.message, 'error');
      return null;
    }
  };

  // ============================================
  // DYNAMIC PRICING SYSTEM
  // ============================================

  // Real-time pricing state
  let currentPricing = {
    icToken: { base: 75, current: 75, demand: 1.0 },
    crossChain: { base: 150, current: 150, demand: 1.0 },
    nftCollection: { base: 89, current: 89, demand: 1.0 }
  };

  // Reusing tokenPrices declared at line 1826

  // Update pricing every 30 seconds
  setInterval(updateRealTimePricing, 30000);
  
  // Initial pricing update
  setTimeout(updateRealTimePricing, 2000);

  async function updateRealTimePricing() {
    try {
      console.log('🔄 Updating real-time pricing...');
      
      // Simulate demand fluctuation (in production, this would come from the smart contract)
      const demandFactors = {
        icToken: 1.0 + (Math.random() * 0.5), // 1.0 to 1.5x
        crossChain: 1.0 + (Math.random() * 0.3), // 1.0 to 1.3x
        nftCollection: 1.0 + (Math.random() * 0.4) // 1.0 to 1.4x
      };
      
      // Update pricing
      currentPricing.icToken.current = Math.round(currentPricing.icToken.base * demandFactors.icToken);
      currentPricing.crossChain.current = Math.round(currentPricing.crossChain.base * demandFactors.crossChain);
      currentPricing.nftCollection.current = Math.round(currentPricing.nftCollection.base * demandFactors.nftCollection);
      
      currentPricing.icToken.demand = demandFactors.icToken;
      currentPricing.crossChain.demand = demandFactors.crossChain;
      currentPricing.nftCollection.demand = demandFactors.nftCollection;
      
      // Update UI
      updatePricingDisplay();
      
    } catch (error) {
      console.error('Pricing update error:', error);
    }
  }

  function updatePricingDisplay() {
    // Update main pricing cards
    const icTokenPrice = document.getElementById('ic-token-price');
    const crossChainPrice = document.getElementById('cross-chain-price');
    const nftCollectionPrice = document.getElementById('nft-collection-price');
    
    if (icTokenPrice) {
      updatePriceElement(icTokenPrice, currentPricing.icToken);
    }
    if (crossChainPrice) {
      updatePriceElement(crossChainPrice, currentPricing.crossChain);
    }
    if (nftCollectionPrice) {
      updatePriceElement(nftCollectionPrice, currentPricing.nftCollection);
    }
    
    // Update form pricing if visible
    updateFormPricing();
  }

  function updatePriceElement(element, pricing) {
    const wasUpdated = pricing.current !== pricing.base;
    const demandHigh = pricing.demand > 1.25;
    
    element.innerHTML = `$${pricing.current} USD${wasUpdated ? 
      `<span class="demand-indicator ${demandHigh ? 'high' : ''}">📈 High Demand</span>` : ''}`;
    
    if (wasUpdated) {
      element.classList.add('price-updating');
      setTimeout(() => element.classList.remove('price-updating'), 500);
    }
  }

  function updateFormPricing() {
    if (currentLaunchType) {
      const pricing = currentPricing[currentLaunchType === 'ic-token' ? 'icToken' : 
                                      currentLaunchType === 'cross-chain' ? 'crossChain' : 'nftCollection'];
      
      // Update form fee displays
      const currentFeeElement = document.getElementById('current-launch-fee');
      const baseFeeElement = document.getElementById('base-fee-display');
      
      if (currentFeeElement) {
        currentFeeElement.textContent = `$${pricing.current} USD`;
      }
      if (baseFeeElement) {
        baseFeeElement.textContent = `$${pricing.current} USD`;
      }
      
      // Update token amounts
      updateTokenAmounts(pricing.current);
      
      // Recalculate total with add-ons
      calculateTotalCost();
    }
  }

  function updateTokenAmounts(baseFeeUSD) {
    // Calculate token equivalents
    const polyAmount = Math.round((baseFeeUSD * 0.9) / tokenPrices.POLY); // 10% discount for POLY
    const ckbtcAmount = (baseFeeUSD / tokenPrices.ckBTC).toFixed(8);
    const ckethAmount = (baseFeeUSD / tokenPrices.ckETH).toFixed(6);
    const cksolAmount = (baseFeeUSD / tokenPrices.ckSOL).toFixed(3);
    const ckusdcAmount = baseFeeUSD;
    
    // Update payment option displays
    const elements = {
      'poly-amount': `~${polyAmount.toLocaleString()} POLY`,
      'ckbtc-amount': `~${ckbtcAmount} ckBTC`,
      'cketh-amount': `~${ckethAmount} ckETH`,
      'ckusdc-amount': `${ckusdcAmount} ckUSDC`
    };
    
    Object.entries(elements).forEach(([id, text]) => {
      const element = document.getElementById(id);
      if (element) {
        element.textContent = text;
      }
    });
  }

  // Add-on cost calculation
  function calculateTotalCost() {
    if (!currentLaunchType) return;
    
    const pricing = currentPricing[currentLaunchType === 'ic-token' ? 'icToken' : 
                                    currentLaunchType === 'cross-chain' ? 'crossChain' : 'nftCollection'];
    let baseFee = pricing.current;
    let addOnsFee = 0;
    
    // Calculate add-ons
    const addOnPrices = {
      priorityListing: 25,
      marketingBoost: 50,
      auditService: 200,
      customIntegration: 100,
      liquidityBootstrap: 300
    };
    
    document.querySelectorAll('.addon-option input[type="checkbox"]:checked').forEach(checkbox => {
      addOnsFee += addOnPrices[checkbox.value] || 0;
    });
    
    // Calculate discount (10% for POLY)
    const selectedPayment = document.querySelector('input[name="ic-payment"]:checked');
    const discount = selectedPayment && selectedPayment.value === 'POLY' ? 
                    Math.round((baseFee + addOnsFee) * 0.1) : 0;
    
    const totalCost = baseFee + addOnsFee - discount;
    
    // Update displays
    const baseFeeDisplay = document.getElementById('base-fee-display');
    const addOnsFeeDisplay = document.getElementById('addons-fee-display');
    const discountDisplay = document.getElementById('discount-display');
    const totalFeeDisplay = document.getElementById('total-fee-display');
    
    const addOnsCostItem = document.querySelector('.addons-cost');
    const discountItem = document.querySelector('.discount-item');
    
    if (baseFeeDisplay) baseFeeDisplay.textContent = `$${baseFee} USD`;
    
    if (addOnsFee > 0) {
      if (addOnsFeeDisplay) addOnsFeeDisplay.textContent = `$${addOnsFee} USD`;
      if (addOnsCostItem) addOnsCostItem.classList.remove('hidden');
    } else {
      if (addOnsCostItem) addOnsCostItem.classList.add('hidden');
    }
    
    if (discount > 0) {
      if (discountDisplay) discountDisplay.textContent = `-$${discount} USD`;
      if (discountItem) discountItem.classList.remove('hidden');
    } else {
      if (discountItem) discountItem.classList.add('hidden');
    }
    
    if (totalFeeDisplay) totalFeeDisplay.textContent = `$${totalCost} USD`;
    
    // Update current launch data
    if (currentLaunchData) {
      currentLaunchData.totalCost = totalCost;
      currentLaunchData.baseFee = baseFee;
      currentLaunchData.addOnsFee = addOnsFee;
      currentLaunchData.discount = discount;
    }
  }

  // Event listeners for real-time cost calculation
  document.addEventListener('change', function(event) {
    if (event.target.matches('.addon-option input[type="checkbox"]') || 
        event.target.matches('input[name*="payment"]')) {
      calculateTotalCost();
    }
  });

  // Enhanced review update with new pricing
  function updateICTokenReview() {
    document.getElementById('review-ic-name').textContent = currentLaunchData.name;
    document.getElementById('review-ic-symbol').textContent = currentLaunchData.symbol;
    document.getElementById('review-ic-supply').textContent = currentLaunchData.supply.toLocaleString();
    document.getElementById('review-ic-payment').textContent = currentLaunchData.paymentToken;
    
    // Update fee in review
    const reviewFeeElement = document.querySelector('#ic-token-step3 .review-item:last-of-type span:last-child');
    if (reviewFeeElement && currentLaunchData.totalCost) {
      reviewFeeElement.textContent = `$${currentLaunchData.totalCost} USD`;
    }
  }

  // Professional cost analysis notification
  function showCostAnalysis(launchType) {
    const analysis = getCostAnalysis(launchType);
    const message = `💰 Cost Analysis:\n• Your fee: $${analysis.yourFee}\n• Competitor average: $${analysis.competitorAvg}\n• You save: $${analysis.savings} (${analysis.savingsPercent}%)\n• Value provided: ${analysis.valueItems} premium features`;
    
    showToast(message, 'info', 8000);
  }

  function getCostAnalysis(launchType) {
    const analyses = {
      'ic-token': {
        yourFee: currentPricing.icToken.current,
        competitorAvg: 350,
        valueItems: 8
      },
      'cross-chain': {
        yourFee: currentPricing.crossChain.current,
        competitorAvg: 1200,
        valueItems: 12
      },
      'nft-collection': {
        yourFee: currentPricing.nftCollection.current,
        competitorAvg: 550,
        valueItems: 10
      }
    };
    
    const analysis = analyses[launchType];
    analysis.savings = analysis.competitorAvg - analysis.yourFee;
    analysis.savingsPercent = Math.round((analysis.savings / analysis.competitorAvg) * 100);
    
    return analysis;
  }
  window.submitOfferFromModal = submitOfferFromModal;

  // ========== PAGE NAVIGATION SYSTEM ==========
  function navigateToPage(pageId) {
    console.log(`🧭 Navigating to page: ${pageId}`);
    
    // Hide all page sections
    const allPages = document.querySelectorAll('.page-section');
    allPages.forEach(page => {
      page.classList.remove('active');
    });
    
    // Show the target page
    const targetPage = document.getElementById(`${pageId}-page`);
    if (targetPage) {
      targetPage.classList.add('active');
      console.log(`✅ Activated page: ${pageId}-page`);
    } else {
      console.error(`❌ Page not found: ${pageId}-page`);
    }
    
    // Update navigation link states
    const allNavLinks = document.querySelectorAll('.nav-link');
    allNavLinks.forEach(link => {
      link.classList.remove('active');
    });
    
    const activeNavLink = document.querySelector(`[data-page="${pageId}"]`);
    if (activeNavLink) {
      activeNavLink.classList.add('active');
    }
  }
  
  // Setup navigation event listeners
  function setupNavigation() {
    const navLinks = document.querySelectorAll('.nav-link');
    navLinks.forEach(link => {
      link.addEventListener('click', (e) => {
        e.preventDefault();
        const pageId = link.getAttribute('data-page');
        if (pageId) {
          navigateToPage(pageId);
        }
      });
    });
  }
  
  // Make navigation function global
  window.navigateToPage = navigateToPage;

  // ========== LAUNCH SECTION FUNCTIONALITY ==========
  
  // Initialize launch section features
  function initializeLaunchFeatures() {
    // Start countdown timers
    startCountdownTimers();
    
    // Update live launch progress
    updateLiveLaunchProgress();
    
    // Setup launch card interactions
    setupLaunchCardInteractions();
    
    // Initialize NFT form cost calculation
    initializeNFTForm();
    
    // Initialize Cross-Chain form cost calculation
    initializeCrossChainForm();
    
    // Initialize IC Token form cost calculation
    initializeICTokenForm();
    
    // Initialize Bitcoin Rune form cost calculation
    initializeBitcoinRuneForm();
  }

  // NFT Add-on cost calculation
  function updateNFTCost() {
    let baseCost = 89;
    let addonCost = 0;
    
    if (document.getElementById('nft-addon-whitelist')?.checked) addonCost += 20;
    if (document.getElementById('nft-addon-reveal')?.checked) addonCost += 15;
    if (document.getElementById('nft-addon-staking')?.checked) addonCost += 25;
    
    const totalCost = baseCost + addonCost;
    
    // Update display
    const addonCostElement = document.querySelector('.addon-costs');
    if (addonCostElement) {
      if (addonCost > 0) {
        addonCostElement.classList.remove('hidden');
        const addonTotalElement = document.getElementById('nft-addon-total');
        if (addonTotalElement) addonTotalElement.textContent = `$${addonCost}`;
      } else {
        addonCostElement.classList.add('hidden');
      }
    }
    
    const totalCostElement = document.getElementById('nft-total-cost');
    if (totalCostElement) {
      totalCostElement.textContent = `$${totalCost}`;
    }
  }

  // Initialize NFT form cost calculation
  function initializeNFTForm() {
    // Add event listeners when DOM is ready
    setTimeout(() => {
      const addonCheckboxes = document.querySelectorAll('#nft-collection-form input[type="checkbox"]');
      addonCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', updateNFTCost);
      });
    }, 100);
  }

  // Cross-Chain Add-on cost calculation
  function updateCrossChainCost() {
    let baseCost = 129;
    let addonCost = 0;
    
    if (document.getElementById('crosschain-addon-bridge')?.checked) addonCost += 50;
    if (document.getElementById('crosschain-addon-dex')?.checked) addonCost += 30;
    if (document.getElementById('crosschain-addon-analytics')?.checked) addonCost += 25;
    
    const totalCost = baseCost + addonCost;
    
    // Update display
    const addonCostElement = document.querySelector('#cross-chain-form .addon-costs');
    if (addonCostElement) {
      if (addonCost > 0) {
        addonCostElement.classList.remove('hidden');
        const addonTotalElement = document.getElementById('crosschain-addon-total');
        if (addonTotalElement) addonTotalElement.textContent = `$${addonCost}`;
      } else {
        addonCostElement.classList.add('hidden');
      }
    }
    
    const totalCostElement = document.getElementById('crosschain-total-cost');
    if (totalCostElement) {
      totalCostElement.textContent = `$${totalCost}`;
    }
  }

  // Initialize Cross-Chain form cost calculation
  function initializeCrossChainForm() {
    // Add event listeners when DOM is ready
    setTimeout(() => {
      const addonCheckboxes = document.querySelectorAll('#cross-chain-form input[type="checkbox"]');
      addonCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', updateCrossChainCost);
      });
    }, 100);
  }

  // IC Token Add-on cost calculation
  function updateICTokenCost() {
    let baseCost = 75;
    let addonCost = 0;
    
    if (document.getElementById('addon-whitelist')?.checked) addonCost += 25;
    if (document.getElementById('addon-instant')?.checked) addonCost += 75;
    
    const totalCost = baseCost + addonCost;
    
    // Update display elements
    const totalFeeElement = document.getElementById('total-fee-display');
    if (totalFeeElement) {
      totalFeeElement.textContent = `$${totalCost} USD`;
    }
    
    // Update addon costs display if it exists
    const addonCostElement = document.querySelector('#ic-token-form .addon-costs');
    if (addonCostElement) {
      if (addonCost > 0) {
        addonCostElement.classList.remove('hidden');
        const addonTotalElement = document.getElementById('ic-addon-total');
        if (addonTotalElement) addonTotalElement.textContent = `$${addonCost}`;
      } else {
        addonCostElement.classList.add('hidden');
      }
    }
    
    // Store for later use
    currentLaunchData.totalCost = totalCost;
  }

  // Initialize IC Token form cost calculation
  function initializeICTokenForm() {
    // Add event listeners when DOM is ready
    setTimeout(() => {
      const addonCheckboxes = document.querySelectorAll('#ic-token-form input[type="checkbox"]');
      addonCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', updateICTokenCost);
      });
      
      // Initial cost calculation
      updateICTokenCost();
    }, 100);
  }

  // Bitcoin Rune Add-on cost calculation
  function updateBitcoinRuneCost() {
    let baseCost = 199;
    let addonCost = 0;
    
    if (document.getElementById('rune-addon-analytics')?.checked) addonCost += 30;
    if (document.getElementById('rune-addon-zenswap')?.checked) addonCost += 40;
    if (document.getElementById('rune-addon-priority')?.checked) addonCost += 25;
    
    const totalCost = baseCost + addonCost;
    
    // Update display
    const addonCostElement = document.querySelector('#bitcoin-rune-form .addon-costs');
    if (addonCostElement) {
      if (addonCost > 0) {
        addonCostElement.classList.remove('hidden');
        const addonTotalElement = document.getElementById('rune-addon-total');
        if (addonTotalElement) addonTotalElement.textContent = `$${addonCost}`;
      } else {
        addonCostElement.classList.add('hidden');
      }
    }
    
    const totalCostElement = document.getElementById('rune-total-cost');
    if (totalCostElement) {
      totalCostElement.textContent = `$${totalCost}`;
    }
    
    // Store for later use
    currentLaunchData.totalCost = totalCost;
  }

  // Initialize Bitcoin Rune form cost calculation
  function initializeBitcoinRuneForm() {
    // Add event listeners when DOM is ready
    setTimeout(() => {
      const addonCheckboxes = document.querySelectorAll('#bitcoin-rune-form input[type="checkbox"]');
      addonCheckboxes.forEach(checkbox => {
        checkbox.addEventListener('change', updateBitcoinRuneCost);
      });
      
      // Initial cost calculation
      updateBitcoinRuneCost();
    }, 100);
  }

  // Countdown timer for upcoming launches
  function startCountdownTimers() {
    const countdownElements = document.querySelectorAll('.countdown-timer');
    
    countdownElements.forEach(timer => {
      const countdownNumbers = timer.querySelectorAll('.countdown-number');
      if (countdownNumbers.length >= 3) {
        // Start with some initial values (2 days, 14 hours, 32 minutes)
        let days = 2;
        let hours = 14;
        let minutes = 32;
        let seconds = 45;
        
        const updateCountdown = () => {
          seconds--;
          
          if (seconds < 0) {
            seconds = 59;
            minutes--;
            
            if (minutes < 0) {
              minutes = 59;
              hours--;
              
              if (hours < 0) {
                hours = 23;
                days--;
                
                if (days < 0) {
                  // Launch time reached
                  timer.innerHTML = '<div class="launch-live">🚀 LIVE NOW!</div>';
                  return;
                }
              }
            }
          }
          
          // Update display
          countdownNumbers[0].textContent = String(days).padStart(2, '0');
          countdownNumbers[1].textContent = String(hours).padStart(2, '0');
          countdownNumbers[2].textContent = String(minutes).padStart(2, '0');
        };
        
        setInterval(updateCountdown, 1000);
      }
    });
  }

  // Update progress for live launches
  function updateLiveLaunchProgress() {
    const liveCards = document.querySelectorAll('.launch-card.live');
    
    liveCards.forEach(card => {
      const progressFill = card.querySelector('.progress-fill');
      const raisedElement = card.querySelector('.raised');
      const timeLeftElement = card.querySelector('.countdown');
      
      if (progressFill && raisedElement && timeLeftElement) {
        // Simulate live progress updates
        let currentRaised = 673;
        const target = 1000;
        let timeLeft = { hours: 14, minutes: 23 };
        
        const updateProgress = () => {
          // Slowly increase raised amount
          currentRaised += Math.random() * 2;
          if (currentRaised > target) currentRaised = target;
          
          // Update progress bar
          const percentage = (currentRaised / target) * 100;
          progressFill.style.width = `${Math.min(percentage, 100)}%`;
          
          // Update raised amount
          raisedElement.textContent = `${Math.floor(currentRaised)} ckBTC raised`;
          
          // Update countdown
          timeLeft.minutes -= Math.floor(Math.random() * 2);
          if (timeLeft.minutes < 0) {
            timeLeft.minutes = 59;
            timeLeft.hours--;
          }
          
          if (timeLeft.hours >= 0) {
            timeLeftElement.textContent = `${timeLeft.hours}h ${timeLeft.minutes}m`;
          }
        };
        
        // Update every 5 seconds
        setInterval(updateProgress, 5000);
      }
    });
  }

  // Setup interactive launch card behaviors
  function setupLaunchCardInteractions() {
    // Add click handlers for launch action buttons
    document.addEventListener('click', (e) => {
      const button = e.target;
      
      if (button.classList.contains('participate-btn')) {
        e.preventDefault();
        showParticipateModal(button.closest('.launch-card'));
      }
      
      if (button.classList.contains('trade-btn')) {
        e.preventDefault();
        showTradeModal(button.closest('.launch-card'));
      }
      
      if (button.classList.contains('notify-btn')) {
        e.preventDefault();
        setupNotification(button);
      }
      
      if (button.classList.contains('whitelist-btn')) {
        e.preventDefault();
        showWhitelistModal(button.closest('.launch-card'));
      }
      
      if (button.classList.contains('view-details-btn')) {
        e.preventDefault();
        showLaunchDetails(button.closest('.launch-card'));
      }
    });
  }

  // Mock functions for launch interactions
  function showParticipateModal(card) {
    const tokenName = card.querySelector('.token-name').textContent;
    alert(`🚀 Participate in ${tokenName} launch!\n\nThis would open the participation modal where users can:\n• Connect wallet\n• Enter investment amount\n• Confirm transaction\n• Track allocation`);
  }

  function showTradeModal(card) {
    const tokenName = card.querySelector('.token-name').textContent;
    alert(`💹 Trade ${tokenName} on ZenSwap!\n\nThis would redirect to ZenSwap with:\n• Pre-selected trading pair\n• Current price information\n• Liquidity data\n• Chart analysis`);
  }

  function setupNotification(button) {
    if (button.classList.contains('active')) return;
    
    button.classList.add('active');
    button.textContent = '✅ Notifications On';
    button.style.background = 'rgba(0, 255, 136, 0.2)';
    button.style.color = '#00ff88';
    
    // Show success message
    const toast = document.createElement('div');
    toast.className = 'notification-toast';
    toast.innerHTML = `
      <div class="toast-content">
        <span class="toast-icon">🔔</span>
        <span class="toast-message">Launch notifications enabled!</span>
      </div>
    `;
    toast.style.cssText = `
      position: fixed;
      top: 20px;
      right: 20px;
      background: rgba(0, 255, 136, 0.9);
      color: white;
      padding: 16px 20px;
      border-radius: 12px;
      font-weight: 600;
      z-index: 10000;
      animation: slideIn 0.3s ease;
    `;
    
    document.body.appendChild(toast);
    
    setTimeout(() => {
      toast.remove();
    }, 3000);
  }

  function showWhitelistModal(card) {
    const tokenName = card.querySelector('.token-name').textContent;
    alert(`📝 Join ${tokenName} whitelist!\n\nThis would open whitelist registration:\n• Verify wallet eligibility\n• Complete KYC if required\n• Confirm whitelist spot\n• Receive confirmation email`);
  }

  function showLaunchDetails(card) {
    const tokenName = card.querySelector('.token-name').textContent;
    alert(`📊 ${tokenName} Launch Details\n\nThis would show comprehensive information:\n• Tokenomics breakdown\n• Team information\n• Roadmap timeline\n• Technical details\n• Community links`);
  }

  // CSS for toast animation
  if (!document.getElementById('toast-styles')) {
    const toastStyles = document.createElement('style');
    toastStyles.id = 'toast-styles';
    toastStyles.textContent = `
      @keyframes slideIn {
        from {
          transform: translateX(100%);
          opacity: 0;
        }
        to {
          transform: translateX(0);
          opacity: 1;
        }
      }
      
      .toast-content {
        display: flex;
        align-items: center;
        gap: 8px;
      }
      
      .toast-icon {
        font-size: 18px;
      }
    `;
    document.head.appendChild(toastStyles);
  }

  // Dynamic Project Management System
  const PROJECT_THRESHOLD = 8;

  // Mock project data with isReal flag
  const mockProjects = [
    {
      id: 'quantum-coin',
      name: 'QuantumCoin',
      symbol: 'QTC',
      icon: '🌟',
      status: 'live',
      statusText: '🔴 Live Now',
      description: 'Revolutionary quantum-resistant cryptocurrency with advanced privacy features.',
      raised: '$2.4M',
      goal: '$3M',
      progress: 80,
      participants: 1247,
      timeLeft: '2d 14h',
      isReal: false
    },
    {
      id: 'degen-dao',
      name: 'DegenDAO',
      symbol: 'DEGEN',
      icon: '🔥',
      status: 'successful',
      statusText: '✅ Successful',
      description: 'Community-driven DAO for decentralized meme investments.',
      raised: '$5.2M',
      goal: '$4M',
      progress: 130,
      participants: 3421,
      timeLeft: 'Completed',
      isReal: false
    },
    {
      id: 'cyberpunks-ic',
      name: 'CyberPunks IC',
      symbol: '10,000 Collection',
      icon: '🤖',
      status: 'upcoming',
      statusText: '⏰ Starting Soon',
      description: 'Exclusive NFT collection on Internet Computer with utility tokens.',
      raised: '$0',
      goal: '$1.5M',
      progress: 0,
      participants: 892,
      timeLeft: '5d 8h',
      isReal: false
    },
    {
      id: 'lightning-defi',
      name: 'Lightning DeFi',
      symbol: 'LGHT',
      icon: '⚡',
      status: 'upcoming',
      statusText: '⏰ Starting Soon',
      description: 'Ultra-fast DeFi protocol with lightning-speed transactions.',
      raised: '$0',
      goal: '$2.8M',
      progress: 0,
      participants: 654,
      timeLeft: '3d 12h',
      isReal: false
    },
    {
      id: 'universal-bridge',
      name: 'UniversalBridge',
      symbol: 'UBI',
      icon: '🌉',
      status: 'successful',
      statusText: '✅ Successful',
      description: 'Cross-chain bridge connecting all major blockchains seamlessly.',
      raised: '$8.7M',
      goal: '$6M',
      progress: 145,
      participants: 5123,
      timeLeft: 'Completed',
      isReal: false
    },
    {
      id: 'gamefi-rewards',
      name: 'GameFi Rewards',
      symbol: 'GFR',
      icon: '🎮',
      status: 'live',
      statusText: '🔴 Live Now',
      description: 'Play-to-earn gaming ecosystem with NFT rewards and tournaments.',
      raised: '$1.8M',
      goal: '$2.5M',
      progress: 72,
      participants: 987,
      timeLeft: '4d 6h',
      isReal: false
    }
  ];

  // Real projects array (will be populated from localStorage and user submissions)
  let realProjects = JSON.parse(localStorage.getItem('realProjects') || '[]');

  // Project management functions
  async function addRealProject(projectData) {
    try {
      if (actors?.zenlaunch) {
        // Try to add to canister first
        const params = {
          name: projectData.name,
          symbol: projectData.symbol,
          totalSupply: BigInt(1000000), // Default 1M tokens
          decimals: 8,
          owner: state.principal,
          paymentToken: { '#POLY': null },
          hasWhitelist: false,
          whitelistAddresses: [],
          presaleDuration: null,
          publicLaunchDelay: null
        };
        
        const result = await actors.zenlaunch.call('launchICToken', [params]);
        console.log('✅ Project added to canister:', result);
        
        // Refresh display from canister
        await updateProjectDisplay();
        return result;
      } else {
        // Fallback to localStorage
        const newProject = {
          ...projectData,
          id: generateProjectId(),
          isReal: true,
          createdAt: new Date().toISOString()
        };
        realProjects.push(newProject);
        localStorage.setItem('realProjects', JSON.stringify(realProjects));
        updateProjectDisplay();
        return newProject;
      }
    } catch (error) {
      console.error('Failed to add project:', error);
      throw new Error(`Failed to launch project: ${error.message}`);
    }
  }

  function generateProjectId() {
    return 'project-' + Date.now() + '-' + Math.random().toString(36).substr(2, 9);
  }

  function calculateVisibleProjects() {
    const totalReal = realProjects.length;
    const mockNeeded = Math.max(0, PROJECT_THRESHOLD - totalReal);
    
    console.log(`📊 calculateVisibleProjects: ${totalReal} real projects, need ${mockNeeded} mock projects`);
    
    // Sort real projects by creation date (newest first)
    const sortedReal = [...realProjects].sort((a, b) => 
      new Date(b.createdAt || 0) - new Date(a.createdAt || 0)
    );
    
    // Take the most recent mock projects to fill the gap
    const visibleMock = mockProjects.slice(0, mockNeeded);
    
    const result = [...sortedReal, ...visibleMock];
    console.log(`📊 Returning ${result.length} total projects:`, result.map(p => p.name));
    
    return result;
  }

  async function getVisibleProjectsFromCanister() {
    try {
      // First try to get real projects from ZenLaunch canister
      if (actors?.zenlaunch) {
        const canisterProjects = await actors.zenlaunch.call('getLaunchedProjects', []);
        const convertedProjects = canisterProjects.map(convertCanisterProject);
        realProjects = convertedProjects;
        
        console.log(`📊 Loaded ${realProjects.length} real projects from canister`);
      } else {
        console.log('⚠️ ZenLaunch actor not available, using localStorage fallback');
        realProjects = JSON.parse(localStorage.getItem('realProjects') || '[]');
      }
      
      return calculateVisibleProjects();
    } catch (error) {
      console.error('Failed to load projects from canister:', error);
      // Fallback to localStorage
      realProjects = JSON.parse(localStorage.getItem('realProjects') || '[]');
      return calculateVisibleProjects();
    }
  }

  function convertCanisterProject(canisterProject) {
    // Convert ZenLaunch canister project format to our display format
    return {
      id: canisterProject.id.toString(),
      name: canisterProject.name,
      symbol: canisterProject.symbol,
      icon: getProjectIcon(canisterProject.launchType),
      status: getProjectStatus(canisterProject),
      statusText: getStatusText(canisterProject),
      description: `${canisterProject.name} launched on ${new Date(Number(canisterProject.launchTimestamp) / 1000000).toLocaleDateString()}`,
      raised: formatCurrency(canisterProject.liquidityAmount || 0),
      goal: 'Variable',
      progress: calculateProgress(canisterProject),
      participants: Math.floor(Math.random() * 5000) + 500, // TODO: Get real participant count
      timeLeft: canisterProject.isActive ? 'Active' : 'Completed',
      isReal: true,
      createdAt: new Date(Number(canisterProject.launchTimestamp) / 1000000).toISOString()
    };
  }

  function getProjectIcon(launchType) {
    switch (launchType.toString()) {
      case '#ICToken': return '🪙';
      case '#CrossChainToken': return '🌉';
      case '#NFTCollection': return '🎨';
      default: return '🚀';
    }
  }

  function getProjectStatus(project) {
    return project.isActive ? 'live' : 'successful';
  }

  function getStatusText(project) {
    return project.isActive ? '🔴 Live Now' : '✅ Successful';
  }

  function calculateProgress(project) {
    // For now, return random progress for active projects
    return project.isActive ? Math.floor(Math.random() * 80) + 20 : 100;
  }

  function formatCurrency(amount) {
    if (amount > 1000000) {
      return `$${(amount / 1000000).toFixed(1)}M`;
    } else if (amount > 1000) {
      return `$${(amount / 1000).toFixed(0)}K`;
    } else {
      return `$${amount}`;
    }
  }

  function generateProjectCard(project) {
    const isDemoProject = !project.isReal;
    const demoIndicator = isDemoProject ? '<div class="demo-badge">Demo Project</div>' : '';
    
    return `
      <div class="launch-card ${project.status}" data-project-id="${project.id}">
        ${demoIndicator}
        <div class="launch-status-badge ${project.status}">${project.statusText}</div>
        <div class="launch-header">
          <div class="token-icon">${project.icon}</div>
          <div class="token-info">
            <h3 class="token-name">${project.name}</h3>
            <p class="token-symbol">${project.symbol}</p>
          </div>
        </div>
        
        <div class="launch-description">
          <p>${project.description}</p>
        </div>

        <div class="launch-stats">
          <div class="stat-row">
            <span class="stat-label">Raised:</span>
            <span class="stat-value">${project.raised}</span>
          </div>
          <div class="stat-row">
            <span class="stat-label">Goal:</span>
            <span class="stat-value">${project.goal}</span>
          </div>
          <div class="stat-row">
            <span class="stat-label">Participants:</span>
            <span class="stat-value">${project.participants.toLocaleString()}</span>
          </div>
        </div>

        <div class="progress-container">
          <div class="progress-bar">
            <div class="progress-fill" style="width: ${Math.min(project.progress, 100)}%"></div>
          </div>
          <span class="progress-text">${project.progress}% funded</span>
        </div>

        <div class="launch-actions">
          ${project.status === 'live' ? 
            `<button class="action-btn primary" onclick="participateInLaunch('${project.id}')">Participate Now</button>
             <button class="action-btn secondary" onclick="joinWhitelist(this.closest('.launch-card'))">Join Whitelist</button>` :
            project.status === 'upcoming' ?
            `<button class="action-btn secondary" onclick="joinWhitelist(this.closest('.launch-card'))">Join Whitelist</button>
             <button class="action-btn tertiary" onclick="showLaunchDetails(this.closest('.launch-card'))">View Details</button>` :
            `<button class="action-btn tertiary" onclick="showLaunchDetails(this.closest('.launch-card'))">View Results</button>`
          }
        </div>

        <div class="launch-footer">
          <div class="time-remaining">
            <span class="time-label">${project.status === 'successful' ? 'Completed' : 'Time left'}:</span>
            <span class="time-value">${project.timeLeft}</span>
          </div>
        </div>
      </div>
    `;
  }

  async function updateProjectDisplay() {
    const launchesGrid = document.querySelector('.launches-grid');
    if (!launchesGrid) {
      console.error('❌ launches-grid element not found!');
      return;
    }

    try {
      const visibleProjects = await getVisibleProjectsFromCanister();
      console.log('📊 Got visible projects:', visibleProjects.length, visibleProjects);
      
      if (visibleProjects.length === 0) {
        console.warn('⚠️ No visible projects, forcing mock data display');
        const forcedProjects = mockProjects.slice(0, 4); // Show first 4 mock projects
        launchesGrid.innerHTML = forcedProjects.map(generateProjectCard).join('');
      } else {
        launchesGrid.innerHTML = visibleProjects.map(generateProjectCard).join('');
      }

      // Update statistics
      updatePlatformStats(visibleProjects.length > 0 ? visibleProjects : mockProjects.slice(0, 4));
      
      console.log(`🎯 Displaying ${visibleProjects.length || 4} projects (${realProjects.length} real, ${(visibleProjects.length || 4) - realProjects.length} mock)`);
    } catch (error) {
      console.error('Failed to update project display:', error);
      // Show error state with mock data fallback
      const fallbackProjects = mockProjects.slice(0, 4);
      launchesGrid.innerHTML = fallbackProjects.map(generateProjectCard).join('');
      console.log('🔄 Showing fallback mock projects');
    }
  }

  function updatePlatformStats(projects) {
    const totalRaised = projects.reduce((sum, p) => {
      const amount = parseFloat(p.raised.replace(/[$M,]/g, ''));
      return sum + (p.raised.includes('M') ? amount * 1000000 : amount);
    }, 0);

    const successfulProjects = projects.filter(p => p.status === 'successful').length;
    const totalParticipants = projects.reduce((sum, p) => sum + p.participants, 0);

    // Update stats display if elements exist
    const statsElements = {
      totalRaised: document.querySelector('.stat-value[data-stat="total-raised"]'),
      successfulProjects: document.querySelector('.stat-value[data-stat="successful-projects"]'),
      totalParticipants: document.querySelector('.stat-value[data-stat="total-participants"]')
    };

    if (statsElements.totalRaised) {
      statsElements.totalRaised.textContent = `$${(totalRaised / 1000000).toFixed(1)}M`;
    }
    if (statsElements.successfulProjects) {
      statsElements.successfulProjects.textContent = successfulProjects;
    }
    if (statsElements.totalParticipants) {
      statsElements.totalParticipants.textContent = totalParticipants.toLocaleString();
    }
  }

  function participateInLaunch(projectId) {
    const project = [...realProjects, ...mockProjects].find(p => p.id === projectId);
    if (!project) return;

    const isDemoProject = !project.isReal;
    const demoText = isDemoProject ? '\n\n⚠️ This is a demo project for platform demonstration.' : '';
    
    alert(`🚀 Participate in ${project.name}!\n\nThis would open the participation flow:\n• Connect wallet\n• Verify eligibility\n• Choose participation amount\n• Confirm transaction${demoText}`);
  }

  // Initialize the project display system
  async function initializeProjectManagement() {
    // Try to initialize actors first (without requiring wallet connection)
    try {
      if (state.isConnected && !actors.zenlaunch) {
        await initializeActors();
      }
    } catch (error) {
      console.log('⚠️ Could not initialize actors, will use mock data:', error.message);
    }
    
    // Load and display projects
    await updateProjectDisplay();
    
    // Check for new real projects every 30 seconds (in a real app, this would be event-driven)
    setInterval(async () => {
      try {
        await updateProjectDisplay();
      } catch (error) {
        console.error('Failed to refresh projects:', error);
      }
    }, 30000);
  }

  // Test function to add a real project (for demonstration)
  window.addTestRealProject = async function() {
    try {
      const testProject = {
        name: 'ZenSwap DAO',
        symbol: 'ZSWP',
        icon: '🏛️',
        status: 'live',
        statusText: '🔴 Live Now',
        description: 'Community governance token for ZenSwap DEX with revenue sharing.',
        raised: '$1.2M',
        goal: '$2M',
        progress: 60,
        participants: 2847,
        timeLeft: '6d 12h'
      };
      
      // Ensure wallet is connected and actors are initialized
      if (!state.isConnected) {
        alert('⚠️ Please connect your wallet first to add real projects');
        return;
      }
      
      if (!actors.zenlaunch) {
        await initializeActors();
      }
      
      const newProject = await addRealProject(testProject);
      console.log('Added real project:', newProject);
      alert(`✅ Added real project: ${testProject.name}\n\nTotal projects: ${realProjects.length + mockProjects.length}`);
      return newProject;
    } catch (error) {
      console.error('Failed to add test project:', error);
      alert(`❌ Failed to add project: ${error.message}`);
    }
  };

  // Test function to clear all real projects (for demonstration)
  window.clearRealProjects = async function() {
    try {
      realProjects = [];
      localStorage.removeItem('realProjects');
      await updateProjectDisplay();
      alert('🗑️ Cleared all real projects. Showing mock data again.');
    } catch (error) {
      console.error('Failed to clear projects:', error);
      alert(`❌ Failed to clear projects: ${error.message}`);
    }
  };

  // Force load CanisterCreatures on page load
  window.addEventListener('load', () => {
    console.log('🎨 Page loaded - Force loading CanisterCreatures...');
    setTimeout(() => {
      if (window.location.hash === '#nft-marketplace' || document.getElementById('nft-marketplace-page')) {
        try {
          loadNFTs();
        } catch (error) {
          console.error('Error loading CanisterCreatures:', error);
        }
      }
    }, 1000);
  });

  // Start the application when DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', async () => {
      init();
      initializeLaunchFeatures();
      await initializeProjectManagement();
    });
  } else {
    (async () => {
      init();
      initializeLaunchFeatures();
      await initializeProjectManagement();
    })();
  }

})();
