/**
 * Canister Creations — Marketplace Service
 * Connects the frontend to all 7 cc_* canisters on IC mainnet.
 *
 * All signatures match the deployed canister interfaces exactly.
 */
import { Actor, HttpAgent } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';

// ─── Canister IDs (mainnet) ──────────────────────────────────────────────────
const IDS = {
  marketplace:  'y5muf-hyaaa-aaaan-q46ra-cai',
  collection:   'ytozn-4iaaa-aaaan-q46qa-cai',
  asset:        '5iuf4-2yaaa-aaaan-q46pa-cai',
  paymentHub:   'yup7z-rqaaa-aaaan-q46qq-cai',
  creationToken:'5bxoa-mqaaa-aaaan-q46oq-cai',
  btcIndexer:   '5pvdi-xaaaa-aaaan-q46pq-cai',
  execNft:      'yilfi-gqaaa-aaaan-q46sq-cai',
};

// ─── IDL factories ────────────────────────────────────────────────────────────

const accountType = (IDL) => IDL.Record({
  owner:      IDL.Principal,
  subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
});

const marketplaceIDL = ({ IDL }) => {
  const NftStandard = IDL.Variant({
    ICRC7:      IDL.Null,
    Ordinal:    IDL.Null,
    Rune:       IDL.Null,
    BRC20:      IDL.Null,
    BRC20V2:    IDL.Null,
    Alkane:     IDL.Null,
    Atomical:   IDL.Null,
    Stamp:      IDL.Null,
    SolanaSPL:  IDL.Null,
    ERC721:     IDL.Null,
    ERC1155:    IDL.Null,
    Executable: IDL.Null,
    PolyArt:    IDL.Null,
  });
  const ListingStatus = IDL.Variant({
    Active:    IDL.Null,
    Sold:      IDL.Null,
    Cancelled: IDL.Null,
    Expired:   IDL.Null,
  });
  const Listing = IDL.Record({
    id:           IDL.Nat,
    seller:       IDL.Principal,
    nftStandard:  NftStandard,
    collectionId: IDL.Text,
    tokenId:      IDL.Text,
    price:        IDL.Nat,
    currency:     IDL.Text,
    royaltyBps:   IDL.Nat,
    creatorAddr:  IDL.Principal,
    status:       ListingStatus,
    listedAt:     IDL.Int,
    expiresAt:    IDL.Opt(IDL.Int),
  });
  const Error = IDL.Variant({
    Unauthorized:    IDL.Null,
    NotFound:        IDL.Null,
    AlreadyExists:   IDL.Null,
    InvalidInput:    IDL.Text,
    InsufficientFunds: IDL.Null,
    Paused:          IDL.Null,
    InternalError:   IDL.Text,
    InvalidPrice:    IDL.Null,
    InvalidCurrency: IDL.Null,
    InvalidStandard: IDL.Null,
    AuctionEnded:    IDL.Null,
    NotActive:       IDL.Null,
  });
  const Result    = IDL.Variant({ ok: IDL.Null, err: Error });
  const NatResult = IDL.Variant({ ok: IDL.Nat,  err: Error });
  return IDL.Service({
    // listNFT(nftStandard, collectionId, tokenId, price, currency, royaltyBps, expiresAt?)
    listNFT:         IDL.Func([NftStandard, IDL.Text, IDL.Text, IDL.Nat, IDL.Text, IDL.Nat, IDL.Opt(IDL.Int)], [NatResult], []),
    cancelListing:   IDL.Func([IDL.Nat], [Result], []),
    buyNFT:          IDL.Func([IDL.Nat], [Result], []),
    // makeOffer(listingId, amount, currency, ttlSecs)
    makeOffer:       IDL.Func([IDL.Nat, IDL.Nat, IDL.Text, IDL.Nat], [NatResult], []),
    acceptOffer:     IDL.Func([IDL.Nat], [Result], []),
    placeAuctionBid: IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    settleAuction:   IDL.Func([IDL.Nat], [Result], []),
    // getListings(skip, take, chainFilter?)
    getListings:     IDL.Func([IDL.Nat, IDL.Nat, IDL.Opt(IDL.Text)], [IDL.Vec(Listing)], ['query']),
    getListing:      IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
    totalListings:   IDL.Func([], [IDL.Nat], ['query']),
  });
};

