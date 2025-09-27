// Gas Optimization Strategies Module

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import HashMap "mo:base/HashMap";
import Option "mo:base/Option";

import GasPricePrediction "./gas_price_prediction";

module {
  public type ChainId = Text;
  
  public type GasStrategy = {
    #fastest;
    #fast;
    #standard;
    #economic;
    #minimal;
    #custom : Float;
  };

  public type GasOptimizationParams = {
    strategy : GasStrategy;
    maxWaitTime : ?Nat;
    customMultiplier : ?Float;
    urgency : ?{
      #low;
      #medium;
      #high;
      #critical;
    };
    chainSpecificParams : ?[(ChainId, {
      #eip1559 : {
        maxFeePerGas : Float;
        maxPriorityFeePerGas : Float;
      };
      #legacy : {
        gasPrice : Float;
      };
      #custom : [(Text, Float)];
    })];
  };
  
  public type OptimizedGasParams = {
    chainId : ChainId;
    strategy : GasStrategy;
    eip1559 : ?{
      maxFeePerGas : Float;
      maxPriorityFeePerGas : Float;
    };
    legacyGasPrice : ?Float;
    estimatedWaitTime : Nat;
    confidence : Float;
    customParams : ?[(Text, Float)];
    gasLimit : ?Nat;
    estimatedCost : Float;
  };

  public type GasMarketCondition = {
    #veryCongested;
    #congested;
    #normal;
    #quiet;
    #veryQuiet;
  };

  public type GasOptimizationResult = {
    optimizedParams : OptimizedGasParams;
    alternatives : [OptimizedGasParams];
    marketCondition : GasMarketCondition;
    recommendation : Text;
    potentialSavings : Float;
    timeframePrediction : [(Text, Float)];
  };

  // Get multiplier for a specific strategy
  private func getStrategyMultiplier(strategy : GasStrategy) : Float {
    switch (strategy) {
      case (#fastest) { 2.0 };
      case (#fast) { 1.5 };
      case (#standard) { 1.0 };
      case (#economic) { 0.8 };
      case (#minimal) { 0.6 };
      case (#custom(multiplier)) { multiplier };
    };
  };
  
  // Get estimated wait time for a specific strategy
  private func getEstimatedWaitTime(strategy : GasStrategy) : Nat {
    switch (strategy) {
      case (#fastest) { 5 };
      case (#fast) { 15 };
      case (#standard) { 30 };
      case (#economic) { 60 };
      case (#minimal) { 120 };
      case (#custom(_)) { 30 };
    };
  };
  
  // Get urgency multiplier
  private func getUrgencyMultiplier(urgency : { #low; #medium; #high; #critical }) : Float {
    switch (urgency) {
      case (#low) { 0.8 };
      case (#medium) { 1.0 };
      case (#high) { 1.3 };
      case (#critical) { 2.0 };
    };
  };
  
  // Check if two gas strategies are equal
  private func gasStrategyEqual(a : GasStrategy, b : GasStrategy) : Bool {
    switch (a, b) {
      case (#fastest, #fastest) { true };
      case (#fast, #fast) { true };
      case (#standard, #standard) { true };
      case (#economic, #economic) { true };
      case (#minimal, #minimal) { true };
      case (#custom(valA), #custom(valB)) { valA == valB };
      case _ { false };
    };
  };

  // Get optimized gas parameters for a specific chain and strategy
  public func getOptimizedGasParams(
    chainId : ChainId,
    params : GasOptimizationParams
  ) : async OptimizedGasParams {
    // Placeholder implementation - in reality would call price oracles
    let strategyMultiplier = getStrategyMultiplier(params.strategy);
    let estimatedWaitTime = getEstimatedWaitTime(params.strategy);
    
    {
      chainId = chainId;
      strategy = params.strategy;
      eip1559 = null;
      legacyGasPrice = ?25.0;
      estimatedWaitTime = estimatedWaitTime;
      confidence = 0.85;
      customParams = null;
      gasLimit = null;
      estimatedCost = 25.0 * 21000.0 * strategyMultiplier;
    };
  };
  
  // Get the recommended strategy based on market conditions
  public func getRecommendedStrategy(chainId : ChainId) : async GasStrategy {
    #standard;
  };
  
  // Generate recommendation text based on parameters and market condition
  private func generateRecommendation(
    params : OptimizedGasParams,
    marketCondition : GasMarketCondition
  ) : Text {
    "Use " # debug_show(params.strategy) # " gas strategy for optimal transaction cost and speed.";
  };
  
  // Simplified gas optimization result
  public func getGasOptimizationResult(
    chainId : ChainId,
    params : GasOptimizationParams
  ) : async GasOptimizationResult {
    let optimizedParams = await getOptimizedGasParams(chainId, params);
    
    {
      optimizedParams = optimizedParams;
      alternatives = [];
      marketCondition = #normal;
      recommendation = generateRecommendation(optimizedParams, #normal);
      potentialSavings = 0.0;
      timeframePrediction = [("Now", 25.0), ("15m", 25.0)];
    };
  };
};
