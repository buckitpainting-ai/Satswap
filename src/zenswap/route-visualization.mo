// Multi-Hop Route Visualization Helper Module
// Provides visualization utilities for multi-hop routes

import Nat "mo:base/Nat";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Buffer "mo:base/Buffer";
import Principal "mo:base/Principal";

// Import advanced routing modules
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing/lib";
import RoutingIntegration "./advanced-routing-integration";

module {
  // ============================================================================
  // TYPE DEFINITIONS
  // ============================================================================
  
  public type RouteNode = {
    id : Text;
    name : Text;
    symbol : Text;
    chain : Text;
    nodeType : Text;
    value : Float;
  };
  
  public type RouteEdge = {
    source : Text;
    target : Text;
    edgeType : Text;
    value : Float;
    protocol : Text;
    fee : Float;
    priceImpact : Float;
    executionTime : Float;
  };
  
  public type RouteGraph = {
    nodes: [RouteNode];
    edges: [RouteEdge];
  };
  
  public type RouteVisualization = {
    graph: RouteGraph;
    metrics: {
      totalHops: Nat;
      totalPriceImpact: Float;
      totalFees: Float;
      totalExecutionTime: Float;
      successProbability: Float;
    };
    highlights: {
      bestPath: [Text];
      highRiskEdges: [Text];
      highFeeEdges: [Text];
    };
  };
  
  // ============================================================================
  // PUBLIC FUNCTIONS
  // ============================================================================
  
  // Generate visualization data for a multi-hop route
  public func visualizeRoute(
    route: AdvancedMultiHopRouting.MultiHopRoute
  ) : RouteVisualization {
    // Extract nodes and edges
    let nodes = Buffer.Buffer<RouteNode>(route.hops.size() + 1);
    let edges = Buffer.Buffer<RouteEdge>(route.hops.size());
    
    // Track node ids to avoid duplicates
    var nodeIds = Buffer.Buffer<Text>(route.hops.size() + 1);
    
    // Track critical paths
    let bestPath = Buffer.Buffer<Text>(route.hops.size());
    let highRiskEdges = Buffer.Buffer<Text>(route.hops.size());
    let highFeeEdges = Buffer.Buffer<Text>(route.hops.size());
    
    // Process each hop to extract nodes and edges
    for (i in Nat.range(0, route.hops.size() - 1)) {
      let hop = route.hops[i];
      
      // Process source node of hop if not already added
      if (not Array.contains<Text>(Buffer.toArray(nodeIds), hop.fromToken, Text.equal)) {
        let sourceNode = createNode(hop.fromToken);
        nodes.add(sourceNode);
        nodeIds.add(hop.fromToken);
      };
      
      // Process target node of hop
      if (not Array.contains<Text>(Buffer.toArray(nodeIds), hop.toToken, Text.equal)) {
        let targetNode = createNode(hop.toToken);
        nodes.add(targetNode);
        nodeIds.add(hop.toToken);
      };
      
      // Create edge
      let edge = createEdge(hop);
      edges.add(edge);
      
      // Add to best path
      bestPath.add(hop.fromToken # "->" # hop.toToken);
      
      // Check for high risk or high fee edges
      if (hop.priceImpact > 0.01) {  // Price impact > 1%
        highRiskEdges.add(hop.fromToken # "->" # hop.toToken);
      };
      
      if (hop.fee > 0.005 * hop.outputAmount) {  // Fee > 0.5% of output
        highFeeEdges.add(hop.fromToken # "->" # hop.toToken);
      };
    };
    
    // Create metrics
    let metrics = {
      totalHops = route.hops.size();
      totalPriceImpact = route.totalPriceImpact;
      totalFees = route.totalFee;
      totalExecutionTime = route.totalExecutionTime;
      successProbability = route.successProbability;
    };
    
    // Create highlights
    let highlights = {
      bestPath = Buffer.toArray(bestPath);
      highRiskEdges = Buffer.toArray(highRiskEdges);
      highFeeEdges = Buffer.toArray(highFeeEdges);
    };
    
    // Create graph
    let graph = {
      nodes = Buffer.toArray(nodes);
      edges = Buffer.toArray(edges);
    };
    
    return {
      graph = graph;
      metrics = metrics;
      highlights = highlights;
    };
  };
  
  // Generate comparison visualization for multiple routes
  public func visualizeRouteComparison(
    routes: [AdvancedMultiHopRouting.MultiHopRoute]
  ) : [RouteVisualization] {
    Array.map<AdvancedMultiHopRouting.MultiHopRoute, RouteVisualization>(
      routes, 
      visualizeRoute
    );
  };
  
  // Generate textual representation of a route for CLI or logging
  public func generateRouteTextRepresentation(
    route: AdvancedMultiHopRouting.MultiHopRoute
  ) : Text {
    var result = "Multi-hop Route (" # Nat.toText(route.hops.size()) # " hops):\n";
    result #= "==============================================\n";
    
    // Format numbers
    let totalOutputFormatted = formatFloat(route.totalOutput, 6);
    let totalFeeFormatted = formatFloat(route.totalFee, 6);
    let totalExecutionTimeFormatted = formatFloat(route.totalExecutionTime, 2);
    let totalPriceImpactFormatted = formatFloat(route.totalPriceImpact * 100, 2);
    let successProbabilityFormatted = formatFloat(route.successProbability * 100, 2);
    
    // Add summary
    result #= "Output Amount: " # totalOutputFormatted # "\n";
    result #= "Total Fee: " # totalFeeFormatted # "\n";
    result #= "Execution Time: " # totalExecutionTimeFormatted # "ms\n";
    result #= "Price Impact: " # totalPriceImpactFormatted # "%\n";
    result #= "Success Probability: " # successProbabilityFormatted # "%\n\n";
    
    result #= "Path:\n";
    
    // Add hops
    for (i in Nat.range(0, route.hops.size() - 1)) {
      let hop = route.hops[i];
      let hopNumber = Nat.toText(i + 1);
      let outputFormatted = formatFloat(hop.outputAmount, 6);
      let feeFormatted = formatFloat(hop.fee, 6);
      let priceImpactFormatted = formatFloat(hop.priceImpact * 100, 2);
      
      result #= "  Hop " # hopNumber # ": " # hop.fromToken # " → " # hop.toToken # "\n";
      result #= "    Pool: " # hop.poolAddress # "\n";
      result #= "    Output: " # outputFormatted # "\n";
      result #= "    Fee: " # feeFormatted # "\n";
      result #= "    Price Impact: " # priceImpactFormatted # "%\n";
      
      if (i < route.hops.size() - 1) {
        result #= "\n";
      };
    };
    
    return result;
  };
  
  // Generate a simple HTML visualization for a route
  public func generateHTMLRouteVisualization(
    route: AdvancedMultiHopRouting.MultiHopRoute
  ) : Text {
    var html = "<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: Arial, sans-serif; margin: 20px; }
    .route-container { max-width: 800px; margin: 0 auto; }
    .route-header { background-color: #f0f0f0; padding: 15px; border-radius: 5px; }
    .route-metrics { display: flex; justify-content: space-between; margin-top: 20px; }
    .metric-box { background-color: #f9f9f9; padding: 10px; border-radius: 5px; text-align: center; width: 18%; }
    .hop-container { margin-top: 30px; }
    .hop { background-color: #f5f5f5; padding: 15px; margin-bottom: 10px; border-radius: 5px; }
    .hop-header { display: flex; justify-content: space-between; }
    .hop-details { margin-top: 10px; display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
    .hop-detail { background-color: white; padding: 8px; border-radius: 3px; }
    .high-impact { color: #d9534f; }
    .arrow-container { text-align: center; padding: 5px; }
    .arrow { font-size: 24px; }
  </style>
</head>
<body>
  <div class='route-container'>
    <div class='route-header'>
      <h2>Multi-hop Route (" # Nat.toText(route.hops.size()) # " hops)</h2>
    </div>
    
    <div class='route-metrics'>
      <div class='metric-box'>
        <div>Output</div>
        <div><strong>" # formatFloat(route.totalOutput, 4) # "</strong></div>
      </div>
      <div class='metric-box'>
        <div>Fee</div>
        <div><strong>" # formatFloat(route.totalFee, 4) # "</strong></div>
      </div>
      <div class='metric-box'>
        <div>Time</div>
        <div><strong>" # formatFloat(route.totalExecutionTime, 2) # " ms</strong></div>
      </div>
      <div class='metric-box'>
        <div>Price Impact</div>
        <div><strong>" # formatFloat(route.totalPriceImpact * 100, 2) # "%</strong></div>
      </div>
      <div class='metric-box'>
        <div>Success Rate</div>
        <div><strong>" # formatFloat(route.successProbability * 100, 2) # "%</strong></div>
      </div>
    </div>
    
    <div class='hop-container'>";
    
    // Generate hop HTML
    for (i in Nat.range(0, route.hops.size() - 1)) {
      let hop = route.hops[i];
      let hopNumber = Nat.toText(i + 1);
      let priceImpactClass = if (hop.priceImpact > 0.01) { "high-impact" } else { "" };
      
      html #= "
      <div class='hop'>
        <div class='hop-header'>
          <div><strong>Hop " # hopNumber # "</strong></div>
          <div>" # hop.fromToken # " → " # hop.toToken # "</div>
        </div>
        <div class='hop-details'>
          <div class='hop-detail'>
            <div>Pool</div>
            <div>" # hop.poolAddress # "</div>
          </div>
          <div class='hop-detail'>
            <div>Output</div>
            <div>" # formatFloat(hop.outputAmount, 6) # "</div>
          </div>
          <div class='hop-detail'>
            <div>Fee</div>
            <div>" # formatFloat(hop.fee, 6) # "</div>
          </div>
          <div class='hop-detail'>
            <div>Price Impact</div>
            <div class='" # priceImpactClass # "'>" # formatFloat(hop.priceImpact * 100, 2) # "%</div>
          </div>
        </div>
      </div>";
      
      // Add arrow between hops
      if (i < route.hops.size() - 1) {
        html #= "
      <div class='arrow-container'>
        <div class='arrow'>↓</div>
      </div>";
      };
    };
    
    html #= "
    </div>
  </div>
</body>
</html>";
    
    return html;
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  // Create a node from a token symbol
  private func createNode(tokenSymbol: Text) : RouteNode {
    // Extract chain and symbol from token identifier
    let parts = Text.split(tokenSymbol, #char(':'));
    let chain = if (parts.size() > 1) { parts[0] } else { "ETH" };  // Default to ETH
    let symbol = if (parts.size() > 1) { parts[1] } else { tokenSymbol };
    
    return {
      id = tokenSymbol;
      name = symbol;
      symbol = symbol;
      chain = chain;
      nodeType = "token";
      value = 1.0;  // Default value
    };
  };
  
  // Create an edge from a hop
  private func createEdge(hop: AdvancedMultiHopRouting.RoutingHop) : RouteEdge {
    // Extract protocol from pool address
    let parts = Text.split(hop.poolAddress, #char(':'));
    let protocol = if (parts.size() > 1) { parts[0] } else { "unknown" };
    
    // Determine edge type
    let edgeTypeValue = if (Text.startsWith(hop.poolAddress, #text("bridge:"))) {
      "bridge"
    } else {
      "swap"
    };
    
    return {
      source = hop.fromToken;
      target = hop.toToken;
      edgeType = edgeTypeValue;
      value = hop.outputAmount;
      protocol = protocol;
      fee = hop.fee;
      priceImpact = hop.priceImpact;
      executionTime = hop.executionTime;
    };
  };
  
  // Format a float number with specified decimal places
  private func formatFloat(value: Float, decimals: Nat) : Text {
    // Simple float formatting, in production would use a proper formatting library
    let multiplier = Float.pow(10, Float.fromInt(decimals));
    let scaled = Float.nearest(value * multiplier) / multiplier;
    
    // Convert to text (this is simplified, actual implementation would handle more cases)
    var text = Float.toText(scaled);
    
    // Ensure we have decimal places
    if (not Text.contains(text, #char('.'))) {
      text := text # ".0";
    };
    
    return text;
  };
};
