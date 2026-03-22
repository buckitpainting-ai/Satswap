/**
 * NexusAI Mining Platform — ICP Payment Service (Production)
 *
 * Handles all ICP-denominated transactions:
 *  - Miner canister purchase (10 ICP → MCC → treasury + cycles)
 *  - Cycle top-ups (ICP → cycles → miner canister)
 *  - Balance queries via ICP ledger
 *
 * All amounts in e8s (1 ICP = 100_000_000 e8s).
 */
import { CONFIG, ERRORS, EVENTS } from './constants.js';
import { authService } from './auth.js';
import { icpLedgerIdlFactory, mccIdlFactory, MCC_CANISTER_ID } from './idl.js';

class ICPPaymentService {
  constructor() {
    this._icpBalance = BigInt(0);
    this._lastBalanceCheck = 0;
    this._paymentHistory = [];
    this._pendingPayments = new Map();
    this._icpActor = null;
    this._mccActor = null;
    this._quoteCache = null;
    this._lastQuoteFetch = 0;
  }

  // ===================== ACTOR CREATION =====================

  /** @private */
  async _getIcpActor() {
    if (this._icpActor) return this._icpActor;
    const agent = authService.getAgent();
    if (!agent) throw new Error(ERRORS.AUTH_REQUIRED);
    const { Actor } = await import('./dfinity-bundle.js');
    this._icpActor = Actor.createActor(icpLedgerIdlFactory, {
      agent,
      canisterId: CONFIG.CANISTERS.ICP_LEDGER,
    });
    return this._icpActor;
  }

  /** @private */
  async _getMccActor() {
    if (this._mccActor) return this._mccActor;
    const canisterId = MCC_CANISTER_ID || CONFIG.CANISTERS.MINING_CONTROLLER;
    if (!canisterId) throw new Error('Mining controller canister ID not configured');
    const agent = authService.getAgent();
    if (!agent) throw new Error(ERRORS.AUTH_REQUIRED);
    const { Actor } = await import('./dfinity-bundle.js');
    this._mccActor = Actor.createActor(mccIdlFactory, { agent, canisterId });
    return this._mccActor;
  }

  /** Reset actors when auth changes. */
  resetActors() {
    this._icpActor = null;
    this._mccActor = null;
  }

  // ===================== BALANCE =====================

  /**
   * Fetch the user's ICP balance.
   * @returns {Promise<bigint>} Balance in e8s
   */
  async getICPBalance() {
    authService.requireAuth();

    const now = Date.now();
    if (now - this._lastBalanceCheck < 10_000 && this._icpBalance > BigInt(0)) {
      return this._icpBalance;
    }

    try {
      const actor = await this._getIcpActor();
      const principal = authService.getPrincipal();
      this._icpBalance = await actor.icrc1_balance_of({
        owner: principal,
        subaccount: [],
      });
      this._lastBalanceCheck = now;
      return this._icpBalance;
    } catch (err) {
      console.error('[ICPPayment] Balance check failed:', err);
      throw new Error(ERRORS.NETWORK_ERROR);
    }
  }

  /**
   * Get formatted ICP balance string.
   */
  async getFormattedBalance() {
    const balance = await this.getICPBalance();
    return this.formatICP(balance);
  }

  formatICP(e8s) {
    const value = Number(e8s) / 1e8;
    return `${value.toFixed(4)} ICP`;
  }

  // ===================== MINER PURCHASE =====================

