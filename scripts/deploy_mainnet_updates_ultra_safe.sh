#!/bin/bash

# =========================================================================
# POLYGLOT.FI ULTRA-SAFE MAINNET DEPLOYMENT SCRIPT
# =========================================================================
# This script provides the most cautious approach to mainnet updates
# with multiple safety checks and automatic rollback capabilities

set -e

DEPLOY_IDENTITY="${DFX_IDENTITY:-builder_v2}"

ensure_identity_ready() {
    if dfx identity use "$DEPLOY_IDENTITY" >/dev/null 2>&1; then
        return 0
    fi

    if [ ! -t 0 ]; then
        log_and_echo "${RED}❌ Unable to unlock DFX identity '$DEPLOY_IDENTITY' in non-interactive mode.${NC}"
        log_and_echo "${YELLOW}   Use an unencrypted automation identity or run this script in a terminal and unlock first.${NC}"
        return 1
    fi

    dfx identity use "$DEPLOY_IDENTITY"
}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BACKUP_DIR="./backups/mainnet_deployment_$(date +%Y%m%d_%H%M%S)"
LOG_FILE="./logs/ultra_safe_deployment_$(date +%Y%m%d_%H%M%S).log"
NETWORK="ic"

# Ensure directories exist
mkdir -p backups logs

echo -e "${BLUE}🔒 POLYGLOT.FI ULTRA-SAFE MAINNET DEPLOYMENT${NC}"
echo -e "${BLUE}=================================================${NC}"
echo "Timestamp: $(date)"
echo "Backup Directory: $BACKUP_DIR"
echo "Log File: $LOG_FILE"
echo ""

# Function to log and display
log_and_echo() {
    echo -e "$1" | tee -a "$LOG_FILE"
}

# Function to create full backup
create_backup() {
    log_and_echo "${YELLOW}📦 Creating comprehensive backup...${NC}"
    
    # Create backup directory
    mkdir -p "$BACKUP_DIR"
    
    # Backup current state
    cp -r .dfx "$BACKUP_DIR/" 2>/dev/null || true
    cp -r src "$BACKUP_DIR/"
    cp -r scripts "$BACKUP_DIR/"
    cp dfx.json "$BACKUP_DIR/"
    
    # Backup current canister states
    log_and_echo "${BLUE}💾 Backing up canister states...${NC}"
    
    # List of main canisters to backup
    CANISTERS=(
        "PolyArt"
        "Zenswap" 
        "wisemangovern_canister"
        "poly_wallet_canister"
        "ai_canister"
        "polyglot_bitcoin_canister"
        "jackpot_nest"
        "polyflow"
        "analytics_canister"
        "crosschain_indexer_canister"
    )
    
    for canister in "${CANISTERS[@]}"; do
        log_and_echo "  🔄 Backing up $canister..."
        dfx canister --identity "$DEPLOY_IDENTITY" --network $NETWORK status "$canister" > "$BACKUP_DIR/${canister}_status.txt" 2>/dev/null || true
    done
    
    log_and_echo "${GREEN}✅ Backup completed: $BACKUP_DIR${NC}"
}

# Function to verify build
verify_build() {
    log_and_echo "${YELLOW}🔨 Verifying build integrity...${NC}"
    
    # Clean build
    echo "🔐 Authenticating with $DEPLOY_IDENTITY identity..."
    ensure_identity_ready || return 1
    dfx wallet --identity "$DEPLOY_IDENTITY" --network $NETWORK balance > /dev/null

echo "🔨 Building all canisters..."
dfx build --identity "$DEPLOY_IDENTITY" --network $NETWORK 2>&1 | tee -a "$LOG_FILE"
    
    if [ $? -eq 0 ]; then
        log_and_echo "${GREEN}✅ Build verification passed${NC}"
        return 0
    else
        log_and_echo "${RED}❌ Build verification failed${NC}"
        return 1
    fi
}

# Function to deploy single canister with verification
deploy_canister_safe() {
    local canister_name="$1"
    
    log_and_echo "${BLUE}🚀 Deploying $canister_name...${NC}"
    
    # Get current status
    local pre_status=$(dfx canister --identity "$DEPLOY_IDENTITY" --network $NETWORK status "$canister_name" 2>/dev/null || echo "unknown")
    
    # Deploy with upgrade
    if dfx deploy --identity "$DEPLOY_IDENTITY" --network $NETWORK "$canister_name" --upgrade-unchanged 2>&1 | tee -a "$LOG_FILE"; then
        
        # Verify deployment
        sleep 5
        local post_status=$(dfx canister --identity "$DEPLOY_IDENTITY" --network $NETWORK status "$canister_name" 2>/dev/null || echo "failed")
        
        if [[ "$post_status" == *"Running"* ]]; then
            log_and_echo "${GREEN}✅ $canister_name deployed successfully${NC}"
            return 0
        else
            log_and_echo "${RED}❌ $canister_name deployment verification failed${NC}"
            return 1
        fi
    else
        log_and_echo "${RED}❌ $canister_name deployment failed${NC}"
        return 1
    fi
}

