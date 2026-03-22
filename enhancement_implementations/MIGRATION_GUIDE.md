# Migration Guide: Original to Enhanced AI Modules

This guide provides instructions for migrating from the original Zenswap AI modules to the enhanced versions.

## Overview

The enhanced modules maintain backward compatibility with the original modules while adding new functionality. This means that existing code should continue to work without modification. However, to take advantage of the new features, some changes may be required.

## Migration Strategy

We recommend the following phased approach:

1. **Direct File Replacement**: Replace the original module files with the enhanced versions
2. **Test Existing Functionality**: Ensure all existing features still work correctly
3. **Identify Enhancement Opportunities**: Review your code to identify where new features could be used
4. **Gradual Feature Adoption**: Incrementally adopt the new features in your codebase

## Migration Steps for Each Module

### 1. Price Prediction Module

**Original File**: `price_prediction.mo`
**Enhanced File**: `enhanced_price_prediction.mo`

#### File Replacement

```bash
cp enhanced_price_prediction.mo ../src/zenswap/price_prediction.mo
```

#### Compatibility Check

Existing code that uses the price prediction module should continue to work without changes:

```motoko
// This code will still work with the enhanced module
let predictor = PricePrediction.PricePredictionClass();
let model = predictor.createNetwork(10, 1, [20, 10]);
```

#### New Features

To use the new gas price prediction features:

```motoko
// Using module-level functions
let gasPrice = PricePrediction.getCurrentGasPrice("ethereum");

// Or using the class instance
let predictor = PricePrediction.PricePredictionClass();
let fastGasPrice = predictor.getRecommendedGasPrice("ethereum", #fast);
```

### 2. Route Predictor Module

**Original File**: `route_predictor.mo`
**Enhanced File**: `enhanced_route_predictor.mo`

#### File Replacement

```bash
cp enhanced_route_predictor.mo ../src/zenswap/route_predictor.mo
```

#### Compatibility Check

Existing route prediction code will continue to work:

```motoko
// This code will still work with the enhanced module
let routePredictor = RoutePredictor.RoutePredictorClass();
let prediction = routePredictor.predictRoute("ethereum", "polygon", 1.0, "ETH", []);
```

#### New Features

To use the new optimal route finding features:

```motoko
// Define the route constraints
let constraints : [RoutePredictor.RouteConstraint] = [
  #MaxHops(3),
  #MaxFee(0.01)
];

// Define preferences
let preferences : RoutePredictor.RoutePreference = {
  priorityMetric = #Time;
  secondaryMetric = #Cost;
  balanceFactor = 0.7;
};

// Find the optimal route
let routingResult = RoutePredictor.findOptimalRoute(
  "ethereum",
  "polygon",
  "ETH",
  "MATIC",
  1.0,
  constraints,
  preferences
);
```

### 3. ML Models Module

**Original File**: `ml_models/ml_models.mo`
**Enhanced File**: `enhanced_ml_models.mo`

#### File Replacement

```bash
cp enhanced_ml_models.mo ../src/zenswap/ml_models/ml_models.mo
```

#### Compatibility Check

Existing ML model code will continue to work:

```motoko
// This code will still work with the enhanced module
let mlModels = MLModels.MLModelsClass();
let model = mlModels.createModel(#LinearRegression, { features = 5; ... });
```

#### New Features

To use the new neural network and time series features:

```motoko
// Create and train an advanced neural network
let nn = MLModels.createNeuralNetwork(
  10,  // inputSize
  [20, 10],  // hiddenLayers
  1,  // outputSize
  #ReLU  // activation
);

let trainingParams : MLModels.TrainingParams = {
  learningRate = 0.01;
  epochs = 100;
  batchSize = 32;
  regularization = 0.001;
};

let (trainedNN, metrics) = MLModels.trainNeuralNetwork(
  nn,
  trainingData,
  trainingParams
);

// Create and use a time series model
let tsConfig : MLModels.TimeSeriesConfig = {
  inputWindow = 30;
  outputHorizon = 7;
  modelType = #LSTM;
};

let tsModel = MLModels.createTimeSeriesModel(tsConfig);
```

