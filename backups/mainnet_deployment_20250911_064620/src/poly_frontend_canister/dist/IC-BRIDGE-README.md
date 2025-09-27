# ZenSwap IC Bridge Setup

## Overview
The JavaScript bridge connects your ZenSwap frontend to Internet Computer (IC) canisters for production deployment.

## Quick Setup

### 1. Update Canister IDs
Edit `/js/config.js` and replace the example canister IDs with your actual deployed canister IDs:

```javascript
CROSSCHAIN_INDEXER_CANISTER_ID: 'your-actual-crosschain-indexer-canister-id',
ZENSWAP_CANISTER_ID: 'your-actual-zenswap-canister-id',
```

### 2. Deploy Canisters (if not already deployed)
```bash
# Deploy crosschain indexer canister
dfx deploy crosschain_indexer_canister --network ic

# Deploy zenswap canister  
dfx deploy zenswap --network ic
```

### 3. Get Canister IDs
```bash
# Get canister IDs
dfx canister id crosschain_indexer_canister --network ic
dfx canister id zenswap --network ic
```

### 4. Update Config
Copy the canister IDs from step 3 into `/js/config.js`

## Architecture

### Frontend Interface
The frontend expects `window.TradingService` with these methods:
- `getSupportedTokens()` - Get all available tokens
- `getSwapQuote(chainFrom, chainTo, tokenFrom, tokenTo, amount)` - Get swap pricing
- `executeSwap(swapData)` - Execute the swap transaction  
- `getTokenInfo(symbol)` - Get detailed token information

### Backend Canisters

#### Crosschain Indexer Canister
- **Purpose**: Token metadata and cross-chain information
- **Key Methods**: 
  - `getAllCrossChainTokens()` - Returns all tokens across chains
  - `getTokensByChain(chain)` - Get tokens for specific chain
  - `getTokenInfo(symbol)` - Get detailed token info

#### ZenSwap Canister  
- **Purpose**: DEX aggregation and swap execution
- **Key Methods**:
  - `getSwapQuote(request)` - Get optimal swap quote
  - `executeSwap(request)` - Execute cross-chain swap
  - `getSupportedChains()` - Get supported blockchain networks

## Connection Flow

1. **Page Load**: IC bridge initializes HTTP agent
2. **Actor Creation**: Creates typed actors for both canisters  
3. **Service Binding**: Binds `window.TradingService` to IC methods
4. **Fallback System**: Falls back to mock data if canisters unavailable
5. **Cache Management**: Caches token data for 5 minutes to reduce calls

## Testing

### Local Development
- Set `LOCAL_HOST: 'http://localhost:4943'` in config  
- Run local replica: `dfx start --clean`
- Deploy locally: `dfx deploy`

### Production
- Uses `https://ic0.app` automatically in production
- Requires deployed canisters on IC mainnet

## Troubleshooting

### Bridge Not Loading
- Check browser console for JavaScript errors
- Verify CDN libraries are loading (dfinity/agent, dfinity/principal)
- Ensure config.js loads before ic-bridge.js

### Canister Connection Failed  
- Verify canister IDs are correct in config.js
- Check canisters are deployed and running
- For local development, ensure `dfx start` is running

### Methods Not Found
- Verify your Motoko canisters implement the expected methods
- Check method signatures match the IDL definitions
- Ensure canisters are properly deployed

## Production Checklist

- [ ] Update canister IDs in config.js
- [ ] Test connection with real canister data
- [ ] Verify all 22 chains load correctly  
- [ ] Test swap quote generation
- [ ] Test swap execution flow
- [ ] Verify fallback systems work
- [ ] Check console for any errors

## Support

The bridge is designed to work with your existing Motoko canisters that already have 90% of the required functionality. The bridge simply translates between the frontend JavaScript interface and the Motoko canister methods.
