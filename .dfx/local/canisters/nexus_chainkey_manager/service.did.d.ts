import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type BitcoinNetwork = { 'mainnet' : null } |
  { 'regtest' : null } |
  { 'testnet' : null };
export interface ChainAddresses {
  'solana' : [] | [Uint8Array | number[]],
  'ethereum' : [] | [Uint8Array | number[]],
  'bitcoinTaproot' : [] | [Uint8Array | number[]],
  'bitcoinEcdsa' : [] | [Uint8Array | number[]],
}
export interface GetUtxosResponse {
  'next_page' : [] | [Uint8Array | number[]],
  'tip_height' : number,
  'tip_block_hash' : Uint8Array | number[],
  'utxos' : Array<Utxo>,
}
export interface HttpHeader { 'value' : string, 'name' : string }
export interface HttpResponse {
  'status' : bigint,
  'body' : Uint8Array | number[],
  'headers' : Array<HttpHeader>,
}
export type Result = { 'ok' : Uint8Array | number[] } |
  { 'err' : string };
export type Result_1 = { 'ok' : null } |
  { 'err' : string };
export type Result_2 = { 'ok' : string } |
  { 'err' : string };
export type Result_3 = { 'ok' : GetUtxosResponse } |
  { 'err' : string };
export type Result_4 = { 'ok' : BigUint64Array | bigint[] } |
  { 'err' : string };
export type Result_5 = { 'ok' : bigint } |
  { 'err' : string };
export interface SupportedChain {
  'chainType' : string,
  'name' : string,
  'rpcUrl' : string,
  'explorerUrl' : string,
  'nativeSymbol' : string,
  'chainId' : [] | [bigint],
  'signatureScheme' : string,
}
export interface TransformArgs {
  'context' : Uint8Array | number[],
  'response' : HttpResponse,
}
export interface Utxo {
  'height' : number,
  'value' : bigint,
  'outpoint' : { 'txid' : Uint8Array | number[], 'vout' : number },
}
export interface _SERVICE {
  'evmJsonRpc' : ActorMethod<[string, string, string], Result_2>,
  'getAllPublicKeys' : ActorMethod<[], ChainAddresses>,
  'getBitcoinBalance' : ActorMethod<[string], Result_5>,
  'getBitcoinEcdsaPublicKey' : ActorMethod<[], Result>,
  'getBitcoinFeePercentiles' : ActorMethod<[], Result_4>,
  'getBitcoinSchnorrPublicKey' : ActorMethod<[], Result>,
  'getBitcoinUtxos' : ActorMethod<[string], Result_3>,
  'getEvmBalance' : ActorMethod<[string, string], Result_2>,
  'getEvmGasPrice' : ActorMethod<[string], Result_2>,
  'getEvmNonce' : ActorMethod<[string, string], Result_2>,
  'getEvmPublicKey' : ActorMethod<[], Result>,
  'getSolanaAccountInfo' : ActorMethod<[string], Result_2>,
  'getSolanaBalance' : ActorMethod<[string], Result_2>,
  'getSolanaPublicKey' : ActorMethod<[], Result>,
  'getSolanaRecentBlockhash' : ActorMethod<[], Result_2>,
  'getSolanaTokenAccounts' : ActorMethod<[string, string], Result_2>,
  'getStatus' : ActorMethod<
    [],
    {
      'ethRpc' : string,
      'btcNetwork' : BitcoinNetwork,
      'solanaRpc' : string,
      'schnorrKeyName' : string,
      'ecdsaKeyName' : string,
      'supportedChainCount' : bigint,
    }
  >,
  'getSupportedChains' : ActorMethod<[], Array<SupportedChain>>,
  'sendBitcoinTransaction' : ActorMethod<[Uint8Array | number[]], Result_1>,
  'sendEvmTransaction' : ActorMethod<[string, string], Result_2>,
  'sendSolanaTransaction' : ActorMethod<[string], Result_2>,
  'setEvmRpc' : ActorMethod<[string, string], Result_1>,
  'setKeyConfig' : ActorMethod<[string, string, BitcoinNetwork], Result_1>,
  'setSolanaRpc' : ActorMethod<[string], Result_1>,
  'signBitcoinEcdsa' : ActorMethod<[Uint8Array | number[]], Result>,
  'signBitcoinSchnorr' : ActorMethod<[Uint8Array | number[]], Result>,
  'signEvmTransaction' : ActorMethod<[Uint8Array | number[]], Result>,
  'signSolanaTransaction' : ActorMethod<[Uint8Array | number[]], Result>,
  'transformResponse' : ActorMethod<[TransformArgs], HttpResponse>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
