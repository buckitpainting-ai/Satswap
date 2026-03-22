// Global configuration & feature flags for Polyglot.fi frontend
// This file is safe to load on all pages.
window.POLY_CONFIG = {
  USE_MOCKS: false,             // REAL WALLET CONNECTIONS ENABLED v2.0
  NETWORK: 'ic',                // Active network / environment
  CANISTER_IDS: {
    // Core Platform
    POLY_TOKEN: 'xn3rq-diaaa-aaaao-a4owa-cai',
    POLY_WALLET: 'ftjci-eaaaa-aaaan-qz5ya-cai',
    GOVERNANCE: 'xk2xe-oqaaa-aaaao-a4owq-cai',
    
    // AI & Website Builder Services
    AI_CANISTER: 'sjfbb-7iaaa-aaaan-qz6hq-cai',
    WEBSITE_BUILDER: 'quypj-maaaa-aaaan-qz6ia-cai',
    WISEMANGOVERN: 'rqva3-vaaaa-aaaan-qz6oa-cai',
    
    // Bitcoin Layer 2 Services
    BITCOIN_CANISTER: 'qb76e-niaaa-aaaan-qz6lq-cai',
    CC_CHAIN_FUSION: 'ohphf-rqaaa-aaaan-q5avq-cai',  // Native BTC wallet (claim_btc_utxos)
    
    // DeFi Trading
    ZENSWAP: 'gy7ul-cyaaa-aaaan-qz5sq-cai',
    TOKEN_INDEXER: 'fuie4-jyaaa-aaaan-qz5yq-cai',
    CROSSCHAIN_INDEXER: 'hsqwr-aiaaa-aaaan-qz5vq-cai',
    ANALYTICS: 'gr47x-uqaaa-aaaan-qz5ta-cai',
    
    // NFT Ecosystem
    POLYART: 'vzfue-giaaa-aaaao-a4oya-cai',
    NFT_MARKETPLACE: 'hjvku-2qaaa-aaaan-qz5xa-cai',
    
    // Gaming Platform
    ZENSLOTS: 'f5lpa-7qaaa-aaaan-qz5za-cai',
    JACKPOT_NEST: 'hawbi-myaaa-aaaan-qz5wq-cai',
    
    // Token Ledgers
    CKBTC_LEDGER: 'gw5zd-ziaaa-aaaan-qz5tq-cai',
    CKETH_LEDGER: 'h3t5n-waaaa-aaaan-qz5ua-cai',
    CKUSDC_LEDGER: 'hvrqf-nqaaa-aaaan-qz5va-cai',
    CKSOL_LEDGER: 'h4s3z-3yaaa-aaaan-qz5uq-cai',
    DNS_RESOLVER: 'hhxh4-baaaa-aaaan-qz5wa-cai',
    
    // Launchpad
    ZENLAUNCH: 'g76s7-paaaa-aaaan-qz5sa-cai',

    // Mining Tokens
    CKDOGE_LEDGER: '7a67z-jqaaa-aaaan-qz7na-cai',
    DOGNX_MINING_LEDGER: '7h7zn-eiaaa-aaaan-qz7nq-cai',
    CKLTC_LEDGER: '7syia-faaaa-aaaan-qz7oa-cai',
    LTCNX_MINING_LEDGER: '7vzou-iyaaa-aaaan-qz7oq-cai',

    // NEXUS Ecosystem
    NEXUS_AI_LEDGER: 'rpask-5qaaa-aaaan-q4h2q-cai',
    NEXUS_STABLE_LEDGER: 'rgdzw-lyaaa-aaaan-q4h3a-cai',
    NEXUS_CHAINKEY_MANAGER: 'qmm3m-jiaaa-aaaan-q4h4a-cai',

    // Synapses
    SYNAPSES_LEDGER: 'rbc7c-gaaaa-aaaan-q4h3q-cai',

    // Ecosystem Treasury
    ECOSYSTEM_TREASURY: 'mauj5-iiaaa-aaaan-q4rja-cai'
  },

  // Ecosystem owner principal — controls treasury, admin mints, fee routing
  OWNER_PRINCIPAL: 'u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae',
  VERSION: '0.1.0-real-backend',

  // Collateral treasury principal — collateral is sent here before mint is authorized
  NEXUS_COLLATERAL_TREASURY: 'rgdzw-lyaaa-aaaan-q4h3a-cai',

  // Collateral ratios (105% over-collateralized)
  NEXUS_COLLATERAL: {
    POLY:   { ratio: 1.05, decimals: 8, canister: 'xn3rq-diaaa-aaaao-a4owa-cai' },
    ckBTC:  { ratio: 1.05, decimals: 8, canister: 'gw5zd-ziaaa-aaaan-qz5tq-cai' },
    ckETH:  { ratio: 1.05, decimals: 8, canister: 'h3t5n-waaaa-aaaan-qz5ua-cai' },
    ckUSDC: { ratio: 1.05, decimals: 8, canister: 'hvrqf-nqaaa-aaaan-qz5va-cai' }
  },

  // Mining registration config (matches backend)
  DOGNX_MINING: {
    GENESIS_FEE: 10000000000,    // 100 ckDOGE (8 decimals)
    TREASURY: '7h7zn-eiaaa-aaaan-qz7nq-cai',
    PAYMENT_TOKEN: 'ckDOGE',
    FEE_DECIMALS: 8,
    SUBMIT_ENERGY_COST: 50,
    MIN_INTERVAL_MS: 12000       // 12s client-side (backend enforces 10s)
  },
  LTCNX_MINING: {
    GENESIS_FEE: 50000000,       // 0.5 ckLTC (8 decimals)
    TREASURY: '7vzou-iyaaa-aaaan-qz7oq-cai',
    PAYMENT_TOKEN: 'ckLTC',
    FEE_DECIMALS: 8,
    SUBMIT_ENERGY_COST: 50,
    MIN_INTERVAL_MS: 10000       // 10s client-side
  },

  // Launchpad pricing (USD equivalent in tokens)
  LAUNCHPAD_PRICING: {
    'ic-token':        { usd: 99,  ckBTC: 0.00125, ckETH: 0.03, ckUSDC: 99, POLY: 1500 },
    'cross-chain':     { usd: 199, ckBTC: 0.0025,  ckETH: 0.06, ckUSDC: 199, POLY: 3000 },
    'nft-collection':  { usd: 89,  ckBTC: 0.0011,  ckETH: 0.027, ckUSDC: 89, POLY: 1350 },
    'nexus-ordinals':  { usd: 399, ckBTC: 0.005,   ckETH: 0.12, ckUSDC: 399, POLY: 6000 },
    'bitcoin-rune':    { usd: 199, ckBTC: 0.0025,  ckETH: 0.06, ckUSDC: 199, POLY: 3000 },
    'nexus-stable':    { usd: 599, ckBTC: 0.0075,  ckETH: 0.18, ckUSDC: 599, POLY: 9000 },
    'universal-domain':{ usd: 15,  ckBTC: 0.00019, ckETH: 0.0045, ckUSDC: 15, POLY: 225 },
    'domain-registry': { usd: 299, ckBTC: 0.00375, ckETH: 0.09, ckUSDC: 299, POLY: 4500 }
  },
  LAUNCHPAD_TREASURY: 'g76s7-paaaa-aaaan-qz5sa-cai'
};
