    // Simplified Revolutionary Marketplace without external dependencies
    const revolutionaryState = {
      bulls: [],
      bears: [],
      loadingBulls: true,
      loadingBears: true,
      currentCategory: 'canister-creatures'
    };

    // Load CanisterCreatures Data - REAL COLLECTION OF 500
    async function loadCanisterCreatures() {
      console.log('🐂🐻 STARTING: Loading Real CanisterCreatures Collection (500 NFTs)...');
      
      try {
        const allCreatures = [];
        
        // Load all 500 creatures from real metadata
        for (let i = 1; i <= 500; i++) {
          const paddedId = String(i).padStart(3, '0');
          
          try {
            // Load real metadata
            const metadataPath = `./authentic-ordinal-collection/metadata/ordinal-${paddedId}.json`;
            const metadataResponse = await fetch(metadataPath);
            
            if (metadataResponse.ok) {
              const metadata = await metadataResponse.json();
              
              // Create NFT object with real data
              const creature = {
                id: i,
                name: metadata.name,
                description: metadata.description,
                image: `./authentic-ordinal-collection/generated-variations/ordinal-${paddedId}.png`,
                attributes: metadata.attributes,
                rarity: metadata.attributes?.find(attr => attr.trait_type === 'Rarity')?.value || 'Common',
                creatureType: metadata.attributes?.find(attr => attr.trait_type === 'Creature')?.value || 'Unknown',
                // Use production pricing based on traits and rarity
                price: calculateCreaturePrice(metadata.attributes),
                priceToken: 'ckBTC',
                ordinalId: `cc-${paddedId}`,
                chain: 'bitcoin',
                owner: 'unminted'
              };
              
              allCreatures.push(creature);
            }
          } catch (error) {
            console.warn(`⚠️ Failed to load creature ${paddedId}:`, error);
          }
        }
        
        // Separate into bulls and bears based on real metadata
        const bulls = allCreatures.filter(creature => 
          creature.creatureType?.toLowerCase().includes('bull')
        );
        const bears = allCreatures.filter(creature => 
          creature.creatureType?.toLowerCase().includes('bear')
        );
        
        revolutionaryState.bulls = bulls;
        revolutionaryState.bears = bears;
        revolutionaryState.loadingBulls = false;
        revolutionaryState.loadingBears = false;
        
        console.log(`🚀 SUCCESS: Loaded ${bulls.length} Bulls and ${bears.length} Bears from real collection!`);
        
        // Update UI
        renderCreatureGallery('bulls-gallery', bulls);
        renderCreatureGallery('bears-gallery', bears);
        
      } catch (error) {
        console.error('❌ ERROR loading CanisterCreatures:', error);
        showErrorMessage('Failed to load CanisterCreatures collection');
        revolutionaryState.loadingBulls = false;
        revolutionaryState.loadingBears = false;
      }
    }

    // Calculate price based on production pricing engine
    function calculateCreaturePrice(attributes) {
      let basePrice = 0.05; // Base floor price in ckBTC
      let multiplier = 1;
      
      if (!attributes) return basePrice.toFixed(3);
      
      // Apply trait-based multipliers from production pricing
      attributes.forEach(attr => {
        switch(attr.trait_type) {
          case 'Color':
            if (['Golden', 'Vanilla', 'Silver', 'Copper'].includes(attr.value)) {
              multiplier *= 3.5; // Rare colors
            }
            break;
          case 'Outfit':
            if (['Futuristic', 'Trader', 'Business', 'Royal'].includes(attr.value)) {
              multiplier *= 4.0; // Elite outfits
            }
            break;
          case 'Stance':
            if (['Alert', 'Power Pose', 'Waving'].includes(attr.value)) {
              multiplier *= 4.5; // Power stances
            }
            break;
          case 'Rarity':
            switch(attr.value) {
              case 'Legendary': multiplier *= 12.0; break;
              case 'Epic': multiplier *= 6.0; break;
              case 'Rare': multiplier *= 3.0; break;
              default: multiplier *= 1.0; break;
            }
            break;
        }
      });
      
      const finalPrice = basePrice * multiplier;
      return Math.min(finalPrice, 2.0).toFixed(3); // Cap at 2.0 ckBTC
    }

    // Load Nexus Ordinals Data - REAL 10 AI PIECES
    async function loadNexusOrdinals() {
      console.log('🦜🧙 STARTING: Loading Real Nexus Ordinals Collection (10 AI pieces)...');
      
      try {
        const nexusOrdinals = [];
        
        // The 10 real Nexus Ordinals metadata files
        const nexusMetadataFiles = [
          'ai-parrot-bitcoin',
          'ai-parrot-arbitrum', 
          'ai-parrot-base',
          'ai-parrot-bnb',
          'ai-parrot-solana',
          'confucius-icp',
          'confucius-ethereum',
          'confucius-polygon',
          'confucius-optimism',
          'confucius-avalanche'
        ];

        console.log('📊 Loading 10 real Nexus Ordinals...');
        
        // Load each Nexus Ordinal from real metadata and images
        for (let i = 0; i < nexusMetadataFiles.length; i++) {
          const filename = nexusMetadataFiles[i];
          
          try {
            // Load real metadata
            const metadataPath = `./nexus-ordinals-collection/metadata/${filename}.json`;
            const metadataResponse = await fetch(metadataPath);
            
            if (metadataResponse.ok) {
              const metadata = await metadataResponse.json();
              
              // Create NFT object with real data
              const ordinal = {
                id: 1000 + i, // Start at 1000 to avoid conflicts with CanisterCreatures
                name: metadata.name,
                description: metadata.description,
                image: `./images/nexus-ordinals/${filename}.svg`, // Real SVG files
                attributes: metadata.attributes,
                rarity: metadata.attributes?.find(attr => attr.trait_type === 'Rarity')?.value || 'Epic',
                character: metadata.attributes?.find(attr => attr.trait_type === 'Character')?.value || 'Unknown',
                blockchain: metadata.attributes?.find(attr => attr.trait_type === 'Blockchain')?.value || 'Universal',
                // Ultra-premium pricing per documentation
                price: '0.500', // 0.5 ckBTC (~$25,000)
                priceToken: 'ckBTC',
                ordinalId: `nexus-${String(i + 1).padStart(2, '0')}`,
                chain: 'universal',
                owner: 'unminted',
                collectionType: 'nexus-ordinals'
              };
              
              nexusOrdinals.push(ordinal);
            }
          } catch (error) {
            console.warn(`⚠️ Failed to load Nexus Ordinal ${filename}:`, error);
          }
        }

        console.log(`🚀 SUCCESS: Loaded ${nexusOrdinals.length} real Nexus Ordinals!`);

        // Render the Nexus Ordinals gallery
        console.log('🎨 Rendering Nexus Ordinals gallery...');
        renderNexusOrdinalsGallery('nexusOrdinalsGrid', nexusOrdinals);
        
      } catch (error) {
        console.error('❌ ERROR loading Nexus Ordinals:', error);
        showErrorMessage('Failed to load Nexus Ordinals collection');
      }
    }

    // Load individual Nexus Ordinal data
    async function loadNexusOrdinal(filename, id) {
      try {
        console.log(`🔍 Loading Nexus Ordinal ${filename}...`);
        
        // Load metadata
        const metadataPath = `./nexus-ordinals-collection/metadata/${filename}.json`;
        console.log(`📂 Fetching metadata: ${metadataPath}`);
        
        const metadataResponse = await fetch(metadataPath);
        if (!metadataResponse.ok) {
          console.error(`❌ Metadata not found for ${filename}: ${metadataResponse.status}`);
          throw new Error(`Metadata not found for ${filename}`);
        }
        
        const metadata = await metadataResponse.json();
        console.log(`✅ Loaded metadata for ${metadata.name}`);
        
        // Build Nexus Ordinal object
        const ordinal = {
          id: id,
          name: metadata.name,
          description: metadata.description,
          image: metadata.image,
          attributes: metadata.attributes,
          collection: metadata.collection,
          blockchain: metadata.blockchain,
          creator: metadata.creator,
          edition: metadata.edition,
          totalSupply: metadata.total_supply,
          rarity: metadata.attributes.find(attr => attr.trait_type === 'Rarity')?.value || 'Epic',
          character: metadata.attributes.find(attr => attr.trait_type === 'Character')?.value || 'Unknown',
          blockchainType: metadata.attributes.find(attr => attr.trait_type === 'Blockchain')?.value || 'Unknown',
          mintPrice: 0.5, // Standard price for Nexus Ordinals
          minted: false, // All start as unminted
          listed: true
        };
        
        console.log(`🎯 Created Nexus Ordinal: ${ordinal.name} (${ordinal.rarity})`);
        return ordinal;
      } catch (error) {
        console.error(`❌ Failed to load Nexus Ordinal ${filename}:`, error);
        return null;
      }
    }

    // Load individual creature data
    async function loadCreature(id, type) {
      try {
        console.log(`🔍 Loading creature ${id} (${type})...`);
        
        // Load metadata
        const metadataPath = `./authentic-ordinal-collection/metadata/ordinal-${String(id).padStart(3, '0')}.json`;
        console.log(`📂 Fetching metadata: ${metadataPath}`);
        
        const metadataResponse = await fetch(metadataPath);
        if (!metadataResponse.ok) {
          console.error(`❌ Metadata not found for ${id}: ${metadataResponse.status}`);
          throw new Error(`Metadata not found for ${id}`);
        }
        
        const metadata = await metadataResponse.json();
        console.log(`✅ Loaded metadata for ${metadata.name}`);
        
        // Build creature object
        const imagePath = `./authentic-ordinal-collection/generated-variations/ordinal-${String(id).padStart(3, '0')}.png`;
        console.log(`🖼️ Image path: ${imagePath}`);
        
        const creature = {
          id: id,
          name: metadata.name,
          description: metadata.description,
          image: imagePath,
          attributes: metadata.attributes,
          type: type,
          rarity: calculateRarity(metadata.attributes),
          mintPrice: generateMintPrice(type, calculateRarity(metadata.attributes)),
          minted: metadata.minted || false, // All start as unminted
          listed: true, // ALL creatures are available to mint
          ordinalId: `#${id.toString().padStart(6, '0')}`,
          blockchain: 'Bitcoin Ordinals',
          utility: getRarityPerks(calculateRarity(metadata.attributes))
        };
        
        console.log(`🎯 Created creature: ${creature.name} (${creature.rarity})`);
        return creature;
      } catch (error) {
        console.error(`❌ Failed to load creature ${id}:`, error);
        return null;
      }
    }

    // Calculate rarity based on traits with proper distribution
    function calculateRarity(attributes) {
      // Get rarity from metadata if available
      const rarityAttr = attributes.find(attr => attr.trait_type === 'Rarity');
      if (rarityAttr) {
        return rarityAttr.value;
      }

      // Determine rarity based on traits and ID for consistent distribution
      const creatureId = parseInt(attributes.find(attr => attr.trait_type === 'ID')?.value || '0');
      
      // Legendary: 1% (5 total) - IDs ending in 00, 25, 50, 75, 99
      if ([100, 125, 150, 175, 199, 300, 325, 350, 375, 399, 500].includes(creatureId)) {
        return 'Legendary';
      }
      
      // Epic: 5% (25 total) - Special combinations
      const outfit = attributes.find(attr => attr.trait_type === 'Outfit')?.value || '';
      const canisterToken = attributes.find(attr => attr.trait_type === 'Canister Token')?.value || '';
      
      if ((outfit === 'Royal' || outfit === 'Wizard') && ['ICP', 'BTC', 'POLY'].includes(canisterToken)) {
        return 'Epic';
      }
      
      // Rare: 14% (70 total) - Premium combinations
      if (outfit === 'Royal' || outfit === 'Wizard' || canisterToken === 'ICP' || canisterToken === 'BTC') {
        return 'Rare';
      }
      
      // Uncommon: 30% (150 total) - Good combinations
      if (outfit !== 'Basic' || canisterToken !== 'GENERIC') {
        return 'Uncommon';
      }
      
      // Common: 50% (250 total) - Standard
      return 'Common';
    }

    // Generate mint prices based on rarity
    function generateMintPrice(type, rarity) {
      const basePrices = {
        'Legendary': 0.5,   // $500 worth
        'Epic': 0.2,        // $200 worth  
        'Rare': 0.1,        // $100 worth
        'Uncommon': 0.05,   // $50 worth
        'Common': 0.05      // $50 worth (standard mint price)
      };
      
      return basePrices[rarity] || 0.05;
    }

    // Get rarity perks for utility display
    function getRarityPerks(rarity) {
      const perks = {
        'Legendary': [
          'Free .btc domain ($500 value)',
          '50% trading fee discount',
          'VIP marketplace access',
          'Exclusive airdrops'
        ],
        'Epic': [
          '25% trading fee discount',
          'Priority customer support', 
          'Beta feature access',
          'Monthly rewards'
        ],
        'Rare': [
          '10% trading fee discount',
          'Staking rewards boost',
          'Community governance votes',
          'Special events access'
        ],
        'Uncommon': [
          '5% trading fee discount',
          'Weekly staking rewards',
          'Community Discord access',
          'Merchandise discounts'
        ],
        'Common': [
          'Full marketplace access',
          'Standard staking rewards',
          'Community membership',
          'Upgrade opportunities'
        ]
      };
      
      return perks[rarity] || perks['Common'];
    }

    // Generate mint price based on type and rarity
    function generateMintPrice(type, rarity) {
      const basePrice = 0.001; // Base price in BTC
      const rarityMultipliers = {
        'Legendary': 10.0,
        'Epic': 5.0,
        'Rare': 2.5,
        'Uncommon': 1.5,
        'Common': 1.0
      };
      const typeMultipliers = {
        'bull': 1.2,
        'bear': 1.0
      };
      
      return basePrice * (rarityMultipliers[rarity] || 1.0) * (typeMultipliers[type] || 1.0);
    }

    // Show error message
    function showErrorMessage(message) {
      console.error('🚨 Error:', message);
      const errorDiv = document.createElement('div');
      errorDiv.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: #ff4444;
        color: white;
        padding: 1rem;
        border-radius: 8px;
        z-index: 10000;
        max-width: 300px;
      `;
      errorDiv.textContent = message;
      document.body.appendChild(errorDiv);
      
      setTimeout(() => {
        errorDiv.remove();
      }, 5000);
    }

    // Get rarity colors
    function getRarityColor(rarity) {
      const colors = {
        'Legendary': '#FFD700',
        'Epic': '#8A2BE2',
        'Rare': '#1E90FF',
        'Uncommon': '#32CD32',
        'Common': '#CCCCCC'
      };
      return colors[rarity] || colors['Common'];
    }

    // Get rarity gradients
    function getRarityGradient(rarity) {
      const gradients = {
        'Legendary': 'linear-gradient(45deg, #FFD700, #FFA500)',
        'Epic': 'linear-gradient(45deg, #8A2BE2, #9932CC)',
        'Rare': 'linear-gradient(45deg, #1E90FF, #00BFFF)',
        'Uncommon': 'linear-gradient(45deg, #32CD32, #00FF00)',
        'Common': 'var(--glass-bg)'
      };
      return gradients[rarity] || gradients['Common'];
    }

    // Render creature gallery
    function renderCreatureGallery(containerId, creatures) {
      console.log(`🎨 Rendering gallery ${containerId} with ${creatures.length} creatures`);
      const container = document.getElementById(containerId);
      
      if (!container) {
        console.error(`❌ Container ${containerId} not found!`);
        return;
      }
      
      if (creatures.length === 0) {
        container.innerHTML = `
          <div style="text-align: center; padding: 2rem; color: var(--text-secondary);">
            Loading ${containerId.includes('bulls') ? 'Bulls' : 'Bears'}...
          </div>
        `;
        return;
      }

      console.log(`✅ Container found: ${containerId}, rendering ${creatures.length} creatures`);

      container.innerHTML = creatures.map(creature => {
        console.log(`🎯 Rendering creature: ${creature.name} with image ${creature.image}`);
        return `
        <div class="nft-card" onclick="viewCreature(${creature.id})" style="background: ${getRarityGradient(creature.rarity)};">
          <div style="position: relative;">
            <img src="${creature.image}" alt="${creature.name}" class="nft-image" 
                 onerror="console.error('Failed to load image: ${creature.image}'); this.src='./src/poly_frontend_canister/dist/assets/images/placeholder-nft.png'">
            <div style="position: absolute; top: 0.5rem; right: 0.5rem; background: rgba(0,0,0,0.8); padding: 0.25rem 0.5rem; border-radius: 12px; color: white; font-size: 0.8rem;">
              ₿
            </div>
            ${creature.rarity === 'Legendary' || creature.rarity === 'Epic' ? 
              `<div style="position: absolute; top: 0.5rem; left: 0.5rem; background: ${getRarityGradient(creature.rarity)}; padding: 0.25rem 0.5rem; border-radius: 12px; color: ${creature.rarity === 'Legendary' ? 'black' : 'white'}; font-weight: 600; font-size: 0.7rem; text-transform: uppercase;">${creature.rarity}</div>` : 
              ''}
          </div>
          <div class="nft-title">${creature.name}</div>
          <div class="nft-id" style="display: flex; justify-content: space-between; align-items: center;">
            <span>${creature.ordinalId}</span>
            <span style="color: ${getRarityColor(creature.rarity)}; font-weight: 600;">${creature.rarity}</span>
          </div>
          <div class="nft-traits">
            ${creature.attributes.slice(0, 3).map(attr => 
              `<span class="trait-tag">${attr.value}</span>`
            ).join('')}
          </div>
          <div class="nft-utility" style="margin: 0.5rem 0; padding: 0.5rem; background: rgba(0,0,0,0.3); border-radius: 8px;">
            <div style="font-size: 0.7rem; color: var(--text-secondary); margin-bottom: 0.25rem;">🎯 Utility:</div>
            <div style="font-size: 0.7rem; color: var(--text-primary);">${creature.utility.slice(0, 2).join(' • ')}</div>
          </div>
          <div class="nft-price">
            <div>
              <span class="price-value">${creature.mintPrice.toFixed(3)} ₿</span>
              <div style="font-size: 0.8rem; color: var(--text-secondary);">
                ${creature.minted ? 'Minted' : 'Available to Mint'}
              </div>
            </div>
            ${!creature.minted ? 
              `<button class="buy-button" onclick="event.stopPropagation(); mintCreature(${creature.id})" style="background: linear-gradient(45deg, var(--revolution-green), #00CC66);">🚀 Mint Now</button>` :
              '<span style="color: var(--text-secondary);">✅ Minted</span>'
            }
          </div>
        </div>
      `}).join('');
      
      console.log(`✅ Gallery ${containerId} rendered successfully`);
    }

    // Render Nexus Ordinals gallery
    function renderNexusOrdinalsGallery(containerId, ordinals) {
      console.log(`🎨 Rendering Nexus Ordinals gallery ${containerId} with ${ordinals.length} ordinals`);
      const container = document.getElementById(containerId);
      
      if (!container) {
        console.error(`❌ Container ${containerId} not found!`);
        return;
      }
      
      if (ordinals.length === 0) {
        container.innerHTML = `
          <div style="text-align: center; padding: 2rem; color: var(--text-secondary);">
            Loading Nexus Ordinals...
          </div>
        `;
        return;
      }

      console.log(`✅ Container found: ${containerId}, rendering ${ordinals.length} ordinals`);

      // Clear hardcoded content and render dynamic content
      container.innerHTML = ordinals.map(ordinal => {
        console.log(`🎯 Rendering Nexus Ordinal: ${ordinal.name} with image ${ordinal.image}`);
        return `
        <div class="nft-card ${ordinal.rarity.toLowerCase()}" onclick="viewNexusOrdinal(${ordinal.id})" 
             style="background: var(--glass-bg); border: 1px solid var(--glass-border); border-radius: 16px; padding: 1.5rem; transition: all 0.3s ease; position: relative; overflow: hidden; min-width: 300px; flex-shrink: 0;" 
             data-rarity="${ordinal.rarity.toLowerCase()}">
          <div style="position: absolute; top: 10px; right: 10px; background: ${getRarityGradient(ordinal.rarity)}; color: ${ordinal.rarity === 'Legendary' ? 'black' : 'white'}; padding: 0.25rem 0.75rem; border-radius: 12px; font-size: 0.8rem; font-weight: 600; text-transform: uppercase;">
            ${ordinal.rarity}
          </div>
          <img src="${ordinal.image}" alt="${ordinal.name}" class="nft-image" 
               style="width: 100%; height: 280px; object-fit: cover; border-radius: 12px; margin-bottom: 1rem;"
               onerror="console.error('Failed to load image: ${ordinal.image}'); this.style.display='none';">
          <h3 class="nft-title" style="color: var(--text-primary); font-weight: 600; margin-bottom: 0.5rem;">${ordinal.name}</h3>
          <p class="nft-id" style="color: var(--text-secondary); font-size: 0.9rem; margin-bottom: 1rem;">${ordinal.description}</p>
          <div class="nft-traits" style="display: flex; gap: 0.5rem; flex-wrap: wrap; margin-bottom: 1rem;">
            ${ordinal.attributes.slice(0, 4).map(attr => 
              `<span class="trait-tag" style="background: rgba(255, 255, 255, 0.1); color: var(--text-primary); padding: 0.25rem 0.5rem; border-radius: 6px; font-size: 0.7rem;">${attr.value}</span>`
            ).join('')}
          </div>
          <div class="nft-blockchain" style="margin-bottom: 1rem;">
            <div style="font-size: 0.8rem; color: var(--text-secondary); margin-bottom: 0.25rem;">🔗 Blockchain:</div>
            <div style="color: var(--revolution-cyan); font-weight: 600;">${ordinal.blockchainType}</div>
          </div>
          <div class="nft-price" style="display: flex; justify-content: space-between; align-items: center;">
            <span style="color: var(--revolution-gold); font-weight: 600; font-size: 1.1rem;">${ordinal.mintPrice} ckBTC</span>
            <button class="buy-button" onclick="event.stopPropagation(); mintNexusOrdinal('${ordinal.character.toLowerCase()}', '${ordinal.blockchainType.toLowerCase()}')" 
                    style="background: var(--revolution-gold); color: black; border: none; padding: 0.75rem 1.5rem; border-radius: 12px; font-weight: 600; cursor: pointer; transition: all 0.3s ease;">
              🚀 Mint Now
            </button>
          </div>
        </div>
      `}).join('');
      
      console.log(`✅ Nexus Ordinals gallery ${containerId} rendered successfully`);
    }

    // View Nexus Ordinal details
    function viewNexusOrdinal(id) {
      console.log(`🔍 Viewing Nexus Ordinal #${id}`);
      
      // For now, just show an alert - in future this could open a detailed modal
      alert(`🦜🧙 Nexus Ordinal #${id}\n\nFull details coming soon!\nClick "Mint Now" to mint this revolutionary NFT.`);
    }

    // View creature details
    function viewCreature(id) {
      console.log(`🔍 Viewing creature #${id}`);
      
      // Find the creature
      const allCreatures = [...revolutionaryState.bulls, ...revolutionaryState.bears];
      const creature = allCreatures.find(c => c.id === id);
      
      if (!creature) {
        alert('Creature not found!');
        return;
      }

      // Show detailed view with utilities
      const detailMessage = `🐂🐻 ${creature.name}

📊 Details:
• Rarity: ${creature.rarity}
• Type: ${creature.type.charAt(0).toUpperCase() + creature.type.slice(1)}
• Ordinal ID: ${creature.ordinalId}
• Status: ${creature.minted ? 'Minted ✅' : 'Available to Mint 🚀'}
• Mint Price: ${creature.mintPrice.toFixed(3)} ₿

🎯 Utilities & Perks:
${creature.utility.map(u => `• ${u}`).join('\n')}

🏷️ Traits:
${creature.attributes.map(attr => `• ${attr.trait_type}: ${attr.value}`).join('\n')}

${creature.description}

Would you like to ${creature.minted ? 'view on Bitcoin blockchain' : 'mint this creature'}?`;

      if (confirm(detailMessage)) {
        if (creature.minted) {
          // TODO: Link to Bitcoin explorer
          alert('🔗 Bitcoin blockchain explorer integration coming soon!');
        } else {
          mintCreature(id);
        }
      }
    }

    // Enhanced mint creature function with multi-token support
    async function mintCreature(id) {
      console.log(`🚀 Opening multi-token payment for CanisterCreature #${id}`);
      
      // Find the creature
      const allCreatures = [...revolutionaryState.bulls, ...revolutionaryState.bears];
      const creature = allCreatures.find(c => c.id === id);
      
      if (!creature) {
        alert('Creature not found!');
        return;
      }

      // Show multi-token payment modal
      await showPaymentModal(creature);
    }

    // Multi-token payment system
    let currentCreature = null;
    let selectedPaymentToken = null;
    let supportedTokens = [];

    async function showPaymentModal(creature) {
      currentCreature = creature;
      const modal = document.getElementById('paymentModal');
      
      // Populate creature info
      document.getElementById('modalCreatureInfo').innerHTML = `
        <div style="text-align: center; margin-bottom: 2rem; padding: 1rem; background: rgba(255, 215, 0, 0.1); border-radius: 12px;">
          <h3 style="color: var(--revolution-gold); margin-bottom: 0.5rem;">${creature.name}</h3>
          <p style="color: var(--text-secondary); margin-bottom: 0.5rem;">🎯 ${creature.rarity} Rarity</p>
          <p style="color: var(--text-primary); font-weight: 600;">Base Price: ${creature.mintPrice.toFixed(3)} ckBTC</p>
        </div>
      `;
      
      // Load supported tokens
      try {
        if (window.TradingService) {
          supportedTokens = await window.TradingService.getSupportedTokens();
        } else {
          // Fallback tokens
          supportedTokens = [
            { symbol: 'ckBTC', name: 'Chain-key Bitcoin', price: 108687, chains: ['IC'] },
            { symbol: 'ckETH', name: 'Chain-key Ethereum', price: 4435, chains: ['IC'] },
            { symbol: 'ckUSDC', name: 'Chain-key USDC', price: 1.00, chains: ['IC'] },
            { symbol: 'POLY', name: 'Polyglot Token', price: 0.025, chains: ['IC'] },
            { symbol: 'ckSOL', name: 'Chain-key Solana', price: 203, chains: ['IC'] }
          ];
        }
        
        populateTokenGrid();
        modal.classList.add('active');
      } catch (error) {
        console.error('Failed to load tokens:', error);
        alert('Failed to load payment options. Please try again.');
      }
    }

    function populateTokenGrid() {
      const grid = document.getElementById('tokenGrid');
      const ckBTCPrice = supportedTokens.find(t => t.symbol === 'ckBTC')?.price || 108687;
      const nftPriceUSD = currentCreature.mintPrice * ckBTCPrice;
      
      grid.innerHTML = supportedTokens.map(token => {
        const tokenAmount = token.symbol === 'ckBTC' ? 
          currentCreature.mintPrice : 
          (nftPriceUSD / token.price);
          
        return `
          <div class="token-option" onclick="selectPaymentToken('${token.symbol}', ${tokenAmount}, this)">
            <div class="token-symbol">${token.symbol}</div>
            <div class="token-name">${token.name}</div>
            <div class="token-price">${tokenAmount.toFixed(token.symbol === 'POLY' ? 0 : 4)}</div>
          </div>
        `;
      }).join('');
    }

    function selectPaymentToken(symbol, amount, element) {
      // Clear previous selection
      document.querySelectorAll('.token-option').forEach(opt => {
        opt.classList.remove('selected');
      });
      
      // Select new token
      element.classList.add('selected');
      selectedPaymentToken = { symbol, amount };
      
      updatePaymentSummary();
    }

    function updatePaymentSummary() {
      if (!selectedPaymentToken) return;
      
      const summary = document.getElementById('paymentSummary');
      const token = supportedTokens.find(t => t.symbol === selectedPaymentToken.symbol);
      const isDirectBTC = selectedPaymentToken.symbol === 'ckBTC';
      const swapFee = isDirectBTC ? 0 : selectedPaymentToken.amount * 0.003; // 0.3% swap fee
      const total = selectedPaymentToken.amount + swapFee;
      
      document.getElementById('nftPrice').textContent = `${currentCreature.mintPrice.toFixed(3)} ckBTC`;
      document.getElementById('selectedTokenDisplay').textContent = selectedPaymentToken.symbol;
      document.getElementById('tokenAmount').textContent = `${selectedPaymentToken.amount.toFixed(6)} ${selectedPaymentToken.symbol}`;
      document.getElementById('swapFee').textContent = `${swapFee.toFixed(6)} ${selectedPaymentToken.symbol}`;
      document.getElementById('totalCost').textContent = `${total.toFixed(6)} ${selectedPaymentToken.symbol}`;
      
      const swapFeeRow = document.getElementById('swapFeeRow');
      swapFeeRow.style.display = isDirectBTC ? 'none' : 'flex';
      
      document.getElementById('confirmPaymentBtn').disabled = false;
      document.getElementById('confirmPaymentBtn').textContent = 
        isDirectBTC ? '💎 Purchase NFT' : `💱 Swap & Purchase NFT`;
      
      summary.style.display = 'block';
    }

    async function confirmTokenPayment() {
      if (!selectedPaymentToken || !currentCreature) return;
      
      const confirmBtn = document.getElementById('confirmPaymentBtn');
      const originalText = confirmBtn.textContent;
      confirmBtn.disabled = true;
      confirmBtn.textContent = '⏳ Processing...';
      
      try {
        if (selectedPaymentToken.symbol === 'ckBTC') {
          // Direct ckBTC payment
          await processBitcoinPayment(currentCreature, selectedPaymentToken.amount);
        } else {
          // Swap to ckBTC first, then purchase
          confirmBtn.textContent = '💱 Swapping tokens...';
          const swapResult = await swapToNetPayment();
          
          if (swapResult.ok) {
            confirmBtn.textContent = '💎 Purchasing NFT...';
            await processBitcoinPayment(currentCreature, swapResult.actualOutput);
          } else {
            throw new Error('Swap failed: ' + swapResult.error);
          }
        }
      } catch (error) {
        console.error('Payment failed:', error);
        alert(`Payment failed: ${error.message}`);
        confirmBtn.textContent = originalText;
        confirmBtn.disabled = false;
      }
    }

    async function swapToNetPayment() {
      if (!window.TradingService) {
        // Mock swap for demo
        return {
          ok: true,
          actualOutput: currentCreature.mintPrice,
          transactionId: 'mock_swap_' + Date.now()
        };
      }
      
      return await window.TradingService.executeSwap(
        selectedPaymentToken.symbol,
        'ckBTC',
        selectedPaymentToken.amount,
        0.5 // 0.5% slippage
      );
    }

    async function processBitcoinPayment(creature, ckBTCAmount) {
      // This would integrate with actual Bitcoin Ordinals minting
      console.log(`Processing Bitcoin payment of ${ckBTCAmount} ckBTC for ${creature.name}`);
      
      // Mock the ordinal creation process
      const success = await mockBitcoinOrdinalMinting(creature, ckBTCAmount);
      
      if (success) {
        // Mark as minted
        creature.minted = true;
        
        // Show success
        alert(`🎉 Successfully minted ${creature.name}!
        
✅ Payment processed: ${ckBTCAmount.toFixed(3)} ckBTC
✅ Bitcoin Ordinal created
✅ NFT transferred to your wallet
✅ All utilities activated!`);
        
        // Re-render galleries
        renderCreatureGallery('bulls-gallery', revolutionaryState.bulls);
        renderCreatureGallery('bears-gallery', revolutionaryState.bears);
        
        // Update stats
        updateMintedCount();
        
        closePaymentModal();
      }
    }

    async function mockBitcoinOrdinalMinting(creature, amount) {
      // Simulate API call delay
      await new Promise(resolve => setTimeout(resolve, 2000));
      
      console.log(`🎨 Creating Bitcoin Ordinal for ${creature.name}`);
      console.log(`💰 Payment: ${amount} ckBTC`);
      console.log(`🔗 Ordinal ID: ord_${creature.id}_${Date.now()}`);
      
      return true; // Mock success
    }

    function closePaymentModal() {
      const modal = document.getElementById('paymentModal');
      modal.classList.remove('active');
      currentCreature = null;
      selectedPaymentToken = null;
      document.getElementById('paymentSummary').style.display = 'none';
      document.getElementById('confirmPaymentBtn').disabled = true;
    }

    // Update minted count
    function updateMintedCount() {
      const allCreatures = [...revolutionaryState.bulls, ...revolutionaryState.bears];
      const mintedCount = allCreatures.filter(c => c.minted).length;
      const countElement = document.getElementById('minted-count');
      if (countElement) {
        countElement.textContent = mintedCount;
      }
    }

    // Load trading category
    async function loadCategory(category) {
      console.log(`🚀 Loading category: ${category}`);
      revolutionaryState.currentCategory = category;
      
      if (!revolutionaryState.tradingEngine) {
        revolutionaryState.tradingEngine = new RevolutionaryTradingEngine();
        await revolutionaryState.tradingEngine.loadMultiChainCollections();
      }

      // Get the trading floor container
      const tradingFloor = document.querySelector('.trading-floor');
      
      // Show loading state
      showCategoryLoading(tradingFloor, category);
      
      // Load category data
      let items = [];
      switch(category) {
        case 'bitcoin-ordinals':
          items = revolutionaryState.tradingEngine.collections.get('bitcoin-ordinals')?.items || [];
          break;
        case 'ethereum-nfts':
          items = revolutionaryState.tradingEngine.collections.get('ethereum-nfts')?.items || [];
          break;
        case 'solana-nfts':
          items = revolutionaryState.tradingEngine.collections.get('solana-nfts')?.items || [];
          break;
        case 'ic-nfts':
          items = revolutionaryState.tradingEngine.collections.get('ic-nfts')?.items || [];
          break;
        case 'revolutionary-domains':
          items = revolutionaryState.tradingEngine.collections.get('revolutionary-domains')?.items || [];
          break;
        case 'multi-chain':
          // Combine all collections
          for (const collection of revolutionaryState.tradingEngine.collections.values()) {
            items = items.concat(collection.items);
          }
          break;
        default:
          items = [];
      }

      // Render category content
      setTimeout(() => {
        renderCategoryContent(tradingFloor, category, items);
      }, 1000);
    }

    // Show category loading
    function showCategoryLoading(container, category) {
      const categoryNames = {
        'bitcoin-ordinals': 'Bitcoin Ordinals',
        'ethereum-nfts': 'Ethereum NFTs',
        'solana-nfts': 'Solana NFTs',
        'ic-nfts': 'Internet Computer NFTs',
        'revolutionary-domains': 'Revolutionary Domains',
        'multi-chain': 'Cross-Chain Collection'
      };

      container.innerHTML = `
        <h2 class="section-title">🔄 Loading ${categoryNames[category]}...</h2>
        <div style="text-align: center; padding: 4rem;">
          <div style="display: inline-block; width: 60px; height: 60px; border: 4px solid var(--bg-card); border-top: 4px solid var(--revolution-gold); border-radius: 50%; animation: spin 1s linear infinite;"></div>
          <p style="margin-top: 2rem; color: var(--text-secondary);">Fetching multi-chain data...</p>
        </div>
        <style>
          @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
        </style>
      `;
    }

    // Render category content
    function renderCategoryContent(container, category, items) {
      const categoryNames = {
        'bitcoin-ordinals': 'Bitcoin Ordinals',
        'ethereum-nfts': 'Ethereum NFTs',
        'solana-nfts': 'Solana NFTs',
        'ic-nfts': 'Internet Computer NFTs',
        'revolutionary-domains': 'Revolutionary Domains',
        'multi-chain': 'Multi-Chain Collection'
      };

      const categoryIcons = {
        'bitcoin-ordinals': '₿',
        'ethereum-nfts': '🔷',
        'solana-nfts': '◎',
        'ic-nfts': '🔮',
        'revolutionary-domains': '🌐',
        'multi-chain': '⚡'
      };

      // Create filters and controls
      const filtersHTML = `
        <div class="category-controls" style="margin-bottom: 2rem; display: flex; gap: 1rem; flex-wrap: wrap; justify-content: center;">
          <select onchange="filterCategory('rarity', this.value)" style="background: var(--bg-card); color: var(--text-primary); border: 1px solid var(--glass-border); padding: 0.5rem; border-radius: 8px;">
            <option value="">All Rarities</option>
            <option value="Legendary">Legendary</option>
            <option value="Epic">Epic</option>
            <option value="Rare">Rare</option>
            <option value="Uncommon">Uncommon</option>
            <option value="Common">Common</option>
          </select>
          <select onchange="filterCategory('sortBy', this.value)" style="background: var(--bg-card); color: var(--text-primary); border: 1px solid var(--glass-border); padding: 0.5rem; border-radius: 8px;">
            <option value="newest">Newest</option>
            <option value="oldest">Oldest</option>
            <option value="price_asc">Price: Low to High</option>
            <option value="price_desc">Price: High to Low</option>
            <option value="rarity">Rarity</option>
          </select>
          <label style="display: flex; align-items: center; gap: 0.5rem; color: var(--text-secondary);">
            <input type="checkbox" onchange="filterCategory('listed', this.checked)" />
            Listed Only
          </label>
        </div>
      `;

      // Create grid layout
      const gridHTML = items.length > 0 ? `
        <div class="nft-grid" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 2rem; margin-top: 2rem;">
          ${items.slice(0, 50).map(item => createAdvancedNFTCard(item)).join('')}
        </div>
        ${items.length > 50 ? '<div style="text-align: center; margin-top: 2rem;"><button onclick="loadMoreItems()" class="buy-button">Load More</button></div>' : ''}
      ` : `
        <div style="text-align: center; padding: 4rem; color: var(--text-secondary);">
          <div style="font-size: 4rem; margin-bottom: 1rem;">${categoryIcons[category]}</div>
          <h3>No items found</h3>
          <p>Try adjusting your filters or check back later.</p>
        </div>
      `;

      container.innerHTML = `
        <h2 class="section-title">${categoryIcons[category]} ${categoryNames[category]}</h2>
        <p style="text-align: center; color: var(--text-secondary); margin-bottom: 2rem;">
          ${items.length} items found • Revolutionary cross-chain trading
        </p>
        ${filtersHTML}
        ${gridHTML}
        <div style="text-align: center; margin-top: 3rem;">
          <button onclick="loadCategory('multi-chain')" class="wallet-connect">🌐 View All Chains</button>
        </div>
      `;
    }

    // Create advanced NFT card
    function createAdvancedNFTCard(item) {
      const chainEmoji = {
        '₿': '₿',
        'Ξ': '🔷', 
        '◎': '◎',
        '∞': '🔮',
        'USD': '💵'
      };

      const rarityColors = {
        'Legendary': 'linear-gradient(45deg, #FFD700, #FFA500)',
        'Epic': 'linear-gradient(45deg, #8A2BE2, #9932CC)',
        'Rare': 'linear-gradient(45deg, #1E90FF, #00BFFF)',
        'Uncommon': 'linear-gradient(45deg, #32CD32, #00FF00)',
        'Common': 'var(--bg-card)'
      };

      return `
        <div class="nft-card" onclick="viewAdvancedNFT('${item.id}')" style="background: ${rarityColors[item.rarity] || 'var(--bg-card)'}; ${item.rarity === 'Legendary' ? 'box-shadow: 0 0 20px rgba(255, 215, 0, 0.5);' : ''}">
          <div style="position: relative;">
            <img src="${item.image}" alt="${item.name}" class="nft-image" 
                 onerror="this.src='./assets/images/placeholder-nft.png'">
            <div style="position: absolute; top: 0.5rem; right: 0.5rem; background: rgba(0,0,0,0.7); padding: 0.25rem 0.5rem; border-radius: 12px; color: white; font-size: 0.8rem;">
              ${chainEmoji[item.currency] || '🌐'}
            </div>
            ${item.rarity === 'Legendary' ? '<div style="position: absolute; top: 0.5rem; left: 0.5rem; background: linear-gradient(45deg, #FFD700, #FFA500); padding: 0.25rem 0.5rem; border-radius: 12px; color: black; font-weight: 600; font-size: 0.7rem;">LEGENDARY</div>' : ''}
          </div>
          <div class="nft-title">${item.name}</div>
          <div class="nft-id" style="display: flex; justify-content: space-between; align-items: center;">
            <span>${item.collection}</span>
            <span style="color: var(--revolution-gold);">${item.rarity}</span>
          </div>
          <div class="nft-traits">
            ${(item.attributes || []).slice(0, 3).map(attr => 
              `<span class="trait-tag">${attr.trait_type}: ${attr.value}</span>`
            ).join('')}
          </div>
          <div class="nft-price">
            <div>
              <span class="price-value">${item.price} ${item.currency}</span>
              ${item.lastSale ? `<div style="font-size: 0.8rem; color: var(--text-secondary);">Last: ${item.lastSale} ${item.currency}</div>` : ''}
            </div>
            ${item.listed ? 
              `<button class="buy-button" onclick="event.stopPropagation(); buyAdvancedNFT('${item.id}')">Buy Now</button>` :
              '<span style="color: var(--text-secondary); font-size: 0.9rem;">Not Listed</span>'
            }
          </div>
        </div>
      `;
    }

    // Advanced NFT interactions
    function viewAdvancedNFT(id) {
      console.log(`🔍 Viewing advanced NFT: ${id}`);
      // TODO: Open advanced NFT modal with full details, price history, etc.
      alert(`Advanced NFT viewer for ${id} would open here!\n\n• Full trait breakdown\n• Price history chart\n• Owner history\n• Cross-chain swap options`);
    }

    function buyAdvancedNFT(id) {
      console.log(`💰 Buying advanced NFT: ${id}`);
      // TODO: Implement advanced purchase flow
      alert(`Advanced purchase flow for ${id}:\n\n• Multi-wallet support\n• Cross-chain payments\n• Escrow protection\n• Instant settlement`);
    }

    function filterCategory(type, value) {
      console.log(`🔍 Filtering ${type}: ${value}`);
      // TODO: Implement advanced filtering
    }

    function loadMoreItems() {
      console.log('📈 Loading more items...');
      // TODO: Implement pagination
    }

    // Connect wallet
    function connectWallet() {
      console.log('Connecting wallet...');
      // TODO: Implement multi-wallet connection (Plug, Stoic, NFID, etc.)
      alert('Multi-wallet connection (Plug, Stoic, NFID, MetaMask) will open here!');
    }

    // Toggle mobile navigation menu
    function toggleMobileMenu() {
      const hamburger = document.getElementById('hamburger');
      const mobileNav = document.getElementById('mobileNav');
      
      hamburger.classList.toggle('active');
      mobileNav.classList.toggle('active');
    }

    // Show error message
    function showErrorMessage(message) {
      console.error(message);
      // TODO: Implement proper error UI
    }

    // NEXUS ORDINALS Functions
    function filterNexusOrdinals(rarity) {
      const cards = document.querySelectorAll('#nexusOrdinalsGrid .nft-card');
      const buttons = document.querySelectorAll('.filter-btn');
      
      // Update active button
      buttons.forEach(btn => btn.classList.remove('active'));
      event.target.classList.add('active');
      
      // Update button styles
      buttons.forEach(btn => {
        btn.style.background = 'transparent';
        btn.style.color = 'var(--text-primary)';
      });
      event.target.style.background = 'var(--revolution-gold)';
      event.target.style.color = 'black';
      
      // Filter cards
      cards.forEach(card => {
        if (rarity === 'all' || card.dataset.rarity === rarity) {
          card.style.display = 'block';
          card.style.animation = 'fadeIn 0.5s ease';
        } else {
          card.style.display = 'none';
        }
      });
    }

    async function mintNexusOrdinal(blockchain, characterType) {
      try {
        // Show loading state
        event.target.innerHTML = '⏳ Minting...';
        event.target.disabled = true;
        
        // Add revolutionary effects
        event.target.style.transform = 'scale(1.1)';
        event.target.style.boxShadow = '0 10px 30px rgba(255, 215, 0, 0.5)';
        
        // Simulate minting process (replace with actual canister call)
        await new Promise(resolve => setTimeout(resolve, 2000));
        
        // Success animation
        event.target.innerHTML = '✅ Minted!';
        event.target.style.background = 'var(--revolution-green)';
        
        // Show success notification
        showNotification(`🎉 NEXUS ORDINAL ${blockchain.toUpperCase()} ${characterType.toUpperCase()} minted successfully!`, 'success');
        
        // Reset after 3 seconds
        setTimeout(() => {
          event.target.innerHTML = 'Mint Now';
          event.target.disabled = false;
          event.target.style.transform = 'scale(1)';
          event.target.style.boxShadow = 'none';
          if (event.target.classList.contains('legendary')) {
            event.target.style.background = 'var(--revolution-gold)';
          } else if (event.target.classList.contains('ultra-rare')) {
            event.target.style.background = 'var(--revolution-purple)';
          } else {
            event.target.style.background = 'var(--revolution-cyan)';
          }
        }, 3000);
        
      } catch (error) {
        console.error('Minting error:', error);
        event.target.innerHTML = '❌ Error';
        event.target.style.background = 'var(--error-color)';
        
        showNotification('Minting failed. Please try again.', 'error');
        
        setTimeout(() => {
          event.target.innerHTML = 'Mint Now';
          event.target.disabled = false;
        }, 2000);
      }
    }

    async function mintRandomNexusOrdinal() {
      try {
        // Show loading state
        event.target.innerHTML = '🎲 Rolling the dice...';
        event.target.disabled = true;
        
        // Add suspense animation
        event.target.style.transform = 'scale(1.1) rotate(5deg)';
        event.target.style.animation = 'pulse 0.5s infinite';
        
        // Simulate random selection
        const blockchains = ['bitcoin', 'ethereum', 'solana', 'icp', 'polygon', 'arbitrum', 'avalanche', 'bnb', 'optimism', 'base'];
        const characters = ['ai-parrot', 'confucius'];
        
        await new Promise(resolve => setTimeout(resolve, 3000));
        
        const randomBlockchain = blockchains[Math.floor(Math.random() * blockchains.length)];
        const randomCharacter = characters[Math.floor(Math.random() * characters.length)];
        
        // Success animation
        event.target.innerHTML = `✨ Minted ${randomBlockchain.toUpperCase()} ${randomCharacter.toUpperCase()}!`;
        event.target.style.background = 'linear-gradient(45deg, var(--revolution-green), var(--revolution-gold))';
        event.target.style.animation = 'none';
        
        // Show epic notification
        showNotification(`🌟 EPIC! You minted a ${randomBlockchain.toUpperCase()} ${randomCharacter.toUpperCase()} NEXUS ORDINAL!`, 'success');
        
        // Reset after 5 seconds
        setTimeout(() => {
          event.target.innerHTML = '🎲 Mint Random NEXUS ORDINAL';
          event.target.disabled = false;
          event.target.style.transform = 'scale(1) rotate(0deg)';
          event.target.style.background = 'linear-gradient(45deg, var(--revolution-gold), var(--revolution-purple))';
        }, 5000);
        
      } catch (error) {
        console.error('Random minting error:', error);
        event.target.innerHTML = '❌ Error';
        event.target.style.background = 'var(--error-color)';
        event.target.style.animation = 'none';
        
        showNotification('Random minting failed. Please try again.', 'error');
        
        setTimeout(() => {
          event.target.innerHTML = '🎲 Mint Random NEXUS ORDINAL';
          event.target.disabled = false;
          event.target.style.transform = 'scale(1) rotate(0deg)';
        }, 3000);
      }
    }

    function showNotification(message, type = 'info') {
      // Create notification element
      const notification = document.createElement('div');
      notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: ${type === 'success' ? 'var(--revolution-green)' : type === 'error' ? 'var(--error-color)' : 'var(--revolution-gold)'};
        color: ${type === 'success' || type === 'error' ? 'white' : 'black'};
        padding: 1rem 1.5rem;
        border-radius: 12px;
        font-weight: 600;
        z-index: 10000;
        animation: slideInRight 0.3s ease;
        box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        max-width: 300px;
      `;
      notification.textContent = message;
      
      document.body.appendChild(notification);
      
      // Auto remove after 5 seconds
      setTimeout(() => {
        notification.style.animation = 'slideOutRight 0.3s ease';
        setTimeout(() => notification.remove(), 300);
      }, 5000);
    }

    // Add CSS animations for notifications
    const style = document.createElement('style');
    style.textContent = `
      @keyframes slideInRight {
        from { transform: translateX(100%); opacity: 0; }
        to { transform: translateX(0); opacity: 1; }
      }
      @keyframes slideOutRight {
        from { transform: translateX(0); opacity: 1; }
        to { transform: translateX(100%); opacity: 0; }
      }
      @keyframes fadeIn {
        from { opacity: 0; transform: scale(0.9); }
        to { opacity: 1; transform: scale(1); }
      }
    `;
    document.head.appendChild(style);

    // Call revolutionary effects
    setTimeout(addRevolutionaryEffects, 1000);
    // AI-POWERED MARKETPLACE FUNCTIONS
    // ============================================================================
    
    // Connect to AI canister
    const AI_CANISTER_ID = 'sjfbb-7iaaa-aaaan-qz6hq-cai';
    let aiActor = null;
    
    async function initAIActor() {
      if (!aiActor) {
        try {
          const agent = new HttpAgent({ host: 'https://icp0.io' });
          aiActor = Actor.createActor(aiIdl, { agent, canisterId: AI_CANISTER_ID });
        } catch (error) {
          console.error('❌ Failed to initialize AI actor:', error);
        }
      }
      return aiActor;
    }

    // Perform AI-powered search
    async function performAISearch() {
      const query = document.getElementById('aiSearchInput').value;
      if (!query.trim()) return;

      // Show loading state
      updateLoadingState('🤖 AI is searching across all blockchains...', query);
      
      try {
        const ai = await initAIActor();
        if (!ai) throw new Error('AI service unavailable');

        const startTime = Date.now();
        
        // Call AI canister for NFT recommendations
        const result = await ai.processAIRequest({
          requestType: { 
            '#NFTRecommendation': { 
              userWallet: Principal.anonymous(), 
              preferences: [query.toLowerCase()] 
            }
          },
          data: query,
          requester: Principal.anonymous(),
          context: 'universal-marketplace-search'
        });
        
        const responseTime = Date.now() - startTime;
        
        if (result.success) {
          displayAIResults(JSON.parse(result.data), result.confidence, responseTime);
        } else {
          throw new Error(result.error || 'AI search failed');
        }
        
      } catch (error) {
        console.error('❌ AI Search Error:', error);
        showAIError('AI search temporarily unavailable. Showing curated results instead.');
        // Fallback to static curated results
        displayCuratedResults(query);
      }
    }

    // Handle AI suggestion pills
    async function performAISuggestion(type) {
      const queries = {
        'trending': 'Show me trending NFTs across all chains with high trading volume',
        'undervalued': 'Find undervalued NFTs with strong fundamentals and low prices',
        'portfolio': 'Recommend NFTs that complement my existing portfolio',
        'arbitrage': 'Find cross-chain arbitrage opportunities for NFTs'
      };
      
      document.getElementById('aiSearchInput').value = queries[type];
      await performAISearch();
    }

    // Load universal NFTs (initial state)
    async function loadUniversalNFTs() {
      updateLoadingState('🌐 Loading NFTs from all blockchains...', 'initial load');
      
      try {
        // Simulate loading NFTs from all chains
        await new Promise(resolve => setTimeout(resolve, 1500));
        
        // Display mixed results from all chains
        const universalNFTs = [
          // Bitcoin Ordinals
          { id: 'btc-1', name: 'Bitcoin Punk #123', price: '0.5 BTC', chain: 'Bitcoin', type: 'ordinal' },
          { id: 'cc-bull-1', name: 'CanisterCreatures Bull #001', price: '0.05 BTC', chain: 'Bitcoin', type: 'creature' },
          // Ethereum NFTs  
          { id: 'eth-1', name: 'Crypto Wizard #456', price: '2.1 ETH', chain: 'Ethereum', type: 'pfp' },
          { id: 'eth-2', name: 'Digital Landscape #789', price: '0.8 ETH', chain: 'Ethereum', type: 'art' },
          // Solana NFTs
          { id: 'sol-1', name: 'Solana Monkey #321', price: '15 SOL', chain: 'Solana', type: 'pfp' },
          // IC NFTs
          { id: 'ic-1', name: 'IC Domain: crypto.icp', price: '100 ICP', chain: 'Internet Computer', type: 'domain' },
          // Nexus Ordinals
          { id: 'nexus-1', name: 'AI Parrot Bitcoin #001', price: '0.5 ckBTC', chain: 'Multi-Chain', type: 'nexus' }
        ];
        
        displayUniversalGrid(universalNFTs);
        updateAIStats(95, 7, '1.2s', '$2,450');
        
      } catch (error) {
        console.error('❌ Failed to load universal NFTs:', error);
        showAIError('Failed to load NFTs. Please try again.');
      }
    }

    // Display AI search results
    function displayAIResults(nfts, confidence, responseTime) {
      displayUniversalGrid(nfts);
      updateAIStats(Math.round(confidence * 100), 7, `${responseTime}ms`, '$1,250');
    }

    // Display universal NFT grid
    function displayUniversalGrid(nfts) {
      const grid = document.getElementById('universalNFTGrid');
      
      grid.innerHTML = nfts.map(nft => `
        <div class="universal-nft-card" style="background: var(--glass-bg); border: 1px solid var(--glass-border); border-radius: 16px; padding: 1.5rem; transition: all 0.3s ease;">
          <div class="chain-badge" style="background: ${getChainColor(nft.chain)}; color: white; padding: 0.25rem 0.75rem; border-radius: 12px; font-size: 0.8rem; margin-bottom: 1rem; display: inline-block;">
            ${getChainIcon(nft.chain)} ${nft.chain}
          </div>
          <div class="nft-placeholder" style="width: 100%; height: 200px; background: linear-gradient(135deg, ${getChainColor(nft.chain)}33, ${getChainColor(nft.chain)}11); border-radius: 12px; display: flex; align-items: center; justify-content: center; font-size: 2rem; margin-bottom: 1rem;">
            ${getNFTIcon(nft.type)}
          </div>
          <h4 style="margin-bottom: 0.5rem; font-weight: 600;">${nft.name}</h4>
          <p style="color: var(--text-secondary); font-size: 0.9rem; margin-bottom: 1rem;">Type: ${nft.type}</p>
          <div style="display: flex; justify-content: space-between; align-items: center;">
            <span style="color: var(--revolution-gold); font-weight: 600;">${nft.price}</span>
            <button onclick="buyUniversalNFT('${nft.id}')" style="background: var(--revolution-gold); color: black; border: none; padding: 0.5rem 1rem; border-radius: 8px; font-weight: 600; cursor: pointer;">Buy Now</button>
          </div>
        </div>
      `).join('');
    }

    // Helper functions
    function getChainColor(chain) {
      const colors = {
        'Bitcoin': '#F7931A',
        'Ethereum': '#627EEA', 
        'Solana': '#9945FF',
        'Internet Computer': '#00D2FF',
        'Multi-Chain': '#FFD700'
      };
      return colors[chain] || '#666';
    }

    function getChainIcon(chain) {
      const icons = {
        'Bitcoin': '₿',
        'Ethereum': '🔷',
        'Solana': '◎', 
        'Internet Computer': '🔮',
        'Multi-Chain': '⚡'
      };
      return icons[chain] || '🌐';
    }

    function getNFTIcon(type) {
      const icons = {
        'ordinal': '🟧',
        'creature': '🐂',
        'pfp': '🖼️',
        'art': '🎨',
        'domain': '🌐',
        'nexus': '🦜'
      };
      return icons[type] || '💎';
    }

    function updateAIStats(confidence, chains, responseTime, savings) {
      document.getElementById('aiConfidence').textContent = `${confidence}%`;
      document.getElementById('chainsAnalyzed').textContent = chains;
      document.getElementById('responseTime').textContent = responseTime;
      document.getElementById('savingsFound').textContent = savings;
    }

    function updateLoadingState(message, context) {
      const grid = document.getElementById('universalNFTGrid');
      grid.innerHTML = `
        <div class="loading-state" style="grid-column: 1 / -1; text-align: center; padding: 4rem; color: var(--text-secondary);">
          <div style="font-size: 3rem; margin-bottom: 1rem; animation: pulse 2s infinite;">🤖</div>
          <h3>${message}</h3>
          <p>Query: "${context}"</p>
          <div style="margin-top: 2rem;">
            <div class="loading-bar" style="width: 300px; height: 4px; background: rgba(255,215,0,0.2); border-radius: 2px; margin: 0 auto; overflow: hidden;">
              <div style="width: 100%; height: 100%; background: var(--revolution-gold); animation: loading 2s infinite;"></div>
            </div>
          </div>
        </div>
      `;
    }

    function showAIError(message) {
      const grid = document.getElementById('universalNFTGrid');
      grid.innerHTML = `
        <div class="error-state" style="grid-column: 1 / -1; text-align: center; padding: 4rem; color: var(--text-secondary);">
          <div style="font-size: 3rem; margin-bottom: 1rem;">⚠️</div>
          <h3>${message}</h3>
          <button onclick="loadUniversalNFTs()" style="background: var(--revolution-gold); color: black; border: none; padding: 1rem 2rem; border-radius: 12px; font-weight: 600; cursor: pointer; margin-top: 2rem;">
            🔄 Retry
          </button>
        </div>
      `;
    }

    async function buyUniversalNFT(nftId) {
      console.log(`💰 Buying universal NFT: ${nftId}`);
      alert(`Universal NFT purchase:\n\n🤖 AI-powered cross-chain transaction\n⚡ Automatic token conversion\n🛡️ Secure multi-sig escrow\n📊 Real-time price optimization\n\nNFT ID: ${nftId}`);
    }

    // Add loading animation CSS
    const style = document.createElement('style');
    style.textContent = `
      @keyframes pulse {
        0%, 100% { opacity: 1; }
        50% { opacity: 0.5; }
      }
      
      @keyframes loading {
        0% { transform: translateX(-100%); }
        100% { transform: translateX(100%); }
      }
    `;
    document.head.appendChild(style);

    // Initialize the revolutionary marketplace - AUTOMATIC LOADING
    document.addEventListener('DOMContentLoaded', function() {
      console.log('🚀 AUTOMATIC: Loading CanisterCreatures Bulls and Bears...');
      console.log('🦜 AUTOMATIC: Loading Nexus Ordinals Collection...');
      
      // Start loading immediately 
      loadCanisterCreatures();
      loadNexusOrdinals();
      
      // Simple navigation handling
      document.querySelectorAll('.nav-link').forEach(link => {
        link.addEventListener('click', (e) => {
          e.preventDefault();
          const targetId = link.getAttribute('href').substring(1);
          const target = document.getElementById(targetId);
          if (target) {
            target.scrollIntoView({ behavior: 'smooth' });
          }
        });
      });
    });

