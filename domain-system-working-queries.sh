#!/bin/bash
# POLYGLOT DOMAIN SYSTEM - WORKING QUERY REFERENCE
# Date: September 6, 2025
# Purpose: All verified working queries for the Polyglot domain system

echo "🌐 POLYGLOT DOMAIN SYSTEM - VERIFIED WORKING QUERIES"
echo "===================================================="
echo ""

echo "📊 BASIC DOMAIN STATISTICS"
echo "============================"
echo ""

echo "1. Total domains owned by builder_v2:"
echo "dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query balanceOf '(principal \"u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae\")'"
echo ""

echo "2. Get all domain NFTs owned by builder_v2:"
echo "dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query getTokensOf '(principal \"u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae\")'"
echo ""

echo "🔍 SPECIFIC DOMAIN QUERIES"
echo "=========================="
echo ""

echo "3. Check if specific domain exists in collection:"
echo "# Replace TOKEN_ID with actual NFT token ID"
echo "dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query ownerOf '(TOKEN_ID)'"
echo ""

echo "4. Get domain metadata by token ID:"
echo "dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query tokenMetadata '(TOKEN_ID)'"
echo ""

echo "📝 DOMAIN REGISTRY QUERIES"
echo "=========================="
echo ""

echo "5. Check domain registry (if separate registry exists):"
echo "# Look for registry canister in deployment"
echo "# dfx canister --network ic call [REGISTRY_CANISTER_ID] --query getDomain '(\"saylor.btc\")'"
echo ""

echo "🎯 CELEBRITY DOMAIN SPECIFIC CHECKS"
echo "==================================="
echo ""

CELEBRITY_DOMAINS=(
    "saylor.btc"
    "dorsey.btc" 
    "buffett.btc"
    "satoshi.btc"
    "thiel.btc"
    "vitalik.btc"
    "gates.btc"
    "bezos.btc"
    "wozniak.btc"
    "musk.btc"
)

echo "6. Search for celebrity domains in owned tokens:"
echo "# First get all tokens, then search for specific domains"
echo "TOKENS=\$(dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query getTokensOf '(principal \"u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae\")')"
echo ""

echo "7. Check each celebrity domain in metadata:"
for domain in "${CELEBRITY_DOMAINS[@]}"; do
    echo "# Search for $domain in token metadata"
    echo "# dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query tokenMetadata '([TOKEN_ID])' | grep '$domain'"
done
echo ""

echo "🚀 CANISTER INFORMATION"
echo "======================="
echo ""
echo "Main Frontend Canister: houma-xiaaa-aaaan-qz5xq-cai"
echo "PolyArt Reference: vzfue-giaaa-aaaao-a4oya-cai (alternative)"
echo "Builder_v2 Principal: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
echo ""

echo "💡 USAGE NOTES"
echo "==============="
echo ""
echo "✅ VERIFIED WORKING: balanceOf, getTokensOf, ownerOf, tokenMetadata"
echo "❌ NOT WORKING: getDomainOwner, getDomainsOwnedBy (these don't exist)"
echo "🎯 APPROACH: Domains are NFTs, use NFT functions to check ownership"
echo "📋 STRATEGY: Get all tokens → filter by domain name in metadata"
echo ""

echo "🔧 QUICK CHECK SCRIPT"
echo "====================="
echo ""
cat << 'SCRIPT_END'
# Quick celebrity domain check:
echo "Getting all domains owned by builder_v2..."
DOMAINS=$(dfx canister --network ic call houma-xiaaa-aaaan-qz5xq-cai --query getTokensOf '(principal "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae")')
echo "Total domains: $(echo $DOMAINS | wc -w)"
echo ""
echo "Now manually check metadata for celebrity domains..."
SCRIPT_END

echo ""
echo "📁 Save this file as reference for all future domain queries!"
