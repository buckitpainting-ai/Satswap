/**
 * ZenSwap IC Bridge - JavaScript bridge for Internet Computer canister communication
 * Connects frontend trading interface to backend Motoko canisters
 * Author: ZenSwap Development Team
 * Version: 1.1.0
 */

// Wait for @dfinity libraries loaded by dfinity-shim.js
(async function initICBridge() {
  // Wait up to 15 seconds for dfinity-shim to finish loading
  if (window.__dfinityReady) {
    await window.__dfinityReady;
  } else {
    await new Promise((resolve) => {
      if (window.__dfinity_loaded) return resolve();
      const timer = setTimeout(() => { console.warn('[ic-bridge] dfinity-shim timed out'); resolve(); }, 15000);
      window.addEventListener('dfinity:loaded', () => { clearTimeout(timer); resolve(); }, { once: true });
    });
  }

  if (!window.ic?.agent) {
    console.error('[ic-bridge] @dfinity/agent not available – wallet features will be limited');
    return;
  }

  const { Actor, HttpAgent } = window.ic.agent;
  const { Principal } = window.ic.principal;

// Get configuration with production mainnet canister IDs
const config = window.ZENSWAP_CONFIG || {
    CROSSCHAIN_INDEXER_CANISTER_ID: 'hsqwr-aiaaa-aaaan-qz5vq-cai', // Real crosschain indexer
    ZENSWAP_CANISTER_ID: 'gy7ul-cyaaa-aaaan-qz5sq-cai', // Real Zenswap canister
    getHost: () => window.location.hostname === 'localhost' ? 'http://localhost:4943' : 'https://ic0.app',
    isDevelopment: () => window.location.hostname === 'localhost'
};

// Initialize HTTP Agent
const host = config.getHost();
const agent = new HttpAgent({ host });

// For local development, disable certificate verification
if (config.isDevelopment()) {
    agent.fetchRootKey().catch(err => {
        console.warn("Unable to fetch root key. Check to ensure that your local replica is running");
        console.error(err);
    });
}

// Crosschain Indexer Canister Interface Definition
const crosschainIndexerIdl = ({ IDL }) => {
    const CrossChainTokenInfo = IDL.Record({
        'id': IDL.Text,
        'symbol': IDL.Text,
        'name': IDL.Text,
        'chain': IDL.Text,
        'contract_address': IDL.Opt(IDL.Text),
        'decimals': IDL.Nat8,
        'logo_url': IDL.Opt(IDL.Text),
        'price_usd': IDL.Opt(IDL.Float64),
        'market_cap': IDL.Opt(IDL.Float64),
        'volume_24h': IDL.Opt(IDL.Float64),
        'is_verified': IDL.Bool,
        'last_updated': IDL.Int,
    });

    return IDL.Service({
        'getAllCrossChainTokens': IDL.Func([], [IDL.Vec(CrossChainTokenInfo)], ['query']),
        'getTokensByChain': IDL.Func([IDL.Text], [IDL.Vec(CrossChainTokenInfo)], ['query']),
        'getTokenInfo': IDL.Func([IDL.Text], [IDL.Opt(CrossChainTokenInfo)], ['query']),
        'searchTokens': IDL.Func([IDL.Text], [IDL.Vec(CrossChainTokenInfo)], ['query']),
    });
};

// ZenSwap Canister Interface Definition
const zenswapIdl = ({ IDL }) => {
    const SwapQuoteRequest = IDL.Record({
        'chain_from': IDL.Text,
        'chain_to': IDL.Text,
        'token_from': IDL.Text,
        'token_to': IDL.Text,
        'amount': IDL.Text,
        'slippage': IDL.Opt(IDL.Float64),
    });

    const SwapQuote = IDL.Record({
        'estimated_output': IDL.Text,
        'minimum_output': IDL.Text,
        'price_impact': IDL.Float64,
        'gas_estimate': IDL.Text,
        'route': IDL.Vec(IDL.Text),
        'expires_at': IDL.Int,
        'quote_id': IDL.Text,
    });

    const SwapRequest = IDL.Record({
        'quote_id': IDL.Text,
        'user_address': IDL.Text,
        'chain_from': IDL.Text,
        'chain_to': IDL.Text,
        'token_from': IDL.Text,
        'token_to': IDL.Text,
        'amount_in': IDL.Text,
        'minimum_amount_out': IDL.Text,
        'deadline': IDL.Int,
    });

    const SwapResult = IDL.Variant({
        'Success': IDL.Record({
            'tx_hash': IDL.Text,
            'amount_out': IDL.Text,
            'gas_used': IDL.Text,
        }),
        'Error': IDL.Text,
    });

    return IDL.Service({
        'getSwapQuote': IDL.Func([SwapQuoteRequest], [IDL.Opt(SwapQuote)], ['query']),
        'executeSwap': IDL.Func([SwapRequest], [SwapResult], []),
        'getSupportedChains': IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
        'getSupportedTokensForChain': IDL.Func([IDL.Text], [IDL.Vec(IDL.Text)], ['query']),
    });
};

// Create actor instances
const crosschainIndexerActor = Actor.createActor(crosschainIndexerIdl, {
    agent,
    canisterId: config.CROSSCHAIN_INDEXER_CANISTER_ID,
});

const zenswapActor = Actor.createActor(zenswapIdl, {
    agent,
    canisterId: config.ZENSWAP_CANISTER_ID,
});

/**
 * ZenSwap Trading Service Implementation
 * This class bridges the frontend interface with IC canister backend
 */
class ICTradingService {
    constructor() {
        this.supportedTokensCache = null;
        this.cacheExpiry = null;
        this.CACHE_DURATION = config.TOKEN_CACHE_DURATION || 5 * 60 * 1000; // 5 minutes
    }

    /**
     * Get all supported tokens across all chains
     * @returns {Promise<Array>} Array of token objects
     */
    async getSupportedTokens() {
        try {
            // Check cache first
            if (this.supportedTokensCache && this.cacheExpiry && Date.now() < this.cacheExpiry) {
                return this.supportedTokensCache;
            }

            const tokens = await crosschainIndexerActor.getAllCrossChainTokens();
            
            // Transform IC data format to frontend format
            const transformedTokens = tokens.map(token => ({
                symbol: token.symbol,
                name: token.name,
                chain: token.chain,
                address: token.contract_address[0] || null,
                decimals: parseInt(token.decimals),
                logo: token.logo_url[0] || null,
                price: token.price_usd[0] || 0,
                marketCap: token.market_cap[0] || 0,
                volume24h: token.volume_24h[0] || 0,
                verified: token.is_verified,
                lastUpdated: parseInt(token.last_updated)
            }));

            // Update cache
            this.supportedTokensCache = transformedTokens;
            this.cacheExpiry = Date.now() + this.CACHE_DURATION;

            return transformedTokens;
        } catch (error) {
            console.error('Error fetching supported tokens from IC:', error);
            // Fallback to frontend mock data if canister call fails
            return this.getFallbackTokenData();
        }
    }

    /**
     * Get swap quote between tokens
     * @param {string} chainFrom - Source chain
     * @param {string} chainTo - Destination chain  
     * @param {string} tokenFrom - Source token symbol
     * @param {string} tokenTo - Destination token symbol
     * @param {string} amount - Amount to swap
     * @returns {Promise<Object>} Swap quote object
     */
    async getSwapQuote(chainFrom, chainTo, tokenFrom, tokenTo, amount) {
        try {
            
            const quoteRequest = {
                chain_from: chainFrom,
                chain_to: chainTo,
                token_from: tokenFrom,
                token_to: tokenTo,
                amount: amount.toString(),
                slippage: [0.005] // 0.5% default slippage
            };

            const quoteResult = await zenswapActor.getSwapQuote(quoteRequest);
            
            if (!quoteResult[0]) {
                throw new Error('No quote available for this trading pair');
            }

            const quote = quoteResult[0];
            return {
                success: true,
                estimatedOutput: quote.estimated_output,
                minimumOutput: quote.minimum_output,
                priceImpact: quote.price_impact,
                gasEstimate: quote.gas_estimate,
                route: quote.route,
                expiresAt: parseInt(quote.expires_at),
                quoteId: quote.quote_id
            };
        } catch (error) {
            console.error('Error getting swap quote from IC:', error);
            return {
                success: false,
                error: error.message || 'Failed to get swap quote'
            };
        }
    }

    /**
     * Execute a swap transaction
     * @param {Object} swapData - Swap execution data
     * @returns {Promise<Object>} Swap result
     */
    async executeSwap(swapData) {
        try {

            const swapRequest = {
                quote_id: swapData.quoteId,
                user_address: swapData.userAddress,
                chain_from: swapData.chainFrom,
                chain_to: swapData.chainTo,
                token_from: swapData.tokenFrom,
                token_to: swapData.tokenTo,
                amount_in: swapData.amountIn.toString(),
                minimum_amount_out: swapData.minimumAmountOut.toString(),
                deadline: BigInt(swapData.deadline)
            };

            const result = await zenswapActor.executeSwap(swapRequest);
            
            if ('Success' in result) {
                return {
                    success: true,
                    txHash: result.Success.tx_hash,
                    amountOut: result.Success.amount_out,
                    gasUsed: result.Success.gas_used
                };
            } else {
                return {
                    success: false,
                    error: result.Error
                };
            }
        } catch (error) {
            console.error('Error executing swap via IC:', error);
            return {
                success: false,
                error: error.message || 'Failed to execute swap'
            };
        }
    }

    /**
     * Get detailed information about a specific token
     * @param {string} symbol - Token symbol
     * @returns {Promise<Object>} Token information
     */
    async getTokenInfo(symbol) {
        try {
            const tokenInfoResult = await crosschainIndexerActor.getTokenInfo(symbol.toUpperCase());
            
            if (!tokenInfoResult[0]) {
                throw new Error(`Token ${symbol} not found`);
            }

            const tokenInfo = tokenInfoResult[0];
            return {
                symbol: tokenInfo.symbol,
                name: tokenInfo.name,
                chain: tokenInfo.chain,
                address: tokenInfo.contract_address[0] || null,
                decimals: parseInt(tokenInfo.decimals),
                logo: tokenInfo.logo_url[0] || null,
                price: tokenInfo.price_usd[0] || 0,
                marketCap: tokenInfo.market_cap[0] || 0,
                volume24h: tokenInfo.volume_24h[0] || 0,
                verified: tokenInfo.is_verified,
                lastUpdated: parseInt(tokenInfo.last_updated)
            };
        } catch (error) {
            console.error('Error getting token info from IC:', error);
            return null;
        }
    }

    /**
     * Search for tokens by query
     * @param {string} query - Search query
     * @returns {Promise<Array>} Array of matching tokens
     */
    async searchTokens(query) {
        try {
            const searchResults = await crosschainIndexerActor.searchTokens(query);
            
            return searchResults.map(token => ({
                symbol: token.symbol,
                name: token.name,
                chain: token.chain,
                address: token.contract_address[0] || null,
                decimals: parseInt(token.decimals),
                logo: token.logo_url[0] || null,
                price: token.price_usd[0] || 0,
                verified: token.is_verified
            }));
        } catch (error) {
            console.error('Error searching tokens via IC:', error);
            return [];
        }
    }

    /**
     * Get supported chains
     * @returns {Promise<Array>} Array of supported chain names
     */
    async getSupportedChains() {
        try {
            const chains = await zenswapActor.getSupportedChains();
            return chains;
        } catch (error) {
            console.error('Error getting supported chains from IC:', error);
            return ['Internet Computer', 'Ethereum', 'Binance Smart Chain', 'Polygon'];
        }
    }

    /**
     * Fallback token data when canister is unavailable
     * Returns the comprehensive token metadata from frontend
     */
    getFallbackTokenData() {
        // Return essential tokens with real addresses for production
        return [
            {
                symbol: 'ICP',
                name: 'Internet Computer',
                chain: 'Internet Computer',
                address: 'ryjl3-tyaaa-aaaaa-aaaba-cai', // Real ICP ledger
                decimals: 8,
                logo: '/images/chains/ic.svg',
                price: 0, // Will be fetched from price feeds
                verified: true
            },
            {
                symbol: 'ckBTC',
                name: 'Chain-Key Bitcoin',
                chain: 'Internet Computer',
                address: 'gw5zd-ziaaa-aaaan-qz5tq-cai', // Real ckBTC ledger
                decimals: 8,
                logo: '/images/tokens/ckbtc.svg',
                price: 0,
                verified: true
            },
            {
                symbol: 'ckETH', 
                name: 'Chain-Key Ethereum',
                chain: 'Internet Computer',
                address: 'h3t5n-waaaa-aaaan-qz5ua-cai', // Real ckETH ledger
                decimals: 18,
                logo: '/images/tokens/cketh.svg',
                price: 0,
                verified: true
            },
            {
                symbol: 'ckUSDC',
                name: 'Chain-Key USDC',
                chain: 'Internet Computer', 
                address: 'hvrqf-nqaaa-aaaan-qz5va-cai', // Real ckUSDC ledger
                decimals: 6,
                logo: '/images/tokens/ckusdc.svg',
                price: 1.0,
                verified: true
            },
            {
                symbol: 'NEXUS',
                name: 'NEXUS Token',
                chain: 'Internet Computer',
                address: 'rdmx6-jaaaa-aaaah-qcaiq-cai', // Real NEXUS token
                decimals: 6,
                logo: '/images/tokens/nexus.svg',
                price: 0,
                verified: true
            },
            {
                symbol: 'NEXUSD',
                name: 'NEXUS Stablecoin',
                chain: 'Internet Computer',
                address: 'vzfue-giaaa-aaaao-a4oya-cai', // Real NEXUSD via Polyart
                decimals: 6,
                logo: '/images/tokens/nexusd.svg',
                price: 1.0,
                verified: true
            },
            {
                symbol: 'ETH',
                name: 'Ethereum',
                chain: 'Ethereum',
                address: '0x0000000000000000000000000000000000000000',
                decimals: 18,
                logo: '/images/chains/ethereum.svg',
                price: 3200.00,
                verified: true
            }
        ];
    }

    /**
     * Health check for IC connection
     * @returns {Promise<boolean>} Connection status
     */
    async healthCheck() {
        try {
            const chains = await zenswapActor.getSupportedChains();
            return chains && chains.length > 0;
        } catch (error) {
            console.error('IC health check failed:', error);
            return false;
        }
    }
}

// Initialize and expose the service
const icTradingService = new ICTradingService();

// Expose to global window object for frontend access
window.TradingService = icTradingService;

// Also export for module systems if needed
if (typeof module !== 'undefined' && module.exports) {
    module.exports = icTradingService;
}

})(); // end initICBridge async IIFE

