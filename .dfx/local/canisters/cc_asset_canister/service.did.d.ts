import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type AssetId = string;
export interface AssetMetadata {
  'sha256' : Uint8Array | number[],
  'contentType' : string,
  'assetId' : AssetId,
  'finalized' : boolean,
  'chunkCount' : bigint,
  'totalBytes' : bigint,
  'uploadedAt' : bigint,
  'uploadedBy' : Principal,
}
export interface HttpRequest {
  'url' : string,
  'method' : string,
  'body' : Uint8Array | number[],
  'headers' : Array<[string, string]>,
}
export interface HttpResponse {
  'body' : Uint8Array | number[],
  'headers' : Array<[string, string]>,
  'streaming_strategy' : [] | [StreamingStrategy],
  'status_code' : number,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export interface StreamingCallbackResponse {
  'token' : [] | [StreamingToken],
  'body' : Uint8Array | number[],
}
export type StreamingStrategy = {
    'Callback' : { 'token' : StreamingToken, 'callback' : [Principal, string] }
  };
export interface StreamingToken {
  'assetId' : AssetId,
  'nextChunkIndex' : bigint,
}
export interface _SERVICE {
  'acceptCycles' : ActorMethod<[], undefined>,
  'addUploader' : ActorMethod<[Principal], Result>,
  'cyclesBalance' : ActorMethod<[], bigint>,
  'finalizeUpload' : ActorMethod<[AssetId], Result>,
  'getAssetMetadata' : ActorMethod<[AssetId], [] | [AssetMetadata]>,
  'http_request' : ActorMethod<[HttpRequest], HttpResponse>,
  'http_streaming_callback' : ActorMethod<
    [StreamingToken],
    StreamingCallbackResponse
  >,
  'initUpload' : ActorMethod<
    [AssetId, string, bigint, bigint, Uint8Array | number[]],
    Result
  >,
  'removeAsset' : ActorMethod<[AssetId], Result>,
  'storageStats' : ActorMethod<
    [],
    { 'chunkCount' : bigint, 'cyclesBalance' : bigint, 'assetCount' : bigint }
  >,
  'uploadChunk' : ActorMethod<[AssetId, bigint, Uint8Array | number[]], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
