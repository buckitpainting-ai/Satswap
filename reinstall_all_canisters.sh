#!/bin/bash

echo "🚀 Starting mainnet canister reinstallation..."
echo "⚠️  This will destroy all existing canister data and install fresh WASM modules"
echo ""

# List of all 25 canisters to reinstall
CANISTERS=(
    "PolyArt"
    "Zenlaunch" 
    "Zenswap"
    "ai_canister"
    "analytics_canister"
    "ckbtc_ledger"
    "ckdoge_ledger"
    "cketh_ledger"
    "ckltc_ledger"
    "cksol_ledger"
    "ckusdc_ledger"
    "crosschain_indexer_canister"
    "dognx_mining_ledger"
    "funnai_token_canister"
    "jackpot_nest"
    "ltcnx_mining_ledger"
    "poly_frontend_canister"
    "poly_token_canister"
    "poly_wallet_canister"
    "polyflow"
    "polyglot_bitcoin_canister"
    "token_indexer_canister"
    "website_builder_canister"
    "wisemangovern_canister"
    "zenslots"
)

SUCCESS_COUNT=0
FAILED_CANISTERS=()

echo "📦 Building all canisters first..."
dfx build --network ic
BUILD_EXIT_CODE=$?

if [ $BUILD_EXIT_CODE -ne 0 ]; then
    echo "❌ Build failed! Exiting..."
    exit 1
fi

echo "✅ Build successful! Starting individual canister reinstallation..."
echo ""

# Reinstall each canister individually
for canister in "${CANISTERS[@]}"; do
    echo "🔄 Reinstalling $canister..."
    
    # Attempt to reinstall the canister
    if dfx canister install --network ic --mode reinstall "$canister"; then
        echo "✅ $canister reinstalled successfully"
        ((SUCCESS_COUNT++))
    else
        echo "❌ Failed to reinstall $canister"
        FAILED_CANISTERS+=("$canister")
    fi
    echo ""
done

echo "=========================================="
echo "🏁 DEPLOYMENT SUMMARY"
echo "=========================================="
echo "✅ Successfully reinstalled: $SUCCESS_COUNT/25 canisters"

if [ ${#FAILED_CANISTERS[@]} -gt 0 ]; then
    echo "❌ Failed canisters:"
    for failed in "${FAILED_CANISTERS[@]}"; do
        echo "   - $failed"
    done
    echo ""
    echo "💡 You can retry failed canisters individually with:"
    echo "   dfx canister install --network ic --mode reinstall <canister_name>"
else
    echo "🎉 All canisters reinstalled successfully!"
    echo ""
    echo "🔍 Next steps:"
    echo "1. Verify new WASM module IDs have changed"
    echo "2. Test domain routing functionality" 
    echo "3. Run domain minting script"
fi

echo "=========================================="