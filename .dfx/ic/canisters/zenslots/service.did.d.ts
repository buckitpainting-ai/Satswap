import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = {
    'ok' : { 'message' : string, 'expectedPoly' : bigint }
  } |
  { 'err' : string };
export type Result_3 = {
    'ok' : { 'polyReceived' : bigint, 'message' : string }
  } |
  { 'err' : string };
export interface _SERVICE {
  'buyPolyForGaming' : ActorMethod<[Principal, bigint], Result_3>,
  'getBullsBearsRevenueShare' : ActorMethod<
    [],
    {
      'revenueShareRate' : bigint,
      'totalDistributed' : bigint,
      'estimatedPerNFT' : number,
      'accumulatedProfits' : bigint,
    }
  >,
  'getGameStats' : ActorMethod<
    [],
    {
      'profitsReserve' : bigint,
      'totalHouseWinnings' : bigint,
      'payoutRate' : bigint,
      'totalProfitsDistributed' : bigint,
      'jackpotAmount' : bigint,
    }
  >,
  'getOutcome' : ActorMethod<[], [bigint, bigint, bigint]>,
  'getPolyQuoteForGaming' : ActorMethod<[Principal, bigint], Result_2>,
  'placeBet' : ActorMethod<[string, bigint], Result_1>,
  'updatePayoutPercentage' : ActorMethod<[bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
