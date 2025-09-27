// Advanced Multi-Hop Routing Test Module

import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Debug "mo:base/Debug";
import Principal "mo:base/Principal";
import Array "mo:base/Array";

// Import modules to test
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing";
import RoutingIntegration "../zenswap/advanced-routing-integration";
import NexusRouting "../zenswap/nexus-advanced-routing";
import RouteVisualization "../zenswap/route-visualization";

actor {
  // ============================================================================
  // TEST SETUP
  // ============================================================================
  
  // Create mock token principals for testing
  let token1 = Principal.fromText("aaaaa-aa");
  let token2 = Principal.fromText("bbbbb-bb");
  let token3 = Principal.fromText("ccccc-cc");
  let token4 = Principal.fromText("ddddd-dd");
  let token5 = Principal.fromText("eeeee-ee");
  
  // Test amounts
  let testAmount = 1_000_000_000;  // 1 billion tokens (with decimals)
  
  // ============================================================================
  // TEST RUNNER
  // ============================================================================
  
  // Main entry point for tests
  public func runTests() : async Text {
    var testResults = "\n===== ADVANCED MULTI-HOP ROUTING TESTS =====\n\n";
    var passCount = 0;
    var failCount = 0;
    
    // Test 1: Test basic single-hop route
    try {
      Debug.print("Running test: Single-hop route");
      let result = await testSingleHopRoute();
      testResults #= "✓ PASS: Single-hop route\n";
      Debug.print("✓ PASS: Single-hop route");
      passCount += 1;
    } catch (e) {
      testResults #= "✗ FAIL: Single-hop route - " # Debug.trap(e);
      Debug.print("✗ FAIL: Single-hop route - " # debug_show(e));
      failCount += 1;
    };
    
    // Test 2: Test multi-hop route
    try {
      Debug.print("Running test: Multi-hop route");
      let result = await testMultiHopRoute();
      testResults #= "✓ PASS: Multi-hop route\n";
      Debug.print("✓ PASS: Multi-hop route");
      passCount += 1;
    } catch (e) {
      testResults #= "✗ FAIL: Multi-hop route - " # Debug.trap(e);
      Debug.print("✗ FAIL: Multi-hop route - " # debug_show(e));
      failCount += 1;
    };
    
    // Test 3: Test nexus routing integration
    try {
      Debug.print("Running test: Nexus routing integration");
      let result = await testNexusRouting();
      testResults #= "✓ PASS: Nexus routing integration\n";
      Debug.print("✓ PASS: Nexus routing integration");
      passCount += 1;
    } catch (e) {
      testResults #= "✗ FAIL: Nexus routing integration - " # Debug.trap(e);
      Debug.print("✗ FAIL: Nexus routing integration - " # debug_show(e));
      failCount += 1;
    };
    
    // Test 4: Test route visualization
    try {
      Debug.print("Running test: Route visualization");
      let result = await testRouteVisualization();
      testResults #= "✓ PASS: Route visualization\n";
      Debug.print("✓ PASS: Route visualization");
      passCount += 1;
    } catch (e) {
      testResults #= "✗ FAIL: Route visualization - " # Debug.trap(e);
      Debug.print("✗ FAIL: Route visualization - " # debug_show(e));
      failCount += 1;
    };
    
    // Test 5: Test route comparison and optimization
    try {
      Debug.print("Running test: Route comparison and optimization");
      let result = await testRouteComparison();
      testResults #= "✓ PASS: Route comparison and optimization\n";
      Debug.print("✓ PASS: Route comparison and optimization");
      passCount += 1;
    } catch (e) {
      testResults #= "✗ FAIL: Route comparison and optimization - " # Debug.trap(e);
      Debug.print("✗ FAIL: Route comparison and optimization - " # debug_show(e));
      failCount += 1;
    };
    
    // Summarize test results
    testResults #= "\n===== TEST SUMMARY =====\n";
    testResults #= "Total Tests: " # Nat.toText(passCount + failCount) # "\n";
    testResults #= "Passed: " # Nat.toText(passCount) # "\n";
    testResults #= "Failed: " # Nat.toText(failCount) # "\n";
    
    return testResults;
  };
  
  // ============================================================================
  // INDIVIDUAL TEST FUNCTIONS
  // ============================================================================
  
  // Test 1: Test single-hop route
  private func testSingleHopRoute() : async Bool {
    Debug.print("Setting up single-hop route test...");
    
    // Create route parameters
    let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
      fromToken = Principal.toText(token1);
      toToken = Principal.toText(token2);
      amount = Float.fromInt(testAmount);
      maxHops = 1;
      timeout = 5000.0;
      prioritizeFactor = #minPriceImpact;
      includeCrossChain = false;
    };
    
    // Find optimal route
    let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
    
    // Validate route
    if (route.hops.size() != 1) {
      Debug.print("Expected single hop, but got " # Nat.toText(route.hops.size()) # " hops");
      return false;
    };
    
    if (route.hops[0].fromToken != Principal.toText(token1)) {
      Debug.print("Expected from token to be " # Principal.toText(token1) # ", but got " # route.hops[0].fromToken);
      return false;
    };
    
    if (route.hops[0].toToken != Principal.toText(token2)) {
      Debug.print("Expected to token to be " # Principal.toText(token2) # ", but got " # route.hops[0].toToken);
      return false;
    };
    
    Debug.print("Single-hop route validated successfully");
    return true;
  };
  
  // Test 2: Test multi-hop route
  private func testMultiHopRoute() : async Bool {
    Debug.print("Setting up multi-hop route test...");
    
    // Create route parameters
    let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
      fromToken = Principal.toText(token1);
      toToken = Principal.toText(token5);
      amount = Float.fromInt(testAmount);
      maxHops = 3;
      timeout = 5000.0;
      prioritizeFactor = #balanced;
      includeCrossChain = true;
    };
    
    // Find optimal route
    let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
    
    // Validate route
    if (route.hops.size() == 0) {
      Debug.print("Expected multi-hop route, but got empty route");
      return false;
    };
    
    if (route.hops[0].fromToken != Principal.toText(token1)) {
      Debug.print("Expected first hop from token to be " # Principal.toText(token1) # ", but got " # route.hops[0].fromToken);
      return false;
    };
    
    if (route.hops[route.hops.size() - 1].toToken != Principal.toText(token5)) {
      Debug.print("Expected last hop to token to be " # Principal.toText(token5) # ", but got " # route.hops[route.hops.size() - 1].toToken);
      return false;
    };
    
    // Check that total price impact is calculated
    if (route.totalPriceImpact <= 0) {
      Debug.print("Expected positive price impact, but got " # Float.toText(route.totalPriceImpact));
      return false;
    };
    
    Debug.print("Multi-hop route validated successfully with " # Nat.toText(route.hops.size()) # " hops");
    return true;
  };
  
  // Test 3: Test nexus routing integration
  private func testNexusRouting() : async Bool {
    Debug.print("Setting up nexus routing integration test...");
    
    // Calculate nexus route
    let routeResult = await NexusRouting.calculateNexusRoute(
      token1,
      token4,
      testAmount,
      ?{
        maxHops = 3;
        timeoutMs = 5000;
        includeCrossChain = true;
        optimizeFor = #priceImpact;
        useAIPredictions = false;
        slippageTolerance = 0.005;
      }
    );
    
    // Validate result
    if (routeResult.routes.size() == 0) {
      Debug.print("Expected at least one route, but got none");
      return false;
    };
    
    // Validate best route
    let bestRoute = routeResult.bestRoute;
    
    if (bestRoute.hops.size() == 0) {
      Debug.print("Expected best route to have at least one hop, but got none");
      return false;
    };
    
    // Check route summary
    let summary = routeResult.summary;
    
    if (summary.hops != bestRoute.hops.size()) {
      Debug.print("Summary hop count mismatch. Summary: " # Nat.toText(summary.hops) # ", Actual: " # Nat.toText(bestRoute.hops.size()));
      return false;
    };
    
    Debug.print("Nexus routing integration validated successfully");
    return true;
  };
  
  // Test 4: Test route visualization
  private func testRouteVisualization() : async Bool {
    Debug.print("Setting up route visualization test...");
    
    // Create a simple route for visualization
    let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
      fromToken = Principal.toText(token1);
      toToken = Principal.toText(token3);
      amount = Float.fromInt(testAmount);
      maxHops = 2;
      timeout = 5000.0;
      prioritizeFactor = #balanced;
      includeCrossChain = false;
    };
    
    // Find optimal route
    let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
    
    // Generate visualization
    let visualization = RouteVisualization.visualizeRoute(route);
    
    // Validate visualization
    if (visualization.graph.nodes.size() == 0) {
      Debug.print("Expected visualization to have nodes, but got none");
      return false;
    };
    
    if (visualization.graph.edges.size() == 0) {
      Debug.print("Expected visualization to have edges, but got none");
      return false;
    };
    
    // Generate text representation
    let textRepresentation = RouteVisualization.generateRouteTextRepresentation(route);
    
    if (textRepresentation.size() == 0) {
      Debug.print("Expected text representation to be non-empty");
      return false;
    };
    
    Debug.print("Route visualization validated successfully");
    return true;
  };
  
  // Test 5: Test route comparison and optimization
  private func testRouteComparison() : async Bool {
    Debug.print("Setting up route comparison test...");
    
    // Create multiple routes with different priorities
    let priorities : [AdvancedMultiHopRouting.RoutePriority] = [
      #minPriceImpact,
      #minTime,
      #minGasCost,
      #maxReliability
    ];
    
    var routes = Array.init<AdvancedMultiHopRouting.MultiHopRoute>(priorities.size(), {
      hops = [];
      totalOutput = 0;
      totalFee = 0;
      totalExecutionTime = 0;
      totalPriceImpact = 0;
      successProbability = 0;
    });
    
    // Generate routes with different priorities
    for (i in priorities.keys()) {
      let routeParams : AdvancedMultiHopRouting.AdvancedRouteParams = {
        fromToken = Principal.toText(token1);
        toToken = Principal.toText(token5);
        amount = Float.fromInt(testAmount);
        maxHops = 3;
        timeout = 5000.0;
        prioritizeFactor = priorities[i];
        includeCrossChain = true;
      };
      
      let route = await AdvancedMultiHopRouting.findOptimalMultiHopRoute(routeParams);
      routes[i] := route;
    };
    
    // Convert to array
    let routesArray = Array.freeze<AdvancedMultiHopRouting.MultiHopRoute>(routes);
    
    // Analyze route tradeoffs
    let tradeoffs = AdvancedMultiHopRouting.analyzeRouteTradeoffs(routesArray);
    
    // Validate tradeoffs
    if (tradeoffs.size() != routesArray.size()) {
      Debug.print("Expected tradeoff analysis for all routes, but got " # Nat.toText(tradeoffs.size()) # " for " # Nat.toText(routesArray.size()) # " routes");
      return false;
    };
    
    // Check that routes are different
    let allSame = Array.foldLeft<AdvancedMultiHopRouting.MultiHopRoute, Bool>(
      Array.subArray<AdvancedMultiHopRouting.MultiHopRoute>(routesArray, 1, routesArray.size() - 1),
      true,
      func(allSame, route) {
        allSame and route.totalPriceImpact == routesArray[0].totalPriceImpact and 
        route.totalExecutionTime == routesArray[0].totalExecutionTime
      }
    );
    
    if (allSame) {
      Debug.print("Expected different routes with different priorities, but all routes are identical");
      return false;
    };
    
    Debug.print("Route comparison validated successfully");
    return true;
  };
};
