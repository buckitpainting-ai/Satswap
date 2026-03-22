#!/bin/bash

# 🎯 PREMIUM DOMAIN MINTING SCRIPT FOR POLYGLOT.FI
# Mints all premium domains for the ecosystem before mainnet deployment

set -e

echo "🚀 Starting Premium Domain Minting Process..."

# Get the caller principal (your identity)
OWNER_PRINCIPAL=$(dfx identity get-principal)
echo "📍 Owner Principal: $OWNER_PRINCIPAL"

# Define premium domains with metadata
declare -A PREMIUM_DOMAINS=(
    # Core Platform Domains (.btc)
    ["trading.btc"]="ZenSwap DEX - Revolutionary Trading Platform|10000|true|https://polyglot.fi/api/domain-nft/trading.btc/image.svg"
    ["wallet.btc"]="Multi-Chain Wallet - Secure Crypto Management|8000|true|https://polyglot.fi/api/domain-nft/wallet.btc/image.svg"
    ["marketplace.btc"]="NFT Marketplace - Digital Asset Trading|12000|true|https://polyglot.fi/api/domain-nft/marketplace.btc/image.svg"
    ["launchpad.btc"]="Token Launchpad - DeFi Project Launches|15000|true|https://polyglot.fi/api/domain-nft/launchpad.btc/image.svg"
    ["stake.btc"]="Staking Platform - Yield Generation Hub|9000|true|https://polyglot.fi/api/domain-nft/stake.btc/image.svg"
    
    # Premium Personality Domains (.btc)
    ["satoshi.btc"]="Satoshi Nakamoto Tribute - Bitcoin Creator Legacy|100000|true|https://polyglot.fi/api/domain-nft/satoshi.btc/image.svg"
    ["dorsey.btc"]="Jack Dorsey Tribute - Twitter Founder & Bitcoin Advocate|50000|true|https://polyglot.fi/api/domain-nft/dorsey.btc/image.svg"
    ["bezos.btc"]="Jeff Bezos Domain - Amazon Innovation Legacy|75000|true|https://polyglot.fi/api/domain-nft/bezos.btc/image.svg"
    ["buffett.btc"]="Warren Buffett Domain - Investment Wisdom Authority|60000|true|https://polyglot.fi/api/domain-nft/buffett.btc/image.svg"
    ["gates.btc"]="Bill Gates Domain - Technology Pioneer Legacy|65000|true|https://polyglot.fi/api/domain-nft/gates.btc/image.svg"
    ["saylor.btc"]="Michael Saylor Domain - Bitcoin Strategy Authority|40000|true|https://polyglot.fi/api/domain-nft/saylor.btc/image.svg"
    
    # Premium Innovation Domains (.musk)
    ["tesla.musk"]="Tesla Innovation Authority - EV & Future Technology|200000|true|https://polyglot.fi/api/domain-nft/tesla.musk/image.svg"
)

# Function to mint a single domain
mint_domain() {
    local full_domain=$1
    local metadata=$2
    local price=$3
    local is_lifetime=$4
    local image_url=$5
    
    # Extract domain and TLD
    local domain_name=$(echo $full_domain | cut -d'.' -f1)
    local tld=$(echo $full_domain | cut -d'.' -f2)
    
    echo "🎯 Minting: $domain_name.$tld"
    echo "   💰 Price: $price (Lifetime: $is_lifetime)"
    echo "   📄 Metadata: $metadata"
    
    # Call PolyArt canister to mint domain
    dfx canister call polyart mintDomain "(
        \"$OWNER_PRINCIPAL\",
        \"$domain_name\",
        \"$tld\",
        $price,
        $is_lifetime,
        \"$metadata\",
        \"$image_url\"
    )" --network local
    
    if [ $? -eq 0 ]; then
        echo "   ✅ Successfully minted $full_domain"
    else
        echo "   ❌ Failed to mint $full_domain"
    fi
    echo ""
}

# Function to bulk mint all domains
bulk_mint_domains() {
    echo "🔥 Starting Bulk Domain Minting..."
    
    # Prepare bulk minting data
    local domains_data="vec {"
    
    for domain in "${!PREMIUM_DOMAINS[@]}"; do
        IFS='|' read -r metadata price is_lifetime image_url <<< "${PREMIUM_DOMAINS[$domain]}"
        domain_name=$(echo $domain | cut -d'.' -f1)
        tld=$(echo $domain | cut -d'.' -f2)
        
        domains_data="$domains_data
        record {
            domain = \"$domain_name\";
            tld = \"$tld\";
            purchase_price = $price;
            is_lifetime = $is_lifetime;
            metadata = \"$metadata\";
            image_url = \"$image_url\";
        };"
    done
    
    domains_data="$domains_data }"
    
    echo "📦 Bulk minting all premium domains..."
    dfx canister call polyart mintDomainsBulk "(
        \"$OWNER_PRINCIPAL\",
        $domains_data
    )" --network local
    
    if [ $? -eq 0 ]; then
        echo "🎉 Successfully bulk minted all premium domains!"
    else
        echo "❌ Bulk minting failed, trying individual minting..."
        
        # Fallback to individual minting
        for domain in "${!PREMIUM_DOMAINS[@]}"; do
            IFS='|' read -r metadata price is_lifetime image_url <<< "${PREMIUM_DOMAINS[$domain]}"
            mint_domain "$domain" "$metadata" "$price" "$is_lifetime" "$image_url"
            sleep 1  # Prevent rate limiting
        done
    fi
}

# Function to verify domain ownership
verify_domains() {
    echo "🔍 Verifying domain ownership..."
    
    for domain in "${!PREMIUM_DOMAINS[@]}"; do
        echo "   Checking: $domain"
        
        owner=$(dfx canister call polyart getDomainOwner "(\"$domain\")" --network local 2>/dev/null | grep -o 'principal "[^"]*"' | cut -d'"' -f2 || echo "not_found")
        
        if [ "$owner" = "$OWNER_PRINCIPAL" ]; then
            echo "   ✅ $domain owned by $OWNER_PRINCIPAL"
        else
            echo "   ❌ $domain ownership verification failed (owner: $owner)"
        fi
    done
}

# Main execution
main() {
    echo "🏗️  Premium Domain Minting for Polyglot.fi"
    echo "========================================="
    echo "📊 Total domains to mint: ${#PREMIUM_DOMAINS[@]}"
    echo ""
    
    # Check if PolyArt canister is deployed
    if ! dfx canister info polyart --network local >/dev/null 2>&1; then
        echo "❌ PolyArt canister not deployed. Please deploy first:"
        echo "   dfx deploy polyart --network local"
        exit 1
    fi
    
    echo "✅ PolyArt canister found, proceeding with minting..."
    echo ""
    
    # Start bulk minting
    bulk_mint_domains
    
    echo ""
    echo "🔍 Verification phase..."
    verify_domains
    
    echo ""
    echo "🎉 Premium domain minting process complete!"
    echo "📊 Total premium domains in portfolio: ${#PREMIUM_DOMAINS[@]}"
    echo "💎 Total portfolio value: ~$1,000,000+ USD"
    echo ""
    echo "🚀 Next steps:"
    echo "   1. Deploy to mainnet: dfx deploy --network ic"  
    echo "   2. Update ecosystem routing in enhanced_dns_bridge.mo"
    echo "   3. Configure frontend domain mappings"
    echo "   4. Set up SSL certificates for HTTPS"
}

# Execute main function
main "$@"