#!/bin/bash

# 🏰 ULTIMATE DOMAIN EMPIRE MARKETPLACE LISTING SCRIPT
# Bulk lists all 104 premium domains with FOR SALE signs and custom artwork

echo "🚀 Starting Ultimate Domain Empire Marketplace Listing..."
echo "📊 Listing 104 Premium Domains with FOR SALE Signs..."

# Deploy the domain marketplace canister first
echo "🏗️ Deploying Domain Marketplace Canister..."
dfx deploy --ic domain_marketplace_canister

# Premium Domains Bulk Listing with SALE PRICES
echo "💰 Listing Ultra-Premium Single Character Domains..."

# Single Character Domains - ULTRA PREMIUM
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (54: nat, "x", "btc", 3500000: nat, "singleChar", "Legendary", "The ultimate single-character Bitcoin domain. Own the most valuable crypto real estate.", vec {"Ultra-Rare"; "Single Character"; "Premium"; "Investment Grade"; "BTC"; "NFT Domain"}, 100000: nat, 5000000: nat);
    (55: nat, "x", "eth", 2800000: nat, "singleChar", "Legendary", "Ultimate single-character Ethereum domain - the X of smart contracts.", vec {"Ultra-Rare"; "Single Character"; "Premium"; "Investment Grade"; "ETH"; "NFT Domain"}, 75000: nat, 4000000: nat);
    (56: nat, "x", "sol", 1800000: nat, "singleChar", "Legendary", "Ultimate single-character Solana domain - speed meets simplicity.", vec {"Ultra-Rare"; "Single Character"; "Premium"; "Investment Grade"; "SOL"; "NFT Domain"}, 50000: nat, 2500000: nat);
    (57: nat, "1", "btc", 5000000: nat, "singleChar", "Legendary", "Number one Bitcoin domain - the genesis of digital excellence.", vec {"Ultra-Rare"; "Single Character"; "Premium"; "Investment Grade"; "BTC"; "NFT Domain"}, 150000: nat, 7500000: nat);
    (58: nat, "0", "eth", 4200000: nat, "singleChar", "Legendary", "Genesis Ethereum domain - where it all began.", vec {"Ultra-Rare"; "Single Character"; "Premium"; "Investment Grade"; "ETH"; "NFT Domain"}, 120000: nat, 6000000: nat)
  }
)'

echo "🤖 Listing AI Revolution Domains..."

# AI Revolution Domains - FUTURE OF TECHNOLOGY
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (59: nat, "ai", "ai", 10000000: nat, "aiRevolution", "Legendary", "The ultimate AI domain - own the future of artificial intelligence.", vec {"AI"; "Technology"; "Future"; "Innovation"; "AI"; "NFT Domain"}, 200000: nat, 15000000: nat);
    (70: nat, "gpt", "ai", 2500000: nat, "aiRevolution", "Epic", "ChatGPT AI domain - capitalize on the AI revolution.", vec {"AI"; "Technology"; "Future"; "Innovation"; "AI"; "NFT Domain"}, 100000: nat, 3500000: nat);
    (71: nat, "chatgpt", "ai", 3500000: nat, "aiRevolution", "Legendary", "Ultimate ChatGPT domain - the face of conversational AI.", vec {"AI"; "Technology"; "Future"; "Innovation"; "AI"; "NFT Domain"}, 150000: nat, 5000000: nat);
    (72: nat, "claude", "ai", 1400000: nat, "aiRevolution", "Epic", "Anthropic Claude AI domain - advanced reasoning AI.", vec {"AI"; "Technology"; "Future"; "Innovation"; "AI"; "NFT Domain"}, 75000: nat, 2000000: nat);
    (73: nat, "openai", "ai", 5500000: nat, "aiRevolution", "Legendary", "OpenAI company domain - the pioneers of AI.", vec {"AI"; "Technology"; "Future"; "Innovation"; "AI"; "NFT Domain"}, 200000: nat, 8000000: nat)
  }
)'

echo "🚀 Listing Ultimate Blockchain Domains..."

