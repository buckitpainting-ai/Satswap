import AIDataCollection "./ai_data_collection";

module {
  public type TokenPairAIData = AIDataCollection.TokenPairAIData;
  public type AITrainingData = AIDataCollection.AITrainingData;
  public type ChainMetrics = AIDataCollection.ChainMetrics;
  public type BridgePerformance = AIDataCollection.BridgePerformance;
  public type ModelTrainingStatus = AIDataCollection.ModelTrainingStatus;
  
  public let processTransactionForAI = AIDataCollection.processTransactionForAI;
  public let updateTokenPairData = AIDataCollection.updateTokenPairData;
  public let updateChainMetrics = AIDataCollection.updateChainMetrics;
}