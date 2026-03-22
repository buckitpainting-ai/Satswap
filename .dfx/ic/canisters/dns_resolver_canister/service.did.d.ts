import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface DNSRecord {
  'ttl' : bigint,
  'record_type' : string,
  'domain' : string,
  'value' : string,
  'timestamp' : bigint,
  'authority' : boolean,
}
export interface QueryStats {
  'avg_response_time_ms' : bigint,
  'total_queries' : bigint,
  'cache_misses' : bigint,
  'cache_hits' : bigint,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : DNSRecord } |
  { 'err' : string };
export type Result_3 = { 'ok' : Array<DNSRecord> } |
  { 'err' : string };
export type Result_4 = { 'ok' : string } |
  { 'err' : string };
export interface _SERVICE {
  'addAuthorizedResolver' : ActorMethod<[Principal], Result>,
  'clearExpiredRecords' : ActorMethod<[], Result_1>,
  'getCachedDomains' : ActorMethod<[], Array<string>>,
  'getDNSRecord' : ActorMethod<[string], [] | [DNSRecord]>,
  'getResolverInfo' : ActorMethod<
    [],
    {
      'authorized_resolvers' : Array<Principal>,
      'canister_id' : string,
      'version' : string,
      'cached_domains' : bigint,
    }
  >,
  'getResolverStats' : ActorMethod<[], QueryStats>,
  'healthCheck' : ActorMethod<
    [],
    { 'status' : string, 'uptime' : bigint, 'cache_size' : bigint }
  >,
  'migrateDomain' : ActorMethod<[string, string, string], Result_4>,
  'resolveAndTrack' : ActorMethod<[string], Result_2>,
  'resolveBulk' : ActorMethod<
    [Array<string>],
    Array<[string, [] | [DNSRecord]]>
  >,
  'resolveByType' : ActorMethod<[string, string], Result_3>,
  'resolveDomain' : ActorMethod<[string], Result_2>,
  'updateBulkDNS' : ActorMethod<
    [Array<[string, string, string, bigint]>],
    Result_1
  >,
  'updateDNSRecord' : ActorMethod<[string, string, string, bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
