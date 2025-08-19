import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = { 'ok' : string } |
  { 'err' : string };
export interface _SERVICE {
  'cashOut' : ActorMethod<[Principal, bigint, string, string], Result>,
  'getBalance' : ActorMethod<[Principal, string], bigint>,
  'getPrice' : ActorMethod<[Principal], bigint>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
