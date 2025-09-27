// Simple pub/sub store for marketplace v2
const subscribers = new Map();

export const store = {
  state: {
    nfts: [],
    filters: { search: '', chain: 'all', rarity: 'all', sort: 'newest' },
    pagination: { page: 1, perPage: 24, hasMore: true, loading: false },
    ui: { modal: null, modalData: null }
  },
  get() { return this.state; },
  set(partial) { Object.assign(this.state, partial); this.emit('change', this.state); },
  update(path, value) {
    const segments = path.split('.');
    let ref = this.state;
    while (segments.length > 1) ref = ref[segments.shift()];
    ref[segments[0]] = value;
    this.emit('change', this.state);
  },
  on(event, fn) { if (!subscribers.has(event)) subscribers.set(event, new Set()); subscribers.get(event).add(fn); return () => subscribers.get(event).delete(fn); },
  emit(event, data) { (subscribers.get(event) || []).forEach(fn => fn(data)); }
};
