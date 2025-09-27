// =========================================================================
// File: src/zenswap/ai_data_collection.mo
//
// AI Data Collection System for Zenswap
// This module collects and processes transaction data to train AI models
// for route optimization, slippage prediction, and cross-chain operations.
//
// =========================================================================

import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Char "mo:base/Char";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

module {
  // =========================================================================
  // 📊 DATA COLLECTION TYPES
  // =========================================================================

  // Enhanced transaction data for AI training
  public type AITrainingData = {
    // Basic transaction info (linked to TransactionRecord)
    txId: Nat;
    timestamp: Int;
    fromToken: Principal;
    toToken: Principal;
    amountIn: Nat;
    amountOut: Nat;
    
    // AI-specific metrics
    routingSuccess: Bool;          // Whether the chosen route executed successfully
    routePredictionAccuracy: Float; // How close was prediction to actual outcome (0-1)
    initialEstimatedOutput: Nat;   // What the system predicted before execution
    slippagePredicted: Float;      // Predicted slippage percentage
    slippageActual: Float;         // Actual slippage experienced
    alternativeRoutesConsidered: Nat; // Number of alternative routes evaluated
    selectedRouteRank: Nat;        // Was this the #1 predicted route or a fallback?
    
    // Market conditions during execution
    marketVolatility: Float;       // Market volatility index at execution time
    poolLiquidity: Nat;            // Liquidity in the pool at time of execution
    gasPrice: Nat;                 // Gas price at time of execution
    blockTime: Nat;                // Block time (ms) at execution
    
    // Cross-chain data if applicable
    crossChainLatency: ?Nat;       // Latency for cross-chain operations (ms)
    bridgeUsed: ?Text;             // Bridge protocol used if cross-chain
    destinationChainCongestion: ?Float; // Congestion on destination chain (0-1)
    
    // Vector embeddings for similarity search
    // These would be computed by the AI canister later
    routePatternEmbedding: ?[Float]; // Vector embedding of the route pattern
    tokenPairEmbedding: ?[Float];    // Vector embedding of the token pair relationship
  };
  
  // Enhanced token pair data for AI analysis
  public type TokenPairAIData = {
    fromToken: Principal;
    toToken: Principal;
    averageSlippage: Float;
    averageExecutionTime: Nat;
    liquidity24h: Nat;
    volume24h: Nat;
    volatility24h: Float;
    priceImpactFactor: Float;  // How sensitive is price to swap volume
    optimalRoutes: [Text];     // Top performing route patterns
    failureRate: Float;        // Rate of failed transactions
    lastUpdated: Int;
  };
  
  // Chain-specific metrics for cross-chain optimization
  public type ChainMetrics = {
    chainId: Text;             // Chain identifier
    avgBlockTime: Nat;         // Average block time in ms
    avgGasPrice: Nat;          // Average gas price
    congestion: Float;         // Network congestion (0-1)
    reliabilityScore: Float;   // Chain reliability score (0-1)
    transactionCount24h: Nat;  // Total transactions in last 24h
    bridgeLatencies: [(Text, Nat)]; // Bridge protocol -> avg latency (ms)
    lastUpdated: Int;
  };
  
  // Bridge performance metrics
  public type BridgePerformance = {
    bridgeName: Text;
    sourceChain: Text;
    destinationChain: Text;
    averageTime: Nat;          // Average time to complete (ms)
    successRate: Float;        // Success rate (0-1)
    averageCost: Nat;          // Average cost in gas
    volumeLast24h: Nat;        // Volume in last 24h
    failureReasons: [(Text, Nat)]; // Reason -> count
    lastUpdated: Int;
  };
  
  // AI model training status
  public type ModelTrainingStatus = {
    modelId: Text;
    modelType: Text;           // "route_optimizer", "slippage_predictor", etc.
    lastTrainedTimestamp: Int;
    dataPointsUsed: Nat;
    accuracy: Float;           // Model accuracy (0-1)
    status: {#Training; #Ready; #Failed: Text;};
    hyperparameters: [(Text, Text)];
  };

  // =========================================================================
  // 📡 DATA COLLECTION FUNCTIONS
  // =========================================================================
  
  // Process transaction data for AI training
  public func processTransactionForAI(
    txId: Nat,
    timestamp: Int,
    fromToken: Principal,
    toToken: Principal,
    amountIn: Nat,
    amountOut: Nat,
    estimatedOutput: Nat,
    routeSuccess: Bool,
    routeType: Text,
    predictedSlippage: Float,
    executionTime: Nat,
    gasUsed: Nat,
    crossChainInfo: ?{bridgeUsed: Text; latency: Nat},
    marketConditions: {volatility: Float; liquidity: Nat}
  ) : AITrainingData {
    
    // Calculate actual slippage
    let slippageActual = if (estimatedOutput > 0 and amountOut <= estimatedOutput) {
      Float.fromInt(Int.abs(estimatedOutput - amountOut)) / Float.fromInt(estimatedOutput) * 100.0
    } else {
      0.0 // No slippage or positive slippage
    };
    
    // Calculate prediction accuracy (higher is better)
    let routePredictionAccuracy = if (estimatedOutput > 0) {
      let ratio = Float.fromInt(amountOut) / Float.fromInt(estimatedOutput);
      if (ratio > 1.0) {
        // We got more than predicted (great!)
        1.0
      } else {
        // We got less than predicted, calculate accuracy
        ratio
      }
    } else {
      0.0
    };
    
    // Default rank is 1 (first choice)
    let selectedRouteRank = 1;
    
    // Create AITrainingData record
    let trainingData : AITrainingData = {
      txId = txId;
      timestamp = timestamp;
      fromToken = fromToken;
      toToken = toToken;
      amountIn = amountIn;
      amountOut = amountOut;
      routingSuccess = routeSuccess;
      routePredictionAccuracy = routePredictionAccuracy;
      initialEstimatedOutput = estimatedOutput;
      slippagePredicted = predictedSlippage;
      slippageActual = slippageActual;
      alternativeRoutesConsidered = 3; // Default value, should be provided in real implementation
      selectedRouteRank = selectedRouteRank;
      marketVolatility = marketConditions.volatility;
      poolLiquidity = marketConditions.liquidity;
      gasPrice = gasUsed; // Using gasUsed as a proxy for gas price
      blockTime = executionTime; // Using execution time as a proxy
      crossChainLatency = switch (crossChainInfo) {
        case (null) { null };
        case (?info) { ?info.latency };
      };
      bridgeUsed = switch (crossChainInfo) {
        case (null) { null };
        case (?info) { ?info.bridgeUsed };
      };
      destinationChainCongestion = null; // Would need to be collected separately
      routePatternEmbedding = null; // Would be computed by AI canister
      tokenPairEmbedding = null;    // Would be computed by AI canister
    };
    
    trainingData
  };
  
  // Update token pair AI data with new transaction information
  public func updateTokenPairData(
    existingData: ?TokenPairAIData,
    newTransaction: AITrainingData,
    currentTime: Int
  ) : TokenPairAIData {
    
    // If we have existing data, update it; otherwise create new data
    switch (existingData) {
      case (null) {
        // Create new token pair data
        {
          fromToken = newTransaction.fromToken;
          toToken = newTransaction.toToken;
          averageSlippage = newTransaction.slippageActual;
          averageExecutionTime = newTransaction.blockTime;
          liquidity24h = newTransaction.poolLiquidity;
          volume24h = newTransaction.amountIn;
          volatility24h = newTransaction.marketVolatility;
          priceImpactFactor = calculatePriceImpactFactor(newTransaction);
          optimalRoutes = [getRouteDescription(newTransaction)];
          failureRate = if (newTransaction.routingSuccess) 0.0 else 1.0;
          lastUpdated = currentTime;
        }
      };
      case (?data) {
        // Update existing data with exponential moving average
        // Weight recent transactions more heavily
        let alpha : Float = 0.3; // Weight for new data
        
        // Calculate updated values
        let newAvgSlippage = data.averageSlippage * (1.0 - alpha) + newTransaction.slippageActual * alpha;
        let newAvgExecTime = Int.abs(Float.toInt(Float.fromInt(data.averageExecutionTime) * (1.0 - alpha) + 
                              Float.fromInt(newTransaction.blockTime) * alpha));
        
        // Add volume
        let newVolume = data.volume24h + newTransaction.amountIn;
        
        // Update failure rate
        let successCount = if (newTransaction.routingSuccess) 1.0 else 0.0;
        let newFailureRate = data.failureRate * (1.0 - alpha) + (1.0 - successCount) * alpha;
        
        // Update optimal routes (keep track of best performing routes)
        let routeDesc = getRouteDescription(newTransaction);
        let updatedRoutes = if (newTransaction.routePredictionAccuracy > 0.95) {
          // This was a good route, add to optimal routes if not already there
          if (Array.find<Text>(data.optimalRoutes, func(r) { r == routeDesc }) == null) {
            Array.append(data.optimalRoutes, [routeDesc])
          } else {
            data.optimalRoutes
          }
        } else {
          data.optimalRoutes
        };
        
        // Return updated data
        {
          fromToken = data.fromToken;
          toToken = data.toToken;
          averageSlippage = newAvgSlippage;
          averageExecutionTime = newAvgExecTime;
          liquidity24h = newTransaction.poolLiquidity; // Use latest liquidity data
          volume24h = newVolume;
          volatility24h = data.volatility24h * (1.0 - alpha) + newTransaction.marketVolatility * alpha;
          priceImpactFactor = data.priceImpactFactor * (1.0 - alpha) + calculatePriceImpactFactor(newTransaction) * alpha;
          optimalRoutes = updatedRoutes;
          failureRate = newFailureRate;
          lastUpdated = currentTime;
        }
      };
    }
  };
  
  // Update chain metrics with new transaction information
  public func updateChainMetrics(
    chainId: Text,
    existingMetrics: ?ChainMetrics,
    blockTime: Nat,
    gasPrice: Nat,
    transactionSuccess: Bool,
    bridgeInfo: ?{bridgeName: Text; latency: Nat},
    currentTime: Int
  ) : ChainMetrics {
    
    // If we have existing metrics, update them; otherwise create new metrics
    switch (existingMetrics) {
      case (null) {
        // Create new chain metrics
        let bridgeLatencies = switch (bridgeInfo) {
          case (null) { [] : [(Text, Nat)] };
          case (?info) { [(info.bridgeName, info.latency)] };
        };
        
        {
          chainId = chainId;
          avgBlockTime = blockTime;
          avgGasPrice = gasPrice;
          congestion = 0.5; // Default value
          reliabilityScore = if (transactionSuccess) 1.0 else 0.0;
          transactionCount24h = 1;
          bridgeLatencies = bridgeLatencies;
          lastUpdated = currentTime;
        }
      };
      case (?metrics) {
        // Update existing metrics with exponential moving average
        let alpha : Float = 0.2; // Weight for new data
        
        // Calculate updated values
        let newAvgBlockTime = Int.abs(Float.toInt(Float.fromInt(metrics.avgBlockTime) * (1.0 - alpha) + 
                              Float.fromInt(blockTime) * alpha));
        let newAvgGasPrice = Int.abs(Float.toInt(Float.fromInt(metrics.avgGasPrice) * (1.0 - alpha) + 
                             Float.fromInt(gasPrice) * alpha));
        
        // Update reliability score
        let success = if (transactionSuccess) 1.0 else 0.0;
        let newReliability = metrics.reliabilityScore * (1.0 - alpha) + success * alpha;
        
        // Update bridge latencies if applicable
        let updatedBridgeLatencies = switch (bridgeInfo) {
          case (null) {
            metrics.bridgeLatencies
          };
          case (?info) {
            // Look for existing bridge data
            let existingLatency = Array.find<(Text, Nat)>(
              metrics.bridgeLatencies, 
              func(b) { b.0 == info.bridgeName }
            );
            
            switch (existingLatency) {
              case (null) {
                // New bridge, add it
                Array.append(metrics.bridgeLatencies, [(info.bridgeName, info.latency)])
              };
              case (?existing) {
                // Update existing bridge data
                Array.map<(Text, Nat), (Text, Nat)>(
                  metrics.bridgeLatencies,
                  func(b) {
                    if (b.0 == info.bridgeName) {
                      let newLatency = Int.abs(Float.toInt(Float.fromInt(b.1) * (1.0 - alpha) + 
                                      Float.fromInt(info.latency) * alpha));
                      (b.0, newLatency)
                    } else {
                      b
                    }
                  }
                )
              };
            }
          };
        };
        
        // Return updated metrics
        {
          chainId = metrics.chainId;
          avgBlockTime = newAvgBlockTime;
          avgGasPrice = newAvgGasPrice;
          congestion = calculateCongestion(newAvgBlockTime, metrics.congestion);
          reliabilityScore = newReliability;
          transactionCount24h = metrics.transactionCount24h + 1;
          bridgeLatencies = updatedBridgeLatencies;
          lastUpdated = currentTime;
        }
      };
    }
  };

  // =========================================================================
  // 🧮 UTILITY FUNCTIONS
  // =========================================================================
  
  // Helper to calculate price impact factor based on transaction data
  private func calculatePriceImpactFactor(tx: AITrainingData) : Float {
    if (tx.amountIn > 0 and tx.slippageActual > 0.0) {
      // Calculate how much slippage per input token (normalized)
      tx.slippageActual / Float.fromInt(tx.amountIn) * 10000.0 // Scaling factor
    } else {
      0.001 // Default minimal impact
    }
  };
  
  // Helper to get a descriptive string for a route
  private func getRouteDescription(tx: AITrainingData) : Text {
    let bridgeInfo = switch (tx.bridgeUsed) {
      case (null) { "" };
      case (?bridge) { " via " # bridge };
    };
    
    // Format: "TokenA→TokenB[via Bridge] (success rate)" 
    // Use a simple approach to get first 8 characters
    let fromTokenText = Principal.toText(tx.fromToken);
    let toTokenText = Principal.toText(tx.toToken);
    
    // Simple substring implementation
    func takeFirst8(text: Text) : Text {
      if (text.size() <= 8) { text } else {
        let chars = text.chars();
        var result = "";
        var count = 0;
        for (c in chars) {
          if (count >= 8) { return result };
          result := result # Char.toText(c);
          count += 1;
        };
        result
      }
    };
    
    let fromTokenShort = takeFirst8(fromTokenText);
    let toTokenShort = takeFirst8(toTokenText);
    
    fromTokenShort # 
    "→" # 
    toTokenShort # 
    bridgeInfo #
    " (" # Float.toText(tx.routePredictionAccuracy * 100.0) # "% accuracy)"
  };
  
  // Helper to estimate chain congestion based on block time trends
  private func calculateCongestion(currentBlockTime: Nat, previousCongestion: Float) : Float {
    // This is a simplified model - in production, would use more factors
    // Higher block times generally indicate higher congestion
    let alpha : Float = 0.3; // Weight for new data
    let normalBlockTime : Nat = 5000; // 5 seconds is considered "normal"
    
    let congestionFactor = Float.fromInt(currentBlockTime) / Float.fromInt(normalBlockTime);
    let congestionValue = if (congestionFactor > 2.0) {
      0.9 // Very congested
    } else if (congestionFactor > 1.5) {
      0.7 // Moderately congested
    } else if (congestionFactor > 1.0) {
      0.5 // Slightly congested
    } else {
      0.3 // Not congested
    };
    
    // Use exponential moving average to smooth congestion estimates
    previousCongestion * (1.0 - alpha) + congestionValue * alpha
  };
}
