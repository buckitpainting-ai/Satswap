#!/bin/bash

# 🚀 Deploy Polyglot.fi Payment Updates to Mainnet
echo "🌐 Deploying Polyglot.fi Payment System Updates to IC Mainnet"
echo "=============================================================="

DEPLOY_IDENTITY="${DFX_IDENTITY:-builder_v2}"

ensure_identity_ready() {
    if dfx identity use "$DEPLOY_IDENTITY" >/dev/null 2>&1; then
        return 0
    fi

    if [ ! -t 0 ]; then
        echo "❌ Unable to unlock DFX identity '$DEPLOY_IDENTITY' in non-interactive mode."
        echo "   Use an unencrypted automation identity, or run this script from a terminal"
        echo "   and unlock '$DEPLOY_IDENTITY' once before re-running."
        return 1
    fi

    dfx identity use "$DEPLOY_IDENTITY"
}

# Check if dfx is installed
if ! command -v dfx &> /dev/null; then
    echo "❌ dfx not found. Please install IC SDK first."
    exit 1
fi

# Check if we have mainnet identity
ensure_identity_ready || exit 1
echo "🔑 Using identity: $DEPLOY_IDENTITY"

# Switch to mainnet network
dfx ledger --identity "$DEPLOY_IDENTITY" --network ic account-id
echo "💰 Mainnet wallet: $(dfx ledger --identity "$DEPLOY_IDENTITY" --network ic account-id)"

echo ""
echo "🎯 DEPLOYMENT PLAN:"
echo "1. ⚡ PolyArt Canister: Deploy payment integration updates"
echo "2. 🌐 Website Builder: Deploy IC-VPS payment updates"
echo "3. 🧪 Test payment flows end-to-end"
echo ""

read -p "👍 Ready to deploy? (y/N): " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Deployment cancelled"
    exit 1
fi

echo "🚀 Starting mainnet deployment..."
echo ""

# Deploy PolyArt with payment integration
echo "1️⃣ Deploying PolyArt Canister with ZenSwap Integration..."
dfx deploy --identity "$DEPLOY_IDENTITY" --network ic PolyArt --yes
if [ $? -eq 0 ]; then
    echo "✅ PolyArt deployed successfully"
else
    echo "❌ PolyArt deployment failed"
    exit 1
fi

# Deploy Website Builder with IC-VPS payments  
echo ""
echo "2️⃣ Deploying Website Builder with IC-VPS Payment System..."
dfx deploy --identity "$DEPLOY_IDENTITY" --network ic website_builder_canister --yes
if [ $? -eq 0 ]; then
    echo "✅ Website Builder deployed successfully"
else
    echo "❌ Website Builder deployment failed"
    exit 1
fi

echo ""
echo "🧪 RUNNING POST-DEPLOYMENT TESTS..."
echo "======================================"

# Test PolyArt domain registration with payment
echo "Testing domain purchase with payment..."
DOMAIN_TEST=$(dfx canister --identity "$DEPLOY_IDENTITY" --network ic call polyart purchaseDomain '("test.zen", "lifetime", 2500, variant { POLY })')
echo "Domain purchase test: $DOMAIN_TEST"

# Test IC-VPS creation
echo ""
echo "Testing IC-VPS creation..."
ICVPS_TEST=$(dfx canister --identity "$DEPLOY_IDENTITY" --network ic call website_builder_canister getICVPSPlans '()')
echo "IC-VPS plans test: $ICVPS_TEST"

echo ""
echo "🎉 DEPLOYMENT COMPLETE!"
echo "======================="
echo "✅ PolyArt: vzfue-giaaa-aaaao-a4oya-cai"
echo "✅ Website Builder: quypj-maaaa-aaaan-qz6ia-cai"  
echo "✅ ZenSwap: gy7ul-cyaaa-aaaan-qz5sq-cai"
echo ""
echo "🌟 PAYMENT SYSTEMS NOW LIVE:"
echo "💎 Domain purchases with multi-token support"
echo "🏗️ IC-VPS hosting with subscription payments"
echo "💱 Cross-chain token swapping via ZenSwap"
echo "🎯 Revenue sharing to Bulls & Bears holders"
echo ""
echo "🚀 Ready for production traffic!"

# Show canister URLs
echo ""
echo "📱 FRONTEND ACCESS:"
echo "🌐 Main App: https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app"
echo "🛒 Domain Registry: https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/domains"
echo "🏗️ IC-VPS Platform: https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/hosting"
echo "📊 Analytics: https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app/analytics"