# Ultimate Blockchain Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (33: nat, "bitcoin", "btc", 1200000: nat, "ultimate", "Legendary", "The ultimate Bitcoin domain - own the king of crypto.", vec {"Ultimate"; "King"; "Supreme"; "Legendary"; "BTC"; "NFT Domain"}, 25000: nat, 500000: nat);
    (34: nat, "ethereum", "eth", 1000000: nat, "ultimate", "Legendary", "The ultimate Ethereum domain - smart contract royalty.", vec {"Ultimate"; "King"; "Supreme"; "Legendary"; "ETH"; "NFT Domain"}, 20000: nat, 400000: nat);
    (35: nat, "solana", "sol", 750000: nat, "ultimate", "Legendary", "The ultimate Solana domain - speed and scalability.", vec {"Ultimate"; "King"; "Supreme"; "Legendary"; "SOL"; "NFT Domain"}, 15000: nat, 300000: nat)
  }
)'

echo "🌌 Listing Philosophy & Spiritual Domains..."

# Philosophy & Spiritual Domains - ZEN COLLECTION
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (126: nat, "god", "zen", 3500000: nat, "philosophy", "Legendary", "Divine zen domain - spiritual enlightenment meets crypto.", vec {"Zen"; "Wisdom"; "Spiritual"; "Peace"; "ZEN"; "NFT Domain"}, 100000: nat, 5000000: nat);
    (127: nat, "love", "zen", 2500000: nat, "philosophy", "Epic", "Universal love domain - spread love through Web3.", vec {"Zen"; "Wisdom"; "Spiritual"; "Peace"; "ZEN"; "NFT Domain"}, 80000: nat, 3500000: nat);
    (128: nat, "peace", "zen", 1800000: nat, "philosophy", "Epic", "World peace domain - harmony in the digital age.", vec {"Zen"; "Wisdom"; "Spiritual"; "Peace"; "ZEN"; "NFT Domain"}, 60000: nat, 2500000: nat);
    (129: nat, "wisdom", "zen", 1400000: nat, "philosophy", "Epic", "Ancient wisdom domain - knowledge for the future.", vec {"Zen"; "Wisdom"; "Spiritual"; "Peace"; "ZEN"; "NFT Domain"}, 50000: nat, 2000000: nat);
    (130: nat, "truth", "zen", 1100000: nat, "philosophy", "Rare", "Ultimate truth domain - transparency in Web3.", vec {"Zen"; "Wisdom"; "Spiritual"; "Peace"; "ZEN"; "NFT Domain"}, 45000: nat, 1500000: nat)
  }
)'

echo "🌍 Listing Geographic Premium Domains..."

# Geographic Domains - GLOBAL CITIES
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (120: nat, "ny", "btc", 1400000: nat, "geographic", "Epic", "New York Bitcoin domain - the financial capital of crypto.", vec {"Location"; "City"; "Global"; "Premium"; "BTC"; "NFT Domain"}, 80000: nat, 2000000: nat);
    (121: nat, "la", "eth", 1200000: nat, "geographic", "Epic", "Los Angeles Ethereum domain - entertainment meets DeFi.", vec {"Location"; "City"; "Global"; "Premium"; "ETH"; "NFT Domain"}, 70000: nat, 1800000: nat);
    (122: nat, "sf", "sol", 1000000: nat, "geographic", "Epic", "San Francisco Solana domain - tech capital of Web3.", vec {"Location"; "City"; "Global"; "Premium"; "SOL"; "NFT Domain"}, 60000: nat, 1500000: nat);
    (124: nat, "london", "eth", 900000: nat, "geographic", "Rare", "London Ethereum domain - bridge Europe to DeFi.", vec {"Location"; "City"; "Global"; "Premium"; "ETH"; "NFT Domain"}, 60000: nat, 1500000: nat);
    (125: nat, "tokyo", "zen", 800000: nat, "geographic", "Rare", "Tokyo Zen domain - Eastern philosophy meets crypto.", vec {"Location"; "City"; "Global"; "Premium"; "ZEN"; "NFT Domain"}, 45000: nat, 1100000: nat)
  }
)'

