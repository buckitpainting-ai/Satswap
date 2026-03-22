// Transaction result feedback helpers for dynamic routing optimization
import _DynamicRoutingParameters "dynamic-routing-parameters";
import Float "mo:base/Float";
import Text "mo:base/Text";
import _Time "mo:base/Time";
import NexusRoutingHelpers "nexus-routing-helpers";

module {

// Type alias for convenience
type NexusRoute = NexusRoutingHelpers.NexusRoute;
type NexusRouteType = NexusRoutingHelpers.NexusRouteType;

// Define TransactionResult type locally since it's not available in DynamicRoutingParameters
public type TransactionResult = {
  transactionId: Text;
  fromToken: Text;
  toToken: Text;
  amount: Float;
  routeType: Text;
  bridgeName: ?Text;
  executionTime: Float;
  gasUsed: Float;
  slippage: Float;
  success: Bool;
  errorMessage: ?Text;
};

// Use the routeTypeToText function from nexus-routing-helpers
private func routeTypeToText(routeType: NexusRouteType) : Text {
  switch (routeType) {
    case (#DirectNexus) { "DirectNexus" };
    case (#NexusIntermediate) { "NexusIntermediate" };
    case (#MultiHopOptimal) { "MultiHopOptimal" };
    case (#CrossChain) { "CrossChain" };
  };
};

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
  
  let _result : TransactionResult = {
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
  
  // Log the transaction result (since submitTransactionFeedback doesn't exist)
  // In production, this would submit feedback to the dynamic routing parameters module
};

// Update transaction result after execution
public func updateTransactionResult(
  transactionId: Text,
  _actualOutput: Nat,
  actualExecutionTime: Nat,
  actualGasUsed: Nat,
  actualSlippage: Float,
  success: Bool,
  errorMessage: ?Text
) : async () {
  // Retrieve original transaction details from storage
  // In a real implementation, you would store and retrieve these from a database
  
  // For now, we'll use placeholder values
  let _result : TransactionResult = {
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
  
  // Log the updated transaction result (since submitTransactionFeedback doesn't exist)
  // In production, this would submit updated feedback to the dynamic routing parameters module
  // In production, this would periodically save parameter adjustments
};

}; // End of module
