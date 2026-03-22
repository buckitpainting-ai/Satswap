# PricePredictor Enhancement Plan

## Overview

This document outlines the plan for enhancing the current `PricePredictor.mo` module with additional functionality from the archive's `gas_price_prediction/lib.mo` module.

## Current vs. Enhanced Features

### Current PricePredictor Features
- Neural network-based price prediction for tokens
- Single token price prediction at a time
- Simple forward pass and training capabilities
- Basic prediction confidence metrics

### Additional Features to Integrate
1. **Multi-Chain Support**
   - Chain-specific gas models
   - Support for different gas units (gwei, lamports, cycles)
   - Chain-specific configuration for EVM, Solana, Internet Computer, etc.

2. **Time-Based Predictions**
   - Short-term (minutes to hours)
   - Medium-term (hours to days)
   - Long-term (days to weeks) price predictions

3. **Trend Analysis**
   - Detect and report rising/falling/stable/volatile trends
   - Historical volatility tracking
   - Prediction accuracy metrics

4. **Price History Management**
   - Store and retrieve historical price data
   - Calculate statistical measures (average, median, min, max)
   - Time-series analysis capabilities

5. **Gas Price Level Recommendations**
   - Low, average, fast, and urgent price levels
   - Custom percentile recommendations
   - Priority fee calculations for EIP-1559 chains

## Implementation Approach

1. **Extend Types**
   - Add types from gas_price_prediction without breaking existing ones
   - Create bridge types that allow existing code to work with new features

2. **Add New Functionality**
   - Implement chain-specific gas models
   - Add time-series prediction methods
   - Implement trend analysis functions
   - Add gas price recommendation logic

3. **Maintain Interface Compatibility**
   - Keep all existing methods with the same signatures
   - Add new methods for extended functionality
   - Update singleton implementation to expose new features

4. **Update Module Structure**
   - Keep the singleton pattern
   - Group related functions by feature
   - Add proper documentation for new features

## Integration Plan

1. Extend type definitions while preserving existing types
2. Add new private helper functions
3. Add new public functions for the extended functionality
4. Update the singleton class to expose new features
5. Update module-level functions to expose the new features
6. Ensure existing code paths work as expected

## Testing Plan

1. Verify that existing functionality continues to work
2. Test new chain-specific gas price predictions
3. Test time-based price predictions
4. Test trend analysis features
5. Test gas price recommendations