import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface AlkaneBalance {
  'decimals' : number,
  'balance' : bigint,
  'name' : string,
  'alkane_id' : string,
  'symbol' : string,
}
export interface AtomicalInfo {
  'owner' : string,
  'atom_type' : string,
  'atomical_id' : string,
  'mint_height' : number,
  'container' : [] | [string],
  'realm' : [] | [string],
}
export interface AtomicalToken {
  'ticker' : [] | [string],
  'img_url' : [] | [string],
  'atom_type' : string,
  'atomical_id' : string,
  'mint_height' : number,
  'container' : [] | [string],
  'realm' : [] | [string],
}
export type BitcoinStandard = { 'Stamp' : null } |
  { 'Rune' : null } |
  { 'Ordinal' : null } |
  { 'Brc20' : null } |
  { 'Brc20V2' : null } |
  { 'Alkane' : null } |
  { 'Atomical' : null };
export interface Brc20Balance {
  'ticker' : string,
  'available' : bigint,
  'address' : string,
  'overall' : bigint,
}
export interface Brc20UserToken {
  'ticker' : string,
  'available' : bigint,
  'overall' : bigint,
}
export type IndexError = { 'TokenNotFound' : null } |
  { 'OwnerMismatch' : null } |
  { 'Unauthorized' : null } |
  { 'ParseError' : string } |
  { 'RateLimited' : null } |
  { 'BitcoinRpcError' : string } |
  { 'InternalError' : string };
export interface OrbitalMeta {
  'token_id' : bigint,
  'owner' : string,
  'call_count' : bigint,
  'contract_id' : string,
  'state_hash' : string,
  'wasm_hash' : string,
}
export interface OwnershipProof {
  'token_id' : string,
  'utxo_txid' : string,
  'utxo_vout' : number,
  'proof_hash' : string,
  'owner_address' : string,
  'standard' : BitcoinStandard,
  'confirmed_at' : bigint,
}
export interface RuneBalance {
  'decimals' : number,
  'address' : string,
  'amount' : bigint,
  'rune_id' : string,
}
export interface RuneTokenBalance {
  'decimals' : number,
  'balance' : bigint,
  'name' : string,
  'rune_id' : string,
  'symbol' : string,
}
export interface StampInfo {
  'owner' : string,
  'content_hash' : string,
  'content_type' : string,
  'stamp_id' : string,
  'supply' : bigint,
}
export interface StampToken {
  'img_url' : [] | [string],
  'cpid' : string,
  'content_type' : string,
  'stamp_id' : string,
  'supply' : bigint,
}
export interface _SERVICE {
  'get_admin' : ActorMethod<[], string>,
  'get_alkanes_orbital' : ActorMethod<
    [string, bigint, string],
    { 'Ok' : OrbitalMeta } |
      { 'Err' : IndexError }
  >,
  'get_atomical' : ActorMethod<
    [string, string],
    { 'Ok' : AtomicalInfo } |
      { 'Err' : IndexError }
  >,
  'get_brc20_balance' : ActorMethod<
    [string, string],
    { 'Ok' : Brc20Balance } |
      { 'Err' : IndexError }
  >,
  'get_cache_size' : ActorMethod<[], bigint>,
  'get_cache_ttl' : ActorMethod<[], bigint>,
  'get_marketplace' : ActorMethod<[], string>,
  'get_network' : ActorMethod<[], string>,
  'get_ordinals_proof' : ActorMethod<
    [string, string],
    { 'Ok' : OwnershipProof } |
      { 'Err' : IndexError }
  >,
  'get_rune_balance' : ActorMethod<
    [string, string],
    { 'Ok' : RuneBalance } |
      { 'Err' : IndexError }
  >,
  'get_schnorr_public_key' : ActorMethod<
    [Array<Uint8Array | number[]>],
    { 'Ok' : Uint8Array | number[] } |
      { 'Err' : IndexError }
  >,
  'get_stamp' : ActorMethod<
    [string, string],
    { 'Ok' : StampInfo } |
      { 'Err' : IndexError }
  >,
  'get_user_alkanes' : ActorMethod<
    [string],
    { 'Ok' : Array<AlkaneBalance> } |
      { 'Err' : IndexError }
  >,
  'get_user_atomicals' : ActorMethod<
    [string],
    { 'Ok' : Array<AtomicalToken> } |
      { 'Err' : IndexError }
  >,
  'get_user_brc20' : ActorMethod<
    [string],
    { 'Ok' : Array<Brc20UserToken> } |
      { 'Err' : IndexError }
  >,
  'get_user_runes' : ActorMethod<
    [string],
    { 'Ok' : Array<RuneTokenBalance> } |
      { 'Err' : IndexError }
  >,
  'get_user_stamps' : ActorMethod<
    [string],
    { 'Ok' : Array<StampToken> } |
      { 'Err' : IndexError }
  >,
  'purge_cache' : ActorMethod<[], { 'Ok' : bigint } | { 'Err' : IndexError }>,
  'set_cache_ttl' : ActorMethod<
    [bigint],
    { 'Ok' : null } |
      { 'Err' : IndexError }
  >,
  'set_marketplace' : ActorMethod<
    [string],
    { 'Ok' : null } |
      { 'Err' : IndexError }
  >,
  'set_network' : ActorMethod<
    [string],
    { 'Ok' : null } |
      { 'Err' : IndexError }
  >,
  'sign_bitcoin_transaction' : ActorMethod<
    [Uint8Array | number[], Array<Uint8Array | number[]>],
    { 'Ok' : Uint8Array | number[] } |
      { 'Err' : IndexError }
  >,
  'update_brc20_balance' : ActorMethod<
    [string, string, string, string],
    { 'Ok' : null } |
      { 'Err' : IndexError }
  >,
  'update_rune_balance' : ActorMethod<
    [string, string, string],
    { 'Ok' : null } |
      { 'Err' : IndexError }
  >,
  'verify_alkane_ownership' : ActorMethod<
    [string, string],
    { 'Ok' : boolean } |
      { 'Err' : IndexError }
  >,
  'verify_brc20_ownership' : ActorMethod<
    [string, string, bigint],
    { 'Ok' : boolean } |
      { 'Err' : IndexError }
  >,
  'verify_ordinals_ownership' : ActorMethod<
    [string, string],
    { 'Ok' : OwnershipProof } |
      { 'Err' : IndexError }
  >,
  'verify_rune_ownership' : ActorMethod<
    [string, string, bigint],
    { 'Ok' : boolean } |
      { 'Err' : IndexError }
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
