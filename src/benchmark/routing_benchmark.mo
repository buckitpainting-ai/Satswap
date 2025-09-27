// Advanced Multi-Hop Routing Benchmark Module

import Float "mo:base/Float";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Debug "mo:base/Debug";
import Principal "mo:base/Principal";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import Time "mo:base/Time";
import Text "mo:base/Text";

// Import modules to benchmark
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing";
import RoutingIntegration "../zenswap/advanced-routing-integration";
import NexusRouting "../zenswap/nexus-advanced-routing";

actor {
  // ============================================================================
  // TYPES
  // ============================================================================
  
  public type BenchmarkResult = {
    name : Text;
    executionTimeMs : Int;
    memoryUsageKB : Nat;
    routeHopCount : Nat;
    priceImpact : Float;
    success : Bool;
    details : Text;
  };
  
  public type BenchmarkScenario = {
    name : Text;
    fromToken : Principal;
    toToken : Principal;
    amount : Nat;
    maxHops : Nat;
    priority : AdvancedMultiHopRouting.RoutePriority;
    includeCrossChain : Bool;
    useAIPredictions : Bool;
  };
  
  // ============================================================================
  // SETUP
  // ============================================================================
  
  // Create mock token principals for testing
  let token1 = Principal.fromText("aaaaa-aa");
  let token2 = Principal.fromText("bbbbb-bb");
  let token3 = Principal.fromText("ccccc-cc");
  let token4 = Principal.fromText("ddddd-dd");
  let token5 = Principal.fromText("eeeee-ee");
  let token6 = Principal.fromText("fffff-ff");
  let token7 = Principal.fromText("ggggg-gg");
  let token8 = Principal.fromText("hhhhh-hh");
  
  // Create different benchmark scenarios
  let scenarios : [BenchmarkScenario] = [
    {
      name = "Simple direct swap";
      fromToken = token1;
      toToken = token2;
      amount = 1_000_000_000;
      maxHops = 1;
      priority = #balanced;
      includeCrossChain = false;
      useAIPredictions = false;
    },
    {
      name = "2-hop route with price impact focus";
      fromToken = token1;
      toToken = token3;
      amount = 5_000_000_000;
      maxHops = 2;
      priority = #minPriceImpact;
      includeCrossChain = false;
      useAIPredictions = false;
    },
    {
      name = "3-hop route with speed focus";
      fromToken = token1;
      toToken = token4;
      amount = 1_000_000_000;
      maxHops = 3;
      priority = #minTime;
      includeCrossChain = false;
      useAIPredictions = false;
    },
    {
      name = "Cross-chain swap with reliability focus";
      fromToken = token1;
      toToken = token5;
      amount = 2_000_000_000;
      maxHops = 3;
      priority = #maxReliability;
      includeCrossChain = true;
      useAIPredictions = false;
    },
    {
      name = "Complex multi-hop with AI prediction";
      fromToken = token1;
      toToken = token7;
      amount = 10_000_000_000;
      maxHops = 4;
      priority = #balanced;
      includeCrossChain = true;
      useAIPredictions = true;
    },
    {
      name = "High value transaction";
      fromToken = token2;
      toToken = token8;
      amount = 50_000_000_000;
      maxHops = 3;
      priority = #minGasCost;
      includeCrossChain = true;
      useAIPredictions = true;
    }
  ];
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Run benchmarks for all scenarios
  public func runBenchmarks() : async [BenchmarkResult] {
    let results = Buffer.Buffer<BenchmarkResult>(scenarios.size());
    
    for (scenario in scenarios.vals()) {
      Debug.print("Running benchmark: " # scenario.name);
      let result = await runScenarioBenchmark(scenario);
      results.add(result);
    };
    
    return Buffer.toArray(results);
  };
  
  // Run specific benchmark by name
  public func runNamedBenchmark(benchmarkName : Text) : async ?BenchmarkResult {
    for (scenario in scenarios.vals()) {
      if (scenario.name == benchmarkName) {
        Debug.print("Running benchmark: " # scenario.name);
        let result = await runScenarioBenchmark(scenario);
        return ?result;
      };
    };
    
    Debug.print("Benchmark not found: " # benchmarkName);
    return null;
  };
  
  // Get comparative report of all benchmarks
  public func getComparativeReport() : async Text {
    let results = await runBenchmarks();
    
    var report = "\n===== ADVANCED MULTI-HOP ROUTING BENCHMARK RESULTS =====\n\n";
    report #= formatAsTable(results);
    
    // Add summary statistics
    report #= "\n\n===== SUMMARY STATISTICS =====\n\n";
    
    // Calculate averages
    let avgTime = Array.foldLeft<BenchmarkResult, Int>(
      results,
      0,
      func(sum, result) { sum + result.executionTimeMs }
    ) / results.size();
    
    let avgHops = Array.foldLeft<BenchmarkResult, Nat>(
      results,
      0,
      func(sum, result) { sum + result.routeHopCount }
    ) / results.size();
    
    let avgPriceImpact = Array.foldLeft<BenchmarkResult, Float>(
      results,
      0,
      func(sum, result) { sum + result.priceImpact }
    ) / Float.fromInt(results.size());
    
    // Find fastest/slowest
    var fastestTime = results[0].executionTimeMs;
    var fastestName = results[0].name;
    var slowestTime = results[0].executionTimeMs;
    var slowestName = results[0].name;
    
    for (result in results.vals()) {
      if (result.executionTimeMs < fastestTime) {
        fastestTime := result.executionTimeMs;
        fastestName := result.name;
      };
      
      if (result.executionTimeMs > slowestTime) {
        slowestTime := result.executionTimeMs;
        slowestName := result.name;
      };
    };
    
    report #= "Average Execution Time: " # Int.toText(avgTime) # " ms\n";
    report #= "Average Hop Count: " # Nat.toText(avgHops) # "\n";
    report #= "Average Price Impact: " # formatFloat(avgPriceImpact * 100, 2) # "%\n";
    report #= "Fastest Scenario: " # fastestName # " (" # Int.toText(fastestTime) # " ms)\n";
    report #= "Slowest Scenario: " # slowestName # " (" # Int.toText(slowestTime) # " ms)\n";
    
    // Calculate performance difference
    let perfDiff = Float.fromInt(slowestTime) / Float.fromInt(fastestTime);
    report #= "Performance Range: " # formatFloat(perfDiff, 2) # "x difference between fastest and slowest\n";
    
    return report;
  };
  
  // Get detailed report for a specific benchmark
  public func getDetailedBenchmarkReport(benchmarkName : Text) : async Text {
    let benchmarkResult = await runNamedBenchmark(benchmarkName);
    
    switch (benchmarkResult) {
      case (null) {
        return "Benchmark not found: " # benchmarkName;
      };
      case (?result) {
        var report = "\n===== DETAILED BENCHMARK REPORT: " # benchmarkName # " =====\n\n";
        
        report #= "Execution Time: " # Int.toText(result.executionTimeMs) # " ms\n";
        report #= "Memory Usage: " # Nat.toText(result.memoryUsageKB) # " KB\n";
        report #= "Route Hop Count: " # Nat.toText(result.routeHopCount) # "\n";
        report #= "Price Impact: " # formatFloat(result.priceImpact * 100, 2) # "%\n";
        report #= "Success: " # (if (result.success) "Yes" else "No") # "\n\n";
        
        report #= "Details:\n" # result.details # "\n";
        
        // Find matching scenario
        for (scenario in scenarios.vals()) {
          if (scenario.name == benchmarkName) {
            report #= "\nScenario Configuration:\n";
            report #= "- From Token: " # Principal.toText(scenario.fromToken) # "\n";
            report #= "- To Token: " # Principal.toText(scenario.toToken) # "\n";
            report #= "- Amount: " # Nat.toText(scenario.amount) # "\n";
            report #= "- Max Hops: " # Nat.toText(scenario.maxHops) # "\n";
            report #= "- Priority: " # priorityToText(scenario.priority) # "\n";
            report #= "- Cross-Chain: " # (if (scenario.includeCrossChain) "Enabled" else "Disabled") # "\n";
            report #= "- AI Predictions: " # (if (scenario.useAIPredictions) "Enabled" else "Disabled") # "\n";
            
            return report;
          };
        };
        
        return report;
      };
    };
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Run a single benchmark scenario
  private func runScenarioBenchmark(scenario : BenchmarkScenario) : async BenchmarkResult {
    let startTime = Time.now();
    var success = true;
    var details = "";
    var routeHopCount : Nat = 0;
    var priceImpact : Float = 0;
    
    try {
      // Set up benchmark config
      let nexusConfig : NexusRouting.NexusRouteConfig = {
        maxHops = scenario.maxHops;
        timeoutMs = 5000;
        includeCrossChain = scenario.includeCrossChain;
        optimizeFor = priorityToNexusPriority(scenario.priority);
        useAIPredictions = scenario.useAIPredictions;
        slippageTolerance = 0.005;
      };
      
      // Run the benchmark
      let routeResult = await NexusRouting.calculateNexusRoute(
        scenario.fromToken,
        scenario.toToken,
        scenario.amount,
        ?nexusConfig
      );
      
      // Gather metrics
      routeHopCount := routeResult.bestRoute.hops.size();
      priceImpact := routeResult.bestRoute.totalPriceImpact;
      
      // Record details
      details := "Route found with " # Nat.toText(routeHopCount) # " hops\n";
      details #= "Total output: " # Float.toText(routeResult.bestRoute.totalOutput) # "\n";
      details #= "Total fee: " # Float.toText(routeResult.bestRoute.totalFee) # "\n";
      details #= "Execution time: " # Float.toText(routeResult.bestRoute.totalExecutionTime) # " ms\n";
      details #= "Price impact: " # Float.toText(routeResult.bestRoute.totalPriceImpact * 100) # "%\n";
      details #= "Success probability: " # Float.toText(routeResult.bestRoute.successProbability * 100) # "%\n";
      
      // Add path details
      details #= "\nPath: ";
      if (routeResult.bestRoute.hops.size() > 0) {
        details #= routeResult.bestRoute.hops[0].fromToken;
        
        for (hop in routeResult.bestRoute.hops.vals()) {
          details #= " → " # hop.toToken;
        };
      };
      
    } catch (e) {
      success := false;
      details := "Error: " # debug_show(e);
    };
    
    // Calculate execution time
    let executionTimeMs = (Time.now() - startTime) / 1_000_000;
    
    // Estimate memory usage (simplified)
    let memoryUsageKB : Nat = 1024 + routeHopCount * 64;  // Simplified estimate
    
    return {
      name = scenario.name;
      executionTimeMs = executionTimeMs;
      memoryUsageKB = memoryUsageKB;
      routeHopCount = routeHopCount;
      priceImpact = priceImpact;
      success = success;
      details = details;
    };
  };
  
  // Format results as a table
  private func formatAsTable(results : [BenchmarkResult]) : Text {
    var table = "Scenario                        | Time (ms) | Hops | Price Impact | Success\n";
    table #= "--------------------------------|-----------|------|--------------|--------\n";
    
    for (result in results.vals()) {
      let nameCol = padOrTruncate(result.name, 32);
      let timeCol = padLeft(Int.toText(result.executionTimeMs), 9);
      let hopsCol = padLeft(Nat.toText(result.routeHopCount), 4);
      let impactCol = padLeft(formatFloat(result.priceImpact * 100, 2) # "%", 12);
      let successCol = if (result.success) "Yes" else "No";
      
      table #= nameCol # " | " # timeCol # " | " # hopsCol # " | " # impactCol # " | " # successCol # "\n";
    };
    
    return table;
  };
  
  // Convert priority enum to string
  private func priorityToText(priority : AdvancedMultiHopRouting.RoutePriority) : Text {
    switch (priority) {
      case (#minPriceImpact) { "Min Price Impact" };
      case (#minTime) { "Min Time" };
      case (#minGasCost) { "Min Gas Cost" };
      case (#maxReliability) { "Max Reliability" };
      case (#balanced) { "Balanced" };
    };
  };
  
  // Convert priority enum to nexus priority
  private func priorityToNexusPriority(priority : AdvancedMultiHopRouting.RoutePriority) : {
    #priceImpact;
    #executionSpeed;
    #gasCost;
    #reliability;
    #balanced;
  } {
    switch (priority) {
      case (#minPriceImpact) { #priceImpact };
      case (#minTime) { #executionSpeed };
      case (#minGasCost) { #gasCost };
      case (#maxReliability) { #reliability };
      case (#balanced) { #balanced };
    };
  };
  
  // Format float with specified precision
  private func formatFloat(value : Float, decimals : Nat) : Text {
    // Simple float formatting, in production would use a proper formatting library
    let multiplier = Float.pow(10, Float.fromInt(decimals));
    let scaled = Float.nearest(value * multiplier) / multiplier;
    
    // Convert to text
    var text = Float.toText(scaled);
    
    // Ensure we have decimal places
    if (not Text.contains(text, #char('.'))) {
      text := text # ".0";
    };
    
    return text;
  };
  
  // Pad string on left with spaces
  private func padLeft(text : Text, length : Nat) : Text {
    let padding = length - Text.size(text);
    if (padding <= 0) {
      return text;
    };
    
    return Text.join("", Array.tabulate<Text>(padding, func(_ : Nat) : Text { " " })) # text;
  };
  
  // Pad or truncate string to specified length
  private func padOrTruncate(text : Text, length : Nat) : Text {
    if (Text.size(text) > length) {
      return Text.substring(text, 0, length - 3) # "...";
    };
    
    return text # Text.join("", Array.tabulate<Text>(length - Text.size(text), func(_ : Nat) : Text { " " }));
  };
};
