import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type ChainType = { 'ICP' : null } |
  { 'Ethereum' : null } |
  { 'Solana' : null };
export interface CrossChainTokenInfo {
  'fee' : bigint,
  'decimals' : number,
  'icpWrappedPrincipal' : [] | [Principal],
  'marketCap' : [] | [bigint],
  'tokenStandard' : string,
  'metadata' : Array<[string, string]>,
  'chain' : ChainType,
  'name' : string,
  'lastUpdated' : bigint,
  'nativeAddress' : string,
  'volume24h' : [] | [bigint],
  'totalSupply' : bigint,
  'isActive' : boolean,
  'bridgeSupported' : boolean,
  'logoUrl' : [] | [string],
  'isVerified' : boolean,
  'symbol' : string,
  'liquidityPools' : Array<string>,
}
export interface EcosystemMetrics {
  'revenueGrowthRate' : number,
  'averageTransactionTime' : number,
  'marketShare' : number,
  'systemUptime' : number,
  'totalValueLocked' : bigint,
  'dailyActiveUsers' : bigint,
  'userRetentionRate' : number,
}
export interface HttpHeader { 'value' : string, 'name' : string }
export interface HttpResponsePayload {
  'status' : bigint,
  'body' : Uint8Array | number[],
  'headers' : Array<HttpHeader>,
}
export interface IntelligentSwapResult {
  'fee' : bigint,
  'txId' : bigint,
  'costSavings' : number,
  'amountIn' : bigint,
  'routeType' : NexusRouteType,
  'amountOut' : bigint,
  'executionTime' : bigint,
  'route' : Array<string>,
}
export type NexusRouteType = { 'NexusOptimized' : null } |
  { 'TraditionalFallback' : null };
