import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type GameMove = { 'Up' : null } |
  { 'Down' : null } |
  { 'Left' : null } |
  { 'Action' : null } |
  { 'Right' : null };
export type GamePhase = { 'Idle' : null } |
  { 'InGame' : null } |
  { 'Completed' : null };
export interface GameState {
  'moves' : bigint,
  'score' : bigint,
  'boardHash' : string,
  'phase' : GamePhase,
}
export interface NftMetadata {
  'name' : string,
  'description' : string,
  'templateKind' : string,
  'version' : bigint,
  'attributes' : Array<{ 'key' : string, 'value' : string }>,
  'image' : string,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : GameState } |
  { 'err' : string };
export type Result_3 = { 'ok' : bigint } |
  { 'err' : string };
export interface _SERVICE {
  'addHolder' : ActorMethod<[Principal, bigint], Result>,
  'checkEvolution' : ActorMethod<[], Result_1>,
  'depositRevenue' : ActorMethod<[], Result>,
  'distributeRevenue' : ActorMethod<[], Result_3>,
  'generate' : ActorMethod<[bigint], Result_1>,
  'getCreator' : ActorMethod<[], Principal>,
  'getGameState' : ActorMethod<[], GameState>,
  'getOwner' : ActorMethod<[], Principal>,
  'getRoyaltyBps' : ActorMethod<[], bigint>,
  'getTemplateKind' : ActorMethod<[], string>,
  'getTokenId' : ActorMethod<[], bigint>,
  'getVersion' : ActorMethod<[], bigint>,
  'icrc7_token_metadata' : ActorMethod<[], NftMetadata>,
  'init' : ActorMethod<
    [Principal, Principal, Principal, Principal, bigint, string, bigint],
    Result
  >,
  'playMove' : ActorMethod<[GameMove], Result_2>,
  'refreshMetadata' : ActorMethod<[], Result_1>,
  'setBtcPrice' : ActorMethod<[bigint], Result>,
  'setCacheTtl' : ActorMethod<[bigint], Result>,
  'setOracleUrl' : ActorMethod<[string], Result>,
  'setRoyaltyBps' : ActorMethod<[bigint], Result>,
  'setSourceUrl' : ActorMethod<[string], Result>,
  'startGame' : ActorMethod<[], Result>,
  'transfer' : ActorMethod<[Principal], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
