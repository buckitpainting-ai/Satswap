// =========================================================================
// File: src/zenswap/ai_data_integration.mo
//
// AI Data Integration System for Zenswap
// This module connects the AI data collection system to both Zenswap and the AI canister,
// enabling real-time data flow for AI model training and inference.
//
// =========================================================================

import Array "mo:base/Array";
import Bool "mo:base/Bool";
import Buffer "mo:base/Buffer";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

// Import local modules
import AIDataCollection "./ai_data_collection";
import AIDataConfig "./ai_data_config";

module {
  // =========================================================================
  // 📊 INTEGRATION TYPES
  // =========================================================================
  
  public type AICanisterInterface = actor {
    processAIRequest : (request: AIRequest) -> async Result.Result<AIResponse, Text>;
  };
  
  public type AIRequest = {
    requestType: AIRequestType;
    data: Text;
    requester: Principal;
    context: ?Text;
  };
  
  public type AIRequestType = {
    #TradingAnalysis: {query_: Text; tokens: [Text]; amount: Nat};
    #ModelTraining: {dataType: Text; dataPoints: Nat; modelId: Text};
    // Other request types...
  };
  
  public type AIResponse = {
    success: Bool;
    data: Text;
    confidence: Float;
    processingTime: Int;
    recommendations: [Text];
  };
  
  public type SwapRequest = {
    fromToken: Principal;
    toToken: Principal;
    amount: Nat;
    user: Principal;
    estimatedOutput: Nat;
    routeType: Text;
  };
  
  public type SwapResult = {
    txId: Nat;
    amountIn: Nat;
    amountOut: Nat;
    success: Bool;
    executionTime: Nat;
    route: [Text];
  };
  
  // =========================================================================
  // 🔄 INTEGRATION FUNCTIONS
  // =========================================================================
  
  // Main integration function - called before a swap
  public func preProcessSwapForAI(
    swapRequest: SwapRequest,
    caller: Principal
  ) : async Result.Result<{slippagePrediction: Float; suggestedRoute: Text}, Text> {
    try {
      // Get token information
      let fromTokenSymbol = principalToTokenSymbol(swapRequest.fromToken);
      let toTokenSymbol = principalToTokenSymbol(swapRequest.toToken);
      
      // Get market conditions from AI canister
      let aiCanister = createAICanisterActor();
      let marketRequest : AIRequest = {
        requestType = #TradingAnalysis({
          query_ = "Market conditions for " # fromTokenSymbol # "/" # toTokenSymbol;
          tokens = [fromTokenSymbol, toTokenSymbol];
          amount = swapRequest.amount;
        });
        data = "";
        requester = caller;
        context = ?"swap_analysis";
      };
      
      let marketResponse = await aiCanister.processAIRequest(marketRequest);
      switch (marketResponse) {
        case (#ok(response)) {
          // Extract slippage prediction and route suggestion from AI response
          let slippagePrediction = parseSlippagePrediction(response.data);
          let suggestedRoute = parseSuggestedRoute(response.data);
          
          #ok({
            slippagePrediction = slippagePrediction;
            suggestedRoute = suggestedRoute;
          })
        };
        case (#err(e)) {
          #err("Error getting AI predictions: " # e)
        };
      }
    } catch (e) {
      #err("Exception in preProcessSwapForAI: " # Error.message(e))
    }
  };
  
  // Main integration function - called after a swap
  public func postProcessSwapForAI(
    swapRequest: SwapRequest,
    swapResult: SwapResult,
    currentTime: Int
  ) : async () {
    try {
      // Convert to AITrainingData
      let trainingData = AIDataCollection.processTransactionForAI(
        swapResult.txId,
        currentTime,
        swapRequest.fromToken,
        swapRequest.toToken,
        swapRequest.amount,
        swapResult.amountOut,
        swapRequest.estimatedOutput,
        swapResult.success,
        swapRequest.routeType,
        0.0, // This would come from preProcessSwapForAI
        swapResult.executionTime,
        0, // Gas used - would need actual value
        null, // Cross-chain info if applicable
        {
          volatility = 0.1; // This should come from market data
          liquidity = 1000000; // This should come from market data
        }
      );
      
      // Send data to AI canister for training
      await sendTrainingDataToAI(trainingData);
      
      // Update token pair data
      let tokenPairData = getTokenPairData(swapRequest.fromToken, swapRequest.toToken);
      let updatedTokenPairData = AIDataCollection.updateTokenPairData(
        tokenPairData,
        trainingData,
        currentTime
      );
      
      // Store updated token pair data
      storeTokenPairData(updatedTokenPairData);
      
    } catch (e) {
      Debug.print("Error in postProcessSwapForAI: " # Error.message(e));
    }
  };
  
  // =========================================================================
  // 🔄 SCHEDULER FUNCTIONS
  // =========================================================================
  
  // Function to periodically send batched data to AI canister for training
  public func scheduledAIDataProcessing() : async () {
    try {
      // Get accumulated data since last processing
      let batchData = getBatchedTrainingData();
      if (batchData.size() > 0) {
        await sendBatchedDataToAI(batchData);
        
        // Clear processed data
        clearProcessedBatchData();
      }
    } catch (e) {
      Debug.print("Error in scheduledAIDataProcessing: " # Error.message(e));
    }
  };
  
  // Function to request periodic model retraining
  public func requestModelRetraining(caller: Principal) : async Result.Result<Text, Text> {
    try {
      let aiCanister = createAICanisterActor();
      let trainingRequest : AIRequest = {
        requestType = #ModelTraining({
          dataType = "swap_transactions";
          dataPoints = 1000; // Use last 1000 data points
          modelId = "route_optimizer_v1";
        });
        data = "";
        requester = caller;
        context = ?"model_retraining";
      };
      
      let trainingResponse = await aiCanister.processAIRequest(trainingRequest);
      switch (trainingResponse) {
        case (#ok(response)) {
          #ok("Model retraining initiated: " # response.data)
        };
        case (#err(e)) {
          #err("Error requesting model retraining: " # e)
        };
      }
    } catch (e) {
      #err("Exception in requestModelRetraining: " # Error.message(e))
    }
  };
  
  // =========================================================================
  // 🛠️ HELPER FUNCTIONS
  // =========================================================================
  
  // Create AI canister actor
  private func createAICanisterActor() : AICanisterInterface {
    actor(AIDataConfig.aiCanisterId) : AICanisterInterface
  };
  
  // Convert Principal to token symbol
  private func principalToTokenSymbol(tokenPrincipal: Principal) : Text {
    switch (Principal.toText(tokenPrincipal)) {
      case ("ryjl3-tyaaa-aaaaa-aaaba-cai") { "ICP" };
      case ("gw5zd-ziaaa-aaaan-qz5tq-cai") { "ckBTC" };
      case ("h3t5n-waaaa-aaaan-qz5ua-cai") { "ckETH" };
      case ("hvrqf-nqaaa-aaaan-qz5va-cai") { "ckUSDC" };
      case ("h4s3z-3yaaa-aaaan-qz5uq-cai") { "ckSOL" };
      case ("xn3rq-diaaa-aaaao-a4owa-cai") { "POLY" };
      case ("vzfue-giaaa-aaaao-a4oya-cai") { "NEXUS" };
      case (_) { "UNKNOWN" };
    }
  };
  
  // Parse slippage prediction from AI response
  private func parseSlippagePrediction(responseData: Text) : Float {
    // Implementation would extract the slippage prediction from the AI response text
    // This is a placeholder
    0.5
  };
  
  // Parse suggested route from AI response
  private func parseSuggestedRoute(responseData: Text) : Text {
    // Implementation would extract the suggested route from the AI response text
    // This is a placeholder
    "direct"
  };
  
  // Get token pair data from storage
  private func getTokenPairData(fromToken: Principal, toToken: Principal) : ?AIDataCollection.TokenPairAIData {
    // Implementation would retrieve the token pair data from storage
    // This is a placeholder
    null
  };
  
  // Store token pair data
  private func storeTokenPairData(tokenPairData: AIDataCollection.TokenPairAIData) : () {
    // Implementation would store the token pair data
    // This is a placeholder
  };
  
  // Get batched training data
  private func getBatchedTrainingData() : [AIDataCollection.AITrainingData] {
    // Implementation would retrieve accumulated training data
    // This is a placeholder
    []
  };
  
  // Send batched data to AI
  private func sendBatchedDataToAI(batchData: [AIDataCollection.AITrainingData]) : async () {
    try {
      let aiCanister = createAICanisterActor();
      
      // Convert batch data to text format that the AI canister can process
      let batchDataText = Array.foldLeft<AIDataCollection.AITrainingData, Text>(
        batchData, 
        "", 
        func(acc, data) {
          if (acc == "") {
            textifyTrainingData(data)
          } else {
            acc # "|||" # textifyTrainingData(data)
          }
        }
      );
      
      let batchRequest : AIRequest = {
        requestType = #ModelTraining({
          dataType = "transaction_batch";
          dataPoints = batchData.size();
          modelId = "route_optimizer_v1";
        });
        data = batchDataText;
        requester = Principal.fromText("2vxsx-fae"); // Anonymous principal
        context = ?"batch_training";
      };
      
      let _ = await aiCanister.processAIRequest(batchRequest);
    } catch (e) {
      Debug.print("Error in sendBatchedDataToAI: " # Error.message(e));
    }
  };
  
  // Send individual training data to AI
  private func sendTrainingDataToAI(trainingData: AIDataCollection.AITrainingData) : async () {
    try {
      let aiCanister = createAICanisterActor();
      
      let dataText = textifyTrainingData(trainingData);
      
      let trainingRequest : AIRequest = {
        requestType = #ModelTraining({
          dataType = "single_transaction";
          dataPoints = 1;
          modelId = "route_optimizer_v1";
        });
        data = dataText;
        requester = Principal.fromText("2vxsx-fae"); // Anonymous principal
        context = ?"single_transaction_training";
      };
      
      let _ = await aiCanister.processAIRequest(trainingRequest);
    } catch (e) {
      Debug.print("Error in sendTrainingDataToAI: " # Error.message(e));
    }
  };
  
  // Convert AITrainingData to text
  private func textifyTrainingData(data: AIDataCollection.AITrainingData) : Text {
    // Convert AITrainingData to a text format that the AI canister can process
    // This is a simplified implementation
    "{" #
      "txId:" # Nat.toText(data.txId) # "," #
      "fromToken:" # Principal.toText(data.fromToken) # "," #
      "toToken:" # Principal.toText(data.toToken) # "," #
      "amountIn:" # Nat.toText(data.amountIn) # "," #
      "amountOut:" # Nat.toText(data.amountOut) # "," #
      "success:" # Bool.toText(data.routingSuccess) # "," #
      "accuracy:" # Float.toText(data.routePredictionAccuracy) #
    "}"
  };
  
  // Clear processed batch data
  private func clearProcessedBatchData() : () {
    // Implementation would clear processed batch data
    // This is a placeholder
  };
}
