/**
 * ZenSwap IC Configuration
 * Update these values with your actual deployed canister IDs
 */

window.ZENSWAP_CONFIG = {
    // Canister IDs - Your actual deployed canister IDs
    CROSSCHAIN_INDEXER_CANISTER_ID: 'hsqwr-aiaaa-aaaan-qz5vq-cai', // crosschain_indexer_canister
    ZENSWAP_CANISTER_ID: 'gy7ul-cyaaa-aaaan-qz5sq-cai', // Zenswap canister
    
    // Network configuration
    LOCAL_HOST: 'http://localhost:4943',
    IC_HOST: 'https://ic0.app',
    
    // Development mode detection
    isDevelopment: () => {
        return window.location.hostname === 'localhost' || 
               window.location.hostname === '127.0.0.1' ||
               window.location.hostname.includes('local');
    },
    
    // Get appropriate host based on environment
    getHost: function() {
        return this.isDevelopment() ? this.LOCAL_HOST : this.IC_HOST;
    },
    
    // Cache settings
    TOKEN_CACHE_DURATION: 5 * 60 * 1000, // 5 minutes
    QUOTE_CACHE_DURATION: 30 * 1000, // 30 seconds
    
    // Default settings
    DEFAULT_SLIPPAGE: 0.005, // 0.5%
    MAX_SLIPPAGE: 0.1, // 10%
    
    // Supported chains (will be fetched from backend)
    FALLBACK_CHAINS: [
        'Internet Computer',
        'Ethereum', 
        'Binance Smart Chain',
        'Polygon',
        'Arbitrum',
        'Base',
        'Optimism',
        'Avalanche',
        'Solana',
        'Bitcoin',
        'Bitcoin Runes',
        'Fantom',
        'Cronos',
        'zkSync Era',
        'Osmosis',
        'Near Protocol',
        'Sui',
        'Aptos', 
        'Starknet',
        'Cardano',
        'Linea',
        'Polkadot'
    ]
};

console.log('ZenSwap configuration loaded');
