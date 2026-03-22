/**
 * NexusAI Mining Platform — Mining Controller Service (Production)
 *
 * Client-side interface to the Mining Controller Canister (MCC).
 * Uses real canister calls via @dfinity/agent.
 */
import { CONFIG, ERRORS, EVENTS, MINER_STATE } from './constants.js';
import { authService } from './auth.js';
import { mccIdlFactory, MCC_CANISTER_ID } from './idl.js';

class MiningControllerService {
  constructor() {
    this._networkStats = null;
    this._currentChallenge = null;
    this._statsRefreshTimer = null;
    this._mccActor = null;
  }

  // ===================== ACTOR =====================

  /** @private */
  async _getMCCActor() {
    if (this._mccActor) return this._mccActor;
    const canisterId = MCC_CANISTER_ID || CONFIG.CANISTERS.MINING_CONTROLLER;
    if (!canisterId) throw new Error('Mining controller canister ID not configured');
    const agent = authService.getAgent();
    if (!agent) throw new Error(ERRORS.AUTH_REQUIRED);
    const { Actor } = await import('./dfinity-bundle.js');
    this._mccActor = Actor.createActor(mccIdlFactory, { agent, canisterId });
    return this._mccActor;
  }

  resetActor() { this._mccActor = null; }

  // ===================== NETWORK STATS =====================

  async getNetworkStats() {
    try {
      const actor = await this._getMCCActor();
      const stats = await actor.getNetworkStats();
      this._networkStats = {
        totalMiners:              Number(stats.totalMiners),
        activeMiners:             Number(stats.activeMiners),
        totalBlocks:              Number(stats.totalBlocks),
        currentDifficulty:        Number(stats.currentDifficulty),
        averageBlockTime:         stats.averageBlockTime,
        totalNexusMinted:         BigInt(stats.totalNexusMinted),
        currentBlockReward:       BigInt(stats.currentBlockReward),
        halvingCountdown:         Number(stats.halvingCountdown),
        networkHashRate:          Number(stats.networkHashRate),
        nextDifficultyAdjustment: Number(stats.nextDifficultyAdjustment),
        maxSupply:                BigInt(stats.maxSupply),
        minerCreationCostICP:     BigInt(stats.minerCreationCostICP),
        maxMinersPerUser:         Number(stats.maxMinersPerUser),
      };

      window.dispatchEvent(new CustomEvent(EVENTS.NETWORK_STATS, { detail: this._networkStats }));
      return this._networkStats;
    } catch (err) {
      console.error('[MCC] Failed to fetch network stats:', err);
      throw new Error(ERRORS.NETWORK_ERROR);
    }
  }

  startStatsPolling() {
    this.stopStatsPolling();
    this.getNetworkStats();
    this._statsRefreshTimer = setInterval(
      () => this.getNetworkStats(),
      CONFIG.UI.STATS_REFRESH_INTERVAL,
    );
  }

  stopStatsPolling() {
    if (this._statsRefreshTimer) {
      clearInterval(this._statsRefreshTimer);
      this._statsRefreshTimer = null;
    }
  }

  // ===================== CHALLENGE MANAGEMENT =====================

  async requestChallenge(minerCanisterId) {
    authService.requireAuth();
    if (!minerCanisterId) throw new Error(ERRORS.MINER_NOT_FOUND);

    try {
      const actor = await this._getMCCActor();
      const { Principal } = await import('./dfinity-bundle.js');
      const result = await actor.requestChallenge(
        Principal.fromText(minerCanisterId),
      );
      if ('err' in result) throw new Error(result.err);

      const ch = result.ok;
      this._currentChallenge = {
        challengeId:   ch.challengeId,
        previousHash:  ch.previousHash,
        seed:          new Uint8Array(ch.seed),
        difficulty:    Number(ch.difficulty),
        blockHeight:   Number(ch.blockHeight),
        issuedAt:      Number(ch.issuedAt) / 1e9,
        expiresAt:     Number(ch.expiresAt) / 1e9,
        minerCanister: minerCanisterId,
      };

      window.dispatchEvent(new CustomEvent(EVENTS.CHALLENGE_RECEIVED, { detail: this._currentChallenge }));
      return this._currentChallenge;
    } catch (err) {
      console.error('[MCC] Challenge request failed:', err);
      throw new Error(err.message || ERRORS.NETWORK_ERROR);
    }
  }

  // ===================== PROOF SUBMISSION =====================

