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
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_10 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_11 = {
    'ok' : {
      'bestQuote' : SwapQuote,
      'savingsPercent' : number,
      'allQuotes' : Array<SwapQuote>,
    }
  } |
  { 'err' : string };
export type Result_12 = { 'ok' : TradeResult } |
  { 'err' : string };
export type Result_13 = { 'ok' : SwapResult } |
  { 'err' : string };
export type Result_14 = {
    'ok' : {
      'fee' : bigint,
      'txId' : bigint,
      'amountOut' : bigint,
      'aiSavings' : number,
      'mevPrevented' : boolean,
    }
  } |
  { 'err' : string };
export type Result_15 = {
    'ok' : {
      'polyReceived' : bigint,
      'txId' : bigint,
      'message' : string,
      'ckbtcToTreasury' : bigint,
    }
  } |
  { 'err' : string };
export type Result_16 = { 'ok' : TokenInfo } |
  { 'err' : string };
export type Result_17 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<TokenInfo> } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<CrossChainTokenInfo> } |
  { 'err' : string };
export type Result_4 = { 'ok' : IntelligentSwapResult } |
  { 'err' : string };
export type Result_5 = {
    'ok' : Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  } |
  { 'err' : string };
export type Result_6 = { 'ok' : SwapQuote } |
  { 'err' : string };
export type Result_7 = { 'ok' : Array<[ChainType, ChainType]> } |
  { 'err' : string };
export type Result_8 = {
    'ok' : { 'ckbtcToTreasury' : bigint, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_9 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'estimatedTime' : string,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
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
  'addCustomCrossChainToken' : ActorMethod<[ChainType, string], Result_17>,
  'addCustomTokenViaIndexer' : ActorMethod<[Principal], Result_16>,
  'buyPolyHere' : ActorMethod<[Principal, bigint, bigint], Result_15>,
  'enhancedCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result
  >,
  'executeAIOptimizedBitcoinSwap' : ActorMethod<
    [bigint, string, string, Principal, string],
    Result_14
  >,
  'executeSwap' : ActorMethod<
    [bigint, string, string, [] | [Principal]],
    Result_13
  >,
  'executeSwapOnDEX' : ActorMethod<[string, string, bigint, string], Result_12>,
  'get1inchQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getAerodromeQuote' : ActorMethod<[string, string, bigint], Result_6>,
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
  'getAllCrossChainTokens' : ActorMethod<[], Result_3>,
  'getAllSupportedDexs' : ActorMethod<[], Array<string>>,
  'getAvailableTokensFromIndexer' : ActorMethod<[], Result_2>,
  'getBalancerPolygonQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getBalancerQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getBaseSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getBestQuoteFromAllDEXs' : ActorMethod<[string, string, bigint], Result_11>,
  'getBiSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getBitcoinL2Status' : ActorMethod<
    [],
    {
      'aiOptimization' : boolean,
      'active' : boolean,
      'quantumResistant' : boolean,
    }
  >,
  'getBridgeableTokens' : ActorMethod<[], Result_3>,
  'getCamelotQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getCetusQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_10
  >,
  'getCrossChainSwapStatus' : ActorMethod<[string], Result>,
  'getCurveFinanceQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getDydxQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getEcosystemMetrics' : ActorMethod<[], EcosystemMetrics>,
  'getEnhancedCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_9
  >,
  'getFeeBalance' : ActorMethod<[], bigint>,
  'getGMXQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getICDexQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getICPSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getInfinitySwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getJediSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getJupiterQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getKongSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getLiquidSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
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
  'getOrcaQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getPancakeSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getPangolinQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getPolyQuote' : ActorMethod<[Principal, bigint], Result_8>,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getQuickSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getRaydiumQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getRefFinanceQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getRevenueStats' : ActorMethod<[string], RevenueStats>,
  'getSonicQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getSpookySwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getStellaSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getSundaeSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getSupportedCrossChainRoutes' : ActorMethod<[], Result_7>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSushiSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result_1>,
  'getSwapEstimateWithIndexer' : ActorMethod<
    [Principal, Principal, bigint],
    Result_1
  >,
  'getSyncSwapQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getTokenCountFromIndexer' : ActorMethod<[], Result_1>,
  'getTokenPrice' : ActorMethod<[string, string], Result_1>,
  'getTokensByChain' : ActorMethod<[ChainType], Result_3>,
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
    {
      'totalFeesCollected' : bigint,
      'profitsReserve' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getTraderJoeQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getTurbosFinanceQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getUniswapV3Quote' : ActorMethod<[string, string, bigint], Result_6>,
  'getUserStats' : ActorMethod<[Principal], [] | [UserStats]>,
  'getVVSFinanceQuote' : ActorMethod<[string, string, bigint], Result_6>,
  'getVerifiedTokensForSwap' : ActorMethod<[], Result_2>,
  'getWrappedTokenPairs' : ActorMethod<[], Result_5>,
  'intelligentSwap' : ActorMethod<[Principal, Principal, bigint], Result_4>,
  'intelligentSwapBySymbol' : ActorMethod<[string, string, bigint], Result_4>,
  'processAIData' : ActorMethod<[], string>,
  'searchCrossChainTokens' : ActorMethod<[string], Result_3>,
  'searchTokensViaIndexer' : ActorMethod<[string], Result_2>,
  'setOneinchApiKey' : ActorMethod<[string], Result>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result>,
  'swapTokens' : ActorMethod<[string, string, bigint], Result_1>,
  'transformHttpResponse' : ActorMethod<
    [{ 'context' : Uint8Array | number[], 'response' : HttpResponsePayload }],
    HttpResponsePayload
  >,
  'updateDexCanisterId' : ActorMethod<[string, string], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
