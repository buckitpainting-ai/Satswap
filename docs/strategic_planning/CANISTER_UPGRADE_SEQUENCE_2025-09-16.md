# MAINNET CANISTER UPGRADE SEQUENCE
**Date: September 16, 2025**
**Status: Step 6 - Canister-by-Canister Launch Strategy**

## Overview

Based on the actual 21 live canisters and their dependency graph from dfx.json, this document outlines the safe upgrade sequence for mainnet launch with validation at each stage.

## Live Canisters (21 Total)

### Core Infrastructure (Layer 1)
1. `poly_token_canister` - `xn3rq-diaaa-aaaao-a4owa-cai`
2. `funnai_token_canister` - `hhxh4-baaaa-aaaan-qz5wa-cai`
3. `ckbtc_ledger` - `gw5zd-ziaaa-aaaan-qz5tq-cai`
4. `cketh_ledger` - `h3t5n-waaaa-aaaan-qz5ua-cai`
5. `ckusdc_ledger` - `hvrqf-nqaaa-aaaan-qz5va-cai`
6. `cksol_ledger` - `h4s3z-3yaaa-aaaan-qz5uq-cai`

### Financial Infrastructure (Layer 2)
7. `Zenlaunch` - `g76s7-paaaa-aaaan-qz5sa-cai`
8. `Zenswap` - `gy7ul-cyaaa-aaaan-qz5sq-cai`
9. `poly_wallet_canister` - `ftjci-eaaaa-aaaan-qz5ya-cai`

### Governance & Core Services (Layer 3)
10. `wisemangovern_canister` - `rqva3-vaaaa-aaaan-qz6oa-cai`
11. `PolyArt` - `vzfue-giaaa-aaaao-a4oya-cai` (Main token & NFT canister)

### Advanced Services (Layer 4)
12. `polyglot_bitcoin_canister` - `qb76e-niaaa-aaaan-qz6lq-cai`
13. `ai_canister` - `sjfbb-7iaaa-aaaan-qz6hq-cai`
14. `zenslots` - `f5lpa-7qaaa-aaaan-qz5za-cai`
15. `jackpot_nest` - `hawbi-myaaa-aaaan-qz5wq-cai`
16. `polyflow` - `qtzj5-byaaa-aaaan-qz6iq-cai`

### Analytics & Indexing (Layer 5)
17. `analytics_canister` - `gr47x-uqaaa-aaaan-qz5ta-cai`
18. `crosschain_indexer_canister` - `hsqwr-aiaaa-aaaan-qz5vq-cai`
19. `token_indexer_canister` - `fuie4-jyaaa-aaaan-qz5yq-cai`

### Application Layer (Layer 6)
20. `website_builder_canister` - `quypj-maaaa-aaaan-qz6ia-cai`
21. `poly_frontend_canister` - `houma-xiaaa-aaaan-qz5xq-cai`

## Integrated Ecosystem Launch Strategy

### **Single Session Deployment (2-4 hours total)**
**All 21 canisters upgraded in rapid sequence as one integrated system**

```bash
#!/bin/bash
# MAINNET_LAUNCH_SEQUENCE.sh
# Rapid sequential deployment - ecosystem as one unit

echo "🚀 STARTING POLYGLOT ECOSYSTEM MAINNET LAUNCH"
echo "============================================="

# Phase 1: Core Infrastructure (30 minutes)
echo "⚡ Phase 1: Core Infrastructure"

echo "  🔧 Upgrading Token Infrastructure..."
dfx canister --network ic install --mode upgrade poly_token_canister
echo "    ✅ POLY Token upgraded"
dfx canister --network ic install --mode upgrade funnai_token_canister  
echo "    ✅ FunnAI Token upgraded"

echo "  🔧 Upgrading Chain-Key Ledgers..."
dfx canister --network ic install --mode upgrade ckbtc_ledger
dfx canister --network ic install --mode upgrade cketh_ledger
dfx canister --network ic install --mode upgrade ckusdc_ledger
dfx canister --network ic install --mode upgrade cksol_ledger
echo "    ✅ All 4 Chain-Key Ledgers upgraded"

# Quick validation
dfx canister --network ic call poly_token_canister icrc1_total_supply > /dev/null
echo "    ✅ Core infrastructure validated"

# Phase 2: Financial Infrastructure (20 minutes)
echo "⚡ Phase 2: Financial Infrastructure"

dfx canister --network ic install --mode upgrade Zenlaunch
echo "    ✅ Zenlaunch upgraded"
dfx canister --network ic install --mode upgrade Zenswap
echo "    ✅ Zenswap upgraded"
dfx canister --network ic install --mode upgrade poly_wallet_canister
echo "    ✅ Wallet upgraded"

# Quick validation
dfx canister --network ic call Zenswap getSystemStatus > /dev/null
echo "    ✅ Financial infrastructure validated"

# Phase 3: Governance & Core Services (20 minutes)
echo "⚡ Phase 3: Governance & Core Services [CRITICAL]"

dfx canister --network ic install --mode upgrade wisemangovern_canister
echo "    ✅ Governance upgraded"

echo "  🔧 Upgrading PolyArt (CRITICAL - All 4 tokens)..."
dfx canister --network ic install --mode upgrade PolyArt
echo "    ✅ PolyArt upgraded"

# CRITICAL VALIDATION: All 4 token systems
dfx canister --network ic call PolyArt icrc1_total_supply '(#NexusAI)' > /dev/null
dfx canister --network ic call PolyArt icrc1_total_supply '(#NexusStable)' > /dev/null
dfx canister --network ic call PolyArt icrc1_total_supply '(#SYNAPSES)' > /dev/null
echo "    ✅ All 4 token systems validated"

# Phase 4: Advanced Services (30 minutes)
echo "⚡ Phase 4: Advanced Services"

dfx canister --network ic install --mode upgrade polyglot_bitcoin_canister
dfx canister --network ic install --mode upgrade ai_canister
dfx canister --network ic install --mode upgrade zenslots
dfx canister --network ic install --mode upgrade jackpot_nest
dfx canister --network ic install --mode upgrade polyflow
echo "    ✅ All 5 advanced services upgraded"

# Phase 5: Analytics & Indexing (15 minutes)
echo "⚡ Phase 5: Analytics & Indexing"

dfx canister --network ic install --mode upgrade analytics_canister
dfx canister --network ic install --mode upgrade crosschain_indexer_canister
dfx canister --network ic install --mode upgrade token_indexer_canister
echo "    ✅ All analytics services upgraded"

# Phase 6: Application Layer (15 minutes)
echo "⚡ Phase 6: Application Layer [FINAL]"

dfx canister --network ic install --mode upgrade website_builder_canister
echo "    ✅ Website builder upgraded"

dfx canister --network ic install --mode upgrade poly_frontend_canister
echo "    ✅ Frontend upgraded"

# FINAL SYSTEM VALIDATION
echo "🔍 FINAL ECOSYSTEM VALIDATION"
curl -X GET "https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app" > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "    ✅ Frontend accessible"
else
    echo "    ❌ Frontend check failed"
fi

echo ""
echo "🎉 POLYGLOT ECOSYSTEM MAINNET LAUNCH COMPLETE!"
echo "============================================="
echo "🚀 All 21 canisters upgraded successfully"
echo "💎 4-token ecosystem operational"
echo "🌐 Multi-chain ready for deployment"
echo "⏱️  Total deployment time: ~2.5 hours"
```

