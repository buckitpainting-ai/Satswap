// Capture transaction result for dynamic parameter adjustment feedback
public func captureTransactionResult(
  route: NexusRoute,
  fromTokenSymbol: Text,
  toTokenSymbol: Text,
  amount: Nat
) : () {
  // Convert route to transaction result for feedback
  let bridgeName = switch (route.bridgeInfo) {
    case (?info) { ?info.bridgeName };
    case (null) { null };
  };
  
  let result : DynamicRoutingParameters.TransactionResult = {
    transactionId = route.predictionId;
    fromToken = fromTokenSymbol;
    toToken = toTokenSymbol;
    amount = Float.fromInt(amount);
    routeType = routeTypeToText(route.routeType);
    bridgeName = bridgeName;
    executionTime = Float.fromInt(route.executionTime);
    gasUsed = Float.fromInt(route.totalFees);
    slippage = 0.0; // This would be filled in later when actual execution occurs
    success = true; // Assumes the route was successful for now
    errorMessage = null;
  };
  
  // Submit feedback to the dynamic routing parameters module
  DynamicRoutingParameters.submitTransactionFeedback(result);
};

// Update transaction result after execution
public func updateTransactionResult(
  transactionId: Text,
  actualOutput: Nat,
  actualExecutionTime: Nat,
  actualGasUsed: Nat,
  actualSlippage: Float,
  success: Bool,
  errorMessage: ?Text
) : async () {
  // Retrieve original transaction details from storage
  // In a real implementation, you would store and retrieve these from a database
  
  // For now, we'll use placeholder values
  let result : DynamicRoutingParameters.TransactionResult = {
    transactionId = transactionId;
    fromToken = "placeholder";
    toToken = "placeholder";
    amount = 0.0;
    routeType = "placeholder";
    bridgeName = null;
    executionTime = Float.fromInt(actualExecutionTime);
    gasUsed = Float.fromInt(actualGasUsed);
    slippage = actualSlippage;
    success = success;
    errorMessage = errorMessage;
  };
  
  // Submit updated feedback to the dynamic routing parameters module
  DynamicRoutingParameters.submitTransactionFeedback(result);
  
  // Periodically save parameter adjustments
  await DynamicRoutingParameters.saveParameterAdjustments();
};
