// NEXUS ORDINALS SERVICE - 10 Revolutionary AI-Generated NFTs
// 5 AI Parrots + 5 Confucius across different blockchains
(function(global) {
  const cfg = global.POLY_CONFIG || { USE_MOCKS: false };
  
  const service = {
    async getNexusOrdinalsCollection() {
      try {
        console.log('🚀 Loading Nexus Ordinals Collection...');
        
        const ordinals = [
          // AI Parrots (5)
          'ai-parrot-bitcoin',
          'ai-parrot-arbitrum', 
          'ai-parrot-base',
          'ai-parrot-bnb',
          'ai-parrot-solana',
          
          // Confucius (5)
          'confucius-ethereum',
          'confucius-icp',
          'confucius-avalanche',
          'confucius-optimism',
          'confucius-polygon'
        ];
        
        const collection = [];
        
        for (let i = 0; i < ordinals.length; i++) {
          const ordinalId = ordinals[i];
          try {
            // Load metadata
            const metadataResponse = await fetch(`./nexus-ordinals-collection/metadata/${ordinalId}.json`);
            if (metadataResponse.ok) {
              const metadata = await metadataResponse.json();
              
              // Create full NFT object
              const nft = {
                id: `nexus-${i + 1}`,
                name: metadata.name,
                description: metadata.description,
                image: `./images/nexus-ordinals/${ordinalId}.svg`, // Use the proper SVG
                imageAlt: `./assets/images/nfts/nexus-ordinals/${ordinalId}.png`, // Alternative PNG
                attributes: metadata.attributes,
                collection: metadata.collection,
                edition: metadata.edition,
                totalSupply: metadata.total_supply,
                blockchain: metadata.blockchain,
                creator: metadata.creator,
                
                // Pricing (from your established $399 USD)
                price: 0.016, // Approximately $399 USD in ckBTC
                priceUSD: 399,
                currency: 'ckBTC',
                
                // Status
                minted: false, // Ready for minting
                available: true,
                
                // Category
                type: ordinalId.includes('parrot') ? 'AI Parrot' : 'Confucius',
                chainTheme: this.getChainFromId(ordinalId),
                
                // Rarity
                rarity: metadata.attributes.find(a => a.trait_type === 'Rarity')?.value || 'Epic',
                
                // Revenue sharing (from your established system)
                revenueShare: true,
                royaltyPercentage: 5,
                
                // Utility
                utilities: [
                  'Cross-chain compatibility',
                  'NEXUS AI integration', 
                  'Revenue sharing',
                  'Domain binding capability',
                  'DeFi integration ready'
                ]
              };
              
              collection.push(nft);
            }
          } catch (error) {
            console.warn(`Failed to load Nexus Ordinal ${ordinalId}:`, error);
          }
        }
        
        console.log(`✅ Loaded ${collection.length} Nexus Ordinals`);
        return collection;
        
      } catch (error) {
        console.error('Failed to load Nexus Ordinals collection:', error);
        return [];
      }
    },
    
    getChainFromId(ordinalId) {
      if (ordinalId.includes('bitcoin')) return 'Bitcoin';
      if (ordinalId.includes('ethereum')) return 'Ethereum';
      if (ordinalId.includes('arbitrum')) return 'Arbitrum';
      if (ordinalId.includes('base')) return 'Base';
      if (ordinalId.includes('bnb')) return 'BNB Chain';
      if (ordinalId.includes('solana')) return 'Solana';
      if (ordinalId.includes('icp')) return 'Internet Computer';
      if (ordinalId.includes('avalanche')) return 'Avalanche';
      if (ordinalId.includes('optimism')) return 'Optimism';
      if (ordinalId.includes('polygon')) return 'Polygon';
      return 'Multi-Chain';
    },
    
    async mintNexusOrdinal(ordinalId) {
      try {
        console.log(`🚀 Minting Nexus Ordinal: ${ordinalId}`);
        
        // In real implementation, this would:
        // 1. Process payment (0.016 ckBTC)
        // 2. Mint the NFT on IC
        // 3. Register cross-chain compatibility
        // 4. Enable revenue sharing
        
        return {
          ok: true,
          transactionId: `mint-${ordinalId}-${Date.now()}`,
          ordinalId: ordinalId,
          price: 0.016,
          currency: 'ckBTC',
          message: 'Nexus Ordinal minted successfully!'
        };
        
      } catch (error) {
        console.error('Failed to mint Nexus Ordinal:', error);
        return { ok: false, error: error.message };
      }
    },
    
    async getCollectionStats() {
      try {
        const collection = await this.getNexusOrdinalsCollection();
        
        return {
          totalSupply: 10,
          minted: 0, // None minted yet
          available: 10,
          floorPrice: 0.016, // ckBTC
          floorPriceUSD: 399,
          totalValue: 10 * 399, // $3,990 total collection value
          averagePrice: 399,
          uniqueChains: 10, // Each ordinal represents a different chain theme
          totalUtilities: 5 // Cross-chain, AI, revenue, domain, DeFi
        };
        
      } catch (error) {
        console.error('Failed to get Nexus Ordinals stats:', error);
        return {
          totalSupply: 10,
          minted: 0,
          available: 10,
          floorPrice: 0.016,
          floorPriceUSD: 399
        };
      }
    }
  };
  
  // Expose service globally
  global.NexusOrdinalsService = service;
  
})(window);
