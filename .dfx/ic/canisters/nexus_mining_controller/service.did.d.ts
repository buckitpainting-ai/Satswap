import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface BlockReward {
  'reward' : bigint,
  'difficulty' : bigint,
  'minerCanister' : Principal,
  'blockHeight' : bigint,
  'timestamp' : bigint,
  'minerPrincipal' : Principal,
}
export interface MinerRegistration {
  'status' : MinerStatus,
  'ownerPrincipal' : Principal,
  'totalRewards' : bigint,
  'minerCanisterId' : Principal,
  'miningTier' : MiningTier,
  'currentStake' : bigint,
  'registeredAt' : bigint,
  'blocksFound' : bigint,
}
export type MinerStatus = { 'Inactive' : null } |
  { 'Active' : null } |
  { 'Suspended' : null };
export interface MiningChallenge {
  'expiresAt' : bigint,
  'difficulty' : bigint,
  'seed' : Uint8Array | number[],
  'challengeId' : string,
  'blockHeight' : bigint,
  'issuedAt' : bigint,
  'previousHash' : string,
}
export type MiningTier = { 'Low' : null } |
  { 'High' : null } |
  { 'Medium' : null };
export interface NetworkStats {
  'totalMiners' : bigint,
  'currentDifficulty' : bigint,
  'currentBlockReward' : bigint,
  'minerCreationCostICP' : bigint,
  'nextDifficultyAdjustment' : bigint,
  'halvingCountdown' : bigint,
  'totalBlocks' : bigint,
  'maxMinersPerUser' : bigint,
  'networkHashRate' : bigint,
  'averageBlockTime' : number,
  'totalNexusMinted' : bigint,
  'activeMiners' : bigint,
  'maxSupply' : bigint,
}
export interface ProofOfWork {
  'hash' : string,
  'minerCanister' : Principal,
  'computeTimeMs' : bigint,
  'challengeId' : string,
  'nonce' : bigint,
}
export interface PurchaseQuote {
  'usdApprox' : string,
  'icpE8s' : bigint,
  'tier' : string,
  'xdrPermyriad' : bigint,
  'foundersSlots' : bigint,
}
export interface PurchaseResult {
  'cyclesAllocated' : bigint,
  'minerCanisterId' : Principal,
  'paymentTxId' : bigint,
}
export type Result = { 'ok' : TopUpResult } |
  { 'err' : string };
export type Result_1 = { 'ok' : null } |
  { 'err' : string };
export type Result_10 = { 'ok' : Array<SupportTicket> } |
  { 'err' : string };
export type Result_2 = { 'ok' : string } |
  { 'err' : string };
export type Result_3 = { 'ok' : [] | [BlockReward] } |
  { 'err' : string };
export type Result_4 = { 'ok' : MiningChallenge } |
  { 'err' : string };
export type Result_5 = { 'ok' : MinerRegistration } |
  { 'err' : string };
export type Result_6 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_7 = { 'ok' : PurchaseResult } |
  { 'err' : string };
export type Result_8 = { 'ok' : PurchaseQuote } |
  { 'err' : string };
export type Result_9 = { 'ok' : bigint } |
  { 'err' : string };
export interface SupportTicket {
  'id' : string,
  'status' : TicketStatus,
  'subject' : string,
  'owner' : Principal,
  'body' : string,
  'submittedAt' : bigint,
  'respondedAt' : [] | [bigint],
  'adminResponse' : [] | [string],
}
export type TicketStatus = { 'Open' : null } |
  { 'Resolved' : null };
export interface TopUpResult {
  'cyclesDeposited' : bigint,
  'icpReceived' : bigint,
  'treasuryFee' : bigint,
  'minerCanisterId' : Principal,
  'cyclePortion' : bigint,
}
export interface _SERVICE {
  'adminAddController' : ActorMethod<[Principal], Result_2>,
  'adminCreateMiner' : ActorMethod<[Principal], Result_7>,
  'adminGetAllTickets' : ActorMethod<[[] | [TicketStatus]], Result_10>,
  'adminInstallWasm' : ActorMethod<[Principal, Principal], Result_2>,
  'adminRespondTicket' : ActorMethod<[string, string], Result_1>,
  'adminTransferICP' : ActorMethod<[Principal, bigint, string], Result_9>,
  'getMCCBalance' : ActorMethod<[], bigint>,
  'getMCCCycles' : ActorMethod<[], bigint>,
  'getMCCPrincipal' : ActorMethod<[], Principal>,
  'getMinerCount' : ActorMethod<[Principal], bigint>,
  'getMinerInfo' : ActorMethod<[Principal], [] | [MinerRegistration]>,
  'getMinersByOwner' : ActorMethod<[Principal], Array<MinerRegistration>>,
  'getMyTickets' : ActorMethod<[], Array<SupportTicket>>,
  'getNetworkStats' : ActorMethod<[], NetworkStats>,
  'getPurchaseQuote' : ActorMethod<[], Result_8>,
  'getRecentBlocks' : ActorMethod<[bigint], Array<BlockReward>>,
  'purchaseMiner' : ActorMethod<[bigint], Result_7>,
  'refreshXdrRate' : ActorMethod<[], Result_6>,
  'registerMiner' : ActorMethod<[Principal], Result_5>,
  'requestChallenge' : ActorMethod<[Principal], Result_4>,
  'setDifficulty' : ActorMethod<[bigint], Result_1>,
  'setMinerWasm' : ActorMethod<[Uint8Array | number[]], Result_1>,
  'submitProof' : ActorMethod<[ProofOfWork], Result_3>,
  'submitTicket' : ActorMethod<[string, string], Result_2>,
  'suspendMiner' : ActorMethod<[Principal], Result_1>,
  'topUpMiner' : ActorMethod<[bigint, Principal, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
