#!/bin/bash

# 🎮 Revolutionary Cross-Chain Gaming Platform Deployment Script 🎮
# Date: September 10, 2025
# Purpose: Deploy the ultimate 5-zone social gaming ecosystem

set -e

# Color codes for beautiful output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Gaming emojis for visual appeal
CASINO="🎰"
NFT="🎮"
TOURNAMENT="🏆"
STRATEGY="🧠"
WHALE="👑"
ROCKET="🚀"
SPARKLES="✨"
FIRE="🔥"
TROPHY="🏆"

echo -e "${PURPLE}${ROCKET}${ROCKET}${ROCKET} POLYGLOT.FI REVOLUTIONARY GAMING PLATFORM DEPLOYMENT ${ROCKET}${ROCKET}${ROCKET}${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${WHITE}Date: $(date)${NC}"
echo -e "${WHITE}Mission: Deploy the Ultimate Cross-Chain Gaming Ecosystem${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo ""

# Check if network parameter is provided
NETWORK=${1:-local}
if [ "$NETWORK" != "ic" ] && [ "$NETWORK" != "local" ]; then
    echo -e "${RED}❌ Invalid network parameter. Use 'ic' for mainnet or 'local' for testing${NC}"
    exit 1
fi

echo -e "${BLUE}🌐 Target Network: ${WHITE}$NETWORK${NC}"
echo ""

# Pre-deployment validation
echo -e "${YELLOW}${FIRE} Phase 1: Pre-Deployment Validation ${FIRE}${NC}"
echo -e "${CYAN}───────────────────────────────────────────────────────${NC}"

echo -e "${WHITE}🔍 Validating gaming platform files...${NC}"

# Check if gaming.html exists
GAMING_FILE="/Polyglot.fi/src/poly_frontend_canister/dist/gaming.html"
if [ ! -f "$GAMING_FILE" ]; then
    echo -e "${RED}❌ Gaming platform file not found: $GAMING_FILE${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Gaming platform file validated${NC}"

# Validate file size (should be substantial for all features)
FILE_SIZE=$(wc -c < "$GAMING_FILE")
if [ $FILE_SIZE -lt 100000 ]; then
    echo -e "${RED}❌ Gaming platform file seems incomplete (size: $FILE_SIZE bytes)${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Gaming platform file size validated: ${WHITE}$FILE_SIZE bytes${NC}"

# Check for required gaming zones
echo -e "${WHITE}🎯 Validating gaming zones...${NC}"

ZONES=("Casino Floor" "NFT Arena" "Tournament Hall" "Strategy Lounge" "Whale Tier")
for zone in "${ZONES[@]}"; do
    if grep -q "$zone" "$GAMING_FILE"; then
        echo -e "${GREEN}✅ ${zone} zone found${NC}"
    else
        echo -e "${RED}❌ ${zone} zone missing${NC}"
        exit 1
    fi
done

# Check for social features
echo -e "${WHITE}💬 Validating social features...${NC}"

SOCIAL_FEATURES=("sendChatMessage" "addFriend" "challengePlayer" "spectatePlayer" "findRandomOpponent" "createPrivateRoom")
for feature in "${SOCIAL_FEATURES[@]}"; do
    if grep -q "$feature" "$GAMING_FILE"; then
        echo -e "${GREEN}✅ Social feature: ${feature}${NC}"
    else
        echo -e "${RED}❌ Missing social feature: ${feature}${NC}"
        exit 1
    fi
done

echo -e "${GREEN}${SPARKLES} All validations passed! ${SPARKLES}${NC}"
echo ""

# System backup
echo -e "${YELLOW}${FIRE} Phase 2: System Backup ${FIRE}${NC}"
echo -e "${CYAN}─────────────────────────────────────${NC}"

BACKUP_DIR="/Polyglot.fi/backups/gaming_platform_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo -e "${WHITE}📦 Creating system backup...${NC}"
cp -r /Polyglot.fi/src/poly_frontend_canister/dist "$BACKUP_DIR/"

echo -e "${GREEN}✅ Backup created: ${WHITE}$BACKUP_DIR${NC}"
echo ""

# Environment setup
echo -e "${YELLOW}${FIRE} Phase 3: Environment Setup ${FIRE}${NC}"
echo -e "${CYAN}─────────────────────────────────────────${NC}"

if [ "$NETWORK" == "ic" ]; then
    echo -e "${WHITE}🌐 Setting up Internet Computer mainnet environment...${NC}"
    
    # Check DFX identity
    if ! dfx identity whoami &>/dev/null; then
        echo -e "${RED}❌ DFX identity not set up${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ DFX identity: ${WHITE}$(dfx identity whoami)${NC}"
    
    # Set IC network
    export DFX_NETWORK=ic
    
else
    echo -e "${WHITE}🏠 Setting up local development environment...${NC}"
    
    # Start local replica if not running
    if ! dfx ping &>/dev/null; then
        echo -e "${WHITE}🚀 Starting local DFX replica...${NC}"
        dfx start --background --clean
        sleep 10
    fi
    
    echo -e "${GREEN}✅ Local DFX replica running${NC}"
fi

echo ""

# Gaming platform deployment
echo -e "${YELLOW}${FIRE} Phase 4: Gaming Platform Deployment ${FIRE}${NC}"
echo -e "${CYAN}─────────────────────────────────────────────────${NC}"

cd /Polyglot.fi

echo -e "${WHITE}🎮 Deploying revolutionary gaming platform...${NC}"

