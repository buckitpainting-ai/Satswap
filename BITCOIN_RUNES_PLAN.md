# Bitcoin Runes Integration Plan for Polyglot.fi

## 🎯 **Objective**
Add Bitcoin Runes creation and minting capability to ZenLaunch platform, leveraging existing ckBTC and Chain-Key Bitcoin infrastructure.

## 🔧 **Existing Infrastructure (Backbone)**
✅ **ckBTC Ledger**: `/src/ckbtc_ledger` - Direct Bitcoin integration  
✅ **ZenLaunch Canister**: `/src/zenlaunch` - Token deployment infrastructure  
✅ **ZenSwap**: `/src/zenswap` - DEX for trading capability  
✅ **Frontend Forms**: Complete UI framework with step validation and cost calculators  
✅ **Payment System**: ckBTC already integrated across all launch forms  
✅ **Chain-Key Bitcoin**: IC native Bitcoin integration for transaction execution
✅ **Threshold-Schnorr**: Native Bitcoin transaction signing without external wallets
✅ **Bitcoin API**: Real-time UTXO management and fee estimation

## 🚀 **Implementation Plan**

### **Phase 1: Frontend Addition (~30 minutes)**
**Files to modify:**
- `/Polyglot.fi/src/poly_frontend_canister/dist/index.html`
- `/Polyglot.fi/src/poly_frontend_canister/dist/assets/app.js`

**Tasks:**
1. Add "Bitcoin Rune" to launch type selection menu
2. Create 4-step Rune form (copy Cross-Chain pattern):
   - Step 1: Rune Details (name, symbol, supply, divisibility)
   - Step 2: Bitcoin Configuration (commitment, reveal, etching parameters)
   - Step 3: Payment & Add-ons (ckBTC payment, Rune-specific features)
   - Step 4: Review & Deploy (transaction summary, deployment timeline)
3. Implement cost calculator: Base $199 + add-ons (Rune creation fees)
4. Add form validation for Rune-specific parameters
5. Create review summary for Rune deployment

### **Phase 2: Backend Enhancement (~1-2 hours)**
**Files to modify:**
- `/Polyglot.fi/src/zenlaunch/main.mo`

**Tasks:**
1. Add Rune data structures and types
2. Implement `launchBitcoinRune(params: RuneParams)` function
3. Integrate Chain-Key Bitcoin API for transaction generation
4. Handle Rune etching and commitment/reveal process
5. Return deployment status and Bitcoin transaction IDs

### **Phase 3: Frontend Integration (~1 hour)**
**Files to modify:**
- `/Polyglot.fi/src/poly_frontend_canister/dist/assets/app.js`

**Tasks:**
1. Add `deployBitcoinRune()` function (copy `deployCrossChainToken()` pattern)
2. Integrate with ZenLaunch canister Rune functions
3. Handle Bitcoin transaction status and confirmations
4. Update success flow for Rune deployment completion
5. Add Rune-specific validation to `validateCurrentStep()`

### **Phase 4: ZenSwap Integration (~30 minutes)**
**Tasks:**
1. Add Rune trading pairs to ZenSwap
2. Enable Rune/ckBTC markets
3. Cross-chain Rune bridge capabilities (optional)

## 📊 **Technical Specifications**

### **Rune Parameters:**
```motoko
type RuneParams = {
  name: Text;           // Rune name (e.g., "POLYGLOT•RUNE")
  symbol: Text;         // Trading symbol
  divisibility: Nat8;   // Decimal places (0-38)
  supply: Nat;          // Total supply
  spacers: Nat32;       // Rune spacing configuration
  terms: ?RuneTerms;    // Minting terms (open mint vs closed)
  premine: Nat;         // Premined amount to creator
  cap: ?Nat;            // Per-mint cap
  amount: ?Nat;         // Amount per mint
  heightStart: ?Nat32;  // Start block height
  heightEnd: ?Nat32;    // End block height
  offsetStart: ?Nat32;  // Start offset
  offsetEnd: ?Nat32;    // End offset
};
```

### **Bitcoin Integration:**
- **Chain-Key Bitcoin**: Use IC's native Bitcoin integration
- **Transaction Generation**: Create proper Rune etching transactions
- **Fee Management**: Calculate and include Bitcoin network fees
- **Confirmation Tracking**: Monitor Bitcoin transaction status

## 💰 **Pricing Structure**
- **Base Rune Creation**: $199 USD (higher than tokens due to Bitcoin fees)
- **Add-ons**:
  - Advanced Minting Terms (+$50)
  - Rune Analytics Dashboard (+$30)
  - ZenSwap Instant Listing (+$40)
  - Priority Bitcoin Confirmation (+$25)

## ⚡ **Implementation Timeline**
- **Phase 1**: ✅ **COMPLETE** - Frontend Addition (30 minutes)
- **Phase 2**: ⏳ **PENDING** - Backend Enhancement (30 minutes - reduced from 1-2 hours due to existing Chain-Key Bitcoin infrastructure)
- **Phase 3**: ✅ **COMPLETE** - Frontend Integration (1 hour)  
- **Phase 4**: ⏳ **PENDING** - ZenSwap Integration (30 minutes)

**Total Remaining Effort**: 1 hour (down from 3-4 hours thanks to existing infrastructure)

## 🎯 **Success Metrics**
- Users can create Bitcoin Runes through web interface
- ckBTC payments work seamlessly for Rune creation
- Runes appear on Bitcoin mainnet with proper etching
- ZenSwap provides immediate trading capability
- Analytics track Rune creation and trading volume

## 🔮 **Future Enhancements**
- Rune marketplace with advanced filtering
- Bulk Rune minting capabilities
- Cross-chain Rune bridges (Bitcoin ↔ IC)
- Rune-based DeFi protocols integration
- Advanced Rune analytics and portfolio management

---

**Next Steps**: Begin with Phase 1 frontend implementation, leveraging proven Cross-Chain form patterns for rapid development.