  /**
   * Get a live USD-pegged purchase quote from MCC via the CMC XDR rate.
   * Result is cached for 60 s to avoid hammering the canister.
   * @returns {Promise<{icpE8s:bigint, tier:string, usdApprox:string, foundersSlots:number, xdrPermyriad:bigint}>}
   */
  async getLivePurchaseQuote() {
    const now = Date.now();
    if (this._quoteCache && now - this._lastQuoteFetch < 60_000) {
      return this._quoteCache;
    }
    try {
      const actor = await this._getMccActor();
      // Fire a background refresh so the canister's cached rate stays live
      actor.refreshXdrRate().catch(() => {});
      const result = await actor.getPurchaseQuote();
      if ('err' in result) throw new Error(result.err);
      const q = result.ok;
      this._quoteCache = {
        icpE8s:       BigInt(q.icpE8s.toString()),
        tier:         q.tier,
        usdApprox:    q.usdApprox,
        foundersSlots: Number(q.foundersSlots),
        xdrPermyriad: BigInt(q.xdrPermyriad.toString()),
      };
      this._lastQuoteFetch = now;
      return this._quoteCache;
    } catch (err) {
      console.warn('[ICPPayment] getLivePurchaseQuote failed, using fallback:', err);
      // Return a fallback so the UI still renders
      return {
        icpE8s:       BigInt(CONFIG.PRICING.MINER_CANISTER_CREATION_FEE),
        tier:         'unknown',
        usdApprox:    '',
        foundersSlots: 0,
        xdrPermyriad:  BigInt(0),
      };
    }
  }

  /**
   * Submit a support ticket to MCC.
   * @param {string} subject
   * @param {string} body
   * @returns {Promise<number>} ticket id
   */
  async submitSupportTicket(subject, body) {
    authService.requireAuth();
    const actor = await this._getMccActor();
    const result = await actor.submitTicket(subject, body);
    if ('err' in result) throw new Error(result.err);
    return Number(result.ok);
  }

  /**
   * Get all support tickets for the authenticated user.
   * @returns {Promise<Array>}
   */
  async getMyTickets() {
    authService.requireAuth();
    const actor = await this._getMccActor();
    return actor.getMyTickets();
  }

