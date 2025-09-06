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
export type Result = { 'ok' : string } |
  { 'err' : string };
export type Result_1 = { 'ok' : boolean } |
  { 'err' : string };
export type Result_2 = { 'ok' : Website } |
  { 'err' : string };
export type Result_3 = { 'ok' : SubscriptionInfo } |
  { 'err' : string };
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
  'template' : string,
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
  'createWebsite' : ActorMethod<[string, string], Result>,
  'getSubscriptionStatus' : ActorMethod<[], Result_3>,
  'getTemplates' : ActorMethod<[], Array<Template>>,
  'getUserWebsites' : ActorMethod<[], Array<Website>>,
  'getWebsite' : ActorMethod<[string], Result_2>,
  'publishWebsite' : ActorMethod<[string], Result>,
  'purchaseSubscription' : ActorMethod<[string], Result>,
  'updateWebsite' : ActorMethod<[string, WebsiteContent], Result_1>,
  'uploadAsset' : ActorMethod<
    [string, string, string, Uint8Array | number[]],
    Result
  >,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