const collectionIDL = ({ IDL }) => {
  const Account = accountType(IDL);
  const MetadataValue = IDL.Variant({
    Text: IDL.Text,
    Nat:  IDL.Nat,
    Int:  IDL.Int,
    Blob: IDL.Vec(IDL.Nat8),
  });
  return IDL.Service({
    icrc7_name:           IDL.Func([], [IDL.Text], ['query']),
    icrc7_symbol:         IDL.Func([], [IDL.Text], ['query']),
    icrc7_total_supply:   IDL.Func([], [IDL.Nat], ['query']),
    icrc7_owner_of:       IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(Account))], ['query']),
    icrc7_tokens_of:      IDL.Func([Account, IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)], [IDL.Vec(IDL.Nat)], ['query']),
    icrc7_token_metadata: IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))))], ['query']),
    icrc7_collection_metadata: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))], ['query']),
  });
};

const creationTokenIDL = ({ IDL }) => {
  const Account = accountType(IDL);
  return IDL.Service({
    icrc1_name:         IDL.Func([], [IDL.Text],  ['query']),
    icrc1_symbol:       IDL.Func([], [IDL.Text],  ['query']),
    icrc1_decimals:     IDL.Func([], [IDL.Nat8],  ['query']),
    icrc1_total_supply: IDL.Func([], [IDL.Nat],   ['query']),
    icrc1_balance_of:   IDL.Func([Account], [IDL.Nat], ['query']),
  });
};

// ─── NftStandard helpers ──────────────────────────────────────────────────────

const STD_LABELS = {
  ICRC7: 'ICRC-7 (ICP)', Ordinal: 'Ordinal', Rune: 'Rune',
  BRC20: 'BRC-20', BRC20V2: 'BRC-2.0', Alkane: 'Alkane',
  Atomical: 'Atomical', Stamp: 'Stamp', SolanaSPL: 'Solana SPL',
  ERC721: 'ERC-721', ERC1155: 'ERC-1155', Executable: 'Executable',
  PolyArt: 'PolyArt',
};

/** Convert string tag to Candid variant object, e.g. 'ICRC7' → { ICRC7: null } */
function stdVariant(tag) {
  return { [tag]: null };
}

/** Extract the string key from a variant object, e.g. { ICRC7: null } → 'ICRC7' */
function variantKey(v) {
  return v ? Object.keys(v)[0] : '?';
}

// ─── Service class ────────────────────────────────────────────────────────────

class CanisterCreationsService {
  constructor() {
    this.agent = null;
    this.marketplace   = null;
    this.collection    = null;
    this.creationToken = null;
    this._initialized  = false;
  }

  async init(identity = null) {
    if (this._initialized) return;
    const isLocal = window.location.origin.includes('localhost');
    this.agent = new HttpAgent({
      host: isLocal ? 'http://localhost:4943' : 'https://ic0.app',
      ...(identity ? { identity } : {}),
    });
    if (isLocal) await this.agent.fetchRootKey();

    this.marketplace = Actor.createActor(marketplaceIDL, {
      agent: this.agent, canisterId: IDS.marketplace,
    });
    this.collection = Actor.createActor(collectionIDL, {
      agent: this.agent, canisterId: IDS.collection,
    });
    this.creationToken = Actor.createActor(creationTokenIDL, {
      agent: this.agent, canisterId: IDS.creationToken,
    });
    this._initialized = true;
  }

  // ── Listings ──────────────────────────────────────────────────────────────

  async getListings(skip = 0, take = 20, chainFilter = null) {
    await this.init();
    const raw = await this.marketplace.getListings(
      BigInt(skip),
      BigInt(take),
      chainFilter ? [chainFilter] : [],
    );
    return raw.map(l => this._normalizeListing(l));
  }

