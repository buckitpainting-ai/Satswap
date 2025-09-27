import { store } from '../state/store.js';

export function renderFilters(container) {
  container.innerHTML = `
    <form id="mp-filters" class="flex flex-wrap gap-3 items-center bg-white/5 border border-white/10 rounded-xl p-3 backdrop-blur">
      <input name="search" placeholder="Search" class="px-3 py-2 rounded-lg bg-white/5 focus:outline-none text-sm" />
      <select name="chain" class="px-3 py-2 rounded-lg bg-white/5 text-sm">
        <option value="all">All Chains</option>
        <option value="icp">ICP</option>
        <option value="bitcoin">Bitcoin</option>
        <option value="solana">Solana</option>
      </select>
      <select name="rarity" class="px-3 py-2 rounded-lg bg-white/5 text-sm">
        <option value="all">All Rarities</option>
        <option value="Legendary">Legendary</option>
        <option value="Epic">Epic</option>
        <option value="Rare">Rare</option>
        <option value="Common">Common</option>
      </select>
      <select name="sort" class="px-3 py-2 rounded-lg bg-white/5 text-sm">
        <option value="newest">Newest</option>
        <option value="oldest">Oldest</option>
        <option value="price_asc">Price ↑</option>
        <option value="price_desc">Price ↓</option>
        <option value="rarity">Rarity</option>
      </select>
    </form>`;

  const form = container.querySelector('#mp-filters');
  form.addEventListener('input', () => {
    const formData = new FormData(form);
    const f = store.get().filters;
    store.set({ filters: {
      ...f,
      search: formData.get('search')?.toString().trim() || '',
      chain: formData.get('chain'),
      rarity: formData.get('rarity'),
      sort: formData.get('sort')
    }, pagination: { ...store.get().pagination, page: 1 } });
  });
}
