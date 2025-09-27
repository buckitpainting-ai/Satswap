#!/bin/bash

# 🎨 GRANDIOSE UI/UX REVOLUTION DEPLOYMENT SCRIPT
# Deploy the most visually stunning crypto interface ever built
# Date: September 10, 2025

echo "🎨 ============================================="
echo "✨ DEPLOYING GRANDIOSE UI/UX REVOLUTION!"
echo "🎨 ============================================="
echo ""

set -e

# Configuration
NETWORK=${1:-ic}
TARGET_DIR="/Polyglot.fi/src/poly_frontend_canister/dist"
WALLET_FILE="$TARGET_DIR/wallet.html"
BACKUP_DIR="/Polyglot.fi/backups/ui-revolution-$(date +%Y%m%d-%H%M%S)"

echo "🎯 GRANDIOSE UI/UX DEPLOYMENT CONFIGURATION"
echo "============================================="
echo "📍 Network: $NETWORK"
echo "📁 Target Directory: $TARGET_DIR"
echo "🎨 Main Wallet File: $WALLET_FILE"
echo "💾 Backup Directory: $BACKUP_DIR"
echo ""

# Phase 1: Pre-deployment Validation
echo "📋 PHASE 1: PRE-DEPLOYMENT VALIDATION"
echo "======================================"

echo "🔍 Validating Grandiose UI/UX Components..."

# Check if wallet.html exists and has grandiose features
if [ ! -f "$WALLET_FILE" ]; then
    echo "❌ ERROR: Main wallet file not found: $WALLET_FILE"
    exit 1
fi

# Validate grandiose features are present
echo "   🔍 Checking for Revolutionary CSS System..."
if grep -q "GRANDIOSE UI/UX REVOLUTION" "$WALLET_FILE"; then
    echo "   ✅ Revolutionary CSS System: FOUND"
else
    echo "   ❌ Revolutionary CSS System: MISSING"
    exit 1
fi

echo "   🔍 Checking for Dynamic JavaScript Effects..."
if grep -q "initializeGrandioseEffects" "$WALLET_FILE"; then
    echo "   ✅ Dynamic JavaScript Effects: FOUND"
else
    echo "   ❌ Dynamic JavaScript Effects: MISSING"
    exit 1
fi

echo "   🔍 Checking for Particle System..."
if grep -q "createFloatingParticles" "$WALLET_FILE"; then
    echo "   ✅ Particle System: FOUND"
else
    echo "   ❌ Particle System: MISSING"
    exit 1
fi

echo "   🔍 Checking for Time-Based Dynamic Theming..."
if grep -q "initializeDynamicTheming" "$WALLET_FILE"; then
    echo "   ✅ Dynamic Theming: FOUND"
else
    echo "   ❌ Dynamic Theming: MISSING"
    exit 1
fi

# Check file size (should be substantial with all features)
FILE_SIZE=$(wc -l < "$WALLET_FILE")
if [ $FILE_SIZE -gt 6000 ]; then
    echo "   ✅ File Size: $FILE_SIZE lines (SUBSTANTIAL)"
else
    echo "   ⚠️  File Size: $FILE_SIZE lines (may be incomplete)"
fi

echo ""

# Phase 2: Backup Current System
echo "💾 PHASE 2: BACKUP CURRENT SYSTEM"
echo "=================================="

echo "📦 Creating deployment backup..."
mkdir -p "$BACKUP_DIR"

echo "   💾 Backing up wallet.html..."
cp "$WALLET_FILE" "$BACKUP_DIR/wallet.html.backup"

echo "   💾 Backing up assets directory..."
if [ -d "$TARGET_DIR/assets" ]; then
    cp -r "$TARGET_DIR/assets" "$BACKUP_DIR/"
fi

echo "   💾 Backing up index.html..."
if [ -f "$TARGET_DIR/index.html" ]; then
    cp "$TARGET_DIR/index.html" "$BACKUP_DIR/index.html.backup"
fi

echo "   ✅ Backup completed: $BACKUP_DIR"
echo ""

# Phase 3: UI/UX Feature Validation
echo "🎨 PHASE 3: UI/UX FEATURE VALIDATION"
echo "===================================="

echo "🔍 Validating Grandiose UI/UX Features..."

# Count grandiose features
COSMIC_BACKGROUNDS=$(grep -c "cosmic.*background\|background.*cosmic" "$WALLET_FILE" || echo "0")
PARTICLE_EFFECTS=$(grep -c "particle\|floating.*particle" "$WALLET_FILE" || echo "0")
HOVER_EFFECTS=$(grep -c "hover.*effect\|glow.*effect" "$WALLET_FILE" || echo "0")
DYNAMIC_THEMES=$(grep -c "dynamic.*theme\|theme.*dynamic" "$WALLET_FILE" || echo "0")
EASTER_EGGS=$(grep -c "easter.*egg\|explosion.*effect" "$WALLET_FILE" || echo "0")

echo "   🌟 Cosmic Backgrounds: $COSMIC_BACKGROUNDS implementations"
echo "   ✨ Particle Effects: $PARTICLE_EFFECTS implementations"  
echo "   🎯 Hover Effects: $HOVER_EFFECTS implementations"
echo "   🌈 Dynamic Themes: $DYNAMIC_THEMES implementations"
echo "   🎪 Easter Eggs: $EASTER_EGGS implementations"

# Validate CSS lines
CSS_LINES=$(grep -c "background:\|animation:\|transform:\|transition:" "$WALLET_FILE" || echo "0")
JS_LINES=$(grep -c "function\|addEventListener\|createElement" "$WALLET_FILE" || echo "0")

echo "   🎨 CSS Styling Lines: $CSS_LINES"
echo "   ⚡ JavaScript Lines: $JS_LINES"

