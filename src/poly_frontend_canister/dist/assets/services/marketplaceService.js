// Marketplace service abstraction (real NFT marketplace integration)
(function(global){
  const cfg = global.POLY_CONFIG || { USE_MOCKS: true };
  
  const service = {
    async getListings(){
      if (cfg.USE_MOCKS) {
        const res = await fetch('./assets/mocks/listings.json');
        return res.json();
      }
      
      try {
        return await getRealListings();
      } catch (error) {
        console.error('Failed to get real listings:', error);
        return [];
      }
    },
    
    async listAsset(payload){
      if (cfg.USE_MOCKS) {
        return { ok: true, listingId: 'mock-new', ...payload };
      }
      
      try {
        return await createRealListing(payload);
      } catch (error) {
        console.error('Failed to create listing:', error);
        return { ok: false, error: error.message };
      }
    },
    
    async buyNFT(listingId, paymentToken = 'ckBTC') {
      if (cfg.USE_MOCKS) {
        return { ok: true, transactionId: 'mock-tx-' + Date.now() };
      }
      
      try {
        return await buyRealNFT(listingId, paymentToken);
      } catch (error) {
        console.error('Failed to buy NFT:', error);
        return { ok: false, error: error.message };
      }
    },
    
    async getCanisterCreatures() {
      // Get the 500-piece Bulls & Bears Bitcoin Ordinals collection
      if (cfg.USE_MOCKS) {
        const res = await fetch('./assets/mocks/listings.json');
        const allListings = await res.json();
        return allListings.filter(item => item.collection === 'CanisterCreatures');
      }
      
      try {
        return await getRealCanisterCreatures();
      } catch (error) {
        console.error('Failed to get CanisterCreatures:', error);
        return [];
      }
    }
  };
  
  // Get real NFT listings from marketplace canister
  async function getRealListings() {
    if (!cfg.CANISTER_IDS.NFT_MARKETPLACE) {
      throw new Error('NFT_MARKETPLACE canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const marketplaceActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getListings: IDL.Func([], [IDL.Vec(IDL.Record({
          id: IDL.Nat,
          owner: IDL.Principal,
          nftId: IDL.Nat,
          price: IDL.Nat,
          paymentToken: IDL.Text,
          isActive: IDL.Bool,
          listedAt: IDL.Int,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.NFT_MARKETPLACE }
    );
    
    const listings = await marketplaceActor.getListings();
    
    // Transform canister data to frontend format
    return listings.map(listing => ({
      id: listing.id.toString(),
      name: `NFT #${listing.nftId}`,
      price: Number(listing.price) / 100000000, // Convert from 8 decimals
      currency: listing.paymentToken,
      image: `https://api.placeholder.com/300x400/1a1a2e/ffffff?text=NFT+${listing.nftId}`,
      owner: listing.owner.toString(),
      listedAt: new Date(Number(listing.listedAt) / 1000000), // Convert nanoseconds
      isActive: listing.isActive
    }));
  }
  
  // Create real NFT listing
  async function createRealListing(payload) {
    if (!cfg.CANISTER_IDS.NFT_MARKETPLACE) {
      throw new Error('NFT_MARKETPLACE canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const marketplaceActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        listNFT: IDL.Func([
          IDL.Nat,     // nftId
          IDL.Nat,     // price (in smallest units)
          IDL.Text     // paymentToken
        ], [IDL.Variant({
          ok: IDL.Nat,
          err: IDL.Text
        })], []),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.NFT_MARKETPLACE }
    );
    
    const priceInSmallestUnits = Math.floor(payload.price * 100000000); // Convert to 8 decimals
    const result = await marketplaceActor.listNFT(
      payload.nftId,
      priceInSmallestUnits,
      payload.paymentToken || 'ckBTC'
    );
    
    if ('ok' in result) {
      return { ok: true, listingId: result.ok.toString() };
    } else {
      return { ok: false, error: result.err };
    }
  }
  
  // Buy real NFT
  async function buyRealNFT(listingId, paymentToken) {
    if (!cfg.CANISTER_IDS.NFT_MARKETPLACE) {
      throw new Error('NFT_MARKETPLACE canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const marketplaceActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        buyNFT: IDL.Func([IDL.Nat], [IDL.Variant({
          ok: IDL.Text,
          err: IDL.Text
        })], []),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.NFT_MARKETPLACE }
    );
    
    const result = await marketplaceActor.buyNFT(Number(listingId));
    
    if ('ok' in result) {
      return { ok: true, transactionId: result.ok };
    } else {
      return { ok: false, error: result.err };
    }
  }
  
  // Get CanisterCreatures collection
  async function getRealCanisterCreatures() {
    if (!cfg.CANISTER_IDS.POLYART) {
      throw new Error('POLYART canister ID not configured');
    }
    
    const agent = global.ic?.plug?.agent || await createAgent();
    const polyartActor = global.ic.Actor.createActor(
      ({ IDL }) => IDL.Service({
        getAllCanisterCreatures: IDL.Func([], [IDL.Vec(IDL.Record({
          id: IDL.Nat,
          owner: IDL.Principal,
          creature_type: IDL.Variant({ Bull: IDL.Null, Bear: IDL.Null }),
          rarity: IDL.Variant({ 
            Common: IDL.Null, 
            Rare: IDL.Null, 
            Epic: IDL.Null, 
            Legendary: IDL.Null 
          }),
          ordinal_id: IDL.Text,
          trading_fee_discount: IDL.Nat,
        }))], ['query']),
      }),
      { agent, canisterId: cfg.CANISTER_IDS.POLYART }
    );
    
    const creatures = await polyartActor.getAllCanisterCreatures();
    
    // Transform to frontend format
    return creatures.map(creature => ({
      id: creature.id.toString(),
      name: `${Object.keys(creature.creature_type)[0]} #${creature.id}`,
      type: Object.keys(creature.creature_type)[0].toLowerCase(),
      rarity: Object.keys(creature.rarity)[0].toLowerCase(),
      ordinalId: creature.ordinal_id,
      discount: creature.trading_fee_discount,
      image: `https://api.placeholder.com/300x400/1a1a2e/ffffff?text=${Object.keys(creature.creature_type)[0]}+${creature.id}`,
      collection: 'CanisterCreatures'
    }));
  }
  
  // Create agent helper
  async function createAgent() {
    if (global.ic?.Agent) {
      return await global.ic.Agent.create({
        host: 'https://ic0.app',
      });
    }
    throw new Error('IC Agent not available');
  }
  
  global.MarketplaceService = service;
})(window);
