# Gas Optimization Strategies Documentation

## Overview

The Gas Optimization system implements intelligent strategies for optimizing transaction gas costs across multiple blockchains. It integrates with the advanced multi-hop routing system to create gas-aware routes that balance price impact with gas costs.

## Key Features

- **Multiple Gas Strategies**: Options from fastest (highest gas) to minimal (lowest gas)
- **Gas Price Prediction**: Time series prediction of gas prices for different timeframes
- **Chain-Specific Optimization**: Tailored strategies for different blockchain architectures
- **EIP-1559 Support**: Advanced gas optimization for Ethereum and compatible chains
- **User Preference System**: Allow users to choose their preferred gas strategy
- **Dynamic Gas Adjustment**: Automatic adjustment based on market conditions
- **Gas-Aware Routing**: Route finding that considers gas costs alongside price impact
- **Cross-Chain Gas Optimization**: Gas optimization across bridges and multiple chains

## Modules

### 1. Gas Price Prediction (`gas_price_prediction.mo`)

Provides gas price predictions for various timeframes using time series analysis.

Key functions:
- `getGasPricePrediction`: Get current and predicted gas prices for a chain
- `getPriceHistory`: Retrieve historical gas price data for analysis
- `detectMarketTrend`: Analyze the gas price trend (rising, falling, stable, volatile)

### 2. Gas Optimization Strategies (`gas_optimization_strategies.mo`)

Implements various gas optimization strategies from fastest to most economic.

Key functions:
- `getOptimizedGasParams`: Get optimized gas parameters for a specific strategy
- `getGasOptimizationResult`: Get complete gas optimization results with alternatives
- `getRecommendedStrategy`: Get recommended strategy based on current market conditions
- `getOptimizedGasParamsForWaitTime`: Optimize based on maximum acceptable wait time

### 3. Gas-Aware Routing (`gas_aware_routing.mo`)

Integrates gas optimization with the advanced multi-hop routing system.

Key functions:
- `findGasAwareRoute`: Find optimal route with gas cost awareness
- `findOptimalGasRoute`: Find route optimized primarily for gas costs

### 4. Gas Optimization Integration (`gas_optimization_integration.mo`)

Integrates the gas optimization system with the Nexus system.

Key functions:
- `enhanceSwapWithGasOptimization`: Add gas optimization to swap requests
- `updateUserGasPreferences`: Update user preferences for gas
- `getRecommendedGasStrategy`: Get strategy recommendations

## Gas Strategy Types

- **Fastest**: Highest gas price for immediate confirmation
- **Fast**: Above average gas price for quick confirmation
- **Standard**: Average gas price for standard confirmation time
- **Economic**: Below average gas price for cost savings
- **Minimal**: Minimum viable gas price for maximum savings
- **Custom**: User-defined gas price multiplier

## Integration with Advanced Routing

The gas optimization system integrates with the advanced multi-hop routing system by:

1. Finding an initial route based on price impact
2. Calculating gas costs for each chain in the route
3. Re-optimizing the route to consider both price impact and gas costs
4. Providing gas recommendations for the final route

## User Preferences

Users can set their gas preferences:
- Default gas strategy
- Maximum acceptable slippage
- Transaction deadline preferences

## Market Condition Detection

The system detects market conditions to provide appropriate recommendations:
- Very Congested: Very high gas prices, recommend waiting if possible
- Congested: Higher than normal prices, expect higher fees
- Normal: Standard gas prices
- Quiet: Lower than normal prices, good for non-urgent transactions
- Very Quiet: Very low prices, excellent time for transactions

## EIP-1559 Support

For chains that support EIP-1559, the system optimizes:
- Max fee per gas
- Max priority fee per gas

For legacy chains, the system provides:
- Optimized legacy gas price

## Future Enhancements

Planned enhancements for the gas optimization system:
- Machine learning models for more accurate gas price prediction
- Gas optimized routing across multiple DEXes
- Protocol-specific gas optimizations
- MEV protection strategies
- Account abstraction integration for gasless transactions
