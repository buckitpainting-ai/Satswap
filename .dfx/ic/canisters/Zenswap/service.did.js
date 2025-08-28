export const idlFactory = ({ IDL }) => {
  const ChainType = IDL.Variant({
    'ICP' : IDL.Null,
    'Ethereum' : IDL.Null,
    'Solana' : IDL.Null,
  });
  const CrossChainTokenInfo = IDL.Record({
    'fee' : IDL.Nat,
    'decimals' : IDL.Nat8,
    'icpWrappedPrincipal' : IDL.Opt(IDL.Principal),
    'marketCap' : IDL.Opt(IDL.Nat),
    'tokenStandard' : IDL.Text,
    'metadata' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'chain' : ChainType,
    'name' : IDL.Text,
    'lastUpdated' : IDL.Int,
    'nativeAddress' : IDL.Text,
    'volume24h' : IDL.Opt(IDL.Nat),
    'totalSupply' : IDL.Nat,
    'isActive' : IDL.Bool,
    'bridgeSupported' : IDL.Bool,
    'logoUrl' : IDL.Opt(IDL.Text),
    'isVerified' : IDL.Bool,
    'symbol' : IDL.Text,
    'liquidityPools' : IDL.Vec(IDL.Text),
  });
  const Result_9 = IDL.Variant({
    'ok' : CrossChainTokenInfo,
    'err' : IDL.Text,
  });
  const TokenInfo = IDL.Record({
    'fee' : IDL.Nat,
    'principal' : IDL.Principal,
    'decimals' : IDL.Nat8,
    'metadata' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'name' : IDL.Text,
    'lastUpdated' : IDL.Int,
    'totalSupply' : IDL.Nat,
    'allowanceSupported' : IDL.Bool,
    'logoUrl' : IDL.Opt(IDL.Text),
    'isVerified' : IDL.Bool,
    'standard' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const Result_8 = IDL.Variant({ 'ok' : TokenInfo, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Vec(CrossChainTokenInfo),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Vec(TokenInfo), 'err' : IDL.Text });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'estimatedTime' : IDL.Text,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const Result_5 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(ChainType, ChainType)),
    'err' : IDL.Text,
  });
  const Result_4 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(CrossChainTokenInfo, CrossChainTokenInfo)),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'addCustomCrossChainToken' : IDL.Func(
        [ChainType, IDL.Text],
        [Result_9],
        [],
      ),
    'addCustomTokenViaIndexer' : IDL.Func([IDL.Principal], [Result_8], []),
    'enhancedCrossChainSwap' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result],
        [],
      ),
    'getAllCrossChainTokens' : IDL.Func([], [Result_2], []),
    'getAvailableTokensFromIndexer' : IDL.Func([], [Result_1], []),
    'getBridgeableTokens' : IDL.Func([], [Result_2], []),
    'getCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_7],
        [],
      ),
    'getCrossChainSwapStatus' : IDL.Func([IDL.Text], [Result], []),
    'getEnhancedCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_6],
        [],
      ),
    'getPrice' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getSupportedCrossChainRoutes' : IDL.Func([], [Result_5], []),
    'getSupportedTokens' : IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    'getSwapEstimate' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result_4],
        ['query'],
      ),
    'getSwapEstimateWithIndexer' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result_4],
        [],
      ),
    'getTokenCountFromIndexer' : IDL.Func([], [Result_4], []),
    'getTokensByChain' : IDL.Func([ChainType], [Result_2], []),
    'getVerifiedTokensForSwap' : IDL.Func([], [Result_1], []),
    'getWrappedTokenPairs' : IDL.Func([], [Result_3], []),
    'searchCrossChainTokens' : IDL.Func([IDL.Text], [Result_2], []),
    'searchTokensViaIndexer' : IDL.Func([IDL.Text], [Result_1], []),
    'swap' : IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
