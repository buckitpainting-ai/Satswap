import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export type BuyResult = { 'ok' : Trade } |
  { 'err' : string };
export type CreateResult = { 'ok' : TokenRecord } |
  { 'err' : string };
export interface CreatorSettings {
  'locked' : boolean,
  'transferFeeBps' : bigint,
  'sellFeeBps' : bigint,
  'feeRecipient' : Principal,
  'buyFeeBps' : bigint,
}
export type DelistResult = { 'ok' : bigint } |
  { 'err' : string };
export interface FeeQuote {
  'usdCents' : bigint,
  'validForSecs' : bigint,
  'paymentToken' : PaymentToken,
  'amount' : bigint,
}
export interface HttpHeader { 'value' : string, 'name' : string }
export interface HttpResponse {
  'status' : bigint,
  'body' : Uint8Array | number[],
  'headers' : Array<HttpHeader>,
}
export type ListResult = { 'ok' : Listing } |
  { 'err' : string };
export interface Listing {
  'id' : bigint,
  'pricePerUnitE8s' : bigint,
  'active' : boolean,
  'tokenId' : bigint,
  'tokensRemaining' : bigint,
  'tokenLedger' : Principal,
  'listedAt' : bigint,
  'tradeCount' : bigint,
  'seller' : Principal,
  'tokensDeposited' : bigint,
  'totalIcpRaised' : bigint,
}
export type PaymentToken = { 'ICP' : null } |
  { 'POLY' : null } |
  { 'ckBTC' : null } |
  { 'ckETH' : null } |
  { 'ckSOL' : null } |
  { 'ckUSDC' : null } |
  { 'NEXUS_STABLE' : null } |
  { 'SYNAPSES' : null } |
  { 'NEXUS_AI' : null };
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_2 = { 'ok' : bigint } |
  { 'err' : string };
export type Result_3 = { 'ok' : string } |
  { 'err' : string };
export type Result_4 = { 'ok' : Principal } |
  { 'err' : string };
export interface SupportTicket {
  'id' : bigint,
  'status' : TicketStatus,
  'tokenId' : [] | [bigint],
  'subject' : string,
  'createdAt' : bigint,
  'message' : string,
  'caller' : Principal,
  'adminNotes' : string,
}
export type TicketStatus = { 'Open' : null } |
  { 'InProgress' : null } |
  { 'Resolved' : null };
export type Tier = { 'Starter' : null } |
  { 'Premium' : null } |
  { 'Standard' : null };
