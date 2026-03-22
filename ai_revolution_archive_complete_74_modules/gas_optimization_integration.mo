// Gas Optimization Integration Module
// Integrates gas optimization strategies with the Nexus system

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Option "mo:base/Option";
import Time "mo:base/Time";

// Import related modules
import GasOptimizationStrategies "./gas_optimization_strategies";
import GasAwareRouting "./gas_aware_routing";

// Define NexusTypes here since we don't have actual imports
module NexusTypes {
  public type Token = {
    symbol : Text;
    name : Text;
    address : Text;
    decimals : Nat;
    chainId : Text;
  };
  
  public type Hop = {
    // Define hop details here
  };
  
  public type SwapRequest = {
    sourceToken : Token;
    destinationToken : Token;
    sourceAmount : Float;
    slippageTolerance : Float;
  };
  
  public type SwapResponse = {
    sourceToken : Token;
    destinationToken : Token;
    sourceAmount : Float;
    destinationAmount : Float;
    exchangeRate : Float;
    priceImpact : Float;
    path : [Hop];
    estimatedGasCost : Float;
    estimatedTimeToComplete : Nat;
    gasRecommendation : Text;
    slippage : Float;
  };
};

actor GasOptimizationIntegration {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  type ChainId = GasOptimizationStrategies.ChainId;
  type GasStrategy = GasOptimizationStrategies.GasStrategy;
  type OptimizedGasParams = GasOptimizationStrategies.OptimizedGasParams;
  type GasAwareRoutingConfig = GasAwareRouting.GasAwareRoutingConfig;
  type GasAwareRoute = GasAwareRouting.GasAwareRoute;
  
  type NexusSwapRequest = NexusTypes.SwapRequest;
  type NexusSwapResponse = NexusTypes.SwapResponse;
  type NexusToken = NexusTypes.Token;
  
  type UserGasPreference = {
    #fast;
    #standard;
    #economic;
    #custom : Float;
    #automatic;  // Automatically determine based on market conditions
  };
  
  type GasOptimizationSettings = {
    defaultGasPreference : UserGasPreference;
    prioritizeGasCost : Bool;
    gasWeightFactor : Float;  // 0.0 to 1.0, higher values prioritize gas cost over other factors
    includeCrossChainRoutes : Bool;
    enableDynamicGasAdjustment : Bool;  // Automatically adjust gas based on market conditions
  };
  
  type UserSettings = {
    userId : Text;
    gasPreference : UserGasPreference;
    maxSlippagePercent : Float;
    defaultTransactionDeadlineMinutes : Nat;
  };

  // ============================================================================
  // STATE
  // ============================================================================
  
  // Global settings
  private stable var globalSettings : GasOptimizationSettings = {
    defaultGasPreference = #standard;
    prioritizeGasCost = true;
    gasWeightFactor = 0.3;  // 30% weight to gas costs
    includeCrossChainRoutes = true;
    enableDynamicGasAdjustment = true;
  };
  
  // User settings map
  private let userSettings = HashMap.HashMap<Text, UserSettings>(100, Text.equal, Text.hash);
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Enhance a swap request with gas optimization
  public func enhanceSwapWithGasOptimization(
    request : NexusSwapRequest,
    userId : ?Text
  ) : async NexusSwapResponse {
    // Get user settings or use defaults
    let settings = getUserSettingsOrDefault(userId);
    
    // Convert Nexus tokens to GasAwareRouting tokens
    let sourceToken = convertNexusTokenToRoutingToken(request.sourceToken);
    let destinationToken = convertNexusTokenToRoutingToken(request.destinationToken);
    
    // Create gas aware routing config
    let gasConfig : GasAwareRoutingConfig = {
      prioritizeGasCost = globalSettings.prioritizeGasCost;
      gasWeightFactor = globalSettings.gasWeightFactor;
      userGasPreference = ?convertUserPreferenceToGasStrategy(settings.gasPreference);
      maxSlippagePercent = settings.maxSlippagePercent;
      deadline = ?calculateDeadline(settings.defaultTransactionDeadlineMinutes);
      bridgeWeightPenalty = if (globalSettings.includeCrossChainRoutes) 1.2 else 5.0;  // High penalty to avoid bridges if disabled
    };
    
    // Find gas-aware route
    let gasAwareRoute = await GasAwareRouting.findGasAwareRoute(
      sourceToken,
      destinationToken,
      request.sourceAmount,
      gasConfig
    );
    
    // Convert gas-aware route to Nexus swap response
    convertGasAwareRouteToNexusResponse(gasAwareRoute, request);
  };
  
  // Update user gas preferences
  public func updateUserGasPreferences(
    userId : Text,
    preferences : {
      gasPreference : ?UserGasPreference;
      maxSlippagePercent : ?Float;
      defaultTransactionDeadlineMinutes : ?Nat;
    }
  ) : async () {
    // Get existing settings or create default
    var settings = switch (userSettings.get(userId)) {
      case (null) {
        {
          userId = userId;
          gasPreference = #standard;
          maxSlippagePercent = 0.5;  // 0.5% default slippage
          defaultTransactionDeadlineMinutes = 20;  // 20 minutes default deadline
        };
      };
      case (?existingSettings) { existingSettings };
    };
    
    // Update settings with new values if provided
    if (preferences.gasPreference != null) {
      settings := {
        userId = userId;
        gasPreference = Option.get(preferences.gasPreference, settings.gasPreference);
        maxSlippagePercent = settings.maxSlippagePercent;
        defaultTransactionDeadlineMinutes = settings.defaultTransactionDeadlineMinutes;
      };
    };
    
    if (preferences.maxSlippagePercent != null) {
      settings := {
        userId = userId;
        gasPreference = settings.gasPreference;
        maxSlippagePercent = Option.get(preferences.maxSlippagePercent, settings.maxSlippagePercent);
        defaultTransactionDeadlineMinutes = settings.defaultTransactionDeadlineMinutes;
      };
    };
    
    if (preferences.defaultTransactionDeadlineMinutes != null) {
      settings := {
        userId = userId;
        gasPreference = settings.gasPreference;
        maxSlippagePercent = settings.maxSlippagePercent;
        defaultTransactionDeadlineMinutes = Option.get(preferences.defaultTransactionDeadlineMinutes, settings.defaultTransactionDeadlineMinutes);
      };
    };
    
    // Save updated settings
    userSettings.put(userId, settings);
  };
  
  // Get recommended gas strategy for a chain based on current market conditions
  public func getRecommendedGasStrategy(chainId : ChainId) : async GasStrategy {
    await GasOptimizationStrategies.getRecommendedStrategy(chainId);
  };
  
  // Update global gas optimization settings
  public func updateGlobalSettings(newSettings : GasOptimizationSettings) : async () {
    globalSettings := newSettings;
  };

  // ============================================================================
  // HELPER FUNCTIONS
  // ============================================================================
  
  // Get user settings or return default
  private func getUserSettingsOrDefault(userId : ?Text) : UserSettings {
    switch (userId) {
      case (null) {
        {
          userId = "default";
          gasPreference = globalSettings.defaultGasPreference;
          maxSlippagePercent = 0.5;  // 0.5% default slippage
          defaultTransactionDeadlineMinutes = 20;  // 20 minutes default deadline
        };
      };
      case (?id) {
        switch (userSettings.get(id)) {
          case (null) {
            {
              userId = id;
              gasPreference = globalSettings.defaultGasPreference;
              maxSlippagePercent = 0.5;  // 0.5% default slippage
              defaultTransactionDeadlineMinutes = 20;  // 20 minutes default deadline
            };
          };
          case (?settings) { settings };
        };
      };
    };
  };
  
  // Convert user preference to gas strategy
  private func convertUserPreferenceToGasStrategy(preference : UserGasPreference) : GasStrategy {
    switch (preference) {
      case (#fast) { #fast };
      case (#standard) { #standard };
      case (#economic) { #economic };
      case (#custom(value)) { #custom(value) };
      case (#automatic) {
        // In reality, would determine based on current conditions
        // For now, default to standard
        #standard;
      };
    };
  };
  
  // Calculate deadline based on minutes from now
  private func calculateDeadline(minutes : Nat) : Time.Time {
    Time.now() + (Int.fromNat(minutes) * 60 * 1000000000);
  };
  
  // Convert Nexus token to routing token
  private func convertNexusTokenToRoutingToken(token : NexusToken) : GasAwareRouting.Token {
    {
      symbol = token.symbol;
      name = token.name;
      address = token.address;
      decimals = token.decimals;
      chainId = token.chainId;
    };
  };
  
  // Convert gas-aware route to Nexus swap response
  private func convertGasAwareRouteToNexusResponse(
    gasRoute : GasAwareRoute,
    originalRequest : NexusSwapRequest
  ) : NexusSwapResponse {
    {
      sourceToken = originalRequest.sourceToken;
      destinationToken = originalRequest.destinationToken;
      sourceAmount = originalRequest.sourceAmount;
      destinationAmount = gasRoute.route.outputAmount;
      exchangeRate = gasRoute.route.outputAmount / originalRequest.sourceAmount;
      priceImpact = gasRoute.route.totalPriceImpact * 100.0;  // Convert to percentage
      path = convertPathToNexusFormat(gasRoute.route);
      estimatedGasCost = gasRoute.totalGasCost;
      estimatedTimeToComplete = gasRoute.estimatedTimeToComplete;
      gasRecommendation = gasRoute.recommendation;
      slippage = gasRoute.slippageImpact * 100.0;  // Convert to percentage
    };
  };
  
  // Convert route path to Nexus format
  private func convertPathToNexusFormat(route : GasAwareRouting.MultiHopRoute) : [NexusTypes.Hop] {
    // In a real implementation, this would convert the route to Nexus format
    // For simplicity, return an empty array for now
    [];
  };
};
