/**
 * constants.js — All canister IDs, token metadata, tier prices for
 * Sol Token Creator on Internet Computer
 */
window.APP = window.APP || {};

window.APP.CONSTANTS = {

  // ── Backend canister IDs ──────────────────────────────────────────────────
  PLATFORM_CANISTER_ID : 'xe7q7-baaaa-aaaan-q4yia-cai',
  II_CANISTER_ID       : 'rdmx6-jaaaa-aaaaa-aaadq-cai',  // Internet Identity on mainnet

  // ── Payment token ledgers ─────────────────────────────────────────────────
  LEDGERS: {
    ICP          : 'ryjl3-tyaaa-aaaaa-aaaba-cai',
    ckUSDC       : 'hvrqf-nqaaa-aaaan-qz5va-cai',
    ckSOL        : 'h4s3z-3yaaa-aaaan-qz5uq-cai',
    ckBTC        : 'gw5zd-ziaaa-aaaan-qz5tq-cai',
    ckETH        : 'h3t5n-waaaa-aaaan-qz5ua-cai',
    NEXUS_AI     : 'rpask-5qaaa-aaaan-q4h2q-cai',
    NEXUS_STABLE : 'rgdzw-lyaaa-aaaan-q4h3a-cai',
    POLY         : 'xn3rq-diaaa-aaaao-a4owa-cai',
    SYNAPSES     : 'rbc7c-gaaaa-aaaan-q4h3q-cai',
  },

  // ── Token display metadata ────────────────────────────────────────────────
  TOKENS: [
    { key: 'ICP',          label: 'ICP',          symbol: '∞',  decimals: 8,  icon: '🔵', color: '#29ABE2', desc: 'Internet Computer Protocol' },
    { key: 'ckUSDC',       label: 'ckUSDC',        symbol: '$',  decimals: 6,  icon: '🟢', color: '#2775CA', desc: 'USD Coin (Chain-Key)' },
    { key: 'ckSOL',        label: 'ckSOL',         symbol: '◎',  decimals: 9,  icon: '🟣', color: '#9945FF', desc: 'Solana (Chain-Key)' },
    { key: 'ckBTC',        label: 'ckBTC',         symbol: '₿',  decimals: 8,  icon: '🟠', color: '#F7931A', desc: 'Bitcoin (Chain-Key)' },
    { key: 'ckETH',        label: 'ckETH',         symbol: 'Ξ',  decimals: 18, icon: '🔷', color: '#627EEA', desc: 'Ethereum (Chain-Key)' },
    { key: 'NEXUS_AI',     label: 'NEXUS AI',      symbol: 'N',  decimals: 6,  icon: '⚡', color: '#14F195', desc: 'Nexus AI Token' },
    { key: 'NEXUS_STABLE', label: 'NEXUS STABLE',  symbol: '$',  decimals: 6,  icon: '💎', color: '#4CAF50', desc: 'Nexus Stable Token' },
    { key: 'POLY',         label: 'POLY',          symbol: 'P',  decimals: 6,  icon: '🌐', color: '#8B5CF6', desc: 'Polyglot POLY Token' },
    { key: 'SYNAPSES',     label: 'SYNAPSES',      symbol: 'S',  decimals: 6,  icon: '🧠', color: '#EC4899', desc: 'Synapses Token' },
  ],

  // ── Tier definitions ──────────────────────────────────────────────────────
  TIERS: [
    {
      key:         'Starter',
      label:       'Starter',
      usdCents:    2500,
      usdDisplay:  '$25',
      gradient:    'linear-gradient(135deg,#4CAF50,#14F195)',
      features: [
        'SPL token registered on ICP',
        'Solana (Devnet/Mainnet) listing',
        'crosschain bridge monitoring',
        'Permanent on-chain record',
      ],
      missing: ['ICP ICRC-1 Ledger canister', 'On-chain metadata', 'Zenswap listing'],
    },
    {
      key:         'Standard',
      label:       'Standard',
      usdCents:    6500,
      usdDisplay:  '$65',
      gradient:    'linear-gradient(135deg,#9945FF,#14F195)',
      badge:       'Most Popular',
      features: [
        'Everything in Starter',
        'ICP ICRC-1 Ledger canister deployed',
        'On-chain token metadata',
        'Wrapped token on Internet Computer',
      ],
      missing: ['Zenswap listing'],
    },
    {
      key:         'Premium',
      label:       'Premium',
      usdCents:    13000,
      usdDisplay:  '$130',
      gradient:    'linear-gradient(135deg,#FF6B00,#9945FF)',
      features: [
        'Everything in Standard',
        'Zenswap DEX listing included',
        'Priority support',
        'Full cross-chain deployment',
      ],
      missing: [],
    },
  ],

  ZENSWAP_ADDON: {
    usdCents:   6500,
    usdDisplay: '$65',
    label:      'Add Zenswap Listing',
  },

  // ── Display helpers ───────────────────────────────────────────────────────
  /** Format raw token units to human-readable string */
  formatAmount(rawAmount, decimals, maxDecimals = 4) {
    const divisor = Math.pow(10, decimals);
    const val = Number(rawAmount) / divisor;
    if (val === 0) return '0';
    if (val < 0.0001) return '< 0.0001';
    return val.toLocaleString(undefined, {
      minimumFractionDigits: 0,
      maximumFractionDigits: maxDecimals,
    });
  },

  /** Format a Principal to short display form */
  shortPrincipal(p) {
    if (!p) return '';
    const s = typeof p === 'string' ? p : p.toString();
    if (s.length <= 16) return s;
    return s.slice(0, 8) + '…' + s.slice(-5);
  },

  /** Get token metadata by key */
  getToken(key) {
    return this.TOKENS.find(t => t.key === key);
  },
};
