// Example integration of AI-enhanced routing functions
import { calculateNexusRoute } from "./nexus-routing-helpers";

// Define necessary parameters
const fromToken = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai"); // Example token
const toToken = Principal.fromText("rdmx6-jaaaa-aaaaa-aaadq-cai");   // Example token
const amount = 1000_000_000;  // Example amount (1 token with 9 decimals)
const nexusLiquidityThreshold = 100_000_000_000;  // Example threshold
const nexusTokenCanister = "ryjl3-tyaaa-aaaaa-aaaba-cai";  // Example Nexus token

// Execute the AI-enhanced route calculation
console.log("Calculating optimal route with AI predictions...");
const optimalRoute = await calculateNexusRoute(
  fromToken,
  toToken,
  amount,
  nexusLiquidityThreshold,
  nexusTokenCanister
);

// Log the details of the AI-enhanced route
console.log("AI Route Recommendation Details:");
console.log(`Route Type: ${routeTypeToText(optimalRoute.routeType)}`);
console.log(`Expected Output: ${optimalRoute.expectedOutput}`);
console.log(`Total Fees: ${optimalRoute.totalFees}`);
console.log(`Success Probability: ${(optimalRoute.successProbability * 100).toFixed(2)}%`);
console.log(`Execution Time: ${optimalRoute.executionTime} seconds`);
console.log(`Liquidity Score: ${(optimalRoute.liquidityScore * 100).toFixed(2)}%`);
console.log(`Cost Savings: ${(optimalRoute.costSavings * 100).toFixed(2)}%`);
console.log(`Path: ${optimalRoute.path.join(" -> ")}`);

// Display bridge information if this is a cross-chain route
if (optimalRoute.bridgeInfo) {
  console.log("Bridge Information:");
  console.log(`Bridge Name: ${optimalRoute.bridgeInfo.bridgeName}`);
  console.log(`Source Chain: ${optimalRoute.bridgeInfo.sourceChain}`);
  console.log(`Destination Chain: ${optimalRoute.bridgeInfo.destinationChain}`);
  console.log(`Estimated Time: ${optimalRoute.bridgeInfo.estimatedTime} seconds`);
  console.log(`Bridge Fee: ${optimalRoute.bridgeInfo.bridgeFee}`);
  console.log(`Security Score: ${(optimalRoute.bridgeInfo.securityScore * 100).toFixed(2)}%`);
}

// Display alternative routes suggested by the AI
console.log("Alternative Routes:");
for (const altRoute of optimalRoute.alternativeRoutes) {
  console.log(`- ${routeTypeToText(altRoute.routeType)}`);
  console.log(`  Difference: ${(altRoute.relativeDifference * 100).toFixed(2)}%`);
  console.log(`  Tradeoff: ${altRoute.tradeoff}`);
}

// Display prediction ID for tracking and feedback
console.log(`AI Prediction ID: ${optimalRoute.predictionId}`);
