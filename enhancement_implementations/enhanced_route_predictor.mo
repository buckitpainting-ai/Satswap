// =========================================================================
// File: src/ai_canister/route_predictor.mo
//
// Enhanced Route Prediction and Optimization for Zenswap AI
// This module implements AI-based cross-chain route prediction and optimization
// using historical data, current network conditions, and liquidity information.
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Time "mo:base/Time";
import Option "mo:base/Option";
import List "mo:base/List";

// Import the centralized library modules
import Lib "lib/lib";

module {
  // Create a singleton instance to use throughout this module
  private let routePredictorInstance = Lib.RoutePredictor.getInstance();
  
  // Re-export original types for compatibility
  public type RouteMetrics = Lib.RoutePredictor.RouteMetrics;
  public type Route = Lib.RoutePredictor.Route;
  public type RoutePrediction = Lib.RoutePredictor.RoutePrediction;
  public type BridgePerformance = Lib.RoutePredictor.BridgePerformance;
  
  // Re-export new route optimization types
  public type NetworkNode = Lib.RoutePredictor.NetworkNode;
  public type NetworkEdge = Lib.RoutePredictor.NetworkEdge;
  public type NodeId = Lib.RoutePredictor.NodeId;
  public type EdgeId = Lib.RoutePredictor.EdgeId;
  public type ChainId = Lib.RoutePredictor.ChainId;
  public type Token = Lib.RoutePredictor.Token;
  public type NetworkState = Lib.RoutePredictor.NetworkState;
  public type RouteSegment = Lib.RoutePredictor.RouteSegment;
  public type OptimizedRoute = Lib.RoutePredictor.OptimizedRoute;
  public type RouteConstraint = Lib.RoutePredictor.RouteConstraint;
  public type OptimizationMetric = Lib.RoutePredictor.OptimizationMetric;
  public type RoutePreference = Lib.RoutePredictor.RoutePreference;
  public type RoutingResult = Lib.RoutePredictor.RoutingResult;
  
  // =========================================================================
  // ORIGINAL ROUTE PREDICTION FUNCTIONS
  // =========================================================================
  
  public func predictRoute(
    startChain: Text,
    endChain: Text,
    amount: Float,
    token: Text,
    preferredBridges: [Text]
  ) : RoutePrediction {
    routePredictorInstance.predictRoute(startChain, endChain, amount, token, preferredBridges)
  };
  
  public func analyzeBridgePerformance(bridgeId: Text) : BridgePerformance {
    routePredictorInstance.analyzeBridgePerformance(bridgeId)
  };
  
  public func evaluateRoute(route: Route) : RouteMetrics {
    routePredictorInstance.evaluateRoute(route)
  };
  
  // =========================================================================
  // NEW ROUTE OPTIMIZATION FUNCTIONS
  // =========================================================================
  
  // Optimal Route Finder functions
  public func findOptimalRoute(
    sourceChain: ChainId,
    targetChain: ChainId,
    sourceToken: Token,
    targetToken: Token,
    amount: Float,
    constraints: [RouteConstraint],
    preferences: RoutePreference
  ) : RoutingResult {
    routePredictorInstance.findOptimalRoute(
      sourceChain,
      targetChain,
      sourceToken,
      targetToken,
      amount,
      constraints,
      preferences
    )
  };
  
  public func getRankedRoutes(
    sourceChain: ChainId,
    targetChain: ChainId,
    sourceToken: Token,
    targetToken: Token,
    amount: Float,
    maxResults: Nat
  ) : [OptimizedRoute] {
    routePredictorInstance.getRankedRoutes(
      sourceChain,
      targetChain,
      sourceToken,
      targetToken,
      amount,
      maxResults
    )
  };
  
  public func estimateRouteMetrics(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    routePredictorInstance.estimateRouteMetrics(route, amount)
  };
  
  // Route Optimization Engine functions
  public func getCurrentNetworkState() : NetworkState {
    routePredictorInstance.getCurrentNetworkState()
  };
  
  public func optimizeForMetric(
    sourceChain: ChainId,
    targetChain: ChainId,
    metric: OptimizationMetric
  ) : [OptimizedRoute] {
    routePredictorInstance.optimizeForMetric(sourceChain, targetChain, metric)
  };
  
  public func simulateRouteExecution(
    route: OptimizedRoute,
    amount: Float
  ) : RouteMetrics {
    routePredictorInstance.simulateRouteExecution(route, amount)
  };
  
  // =========================================================================
  // BACKWARDS COMPATIBILITY CLASS
  // =========================================================================
  
  // For backward compatibility, keep the class available but have it delegate to the singleton
  public class RoutePredictorClass() {
    // Original route prediction functions
    public func predictRoute(
      startChain: Text,
      endChain: Text,
      amount: Float,
      token: Text,
      preferredBridges: [Text]
    ) : RoutePrediction {
      routePredictorInstance.predictRoute(startChain, endChain, amount, token, preferredBridges)
    };
    
    public func analyzeBridgePerformance(bridgeId: Text) : BridgePerformance {
      routePredictorInstance.analyzeBridgePerformance(bridgeId)
    };
    
    public func evaluateRoute(route: Route) : RouteMetrics {
      routePredictorInstance.evaluateRoute(route)
    };
    
    // New route optimization functions
    public func findOptimalRoute(
      sourceChain: ChainId,
      targetChain: ChainId,
      sourceToken: Token,
      targetToken: Token,
      amount: Float,
      constraints: [RouteConstraint],
      preferences: RoutePreference
    ) : RoutingResult {
      routePredictorInstance.findOptimalRoute(
        sourceChain,
        targetChain,
        sourceToken,
        targetToken,
        amount,
        constraints,
        preferences
      )
    };
    
    public func getRankedRoutes(
      sourceChain: ChainId,
      targetChain: ChainId,
      sourceToken: Token,
      targetToken: Token,
      amount: Float,
      maxResults: Nat
    ) : [OptimizedRoute] {
      routePredictorInstance.getRankedRoutes(
        sourceChain,
        targetChain,
        sourceToken,
        targetToken,
        amount,
        maxResults
      )
    };
    
    public func estimateRouteMetrics(
      route: OptimizedRoute,
      amount: Float
    ) : RouteMetrics {
      routePredictorInstance.estimateRouteMetrics(route, amount)
    };
    
    public func getCurrentNetworkState() : NetworkState {
      routePredictorInstance.getCurrentNetworkState()
    };
    
    public func optimizeForMetric(
      sourceChain: ChainId,
      targetChain: ChainId,
      metric: OptimizationMetric
    ) : [OptimizedRoute] {
      routePredictorInstance.optimizeForMetric(sourceChain, targetChain, metric)
    };
    
    public func simulateRouteExecution(
      route: OptimizedRoute,
      amount: Float
    ) : RouteMetrics {
      routePredictorInstance.simulateRouteExecution(route, amount)
    };
  };
};