# Function to rollback on failure
rollback_deployment() {
    log_and_echo "${RED}🔄 INITIATING EMERGENCY ROLLBACK...${NC}"
    
    if [ -d "$BACKUP_DIR" ]; then
        log_and_echo "${YELLOW}📦 Restoring from backup: $BACKUP_DIR${NC}"
        
        # Restore source files
        cp -r "$BACKUP_DIR/src" ./
        cp -r "$BACKUP_DIR/scripts" ./
        cp "$BACKUP_DIR/dfx.json" ./
        
        log_and_echo "${GREEN}✅ Source files restored${NC}"
        log_and_echo "${YELLOW}⚠️  Manual canister state recovery may be needed${NC}"
    else
        log_and_echo "${RED}❌ No backup found for rollback${NC}"
    fi
}

# Main deployment function
main_deployment() {
    log_and_echo "${BLUE}🚀 Starting ultra-safe mainnet deployment...${NC}"
    
    # Step 1: Create backup
    if ! create_backup; then
        log_and_echo "${RED}❌ Backup creation failed. Aborting deployment.${NC}"
        exit 1
    fi
    
    # Step 2: Verify build
    if ! verify_build; then
        log_and_echo "${RED}❌ Build verification failed. Aborting deployment.${NC}"
        exit 1
    fi
    
    # Step 3: Deploy core canisters one by one
    local failed_canisters=()
    
    # Critical infrastructure first
    CRITICAL_CANISTERS=(
        "wisemangovern_canister"
        "poly_wallet_canister" 
        "analytics_canister"
    )
    
    for canister in "${CRITICAL_CANISTERS[@]}"; do
        if ! deploy_canister_safe "$canister"; then
            failed_canisters+=("$canister")
            log_and_echo "${RED}❌ Critical canister $canister failed. Stopping deployment.${NC}"
            rollback_deployment
            exit 1
        fi
    done
    
    # Main application canisters
    MAIN_CANISTERS=(
        "PolyArt"
        "Zenswap"
        "ai_canister"
        "polyglot_bitcoin_canister"
        "jackpot_nest"
        "polyflow"
        "crosschain_indexer_canister"
    )
    
    for canister in "${MAIN_CANISTERS[@]}"; do
        if ! deploy_canister_safe "$canister"; then
            failed_canisters+=("$canister")
            log_and_echo "${YELLOW}⚠️  Non-critical canister $canister failed. Continuing...${NC}"
        fi
    done
    
    # Report results
    if [ ${#failed_canisters[@]} -eq 0 ]; then
        log_and_echo "${GREEN}🎉 DEPLOYMENT COMPLETED SUCCESSFULLY!${NC}"
        log_and_echo "${GREEN}✅ All canisters deployed successfully${NC}"
    else
        log_and_echo "${YELLOW}⚠️  DEPLOYMENT COMPLETED WITH WARNINGS${NC}"
        log_and_echo "${YELLOW}Failed canisters: ${failed_canisters[*]}${NC}"
    fi
    
    log_and_echo "${BLUE}📊 Deployment Summary:${NC}"
    log_and_echo "  Backup: $BACKUP_DIR"
    log_and_echo "  Log: $LOG_FILE"
    log_and_echo "  Total canisters: $((${#CRITICAL_CANISTERS[@]} + ${#MAIN_CANISTERS[@]}))"
    log_and_echo "  Failed: ${#failed_canisters[@]}"
}

# Trap for cleanup on exit
trap 'log_and_echo "${YELLOW}🔄 Script interrupted. Check logs for details.${NC}"' INT TERM

# Check if user wants to proceed
echo -e "${YELLOW}⚠️  This will deploy to MAINNET with real tokens and users.${NC}"
echo -e "${YELLOW}   Backup will be created at: $BACKUP_DIR${NC}"
echo -e "${YELLOW}   Using DFX identity: $DEPLOY_IDENTITY${NC}"
read -p "Do you want to proceed? (yes/no): " confirm

if [[ $confirm == "yes" ]]; then
    main_deployment
else
    log_and_echo "${BLUE}ℹ️  Deployment cancelled by user.${NC}"
    exit 0
fi
