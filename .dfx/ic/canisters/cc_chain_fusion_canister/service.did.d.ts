import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type BoolResult = { 'Ok' : boolean } |
  { 'Err' : FusionError };
export type BytesResult = { 'Ok' : Uint8Array | number[] } |
  { 'Err' : FusionError };
export interface Erc721Token {
  'token_id' : string,
  'contract' : string,
  'token_uri' : string,
}
export type Erc721TokensResult = { 'Ok' : Array<Erc721Token> } |
  { 'Err' : FusionError };
export type FusionError = { 'RpcError' : string } |
  { 'InvalidInput' : string } |
  { 'CryptoError' : string } |
  { 'Unauthorized' : null } |
  { 'InternalError' : string };
export interface InscribeResult {
  'inscription_id' : string,
  'commit_txid' : string,
  'reveal_txid' : string,
}
export type InscribeResultVariant = { 'Ok' : InscribeResult } |
  { 'Err' : FusionError };
export interface InscriptionRecord {
  'id' : bigint,
  'status' : string,
  'updated_at' : bigint,
  'sweep_txid' : string,
  'content_type' : string,
  'created_at' : bigint,
  'label' : string,
  'amount_sats' : bigint,
  'funding_addr' : string,
  'reveal_txid' : string,
}
export type InscriptionRecordsResult = { 'Ok' : Array<InscriptionRecord> } |
  { 'Err' : FusionError };
export type NullResult = { 'Ok' : null } |
  { 'Err' : FusionError };
export type TextResult = { 'Ok' : string } |
  { 'Err' : FusionError };
export interface TokenMeta {
  'decimals' : number,
  'name' : string,
  'logo_url' : [] | [string],
  'symbol' : string,
}
export type TokenMetaResult = { 'Ok' : TokenMeta } |
  { 'Err' : FusionError };