  async getListing(id) {
    await this.init();
    const opt = await this.marketplace.getListing(BigInt(id));
    return opt.length ? this._normalizeListing(opt[0]) : null;
  }

  /**
   * List an NFT for sale.
   * @param {string} nftStandard - e.g. 'ICRC7', 'Ordinal', 'BRC20' …
   * @param {string} collectionId
   * @param {string} tokenId
   * @param {number} priceE8s - price in e8s of the payment token
   * @param {string} currency - 'ICP' | 'ckBTC' | 'ckETH' | 'ckUSDC'
   * @param {number} royaltyBps - creator royalty, max 1500
   * @param {number|null} expiresAtNs - optional expiry nanosecond timestamp
   */
  async listNFT(nftStandard, collectionId, tokenId, priceE8s, currency = 'ICP', royaltyBps = 250, expiresAtNs = null) {
    await this.init();
    return this.marketplace.listNFT(
      stdVariant(nftStandard),
      collectionId,
      tokenId,
      BigInt(priceE8s),
      currency,
      BigInt(royaltyBps),
      expiresAtNs ? [BigInt(expiresAtNs)] : [],
    );
  }

  async buyNFT(listingId) {
    await this.init();
    return this.marketplace.buyNFT(BigInt(listingId));
  }

  /**
   * Make an offer on a listing.
   * @param {number} listingId
   * @param {number} amountE8s
   * @param {string} currency
   * @param {number} ttlSecs - offer time-to-live in seconds
   */
  async makeOffer(listingId, amountE8s, currency = 'ICP', ttlSecs = 86400) {
    await this.init();
    return this.marketplace.makeOffer(
      BigInt(listingId),
      BigInt(amountE8s),
      currency,
      BigInt(ttlSecs),
    );
  }

  async acceptOffer(offerId) {
    await this.init();
    return this.marketplace.acceptOffer(BigInt(offerId));
  }

  async placeAuctionBid(listingId, amountE8s) {
    await this.init();
    return this.marketplace.placeAuctionBid(BigInt(listingId), BigInt(amountE8s));
  }

  async settleAuction(listingId) {
    await this.init();
    return this.marketplace.settleAuction(BigInt(listingId));
  }

  async cancelListing(listingId) {
    await this.init();
    return this.marketplace.cancelListing(BigInt(listingId));
  }

  // ── Collection ────────────────────────────────────────────────────────────

  async getCollectionInfo() {
    await this.init();
    const [name, symbol, supply] = await Promise.all([
      this.collection.icrc7_name(),
      this.collection.icrc7_symbol(),
      this.collection.icrc7_total_supply(),
    ]);
    return { name, symbol, supply: Number(supply) };
  }

  async getTokensByOwner(ownerPrincipal, offset = 0, limit = 50) {
    await this.init();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    return this.collection.icrc7_tokens_of(account, [BigInt(offset)], [BigInt(limit)]);
  }

  async getTokenMetadata(tokenIds) {
    await this.init();
    return this.collection.icrc7_token_metadata(tokenIds.map(BigInt));
  }

  // ── Creation Token ────────────────────────────────────────────────────────

  async getCreationTokenBalance(ownerPrincipal) {
    await this.init();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    const [balance, supply] = await Promise.all([
      this.creationToken.icrc1_balance_of(account),
      this.creationToken.icrc1_total_supply(),
    ]);
    return { balance: Number(balance), totalSupply: Number(supply) };
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  _normalizeListing(l) {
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
      expiresAt:    l.expiresAt.length ? Number(l.expiresAt[0]) : null,
    };
  }

  formatPrice(e8s, decimals = 8) {
    return (Number(e8s) / Math.pow(10, decimals)).toFixed(4);
  }

  canisterIds() { return { ...IDS }; }

  /** All supported NFT standards for dropdowns */
  nftStandards() { return Object.keys(STD_LABELS); }

