export const idlFactory = ({ IDL }) => {
  const Error = IDL.Variant({
    'AuctionEnded' : IDL.Null,
    'BelowReserve' : IDL.Null,
    'InvalidInput' : IDL.Null,
    'InvalidPrice' : IDL.Null,
    'InvalidCurrency' : IDL.Null,
    'AuctionNotEnded' : IDL.Null,
    'OwnershipVerificationFailed' : IDL.Null,
    'NotFound' : IDL.Null,
    'Unauthorized' : IDL.Null,
    'InvalidStandard' : IDL.Null,
    'NotOwner' : IDL.Null,
    'AlreadyListed' : IDL.Null,
    'TransferFailed' : IDL.Text,
    'Expired' : IDL.Null,
    'InsufficientFunds' : IDL.Null,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : Error });
  const AuctionType = IDL.Variant({ 'Dutch' : IDL.Null, 'English' : IDL.Null });
  const Auction = IDL.Record({
    'reservePrice' : IDL.Nat,
    'settled' : IDL.Bool,
    'endTime' : IDL.Int,
    'auctionType' : AuctionType,
    'listingId' : IDL.Nat,
    'highBid' : IDL.Nat,
    'highBidder' : IDL.Opt(IDL.Principal),
    'startPrice' : IDL.Nat,
  });
  const NftStandard = IDL.Variant({
    'Stamp' : IDL.Null,
    'SolanaSPL' : IDL.Null,
    'Executable' : IDL.Null,
    'ICRC7' : IDL.Null,
    'Rune' : IDL.Null,
    'BRC20V2' : IDL.Null,
    'BRC20' : IDL.Null,
    'Ordinal' : IDL.Null,
    'Alkane' : IDL.Null,
    'ERC1155' : IDL.Null,
    'Atomical' : IDL.Null,
    'PolyArt' : IDL.Null,
    'ERC721' : IDL.Null,
  });
  const CollectionRecord = IDL.Record({
    'id' : IDL.Nat,
    'creator' : IDL.Principal,
    'verified' : IDL.Bool,
    'name' : IDL.Text,
    'description' : IDL.Text,
    'logoUrl' : IDL.Text,
    'bannerUrl' : IDL.Text,
    'registeredAt' : IDL.Int,
    'standard' : NftStandard,
    'symbol' : IDL.Text,
    'contractId' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Text, 'err' : Error });
  const ListingStatus = IDL.Variant({
    'Sold' : IDL.Null,
    'Active' : IDL.Null,
    'Cancelled' : IDL.Null,
    'Expired' : IDL.Null,
  });
  const Listing = IDL.Record({
    'id' : IDL.Nat,
    'status' : ListingStatus,
    'tokenId' : IDL.Text,
    'expiresAt' : IDL.Opt(IDL.Int),
    'royaltyBps' : IDL.Nat,
    'collectionId' : IDL.Text,
    'listedAt' : IDL.Int,
    'nftStandard' : NftStandard,
    'creatorAddr' : IDL.Principal,
    'seller' : IDL.Principal,
    'depositAddress' : IDL.Opt(IDL.Text),
    'currency' : IDL.Text,
    'price' : IDL.Nat,
  });
  const Offer = IDL.Record({
    'id' : IDL.Nat,
    'expiresAt' : IDL.Int,
    'listingId' : IDL.Nat,
    'createdAt' : IDL.Int,
    'currency' : IDL.Text,
    'buyer' : IDL.Principal,
    'accepted' : IDL.Bool,
    'amount' : IDL.Nat,
  });
  const MarketplaceStats = IDL.Record({
    'feesCollected' : IDL.Nat,
    'totalVolume' : IDL.Nat,
    'activeListings' : IDL.Nat,
    'totalCreators' : IDL.Nat,
    'totalNFTs' : IDL.Nat,
    'totalListings' : IDL.Nat,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : Error });
  return IDL.Service({
    'acceptOffer' : IDL.Func([IDL.Nat, IDL.Opt(IDL.Text)], [Result], []),
    'buyNFT' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Text)],
        [Result],
        [],
      ),
    'cancelListing' : IDL.Func([IDL.Nat], [Result], []),
    'cancelOffer' : IDL.Func([IDL.Nat], [Result], []),
    'createAuction' : IDL.Func(
        [IDL.Nat, AuctionType, IDL.Nat, IDL.Nat, IDL.Nat],
        [Result],
        [],
      ),
    'getAuction' : IDL.Func([IDL.Nat], [IDL.Opt(Auction)], ['query']),
    'getCollections' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Opt(NftStandard)],
        [IDL.Vec(CollectionRecord)],
        ['query'],
      ),
    'getCollectionsByCreator' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(CollectionRecord)],
        ['query'],
      ),
    'getDepositAddress' : IDL.Func([IDL.Nat], [Result_2], ['query']),
    'getListing' : IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
    'getListings' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Opt(IDL.Text)],
        [IDL.Vec(Listing)],
        ['query'],
      ),
    'getListingsBySeller' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(Listing)],
        ['query'],
      ),
    'getOffer' : IDL.Func([IDL.Nat], [IDL.Opt(Offer)], ['query']),
    'getOffersByListing' : IDL.Func([IDL.Nat], [IDL.Vec(Offer)], ['query']),
    'getStats' : IDL.Func([], [MarketplaceStats], ['query']),
    'listNFT' : IDL.Func(
        [
          NftStandard,
          IDL.Text,
          IDL.Text,
          IDL.Nat,
          IDL.Text,
          IDL.Nat,
          IDL.Opt(IDL.Int),
        ],
        [Result_1],
        [],
      ),
    'makeOffer' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'placeAuctionBid' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'registerCollection' : IDL.Func(
        [
          NftStandard,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
          IDL.Text,
        ],
        [Result_1],
        [],
      ),
    'setAssetCanister' : IDL.Func([IDL.Text], [Result], []),
    'setBitcoinIndexer' : IDL.Func([IDL.Text], [Result], []),
    'setChainFusion' : IDL.Func([IDL.Text], [Result], []),
    'setCollectionCanister' : IDL.Func([IDL.Text], [Result], []),
    'setCreationToken' : IDL.Func([IDL.Text], [Result], []),
    'setPaused' : IDL.Func([IDL.Bool], [Result], []),
    'setPaymentHub' : IDL.Func([IDL.Text], [Result], []),
    'settleAuction' : IDL.Func([IDL.Nat, IDL.Opt(IDL.Text)], [Result], []),
    'verifyCollection' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
