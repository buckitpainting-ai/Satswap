export const idlFactory = ({ IDL }) => {
  const ChainType = IDL.Variant({
    'ICP': IDL.Null,
    'Ethereum': IDL.Null,
    'Solana': IDL.Null,
  });
  const SwapQuote = IDL.Record({
    'dex': IDL.Text,
    'priceImpact': IDL.Float64,
    'estimatedGas': IDL.Nat,
    'amountOut': IDL.Nat,
    'route': IDL.Vec(IDL.Text),
  });
  const Result_6 = IDL.Variant({ 'ok': SwapQuote, 'err': IDL.Text });
  const SwapResult = IDL.Record({
    'fee': IDL.Nat,
    'txId': IDL.Nat,
    'amountIn': IDL.Nat,
    'amountOut': IDL.Nat,
    'route': IDL.Vec(IDL.Text),
  });
  const Result_13 = IDL.Variant({ 'ok': SwapResult, 'err': IDL.Text });
  const Result = IDL.Variant({ 'ok': IDL.Nat, 'err': IDL.Text });
  const Result_1 = IDL.Variant({ 'ok': IDL.Text, 'err': IDL.Text });
  const TokenInfo = IDL.Record({
    'fee': IDL.Nat,
    'principal': IDL.Principal,
    'decimals': IDL.Nat8,
    'metadata': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'name': IDL.Text,
    'lastUpdated': IDL.Int,
    'totalSupply': IDL.Nat,
    'allowanceSupported': IDL.Bool,
    'logoUrl': IDL.Opt(IDL.Text),
    'isVerified': IDL.Bool,
    'standard': IDL.Text,
    'symbol': IDL.Text,
  });
  const Result_16 = IDL.Variant({ 'ok': TokenInfo, 'err': IDL.Text });
  const Result_2 = IDL.Variant({ 'ok': IDL.Vec(TokenInfo), 'err': IDL.Text });
  const CrossChainTokenInfo = IDL.Record({
    'fee': IDL.Nat,
    'decimals': IDL.Nat8,
    'icpWrappedPrincipal': IDL.Opt(IDL.Principal),
    'marketCap': IDL.Opt(IDL.Nat),
    'tokenStandard': IDL.Text,
    'metadata': IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'chain': ChainType,
    'name': IDL.Text,
    'lastUpdated': IDL.Int,
    'nativeAddress': IDL.Text,
    'volume24h': IDL.Opt(IDL.Nat),
    'totalSupply': IDL.Nat,
    'isActive': IDL.Bool,
    'bridgeSupported': IDL.Bool,
    'logoUrl': IDL.Opt(IDL.Text),
    'isVerified': IDL.Bool,
    'symbol': IDL.Text,
    'liquidityPools': IDL.Vec(IDL.Text),
  });
  const Result_17 = IDL.Variant({ 'ok': CrossChainTokenInfo, 'err': IDL.Text });
  const Result_3 = IDL.Variant({ 'ok': IDL.Vec(CrossChainTokenInfo), 'err': IDL.Text });
  const Result_11 = IDL.Variant({
    'ok': IDL.Record({
      'bestQuote': SwapQuote,
      'savingsPercent': IDL.Float64,
      'allQuotes': IDL.Vec(SwapQuote),
    }),
    'err': IDL.Text,
  });
  const Result_8 = IDL.Variant({
    'ok': IDL.Record({
      'ckbtcToTreasury': IDL.Nat,
      'expectedPoly': IDL.Nat,
    }),
    'err': IDL.Text,
  });
  const Result_15 = IDL.Variant({
    'ok': IDL.Record({
      'polyReceived': IDL.Nat,
      'txId': IDL.Nat,
      'message': IDL.Text,
      'ckbtcToTreasury': IDL.Nat,
    }),
    'err': IDL.Text,
  });

  return IDL.Service({
    'getICPSwapQuote':        IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_6], []),
    'executeSwap':            IDL.Func([IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Principal)], [Result_13], []),
    'getSwapEstimate':        IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result], ['query']),
    'getSwapEstimateWithIndexer': IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result], []),
    'getBestQuoteFromAllDEXs': IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_11], []),
    'getKongSwapQuote':       IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_6], []),
    'getSonicQuote':          IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_6], []),
    'get1inchQuote':          IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_6], []),
    'getPrice':               IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getTokenPrice':          IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'getSupportedTokens':     IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    'getAllSupportedDexs':     IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'getAvailableTokensFromIndexer': IDL.Func([], [Result_2], []),
    'addCustomTokenViaIndexer': IDL.Func([IDL.Principal], [Result_16], []),
    'getAllCrossChainTokens':  IDL.Func([], [Result_3], []),
    'addCustomCrossChainToken': IDL.Func([ChainType, IDL.Text], [Result_17], []),
    'getPolyQuote':           IDL.Func([IDL.Principal, IDL.Nat], [Result_8], []),
    'buyPolyHere':            IDL.Func([IDL.Principal, IDL.Nat, IDL.Nat], [Result_15], []),
    'getFeeBalance':          IDL.Func([], [IDL.Nat], ['query']),
    'enhancedCrossChainSwap': IDL.Func([ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat], [Result_1], []),
    'getCrossChainSwapStatus': IDL.Func([IDL.Text], [Result_1], []),
    'getUserBalances':        IDL.Func([], [IDL.Record({ 'icpBalance': IDL.Nat, 'wlfiBalance': IDL.Nat })], ['query']),
    'depositToken':           IDL.Func([IDL.Text, IDL.Nat], [Result], []),
    'withdrawToken':          IDL.Func([IDL.Text, IDL.Nat], [Result], []),
    'swapFromInternalBalance': IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_13], []),
  });
};

export const init = ({ IDL }) => [];
