# Cross-Chain Token Indexer Deployment Guide

This guide covers the deployment of Phases 2, 3, and 4 of the Cross-Chain Token Indexer implementation.

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    Polyglot.fi Platform                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────┐  │
│  │   Enhanced      │    │  Cross-Chain    │    │   Chain     │  │
│  │    ZenSwap      │◄──►│    Indexer      │◄──►│   Fusion    │  │
│  │                 │    │                 │    │   Bridge    │  │
│  └─────────────────┘    └─────────────────┘    └─────────────┘  │
│           │                       │                      │       │
│           │                       │                      │       │
│  ┌─────────────────┐    ┌─────────────────┐    ┌─────────────┐  │
│  │   EVM RPC       │    │   SOL RPC       │    │ Threshold   │  │
│  │   Module        │    │   Module        │    │   ECDSA     │  │
│  └─────────────────┘    └─────────────────┘    └─────────────┘  │
│           │                       │                      │       │
└───────────┼───────────────────────┼──────────────────────┼───────┘
            │                       │                      │
    ┌───────▼───────┐       ┌───────▼───────┐      ┌───────▼───────┐
    │   Ethereum    │       │    Solana     │      │  Management   │
    │   Network     │       │   Network     │      │   Canister    │
    └───────────────┘       └───────────────┘      └───────────────┘
```

## 📦 Deployment Steps

### Step 1: Deploy Core Infrastructure

```bash
# Start local dfx (if testing locally)
dfx start --clean

# Deploy the enhanced cross-chain indexer
dfx deploy crosschain_indexer_canister

# Deploy the enhanced ZenSwap with cross-chain support
dfx deploy Zenswap
```

### Step 2: Initialize Cross-Chain Indexer

```bash
# Bootstrap known tokens across all chains
dfx canister call crosschain_indexer_canister bootstrapCrossChainTokens

# Verify deployment
dfx canister call crosschain_indexer_canister health
```

### Step 3: Configure API Keys (Production Only)

For production deployment, update the RPC endpoints with your API keys:

**EVM RPC Configuration:**
```motoko
// In evm_rpc.mo, update:
private let ETHEREUM_RPC_URL = "https://eth-mainnet.g.alchemy.com/v2/YOUR_ALCHEMY_KEY";
```

**SOL RPC Configuration:**
```motoko
// In sol_rpc.mo, update if needed:
private let SOLANA_RPC_URL = "https://api.mainnet-beta.solana.com";
```

### Step 4: Test Cross-Chain Functionality

```bash
# Test Ethereum token discovery
dfx canister call crosschain_indexer_canister startEthereumScan

# Test Solana token discovery
dfx canister call crosschain_indexer_canister startSolanaScan

# Get all cross-chain tokens
dfx canister call crosschain_indexer_canister getAllCrossChainTokens

# Test bridge route support
dfx canister call crosschain_indexer_canister getSupportedBridgeRoutes
```

### Step 5: Test Enhanced ZenSwap

```bash
# Get cross-chain tokens via ZenSwap
dfx canister call Zenswap getAllCrossChainTokens