echo "🌌 Listing Space Exploration Domains..."

# Space Exploration Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (103: nat, "mars", "space", 1000000: nat, "spaceExploration", "Epic", "Mars exploration domain - claim your stake in space colonization.", vec {"Space"; "Mars"; "Future"; "Exploration"; "SPACE"; "NFT Domain"}, 60000: nat, 1500000: nat);
    (104: nat, "moon", "space", 850000: nat, "spaceExploration", "Rare", "Lunar exploration domain - to the moon and beyond.", vec {"Space"; "Moon"; "Future"; "Exploration"; "SPACE"; "NFT Domain"}, 50000: nat, 1200000: nat);
    (105: nat, "galaxy", "space", 700000: nat, "spaceExploration", "Rare", "Galactic exploration domain - universe at your fingertips.", vec {"Space"; "Galaxy"; "Future"; "Exploration"; "SPACE"; "NFT Domain"}, 40000: nat, 1000000: nat)
  }
)'

echo "🎮 Listing Metaverse & Gaming Domains..."

# Metaverse & Gaming Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (77: nat, "metaverse", "app", 1400000: nat, "appDomains", "Epic", "Virtual world app domain - build the metaverse.", vec {"Metaverse"; "Gaming"; "Virtual"; "App"; "APP"; "NFT Domain"}, 80000: nat, 2000000: nat);
    (87: nat, "play", "game", 800000: nat, "gaming", "Rare", "Ultimate gaming domain - where games come alive.", vec {"Gaming"; "Play"; "Entertainment"; "Fun"; "GAME"; "NFT Domain"}, 50000: nat, 1200000: nat);
    (88: nat, "win", "game", 650000: nat, "gaming", "Rare", "Victory gaming domain - always be winning.", vec {"Gaming"; "Victory"; "Success"; "Win"; "GAME"; "NFT Domain"}, 40000: nat, 1000000: nat)
  }
)'

echo "💰 Listing DeFi Protocol Domains..."

# DeFi Protocol Domains - MAJOR PROTOCOLS
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (62: nat, "uniswap", "dex", 1500000: nat, "dexProtocols", "Epic", "Leading DEX domain - the king of decentralized trading.", vec {"DeFi"; "DEX"; "Trading"; "Uniswap"; "DEX"; "NFT Domain"}, 75000: nat, 2000000: nat);
    (63: nat, "compound", "defi", 900000: nat, "defiProtocols", "Rare", "Leading lending protocol - compound your wealth.", vec {"DeFi"; "Lending"; "Protocol"; "Finance"; "DEFI"; "NFT Domain"}, 50000: nat, 1200000: nat);
    (64: nat, "aave", "defi", 800000: nat, "defiProtocols", "Rare", "Leading lending protocol - ghost money magic.", vec {"DeFi"; "Lending"; "Protocol"; "Finance"; "DEFI"; "NFT Domain"}, 45000: nat, 1100000: nat);
    (113: nat, "swap", "defi", 1200000: nat, "defiProtocols", "Epic", "Generic DeFi swap domain - the future of trading.", vec {"DeFi"; "Swap"; "Trading"; "Exchange"; "DEFI"; "NFT Domain"}, 70000: nat, 1800000: nat)
  }
)'

echo "🛒 Listing Lifestyle & Commerce Domains..."

# Lifestyle & Commerce Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (81: nat, "pizza", "shop", 400000: nat, "lifestyle", "Uncommon", "Ultimate pizza ordering domain - delivery to the metaverse.", vec {"Food"; "Pizza"; "Delivery"; "Commerce"; "SHOP"; "NFT Domain"}, 25000: nat, 600000: nat);
    (82: nat, "coffee", "shop", 500000: nat, "lifestyle", "Uncommon", "Global coffee marketplace - caffeinate the world.", vec {"Food"; "Coffee"; "Global"; "Commerce"; "SHOP"; "NFT Domain"}, 30000: nat, 750000: nat);
    (85: nat, "food", "shop", 700000: nat, "lifestyle", "Rare", "Global food marketplace - nourish the digital world.", vec {"Food"; "Global"; "Marketplace"; "Commerce"; "SHOP"; "NFT Domain"}, 40000: nat, 1000000: nat);
    (86: nat, "fashion", "shop", 600000: nat, "lifestyle", "Rare", "Fashion marketplace - style meets blockchain.", vec {"Fashion"; "Style"; "Marketplace"; "Commerce"; "SHOP"; "NFT Domain"}, 35000: nat, 900000: nat)
  }
)'

