import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export interface LightningInvoice {
  'payment_hash' : Uint8Array | number[],
  'description' : [] | [string],
  'payment_request' : string,
  'amount_msat' : bigint,
  'expiry' : bigint,
}
export type LitecoinAddress = string;
export type LitecoinNetwork = { 'Mainnet' : null } |
  { 'Regtest' : null } |
  { 'Testnet' : null };
export type LitecoinTxId = string;
export interface MintRequest {
  'id' : bigint,
  'confirmations' : number,
  'destination_account' : Account,
  'status' : MintStatus,
  'ltc_amount' : Satoshi,
  'requester' : Principal,
  'ckltc_amount' : bigint,
  'created_at' : bigint,
  'ltc_txid' : LitecoinTxId,
}
export type MintStatus = { 'Failed' : { 'reason' : string } } |
  { 'Confirmed' : null } |
  { 'Minted' : { 'block_index' : bigint } } |
  { 'Pending' : { 'min_confirmations' : number } };
export interface PendingRetrievalRequest {
  'id' : bigint,
  'fee' : bigint,
  'status' : RetrievalStatus,
  'destination' : LitecoinAddress,
  'ltc_amount' : Satoshi,
  'requester' : Principal,
  'utxos_reserved' : Array<Utxo>,
  'created_at' : bigint,
  'amount' : bigint,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : LightningInvoice } |
  { 'err' : string };
export type RetrievalStatus = { 'Failed' : { 'reason' : string } } |
  { 'Processing' : null } |
  { 'Completed' : { 'txid' : LitecoinTxId } } |
  { 'Pending' : null };
export type Satoshi = bigint;
export interface TransferArgs {
  'to' : Account,
  'fee' : [] | [bigint],
  'memo' : [] | [Uint8Array | number[]],
  'from_subaccount' : [] | [Uint8Array | number[]],
  'created_at_time' : [] | [bigint],
  'amount' : bigint,
}
export type TransferError = {
    'GenericError' : { 'message' : string, 'error_code' : bigint }
  } |
  { 'TemporarilyUnavailable' : null } |
  { 'BadBurn' : { 'min_burn_amount' : bigint } } |
  { 'Duplicate' : { 'duplicate_of' : bigint } } |
  { 'BadFee' : { 'expected_fee' : bigint } } |
  { 'CreatedInFuture' : { 'ledger_time' : bigint } } |
  { 'TooOld' : null } |
  { 'InsufficientFunds' : { 'balance' : bigint } };
export type TransferResult = { 'ok' : bigint } |
  { 'err' : TransferError };
export interface Utxo {
  'height' : number,
  'confirmations' : number,
  'value' : Satoshi,
  'address' : LitecoinAddress,
  'outpoint' : UtxoOutpoint,
}
export interface UtxoOutpoint {
  'txid' : Uint8Array | number[],
  'vout' : number,
}
export type Value = { 'Int' : bigint } |
  { 'Nat' : bigint } |
  { 'Blob' : Uint8Array | number[] } |
  { 'Text' : string };
export interface _SERVICE {
  'burn_ckltc' : ActorMethod<[bigint, LitecoinAddress], Result_2>,
  'create_lightning_invoice' : ActorMethod<[bigint, [] | [string]], Result_3>,
  'get_canister_ltc_address' : ActorMethod<[], [] | [LitecoinAddress]>,
  'get_ltc_address' : ActorMethod<[], LitecoinAddress>,
  'get_mint_request' : ActorMethod<[bigint], [] | [MintRequest]>,
  'get_network_info' : ActorMethod<
    [],
    {
      'transfer_fee' : bigint,
      'network' : LitecoinNetwork,
      'retrieval_fee' : bigint,
      'utxo_count' : bigint,
      'min_retrieval_amount' : bigint,
      'min_confirmations' : number,
      'total_supply' : bigint,
    }
  >,
  'get_retrieval_request' : ActorMethod<
    [bigint],
    [] | [PendingRetrievalRequest]
  >,
  'get_utxos' : ActorMethod<[], Array<Utxo>>,
  'icrc1_balance_of' : ActorMethod<[Account], bigint>,
  'icrc1_decimals' : ActorMethod<[], number>,
  'icrc1_fee' : ActorMethod<[], bigint>,
  'icrc1_metadata' : ActorMethod<[], Array<[string, Value]>>,
  'icrc1_name' : ActorMethod<[], string>,
  'icrc1_symbol' : ActorMethod<[], string>,
  'icrc1_total_supply' : ActorMethod<[], bigint>,
  'icrc1_transfer' : ActorMethod<[TransferArgs], TransferResult>,
  'mint_ckltc' : ActorMethod<[LitecoinTxId, number, Satoshi], Result_2>,
  'pay_lightning_invoice' : ActorMethod<[string], Result_1>,
  'refresh_utxos' : ActorMethod<[], bigint>,
  'set_fees' : ActorMethod<[bigint, bigint], Result>,
  'set_min_confirmations' : ActorMethod<[number], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
