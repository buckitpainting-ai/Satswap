# ZenSwap DEX Aggregator Expansion Notes

**Date:** August 28, 2025

---

## Current State
- Active DEX integrations: ICPSwap, Sonic, InfinitySwap (IC ecosystem)
- Supported chains: Internet Computer, Bitcoin (ckBTC), Ethereum (ckETH, ckUSDC), Solana (ckSOL)
- Supported tokens: POLY, FunnAI, ckBTC, ckETH, ckUSDC, ckSOL, RUNE•POLY, RUNE•MEME
- Cross-chain routing: Chain-key assets, Bitcoin Runes
- UI and backend are modular but only 3 DEXs are live

---

## Expansion Goals
- Integrate 13+ DEXs for true multi-chain aggregation
- Add support for BNB Chain, Avalanche, Base, Polygon, Arbitrum, Optimism, and more
- Expand token list to include major assets on each new chain
- Enable seamless cross-chain swaps (e.g., via LI.FI, Rango, Socket)
- Maintain production-ready, secure, and modular codebase

---

## Implementation Plan
1. **Research & List Top DEXs** for each new chain (e.g., PancakeSwap for BNB, Trader Joe for Avalanche)
2. **Abstract DEX Adapter Interface**
   - Standardize: `getQuote`, `executeSwap`, `getSupportedTokens`
   - Each DEX gets its own adapter module
3. **Update Supported Tokens**
   - Add new tokens with metadata and DEX support
   - Ensure UI and backend recognize new assets
4. **Cross-Chain Routing**
   - Integrate with cross-chain routers/aggregators (e.g., LI.FI API)
   - Add fallback and error handling for bridge failures
5. **Testing & Security**
   - Unit/integration tests for each DEX and chain
   - Only use audited DEXs/bridges
   - Add monitoring and fallback logic
6. **Configurable Architecture**
   - Make DEX and chain lists easily updatable via config files

---

## Example DEXs to Add
- **BNB Chain:** PancakeSwap, Wombat, Thena
- **Avalanche:** Trader Joe, Pangolin, Lydia
- **Base:** Aerodrome, Uniswap v3 (Base), BaseSwap
- **Polygon:** QuickSwap, Uniswap v3, MeshSwap
- **Ethereum:** Uniswap, SushiSwap, Balancer, Curve
- **Arbitrum/Optimism:** Camelot, Sushi, Uniswap, Velodrome

---

## Production-Ready Considerations
- Robust error handling and fallback logic
- Security: Only audited DEXs/bridges
- Comprehensive testing for all new integrations
- Modular, maintainable code for easy future expansion

---

## Next Steps
- [ ] Draft DEX adapter interface
- [ ] List and prioritize DEXs for each chain
- [ ] Research cross-chain router APIs
- [ ] Plan phased rollout (testnet → mainnet)
- [ ] Update documentation as new DEXs/chains go live

---

*Add more notes and implementation details as the project evolves.*
