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
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : Array<TokenInfo> } |
  { 'err' : string };
export type Result_10 = { 'ok' : TradeResult } |
  { 'err' : string };
export type Result_11 = { 'ok' : SwapResult } |
  { 'err' : string };
export type Result_12 = { 'ok' : TokenInfo } |
  { 'err' : string };
export type Result_13 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<CrossChainTokenInfo> } |
  { 'err' : string };
export type Result_3 = {
    'ok' : Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  } |
  { 'err' : string };
export type Result_4 = { 'ok' : SwapQuote } |
  { 'err' : string };
export type Result_5 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_6 = { 'ok' : Array<[ChainType, ChainType]> } |
  { 'err' : string };
export type Result_7 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'estimatedTime' : string,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_8 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_9 = {
    'ok' : {
      'bestQuote' : SwapQuote,
      'savingsPercent' : number,
      'allQuotes' : Array<SwapQuote>,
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
  'addCustomCrossChainToken' : ActorMethod<[ChainType, string], Result_13>,
  'addCustomTokenViaIndexer' : ActorMethod<[Principal], Result_12>,
  'enhancedCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result
  >,
  'executeSwap' : ActorMethod<[bigint, string, string, Principal], Result_11>,
  'executeSwapOnDEX' : ActorMethod<[string, string, bigint, string], Result_10>,
  'get1inchQuote' : ActorMethod<[string, string, bigint], Result_4>,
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
  'getAllCrossChainTokens' : ActorMethod<[], Result_2>,
  'getAvailableTokensFromIndexer' : ActorMethod<[], Result_1>,
  'getBestQuoteFromAllDEXs' : ActorMethod<[string, string, bigint], Result_9>,
  'getBridgeableTokens' : ActorMethod<[], Result_2>,
  'getCamelotQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getCetusQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_8
  >,
  'getCrossChainSwapStatus' : ActorMethod<[string], Result>,
  'getEnhancedCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_7
  >,
  'getFeeBalance' : ActorMethod<[], bigint>,
  'getICDexQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getICPSwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getInfinitySwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getJupiterQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getKongSwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getPancakeSwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getQuickSwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getRaydiumQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getRevenueStats' : ActorMethod<
    [],
    {
      'totalFeesCollected' : bigint,
      'profitsReserve' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getSonicQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getSupportedCrossChainRoutes' : ActorMethod<[], Result_6>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSushiSwapQuote' : ActorMethod<[string, string, bigint], Result_4>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result_5>,
  'getSwapEstimateWithIndexer' : ActorMethod<
    [Principal, Principal, bigint],
    Result_5
  >,
  'getTokenCountFromIndexer' : ActorMethod<[], Result_5>,
  'getTokensByChain' : ActorMethod<[ChainType], Result_2>,
  'getUniswapV3Quote' : ActorMethod<[string, string, bigint], Result_4>,
  'getVerifiedTokensForSwap' : ActorMethod<[], Result_1>,
  'getWrappedTokenPairs' : ActorMethod<[], Result_3>,
  'searchCrossChainTokens' : ActorMethod<[string], Result_2>,
  'searchTokensViaIndexer' : ActorMethod<[string], Result_1>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
