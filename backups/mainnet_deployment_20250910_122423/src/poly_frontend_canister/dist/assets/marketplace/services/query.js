export function applyFilters(nfts, filters) {
  let res = nfts;
  if (filters.search) {
    const q = filters.search.toLowerCase();
    res = res.filter(n => n.name.toLowerCase().includes(q) || n.ordinal_id?.toLowerCase().includes(q));
  }
  if (filters.chain !== 'all') res = res.filter(n => n.chain === filters.chain);
  if (filters.rarity !== 'all') res = res.filter(n => n.rarity === filters.rarity);
  switch (filters.sort) {
    case 'oldest': res = [...res].sort((a,b)=>a.id-b.id); break;
    case 'price_asc': res = [...res].sort((a,b)=>parseFloat(a.price)-parseFloat(b.price)); break;
    case 'price_desc': res = [...res].sort((a,b)=>parseFloat(b.price)-parseFloat(a.price)); break;
    case 'rarity': res = [...res].sort((a,b)=> rarityRank(a.rarity) - rarityRank(b.rarity)); break;
    default: res = [...res].sort((a,b)=>b.id-a.id);
  }
  return res;
}

function rarityRank(r) { return { Legendary:0, Epic:1, Rare:2, Common:3 }[r] ?? 99; }
