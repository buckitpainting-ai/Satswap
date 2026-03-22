export const idlFactory = ({ IDL }) => {
  const PaymentToken = IDL.Variant({
    'ICP' : IDL.Null,
    'POLY' : IDL.Null,
    'ckBTC' : IDL.Null,
    'ckETH' : IDL.Null,
    'ckSOL' : IDL.Null,
    'ckUSDC' : IDL.Null,
    'NEXUS_STABLE' : IDL.Null,
    'SYNAPSES' : IDL.Null,
    'NEXUS_AI' : IDL.Null,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const TokenMeta = IDL.Record({
    'decimals' : IDL.Nat8,
    'websiteUrl' : IDL.Text,
    'telegramLink' : IDL.Text,
    'name' : IDL.Text,
    'description' : IDL.Text,
    'totalSupply' : IDL.Nat,
    'discordLink' : IDL.Text,
    'logoUrl' : IDL.Text,
    'twitterHandle' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const Tier = IDL.Variant({
    'Starter' : IDL.Null,
    'Premium' : IDL.Null,
    'Standard' : IDL.Null,
  });
  const TokenRecord = IDL.Record({
    'id' : IDL.Nat,
    'solMintAddress' : IDL.Text,
    'paymentAmountRaw' : IDL.Nat,
    'meta' : TokenMeta,
    'createdAt' : IDL.Int,
    'tier' : Tier,
    'icpCanisterId' : IDL.Opt(IDL.Principal),
    'creatorPrincipal' : IDL.Principal,
    'paymentToken' : PaymentToken,
    'zenswapListed' : IDL.Bool,
  });
  const CreateResult = IDL.Variant({ 'ok' : TokenRecord, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_4 = IDL.Variant({ 'ok' : IDL.Principal, 'err' : IDL.Text });
  const TicketStatus = IDL.Variant({
    'Open' : IDL.Null,
    'InProgress' : IDL.Null,
    'Resolved' : IDL.Null,
  });
  const SupportTicket = IDL.Record({
    'id' : IDL.Nat,
    'status' : TicketStatus,
    'tokenId' : IDL.Opt(IDL.Nat),
    'subject' : IDL.Text,
    'createdAt' : IDL.Int,
    'message' : IDL.Text,
    'caller' : IDL.Principal,
    'adminNotes' : IDL.Text,
  });
  const Listing = IDL.Record({
    'id' : IDL.Nat,
    'pricePerUnitE8s' : IDL.Nat,
    'active' : IDL.Bool,
    'tokenId' : IDL.Nat,
    'tokensRemaining' : IDL.Nat,
    'tokenLedger' : IDL.Principal,
    'listedAt' : IDL.Int,
    'tradeCount' : IDL.Nat,
    'seller' : IDL.Principal,
    'tokensDeposited' : IDL.Nat,
    'totalIcpRaised' : IDL.Nat,
  });
  const ListResult = IDL.Variant({ 'ok' : Listing, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const HttpHeader = IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text });
  const HttpResponse = IDL.Record({
    'status' : IDL.Nat,
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(HttpHeader),
  });
  const TransformArgs = IDL.Record({
    'context' : IDL.Vec(IDL.Nat8),
    'response' : HttpResponse,
  });
  const Trade = IDL.Record({
    'id' : IDL.Nat,
    'platformFee' : IDL.Nat,
    'listingId' : IDL.Nat,
    'icpPaid' : IDL.Nat,
    'tokenAmount' : IDL.Nat,
    'timestamp' : IDL.Int,
    'buyer' : IDL.Principal,
  });
  const BuyResult = IDL.Variant({ 'ok' : Trade, 'err' : IDL.Text });
  const DelistResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const CreatorSettings = IDL.Record({
    'locked' : IDL.Bool,
    'transferFeeBps' : IDL.Nat,
    'sellFeeBps' : IDL.Nat,
    'feeRecipient' : IDL.Principal,
    'buyFeeBps' : IDL.Nat,
  });
  const FeeQuote = IDL.Record({
    'usdCents' : IDL.Nat,
    'validForSecs' : IDL.Nat,
    'paymentToken' : PaymentToken,
    'amount' : IDL.Nat,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat64, 'err' : IDL.Text });
  return IDL.Service({
    'addZenswapListing' : IDL.Func([IDL.Nat, PaymentToken], [Result], []),
    'adminCreateToken' : IDL.Func(
        [IDL.Principal, TokenMeta, Tier, IDL.Opt(IDL.Text)],
        [CreateResult],
        [],
      ),
    'adminCreateTokenMetadata' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [Result_3],
        [],
      ),
    'adminFinalizeLedger' : IDL.Func([IDL.Nat, IDL.Principal], [Result_4], []),
    'adminImportToken' : IDL.Func(
        [
          IDL.Principal,
          TokenMeta,
          Tier,
          IDL.Text,
          IDL.Opt(IDL.Principal),
          PaymentToken,
          IDL.Nat,
        ],
        [CreateResult],
        [],
      ),
    'adminInitLedger' : IDL.Func(
        [IDL.Principal, IDL.Text, IDL.Text, IDL.Nat8, IDL.Text, IDL.Text],
        [Result],
        [],
      ),
    'adminListTickets' : IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
    'adminListToken' : IDL.Func(
        [IDL.Nat, IDL.Principal, IDL.Nat, IDL.Nat],
        [ListResult],
        [],
      ),
    'adminMintTokens' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result],
        [],
      ),
    'adminRetryLedger' : IDL.Func([IDL.Nat], [Result_4], []),
    'adminSetListingUsdPeg' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'adminSolMintTo' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat64],
        [Result_3],
        [],
      ),
    'adminSolMintToVerbose' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat64],
        [Result_3],
        [],
      ),
    'adminUpdateListingPrice' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'adminUpdateTicket' : IDL.Func(
        [IDL.Nat, TicketStatus, IDL.Text],
        [Result],
        [],
      ),
    'adminUpdateTokenMeta' : IDL.Func([IDL.Nat, TokenMeta], [Result], []),
    'adminWithdraw' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result_1],
        [],
      ),
    'blockHashTransform' : IDL.Func([TransformArgs], [HttpResponse], ['query']),
    'bridgeToSolana' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Text, IDL.Text],
        [Result_3],
        [],
      ),
    'buyTokens' : IDL.Func([IDL.Nat, IDL.Nat], [BuyResult], []),
    'createToken' : IDL.Func(
        [TokenMeta, Tier, PaymentToken, IDL.Opt(IDL.Text), IDL.Opt(IDL.Text)],
        [CreateResult],
        [],
      ),
    'delistToken' : IDL.Func([IDL.Nat], [DelistResult], []),
    'getActiveListings' : IDL.Func(
        [IDL.Nat, IDL.Nat],
        [IDL.Vec(Listing)],
        ['query'],
      ),
    'getAllTokens' : IDL.Func(
        [IDL.Nat, IDL.Nat],
        [IDL.Vec(TokenRecord)],
        ['query'],
      ),
    'getBuyHistory' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat],
        [IDL.Vec(Trade)],
        ['query'],
      ),
    'getCanisterCycles' : IDL.Func([IDL.Principal], [Result_1], []),
    'getCreatorSettings' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(CreatorSettings)],
        ['query'],
      ),
    'getListing' : IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
    'getListingFeeQuote' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Nat8],
        [IDL.Nat],
        ['query'],
      ),
    'getListingUsdPeg' : IDL.Func([IDL.Nat], [IDL.Opt(IDL.Nat)], ['query']),
    'getListingsByToken' : IDL.Func([IDL.Nat], [IDL.Vec(Listing)], ['query']),
    'getMarketplaceStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalTrades' : IDL.Nat,
            'totalIcpVolume' : IDL.Nat,
            'activeListings' : IDL.Nat,
            'totalListings' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getMyTickets' : IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
    'getPlatformSolanaAddress' : IDL.Func([], [Result_3], []),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'standardCount' : IDL.Nat,
            'splTemplateSet' : IDL.Bool,
            'totalTokens' : IDL.Nat,
            'totalListings' : IDL.Nat,
            'starterCount' : IDL.Nat,
            'premiumCount' : IDL.Nat,
            'cyclesBalance' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getToken' : IDL.Func([IDL.Nat], [IDL.Opt(TokenRecord)], ['query']),
    'getTradeHistory' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Nat],
        [IDL.Vec(Trade)],
        ['query'],
      ),
    'getTrendingListings' : IDL.Func([IDL.Nat], [IDL.Vec(Listing)], ['query']),
    'getUserTokens' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(TokenRecord)],
        ['query'],
      ),
    'httpTransform' : IDL.Func([TransformArgs], [HttpResponse], ['query']),
    'listTokenForSale' : IDL.Func(
        [IDL.Nat, IDL.Nat, IDL.Nat],
        [ListResult],
        [],
      ),
    'passthruTransform' : IDL.Func([TransformArgs], [HttpResponse], ['query']),
    'previewMintAddress' : IDL.Func([IDL.Principal, IDL.Nat], [Result_3], []),
    'quoteAllTokens' : IDL.Func([Tier], [IDL.Vec(FeeQuote)], ['query']),
    'quoteFee' : IDL.Func([Tier, PaymentToken], [FeeQuote], ['query']),
    'refreshSolanaBlockhash' : IDL.Func([], [Result_3], []),
    'refreshXdrRate' : IDL.Func([], [Result_2], []),
    'sendTxTransform' : IDL.Func([TransformArgs], [HttpResponse], ['query']),
    'setManualBlockhash' : IDL.Func([IDL.Text], [Result], []),
    'setPrices' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat))],
        [Result],
        [],
      ),
    'setSplTemplateWasm' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'submitSupportTicket' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Opt(IDL.Nat)],
        [Result_1],
        [],
      ),
    'topUpCanister' : IDL.Func([IDL.Principal, IDL.Nat], [Result_1], []),
    'updateTokenSettings' : IDL.Func([IDL.Nat, CreatorSettings], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