export interface _SERVICE {
  'admin_set_erc721_collection' : ActorMethod<[string], TextResult>,
  'cancel_inscription' : ActorMethod<[string], NullResult>,
  'claim_btc_utxos' : ActorMethod<[string, string], TextResult>,
  'claim_seller_btc' : ActorMethod<[string, string], TextResult>,
  'claim_seller_eth_nft' : ActorMethod<[string, string, string], TextResult>,
  'claim_seller_sol_nft' : ActorMethod<[string, string], TextResult>,
  'deploy_alkane' : ActorMethod<
    [string, string, Uint8Array | number[], string, bigint],
    InscribeResultVariant
  >,
  'deploy_brc20' : ActorMethod<
    [string, bigint, bigint, string, bigint],
    InscribeResultVariant
  >,
  'deploy_erc20' : ActorMethod<
    [string, string, number, bigint, string],
    TextResult
  >,
  'deploy_erc721_collection' : ActorMethod<[string, string], TextResult>,
  'estimate_inscription_cost' : ActorMethod<[bigint, bigint, bigint], bigint>,
  'etch_rune' : ActorMethod<
    [
      string,
      string,
      number,
      bigint,
      bigint,
      bigint,
      string,
      Uint8Array | number[],
      string,
      bigint,
    ],
    InscribeResultVariant
  >,
  'execute_alkane' : ActorMethod<
    [string, string, Uint8Array | number[], string, bigint],
    InscribeResultVariant
  >,
  'execute_evm_contract_call' : ActorMethod<
    [string, string, string, bigint, bigint],
    TextResult
  >,
  'execute_jupiter_swap' : ActorMethod<[string], TextResult>,
  'fund_inscription_address' : ActorMethod<
    [string, bigint, string, string, string],
    TextResult
  >,
  'get_admin' : ActorMethod<[], string>,
  'get_deploy_brc20_address' : ActorMethod<
    [string, bigint, bigint],
    TextResult
  >,
  'get_erc20_metadata' : ActorMethod<[string], TokenMetaResult>,
  'get_erc721_collection' : ActorMethod<[], string>,
  'get_etch_rune_address' : ActorMethod<
    [
      string,
      string,
      number,
      bigint,
      bigint,
      bigint,
      string,
      Uint8Array | number[],
    ],
    TextResult
  >,
  'get_eth_address' : ActorMethod<[], TextResult>,
  'get_eth_deposit_address' : ActorMethod<[bigint], TextResult>,
  'get_eth_nfts_for_user' : ActorMethod<[string, string], TextResult>,
  'get_inscription_address' : ActorMethod<
    [string, Uint8Array | number[]],
    TextResult
  >,
  'get_marketplace_principal' : ActorMethod<[], string>,
  'get_mint_brc20_address' : ActorMethod<[string, bigint], TextResult>,
  'get_my_inscriptions' : ActorMethod<[], InscriptionRecordsResult>,
  'get_platform_fee' : ActorMethod<
    [],
    [bigint, bigint, bigint, bigint, bigint, bigint]
  >,
  'get_rune_metadata' : ActorMethod<[string], TokenMetaResult>,
  'get_seller_btc_address' : ActorMethod<[], TextResult>,
  'get_seller_eth_address' : ActorMethod<[], TextResult>,
  'get_seller_sol_address' : ActorMethod<[], TextResult>,
  'get_sol_address' : ActorMethod<[], TextResult>,
  'get_sol_deposit_address' : ActorMethod<[bigint], TextResult>,
  'get_spl_metadata' : ActorMethod<[string], TokenMetaResult>,
  'get_transfer_brc20_address' : ActorMethod<[string, bigint], TextResult>,
  'get_user_btc_address' : ActorMethod<[string], TextResult>,
  'get_user_erc721_tokens' : ActorMethod<[string], Erc721TokensResult>,
  'get_user_eth_address' : ActorMethod<[string], TextResult>,
  'get_user_ordinals' : ActorMethod<
    [string],
    {
        'Ok' : {
          'tokens' : Array<
            {
              'content_url' : string,
              'content_type' : string,
              'inscription_id' : string,
              'number' : bigint,
            }
          >,
          'address' : string,
        }
      } |
      { 'Err' : FusionError }
  >,
  'get_user_sol_address' : ActorMethod<[string], TextResult>,
  'inscribe_ordinal' : ActorMethod<
    [string, Uint8Array | number[], string, bigint],
    InscribeResultVariant
  >,
  'mint_brc20' : ActorMethod<
    [string, bigint, string, bigint],
    InscribeResultVariant
  >,
  'mint_erc20' : ActorMethod<[string, string, bigint], TextResult>,
  'mint_erc721' : ActorMethod<[string, string], TextResult>,
  'mint_erc721_for_user' : ActorMethod<[string, string], TextResult>,
  'mint_rune' : ActorMethod<[bigint, number, string, bigint], TextResult>,
  'mint_sol_nft' : ActorMethod<[string, string], TextResult>,
  'send_eth_native' : ActorMethod<[string, string, bigint], TextResult>,
  'send_sol_native' : ActorMethod<[string, bigint], TextResult>,
  'set_marketplace' : ActorMethod<[string], NullResult>,
  'set_platform_fee' : ActorMethod<
    [bigint, bigint, bigint, bigint, bigint, bigint],
    NullResult
  >,
  'set_treasury' : ActorMethod<[string], NullResult>,
  'sign_eth_transaction' : ActorMethod<
    [bigint, Uint8Array | number[]],
    BytesResult
  >,
  'sign_sol_transaction' : ActorMethod<
    [bigint, Uint8Array | number[]],
    BytesResult
  >,
  'sweep_inscription_address' : ActorMethod<
    [string, Uint8Array | number[], bigint],
    InscribeResultVariant
  >,
  'transfer_brc20_inscribe' : ActorMethod<
    [string, bigint, string, bigint],
    InscribeResultVariant
  >,
  'transfer_erc721_for_seller' : ActorMethod<
    [string, string, string, string],
    TextResult
  >,
  'transfer_ordinal_for_seller' : ActorMethod<
    [string, string, string, string],
    TextResult
  >,
  'transfer_sol_nft_direct' : ActorMethod<[string, string, string], TextResult>,
  'transfer_token_utxos_for_seller' : ActorMethod<
    [string, string, string],
    TextResult
  >,
  'transform_chain_fusion' : ActorMethod<
    [
      {
        'context' : Uint8Array | number[],
        'response' : {
          'status' : bigint,
          'body' : Uint8Array | number[],
          'headers' : Array<{ 'value' : string, 'name' : string }>,
        },
      },
    ],
    {
      'status' : bigint,
      'body' : Uint8Array | number[],
      'headers' : Array<{ 'value' : string, 'name' : string }>,
    }
  >,
  'verify_erc1155_balance' : ActorMethod<
    [string, string, string, bigint],
    BoolResult
  >,
  'verify_erc721_deposited' : ActorMethod<[bigint, string, string], BoolResult>,
  'verify_erc721_owner' : ActorMethod<[string, string, string], BoolResult>,
  'verify_sol_nft_deposited' : ActorMethod<[bigint, string], BoolResult>,
  'verify_sol_nft_owner' : ActorMethod<[string, string], BoolResult>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
