#!/bin/bash

# LEGENDARY $2+ BILLION DOMAIN EMPIRE DEPLOYMENT & MINT
# Single execution script for ultimate domain domination

echo "🚀 INITIATING LEGENDARY DOMAIN EMPIRE DEPLOYMENT 🚀"
echo "💎 Building $2+ Billion Premium Domain Portfolio..."
echo "==============================================="

# Build everything first
echo "🔨 Building all canisters with epic marketplace updates..."
dfx build --network ic

if [ $? -ne 0 ]; then
    echo "❌ Build failed! Fix errors before deployment."
    exit 1
fi

echo "✅ Build successful! All systems ready for legendary deployment."
echo ""

# Deploy everything to mainnet
echo "🌐 Deploying to Internet Computer mainnet..."
dfx deploy --network ic

if [ $? -ne 0 ]; then
    echo "❌ Deployment failed! Check network and try again."
    exit 1
fi

echo "✅ All canisters deployed successfully!"
echo ""

# Get the massive domain minter canister ID
MINTER_ID=$(dfx canister --network ic id massive_domain_minter)
echo "🎯 Massive Domain Minter deployed at: $MINTER_ID"
echo ""

# Execute the LEGENDARY ULTIMATE MINT
echo "🔥 EXECUTING LEGENDARY ULTIMATE DOMAIN MINT 🔥"
echo "💰 Minting $2+ BILLION worth of premium domains..."
echo "📊 Categories: Tech Giants, Finance, Entertainment, Luxury, Geographic, Sports, Crypto, Industry"
echo ""

# Call the ultimate mint function
echo "⚡ Initiating ultimate legendary mint..."
dfx canister --network ic call massive_domain_minter executeUltimateLegendaryMint

if [ $? -eq 0 ]; then
    echo ""
    echo "🎊 LEGENDARY DOMAIN EMPIRE MINT COMPLETE! 🎊"
    echo "==============================================="
    echo "💎 Your $2+ BILLION domain portfolio is now LIVE!"
    echo "🌍 Premium domains across all major categories minted"
    echo "🏪 All domains automatically listed FOR SALE in marketplace"
    echo "📈 Epic marketplace ready for legendary profits!"
    echo ""
    
    # Show portfolio stats
    echo "📊 Getting final portfolio statistics..."
    dfx canister --network ic call massive_domain_minter getPortfolioStats
    
    echo ""
    echo "🚀 DEPLOYMENT & MINT SUCCESS! 🚀"
    echo "Visit your marketplace to see the legendary domain empire!"
    
else
    echo "❌ Mint execution failed! Check canister logs."
    echo "Canisters are deployed but mint needs to be retried."
    exit 1
fi

echo ""
echo "🏆 LEGENDARY DOMAIN EMPIRE IS LIVE! 🏆"
echo "💰 $2+ BILLION in premium domains ready for trading"
echo "🎯 Single deployment, single mint - MAXIMUM EFFICIENCY!"
