// Marketplace page specific bootstrap & UI wiring
(function(){
  if (!document.body) return;
  const isMarketplace = /marketplace\.html$/.test(window.location.pathname) || document.getElementById('marketplace-page');
  if (!isMarketplace) return;

  function renderListings(list){
    const container = document.getElementById('marketplace-listings');
    if (!container) return;
    container.innerHTML = list.map(l => `
      <div class="listing-card">
        <img src="${l.image}" alt="${l.name}" class="listing-img" />
        <div class="listing-info">
          <h4>${l.name}</h4>
          <span class="price">${l.price}</span>
        </div>
      </div>`).join('');
  }

  async function initMarketplace(){
    if (!window.MarketplaceService) {
      console.warn('MarketplaceService unavailable');
      return;
    }
    try {
      const listings = await window.MarketplaceService.getListings();
      renderListings(listings);
    } catch (e) {
      console.error('Failed to load listings', e);
    }
  }

  window.addEventListener('poly:services-ready', initMarketplace, { once: true });
})();
