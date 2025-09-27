#!/bin/bash

# NEXUS Ecosystem Deployment Script
# Deploys all canisters and components for the Bitcoin L2 ecosystem
# Date: 2025-09-08

set -e

echo "🏗️  NEXUS ECOSYSTEM DEPLOYMENT"
echo "============================="

# Configuration
NETWORK=${1:-local}
echo "📡 Network: $NETWORK"

# Phase 1: Core Infrastructure
echo "🏗️  Phase 1: Core Infrastructure Deployment"

echo "  📦 Deploying SYN Token Canister..."
cd src/syn_token_canister
dfx deploy --network $NETWORK syn_token_canister
SYN_CANISTER_ID=$(dfx canister --network $NETWORK id syn_token_canister)
echo "  ✅ SYN Token deployed: $SYN_CANISTER_ID"

echo "  🚀 Deploying NEXUS ICO Canister..."
cd ../nexus_ai_ico
dfx deploy --network $NETWORK nexus_ai_ico
NEXUS_CANISTER_ID=$(dfx canister --network $NETWORK id nexus_ai_ico)
echo "  ✅ NEXUS ICO deployed: $NEXUS_CANISTER_ID"

echo "  🤖 Deploying NEXUS AI Assistant..."
cd ../nexus_ai_assistant
dfx deploy --network $NETWORK nexus_ai_assistant
AI_CANISTER_ID=$(dfx canister --network $NETWORK id nexus_ai_assistant)
echo "  ✅ NEXUS AI deployed: $AI_CANISTER_ID"

# Phase 2: Chain-Key Infrastructure
echo "🌉 Phase 2: Chain-Key Infrastructure"

echo "  🔗 Deploying Chain-Key Manager..."
cd ../nexus_chainkey_manager
dfx deploy --network $NETWORK nexus_chainkey_manager
echo "  ✅ Chain-Key Manager deployed"

echo "  🔄 Deploying Token Indexer..."
cd ../universal_token_indexer
dfx deploy --network $NETWORK universal_token_indexer
echo "  ✅ Token Indexer deployed"

# Phase 3: Trading Infrastructure
echo "💱 Phase 3: Trading Infrastructure"

echo "  ⚡ Deploying ZenSwap Orchestrator..."
cd ../zenswap_orchestrator
dfx deploy --network $NETWORK zenswap_orchestrator
echo "  ✅ ZenSwap Orchestrator deployed"

echo "  📊 Deploying Portfolio Tracker..."
cd ../portfolio_tracker
dfx deploy --network $NETWORK portfolio_tracker
echo "  ✅ Portfolio Tracker deployed"

# Phase 4: Advanced Features
echo "🎯 Phase 4: Advanced Features"

echo "  🎨 Deploying NFT Marketplace..."
cd ../nft_marketplace
dfx deploy --network $NETWORK nft_marketplace
echo "  ✅ NFT Marketplace deployed"

echo "  🏆 Deploying Achievement System..."
cd ../achievement_system
dfx deploy --network $NETWORK achievement_system
echo "  ✅ Achievement System deployed"

# Phase 5: Frontend & Analytics
echo "🌐 Phase 5: Frontend & Analytics"

echo "  🎨 Deploying Frontend Canister..."
cd ../poly_frontend_canister
npm install
npm run build
dfx deploy --network $NETWORK poly_frontend_canister
FRONTEND_CANISTER_ID=$(dfx canister --network $NETWORK id poly_frontend_canister)
echo "  ✅ Frontend deployed: $FRONTEND_CANISTER_ID"

echo "  📈 Deploying Analytics Dashboard..."
cd ../nexus_analytics
dfx deploy --network $NETWORK nexus_analytics
echo "  ✅ Analytics deployed"

# Phase 6: Testing Framework
echo "🧪 Phase 6: Testing Framework"

echo "  🔬 Deploying Testing Framework..."
cd ../nexus_testing_framework
dfx deploy --network $NETWORK nexus_testing_framework
echo "  ✅ Testing Framework deployed"

# Phase 7: Configuration & Initialization
echo "⚙️  Phase 7: System Configuration"

echo "  🔧 Initializing SYN Token (21M supply)..."
dfx canister --network $NETWORK call $SYN_CANISTER_ID initialize_token '(21000000, "Synapses", "SYN")'

echo "  🚀 Configuring NEXUS ICO phases..."
dfx canister --network $NETWORK call $NEXUS_CANISTER_ID configure_ico_phases

echo "  🤖 Loading AI knowledge base..."
dfx canister --network $NETWORK call $AI_CANISTER_ID load_bitcoin_l2_knowledge

echo "  🌉 Initializing Chain-Key bridges..."
dfx canister --network $NETWORK call nexus_chainkey_manager setup_chain_bridges

echo "🎉 NEXUS ECOSYSTEM DEPLOYMENT COMPLETE!"
echo "======================================"
echo "🔗 Frontend URL: https://$FRONTEND_CANISTER_ID.ic0.app"
echo "💎 SYN Token: $SYN_CANISTER_ID"
echo "🚀 NEXUS ICO: $NEXUS_CANISTER_ID"
echo "🤖 AI Assistant: $AI_CANISTER_ID"
echo "✅ All systems operational and ready for testing!"
