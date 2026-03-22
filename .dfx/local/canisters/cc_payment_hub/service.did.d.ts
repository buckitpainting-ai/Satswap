import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface AuditEntry {
  'action' : string,
  'participant' : Principal,
  'currency' : string,
  'timestamp' : bigint,
  'escrowId' : EscrowId,
  'amount' : bigint,
}
export interface Escrow {
  'id' : EscrowId,
  'status' : EscrowStatus,
  'creator' : Principal,
  'royaltyBps' : bigint,
  'listingId' : bigint,
  'createdAt' : bigint,
  'seller' : Principal,
  'refundedAt' : [] | [bigint],
  'currency' : string,
  'releasedAt' : [] | [bigint],
  'buyer' : Principal,
  'amount' : bigint,
}
export type EscrowId = bigint;
export type EscrowStatus = { 'Disputed' : null } |
  { 'Refunded' : null } |
  { 'Released' : null } |
  { 'Pending' : null };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : EscrowId } |
  { 'err' : string };
export interface _SERVICE {
  'createEscrow' : ActorMethod<
    [Principal, Principal, Principal, bigint, string, bigint, bigint],
    Result_1
  >,
  'getAuditLog' : ActorMethod<[bigint, bigint], Array<AuditEntry>>,
  'getEscrow' : ActorMethod<[EscrowId], [] | [Escrow]>,
  'getStats' : ActorMethod<
    [],
    { 'pendingCount' : bigint, 'totalVolume' : bigint, 'escrowCount' : bigint }
  >,
  'refundEscrow' : ActorMethod<[EscrowId], Result>,
  'releaseEscrow' : ActorMethod<[EscrowId], Result>,
  'setMarketplaceCanister' : ActorMethod<[string], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
