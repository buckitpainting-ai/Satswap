/**
 * NexusAI Mining Platform — Miner Canister Service (Production)
 *
 * Client-side interface for individual Miner Canisters.
 *
 * Each user deploys 1-10 canisters that act as mining nodes.
 * Each miner canister has its own ICP + NEXUS wallet.
 *
 * This service:
 *  - Deploys new miner canisters (via MCC purchase flow)
 *  - Queries miner stats + wallet balances
 *  - Runs off-chain SHA-256 PoW mining loop
 *  - Manages miner lifecycle (start/stop/pause)
 *  - Handles cycle health monitoring
 */
import { CONFIG, ERRORS, EVENTS, MINER_STATE } from './constants.js';
import { authService } from './auth.js';
import { icpPaymentService } from './icp-payments.js';
import { miningControllerService } from './mining-controller.js';
import { minerTemplateIdlFactory } from './idl.js';

class MinerService {
  constructor() {
    this._miners = [];
    this._activeMiner = null;
    this._miningWorker = null;
    this._miningState = MINER_STATE.IDLE;
    this._miningTier = CONFIG.MINING.DEFAULT_TIER;
    this._hashRate = 0;
    this._hashCount = 0;
    this._miningStartTime = null;
    this._statusRefreshTimer = null;
    this._proofSubmissions = [];
    this._minerActors = new Map(); // canisterId → actor
  }

  // ===================== ACTOR =====================

  /** @private Get or create a Miner canister actor. */
  async _getMinerActor(canisterId) {
    if (this._minerActors.has(canisterId)) return this._minerActors.get(canisterId);
    const agent = authService.getAgent();
    if (!agent) throw new Error(ERRORS.AUTH_REQUIRED);
    const { Actor } = await import('./dfinity-bundle.js');
    const actor = Actor.createActor(minerTemplateIdlFactory, { agent, canisterId });
    this._minerActors.set(canisterId, actor);
    return actor;
  }

  resetActors() { this._minerActors.clear(); }

  // ===================== MINER DEPLOYMENT =====================

