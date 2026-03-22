/**
 * Canister Creations — Service Layer
 * Connects the frontend to all 7 cc_* canisters on IC mainnet.
 */
import { Actor, HttpAgent } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';
import bear1Img from '../assets/mascots/bear1.jpg';
import bear2Img from '../assets/mascots/bear2.jpg';
import bear3Img from '../assets/mascots/bear3.jpg';
import bull1Img from '../assets/mascots/bull1.jpg';
import bull2Img from '../assets/mascots/bull2.jpg';
import bull3Img from '../assets/mascots/bull3.jpg';

// Maps known mascot filenames → locally-bundled asset URLs (avoids broken external ICP asset URLs)
const MASCOT_IMAGE_MAP = {
  'bear1.jpg': bear1Img, 'bear2.jpg': bear2Img, 'bear3.jpg': bear3Img,
  'bull1.jpg': bull1Img, 'bull2.jpg': bull2Img, 'bull3.jpg': bull3Img,
};
/** Resolve any NFT image URL — maps known mascot filenames to bundled assets so broken
 *  external ICP asset canister URLs don't cause blank images on mobile. */
export const resolveNftImage = (uri) => {
  if (!uri) return uri;
  return MASCOT_IMAGE_MAP[uri.split('/').pop()] ?? uri;
};

// ─── Canister IDs ─────────────────────────────────────────────────────────────
export const IDS = {
  marketplace:   'y5muf-hyaaa-aaaan-q46ra-cai',
  collection:    'ytozn-4iaaa-aaaan-q46qa-cai',
  asset:         '5iuf4-2yaaa-aaaan-q46pa-cai',
  paymentHub:    'yup7z-rqaaa-aaaan-q46qq-cai',
  creationToken: '5bxoa-mqaaa-aaaan-q46oq-cai',
  btcIndexer:    '5pvdi-xaaaa-aaaan-q46pq-cai',
  execNft:       'yilfi-gqaaa-aaaan-q46sq-cai',
  chainFusion:   'ohphf-rqaaa-aaaan-q5avq-cai',
  // DEX + payment ledgers
  zenswap:        'gy7ul-cyaaa-aaaan-qz5sq-cai',
  icpLedger:      'ryjl3-tyaaa-aaaaa-aaaba-cai',
  ckbtcLedger:    'mxzaz-hqaaa-aaaar-qaada-cai',
  ckethLedger:    'ss2fx-dyaaa-aaaar-qacoq-cai',
  ckusdcLedger:   'xevnm-gaaaa-aaaar-qafnq-cai',
  ckusdtLedger:   'cngnf-vqaaa-aaaar-qag4q-cai',
  cksolLedger:    'h4s3z-3yaaa-aaaan-qz5uq-cai',
  ckltcLedger:    '7syia-faaaa-aaaan-qz7oa-cai',
  cklinkLedger:   'g4tto-rqaaa-aaaar-qageq-cai',
  ckwbtcLedger:   'bptq2-faaaa-aaaar-qagxq-cai',
  ckpepeLedger:   'etik7-oiaaa-aaaar-qagia-cai',
  ckshibLedger:   'fxffn-xiaaa-aaaar-qagoa-cai',
  ckdogeLedger:   'efmc5-wyaaa-aaaar-qb3wa-cai',
  ckuniLedger:    'ilzky-ayaaa-aaaar-qahha-cai',
  polyLedger:     'xn3rq-diaaa-aaaao-a4owa-cai',
  wlfiLedger:     'eqvoo-rqaaa-aaaan-q44qq-cai',
  nexusLedger:    'rpask-5qaaa-aaaan-q4h2q-cai',
  nexusdLedger:   'rgdzw-lyaaa-aaaan-q4h3a-cai',
  synapsesLedger: 'rbc7c-gaaaa-aaaan-q4h3q-cai',
  chatLedger:     '2ouva-viaaa-aaaaq-aaamq-cai',
  zenlaunch:      'g76s7-paaaa-aaaan-qz5sa-cai',
};

// ─── Standard metadata ────────────────────────────────────────────────────────
export const STD_LABELS = {
  ICRC7:     'ICRC-7 (ICP)',
  Ordinal:   'Ordinal',
  Rune:      'Rune',
  BRC20:     'BRC-20',
  BRC20V2:   'BRC-2.0',
  Alkane:    'Alkane',
  Atomical:  'Atomical',
  Stamp:     'Stamp',
  SolanaSPL: 'Solana SPL',
  ERC721:    'ERC-721',
  ERC1155:   'ERC-1155',
  Executable:'Executable',
  PolyArt:   'PolyArt',
};

export const CHAIN_GROUPS = {
  bitcoin: ['Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp'],
  multichain: ['SolanaSPL', 'ERC721', 'ERC1155'],
  icp: ['ICRC7', 'Executable', 'PolyArt'],
};

function stdVariant(tag) { return { [tag]: null }; }
function variantKey(v) { return v ? Object.keys(v)[0] : '?'; }

// ─── IDL factories ────────────────────────────────────────────────────────────

const marketplaceIDL = ({ IDL }) => {
  const NftStandard = IDL.Variant({
    ICRC7: IDL.Null, Ordinal: IDL.Null, Rune: IDL.Null,
    BRC20: IDL.Null, BRC20V2: IDL.Null, Alkane: IDL.Null,
    Atomical: IDL.Null, Stamp: IDL.Null, SolanaSPL: IDL.Null,
    ERC721: IDL.Null, ERC1155: IDL.Null, Executable: IDL.Null, PolyArt: IDL.Null,
  });
  const ListingStatus = IDL.Variant({
    Active: IDL.Null, Sold: IDL.Null, Cancelled: IDL.Null, Expired: IDL.Null,
  });
  const AuctionType = IDL.Variant({ English: IDL.Null, Dutch: IDL.Null });
  const Listing = IDL.Record({
    id: IDL.Nat, seller: IDL.Principal, nftStandard: NftStandard,
    collectionId: IDL.Text, tokenId: IDL.Text, price: IDL.Nat,
    currency: IDL.Text, royaltyBps: IDL.Nat, creatorAddr: IDL.Principal,
    status: ListingStatus, listedAt: IDL.Int, expiresAt: IDL.Opt(IDL.Int),
    depositAddress: IDL.Opt(IDL.Text),
  });
  const Auction = IDL.Record({
    listingId: IDL.Nat, auctionType: AuctionType, startPrice: IDL.Nat,
    reservePrice: IDL.Nat, endTime: IDL.Int, highBidder: IDL.Opt(IDL.Principal),
    highBid: IDL.Nat, settled: IDL.Bool,
  });
  const Offer = IDL.Record({
    id: IDL.Nat, listingId: IDL.Nat, buyer: IDL.Principal,
    amount: IDL.Nat, currency: IDL.Text, expiresAt: IDL.Int, accepted: IDL.Bool,
  });
  const MarketplaceStats = IDL.Record({
    totalListings: IDL.Nat, activeListings: IDL.Nat, totalVolume: IDL.Nat,
    totalNFTs: IDL.Nat, totalCreators: IDL.Nat, feesCollected: IDL.Nat,
  });
  const Error = IDL.Variant({
    // Matches cc_marketplace_canister/main.mo Error type exactly
    Unauthorized:                IDL.Null,
    NotFound:                    IDL.Null,
    NotOwner:                    IDL.Null,
    AlreadyListed:               IDL.Null,
    InvalidPrice:                IDL.Null,
    InvalidStandard:             IDL.Null,
    InvalidInput:                IDL.Null,
    OwnershipVerificationFailed: IDL.Null,
    InsufficientFunds:           IDL.Null,
    Expired:                     IDL.Null,
    TransferFailed:              IDL.Text,
    AuctionNotEnded:             IDL.Null,
    AuctionEnded:                IDL.Null,
    BelowReserve:                IDL.Null,
    InvalidCurrency:             IDL.Null,
  });
  const Result    = IDL.Variant({ ok: IDL.Null, err: Error });
  const NatResult = IDL.Variant({ ok: IDL.Nat,  err: Error });
  const CollectionRecord = IDL.Record({
    id:           IDL.Nat,
    standard:     NftStandard,
    name:         IDL.Text,
    symbol:       IDL.Text,
    description:  IDL.Text,
    contractId:   IDL.Text,
    logoUrl:      IDL.Text,
    bannerUrl:    IDL.Text,
    creator:      IDL.Principal,
    registeredAt: IDL.Int,
    verified:     IDL.Bool,
  });
  return IDL.Service({
    listNFT:                IDL.Func([NftStandard, IDL.Text, IDL.Text, IDL.Nat, IDL.Text, IDL.Nat, IDL.Opt(IDL.Int)], [NatResult], []),
    cancelListing:          IDL.Func([IDL.Nat], [Result], []),
    buyNFT:                 IDL.Func([IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Text)], [Result], []),
    makeOffer:              IDL.Func([IDL.Nat, IDL.Nat, IDL.Text, IDL.Nat], [NatResult], []),
    acceptOffer:            IDL.Func([IDL.Nat, IDL.Opt(IDL.Text)], [Result], []),
    placeAuctionBid:        IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    settleAuction:          IDL.Func([IDL.Nat, IDL.Opt(IDL.Text)], [Result], []),
    createAuction:          IDL.Func([IDL.Nat, AuctionType, IDL.Nat, IDL.Nat, IDL.Nat], [Result], []),
    getListings:            IDL.Func([IDL.Nat, IDL.Nat, IDL.Opt(IDL.Text)], [IDL.Vec(Listing)], ['query']),
    getListing:             IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
    getListingsBySeller:    IDL.Func([IDL.Principal], [IDL.Vec(Listing)], ['query']),
    getAuction:             IDL.Func([IDL.Nat], [IDL.Opt(Auction)], ['query']),
    getOffer:               IDL.Func([IDL.Nat], [IDL.Opt(Offer)], ['query']),
    getOffersByListing:     IDL.Func([IDL.Nat], [IDL.Vec(Offer)], ['query']),
    cancelOffer:            IDL.Func([IDL.Nat], [Result], []),
    getStats:               IDL.Func([], [MarketplaceStats], ['query']),
    getDepositAddress:      IDL.Func([IDL.Nat], [IDL.Variant({ ok: IDL.Text, err: Error })], ['query']),
    registerCollection:     IDL.Func([NftStandard, IDL.Text, IDL.Text, IDL.Text, IDL.Text, IDL.Text, IDL.Text], [NatResult], []),
    getCollections:         IDL.Func([IDL.Nat, IDL.Nat, IDL.Opt(NftStandard)], [IDL.Vec(CollectionRecord)], ['query']),
    getCollectionsByCreator:IDL.Func([IDL.Principal], [IDL.Vec(CollectionRecord)], ['query']),
    verifyCollection:       IDL.Func([IDL.Nat], [Result], []),
  });
};

const collectionIDL = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const MetadataValue = IDL.Variant({ Text: IDL.Text, Nat: IDL.Nat, Int: IDL.Int, Blob: IDL.Vec(IDL.Nat8) });
  const NFTMetadata = IDL.Record({
    name: IDL.Text, description: IDL.Text, image: IDL.Text,
    attributes: IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue)),
    dynamicUrl: IDL.Opt(IDL.Text),
  });
  const MintArg = IDL.Record({
    to: Account, token_id: IDL.Opt(IDL.Nat),
    metadata: NFTMetadata, memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const MintResult = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
  const ApproveArg = IDL.Record({
    spender:         Account,
    token_id:        IDL.Nat,
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    expires_at:      IDL.Opt(IDL.Nat64),
    memo:            IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const ApproveError = IDL.Variant({
    GenericError: IDL.Record({ message: IDL.Text, error_code: IDL.Nat }),
    Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
    NonExistingTokenId: IDL.Null,
    Unauthorized: IDL.Null,
    TooOld: IDL.Null,
    CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
  });
  const ApproveResult = IDL.Opt(IDL.Variant({ Ok: IDL.Nat, Err: ApproveError }));
  const TransferArg = IDL.Record({
    from:            IDL.Opt(Account),
    to:              Account,
    token_id:        IDL.Nat,
    memo:            IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const TransferError = IDL.Variant({
    GenericError:    IDL.Record({ message: IDL.Text, error_code: IDL.Nat }),
    Duplicate:       IDL.Record({ duplicate_of: IDL.Nat }),
    NonExistingTokenId: IDL.Null,
    Unauthorized:    IDL.Null,
    CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
    TooOld:          IDL.Null,
  });
  const TransferResult = IDL.Opt(IDL.Variant({ Ok: IDL.Nat, Err: TransferError }));
  return IDL.Service({
    icrc7_name:              IDL.Func([], [IDL.Text], ['query']),
    icrc7_symbol:            IDL.Func([], [IDL.Text], ['query']),
    icrc7_total_supply:      IDL.Func([], [IDL.Nat], ['query']),
    icrc7_owner_of:          IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(Account))], ['query']),
    icrc7_tokens_of:         IDL.Func([Account, IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)], [IDL.Vec(IDL.Nat)], ['query']),
    icrc7_token_metadata:    IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))))], ['query']),
    icrc7_collection_metadata: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))], ['query']),
    icrc7_transfer:          IDL.Func([IDL.Vec(TransferArg)], [IDL.Vec(TransferResult)], []),
    icrc37_approve_tokens:   IDL.Func([IDL.Vec(ApproveArg)], [IDL.Vec(ApproveResult)], []),
    icrc37_is_approved:      IDL.Func([IDL.Vec(IDL.Record({ spender: Account, token_id: IDL.Nat, from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) }))], [IDL.Vec(IDL.Opt(IDL.Bool))], ['query']),
    mint:                    IDL.Func([MintArg], [MintResult], []),
    adminMint:               IDL.Func([MintArg, IDL.Nat], [MintResult], []),
    batchMint:               IDL.Func([IDL.Vec(MintArg)], [IDL.Variant({ ok: IDL.Vec(IDL.Nat), err: IDL.Text })], []),
    getMintFee:              IDL.Func([IDL.Nat], [IDL.Nat], ['query']),
    getConfig:               IDL.Func([], [IDL.Record({
      name:        IDL.Text,
      symbol:      IDL.Text,
      description: IDL.Text,
      logo:        IDL.Text,
      royaltyBps:  IDL.Nat,
      mintPrice:   IDL.Nat,
      maxSupply:   IDL.Opt(IDL.Nat),
      transferable: IDL.Bool,
    })], ['query']),
  });
};

