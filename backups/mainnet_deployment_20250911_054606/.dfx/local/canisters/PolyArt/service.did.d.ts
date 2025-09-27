import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface CanisterCreature {
  'id' : bigint,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'accumulated_revenue' : bigint,
  'staking_multiplier' : bigint,
  'minted_timestamp' : bigint,
  'trading_fee_discount' : bigint,
  'creature_type' : CreatureType,
  'last_claim_timestamp' : bigint,
  'is_staked' : boolean,
  'rarity' : RarityTier,
  'ordinal_id' : string,
  'stake_unlock_time' : [] | [bigint],
}
export type CreatureType = { 'Bear' : null } |
  { 'Bull' : null };
export interface DomainNFT {
  'id' : bigint,
  'tld' : string,
  'purchase_price' : bigint,
  'dns_records' : Array<[string, string]>,
  'domain' : string,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'last_resolution_check' : bigint,
  'transfer_count' : bigint,
  'expiry_timestamp' : [] | [bigint],
  'registrar' : Principal,
  'registration_timestamp' : bigint,
  'is_lifetime' : boolean,
}
export interface NFT {
  'id' : bigint,
  'image_url' : string,
  'owner' : Principal,
  'metadata' : string,
  'is_bitcoin_ordinal' : boolean,
  'artist' : Principal,
  'royalty' : bigint,
  'ordinal_id' : [] | [string],
}
export type RarityTier = { 'Epic' : null } |
  { 'Rare' : null } |
  { 'Legendary' : null } |
  { 'Common' : null };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : { 'failed' : bigint, 'synced' : bigint } } |
  { 'err' : string };
export type Result_10 = { 'ok' : NFT } |
  { 'err' : string };
export type Result_11 = { 'ok' : Array<[string, string]> } |
  { 'err' : string };
export type Result_12 = {
    'ok' : { 'skipped' : bigint, 'errors' : bigint, 'registered' : bigint }
  } |
  { 'err' : string };
export type Result_13 = { 'ok' : { 'successCount' : bigint } } |
  { 'err' : string };
export type Result_2 = {
    'ok' : { 'records' : Array<[string, string]>, 'owner' : Principal }
  } |
  { 'err' : string };
export type Result_3 = { 'ok' : { 'recovered' : bigint, 'skipped' : bigint } } |
  { 'err' : string };
export type Result_4 = {
    'ok' : { 'tokenId' : bigint, 'price' : bigint, 'transactionId' : string }
  } |
  { 'err' : string };
export type Result_5 = { 'ok' : { 'tokenId' : bigint } } |
  { 'err' : string };
export type Result_6 = {
    'ok' : { 'tokenIds' : Array<bigint>, 'count' : bigint }
  } |
  { 'err' : string };
export type Result_8 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_9 = { 'ok' : Principal } |
  { 'err' : string };
export interface WisemanDomainInfo {
  'tld' : string,
  'expiresAt' : [] | [bigint],
  'domain' : string,
  'owner' : Principal,
  'metadata' : WisemanDomainMetadata,
  'transferHistory' : Array<WisemanTransferRecord>,
  'registeredAt' : bigint,
  'isLifetime' : boolean,
}
export interface WisemanDomainMetadata {
  'website_url' : [] | [string],
  'purchase_price' : bigint,
  'market_value' : [] | [bigint],
  'image_url' : string,
  'name' : string,
  'tags' : Array<string>,
  'description' : string,
  'social_links' : Array<[string, string]>,
}
export interface WisemanPortfolioStats {
  'totalValue' : bigint,
  'totalDomains' : bigint,
  'recentActivity' : Array<WisemanTransferRecord>,
  'lifetimeDomains' : bigint,
  'expiringDomains' : bigint,
  'topTLDs' : Array<[string, bigint]>,
}
export interface WisemanTransferRecord {
  'toOwner' : Principal,
  'transferType' : WisemanTransferType,
  'timestamp' : bigint,
  'txHash' : [] | [string],
  'fromOwner' : Principal,
}
export type WisemanTransferType = { 'Inheritance' : null } |
  { 'Gift' : null } |
  { 'Sale' : bigint } |
  { 'Transfer' : null };