  /**
   * Deploy a new miner canister. Full flow:
   *  1. Pay 10 ICP via payment service → MCC's purchaseMiner
   *  2. MCC creates canister + installs Wasm + registers miner
   *  3. Return new miner details
   */
  async deployMiner(totalMiners = Infinity) {
    authService.requireAuth();

    const existing = await this.getMyMiners();
    if (existing.length >= CONFIG.MINING.MAX_MINERS_PER_USER) {
      throw new Error(`${ERRORS.MINER_LIMIT} You have ${existing.length}/${CONFIG.MINING.MAX_MINERS_PER_USER} miners.`);
    }

    this._setState(MINER_STATE.SUBMITTING);
    let receipt;
    try {
      receipt = await icpPaymentService.purchaseMinerCanister(totalMiners);
    } catch (err) {
      this._setState(MINER_STATE.ERROR);
      throw err;
    }

    try {
      // The purchase flow already creates and registers the miner.
      // receipt.minerCanisterId is available from purchaseMinerCanister.
      const minerCanisterId = receipt.minerCanisterId;

      const registration = {
        minerCanisterId,
        ownerPrincipal:  authService.getPrincipalText(),
        registeredAt:    Date.now(),
        status:          'active',
        totalRewards:    BigInt(0),
        blocksFound:     0,
        currentStake:    BigInt(0),
        cyclesBalance:   BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES),
      };

      this._miners.push(registration);
      miningControllerService.saveMinersLocally(this._miners);

      this._activeMiner = registration;
      this._setState(MINER_STATE.IDLE);

      window.dispatchEvent(new CustomEvent(EVENTS.MINER_DEPLOYED, { detail: registration }));
      return registration;
    } catch (err) {
      this._setState(MINER_STATE.ERROR);
      throw new Error(`${ERRORS.CANISTER_CREATION} Payment was processed (${receipt.txId}). Contact support if miner was not created.`);
    }
  }

  // ===================== MINER QUERIES =====================

  async getMyMiners() {
    this._miners = await miningControllerService.getMyMiners();
    if (this._miners.length > 0 && !this._activeMiner) {
      this._activeMiner = this._miners[0];
    }
    return this._miners;
  }

  getActiveMiner() { return this._activeMiner; }

  selectMiner(canisterId) {
    const miner = this._miners.find(m => m.minerCanisterId === canisterId);
    if (miner) this._activeMiner = miner;
  }

  /**
   * Get detailed status of the active miner (queries real canister if available).
   */
  async getMinerStatus() {
    if (!this._activeMiner) return null;

    const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
    if (actor) {
      try {
        const stats = await actor.getStats();
        const uptime = this._miningStartTime
          ? Math.floor((Date.now() - this._miningStartTime) / 1000)
          : 0;
        const tierConfig = this.getTierConfig();
        return {
          canisterId:    stats.canisterId.toText(),
          state:         this._miningState,
          cyclesBalance: BigInt(stats.cycleBalance),
          blocksFound:   Number(stats.totalSolved),
          totalRewards:  BigInt(stats.totalRewards),
          hashRate:      this._hashRate,
          uptime,
          miningTier:    this._miningTier,
          tierLabel:     tierConfig.label,
          tierColor:     tierConfig.color,
          miningLevel:   Math.min(100, 1 + Math.floor(Number(stats.totalSolved) / 10)),
          icpBalance:    BigInt(stats.icpBalance),
          nexusBalance:  BigInt(stats.nexusBalance),
        };
      } catch (err) {
        console.warn('[Miner] getStats failed, using local:', err);
      }
    }

    // Fallback to local state
    const uptime = this._miningStartTime
      ? Math.floor((Date.now() - this._miningStartTime) / 1000)
      : 0;
    const tierConfig = this.getTierConfig();
    return {
      canisterId:    this._activeMiner.minerCanisterId,
      state:         this._miningState,
      cyclesBalance: this._activeMiner.cyclesBalance,
      blocksFound:   this._activeMiner.blocksFound,
      totalRewards:  this._activeMiner.totalRewards,
      hashRate:      this._hashRate,
      uptime,
      miningTier:    this._miningTier,
      tierLabel:     tierConfig.label,
      tierColor:     tierConfig.color,
      miningLevel:   Math.min(100, 1 + Math.floor(Number(this._activeMiner.blocksFound || 0) / 10)),
      icpBalance:    BigInt(0),
      nexusBalance:  this._activeMiner.totalRewards || BigInt(0),
    };
  }

  // ===================== WALLET QUERIES =====================

  /**
   * Get ICP balance held by the active miner canister.
   */
  async getMinerICPBalance() {
    if (!this._activeMiner) return BigInt(0);
    try {
      const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
      return BigInt(await actor.getICPBalance());
    } catch { return BigInt(0); }
  }

  /**
   * Get NEXUS balance held by the active miner canister.
   * Falls back to accumulated totalRewards from local state if the canister
   * call fails (e.g. miner Wasm not yet installed).
   */
  async getMinerNexusBalance() {
    if (!this._activeMiner) return BigInt(0);
    try {
      const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
      const bal = await actor.getNexusBalance();
      if (bal !== undefined && bal !== null) return BigInt(bal);
    } catch { /* fall through to local-state fallback */ }
    return this._activeMiner.totalRewards || BigInt(0);
  }

  /**
   * Withdraw ICP from active miner canister to user's wallet.
   */
  async withdrawICP(amount) {
    if (!this._activeMiner) throw new Error(ERRORS.MINER_NOT_FOUND);
    const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
    const { Principal } = await import('./dfinity-bundle.js');
    const result = await actor.withdrawICP(
      authService.getPrincipal(),
      BigInt(amount),
    );
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }

  /**
   * Withdraw NEXUS from active miner canister to user's wallet.
   */
  async withdrawNexus(amount) {
    if (!this._activeMiner) throw new Error(ERRORS.MINER_NOT_FOUND);
    const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
    const result = await actor.withdrawNexus(
      authService.getPrincipal(),
      BigInt(amount),
    );
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }

  /**
   * Get wallet transaction history from miner canister.
   */
  async getWalletHistory(limit = 50) {
    if (!this._activeMiner) return [];
    const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
    if (!actor) return [];
    try {
      const txs = await actor.getWalletHistory(BigInt(limit));
      return txs.map(tx => ({
        tokenLedger:  tx.tokenLedger.toText(),
        direction:    'Deposit' in tx.direction ? 'deposit' : 'withdrawal',
        amount:       BigInt(tx.amount),
        counterparty: tx.counterparty.toText(),
        timestamp:    Number(tx.timestamp),
        txId:         tx.txId.length > 0 ? Number(tx.txId[0]) : null,
        memo:         tx.memo.length > 0 ? tx.memo[0] : null,
      }));
    } catch { return []; }
  }

  // ===================== MINING OPERATIONS =====================

  async startMining(tier = null) {
    authService.requireAuth();
    if (!this._activeMiner) throw new Error(ERRORS.MINER_NOT_FOUND);
    if (this._miningState === MINER_STATE.MINING) return;

    if (tier && CONFIG.MINING.TIERS[tier.toUpperCase()]) {
      this._miningTier = tier.toLowerCase();
    }

    if (this._activeMiner.cyclesBalance < BigInt(CONFIG.PRICING.CRITICAL_CYCLES_THRESHOLD)) {
      this._setState(MINER_STATE.LOW_CYCLES);
      throw new Error(ERRORS.LOW_CYCLES);
    }

    this._setState(MINER_STATE.MINING);
    this._miningStartTime = Date.now();
    this._hashCount = 0;

    window.dispatchEvent(new CustomEvent(EVENTS.MINING_STARTED, {
      detail: { minerCanisterId: this._activeMiner.minerCanisterId, tier: this._miningTier },
    }));

    this._miningLoop();
  }

  stopMining() {
    if (this._miningWorker) {
      this._miningWorker.terminate();
      this._miningWorker = null;
    }
    this._setState(MINER_STATE.IDLE);
    this._miningStartTime = null;
    this._hashRate = 0;
    window.dispatchEvent(new CustomEvent(EVENTS.MINING_STOPPED, {
      detail: { minerCanisterId: this._activeMiner?.minerCanisterId },
    }));
  }

  getMiningState() { return this._miningState; }
  getHashRate()    { return this._hashRate; }
  getMiningTier()  { return this._miningTier; }

  setMiningTier(tier) {
    const key = tier.toUpperCase();
    if (CONFIG.MINING.TIERS[key]) this._miningTier = tier.toLowerCase();
  }

  getTierConfig() {
    return CONFIG.MINING.TIERS[this._miningTier.toUpperCase()] || CONFIG.MINING.TIERS.MEDIUM;
  }

  estimateProofsRemaining(tier = null) {
    if (!this._activeMiner) return 0;
    const t = tier ? tier.toUpperCase() : this._miningTier.toUpperCase();
    const tierConfig = CONFIG.MINING.TIERS[t] || CONFIG.MINING.TIERS.MEDIUM;
    const cycleCost = BigInt(tierConfig.cyclesCostPerProof);
    if (cycleCost === BigInt(0)) return Infinity;
    return Number(this._activeMiner.cyclesBalance / cycleCost);
  }

  // ===================== CYCLE MANAGEMENT =====================

  async topUpCycles(icpAmount) {
    if (!this._activeMiner) throw new Error(ERRORS.MINER_NOT_FOUND);
    const result = await icpPaymentService.topUpMinerCycles(
      this._activeMiner.minerCanisterId, icpAmount,
    );
    this._activeMiner.cyclesBalance += result.cyclesAdded;
    this._updateMinerInList(this._activeMiner);
    if (this._miningState === MINER_STATE.LOW_CYCLES &&
        this._activeMiner.cyclesBalance >= BigInt(CONFIG.PRICING.LOW_CYCLES_THRESHOLD)) {
      this._setState(MINER_STATE.IDLE);
    }
    return result;
  }

  getCyclesHealthStatus() {
    if (!this._activeMiner) return null;
    const balance = this._activeMiner.cyclesBalance;
    if (balance < BigInt(CONFIG.PRICING.CRITICAL_CYCLES_THRESHOLD)) return 'critical';
    if (balance < BigInt(CONFIG.PRICING.LOW_CYCLES_THRESHOLD)) return 'low';
    return 'ok';
  }

  // ===================== MINING LOOP (OFF-CHAIN) =====================

  /** @private */
  async _miningLoop() {
    while (this._miningState === MINER_STATE.MINING) {
      try {
        const challenge = await miningControllerService.requestChallenge(
          this._activeMiner.minerCanisterId,
        );

        // Record challenge on miner canister (non-blocking)
        this._recordChallengeOnCanister(challenge);

        const solution = await this._solveChallenge(challenge);
        if (this._miningState !== MINER_STATE.MINING) break;

        if (solution) {
          if (!this._canSubmitProof()) {
            await this._delay(CONFIG.RATE_LIMITS.MINING_COOLDOWN_MS);
            continue;
          }

          this._setState(MINER_STATE.SUBMITTING);
          const proof = {
            challengeId:   challenge.challengeId,
            nonce:         solution.nonce,
            hash:          solution.hash,
            minerCanister: this._activeMiner.minerCanisterId,
            computeTimeMs: solution.computeTimeMs,
          };

          try {
            const reward = await miningControllerService.submitProof(proof);
            const cycleCost = BigInt(this.getTierConfig().cyclesCostPerProof);
            this._activeMiner.cyclesBalance -= cycleCost;
            if (reward) {
              this._activeMiner.blocksFound += 1;
              this._activeMiner.totalRewards += reward.reward;
              // Record solution on miner canister
              this._recordSolutionOnCanister(challenge.challengeId, solution.hash, solution.nonce, reward.reward);
            }
            this._updateMinerInList(this._activeMiner);
            if (this._activeMiner.cyclesBalance < BigInt(CONFIG.PRICING.CRITICAL_CYCLES_THRESHOLD)) {
              this.stopMining();
              this._setState(MINER_STATE.LOW_CYCLES);
              return;
            }
          } catch (proofErr) {
            console.warn('[Miner] Proof rejected:', proofErr.message);
          }

          this._setState(MINER_STATE.MINING);
          this._recordProofSubmission();
        }

        const tierCooldown = this.getTierConfig().cooldownMs;
        await this._delay(tierCooldown);
      } catch (err) {
        console.error('[Miner] Mining loop error:', err);
        if (this._miningState === MINER_STATE.MINING) {
          await this._delay(this.getTierConfig().cooldownMs * 2);
        }
      }
    }
  }

  /** @private Record challenge on miner canister (fire-and-forget). */
  async _recordChallengeOnCanister(challenge) {
    try {
      const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
      if (actor) {
        await actor.receiveChallenge(challenge.challengeId, BigInt(challenge.difficulty));
      }
    } catch {}
  }

  /** @private Record solution on miner canister (fire-and-forget). */
  async _recordSolutionOnCanister(challengeId, hash, nonce, reward) {
    try {
      const actor = await this._getMinerActor(this._activeMiner.minerCanisterId);
      if (actor) {
        await actor.recordSolution(challengeId, hash, BigInt(nonce), BigInt(reward));
      }
    } catch {}
  }

  /** @private */
  async _solveChallenge(challenge) {
    const startTime = performance.now();
    const prefix = '0'.repeat(challenge.difficulty);
    const encoder = new TextEncoder();
    const tierConfig = this.getTierConfig();
    const BATCH_SIZE = tierConfig.hashBatchSize;
    let nonce = Math.floor(Math.random() * 1_000_000);
    const maxAttempts = tierConfig.maxAttemptsPerChallenge;

    for (let attempt = 0; attempt < maxAttempts; attempt++) {
      if (this._miningState !== MINER_STATE.MINING) return null;
      const seedHex = Array.from(challenge.seed).map(b => b.toString(16).padStart(2, '0')).join('');
      const data = `${challenge.previousHash}${seedHex}${nonce}`;
      const hashBuffer = await crypto.subtle.digest('SHA-256', encoder.encode(data));
      const hashArray = new Uint8Array(hashBuffer);
      const hash = Array.from(hashArray).map(b => b.toString(16).padStart(2, '0')).join('');
      this._hashCount++;
      if (hash.startsWith(prefix)) {
        const computeTimeMs = performance.now() - startTime;
        this._updateHashRate(computeTimeMs);
        return { nonce, hash, computeTimeMs };
      }
      nonce++;
      if (attempt % BATCH_SIZE === 0 && attempt > 0) {
        this._updateHashRate(performance.now() - startTime);
        await this._delay(0);
      }
    }
    this._updateHashRate(performance.now() - startTime);
    return null;
  }

  // ===================== HELPERS =====================

  _setState(state) {
    this._miningState = state;
    window.dispatchEvent(new CustomEvent(EVENTS.MINER_STATE, {
      detail: { state, minerCanisterId: this._activeMiner?.minerCanisterId },
    }));
  }

  _updateHashRate(elapsedMs) {
    if (elapsedMs > 0) this._hashRate = Math.round((this._hashCount / elapsedMs) * 1000);
  }

  _canSubmitProof() {
    const now = Date.now();
    this._proofSubmissions = this._proofSubmissions.filter(t => now - t < 60_000);
    return this._proofSubmissions.length < CONFIG.RATE_LIMITS.MAX_PROOFS_PER_MINUTE;
  }

  _recordProofSubmission() { this._proofSubmissions.push(Date.now()); }

  _updateMinerInList(miner) {
    const idx = this._miners.findIndex(m => m.minerCanisterId === miner.minerCanisterId);
    if (idx >= 0) this._miners[idx] = miner;
    miningControllerService.saveMinersLocally(this._miners);
  }

  _delay(ms) { return new Promise(resolve => setTimeout(resolve, ms)); }
}

export const minerService = new MinerService();
export default minerService;
