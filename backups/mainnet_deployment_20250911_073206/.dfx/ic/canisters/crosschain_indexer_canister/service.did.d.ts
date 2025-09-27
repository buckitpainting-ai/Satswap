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
export type Result = { 'ok' : BridgeOperation } |
  { 'err' : string };
export type Result_1 = { 'ok' : CrossChainTokenInfo } |
  { 'err' : string };
export interface _SERVICE {
  'addCustomToken' : ActorMethod<[ChainType, string], Result_1>,
  'bootstrapCrossChainTokens' : ActorMethod<[], bigint>,
  'discoverTokenWithMetadata' : ActorMethod<[ChainType, string], Result_1>,
  'getAllCrossChainTokens' : ActorMethod<[], Array<CrossChainTokenInfo>>,
  'getBridgeStatus' : ActorMethod<[string], Result>,
  'getBridgeableTokens' : ActorMethod<[], Array<CrossChainTokenInfo>>,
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
  'initiateCrossChainSwap' : ActorMethod<
    [ChainType, string, ChainType, string, string, string, bigint],
    Result
  >,
  'searchCrossChainTokens' : ActorMethod<[string], Array<CrossChainTokenInfo>>,
  'startEthereumScan' : ActorMethod<[], string>,
  'startSolanaScan' : ActorMethod<[], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
