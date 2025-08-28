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
export type Result_2 = { 'ok' : Array<CrossChainTokenInfo> } |
  { 'err' : string };
export type Result_3 = {
    'ok' : Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  } |
  { 'err' : string };
export type Result_4 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_5 = { 'ok' : Array<[ChainType, ChainType]> } |
  { 'err' : string };
export type Result_6 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'estimatedTime' : string,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_7 = {
    'ok' : {
      'estimatedOutput' : bigint,
      'swapFee' : bigint,
      'bridgeFee' : bigint,
      'route' : Array<string>,
    }
  } |
  { 'err' : string };
export type Result_8 = { 'ok' : TokenInfo } |
  { 'err' : string };
export type Result_9 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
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
export interface _SERVICE {
  'addCustomCrossChainToken' : ActorMethod<[ChainType, string], Result_9>,
  'addCustomTokenViaIndexer' : ActorMethod<[Principal], Result_8>,
  'enhancedCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result
  >,
  'getAllCrossChainTokens' : ActorMethod<[], Result_2>,
  'getAvailableTokensFromIndexer' : ActorMethod<[], Result_1>,
  'getBridgeableTokens' : ActorMethod<[], Result_2>,
  'getCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_7
  >,
  'getCrossChainSwapStatus' : ActorMethod<[string], Result>,
  'getEnhancedCrossChainSwapEstimate' : ActorMethod<
    [ChainType, string, ChainType, string, bigint],
    Result_6
  >,
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getSupportedCrossChainRoutes' : ActorMethod<[], Result_5>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result_4>,
  'getSwapEstimateWithIndexer' : ActorMethod<
    [Principal, Principal, bigint],
    Result_4
  >,
  'getTokenCountFromIndexer' : ActorMethod<[], Result_4>,
  'getTokensByChain' : ActorMethod<[ChainType], Result_2>,
  'getVerifiedTokensForSwap' : ActorMethod<[], Result_1>,
  'getWrappedTokenPairs' : ActorMethod<[], Result_3>,
  'searchCrossChainTokens' : ActorMethod<[string], Result_2>,
  'searchTokensViaIndexer' : ActorMethod<[string], Result_1>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
