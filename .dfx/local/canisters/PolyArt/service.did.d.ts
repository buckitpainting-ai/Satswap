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
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : { 'tokenId' : bigint } } |
  { 'err' : string };
export type Result_3 = { 'ok' : Principal } |
  { 'err' : string };
export type Result_4 = { 'ok' : NFT } |
  { 'err' : string };
export type Result_5 = { 'ok' : { 'creatures' : Array<CanisterCreature> } } |
  { 'err' : string };
export interface _SERVICE {
  'calculateRevenueShare' : ActorMethod<[bigint], bigint>,
  'distributeListingRevenue' : ActorMethod<[string, bigint, string], Result>,
  'distributeRevenue' : ActorMethod<[bigint, string], Result>,
  'getAllCanisterCreatures' : ActorMethod<
    [],
    Array<[bigint, CanisterCreature]>
  >,
  'getAllDomainNFTs' : ActorMethod<[], Array<[bigint, DomainNFT]>>,
  'getAllNFTs' : ActorMethod<[], Array<[bigint, NFT]>>,
  'getDomainsByOwner' : ActorMethod<[Principal], Array<DomainNFT>>,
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
  'getTradingDiscount' : ActorMethod<[Principal], bigint>,
  'getUserCanisterCreatures' : ActorMethod<[string], Result_5>,
  'icrc7_metadata' : ActorMethod<[bigint], Result_4>,
  'icrc7_owner_of' : ActorMethod<[bigint], Result_3>,
  'isDomainAvailable' : ActorMethod<[string], boolean>,
  'mint' : ActorMethod<
    [Principal, Principal, string, string, bigint],
    Result_1
  >,
  'mintBitcoinOrdinal' : ActorMethod<
    [Principal, Principal, string, string, string, bigint],
    Result_1
  >,
  'mintCanisterCreature' : ActorMethod<
    [Principal, CreatureType, RarityTier, string, string, string],
    Result_1
  >,
  'mintDomain' : ActorMethod<
    [Principal, string, string, bigint, boolean, string, string],
    Result_1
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
    Result_2
  >,
  'purchaseCanisterCreature' : ActorMethod<
    [bigint, string, CreatureType, RarityTier, number],
    Result_1
  >,
  'recordEcosystemRevenue' : ActorMethod<[bigint], Result>,
  'stakeCanisterCreature' : ActorMethod<[bigint, bigint], Result>,
  'transferCanisterCreature' : ActorMethod<[bigint, Principal], Result>,
  'transferDomain' : ActorMethod<[string, Principal], Result>,
  'verifyDomainOwnership' : ActorMethod<[string, Principal], boolean>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
