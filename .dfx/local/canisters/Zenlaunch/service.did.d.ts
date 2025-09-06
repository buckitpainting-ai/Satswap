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
  'targetAmount' : bigint,
  'raisedAmount' : bigint,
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
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : LaunchedProject } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<Principal> } |
  { 'err' : string };
export type Result_4 = {
    'ok' : { 'message' : string, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_5 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'polyReceived' : bigint, 'message' : string }
  } |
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
  'addToWhitelist' : ActorMethod<[Principal, Array<Principal>], Result_1>,
  'buyPolyForLaunches' : ActorMethod<[Principal, bigint], Result_6>,
  'buyPolyForPremiumLaunches' : ActorMethod<[Principal, bigint], Result_6>,
  'calculateLaunchCost' : ActorMethod<
    [LaunchType, PaymentToken, Array<string>],
    { 'feeUSD' : bigint, 'feeInTokens' : bigint, 'savings' : bigint }
  >,
  'distributeProfits' : ActorMethod<[], Result_5>,
  'getAllProjects' : ActorMethod<[], Array<LaunchedProject>>,
  'getBullsBearsRevenueShare' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'totalDistributed' : bigint,
      'estimatedPerNFT' : number,
      'accumulatedProfits' : bigint,
    }
  >,
  'getEstimatedLaunchCost' : ActorMethod<[LaunchType, PaymentToken], bigint>,
  'getLaunchStats' : ActorMethod<
    [],
    {
      'activeProjects' : bigint,
      'profitsReserve' : bigint,
      'totalProjects' : bigint,
      'totalRevenue' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getLaunchedProjects' : ActorMethod<[], Array<LaunchedProject>>,
  'getPolyQuoteForLaunch' : ActorMethod<[Principal, bigint], Result_4>,
  'getProjectById' : ActorMethod<[Principal], [] | [LaunchedProject]>,
  'getProjectByNumericId' : ActorMethod<[bigint], [] | [LaunchedProject]>,
  'getProjectsByOwner' : ActorMethod<[Principal], Array<LaunchedProject>>,
  'getProjectsByType' : ActorMethod<[LaunchType], Array<LaunchedProject>>,
  'getRevenueStats' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'profitsReserve' : bigint,
      'totalRevenue' : bigint,
      'totalProfitsDistributed' : bigint,
    }
  >,
  'getStats' : ActorMethod<
    [],
    {
      'activeProjects' : bigint,
      'averageRaise' : bigint,
      'totalProjects' : bigint,
      'totalRaised' : bigint,
      'monthlyGrowth' : number,
      'successfulProjects' : bigint,
      'zenswapIntegrations' : bigint,
    }
  >,
  'getTrendingProjects' : ActorMethod<[bigint], Array<LaunchedProject>>,
  'getWhitelist' : ActorMethod<[Principal], Result_3>,
  'isWhitelisted' : ActorMethod<[Principal, Principal], boolean>,
  'launchBitcoinRune' : ActorMethod<[BitcoinRuneParams], Result_2>,
  'launchCrossChainToken' : ActorMethod<[CrossChainLaunchParams], Result_2>,
  'launchICToken' : ActorMethod<[TokenLaunchParams], Result_2>,
  'launchNFTCollection' : ActorMethod<[NFTLaunchParams], Result_2>,
  'registerZenSwapIntegration' : ActorMethod<[bigint, string], Result>,
  'removeFromWhitelist' : ActorMethod<[Principal, Array<Principal>], Result_1>,
  'searchProjects' : ActorMethod<[string, bigint], Array<LaunchedProject>>,
  'setCustomPricing' : ActorMethod<[LaunchType, bigint], Result>,
  'togglePresale' : ActorMethod<[Principal, boolean], Result_1>,
  'updateDemandMetrics' : ActorMethod<[], number>,
  'updateProjectStatus' : ActorMethod<[bigint, boolean, [] | [bigint]], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