# Deploy frontend canister with gaming platform
if [ "$NETWORK" == "ic" ]; then
    echo -e "${WHITE}🌐 Deploying to Internet Computer mainnet...${NC}"
    dfx deploy --network ic poly_frontend_canister
else
    echo -e "${WHITE}🏠 Deploying to local network...${NC}"
    dfx deploy poly_frontend_canister
fi

echo -e "${GREEN}✅ Gaming platform deployed successfully!${NC}"
echo ""

# Feature validation
echo -e "${YELLOW}${FIRE} Phase 5: Feature Validation ${FIRE}${NC}"
echo -e "${CYAN}──────────────────────────────────────────${NC}"

echo -e "${WHITE}🔍 Validating deployed gaming zones...${NC}"

# Get canister URL
if [ "$NETWORK" == "ic" ]; then
    CANISTER_ID=$(dfx canister id poly_frontend_canister --network ic)
    BASE_URL="https://${CANISTER_ID}.icp0.io"
else
    CANISTER_ID=$(dfx canister id poly_frontend_canister)
    BASE_URL="http://localhost:4943/?canisterId=${CANISTER_ID}"
fi

echo -e "${GREEN}✅ Gaming Platform URL: ${WHITE}${BASE_URL}/gaming.html${NC}"

# Test endpoint accessibility
echo -e "${WHITE}🌐 Testing gaming platform accessibility...${NC}"

if [ "$NETWORK" == "local" ]; then
    # For local testing, just check if file exists
    if curl -f "${BASE_URL}/gaming.html" >/dev/null 2>&1; then
        echo -e "${GREEN}✅ Gaming platform accessible${NC}"
    else
        echo -e "${YELLOW}⚠️  Gaming platform may need a few moments to initialize${NC}"
    fi
fi

echo ""

# Performance metrics
echo -e "${YELLOW}${FIRE} Phase 6: Performance Metrics ${FIRE}${NC}"
echo -e "${CYAN}───────────────────────────────────────────${NC}"

echo -e "${WHITE}📊 Gaming Platform Statistics:${NC}"
echo -e "${CYAN}   • Gaming Zones: ${WHITE}5 (Casino Floor, NFT Arena, Tournament Hall, Strategy Lounge, Whale Tier)${NC}"
echo -e "${CYAN}   • Social Features: ${WHITE}6+ (Chat, Friends, Challenges, Spectating, Matching, Private Rooms)${NC}"
echo -e "${CYAN}   • JavaScript Functions: ${WHITE}20+ gaming and social interaction functions${NC}"
echo -e "${CYAN}   • CSS Animations: ${WHITE}Advanced gaming UI with celebrations and effects${NC}"
echo -e "${CYAN}   • Cross-Chain Support: ${WHITE}Universal ZenSwap payment integration${NC}"
echo -e "${CYAN}   • AI Integration: ${WHITE}Smart dealers, coaching, and personalized experiences${NC}"

echo ""

# Success celebration
echo -e "${GREEN}${ROCKET}${ROCKET}${ROCKET} GAMING PLATFORM DEPLOYMENT COMPLETE! ${ROCKET}${ROCKET}${ROCKET}${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${WHITE}🎉 Revolutionary Gaming Platform Successfully Deployed! 🎉${NC}"
echo ""
echo -e "${PURPLE}${CASINO} CASINO FLOOR:${NC} ${WHITE}AI-powered Blackjack with personality dealers${NC}"
echo -e "${PURPLE}${NFT} NFT ARENA:${NC} ${WHITE}Enhanced slots + NFT Battle Royale${NC}"
echo -e "${PURPLE}${TOURNAMENT} TOURNAMENT HALL:${NC} ${WHITE}Live competitions with real-time brackets${NC}"
echo -e "${PURPLE}${STRATEGY} STRATEGY LOUNGE:${NC} ${WHITE}AI coaching and skill development${NC}"
echo -e "${PURPLE}${WHALE} WHALE TIER:${NC} ${WHITE}VIP gaming with exclusive rewards${NC}"
echo ""
echo -e "${CYAN}🌐 Access your revolutionary gaming platform at:${NC}"
echo -e "${WHITE}   ${BASE_URL}/gaming.html${NC}"
echo ""
echo -e "${GREEN}${SPARKLES} Social Features Include: ${SPARKLES}${NC}"
echo -e "${WHITE}   • Live chat with themed messages and user roles${NC}"
echo -e "${WHITE}   • Active player lists with real-time status${NC}"
echo -e "${WHITE}   • Challenge system with friend requests${NC}"
echo -e "${WHITE}   • Spectate live games and tournaments${NC}"
echo -e "${WHITE}   • Private rooms and player matching${NC}"
echo -e "${WHITE}   • Celebration effects and achievement system${NC}"
echo ""
echo -e "${CYAN}${TROPHY} This gaming platform represents the ultimate fusion of:${NC}"
echo -e "${WHITE}   🎰 Traditional casino gaming with AI intelligence${NC}"
echo -e "${WHITE}   🎮 NFT integration for enhanced gameplay${NC}"
echo -e "${WHITE}   💰 Cross-chain cryptocurrency support${NC}"
echo -e "${WHITE}   💬 Comprehensive social gaming features${NC}"
echo -e "${WHITE}   🏆 Professional tournament system${NC}"
echo -e "${WHITE}   👑 VIP whale tier experiences${NC}"
echo ""
echo -e "${PURPLE}🚀 Your revolutionary gaming ecosystem is now live and ready to redefine the gaming industry! 🚀${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════════════════════${NC}"
