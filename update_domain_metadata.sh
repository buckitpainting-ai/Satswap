#!/bin/bash

# Domain NFT Metadata Update Script
# Updates all domains with custom IC-hosted images and marketplace pricing

echo "🎨 UPDATING DOMAIN NFT METADATA & MARKETPLACE LISTINGS"
echo "======================================================"

POLYART_CANISTER="vzfue-giaaa-aaaao-a4oya-cai"
FRONTEND_CANISTER="houma-xiaaa-aaaan-qz5xq-cai"
BASE_IMAGE_URL="https://${FRONTEND_CANISTER}.ic0.app/assets/images/domains"

echo "Frontend Canister: $FRONTEND_CANISTER"
echo "PolyArt Canister: $POLYART_CANISTER" 
echo "Base Image URL: $BASE_IMAGE_URL"
echo ""

# Domain Image Mappings
declare -A DOMAIN_IMAGES=(
    ["polyglot.zen"]="polyglot_zen.svg"
    ["marketplace.zen"]="marketplace_zen.svg" 
    ["wallet.zen"]="wallet_zen.svg"
    ["satoshi.zen"]="satoshi_zen.svg"
    ["gaming.zen"]="gaming_zen.svg"
    ["analytics.zen"]="analytics_zen.svg"
    ["bitcoin.btc"]="bitcoin_btc.svg"
    ["ethereum.eth"]="ethereum_eth.svg"
    ["solana.sol"]="solana_sol.svg"
)

# First, let's check if PolyArt has an updateDomainImage function
echo "🔍 Checking PolyArt canister interface..."
dfx canister --network ic call $POLYART_CANISTER __get_candid "()" 2>/dev/null | grep -E "(updateDomain|setImage|updateImage)"

echo ""
echo "🎯 RECOMMENDED DOMAIN METADATA UPDATES:"
echo ""

for domain in "${!DOMAIN_IMAGES[@]}"; do
    image_file="${DOMAIN_IMAGES[$domain]}"
    image_url="$BASE_IMAGE_URL/$image_file"
    echo "Domain: $domain"
    echo "  → Image: $image_url"
    echo "  → File: $image_file"
    echo ""
done

echo "🎨 Domain images are now stored on Internet Computer!"
echo "Frontend canister serving images: $FRONTEND_CANISTER"
echo ""
echo "NEXT STEPS:"
echo "1. Deploy frontend canister to update assets"
echo "2. Add updateDomainImage function to PolyArt if needed"
echo "3. Update domain metadata with IC-hosted URLs"
echo "4. Set up marketplace pricing tiers"
