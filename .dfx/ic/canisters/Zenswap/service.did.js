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
  const Result_18 = IDL.Variant({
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
  const Result_17 = IDL.Variant({ 'ok' : TokenInfo, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_16 = IDL.Variant({
    'ok' : IDL.Record({
      'polyReceived' : IDL.Nat,
      'txId' : IDL.Nat,
      'message' : IDL.Text,
      'ckbtcToTreasury' : IDL.Nat,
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
  const Result_2 = IDL.Variant({ 'ok' : SwapResult, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_15 = IDL.Variant({
    'ok' : IDL.Record({
      'fee' : IDL.Nat,
      'txId' : IDL.Nat,
      'amountOut' : IDL.Nat,
      'aiSavings' : IDL.Float64,
      'mevPrevented' : IDL.Bool,
    }),
    'err' : IDL.Text,
  });
  const TradeResult = IDL.Record({
    'dex' : IDL.Text,
    'transaction_hash' : IDL.Text,
    'amount_out' : IDL.Nat,
    'fee_paid' : IDL.Nat,
    'price_impact' : IDL.Float64,
    'amount_in' : IDL.Nat,
  });
  const Result_14 = IDL.Variant({ 'ok' : TradeResult, 'err' : IDL.Text });
  const SwapQuote = IDL.Record({
    'dex' : IDL.Text,
    'priceImpact' : IDL.Float64,
    'estimatedGas' : IDL.Nat,
    'amountOut' : IDL.Nat,
    'route' : IDL.Vec(IDL.Text),
  });
  const Result_8 = IDL.Variant({ 'ok' : SwapQuote, 'err' : IDL.Text });
  const Result_5 = IDL.Variant({
    'ok' : IDL.Vec(CrossChainTokenInfo),
    'err' : IDL.Text,
  });
  const Result_4 = IDL.Variant({ 'ok' : IDL.Vec(TokenInfo), 'err' : IDL.Text });
  const Result_13 = IDL.Variant({
    'ok' : IDL.Record({
      'bestQuote' : SwapQuote,
      'savingsPercent' : IDL.Float64,
      'allQuotes' : IDL.Vec(SwapQuote),
    }),
    'err' : IDL.Text,
  });
  const Result_12 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const EcosystemMetrics = IDL.Record({
    'revenueGrowthRate' : IDL.Float64,
    'averageTransactionTime' : IDL.Float64,
    'marketShare' : IDL.Float64,
    'systemUptime' : IDL.Float64,
    'totalValueLocked' : IDL.Nat,
    'dailyActiveUsers' : IDL.Nat,
    'userRetentionRate' : IDL.Float64,
  });
  const Result_11 = IDL.Variant({
    'ok' : IDL.Record({
      'estimatedOutput' : IDL.Nat,
      'swapFee' : IDL.Nat,
      'estimatedTime' : IDL.Text,
      'bridgeFee' : IDL.Nat,
      'route' : IDL.Vec(IDL.Text),
    }),
    'err' : IDL.Text,
  });
  const OptimizationImpact = IDL.Record({
    'totalGasSaved' : IDL.Nat,
    'totalUsdSaved' : IDL.Float64,
    'environmentalImpact' : IDL.Nat,
    'nexusSuccessRate' : IDL.Float64,
    'userSatisfactionScore' : IDL.Float64,
    'traditionalFallbackRate' : IDL.Float64,
  });
  const Result_10 = IDL.Variant({
    'ok' : IDL.Record({
      'ckbtcToTreasury' : IDL.Nat,
      'expectedPoly' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  const RevenueStats = IDL.Record({
    'nexusRoutingSuccessRate' : IDL.Float64,
    'totalVolume' : IDL.Nat,
    'averageFeePerTx' : IDL.Float64,
    'gasOptimizationSavings' : IDL.Nat,
    'period' : IDL.Text,
    'totalFees' : IDL.Nat,
    'topTokenPairs' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Nat)),
    'profitMargin' : IDL.Float64,
    'totalTransactions' : IDL.Nat,
  });
  const Result_9 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(ChainType, ChainType)),
    'err' : IDL.Text,
  });
  const UserStats = IDL.Record({
    'totalVolume' : IDL.Nat,
    'averageTransactionSize' : IDL.Nat,
    'userId' : IDL.Principal,
    'preferredTokenPairs' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'lifetimeValue' : IDL.Float64,
    'totalSavingsDelivered' : IDL.Float64,
    'firstTransactionDate' : IDL.Int,
    'lastTransactionDate' : IDL.Int,
    'loyaltyTier' : IDL.Text,
    'totalTransactions' : IDL.Nat,
  });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(CrossChainTokenInfo, CrossChainTokenInfo)),
    'err' : IDL.Text,
  });
  const NexusRouteType = IDL.Variant({
    'NexusOptimized' : IDL.Null,
    'TraditionalFallback' : IDL.Null,
  });
  const IntelligentSwapResult = IDL.Record({
    'fee' : IDL.Nat,
    'txId' : IDL.Nat,
    'costSavings' : IDL.Float64,
    'amountIn' : IDL.Nat,
    'routeType' : NexusRouteType,
    'amountOut' : IDL.Nat,
    'executionTime' : IDL.Nat,
    'route' : IDL.Vec(IDL.Text),
  });
  const Result_6 = IDL.Variant({
    'ok' : IntelligentSwapResult,
    'err' : IDL.Text,
  });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const HttpHeader = IDL.Record({ 'value' : IDL.Text, 'name' : IDL.Text });
  const HttpResponsePayload = IDL.Record({
    'status' : IDL.Nat,
    'body' : IDL.Vec(IDL.Nat8),
    'headers' : IDL.Vec(HttpHeader),
  });
  return IDL.Service({
    'addCustomCrossChainToken' : IDL.Func(
        [ChainType, IDL.Text],
        [Result_18],
        [],
      ),
    'addCustomTokenViaIndexer' : IDL.Func([IDL.Principal], [Result_17], []),
    'addSupportedToken' : IDL.Func([IDL.Text, IDL.Text], [Result_1], []),
    'buyPolyHere' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat],
        [Result_16],
        [],
      ),
    'completeErc20Swap' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'completeSpLSwap' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'computeOptimalHops' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Vec(IDL.Text)],
        ['query'],
      ),
    'depositToken' : IDL.Func([IDL.Text, IDL.Nat], [Result], []),
    'enhancedCrossChainSwap' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'executeAIOptimizedBitcoinSwap' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Principal, IDL.Text],
        [Result_15],
        [],
      ),
    'executeBitcoinSwap' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text],
        [Result_2],
        [],
      ),
    'executeMultiHopSwap' : IDL.Func(
        [IDL.Nat, IDL.Vec(IDL.Text), IDL.Opt(IDL.Principal)],
        [Result_2],
        [],
      ),
    'executeSwap' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Principal)],
        [Result_2],
        [],
      ),
    'executeSwapKongFast' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text],
        [Result_2],
        [],
      ),
    'executeSwapOnDEX' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat, IDL.Text],
        [Result_14],
        [],
      ),
    'get1inchQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getAerodromeQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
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
    'getAllCrossChainTokens' : IDL.Func([], [Result_5], []),
    'getAllSupportedDexs' : IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'getAvailableTokensFromIndexer' : IDL.Func([], [Result_4], []),
    'getBalancerPolygonQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getBalancerQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getBaseSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getBestQuoteFromAllDEXs' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_13],
        [],
      ),
    'getBiSwapQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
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
    'getBridgeableTokens' : IDL.Func([], [Result_5], []),
    'getCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_12],
        [],
      ),
    'getCrossChainSwapStatus' : IDL.Func([IDL.Text], [Result_1], []),
    'getCurveFinanceQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getCurveQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getDydxQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getEcosystemMetrics' : IDL.Func([], [EcosystemMetrics], ['query']),
    'getEnhancedCrossChainSwapEstimate' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Nat],
        [Result_11],
        [],
      ),
    'getExtraTokenRegistry' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))],
        ['query'],
      ),
    'getFeeBalance' : IDL.Func([], [IDL.Nat], ['query']),
    'getGMXQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getICDexQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getICPSwapQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getInfinitySwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getJediSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getJupiterQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getKongSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getLiquidSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getLiveMetrics' : IDL.Func(
        [],
        [
          IDL.Record({
            'nexusOptimizationRate' : IDL.Float64,
            'transactionsToday' : IDL.Nat,
            'activeUsersToday' : IDL.Nat,
            'averageSavingsDelivered' : IDL.Float64,
            'systemStatus' : IDL.Text,
          }),
        ],
        ['query'],
      ),
    'getOptimizationImpact' : IDL.Func([], [OptimizationImpact], ['query']),
    'getOrcaQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getOsmosisQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getPancakeSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getPangolinQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getPolyQuote' : IDL.Func([IDL.Principal, IDL.Nat], [Result_10], []),
    'getPrice' : IDL.Func([IDL.Principal], [IDL.Nat], []),
    'getRaydiumQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getRefFinanceQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getRevenueStats' : IDL.Func([IDL.Text], [RevenueStats], ['query']),
    'getSonicQuote' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result_8], []),
    'getSpookySwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getStellaSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getSundaeSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getSupportedCrossChainRoutes' : IDL.Func([], [Result_9], []),
    'getSupportedTokens' : IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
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
    'getSyncSwapQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getTokenCountFromIndexer' : IDL.Func([], [Result], []),
    'getTokenPrice' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'getTokensByChain' : IDL.Func([ChainType], [Result_5], []),
    'getTotalRevenue' : IDL.Func(
        [],
        [
          IDL.Record({
            'gasSavingsDelivered' : IDL.Nat,
            'dailyRevenue' : IDL.Nat,
            'totalFees' : IDL.Nat,
            'weeklyRevenue' : IDL.Nat,
            'monthlyRevenue' : IDL.Nat,
            'userCount' : IDL.Nat,
            'transactionCount' : IDL.Nat,
          }),
        ],
        [],
      ),
    'getTotalRevenueStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalFeesCollected' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getTraderJoeQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getTransactionCount' : IDL.Func([], [IDL.Nat], ['query']),
    'getTreasuryPrincipal' : IDL.Func([], [IDL.Principal], ['query']),
    'getTurbosFinanceQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getUniswapV3Quote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getUserBalances' : IDL.Func(
        [],
        [IDL.Record({ 'icpBalance' : IDL.Nat, 'wlfiBalance' : IDL.Nat })],
        ['query'],
      ),
    'getUserStats' : IDL.Func([IDL.Principal], [IDL.Opt(UserStats)], ['query']),
    'getVVSFinanceQuote' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_8],
        [],
      ),
    'getVerifiedTokensForSwap' : IDL.Func([], [Result_4], []),
    'getWLFIPoolStatus' : IDL.Func(
        [],
        [
          IDL.Record({
            'tokenReserve' : IDL.Nat,
            'spotPriceWLFIperICP' : IDL.Nat,
            'oracleEnabled' : IDL.Bool,
            'icpReserve' : IDL.Nat,
            'realIcpBalance' : IDL.Nat,
            'lastSyncTime' : IDL.Int,
          }),
        ],
        ['query'],
      ),
    'getWrappedTokenPairs' : IDL.Func([], [Result_7], []),
    'initiateErc20Swap' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'initiateSpLSwap' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'intelligentSwap' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result_6],
        [],
      ),
    'intelligentSwapBySymbol' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_6],
        [],
      ),
    'processAIData' : IDL.Func([], [IDL.Text], []),
    'purgeInvalidTokenRegistry' : IDL.Func([], [Result], []),
    'removeSupportedToken' : IDL.Func([IDL.Text], [Result_1], []),
    'searchCrossChainTokens' : IDL.Func([IDL.Text], [Result_5], []),
    'searchTokensViaIndexer' : IDL.Func([IDL.Text], [Result_4], []),
    'setOneinchApiKey' : IDL.Func([IDL.Text], [Result_1], []),
    'setPriceOracleEnabled' : IDL.Func([IDL.Bool], [Result_3], []),
    'setTreasuryPrincipal' : IDL.Func([IDL.Principal], [Result_3], []),
    'setWLFIReserves' : IDL.Func([IDL.Nat, IDL.Nat], [Result_3], []),
    'swap' : IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result_1], []),
    'swapFromInternalBalance' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [Result_2],
        [],
      ),
    'swapTokens' : IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [Result], []),
    'transformHttpResponse' : IDL.Func(
        [
          IDL.Record({
            'context' : IDL.Vec(IDL.Nat8),
            'response' : HttpResponsePayload,
          }),
        ],
        [HttpResponsePayload],
        ['query'],
      ),
    'updateDexCanisterId' : IDL.Func([IDL.Text, IDL.Text], [Result_1], []),
    'withdrawToken' : IDL.Func([IDL.Text, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
