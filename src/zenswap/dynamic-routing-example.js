// Example demonstrating dynamic parameter adjustment in route calculation

import { calculateNexusRoute } from "./nexus-routing-helpers";
import { getParameterAdjustments, getSystemPerformanceMetrics } from "./ai-feedback-loop";

// Define necessary parameters
const fromToken = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai");
const toToken = Principal.fromText("rdmx6-jaaaa-aaaaa-aaadq-cai");
const amount = 1000_000_000;
const nexusLiquidityThreshold = 100_000_000_000;
const nexusTokenCanister = "ryjl3-tyaaa-aaaaa-aaaba-cai";

async function demonstrateDynamicRouting() {
  console.log("=== Dynamic Parameter Adjustment Example ===");
  
  // Get current system performance metrics
  const metrics = await getSystemPerformanceMetrics();
  console.log("Current System Performance:");
  console.log(`- Success Rate: ${(metrics.successRate * 100).toFixed(2)}%`);
  console.log(`- Average Execution Time: ${metrics.averageExecutionTime.toFixed(2)} seconds`);
  console.log(`- Average Gas Usage: ${metrics.averageGasUsage.toFixed(2)}`);
  console.log(`- Average Slippage: ${(metrics.averageSlippage * 100).toFixed(2)}%`);
  console.log(`- Route Efficiency Score: ${(metrics.routeEfficiencyScore * 100).toFixed(2)}%`);
  
  // Get current parameter adjustments
  const adjustments = await getParameterAdjustments();
  console.log("\nCurrent Parameter Adjustments:");
  for (const adjustment of adjustments) {
    console.log(`- ${adjustment.parameterName}: ${adjustment.currentValue} -> ${adjustment.suggestedValue}`);
    console.log(`  Confidence: ${(adjustment.confidenceScore * 100).toFixed(2)}%`);
    console.log(`  Reasoning: ${adjustment.reasoning}`);
  }
  
  // Calculate route with dynamic parameters
  console.log("\nCalculating route with dynamic parameters...");
  const route = await calculateNexusRoute(
    fromToken,
    toToken,
    amount,
    nexusLiquidityThreshold,
    nexusTokenCanister
  );
  
  // Display the optimized route
  console.log("\nDynamically Optimized Route:");
  console.log(`- Route Type: ${routeTypeToText(route.routeType)}`);
  console.log(`- Expected Output: ${route.expectedOutput}`);
  console.log(`- Total Fees: ${route.totalFees}`);
  console.log(`- Execution Time: ${route.executionTime} seconds`);
  console.log(`- Success Probability: ${(route.successProbability * 100).toFixed(2)}%`);
  console.log(`- Path: ${route.path.join(" -> ")}`);
  
  if (route.bridgeInfo) {
    console.log("\nSelected Bridge:");
    console.log(`- Bridge Name: ${route.bridgeInfo.bridgeName}`);
    console.log(`- Source Chain: ${route.bridgeInfo.sourceChain}`);
    console.log(`- Destination Chain: ${route.bridgeInfo.destinationChain}`);
    console.log(`- Estimated Time: ${route.bridgeInfo.estimatedTime} seconds`);
    console.log(`- Bridge Fee: ${route.bridgeInfo.bridgeFee}`);
    console.log(`- Security Score: ${(route.bridgeInfo.securityScore * 100).toFixed(2)}%`);
  }
}

// Run the demonstration
demonstrateDynamicRouting().catch(error => {
  console.error("Error in demonstration:", error);
});
