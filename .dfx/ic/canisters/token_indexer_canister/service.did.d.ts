import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : TokenInfo } |
  { 'err' : string };
export interface TokenInfo {
  'fee' : bigint,
  'principal' : Principal,
  'decimals' : number,
  'name' : string,
  'lastUpdated' : bigint,
  'totalSupply' : bigint,
  'isActive' : boolean,
  'tokenType' : string,
  'symbol' : string,
}
export interface _SERVICE {
  'bootstrapKnownTokens' : ActorMethod<[], bigint>,
  'clearCache' : ActorMethod<[], string>,
  'discoverTokensInRange' : ActorMethod<[bigint, bigint], bigint>,
  'getActiveTokens' : ActorMethod<[], Array<TokenInfo>>,
  'getAllTokens' : ActorMethod<[], Array<TokenInfo>>,
  'getScanProgress' : ActorMethod<
    [],
    {
      'totalTokensFound' : bigint,
      'lastScanTime' : bigint,
      'isScanning' : boolean,
    }
  >,
  'getTokenByPrincipal' : ActorMethod<[Principal], [] | [TokenInfo]>,
  'getTokenCount' : ActorMethod<[], bigint>,
  'health' : ActorMethod<
    [],
    {
      'status' : string,
      'tokenCount' : bigint,
      'scanActive' : boolean,
      'lastScan' : bigint,
    }
  >,
  'refreshExistingTokens' : ActorMethod<[], string>,
  'refreshToken' : ActorMethod<[Principal], Result>,
  'searchTokens' : ActorMethod<[string], Array<TokenInfo>>,
  'startMainnetScan' : ActorMethod<[], string>,
  'startNetworkScan' : ActorMethod<[], string>,
  'stopScan' : ActorMethod<[], string>,
  'testTokenDiscovery' : ActorMethod<[], string>,
  'verifyKnownTokens' : ActorMethod<[], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