  /**
   * Purchase a new miner canister.
   *
   * Flow:
   *  1. Validate user has ≥ 10 ICP
   *  2. Transfer 10 ICP to MCC canister via ICP ledger
   *  3. Call MCC.purchaseMiner(blockIndex) to verify + create canister
   *  4. Return purchase receipt
   *
   * @returns {Promise<Object>} receipt
   */
  async purchaseMinerCanister() {
    authService.requireAuth();

    // Fetch live price — dynamic USD-pegged via CMC XDR rate
    let quote;
    try {
      quote = await this.getLivePurchaseQuote();
    } catch (_) {
      quote = null;
    }
    const cost = quote
      ? quote.icpE8s
      : BigInt(CONFIG.PRICING.MINER_CANISTER_CREATION_FEE);
    const fee         = BigInt(CONFIG.ICP.FEE);
    const totalNeeded = cost + fee;

    // 1. Check balance
    const balance = await this.getICPBalance();
    if (balance < totalNeeded) {
      throw new Error(
        `${ERRORS.INSUFFICIENT_ICP} Need ${this.formatICP(totalNeeded)}, have ${this.formatICP(balance)}.`
      );
    }

    const paymentId = `miner_${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
    this._pendingPayments.set(paymentId, {
      type: 'miner_purchase',
      amount: cost,
      status: 'pending',
      timestamp: Date.now(),
    });

    try {
      const icpActor = await this._getIcpActor();
      const mccActor = await this._getMccActor();

      const mccCanisterId = MCC_CANISTER_ID || CONFIG.CANISTERS.MINING_CONTROLLER;
      const { Principal } = await import('./dfinity-bundle.js');

      // Step 2: Transfer ICP to MCC
      // Note: ICRC-1 ledger enforces a 32-byte max on memo fields
      const xferResult = await icpActor.icrc1_transfer({
        from_subaccount: [],
        to: { owner: Principal.fromText(mccCanisterId), subaccount: [] },
        amount: cost,
        fee: [fee],
        memo: [new TextEncoder().encode('NexusMinerPurchase').slice(0, 32)],
        created_at_time: [BigInt(Date.now()) * BigInt(1_000_000)],
      });

      if ('Err' in xferResult) {
        throw new Error('ICP transfer failed: ' + JSON.stringify(xferResult.Err));
      }
      const txBlockIndex = xferResult.Ok;

      // Step 3: Call MCC.purchaseMiner(blockIndex)
      const purchaseResult = await mccActor.purchaseMiner(txBlockIndex);
      if ('err' in purchaseResult) {
        throw new Error(purchaseResult.err);
      }

      const minerCanisterId = purchaseResult.ok.minerCanisterId.toText();

      const receipt = {
        txId: txBlockIndex.toString(),
        amount: cost,
        from: authService.getPrincipalText(),
        to: MCC_CANISTER_ID || CONFIG.CANISTERS.MINING_CONTROLLER || 'MCC (not deployed)',
        minerCanisterId,
        timestamp: Date.now(),
        type: 'miner_purchase',
        status: 'confirmed',
        paymentId,
      };

      this._pendingPayments.set(paymentId, { ...receipt, status: 'confirmed' });
      this._paymentHistory.unshift(receipt);
      this._icpBalance -= totalNeeded;

      window.dispatchEvent(new CustomEvent(EVENTS.BALANCE_UPDATED, {
        detail: { balance: this._icpBalance },
      }));

      return receipt;
    } catch (err) {
      this._pendingPayments.set(paymentId, { status: 'failed', error: err.message });
      // If the error is from the canister and explicitly says ICP was not spent,
      // surface the canister message directly so the user isn't misled.
      const msg = err.message || '';
      if (msg.includes('not been spent') || msg.includes('temporarily') || msg.includes('try again')) {
        throw new Error(msg);
      }
      throw new Error(`${ERRORS.PAYMENT_FAILED} ${msg}`);
    }
  }

  // ===================== CYCLE TOP-UP =====================

  /**
   * Top up a miner canister with cycles by spending ICP.
   * @param {string} minerCanisterId
   * @param {bigint} icpAmount - in e8s
   */
  async topUpMinerCycles(minerCanisterId, icpAmount) {
    authService.requireAuth();
    if (!minerCanisterId || typeof minerCanisterId !== 'string') {
      throw new Error('Invalid miner canister ID.');
    }

    const amount = BigInt(icpAmount);
    const fee = BigInt(CONFIG.ICP.FEE);
    if (amount < BigInt(CONFIG.PRICING.MIN_CYCLE_TOPUP)) {
      throw new Error(`${ERRORS.AMOUNT_TOO_LOW} Minimum: ${this.formatICP(BigInt(CONFIG.PRICING.MIN_CYCLE_TOPUP))}`);
    }
    if (amount > BigInt(CONFIG.PRICING.MAX_CYCLE_TOPUP)) {
      throw new Error(`${ERRORS.AMOUNT_TOO_HIGH} Maximum: ${this.formatICP(BigInt(CONFIG.PRICING.MAX_CYCLE_TOPUP))}`);
    }

    const totalNeeded = amount + fee;
    const balance = await this.getICPBalance();
    if (balance < totalNeeded) {
      throw new Error(`${ERRORS.INSUFFICIENT_ICP} Need ${this.formatICP(totalNeeded)}, have ${this.formatICP(balance)}.`);
    }

    try {
      const icpActor = await this._getIcpActor();
      const mccActor = await this._getMccActor();

      const mccCanisterId = MCC_CANISTER_ID || CONFIG.CANISTERS.MINING_CONTROLLER;
      const { Principal } = await import('./dfinity-bundle.js');

      // Step 1: Transfer ICP to MCC
      const xferResult = await icpActor.icrc1_transfer({
        from_subaccount: [],
        to: { owner: Principal.fromText(mccCanisterId), subaccount: [] },
        amount: amount,
        fee: [fee],
        memo: [new TextEncoder().encode('NexusCycleTopUp').slice(0, 32)],
        created_at_time: [BigInt(Date.now()) * BigInt(1_000_000)],
      });

      if ('Err' in xferResult) {
        throw new Error('ICP transfer failed: ' + JSON.stringify(xferResult.Err));
      }
      const txBlockIndex = xferResult.Ok;

      // Step 2: Call MCC.topUpMiner — 2% fee deducted, rest → cycles
      const topUpResult = await mccActor.topUpMiner(
        txBlockIndex, Principal.fromText(minerCanisterId), amount
      );
      if ('err' in topUpResult) {
        throw new Error(topUpResult.err);
      }

      const r = topUpResult.ok;
      const result = {
        icpSpent:       BigInt(r.icpReceived),
        treasuryFee:    BigInt(r.treasuryFee),
        cyclePortion:   BigInt(r.cyclePortion),
        cyclesAdded:    BigInt(r.cyclesDeposited),
        txId:           txBlockIndex.toString(),
        timestamp:      Date.now(),
      };

      this._icpBalance -= totalNeeded;
      this._paymentHistory.unshift({
        txId: result.txId, amount,
        from: authService.getPrincipalText(),
        to: minerCanisterId,
        treasuryFee: result.treasuryFee.toString(),
        timestamp: Date.now(), type: 'cycle_topup', status: 'confirmed',
      });

      window.dispatchEvent(new CustomEvent(EVENTS.CYCLES_TOPPED_UP, { detail: result }));
      window.dispatchEvent(new CustomEvent(EVENTS.BALANCE_UPDATED, { detail: { balance: this._icpBalance } }));

      return result;
    } catch (err) {
      throw new Error(`${ERRORS.CYCLES_TOPUP_FAILED} ${err.message}`);
    }
  }

  // ===================== COST HELPERS =====================

  async estimateCycles(icpE8s) {
    const amount = BigInt(icpE8s);
    const feePercent = BigInt(CONFIG.PRICING.TOPUP_FEE_PERCENT);
    const fee = (amount * feePercent) / BigInt(100);
    const afterFee = amount - fee;
    const rate = BigInt(CONFIG.PRICING.ESTIMATED_CYCLES_PER_ICP);
    const cycles = (afterFee * rate) / BigInt(1e8);
    return { cycles, rate, fee, afterFee };
  }

  getTopUpFeeBreakdown(icpE8s) {
    const amount = BigInt(icpE8s);
    const feePercent = BigInt(CONFIG.PRICING.TOPUP_FEE_PERCENT);
    const fee = (amount * feePercent) / BigInt(100);
    const afterFee = amount - fee;
    return {
      total:        amount,
      treasuryFee:  fee,
      toCycles:     afterFee,
      feePercent:   CONFIG.PRICING.TOPUP_FEE_PERCENT,
      formattedFee: this.formatICP(fee),
      formattedNet: this.formatICP(afterFee),
    };
  }

  /** Synchronous fallback cost breakdown (uses cached quote if available, else static fallback). */
  getPurchaseCostBreakdown() {
    const totalFee  = this._quoteCache ? this._quoteCache.icpE8s : BigInt(CONFIG.PRICING.MINER_CANISTER_CREATION_FEE);
    const txFee     = BigInt(CONFIG.ICP.FEE);
    const usdLabel  = this._quoteCache ? this._quoteCache.usdApprox : '';
    const tierLabel = this._quoteCache ? this._quoteCache.tier      : '';
    return {
      totalCost: totalFee,
      transactionFee: txFee,
      total: totalFee + txFee,
      formattedTotal: this.formatICP(totalFee + txFee),
      formattedCost:  this.formatICP(totalFee),
      formattedTxFee: this.formatICP(txFee),
      usdLabel, tierLabel,
      initialCycles:   BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES),
      formattedCycles: this.formatCycles(BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES)),
    };
  }

  formatCycles(cycles) {
    const num = Number(cycles);
    if (num >= 1e12) return `${(num / 1e12).toFixed(2)}T`;
    if (num >= 1e9)  return `${(num / 1e9).toFixed(2)}B`;
    if (num >= 1e6)  return `${(num / 1e6).toFixed(2)}M`;
    return num.toLocaleString();
  }

  // ===================== HISTORY =====================

  getPaymentHistory(limit = CONFIG.UI.MAX_RECENT_TX) {
    return this._paymentHistory.slice(0, limit);
  }

  getPendingPayment(paymentId) {
    return this._pendingPayments.get(paymentId);
  }

  // ===================== PRIVATE =====================

  _simulateDelay(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}

export const icpPaymentService = new ICPPaymentService();
export default icpPaymentService;
