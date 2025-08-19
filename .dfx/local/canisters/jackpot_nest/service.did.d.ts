import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type TransferResult = { 'ok' : bigint } |
  { 'err' : string };
export interface _SERVICE {
  'deposit' : ActorMethod<[bigint], Result_1>,
  'emergencyWithdraw' : ActorMethod<[bigint], TransferResult>,
  'getBalance' : ActorMethod<[], bigint>,
  'getStats' : ActorMethod<
    [],
    {
      'currentBalance' : bigint,
      'totalPayouts' : bigint,
      'totalDeposits' : bigint,
      'jackpotThreshold' : bigint,
    }
  >,
  'initialize' : ActorMethod<[], Result>,
  'isFunded' : ActorMethod<[bigint], boolean>,
  'payout' : ActorMethod<[Principal, bigint], TransferResult>,
  'setJackpotThreshold' : ActorMethod<[bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
