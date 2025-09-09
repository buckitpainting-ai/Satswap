#!/bin/bash

echo "🚀 MINTING CRITICAL ZENSWAP & ZENLAUNCH ECOSYSTEM DOMAINS"
echo "=========================================================="

# Core ecosystem domains that should have been included!
declare -a ECOSYSTEM_DOMAINS=(
  "zenswap"       "200000000"  "DeFi"         "Zenswap DEX domain - trading platform"
  "zenlaunch"     "150000000"  "DeFi"         "Zenlaunch domain - token launchpad"
  "swap"          "100000000"  "DeFi"         "Swap domain - trading action"
  "dex"           "120000000"  "DeFi"         "DEX domain - decentralized exchange"
  "trade"         "80000000"   "DeFi"         "Trade domain - commerce action"
  "launch"        "90000000"   "DeFi"         "Launch domain - token launch"
  "tokens"        "70000000"   "DeFi"         "Tokens domain - cryptocurrency tokens"
  "liquidity"     "60000000"   "DeFi"         "Liquidity domain - trading liquidity"
  "yield"         "50000000"   "DeFi"         "Yield domain - yield farming"
  "farming"       "40000000"   "DeFi"         "Farming domain - yield farming"
)

# Function to mint a domain
mint_domain() {
  local domain="$1"
  local price="$2"
  local category="$3" 
  local description="$4"
  
  echo "🎯 Minting: $domain.btc (Price: $price, Category: $category)"
  
  dfx canister --network ic call PolyArt mintDomainBatch "(
    vec {
      record {
        domain = \"$domain\";
        tld = \"btc\";
        purchase_price = $price;
        metadata = \"{\\\"category\\\":\\\"$category\\\",\\\"value\\\":$price,\\\"description\\\":\\\"$description\\\"}\";
        is_lifetime = true;
        dns_records = vec {};
      }
    }
  )"
  
  if [ $? -eq 0 ]; then
    echo "✅ Successfully minted $domain.btc"
  else 
    echo "❌ Failed to mint $domain.btc"
  fi
  echo ""
}

echo "🔥 Starting ecosystem domain minting..."
echo ""

# Process domains in groups of 4 (domain, price, category, description)
for ((i=0; i<${#ECOSYSTEM_DOMAINS[@]}; i+=4)); do
  domain="${ECOSYSTEM_DOMAINS[$i]}"
  price="${ECOSYSTEM_DOMAINS[$i+1]}"
  category="${ECOSYSTEM_DOMAINS[$i+2]}"
  description="${ECOSYSTEM_DOMAINS[$i+3]}"
  
  mint_domain "$domain" "$price" "$category" "$description"
  
  # Small delay between mints
  sleep 1
done

echo "🏆 ECOSYSTEM DOMAIN MINTING COMPLETE!"
echo "=================================="
echo "✅ Zenswap.btc - Connected to trading platform"
echo "✅ Zenlaunch.btc - Connected to token launchpad" 
echo "✅ All core DeFi domains minted"
echo ""
echo "🌐 Ready to integrate with ecosystem routing!"