const assetCanisterIDL = ({ IDL }) => {
  return IDL.Service({
    initUpload:     IDL.Func([IDL.Text, IDL.Text, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Nat8)], [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
    uploadChunk:    IDL.Func([IDL.Text, IDL.Nat, IDL.Vec(IDL.Nat8)], [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
    finalizeUpload: IDL.Func([IDL.Text], [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
    getAssetMetadata: IDL.Func([IDL.Text], [IDL.Opt(IDL.Record({ contentType: IDL.Text, totalBytes: IDL.Nat, sha256: IDL.Vec(IDL.Nat8) }))], ['query']),
  });
};

const creationTokenIDL = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const TransferArg = IDL.Record({
    to: Account, amount: IDL.Nat,
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    fee: IDL.Opt(IDL.Nat),
    created_at_time: IDL.Opt(IDL.Nat64),
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const ApproveArg = IDL.Record({
    spender: Account, amount: IDL.Nat,
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    fee: IDL.Opt(IDL.Nat),
    created_at_time: IDL.Opt(IDL.Nat64),
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    expires_at: IDL.Opt(IDL.Nat64),
    expected_allowance: IDL.Opt(IDL.Nat),
  });
  const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: IDL.Text });
  const ApproveResult  = IDL.Variant({ Ok: IDL.Nat, Err: IDL.Text });
  return IDL.Service({
    icrc1_name:         IDL.Func([], [IDL.Text],  ['query']),
    icrc1_symbol:       IDL.Func([], [IDL.Text],  ['query']),
    icrc1_decimals:     IDL.Func([], [IDL.Nat8],  ['query']),
    icrc1_total_supply: IDL.Func([], [IDL.Nat],   ['query']),
    icrc1_balance_of:   IDL.Func([Account], [IDL.Nat], ['query']),
    icrc1_transfer:     IDL.Func([TransferArg], [TransferResult], []),
    icrc2_approve:      IDL.Func([ApproveArg], [ApproveResult], []),
    lockedBalanceOf:    IDL.Func([Account], [IDL.Nat], ['query']),
  });
};

// ─── Generic ICRC-1/2 ledger IDL (ICP NNS, ckBTC, ckETH, ckUSDC, CREATION) ─────
const icrc2IDL = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const ApproveArg = IDL.Record({
    spender: Account, amount: IDL.Nat,
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)), fee: IDL.Opt(IDL.Nat),
    created_at_time: IDL.Opt(IDL.Nat64), from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    expires_at: IDL.Opt(IDL.Nat64), expected_allowance: IDL.Opt(IDL.Nat),
  });
  const TransferArg = IDL.Record({
    to: Account, amount: IDL.Nat,
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)), fee: IDL.Opt(IDL.Nat),
    created_at_time: IDL.Opt(IDL.Nat64), from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const ApproveResult  = IDL.Variant({ Ok: IDL.Nat, Err: IDL.Text });
  const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: IDL.Text });
  return IDL.Service({
    icrc1_balance_of: IDL.Func([Account], [IDL.Nat], ['query']),
    icrc1_fee:        IDL.Func([], [IDL.Nat], ['query']),
    icrc2_approve:    IDL.Func([ApproveArg], [ApproveResult], []),
    icrc1_transfer:   IDL.Func([TransferArg], [TransferResult], []),
  });
};

// ─── Chain Fusion IDL (ETH + SOL bridge) ─────────────────────────────────────
const chainFusionIDL = ({ IDL }) => {
  const FusionError = IDL.Variant({
    Unauthorized:  IDL.Null,
    InvalidInput:  IDL.Text,
    RpcError:      IDL.Text,
    CryptoError:   IDL.Text,
    InternalError: IDL.Text,
  });
  const BoolResult = IDL.Variant({ Ok: IDL.Bool, Err: FusionError });
  const TextResult = IDL.Variant({ Ok: IDL.Text, Err: FusionError });
  const Erc721Token = IDL.Record({
    token_id:  IDL.Text,
    token_uri: IDL.Text,
    contract:  IDL.Text,
  });
  const Erc721TokensResult = IDL.Variant({ Ok: IDL.Vec(Erc721Token), Err: FusionError });
  const TokenMeta = IDL.Record({
    name:     IDL.Text,
    symbol:   IDL.Text,
    decimals: IDL.Nat8,
    logo_url: IDL.Opt(IDL.Text),
  });
  const TokenMetaResult = IDL.Variant({ Ok: TokenMeta, Err: FusionError });
  const InscribeResult = IDL.Record({
    inscription_id: IDL.Text,
    commit_txid:    IDL.Text,
    reveal_txid:    IDL.Text,
  });
  const InscribeResultVariant = IDL.Variant({ Ok: InscribeResult, Err: FusionError });
  const NullResult = IDL.Variant({ Ok: IDL.Null, Err: FusionError });
  const InscriptionRecord = IDL.Record({
    id:           IDL.Nat64,
    funding_addr: IDL.Text,
    amount_sats:  IDL.Nat64,
    content_type: IDL.Text,
    content_b64:  IDL.Text,
    label:        IDL.Text,
    status:       IDL.Text,
    sweep_txid:   IDL.Text,
    reveal_txid:  IDL.Text,
    created_at:   IDL.Nat64,
    updated_at:   IDL.Nat64,
  });
  const InscriptionRecordsResult = IDL.Variant({ Ok: IDL.Vec(InscriptionRecord), Err: FusionError });
  return IDL.Service({
    get_platform_fee: IDL.Func([], [IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64], ['query']),
    set_platform_fee: IDL.Func([IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Nat64], [NullResult], []),
    set_treasury:     IDL.Func([IDL.Text], [NullResult], []),
    get_eth_address:          IDL.Func([], [TextResult], []),
    get_sol_address:          IDL.Func([], [TextResult], []),
    get_eth_deposit_address:  IDL.Func([IDL.Nat64], [TextResult], []),
    get_sol_deposit_address:  IDL.Func([IDL.Nat64], [TextResult], []),
    verify_erc721_owner:      IDL.Func([IDL.Text, IDL.Text, IDL.Text], [BoolResult], []),
    verify_erc721_deposited:  IDL.Func([IDL.Nat64, IDL.Text, IDL.Text], [BoolResult], []),
    verify_erc1155_balance:   IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Nat64], [BoolResult], []),
    verify_sol_nft_owner:     IDL.Func([IDL.Text, IDL.Text], [BoolResult], []),
    verify_sol_nft_deposited: IDL.Func([IDL.Nat64, IDL.Text], [BoolResult], []),
    get_user_eth_address:     IDL.Func([IDL.Text], [TextResult], []),
    get_user_sol_address:     IDL.Func([IDL.Text], [TextResult], []),
    get_user_btc_address:     IDL.Func([IDL.Text], [TextResult], []),
    send_eth_native:          IDL.Func([IDL.Text, IDL.Text, IDL.Nat64], [TextResult], []),
    send_sol_native:          IDL.Func([IDL.Text, IDL.Nat64],           [TextResult], []),
    get_user_erc721_tokens:   IDL.Func([IDL.Text], [Erc721TokensResult], []),
    get_user_ordinals:        IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Record({ tokens: IDL.Vec(IDL.Record({ inscription_id: IDL.Text, number: IDL.Nat64, content_type: IDL.Text, content_url: IDL.Text })), address: IDL.Text }), Err: FusionError })], []),
    transfer_ordinal_for_seller: IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Text], [TextResult], []),
    claim_btc_utxos:             IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    get_seller_btc_address:      IDL.Func([], [TextResult], []),
    claim_seller_btc:            IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    get_seller_eth_address:      IDL.Func([], [TextResult], []),
    claim_seller_eth_nft:        IDL.Func([IDL.Text, IDL.Text, IDL.Text], [TextResult], []),
    get_seller_sol_address:      IDL.Func([], [TextResult], []),
    claim_seller_sol_nft:        IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    fund_inscription_address:    IDL.Func([IDL.Text, IDL.Nat64, IDL.Text, IDL.Text, IDL.Text], [TextResult], []),
    get_my_inscriptions:         IDL.Func([], [InscriptionRecordsResult], ['query']),
    cancel_inscription:          IDL.Func([IDL.Text], [NullResult], []),
    transfer_token_utxos_for_seller: IDL.Func([IDL.Text, IDL.Text, IDL.Text], [TextResult], []),
    // Inscription Engine
    get_inscription_address:    IDL.Func([IDL.Text, IDL.Vec(IDL.Nat8)], [TextResult], []),
    get_etch_rune_address:      IDL.Func([IDL.Text, IDL.Text, IDL.Nat8, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Text, IDL.Vec(IDL.Nat8)], [TextResult], []),
    get_deploy_brc20_address:   IDL.Func([IDL.Text, IDL.Nat64, IDL.Nat64], [TextResult], []),
    get_mint_brc20_address:     IDL.Func([IDL.Text, IDL.Nat64], [TextResult], []),
    get_transfer_brc20_address: IDL.Func([IDL.Text, IDL.Nat64], [TextResult], []),
    estimate_inscription_cost:  IDL.Func([IDL.Nat64, IDL.Nat64, IDL.Nat64], [IDL.Nat64], ['query']),
    register_inscription_intent: IDL.Func([IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64, IDL.Nat64, IDL.Text], [TextResult], []),
    inscribe_ordinal:           IDL.Func([IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    sweep_inscription_address:  IDL.Func([IDL.Text, IDL.Vec(IDL.Nat8), IDL.Nat64],            [InscribeResultVariant], []),
    retry_inscription:          IDL.Func([IDL.Text, IDL.Nat64],                                  [InscribeResultVariant], []),
    admin_force_reveal:         IDL.Func([IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    deploy_brc20:               IDL.Func([IDL.Text, IDL.Nat64, IDL.Nat64, IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    mint_brc20:                 IDL.Func([IDL.Text, IDL.Nat64, IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    transfer_brc20_inscribe:    IDL.Func([IDL.Text, IDL.Nat64, IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    etch_rune:                  IDL.Func([IDL.Text, IDL.Text, IDL.Nat8, IDL.Nat64, IDL.Nat64, IDL.Nat64, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    get_mint_rune_address:      IDL.Func([IDL.Nat64, IDL.Nat32], [TextResult], []),
    mint_rune:                  IDL.Func([IDL.Nat64, IDL.Nat32, IDL.Text, IDL.Nat64], [TextResult], []),
    deploy_alkane:              IDL.Func([IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    execute_alkane:             IDL.Func([IDL.Text, IDL.Text, IDL.Vec(IDL.Nat8), IDL.Text, IDL.Nat64], [InscribeResultVariant], []),
    deploy_erc721_collection: IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    admin_set_erc721_collection: IDL.Func([IDL.Text], [TextResult], []),
    mint_erc721:              IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    mint_erc721_for_user:     IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    transfer_erc721_for_seller: IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Text], [TextResult], []),
    mint_sol_nft:             IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    get_erc721_collection:    IDL.Func([], [IDL.Text], ['query']),
    // ERC-20 Fair Launch graduation
    deploy_erc20:             IDL.Func([IDL.Text, IDL.Text, IDL.Nat8, IDL.Nat, IDL.Text], [TextResult], []),
    mint_erc20:               IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [TextResult], []),
    // Token metadata fetchers
    get_erc20_metadata: IDL.Func([IDL.Text], [TokenMetaResult], []),
    get_spl_metadata:   IDL.Func([IDL.Text], [TokenMetaResult], []),
    get_rune_metadata:  IDL.Func([IDL.Text], [TokenMetaResult], []),
    // Custom token registry
    add_custom_token:    IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Text, IDL.Nat8, IDL.Text], [NullResult], []),
    get_custom_tokens:   IDL.Func([], [IDL.Variant({ Ok: IDL.Vec(IDL.Record({ chain: IDL.Text, token_id: IDL.Text, name: IDL.Text, symbol: IDL.Text, decimals: IDL.Nat8, logo_url: IDL.Text })), Err: FusionError })], ['query']),
    remove_custom_token: IDL.Func([IDL.Text, IDL.Text], [NullResult], []),
    // ERC-20 token send
    send_erc20: IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Nat64], [TextResult], []),
    // SPL token send
    send_spl_token: IDL.Func([IDL.Text, IDL.Text, IDL.Nat64], [TextResult], []),
    // Rune transfer
    transfer_rune: IDL.Func([IDL.Text, IDL.Nat, IDL.Text, IDL.Nat64], [TextResult], []),
    // Ordinal transfer from user wallet
    transfer_ordinal_wallet: IDL.Func([IDL.Text, IDL.Text, IDL.Nat64], [TextResult], []),
    // DEX execution via chain fusion (used by Zenswap for cross-chain swaps)
    execute_evm_contract_call: IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Nat64, IDL.Nat64], [TextResult], []),
    execute_jupiter_swap:      IDL.Func([IDL.Text], [TextResult], []),
  });
};

const btcIndexerIDL = ({ IDL }) => {
  const IndexError = IDL.Variant({
    Unauthorized:    IDL.Null,
    TokenNotFound:   IDL.Null,
    OwnerMismatch:   IDL.Null,
    BitcoinRpcError: IDL.Text,
    ParseError:      IDL.Text,
    RateLimited:     IDL.Null,
    InternalError:   IDL.Text,
  });
  const RuneTokenBalance = IDL.Record({
    rune_id:  IDL.Text,
    name:     IDL.Text,
    symbol:   IDL.Text,
    balance:  IDL.Nat,
    decimals: IDL.Nat8,
  });
  const Brc20UserToken = IDL.Record({
    ticker:    IDL.Text,
    available: IDL.Nat,
    overall:   IDL.Nat,
  });
  const AlkaneBalance = IDL.Record({
    alkane_id: IDL.Text,
    name:      IDL.Text,
    symbol:    IDL.Text,
    balance:   IDL.Nat,
    decimals:  IDL.Nat8,
  });
  const AtomicalToken = IDL.Record({
    atomical_id: IDL.Text,
    atom_type:   IDL.Text,
    realm:       IDL.Opt(IDL.Text),
    container:   IDL.Opt(IDL.Text),
    ticker:      IDL.Opt(IDL.Text),
    mint_height: IDL.Nat32,
    img_url:     IDL.Opt(IDL.Text),
  });
  const StampToken = IDL.Record({
    stamp_id:     IDL.Text,
    cpid:         IDL.Text,
    content_type: IDL.Text,
    img_url:      IDL.Opt(IDL.Text),
    supply:       IDL.Nat64,
  });
  const BoolResult = IDL.Variant({ Ok: IDL.Bool, Err: IndexError });
  return IDL.Service({
    get_user_runes:         IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Vec(RuneTokenBalance), Err: IndexError })], []),
    get_user_brc20:         IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Vec(Brc20UserToken),   Err: IndexError })], []),
    get_user_alkanes:       IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Vec(AlkaneBalance),    Err: IndexError })], []),
    get_user_atomicals:     IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Vec(AtomicalToken),    Err: IndexError })], []),
    get_user_stamps:        IDL.Func([IDL.Text], [IDL.Variant({ Ok: IDL.Vec(StampToken),       Err: IndexError })], []),
    // Ownership verification — update calls (triggers HTTP outcall to Hiro / Ord indexer)
    verify_rune_ownership:  IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [BoolResult], []),
    verify_brc20_ownership: IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [BoolResult], []),
  });
};

