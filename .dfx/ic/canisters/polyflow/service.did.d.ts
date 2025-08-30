import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : bigint } |
  { 'err' : string };
export type Result_1 = { 'ok' : Array<string> } |
  { 'err' : string };
export type Result_2 = { 'ok' : null } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<[string, bigint]> } |
  { 'err' : string };
export interface StakingPosition {
  'originalAmount' : bigint,
  'stakingStartTime' : bigint,
  'user' : Principal,
  'totalRewards' : bigint,
  'stakingTier' : StakingTier,
  'originalToken' : string,
  'polyEquivalent' : bigint,
  'lastRewardCalculation' : bigint,
}
export type StakingTier = { 'Aggressive' : null } |
  { 'Balanced' : null } |
  { 'Conservative' : null };
export interface _SERVICE {
  'calculateRewards' : ActorMethod<[], Result_3>,
  'emergencyPause' : ActorMethod<[], Result_2>,
  'getPlatformRevenue' : ActorMethod<[], Result>,
  'getPlatformStats' : ActorMethod<
    [],
    {
      'platformAge' : bigint,
      'totalRewardsDistributed' : bigint,
      'totalValueLocked' : bigint,
      'totalUsers' : bigint,
    }
  >,
  'getSupportedTokens' : ActorMethod<[], Result_1>,
  'getUserPositions' : ActorMethod<[], Array<StakingPosition>>,
  'stakeToken' : ActorMethod<[string, bigint, StakingTier], Result>,
  'unstakeToken' : ActorMethod<[string, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
