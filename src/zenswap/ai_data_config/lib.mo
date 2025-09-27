import Float "mo:base/Float";

module {
  // Configuration for AI Data Integration in Zenswap
  // Contains settings for AI data collection, processing, and model training
  // =========================================================================
  // 📊 AI DATA COLLECTION SETTINGS
  // =========================================================================
  
  // Enable/disable AI data collection
  public let aiDataCollectionEnabled : Bool = true;
  
  // Minimum transaction size to collect data for (to avoid noise from tiny transactions)
  public let minTransactionSizeForAI : Nat = 100_000; // 0.1 token units
  
  // Sampling rate for large transaction volume (to avoid overwhelming storage)
  // 1.0 = collect all transactions, 0.5 = collect half of transactions, etc.
  public let dataCollectionSamplingRate : Float = 0.9;
  
  // =========================================================================
  // 🧮 AI DATA PROCESSING SETTINGS
  // =========================================================================
  
  // Batch size for processing data
  public let aiDataBatchSize : Nat = 100;
  
  // Processing intervals
  public let dataProcessingIntervalHours : Nat = 1;
  public let modelRetrainingIntervalHours : Nat = 24;
  
  // =========================================================================
  // 🚀 AI MODEL SETTINGS
  // =========================================================================
  
  // Default models to use
  public let defaultRouteOptimizerModel : Text = "route_optimizer_v1";
  public let defaultSlippagePredictorModel : Text = "slippage_predictor_v2";
  public let defaultPriceImpactModel : Text = "price_impact_v1";
  
  // Confidence thresholds - minimum confidence to use AI predictions
  public let minConfidenceForRouteOptimization : Float = 0.7;
  public let minConfidenceForSlippagePrediction : Float = 0.8;
  
  // =========================================================================
  // 🔗 INTEGRATION SETTINGS
  // =========================================================================
  
  // AI Canister IDs
  public let aiCanisterId : Text = "rrkah-fqaaa-aaaaa-aaaaq-cai";
  
  // Maximum retries for AI requests
  public let maxAIRequestRetries : Nat = 3;
  
  // Timeout for AI requests (nanoseconds)
  public let aiRequestTimeoutNanos : Nat = 5_000_000_000; // 5 seconds
};
