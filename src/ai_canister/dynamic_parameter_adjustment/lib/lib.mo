// Dynamic Parameter Adjustment Module
// This module enables real-time parameter adjustments based on AI feedback
// from transaction success/failure and performance metrics

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Time "mo:base/Time";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Debug "mo:base/Debug";
import Error "mo:base/Error";

import MLModels "../ml_models";
import ReinforcementLearning "../reinforcement_learning";
import TokenEmbeddings "../token_embeddings";

module {
  
  // ============================================================================
  // TYPES
  // ============================================================================
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================

  // Transaction outcome for feedback
  public type TransactionOutcome = {
    #Success;
    #Failure;
    #Partial;
  };

  // Transaction feedback record
  public type TransactionFeedback = {
    transactionId: Text;
    fromToken: Text;
    toToken: Text;
    amount: Float;
    routeType: Text;
    bridgeName: ?Text;
    executionTime: Float;
    gasUsed: Float;
    slippage: Float;
    outcome: TransactionOutcome;
    timestamp: Int;
  };

  // Parameter category for adjustments
  public type ParameterCategory = {
    #Slippage;
    #Gas;
    #RouteSelection;
    #BridgeSelection;
    #TokenWeights;
    #TimeoutSettings;
  };

  // Parameter adjustment recommendation
  public type ParameterAdjustment = {
    category: ParameterCategory;
    parameterName: Text;
    currentValue: Float;
    suggestedValue: Float;
    confidenceScore: Float;
    reasoning: Text;
  };

  // System performance metrics
  public type SystemPerformanceMetrics = {
    successRate: Float;
    averageExecutionTime: Float;
    averageGasUsage: Float;
    averageSlippage: Float;
    routeEfficiencyScore: Float;
  };
  
  // Learning rate configuration
  public type LearningRateConfig = {
    initialLearningRate: Float;
    decayRate: Float;
    minLearningRate: Float;
  };

  // ============================================================================
  // PRIVATE STATE
  // Dynamic Parameter Adjustment Class
  public class DynamicParameterAdjustment() = {
  
    // Buffer of recent transaction feedback
    private let recentTransactions = Buffer.Buffer<TransactionFeedback>(1000);
    
    // HashMap for token pair performance metrics
    private let tokenPairMetrics = HashMap.HashMap<Text, SystemPerformanceMetrics>(
      100, Text.equal, Text.hash
    );
    
    // HashMap for route type performance metrics
    private let routeTypeMetrics = HashMap.HashMap<Text, SystemPerformanceMetrics>(
      10, Text.equal, Text.hash
    );
    
    // HashMap for bridge performance metrics
    private let bridgeMetrics = HashMap.HashMap<Text, SystemPerformanceMetrics>(
      20, Text.equal, Text.hash
    );
    
    // Learning rate configuration
    private let learningRateConfig : LearningRateConfig = {
      initialLearningRate = 0.05;
      decayRate = 0.999;
      minLearningRate = 0.001;
    };
    
    // Current learning rate
    private var currentLearningRate : Float = 0.05;
    
    // Exploration rate (epsilon) for exploration vs. exploitation
    private var explorationRate : Float = 0.1;
    
    // Last update timestamp
    private var lastUpdateTime : Int = Time.now();
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================

  // Record transaction feedback for learning
  public func recordTransactionFeedback(feedback: TransactionFeedback) : () {
    // Add to recent transactions buffer
    recentTransactions.add(feedback);
    
    // If buffer exceeds capacity, remove oldest entries
    while (recentTransactions.size() > 1000) {
      let _ = recentTransactions.remove(0);
    };
    
    // Update token pair key
    let tokenPairKey = feedback.fromToken # ":" # feedback.toToken;
    
    // Update metrics for this token pair
    updateMetricsForKey(tokenPairKey, feedback, tokenPairMetrics);
    
    // Update metrics for this route type
    updateMetricsForKey(feedback.routeType, feedback, routeTypeMetrics);
    
    // Update bridge metrics if applicable
    switch (feedback.bridgeName) {
      case (?name) {
        updateMetricsForKey(name, feedback, bridgeMetrics);
      };
      case (null) {
        // No bridge used
      };
    };
    
    // Update learning rate
    updateLearningRate();
    
    // Reduce exploration rate over time
    updateExplorationRate();
  };

  // Get parameter adjustments based on recent feedback
  public func getParameterAdjustments() : [ParameterAdjustment] {
    // Only proceed if we have enough data
    if (recentTransactions.size() < 10) {
      return [];
    };
    
    // Initialize results buffer
    let adjustments = Buffer.Buffer<ParameterAdjustment>(10);
    
    // Get slippage tolerance adjustment
    let slippageAdjustment = calculateSlippageAdjustment();
    adjustments.add(slippageAdjustment);
    
    // Get gas price adjustment
    let gasAdjustment = calculateGasAdjustment();
    adjustments.add(gasAdjustment);
    
    // Get timeout settings adjustment
    let timeoutAdjustment = calculateTimeoutAdjustment();
    adjustments.add(timeoutAdjustment);
    
    // Get route selection weight adjustments
    let routeAdjustments = calculateRouteSelectionAdjustments();
    for (adjustment in routeAdjustments.vals()) {
      adjustments.add(adjustment);
    };
    
    // Get bridge selection weight adjustments if we have bridge data
    if (bridgeMetrics.size() > 0) {
      let bridgeAdjustments = calculateBridgeSelectionAdjustments();
      for (adjustment in bridgeAdjustments.vals()) {
        adjustments.add(adjustment);
      };
    };
    
    // Return array of adjustments
    return Buffer.toArray(adjustments);
  };
  
  // Apply reinforcement learning to optimize route parameters
  public func optimizeRouteParameters(
    fromToken: Text,
    toToken: Text,
    amount: Float
  ) : async {
    slippageTolerance: Float;
    gasMultiplier: Float;
    timeoutSeconds: Float;
    routeTypeWeights: [(Text, Float)];
    bridgeWeights: [(Text, Float)];
  } {
    // Create features for the reinforcement learning model
    let features = {
      fromToken = fromToken;
      toToken = toToken;
      amount = amount;
      timestamp = Time.now();
    };
    
    // Get optimal parameters from reinforcement learning model
    let optimal = await ReinforcementLearning.getOptimalParameters(features);
    
    // Return optimized parameters
    return {
      slippageTolerance = optimal.slippageTolerance;
      gasMultiplier = optimal.gasMultiplier;
      timeoutSeconds = optimal.timeoutSeconds;
      routeTypeWeights = optimal.routeTypeWeights;
      bridgeWeights = optimal.bridgeWeights;
    };
  };
  
  // Get system performance metrics
  public func getSystemPerformanceMetrics() : SystemPerformanceMetrics {
    // Calculate overall system metrics from recent transactions
    var totalSuccess = 0;
    var totalExecutionTime : Float = 0;
    var totalGasUsage : Float = 0;
    var totalSlippage : Float = 0;
    var routeEfficiency : Float = 0;
    
    let transactions = recentTransactions.toArray();
    
    for (tx in transactions.vals()) {
      if (tx.outcome == #Success) {
        totalSuccess += 1;
      };
      
      totalExecutionTime += tx.executionTime;
      totalGasUsage += tx.gasUsed;
      totalSlippage += tx.slippage;
    };
    
    let txCount = Float.fromInt(transactions.size());
    let successRate = if (txCount > 0) {
      Float.fromInt(totalSuccess) / txCount;
    } else {
      0.0;
    };
    
    // Calculate route efficiency as a ratio of execution time to gas usage
    // Lower is better (faster execution with less gas)
    let routeEfficiency = if (txCount > 0 and totalGasUsage > 0) {
      (totalExecutionTime / txCount) / (totalGasUsage / txCount);
    } else {
      0.0;
    };
    
    return {
      successRate = successRate;
      averageExecutionTime = if (txCount > 0) { totalExecutionTime / txCount } else { 0.0 };
      averageGasUsage = if (txCount > 0) { totalGasUsage / txCount } else { 0.0 };
      averageSlippage = if (txCount > 0) { totalSlippage / txCount } else { 0.0 };
      routeEfficiencyScore = 1.0 / (1.0 + routeEfficiency); // Normalize to 0-1 range, higher is better
    };
  };
  
  // Get the current learning rate
  public func getCurrentLearningRate() : Float {
    return currentLearningRate;
  };
  
  // Get the current exploration rate
  public func getExplorationRate() : Float {
    return explorationRate;
  };
  
  // Get a recommendation for a specific token pair based on historical data
  public func getTokenPairRecommendation(
    fromToken: Text, 
    toToken: Text
  ) : async {
    recommendedRoute: Text;
    recommendedBridge: ?Text;
    slippageTolerance: Float;
    gasMultiplier: Float;
  } {
    let tokenPairKey = fromToken # ":" # toToken;
    
    // Check if we have data for this specific pair
    let pairMetrics = tokenPairMetrics.get(tokenPairKey);
    
    switch (pairMetrics) {
      case (?metrics) {
        // We have specific data for this pair
        // Get route type with best performance for this pair
        let bestRouteType = getBestRouteType(fromToken, toToken);
        
        // Get bridge with best performance if cross-chain
        let bestBridge = if (isCrossChain(fromToken, toToken)) {
          ?getBestBridge(fromToken, toToken);
        } else {
          null;
        };
        
        return {
          recommendedRoute = bestRouteType;
          recommendedBridge = bestBridge;
          slippageTolerance = calculateOptimalSlippage(metrics.averageSlippage);
          gasMultiplier = calculateOptimalGasMultiplier(metrics.averageGasUsage);
        };
      };
      case (null) {
        // No specific data, use global recommendations
        let globalMetrics = getSystemPerformanceMetrics();
        
        // Default values based on global metrics
        return {
          recommendedRoute = "single_hop"; // Default to single hop
          recommendedBridge = if (isCrossChain(fromToken, toToken)) {
            ?getDefaultBridge(fromToken, toToken);
          } else {
            null;
          };
          slippageTolerance = calculateOptimalSlippage(globalMetrics.averageSlippage);
          gasMultiplier = calculateOptimalGasMultiplier(globalMetrics.averageGasUsage);
        };
      };
    };
  };
  
  // Reset learning parameters (for testing or after major system changes)
  public func resetLearningParameters() : () {
    currentLearningRate := learningRateConfig.initialLearningRate;
    explorationRate := 0.1;
    lastUpdateTime := Time.now();
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Check if operation is cross-chain
  private func isCrossChain(fromToken: Text, toToken: Text) : Bool {
    let fromParts = Text.split(fromToken, #char(':'));
    let toParts = Text.split(toToken, #char(':'));
    
    if (fromParts.size() > 1 and toParts.size() > 1) {
      return fromParts[0] != toParts[0];
    };
    
    return false;
  };
  
  // Get default bridge for a chain pair
  private func getDefaultBridge(fromToken: Text, toToken: Text) : Text {
    let fromChain = Text.split(fromToken, #char(':'))[0];
    let toChain = Text.split(toToken, #char(':'))[0];
    
    // Simple logic - can be enhanced
    if ((fromChain == "ETH" and toChain == "ICP") or
        (fromChain == "ICP" and toChain == "ETH")) {
      return "Axelar";
    } else if ((fromChain == "ETH" and toChain == "SOL") or
               (fromChain == "SOL" and toChain == "ETH")) {
      return "Wormhole";
    } else {
      return "LayerZero";
    };
  };

  // Update metrics for a specific key
  private func updateMetricsForKey(
    key: Text, 
    feedback: TransactionFeedback,
    metricsMap: HashMap.HashMap<Text, SystemPerformanceMetrics>
  ) : () {
    // Get existing metrics or create new ones
    let existingMetrics = switch (metricsMap.get(key)) {
      case (?metrics) { metrics };
      case (null) {
        {
          successRate = 0.0;
          averageExecutionTime = 0.0;
          averageGasUsage = 0.0;
          averageSlippage = 0.0;
          routeEfficiencyScore = 0.0;
        }
      };
    };
    
    // Calculate new success rate
    let newSuccessRate = if (feedback.outcome == #Success) {
      // Moving average with learning rate
      existingMetrics.successRate * (1.0 - currentLearningRate) + 1.0 * currentLearningRate;
    } else if (feedback.outcome == #Partial) {
      existingMetrics.successRate * (1.0 - currentLearningRate) + 0.5 * currentLearningRate;
    } else {
      existingMetrics.successRate * (1.0 - currentLearningRate) + 0.0 * currentLearningRate;
    };
    
    // Update other metrics with moving averages
    let newExecutionTime = existingMetrics.averageExecutionTime * (1.0 - currentLearningRate) + 
                          feedback.executionTime * currentLearningRate;
    
    let newGasUsage = existingMetrics.averageGasUsage * (1.0 - currentLearningRate) + 
                     feedback.gasUsed * currentLearningRate;
    
    let newSlippage = existingMetrics.averageSlippage * (1.0 - currentLearningRate) + 
                     feedback.slippage * currentLearningRate;
    
    // Calculate route efficiency as execution time to gas ratio (lower is better)
    let efficiency = if (feedback.gasUsed > 0) {
      feedback.executionTime / feedback.gasUsed;
    } else {
      feedback.executionTime; // If no gas used, just use time
    };
    
    // Update route efficiency score (convert to 0-1 range where higher is better)
    let newEfficiencyScore = existingMetrics.routeEfficiencyScore * (1.0 - currentLearningRate) + 
                           (1.0 / (1.0 + efficiency)) * currentLearningRate;
    
    // Create updated metrics
    let updatedMetrics = {
      successRate = newSuccessRate;
      averageExecutionTime = newExecutionTime;
      averageGasUsage = newGasUsage;
      averageSlippage = newSlippage;
      routeEfficiencyScore = newEfficiencyScore;
    };
    
    // Update the map
    metricsMap.put(key, updatedMetrics);
  };
  
  // Update learning rate based on time passed
  private func updateLearningRate() : () {
    let now = Time.now();
    let daysPassed = Float.fromInt((now - lastUpdateTime) / (86400 * 1000000000));
    
    // Apply exponential decay to learning rate
    let decayFactor = Float.pow(learningRateConfig.decayRate, daysPassed);
    currentLearningRate := Float.max(
      currentLearningRate * decayFactor,
      learningRateConfig.minLearningRate
    );
    
    // Update last update time
    lastUpdateTime := now;
  };
  
  // Update exploration rate (epsilon) for exploration vs exploitation
  private func updateExplorationRate() : () {
    let now = Time.now();
    let daysPassed = Float.fromInt((now - lastUpdateTime) / (86400 * 1000000000));
    
    // Decrease exploration rate over time, but keep a minimum level
    explorationRate := Float.max(0.01, explorationRate * Float.pow(0.99, daysPassed));
  };
  
  // Calculate slippage adjustment
  private func calculateSlippageAdjustment() : ParameterAdjustment {
    let systemMetrics = getSystemPerformanceMetrics();
    let currentSlippage = 0.005; // Default 0.5%
    
    // Calculate suggested slippage based on average slippage
    let suggestedSlippage = calculateOptimalSlippage(systemMetrics.averageSlippage);
    
    return {
      category = #Slippage;
      parameterName = "slippageTolerance";
      currentValue = currentSlippage;
      suggestedValue = suggestedSlippage;
      confidenceScore = 0.8;
      reasoning = "Adjusted based on recent transaction data showing average slippage of " # 
                 Float.toText(systemMetrics.averageSlippage * 100) # "%";
    };
  };
  
  // Calculate gas adjustment
  private func calculateGasAdjustment() : ParameterAdjustment {
    let systemMetrics = getSystemPerformanceMetrics();
    let currentGasMultiplier = 1.1; // Default 10% buffer
    
    // Calculate suggested gas multiplier based on average gas usage
    let suggestedGasMultiplier = calculateOptimalGasMultiplier(systemMetrics.averageGasUsage);
    
    return {
      category = #Gas;
      parameterName = "gasMultiplier";
      currentValue = currentGasMultiplier;
      suggestedValue = suggestedGasMultiplier;
      confidenceScore = 0.75;
      reasoning = "Adjusted based on recent gas usage patterns and success rate of " # 
                 Float.toText(systemMetrics.successRate * 100) # "%";
    };
  };
  
  // Calculate timeout adjustment
  private func calculateTimeoutAdjustment() : ParameterAdjustment {
    let systemMetrics = getSystemPerformanceMetrics();
    let currentTimeout = 180.0; // Default 3 minutes
    
    // Calculate suggested timeout based on average execution time
    let suggestedTimeout = systemMetrics.averageExecutionTime * 2.0; // 2x average time
    let normalizedTimeout = Float.max(60.0, Float.min(300.0, suggestedTimeout)); // Between 1-5 minutes
    
    return {
      category = #TimeoutSettings;
      parameterName = "transactionTimeout";
      currentValue = currentTimeout;
      suggestedValue = normalizedTimeout;
      confidenceScore = 0.7;
      reasoning = "Timeout adjusted based on average execution time of " # 
                 Float.toText(systemMetrics.averageExecutionTime) # " seconds";
    };
  };
  
  // Calculate route selection adjustments
  private func calculateRouteSelectionAdjustments() : [ParameterAdjustment] {
    // Get performance data for different route types
    let directMetrics = routeTypeMetrics.get("direct");
    let singleHopMetrics = routeTypeMetrics.get("single_hop");
    let multiHopMetrics = routeTypeMetrics.get("multi_hop");
    let crossChainMetrics = routeTypeMetrics.get("cross_chain");
    
    // Default weights
    var directWeight : Float = 1.0;
    var singleHopWeight : Float = 1.0;
    var multiHopWeight : Float = 0.8;
    var crossChainWeight : Float = 0.7;
    
    // Adjust weights based on success rates
    switch (directMetrics) {
      case (?metrics) { directWeight := metrics.successRate * metrics.routeEfficiencyScore; };
      case (null) { /* use default */ };
    };
    
    switch (singleHopMetrics) {
      case (?metrics) { singleHopWeight := metrics.successRate * metrics.routeEfficiencyScore; };
      case (null) { /* use default */ };
    };
    
    switch (multiHopMetrics) {
      case (?metrics) { multiHopWeight := metrics.successRate * metrics.routeEfficiencyScore; };
      case (null) { /* use default */ };
    };
    
    switch (crossChainMetrics) {
      case (?metrics) { crossChainWeight := metrics.successRate * metrics.routeEfficiencyScore; };
      case (null) { /* use default */ };
    };
    
    // Normalize weights
    let totalWeight = directWeight + singleHopWeight + multiHopWeight + crossChainWeight;
    
    if (totalWeight > 0) {
      directWeight := directWeight / totalWeight;
      singleHopWeight := singleHopWeight / totalWeight;
      multiHopWeight := multiHopWeight / totalWeight;
      crossChainWeight := crossChainWeight / totalWeight;
    };
    
    // Create adjustment objects
    let directAdjustment : ParameterAdjustment = {
      category = #RouteSelection;
      parameterName = "directRouteWeight";
      currentValue = 1.0; // Default weight
      suggestedValue = directWeight;
      confidenceScore = 0.75;
      reasoning = "Weight adjusted based on performance metrics of direct routes";
    };
    
    let singleHopAdjustment : ParameterAdjustment = {
      category = #RouteSelection;
      parameterName = "singleHopRouteWeight";
      currentValue = 1.0; // Default weight
      suggestedValue = singleHopWeight;
      confidenceScore = 0.75;
      reasoning = "Weight adjusted based on performance metrics of single-hop routes";
    };
    
    let multiHopAdjustment : ParameterAdjustment = {
      category = #RouteSelection;
      parameterName = "multiHopRouteWeight";
      currentValue = 0.8; // Default weight
      suggestedValue = multiHopWeight;
      confidenceScore = 0.75;
      reasoning = "Weight adjusted based on performance metrics of multi-hop routes";
    };
    
    let crossChainAdjustment : ParameterAdjustment = {
      category = #RouteSelection;
      parameterName = "crossChainRouteWeight";
      currentValue = 0.7; // Default weight
      suggestedValue = crossChainWeight;
      confidenceScore = 0.75;
      reasoning = "Weight adjusted based on performance metrics of cross-chain routes";
    };
    
    return [directAdjustment, singleHopAdjustment, multiHopAdjustment, crossChainAdjustment];
  };
  
  // Calculate bridge selection adjustments
  private func calculateBridgeSelectionAdjustments() : [ParameterAdjustment] {
    let adjustments = Buffer.Buffer<ParameterAdjustment>(5);
    
    // For each bridge in our metrics
    for ((bridgeName, metrics) in bridgeMetrics.entries()) {
      // Calculate a weight based on success rate and efficiency
      let weight = metrics.successRate * metrics.routeEfficiencyScore;
      
      let adjustment : ParameterAdjustment = {
        category = #BridgeSelection;
        parameterName = bridgeName # "BridgeWeight";
        currentValue = 1.0; // Default weight
        suggestedValue = weight;
        confidenceScore = 0.7;
        reasoning = "Weight for " # bridgeName # " bridge adjusted based on " #
                   Float.toText(metrics.successRate * 100) # "% success rate";
      };
      
      adjustments.add(adjustment);
    };
    
    return Buffer.toArray(adjustments);
  };
  
  // Calculate optimal slippage tolerance
  private func calculateOptimalSlippage(averageSlippage: Float) : Float {
    // Add a buffer to the average slippage
    let bufferFactor = 1.5; // 50% buffer
    let calculatedSlippage = averageSlippage * bufferFactor;
    
    // Ensure slippage is within reasonable bounds
    return Float.max(0.001, Float.min(0.05, calculatedSlippage));
  };
  
  // Calculate optimal gas multiplier
  private func calculateOptimalGasMultiplier(averageGas: Float) : Float {
    // The multiplier depends on network congestion and transaction complexity
    // For simplicity, we'll just use a basic calculation
    let baseMultiplier = 1.1; // 10% buffer by default
    
    // Adjust based on average gas
    let gasAdjustment = if (averageGas > 500000.0) {
      0.1; // Add 10% more for high gas transactions
    } else if (averageGas > 200000.0) {
      0.05; // Add 5% more for medium gas transactions
    } else {
      0.0; // No additional adjustment for low gas transactions
    };
    
    return baseMultiplier + gasAdjustment;
  };
  
  // Get best route type for a specific token pair
  private func getBestRouteType(fromToken: Text, toToken: Text) : Text {
    // For cross-chain operations, we need a different approach
    if (isCrossChain(fromToken, toToken)) {
      return "cross_chain";
    };
    
    // Compare route types based on metrics
    let directMetrics = routeTypeMetrics.get("direct");
    let singleHopMetrics = routeTypeMetrics.get("single_hop");
    let multiHopMetrics = routeTypeMetrics.get("multi_hop");
    
    // Calculate scores for each route type
    let directScore = switch (directMetrics) {
      case (?metrics) { metrics.successRate * metrics.routeEfficiencyScore };
      case (null) { 0.5 }; // Default score
    };
    
    let singleHopScore = switch (singleHopMetrics) {
      case (?metrics) { metrics.successRate * metrics.routeEfficiencyScore };
      case (null) { 0.8 }; // Default score
    };
    
    let multiHopScore = switch (multiHopMetrics) {
      case (?metrics) { metrics.successRate * metrics.routeEfficiencyScore };
      case (null) { 0.6 }; // Default score
    };
    
    // Return the route type with highest score
    if (directScore >= singleHopScore and directScore >= multiHopScore) {
      return "direct";
    } else if (singleHopScore >= directScore and singleHopScore >= multiHopScore) {
      return "single_hop";
    } else {
      return "multi_hop";
    };
  };
  
  // Get best bridge for a specific token pair
  private func getBestBridge(fromToken: Text, toToken: Text) : Text {
    var bestBridge = "Axelar"; // Default
    var highestScore : Float = 0;
    
    // Compare all bridges in our metrics
    for ((bridgeName, metrics) in bridgeMetrics.entries()) {
      let score = metrics.successRate * metrics.routeEfficiencyScore;
      
      if (score > highestScore) {
        highestScore := score;
        bestBridge := bridgeName;
      };
    };
    
    return bestBridge;
  };
  
  }; // End of DynamicParameterAdjustment class
};
