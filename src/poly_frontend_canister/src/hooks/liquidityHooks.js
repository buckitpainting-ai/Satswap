import { useState, useEffect } from 'react';
import { Actor, HttpAgent } from '@dfinity/agent';
import { idlFactory } from '../declarations/poly_backend_canister/index';
import { formatLiquidityMetrics, formatTokenData, formatBridgeData } from '../utils/dataFormatters';

const BACKEND_CANISTER_ID = process.env.REACT_APP_BACKEND_CANISTER_ID || 'rrkah-fqaaa-aaaaa-aaaaq-cai';

// Create agent and actor
const createActor = () => {
  const agent = new HttpAgent({ host: process.env.REACT_APP_HOST || 'http://localhost:8000' });
  
  // In development, we can call agent.fetchRootKey() to authenticate the canister
  if (process.env.NODE_ENV !== 'production') {
    agent.fetchRootKey().catch(e => {
      console.warn('Unable to fetch root key. Check to ensure that your local replica is running');
      console.error(e);
    });
  }

  return Actor.createActor(idlFactory, {
    agent,
    canisterId: BACKEND_CANISTER_ID,
  });
};

/**
 * Hook to fetch overall liquidity dashboard data
 */
export const useDashboardData = () => {
  const [data, setData] = useState(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    const fetchData = async () => {
      try {
        setIsLoading(true);
        const actor = createActor();
        
        // Fetch data from the backend canister
        const [
          allChainLiquidity,
          topTokensByLiquidity,
          liquidityAlerts
        ] = await Promise.all([
          actor.getLiquidityByChain(),
          actor.getTopTokensByLiquidity(10),  // Fetch top 10 tokens
          actor.getLiquidityAlerts()
        ]);

        // Calculate total TVL across all chains
        const totalTvl = allChainLiquidity.reduce((sum, chain) => sum + Number(chain.tvl), 0);

        // Format the data for frontend consumption
        const formattedData = {
          totalTvl: totalTvl,
          chainTvl: allChainLiquidity.map(formatLiquidityMetrics),
          topTokens: topTokensByLiquidity.map(token => ({
            tokenSymbol: token.symbol,
            tokenName: token.name,
            totalValueLocked: Number(token.totalValueLocked),
            priceUsd: Number(token.priceUsd)
          })),
          alerts: liquidityAlerts.map(alert => ({
            alertId: alert.id,
            alertType: alert.type,
            severity: alert.severity,
            description: alert.description,
            chainId: alert.chainId,
            tokenId: alert.tokenId,
            bridgeId: alert.bridgeId,
            timestamp: Number(alert.timestamp)
          }))
        };

        setData(formattedData);
        setError(null);
      } catch (err) {
        console.error('Error fetching dashboard data:', err);
        setError(err);
      } finally {
        setIsLoading(false);
      }
    };

    fetchData();
  }, []);

  return { data, isLoading, error };
};

/**
 * Hook to fetch token-specific liquidity data
 */
export const useTokenLiquidity = (tokenSymbol) => {
  const [data, setData] = useState(null);
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (!tokenSymbol) {
      setIsLoading(false);
      return;
    }

    const fetchData = async () => {
      try {
        setIsLoading(true);
        const actor = createActor();
        
        // Fetch token-specific data
        const [
          tokenLiquidity,
          tokenBridgeConnections
        ] = await Promise.all([
          actor.getTokenLiquidityByChain(tokenSymbol),
          actor.getTokenBridgeConnections(tokenSymbol)
        ]);

        // Format the data for frontend consumption
        const formattedData = {
          tokenSymbol: tokenSymbol,
          totalValueLocked: tokenLiquidity.reduce((sum, chain) => sum + Number(chain.liquidityUsd), 0),
          chainLiquidity: tokenLiquidity.map(formatTokenData),
          bridgeConnections: tokenBridgeConnections.map(bridge => ({
            sourceChain: bridge.sourceChain,
            destChain: bridge.destChain,
            bridgeProtocol: bridge.protocol,
            volumeDaily: Number(bridge.volumeDaily),
            utilizationRate: Number(bridge.utilizationRate)
          }))
        };

        setData(formattedData);
        setError(null);
      } catch (err) {
        console.error('Error fetching token liquidity data:', err);
        setError(err);
      } finally {
        setIsLoading(false);
      }
    };

    fetchData();
  }, [tokenSymbol]);

  return { data, isLoading, error };
};

/**
 * Hook to fetch bridge-specific liquidity data
 */
export const useBridgeLiquidity = (sourceChain, destChain) => {
  const [data, setData] = useState({ bridges: [] });
  const [isLoading, setIsLoading] = useState(true);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (!sourceChain || !destChain) {
      setIsLoading(false);
      return;
    }

    const fetchData = async () => {
      try {
        setIsLoading(true);
        const actor = createActor();
        
        // Fetch bridge data between the specified chains
        const bridgeData = await actor.getBridgesByRoute(sourceChain, destChain);

        // Format the data for frontend consumption
        const formattedData = {
          sourceChain,
          destChain,
          bridges: bridgeData.map(formatBridgeData)
        };

        setData(formattedData);
        setError(null);
      } catch (err) {
        console.error('Error fetching bridge data:', err);
        setError(err);
      } finally {
        setIsLoading(false);
      }
    };

    fetchData();
  }, [sourceChain, destChain]);

  return { data, isLoading, error };
};

export default {
  useDashboardData,
  useTokenLiquidity,
  useBridgeLiquidity
};
