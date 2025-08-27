import { store } from '../state/store.js';
import { applyFilters } from '../services/query.js';

export function renderNFTGrid(container) {
  container.innerHTML = `<div id="mp-grid" class="grid gap-5 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-5"></div>`;
  const grid = container.querySelector('#mp-grid');

  function draw() {
    const { nfts, filters, pagination } = store.get();
    const filtered = applyFilters(nfts, filters);
    const slice = filtered.slice(0, pagination.page * pagination.perPage);
    grid.innerHTML = slice.map(cardHTML).join('');
  }

  store.on('change', draw);
  draw();
}

function cardHTML(n) {
  return `<article class="group relative rounded-xl overflow-hidden bg-white/5 border border-white/10 hover:border-purple-400/40 transition-all backdrop-blur">
    <div class="aspect-square overflow-hidden">
      <img src="${n.image}" alt="${n.name}" loading="lazy" decoding="async" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-500" />
    </div>
    <div class="p-3 space-y-1">
      <h3 class="text-sm font-semibold line-clamp-1">${n.name}</h3>
      <div class="flex items-center justify-between text-[11px] text-white/60">
        <span class="px-1.5 py-0.5 rounded bg-white/10">${n.rarity}</span>
        <span class="capitalize flex items-center gap-1">${chainBadge(n.chain)}</span>
      </div>
    </div>
    <button class="absolute inset-0 focus:outline-none" data-nft-id="${n.id}" aria-label="View ${n.name}"></button>
  </article>`;
}

function chainBadge(chain) {
  const map = { icp: 'ICP', bitcoin: 'BTC', solana: 'SOL' };
  return map[chain] || chain;
}