const zenswapIDL = ({ IDL }) => {
  const SwapQuote = IDL.Record({
    dex: IDL.Text, priceImpact: IDL.Float64,
    estimatedGas: IDL.Nat, amountOut: IDL.Nat, route: IDL.Vec(IDL.Text),
  });
  const SwapResult = IDL.Record({
    fee: IDL.Nat, txId: IDL.Nat, amountIn: IDL.Nat,
    amountOut: IDL.Nat, route: IDL.Vec(IDL.Text),
  });
  const BestQuoteResult = IDL.Variant({
    ok: IDL.Record({ bestQuote: SwapQuote, savingsPercent: IDL.Float64, allQuotes: IDL.Vec(SwapQuote) }),
    err: IDL.Text,
  });
  const SwapResultVariant = IDL.Variant({ ok: SwapResult, err: IDL.Text });
  const NatResult         = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
  const TextResult        = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
  return IDL.Service({
    getBestQuoteFromAllDEXs:  IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [BestQuoteResult], []),
    executeSwap:              IDL.Func([IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Principal)], [SwapResultVariant], []),
    executeSwapKongFast:      IDL.Func([IDL.Nat, IDL.Text, IDL.Text], [SwapResultVariant], []),
    executeMultiHopSwap:      IDL.Func([IDL.Nat, IDL.Vec(IDL.Text), IDL.Opt(IDL.Principal)], [SwapResultVariant], []),
    computeOptimalHops:       IDL.Func([IDL.Text, IDL.Text], [IDL.Vec(IDL.Text)], ['query']),
    initiateSpLSwap:          IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Nat], [TextResult], []),
    completeSpLSwap:          IDL.Func([IDL.Text, IDL.Text], [SwapResultVariant], []),
    initiateErc20Swap:        IDL.Func([IDL.Text, IDL.Text, IDL.Text, IDL.Nat], [TextResult], []),
    completeErc20Swap:        IDL.Func([IDL.Text, IDL.Text], [SwapResultVariant], []),
    executeBitcoinSwap:       IDL.Func([IDL.Nat, IDL.Text, IDL.Text], [SwapResultVariant], []),
    addSupportedToken:        IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
    setOneinchApiKey:         IDL.Func([IDL.Text], [TextResult], []),
    getSwapEstimate:          IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [NatResult], ['query']),
  });
};

const zenlaunchIDL = ({ IDL }) => {
  const FairLaunchTokenType = IDL.Variant({
    ICRC:        IDL.Null,
    BitcoinRune: IDL.Null,
    BRC20:       IDL.Null,
    Alkane:      IDL.Null,
    SolanaSPL:   IDL.Null,
    ERC20:       IDL.Null,
  });
  const FairLaunchPayCurrency = IDL.Variant({
    ICP:   IDL.Null,
    ckBTC: IDL.Null,
    ckETH: IDL.Null,
    ckSOL: IDL.Null,
  });
  const FairLaunchParams = IDL.Record({
    name:             IDL.Text,
    symbol:           IDL.Text,
    description:      IDL.Text,
    imageUrl:         IDL.Text,
    totalSupply:      IDL.Nat,
    targetAmountE8s:  IDL.Nat,
    basePriceE8s:     IDL.Nat,
    tokenType:        FairLaunchTokenType,
    payCurrency:      FairLaunchPayCurrency,
    tokenDecimals:    IDL.Nat8,
    btcDivisibility:  IDL.Opt(IDL.Nat),
    solMintAuthority: IDL.Opt(IDL.Text),
    premineAddress:   IDL.Opt(IDL.Text),
  });
  const FairLaunchPool = IDL.Record({
    id:               IDL.Nat,
    creator:          IDL.Principal,
    name:             IDL.Text,
    symbol:           IDL.Text,
    description:      IDL.Text,
    imageUrl:         IDL.Text,
    totalSupply:      IDL.Nat,
    targetAmountE8s:  IDL.Nat,
    raisedAmountE8s:  IDL.Nat,
    tokensSold:       IDL.Nat,
    basePriceE8s:     IDL.Nat,
    isActive:         IDL.Bool,
    isGraduated:      IDL.Bool,
    createdAt:        IDL.Int,
    tokenType:        IDL.Opt(FairLaunchTokenType),
    payCurrency:      IDL.Opt(FairLaunchPayCurrency),
    tokenDecimals:    IDL.Opt(IDL.Nat8),
    btcDivisibility:  IDL.Opt(IDL.Nat),
    solMintAuthority: IDL.Opt(IDL.Text),
    premineAddress:   IDL.Opt(IDL.Text),
    graduatedInfo:    IDL.Opt(IDL.Text),
  });
  const NatResult  = IDL.Variant({ ok: IDL.Nat,  err: IDL.Text });
  const TextResult = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
  const BuyerPosition = IDL.Record({ tokensHeld: IDL.Nat, totalCostE8s: IDL.Nat });
  return IDL.Service({
    createFairLaunch:       IDL.Func([FairLaunchParams], [NatResult],  []),
    buyFairLaunch:          IDL.Func([IDL.Nat, IDL.Nat], [NatResult],  []),
    sellFairLaunch:         IDL.Func([IDL.Nat, IDL.Nat], [NatResult],  []),
    graduateFairLaunch:     IDL.Func([IDL.Nat], [TextResult], []),
    getFairLaunchPools:     IDL.Func([], [IDL.Vec(FairLaunchPool)], ['query']),
    getFairLaunchPool:      IDL.Func([IDL.Nat], [IDL.Opt(FairLaunchPool)], ['query']),
    getBuyerPosition:       IDL.Func([IDL.Nat], [IDL.Opt(BuyerPosition)], ['query']),
    getBuyerPositionFor:    IDL.Func([IDL.Nat, IDL.Principal], [IDL.Opt(BuyerPosition)], ['query']),
  });
};

// ─── Chunk size for asset upload (1.9 MB to stay well under 2 MB limit) ──────
const CHUNK_SIZE = 1_990_000;

// ─── Service class ────────────────────────────────────────────────────────────

class CCService {
  constructor() {
    this._agent     = null;
    this._plugAgent = null;
    this._identity  = null;
    this.marketplace   = null;
    this.collection    = null;
    this.assetActor    = null;
    this.creationToken = null;
    this.chainFusion   = null;
    this.zenswap       = null;
    this.btcIndexer    = null;
    this.zenlaunch     = null;
    this._ledgerActors = {};
    this._ready = false;
  }

  /** Call after wallet connects to re-init actors with authenticated identity (II/Plug via identity) */
  setIdentity(identity) {
    this._identity  = identity;
    this._plugAgent = null;   // clear Plug agent when II reconnects
    this._ready     = false;
    this._ledgerActors = {};
  }

  /** Call after Plug connects — Plug supplies a pre-built authenticated HttpAgent directly */
  setAgent(agent) {
    this._agent = agent;
    this._plugAgent = agent;  // keep reference so _ensureReady doesn't overwrite it
    this._identity = null;
    this._ready = false;
    this._ledgerActors = {};
  }

  async _ensureReady() {
    if (this._ready) return;
    const isLocal = window.location.hostname === 'localhost';
    // If Plug already set an authenticated agent, use it — don't overwrite it
    if (!this._plugAgent) {
      this._agent = new HttpAgent({
        host: isLocal ? 'http://localhost:4943' : 'https://icp-api.io',
        verifyQuerySignatures: false,
        ...(this._identity ? { identity: this._identity } : {}),
      });
      if (isLocal) await this._agent.fetchRootKey();
    }

    const mk = (idl, id) => Actor.createActor(idl, { agent: this._agent, canisterId: id });
    this.marketplace   = mk(marketplaceIDL,   IDS.marketplace);
    this.collection    = mk(collectionIDL,    IDS.collection);
    this.assetActor    = mk(assetCanisterIDL, IDS.asset);
    this.creationToken = mk(creationTokenIDL, IDS.creationToken);
    this.zenswap       = mk(zenswapIDL,       IDS.zenswap);
    // Chain fusion only created when the canister ID is set
    this.chainFusion   = IDS.chainFusion ? mk(chainFusionIDL, IDS.chainFusion) : null;
    this.btcIndexer    = IDS.btcIndexer  ? mk(btcIndexerIDL,  IDS.btcIndexer)  : null;
    this.zenlaunch     = mk(zenlaunchIDL, IDS.zenlaunch);
    this._ledgerActors = {}; // cleared so they rebuild with new agent
    this._ready = true;
  }

  // ── Ledger helpers ────────────────────────────────────────────────────────

  _getLedgerId(currency) {
    const map = {
      // ICP native
      'ICP':         IDS.icpLedger,
      // Chain-Key tokens
      'ckBTC':       IDS.ckbtcLedger,
      'ckETH':       IDS.ckethLedger,
      'ckUSDC':      IDS.ckusdcLedger,
      'ckUSDT':      IDS.ckusdtLedger,
      'ckSOL':       IDS.cksolLedger,
      'ckLTC':       IDS.ckltcLedger,
      'ckLINK':      IDS.cklinkLedger,
      'ckWBTC':      IDS.ckwbtcLedger,
      'ckPEPE':      IDS.ckpepeLedger,
      'ckSHIB':      IDS.ckshibLedger,
      'ckDOGE':      IDS.ckdogeLedger,
      'ckUNI':       IDS.ckuniLedger,
      // Polyglot ecosystem
      'POLY':        IDS.polyLedger,
      'CREATION':    IDS.creationToken,
      'WLFI':        IDS.wlfiLedger,
      'NEXUS':       IDS.nexusLedger,
      'NexusAI':     IDS.nexusLedger,
      'NEXUSD':      IDS.nexusdLedger,
      'NexusStable': IDS.nexusdLedger,
      'SYNAPSES':    IDS.synapsesLedger,
      'CHAT':        IDS.chatLedger,
      // SNS / DAO tokens
      'CHAT':   '2ouva-viaaa-aaaaq-aaamq-cai',
      'OGY':    'lkwrt-vyaaa-aaaaq-aadhq-cai',
      'BOOM':   'vtrom-gqaaa-aaaaq-aabia-cai',
      'GOLDAO': 'tyyy3-4aaaa-aaaaq-aab7a-cai',
      'NTN':    'f54if-eqaaa-aaaaq-aacea-cai',
      'WTN':    'jcmow-hyaaa-aaaaq-aadlq-cai',
      'ICS':    'ca6gz-lqaaa-aaaaq-aacwa-cai',
      'KONG':   'o7oak-iyaaa-aaaaq-aadzq-cai',
      'SNEED':  'hvgxa-wqaaa-aaaaq-aacia-cai',
      'PANDA':  'druyg-tyaaa-aaaaq-aactq-cai',
      'DKP':    'zfcdd-tqaaa-aaaaq-aaaga-cai',
      'DCD':    'xsi2v-cyaaa-aaaaq-aabfq-cai',
      'ICL':    'hhaaz-2aaaa-aaaaq-aacla-cai',
      'ELNA':   'gemj7-oyaaa-aaaaq-aacnq-cai',
      'NFIDW':  'mih44-vaaaa-aaaaq-aaekq-cai',
      'WELL':   'o4zzi-qaaaa-aaaaq-aaeeq-cai',
      'TACO':   'kknbx-zyaaa-aaaaq-aae4a-cai',
      'KINIC':  '73mez-iiaaa-aaaaq-aaasq-cai',
    };
    return map[currency] ?? null;
  }

  async _getLedger(currency) {
    await this._ensureReady();
    const id = this._getLedgerId(currency);
    if (!id) throw new Error(`Unknown currency: ${currency}`);
    // Always create a fresh actor using the current agent — never cache.
    // Caching binds the actor to whatever agent existed at first-call time,
    // which may be anonymous if called before setIdentity completes.
    return Actor.createActor(icrc2IDL, { agent: this._agent, canisterId: id });
  }

  async getTokenBalance(currency, ownerPrincipal) {
    const ledger  = await this._getLedger(currency);
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    return Number(await ledger.icrc1_balance_of(account));
  }

  async getTokenFee(currency) {
    const ledger = await this._getLedger(currency);
    return Number(await ledger.icrc1_fee());
  }

  /** Generic ICRC-2 approve — spender gets allowance of amount + fee buffer */
  async approveSpend(currency, spenderPrincipal, amountE8s) {
    const ledger = await this._getLedger(currency);
    let fee = 0;
    try { fee = Number(await ledger.icrc1_fee()); } catch (_) {}
    return ledger.icrc2_approve({
      spender: { owner: Principal.fromText(spenderPrincipal), subaccount: [] },
      amount: BigInt(amountE8s) + BigInt(fee),
      memo: [], fee: [], created_at_time: [], from_subaccount: [],
      expires_at: [], expected_allowance: [],
    });
  }

  /** Approve marketplace to spend listing.price then call buyNFT */
  async approveAndBuy(listing, buyerEthAddr = '', buyerBtcAddr = '', feePriority = null) {
    await this._ensureReady();
    const approveRes = await this.approveSpend(listing.currency, IDS.marketplace, listing.price);
    if ('Err' in approveRes) throw new Error('Token approval failed: ' + JSON.stringify(approveRes.Err));
    return this.marketplace.buyNFT(BigInt(listing.id), buyerEthAddr, buyerBtcAddr, feePriority ? [feePriority] : []);
  }

