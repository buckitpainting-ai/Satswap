import type { Principal } from '@dfinity/principal';
import type { ActorMethod } from '@dfinity/agent';
import type { IDL } from '@dfinity/candid';

export interface ArbitrageOpportunity {
  'buyChain' : string,
  'sellPrice' : number,
  'tokenSymbol' : string,
  'estimatedGasCost' : number,
  'buyPrice' : number,
  'timestamp' : bigint,
  'profitMargin' : number,
  'sellChain' : string,
  'netProfit' : number,
  'profitPercent' : number,
}
export interface CrossChainFlow {
  'popularityScore' : number,
  'toChain' : string,
  'successRate' : number,
  'avgBridgeTime' : number,
  'volume24h' : number,
  'tokenSymbol' : string,
  'fromChain' : string,
}
export interface MarketTrend {
  'volumeChange24h' : number,
  'trend' : string,
  'priceVelocity' : number,
  'chain' : string,
  'tokenSymbol' : string,
  'liquidityChange' : number,
  'confidence' : number,
}
export interface PortfolioAnalytics {
  'totalPnL24h' : number,
  'totalValueUSD' : number,
  'totalPnLPercent24h' : number,
  'topPositions' : Array<PortfolioPosition>,
  'diversificationScore' : number,
  'chainDistribution' : Array<[string, number]>,
  'riskScore' : number,
}
export interface PortfolioPosition {
  'balance' : number,
  'chain' : string,
  'tokenSymbol' : string,
  'priceChange24h' : number,
  'unrealizedPnL' : number,
  'allocation' : number,
  'valueUSD' : number,
}
export type Result = { 'ok' : null } |
  { 'err' : string };
export type Result_1 = {
    'ok' : {
      'performance_24h' : number,
      'risk_score' : number,
      'total_value' : number,
    }
  } |
  { 'err' : string };
export type Result_10 = { 'ok' : Array<CrossChainFlow> } |
  { 'err' : string };
export type Result_2 = { 'ok' : string } |
  { 'err' : string };
export type Result_3 = {
    'ok' : {
      'chains_active' : Array<string>,
      'last_updated' : bigint,
      'positions' : Array<PortfolioPosition>,
      'total_positions' : bigint,
    }
  } |
  { 'err' : string };
export type Result_4 = { 'ok' : Array<TokenPrice> } |
  { 'err' : string };
export type Result_5 = {
    'ok' : {
      'total_chains_monitored' : bigint,
      'cross_chain_volume_24h' : number,
      'chain_distribution' : Array<[string, number]>,
      'indexer_status' : string,
    }
  } |
  { 'err' : string };
export type Result_6 = { 'ok' : Array<TradingSignal> } |
  { 'err' : string };
export type Result_7 = { 'ok' : Array<ArbitrageOpportunity> } |
  { 'err' : string };
export type Result_8 = { 'ok' : PortfolioAnalytics } |
  { 'err' : string };
export type Result_9 = { 'ok' : Array<MarketTrend> } |
  { 'err' : string };
export interface TokenPrice {
  'source' : string,
  'chain' : string,
  'timestamp' : bigint,
  'price' : number,
  'symbol' : string,
}
export interface TradingSignal {
  'timeframe' : string,
  'targetPrice' : [] | [number],
  'reasoning' : string,
  'tokenSymbol' : string,
  'stopLoss' : [] | [number],
  'timestamp' : bigint,
  'signal' : string,
  'confidence' : number,
}
export interface _SERVICE {
  'analyzeCrossChainFlows' : ActorMethod<[], Result_10>,
  'analyzeMarketTrends' : ActorMethod<[], Result_9>,
  'analyzePortfolio' : ActorMethod<[Array<PortfolioPosition>], Result_8>,
  'detectArbitrageOpportunities' : ActorMethod<[], Result_7>,
  'generateTradingSignals' : ActorMethod<[], Result_6>,
  'getArbitrageOpportunities' : ActorMethod<[], Array<ArbitrageOpportunity>>,
  'getComprehensiveDashboard' : ActorMethod<
    [],
    {
      'tradingSignals' : Array<TradingSignal>,
      'crossChainFlows' : Array<CrossChainFlow>,
      'latestPrices' : Array<[string, TokenPrice]>,
      'marketTrends' : Array<MarketTrend>,
      'arbitrageOpportunities' : Array<ArbitrageOpportunity>,
    }
  >,
  'getCrossChainAnalytics' : ActorMethod<[], Result_5>,
  'getCrossChainFlows' : ActorMethod<[], Array<CrossChainFlow>>,
  'getLatestPrices' : ActorMethod<[], Array<[string, TokenPrice]>>,
  'getMarketTrends' : ActorMethod<[], Array<MarketTrend>>,
  'getTokenPriceHistory' : ActorMethod<[string], Result_4>,
  'getTradingSignals' : ActorMethod<[], Array<TradingSignal>>,
  'getUserPortfolioDashboard' : ActorMethod<[Principal], Result_3>,
  'initializeAnalytics' : ActorMethod<[], Result_2>,
  'trackUserPortfolio' : ActorMethod<
    [Principal, Array<PortfolioPosition>],
    Result_1
  >,
  'updateTokenPrice' : ActorMethod<[string, number, string, string], Result>,
}
export declare const idlFactory: IDL.InterfaceFactory;
export declare const init: (args: { IDL: typeof IDL }) => IDL.Type[];
