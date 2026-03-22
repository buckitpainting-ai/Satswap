// Gas Price Prediction Module
// Predicts gas prices across multiple blockchains using time series analysis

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

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  public type ChainId = Text;
  
  public type GasUnit = {
    #gwei;  // Ethereum and EVM chains
    #lamports;  // Solana
    #cycles;  // Internet Computer
    #custom : Text;  // Custom chain units
  };
  
  public type GasPriceLevel = {
    #low;
    #average;
    #fast;
    #urgent;
    #custom : Nat;  // Custom percentile
  };
  
  public type TimeFrame = {
    #immediate;  // Next few minutes
    #shortTerm;  // Next few hours
    #mediumTerm;  // Next 24 hours
    #longTerm;   // Next week
  };
  
  public type GasPrice = {
    price : Float;
    unit : GasUnit;
    timestamp : Int;
    confidence : Float;  // 0.0 to 1.0
  };
  
  public type GasPrediction = {
    chainId : ChainId;
    current : GasPrice;
    predictions : [(TimeFrame, GasPrice)];
    trend : {
      #rising;
      #falling;
      #stable;
      #volatile;
    };
    lastUpdated : Int;
  };
  
  public type GasHistory = {
    chainId : ChainId;
    timeframe : TimeFrame;
    prices : [(Int, Float)];  // timestamp, price pairs
    average : Float;
    median : Float;
    min : Float;
    max : Float;
  };
  
  public type ChainGasModel = {
    chainId : ChainId;
    unit : GasUnit;
    baseMultiplier : Float;
    priorityMultiplier : Float;
    supportsEIP1559 : Bool;
    historicalVolatility : Float;
    predictiveAccuracy : Float;
    updateFrequency : Nat;  // In seconds
  };
  
  // ============================================================================
  // MODULE STATE
  // ============================================================================
  
  // Supported chains and their gas models
  private let chainModels : [(ChainId, ChainGasModel)] = [
    ("ETH", {
      chainId = "ETH";
      unit = #gwei;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.5;
      supportsEIP1559 = true;
      historicalVolatility = 0.25;
      predictiveAccuracy = 0.85;
      updateFrequency = 15;  // 15 seconds (1 block)
    }),
    ("BSC", {
      chainId = "BSC";
      unit = #gwei;
      baseMultiplier = 0.5;
      priorityMultiplier = 1.2;
      supportsEIP1559 = false;
      historicalVolatility = 0.15;
      predictiveAccuracy = 0.9;
      updateFrequency = 3;  // 3 seconds (1 block)
    }),
    ("MATIC", {
      chainId = "MATIC";
      unit = #gwei;
      baseMultiplier = 0.8;
      priorityMultiplier = 1.3;
      supportsEIP1559 = true;
      historicalVolatility = 0.2;
      predictiveAccuracy = 0.88;
      updateFrequency = 2;  // 2 seconds (1 block)
    }),
    ("SOL", {
      chainId = "SOL";
      unit = #lamports;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.0;
      supportsEIP1559 = false;
      historicalVolatility = 0.05;
      predictiveAccuracy = 0.95;
      updateFrequency = 0.4;  // 400ms (1 block)
    }),
    ("AVAX", {
      chainId = "AVAX";
      unit = #gwei;
      baseMultiplier = 0.7;
      priorityMultiplier = 1.4;
      supportsEIP1559 = true;
      historicalVolatility = 0.18;
      predictiveAccuracy = 0.87;
      updateFrequency = 2;  // ~2 seconds (1 block)
    }),
    ("ICP", {
      chainId = "ICP";
      unit = #cycles;
      baseMultiplier = 1.0;
      priorityMultiplier = 1.0;
      supportsEIP1559 = false;
      historicalVolatility = 0.02;
      predictiveAccuracy = 0.98;
      updateFrequency = 2;  // ~2 seconds (consensus)
    }),
    ("ARBI", {
      chainId = "ARBI";
      unit = #gwei;
      baseMultiplier = 0.6;
      priorityMultiplier = 1.1;
      supportsEIP1559 = true;
      historicalVolatility = 0.15;
      predictiveAccuracy = 0.9;
      updateFrequency = 0.25;  // ~250ms (1 block)
    }),
    ("OP", {
      chainId = "OP";
      unit = #gwei;
      baseMultiplier = 0.5;
      priorityMultiplier = 1.1;
      supportsEIP1559 = true;
      historicalVolatility = 0.12;
      predictiveAccuracy = 0.92;
      updateFrequency = 2;  // ~2 seconds (1 block)
    }),
    ("FTM", {
      chainId = "FTM";
      unit = #gwei;
      baseMultiplier = 0.3;
      priorityMultiplier = 1.2;
      supportsEIP1559 = false;
      historicalVolatility = 0.1;
      predictiveAccuracy = 0.93;
      updateFrequency = 1;  // ~1 second (1 block)
    }),
    ("BASE", {
      chainId = "BASE";
      unit = #gwei;
      baseMultiplier = 0.4;
      priorityMultiplier = 1.1;
      supportsEIP1559 = true;
      historicalVolatility = 0.15;
      predictiveAccuracy = 0.9;
      updateFrequency = 2;  // ~2 seconds (1 block)
    })
  ];
  
  // Current gas prices by chain
  private var currentGasPrices : HashMap.HashMap<ChainId, GasPrice> = HashMap.HashMap<ChainId, GasPrice>(10, Text.equal, Text.hash);
  
  // Gas price histories by chain
  private var gasPriceHistories : HashMap.HashMap<ChainId, GasHistory> = HashMap.HashMap<ChainId, GasHistory>(10, Text.equal, Text.hash);
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Get current gas price for a chain
  public func getCurrentGasPrice(chainId : ChainId) : ?GasPrice {
    return currentGasPrices.get(chainId);
  };
  
  // Get predicted gas price for a chain and time frame
  public func getPredictedGasPrice(
    chainId : ChainId, 
    timeFrame : TimeFrame
  ) : async ?GasPrice {
    let currentPrice = switch (currentGasPrices.get(chainId)) {
      case (null) { return null; };
      case (?price) { price };
    };
    
    let chainModel = getChainModel(chainId);
    
    switch (chainModel) {
      case (null) { return null; };
      case (?model) {
        let prediction = await predictGasPriceForTimeframe(chainId, currentPrice, timeFrame, model);
        return ?prediction;
      };
    };
  };
  
  // Get gas price prediction with multiple time frames
  public func getGasPricePrediction(chainId : ChainId) : async ?GasPrediction {
    let currentPrice = switch (currentGasPrices.get(chainId)) {
      case (null) { return null; };
      case (?price) { price };
    };
    
    let chainModel = getChainModel(chainId);
    
    switch (chainModel) {
      case (null) { return null; };
      case (?model) {
        var predictions = Buffer.Buffer<(TimeFrame, GasPrice)>(4);
        
        // Predict for different time frames
        let immediatePrediction = await predictGasPriceForTimeframe(chainId, currentPrice, #immediate, model);
        let shortTermPrediction = await predictGasPriceForTimeframe(chainId, currentPrice, #shortTerm, model);
        let mediumTermPrediction = await predictGasPriceForTimeframe(chainId, currentPrice, #mediumTerm, model);
        let longTermPrediction = await predictGasPriceForTimeframe(chainId, currentPrice, #longTerm, model);
        
        predictions.add((#immediate, immediatePrediction));
        predictions.add((#shortTerm, shortTermPrediction));
        predictions.add((#mediumTerm, mediumTermPrediction));
        predictions.add((#longTerm, longTermPrediction));
        
        // Calculate trend
        let trend = calculateTrend(currentPrice.price, immediatePrediction.price, mediumTermPrediction.price);
        
        return ?{
          chainId = chainId;
          current = currentPrice;
          predictions = Buffer.toArray(predictions);
          trend = trend;
          lastUpdated = Time.now();
        };
      };
    };
  };
  
  // Get gas price history for a chain
  public func getGasPriceHistory(chainId : ChainId) : ?GasHistory {
    return gasPriceHistories.get(chainId);
  };
  
  // Update gas price for a chain
  public func updateGasPrice(chainId : ChainId, price : Float) : async () {
    let chainModel = getChainModel(chainId);
    
    switch (chainModel) {
      case (null) { return; };
      case (?model) {
        let gasPrice : GasPrice = {
          price = price;
          unit = model.unit;
          timestamp = Time.now();
          confidence = 1.0;  // Direct update has high confidence
        };
        
        // Update current gas price
        currentGasPrices.put(chainId, gasPrice);
        
        // Update gas price history
        await updateGasPriceHistory(chainId, price);
      };
    };
  };
  
  // Get gas price for a specific level
  public func getGasPriceForLevel(
    chainId : ChainId, 
    level : GasPriceLevel
  ) : async ?GasPrice {
    let currentPrice = switch (currentGasPrices.get(chainId)) {
      case (null) { return null; };
      case (?price) { price };
    };
    
    let chainModel = getChainModel(chainId);
    
    switch (chainModel) {
      case (null) { return null; };
      case (?model) {
        // Calculate multiplier based on level
        let multiplier = switch (level) {
          case (#low) { 0.8 };
          case (#average) { 1.0 };
          case (#fast) { model.priorityMultiplier };
          case (#urgent) { model.priorityMultiplier * 1.5 };
          case (#custom(percentile)) {
            // Map percentile (0-100) to multiplier (0.5-2.0)
            0.5 + (1.5 * Float.fromInt(percentile) / 100.0)
          };
        };
        
        return ?{
          price = currentPrice.price * multiplier;
          unit = currentPrice.unit;
          timestamp = Time.now();
          confidence = currentPrice.confidence * 0.9;  // Slightly lower confidence for derived prices
        };
      };
    };
  };
  
  // Get recommended gas price for a chain based on wait time
  public func getRecommendedGasPrice(
    chainId : ChainId,
    maxWaitTimeSeconds : Nat
  ) : async ?GasPrice {
    let chainModel = getChainModel(chainId);
    
    switch (chainModel) {
      case (null) { return null; };
      case (?model) {
        // Calculate level based on wait time
        let level = if (maxWaitTimeSeconds <= 15) {
          #urgent
        } else if (maxWaitTimeSeconds <= 30) {
          #fast
        } else if (maxWaitTimeSeconds <= 60) {
          #average
        } else {
          #low
        };
        
        return await getGasPriceForLevel(chainId, level);
      };
    };
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Get chain model for a chain ID
  private func getChainModel(chainId : ChainId) : ?ChainGasModel {
    for ((id, model) in chainModels.vals()) {
      if (id == chainId) {
        return ?model;
      };
    };
    return null;
  };
  
  // Update gas price history
  private func updateGasPriceHistory(chainId : ChainId, price : Float) : async () {
    let history = switch (gasPriceHistories.get(chainId)) {
      case (null) {
        {
          chainId = chainId;
          timeframe = #shortTerm;
          prices = [(Time.now(), price)];
          average = price;
          median = price;
          min = price;
          max = price;
        }
      };
      case (?h) {
        // Add new price to history, limited to last 100 entries
        var prices = Buffer.fromArray<(Int, Float)>(h.prices);
        prices.add((Time.now(), price));
        if (prices.size() > 100) {
          prices.filterEntries(func(i, _) { i >= prices.size() - 100 });
        };
        
        let priceValues = Array.map<(Int, Float), Float>(
          Buffer.toArray(prices),
          func((_, p)) { p }
        );
        
        let avg = calculateAverage(priceValues);
        let med = calculateMedian(priceValues);
        let minVal = calculateMin(priceValues);
        let maxVal = calculateMax(priceValues);
        
        {
          chainId = chainId;
          timeframe = h.timeframe;
          prices = Buffer.toArray(prices);
          average = avg;
          median = med;
          min = minVal;
          max = maxVal;
        }
      };
    };
    
    gasPriceHistories.put(chainId, history);
  };
  
  // Predict gas price for a specific time frame
  private func predictGasPriceForTimeframe(
    chainId : ChainId,
    currentPrice : GasPrice,
    timeFrame : TimeFrame,
    model : ChainGasModel
  ) : async GasPrice {
    // Get history
    let history = switch (gasPriceHistories.get(chainId)) {
      case (null) {
        return {
          price = currentPrice.price;
          unit = currentPrice.unit;
          timestamp = Time.now();
          confidence = 0.5;  // Lower confidence with no history
        };
      };
      case (?h) { h };
    };
    
    // Apply time series prediction based on historical data
    let (predictedPrice, confidence) = await applyTimeSeriesPrediction(
      currentPrice.price,
      history,
      timeFrame,
      model
    );
    
    return {
      price = predictedPrice;
      unit = currentPrice.unit;
      timestamp = Time.now();
      confidence = confidence;
    };
  };
  
  // Apply time series prediction
  private func applyTimeSeriesPrediction(
    currentPrice : Float,
    history : GasHistory,
    timeFrame : TimeFrame,
    model : ChainGasModel
  ) : async (Float, Float) {
    // In a real implementation, this would use proper time series forecasting
    // For this prototype, we'll use a simplified model based on recent trends
    
    if (history.prices.size() < 2) {
      return (currentPrice, 0.6);  // Not enough data for trend
    };
    
    // Calculate recent trend
    let priceArray = Array.map<(Int, Float), Float>(
      history.prices,
      func((_, p)) { p }
    );
    
    let recentTrend = calculateRecentTrend(priceArray);
    
    // Apply trend projection based on timeframe
    let (projectionFactor, confidenceFactor) = switch (timeFrame) {
      case (#immediate) { (0.05, 0.9) };
      case (#shortTerm) { (0.15, 0.8) };
      case (#mediumTerm) { (0.3, 0.7) };
      case (#longTerm) { (0.5, 0.6) };
    };
    
    // Apply model-specific volatility
    let volatilityAdjustedFactor = projectionFactor * (1.0 + model.historicalVolatility);
    
    // Calculate predicted price
    let predictedPrice = switch (recentTrend) {
      case (#rising) {
        currentPrice * (1.0 + volatilityAdjustedFactor)
      };
      case (#falling) {
        currentPrice * (1.0 - volatilityAdjustedFactor * 0.8)  // Falling usually less steep than rising
      };
      case (#stable) {
        currentPrice * (1.0 + (volatilityAdjustedFactor * 0.1 * (randomFloat() - 0.5)))
      };
      case (#volatile) {
        currentPrice * (1.0 + (volatilityAdjustedFactor * 2.0 * (randomFloat() - 0.5)))
      };
    };
    
    // Ensure prediction doesn't go too low
    let finalPrediction = Float.max(predictedPrice, currentPrice * 0.5);
    
    // Adjust confidence based on model accuracy
    let finalConfidence = confidenceFactor * model.predictiveAccuracy;
    
    return (finalPrediction, finalConfidence);
  };
  
  // Calculate average of array
  private func calculateAverage(values : [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    var sum = 0.0;
    for (val in values.vals()) {
      sum += val;
    };
    
    return sum / Float.fromInt(values.size());
  };
  
  // Calculate median of array
  private func calculateMedian(values : [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    let sorted = Array.sort(values, Float.compare);
    
    if (values.size() % 2 == 1) {
      return sorted[values.size() / 2];
    } else {
      let mid = values.size() / 2;
      return (sorted[mid - 1] + sorted[mid]) / 2.0;
    };
  };
  
  // Calculate minimum of array
  private func calculateMin(values : [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    var min = values[0];
    for (val in values.vals()) {
      if (val < min) {
        min := val;
      };
    };
    
    return min;
  };
  
  // Calculate maximum of array
  private func calculateMax(values : [Float]) : Float {
    if (values.size() == 0) {
      return 0.0;
    };
    
    var max = values[0];
    for (val in values.vals()) {
      if (val > max) {
        max := val;
      };
    };
    
    return max;
  };
  
  // Calculate recent trend from price history
  private func calculateRecentTrend(prices : [Float]) : {
    #rising;
    #falling;
    #stable;
    #volatile;
  } {
    if (prices.size() < 5) {
      return #stable;  // Not enough data
    };
    
    // Get last 5 prices
    let recentPrices = Array.subArray(prices, prices.size() - 5, 5);
    
    // Calculate percentage changes
    var changes = Buffer.Buffer<Float>(4);
    for (i in Nat.range(1, 4)) {
      let change = (recentPrices[i] - recentPrices[i-1]) / recentPrices[i-1];
      changes.add(change);
    };
    
    let changesArray = Buffer.toArray(changes);
    
    // Calculate average change
    let avgChange = calculateAverage(changesArray);
    
    // Calculate volatility (standard deviation)
    var sumSquaredDiff = 0.0;
    for (change in changesArray.vals()) {
      let diff = change - avgChange;
      sumSquaredDiff += diff * diff;
    };
    
    let volatility = Float.sqrt(sumSquaredDiff / Float.fromInt(changesArray.size()));
    
    // Determine trend
    if (volatility > 0.05) {
      return #volatile;
    } else if (avgChange > 0.01) {
      return #rising;
    } else if (avgChange < -0.01) {
      return #falling;
    } else {
      return #stable;
    };
  };
  
  // Calculate trend from current and predicted prices
  private func calculateTrend(
    current : Float,
    immediate : Float,
    medium : Float
  ) : {
    #rising;
    #falling;
    #stable;
    #volatile;
  } {
    let shortPctChange = (immediate - current) / current;
    let mediumPctChange = (medium - current) / current;
    
    if (Float.abs(shortPctChange) > 0.1 or Float.abs(mediumPctChange) > 0.25) {
      return #volatile;
    } else if (shortPctChange > 0.01 and mediumPctChange > 0.05) {
      return #rising;
    } else if (shortPctChange < -0.01 and mediumPctChange < -0.05) {
      return #falling;
    } else {
      return #stable;
    };
  };
  
  // Generate a random float between 0 and 1
  // Note: Not cryptographically secure, just for demonstration
  private func randomFloat() : Float {
    let now = Time.now();
    let hash = Float.fromInt(now % 10000) / 10000.0;
    return hash;
  };
};