  /** Sweep all BTC UTXOs from caller's ICP-derived address to a recipient BTC address */
  async claimBtcUtxos(recipientBtcAddr, feePriority = 'standard') {
    await this._ensureReady();
    const cf = Actor.createActor(chainFusionIDL, { agent: this._agent, canisterId: IDS.chainFusion });
    return cf.claim_btc_utxos(recipientBtcAddr, feePriority);
  }

  /** Send exact BTC amount from caller's wallet to any address (P2WPKH or P2TR). Skips token/inscription UTXOs. */
  async fundInscriptionAddress(toAddress, amountSats, feePriority = 'standard', contentType = '', label = '') {
    await this._ensureReady();
    const cf = Actor.createActor(chainFusionIDL, { agent: this._agent, canisterId: IDS.chainFusion });
    return cf.fund_inscription_address(toAddress, BigInt(amountSats), feePriority, contentType, label);
  }

  /** Fetch caller's inscription records from stable storage. */
  async getMyInscriptions() {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    return this.chainFusion.get_my_inscriptions();
  }

  /** Cancel a waiting inscription record by its funding address. */
  async cancelInscription(fundingAddr) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    return this.chainFusion.cancel_inscription(fundingAddr);
  }

  /**
   * Register an inscription intent — stores content + reveal params on-chain so the canister's
   * 15-min timer can auto-reveal even if the user closes the browser.
   * @param {string}     contentType  e.g. 'text/plain;charset=utf-8'
   * @param {Uint8Array} content      Raw inscription bytes
   * @param {string}     destBtcAddr  Destination BTC address for the inscribed sat
   * @param {number}     feeRate      sat/vByte
   * @param {number}     amountSats   Expected funding amount in sats
   * @param {string}     label        Human-readable label for My Inscriptions
   * @returns {Promise<string>}       P2TR funding address to send BTC to
   */
  async registerInscriptionIntent(contentType, content, destBtcAddr, feeRate, amountSats, label) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.register_inscription_intent(
      contentType,
      Array.from(content),
      destBtcAddr,
      BigInt(feeRate),
      BigInt(amountSats),
      label,
    );
    if ('Err' in res) throw new Error(JSON.stringify(res.Err));
    return res.Ok;
  }

  /**
   * Retry a stuck inscription using stored content bytes — no re-upload needed.
   * The canister looks up the record by funding address, decodes stored content_b64,
   * and re-executes the reveal TX via HTTPS broadcast.
   * @param {string} fundingAddr  The P2TR funding address of the stuck inscription
   * @param {number} feeRate      sat/vByte; 0 = auto-detect
   */
  async retryInscription(fundingAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    return this.chainFusion.retry_inscription(fundingAddr, BigInt(feeRate));
  }

  /**
   * Re-inscribe from a funded inscription address back to the caller's own ICP-derived BTC wallet.
   * Provide the SAME content_type + content originally used — the canister re-derives the same
   * P2TR address, finds UTXOs there, and completes the inscription.
   * @param {string}     contentType  e.g. 'text/plain;charset=utf-8'
   * @param {Uint8Array} content      Raw inscription bytes (must match the originally-funded address)
   * @param {number}     feeRate      sat/vByte; 0 = auto-detect
   */
  async sweepInscriptionAddress(contentType, content, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    return this.chainFusion.sweep_inscription_address(contentType, Array.from(content), BigInt(feeRate));
  }

  /** Approve marketplace to spend amountE8s then place auction bid */
  async approveAndBid(listingId, amountE8s, currency) {
    await this._ensureReady();
    const approveRes = await this.approveSpend(currency, IDS.marketplace, amountE8s);
    if ('Err' in approveRes) throw new Error('Token approval failed: ' + JSON.stringify(approveRes.Err));
    return this.marketplace.placeAuctionBid(BigInt(listingId), BigInt(amountE8s));
  }

  /** Fetch mint price → approve cc_collection_canister → mint */
  async approveAndMint(toPrincipal, metadata) {
    await this._ensureReady();
    const mintPrice = await this.getMintPrice();
    if (mintPrice > 0) {
      const approveRes = await this.approveSpend('CREATION', IDS.collection, mintPrice);
      if ('Err' in approveRes) throw new Error('CREATION token approval failed: ' + JSON.stringify(approveRes.Err));
    }
    return this.mintNFT(toPrincipal, metadata);
  }

  /** Transfer any ICRC-1 token to another principal */
  async transferToken(currency, toPrincipal, amountE8s) {
    const ledger = await this._getLedger(currency);
    return ledger.icrc1_transfer({
      to: { owner: Principal.fromText(toPrincipal), subaccount: [] },
      amount: BigInt(amountE8s),
      memo: [], fee: [], created_at_time: [], from_subaccount: [],
    });
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  async getStats() {
    await this._ensureReady();
    const s = await this.marketplace.getStats();
    return {
      totalListings:  Number(s.totalListings),
      activeListings: Number(s.activeListings),
      totalVolume:    Number(s.totalVolume),
      totalNFTs:      Number(s.totalNFTs),
      totalCreators:  Number(s.totalCreators),
      feesCollected:  Number(s.feesCollected),
    };
  }

  // ── Listings ──────────────────────────────────────────────────────────────

  async getListings(skip = 0, take = 20, chainFilter = null) {
    await this._ensureReady();
    const raw = await this.marketplace.getListings(BigInt(skip), BigInt(take), chainFilter ? [chainFilter] : []);
    return raw.map(l => this._normalize(l));
  }

  async getListing(id) {
    await this._ensureReady();
    const opt = await this.marketplace.getListing(BigInt(id));
    return opt.length ? this._normalize(opt[0]) : null;
  }

  async getListingsBySeller(principalText) {
    await this._ensureReady();
    const raw = await this.marketplace.getListingsBySeller(Principal.fromText(principalText));
    return raw.map(l => this._normalize(l));
  }

  /**
   * Approve the marketplace as operator for an ICRC-7 token, then list it.
   * For non-ICP standards the approval step is skipped (cross-chain trust model).
   */
  async approveAndListNFT(nftStandard, collectionId, tokenId, priceE8s, currency = 'ICP', royaltyBps = 250, expiresAtNs = null) {
    await this._ensureReady();
    // ICRC-7 / Executable / PolyArt require ICRC-37 pre-approval
    const icpNative = ['ICRC7', 'Executable', 'PolyArt'];
    if (icpNative.includes(nftStandard)) {
      const tokenIdNat = BigInt(tokenId);
      const approveRes = await this.collection.icrc37_approve_tokens([{
        spender:         { owner: Principal.fromText(IDS.marketplace), subaccount: [] },
        token_id:        tokenIdNat,
        from_subaccount: [],
        expires_at:      [],
        memo:            [],
        created_at_time: [],
      }]);
      const result = approveRes[0];
      if (result && 'Err' in result) {
        const errKey = Object.keys(result.Err)[0];
        throw new Error(`ICRC-37 approval failed: ${errKey}`);
      }
    }
    return this.marketplace.listNFT(
      stdVariant(nftStandard), collectionId, tokenId,
      BigInt(priceE8s), currency, BigInt(royaltyBps),
      expiresAtNs ? [BigInt(expiresAtNs)] : [],
    );
  }

  /**
   * For cross-chain (ERC-721/1155/SolanaSPL) listings: fetch the deposit address
   * the seller must send their NFT to before the on-chain listing can be verified.
   * Returns null if chain fusion is not configured.
   * @param {number} listingId - the listing ID returned by listNFT
   * @param {'eth'|'sol'} chain
   */
  async getDepositAddress(listingId) {
    await this._ensureReady();
    const res = await this.marketplace.getDepositAddress(BigInt(listingId));
    if ('ok' in res) return res.ok;
    throw new Error('getDepositAddress failed: ' + Object.keys(res.err)[0]);
  }

  // ── Cross-chain minting via ICP threshold cryptography ─────────────────────

  /** Get the deterministic ETH address for any ICP principal.
   *  Derived via threshold ECDSA — same address every time, no MetaMask needed. */
  async getUserEthAddress(principalText) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_user_eth_address(principalText);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_eth_address failed: ' + JSON.stringify(res.Err));
  }

  /** Get the deterministic SOL address for any ICP principal. */
  async getUserSolAddress(principalText) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_user_sol_address(principalText);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_sol_address failed: ' + JSON.stringify(res.Err));
  }

  /**
   * Send native ETH from the caller's ICP-derived Ethereum address.
   * @param {string} toAddr  - recipient 0x address (0x + 40 hex chars)
   * @param {string} amountWei - amount in wei as decimal string
   * @param {number} gasPriceGwei - gas price in Gwei (e.g. 20)
   * @returns {string} transaction hash (0x...)
   */
  async sendEthNative(toAddr, amountWei, gasPriceGwei = 20) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.send_eth_native(toAddr, String(amountWei), BigInt(gasPriceGwei));
    if ('Ok' in res) return res.Ok;
    throw new Error('send_eth_native failed: ' + JSON.stringify(res.Err));
  }

  /**
   * Send native SOL from the caller's ICP-derived Solana address.
   * @param {string} toAddr  - base58 Solana recipient address
   * @param {bigint|number} lamports - amount in lamports (1 SOL = 1_000_000_000)
   * @returns {string} transaction signature (base58)
   */
  async sendSolNative(toAddr, lamports) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.send_sol_native(toAddr, BigInt(lamports));
    if ('Ok' in res) return res.Ok;
    throw new Error('send_sol_native failed: ' + JSON.stringify(res.Err));
  }

  /** Enumerate all Metaplex NFTs (DAS assets) owned by a Solana address.
   *  Uses Ankr's public Solana RPC — no API key required.
   *  @param {string} solAddress - base58 Solana address
   *  @returns {Array<{mint, name, symbol, image, collection, external_url}>} */
  async getUserSolNFTs(solAddress) {
    // Ankr public endpoint supports getAssetsByOwner (Metaplex DAS)
    const RPCS = [
      'https://solana-mainnet.g.alchemy.com/v2/demo',
      'https://api.devnet.solana.com',
      'https://rpc.ankr.com/solana',
    ];
    const payload = JSON.stringify({
      jsonrpc: '2.0', id: 1,
      method: 'getAssetsByOwner',
      params: {
        ownerAddress: solAddress,
        page: 1, limit: 100,
        displayOptions: { showFungible: false, showNativeBalance: false },
      },
    });
    for (const rpc of RPCS) {
      try {
        const res = await fetch(rpc, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: payload,
        });
        if (!res.ok) continue;
        const json = await res.json();
        const items = json?.result?.items ?? [];
        return items
          .filter(a => a.interface === 'V1_NFT' || a.interface === 'ProgrammableNFT' || a.compression?.compressed)
          .map(a => ({
            mint:         a.id ?? '',
            name:         a.content?.metadata?.name ?? a.id ?? '',
            symbol:       a.content?.metadata?.symbol ?? '',
            image:        a.content?.links?.image ?? a.content?.files?.[0]?.uri ?? '',
            collection:   a.grouping?.find(g => g.group_key === 'collection')?.group_value ?? '',
            external_url: a.content?.links?.external_url ?? '',
          }));
      } catch (_) { continue; }
    }
    return [];
  }

  /** Get the deterministic BTC P2WPKH (bech32) address for any ICP principal. */
  async getUserBtcAddress(principalText) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_user_btc_address(principalText);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_btc_address failed: ' + JSON.stringify(res.Err));
  }

  /** Get the seller-path (ordinal escrow) P2WPKH address for the authenticated caller.
   *  Different from the user-path address shown in the wallet UI. */
  async getSellerBtcAddress() {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_seller_btc_address();
    if ('Ok' in res) return res.Ok;
    throw new Error('get_seller_btc_address failed: ' + JSON.stringify(res.Err));
  }

  /** Sweep all UTXOs from the caller's ordinal escrow (seller-path) to any BTC address.
   *  Use this after cancelling an ordinal listing to recover the inscription.
   *  @param {string} recipientBtcAddr  Destination P2WPKH or P2TR address
   *  @param {'economy'|'priority'} feePriority */
  async claimSellerBtc(recipientBtcAddr, feePriority = 'economy') {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.claim_seller_btc(recipientBtcAddr, feePriority);
    if ('Ok' in res) return res.Ok;
    throw new Error('claim_seller_btc failed: ' + JSON.stringify(res.Err));
  }

  /** Get the seller-path (ERC-721 escrow) ETH address for the authenticated caller.
   *  Different from the user-path ETH address shown in the wallet. */
  async getSellerEthAddress() {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_seller_eth_address();
    if ('Ok' in res) return res.Ok;
    throw new Error('get_seller_eth_address failed: ' + JSON.stringify(res.Err));
  }

  /** Transfer an ERC-721 from the caller's ETH escrow to any recipient after cancelling a listing.
   *  @param {string} contractAddr  ERC-721 contract address (0x...)
   *  @param {string} tokenId       Token ID (decimal or hex)
   *  @param {string} recipientEthAddr  Destination ETH address (0x...) */
  async claimSellerEthNft(contractAddr, tokenId, recipientEthAddr) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.claim_seller_eth_nft(contractAddr, tokenId, recipientEthAddr);
    if ('Ok' in res) return res.Ok;
    throw new Error('claim_seller_eth_nft failed: ' + JSON.stringify(res.Err));
  }

  /** Get the seller-path (Solana NFT escrow) SOL address for the authenticated caller.
   *  Different from the user-path SOL address shown in the wallet. */
  async getSellerSolAddress() {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_seller_sol_address();
    if ('Ok' in res) return res.Ok;
    throw new Error('get_seller_sol_address failed: ' + JSON.stringify(res.Err));
  }

  /** Transfer a Solana NFT from the caller's SOL escrow to any recipient after cancelling a listing.
   *  @param {string} mintAddr       SPL token mint address
   *  @param {string} recipientSolAddr  Destination Solana address */
  async claimSellerSolNft(mintAddr, recipientSolAddr) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.claim_seller_sol_nft(mintAddr, recipientSolAddr);
    if ('Ok' in res) return res.Ok;
    throw new Error('claim_seller_sol_nft failed: ' + JSON.stringify(res.Err));
  }

  /** Get all Ordinal inscriptions owned by the given ICP principal's derived BTC address.
   *  @returns {{ tokens: Array<{inscription_id, number, content_type, content_url}>, address: string }} */
  async getUserOrdinals(principalText) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_user_ordinals(principalText);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_ordinals failed: ' + JSON.stringify(res.Err));
  }

  // ─── Bitcoin Inscription Engine ─────────────────────────────────────────────

  /** Get the P2TR (bc1p…) address to fund before inscribing.
   *  @param {string} contentType  MIME type, e.g. "image/png"
   *  @param {Uint8Array} content  Raw bytes to inscribe
   *  @returns {string} bech32m address */
  async getInscriptionAddress(contentType, content) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_inscription_address(contentType, Array.from(content));
    if ('Ok' in res) return res.Ok;
    throw new Error('get_inscription_address failed: ' + JSON.stringify(res.Err));
  }

  /** Derive the exact P2TR funding address for a rune etch.
   *  Builds the real runestone bytes on-chain so the address matches execute_inscription exactly. */
  async getEtchRuneAddress({ runeName, symbol, divisibility, premine, cap, amountPerMint, imageContentType = '', imageContent = new Uint8Array() }) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_etch_rune_address(
      runeName, symbol, divisibility,
      BigInt(premine), BigInt(cap), BigInt(amountPerMint),
      imageContentType, Array.from(imageContent),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('get_etch_rune_address failed: ' + JSON.stringify(res.Err));
  }

  /** Estimate total inscription cost in satoshis (query — no cycles consumed).
   *  @param {number} contentLen   bytes of inscription content
   *  @param {number} scriptLen    bytes of tapscript (use 0 for the canister default)
   *  @param {number} feeRateSatVb sat/vbyte fee rate
   *  @returns {bigint} satoshis */
  async estimateInscriptionCost(contentLen, scriptLen, feeRateSatVb) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    return this.chainFusion.estimate_inscription_cost(
      BigInt(contentLen), BigInt(scriptLen), BigInt(feeRateSatVb),
    );
  }

  /** Inscribe an Ordinal.  The canister must have been funded at the address
   *  returned by getInscriptionAddress() before calling this.
   *  @param {string}     contentType  MIME type
   *  @param {Uint8Array} content      Raw content bytes
   *  @param {string}     destBtcAddr  Bitcoin address to receive the inscription
   *  @param {number}     feeRate      sat/vbyte (0 = auto-detect)
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async inscribeOrdinal(contentType, content, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.inscribe_ordinal(
      contentType, Array.from(content), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('inscribe_ordinal failed: ' + JSON.stringify(res.Err));
  }

  /** Etch a new Rune.
   *  @param {object} opts
   *  @param {string}     opts.runeName         Uppercase A-Z name, e.g. "MYTOKEN"
   *  @param {string}     opts.symbol           Single character, e.g. "M"
   *  @param {number}     opts.divisibility     Decimal precision (0-38)
   *  @param {bigint}     opts.premine          Units allocated to etcher
   *  @param {bigint}     opts.cap              Max open-mint count (0 = no open minting)
   *  @param {bigint}     opts.amountPerMint    Units per open-mint
   *  @param {string}     opts.imageContentType MIME type for image inscription ("" for auto)
   *  @param {Uint8Array} opts.imageContent     Image bytes ("" = empty)
   *  @param {string}     opts.destBtcAddr      Recipient BTC address
   *  @param {number}     opts.feeRate          sat/vbyte (0 = auto)
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async etchRune({ runeName, symbol, divisibility, premine, cap, amountPerMint,
                   imageContentType = '', imageContent = new Uint8Array(), destBtcAddr, feeRate = 0 }) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.etch_rune(
      runeName, symbol, divisibility,
      BigInt(premine), BigInt(cap), BigInt(amountPerMint),
      imageContentType, Array.from(imageContent),
      destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('etch_rune failed: ' + JSON.stringify(res.Err));
  }

  /** Mint an existing open Rune.
   *  @param {bigint|number} runeBlock    Block number of the etching tx
   *  @param {number}        runeTxIndex  Tx index within the block
   *  @param {string}        destBtcAddr  Recipient BTC address
   *  @param {number}        feeRate      sat/vbyte (0 = auto)
   *  @returns {string} broadcast txid */
  async getMintRuneAddress(runeBlock, runeTxIndex) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_mint_rune_address(BigInt(runeBlock), Number(runeTxIndex));
    if ('Ok' in res) return res.Ok;
    throw new Error('get_mint_rune_address failed: ' + JSON.stringify(res.Err));
  }

  async mintRune(runeBlock, runeTxIndex, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.mint_rune(
      BigInt(runeBlock), Number(runeTxIndex), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('mint_rune failed: ' + JSON.stringify(res.Err));
  }

  /** Deploy a BRC-20 token.
   *  @param {string} ticker         4-letter ticker (case-sensitive, stored uppercase by ord clients)
   *  @param {bigint} maxSupply      Total max supply
   *  @param {bigint} limitPerMint   Max per individual mint operation
   *  @param {string} destBtcAddr    Recipient BTC address
   *  @param {number} feeRate        sat/vbyte (0 = auto)
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async getDeployBrc20Address(ticker, maxSupply, limitPerMint) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_deploy_brc20_address(ticker, BigInt(maxSupply), BigInt(limitPerMint));
    if ('Ok' in res) return res.Ok;
    throw new Error('get_deploy_brc20_address failed: ' + JSON.stringify(res.Err));
  }

  async getMintBrc20Address(ticker, amount) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_mint_brc20_address(ticker, BigInt(amount));
    if ('Ok' in res) return res.Ok;
    throw new Error('get_mint_brc20_address failed: ' + JSON.stringify(res.Err));
  }

  async getTransferBrc20Address(ticker, amount) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_transfer_brc20_address(ticker, BigInt(amount));
    if ('Ok' in res) return res.Ok;
    throw new Error('get_transfer_brc20_address failed: ' + JSON.stringify(res.Err));
  }

  async deployBrc20(ticker, maxSupply, limitPerMint, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.deploy_brc20(
      ticker, BigInt(maxSupply), BigInt(limitPerMint), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('deploy_brc20 failed: ' + JSON.stringify(res.Err));
  }

  /** Mint BRC-20 tokens.
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async mintBrc20(ticker, amount, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.mint_brc20(
      ticker, BigInt(amount), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('mint_brc20 failed: ' + JSON.stringify(res.Err));
  }

  /** Create a BRC-20 transfer inscription (must be received then sent to complete the transfer).
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async transferBrc20Inscribe(ticker, amount, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.transfer_brc20_inscribe(
      ticker, BigInt(amount), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('transfer_brc20_inscribe failed: ' + JSON.stringify(res.Err));
  }

  /** Deploy an Alkane (Protorune WASM module).
   *  @param {string}     name        Human-readable name
   *  @param {string}     symbol      Short symbol
   *  @param {Uint8Array} script      WASM/calldata bytes
   *  @param {string}     destBtcAddr Recipient BTC address
   *  @param {number}     feeRate     sat/vbyte (0 = auto)
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async deployAlkane(name, symbol, script, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.deploy_alkane(
      name, symbol, Array.from(script), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('deploy_alkane failed: ' + JSON.stringify(res.Err));
  }

  /** Call an already-deployed Alkane contract.
   *  @param {string}     contractInscriptionId  Inscription ID of the deployed contract
   *  @param {string}     method                 Method name to invoke
   *  @param {Uint8Array} args                   Raw argument bytes (empty = no args)
   *  @param {string}     destBtcAddr            Bitcoin address to receive the output UTXO
   *  @param {number}     feeRate                sat/vbyte (0 = auto)
   *  @returns {{ inscription_id, commit_txid, reveal_txid }} */
  async executeAlkane(contractInscriptionId, method, args = new Uint8Array(), destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.execute_alkane(
      contractInscriptionId, method, Array.from(args), destBtcAddr, BigInt(feeRate),
    );
    if ('Ok' in res) return res.Ok;
    throw new Error('execute_alkane failed: ' + JSON.stringify(res.Err));
  }

  /** Get inscription platform fee tiers.
   *  @returns {{ singleIcp, pack3Icp, pack10Icp, singleSats, pack3Sats, pack10Sats }}
   *  All ICP values are in e8s (divide by 1e8 to get ICP). */
  async getPlatformFee() {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const [singleIcp, pack3Icp, pack10Icp, singleSats, pack3Sats, pack10Sats] =
      await this.chainFusion.get_platform_fee();
    return {
      singleIcp:  Number(singleIcp),
      pack3Icp:   Number(pack3Icp),
      pack10Icp:  Number(pack10Icp),
      singleSats: Number(singleSats),
      pack3Sats:  Number(pack3Sats),
      pack10Sats: Number(pack10Sats),
    };
  }

  /** ICRC-2 approve the chain fusion canister to pull `feeE8s` ICP from the caller.
   *  Must be called before any inscription entry point. */
  async approveInscriptionFee(feeE8s) {
    return this.approveSpend('ICP', IDS.chainFusion, feeE8s);
  }

  /** Return all Rune balances held at the ICP principal's derived BTC address.
   *  @param {string} btcAddress - Bitcoin P2WPKH address (bech32)
   *  @returns {Array<{rune_id, name, symbol, balance, decimals}>} */
  async getUserRunes(btcAddress) {
    await this._ensureReady();
    if (!this.btcIndexer) throw new Error('BTC indexer not configured');
    const res = await this.btcIndexer.get_user_runes(btcAddress);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_runes failed: ' + JSON.stringify(res.Err));
  }

  /** Return all BRC-20 token balances held at the given BTC address.
   *  @param {string} btcAddress - Bitcoin P2WPKH address (bech32)
   *  @returns {Array<{ticker, available, overall}>} */
  async getUserBrc20(btcAddress) {
    await this._ensureReady();
    if (!this.btcIndexer) throw new Error('BTC indexer not configured');
    const res = await this.btcIndexer.get_user_brc20(btcAddress);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_brc20 failed: ' + JSON.stringify(res.Err));
  }

  /** Verify that a Bitcoin address holds at least `amount` of a specific Rune.
   *  Triggers an HTTP outcall to the Hiro Ordinals API from the IC subnet.
   *  @param {string}        address Bitcoin P2TR address (bc1p…)
   *  @param {string}        runeId  "<block>:<tx>" e.g. "840000:3"
   *  @param {bigint|number} amount  Minimum required balance in base units
   *  @returns {boolean}
   */
  async verifyRuneOwnership(address, runeId, amount) {
    await this._ensureReady();
    if (!this.btcIndexer) throw new Error('BTC indexer not configured');
    const res = await this.btcIndexer.verify_rune_ownership(address, runeId, BigInt(amount));
    if ('Ok' in res) return res.Ok;
    throw new Error('verify_rune_ownership failed: ' + JSON.stringify(res.Err));
  }

  /** Verify that a Bitcoin address holds at least `amount` of a specific BRC-20 token.
   *  Triggers an HTTP outcall to the Hiro/Ord indexer from the IC subnet.
   *  @param {string}        address Bitcoin address
   *  @param {string}        ticker  BRC-20 ticker (e.g. "ORDI")
   *  @param {bigint|number} amount  Minimum required balance in base units
   *  @returns {boolean}
   */
  async verifyBrc20Ownership(address, ticker, amount) {
    await this._ensureReady();
    if (!this.btcIndexer) throw new Error('BTC indexer not configured');
    const res = await this.btcIndexer.verify_brc20_ownership(address, ticker, BigInt(amount));
    if ('Ok' in res) return res.Ok;
    throw new Error('verify_brc20_ownership failed: ' + JSON.stringify(res.Err));
  }

  /** Return all Alkane (Protorunes) token balances held at the given BTC address.
   *  @param {string} btcAddress - Bitcoin P2WPKH address (bech32)
   *  @returns {Array<{alkane_id, name, symbol, balance, decimals}>} */
  async getUserAlkanes(btcAddress) {
    // mainnet.alkanes.xyz blocks CORS and is unreachable from IC subnet nodes — return empty gracefully
    try {
      const payload = JSON.stringify({
        jsonrpc: '2.0', id: 1,
        method: 'alkanes_protorunesbyaddress',
        params: { protocolTag: '1', address: btcAddress, name: null, height: 0 },
      });
      const res = await fetch('https://mainnet.alkanes.xyz', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: payload,
      });
      if (!res.ok) return [];
      const json = await res.json();
      const results = json?.result ?? [];
      return results.map(b => ({
        alkane_id: b.token?.id ? `${b.token.id.block}:${b.token.id.tx}` : (b.alkane_id ?? ''),
        name:      b.token?.name ?? b.name ?? '',
        symbol:    b.token?.symbol ?? b.symbol ?? '',
        balance:   BigInt(b.value ?? b.balance ?? 0),
        decimals:  b.token?.divisibility ?? b.decimals ?? 0,
      }));
    } catch (_) { return []; }
  }

  async getUserAtomicals(btcAddress) {
    // ep.atomicals.xyz blocks CORS and is unreachable from IC subnet nodes — return empty gracefully
    try {
      const url = `https://ep.atomicals.xyz/proxy/atomicals-address/${btcAddress}?verbose=false`;
      const res = await fetch(url, { headers: { Accept: 'application/json' } });
      if (!res.ok) return [];
      const json = await res.json();
      const map = json?.result?.atomicals ?? json?.response?.atomicals ?? {};
      return Object.values(map).map(a => ({
        atomical_id: a.atomical_id ?? '',
        atom_type:   a.type ?? a.atom_type ?? 'NFT',
        realm:       a.$realm     ? [a.$realm]     : [],
        container:   a.$container ? [a.$container] : [],
        ticker:      a.$ticker    ? [a.$ticker]    : [],
        mint_height: a.mint_info?.commit_height ?? a.mint_height ?? 0,
        img_url:     a.$img_data  ? [a.$img_data]  : (a.image ? [a.image] : []),
      }));
    } catch (_) { return []; }
  }

  async getUserStamps(btcAddress) {
    // Stampchain API v2: the only supported address filter is `creator=`.
    // There is no public CORS-accessible API that returns stamp *holdings* by address —
    // the Counterparty node APIs are all behind Cloudflare and block browser requests.
    // We show stamps the address has created/minted; secondary-market holdings are not
    // queryable without a private Counterparty node.
    const url = `https://stampchain.io/api/v2/stamps?creator=${btcAddress}&limit=50&page=1`;
    const res = await fetch(url, { headers: { Accept: 'application/json' } });
    if (!res.ok) throw new Error(`Stampchain API error: ${res.status}`);
    const json = await res.json();
    const stamps = json?.data ?? json?.stamps ?? [];
    return stamps.map(s => ({
      stamp_id:     String(s.stamp ?? s.stamp_id ?? ''),
      cpid:         s.cpid ?? '',
      content_type: s.stamp_mimetype ?? s.content_type ?? '',
      img_url:      s.stamp_url ? [s.stamp_url] : (s.img_url ? [s.img_url] : []),
      supply:       BigInt(s.supply ?? 0),
    }));
  }

  /** Return all ERC-721 tokens owned by the given ICP principal on the Polyglot
   *  collection. Calls balanceOf → tokenOfOwnerByIndex → tokenURI on-chain.
   *  @returns {Array<{token_id: string, token_uri: string, contract: string}>} */
  async getUserERC721Tokens(principalText) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.get_user_erc721_tokens(principalText);
    if ('Ok' in res) return res.Ok;
    throw new Error('get_user_erc721_tokens failed: ' + JSON.stringify(res.Err));
  }

  /** Deploy the Polyglot ERC-721 collection contract on Ethereum (admin once).
   *  Returns the deployed contract address. */
  async deployERC721Collection(name, symbol) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.deploy_erc721_collection(name, symbol);
    if ('Ok' in res) return res.Ok;
    throw new Error('deploy_erc721_collection failed: ' + JSON.stringify(res.Err));
  }

  /** Mint an ERC-721 NFT for an ICP principal (auto-derives their ETH address).
   *  @param {string} principalText - ICP principal (from Internet Identity / Plug)
   *  @param {string} tokenUri - URI of the NFT metadata
   *  @returns {string} Ethereum transaction hash */
  async mintERC721ForUser(principalText, tokenUri) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.mint_erc721_for_user(principalText, tokenUri);
    if ('Ok' in res) return res.Ok;
    throw new Error('mint_erc721_for_user failed: ' + JSON.stringify(res.Err));
  }

  /** Mint an ERC-721 NFT on Ethereum.
   *  @param {string} toAddr  - Ethereum address of the recipient ("0x...")
   *  @param {string} tokenUri - URI of the NFT metadata (asset canister URL)
   *  @returns {string} Ethereum transaction hash */
  async mintERC721(toAddr, tokenUri) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.mint_erc721(toAddr, tokenUri);
    if ('Ok' in res) return res.Ok;
    throw new Error('mint_erc721 failed: ' + JSON.stringify(res.Err));
  }

  /** Mint a Solana SPL NFT via Metaplex.
   *  @param {string} toAddr      - Solana base58 address of the recipient
   *  @param {string} metadataUri - URI of the Metaplex JSON metadata
   *  @returns {string} Solana transaction signature */
  async mintSolNFT(toAddr, metadataUri) {
    await this._ensureReady();
    if (!this.chainFusion) throw new Error('Chain fusion not configured');
    const res = await this.chainFusion.mint_sol_nft(toAddr, metadataUri);
    if ('Ok' in res) return res.Ok;
    throw new Error('mint_sol_nft failed: ' + JSON.stringify(res.Err));
  }

  /** Get the deployed ERC-721 collection address (or empty string if not deployed yet). */
  async getERC721Collection() {
    await this._ensureReady();
    if (!this.chainFusion) return '';
    return await this.chainFusion.get_erc721_collection();
  }

  async listNFT(nftStandard, collectionId, tokenId, priceE8s, currency = 'ICP', royaltyBps = 250, expiresAtNs = null) {
    await this._ensureReady();
    return this.marketplace.listNFT(
      stdVariant(nftStandard), collectionId, tokenId,
      BigInt(priceE8s), currency, BigInt(royaltyBps),
      expiresAtNs ? [BigInt(expiresAtNs)] : [],
    );
  }

  /** Transfer an NFT directly to another principal via ICRC-7 */
  async transferNFT(tokenId, toPrincipal) {
    await this._ensureReady();
    const results = await this.collection.icrc7_transfer([{
      from:            [],
      to:              { owner: Principal.fromText(toPrincipal), subaccount: [] },
      token_id:        BigInt(tokenId),
      memo:            [],
      created_at_time: [],
    }]);
    const result = results[0];
    if (result && 'Err' in result) {
      const errKey = Object.keys(result.Err)[0];
      throw new Error(`Transfer failed: ${errKey}`);
    }
    return result;
  }

  async buyNFT(listingId, buyerEthAddr = '', buyerBtcAddr = '', feePriority = null) {
    await this._ensureReady();
    return this.marketplace.buyNFT(BigInt(listingId), buyerEthAddr, buyerBtcAddr, feePriority ? [feePriority] : []);
  }

  async makeOffer(listingId, amountE8s, currency = 'ICP', ttlSecs = 86400) {
    await this._ensureReady();
    return this.marketplace.makeOffer(BigInt(listingId), BigInt(amountE8s), currency, BigInt(ttlSecs));
  }

  async acceptOffer(offerId, feePriority = null) {
    await this._ensureReady();
    return this.marketplace.acceptOffer(BigInt(offerId), feePriority ? [feePriority] : []);
  }

  async placeAuctionBid(listingId, amountE8s) {
    await this._ensureReady();
    return this.marketplace.placeAuctionBid(BigInt(listingId), BigInt(amountE8s));
  }

  async settleAuction(listingId, feePriority = null) {
    await this._ensureReady();
    return this.marketplace.settleAuction(BigInt(listingId), feePriority ? [feePriority] : []);
  }

  async createAuction(listingId, auctionType, startPriceE8s, reservePriceE8s, durationSecs) {
    await this._ensureReady();
    const typeVariant = auctionType === 'Dutch' ? { Dutch: null } : { English: null };
    return this.marketplace.createAuction(
      BigInt(listingId), typeVariant,
      BigInt(startPriceE8s), BigInt(reservePriceE8s), BigInt(durationSecs),
    );
  }

  async getAuction(listingId) {
    await this._ensureReady();
    const opt = await this.marketplace.getAuction(BigInt(listingId));
    if (!opt.length) return null;
    const a = opt[0];
    return {
      listingId:    Number(a.listingId),
      auctionType:  variantKey(a.auctionType),
      startPrice:   Number(a.startPrice),
      reservePrice: Number(a.reservePrice),
      endTime:      Number(a.endTime),
      highBidder:   a.highBidder.length ? a.highBidder[0].toText() : null,
      highBid:      Number(a.highBid),
      settled:      a.settled,
    };
  }

  async cancelListing(listingId) {
    await this._ensureReady();
    return this.marketplace.cancelListing(BigInt(listingId));
  }

  async getOffers(listingId) {
    await this._ensureReady();
    const raw = await this.marketplace.getOffersByListing(BigInt(listingId));
    return raw.map(o => ({
      id:        Number(o.id),
      listingId: Number(o.listingId),
      buyer:     o.buyer.toText(),
      amount:    Number(o.amount),
      currency:  o.currency,
      createdAt: Number(o.createdAt),
      expiresAt: Number(o.expiresAt),
      accepted:  o.accepted,
    }));
  }

  async cancelOffer(offerId) {
    await this._ensureReady();
    return this.marketplace.cancelOffer(BigInt(offerId));
  }

  // ── Collection Registry ───────────────────────────────────────────────────

  /**
   * Register a collection of any token standard on the marketplace.
   * Returns the new collection ID.
   */
  async registerCollection({ standard, name, symbol, description, contractId, logoUrl, bannerUrl }) {
    await this._ensureReady();
    return this.marketplace.registerCollection(
      stdVariant(standard), name, symbol, description, contractId, logoUrl ?? '', bannerUrl ?? '',
    );
  }

  /** Paginated list of registered collections, optionally filtered by standard. */
  async getCollections(skip = 0, take = 50, standardFilter = null) {
    await this._ensureReady();
    const raw = await this.marketplace.getCollections(
      BigInt(skip), BigInt(take),
      standardFilter ? [stdVariant(standardFilter)] : [],
    );
    return raw.map(r => this._normalizeCollection(r));
  }

  /** All collections registered by a given principal. */
  async getCollectionsByCreator(principalText) {
    await this._ensureReady();
    const raw = await this.marketplace.getCollectionsByCreator(Principal.fromText(principalText));
    return raw.map(r => this._normalizeCollection(r));
  }

  /** Admin: mark a collection as verified. */
  async verifyCollection(id) {
    await this._ensureReady();
    return this.marketplace.verifyCollection(BigInt(id));
  }

  _normalizeCollection(r) {
    return {
      id:          Number(r.id),
      standard:    variantKey(r.standard),
      stdLabel:    STD_LABELS[variantKey(r.standard)] ?? variantKey(r.standard),
      name:        r.name,
      symbol:      r.symbol,
      description: r.description,
      contractId:  r.contractId,
      logoUrl:     r.logoUrl,
      bannerUrl:   r.bannerUrl,
      creator:     r.creator.toText(),
      registeredAt: Number(r.registeredAt),
      verified:    r.verified,
    };
  }

  // ── Collection (cc_collection_canister) ───────────────────────────────────

  async getCollectionInfo() {
    await this._ensureReady();
    const [name, symbol, supply] = await Promise.all([
      this.collection.icrc7_name(),
      this.collection.icrc7_symbol(),
      this.collection.icrc7_total_supply(),
    ]);
    return { name, symbol, supply: Number(supply) };
  }

  async getTokensByOwner(ownerPrincipal, prev = null, limit = 50) {
    await this._ensureReady();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    // prev is a cursor (last token ID seen), not an offset. null = start from beginning.
    const prevArg = prev != null ? [BigInt(prev)] : [];
    return this.collection.icrc7_tokens_of(account, prevArg, [BigInt(limit)]);
  }

  async getTokenMetadata(tokenIds) {
    await this._ensureReady();
    return this.collection.icrc7_token_metadata(tokenIds.map(BigInt));
  }

  async getMintPrice() {
    await this._ensureReady();
    const cfg = await this.collection.getConfig();
    return Number(cfg.mintPrice);
  }

  /** Get tiered mint fee for qty tokens (in e8s ICP) */
  async getMintFee(qty) {
    await this._ensureReady();
    return Number(await this.collection.getMintFee(BigInt(qty)));
  }

  /** Approve ICP spend → batchMint with tiered pricing */
  async approveAndBatchMint(toPrincipal, metadataArray) {
    await this._ensureReady();
    const qty = metadataArray.length;
    const fee = await this.getMintFee(qty);
    if (fee > 0) {
      const approveRes = await this.approveSpend('ICP', IDS.collection, fee);
      if ('Err' in approveRes) throw new Error('ICP approval failed: ' + JSON.stringify(approveRes.Err));
    }
    const mintArgs = metadataArray.map(metadata => ({
      to: { owner: Principal.fromText(toPrincipal), subaccount: [] },
      token_id: [],
      metadata: {
        name:        metadata.name,
        description: metadata.description,
        image:       metadata.image,
        attributes:  (metadata.attributes || []).map(([k, v, t]) => {
          if (t === 'number') { const n = Math.round(Number(v)); if (!isNaN(n) && n >= 0) return [k, { Nat: BigInt(n) }]; }
          return [k, { Text: String(v) }];
        }),
        dynamicUrl:  metadata.dynamicUrl ? [metadata.dynamicUrl] : [],
      },
      memo: [],
    }));
    return this.collection.batchMint(mintArgs);
  }

  /**
   * Mint an NFT. Caller must have ICRC-2 approved cc_collection_canister for mint price first.
   * @param {string} toPrincipal
   * @param {{ name, description, image, attributes, dynamicUrl? }} metadata
   */
  async mintNFT(toPrincipal, metadata) {
    await this._ensureReady();
    const mintArg = {
      to: { owner: Principal.fromText(toPrincipal), subaccount: [] },
      token_id: [],
      metadata: {
        name:        metadata.name,
        description: metadata.description,
        image:       metadata.image,
        attributes:  (metadata.attributes || []).map(([k, v, t]) => {
          if (t === 'number') { const n = Math.round(Number(v)); if (!isNaN(n) && n >= 0) return [k, { Nat: BigInt(n) }]; }
          return [k, { Text: String(v) }];
        }),
        dynamicUrl:  metadata.dynamicUrl ? [metadata.dynamicUrl] : [],
      },
      memo: [],
    };
    return this.collection.mint(mintArg);
  }

  // ── Asset canister (chunked upload) ──────────────────────────────────────

  /**
   * Upload a File to cc_asset_canister in chunks.
   * @param {string} assetId - unique ID e.g. `${principal}/${Date.now()}/${file.name}`
   * @param {File}   file
   * @param {function} onProgress - called with (0-1)
   * @returns {string} public URL: `https://${IDS.asset}.raw.icp0.io/${assetId}`
   */
  async uploadAsset(assetId, file, onProgress = null) {
    await this._ensureReady();
    const arrayBuffer = await file.arrayBuffer();
    const bytes = new Uint8Array(arrayBuffer);
    const totalBytes = bytes.byteLength;
    const chunkCount = Math.ceil(totalBytes / CHUNK_SIZE);

    // Compute SHA-256
    const hashBuffer = await crypto.subtle.digest('SHA-256', arrayBuffer);
    const sha256 = Array.from(new Uint8Array(hashBuffer));

    // Init
    const initRes = await this.assetActor.initUpload(
      assetId, file.type || 'application/octet-stream',
      BigInt(totalBytes), BigInt(chunkCount), sha256,
    );
    if ('err' in initRes) throw new Error(`initUpload failed: ${initRes.err}`);

    // Chunks
    for (let i = 0; i < chunkCount; i++) {
      const chunk = bytes.slice(i * CHUNK_SIZE, (i + 1) * CHUNK_SIZE);
      const chunkRes = await this.assetActor.uploadChunk(assetId, BigInt(i), Array.from(chunk));
      if ('err' in chunkRes) throw new Error(`uploadChunk ${i} failed: ${chunkRes.err}`);
      if (onProgress) onProgress((i + 1) / chunkCount);
    }

    // Finalize
    const finalRes = await this.assetActor.finalizeUpload(assetId);
    if ('err' in finalRes) throw new Error(`finalizeUpload failed: ${finalRes.err}`);

    return `https://${IDS.asset}.raw.icp0.io/${assetId}`;
  }

  // ── Creation Token ────────────────────────────────────────────────────────

  async getCreationTokenBalance(ownerPrincipal) {
    await this._ensureReady();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    const [balance, supply] = await Promise.all([
      this.creationToken.icrc1_balance_of(account),
      this.creationToken.icrc1_total_supply(),
    ]);
    return { balance: Number(balance), totalSupply: Number(supply) };
  }

  async icrc2Approve(spenderPrincipal, amountE8s) {
    await this._ensureReady();
    return this.creationToken.icrc2_approve({
      spender: { owner: Principal.fromText(spenderPrincipal), subaccount: [] },
      amount: BigInt(amountE8s),
      memo: [], fee: [], created_at_time: [], from_subaccount: [],
      expires_at: [], expected_allowance: [],
    });
  }

  // ── ERC-721 image enrichment ─────────────────────────────────────────────

  /**
   * For each ERC-721/ERC-1155 listing that has no imageUrl:
   * 1. Call tokenURI(tokenId) via eth_call on a public RPC
   * 2. Fetch the metadata JSON (resolving IPFS URIs)
   * 3. Set listing.imageUrl from meta.image / meta.image_url
   * Mutates listings in place; failures are silently swallowed.
   * onUpdate(id, imageUrl) — optional callback called as each image resolves (for progressive render).
   */
  async enrichErc721Listings(listings, onUpdate = null) {
    const toEnrich = listings.filter(
      l => (l.nftStandard === 'ERC721' || l.nftStandard === 'ERC1155') && !l.imageUrl
    );
    if (toEnrich.length === 0) return;

    const resolveIpfs = (url) => {
      if (!url) return url;
      if (url.startsWith('ipfs://')) return `https://cloudflare-ipfs.com/ipfs/${url.slice(7)}`;
      return url;
    };

    // Same logic as MyNFTs decodeString — handles ABI offset+length+UTF-8
    const decodeAbiString = (hex) => {
      try {
        const raw = hex.startsWith('0x') ? hex.slice(2) : hex;
        const offset = parseInt(raw.slice(0, 64), 16) * 2;
        const len    = parseInt(raw.slice(offset, offset + 64), 16) * 2;
        if (!len) return null;
        const strHex = raw.slice(offset + 64, offset + 64 + len);
        return decodeURIComponent(strHex.replace(/../g, '%$&')).trim();
      } catch { return null; }
    };

    const IMAGE_EXTS = /\.(jpg|jpeg|png|gif|webp|svg|avif)(\?.*)?$/i;

    await Promise.allSettled(toEnrich.map(async (l) => {
      try {
        // collectionId is stored as 'contractAddr:sellerEthAddr' — extract just the contract
        const contractAddr = l.collectionId.split(':')[0];
        console.log('[ERC721] token', l.tokenId, 'contractAddr:', contractAddr);
        if (!contractAddr.startsWith('0x')) { console.log('[ERC721] skipping non-0x contractAddr'); return; }
        const tokenIdHex = BigInt(l.tokenId).toString(16).padStart(64, '0');
        const rpcRes = await fetch('https://eth.llamarpc.com', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            jsonrpc: '2.0', id: 1, method: 'eth_call',
            params: [{ to: contractAddr, data: '0xc87b56dd' + tokenIdHex }, 'latest'],
          }),
        });
        const rpcJson = await rpcRes.json();
        const result = rpcJson?.result ?? '';
        console.log('[ERC721] token', l.tokenId, 'rpc result:', result?.slice(0,40), 'error:', rpcJson?.error);
        if (!result || result === '0x') return;

        let tokenUri = decodeAbiString(result);
        console.log('[ERC721] token', l.tokenId, 'decoded URI:', tokenUri);
        if (!tokenUri) return;

        // If tokenURI is already a direct image URL — resolve via mascot map first
        if (IMAGE_EXTS.test(tokenUri)) {
          l.imageUrl = resolveNftImage(tokenUri);
          if (onUpdate) onUpdate(l.id, l.imageUrl);
          return;
        }

        // Handle base64-encoded on-chain metadata (e.g. Loot, Art Blocks)
        if (tokenUri.startsWith('data:application/json;base64,')) {
          try {
            const meta = JSON.parse(atob(tokenUri.slice(29)));
            const img = meta.image || meta.image_url || '';
            if (img) { l.imageUrl = resolveIpfs(img); if (onUpdate) onUpdate(l.id, l.imageUrl); }
          } catch (_) {}
          return;
        }

        // Otherwise fetch tokenURI as JSON metadata
        tokenUri = resolveIpfs(tokenUri);
        const metaRes = await fetch(tokenUri);
        const contentType = metaRes.headers.get('content-type') || '';
        if (contentType.includes('image/')) {
          l.imageUrl = tokenUri;
          if (onUpdate) onUpdate(l.id, l.imageUrl);
          return;
        }
        const meta = await metaRes.json();
        const img = meta.image || meta.image_url || meta.animation_url || '';
        if (img) { l.imageUrl = resolveIpfs(img); if (onUpdate) onUpdate(l.id, l.imageUrl); }
      } catch (_) {}
    }));
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  _normalize(l) {
    return {
      id:           Number(l.id),
      seller:       l.seller.toText(),
      nftStandard:  variantKey(l.nftStandard),
      stdLabel:     STD_LABELS[variantKey(l.nftStandard)] ?? variantKey(l.nftStandard),
      collectionId: l.collectionId,
      tokenId:      l.tokenId,
      price:        Number(l.price),
      currency:     l.currency,
      royaltyBps:   Number(l.royaltyBps),
      status:       variantKey(l.status),
      listedAt:     Number(l.listedAt),
      expiresAt:    l.expiresAt?.length ? Number(l.expiresAt[0]) : null,
      depositAddress: l.depositAddress?.length ? l.depositAddress[0] : null,
    };
  }

  formatPrice(e8s, currency = 'ICP') {
    const decimals = currency === 'ckUSDC' ? 6 : 8;
    return (Number(e8s) / Math.pow(10, decimals)).toFixed(4);
  }

  nftImageUrl(collectionId, tokenId) {
    return `https://${collectionId}.raw.icp0.io/token/${tokenId}`;
  }

  assetUrl(assetId) {
    return `https://${IDS.asset}.raw.icp0.io/${assetId}`;
  }

  canisterIds() { return { ...IDS }; }
  nftStandards() { return Object.keys(STD_LABELS); }
  stdLabel(tag) { return STD_LABELS[tag] ?? tag; }

  // ── Zenswap integration ───────────────────────────────────────────────────

  /** Get best swap quote across all DEXes on Zenswap */
  async getZenswapQuote(fromSymbol, toSymbol, amountE8s) {
    await this._ensureReady();
    const res = await this.zenswap.getBestQuoteFromAllDEXs(fromSymbol, toSymbol, BigInt(amountE8s));
    if ('err' in res) throw new Error(res.err);
    return {
      amountOut:      Number(res.ok.bestQuote.amountOut),
      priceImpact:    res.ok.bestQuote.priceImpact,
      dex:            res.ok.bestQuote.dex,
      route:          res.ok.bestQuote.route,
      savingsPercent: res.ok.savingsPercent,
      allQuotes:      res.ok.allQuotes,
    };
  }

  /** Query backend for the optimal hop path for a given pair */
  async computeSwapHops(fromSymbol, toSymbol) {
    await this._ensureReady();
    return await this.zenswap.computeOptimalHops(fromSymbol, toSymbol);
  }

  /**
   * Approve Zenswap to spend fromToken then execute swap.
   * Returns { amountIn, amountOut, fee, txId, route }
   */
  async zenswapSwap(fromSymbol, toSymbol, amountE8s) {
    await this._ensureReady();
    // Zenswap pulls collectSwapFee (0.5%) first, then the full amount — approve both plus buffer
    const ledger = await this._getLedger(fromSymbol);
    const ledgerFee = await ledger.icrc1_fee().then(Number).catch(() => 10000);
    const swapFeeE8s = Math.ceil(amountE8s * 0.005); // 0.5% = 50/10000 matches Zenswap calculateSwapFee
    const totalApproval = BigInt(amountE8s) + BigInt(swapFeeE8s) + BigInt(ledgerFee) * 3n;
    const approveRes = await this.approveSpend(fromSymbol, IDS.zenswap, totalApproval);
    if ('Err' in approveRes) throw new Error('Approval for swap failed: ' + JSON.stringify(approveRes.Err));
    const res = await this.zenswap.executeSwap(BigInt(amountE8s), fromSymbol, toSymbol, []);
    if ('err' in res) throw new Error('Swap failed: ' + res.err);
    return {
      amountIn:  Number(res.ok.amountIn),
      amountOut: Number(res.ok.amountOut),
      fee:       Number(res.ok.fee),
      txId:      Number(res.ok.txId),
      route:     res.ok.route,
    };
  }

  /**
   * Fast swap via KongSwap only — no quote aggregation, ~half the latency.
   * Returns { amountIn, amountOut, fee, txId, route }
   */
  async zenswapSwapKongFast(fromSymbol, toSymbol, amountE8s) {
    await this._ensureReady();
    // Hardcoded fees avoid an extra icrc1_fee() round-trip
    const FEE = {
      ICP: 10_000, ckBTC: 10, ckETH: 2_000_000_000_000,
      ckUSDC: 10_000, ckUSDT: 10_000, ckSOL: 10_000,
      ckLTC: 10_000, ckDOGE: 10_000, POLY: 100_000,
      CHAT: 100_000, NEXUS: 100_000, WLFI: 100_000,
    };
    const ledgerFee = FEE[fromSymbol] ?? 10_000;
    const swapFeeE8s = Math.ceil(amountE8s * 0.005);
    const totalApproval = BigInt(amountE8s) + BigInt(swapFeeE8s) + BigInt(ledgerFee) * 3n;
    const approveRes = await this.approveSpend(fromSymbol, IDS.zenswap, totalApproval);
    if ('Err' in approveRes) throw new Error('Approval for swap failed: ' + JSON.stringify(approveRes.Err));
    const res = await this.zenswap.executeSwapKongFast(BigInt(amountE8s), fromSymbol, toSymbol);
    if ('err' in res) throw new Error('Swap failed: ' + res.err);
    return {
      amountIn:  Number(res.ok.amountIn),
      amountOut: Number(res.ok.amountOut),
      fee:       Number(res.ok.fee),
      txId:      Number(res.ok.txId),
      route:     res.ok.route,
    };
  }

  /** Execute a multi-hop IC-native swap (hops = [fromToken, ...intermediaries, toToken]) */
  async zenswapMultiHop(amountE8s, hops) {
    await this._ensureReady();
    const ledger = await this._getLedger(hops[0]);
    const ledgerFee = await ledger.icrc1_fee().then(Number).catch(() => 10000);
    const swapFeeE8s = Math.ceil(amountE8s * 0.005); // 0.5% matches Zenswap calculateSwapFee
    const totalApproval = BigInt(amountE8s) + BigInt(swapFeeE8s) + BigInt(ledgerFee) * 3n;
    const approveRes = await this.approveSpend(hops[0], IDS.zenswap, totalApproval);
    if ('Err' in approveRes) throw new Error('Approval failed: ' + JSON.stringify(approveRes.Err));
    const res = await this.zenswap.executeMultiHopSwap(BigInt(amountE8s), hops, []);
    if ('err' in res) throw new Error('Multi-hop swap failed: ' + res.err);
    return {
      amountIn:  Number(res.ok.amountIn),
      amountOut: Number(res.ok.amountOut),
      fee:       Number(res.ok.fee),
      txId:      Number(res.ok.txId),
      route:     res.ok.route,
    };
  }

  /** Initiate SPL → IC bridge. Returns bridge operation ID. */
  async initiateSpLSwap(fromSolAddr, fromToken, toToken, amountE8s) {
    await this._ensureReady();
    const res = await this.zenswap.initiateSpLSwap(fromSolAddr, fromToken, toToken, BigInt(amountE8s));
    if ('err' in res) throw new Error('SPL swap initiation failed: ' + res.err);
    return res.ok; // bridge operation ID string
  }

  /** Complete SPL swap after bridge confirms. */
  async completeSpLSwap(bridgeOpId, toToken) {
    await this._ensureReady();
    const res = await this.zenswap.completeSpLSwap(bridgeOpId, toToken);
    if ('err' in res) throw new Error('SPL swap completion failed: ' + res.err);
    return {
      amountIn:  Number(res.ok.amountIn),
      amountOut: Number(res.ok.amountOut),
      fee:       Number(res.ok.fee),
      txId:      Number(res.ok.txId),
      route:     res.ok.route,
    };
  }

  /** Initiate ERC-20 → IC bridge. Returns bridge operation ID. */
  async initiateErc20Swap(fromEthAddr, fromToken, toToken, amountE8s) {
    await this._ensureReady();
    const res = await this.zenswap.initiateErc20Swap(fromEthAddr, fromToken, toToken, BigInt(amountE8s));
    if ('err' in res) throw new Error('ERC-20 swap initiation failed: ' + res.err);
    return res.ok;
  }

  /** Execute a Bitcoin L2 swap via polyglotBitcoinCanister. */
  async executeBitcoinSwap(amountE8s, fromToken, toToken) {
    await this._ensureReady();
    const res = await this.zenswap.executeBitcoinSwap(BigInt(amountE8s), fromToken, toToken);
    if ('err' in res) throw new Error('Bitcoin swap failed: ' + res.err);
    return {
      amountIn:  Number(res.ok.amountIn),
      amountOut: Number(res.ok.amountOut),
      fee:       Number(res.ok.fee),
      txId:      Number(res.ok.txId),
      route:     res.ok.route,
    };
  }

  // ── Fair Launch ──────────────────────────────────────────────────────

  _normalizeFLPool(p) {
    // Unwrap optional variant fields (Motoko opt() in JS is [] or [val])
    const unwrapOpt = (arr) => (arr && arr.length ? arr[0] : null);
    const unwrapVariant = (arr) => {
      const v = unwrapOpt(arr);
      if (!v) return null;
      return Object.keys(v)[0]; // e.g. { ICRC: null } → 'ICRC'
    };
    return {
      id:               Number(p.id),
      creator:          p.creator.toText(),
      name:             p.name,
      symbol:           p.symbol,
      description:      p.description,
      imageUrl:         p.imageUrl,
      totalSupply:      Number(p.totalSupply),
      targetAmountE8s:  Number(p.targetAmountE8s),
      raisedAmountE8s:  Number(p.raisedAmountE8s),
      tokensSold:       Number(p.tokensSold),
      basePriceE8s:     Number(p.basePriceE8s),
      isActive:         p.isActive,
      isGraduated:      p.isGraduated,
      createdAt:        Number(p.createdAt),
      tokenType:        unwrapVariant(p.tokenType),
      payCurrency:      unwrapVariant(p.payCurrency),
      tokenDecimals:    unwrapOpt(p.tokenDecimals) ?? 8,
      btcDivisibility:  unwrapOpt(p.btcDivisibility) ?? null,
      solMintAuthority: unwrapOpt(p.solMintAuthority) ?? null,
      premineAddress:   unwrapOpt(p.premineAddress) ?? null,
      graduatedInfo:    unwrapOpt(p.graduatedInfo) ?? null,
    };
  }

  async getFairLaunchPools() {
    await this._ensureReady();
    const raw = await this.zenlaunch.getFairLaunchPools();
    return raw.map(p => this._normalizeFLPool(p));
  }

  async getFairLaunchPool(id) {
    await this._ensureReady();
    const opt = await this.zenlaunch.getFairLaunchPool(BigInt(id));
    return opt.length ? this._normalizeFLPool(opt[0]) : null;
  }

  async createFairLaunch({
    name, symbol, description, imageUrl, totalSupply,
    targetAmountE8s, basePriceE8s,
    tokenType = 'ICRC', payCurrency = 'ICP', tokenDecimals = 8,
    btcDivisibility = null, solMintAuthority = null, premineAddress = null,
  }) {
    await this._ensureReady();
    const res = await this.zenlaunch.createFairLaunch({
      name, symbol, description, imageUrl,
      totalSupply:      BigInt(totalSupply),
      targetAmountE8s:  BigInt(targetAmountE8s),
      basePriceE8s:     BigInt(basePriceE8s),
      tokenType:        { [tokenType]: null },
      payCurrency:      { [payCurrency]: null },
      tokenDecimals:    tokenDecimals,
      btcDivisibility:  btcDivisibility != null ? [BigInt(btcDivisibility)] : [],
      solMintAuthority: solMintAuthority ? [solMintAuthority] : [],
      premineAddress:   premineAddress   ? [premineAddress]   : [],
    });
    if ('err' in res) throw new Error(res.err);
    return Number(res.ok);
  }

  /** Currency symbol for a pool's payCurrency variant string. */
  _poolCurrencySymbol(payCurrency) {
    const map = { ICP: 'ICP', ckBTC: 'ckBTC', ckETH: 'ckETH', ckSOL: 'ckSOL' };
    return map[payCurrency] ?? 'ICP';
  }

  // _getLedgerId is defined earlier in this class (the full SNS token map).

  /** Approve Zenlaunch to spend amountE8s of the pool's payment currency, then buy. */
  async approveAndBuyFairLaunch(pool, amountE8s) {
    await this._ensureReady();
    // Accept either a pool object or a raw poolId (backward compat)
    const poolId   = typeof pool === 'object' ? pool.id : pool;
    const currency = typeof pool === 'object' ? this._poolCurrencySymbol(pool.payCurrency) : 'ICP';
    const approveRes = await this.approveSpend(currency, IDS.zenlaunch, amountE8s);
    if ('Err' in approveRes) throw new Error(`${currency} approval failed: ` + JSON.stringify(approveRes.Err));
    const res = await this.zenlaunch.buyFairLaunch(BigInt(poolId), BigInt(amountE8s));
    if ('err' in res) throw new Error(res.err);
    return Number(res.ok); // tokens received
  }

  /** Call Zenlaunch to deploy the token on-chain and mark pool as graduated. */
  async graduateFairLaunch(poolId) {
    await this._ensureReady();
    const res = await this.zenlaunch.graduateFairLaunch(BigInt(poolId));
    if ('err' in res) throw new Error(res.err);
    return res.ok;
  }

  /** Sell tokens back to the bonding curve. Returns ICP (or other currency) refund in e8s. */
  async sellFairLaunch(pool, tokenAmount) {
    await this._ensureReady();
    const poolId = typeof pool === 'object' ? pool.id : pool;
    const res = await this.zenlaunch.sellFairLaunch(BigInt(poolId), BigInt(tokenAmount));
    if ('err' in res) throw new Error(res.err);
    return Number(res.ok); // refund in pay currency e8s
  }

  /** Get the caller's token position in a pool. Returns { tokensHeld, totalCostE8s } or null. */
  async getBuyerPosition(poolId) {
    await this._ensureReady();
    const opt = await this.zenlaunch.getBuyerPosition(BigInt(poolId));
    if (!opt || !opt.length) return null;
    return { tokensHeld: Number(opt[0].tokensHeld), totalCostE8s: Number(opt[0].totalCostE8s) };
  }

  /**
   * Return a JSON array of ERC-721 token IDs owned by the given ICP principal
   * on the specified contract (calls canister-side eth_call via threshold ECDSA).
   * @param {string} principalText - ICP principal as text
   * @param {string} contractAddr  - ERC-721 contract address ("0x…")
   * @returns {Promise<number[]>}
   */
  async getEthNftsForUser(principalText, contractAddr) {
    await this._ensureReady();
    const res = await this.chainFusion.get_eth_nfts_for_user(principalText, contractAddr);
    if ('Err' in res) throw new Error(JSON.stringify(res.Err));
    return JSON.parse(res.Ok);
  }

  /**
   * Transfer an SPL NFT from the seller's ICP-derived Solana address directly to the buyer.
   * Unlike transferSplForBuyer (escrow→buyer), this uses the seller's own threshold Schnorr key.
   * @param {string} sellerPrincipal - seller ICP principal as text
   * @param {string} buyerSolAddr    - buyer Solana address (base58)
   * @param {string} mintAddr        - NFT mint address (base58)
   * @returns {Promise<string>} Solana transaction signature
   */
  async transferSolNftDirect(sellerPrincipal, buyerSolAddr, mintAddr) {
    await this._ensureReady();
    const res = await this.chainFusion.transfer_sol_nft_direct(sellerPrincipal, buyerSolAddr, mintAddr);
    if ('Err' in res) throw new Error(JSON.stringify(res.Err));
    return res.Ok;
  }

  // ─── Custom Token Registry ────────────────────────────────────────────────

  /** Add (or update) a custom token for the calling user.
   *  @param {'ICP'|'ERC20'|'SPL'|'BRC20'|'RUNE'} chain
   *  @param {string} tokenId  canister ID / 0x contract / base58 mint / ticker / rune name
   */
  async addCustomToken({ chain, tokenId, name, symbol, decimals = 8, logoUrl = '' }) {
    await this._ensureReady();
    const res = await this.chainFusion.add_custom_token(chain, tokenId, name, symbol, decimals, logoUrl);
    if (res && 'Err' in res) throw new Error(JSON.stringify(res.Err));
  }

  /** Get all custom tokens for the calling user. */
  async getCustomTokens() {
    await this._ensureReady();
    const res = await this.chainFusion.get_custom_tokens();
    if ('Ok' in res) return res.Ok;
    throw new Error('get_custom_tokens failed: ' + JSON.stringify(res.Err));
  }

  /** Remove a custom token by chain + tokenId. */
  async removeCustomToken(chain, tokenId) {
    await this._ensureReady();
    const res = await this.chainFusion.remove_custom_token(chain, tokenId);
    if (res && 'Err' in res) throw new Error(JSON.stringify(res.Err));
  }

  // ─── Token Metadata Fetchers ──────────────────────────────────────────────

  /** Fetch ERC-20 name / symbol / decimals from an Ethereum contract.
   *  @param {string} contract  "0x..." Ethereum contract address
   *  @returns {{ name, symbol, decimals, logo_url: string|null }}
   */
  async getErc20Metadata(contract) {
    await this._ensureReady();
    const res = await this.chainFusion.get_erc20_metadata(contract);
    if ('Ok' in res) {
      const m = res.Ok;
      return { name: m.name, symbol: m.symbol, decimals: m.decimals, logo_url: m.logo_url[0] ?? null };
    }
    throw new Error('get_erc20_metadata failed: ' + JSON.stringify(res.Err));
  }

  /** Fetch SPL token name / symbol / decimals / image via Solana DAS API.
   *  @param {string} mint  Base-58 SPL mint address
   *  @returns {{ name, symbol, decimals, logo_url: string|null }}
   */
  async getSplMetadata(mint) {
    await this._ensureReady();
    const res = await this.chainFusion.get_spl_metadata(mint);
    if ('Ok' in res) {
      const m = res.Ok;
      return { name: m.name, symbol: m.symbol, decimals: m.decimals, logo_url: m.logo_url[0] ?? null };
    }
    throw new Error('get_spl_metadata failed: ' + JSON.stringify(res.Err));
  }

  /** Fetch Rune name / symbol / divisibility from the Hiro Ordinals API.
   *  @param {string} runeId  Spaced name (e.g. "UNCOMMON•GOODS") or "block:tx" index
   *  @returns {{ name, symbol, decimals, logo_url: null }}
   */
  async getRuneMetadata(runeId) {
    await this._ensureReady();
    const res = await this.chainFusion.get_rune_metadata(runeId);
    if ('Ok' in res) {
      const m = res.Ok;
      return { name: m.name, symbol: m.symbol, decimals: m.decimals, logo_url: m.logo_url[0] ?? null };
    }
    throw new Error('get_rune_metadata failed: ' + JSON.stringify(res.Err));
  }

  // ─── ERC-20 Token Send ────────────────────────────────────────────────────

  /** Transfer ERC-20 tokens from the caller's ICP-derived Ethereum address.
   *  @param {string} contractAddr  ERC-20 contract address (0x...)
   *  @param {string} toAddr        Recipient Ethereum address (0x...)
   *  @param {string} amountWei     Amount in wei as decimal string
   *  @param {number} gasPriceGwei  Gas price override (0 = 20 Gwei default)
   */
  async sendErc20(contractAddr, toAddr, amountWei, gasPriceGwei = 0) {
    await this._ensureReady();
    const res = await this.chainFusion.send_erc20(contractAddr, toAddr, String(amountWei), BigInt(gasPriceGwei));
    if ('Ok' in res) return res.Ok;
    throw new Error('send_erc20 failed: ' + JSON.stringify(res.Err));
  }

  // ─── SPL Token Send ───────────────────────────────────────────────────────

  /** Transfer SPL tokens from the caller's ICP-derived Solana address.
   *  @param {string} mintAddr    Token mint address (base58)
   *  @param {string} toSolAddr   Recipient Solana address (base58)
   *  @param {bigint|number} amount  Raw token units
   */
  async sendSplToken(mintAddr, toSolAddr, amount) {
    await this._ensureReady();
    const res = await this.chainFusion.send_spl_token(mintAddr, toSolAddr, BigInt(amount));
    if ('Ok' in res) return res.Ok;
    throw new Error('send_spl_token failed: ' + JSON.stringify(res.Err));
  }

  // ─── Rune Transfer ────────────────────────────────────────────────────────

  /** Transfer Runes from the caller's ICP-derived Bitcoin wallet.
   *  @param {string}        runeId      "<block>:<tx>" e.g. "840000:1"
   *  @param {bigint|number} amount      Raw rune units
   *  @param {string}        destBtcAddr Recipient Bitcoin address
   *  @param {number}        feeRate     sat/vB (0 = auto-detect)
   */
  async transferRune(runeId, amount, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    const res = await this.chainFusion.transfer_rune(runeId, BigInt(amount), destBtcAddr, BigInt(feeRate));
    if ('Ok' in res) return res.Ok;
    throw new Error('transfer_rune failed: ' + JSON.stringify(res.Err));
  }

  // ─── Ordinal Send ─────────────────────────────────────────────────────────

  /** Transfer an Ordinal inscription from the caller's ICP-derived BTC wallet.
   *  @param {string} inscriptionId  e.g. "abc123...i0" from InscriptionRecord
   *  @param {string} destBtcAddr    Recipient Bitcoin address
   *  @param {number} feeRate        sat/vB (0 = auto-detect)
   */
  async transferOrdinalWallet(inscriptionId, destBtcAddr, feeRate = 0) {
    await this._ensureReady();
    const res = await this.chainFusion.transfer_ordinal_wallet(inscriptionId, destBtcAddr, BigInt(feeRate));
    if ('Ok' in res) return res.Ok;
    throw new Error('transfer_ordinal_wallet failed: ' + JSON.stringify(res.Err));
  }

  // Execute a pre-built EVM contract call (e.g. 1inch swap) via chain fusion.
  // contractAddr: "0x…" address of the contract/router
  // calldataHex:  "0x…" encoded calldata returned by 1inch /swap
  // valueWei:     ETH value as decimal string (usually "0" for token swaps)
  // gasLimit:     gas limit (0 = canister default 300 000)
  // gasPriceGwei: gas price in gwei (0 = canister default 20)
  async executeEvmContractCall(contractAddr, calldataHex, valueWei = '0', gasLimit = 0, gasPriceGwei = 0) {
    await this._ensureReady();
    const res = await this.chainFusion.execute_evm_contract_call(
      contractAddr, calldataHex, valueWei, BigInt(gasLimit), BigInt(gasPriceGwei),
    );
    if ('Ok' in res) return res.Ok; // tx hash
    throw new Error('execute_evm_contract_call failed: ' + JSON.stringify(res.Err));
  }

  // Sign and broadcast a Jupiter versioned transaction returned by /v6/swap.
  // swapTxBase64: base64-encoded versioned transaction string from Jupiter API.
  async executeJupiterSwap(swapTxBase64) {
    await this._ensureReady();
    const res = await this.chainFusion.execute_jupiter_swap(swapTxBase64);
    if ('Ok' in res) return res.Ok; // transaction signature
    throw new Error('execute_jupiter_swap failed: ' + JSON.stringify(res.Err));
  }
}

export const ccService = new CCService();
export default ccService;
