import { store } from '../state/store.js';
import { initNFTs, loadMore } from '../services/nftService.js';
import { renderNFTGrid } from './NFTGrid.js';
import { renderFilters } from './FiltersBar.js';

export function mountMarketplaceV2(root) {
  root.className = 'px-4 py-8 max-w-7xl mx-auto';
  root.innerHTML = `
    <section class="space-y-8" id="market-v2">
      <header class="flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
        <div>
          <h1 class="text-3xl font-bold font-orbitron bg-gradient-to-r from-purple-400 to-cyan-300 bg-clip-text text-transparent">Marketplace V2</h1>
          <p class="text-white/60 text-sm mt-1">Curated multi-chain digital assets • fast • modular • beautiful</p>
        </div>
        <div id="filters-bar"></div>
      </header>
      <div id="nft-grid-wrapper"></div>
      <div class="flex justify-center pt-4">
        <button id="load-more-v2" class="btn-primary px-6 disabled:opacity-40">Load More</button>
      </div>
    </section>`;

  renderFilters(root.querySelector('#filters-bar'));
  renderNFTGrid(root.querySelector('#nft-grid-wrapper'));

  root.querySelector('#load-more-v2').addEventListener('click', () => loadMore());

  // reactive re-render minimal
  store.on('change', () => {
    const btn = root.querySelector('#load-more-v2');
    const { pagination } = store.get();
    btn.disabled = pagination.loading || !pagination.hasMore;
    btn.textContent = pagination.hasMore ? (pagination.loading ? 'Loading...' : 'Load More') : 'All Loaded';
  });

  initNFTs();
}
