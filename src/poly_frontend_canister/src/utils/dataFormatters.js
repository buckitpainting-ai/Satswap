/**
 * Formats chain liquidity metrics from canister response format to frontend format
 * @param {Object} chainMetrics - Chain metrics from the backend
 * @returns {Object} Formatted metrics for frontend consumption
 */
export const formatLiquidityMetrics = (chainMetrics) => {
  return {
    chainId: chainMetrics.chainId,
    chainName: chainMetrics.chainName || chainMetrics.chainId,
    tvl: Number(chainMetrics.tvl),
    volume24h: Number(chainMetrics.volume24h || 0),
    tokens: chainMetrics.tokens || 0,
    bridges: chainMetrics.bridges || 0,
    lastUpdated: Number(chainMetrics.lastUpdated || 0)
  };
};

/**
 * Formats token data from canister response format to frontend format
 * @param {Object} tokenData - Token data from the backend
 * @returns {Object} Formatted token data for frontend consumption
 */
export const formatTokenData = (tokenData) => {
  return {
    chainId: tokenData.chainId,
    tokenAddress: tokenData.tokenAddress || '',
    tokenSymbol: tokenData.tokenSymbol,
    liquidityUsd: Number(tokenData.liquidityUsd),
    volume24h: Number(tokenData.volume24h || 0),
    priceUsd: Number(tokenData.priceUsd || 0),
    marketShare: Number(tokenData.marketShare || 0),
    lastUpdated: Number(tokenData.lastUpdated || 0)
  };
};

/**
 * Formats bridge data from canister response format to frontend format
 * @param {Object} bridgeData - Bridge data from the backend
 * @returns {Object} Formatted bridge data for frontend consumption
 */
export const formatBridgeData = (bridgeData) => {
  return {
    bridgeId: bridgeData.bridgeId,
    bridgeName: bridgeData.bridgeName || bridgeData.bridgeId,
    sourceChain: bridgeData.sourceChain,
    destinationChain: bridgeData.destinationChain,
    tokenSymbol: bridgeData.tokenSymbol,
    totalValueLocked: Number(bridgeData.totalValueLocked || 0),
    sourceChainLocked: Number(bridgeData.sourceChainLocked || 0),
    destChainLocked: Number(bridgeData.destChainLocked || 0),
    volumeBridged24h: Number(bridgeData.volumeBridged24h || 0),
    averageFee: Number(bridgeData.averageFee || 0),
    averageTransferTime: Number(bridgeData.averageTransferTime || 0),
    successRate: Number(bridgeData.successRate || 0),
    utilization24h: Number(bridgeData.utilization24h || 0),
    healthScore: Number(bridgeData.healthScore || 0),
    status: bridgeData.status || 'Unknown',
    lastUpdated: Number(bridgeData.lastUpdated || 0)
  };
};

/**
 * Formats liquidity alert data from canister response format to frontend format
 * @param {Object} alertData - Alert data from the backend
 * @returns {Object} Formatted alert data for frontend consumption
 */
export const formatAlertData = (alertData) => {
  return {
    alertId: alertData.id,
    alertType: alertData.type,
    severity: alertData.severity,
    description: alertData.description,
    chainId: alertData.chainId,
    tokenId: alertData.tokenId,
    bridgeId: alertData.bridgeId,
    timestamp: Number(alertData.timestamp),
    isAcknowledged: alertData.isAcknowledged || false
  };
};

/**
 * Formats liquidity pool data from canister response format to frontend format
 * @param {Object} poolData - Pool data from the backend
 * @returns {Object} Formatted pool data for frontend consumption
 */
export const formatPoolData = (poolData) => {
  return {
    poolId: poolData.poolId,
    chainId: poolData.chainId,
    poolName: poolData.poolName || '',
    protocol: poolData.protocol || '',
    tokens: poolData.tokens || [],
    tvl: Number(poolData.tvl || 0),
    volume24h: Number(poolData.volume24h || 0),
    apr: Number(poolData.apr || 0),
    lastUpdated: Number(poolData.lastUpdated || 0)
  };
};

export default {
  formatLiquidityMetrics,
  formatTokenData,
  formatBridgeData,
  formatAlertData,
  formatPoolData
};