  async submitProof(proof) {
    authService.requireAuth();
    if (!proof || !proof.challengeId || !proof.hash || proof.nonce === undefined) {
      throw new Error(ERRORS.INVALID_PROOF);
    }

    if (this._currentChallenge && Date.now() / 1000 > this._currentChallenge.expiresAt) {
      throw new Error(ERRORS.CHALLENGE_EXPIRED);
    }

    try {
      const actor = await this._getMCCActor();
      const { Principal } = await import('./dfinity-bundle.js');
      const result = await actor.submitProof({
        challengeId:   proof.challengeId,
        nonce:         BigInt(proof.nonce),
        hash:          proof.hash,
        minerCanister: Principal.fromText(proof.minerCanister),
        computeTimeMs: BigInt(proof.computeTimeMs),
      });
      if ('err' in result) throw new Error(result.err);

      const block = result.ok.length > 0 ? result.ok[0] : null;
      if (block) {
        const reward = {
          blockHeight:    Number(block.blockHeight),
          reward:         BigInt(block.reward),
          minerCanister:  block.minerCanister.toText(),
          minerPrincipal: block.minerPrincipal.toText(),
          difficulty:     Number(block.difficulty),
          timestamp:      Number(block.timestamp),
        };
        window.dispatchEvent(new CustomEvent(EVENTS.BLOCK_FOUND, { detail: reward }));
        window.dispatchEvent(new CustomEvent(EVENTS.REWARD_RECEIVED, { detail: reward }));
        this._currentChallenge = null;
        return reward;
      }
      this._currentChallenge = null;
      return null;
    } catch (err) {
      if (err.message === ERRORS.INVALID_PROOF || err.message === ERRORS.CHALLENGE_EXPIRED) throw err;
      console.error('[MCC] Proof submission failed:', err);
      throw new Error(err.message || ERRORS.NETWORK_ERROR);
    }
  }

  // ===================== MINER REGISTRY =====================

  async registerMiner(minerCanisterId) {
    authService.requireAuth();
    try {
      const actor = await this._getMCCActor();
      const { Principal } = await import('./dfinity-bundle.js');
      const result = await actor.registerMiner(Principal.fromText(minerCanisterId));
      if ('err' in result) throw new Error(result.err);
      const reg = result.ok;
      const registration = {
        minerCanisterId: reg.minerCanisterId.toText(),
        ownerPrincipal:  reg.ownerPrincipal.toText(),
        registeredAt:    Number(reg.registeredAt),
        status:          'Active' in reg.status ? 'active' : 'Paused' in reg.status ? 'paused' : 'suspended',
        totalRewards:    BigInt(reg.totalRewards),
        blocksFound:     Number(reg.blocksFound),
        currentStake:    BigInt(reg.currentStake),
        cyclesBalance:   BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES),
      };
      window.dispatchEvent(new CustomEvent(EVENTS.MINER_DEPLOYED, { detail: registration }));
      return registration;
    } catch (err) {
      console.error('[MCC] Miner registration failed:', err);
      throw new Error(ERRORS.CANISTER_CREATION);
    }
  }

  async getMyMiners() {
    authService.requireAuth();
    try {
      const actor = await this._getMCCActor();
      const principal = authService.getPrincipal();
      const miners = await actor.getMinersByOwner(principal);
      return miners.map(m => ({
        minerCanisterId: m.minerCanisterId.toText(),
        ownerPrincipal:  m.ownerPrincipal.toText(),
        registeredAt:    Number(m.registeredAt),
        status:          'Active' in m.status ? 'active' : 'Paused' in m.status ? 'paused' : 'suspended',
        totalRewards:    BigInt(m.totalRewards),
        blocksFound:     Number(m.blocksFound),
        currentStake:    BigInt(m.currentStake),
        cyclesBalance:   BigInt(CONFIG.PRICING.INITIAL_MINER_CYCLES),
      }));
    } catch (err) {
      console.error('[MCC] Failed to fetch miners:', err);
      return [];
    }
  }

  saveMinersLocally(miners) {
    const principal = authService.getPrincipalText();
    if (!principal) return;
    const serializable = miners.map(m => ({
      ...m,
      totalRewards:  m.totalRewards.toString(),
      currentStake:  m.currentStake.toString(),
      cyclesBalance: m.cyclesBalance.toString(),
    }));
    localStorage.setItem(`nexus_miners_${principal}`, JSON.stringify(serializable));
  }

  async getRecentBlocks(limit = 10) {
    try {
      const actor = await this._getMCCActor();
      const blocks = await actor.getRecentBlocks(BigInt(limit));
      return blocks.map(b => ({
        blockHeight:    Number(b.blockHeight),
        reward:         BigInt(b.reward),
        minerCanister:  b.minerCanister.toText(),
        minerPrincipal: b.minerPrincipal.toText(),
        difficulty:     Number(b.difficulty),
        timestamp:      Number(b.timestamp),
      }));
    } catch (err) {
      console.error('[MCC] getRecentBlocks failed:', err);
      return [];
    }
  }

  // ===================== PROOF VERIFICATION =====================

  verifyProofLocally(proof) {
    if (!proof.hash || typeof proof.hash !== 'string') return false;
    const difficulty = this._currentChallenge?.difficulty || CONFIG.MINING.STARTING_DIFFICULTY;
    const prefix = '0'.repeat(difficulty);
    return proof.hash.startsWith(prefix);
  }

  getCurrentDifficulty() {
    return this._networkStats?.currentDifficulty || CONFIG.MINING.STARTING_DIFFICULTY;
  }

  getCurrentChallenge() {
    if (this._currentChallenge && Date.now() / 1000 > this._currentChallenge.expiresAt) {
      this._currentChallenge = null;
    }
    return this._currentChallenge;
  }

}

export const miningControllerService = new MiningControllerService();
export default miningControllerService;