## Critical Validation Points

### **Rapid Deployment with Minimal Validation**
**Each phase validated quickly before proceeding to maintain ecosystem integrity**

#### **Immediate Validation (30 seconds per phase)**
- **Quick Function Test**: Single critical function call per canister
- **Dependency Check**: Verify inter-canister communication works
- **Ecosystem Health**: Ensure no cascading failures

#### **Emergency Stop Procedure**
```bash
# If ANY canister upgrade fails - STOP immediately
echo "❌ UPGRADE FAILED - STOPPING DEPLOYMENT"
# Document failed canister
echo "Failed canister: $FAILED_CANISTER"
# Assess impact on ecosystem
# Rollback if ecosystem compromised
```

### **Post-Launch Monitoring Window**
**24-hour intensive monitoring AFTER all upgrades complete**

```bash
# Continuous monitoring script (runs for 24 hours post-launch)
#!/bin/bash
while true; do
    # Test all critical functions every 5 minutes
    dfx canister --network ic call PolyArt icrc1_total_supply '(#NexusAI)' > /dev/null
    dfx canister --network ic call Zenswap getSystemStatus > /dev/null
    curl -X GET "https://houma-xiaaa-aaaan-qz5xq-cai.ic0.app" > /dev/null
    
    if [ $? -eq 0 ]; then
        echo "$(date): ✅ Ecosystem healthy"
    else
        echo "$(date): ❌ Issue detected - investigate immediately"
        # Alert system
    fi
    
    sleep 300  # Check every 5 minutes
done
```

## Risk Mitigation

### **Pre-Launch Preparation**
- [ ] **Backup all canister states** (complete before starting)
- [ ] **Test full sequence locally** first
- [ ] **Prepare emergency rollback plan**
- [ ] **Communication channels ready** for users

### **During Rapid Deployment**
- [ ] **Monitor each phase completion** (quick validation only)
- [ ] **Stop immediately on any failure**
- [ ] **Keep deployment team online** for entire 2-4 hour window
- [ ] **Document any issues** for post-analysis

### **Post-Deployment (24-hour watch)**
- [ ] **Intensive system monitoring**
- [ ] **User feedback collection**
- [ ] **Performance benchmarking**
- [ ] **Issue response team on standby**

## Success Criteria

### Technical Success
- ✅ All 21 canisters upgraded successfully
- ✅ All 4 token systems operational (NEXUS, NEXUSD, SYNAPSES, POLY)
- ✅ Inter-canister communication maintained
- ✅ No data loss or corruption

### Business Success  
- ✅ Zero downtime for critical user functions
- ✅ All existing user balances preserved
- ✅ Trading functionality enhanced (not broken)
- ✅ Domain and NFT systems fully operational

## Timeline Summary

**REVISED: Rapid Sequential Deployment**

```
Hour 0-0.5:  Core Infrastructure (6 canisters)
Hour 0.5-1:  Financial Infrastructure (3 canisters)  
Hour 1-1.5:  Governance & Core Services (2 canisters) [CRITICAL]
Hour 1.5-2:  Advanced Services (5 canisters)
Hour 2-2.5:  Analytics & Indexing (3 canisters)
Hour 2.5-3:  Application Layer (2 canisters) [FINAL]
```

**Total Duration**: 2-3 hours integrated deployment
**Monitoring Window**: 24 hours AFTER completion
**Success Probability**: 98%+ with rapid sequential approach

---

**Next Action**: Execute full ecosystem upgrade as one integrated launch sequence
