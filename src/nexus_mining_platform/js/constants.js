/**
 * NexusAI Mining Platform — Constants & Configuration
 * All canister IDs, pricing, and system parameters
 */
export const CONFIG = Object.freeze({
  // ===================== CANISTER IDS =====================
  CANISTERS: {
    NEXUS_AI_LEDGER:       'rpask-5qaaa-aaaan-q4h2q-cai',
    ICP_LEDGER:            'ryjl3-tyaaa-aaaaa-aaaba-cai',   // NNS ICP ledger
    CMC:                   'rkp4c-7iaaa-aaaaa-aaaca-cai',   // Cycles Minting Canister
    INTERNET_IDENTITY:     'rdmx6-jaaaa-aaaaa-aaadq-cai',   // IC Internet Identity
    MINING_CONTROLLER:     'gjaco-ryaaa-aaaar-qb4hq-cai',
    ECOSYSTEM_TREASURY:    'mauj5-iiaaa-aaaan-q4rja-cai',
  },

  // ===================== IC NETWORK =====================
  IC: {
    HOST: 'https://icp0.io',
    LOCAL_HOST: 'http://127.0.0.1:4943',
    IDENTITY_PROVIDER: 'https://identity.ic0.app',
    // Set to true for local development, false for mainnet
    IS_LOCAL: false,
  },

  // ===================== TOKEN PARAMETERS =====================
  NEXUS: {
    SYMBOL:   'NEXUS',
    NAME:     'NEXUS AI Token',
    DECIMALS: 6,
    FEE:      1_000,      // 0.001 NEXUS (in smallest unit)
    MAX_SUPPLY: 21_000_000_000_000, // 21M * 10^6 (Bitcoin-equivalent emission)
    LOGO_URL: '/assets/nexus-ai-logo.svg',
  },

  ICP: {
    SYMBOL:   'ICP',
    DECIMALS: 8,
    FEE:      10_000,     // 0.0001 ICP (in e8s)
  },

  // ===================== MINER PRICING =====================
  PRICING: {
    // Cost to create a miner canister (in ICP e8s)
    MINER_CANISTER_CREATION_FEE: 1_500_000_000,      // 15 ICP total
    // Portion of fee allocated as initial cycles (in ICP e8s)
    INITIAL_CYCLES_ICP:          390_000_000,         // 3.9 ICP → ~7T cycles for miner
    // Remainder goes to ecosystem treasury
    TREASURY_FEE:                1_110_000_000,       // 11.1 ICP
    // Early-bird: first 3 miners cost 2 ICP (silent — not advertised in UI)
    EARLY_BIRD_MINER_THRESHOLD:    3,
    EARLY_BIRD_MINER_COST:         200_000_000,         // 2 ICP total
    EARLY_BIRD_INITIAL_CYCLES_ICP: 20_000_000,          // 0.2 ICP → cycles
    EARLY_BIRD_TREASURY_FEE:       180_000_000,         // 1.8 ICP → treasury
    // Top-up fee (5% deducted from deposit, sent to treasury)
    TOPUP_FEE_PERCENT:           5,
    // Minimum cycle top-up amount (in ICP e8s)
    MIN_CYCLE_TOPUP:             10_000_000,          // 0.1 ICP
    // Maximum cycle top-up per transaction (in ICP e8s)
    MAX_CYCLE_TOPUP:             10_000_000_000,      // 100 ICP
    // Estimated cycles per ICP (fluctuates, fetched from CMC)
    ESTIMATED_CYCLES_PER_ICP:    10_000_000_000_000,  // ~10T cycles per ICP
    // Initial cycles allocated to new miner canister (~3.9 ICP × ~1.81T/ICP at $2.41)
    INITIAL_MINER_CYCLES:        7_000_000_000_000,   // 7T cycles
    // Minimum cycles threshold before warning
    LOW_CYCLES_THRESHOLD:        2_000_000_000_000,   // 2T cycles
    // Critical cycles threshold
    CRITICAL_CYCLES_THRESHOLD:   1_000_000_000_000,   // 1T cycles
  },

  // ===================== MINING PARAMETERS =====================
  MINING: {
    // Hash algorithm for PoW
    HASH_ALGORITHM:             'SHA-256',
    // Target block time in seconds
    TARGET_BLOCK_TIME:          10,
    // Difficulty adjustment interval (blocks)
    DIFFICULTY_ADJUSTMENT:      100,
    // Base block reward in NEXUS (smallest unit)
    BASE_BLOCK_REWARD:          50_000_000,       // 50 NEXUS
    // Halving interval (blocks) — same as Bitcoin
    HALVING_INTERVAL:           210_000,
    // Maximum nonce value per challenge
    MAX_NONCE:                  Number.MAX_SAFE_INTEGER,
    // Challenge expiry time (seconds)
    CHALLENGE_EXPIRY:           120,
    // Minimum stake to participate (NEXUS smallest unit)
    MIN_STAKE:                  0,                 // No minimum initially
    // Maximum miners per controller (network-wide)
    MAX_MINERS:                 100_000,
    // Maximum miners per Internet Identity user
    MAX_MINERS_PER_USER:        10,
    // Starting difficulty (leading hex zeros) — auto-adjusts every 100 blocks
    STARTING_DIFFICULTY:        4,
    // ---- Mining Tiers ----
    // Each tier controls speed, cycle cost, and hash computation intensity.
    // Higher tiers find blocks faster but burn cycles faster.
    TIERS: {
      LOW: {
        id:          'low',
        label:       'Low',
        description: 'Conservative — minimal cycle usage, slower hash rate',
        cooldownMs:              10_000,          // 10s between mining rounds
        maxAttemptsPerChallenge: 100_000,
        cyclesCostPerProof:      500_000_000,     // 0.5B cycles per proof submitted
        hashBatchSize:           5_000,
        color:                   '#22c55e',       // green
      },
      MEDIUM: {
        id:          'medium',
        label:       'Medium',
        description: 'Balanced — moderate cycle burn, solid hash rate',
        cooldownMs:              5_000,           // 5s between rounds
        maxAttemptsPerChallenge: 500_000,
        cyclesCostPerProof:      1_500_000_000,   // 1.5B cycles per proof
        hashBatchSize:           10_000,
        color:                   '#f59e0b',       // amber
      },
      HIGH: {
        id:          'high',
        label:       'High',
        description: 'Aggressive — maximum speed, highest cycle burn',
        cooldownMs:              2_000,           // 2s between rounds
        maxAttemptsPerChallenge: 1_000_000,
        cyclesCostPerProof:      4_000_000_000,   // 4B cycles per proof
        hashBatchSize:           25_000,
        color:                   '#ef4444',       // red
      },
    },
    DEFAULT_TIER:               'medium',
  },

  // ===================== RATE LIMITS =====================
  RATE_LIMITS: {
    // Max proof submissions per minute per miner
    MAX_PROOFS_PER_MINUTE:      6,
    // Max challenge requests per minute
    MAX_CHALLENGES_PER_MINUTE:  10,
    // Base cooldown between mining sessions (overridden by tier)
    MINING_COOLDOWN_MS:         2_000,
    // Session timeout (ms)
    SESSION_TIMEOUT_MS:         30 * 60 * 1000,   // 30 minutes
  },

  // ===================== UI SETTINGS =====================
  UI: {
    // Miner count threshold before public network stats are shown
    NETWORK_STATS_PUBLIC_THRESHOLD: 50,
    // Auto-refresh intervals (ms)
    STATS_REFRESH_INTERVAL:     15_000,
    BALANCE_REFRESH_INTERVAL:   30_000,
    MINER_STATUS_REFRESH:       10_000,
    // Max recent transactions shown
    MAX_RECENT_TX:              50,
    // Toast notification duration (ms)
    TOAST_DURATION:             5_000,
    // Pagination
    PAGE_SIZE:                  20,
  },
});

