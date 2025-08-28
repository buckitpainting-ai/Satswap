import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface BitcoinRuneParams {
  'presaleDuration' : [] | [bigint],
  'premine' : bigint,
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'divisibility' : bigint,
  'totalSupply' : bigint,
  'publicLaunchDelay' : [] | [bigint],
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export interface CrossChainLaunchParams {
  'presaleDuration' : [] | [bigint],
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : bigint,
  'hasWhitelist' : boolean,
  'chains' : Array<string>,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export type LaunchType = { 'ICToken' : null } |
  { 'BitcoinRune' : null } |
  { 'NFTCollection' : null } |
  { 'CrossChainToken' : null };
export interface LaunchedProject {
  'id' : bigint,
  'feeAmount' : bigint,
  'owner' : Principal,
  'name' : string,
  'canisterIds' : Array<Principal>,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : [] | [bigint],
  'isActive' : boolean,
  'presaleEndTime' : [] | [bigint],
  'isInstantLaunch' : boolean,
  'marketplaceListingId' : [] | [string],
  'liquidityAmount' : bigint,
  'publicLaunchTime' : [] | [bigint],
  'hasWhitelist' : boolean,
  'launchType' : LaunchType,
  'paymentToken' : PaymentToken,
  'presaleActive' : boolean,
  'symbol' : string,
  'zenswapPairId' : [] | [string],
  'launchTimestamp' : bigint,
}
export interface NFTLaunchParams {
  'files' : Array<string>,
  'presaleDuration' : [] | [bigint],
  'owner' : Principal,
  'name' : string,
  'maxWhitelistMint' : [] | [bigint],
  'whitelistAddresses' : Array<Principal>,
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'maxSupply' : bigint,
  'symbol' : string,
  'royaltyRate' : bigint,
}
export type PaymentToken = { 'POLY' : null } |
  { 'ckBTC' : null } |
  { 'ckETH' : null } |
  { 'ckSOL' : null } |
  { 'ckUSDC' : null };
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : LaunchedProject } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<Principal> } |
  { 'err' : string };
export interface TokenLaunchParams {
  'presaleDuration' : [] | [bigint],
  'decimals' : bigint,
  'owner' : Principal,
  'name' : string,
  'whitelistAddresses' : Array<Principal>,
  'totalSupply' : bigint,
  'publicLaunchDelay' : [] | [bigint],
  'hasWhitelist' : boolean,
  'paymentToken' : PaymentToken,
  'symbol' : string,
}
export interface _SERVICE {
  'addToWhitelist' : ActorMethod<[Principal, Array<Principal>], Result>,
  'calculateLaunchCost' : ActorMethod<
    [LaunchType, PaymentToken, Array<string>],
    { 'feeUSD' : bigint, 'feeInTokens' : bigint, 'savings' : bigint }
  >,
  'getLaunchStats' : ActorMethod<
    [],
    {
      'activeProjects' : bigint,
      'totalProjects' : bigint,
      'totalRevenue' : bigint,
    }
  >,
  'getLaunchedProjects' : ActorMethod<[], Array<LaunchedProject>>,
  'getProjectById' : ActorMethod<[Principal], [] | [LaunchedProject]>,
  'getProjectsByOwner' : ActorMethod<[Principal], Array<LaunchedProject>>,
  'getWhitelist' : ActorMethod<[Principal], Result_2>,
  'isWhitelisted' : ActorMethod<[Principal, Principal], boolean>,
  'launchBitcoinRune' : ActorMethod<[BitcoinRuneParams], Result_1>,
  'launchCrossChainToken' : ActorMethod<[CrossChainLaunchParams], Result_1>,
  'launchICToken' : ActorMethod<[TokenLaunchParams], Result_1>,
  'launchNFTCollection' : ActorMethod<[NFTLaunchParams], Result_1>,
  'removeFromWhitelist' : ActorMethod<[Principal, Array<Principal>], Result>,
  'togglePresale' : ActorMethod<[Principal, boolean], Result>,
  'updateDemandMetrics' : ActorMethod<[], number>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