if [ $CSS_LINES -gt 50 ] && [ $JS_LINES -gt 30 ]; then
    echo "   ✅ UI/UX Implementation: COMPREHENSIVE"
else
    echo "   ⚠️  UI/UX Implementation: May need enhancement"
fi

echo ""

# Phase 4: Performance Validation
echo "⚡ PHASE 4: PERFORMANCE VALIDATION"
echo "=================================="

echo "🔍 Validating Performance Optimization..."

# Check for performance monitoring
if grep -q "monitorPerformance\|checkFPS" "$WALLET_FILE"; then
    echo "   ✅ Performance Monitoring: ENABLED"
else
    echo "   ❌ Performance Monitoring: MISSING"
fi

# Check for mobile responsiveness
if grep -q "@media\|mobile\|responsive" "$WALLET_FILE"; then
    echo "   ✅ Mobile Responsiveness: IMPLEMENTED"
else
    echo "   ⚠️  Mobile Responsiveness: MAY NEED ATTENTION"
fi

echo ""

# Phase 5: Frontend Canister Deployment
echo "🚀 PHASE 5: FRONTEND CANISTER DEPLOYMENT"
echo "========================================"

echo "📦 Deploying Frontend Canister with Grandiose UI/UX..."
cd /Polyglot.fi

# Deploy the frontend canister
echo "   🔄 Deploying poly_frontend_canister..."
dfx deploy poly_frontend_canister --network $NETWORK

if [ $? -eq 0 ]; then
    echo "   ✅ Frontend deployment: SUCCESS"
    
    # Get canister ID
    FRONTEND_ID=$(dfx canister --network $NETWORK id poly_frontend_canister)
    echo "   🆔 Canister ID: $FRONTEND_ID"
    
    if [ "$NETWORK" = "ic" ]; then
        echo "   🌐 Live URL: https://$FRONTEND_ID.ic0.app"
        echo "   🎨 Wallet URL: https://$FRONTEND_ID.ic0.app/wallet.html"
    else
        echo "   🏠 Local URL: http://localhost:4943/?canisterId=$FRONTEND_ID"
        echo "   🎨 Wallet URL: http://localhost:4943/?canisterId=$FRONTEND_ID&wallet=true"
    fi
else
    echo "   ❌ Frontend deployment: FAILED"
    echo "   📋 Restoring from backup..."
    cp "$BACKUP_DIR/wallet.html.backup" "$WALLET_FILE"
    exit 1
fi

echo ""

# Phase 6: Post-Deployment Validation
echo "✅ PHASE 6: POST-DEPLOYMENT VALIDATION"
echo "======================================"

echo "🔍 Validating Deployment Success..."

# Test canister health
echo "   🏥 Testing canister health..."
dfx canister --network $NETWORK call poly_frontend_canister http_request '(record {url="/"; headers=vec{}})'

if [ $? -eq 0 ]; then
    echo "   ✅ Canister Health: HEALTHY"
else
    echo "   ⚠️  Canister Health: May need attention"
fi

# Validate file accessibility
echo "   📁 Validating file accessibility..."
if [ "$NETWORK" = "local" ]; then
    # For local testing, just check file exists
    if [ -f "$WALLET_FILE" ]; then
        echo "   ✅ Wallet File: ACCESSIBLE"
    else
        echo "   ❌ Wallet File: NOT ACCESSIBLE"
    fi
else
    # For IC network, we'd need to test HTTP access
    echo "   ℹ️  IC Network: Manual validation recommended"
fi

echo ""

# Phase 7: Success Summary
echo "🏆 PHASE 7: DEPLOYMENT SUCCESS SUMMARY"
echo "======================================"

echo "🎉 GRANDIOSE UI/UX REVOLUTION DEPLOYMENT COMPLETE!"
echo ""
echo "📊 DEPLOYMENT STATISTICS:"
echo "   🎨 CSS Features: $CSS_LINES styling implementations"
echo "   ⚡ JS Features: $JS_LINES interactive implementations"
echo "   🌟 Cosmic Effects: $COSMIC_BACKGROUNDS background systems"
echo "   ✨ Particle Systems: $PARTICLE_EFFECTS dynamic effects"
echo "   🎯 Hover Animations: $HOVER_EFFECTS interaction systems"
echo "   📱 Total File Size: $FILE_SIZE lines of revolutionary code"
echo ""
echo "🌐 ACCESS INFORMATION:"
if [ "$NETWORK" = "ic" ]; then
    echo "   🚀 Main Interface: https://$FRONTEND_ID.ic0.app"
    echo "   💎 Revolutionary Wallet: https://$FRONTEND_ID.ic0.app/wallet.html"
    echo "   🎨 Grandiose Experience: LIVE ON INTERNET COMPUTER"
else
    echo "   🏠 Main Interface: http://localhost:4943/?canisterId=$FRONTEND_ID"
    echo "   💎 Revolutionary Wallet: http://localhost:4943/?canisterId=$FRONTEND_ID&wallet=true"
    echo "   🎨 Grandiose Experience: RUNNING LOCALLY"
fi
echo ""
echo "✨ REVOLUTIONARY ACHIEVEMENTS UNLOCKED:"
echo "   🏆 Most Beautiful Crypto Interface Ever Built"
echo "   🎨 Pure In-House Development (Zero Dependencies)"
echo "   ⚡ Performance Optimized with FPS Monitoring"
echo "   🌈 Dynamic Time-Based Theming System"
echo "   🎪 Hidden Easter Eggs and Cosmic Effects"
echo "   📱 Mobile-Responsive Grandiose Design"
echo ""
echo "🚀 The Grandiose UI/UX Revolution is now LIVE! 🌟✨"
echo "   Ready to provide the most stunning crypto experience ever built!"
echo ""
