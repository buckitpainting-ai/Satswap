import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export interface _SERVICE {
  'getPrice' : ActorMethod<[Principal], bigint>,
  'getSupportedTokens' : ActorMethod<[], Array<Principal>>,
  'getSwapEstimate' : ActorMethod<[Principal, Principal, bigint], Result_1>,
  'swap' : ActorMethod<[Principal, Principal, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
