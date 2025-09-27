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
  const Result_16 = IDL.Variant({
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
  const Result_15 = IDL.Variant({ 'ok' : TokenInfo, 'err' : IDL.Text });
  const Result_14 = IDL.Variant({
    'ok' : IDL.Record({
      'polyReceived' : IDL.Nat,
      'txId' : IDL.Nat,
      'message' : IDL.Text,
      'ckbtcToTreasury' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_13 = IDL.Variant({
    'ok' : IDL.Record({
      'fee' : IDL.Nat,
      'txId' : IDL.Nat,
      'amountOut' : IDL.Nat,
      'aiSavings' : IDL.Float64,
      'mevPrevented' : IDL.Bool,
    }),
    'err' : IDL.Text,
  });
  const SwapResult = IDL.Record({
    'fee' : IDL.Nat,
    'txId' : IDL.Nat,
    'amountIn' : IDL.Nat,
    'amountOut' : IDL.Nat,
    'route' : IDL.Vec(IDL.Text),
  });
  const Result_12 = IDL.Variant({ 'ok' : SwapResult, 'err' : IDL.Text });
  const TradeResult = IDL.Record({
    'dex' : IDL.Text,
    'transaction_hash' : IDL.Text,
    'amount_out' : IDL.Nat,
    'fee_paid' : IDL.Nat,
    'price_impact' : IDL.Float64,
    'amount_in' : IDL.Nat,
  });
  const Result_11 = IDL.Variant({ 'ok' : TradeResult, 'err' : IDL.Text });
  const SwapQuote = IDL.Record({
    'dex' : IDL.Text,
    'priceImpact' : IDL.Float64,
    'estimatedGas' : IDL.Nat,
    'amountOut' : IDL.Nat,
    'route' : IDL.Vec(IDL.Text),
  });
  const Result_5 = IDL.Variant({ 'ok' : SwapQuote, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(CrossChainTokenInfo),
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Vec(TokenInfo), 'err' : IDL.Text });
  const Result_10 = IDL.Variant({
    'ok' : IDL.Record({
      'bestQuote' : SwapQuote,
      'savingsPercent' : IDL.Float64,
      'allQuotes' : IDL.Vec(SwapQuote),
    }),
    'err' : IDL.Text,
  });
  const Result_9 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const Result_8 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'estimatedTime' : IDL.Text,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Record({
      'ckbtcToTreasury' : IDL.Nat,
      'expectedPoly' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(ChainType, ChainType)),
    'err' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_4 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(CrossChainTokenInfo, CrossChainTokenInfo)),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'addCustomCrossChainToken' : IDL.Func(
        [ChainType, IDL.Text],
        [Result_16],
        [],
      ),
    'addCustomTokenViaIndexer' : IDL.Func([IDL.Principal], [Result_15], []),
    'buyPolyHere' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat],
        [Result_14],
        [],
      ),
    'enhancedCrossChainSwap' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'executeAIOptimizedBitcoinSwap' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Principal, IDL.Text],
        [Result_13],
        [],
      ),
    'executeSwap' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Principal],
        [Result_12],
        [],
      ),
    'executeSwapOnDEX' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat, IDL.Text],
        [Result_11],
        [],
      ),
    'get1inchQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getAggregatedLiquidity' : IDL.Func(
        [IDL.Text],
        [
          IDL.Record({
            'totalLiquidity' : IDL.Nat,
            'bestRate' : IDL.Float64,
            'sources' : IDL.Vec(
              IDL.Record({
                'apy' : IDL.Float64,
                'dex' : IDL.Text,
                'liquidity' : IDL.Nat,
              })
            ),
          }),
        ],
        ['query'],
      ),
    'getAllCrossChainTokens' : IDL.Func([], [Result_3], []),
    'getAllSupportedDexs' : IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'getAvailableTokensFromIndexer' : IDL.Func([], [Result_2], []),
    'getBestQuoteFromAllDEXs' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_10],
        [],
      ),
    'getBitcoinL2Status' : IDL.Func(
        [],
        [
          IDL.Record({
            'aiOptimization' : IDL.Bool,
            'active' : IDL.Bool,
            'quantumResistant' : IDL.Bool,
          }),
        ],
        ['query'],
      ),
    'getBridgeableTokens' : IDL.Func([], [Result_3], []),
    'getCamelotQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getCetusQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_9],
        [],
      ),
    'getCrossChainSwapStatus' : IDL.Func([IDL.Text], [Result_1], []),
    'getEnhancedCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getFeeBalance' : IDL.Func([], [IDL.Nat], ['query']),
    'getICDexQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getICPSwapQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getInfinitySwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getJupiterQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getKongSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getPancakeSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getPolyQuote' : IDL.Func([IDL.Principal, IDL.Nat], [Result_7], []),
    'getPrice' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getQuickSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getRaydiumQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getRevenueStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalFeesCollected' : IDL.Nat,
            'profitsReserve' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getSonicQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_5], []),
    'getSupportedCrossChainRoutes' : IDL.Func([], [Result_6], []),
    'getSupportedTokens' : IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    'getSushiSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getSwapEstimate' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result],
        ['query'],
      ),
    'getSwapEstimateWithIndexer' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result],
        [],
      ),
    'getTokenCountFromIndexer' : IDL.Func([], [Result], []),
    'getTokenPrice' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'getTokensByChain' : IDL.Func([ChainType], [Result_3], []),
    'getUniswapV3Quote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_5],
        [],
      ),
    'getVerifiedTokensForSwap' : IDL.Func([], [Result_2], []),
    'getWrappedTokenPairs' : IDL.Func([], [Result_4], []),
    'searchCrossChainTokens' : IDL.Func([IDL.Text], [Result_3], []),
    'searchTokensViaIndexer' : IDL.Func([IDL.Text], [Result_2], []),
    'swap' : IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result_1], []),
    'swapTokens' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
