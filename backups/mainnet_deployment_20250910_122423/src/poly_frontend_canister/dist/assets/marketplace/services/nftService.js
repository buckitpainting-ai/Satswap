// NFT service: abstracts fetching / generating NFTs (placeholder uses existing global loadNFTs if present)
import { store } from '../state/store.js';

// Adapter to existing global function until backend integration
async function ensureInitial(desired = 60) {
  if (window.loadNFTs) {
    await window.loadNFTs(desired);
    // Pull from global state if available
    if (window.state && Array.isArray(window.state.nfts)) {
      store.update('nfts', window.state.nfts.slice());
      if (window.state.nfts.length >= 500) store.update('pagination.hasMore', false);
    }
  } else {
    // Fallback stub (empty)
    store.update('nfts', []);
  }
}

export async function loadMore() {
  const s = store.get();
  if (s.pagination.loading || !s.pagination.hasMore) return;
  store.update('pagination.loading', true);
  const nextTarget = s.nfts.length + s.pagination.perPage;
  await ensureInitial(nextTarget);
  const updated = store.get();
  const hasMore = updated.nfts.length < 500; // supply cap
  store.set({ pagination: { ...updated.pagination, loading: false, hasMore } });
}

export async function initNFTs() {
  await ensureInitial(store.get().pagination.perPage);
}
