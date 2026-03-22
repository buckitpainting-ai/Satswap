import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Character {
  'id' : string,
  'thumbnailUrl' : string,
  'previewVideoUrl' : string,
  'pricingTier' : PricingTier,
  'isUserUploaded' : boolean,
  'ownerPrincipal' : [] | [string],
  'characterType' : CharacterType,
  'name' : string,
  'createdAt' : bigint,
  'description' : string,
  'avatarImageUrl' : string,
  'isActive' : boolean,
  'defaultVoiceId' : string,
  'voiceMap' : VoiceMap,
}
export type CharacterType = { 'HistoricalStyle' : null } |
  { 'UserUploaded' : null } |
  { 'Animal' : null } |
  { 'Cartoon' : null } |
  { 'Fantasy' : null };
export interface HttpHeader { 'value' : string, 'name' : string }
export interface HttpResponsePayload {
  'status' : bigint,
  'body' : Uint8Array | number[],
  'headers' : Array<HttpHeader>,
}
export interface Job {
  'id' : string,
  'status' : JobStatus,
  'tweetUrl' : [] | [string],
  'postedAt' : [] | [bigint],
  'userAvatarUrl' : [] | [string],
  'failureReason' : [] | [string],
  'createdAt' : bigint,
  'userTwitterToken' : [] | [string],
  'audioUrl' : [] | [string],
  'languageCode' : string,
  'messageText' : string,
  'updatedAt' : bigint,
  'userPrincipal' : string,
  'characterId' : string,
  'paymentToken' : SupportedToken,
  'didTaskId' : [] | [string],
  'tweetId' : [] | [string],
  'videoUrl' : [] | [string],
  'mediaId' : [] | [string],
  'feeAmountBase' : bigint,
  'postingMode' : PostingMode,
}
export type JobStatus = { 'Queued' : null } |
  { 'GeneratingAudio' : null } |
  { 'Failed' : null } |
  { 'Refunded' : null } |
  { 'Posted' : null } |
  { 'SubmittedToDID' : null } |
  { 'PostingToTwitter' : null } |
  { 'ModerationFailed' : null } |
  { 'VideoReady' : null } |
  { 'Moderating' : null };
export interface JobSummary {
  'id' : string,
  'status' : JobStatus,
  'tweetUrl' : [] | [string],
  'createdAt' : bigint,
  'languageCode' : string,
  'messageText' : string,
  'updatedAt' : bigint,
  'characterId' : string,
}
export type PostingMode = { 'UserAccount' : string } |
  { 'ServiceAccount' : null };
export type PricingTier = { 'Premium' : null } |
  { 'Basic' : null } |
  { 'Standard' : null };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : string } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<JobSummary> } |
  { 'err' : string };
export type SupportedToken = { 'ICP' : null } |
  { 'ckBTC' : null } |
  { 'ckETH' : null } |
  { 'ckSOL' : null } |
  { 'ckUSDC' : null };
export interface TransformRawResponse {
  'status' : bigint,
  'context' : Uint8Array | number[],
  'body' : Uint8Array | number[],
  'headers' : Array<HttpHeader>,
}
export type VoiceMap = Array<[string, string]>;
export interface _SERVICE {
  'adminGetAllJobs' : ActorMethod<[], Result_3>,
  'adminGrantCredits' : ActorMethod<[string, bigint], Result>,
  'adminPollJob' : ActorMethod<[string], Result_1>,
  'adminProcessJob' : ActorMethod<[string], Result_1>,
  'adminRefundJob' : ActorMethod<[string], Result>,
  'adminReloadCharacters' : ActorMethod<[], Result_2>,
  'buyCredits' : ActorMethod<[string, SupportedToken], Result_2>,
  'buyCreditsFromWallet' : ActorMethod<[string, SupportedToken], Result_2>,
  'createJob' : ActorMethod<
    [string, string, string, PostingMode, SupportedToken, [] | [string]],
    Result_1
  >,
  'disconnectTwitter' : ActorMethod<[], undefined>,
  'getCharacter' : ActorMethod<[string], [] | [Character]>,
  'getCharacters' : ActorMethod<[], Array<Character>>,
  'getCreditPacks' : ActorMethod<[], Array<[string, bigint, bigint]>>,
  'getFeeEstimate' : ActorMethod<
    [string, SupportedToken, boolean],
    [] | [
      { 'feeAmount' : bigint, 'usdEquivalent' : string, 'tokenSymbol' : string }
    ]
  >,
  'getInfo' : ActorMethod<
    [],
    {
      'serviceHandle' : string,
      'totalChars' : bigint,
      'totalJobs' : bigint,
      'version' : string,
    }
  >,
  'getJob' : ActorMethod<[string], [] | [JobSummary]>,
  'getJobFull' : ActorMethod<[string], [] | [Job]>,
  'getMyCredits' : ActorMethod<[], bigint>,
  'getMyDepositAccount' : ActorMethod<
    [],
    { 'owner' : string, 'subaccount' : Uint8Array | number[] }
  >,
  'getMyJobs' : ActorMethod<[], Array<JobSummary>>,
  'getPackTokenCost' : ActorMethod<[string, SupportedToken], Result_2>,
  'getSupportedLanguages' : ActorMethod<[], Array<[string, string]>>,
  'getTwitterAuthUrl' : ActorMethod<[], string>,
  'hasTwitterConnected' : ActorMethod<[], boolean>,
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
      'upgrade' : [] | [boolean],
      'streaming_strategy' : [] | [null],
      'status_code' : number,
    }
  >,
  'pollJobVideo' : ActorMethod<[string], Result_1>,
  'processJob' : ActorMethod<[string], Result_1>,
  'registerUserCharacter' : ActorMethod<
    [string, string, string, string],
    Result_1
  >,
  'setAdmin' : ActorMethod<[string], Result>,
  'setApiKeys' : ActorMethod<
    [string, string, string, string, string, string, string, string],
    Result
  >,
  'setBlockedTerms' : ActorMethod<[Array<string>], Result>,
  'setCharacterActive' : ActorMethod<[string, boolean], Result>,
  'setCreditPacks' : ActorMethod<[Array<[string, bigint, bigint]>], Result>,
  'storeUserAvatarBlob' : ActorMethod<
    [Uint8Array | number[], string],
    Result_1
  >,
  'storeUserTwitterToken' : ActorMethod<[string], Result>,
  'transform_response' : ActorMethod<
    [TransformRawResponse],
    HttpResponsePayload
  >,
  'updateRates' : ActorMethod<[Array<[string, bigint]>], Result>,
  'upsertCharacter' : ActorMethod<[Character], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