export interface TokenMeta {
  'decimals' : number,
  'websiteUrl' : string,
  'telegramLink' : string,
  'name' : string,
  'description' : string,
  'totalSupply' : bigint,
  'discordLink' : string,
  'logoUrl' : string,
  'twitterHandle' : string,
  'symbol' : string,
}
export interface TokenRecord {
  'id' : bigint,
  'solMintAddress' : string,
  'paymentAmountRaw' : bigint,
  'meta' : TokenMeta,
  'createdAt' : bigint,
  'tier' : Tier,
  'icpCanisterId' : [] | [Principal],
  'creatorPrincipal' : Principal,
  'paymentToken' : PaymentToken,
  'zenswapListed' : boolean,
}
export interface Trade {
  'id' : bigint,
  'platformFee' : bigint,
  'listingId' : bigint,
  'icpPaid' : bigint,
  'tokenAmount' : bigint,
  'timestamp' : bigint,
  'buyer' : Principal,
}
export interface TransformArgs {
  'context' : Uint8Array | number[],
  'response' : HttpResponse,
}
export interface _SERVICE {
  'addZenswapListing' : ActorMethod<[bigint, PaymentToken], Result>,
  'adminCreateToken' : ActorMethod<
    [Principal, TokenMeta, Tier, [] | [string]],
    CreateResult
  >,
  'adminCreateTokenMetadata' : ActorMethod<
    [string, string, string, string, string],
    Result_3
  >,
  'adminFinalizeLedger' : ActorMethod<[bigint, Principal], Result_4>,
  'adminImportToken' : ActorMethod<
    [
      Principal,
      TokenMeta,
      Tier,
      string,
      [] | [Principal],
      PaymentToken,
      bigint,
    ],
    CreateResult
  >,
  'adminInitLedger' : ActorMethod<
    [Principal, string, string, number, string, string],
    Result
  >,
  'adminListTickets' : ActorMethod<[], Array<SupportTicket>>,
  'adminListToken' : ActorMethod<
    [bigint, Principal, bigint, bigint],
    ListResult
  >,
  'adminMintTokens' : ActorMethod<[Principal, Principal, bigint], Result>,
  'adminRetryLedger' : ActorMethod<[bigint], Result_4>,
  'adminSetListingUsdPeg' : ActorMethod<[bigint, bigint], Result>,
  'adminSolMintTo' : ActorMethod<[string, string, string, bigint], Result_3>,
  'adminSolMintToVerbose' : ActorMethod<
    [string, string, string, bigint],
    Result_3
  >,
  'adminUpdateListingPrice' : ActorMethod<[bigint, bigint], Result>,
  'adminUpdateTicket' : ActorMethod<[bigint, TicketStatus, string], Result>,
  'adminUpdateTokenMeta' : ActorMethod<[bigint, TokenMeta], Result>,
  'adminWithdraw' : ActorMethod<[Principal, Principal, bigint], Result_1>,
  'blockHashTransform' : ActorMethod<[TransformArgs], HttpResponse>,
  'bridgeToSolana' : ActorMethod<[bigint, bigint, string, string], Result_3>,
  'buyTokens' : ActorMethod<[bigint, bigint], BuyResult>,
  'createToken' : ActorMethod<
    [TokenMeta, Tier, PaymentToken, [] | [string], [] | [string]],
    CreateResult
  >,
  'delistToken' : ActorMethod<[bigint], DelistResult>,
  'getActiveListings' : ActorMethod<[bigint, bigint], Array<Listing>>,
  'getAllTokens' : ActorMethod<[bigint, bigint], Array<TokenRecord>>,
  'getBuyHistory' : ActorMethod<[Principal, bigint, bigint], Array<Trade>>,
  'getCanisterCycles' : ActorMethod<[Principal], Result_1>,
  'getCreatorSettings' : ActorMethod<[bigint], [] | [CreatorSettings]>,
  'getListing' : ActorMethod<[bigint], [] | [Listing]>,
  'getListingFeeQuote' : ActorMethod<[bigint, bigint, number], bigint>,
  'getListingUsdPeg' : ActorMethod<[bigint], [] | [bigint]>,
  'getListingsByToken' : ActorMethod<[bigint], Array<Listing>>,
  'getMarketplaceStats' : ActorMethod<
    [],
    {
      'totalTrades' : bigint,
      'totalIcpVolume' : bigint,
      'activeListings' : bigint,
      'totalListings' : bigint,
    }
  >,
  'getMyTickets' : ActorMethod<[], Array<SupportTicket>>,
  'getPlatformSolanaAddress' : ActorMethod<[], Result_3>,
  'getStats' : ActorMethod<
    [],
    {
      'standardCount' : bigint,
      'splTemplateSet' : boolean,
      'totalTokens' : bigint,
      'totalListings' : bigint,
      'starterCount' : bigint,
      'premiumCount' : bigint,
      'cyclesBalance' : bigint,
    }
  >,
  'getToken' : ActorMethod<[bigint], [] | [TokenRecord]>,
  'getTradeHistory' : ActorMethod<[bigint, bigint, bigint], Array<Trade>>,
  'getTrendingListings' : ActorMethod<[bigint], Array<Listing>>,
  'getUserTokens' : ActorMethod<[Principal], Array<TokenRecord>>,
  'httpTransform' : ActorMethod<[TransformArgs], HttpResponse>,
  'listTokenForSale' : ActorMethod<[bigint, bigint, bigint], ListResult>,
  'passthruTransform' : ActorMethod<[TransformArgs], HttpResponse>,
  'previewMintAddress' : ActorMethod<[Principal, bigint], Result_3>,
  'quoteAllTokens' : ActorMethod<[Tier], Array<FeeQuote>>,
  'quoteFee' : ActorMethod<[Tier, PaymentToken], FeeQuote>,
  'refreshSolanaBlockhash' : ActorMethod<[], Result_3>,
  'refreshXdrRate' : ActorMethod<[], Result_2>,
  'sendTxTransform' : ActorMethod<[TransformArgs], HttpResponse>,
  'setManualBlockhash' : ActorMethod<[string], Result>,
  'setPrices' : ActorMethod<[Array<[string, bigint]>], Result>,
  'setSplTemplateWasm' : ActorMethod<[Uint8Array | number[]], Result>,
  'submitSupportTicket' : ActorMethod<
    [string, string, [] | [bigint]],
    Result_1
  >,
  'topUpCanister' : ActorMethod<[Principal, bigint], Result_1>,
  'updateTokenSettings' : ActorMethod<[bigint, CreatorSettings], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
