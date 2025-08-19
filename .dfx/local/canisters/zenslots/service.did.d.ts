import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export interface _SERVICE {
  'getGameStats' : ActorMethod<
    [],
    { 'payoutRate' : bigint, 'jackpotAmount' : bigint }
  >,
  'getOutcome' : ActorMethod<[], [bigint, bigint, bigint]>,
  'placeBet' : ActorMethod<[string, bigint], Result_1>,
  'updatePayoutPercentage' : ActorMethod<[bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
