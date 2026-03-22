import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export interface DepositRecord {
  'token' : Principal,
  'source' : Principal,
  'memo' : string,
  'timestamp' : bigint,
  'amount' : bigint,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : { 'failed' : bigint, 'succeeded' : bigint } } |
  { 'err' : string };
export interface TokenInfo {
  'decimals' : number,
  'ledger' : Principal,
  'iface' : TokenInterface,
  'symbol' : string,
}
export type TokenInterface = { 'GroupA' : null } |
  { 'GroupB' : null };
export type TransferResult = { 'ok' : bigint } |
  { 'err' : string };
export interface TreasuryStats {
  'uptimeSince' : bigint,
  'totalDepositCount' : bigint,
  'authorizedDepositorCount' : bigint,
  'tokenTypesTracked' : bigint,
}
export interface _SERVICE {
  'addAuthorizedDepositor' : ActorMethod<[Principal], Result>,
  'addAuthorizedDepositors' : ActorMethod<[Array<Principal>], Result_1>,
  'batchWithdraw' : ActorMethod<
    [
      Principal,
      Array<{ 'to' : Account, 'memo' : [] | [string], 'amount' : bigint }>,
    ],
    Result_2
  >,
  'convertICPtoCycles' : ActorMethod<[bigint], Result>,
  'emergencyDrain' : ActorMethod<[Principal], TransferResult>,
  'emergencyDrainAll' : ActorMethod<
    [],
    Array<{ 'result' : TransferResult, 'symbol' : string }>
  >,
  'getAllBalances' : ActorMethod<
    [],
    Array<{ 'balance' : bigint, 'ledger' : Principal, 'symbol' : string }>
  >,
  'getAuthorizedDepositors' : ActorMethod<[], Array<Principal>>,
  'getBalance' : ActorMethod<[Principal], bigint>,
  'getBalanceBySymbol' : ActorMethod<[string], Result_1>,
  'getDepositTotals' : ActorMethod<[], Array<[string, bigint]>>,
  'getDeposits' : ActorMethod<
    [bigint, bigint],
    { 'total' : bigint, 'records' : Array<DepositRecord> }
  >,
  'getICPBalance' : ActorMethod<[], bigint>,
  'getOwner' : ActorMethod<[], Principal>,
  'getRecentDeposits' : ActorMethod<[bigint], Array<DepositRecord>>,
  'getSourceTotals' : ActorMethod<[], Array<[string, bigint]>>,
  'getStats' : ActorMethod<[], TreasuryStats>,
  'getTokenRegistry' : ActorMethod<[], Array<TokenInfo>>,
  'getTreasuryPrincipal' : ActorMethod<[], Principal>,
  'healthCheck' : ActorMethod<
    [],
    {
      'owner' : Principal,
      'self' : Principal,
      'depositorCount' : bigint,
      'tokenTypes' : bigint,
      'totalDeposits' : bigint,
    }
  >,
  'registerDeposit' : ActorMethod<[Principal, bigint, string], Result>,
  'removeAuthorizedDepositor' : ActorMethod<[Principal], Result>,
  'withdraw' : ActorMethod<
    [Principal, Account, bigint, [] | [string]],
    TransferResult
  >,
  'withdrawBySymbol' : ActorMethod<
    [string, Account, bigint, [] | [string]],
    TransferResult
  >,
  'withdrawToOwner' : ActorMethod<[Principal, bigint], TransferResult>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