  /** Human-readable label for a standard tag */
  stdLabel(tag) { return STD_LABELS[tag] ?? tag; }
}

export const ccService = new CanisterCreationsService();
export default ccService;

  subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
});

const listingType = (IDL) => IDL.Record({
  id:           IDL.Nat,
  seller:       IDL.Principal,
  collectionId: IDL.Text,
  tokenId:      IDL.Nat,
  price:        IDL.Nat,
  currency:     IDL.Text,
  kind:         IDL.Text, // "Fixed" | "Auction" | "Offer"
  status:       IDL.Text, // "Active" | "Sold" | "Cancelled"
  createdAt:    IDL.Int,
  expiresAt:    IDL.Opt(IDL.Int),
});

const marketplaceIDL = ({ IDL }) => {
  const Listing = listingType(IDL);
  const Error = IDL.Variant({
    Unauthorized:      IDL.Null,
    NotFound:          IDL.Null,
    AlreadyExists:     IDL.Null,
    InvalidInput:      IDL.Text,
    InsufficientFunds: IDL.Null,
    Paused:            IDL.Null,
    InternalError:     IDL.Text,
  });
  const Result = IDL.Variant({ ok: IDL.Null, err: Error });
  const NatResult = IDL.Variant({ ok: IDL.Nat, err: Error });
  return IDL.Service({
    listNFT:          IDL.Func([IDL.Text, IDL.Nat, IDL.Nat, IDL.Text, IDL.Opt(IDL.Int)], [NatResult], []),
    cancelListing:    IDL.Func([IDL.Nat], [Result], []),
    buyNFT:           IDL.Func([IDL.Nat], [Result], []),
    makeOffer:        IDL.Func([IDL.Text, IDL.Nat, IDL.Nat, IDL.Text, IDL.Opt(IDL.Int)], [NatResult], []),
    acceptOffer:      IDL.Func([IDL.Nat], [Result], []),
    placeAuctionBid:  IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    settleAuction:    IDL.Func([IDL.Nat], [Result], []),
    getListing:       IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
    getListings:      IDL.Func([IDL.Opt(IDL.Text), IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)], [IDL.Vec(Listing)], ['query']),
    totalListings:    IDL.Func([], [IDL.Nat], ['query']),
  });
};

const collectionIDL = ({ IDL }) => {
  const Account = accountType(IDL);
  const MetadataValue = IDL.Variant({
    Text: IDL.Text,
    Nat:  IDL.Nat,
    Int:  IDL.Int,
    Blob: IDL.Vec(IDL.Nat8),
  });
  const NFTMetadata = IDL.Record({
    name:       IDL.Text,
    description:IDL.Text,
    image:      IDL.Text,
    attributes: IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue)),
    royaltyBps: IDL.Nat,
    creator:    IDL.Principal,
    mintedAt:   IDL.Int,
  });
  return IDL.Service({
    icrc7_name:         IDL.Func([], [IDL.Text], ['query']),
    icrc7_symbol:       IDL.Func([], [IDL.Text], ['query']),
    icrc7_total_supply: IDL.Func([], [IDL.Nat], ['query']),
    icrc7_owner_of:     IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(Account))], ['query']),
    icrc7_tokens_of:    IDL.Func([Account, IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)], [IDL.Vec(IDL.Nat)], ['query']),
    icrc7_token_metadata:IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))))], ['query']),
    icrc7_collection_metadata: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))], ['query']),
  });
};

const creationTokenIDL = ({ IDL }) => {
  const Account = accountType(IDL);
  return IDL.Service({
    icrc1_name:          IDL.Func([], [IDL.Text], ['query']),
    icrc1_symbol:        IDL.Func([], [IDL.Text], ['query']),
    icrc1_decimals:      IDL.Func([], [IDL.Nat8], ['query']),
    icrc1_total_supply:  IDL.Func([], [IDL.Nat], ['query']),
    icrc1_balance_of:    IDL.Func([Account], [IDL.Nat], ['query']),
  });
};