// ===================== ERROR CODES =====================
export const ERRORS = Object.freeze({
  AUTH_REQUIRED:        'Authentication required. Please sign in with Internet Identity.',
  AUTH_FAILED:          'Internet Identity authentication failed.',
  INSUFFICIENT_ICP:    'Insufficient ICP balance for this operation.',
  INSUFFICIENT_NEXUS:  'Insufficient NEXUS balance.',
  MINER_LIMIT:         'Maximum miner limit reached for your account.',
  MINER_NOT_FOUND:     'Miner canister not found. Please deploy a miner first.',
  LOW_CYCLES:          'Miner canister cycles are critically low. Please top up.',
  PAYMENT_FAILED:      'ICP payment failed. Please try again.',
  CANISTER_CREATION:   'Failed to create miner canister. Please try again.',
  CHALLENGE_EXPIRED:   'Mining challenge has expired. Requesting new challenge.',
  INVALID_PROOF:       'Invalid proof of work. The solution does not meet difficulty.',
  RATE_LIMITED:        'Rate limited. Please wait before submitting again.',
  NETWORK_ERROR:       'Network error. Please check your connection.',
  CYCLES_TOPUP_FAILED: 'Failed to top up cycles. Please try again.',
  INVALID_AMOUNT:      'Invalid amount. Please enter a valid number.',
  AMOUNT_TOO_LOW:      'Amount is below the minimum threshold.',
  AMOUNT_TOO_HIGH:     'Amount exceeds the maximum allowed.',
});

// ===================== MINER STATES =====================
export const MINER_STATE = Object.freeze({
  IDLE:       'idle',
  MINING:     'mining',
  SUBMITTING: 'submitting',
  PAUSED:     'paused',
  ERROR:      'error',
  NO_ENERGY:  'no_energy',
  LOW_CYCLES: 'low_cycles',
});

// ===================== EVENT TYPES =====================
export const EVENTS = Object.freeze({
  AUTH_CHANGED:       'nexus:auth:changed',
  MINER_DEPLOYED:     'nexus:miner:deployed',
  MINER_STATE:        'nexus:miner:state',
  MINING_STARTED:     'nexus:mining:started',
  MINING_STOPPED:     'nexus:mining:stopped',
  BLOCK_FOUND:        'nexus:block:found',
  REWARD_RECEIVED:    'nexus:reward:received',
  CYCLES_TOPPED_UP:   'nexus:cycles:toppedup',
  BALANCE_UPDATED:    'nexus:balance:updated',
  CHALLENGE_RECEIVED: 'nexus:challenge:received',
  NETWORK_STATS:      'nexus:network:stats',
  ERROR:              'nexus:error',
  TOAST:              'nexus:toast',
});
