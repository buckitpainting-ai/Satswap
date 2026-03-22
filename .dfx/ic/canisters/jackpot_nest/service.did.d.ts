import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<string> } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<[string, bigint]> } |
  { 'err' : string };
export type Result_4 = {
    'ok' : { 'message' : string, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_5 = {
    'ok' : {
      'currentPolyBalance' : bigint,
      'totalRewardsDistributed' : bigint,
      'bullsBearsShareRate' : bigint,
      'totalUsersServed' : bigint,
      'totalValueLocked' : bigint,
      'emergencyPauseStatus' : boolean,
      'stakerShareRate' : bigint,
      'platformShareRate' : bigint,
      'platformLaunchTime' : bigint,
    }
  } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'polyReceived' : bigint, 'message' : string }
  } |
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
export type TransferResult = { 'ok' : bigint } |
  { 'err' : string };
export interface _SERVICE {
  'buyPolyForPolyFlow' : ActorMethod<[Principal, bigint], Result_6>,
  'buyPolyForStaking' : ActorMethod<[Principal, bigint], Result_6>,
  'deposit' : ActorMethod<[bigint], Result_1>,
  'emergencyWithdraw' : ActorMethod<[bigint], TransferResult>,
  'getBalance' : ActorMethod<[], bigint>,
  'getBullsBearsRevenueShare' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'totalDistributed' : bigint,
      'managementFeeRate' : bigint,
      'accumulatedProfits' : bigint,
    }
  >,
  'getPolyFlowAnalytics' : ActorMethod<[], Result_5>,
  'getPolyQuoteForStaking' : ActorMethod<[Principal, bigint], Result_4>,
  'getStats' : ActorMethod<
    [],
    {
      'currentBalance' : bigint,
      'totalManagementFees' : bigint,
      'profitsReserve' : bigint,
      'totalPayouts' : bigint,
      'totalProfitsDistributed' : bigint,
      'totalDeposits' : bigint,
      'jackpotThreshold' : bigint,
    }
  >,
  'initialize' : ActorMethod<[], Result>,
  'isFunded' : ActorMethod<[bigint], boolean>,
  'payout' : ActorMethod<[Principal, bigint], TransferResult>,
  'polyFlowCalculateRewards' : ActorMethod<[], Result_3>,
  'polyFlowGetStats' : ActorMethod<
    [],
    {
      'totalRewardsDistributed' : bigint,
      'totalPolyStaked' : bigint,
      'totalValueLocked' : bigint,
      'averageAPY' : bigint,
      'emergencyPauseStatus' : boolean,
      'totalUsers' : bigint,
      'platformLaunchTime' : bigint,
    }
  >,
  'polyFlowGetSupportedTokens' : ActorMethod<[], Result_2>,
  'polyFlowGetUserPositions' : ActorMethod<[], Array<StakingPosition>>,
  'polyFlowStake' : ActorMethod<[string, bigint, StakingTier], Result_1>,
  'polyFlowUnstake' : ActorMethod<[string, bigint], Result_1>,
  'setJackpotThreshold' : ActorMethod<[bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
