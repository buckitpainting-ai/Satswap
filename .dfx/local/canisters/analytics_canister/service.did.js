export const idlFactory = ({ IDL }) => {
  const CrossChainFlow = IDL.Record({
    'popularityScore' : IDL.Float64,
    'toChain' : IDL.Text,
    'successRate' : IDL.Float64,
    'avgBridgeTime' : IDL.Float64,
    'volume24h' : IDL.Float64,
    'tokenSymbol' : IDL.Text,
    'fromChain' : IDL.Text,
  });
  const Result_7 = IDL.Variant({
    'ok' : IDL.Vec(CrossChainFlow),
    'err' : IDL.Text,
  });
  const MarketTrend = IDL.Record({
    'volumeChange24h' : IDL.Float64,
    'trend' : IDL.Text,
    'priceVelocity' : IDL.Float64,
    'chain' : IDL.Text,
    'tokenSymbol' : IDL.Text,
    'liquidityChange' : IDL.Float64,
    'confidence' : IDL.Float64,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Vec(MarketTrend),
    'err' : IDL.Text,
  });
  const PortfolioPosition = IDL.Record({
    'balance' : IDL.Float64,
    'chain' : IDL.Text,
    'tokenSymbol' : IDL.Text,
    'priceChange24h' : IDL.Float64,
    'unrealizedPnL' : IDL.Float64,
    'allocation' : IDL.Float64,
    'valueUSD' : IDL.Float64,
  });
  const PortfolioAnalytics = IDL.Record({
    'totalPnL24h' : IDL.Float64,
    'totalValueUSD' : IDL.Float64,
    'totalPnLPercent24h' : IDL.Float64,
    'topPositions' : IDL.Vec(PortfolioPosition),
    'diversificationScore' : IDL.Float64,
    'chainDistribution' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Float64)),
    'riskScore' : IDL.Float64,
  });
  const Result_5 = IDL.Variant({ 'ok' : PortfolioAnalytics, 'err' : IDL.Text });
  const ArbitrageOpportunity = IDL.Record({
    'buyChain' : IDL.Text,
    'sellPrice' : IDL.Float64,
    'tokenSymbol' : IDL.Text,
    'estimatedGasCost' : IDL.Float64,
    'buyPrice' : IDL.Float64,
    'timestamp' : IDL.Int,
    'profitMargin' : IDL.Float64,
    'sellChain' : IDL.Text,
    'netProfit' : IDL.Float64,
    'profitPercent' : IDL.Float64,
  });
  const Result_4 = IDL.Variant({
    'ok' : IDL.Vec(ArbitrageOpportunity),
    'err' : IDL.Text,
  });
  const TradingSignal = IDL.Record({
    'timeframe' : IDL.Text,
    'targetPrice' : IDL.Opt(IDL.Float64),
    'reasoning' : IDL.Text,
    'tokenSymbol' : IDL.Text,
    'stopLoss' : IDL.Opt(IDL.Float64),
    'timestamp' : IDL.Int,
    'signal' : IDL.Text,
    'confidence' : IDL.Float64,
  });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(TradingSignal),
    'err' : IDL.Text,
  });
  const TokenPrice = IDL.Record({
    'source' : IDL.Text,
    'chain' : IDL.Text,
    'timestamp' : IDL.Int,
    'price' : IDL.Float64,
    'symbol' : IDL.Text,
  });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Vec(TokenPrice),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'analyzeCrossChainFlows' : IDL.Func([], [Result_7], []),
    'analyzeMarketTrends' : IDL.Func([], [Result_6], []),
    'analyzePortfolio' : IDL.Func([IDL.Vec(PortfolioPosition)], [Result_5], []),
    'detectArbitrageOpportunities' : IDL.Func([], [Result_4], []),
    'generateTradingSignals' : IDL.Func([], [Result_3], []),
    'getArbitrageOpportunities' : IDL.Func(
        [],
        [IDL.Vec(ArbitrageOpportunity)],
        [],
      ),
    'getComprehensiveDashboard' : IDL.Func(
        [],
        [
          IDL.Record({
            'tradingSignals' : IDL.Vec(TradingSignal),
            'crossChainFlows' : IDL.Vec(CrossChainFlow),
            'latestPrices' : IDL.Vec(IDL.Tuple(IDL.Text, TokenPrice)),
            'marketTrends' : IDL.Vec(MarketTrend),
            'arbitrageOpportunities' : IDL.Vec(ArbitrageOpportunity),
          }),
        ],
        [],
      ),
    'getCrossChainFlows' : IDL.Func([], [IDL.Vec(CrossChainFlow)], []),
    'getLatestPrices' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, TokenPrice))],
        [],
      ),
    'getMarketTrends' : IDL.Func([], [IDL.Vec(MarketTrend)], []),
    'getTokenPriceHistory' : IDL.Func([IDL.Text], [Result_2], []),
    'getTradingSignals' : IDL.Func([], [IDL.Vec(TradingSignal)], []),
    'initializeAnalytics' : IDL.Func([], [Result_1], []),
    'updateTokenPrice' : IDL.Func(
        [IDL.Text, IDL.Float64, IDL.Text, IDL.Text],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
