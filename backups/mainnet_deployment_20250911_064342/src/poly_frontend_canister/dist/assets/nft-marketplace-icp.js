// =========================================================================
// ICP NFT MARKETPLACE - Premium Gallery Experience
// Brand-aligned with Internet Computer Protocol visual identity
// Color Scheme: ICP Blue (#00A7D4), Dark Canvas (#111111), Card BG (#2A2A2A)
// =========================================================================

/**
 * Main NFT Marketplace function with ICP branding and 500-piece collection
 * Features: Gallery-quality dark theme, horizontal collection scroll, creator tools
 */
function ICPNFTMarketplace() {
  // Ensure NFTs are loaded
  if (!state.nfts || state.nfts.length === 0) {
    loadNFTs();
    state.nfts = state.nfts || [];
  }

  // Collection constants
  const TOTAL_COLLECTION_SIZE = 500;
  const limitedEditionInfo = {
    total: TOTAL_COLLECTION_SIZE,
    minted: state.nfts.length,
    remaining: TOTAL_COLLECTION_SIZE - state.nfts.length,
    price: '0.05 ckBTC'
  };

  // Filter and search state
  const ui = state.ui || (state.ui = {});
  const search = ui.nftSearch || '';
  const rarity = ui.nftRarity || 'All';
  const sort = ui.nftSort || 'newest';
  
  // Filter NFTs based on current criteria
  let allNFTs = (state.nfts || []).slice();
  let filteredNFTs = allNFTs.filter(nft => {
    if (rarity !== 'All' && nft.rarity !== rarity) return false;
    if (search) {
      const searchLower = search.toLowerCase();
      return nft.name.toLowerCase().includes(searchLower) || 
             String(nft.id) === search ||
             (nft.ordinal_id || '').toLowerCase().includes(searchLower);
    }
    return true;
  });

  // Sort NFTs
  filteredNFTs.sort((a, b) => {
    switch(sort) {
      case 'newest': return b.id - a.id;
      case 'price_asc': return parseFloat(a.price || 0) - parseFloat(b.price || 0);
      case 'price_desc': return parseFloat(b.price || 0) - parseFloat(a.price || 0);
      case 'rarity': 
        const rarityOrder = {Legendary: 0, Epic: 1, Rare: 2, Common: 3};
        return (rarityOrder[a.rarity] ?? 9) - (rarityOrder[b.rarity] ?? 9) || a.id - b.id;
      default: return a.id - b.id;
    }
  });

  return `
    <div class="icp-nft-marketplace">
      <!-- ===== HERO COLLECTION SECTION ===== -->
      <section class="hero-collection-section">
        <div class="collection-header">
          <div class="collection-info">
            <div class="collection-avatar">
              <span class="bitcoin-icon">₿</span>
            </div>
            <div class="collection-details">
              <!-- VISUAL CONFIRMATION MARKER -->
              <div class="verification-banner">
                <span class="verification-emoji">🎨</span>
                <span class="verification-text">ICP NFT Marketplace - Updated ${new Date().toLocaleTimeString()}</span>
                <span class="verification-emoji">🎨</span>
              </div>
              
              <h1 class="collection-title">Bitcoin Ordinal Collection</h1>
              <p class="collection-description">
                Exclusive ${TOTAL_COLLECTION_SIZE}-piece collection with Internet Computer utility features and cross-chain benefits
              </p>
              
              <div class="collection-stats">
                <div class="stat-item">
                  <i class="icon-trending"></i>
                  <span class="stat-label">Floor:</span>
                  <span class="stat-value floor-price">0.05 ckBTC</span>
                </div>
                <div class="stat-item">
                  <i class="icon-chart"></i>
                  <span class="stat-label">Volume:</span>
                  <span class="stat-value volume">2.4 ckBTC</span>
                </div>
                <div class="stat-item">
                  <i class="icon-users"></i>
                  <span class="stat-label">Owners:</span>
                  <span class="stat-value owners">156</span>
                </div>
                <div class="stat-item">
                  <i class="icon-percent"></i>
                  <span class="stat-label">Royalty:</span>
                  <span class="stat-value royalty">4%</span>
                </div>
              </div>
            </div>
          </div>
          
          <div class="collection-metrics">
            <div class="metrics-grid">
              <div class="metric-card">
                <div class="metric-value">${limitedEditionInfo.total}</div>
                <div class="metric-label">Total Supply</div>
              </div>
              <div class="metric-card">
                <div class="metric-value">${limitedEditionInfo.minted}</div>
                <div class="metric-label">Minted</div>
              </div>
              <div class="metric-card">
                <div class="metric-value">${limitedEditionInfo.remaining}</div>
                <div class="metric-label">Remaining</div>
              </div>
              <div class="metric-card">
                <div class="metric-value">${limitedEditionInfo.price}</div>
                <div class="metric-label">Fixed Price</div>
              </div>
            </div>
            
            <div class="utility-features">
              <div class="features-label">
                <i class="icon-zap"></i>
                <span>Utility Features</span>
              </div>
              <div class="features-tags">
                <span class="feature-tag dao">DAO Voting</span>
                <span class="feature-tag gaming">Gaming Boost</span>
                <span class="feature-tag staking">Staking Rewards</span>
              </div>
            </div>
          </div>
        </div>

        <!-- HORIZONTAL COLLECTION SCROLL -->
        <div class="horizontal-collection">
          <div class="collection-scroll-header">
            <h3 class="scroll-title">Featured Collection Items</h3>
            <div class="scroll-controls">
              <button class="scroll-btn scroll-left" onclick="scrollCollection('left')">‹</button>
              <button class="scroll-btn scroll-right" onclick="scrollCollection('right')">›</button>
            </div>
          </div>
          
          <div class="collection-scroll-container" id="collection-scroll">
            ${generateCollectionItems(allNFTs.slice(0, 24))}
          </div>
        </div>
      </section>

      <!-- ===== SEARCH AND FILTERS ===== -->
      <section class="search-filters-section">
        <div class="search-header">
          <h2 class="browse-title">Browse All NFTs</h2>
          <div class="results-count">${filteredNFTs.length} items found</div>
        </div>
        
        <div class="search-bar-container">
          <div class="search-input-wrapper">
            <i class="search-icon">🔍</i>
            <input 
              type="text" 
              class="search-input"
              placeholder="Search collections, NFTs, creators..."
              value="${search}"
              oninput="updateNFTSearch(this.value)"
            />
            ${search ? `<button class="clear-search" onclick="updateNFTSearch('')">✕</button>` : ''}
          </div>
        </div>

        <div class="filters-container">
          <div class="filter-group">
            <label class="filter-label">Rarity</label>
            <div class="filter-buttons">
              ${['All', 'Legendary', 'Epic', 'Rare', 'Common'].map(r => `
                <button class="filter-btn ${rarity === r ? 'active' : ''}" 
                        onclick="updateNFTRarity('${r}')">
                  ${r}
                  ${r !== 'All' ? `<span class="count">(${allNFTs.filter(nft => nft.rarity === r).length})</span>` : ''}
                </button>
              `).join('')}
            </div>
          </div>
          
          <div class="filter-group">
            <label class="filter-label">Sort By</label>
            <select class="filter-select" onchange="updateNFTSort(this.value)">
              <option value="newest" ${sort === 'newest' ? 'selected' : ''}>Recently Listed</option>
              <option value="price_asc" ${sort === 'price_asc' ? 'selected' : ''}>Price: Low to High</option>
              <option value="price_desc" ${sort === 'price_desc' ? 'selected' : ''}>Price: High to Low</option>
              <option value="rarity" ${sort === 'rarity' ? 'selected' : ''}>Rarity: Rare First</option>
            </select>
          </div>
        </div>
      </section>

      <!-- ===== MAIN NFT GRID ===== -->
      <section class="nft-grid-section">
        <div class="nft-grid" id="main-nft-grid">
          ${filteredNFTs.length > 0 ? 
            filteredNFTs.slice(0, 24).map(nft => generateNFTCard(nft)).join('') :
            '<div class="no-results">No NFTs match your current filters.</div>'
          }
        </div>
        
        ${filteredNFTs.length > 24 ? `
          <div class="load-more-container">
            <button class="load-more-btn" onclick="loadMoreNFTs()">
              Load More NFTs
            </button>
          </div>
        ` : ''}
      </section>

      <!-- ===== CREATOR TOOLS SECTION ===== -->
      <section class="creator-tools-section">
        <div class="tools-header">
          <h2 class="tools-title">Creator Tools</h2>
          <p class="tools-description">Mint and list your digital assets on the Internet Computer</p>
        </div>
        
        <div class="tools-grid">
          <!-- Single NFT Upload -->
          <div class="tool-card single-upload" onclick="openSingleUploadModal()">
            <div class="tool-icon single">🎨</div>
            <h3 class="tool-title">Single NFT</h3>
            <p class="tool-description">Mint individual artwork or collectibles</p>
            <div class="tool-features">
              <span class="feature">• Custom metadata</span>
              <span class="feature">• Instant minting</span>
              <span class="feature">• 4% royalties</span>
            </div>
            <div class="tool-cta">Create NFT</div>
          </div>
          
          <!-- Bulk Collection Upload -->
          <div class="tool-card bulk-upload" onclick="openBulkUploadModal()">
            <div class="tool-icon bulk">📦</div>
            <h3 class="tool-title">Bulk Collection</h3>
            <p class="tool-description">Deploy entire NFT collections at scale</p>
            <div class="tool-features">
              <span class="feature">• Batch upload (up to 10,000)</span>
              <span class="feature">• CSV metadata import</span>
              <span class="feature">• Automated traits & rarity</span>
            </div>
            <div class="tool-cta">Upload Collection</div>
          </div>
        </div>
      </section>
    </div>

    <!-- ICP MARKETPLACE STYLES -->
    <style>
      /* ===== ICP NFT MARKETPLACE STYLES ===== */
      .icp-nft-marketplace {
        background: #111111;
        color: #F0F0F0;
        min-height: 100vh;
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
      }

      /* HERO COLLECTION SECTION */
      .hero-collection-section {
        padding: 40px 20px;
        background: linear-gradient(135deg, #111111 0%, #1A1A1A 100%);
        border-bottom: 1px solid #2A2A2A;
      }

      .collection-header {
        max-width: 1200px;
        margin: 0 auto;
        display: flex;
        gap: 40px;
        align-items: flex-start;
        margin-bottom: 40px;
      }

      .collection-info {
        display: flex;
        gap: 20px;
        flex: 1;
      }

      .collection-avatar {
        width: 80px;
        height: 80px;
        background: linear-gradient(135deg, #00A7D4, #0088CC);
        border-radius: 16px;
        display: flex;
        align-items: center;
        justify-content: center;
        box-shadow: 0 8px 32px rgba(0, 167, 212, 0.3);
      }

      .bitcoin-icon {
        font-size: 32px;
        font-weight: bold;
        color: #FFFFFF;
      }

      .collection-details {
        flex: 1;
      }

      /* Verification Banner */
      .verification-banner {
        display: flex;
        align-items: center;
        gap: 12px;
        padding: 8px 16px;
        background: #FFD700;
        color: #111111;
        border-radius: 20px;
        font-weight: 600;
        font-size: 14px;
        margin-bottom: 16px;
        animation: pulse 2s infinite;
        width: fit-content;
      }

      @keyframes pulse {
        0%, 100% { opacity: 1; }
        50% { opacity: 0.8; }
      }

      .verification-emoji {
        font-size: 16px;
        animation: bounce 1s infinite;
      }

      @keyframes bounce {
        0%, 100% { transform: translateY(0); }
        50% { transform: translateY(-3px); }
      }

      .collection-title {
        font-size: 48px;
        font-weight: 800;
        background: linear-gradient(135deg, #FF8C00, #00A7D4, #00CED1);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
        background-clip: text;
        margin-bottom: 16px;
        line-height: 1.2;
      }

      .collection-description {
        font-size: 18px;
        color: #A0A0A0;
        margin-bottom: 24px;
        max-width: 600px;
        line-height: 1.5;
      }

      .collection-stats {
        display: flex;
        gap: 32px;
        flex-wrap: wrap;
      }

      .stat-item {
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 14px;
      }

      .stat-label {
        color: #A0A0A0;
      }

      .stat-value {
        font-weight: 600;
      }

      .floor-price { color: #4ADE80; }
      .volume { color: #00A7D4; }
      .owners { color: #8B5CF6; }
      .royalty { color: #FF8C00; }

      /* Collection Metrics */
      .collection-metrics {
        min-width: 300px;
      }

      .metrics-grid {
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 16px;
        margin-bottom: 24px;
      }

      .metric-card {
        background: #2A2A2A;
        padding: 20px;
        border-radius: 12px;
        text-align: center;
        border: 1px solid #333333;
        transition: all 0.3s ease;
      }

      .metric-card:hover {
        border-color: #00A7D4;
        box-shadow: 0 4px 16px rgba(0, 167, 212, 0.2);
      }

      .metric-value {
        font-size: 24px;
        font-weight: 700;
        color: #00A7D4;
        margin-bottom: 4px;
      }

      .metric-label {
        font-size: 12px;
        color: #A0A0A0;
        text-transform: uppercase;
        letter-spacing: 0.5px;
      }

      .utility-features {
        background: #2A2A2A;
        padding: 20px;
        border-radius: 12px;
        border: 1px solid #333333;
      }

      .features-label {
        display: flex;
        align-items: center;
        gap: 8px;
        font-size: 14px;
        color: #A0A0A0;
        margin-bottom: 12px;
      }

      .features-tags {
        display: flex;
        gap: 8px;
        flex-wrap: wrap;
      }

      .feature-tag {
        padding: 6px 12px;
        border-radius: 16px;
        font-size: 12px;
        font-weight: 500;
      }

      .feature-tag.dao { background: rgba(139, 92, 246, 0.2); color: #8B5CF6; }
      .feature-tag.gaming { background: rgba(255, 215, 0, 0.2); color: #FFD700; }
      .feature-tag.staking { background: rgba(0, 206, 209, 0.2); color: #00CED1; }

      /* HORIZONTAL COLLECTION SCROLL */
      .horizontal-collection {
        max-width: 1200px;
        margin: 0 auto;
      }

      .collection-scroll-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 20px;
      }

      .scroll-title {
        font-size: 24px;
        font-weight: 600;
        color: #F0F0F0;
      }

      .scroll-controls {
        display: flex;
        gap: 8px;
      }

      .scroll-btn {
        width: 40px;
        height: 40px;
        background: #2A2A2A;
        border: 1px solid #00A7D4;
        border-radius: 50%;
        color: #00A7D4;
        font-size: 18px;
        cursor: pointer;
        transition: all 0.3s ease;
      }

      .scroll-btn:hover {
        background: #00A7D4;
        color: #FFFFFF;
      }

      .collection-scroll-container {
        display: flex;
        gap: 20px;
        overflow-x: auto;
        padding: 10px 0;
        scrollbar-width: thin;
        scrollbar-color: #00A7D4 #2A2A2A;
      }

      .collection-scroll-container::-webkit-scrollbar {
        height: 8px;
      }

      .collection-scroll-container::-webkit-scrollbar-track {
        background: #2A2A2A;
        border-radius: 4px;
      }

      .collection-scroll-container::-webkit-scrollbar-thumb {
        background: #00A7D4;
        border-radius: 4px;
      }

      /* SEARCH AND FILTERS */
      .search-filters-section {
        padding: 40px 20px;
        max-width: 1200px;
        margin: 0 auto;
      }

      .search-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 24px;
      }

      .browse-title {
        font-size: 32px;
        font-weight: 700;
        color: #F0F0F0;
      }

      .results-count {
        color: #A0A0A0;
        font-size: 16px;
      }

      .search-bar-container {
        margin-bottom: 24px;
      }

      .search-input-wrapper {
        position: relative;
        max-width: 600px;
      }

      .search-input {
        width: 100%;
        height: 48px;
        background: #2A2A2A;
        border: 1px solid #333333;
        border-radius: 12px;
        color: #F0F0F0;
        font-size: 16px;
        padding: 0 48px 0 48px;
        transition: all 0.3s ease;
      }

      .search-input:focus {
        outline: none;
        border-color: #00A7D4;
        box-shadow: 0 0 0 3px rgba(0, 167, 212, 0.1);
      }

      .search-icon {
        position: absolute;
        left: 16px;
        top: 50%;
        transform: translateY(-50%);
        color: #A0A0A0;
      }

      .clear-search {
        position: absolute;
        right: 16px;
        top: 50%;
        transform: translateY(-50%);
        background: none;
        border: none;
        color: #A0A0A0;
        cursor: pointer;
        font-size: 18px;
      }

      .filters-container {
        display: flex;
        gap: 32px;
        flex-wrap: wrap;
      }

      .filter-group {
        flex: 1;
        min-width: 200px;
      }

      .filter-label {
        display: block;
        font-size: 14px;
        font-weight: 500;
        color: #A0A0A0;
        margin-bottom: 8px;
      }

      .filter-buttons {
        display: flex;
        gap: 8px;
        flex-wrap: wrap;
      }

      .filter-btn {
        padding: 8px 16px;
        background: #2A2A2A;
        border: 1px solid #333333;
        border-radius: 8px;
        color: #F0F0F0;
        font-size: 14px;
        cursor: pointer;
        transition: all 0.3s ease;
      }

      .filter-btn:hover {
        border-color: #00A7D4;
      }

      .filter-btn.active {
        background: #00A7D4;
        border-color: #00A7D4;
        color: #FFFFFF;
      }

      .filter-btn .count {
        color: #A0A0A0;
        font-size: 12px;
      }

      .filter-btn.active .count {
        color: rgba(255, 255, 255, 0.8);
      }

      .filter-select {
        width: 100%;
        height: 40px;
        background: #2A2A2A;
        border: 1px solid #333333;
        border-radius: 8px;
        color: #F0F0F0;
        font-size: 14px;
        padding: 0 12px;
        cursor: pointer;
      }

      .filter-select:focus {
        outline: none;
        border-color: #00A7D4;
      }

      /* NFT GRID */
      .nft-grid-section {
        padding: 0 20px 40px;
        max-width: 1200px;
        margin: 0 auto;
      }

      .nft-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
        gap: 20px;
        margin-bottom: 40px;
      }

      .nft-card {
        background: #2A2A2A;
        border-radius: 12px;
        overflow: hidden;
        border: 1px solid #333333;
        transition: all 0.3s ease;
        cursor: pointer;
      }

      .nft-card:hover {
        border-color: #00A7D4;
        box-shadow: 0 8px 32px rgba(0, 167, 212, 0.2);
        transform: translateY(-4px);
      }

      .nft-image {
        width: 100%;
        height: 200px;
        background: linear-gradient(135deg, #333333, #444444);
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 64px;
        position: relative;
        overflow: hidden;
      }

      .nft-details {
        padding: 16px;
      }

      .nft-name {
        font-size: 16px;
        font-weight: 600;
        color: #F0F0F0;
        margin-bottom: 8px;
      }

      .nft-creator {
        font-size: 14px;
        color: #A0A0A0;
        margin-bottom: 12px;
      }

      .nft-meta {
        display: flex;
        justify-content: space-between;
        align-items: center;
      }

      .nft-rarity {
        padding: 4px 8px;
        border-radius: 4px;
        font-size: 12px;
        font-weight: 500;
      }

      .rarity-legendary { background: rgba(255, 215, 0, 0.2); color: #FFD700; }
      .rarity-epic { background: rgba(139, 92, 246, 0.2); color: #8B5CF6; }
      .rarity-rare { background: rgba(0, 167, 212, 0.2); color: #00A7D4; }
      .rarity-common { background: rgba(74, 222, 128, 0.2); color: #4ADE80; }

      .nft-price {
        font-weight: 600;
        color: #00A7D4;
      }

      .no-results {
        grid-column: 1 / -1;
        text-align: center;
        padding: 60px 20px;
        color: #A0A0A0;
        font-size: 18px;
      }

      .load-more-container {
        text-align: center;
      }

      .load-more-btn {
        padding: 12px 32px;
        background: linear-gradient(135deg, #00A7D4, #0088CC);
        border: none;
        border-radius: 8px;
        color: #FFFFFF;
        font-size: 16px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
      }

      .load-more-btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 32px rgba(0, 167, 212, 0.3);
      }

      /* CREATOR TOOLS */
      .creator-tools-section {
        padding: 40px 20px;
        background: #1A1A1A;
        border-top: 1px solid #2A2A2A;
      }

      .tools-header {
        max-width: 1200px;
        margin: 0 auto 40px;
        text-align: center;
      }

      .tools-title {
        font-size: 32px;
        font-weight: 700;
        color: #F0F0F0;
        margin-bottom: 12px;
      }

      .tools-description {
        font-size: 18px;
        color: #A0A0A0;
      }

      .tools-grid {
        max-width: 800px;
        margin: 0 auto;
        display: grid;
        grid-template-columns: 1fr 1fr;
        gap: 32px;
      }

      .tool-card {
        background: #2A2A2A;
        border: 1px solid #333333;
        border-radius: 16px;
        padding: 32px;
        text-align: center;
        cursor: pointer;
        transition: all 0.3s ease;
      }

      .tool-card:hover {
        border-color: #00A7D4;
        box-shadow: 0 8px 32px rgba(0, 167, 212, 0.2);
        transform: translateY(-4px);
      }

      .tool-icon {
        font-size: 48px;
        margin-bottom: 16px;
      }

      .tool-title {
        font-size: 20px;
        font-weight: 600;
        color: #F0F0F0;
        margin-bottom: 12px;
      }

      .tool-description {
        font-size: 16px;
        color: #A0A0A0;
        margin-bottom: 20px;
      }

      .tool-features {
        display: flex;
        flex-direction: column;
        gap: 8px;
        margin-bottom: 24px;
      }

      .feature {
        font-size: 14px;
        color: #A0A0A0;
        text-align: left;
      }

      .tool-cta {
        padding: 12px 24px;
        background: linear-gradient(135deg, #00A7D4, #0088CC);
        border-radius: 8px;
        color: #FFFFFF;
        font-weight: 600;
        display: inline-block;
      }

      /* RESPONSIVE DESIGN */
      @media (max-width: 768px) {
        .collection-header {
          flex-direction: column;
          gap: 24px;
        }
        
        .collection-stats {
          flex-direction: column;
          gap: 16px;
        }
        
        .metrics-grid {
          grid-template-columns: 1fr;
        }
        
        .tools-grid {
          grid-template-columns: 1fr;
        }
        
        .filters-container {
          flex-direction: column;
          gap: 20px;
        }
        
        .nft-grid {
          grid-template-columns: repeat(auto-fill, minmax(240px, 1fr));
          gap: 16px;
        }
      }
    </style>
  `;
}