export interface OptimizationImpact {
  'totalGasSaved' : bigint,
  'totalUsdSaved' : number,
  'environmentalImpact' : bigint,
  'nexusSuccessRate' : number,
  'userSatisfactionScore' : number,
  'traditionalFallbackRate' : number,
}
export type Result = { 'ok' : bigint } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_10 = {
    'ok' : { 'ckbtcToTreasury' : bigint, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_11 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'estimatedTime' : string,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_12 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_13 = {
    'ok' : {
      'bestQuote' : SwapQuote,
      'savingsPercent' : number,
      'allQuotes' : Array<SwapQuote>,
    }
  } |
  { 'err' : string };
export type Result_14 = { 'ok' : TradeResult } |
  { 'err' : string };
export type Result_15 = {
    'ok' : {
      'fee' : bigint,
      'txId' : bigint,
      'amountOut' : bigint,
      'aiSavings' : number,
      'mevPrevented' : boolean,
    }
  } |
  { 'err' : string };
export type Result_16 = {
    'ok' : {
      'polyReceived' : bigint,
      'txId' : bigint,
      'message' : string,
      'ckbtcToTreasury' : bigint,
    }
  } |
  { 'err' : string };
export type Result_17 = { 'ok' : TokenInfo } |
  { 'err' : string };
export type Result_18 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export type Result_2 = { 'ok' : SwapResult } |
  { 'err' : string };
export type Result_3 = { 'ok' : null } |
  { 'err' : string };
export type Result_4 = { 'ok' : Array<TokenInfo> } |
  { 'err' : string };
export type Result_5 = { 'ok' : Array<CrossChainTokenInfo> } |
  { 'err' : string };
export type Result_6 = { 'ok' : IntelligentSwapResult } |
  { 'err' : string };
export type Result_7 = {
    'ok' : Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  } |
  { 'err' : string };
export type Result_8 = { 'ok' : SwapQuote } |
  { 'err' : string };
export type Result_9 = { 'ok' : Array<[ChainType, ChainType]> } |
  { 'err' : string };
export interface RevenueStats {
  'nexusRoutingSuccessRate' : number,
  'totalVolume' : bigint,
  'averageFeePerTx' : number,
  'gasOptimizationSavings' : bigint,
  'period' : string,
  'totalFees' : bigint,
  'topTokenPairs' : Array<[string, string, bigint]>,
  'profitMargin' : number,
  'totalTransactions' : bigint,
}
export interface SwapQuote {
  'dex' : string,
  'priceImpact' : number,
  'estimatedGas' : bigint,
  'amountOut' : bigint,
  'route' : Array<string>,
}
export interface SwapResult {
  'fee' : bigint,
  'txId' : bigint,
  'amountIn' : bigint,
  'amountOut' : bigint,
  'route' : Array<string>,
}
export interface TokenInfo {
  'fee' : bigint,
  'principal' : Principal,
  'decimals' : number,
  'metadata' : Array<[string, string]>,
  'name' : string,
  'lastUpdated' : bigint,
  'totalSupply' : bigint,
  'allowanceSupported' : boolean,
  'logoUrl' : [] | [string],
  'isVerified' : boolean,
  'standard' : string,
  'symbol' : string,
}
export interface TradeResult {
  'dex' : string,
  'transaction_hash' : string,
  'amount_out' : bigint,
  'fee_paid' : bigint,
  'price_impact' : number,
  'amount_in' : bigint,
}
export interface UserStats {
  'totalVolume' : bigint,
  'averageTransactionSize' : bigint,
  'userId' : Principal,
  'preferredTokenPairs' : Array<[string, string]>,
  'lifetimeValue' : number,
  'totalSavingsDelivered' : number,
  'firstTransactionDate' : bigint,
  'lastTransactionDate' : bigint,
  'loyaltyTier' : string,
  'totalTransactions' : bigint,
}
export interface _SERVICE {
  'addCustomCrossChainToken' : ActorMethod<[ChainType, string], Result_18>,
  'addCustomTokenViaIndexer' : ActorMethod<[Principal], Result_17>,
  'addSupportedToken' : ActorMethod<[string, string], Result_1>,
  'buyPolyHere' : ActorMethod<[Principal, bigint, bigint], Result_16>,
  'completeErc20Swap' : ActorMethod<[string, string], Result_2>,
  'completeSpLSwap' : ActorMethod<[string, string], Result_2>,
  'computeOptimalHops' : ActorMethod<[string, string], Array<string>>,
  'depositToken' : ActorMethod<[string, bigint], Result>,
  'enhancedCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_1
  >,
  'executeAIOptimizedBitcoinSwap' : ActorMethod<
    [bigint, string, string, Principal, string],
    Result_15
  >,
  'executeBitcoinSwap' : ActorMethod<[bigint, string, string], Result_2>,
  'executeMultiHopSwap' : ActorMethod<
    [bigint, Array<string>, [] | [Principal]],
    Result_2
  >,
  'executeSwap' : ActorMethod<
    [bigint, string, string, [] | [Principal]],
    Result_2
  >,
  'executeSwapKongFast' : ActorMethod<[bigint, string, string], Result_2>,
  'executeSwapOnDEX' : ActorMethod<[string, string, bigint, string], Result_14>,
  'get1inchQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getAerodromeQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getAggregatedLiquidity' : ActorMethod<
    [string],
    {
      'totalLiquidity' : bigint,
      'bestRate' : number,
      'sources' : Array<
        { 'apy' : number, 'dex' : string, 'liquidity' : bigint }
      >,
    }
  >,
  'getAllCrossChainTokens' : ActorMethod<[], Result_5>,
  'getAllSupportedDexs' : ActorMethod<[], Array<string>>,
  'getAvailableTokensFromIndexer' : ActorMethod<[], Result_4>,
  'getBalancerPolygonQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getBalancerQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getBaseSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getBestQuoteFromAllDEXs' : ActorMethod<[string, string, bigint], Result_13>,
  'getBiSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getBitcoinL2Status' : ActorMethod<
    [],
    {
      'aiOptimization' : boolean,
      'active' : boolean,
      'quantumResistant' : boolean,
    }
  >,
  'getBridgeableTokens' : ActorMethod<[], Result_5>,
  'getCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_12
  >,
  'getCrossChainSwapStatus' : ActorMethod<[string], Result_1>,
  'getCurveFinanceQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getCurveQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getDydxQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getEcosystemMetrics' : ActorMethod<[], EcosystemMetrics>,
  'getEnhancedCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_11
  >,
  'getExtraTokenRegistry' : ActorMethod<[], Array<[string, string]>>,
  'getFeeBalance' : ActorMethod<[], bigint>,
  'getGMXQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getICDexQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getICPSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getInfinitySwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getJediSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getJupiterQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getKongSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getLiquidSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getLiveMetrics' : ActorMethod<
    [],
    {
      'nexusOptimizationRate' : number,
      'transactionsToday' : bigint,
      'activeUsersToday' : bigint,
      'averageSavingsDelivered' : number,
      'systemStatus' : string,
    }
  >,
  'getOptimizationImpact' : ActorMethod<[], OptimizationImpact>,
  'getOrcaQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getOsmosisQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getPancakeSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getPangolinQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getPolyQuote' : ActorMethod<[Principal, bigint], Result_10>,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getRaydiumQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getRefFinanceQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getRevenueStats' : ActorMethod<[string], RevenueStats>,
  'getSonicQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getSpookySwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getStellaSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getSundaeSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getSupportedCrossChainRoutes' : ActorMethod<[], Result_9>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result>,
  'getSwapEstimateWithIndexer' : ActorMethod<
    [Principal, Principal, bigint],
    Result
  >,
  'getSyncSwapQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getTokenCountFromIndexer' : ActorMethod<[], Result>,
  'getTokenPrice' : ActorMethod<[string, string], Result>,
  'getTokensByChain' : ActorMethod<[ChainType], Result_5>,
  'getTotalRevenue' : ActorMethod<
    [],
    {
      'gasSavingsDelivered' : bigint,
      'dailyRevenue' : bigint,
      'totalFees' : bigint,
      'weeklyRevenue' : bigint,
      'monthlyRevenue' : bigint,
      'userCount' : bigint,
      'transactionCount' : bigint,
    }
  >,
  'getTotalRevenueStats' : ActorMethod<
    [],
    { 'totalFeesCollected' : bigint, 'totalProfitsDistributed' : bigint }
  >,
  'getTraderJoeQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getTransactionCount' : ActorMethod<[], bigint>,
  'getTreasuryPrincipal' : ActorMethod<[], Principal>,
  'getTurbosFinanceQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getUniswapV3Quote' : ActorMethod<[string, string, bigint], Result_8>,
  'getUserBalances' : ActorMethod<
    [],
    { 'icpBalance' : bigint, 'wlfiBalance' : bigint }
  >,
  'getUserStats' : ActorMethod<[Principal], [] | [UserStats]>,
  'getVVSFinanceQuote' : ActorMethod<[string, string, bigint], Result_8>,
  'getVerifiedTokensForSwap' : ActorMethod<[], Result_4>,
  'getWLFIPoolStatus' : ActorMethod<
    [],
    {
      'tokenReserve' : bigint,
      'spotPriceWLFIperICP' : bigint,
      'oracleEnabled' : boolean,
      'icpReserve' : bigint,
      'realIcpBalance' : bigint,
      'lastSyncTime' : bigint,
    }
  >,
  'getWrappedTokenPairs' : ActorMethod<[], Result_7>,
  'initiateErc20Swap' : ActorMethod<[string, string, string, bigint], Result_1>,
  'initiateSpLSwap' : ActorMethod<[string, string, string, bigint], Result_1>,
  'intelligentSwap' : ActorMethod<[Principal, Principal, bigint], Result_6>,
  'intelligentSwapBySymbol' : ActorMethod<[string, string, bigint], Result_6>,
  'processAIData' : ActorMethod<[], string>,
  'purgeInvalidTokenRegistry' : ActorMethod<[], Result>,
  'removeSupportedToken' : ActorMethod<[string], Result_1>,
  'searchCrossChainTokens' : ActorMethod<[string], Result_5>,
  'searchTokensViaIndexer' : ActorMethod<[string], Result_4>,
  'setOneinchApiKey' : ActorMethod<[string], Result_1>,
  'setPriceOracleEnabled' : ActorMethod<[boolean], Result_3>,
  'setTreasuryPrincipal' : ActorMethod<[Principal], Result_3>,
  'setWLFIReserves' : ActorMethod<[bigint, bigint], Result_3>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result_1>,
  'swapFromInternalBalance' : ActorMethod<[string, string, bigint], Result_2>,
  'swapTokens' : ActorMethod<[string, string, bigint], Result>,
  'transformHttpResponse' : ActorMethod<
    [{ 'context' : Uint8Array | number[], 'response' : HttpResponsePayload }],
    HttpResponsePayload
  >,
  'updateDexCanisterId' : ActorMethod<[string, string], Result_1>,
  'withdrawToken' : ActorMethod<[string, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
