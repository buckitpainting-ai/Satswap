const express = require('express');
const { HttpAgent, Actor } = require('@dfinity/agent');
const { Principal } = require('@dfinity/principal');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 8080;

// Import cross-domain ecosystem integration
const { CrossDomainEcosystem, PremiumDomainMonetization } = require('../premium-domain-pages/cross-domain-ecosystem.js');
const ecosystem = new CrossDomainEcosystem();
const monetization = new PremiumDomainMonetization();

// IC Agent setup
const agent = new HttpAgent({ host: 'https://icp0.io' });

// PolyArt canister interface
const polyartCanisterId = 'vzfue-giaaa-aaaao-a4oya-cai';

const polyartIdl = ({ IDL }) => {
  return IDL.Service({
    'resolveDomain': IDL.Func([IDL.Text], [
      IDL.Variant({
        'ok': IDL.Record({
          'records': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          'owner': IDL.Principal
        }),
        'err': IDL.Text
      })
    ], ['query'])
  });
};

// Create actor
const polyartActor = Actor.createActor(polyartIdl, {
  agent,
  canisterId: polyartCanisterId
});

// Supported TLDs - ULTIMATE 28-TLD EMPIRE (1,219 domains)
const SUPPORTED_TLDS = [
  // Core Foundation TLDs (Your complete 28-TLD domain empire)
  'btc', 'zen', 'eth', 'sol', 'icp', 'tech', 'money', 'ai', 'crypto',
  'musk', 'trump', 'legend', 'genius', 'base', '1inch', 'love', 'infinite', 'god',
  'pizza', 'defi', 'nfl', 'cbs', 'shop', 'nft', 'dao', 'dex', 'swap', 'art',
  
  // Extended Blockchain Ecosystem
  'matic', 'arb', 'op', 'avax', 'dot', 'atom', 'web3',
  
  // Business & Commerce
  'store', 'app', 'game', 'meme', 'fun', 'cool', 'space', 'coffee', 'music', 'photo'
];

// Helper function to check if domain has supported TLD
function isSupportedDomain(host) {
  return SUPPORTED_TLDS.some(tld => host.endsWith(`.${tld}`));
}

