import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Asset {
  'id' : string,
  'contentType' : string,
  'data' : Uint8Array | number[],
  'size' : bigint,
  'filename' : string,
}
export interface DomainProcessingRequest {
  'voiceData' : [] | [string],
  'context' : string,
  'language' : [] | [string],
  'useAI' : boolean,
  'input' : string,
}
export interface ICVPSConfig {
  'features' : Array<VPSFeature>,
  'customDomainEnabled' : boolean,
  'corsEnabled' : boolean,
  'cyclesPerSecond' : bigint,
  'cacheEnabled' : boolean,
  'plan' : VPSPlan,
  'databaseEnabled' : boolean,
  'bandwidthGB' : bigint,
  'storageMB' : bigint,
  'memoryMB' : bigint,
  'apiHostingEnabled' : boolean,
  'cdnEnabled' : boolean,
  'httpsOnly' : boolean,
  'compressionEnabled' : boolean,
  'rateLimitRPS' : [] | [bigint],
}
export interface PerformanceStats {
  'bandwidth24hMB' : bigint,
  'lastAccessed' : bigint,
  'cyclesConsumed' : bigint,
  'peakConcurrentUsers' : bigint,
  'uptimePercentage' : number,
  'averageResponseTimeMs' : bigint,
  'requests24h' : bigint,
}
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : boolean } |
  { 'err' : string };
export type Result_2 = {
    'ok' : { 'vpsId' : string, 'price' : bigint, 'transactionId' : string }
  } |
  { 'err' : string };
export type Result_3 = { 'ok' : Website } |
  { 'err' : string };
export type Result_4 = { 'ok' : UserPreferences } |
  { 'err' : string };
export type Result_5 = { 'ok' : SubscriptionInfo } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'websiteId' : string, 'domainResult' : SmartDomainResult }
  } |
  { 'err' : string };
export interface SmartDomainResult {
  'tld' : string,
  'suggestions' : Array<string>,
  'domain' : string,
  'source' : string,
  'processingTimeMs' : bigint,
  'confidence' : number,
}
export interface SubscriptionInfo {
  'status' : string,
  'nextBillingDate' : bigint,
  'expiresAt' : bigint,
  'plan' : string,
  'lastPaymentTx' : [] | [string],
  'autoRenew' : boolean,
}
export interface Template {
  'id' : string,
  'js' : string,
  'css' : string,
  'thumbnail' : string,
  'isPremium' : boolean,
  'html' : string,
  'name' : string,
  'category' : string,
  'web3Features' : Array<string>,
}
export interface UserPreferences {
  'preferredLanguage' : string,
  'aiConfidenceThreshold' : number,
  'voiceInputEnabled' : boolean,
  'fallbackBehavior' : string,
  'enableAI' : boolean,
}
export type VPSFeature = { 'SSLCertificate' : null } |
  { 'PrioritySupport' : null } |
  { 'DatabaseStorage' : null } |
  { 'StaticHosting' : null } |
  { 'BackupStorage' : null } |
  { 'APIHosting' : null } |
  { 'WhiteLabel' : null } |
  { 'RealTimeAnalytics' : null } |
  { 'CustomDomain' : null } |
  { 'GlobalCDN' : null };
export type VPSPlan = { 'Starter' : null } |
  { 'Enterprise' : null } |
  { 'Professional' : null };
export interface Website {
  'id' : string,
  'content' : WebsiteContent,
  'isPublished' : boolean,
  'domain' : string,
  'subscription' : SubscriptionInfo,
  'owner' : Principal,
  'createdAt' : bigint,
  'updatedAt' : bigint,
  'settings' : WebsiteSettings,
  'performance' : PerformanceStats,
  'template' : string,
  'vpsConfig' : ICVPSConfig,
}
export interface WebsiteContent {
  'js' : string,
  'css' : string,
  'html' : string,
  'assets' : Array<Asset>,
}
export interface WebsiteSettings {
  'seoTitle' : string,
  'favicon' : string,
  'customCode' : string,
  'seoDescription' : string,
}
export interface _SERVICE {
  'checkAIAvailability' : ActorMethod<[], boolean>,
  'createWebsite' : ActorMethod<[string, string], Result>,
  'createWebsiteWithSmartDomain' : ActorMethod<
    [string, DomainProcessingRequest],
    Result_6
  >,
  'getSubscriptionStatus' : ActorMethod<[], Result_5>,
  'getTemplates' : ActorMethod<[], Array<Template>>,
  'getUserPreferences' : ActorMethod<[], Result_4>,
  'getUserWebsites' : ActorMethod<[], Array<Website>>,
  'getWebsite' : ActorMethod<[string], Result_3>,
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
  'publishWebsite' : ActorMethod<[string], Result>,
  'purchaseICVPS' : ActorMethod<[string, string, string], Result_2>,
  'purchaseSubscription' : ActorMethod<[string, string], Result>,
  'setUserPreferences' : ActorMethod<[UserPreferences], Result_1>,
  'updateWebsite' : ActorMethod<[string, WebsiteContent], Result_1>,
  'uploadAsset' : ActorMethod<
    [string, string, string, Uint8Array | number[]],
    Result
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
