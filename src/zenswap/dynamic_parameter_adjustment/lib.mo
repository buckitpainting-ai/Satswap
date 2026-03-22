// To make this compatible with existing imports like "dynamic_parameter_adjustment/lib",
// we directly implement the module here instead of importing it

import Float "mo:base/Float";
import Int "mo:base/Int";

module {
  // Core types
  public type AdjustmentConfig = {
    learningRate: Float;
    maxAdjustment: Float;
    minParamValue: Float;
    maxParamValue: Float;
  };

  public type MarketState = {
    volatility: Float;
    liquidity: Float;
    gasPrice: Float;
    congestion: Float;
    timestamp: Int;
  };

  // Core functions (simplified implementations)
  public func adjustSlippageTolerance(
    currentValue: Float, 
    success: Bool, 
    slippageExperienced: Float, 
    config: AdjustmentConfig
  ): Float {
    if (not success) {
      return Float.min(currentValue * 1.2, config.maxParamValue);
    } else if (slippageExperienced < currentValue / 2) {
      return Float.max(currentValue * 0.9, config.minParamValue);
    } else {
      return currentValue;
    };
  };
  
  public func adjustGasMultiplier(
    currentValue: Float, 
    marketState: MarketState,
    config: AdjustmentConfig
  ): Float {
    let targetValue = currentValue * (1.0 + (marketState.congestion - 0.5) * config.learningRate);
    return Float.max(
      Float.min(targetValue, config.maxParamValue),
      config.minParamValue
    );
  };
  
  public func calculateOptimalTimeout(
    baseTimeout: Int,
    marketState: MarketState
  ): Int {
    baseTimeout + Int.abs(Float.toInt(marketState.congestion * 30.0))
  };
}