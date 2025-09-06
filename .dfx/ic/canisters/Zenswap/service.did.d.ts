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
export type Result = { 'ok' : bigint } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_10 = {
    'ok' : {
      'bestQuote' : SwapQuote,
      'savingsPercent' : number,
      'allQuotes' : Array<SwapQuote>,
    }
  } |
  { 'err' : string };
export type Result_11 = { 'ok' : TradeResult } |
  { 'err' : string };
export type Result_12 = { 'ok' : SwapResult } |
  { 'err' : string };
export type Result_13 = {
    'ok' : {
      'fee' : bigint,
      'txId' : bigint,
      'amountOut' : bigint,
      'aiSavings' : number,
      'mevPrevented' : boolean,
    }
  } |
  { 'err' : string };
export type Result_14 = {
    'ok' : {
      'polyReceived' : bigint,
      'txId' : bigint,
      'message' : string,
      'ckbtcToTreasury' : bigint,
    }
  } |
  { 'err' : string };
export type Result_15 = { 'ok' : TokenInfo } |
  { 'err' : string };
export type Result_16 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<TokenInfo> } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<CrossChainTokenInfo> } |
  { 'err' : string };
export type Result_4 = {
    'ok' : Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  } |
  { 'err' : string };
export type Result_5 = { 'ok' : SwapQuote } |
  { 'err' : string };
export type Result_6 = { 'ok' : Array<[ChainType, ChainType]> } |
  { 'err' : string };
export type Result_7 = {
    'ok' : { 'ckbtcToTreasury' : bigint, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_8 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'estimatedTime' : string,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_9 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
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
export interface _SERVICE {
  'addCustomCrossChainToken' : ActorMethod<[ChainType, string], Result_16>,
  'addCustomTokenViaIndexer' : ActorMethod<[Principal], Result_15>,
  'buyPolyHere' : ActorMethod<[Principal, bigint, bigint], Result_14>,
  'enhancedCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_1
  >,
  'executeAIOptimizedBitcoinSwap' : ActorMethod<
    [bigint, string, string, Principal, string],
    Result_13
  >,
  'executeSwap' : ActorMethod<[bigint, string, string, Principal], Result_12>,
  'executeSwapOnDEX' : ActorMethod<[string, string, bigint, string], Result_11>,
  'get1inchQuote' : ActorMethod<[string, string, bigint], Result_5>,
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
  'getBestQuoteFromAllDEXs' : ActorMethod<[string, string, bigint], Result_10>,
  'getBitcoinL2Status' : ActorMethod<
    [],
    {
      'aiOptimization' : boolean,
      'active' : boolean,
      'quantumResistant' : boolean,
    }
  >,
  'getBridgeableTokens' : ActorMethod<[], Result_3>,
  'getCamelotQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getCetusQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_9
  >,
  'getCrossChainSwapStatus' : ActorMethod<[string], Result_1>,
  'getEnhancedCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_8
  >,
  'getFeeBalance' : ActorMethod<[], bigint>,
  'getICDexQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getICPSwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getInfinitySwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getJupiterQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getKongSwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getPancakeSwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getPolyQuote' : ActorMethod<[Principal, bigint], Result_7>,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getQuickSwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getRaydiumQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getRevenueStats' : ActorMethod<
    [],
    {
      'totalFeesCollected' : bigint,
      'profitsReserve' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getSonicQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getSupportedCrossChainRoutes' : ActorMethod<[], Result_6>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSushiSwapQuote' : ActorMethod<[string, string, bigint], Result_5>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result>,
  'getSwapEstimateWithIndexer' : ActorMethod<
    [Principal, Principal, bigint],
    Result
  >,
  'getTokenCountFromIndexer' : ActorMethod<[], Result>,
  'getTokenPrice' : ActorMethod<[string, string], Result>,
  'getTokensByChain' : ActorMethod<[ChainType], Result_3>,
  'getUniswapV3Quote' : ActorMethod<[string, string, bigint], Result_5>,
  'getVerifiedTokensForSwap' : ActorMethod<[], Result_2>,
  'getWrappedTokenPairs' : ActorMethod<[], Result_4>,
  'searchCrossChainTokens' : ActorMethod<[string], Result_3>,
  'searchTokensViaIndexer' : ActorMethod<[string], Result_2>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result_1>,
  'swapTokens' : ActorMethod<[string, string, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
