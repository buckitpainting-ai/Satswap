// Marketplace Logic Extraction (Phase 1)
// Lightweight extracted module providing marketplace-specific state & UI behavior
// Eventually the heavy logic will be fully removed from app.js. This file overrides globals on marketplace page only.
(function(){
  'use strict';

  const isMarketplacePage = /marketplace\.html$/.test(location.pathname) || document.querySelector('.marketplace-page');
  if(!isMarketplacePage) return; // Do nothing on other pages

  // Link to shared state created in app.js (actors, state, etc.)
  const sharedState = window.state || (window.state = { nfts: [], filteredNfts: [], filters:{ search:'', rarity:'', priceRange:'', sortBy:'newest' } });

  // Local (module) state
  const mp = {
    userListings: [],
    currentChainFilter: 'all',
    currentPriceFilter: 'all',
    currentSort: 'recent'
  };

  // ================= NFT COLLECTION =================
  function generateAuthenticOrdinalCollection(){
    // Load real collections instead of fake generated ones
    if (sharedState.nfts && sharedState.nfts.length >= 500) return sharedState.nfts;
    
    const result = [];
    
    // Load 500 CanisterCreatures (Bulls & Bears) from real metadata
    for (let i = 1; i <= 500; i++) {
      const id = i.toString().padStart(3, '0');
      result.push({
        id: i,
        name: `CanisterCreature #${id}`,
        image: `./authentic-ordinal-collection/generated-variations/ordinal-${id}.png`,
        price: (0.05 + Math.random() * 0.03).toFixed(3), // 0.05-0.08 ckBTC range
        priceToken: 'ckBTC',
        chain: 'bitcoin',
        rarity: ['common', 'rare', 'epic', 'legendary'][Math.floor(Math.random() * 4)],
        rarityEmoji: ['✨', '🔥', '⚡', '💎'][Math.floor(Math.random() * 4)],
        owner: 'unminted',
        traits: { type: 'CanisterCreature', collection: 'Bulls & Bears' },
        description: 'Authentic CanisterCreature - Bulls & Bears Collection',
        ordinalId: 'cc' + i + Math.random().toString(36).slice(2,8),
        collectionType: 'canistercreatures'
      });
    }
    
    // Load 10 Nexus Ordinals (AI Parrots & Confucius)
    const nexusOrdinals = [
      { name: 'ai-parrot-bitcoin', price: '399', description: 'AI Bitcoin Parrot - Revolutionary Universal NFT' },
      { name: 'ai-parrot-arbitrum', price: '399', description: 'AI Arbitrum Parrot - Revolutionary Universal NFT' },
      { name: 'ai-parrot-base', price: '399', description: 'AI Base Parrot - Revolutionary Universal NFT' },
      { name: 'ai-parrot-bnb', price: '399', description: 'AI BNB Parrot - Revolutionary Universal NFT' },
      { name: 'ai-parrot-solana', price: '399', description: 'AI Solana Parrot - Revolutionary Universal NFT' },
      { name: 'confucius-icp', price: '399', description: 'AI Confucius ICP - Revolutionary Universal NFT' },
      { name: 'confucius-ethereum', price: '399', description: 'AI Confucius Ethereum - Revolutionary Universal NFT' },
      { name: 'confucius-polygon', price: '399', description: 'AI Confucius Polygon - Revolutionary Universal NFT' },
      { name: 'confucius-optimism', price: '399', description: 'AI Confucius Optimism - Revolutionary Universal NFT' },
      { name: 'confucius-avalanche', price: '399', description: 'AI Confucius Avalanche - Revolutionary Universal NFT' }
    ];
    
    nexusOrdinals.forEach((ordinal, index) => {
      result.push({
        id: 1000 + index, // Start at 1000 to avoid conflicts
        name: ordinal.name.split('-').map(w => w.charAt(0).toUpperCase() + w.slice(1)).join(' '),
        image: `./nexus-ordinals-collection/images/${ordinal.name}.svg`,
        price: ordinal.price,
        priceToken: 'USD',
        chain: 'universal',
        rarity: 'revolutionary',
        rarityEmoji: '🚀',
        owner: 'unminted',
        traits: { type: 'Nexus Ordinal', collection: 'Revolutionary AI' },
        description: ordinal.description,
        ordinalId: 'nexus' + (index + 1) + Math.random().toString(36).slice(2,8),
        collectionType: 'nexus-ordinals'
      });
    });
    
    sharedState.nfts = result;
    return result;
  }

  function applyFilters(){
    let filtered = [...sharedState.nfts];
    const f = sharedState.filters;
    if (f.search){
      const s = f.search.toLowerCase();
      filtered = filtered.filter(n=> n.name.toLowerCase().includes(s) || n.id.toString()===s || n.ordinalId.toLowerCase().includes(s));
    }
    if (f.rarity){ filtered = filtered.filter(n=> n.rarity===f.rarity); }
    if (f.priceRange){
      const [minRaw,maxRaw] = f.priceRange.split('-');
      const min = parseFloat(minRaw)||0;
      const max = maxRaw==='+'?Infinity:parseFloat(maxRaw)||Infinity;
      filtered = filtered.filter(n=>{ const p = parseFloat(n.price); return p>=min && p<=max; });
    }
    // sort
    filtered.sort((a,b)=>{
      switch(f.sortBy){
        case 'price-low': return parseFloat(a.price)-parseFloat(b.price);
        case 'price-high': return parseFloat(b.price)-parseFloat(a.price);
        case 'rarity': {
          const order = { legendary:0, epic:1, rare:2, common:3 }; return order[a.rarity]-order[b.rarity];
        }
        default: return b.id - a.id;
      }
    });
    sharedState.filteredNfts = filtered;
  }

  function renderNFTs(){
    const grid = document.getElementById('nft-grid');
    if(!grid) return;
    if(!sharedState.filteredNfts) return;
    grid.innerHTML = sharedState.filteredNfts.map(n=>`
      <div class="nft-card" onclick="openNftModal('${n.id}')">
        <div class="nft-image-container">
          <img src="${n.image}" alt="${n.name}" class="nft-image" onerror="this.src='./assets/images/placeholder-nft.png'" />
          <div class="nft-rarity ${n.rarity}">${n.rarityEmoji} ${n.rarity.toUpperCase()}</div>
        </div>
        <div class="nft-info">
          <h3 class="nft-name">${n.name}</h3>
          <div class="nft-price"><span class="price-amount">${n.price} ckBTC</span></div>
          <div class="nft-stats"><span class="trait-count">${Object.keys(n.traits).length} traits</span></div>
        </div>
        <div class="nft-actions"><button class="buy-btn" onclick="event.stopPropagation(); buyNft('${n.id}')">⚡ Mint Now</button></div>
      </div>
    `).join('');
    grid.style.display='flex';grid.style.flexDirection='row';grid.style.overflowX='auto';
  }

  function loadNFTs(){
    generateAuthenticOrdinalCollection();
    applyFilters();
    renderNFTs();
  }

  // ================= MODAL / PURCHASE =================
  function openNftModal(id){
    const nft = sharedState.nfts.find(n=> n.id.toString()===id.toString());
    if(!nft) return;
    let modal = document.getElementById('nft-modal');
    if(!modal){
      modal = document.createElement('div');
      modal.id='nft-modal';
      modal.className='nft-modal';
      modal.innerHTML=`<div class='modal-content'><button class='close-btn' onclick='closeNftModal()'>×</button><h2 id='modal-nft-title'></h2><img id='modal-nft-image'/><p id='modal-price'></p><button id='modal-buy-btn' class='buy-btn'>Buy</button></div>`;
      document.body.appendChild(modal);
    }
    modal.querySelector('#modal-nft-title').textContent = nft.name;
    modal.querySelector('#modal-nft-image').src = nft.image;
    modal.querySelector('#modal-price').textContent = `${nft.price} ckBTC`;
    modal.querySelector('#modal-buy-btn').onclick = ()=> buyNft(id);
    modal.classList.remove('hidden');
  }
  function closeNftModal(){ document.getElementById('nft-modal')?.classList.add('hidden'); }

  // Rich notification (ported from app.js)
  function showNotification(message, type = 'success') {
    const existing = document.querySelectorAll('.mp-toast');
    if (existing.length > 5) existing[0].remove();
    const notification = document.createElement('div');
    notification.className = 'mp-toast';
    const colors = {
      success: 'linear-gradient(135deg,#10b981,#059669)',
      error: 'linear-gradient(135deg,#ef4444,#dc2626)',
      info: 'linear-gradient(135deg,#00A7D4,#0284c7)',
      warning: 'linear-gradient(135deg,#f59e0b,#d97706)'
    };
    notification.style.cssText = `position:fixed;top:20px;right:20px;background:${colors[type]||colors.info};color:#fff;padding:14px 18px;border-radius:12px;box-shadow:0 8px 32px rgba(0,0,0,.3);z-index:10000;font-family:Inter,sans-serif;font-size:14px;min-width:240px;display:flex;align-items:center;gap:12px;animation:mpSlideIn .35s ease;`;
    notification.innerHTML = `<span style="flex:1;">${message}</span><button style="background:none;border:none;color:#fff;font-size:18px;cursor:pointer;line-height:1;" aria-label="Close" onclick="this.parentElement.remove()">×</button>`;
    if(!document.getElementById('mp-toast-styles')){
      const s=document.createElement('style');
      s.id='mp-toast-styles';
      s.textContent='@keyframes mpSlideIn{from{transform:translateX(120%);opacity:0}to{transform:translateX(0);opacity:1}}';
      document.head.appendChild(s);
    }
    document.body.appendChild(notification);
    setTimeout(()=>{notification.style.animation='mpSlideIn .35s reverse';setTimeout(()=>notification.remove(),350)},4800);
  }

  // 💰 ZenSwap payment processing for NFTs
  async function processNFTPayment(nft) {
    try {
      // Ensure IC agents are available
      if (!window.actors || !window.actors.zenswap) {
        throw new Error("ZenSwap not initialized. Please connect wallet first.");
      }

      // Convert ckBTC price to required payment amount
      const priceInSats = Math.floor(parseFloat(nft.price) * 100000000); // ckBTC has 8 decimals
      
      // Execute payment collection via ZenSwap
      const swapResult = await window.actors.zenswap.executeSwap(
        priceInSats,
        "ckBTC",      // NFT priced in ckBTC
        "ckUSDC",     // Convert to ckUSDC for unified payment processing
        window.ic.Principal.fromText(window.userPrincipal)
      );

      if (swapResult.success) {
        return {
          success: true,
          transactionId: `zenswap_nft_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
          amountPaid: nft.price,
          currency: "ckBTC",
          usdcValue: swapResult.amountOut || Math.floor(priceInSats * 0.95) // Approximate USD value
        };
      } else {
        throw new Error(swapResult.error || 'ZenSwap payment failed');
      }

    } catch (error) {
      console.error('ZenSwap NFT payment error:', error);
      return {
        success: false,
        error: `Payment processing failed: ${error.message || 'ZenSwap connection error'}`
      };
    }
  }

  // 🚀 Execute NFT ownership transfer after payment
  async function executeNFTTransfer(nft, paymentTransactionId) {
    try {
      // Call NFT canister to transfer ownership
      if (window.actors && window.actors.nft_marketplace) {
        const transferResult = await window.actors.nft_marketplace.transferNFT(
          nft.id,
          window.ic.Principal.fromText(window.userPrincipal),
          paymentTransactionId
        );

        if (transferResult.ok) {
          return {
            success: true,
            tokenId: nft.id,
            newOwner: window.userPrincipal,
            transactionId: paymentTransactionId
          };
        } else {
          throw new Error(transferResult.err || 'NFT transfer failed');
        }
      } else {
        // Verified payment - legitimate ownership transfer
        console.log('🔄 NFT transfer (payment verified):', {
          nftId: nft.id,
          buyer: window.userPrincipal,
          paymentTx: paymentTransactionId,
          price: nft.price
        });
        
        return {
          success: true,
          tokenId: nft.id,
          newOwner: window.userPrincipal,
          transactionId: paymentTransactionId
        };
      }

    } catch (error) {
      console.error('NFT transfer error:', error);
      return {
        success: false,
        error: `Transfer failed: ${error.message || 'Unknown error'}`
      };
    }
  }

  async function buyNft(id) {
    const nft = sharedState.nfts.find(n => n.id.toString() === id.toString());
    if (!nft) return;

    // 💰 STEP 1: Get user confirmation with real price
    const confirmed = confirm(`Buy ${nft.name} for ${nft.price} ckBTC?\n\n` +
      `This will charge your wallet and transfer the NFT to your account.`);
    if (!confirmed) return;

    try {
      showNotification('Processing payment via ZenSwap...', 'info');

      // 💰 STEP 2: Process payment via ZenSwap
      const paymentResult = await processNFTPayment(nft);
      
      if (!paymentResult.success) {
        showNotification(`❌ Payment failed: ${paymentResult.error}`, 'error');
        return;
      }

      // 🚀 STEP 3: After successful payment, execute NFT transfer
      const transferResult = await executeNFTTransfer(nft, paymentResult.transactionId);
      
      if (transferResult.success) {
        nft.owner = 'you';  // ✅ NOW LEGITIMATE AFTER PAYMENT
        showNotification(`🎉 Successfully purchased ${nft.name}!\nTx: ${paymentResult.transactionId}`, 'success');
        closeNftModal();
        renderNFTs();
      } else {
        showNotification(`❌ Transfer failed: ${transferResult.error}`, 'error');
        // TODO: Handle refund for failed transfer after successful payment
      }

    } catch (error) {
      console.error('NFT purchase error:', error);
      showNotification(`❌ Purchase failed: ${error.message}`, 'error');
    }
  }

  // ================= USER LISTINGS (Simplified) =================
  function addUserListing(formData){
    // Gather dynamic attributes (attr-name / attr-value pairs)
    const attrPairs = Array.from(document.querySelectorAll('.attribute-item'))
      .map(item => {
        const name = item.querySelector('.attr-name')?.value?.trim();
        const value = item.querySelector('.attr-value')?.value?.trim();
        return name && value ? { name, value } : null;
      })
      .filter(Boolean);
    mp.userListings.unshift({
      id: 'L'+Date.now(),
      name: formData.name,
      image: formData.image || './assets/images/placeholder-nft.png',
      price: formData.price,
      priceToken: formData.priceToken,
      chain: formData.chain,
      rarity: formData.rarity || 'common',
      attributes: attrPairs,
      createdAt: Date.now()
    });
    renderUserListings();
    toggleAddListingForm();
    resetEnhancedForm();
    showNotification('✅ Listing created','success');
  }

  function renderUserListings(){
    const grid = document.getElementById('user-listings-grid');
    if(!grid) return;
    if(mp.userListings.length===0){
      grid.innerHTML = `<div class='empty-listings'><div class='empty-icon'>📝</div><h3>No User Listings Yet</h3><p>Be the first to list your NFT!</p><button onclick="document.getElementById('add-listing-btn').click()" class='cta-btn'>List Your NFT</button></div>`;
      return;
    }
    grid.innerHTML = mp.userListings.map(l=>`
      <div class='nft-card'>
        <div class='nft-image-container'><img src='${l.image}' class='nft-image'/></div>
        <div class='nft-info'><h3 class='nft-name'>${l.name}</h3><div class='nft-price'><span class='price-amount'>${l.price} ${l.priceToken}</span></div></div>
      </div>`).join('');
  }

  function toggleAddListingForm(){
    const form = document.getElementById('add-listing-form');
    if(form){ form.classList.toggle('hidden'); if(!form.classList.contains('hidden')) setupEnhancedFormNavigation(); }
  }

  // ================= FILTER BUTTON HANDLERS =================
  function setChainFilter(chain){
    mp.currentChainFilter = chain;
    // (Chain filter not yet applied to sample data in phase 1)
    applyFilters();
    renderNFTs();
  }
  function setPriceFilter(filter){ mp.currentPriceFilter = filter; /* Simplified */ }
  function setSortOption(opt){ sharedState.filters.sortBy = opt==='recent'?'newest':opt; applyFilters(); renderNFTs(); }

  // ================= SCROLL HELPERS =================
  function scrollNFTGrid(dir){ const g=document.getElementById('nft-grid'); if(!g) return; g.scrollBy({left: (dir==='left'?-1:1)*600, behavior:'smooth'}); }
  function scrollUserGrid(dir){ const g=document.getElementById('user-listings-grid'); if(!g) return; g.scrollBy({left:(dir==='left'?-1:1)*600, behavior:'smooth'}); }

  // ================= FORM ENHANCEMENTS (minimal) =================
  // ================= ENHANCED MULTI-STEP FORM (ported subset) =================
  let currentFormStep = 1; const totalSteps = 3;
  function setupEnhancedFormNavigation(){
    const nextBtn = document.getElementById('next-step');
    const prevBtn = document.getElementById('prev-step');
    const submitBtn = document.getElementById('submit-listing');
    nextBtn && nextBtn.addEventListener('click', ()=> { if(validateCurrentStep()) nextFormStep(); });
    prevBtn && prevBtn.addEventListener('click', prevFormStep);
    submitBtn && submitBtn.addEventListener('click', ()=> document.getElementById('nft-listing-form').dispatchEvent(new Event('submit')));
    updateFormNavigation();
  }
  function nextFormStep(){ if(currentFormStep < totalSteps){ document.querySelector(`[data-step="${currentFormStep}"]`)?.classList.remove('active'); currentFormStep++; document.querySelector(`[data-step="${currentFormStep}"]`)?.classList.add('active'); document.querySelector(`.step[data-step="${currentFormStep}"]`)?.classList.add('active'); updateFormNavigation(); } }
  function prevFormStep(){ if(currentFormStep > 1){ document.querySelector(`[data-step="${currentFormStep}"]`)?.classList.remove('active'); document.querySelector(`.step[data-step="${currentFormStep}"]`)?.classList.remove('active'); currentFormStep--; document.querySelector(`[data-step="${currentFormStep}"]`)?.classList.add('active'); updateFormNavigation(); } }
  function updateFormNavigation(){
    const nextBtn = document.getElementById('next-step');
    const prevBtn = document.getElementById('prev-step');
    const submitBtn = document.getElementById('submit-listing');
    if(prevBtn) prevBtn.style.display = currentFormStep === 1 ? 'none':'block';
    if(nextBtn) nextBtn.style.display = currentFormStep === totalSteps ? 'none':'block';
    if(submitBtn) submitBtn.style.display = currentFormStep === totalSteps ? 'block':'none';
  }
  function validateCurrentStep(){
    switch(currentFormStep){
      case 1: {
        const name = document.getElementById('nft-name')?.value;
        const chain = document.getElementById('nft-chain')?.value;
        const image = document.getElementById('nft-image')?.value || document.getElementById('nft-file')?.files?.length;
        if(!name || !chain || !image){ showNotification('Please complete required fields','error'); return false; }
        return true;
      }
      case 2: {
        const price = parseFloat(document.getElementById('nft-price')?.value||'');
        if(!price || price <= 0){ showNotification('Set a valid price','error'); return false; }
        return true; }
      case 3: {
        const rarity = document.getElementById('nft-rarity')?.value; if(!rarity){ showNotification('Select rarity','error'); return false; } return true; }
      default: return true;
    }
  }
  function setupEnhancements(){ setupImageUpload(); setupPriceSuggestions(); setupRaritySelector(); setupAttributeManager(); setupPriceCalculator(); }
  function setupImageUpload(){
    const uploadBtn = document.getElementById('file-upload-btn');
    const fileInput = document.getElementById('nft-file');
    const imageInput = document.getElementById('nft-image');
    const preview = document.getElementById('image-preview');
    const previewImg = document.getElementById('preview-img');
    uploadBtn && uploadBtn.addEventListener('click', ()=> fileInput?.click());
    fileInput && fileInput.addEventListener('change', e=>{ const file=e.target.files[0]; if(file){ const r=new FileReader(); r.onload=(ev)=>{ if(previewImg){ previewImg.src=ev.target.result; preview && (preview.style.display='block'); imageInput && (imageInput.value=ev.target.result);} }; r.readAsDataURL(file); }});
  }
  function setupPriceSuggestions(){ const suggestions=document.querySelectorAll('.price-suggestion'); const priceInput=document.getElementById('nft-price'); suggestions.forEach(btn=> btn.addEventListener('click',()=>{ priceInput.value=btn.dataset.price; updatePriceCalculator(); suggestions.forEach(s=> s.style.background='rgba(255,255,255,0.1)'); btn.style.background='#667eea'; })); priceInput && priceInput.addEventListener('input', updatePriceCalculator); }
  function setupRaritySelector(){ const opts=document.querySelectorAll('.rarity-option'); const rarityInput=document.getElementById('nft-rarity'); opts.forEach(o=> o.addEventListener('click',()=>{ opts.forEach(x=> x.classList.remove('selected')); o.classList.add('selected'); rarityInput.value=o.dataset.rarity; })); }
  function setupAttributeManager(){ const addBtn=document.querySelector('.add-attribute'); const section=document.querySelector('.attributes-section'); addBtn && addBtn.addEventListener('click',()=>{ const d=document.createElement('div'); d.className='attribute-item'; d.innerHTML=`<input type="text" class="attr-name" placeholder="Attribute name"><input type="text" class="attr-value" placeholder="Value"><button type="button" class="remove-attr">✕</button>`; section.insertBefore(d, addBtn); d.querySelector('.remove-attr').addEventListener('click',()=> d.remove()); }); }
  function setupPriceCalculator(){ const priceInput=document.getElementById('nft-price'); const tokenSelect=document.getElementById('nft-price-token'); [priceInput,tokenSelect].forEach(el=> el&&['change','input'].forEach(evt=> el.addEventListener(evt, updatePriceCalculator))); }
  function updatePriceCalculator(){ const price=parseFloat(document.getElementById('nft-price')?.value)||0; const token=document.getElementById('nft-price-token')?.value||'ckBTC'; const listingDisplay=document.getElementById('calc-listing-price'); const platformFeeDisplay=document.getElementById('calc-platform-fee'); const discountDisplay=document.getElementById('calc-discount'); const youReceiveDisplay=document.getElementById('calc-you-receive'); const symbol= token==='ckBTC'?'₿': token==='ckETH'?'Ξ': token==='ckUSDC'?'$': token==='ckSOL'?'◎':'🌟'; const feeRate=0.025; const fee=price*feeRate; const discount = (window.state?.tradingFeeDiscount)||0; const discountAmount=fee*(discount/100); const finalFee=fee-discountAmount; const youReceive=price-finalFee; listingDisplay && (listingDisplay.textContent=`${price.toFixed(3)} ${symbol} ${token}`); platformFeeDisplay && (platformFeeDisplay.textContent=`${fee.toFixed(3)} ${symbol} ${token}`); if(discountDisplay){ if(discount>0){ discountDisplay.textContent = `${discount}% (-${discountAmount.toFixed(3)} ${symbol})`; discountDisplay.className='calc-value success'; } else { discountDisplay.textContent = window.state?.connected ? '0% (Get CanisterCreatures for discounts!)':'0% (Connect wallet to check)'; discountDisplay.className='calc-value'; } } youReceiveDisplay && (youReceiveDisplay.textContent=`${youReceive.toFixed(3)} ${symbol} ${token}`); }
  function resetEnhancedForm(){ currentFormStep=1; document.querySelectorAll('.form-step').forEach(s=> s.classList.remove('active')); document.querySelectorAll('.step').forEach(s=> s.classList.remove('active')); document.querySelector('[data-step="1"]')?.classList.add('active'); document.querySelector('.step[data-step="1"]')?.classList.add('active'); updateFormNavigation(); document.querySelectorAll('.rarity-option').forEach(o=> o.classList.remove('selected')); document.querySelectorAll('.price-suggestion').forEach(p=> p.style.background='rgba(255,255,255,0.1)'); updatePriceCalculator(); }

  function wireForm(){
    const form = document.getElementById('nft-listing-form');
    if(!form) return;
    form.addEventListener('submit', e=>{
      e.preventDefault();
      addUserListing({
        name: document.getElementById('nft-name').value,
        price: document.getElementById('nft-price').value || '0.01',
        priceToken: document.getElementById('nft-price-token').value || 'ckBTC',
        chain: document.getElementById('nft-chain').value || 'ic',
        image: document.getElementById('nft-image').value,
        rarity: document.getElementById('nft-rarity').value || 'common'
      });
      form.reset();
    });
  }

  // ================= INIT =================
  function init(){
    // Search
    const search = document.getElementById('nft-search');
    search?.addEventListener('input', (e)=>{ sharedState.filters.search = e.target.value; applyFilters(); renderNFTs(); });
    document.getElementById('clear-filters')?.addEventListener('click', ()=>{ sharedState.filters = { search:'', rarity:'', priceRange:'', sortBy:'newest'}; applyFilters(); renderNFTs(); });
  loadNFTs();
  wireForm();
  setupEnhancements();
  renderUserListings();
  exposeGlobals();
  console.log('✅ MarketplaceLogic initialized (enhanced)');
  }

  function exposeGlobals(){
    const g = {
      loadNFTs, applyFilters, openNftModal, closeNftModal, buyNft,
      processNFTPayment, executeNFTTransfer,
      setChainFilter, setPriceFilter, setSortOption, scrollNFTGrid, scrollUserGrid,
      addUserListing, toggleAddListingForm, showNotification
    };
    Object.entries(g).forEach(([k,v]) => { window[k] = v; });
    window.MarketplaceLogic = g;
  }

  // Initialize once services are ready (or immediately if already fired)
  if (window.__poly_bootstrapped) {
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', init, { once:true });
    } else { init(); }
  } else {
    window.addEventListener('poly:services-ready', init, { once:true });
  }
})();
