import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface ChallengeRecord {
  'reward' : bigint,
  'solvedAt' : [] | [bigint],
  'solved' : boolean,
  'difficulty' : bigint,
  'challengeId' : string,
  'receivedAt' : bigint,
  'nonce' : [] | [bigint],
  'solutionHash' : [] | [string],
}
export interface MinerStats {
  'status' : MinerStatus,
  'cycleBalance' : bigint,
  'owner' : Principal,
  'nexusBalance' : bigint,
  'createdAt' : bigint,
  'totalRewards' : bigint,
  'icpBalance' : bigint,
  'totalChallenges' : bigint,
  'lastActivityAt' : bigint,
  'totalSolved' : bigint,
  'canisterId' : Principal,
}
export type MinerStatus = { 'Paused' : null } |
  { 'Active' : null } |
  { 'Suspended' : null } |
  { 'LowCycles' : null };
export type Result = { 'ok' : bigint } |
  { 'err' : string };
export type Result_1 = { 'ok' : null } |
  { 'err' : string };
export interface WalletTransaction {
  'direction' : { 'Deposit' : null } |
    { 'Withdrawal' : null },
  'tokenLedger' : Principal,
  'memo' : [] | [string],
  'txId' : [] | [bigint],
  'counterparty' : Principal,
  'timestamp' : bigint,
  'amount' : bigint,
}
export interface _SERVICE {
  'acceptCycles' : ActorMethod<[], bigint>,
  'getCanisterId' : ActorMethod<[], Principal>,
  'getChallengeHistory' : ActorMethod<[bigint], Array<ChallengeRecord>>,
  'getCycleBalance' : ActorMethod<[], bigint>,
  'getICPBalance' : ActorMethod<[], bigint>,
  'getNexusBalance' : ActorMethod<[], bigint>,
  'getOwner' : ActorMethod<[], Principal>,
  'getStats' : ActorMethod<[], MinerStats>,
  'getStatus' : ActorMethod<[], MinerStatus>,
  'getWalletHistory' : ActorMethod<[bigint], Array<WalletTransaction>>,
  'init' : ActorMethod<[Principal, Principal], Result_1>,
  'isHealthy' : ActorMethod<[], boolean>,
  'pause' : ActorMethod<[], Result_1>,
  'receiveChallenge' : ActorMethod<[string, bigint], Result_1>,
  'recordSolution' : ActorMethod<[string, string, bigint, bigint], Result_1>,
  'resume' : ActorMethod<[], Result_1>,
  'transferOwnership' : ActorMethod<[Principal], Result_1>,
  'withdrawICP' : ActorMethod<[Principal, bigint], Result>,
  'withdrawNexus' : ActorMethod<[Principal, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