// ─── Service class ─────────────────────────────────────────────────────────

class CanisterCreationsService {
  constructor() {
    this.agent = null;
    this.marketplace   = null;
    this.collection    = null;
    this.creationToken = null;
    this._initialized  = false;
  }

  async init(identity = null) {
    if (this._initialized) return;
    const isLocal = window.location.origin.includes('localhost');
    this.agent = new HttpAgent({
      host: isLocal ? 'http://localhost:4943' : 'https://ic0.app',
      ...(identity ? { identity } : {}),
    });
    if (isLocal) await this.agent.fetchRootKey();

    this.marketplace = Actor.createActor(marketplaceIDL, {
      agent:     this.agent,
      canisterId: IDS.marketplace,
    });
    this.collection = Actor.createActor(collectionIDL, {
      agent:     this.agent,
      canisterId: IDS.collection,
    });
    this.creationToken = Actor.createActor(creationTokenIDL, {
      agent:     this.agent,
      canisterId: IDS.creationToken,
    });
    this._initialized = true;
  }

  // ── Listings ─────────────────────────────────────────────────────────────

  async getListings(collectionId = null, offset = 0, limit = 20) {
    await this.init();
    return this.marketplace.getListings(
      collectionId ? [collectionId] : [],
      [offset],
      [limit],
    );
  }

  async getListing(id) {
    await this.init();
    return this.marketplace.getListing(id);
  }

  async listNFT(collectionId, tokenId, price, currency = 'ICP', expiresAt = null) {
    await this.init();
    return this.marketplace.listNFT(collectionId, tokenId, price, currency, expiresAt ? [expiresAt] : []);
  }

  async buyNFT(listingId) {
    await this.init();
    return this.marketplace.buyNFT(listingId);
  }

  async makeOffer(collectionId, tokenId, amount, currency = 'ICP', expiresAt = null) {
    await this.init();
    return this.marketplace.makeOffer(collectionId, tokenId, amount, currency, expiresAt ? [expiresAt] : []);
  }

  async placeAuctionBid(listingId, amount) {
    await this.init();
    return this.marketplace.placeAuctionBid(listingId, amount);
  }

  async cancelListing(listingId) {
    await this.init();
    return this.marketplace.cancelListing(listingId);
  }

  async acceptOffer(offerId) {
    await this.init();
    return this.marketplace.acceptOffer(offerId);
  }

  async settleAuction(listingId) {
    await this.init();
    return this.marketplace.settleAuction(listingId);
  }

  // ── Collection ────────────────────────────────────────────────────────────

  async getCollectionInfo() {
    await this.init();
    const [name, symbol, supply] = await Promise.all([
      this.collection.icrc7_name(),
      this.collection.icrc7_symbol(),
      this.collection.icrc7_total_supply(),
    ]);
    return { name, symbol, supply: Number(supply) };
  }

  async getTokensByOwner(ownerPrincipal, offset = 0, limit = 50) {
    await this.init();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    return this.collection.icrc7_tokens_of(account, [offset], [limit]);
  }

  async getTokenMetadata(tokenIds) {
    await this.init();
    return this.collection.icrc7_token_metadata(tokenIds);
  }

  // ── Creation Token ────────────────────────────────────────────────────────

  async getCreationTokenBalance(ownerPrincipal) {
    await this.init();
    const account = { owner: Principal.fromText(ownerPrincipal), subaccount: [] };
    const [balance, supply] = await Promise.all([
      this.creationToken.icrc1_balance_of(account),
      this.creationToken.icrc1_total_supply(),
    ]);
    return { balance: Number(balance), totalSupply: Number(supply) };
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  formatPrice(raw, decimals = 8) {
    return (Number(raw) / Math.pow(10, decimals)).toFixed(4);
  }

  canisterIds() { return { ...IDS }; }
}

export const ccService = new CanisterCreationsService();
export default ccService;