### 4. Dynamic Parameter Adjustment Module

**Original File**: `dynamic_parameter_adjustment.mo`
**Enhanced File**: `enhanced_dynamic_parameter_adjustment.mo`

#### File Replacement

```bash
cp enhanced_dynamic_parameter_adjustment.mo ../src/zenswap/dynamic_parameter_adjustment.mo
```

#### Compatibility Check

Existing parameter adjustment code will continue to work:

```motoko
// This code will still work with the enhanced module
let adjuster = DynamicParameterAdjustment.DynamicParameterAdjusterClass();
let updatedParams = adjuster.adjustParameters(feedbackData);
```

#### New Features

To use the new parameter optimization features:

```motoko
// Define a parameter space with bounds
let parameters = ["slippage", "timeout", "retries"];
let bounds : [DynamicParameterAdjustment.ParameterBounds] = [
  { min = 0.0; max = 0.05; step = 0.001 },
  { min = 30.0; max = 180.0; step = 15.0 },
  { min = 1.0; max = 5.0; step = 1.0 }
];

let paramSpace = DynamicParameterAdjustment.defineParameterSpace(parameters, bounds);

// Run parameter optimization
let goal : DynamicParameterAdjustment.OptimizationGoal = #MinimizeCost;
let result = DynamicParameterAdjustment.optimizeForGoal(paramSpace, goal, systemState);
```

### 5. Bridge Performance Prediction Module

**Original File**: `bridge_performance_prediction.mo`
**Enhanced File**: `enhanced_bridge_performance_prediction.mo`

#### File Replacement

```bash
cp enhanced_bridge_performance_prediction.mo ../src/zenswap/bridge_performance_prediction.mo
```

#### Compatibility Check

Existing bridge performance code will continue to work:

```motoko
// This code will still work with the enhanced module
let predictor = BridgePerformancePrediction.BridgePerformancePredictorClass();
let trend = predictor.analyzeTrend("wormhole", "time", 7);
```

#### New Features

To use the new chain metrics features:

```motoko
// Get chain metrics for a specific timewindow
let metric = BridgePerformancePrediction.getChainMetric(
  "ethereum",
  #Congestion,
  #Last24Hours
);

// Compare bridges based on multiple metrics
let bridgesToCompare = [bridge1, bridge2, bridge3];
let metricTypes : [BridgePerformancePrediction.MetricType] = [#Speed, #Cost, #Success];
let comparison = BridgePerformancePrediction.compareBridges(bridgesToCompare, metricTypes);

// Calculate reliability score
let reliability = BridgePerformancePrediction.calculateBridgeReliability(bridge, #Last7Days);
```

## Best Practices for Migration

1. **Create a Feature Flag System**: Use a feature flag system to gradually roll out new features
2. **Update Tests First**: Update your test suite to cover both existing and new functionality
3. **Incremental Adoption**: Start by using the new features in non-critical areas
4. **Monitor Performance**: Keep an eye on performance metrics during and after migration
5. **Documentation**: Update your internal documentation to reflect the new capabilities

## Common Issues and Troubleshooting

### Type Compatibility

If you encounter type compatibility issues, ensure that you're importing the types from the module:

```motoko
import PricePrediction "path/to/price_prediction";
type FeatureVector = PricePrediction.FeatureVector;
```

### Singleton Instance Management

The enhanced modules use singleton instances internally. If you were creating multiple instances of a class for different purposes, consider using the module-level functions instead:

```motoko
// Instead of
let predictor1 = PricePrediction.PricePredictionClass();
let predictor2 = PricePrediction.PricePredictionClass();

// Use
let prediction1 = PricePrediction.predictPrice(model, features, config);
let prediction2 = PricePrediction.predictPrice(model, otherFeatures, config);
```

### Performance Considerations

Some of the new features may have different performance characteristics. Monitor your application's performance during migration, and adjust as needed.

## Support

If you encounter any issues during migration, please contact the Zenswap development team for assistance.