// Smart domain routing based on domain intent - COMPLETE EMPIRE ROUTING
function getSmartRoute(domain) {
  const routes = {
    // === CORE .BTC DOMAINS (956 domains) ===
    'zenswap.btc': '/trading.html',
    'zenlaunch.btc': '/launchpad.html', 
    'polyart.btc': '/marketplace.html',
    'polyflow.btc': '/polyflow.html',
    'zenslots.btc': '/gaming.html',
    'jackpotnest.btc': '/gaming.html',
    'wallet.btc': '/wallet.html',
    'domains.btc': '/domain-manager.html',
    'analytics.btc': '/analytics.html',
    'security.btc': '/security-dashboard.html',
    'tokens.btc': '/token-distribution.html',
    'swap.btc': '/zenswap-standalone.html',
    'widget.btc': '/zenswap-widget.html',
    'pay.btc': '/zenpay.html',
    'create.btc': '/create.html',
    'premium.btc': '/premium-index.html',
    'marketplace.btc': '/marketplace-new.html',
    'polyglot.btc': '/',
    'poly.btc': '/',
    
    // === WELLNESS .ZEN DOMAINS (13 domains) ===
    'soul.zen': '/wellness.html',
    'heal.zen': '/wellness.html',
    'therapy.zen': '/wellness.html',
    'calm.zen': '/wellness.html',
    'peace.zen': '/wellness.html',
    'light.zen': '/wellness.html',
    'sacred.zen': '/wellness.html',
    'wellness.zen': '/wellness.html',
    'mindful.zen': '/wellness.html',
    'healing.zen': '/wellness.html',
    'meditation.zen': '/wellness.html',
    'wisdom.zen': '/wellness.html',
    'enlightenment.zen': '/wellness.html',
    
    // === ETHEREUM .ETH DOMAINS (10 domains) ===
    'ethereum.eth': '/ethereum-ecosystem.html',
    'defi.eth': '/defi-dashboard.html',
    'vitalik.eth': '/ethereum-leadership.html',
    'staking.eth': '/eth-staking.html',
    'layer2.eth': '/l2-solutions.html',
    'smart.eth': '/smart-contracts.html',
    'gas.eth': '/gas-tracker.html',
    'dapp.eth': '/dapp-explorer.html',
    'wallet.eth': '/ethereum-wallet.html',
    'bridge.eth': '/cross-chain-bridge.html',
    
    // === SOLANA .SOL DOMAINS (10 domains) ===
    'solana.sol': '/solana-ecosystem.html',
    'phantom.sol': '/solana-wallet.html',
    'jupiter.sol': '/jupiter-dex.html',
    'raydium.sol': '/raydium-amm.html',
    'serum.sol': '/serum-dex.html',
    'metaplex.sol': '/nft-marketplace.html',
    'magic.sol': '/magic-eden.html',
    'mango.sol': '/mango-markets.html',
    'orca.sol': '/orca-dex.html',
    'marinade.sol': '/liquid-staking.html',
    
    // === TECHNOLOGY .TECH DOMAINS (10 domains) ===
    'innovation.tech': '/innovation-hub.html',
    'blockchain.tech': '/blockchain-tech.html',
    'ai.tech': '/ai-technology.html',
    'quantum.tech': '/quantum-computing.html',
    'cloud.tech': '/cloud-solutions.html',
    'mobile.tech': '/mobile-development.html',
    'web3.tech': '/web3-technology.html',
    'iot.tech': '/iot-solutions.html',
    'edge.tech': '/edge-computing.html',
    'neural.tech': '/neural-networks.html',
    
    // === FINANCIAL .MONEY DOMAINS (10 domains) ===
    'trading.money': '/trading-platform.html',
    'investment.money': '/investment-hub.html',
    'banking.money': '/digital-banking.html',
    'payment.money': '/payment-solutions.html',
    'wealth.money': '/wealth-management.html',
    'portfolio.money': '/portfolio-tracker.html',
    'insurance.money': '/crypto-insurance.html',
    'lending.money': '/defi-lending.html',
    'savings.money': '/crypto-savings.html',
    'exchange.money': '/exchange-platform.html',
    
    // === ARTIFICIAL INTELLIGENCE .AI DOMAINS (10 domains) ===
    'machine.ai': '/machine-learning.html',
    'neural.ai': '/neural-networks.html',
    'deep.ai': '/deep-learning.html',
    'quantum.ai': '/quantum-ai.html',
    'automation.ai': '/ai-automation.html',
    'vision.ai': '/computer-vision.html',
    'language.ai': '/nlp-models.html',
    'robot.ai': '/robotics-ai.html',
    'predictive.ai': '/predictive-analytics.html',
    'generative.ai': '/generative-ai.html',
    
    // === INNOVATION .MUSK DOMAINS (10 domains) ===
    'tesla.musk': '/tesla-innovation.html',
    'spacex.musk': '/space-exploration.html',
    'neuralink.musk': '/brain-interface.html',
    'boring.musk': '/tunnel-systems.html',
    'hyperloop.musk': '/hyperloop-transport.html',
    'starlink.musk': '/satellite-internet.html',
    'mars.musk': '/mars-colonization.html',
    'electric.musk': '/electric-vehicles.html',
    'solar.musk': '/solar-energy.html',
    'innovation.musk': '/musk-innovations.html',
    
    // === PRESIDENTIAL .TRUMP DOMAINS (10 domains) ===
    'president.trump': '/presidential-platform.html',
    'america.trump': '/america-first.html',
    'maga.trump': '/maga-movement.html',
    'truth.trump': '/truth-social.html',
    'rally.trump': '/rally-events.html',
    'patriot.trump': '/patriot-platform.html',
    'freedom.trump': '/freedom-agenda.html',
    'victory.trump': '/victory-tracker.html',
    'conservative.trump': '/conservative-values.html',
    'winning.trump': '/winning-strategy.html',
    
    // === LEGENDARY .LEGEND DOMAINS (10 domains) ===
    'satoshi.legend': '/satoshi-nakamoto.html',
    'bitcoin.legend': '/bitcoin-legend.html',
    'einstein.legend': '/einstein-genius.html',
    'michael.legend': '/michael-jordan.html',
    'tesla.legend': '/nikola-tesla.html',
    'leonardo.legend': '/da-vinci-genius.html',
    'shakespeare.legend': '/literary-genius.html',
    'mozart.legend': '/musical-genius.html',
    'gandhi.legend': '/peaceful-revolution.html',
    'mandela.legend': '/freedom-fighter.html',
    
    // === INTELLECTUAL .GENIUS DOMAINS (10 domains) ===
    'einstein.genius': '/einstein-theories.html',
    'tesla.genius': '/tesla-inventions.html',
    'leonardo.genius': '/renaissance-genius.html',
    'newton.genius': '/physics-laws.html',
    'quantum.genius': '/quantum-mechanics.html',
    'ai.genius': '/artificial-intelligence.html',
    'crypto.genius': '/crypto-innovation.html',
    'innovation.genius': '/innovation-lab.html',
    'mathematical.genius': '/mathematics-hub.html',
    'creative.genius': '/creative-solutions.html',
    
    // === BASE ECOSYSTEM .BASE DOMAINS (10 domains) ===
    'coinbase.base': '/coinbase-l2.html',
    'layer2.base': '/base-scaling.html',
    'ethereum.base': '/eth-base-bridge.html',
    'defi.base': '/base-defi.html',
    'nft.base': '/base-nfts.html',
    'infrastructure.base': '/base-infra.html',
    'blockchain.base': '/base-blockchain.html',
    'bridge.base': '/base-bridge.html',
    'smart.base': '/base-contracts.html',
    'scaling.base': '/base-solutions.html',
    
    // === DEFI AGGREGATION .1INCH DOMAINS (10 domains) ===
    'dex.1inch': '/dex-aggregator.html',
    'aggregation.1inch': '/liquidity-aggregation.html',
    'swap.1inch': '/token-swapping.html',
    'liquidity.1inch': '/liquidity-solutions.html',
    'protocol.1inch': '/1inch-protocol.html',
    'api.1inch': '/1inch-api.html',
    'wallet.1inch': '/1inch-wallet.html',
    'yield.1inch': '/yield-optimization.html',
    'farming.1inch': '/yield-farming.html',
    'governance.1inch': '/protocol-governance.html',
    
    // === SPIRITUAL .GOD, .LOVE, .INFINITE DOMAINS ===
    'divine.god': '/divine-wisdom.html',
    'sacred.god': '/sacred-teachings.html',
    'eternal.god': '/eternal-truth.html',
    'holy.god': '/holy-sanctuary.html',
    'soul.love': '/soulmate-connections.html',
    'heart.love': '/heart-wisdom.html',
    'pure.love': '/pure-love.html',
    'eternal.love': '/eternal-bonds.html',
    'universe.infinite': '/infinite-cosmos.html',
    'wisdom.infinite': '/infinite-wisdom.html',
    
    // === FOOD EMPIRE .PIZZA DOMAINS (20 domains!) ===
    'dominos.pizza': '/dominos-delivery.html',
    'italian.pizza': '/authentic-italian.html',
    'newyork.pizza': '/ny-style-pizza.html',
    'chicago.pizza': '/deep-dish-pizza.html',
    'delivery.pizza': '/pizza-delivery.html',
    'margherita.pizza': '/classic-margherita.html',
    'pepperoni.pizza': '/pepperoni-special.html',
    'slice.pizza': '/pizza-by-slice.html',
    'brick.pizza': '/brick-oven-pizza.html',
    'artisan.pizza': '/gourmet-pizza.html',
    
    // === INTERNET COMPUTER .ICP DOMAINS (10 domains) ===
    'internet.icp': '/internet-computer.html',
    'computer.icp': '/ic-platform.html',
    'canister.icp': '/smart-canisters.html',
    'dfinity.icp': '/dfinity-foundation.html',
    'neuron.icp': '/ic-governance.html',
    'sns.icp': '/service-nervous-system.html',
    'nns.icp': '/network-nervous-system.html',
    'cycles.icp': '/ic-computation.html',
    'subnet.icp': '/ic-subnets.html',
    'motoko.icp': '/motoko-programming.html',
    
    // === DEFI PROTOCOLS .DEFI DOMAINS (10 domains) ===
    'uniswap.defi': '/uniswap-protocol.html',
    'compound.defi': '/compound-lending.html',
    'aave.defi': '/aave-protocol.html',
    'makerdao.defi': '/makerdao-dai.html',
    'yearn.defi': '/yearn-finance.html',
    'curve.defi': '/curve-finance.html',
    'sushiswap.defi': '/sushiswap-dex.html',
    'lending.defi': '/defi-lending-hub.html',
    'staking.defi': '/defi-staking-rewards.html',
    'governance.defi': '/defi-governance.html',
    
    // === NFL SPORTS .NFL DOMAINS (10 domains) ===
    'superbowl.nfl': '/super-bowl-central.html',
    'mahomes.nfl': '/patrick-mahomes.html',
    'brady.nfl': '/tom-brady-legacy.html',
    'cowboys.nfl': '/dallas-cowboys.html',
    'patriots.nfl': '/new-england-patriots.html',
    'chiefs.nfl': '/kansas-city-chiefs.html',
    'fantasy.nfl': '/fantasy-football.html',
    'draft.nfl': '/nfl-draft-hub.html',
    'playoffs.nfl': '/nfl-playoffs.html',
    'touchdown.nfl': '/nfl-highlights.html',
    
    // === CBS MEDIA .CBS DOMAINS (10 domains) ===
    'news.cbs': '/cbs-evening-news.html',
    'sports.cbs': '/cbs-sports-network.html',
    'evening.cbs': '/evening-news.html',
    'morning.cbs': '/cbs-this-morning.html',
    'all.cbs': '/paramount-plus.html',
    'streaming.cbs': '/cbs-streaming.html',
    'paramount.cbs': '/paramount-pictures.html',
    'radio.cbs': '/cbs-radio-network.html',
    'primetime.cbs': '/cbs-primetime.html',
    'broadcast.cbs': '/cbs-broadcasting.html',
    
    // === E-COMMERCE .SHOP DOMAINS (20 domains!) ===
    'amazon.shop': '/amazon-marketplace.html',
    'crypto.shop': '/crypto-commerce.html',
    'nft.shop': '/nft-marketplace-shop.html',
    'digital.shop': '/digital-goods-store.html',
    'online.shop': '/online-marketplace.html',
    'luxury.shop': '/luxury-shopping.html',
    'fashion.shop': '/fashion-boutique.html',
    'tech.shop': '/tech-store.html',
    'marketplace.shop': '/global-marketplace.html',
    'global.shop': '/worldwide-commerce.html',
    
    // === NFT MARKETPLACE .NFT DOMAINS (10 domains) ===
    'opensea.nft': '/opensea-marketplace.html',
    'bored.nft': '/bored-apes-collection.html',
    'crypto.nft': '/crypto-collectibles.html',
    'art.nft': '/digital-art-nfts.html',
    'collectible.nft': '/nft-collectibles.html',
    'gaming.nft': '/gaming-nft-hub.html',
    'avatar.nft': '/pfp-nft-collection.html',
    'rare.nft': '/rare-nft-assets.html',
    'mint.nft': '/nft-minting-platform.html',
    'drop.nft': '/nft-drops-calendar.html',
    
    // === DAO GOVERNANCE .DAO DOMAINS (10 domains) ===
    'governance.dao': '/dao-governance-hub.html',
    'treasury.dao': '/dao-treasury-management.html',
    'voting.dao': '/decentralized-voting.html',
    'community.dao': '/community-governance.html',
    'protocol.dao': '/protocol-dao-hub.html',
    'proposal.dao': '/governance-proposals.html',
    'token.dao': '/governance-tokens.html',
    'delegate.dao': '/delegation-platform.html',
    'snapshot.dao': '/snapshot-voting.html',
    'multisig.dao': '/multisig-governance.html',
    
    // === DEX TRADING .DEX DOMAINS (10 domains) ===
    'exchange.dex': '/decentralized-exchange.html',
    'trading.dex': '/dex-trading-platform.html',
    'liquidity.dex': '/liquidity-provision.html',
    'amm.dex': '/automated-market-maker.html',
    'orderbook.dex': '/orderbook-dex.html',
    'pool.dex': '/liquidity-pools.html',
    'aggregator.dex': '/dex-aggregator.html',
    'cross.dex': '/cross-chain-dex.html',
    'limit.dex': '/limit-order-dex.html',
    'spot.dex': '/spot-trading-dex.html',
    
    // === TOKEN SWAPPING .SWAP DOMAINS (10 domains) ===
    'token.swap': '/token-swapping-hub.html',
    'instant.swap': '/instant-token-swaps.html',
    'cross.swap': '/cross-chain-swapping.html',
    'atomic.swap': '/atomic-swaps.html',
    'bridge.swap': '/bridge-swapping.html',
    'flash.swap': '/flash-loan-swaps.html',
    'slippage.swap': '/slippage-protection.html',
    'route.swap': '/optimal-swap-routing.html',
    'arbitrage.swap': '/arbitrage-swapping.html',
    'mev.swap': '/mev-protected-swaps.html',
    
    // === DIGITAL ART .ART DOMAINS (10 domains) ===
    'digital.art': '/digital-art-gallery.html',
    'nft.art': '/nft-art-marketplace.html',
    'crypto.art': '/crypto-art-platform.html',
    'gallery.art': '/online-art-gallery.html',
    'auction.art': '/art-auction-house.html',
    'contemporary.art': '/contemporary-art-hub.html',
    'abstract.art': '/abstract-art-collection.html',
    'generative.art': '/generative-art-ai.html',
    'pixel.art': '/pixel-art-studio.html',
    'masterpiece.art': '/art-masterpieces.html'
  };
  
  return routes[domain.toLowerCase()] || '/';
}