# Test cross-chain swap estimate
dfx canister call Zenswap 'getEnhancedCrossChainSwapEstimate(
  variant { Ethereum }, 
  "0xA0b86a33E6441c83c5B1E71e9b9ED4E1f5e6a4A7", 
  variant { ICP }, 
  "vpyes-67777-77774-qaaeq-cai", 
  1000000
)'
```

## 🔧 Configuration Requirements

### Cycles Management

Each canister will need sufficient cycles for:
- **Cross-Chain Indexer**: 100B+ cycles (for HTTP outcalls)
- **Enhanced ZenSwap**: 50B+ cycles (for cross-chain operations)
- **Chain Fusion Operations**: 200B+ cycles (for threshold ECDSA)

### HTTP Outcalls Permissions

For mainnet deployment, ensure your subnet supports HTTP outcalls:
```bash
# Check HTTP outcalls capability
dfx canister call crosschain_indexer_canister startEthereumScan
```

### Threshold ECDSA Setup

For production, configure threshold ECDSA keys:
```bash
# This requires coordination with DFINITY for mainnet
# Test keys are available on local testnets
```

## 🚀 Production Deployment Checklist

### Pre-Deployment

- [ ] Update RPC endpoints with production API keys
- [ ] Configure rate limiting for external API calls
- [ ] Set up monitoring and alerting
- [ ] Prepare sufficient cycles for all canisters
- [ ] Test all cross-chain scenarios on testnet

### Deployment

- [ ] Deploy to mainnet subnet with HTTP outcalls support
- [ ] Configure threshold ECDSA keys
- [ ] Bootstrap initial token sets
- [ ] Verify all RPC integrations work
- [ ] Test cross-chain swap functionality

### Post-Deployment

- [ ] Monitor HTTP outcall usage and costs
- [ ] Set up automated token discovery scheduling
- [ ] Configure emergency stop mechanisms
- [ ] Implement usage analytics
- [ ] Set up user documentation

## 📊 Monitoring & Maintenance

### Key Metrics to Monitor

1. **Token Discovery Rate**
   ```bash
   dfx canister call crosschain_indexer_canister getStats
   ```

2. **Bridge Operation Success Rate**
   ```bash
   # Monitor bridge operations status
   dfx canister call crosschain_indexer_canister 'getBridgeStatus("operation_id")'
   ```

3. **RPC Call Success Rate**
   - Monitor HTTP outcall failures
   - Track API rate limits
   - Watch for network connectivity issues

4. **Cycle Consumption**
   - Track cycles usage for HTTP outcalls
   - Monitor threshold ECDSA operations
   - Plan for cycles top-ups

### Maintenance Tasks

**Daily:**
- Check system health endpoints
- Monitor bridge operation status
- Review error logs

**Weekly:**
- Update token discovery scans
- Review and update verified token lists
- Check cycles balances

**Monthly:**
- Update RPC endpoints if needed
- Review and optimize scan parameters
- Update token metadata and logos

## 🔒 Security Considerations

### Access Control
- Restrict admin functions to authorized principals
- Implement proper input validation
- Rate limit external API calls

### Bridge Security
- Monitor threshold ECDSA key usage
- Implement transaction limits
- Set up alerts for unusual activity

### RPC Security
- Use authenticated RPC endpoints
- Implement fallback mechanisms
- Validate all external data

## 📈 Scaling Considerations

### Performance Optimization
- Batch RPC calls where possible
- Implement caching for frequently accessed data
- Use query functions for read-only operations

### Capacity Planning
- Plan for increased HTTP outcall volume
- Scale cycles allocation based on usage
- Consider multiple indexer canisters for different chains

## 🎯 Success Metrics

### Technical Metrics
- **Token Discovery Coverage**: 500+ tokens across 3 chains
- **Cross-Chain Swap Success Rate**: >95%
- **Average Swap Completion Time**: <30 minutes
- **RPC Call Success Rate**: >99%

### Business Metrics
- **Cross-Chain Volume**: Track multi-chain swap volume
- **User Adoption**: Monitor unique users using cross-chain features
- **Liquidity Access**: Measure new liquidity sources discovered
- **Fee Revenue**: Track bridge and swap fee generation

## 🆘 Troubleshooting

### Common Issues

**HTTP Outcall Failures:**
```bash
# Check cycles balance
dfx canister status crosschain_indexer_canister

# Verify subnet capabilities
dfx canister call crosschain_indexer_canister health
```

**Token Discovery Issues:**
```bash
# Check scan status
dfx canister call crosschain_indexer_canister getStats

# Manual token discovery
dfx canister call crosschain_indexer_canister 'discoverTokenWithMetadata(variant { Ethereum }, "0x...")'
```

**Bridge Operation Failures:**
```bash
# Check bridge status
dfx canister call crosschain_indexer_canister 'getBridgeStatus("operation_id")'

# Verify supported routes
dfx canister call crosschain_indexer_canister getSupportedBridgeRoutes
```

## 🎉 Launch Readiness

When all systems are deployed and tested:

1. **Announce Cross-Chain Capabilities** to the community
2. **Update Frontend** to show cross-chain tokens and swap options
3. **Create User Guides** for cross-chain swapping
4. **Monitor Initial Usage** closely for any issues
5. **Gather User Feedback** for future improvements

---

**The complete cross-chain token indexer implementation is now ready for production deployment! 🚀**

This represents a significant technological advancement that will position Polyglot.fi as the leading multichain DeFi aggregator in the Internet Computer ecosystem.
