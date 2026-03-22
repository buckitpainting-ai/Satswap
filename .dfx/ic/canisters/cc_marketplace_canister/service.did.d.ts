import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface Auction {
  'reservePrice' : bigint,
  'settled' : boolean,
  'endTime' : bigint,
  'auctionType' : AuctionType,
  'listingId' : bigint,
  'highBid' : bigint,
  'highBidder' : [] | [Principal],
  'startPrice' : bigint,
}
export type AuctionType = { 'Dutch' : null } |
  { 'English' : null };
export interface CollectionRecord {
  'id' : bigint,
  'creator' : Principal,
  'verified' : boolean,
  'name' : string,
  'description' : string,
  'logoUrl' : string,
  'bannerUrl' : string,
  'registeredAt' : bigint,
  'standard' : NftStandard,
  'symbol' : string,
  'contractId' : string,
}
export type Error = { 'AuctionEnded' : null } |
  { 'BelowReserve' : null } |
  { 'InvalidInput' : null } |
  { 'InvalidPrice' : null } |
  { 'InvalidCurrency' : null } |
  { 'AuctionNotEnded' : null } |
  { 'OwnershipVerificationFailed' : null } |
  { 'NotFound' : null } |
  { 'Unauthorized' : null } |
  { 'InvalidStandard' : null } |
  { 'NotOwner' : null } |
  { 'AlreadyListed' : null } |
  { 'TransferFailed' : string } |
  { 'Expired' : null } |
  { 'InsufficientFunds' : null };
export interface Listing {
  'id' : bigint,
  'status' : ListingStatus,
  'tokenId' : string,
  'expiresAt' : [] | [bigint],
  'royaltyBps' : bigint,
  'collectionId' : string,
  'listedAt' : bigint,
  'nftStandard' : NftStandard,
  'creatorAddr' : Principal,
  'seller' : Principal,
  'depositAddress' : [] | [string],
  'currency' : string,
  'price' : bigint,
}
export type ListingStatus = { 'Sold' : null } |
  { 'Active' : null } |
  { 'Cancelled' : null } |
  { 'Expired' : null };
export interface MarketplaceStats {
  'feesCollected' : bigint,
  'totalVolume' : bigint,
  'activeListings' : bigint,
  'totalCreators' : bigint,
  'totalNFTs' : bigint,
  'totalListings' : bigint,
}
export type NftStandard = { 'Stamp' : null } |
  { 'SolanaSPL' : null } |
  { 'Executable' : null } |
  { 'ICRC7' : null } |
  { 'Rune' : null } |
  { 'BRC20V2' : null } |
  { 'BRC20' : null } |
  { 'Ordinal' : null } |
  { 'Alkane' : null } |
  { 'ERC1155' : null } |
  { 'Atomical' : null } |
  { 'PolyArt' : null } |
  { 'ERC721' : null };
export interface Offer {
  'id' : bigint,
  'expiresAt' : bigint,
  'listingId' : bigint,
  'createdAt' : bigint,
  'currency' : string,
  'buyer' : Principal,
  'accepted' : boolean,
  'amount' : bigint,
}
export type Result = { 'ok' : null } |
  { 'err' : Error };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : Error };
export type Result_2 = { 'ok' : string } |
  { 'err' : Error };
export interface _SERVICE {
  'acceptOffer' : ActorMethod<[bigint, [] | [string]], Result>,
  'buyNFT' : ActorMethod<[bigint, string, string, [] | [string]], Result>,
  'cancelListing' : ActorMethod<[bigint], Result>,
  'cancelOffer' : ActorMethod<[bigint], Result>,
  'createAuction' : ActorMethod<
    [bigint, AuctionType, bigint, bigint, bigint],
    Result
  >,
  'getAuction' : ActorMethod<[bigint], [] | [Auction]>,
  'getCollections' : ActorMethod<
    [bigint, bigint, [] | [NftStandard]],
    Array<CollectionRecord>
  >,
  'getCollectionsByCreator' : ActorMethod<[Principal], Array<CollectionRecord>>,
  'getDepositAddress' : ActorMethod<[bigint], Result_2>,
  'getListing' : ActorMethod<[bigint], [] | [Listing]>,
  'getListings' : ActorMethod<[bigint, bigint, [] | [string]], Array<Listing>>,
  'getListingsBySeller' : ActorMethod<[Principal], Array<Listing>>,
  'getOffer' : ActorMethod<[bigint], [] | [Offer]>,
  'getOffersByListing' : ActorMethod<[bigint], Array<Offer>>,
  'getStats' : ActorMethod<[], MarketplaceStats>,
  'listNFT' : ActorMethod<
    [NftStandard, string, string, bigint, string, bigint, [] | [bigint]],
    Result_1
  >,
  'makeOffer' : ActorMethod<[bigint, bigint, string, bigint], Result_1>,
  'placeAuctionBid' : ActorMethod<[bigint, bigint], Result>,
  'registerCollection' : ActorMethod<
    [NftStandard, string, string, string, string, string, string],
    Result_1
  >,
  'setAssetCanister' : ActorMethod<[string], Result>,
  'setBitcoinIndexer' : ActorMethod<[string], Result>,
  'setChainFusion' : ActorMethod<[string], Result>,
  'setCollectionCanister' : ActorMethod<[string], Result>,
  'setCreationToken' : ActorMethod<[string], Result>,
  'setPaused' : ActorMethod<[boolean], Result>,
  'setPaymentHub' : ActorMethod<[string], Result>,
  'settleAuction' : ActorMethod<[bigint, [] | [string]], Result>,
  'verifyCollection' : ActorMethod<[bigint], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
