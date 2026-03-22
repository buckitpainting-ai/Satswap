import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface BridgeOperation {
  'id' : string,
  'fee' : bigint,
  'status' : BridgeStatus,
  'toChain' : ChainType,
  'fromAddress' : string,
  'timestamp' : bigint,
  'txHash' : [] | [string],
  'fromToken' : string,
  'toAddress' : string,
  'amount' : bigint,
  'toToken' : string,
  'fromChain' : ChainType,
}
export type BridgeStatus = { 'Failed' : string } |
  { 'Processing' : null } |
  { 'Completed' : null } |
  { 'Pending' : null };
export type ChainType = { 'BNB' : null } |
  { 'ICP' : null } |
  { 'Base' : null } |
  { 'Ethereum' : null } |
  { 'Solana' : null } |
  { 'Bitcoin' : null } |
  { 'Dogecoin' : null } |
  { 'Polygon' : null } |
  { 'Arbitrum' : null } |
  { 'Avalanche' : null };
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
export type RegisterSplResult = { 'ok' : Principal } |
  { 'err' : string };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : BridgeOperation } |
  { 'err' : string };
export type Result_2 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export interface _SERVICE {
  'addCustomToken' : ActorMethod<[ChainType, string], Result_2>,
  'addPlatformCanister' : ActorMethod<[Principal], Result>,
  'bootstrapCrossChainTokens' : ActorMethod<[], bigint>,
  'discoverTokenWithMetadata' : ActorMethod<[ChainType, string], Result_2>,
  'getAllCrossChainTokens' : ActorMethod<[], Array<CrossChainTokenInfo>>,
  'getBridgeStatus' : ActorMethod<[string], Result_1>,
  'getBridgeableTokens' : ActorMethod<[], Array<CrossChainTokenInfo>>,
  'getRuneByTxid' : ActorMethod<[string], [] | [CrossChainTokenInfo]>,
  'getRunesByName' : ActorMethod<[], Array<CrossChainTokenInfo>>,
  'getSplTokenRegistry' : ActorMethod<[], Array<[string, Principal]>>,
  'getStats' : ActorMethod<
    [],
    {
      'lastSolanaScan' : bigint,
      'totalTokens' : bigint,
      'ethereumTokens' : bigint,
      'scanInProgress' : boolean,
      'solanaTokens' : bigint,
      'icpTokens' : bigint,
      'lastEthereumScan' : bigint,
      'bridgeableTokens' : bigint,
    }
  >,
  'getSupportedBridgeRoutes' : ActorMethod<[], Array<[ChainType, ChainType]>>,
  'getTokenByAddress' : ActorMethod<
    [ChainType, string],
    [] | [CrossChainTokenInfo]
  >,
  'getTokensByChain' : ActorMethod<[ChainType], Array<CrossChainTokenInfo>>,
  'getWrappedTokenPairs' : ActorMethod<
    [],
    Array<[CrossChainTokenInfo, CrossChainTokenInfo]>
  >,
  'health' : ActorMethod<
    [],
    {
      'status' : string,
      'lastActivity' : bigint,
      'totalTokens' : bigint,
      'version' : string,
    }
  >,
  'indexRuneEtching' : ActorMethod<
    [string, string, string, bigint, bigint],
    undefined
  >,
  'initiateCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, string, string, bigint],
    Result_1
  >,
  'registerSplToken' : ActorMethod<
    [string, string, string, number, string],
    RegisterSplResult
  >,
  'searchCrossChainTokens' : ActorMethod<[string], Array<CrossChainTokenInfo>>,
  'setSplTemplateWasm' : ActorMethod<[Uint8Array | number[]], Result>,
  'startEthereumScan' : ActorMethod<[], string>,
  'startSolanaScan' : ActorMethod<[], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