/**
 * Generate collection items for horizontal scroll
 */
function generateCollectionItems(nfts) {
  if (!nfts || nfts.length === 0) {
    return `
      <div class="collection-item-placeholder">
        <div class="placeholder-image">🎨</div>
        <div class="placeholder-text">Loading collection...</div>
      </div>
    `.repeat(6);
  }

  return nfts.map(nft => `
    <div class="collection-item" onclick="viewNFTDetails(${nft.id})">
      <div class="collection-item-image">
        ${nft.emoji || '🖼️'}
      </div>
      <div class="collection-item-info">
        <div class="item-name">${nft.name || `NFT #${nft.id}`}</div>
        <div class="item-price">${nft.price || '0.05 ckBTC'}</div>
      </div>
    </div>
  `).join('');
}

/**
 * Generate individual NFT card
 */
function generateNFTCard(nft) {
  return `
    <div class="nft-card" onclick="viewNFTDetails(${nft.id})">
      <div class="nft-image">
        ${nft.emoji || '🖼️'}
      </div>
      <div class="nft-details">
        <div class="nft-name">${nft.name || `NFT #${nft.id}`}</div>
        <div class="nft-creator">by ${nft.artist || 'Anonymous'}</div>
        <div class="nft-meta">
          <span class="nft-rarity rarity-${(nft.rarity || 'common').toLowerCase()}">${nft.rarity || 'Common'}</span>
          <span class="nft-price">${nft.price || '0.05 ckBTC'}</span>
        </div>
      </div>
    </div>
  `;
}

/**
 * Search and filter functions
 */
function updateNFTSearch(value) {
  const ui = state.ui || (state.ui = {});
  ui.nftSearch = value;
  refreshMarketplace();
}

function updateNFTRarity(rarity) {
  const ui = state.ui || (state.ui = {});
  ui.nftRarity = rarity;
  refreshMarketplace();
}

function updateNFTSort(sort) {
  const ui = state.ui || (state.ui = {});
  ui.nftSort = sort;
  refreshMarketplace();
}

function refreshMarketplace() {
  const container = document.querySelector('.main-content');
  if (container) {
    container.innerHTML = ICPNFTMarketplace();
  }
}

/**
 * Collection scroll controls
 */
function scrollCollection(direction) {
  const container = document.getElementById('collection-scroll');
  if (container) {
    const scrollAmount = 300;
    container.scrollBy({
      left: direction === 'left' ? -scrollAmount : scrollAmount,
      behavior: 'smooth'
    });
  }
}

/**
 * Modal functions for creator tools
 */
function openSingleUploadModal() {
  console.log('Opening single NFT upload modal...');
  // Implementation for single upload modal
}

function openBulkUploadModal() {
  console.log('Opening bulk collection upload modal...');
  // Implementation for bulk upload modal
}

function viewNFTDetails(nftId) {
  console.log('Viewing NFT details for ID:', nftId);
  // Implementation for NFT detail view
}

function loadMoreNFTs() {
  console.log('Loading more NFTs...');
  // Implementation for loading more NFTs
}

// Make the function globally available
window.ICPNFTMarketplace = ICPNFTMarketplace;
window.updateNFTSearch = updateNFTSearch;
window.updateNFTRarity = updateNFTRarity;
window.updateNFTSort = updateNFTSort;
window.scrollCollection = scrollCollection;
window.openSingleUploadModal = openSingleUploadModal;
window.openBulkUploadModal = openBulkUploadModal;
window.viewNFTDetails = viewNFTDetails;
window.loadMoreNFTs = loadMoreNFTs;
