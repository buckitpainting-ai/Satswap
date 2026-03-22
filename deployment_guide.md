# Polyglot.fi Deployment Guide

This document provides a comprehensive guide for deploying the updated Polyglot.fi canisters to production, with a focus on the PolyArt canister with security certificate changes.

## Prerequisites

- Internet Computer SDK (DFX) version 0.15.0 or later
- Access to the appropriate identity with deployment rights
- Sufficient cycles for deployment
- Network access to the IC mainnet

## 1. Environment Setup

### 1.1 Configure DFX Identity

```bash
# Check current identity
dfx identity whoami

# Switch to deployment identity if needed
dfx identity use deployment-identity

# Verify you have the correct identity with sufficient cycles
dfx wallet --network ic balance
```

### 1.2 Configure Network Settings

Ensure your `dfx.json` is properly configured for production deployment:

```json
{
  "canisters": {
    "polyart": {
      "main": "src/polyart/main.mo",
      "type": "motoko",
      "dependencies": []
    },
    "wiseman_govern": {
      "main": "src/wiseman_govern/main.mo",
      "type": "motoko",
      "dependencies": []
    },
    "ai_canister": {
      "main": "src/ai_canister/main.mo",
      "type": "motoko",
      "dependencies": []
    }
  },
  "defaults": {
    "build": {
      "packtool": "mops sources",
      "args": ""
    }
  },
  "networks": {
    "ic": {
      "providers": ["https://ic0.app"],
      "type": "persistent"
    }
  },
  "version": 1
}
```

## 2. Build Process

### 2.1 Verify Source Code

Before building, verify all source code is production-ready:

```bash
# Verify polyart canister is free of warnings
moc --check src/polyart/main.mo

# Verify other canisters
moc --check src/wiseman_govern/main.mo
moc --check src/ai_canister/main.mo
```

### 2.2 Build Canisters

Build all canisters for deployment:

```bash
# Build individual canisters
dfx build polyart --network ic
dfx build wiseman_govern --network ic
dfx build ai_canister --network ic

# Or build all canisters
dfx build --network ic
```

## 3. Deployment Process

### 3.1 Deploy to Production

#### Option 1: First-time Deployment

If these are new canisters:

```bash
# Deploy all canisters
dfx deploy --network ic

# Or deploy individual canisters
dfx deploy polyart --network ic
dfx deploy wiseman_govern --network ic
dfx deploy ai_canister --network ic
```

#### Option 2: Upgrade Existing Canisters

If updating existing canisters:

```bash
# Upgrade PolyArt canister with existing canister ID
dfx canister --network ic install polyart --mode upgrade --wasm .dfx/ic/canisters/polyart/polyart.wasm --argument '()'

# Upgrade other canisters
dfx canister --network ic install wiseman_govern --mode upgrade --wasm .dfx/ic/canisters/wiseman_govern/wiseman_govern.wasm --argument '()'
dfx canister --network ic install ai_canister --mode upgrade --wasm .dfx/ic/canisters/ai_canister/ai_canister.wasm --argument '()'
```

### 3.2 Verify Deployment

After deployment, verify that canisters are running correctly:

```bash
# Check canister status
dfx canister --network ic status polyart
dfx canister --network ic status wiseman_govern
dfx canister --network ic status ai_canister

# Get canister IDs
dfx canister --network ic id polyart
dfx canister --network ic id wiseman_govern
dfx canister --network ic id ai_canister
```

## 4. Post-Deployment Verification

### 4.1 Basic Functionality Tests

Test basic canister functionality:

```bash
# Test domain resolution
dfx canister --network ic call polyart resolve_domain '("example.ic")'

# Test certificate verification if applicable
dfx canister --network ic call polyart verify_certificate '(1, blob "test")'
```

### 4.2 Integration Testing

Test cross-canister communication:

```bash
# Test polyart to wiseman_govern communication
dfx canister --network ic call polyart test_wiseman_communication '()'

# Test other integrations as needed
```

## 5. Security Configuration

### 5.1 Controller Management

Review and update canister controllers if needed:

```bash
# List current controllers
dfx canister --network ic info polyart

# Add a new controller
dfx canister --network ic add-controller polyart 5ejvd-kjbve-cieql-qbyzp-kzafp-bvydx-rbjgd-4mtz6-4uo6t-jyuij-sqe

# Remove a controller
dfx canister --network ic remove-controller polyart 5ejvd-kjbve-cieql-qbyzp-kzafp-bvydx-rbjgd-4mtz6-4uo6t-jyuij-sqe
```

### 5.2 Certificate Initialization

If implementing the security certificate system, initialize it:

```bash
# Generate a new certificate
dfx canister --network ic call polyart generate_certificate '(principal "5ejvd-kjbve-cieql-qbyzp-kzafp-bvydx-rbjgd-4mtz6-4uo6t-jyuij-sqe", "system.domain", 31536000)'
```

## 6. Monitoring Setup

### 6.1 Cycle Management

Set up cycle monitoring:

```bash
# Check cycle balance
dfx canister --network ic status polyart

# Top up cycles if needed
dfx canister --network ic deposit-cycles 1000000000000 polyart
```

### 6.2 Performance Monitoring

Configure performance monitoring tools to track:

- Query call latency
- Update call success rates
- Memory usage
- Cycle consumption rates

## 7. Rollback Procedures

### 7.1 Emergency Rollback

If issues are detected, perform an emergency rollback:

```bash
# Rollback to a previous version
dfx canister --network ic install polyart --mode reinstall --wasm backups/polyart_v1.0.0.wasm --argument '()'
```

### 7.2 Data Recovery

If data needs to be recovered:

```bash
# Import backup data if available
dfx canister --network ic call polyart import_backup '(file "backup.json")'
```

## 8. Documentation Updates

After successful deployment:

1. Update system documentation with new canister IDs
2. Document any API changes
3. Update user guides if applicable
4. Record deployment details for future reference

## 9. Production Checklist

Before considering deployment complete, verify:

- [ ] All canisters deployed and running
- [ ] Security certificates properly configured
- [ ] Cross-canister communication verified
- [ ] Cycle balances sufficient for extended operation
- [ ] Controller settings properly configured
- [ ] Basic functionality tests passed
- [ ] Integration tests passed
- [ ] Monitoring tools configured
- [ ] Documentation updated

## Appendix: Known Canister IDs

For reference, the current production canister IDs are:

- PolyArt: vzfue-giaaa-aaaao-a4oya-cai
- WisemanGovern: rqva3-vaaaa-aaaan-qz6oa-cai
- AI Canister: [ID to be added after deployment]

## Appendix: Troubleshooting

### Common Issues

1. **Insufficient cycles**
   - Solution: Top up canister with additional cycles

2. **Controller authentication issues**
   - Solution: Verify you're using the correct identity with controller rights

3. **Upgrade errors**
   - Solution: Check canister state compatibility; may need to use reinstall mode

4. **Cross-canister communication failures**
   - Solution: Verify canister IDs are correctly configured in canister code