import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type Result = {
    'ok' : { 'vpsId' : string, 'price' : string, 'transactionId' : string }
  } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export interface Website {
  'id' : string,
  'domain' : string,
  'owner' : Principal,
  'html' : string,
  'name' : string,
  'createdAt' : bigint,
  'updatedAt' : bigint,
}
export interface _SERVICE {
  'createWebsite' : ActorMethod<[string, string, string], Result_1>,
  'deployWebsite' : ActorMethod<[string, string], Result>,
  'getWebsite' : ActorMethod<[string], [] | [Website]>,
  'http_request' : ActorMethod<
    [
      {
        'url' : string,
        'method' : string,
        'body' : Uint8Array | number[],
        'headers' : Array<[string, string]>,
      },
    ],
    {
      'body' : Uint8Array | number[],
      'headers' : Array<[string, string]>,
      'streaming_strategy' : [] | [{ 'callback' : [Principal, string] }],
      'status_code' : number,
    }
  >,
  'listWebsites' : ActorMethod<[], Array<Website>>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