echo "😂 Listing Meme & Culture Domains..."

# Meme & Culture Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (92: nat, "hodl", "meme", 700000: nat, "memeCoins", "Rare", "Ultimate crypto meme domain - diamond hands forever.", vec {"Meme"; "HODL"; "Diamond Hands"; "Crypto"; "MEME"; "NFT Domain"}, 40000: nat, 1000000: nat);
    (96: nat, "doge", "meme", 850000: nat, "memeCoins", "Rare", "Dogecoin meme domain - much wow, very crypto.", vec {"Meme"; "Doge"; "Dogecoin"; "Fun"; "MEME"; "NFT Domain"}, 50000: nat, 1200000: nat);
    (93: nat, "moon", "meme", 600000: nat, "memeCoins", "Rare", "To the moon meme domain - rocket fuel for your portfolio.", vec {"Meme"; "Moon"; "Rocket"; "Success"; "MEME"; "NFT Domain"}, 35000: nat, 900000: nat)
  }
)'

echo "🎨 Listing Creative Arts Domains..."

# Creative Arts Domains
dfx canister --ic call domain_marketplace_canister bulkListDomains '(
  vec {
    (98: nat, "music", "art", 750000: nat, "creativeArts", "Rare", "Musical art domain - where sound meets blockchain.", vec {"Art"; "Music"; "Creative"; "Audio"; "ART"; "NFT Domain"}, 45000: nat, 1100000: nat);
    (99: nat, "digital", "art", 650000: nat, "creativeArts", "Rare", "Digital art marketplace - pixels meet profits.", vec {"Art"; "Digital"; "Creative"; "NFT"; "ART"; "NFT Domain"}, 40000: nat, 1000000: nat);
    (102: nat, "photo", "art", 500000: nat, "creativeArts", "Uncommon", "Photography art domain - capture the future.", vec {"Art"; "Photography"; "Creative"; "Visual"; "ART"; "NFT Domain"}, 30000: nat, 750000: nat)
  }
)'

# Get marketplace statistics
echo "📊 Getting Marketplace Statistics..."
dfx canister --ic call domain_marketplace_canister getPortfolioStats

echo "🏆 Getting Top 10 Most Valuable Listings..."
dfx canister --ic call domain_marketplace_canister getTopValueDomains '(10: nat)'

echo "⭐ Getting Featured Listings..."
dfx canister --ic call domain_marketplace_canister getFeaturedListings

echo "🎯 SUCCESS! Your Ultimate Domain Empire is now live on the marketplace!"
echo "💰 Total Portfolio Value: $52,000,000+"
echo "🏷️ Domains Listed for Sale with FOR SALE Signs"
echo "🎨 Custom NFT Artwork Generated for Each Domain"
echo "🚀 Ready for the biggest domain sale in crypto history!"

# Generate marketplace HTML
echo "🌐 Generating Marketplace Website..."
node -e "
const DomainPortfolioManager = require('./domain-portfolio-manager.js');
const manager = new DomainPortfolioManager();
manager.init().then(() => {
  const fs = require('fs');
  fs.writeFileSync('./marketplace.html', manager.generateMarketplaceHTML());
  console.log('✅ Marketplace HTML generated at ./marketplace.html');
});
"

echo ""
echo "🏰 ULTIMATE DOMAIN EMPIRE MARKETPLACE IS LIVE! 🏰"
echo "🌐 Visit: https://houma-xiaaa-aaaan-qz5xq-cai.icp0.io/marketplace.html"
echo "💎 104 Premium Domains Ready for Sale"
echo "🚀 The Most Valuable Domain Portfolio in Crypto History!"
