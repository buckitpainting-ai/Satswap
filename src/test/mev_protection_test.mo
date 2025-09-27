// MEV Protection and Route Obfuscation Tests

import Debug "mo:base/Debug";
import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Time "mo:base/Time";

// Import modules to test
import AdvancedMultiHopRouting "../ai_canister/advanced_multi_hop_routing";
import MevProtection "../ai_canister/mev_protection";
import RouteObfuscation "../ai_canister/route_obfuscation";
import MevAttackDetection "../ai_canister/mev_attack_detection";
import PrivatePools "../ai_canister/private_pools";

actor MevProtectionTest {
  
  // Test data
  let ethToken = {
    symbol = "ETH";
    name = "Ethereum";
    decimals = 18;
    chainId = 1;
    address = "0xc02aaa39b223fe8d0a0e5c4f27ead9083c756cc2";
  };
  
  let usdcToken = {
    symbol = "USDC";
    name = "USD Coin";
    decimals = 6;
    chainId = 1;
    address = "0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48";
  };
  
  let daiToken = {
    symbol = "DAI";
    name = "Dai Stablecoin";
    decimals = 18;
    chainId = 1;
    address = "0x6b175474e89094c44da98b954eedeac495271d0f";
  };
  
  let ethChain = {
    id = 1;
    name = "Ethereum";
    nativeToken = "ETH";
  };
  
  // Sample pools
  let uniswapPool = {
    id = "uniswap-eth-usdc";
    name = "Uniswap ETH-USDC Pool";
    chainId = 1;
    protocol = "Uniswap V3";
    fee = 0.3;
    liquidity = 5000000.0;
    volumeLast24h = 1000000.0;
  };
  
  let sushiswapPool = {
    id = "sushiswap-eth-dai";
    name = "Sushiswap ETH-DAI Pool";
    chainId = 1;
    protocol = "Sushiswap";
    fee = 0.3;
    liquidity = 2000000.0;
    volumeLast24h = 500000.0;
  };
  
  // Create a sample route
  let sampleRoute = {
    sourceToken = ethToken;
    destinationToken = usdcToken;
    sourceChain = ethChain;
    destinationChain = ethChain;
    inputAmount = 10.0; // 10 ETH
    outputAmount = 25000.0; // 25,000 USDC
    hops = [
      {
        pool = uniswapPool;
        inputToken = ethToken;
        outputToken = usdcToken;
        inputAmount = 10.0;
        outputAmount = 25000.0;
        priceImpact = 0.005;
      }
    ];
    bridges = [];
    totalPriceImpact = 0.005;
    estimatedGasCost = 0.005;
    estimatedTime = 30;
  };
  
  // Create a more complex multi-hop route
  let multiHopRoute = {
    sourceToken = ethToken;
    destinationToken = usdcToken;
    sourceChain = ethChain;
    destinationChain = ethChain;
    inputAmount = 10.0; // 10 ETH
    outputAmount = 25000.0; // 25,000 USDC
    hops = [
      {
        pool = uniswapPool;
        inputToken = ethToken;
        outputToken = daiToken;
        inputAmount = 10.0;
        outputAmount = 25000.0;
        priceImpact = 0.005;
      },
      {
        pool = sushiswapPool;
        inputToken = daiToken;
        outputToken = usdcToken;
        inputAmount = 25000.0;
        outputAmount = 25000.0;
        priceImpact = 0.003;
      }
    ];
    bridges = [];
    totalPriceImpact = 0.008;
    estimatedGasCost = 0.008;
    estimatedTime = 45;
  };
  
  // ============================================================================
  // TEST FUNCTIONS
  // ============================================================================
  
  // Test MEV protection for a simple route
  public func testMevProtectionSimpleRoute() : async Text {
    Debug.print("Testing MEV protection for a simple route...");
    
    try {
      // Analyze MEV threat for a simple route
      let threatAnalysis = await MevAttackDetection.analyzeMevThreat(
        sampleRoute,
        25000.0 // Value in USD
      );
      
      Debug.print("MEV Threat Analysis:");
      Debug.print("Risk Score: " # Float.toText(threatAnalysis.overallRiskScore));
      Debug.print("Detected Vectors: " # Nat.toText(threatAnalysis.detectedVectors.size()));
      
      // Apply MEV protection based on the threat analysis
      let protectedRoute = await MevProtection.protectRouteFromMev(
        sampleRoute,
        threatAnalysis.recommendedProtectionLevel,
        null // No custom strategies
      );
      
      Debug.print("Protected Route Created:");
      Debug.print("Original Routes: 1");
      Debug.print("Protected Routes: " # Nat.toText(protectedRoute.protectedRoutes.size()));
      Debug.print("Privacy Score: " # Float.toText(protectedRoute.estimatedProtectionImpact.privacyScore));
      Debug.print("Frontrunning Resistance: " # Float.toText(protectedRoute.estimatedProtectionImpact.frontrunningResistance));
      
      // Test passed if we got a protected route with at least the same number of routes
      if (protectedRoute.protectedRoutes.size() >= 1) {
        return "✅ MEV protection for simple route test passed";
      } else {
        return "❌ MEV protection for simple route test failed";
      }
    } catch (e) {
      return "❌ MEV protection for simple route test failed with error: " # Debug.toText(e);
    };
  };
  
  // Test MEV protection for a multi-hop route
  public func testMevProtectionMultiHopRoute() : async Text {
    Debug.print("Testing MEV protection for a multi-hop route...");
    
    try {
      // Apply aggressive protection to multi-hop route
      let protectedRoute = await MevProtection.protectRouteFromMev(
        multiHopRoute,
        #aggressive,
        null // No custom strategies
      );
      
      Debug.print("Protected Multi-hop Route:");
      Debug.print("Original Routes: 1");
      Debug.print("Protected Routes: " # Nat.toText(protectedRoute.protectedRoutes.size()));
      Debug.print("Privacy Score: " # Float.toText(protectedRoute.estimatedProtectionImpact.privacyScore));
      Debug.print("Slippage Impact: " # Float.toText(protectedRoute.estimatedProtectionImpact.slippageImpact));
      Debug.print("Gas Cost Impact: " # Float.toText(protectedRoute.estimatedProtectionImpact.gasCostImpact));
      
      // For aggressive protection, we expect route splitting
      if (protectedRoute.protectedRoutes.size() > 1) {
        return "✅ MEV protection for multi-hop route test passed";
      } else {
        return "❌ MEV protection for multi-hop route test failed - expected route splitting";
      }
    } catch (e) {
      return "❌ MEV protection for multi-hop route test failed with error: " # Debug.toText(e);
    };
  };
  
  // Test route obfuscation
  public func testRouteObfuscation() : async Text {
    Debug.print("Testing route obfuscation...");
    
    try {
      // Get recommended obfuscation config
      let obfuscationConfig = RouteObfuscation.getRecommendedObfuscationConfig(
        sampleRoute,
        25000.0 // Value in USD
      );
      
      // Apply obfuscation
      let obfuscatedRoute = await RouteObfuscation.obfuscateRoute(
        sampleRoute,
        obfuscationConfig
      );
      
      Debug.print("Obfuscated Route:");
      Debug.print("Route Segments: " # Nat.toText(obfuscatedRoute.routeSegments.size()));
      Debug.print("Decoy Operations: " # Nat.toText(obfuscatedRoute.decoyOperations.size()));
      Debug.print("Privacy Score: " # Float.toText(obfuscatedRoute.metadata.estimatedPrivacyScore));
      Debug.print("Protection Level: " # obfuscatedRoute.metadata.protectionLevel);
      
      // Test estimate impact function
      let estimatedImpact = await RouteObfuscation.estimateObfuscationImpact(
        sampleRoute,
        obfuscationConfig
      );
      
      Debug.print("Estimated Impact:");
      Debug.print("Slippage Increase: " # Float.toText(estimatedImpact.estimatedSlippageIncrease));
      Debug.print("Gas Increase: " # Float.toText(estimatedImpact.estimatedGasIncrease) # "%");
      Debug.print("Privacy Benefit: " # Float.toText(estimatedImpact.privacyBenefitScore));
      
      // Check if obfuscation created multiple segments
      if (obfuscatedRoute.routeSegments.size() > 0) {
        return "✅ Route obfuscation test passed";
      } else {
        return "❌ Route obfuscation test failed - no route segments created";
      }
    } catch (e) {
      return "❌ Route obfuscation test failed with error: " # Debug.toText(e);
    };
  };
  
  // Test MEV attack detection
  public func testMevAttackDetection() : async Text {
    Debug.print("Testing MEV attack detection...");
    
    try {
      // Simulate transaction for MEV detection
      let simulationResult = await MevAttackDetection.simulateTransactionForMev(
        multiHopRoute,
        10.0 // 10 ETH
      );
      
      Debug.print("Transaction Simulation:");
      Debug.print("Execution Success: " # Bool.toText(simulationResult.executionSuccess));
      Debug.print("Output Amount: " # Float.toText(simulationResult.outputAmount));
      Debug.print("Simulated Slippage: " # Float.toText(simulationResult.simulatedSlippage * 100.0) # "%");
      Debug.print("Attack Signatures Detected: " # Nat.toText(simulationResult.attackSignatures.size()));
      
      // Get defense recommendations
      let defenseRecommendations = MevAttackDetection.getDefenseRecommendations(
        multiHopRoute,
        #sandwichAttack
      );
      
      Debug.print("Defense Recommendations:");
      Debug.print("Number of Recommendations: " # Nat.toText(defenseRecommendations.size()));
      
      if (defenseRecommendations.size() > 0) {
        Debug.print("First Recommendation: " # defenseRecommendations[0].description);
        Debug.print("Effectiveness: " # Float.toText(defenseRecommendations[0].estimatedEffectiveness * 100.0) # "%");
      };
      
      // Test passed if we detected at least one attack signature
      if (simulationResult.attackSignatures.size() > 0 and defenseRecommendations.size() > 0) {
        return "✅ MEV attack detection test passed";
      } else {
        return "❌ MEV attack detection test failed - no attack signatures or recommendations";
      }
    } catch (e) {
      return "❌ MEV attack detection test failed with error: " # Debug.toText(e);
    };
  };
  
  // Test private pools functionality
  public func testPrivatePools() : async Text {
    Debug.print("Testing private pools functionality...");
    
    try {
      // Find private pools for ETH-USDC pair
      let availablePools = PrivatePools.findPrivatePoolsForPair(
        ethToken,
        usdcToken
      );
      
      Debug.print("Available Private Pools: " # Nat.toText(availablePools.size()));
      
      if (availablePools.size() > 0) {
        Debug.print("First Pool: " # availablePools[0].name);
        Debug.print("Provider: " # availablePools[0].provider.name);
        Debug.print("Privacy Level: " # debug_show(availablePools[0].privacyLevel));
      };
      
      // Create a private pool route
      if (availablePools.size() > 0) {
        let privateRoute = await PrivatePools.createPrivatePoolRoute(
          ethToken,
          usdcToken,
          10.0, // 10 ETH
          availablePools[0]
        );
        
        switch (privateRoute) {
          case (?route) {
            Debug.print("Private Route Created:");
            Debug.print("Output Amount: " # Float.toText(route.outputAmount));
            Debug.print("Price Impact: " # Float.toText(route.totalPriceImpact * 100.0) # "%");
            
            // Execute swap through private pool
            let swapResult = await PrivatePools.executePrivatePoolSwap(
              route,
              availablePools[0]
            );
            
            Debug.print("Private Swap Result:");
            Debug.print("Success: " # Bool.toText(swapResult.success));
            Debug.print("Output Amount: " # Float.toText(swapResult.outputAmount));
            Debug.print("Network Fee: " # Float.toText(swapResult.feesPaid.networkFee));
            Debug.print("Pool Fee: " # Float.toText(swapResult.feesPaid.poolFee));
            
            return "✅ Private pools test passed";
          };
          case (null) {
            return "❌ Private pools test failed - couldn't create route";
          };
        };
      } else {
        return "❌ Private pools test failed - no available pools";
      }
    } catch (e) {
      return "❌ Private pools test failed with error: " # Debug.toText(e);
    };
  };
  
  // Run all tests
  public func runAllTests() : async [Text] {
    let results = [
      await testMevProtectionSimpleRoute(),
      await testMevProtectionMultiHopRoute(),
      await testRouteObfuscation(),
      await testMevAttackDetection(),
      await testPrivatePools()
    ];
    
    Debug.print("=== TEST SUMMARY ===");
    for (result in results.vals()) {
      Debug.print(result);
    };
    
    results;
  };
};