// Premium domain checker - routes to dedicated premium pages
function isPremiumDomain(domain) {
  const premiumDomains = [
    'amazon.shop', 'opensea.nft', 'superbowl.nfl', 'tesla.musk', 
    'bitcoin.legend', 'uniswap.defi', 'satoshi.legend', 'ethereum.eth'
  ];
  return premiumDomains.includes(domain.toLowerCase());
}

// Get premium domain page path
function getPremiumDomainPage(domain) {
  const premiumPageMap = {
    'amazon.shop': '/premium-domain-pages/amazon-shop.html',
    'opensea.nft': '/premium-domain-pages/opensea-nft.html',
    'superbowl.nfl': '/premium-domain-pages/superbowl-nfl.html',
    'tesla.musk': '/premium-domain-pages/tesla-musk.html',
    'bitcoin.legend': '/premium-domain-pages/bitcoin-legend.html',
    'uniswap.defi': '/premium-domain-pages/uniswap-defi.html'
  };
  return premiumPageMap[domain.toLowerCase()];
}

// Middleware to handle ALL supported TLD domains
app.use(async (req, res, next) => {
  const host = req.get('host');
  
  if (host && isSupportedDomain(host)) {
    console.log(`🌐 Resolving revolutionary domain: ${host}`);
    
    try {
      // Check if this is a premium domain first
      if (isPremiumDomain(host)) {
        console.log(`💎 Premium domain detected: ${host}`);
        
        const premiumPagePath = getPremiumDomainPage(host);
        if (premiumPagePath) {
          const fullPath = path.join('/Polyglot.fi', premiumPagePath);
          console.log(`🚀 Serving premium page: ${fullPath}`);
          
          try {
            res.sendFile(fullPath);
            return;
          } catch (error) {
            console.error('Premium page error:', error);
            // Fallback to regular routing
          }
        }
      }
      
      // Generate user ID for cross-domain tracking
      const userId = req.ip + req.get('user-agent');
      ecosystem.trackUserJourney(userId, host);
      
      // First check if domain exists in your NFT system
      const result = await polyartActor.resolveDomain(host);
      
      if (result.ok) {
        // Domain exists! Smart route to appropriate section
        const smartRoute = getSmartRoute(host);
        const targetUrl = `https://houma-xiaaa-aaaan-qz5xq-cai.icp0.io${smartRoute}${req.url !== '/' ? req.url : ''}`;
        console.log(`� Smart routing ${host} → ${targetUrl}`);
        
        try {
          // Get cross-domain recommendations for user
          const recommendations = ecosystem.getPersonalizedRecommendations(userId, 3);
          console.log(`🔗 Cross-domain recommendations:`, recommendations);
          
          // Proxy the request with ecosystem integration
          const response = await fetch(targetUrl);
          const content = await response.text();
          
          // Inject cross-domain recommendations and premium domain ads
          const enhancedContent = content.replace(
            '<title>',
            `<title>${host.toUpperCase()} - `
          ).replace(
            '</body>',
            `
            <script>
              window.crossDomainRecommendations = ${JSON.stringify(recommendations)};
              window.currentDomain = '${host}';
              
              // Cross-domain navigation suggestions
              if (window.crossDomainRecommendations.length > 0) {
                console.log('🔗 Cross-domain opportunities:', window.crossDomainRecommendations);
              }
            </script>
            </body>`
          );
          
          res.send(enhancedContent);
          return;
        } catch (proxyError) {
          console.error('Proxy error:', proxyError);
          res.redirect(targetUrl);
          return;
        }
      }
    } catch (error) {
      console.error('Domain resolution error:', error);
    }
    
    // Fallback for unregistered domains
    res.status(404).send(`
      <h1>🌐 Domain Available</h1>
      <p><strong>${host}</strong> is not registered yet.</p>
      <p><a href="https://houma-xiaaa-aaaan-qz5xq-cai.icp0.io/marketplace.html">Register it now on Polyglot.fi</a></p>
    `);
    return;
  }
  
  next();
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', service: 'ZenDomain Gateway' });
});

app.listen(PORT, () => {
  console.log(`🌐 Polyglot Domain Gateway running on port ${PORT}`);
  console.log('📍 Supported domains: All 32 TLDs (.zen, .btc, .eth, .sol, .icp, .nft, .web3, etc.)');
  console.log('🎯 Total supported TLDs:', SUPPORTED_TLDS.length);
});

module.exports = app;
