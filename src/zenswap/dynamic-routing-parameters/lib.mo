// To make this compatible with existing imports like "dynamic-routing-parameters/lib",
// we directly implement the module here instead of importing it

import Int "mo:base/Int";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Array "mo:base/Array";

module {
  // Define all types from DynamicRoutingParameters
  public type ParameterSet = {
    slippageTolerance: Float;
    gasMultiplier: Float;
    timeoutSeconds: Int;
    routePriority: Text;  // "lowest-gas", "fastest", "most-reliable", "balanced"
    bridgePriority: ?Text; // Optional preferred bridge if applicable
  };
  
  public type DynamicAdjustmentSettings = {
    enabled: Bool;
    adaptationSpeed: Float;  // 0.0-1.0, how quickly to adjust to new data
    maxSlippageChange: Float; // Maximum change in slippage per adjustment
    maxGasMultiplierChange: Float;
    lookbackPeriodMs: Int;
  };
  
  public type SlippageModel = {
    baseSlippage: Float;
    volumeMultiplier: Float;
    marketVolatilityAdjustment: Float;
    tokenSpecificMultiplier: Float;
    historicalSuccessWeight: Float;
  };
  
  // Calculate dynamic slippage based on market conditions and token data
  public func calculateDynamicSlippage(
    baseSlippage: Float,
    settings: {
      marketVolatility: Float;
      tokenLiquidity: Float;
      historicalSlippage: ?Float;
    }
  ): Float {
    let volatilityFactor = 1.0 + (settings.marketVolatility * 0.5);
    let liquidityFactor = 1.0 - (settings.tokenLiquidity * 0.2);
    
    // Apply historical data if available
    let historicalFactor = switch (settings.historicalSlippage) {
      case (null) 1.0;
      case (?histSlip) (baseSlippage + histSlip) / (2.0 * baseSlippage);
    };
    
    return baseSlippage * volatilityFactor * liquidityFactor * historicalFactor;
  };
  
  public func adjustParametersBasedOnMarket(
    params: ParameterSet,
    marketConditions: {
      volatility: Float;
      congestion: Float;
      gasPrice: Float;
    }
  ): ParameterSet {
    let volatilityAdjustment = 1.0 + (marketConditions.volatility * 0.2);
    let congestionFactor = 1.0 + (marketConditions.congestion * 0.3);
    
    {
      slippageTolerance = params.slippageTolerance * volatilityAdjustment;
      gasMultiplier = params.gasMultiplier * congestionFactor;
      timeoutSeconds = params.timeoutSeconds + Int.abs(Float.toInt(marketConditions.congestion * 10.0));
      routePriority = if (marketConditions.congestion > 0.7) "lowest-gas" else params.routePriority;
      bridgePriority = params.bridgePriority;
    }
  };
  
  // Implement the DynamicRoutingParameters class
  public class DynamicRoutingParameters() {
    // Get dynamic route parameters based on token pair and amount
    public func getDynamicRouteParameters(
      fromTokenSymbol: Text,
      toTokenSymbol: Text,
      amount: Float
    ): async ParameterSet {
      // Analyze token pair characteristics
      let isStablePair = (Text.contains(fromTokenSymbol, #text "USD") or Text.contains(fromTokenSymbol, #text "usdc")) 
                        and (Text.contains(toTokenSymbol, #text "USD") or Text.contains(toTokenSymbol, #text "usdc"));
      
      let isCrossChain = Text.contains(fromTokenSymbol, #text ":") and Text.contains(toTokenSymbol, #text ":");
      
      // Adjust parameters based on amount size and token characteristics
      let baseSlippage = if (amount > 100000.0) { 0.1 } else { 0.5 }; // Lower slippage for large amounts
      let slippageTolerance = if (isStablePair) { baseSlippage * 0.5 } else { baseSlippage };
      
      let gasMultiplier = if (isCrossChain) { 1.5 } else { 1.05 };
      let timeoutSeconds = if (isCrossChain) { 600 } else { 300 };
      
      return {
        slippageTolerance = slippageTolerance;
        gasMultiplier = gasMultiplier;
        timeoutSeconds = timeoutSeconds;
        routePriority = if (amount > 50000.0) { "cost_optimized" } else { "balanced" };
        bridgePriority = if (isCrossChain) { ?"fast" } else { null };
      };
    };
    
    // Core functionality for dynamic parameter adjustment
    public func updateParameters(
      params: ParameterSet,
      txResult: {
        executionTime: Int;
        gasUsed: Float;
        slippage: Float;
        success: Bool;
      }
    ): ParameterSet {
      // Simple implementation - in real system this would use AI feedback
      if (not txResult.success) {
        return {
          slippageTolerance = params.slippageTolerance * 1.1;
          gasMultiplier = params.gasMultiplier * 1.05;
          timeoutSeconds = params.timeoutSeconds + 5;
          routePriority = params.routePriority;
          bridgePriority = params.bridgePriority;
        };
      } else {
        return params;
      };
    };
        
    // Get token pair specific recommendations
    public func getTokenPairRecommendation(
      fromTokenSymbol: Text, 
      toTokenSymbol: Text
    ): async {
      gasMultiplier: Float;
      slippageTolerance: Float;
      recommendedRoute: Text;
      recommendedBridge: ?Text;
    } {
      // Analyze token characteristics
      let fromIsStable = Text.contains(fromTokenSymbol, #text "USD") or Text.contains(fromTokenSymbol, #text "usdc");
      let toIsStable = Text.contains(toTokenSymbol, #text "USD") or Text.contains(toTokenSymbol, #text "usdc");
      
      let fromChain = if (Text.contains(fromTokenSymbol, #text "eth:")) { "ETH" } 
                     else if (Text.contains(fromTokenSymbol, #text "sol:")) { "SOL" }
                     else { "ICP" };
      let toChain = if (Text.contains(toTokenSymbol, #text "eth:")) { "ETH" }
                   else if (Text.contains(toTokenSymbol, #text "sol:")) { "SOL" }
                   else { "ICP" };
      
      let isCrossChain = fromChain != toChain;
      let isBothStable = fromIsStable and toIsStable;
      
      return {
        gasMultiplier = if (isCrossChain) { 1.5 } else { 1.1 };
        slippageTolerance = if (isBothStable) { 0.1 } else { 0.5 };
        recommendedRoute = if (isCrossChain) { "multi_hop" } else { "direct" };
        recommendedBridge = if (isCrossChain) { ?"wormhole" } else { null };
      };
    };
    
    // Apply dynamic parameters to slippage calculation
    public func calculateDynamicSlippage(
      baseSlippage: Float,
      dynamicParams: ParameterSet
    ) : Float {
      return baseSlippage * dynamicParams.slippageTolerance;
    };
    
    // Apply dynamic parameters to gas calculation
    public func calculateDynamicGas(
      baseGas: Float,
      dynamicParams: ParameterSet
    ) : Float {
      return baseGas * dynamicParams.gasMultiplier;
    };
    
    // Apply dynamic parameters to route type selection
    public func applyDynamicRouteWeights(
      routes: [(Text, Float)], // (routeType, baseScore)
      dynamicParams: ParameterSet
    ) : [(Text, Float)] {
      // Apply dynamic parameter adjustments based on gas priority and route preference
      let gasBonus = if (dynamicParams.routePriority == "lowest-gas") { 0.2 } else { 0.0 };
      let speedBonus = if (dynamicParams.routePriority == "fastest") { 0.15 } else { 0.0 };
      
      let adjustedRoutes = Array.map<(Text, Float), (Text, Float)>(routes, func((routeType, score)) {
        let adjustment = if (routeType == "direct") { gasBonus + speedBonus }
                        else if (routeType == "single_hop") { gasBonus * 0.5 }
                        else { 0.0 };
        (routeType, score + adjustment)
      });
      
      return adjustedRoutes;
    };
    
    // Apply dynamic parameters to bridge selection
    public func applyDynamicBridgeWeights(
      bridges: [(Text, Float)], // (bridgeName, baseScore)
      dynamicParams: ParameterSet
    ) : [(Text, Float)] {
      // Apply bridge priority from dynamic parameters
      let priorityBridge = dynamicParams.bridgePriority;
      
      let adjustedBridges = Array.map<(Text, Float), (Text, Float)>(bridges, func((bridgeName, score)) {
        switch (priorityBridge) {
          case (?preferred) {
            if (Text.contains(bridgeName, #text preferred)) {
              (bridgeName, score + 0.3) // Boost preferred bridge
            } else {
              (bridgeName, score)
            }
          };
          case (null) { (bridgeName, score) };
        }
      });
      
      return adjustedBridges;
    };
    
    // Get timeout with dynamic adjustment
    public func getDynamicTimeout(
      baseTimeout: Float,
      dynamicParams: ParameterSet
    ) : Float {
      // Use the dynamically calculated timeout unless it's too extreme
      let minTimeout : Float = 30.0; // Minimum 30 seconds
      let maxTimeout : Float = 600.0; // Maximum 10 minutes
      
      return Float.max(minTimeout, Float.min(maxTimeout, Float.fromInt(dynamicParams.timeoutSeconds)));
    };
  };
}