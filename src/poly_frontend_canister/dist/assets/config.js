// Global configuration & feature flags for Polyglot.fi frontend
// This file is safe to load on all pages.
window.POLY_CONFIG = {
  USE_MOCKS: false,             // Toggle mock data layer - NOW USING REAL CANISTERS
  NETWORK: 'ic',                // Active network / environment
  CANISTER_IDS: {
    // Core Platform
    POLY_TOKEN: 'xn3rq-diaaa-aaaao-a4owa-cai',
    POLY_WALLET: 'ftjci-eaaaa-aaaan-qz5ya-cai',
    GOVERNANCE: 'xk2xe-oqaaa-aaaao-a4owq-cai',
    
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
    FUNNAI_TOKEN: 'hhxh4-baaaa-aaaan-qz5wa-cai',
    
    // Launchpad
    ZENLAUNCH: 'g76s7-paaaa-aaaan-qz5sa-cai'
  },
  VERSION: '0.1.0-real-backend',
};