export interface _SERVICE {
  'batchDomainCheck' : ActorMethod<
    [Array<string>],
    Array<[string, [] | [Principal]]>
  >,
  'batchSetDNSRecords' : ActorMethod<
    [Array<[string, string, string]>],
    Result_13
  >,
  'batchUpdateDomainImages' : ActorMethod<[Array<[bigint, string]>], Result_8>,
  'batchVerifyOwnership' : ActorMethod<
    [Array<string>, Principal],
    Array<[string, boolean]>
  >,
  'bulkRegisterDomainsGlobally' : ActorMethod<[], Result_12>,
  'calculateRevenueShare' : ActorMethod<[bigint], bigint>,
  'distributeListingRevenue' : ActorMethod<[string, bigint, string], Result>,
  'distributeRevenue' : ActorMethod<[bigint, string], Result>,
  'getAllCanisterCreatures' : ActorMethod<
    [],
    Array<[bigint, CanisterCreature]>
  >,
  'getAllDomainNFTs' : ActorMethod<[], Array<[bigint, DomainNFT]>>,
  'getAllDomainsBy' : ActorMethod<[Principal], Array<WisemanDomainInfo>>,
  'getAllDomainsIncludingOld' : ActorMethod<
    [],
    {
      'current_storage' : Array<[bigint, DomainNFT]>,
      'total_count' : bigint,
      'old_storage' : Array<[bigint, DomainNFT]>,
    }
  >,
  'getAllNFTs' : ActorMethod<[], Array<[bigint, NFT]>>,
  'getDNSRecords' : ActorMethod<[string], Result_11>,
  'getDomainCount' : ActorMethod<[Principal], bigint>,
  'getDomainInfo' : ActorMethod<[string], [] | [WisemanDomainInfo]>,
  'getDomainOwner' : ActorMethod<[string], [] | [Principal]>,
  'getDomainsByOwner' : ActorMethod<[Principal], Array<[bigint, DomainNFT]>>,
  'getEcosystemStats' : ActorMethod<
    [],
    {
      'totalCreatures' : bigint,
      'lastDistribution' : bigint,
      'totalHolders' : bigint,
      'totalRevenue' : bigint,
    }
  >,
  'getLimitedEditionInfo' : ActorMethod<
    [],
    { 'total' : bigint, 'minted' : bigint, 'remaining' : bigint }
  >,
  'getOldStorageDomains' : ActorMethod<[], Array<[bigint, DomainNFT]>>,
  'getPortalDomains' : ActorMethod<
    [],
    {
      'totalDomains' : bigint,
      'featuredDomains' : Array<
        { 'tld' : string, 'domain' : string, 'description' : string }
      >,
      'tldCounts' : Array<[string, bigint]>,
    }
  >,
  'getPortalStats' : ActorMethod<
    [],
    {
      'totalDomains' : bigint,
      'totalTLDs' : bigint,
      'recentDomains' : Array<
        { 'tld' : string, 'domain' : string, 'timestamp' : bigint }
      >,
      'totalOwners' : bigint,
    }
  >,
  'getPortfolioStats' : ActorMethod<[Principal], WisemanPortfolioStats>,
  'getSystemHealth' : ActorMethod<[], string>,
  'getTLDStats' : ActorMethod<
    [],
    Array<[string, { 'featured' : boolean, 'count' : bigint }]>
  >,
  'getTotalDomains' : ActorMethod<[], bigint>,
  'getTradingDiscount' : ActorMethod<[Principal], bigint>,
  'getVersion' : ActorMethod<[], string>,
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
  'icrc7_metadata' : ActorMethod<[bigint], Result_10>,
  'icrc7_owner_of' : ActorMethod<[bigint], Result_9>,
  'isDomainAvailable' : ActorMethod<[string], boolean>,
  'mint' : ActorMethod<
    [Principal, Principal, string, string, bigint],
    Result_8
  >,
  'mintBitcoinOrdinal' : ActorMethod<
    [Principal, Principal, string, string, string, bigint],
    Result_8
  >,
  'mintCanisterCreature' : ActorMethod<
    [Principal, CreatureType, RarityTier, string, string, string],
    Result_8
  >,
  'mintDomain' : ActorMethod<
    [Principal, string, string, bigint, boolean, string, string],
    Result_5
  >,
  'mintDomainsBulk' : ActorMethod<
    [
      Principal,
      Array<
        {
          'tld' : string,
          'purchase_price' : bigint,
          'domain' : string,
          'image_url' : string,
          'metadata' : string,
          'is_lifetime' : boolean,
        }
      >,
      string,
    ],
    Result_6
  >,
  'mintLaunchCanisterCreature' : ActorMethod<
    [
      {
        'image_url' : string,
        'owner' : { 'principal' : string },
        'metadata' : string,
        'creature_type' : CreatureType,
        'rarity' : RarityTier,
        'ordinal_id' : string,
      },
    ],
    Result_5
  >,
  'purchaseDomain' : ActorMethod<[string, string, string, boolean], Result_4>,
  'recordEcosystemRevenue' : ActorMethod<[bigint], Result>,
  'recoverDomainsFromOldStorage' : ActorMethod<[], Result_3>,
  'resolveDomain' : ActorMethod<[string], Result_2>,
  'searchDomains' : ActorMethod<
    [string],
    Array<{ 'tld' : string, 'domain' : string, 'owner' : Principal }>
  >,
  'setDNSRecord' : ActorMethod<[string, string, string], Result>,
  'setEcosystemDomainRouting' : ActorMethod<[string, string], Result>,
  'stakeCanisterCreature' : ActorMethod<[bigint, bigint], Result>,
  'syncWithBackupCanister' : ActorMethod<[], Result_1>,
  'transferCanisterCreature' : ActorMethod<[bigint, Principal], Result>,
  'transferDomain' : ActorMethod<[bigint, Principal], Result>,
  'transferDomainByName' : ActorMethod<
    [string, Principal, WisemanTransferType],
    Result
  >,
  'updateDomainImage' : ActorMethod<[bigint, string], Result>,
  'verifyDomainOwnership' : ActorMethod<[string, Principal], boolean>,
  'verifyDomainOwnershipEnhanced' : ActorMethod<[string, Principal], boolean>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
