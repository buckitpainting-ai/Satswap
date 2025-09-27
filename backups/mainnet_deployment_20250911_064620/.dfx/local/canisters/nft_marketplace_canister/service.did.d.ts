import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Listing {
  'id' : bigint,
  'is_moderated' : boolean,
  'seller' : Principal,
  'nftId' : bigint,
  'price' : bigint,
}
export type Result = { 'ok' : string } |
  { 'err' : string };
export interface _SERVICE {
  'buyNFT' : ActorMethod<[bigint], Result>,
  'getListings' : ActorMethod<[], Array<Listing>>,
  'listNFT' : ActorMethod<[bigint, bigint], Result>,
  'mintNFT' : ActorMethod<[], Result>,
  'removeListing' : ActorMethod<[bigint], string>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
