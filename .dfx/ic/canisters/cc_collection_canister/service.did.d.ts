import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Account {
  'owner' : Principal,
  'subaccount' : [] | [Uint8Array | number[]],
}
export interface ApproveArg {
  'token_id' : bigint,
  'memo' : [] | [Uint8Array | number[]],
  'from_subaccount' : [] | [Uint8Array | number[]],
  'created_at_time' : [] | [bigint],
  'expires_at' : [] | [bigint],
  'spender' : Account,
}
export type ApproveError = {
    'GenericError' : { 'message' : string, 'error_code' : bigint }
  } |
  { 'Duplicate' : { 'duplicate_of' : bigint } } |
  { 'NonExistingTokenId' : null } |
  { 'Unauthorized' : null } |
  { 'CreatedInFuture' : { 'ledger_time' : bigint } } |
  { 'TooOld' : null };
export interface CollectionConfig {
  'royaltyBps' : bigint,
  'transferable' : boolean,
  'logo' : string,
  'name' : string,
  'description' : string,
  'maxSupply' : [] | [bigint],
  'mintPrice' : bigint,
  'symbol' : string,
}
export interface IsApprovedArg {
  'token_id' : bigint,
  'from_subaccount' : [] | [Uint8Array | number[]],
  'spender' : Account,
}
export type MetadataValue = { 'Int' : bigint } |
  { 'Map' : Array<[string, MetadataValue]> } |
  { 'Nat' : bigint } |
  { 'Blob' : Uint8Array | number[] } |
  { 'Bool' : boolean } |
  { 'Text' : string } |
  { 'Array' : Array<MetadataValue> };
export interface MintArg {
  'to' : Account,
  'token_id' : [] | [bigint],
  'metadata' : {
    'name' : string,
    'description' : string,
    'dynamicUrl' : [] | [string],
    'attributes' : Array<[string, MetadataValue]>,
    'image' : string,
  },
  'memo' : [] | [Uint8Array | number[]],
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : Array<bigint> } |
  { 'err' : string };
export interface TransferArg {
  'to' : Account,
  'token_id' : bigint,
  'from' : Account,
  'memo' : [] | [Uint8Array | number[]],
  'created_at_time' : [] | [bigint],
}
export type TransferError = {
    'GenericError' : { 'message' : string, 'error_code' : bigint }
  } |
  { 'Duplicate' : { 'duplicate_of' : bigint } } |
  { 'NonExistingTokenId' : null } |
  { 'Unauthorized' : null } |
  { 'CreatedInFuture' : { 'ledger_time' : bigint } } |
  { 'TooOld' : null };
export interface _SERVICE {
  'adminMint' : ActorMethod<[MintArg, bigint], Result_1>,
  'adminUpdateImage' : ActorMethod<[bigint, string], Result>,
  'batchMint' : ActorMethod<[Array<MintArg>], Result_2>,
  'getConfig' : ActorMethod<[], CollectionConfig>,
  'getMintFee' : ActorMethod<[bigint], bigint>,
  'icrc37_approve_tokens' : ActorMethod<
    [Array<ApproveArg>],
    Array<[] | [{ 'Ok' : bigint } | { 'Err' : ApproveError }]>
  >,
  'icrc37_is_approved' : ActorMethod<
    [Array<IsApprovedArg>],
    Array<[] | [boolean]>
  >,
  'icrc37_revoke_token_approvals' : ActorMethod<
    [
      Array<
        {
          'token_id' : bigint,
          'memo' : [] | [Uint8Array | number[]],
          'from_subaccount' : [] | [Uint8Array | number[]],
          'created_at_time' : [] | [bigint],
          'spender' : [] | [Account],
        }
      >,
    ],
    Array<[] | [{ 'Ok' : bigint } | { 'Err' : ApproveError }]>
  >,
  'icrc7_balance_of' : ActorMethod<[Array<Account>], Array<bigint>>,
  'icrc7_collection_metadata' : ActorMethod<[], Array<[string, MetadataValue]>>,
  'icrc7_max_supply' : ActorMethod<[], [] | [bigint]>,
  'icrc7_name' : ActorMethod<[], string>,
  'icrc7_owner_of' : ActorMethod<[Array<bigint>], Array<[] | [Account]>>,
  'icrc7_symbol' : ActorMethod<[], string>,
  'icrc7_token_metadata' : ActorMethod<
    [Array<bigint>],
    Array<[] | [Array<[string, MetadataValue]>]>
  >,
  'icrc7_tokens' : ActorMethod<[[] | [bigint], [] | [bigint]], Array<bigint>>,
  'icrc7_tokens_of' : ActorMethod<
    [Account, [] | [bigint], [] | [bigint]],
    Array<bigint>
  >,
  'icrc7_total_supply' : ActorMethod<[], bigint>,
  'icrc7_transfer' : ActorMethod<
    [Array<TransferArg>],
    Array<[] | [{ 'Ok' : bigint } | { 'Err' : TransferError }]>
  >,
  'mint' : ActorMethod<[MintArg], Result_1>,
  'setMarketplaceCanister' : ActorMethod<[string], Result>,
  'updateConfig' : ActorMethod<[CollectionConfig], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
