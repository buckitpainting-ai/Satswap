import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface BatchResult {
  'successful' : Array<string>,
  'failed' : Array<[string, string]>,
}
export interface DomainInfo {
  'tld' : string,
  'expiresAt' : [] | [bigint],
  'domain' : string,
  'owner' : Principal,
  'metadata' : DomainMetadata,
  'transferHistory' : Array<TransferRecord>,
  'registeredAt' : bigint,
  'isLifetime' : boolean,
}
export interface DomainMetadata {
  'website_url' : [] | [string],
  'purchase_price' : bigint,
  'market_value' : [] | [bigint],
  'image_url' : string,
  'name' : string,
  'tags' : Array<string>,
  'description' : string,
  'social_links' : Array<[string, string]>,
}
export interface PortfolioStats {
  'totalValue' : bigint,
  'totalDomains' : bigint,
  'recentActivity' : Array<TransferRecord>,
  'lifetimeDomains' : bigint,
  'expiringDomains' : bigint,
  'topTLDs' : Array<[string, bigint]>,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export interface TransferRecord {
  'toOwner' : Principal,
  'transferType' : TransferType,
  'timestamp' : bigint,
  'txHash' : [] | [string],
  'fromOwner' : Principal,
}
export type TransferType = { 'Inheritance' : null } |
  { 'Gift' : null } |
  { 'Sale' : bigint } |
  { 'Transfer' : null };
export interface _SERVICE {
  'batchDomainCheck' : ActorMethod<
    [Array<string>],
    Array<[string, [] | [Principal]]>
  >,
  'batchRegisterDomains' : ActorMethod<[Array<DomainInfo>], BatchResult>,
  'batchVerifyOwnership' : ActorMethod<
    [Array<string>, Principal],
    Array<[string, boolean]>
  >,
  'findDomainsBySLD' : ActorMethod<
    [string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'findDomainsByTLD' : ActorMethod<
    [string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'findExactDomain' : ActorMethod<
    [string],
    [] | [{ 'tld' : string, 'domain' : string, 'owner' : Principal }]
  >,
  'getAllDomainsBy' : ActorMethod<[Principal], Array<DomainInfo>>,
  'getCelebrityDomains' : ActorMethod<[], Array<DomainInfo>>,
  'getCriticalDomains' : ActorMethod<[], Array<DomainInfo>>,
  'getDomainCount' : ActorMethod<[Principal], bigint>,
  'getDomainInfo' : ActorMethod<[string], [] | [DomainInfo]>,
  'getDomainOwner' : ActorMethod<[string], [] | [Principal]>,
  'getPortfolioStats' : ActorMethod<[Principal], PortfolioStats>,
  'getSystemHealth' : ActorMethod<[], string>,
  'getTotalDomains' : ActorMethod<[], bigint>,
  'getVersion' : ActorMethod<[], string>,
  'registerDomain' : ActorMethod<[DomainInfo], Result>,
  'searchDomains' : ActorMethod<
    [string, string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'searchDomainsAdvanced' : ActorMethod<
    [string],
    Array<
      {
        'tld' : string,
        'matchType' : string,
        'domain' : string,
        'owner' : Principal,
      }
    >
  >,
  'transferDomain' : ActorMethod<[string, Principal, TransferType], Result>,
  'verifyDomainOwnership' : ActorMethod<[string, Principal], boolean>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
