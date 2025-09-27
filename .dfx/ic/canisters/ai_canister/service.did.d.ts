import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface AIRequest {
  'requester' : Principal,
  'context' : [] | [string],
  'data' : string,
  'requestType' : AIRequestType,
}
export type AIRequestType = {
    'WebsiteGeneration' : {
      'domain' : string,
      'style' : string,
      'prompt' : string,
    }
  } |
  { 'GeneralQuery' : { 'query' : string } } |
  {
    'ProjectEvaluation' : { 'projectData' : string, 'contractCode' : string }
  } |
  {
    'NFTRecommendation' : {
      'preferences' : Array<string>,
      'userWallet' : Principal,
    }
  } |
  {
    'TradingAnalysis' : {
      'query' : string,
      'tokens' : Array<string>,
      'amount' : bigint,
    }
  } |
  { 'GameOptimization' : { 'playerData' : string, 'gameType' : string } };
export interface AIResponse {
  'data' : string,
  'recommendations' : Array<string>,
  'processingTime' : bigint,
  'success' : boolean,
  'confidence' : number,
}
export interface Embedding {
  'id' : string,
  'metadata' : string,
  'vector' : Vector,
  'timestamp' : bigint,
  'category' : string,
}
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : AIResponse } |
  { 'err' : string };
export type Vector = Array<number>;
export interface _SERVICE {
  'findSimilarEmbeddings' : ActorMethod<
    [Vector, string, bigint],
    Array<Embedding>
  >,
  'getAISystemStatus' : ActorMethod<
    [],
    {
      'isActive' : boolean,
      'uptime' : bigint,
      'totalModules' : bigint,
      'modulesOnline' : bigint,
      'systemHealth' : string,
    }
  >,
  'getStats' : ActorMethod<
    [],
    {
      'modelCount' : bigint,
      'vectorCount' : bigint,
      'uptime' : bigint,
      'requestCount' : bigint,
    }
  >,
  'healthCheck' : ActorMethod<[], boolean>,
  'initializeAISystem' : ActorMethod<[], Result>,
  'isAISystemActive' : ActorMethod<[], boolean>,
  'processAIRequest' : ActorMethod<[AIRequest], Result_1>,
  'storeEmbedding' : ActorMethod<[Embedding], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
