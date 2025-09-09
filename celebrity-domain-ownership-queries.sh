#!/bin/bash
# Celebrity Domain Ownership Query Instructions
# Date: September 6, 2025
# Purpose: Check which celebrity tribute domains are owned by builder_v2

echo "🏆 CELEBRITY DOMAIN OWNERSHIP VERIFICATION"
echo "=========================================="
echo ""

echo "📋 Step 1: Check ALL domains owned by builder_v2"
echo "dfx canister call PolyArt getDomainsOwnedBy '(\"builder_v2\")'"
echo ""

echo "🔍 Step 2: Check individual celebrity domain ownership"
echo "-----------------------------------------------------"

# Celebrity Domain List for Bitcoin L2 Tribute
CELEBRITY_DOMAINS=(
    "saylor.btc"     # Main Bitcoin L2 hub - Michael Saylor tribute
    "dorsey.btc"     # Streaming Bitcoin Economy - Jack Dorsey tribute  
    "buffett.btc"    # Prediction-Powered Finance - Warren Buffett tribute
    "satoshi.btc"    # Bitcoin Archaeology - Satoshi Nakamoto tribute
    "thiel.btc"      # Quantum-Resistant Security - Peter Thiel tribute
    "vitalik.btc"    # Cross-Reality Integration - Vitalik Buterin tribute
    "gates.btc"      # Carbon-Negative Bitcoin - Bill Gates tribute
    "bezos.btc"      # Time-Locked Contracts - Jeff Bezos tribute
    "wozniak.btc"    # Bitcoin L2 Architecture - Steve Wozniak tribute
    "musk.btc"       # Bitcoin L2 Demo - Elon Musk tribute
)

echo "Individual domain ownership queries:"
echo ""
for domain in "${CELEBRITY_DOMAINS[@]}"; do
    echo "# Check ownership of $domain"
    echo "dfx canister call PolyArt getDomainOwner '(\"$domain\")'"
    echo ""
done

echo "🌐 Step 3: Check DNS records (if domains exist)"
echo "-----------------------------------------------"
echo "Example DNS record check:"
echo "dfx canister call PolyArt getDNSRecords '(\"saylor.btc\")'"
echo ""

echo "📊 Step 4: Batch ownership check script"
echo "---------------------------------------"
cat << 'EOF'
# Run this to check all celebrity domains at once:
for domain in saylor.btc dorsey.btc buffett.btc satoshi.btc thiel.btc vitalik.btc gates.btc bezos.btc wozniak.btc musk.btc; do
    echo "Checking $domain..."
    dfx canister call PolyArt getDomainOwner "(\"$domain\")"
    echo ""
done
EOF

echo ""
echo "🎯 EXPECTED RESULTS:"
echo "==================="
echo "✅ Owned by builder_v2 = Ready to deploy"
echo "❌ Not found/Error = Need to mint/register"
echo "⚠️  Owned by someone else = Need alternative strategy"
echo ""
echo "💡 TIP: Run the batch check script to quickly see all ownership status!"
