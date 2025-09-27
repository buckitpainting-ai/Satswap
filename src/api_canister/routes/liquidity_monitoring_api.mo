// =========================================================================
// File: src/api_canister/routes/liquidity_monitoring_api.mo
//
// Cross-Chain Liquidity Monitoring API Endpoint
// This module provides HTTP API endpoints for accessing the cross-chain
// liquidity monitoring system.
//
// =========================================================================

import Debug "mo:base/Debug";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Time "mo:base/Time";
import Error "mo:base/Error";
import Result "mo:base/Result";
import Buffer "mo:base/Buffer";

// Import the HTTP API types
import Http "./http_types";
import Converter "./type_converter";

// This is a mock import that represents how your system would import
// the AI canister in a real deployment.
// In real deployment: import AICanister "canister:ai_canister";
module {
    // =========================================================================
    // Types for API
    // =========================================================================
    
    // For simplification, we define simplified versions of the AI types
    public type SimplifiedTokenLiquidity = {
        tokenSymbol: Text;
        totalValueLocked: Float;
        distribution: [Float];
        chainLiquidity: [{
            chainId: Text;
            liquidityUsd: Float;
            volume24h: Float;
            priceUsd: Float;
        }];
    };
    
    public type SimplifiedBridgeLiquidity = {
        bridgeName: Text;
        sourceChain: Text;
        destinationChain: Text;
        tokenSymbol: Text;
        totalValueLocked: Float;
        successRate: Float;
        averageTimeSeconds: Int;
        averageFeeUsd: Float;
        status: Text;
        healthScore: Float;
    };
    
    public type SimplifiedLiquidityPool = {
        poolId: Text;
        chainId: Text;
        protocol: Text;
        poolType: Text;
        tokens: [Text];
        tvl: Float;
        volume24h: Float;
        fee: Float;
        apy: ?Float;
    };
    
    public type SimplifiedAlert = {
        alertType: Text;
        severity: Text;
        chainId: ?Text;
        bridgeId: ?Text;
        tokenId: ?Text;
        description: Text;
        timestamp: Int;
    };
    
    public type LiquidityDashboardResponse = {
        totalTvl: Float;
        chainTvl: [(Text, Float)];
        topTokens: [SimplifiedTokenLiquidity];
        topBridges: [SimplifiedBridgeLiquidity];
        alerts: [SimplifiedAlert];
        timestamp: Int;
    };

    public type TokenLiquidityResponse = {
        tokenSymbol: Text;
        totalValueLocked: Float;
        distribution: [Float];
        chainLiquidity: [{
            chainId: Text;
            tokenAddress: Text;
            liquidityUsd: Float;
            volume24h: Float;
            priceUsd: Float;
            marketShare: Float;
        }];
        bridgeConnections: [{
            sourceChain: Text;
            destChain: Text;
            bridgeProtocol: Text;
            volumeDaily: Float;
            utilizationRate: Float;
        }];
        timestamp: Int;
    };

    public type BridgeLiquidityResponse = {
        bridges: [{
            bridgeName: Text;
            sourceChain: Text;
            destinationChain: Text;
            tokenSymbol: Text;
            sourceChainLocked: Float;
            destChainLocked: Float;
            totalValueLocked: Float;
            utilization24h: Float;
            averageTransferTime: Int;
            successRate: Float;
            volumeBridged24h: Float;
            averageFee: Float;
            status: Text;
            healthScore: Float;
        }];
        timestamp: Int;
    };

    public type EnhancedRecommendationResponse = {
        tokenSymbol: Text;
        chainId: Text;
        liquidityHealthScore: Float;
        bestPools: [{
            poolId: Text;
            protocol: Text;
            estimatedApy: Float;
            liquidityScore: Float;
            riskScore: Float;
            recommendationReason: Text;
        }];
        bestBridgeRoutes: [{
            sourceChain: Text;
            destinationChain: Text;
            bridges: [Text];
            overallScore: Float;
        }];
        anomalyWarnings: [Text];
        timestamp: Int;
    };
    
    // =========================================================================
    // API Endpoints
    // =========================================================================
    
    // GET /api/v1/liquidity/dashboard
    public func getDashboard(request: Http.Request) : Http.Response {
        try {
            // In real deployment, would call:
            // let dashboard = await AICanister.getLiquidityMonitoringDashboard();
            
            // For demo, we'll create a sample response
            let dashboard: LiquidityDashboardResponse = {
                totalTvl = 583_900_000.0;
                chainTvl = [
                    ("ETH", 210_500_000.0),
                    ("BSC", 89_300_000.0),
                    ("AVAX", 42_800_000.0),
                    ("MATIC", 76_400_000.0),
                    ("SOL", 63_200_000.0),
                    ("ICP", 25_700_000.0),
                    ("ATOM", 18_900_000.0),
                    ("DOT", 15_600_000.0),
                    ("NEAR", 12_300_000.0),
                    ("FTM", 8_200_000.0)
                ];
                topTokens = [
                    {
                        tokenSymbol = "USDC";
                        totalValueLocked = 72_500_000.0;
                        distribution = [0.58, 0.25, 0.17];
                        chainLiquidity = [
                            {
                                chainId = "ETH";
                                liquidityUsd = 42_000_000.0;
                                volume24h = 8_500_000.0;
                                priceUsd = 1.0;
                            },
                            {
                                chainId = "SOL";
                                liquidityUsd = 18_000_000.0;
                                volume24h = 4_200_000.0;
                                priceUsd = 1.0;
                            },
                            {
                                chainId = "MATIC";
                                liquidityUsd = 12_500_000.0;
                                volume24h = 3_100_000.0;
                                priceUsd = 1.0;
                            }
                        ];
                    },
                    {
                        tokenSymbol = "WETH";
                        totalValueLocked = 56_300_000.0;
                        distribution = [0.82, 0.12, 0.06];
                        chainLiquidity = [
                            {
                                chainId = "ETH";
                                liquidityUsd = 46_200_000.0;
                                volume24h = 12_300_000.0;
                                priceUsd = 3_050.0;
                            },
                            {
                                chainId = "AVAX";
                                liquidityUsd = 6_800_000.0;
                                volume24h = 1_900_000.0;
                                priceUsd = 3_048.0;
                            },
                            {
                                chainId = "BSC";
                                liquidityUsd = 3_300_000.0;
                                volume24h = 980_000.0;
                                priceUsd = 3_052.0;
                            }
                        ];
                    },
                    {
                        tokenSymbol = "BTC";
                        totalValueLocked = 34_700_000.0;
                        distribution = [0.965, 0.026, 0.009];
                        chainLiquidity = [
                            {
                                chainId = "BTC";
                                liquidityUsd = 33_500_000.0;
                                volume24h = 4_900_000.0;
                                priceUsd = 30_000.0;
                            },
                            {
                                chainId = "ETH";
                                liquidityUsd = 900_000.0;
                                volume24h = 450_000.0;
                                priceUsd = 29_980.0;
                            },
                            {
                                chainId = "ICP";
                                liquidityUsd = 300_000.0;
                                volume24h = 180_000.0;
                                priceUsd = 30_020.0;
                            }
                        ];
                    }
                ];
                topBridges = [
                    {
                        bridgeName = "Wormhole";
                        sourceChain = "ETH";
                        destinationChain = "SOL";
                        tokenSymbol = "USDC";
                        totalValueLocked = 27_000_000.0;
                        successRate = 0.995;
                        averageTimeSeconds = 300;
                        averageFeeUsd = 12.0;
                        status = "Operational";
                        healthScore = 0.95;
                    },
                    {
                        bridgeName = "Axelar";
                        sourceChain = "ETH";
                        destinationChain = "MATIC";
                        tokenSymbol = "USDC";
                        totalValueLocked = 16_500_000.0;
                        successRate = 0.997;
                        averageTimeSeconds = 180;
                        averageFeeUsd = 5.0;
                        status = "Operational";
                        healthScore = 0.98;
                    },
                    {
                        bridgeName = "Chain Key BTC";
                        sourceChain = "BTC";
                        destinationChain = "ICP";
                        tokenSymbol = "BTC";
                        totalValueLocked = 2_100_000.0;
                        successRate = 0.999;
                        averageTimeSeconds = 1800;
                        averageFeeUsd = 15.0;
                        status = "Operational";
                        healthScore = 0.97;
                    }
                ];
                alerts = [
                    {
                        alertType = "BridgeCongestion";
                        severity = "Medium";
                        chainId = ?"ETH";
                        bridgeId = ?"stargate_eth_arb_usdc";
                        tokenId = ?"USDC";
                        description = "Congestion detected on Stargate bridge from ETH to Arbitrum for USDC";
                        timestamp = Time.now() - 3600;
                    },
                    {
                        alertType = "LowLiquidity";
                        severity = "High";
                        chainId = ?"AVAX";
                        bridgeId = null;
                        tokenId = ?"USDC";
                        description = "Low liquidity warning for USDC/AVAX pool on Trader Joe";
                        timestamp = Time.now() - 7200;
                    }
                ];
                timestamp = Time.now();
            };
            
            // Convert to JSON response
            {
                status_code = 200;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"success\",\n" #
                    "  \"data\": {\n" #
                    "    \"totalTvl\": " # Float.toText(dashboard.totalTvl) # ",\n" #
                    "    \"chainTvl\": " # renderChainTvl(dashboard.chainTvl) # ",\n" #
                    "    \"topTokens\": " # renderTokens(dashboard.topTokens) # ",\n" #
                    "    \"topBridges\": " # renderBridges(dashboard.topBridges) # ",\n" #
                    "    \"alerts\": " # renderAlerts(dashboard.alerts) # ",\n" #
                    "    \"timestamp\": " # Int.toText(dashboard.timestamp) # "\n" #
                    "  }\n" #
                    "}"
                );
            }
        } catch (e) {
            {
                status_code = 500;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"error\",\n" #
                    "  \"message\": \"" # Error.message(e) # "\"\n" #
                    "}"
                );
            }
        }
    };
    
    // GET /api/v1/liquidity/token/:symbol
    public func getTokenLiquidity(request: Http.Request, tokenSymbol: Text) : Http.Response {
        try {
            // In real deployment, would call:
            // let tokenLiquidityOpt = await AICanister.getTokenLiquidityStatus(tokenSymbol);
            
            // For demo, we'll create a sample response
            let tokenLiquidity: TokenLiquidityResponse = {
                tokenSymbol = tokenSymbol;
                totalValueLocked = if (tokenSymbol == "USDC") 72_500_000.0 else 34_700_000.0;
                distribution = if (tokenSymbol == "USDC") [0.58, 0.25, 0.17] else [0.965, 0.026, 0.009];
                chainLiquidity = if (tokenSymbol == "USDC") [
                    {
                        chainId = "ETH";
                        tokenAddress = "0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48";
                        liquidityUsd = 42_000_000.0;
                        volume24h = 8_500_000.0;
                        priceUsd = 1.0;
                        marketShare = 0.35;
                    },
                    {
                        chainId = "SOL";
                        tokenAddress = "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v";
                        liquidityUsd = 18_000_000.0;
                        volume24h = 4_200_000.0;
                        priceUsd = 1.0;
                        marketShare = 0.28;
                    },
                    {
                        chainId = "MATIC";
                        tokenAddress = "0x2791Bca1f2de4661ED88A30C99A7a9449Aa84174";
                        liquidityUsd = 12_500_000.0;
                        volume24h = 3_100_000.0;
                        priceUsd = 1.0;
                        marketShare = 0.22;
                    }
                ] else [
                    {
                        chainId = "BTC";
                        tokenAddress = "native";
                        liquidityUsd = 33_500_000.0;
                        volume24h = 4_900_000.0;
                        priceUsd = 30_000.0;
                        marketShare = 1.0;
                    },
                    {
                        chainId = "ETH";
                        tokenAddress = "0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599";
                        liquidityUsd = 900_000.0;
                        volume24h = 450_000.0;
                        priceUsd = 29_980.0;
                        marketShare = 0.4;
                    },
                    {
                        chainId = "ICP";
                        tokenAddress = "mxzaz-hqaaa-aaaar-qaada-cai";
                        liquidityUsd = 300_000.0;
                        volume24h = 180_000.0;
                        priceUsd = 30_020.0;
                        marketShare = 0.08;
                    }
                ];
                bridgeConnections = if (tokenSymbol == "USDC") [
                    {
                        sourceChain = "ETH";
                        destChain = "SOL";
                        bridgeProtocol = "Wormhole";
                        volumeDaily = 3_200_000.0;
                        utilizationRate = 0.12;
                    },
                    {
                        sourceChain = "ETH";
                        destChain = "MATIC";
                        bridgeProtocol = "Axelar";
                        volumeDaily = 1_500_000.0;
                        utilizationRate = 0.09;
                    }
                ] else [
                    {
                        sourceChain = "BTC";
                        destChain = "ICP";
                        bridgeProtocol = "Chain Key BTC";
                        volumeDaily = 600_000.0;
                        utilizationRate = 0.05;
                    }
                ];
                timestamp = Time.now();
            };
            
            // Convert to JSON response
            {
                status_code = 200;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"success\",\n" #
                    "  \"data\": {\n" #
                    "    \"tokenSymbol\": \"" # tokenLiquidity.tokenSymbol # "\",\n" #
                    "    \"totalValueLocked\": " # Float.toText(tokenLiquidity.totalValueLocked) # ",\n" #
                    "    \"distribution\": " # renderDistribution(tokenLiquidity.distribution) # ",\n" #
                    "    \"chainLiquidity\": " # renderChainLiquidity(tokenLiquidity.chainLiquidity) # ",\n" #
                    "    \"bridgeConnections\": " # renderBridgeConnections(tokenLiquidity.bridgeConnections) # ",\n" #
                    "    \"timestamp\": " # Int.toText(tokenLiquidity.timestamp) # "\n" #
                    "  }\n" #
                    "}"
                );
            }
        } catch (e) {
            {
                status_code = 500;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"error\",\n" #
                    "  \"message\": \"" # Error.message(e) # "\"\n" #
                    "}"
                );
            }
        }
    };
    
    // GET /api/v1/liquidity/bridge/:source/:destination
    public func getBridgeLiquidity(request: Http.Request, source: Text, destination: Text) : Http.Response {
        try {
            // In real deployment, would call:
            // let bridges = await AICanister.getBridgeLiquidityStatus(source, destination);
            
            // For demo, we'll create a sample response
            let response: BridgeLiquidityResponse = {
                bridges = if (source == "ETH" and destination == "SOL") [
                    {
                        bridgeName = "Wormhole";
                        sourceChain = "ETH";
                        destinationChain = "SOL";
                        tokenSymbol = "USDC";
                        sourceChainLocked = 15_000_000.0;
                        destChainLocked = 12_000_000.0;
                        totalValueLocked = 27_000_000.0;
                        utilization24h = 0.12;
                        averageTransferTime = 300;
                        successRate = 0.995;
                        volumeBridged24h = 3_200_000.0;
                        averageFee = 12.0;
                        status = "Operational";
                        healthScore = 0.95;
                    },
                    {
                        bridgeName = "Portal Bridge";
                        sourceChain = "ETH";
                        destinationChain = "SOL";
                        tokenSymbol = "USDT";
                        sourceChainLocked = 8_200_000.0;
                        destChainLocked = 7_800_000.0;
                        totalValueLocked = 16_000_000.0;
                        utilization24h = 0.09;
                        averageTransferTime = 320;
                        successRate = 0.992;
                        volumeBridged24h = 1_440_000.0;
                        averageFee = 10.0;
                        status = "Operational";
                        healthScore = 0.93;
                    }
                ] else if (source == "BTC" and destination == "ICP") [
                    {
                        bridgeName = "Chain Key BTC";
                        sourceChain = "BTC";
                        destinationChain = "ICP",
                        tokenSymbol = "BTC";
                        sourceChainLocked = 0.0;
                        destChainLocked = 2_100_000.0;
                        totalValueLocked = 2_100_000.0;
                        utilization24h = 0.05;
                        averageTransferTime = 1800;
                        successRate = 0.999;
                        volumeBridged24h = 600_000.0;
                        averageFee = 15.0;
                        status = "Operational";
                        healthScore = 0.97;
                    }
                ] else [
                    {
                        bridgeName = "Example Bridge",
                        sourceChain = source;
                        destinationChain = destination;
                        tokenSymbol = "USDC";
                        sourceChainLocked = 5_000_000.0;
                        destChainLocked = 4_500_000.0;
                        totalValueLocked = 9_500_000.0;
                        utilization24h = 0.08;
                        averageTransferTime = 240;
                        successRate = 0.99;
                        volumeBridged24h = 760_000.0;
                        averageFee = 8.0;
                        status = "Operational";
                        healthScore = 0.94;
                    }
                ];
                timestamp = Time.now();
            };
            
            // Convert to JSON response
            {
                status_code = 200;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"success\",\n" #
                    "  \"data\": {\n" #
                    "    \"bridges\": " # renderDetailedBridges(response.bridges) # ",\n" #
                    "    \"timestamp\": " # Int.toText(response.timestamp) # "\n" #
                    "  }\n" #
                    "}"
                );
            }
        } catch (e) {
            {
                status_code = 500;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"error\",\n" #
                    "  \"message\": \"" # Error.message(e) # "\"\n" #
                    "}"
                );
            }
        }
    };
    
    // GET /api/v1/liquidity/recommendations/:token/:chain
    public func getLiquidityRecommendations(request: Http.Request, token: Text, chain: Text) : Http.Response {
        try {
            // In real deployment, would call AI Canister integration:
            // let recommendations = await AICanister.LiquidityIntegration.generateEnhancedLiquidityRecommendation(token, chain);
            
            // For demo, we'll create a sample response
            let response: EnhancedRecommendationResponse = {
                tokenSymbol = token;
                chainId = chain;
                liquidityHealthScore = 0.82;
                bestPools = [
                    {
                        poolId = chain # "_" # token # "_weth_univ3";
                        protocol = if (chain == "ETH") "Uniswap V3" else "Generic Protocol";
                        estimatedApy = 0.12;
                        liquidityScore = 0.9;
                        riskScore = 0.8;
                        recommendationReason = "High liquidity, low risk pool with good returns of 12.0% APY";
                    },
                    {
                        poolId = chain # "_" # token # "_usdt_curve";
                        protocol = if (chain == "ETH") "Curve" else "Generic Protocol";
                        estimatedApy = 0.08;
                        liquidityScore = 0.85;
                        riskScore = 0.9;
                        recommendationReason = "Very low risk stable pool with 8.0% estimated APY";
                    },
                    {
                        poolId = chain # "_" # token # "_dai_balancer";
                        protocol = if (chain == "ETH") "Balancer" else "Generic Protocol";
                        estimatedApy = 0.14;
                        liquidityScore = 0.7;
                        riskScore = 0.75;
                        recommendationReason = "Balanced risk-return profile with 14.0% estimated APY";
                    }
                ];
                bestBridgeRoutes = [
                    {
                        sourceChain = chain;
                        destinationChain = if (chain == "ETH") "SOL" else "ETH";
                        bridges = ["Wormhole"];
                        overallScore = 0.92;
                    },
                    {
                        sourceChain = chain;
                        destinationChain = if (chain == "ETH") "MATIC" else "MATIC";
                        bridges = ["Axelar"];
                        overallScore = 0.89;
                    },
                    {
                        sourceChain = chain;
                        destinationChain = if (chain == "ETH") "AVAX" else "BSC";
                        bridges = ["Multichain"];
                        overallScore = 0.85;
                    }
                ];
                anomalyWarnings = [];
                timestamp = Time.now();
            };
            
            // Convert to JSON response
            {
                status_code = 200;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"success\",\n" #
                    "  \"data\": {\n" #
                    "    \"tokenSymbol\": \"" # response.tokenSymbol # "\",\n" #
                    "    \"chainId\": \"" # response.chainId # "\",\n" #
                    "    \"liquidityHealthScore\": " # Float.toText(response.liquidityHealthScore) # ",\n" #
                    "    \"bestPools\": " # renderBestPools(response.bestPools) # ",\n" #
                    "    \"bestBridgeRoutes\": " # renderBestBridgeRoutes(response.bestBridgeRoutes) # ",\n" #
                    "    \"anomalyWarnings\": " # renderWarnings(response.anomalyWarnings) # ",\n" #
                    "    \"timestamp\": " # Int.toText(response.timestamp) # "\n" #
                    "  }\n" #
                    "}"
                );
            }
        } catch (e) {
            {
                status_code = 500;
                headers = [("Content-Type", "application/json")];
                body = Text.encodeUtf8(
                    "{\n" #
                    "  \"status\": \"error\",\n" #
                    "  \"message\": \"" # Error.message(e) # "\"\n" #
                    "}"
                );
            }
        }
    };
    
    // =========================================================================
    // Helper Functions for JSON Rendering
    // =========================================================================
    
    // Render chain TVL as JSON
    private func renderChainTvl(chainTvl: [(Text, Float)]) : Text {
        let buffer = Buffer.Buffer<Text>(chainTvl.size());
        
        for ((chain, tvl) in chainTvl.vals()) {
            buffer.add("{\"chainId\": \"" # chain # "\", \"tvl\": " # Float.toText(tvl) # "}");
        };
        
        "[" # Text.join(", ", Buffer.toArray(buffer).vals()) # "]"
    };
    
    // Render tokens as JSON
    private func renderTokens(tokens: [SimplifiedTokenLiquidity]) : Text {
        let buffer = Buffer.Buffer<Text>(tokens.size());
        
        for (token in tokens.vals()) {
            let chainLiquidityBuffer = Buffer.Buffer<Text>(token.chainLiquidity.size());
            
            for (chainLiq in token.chainLiquidity.vals()) {
                chainLiquidityBuffer.add(
                    "{\n" #
                    "        \"chainId\": \"" # chainLiq.chainId # "\",\n" #
                    "        \"liquidityUsd\": " # Float.toText(chainLiq.liquidityUsd) # ",\n" #
                    "        \"volume24h\": " # Float.toText(chainLiq.volume24h) # ",\n" #
                    "        \"priceUsd\": " # Float.toText(chainLiq.priceUsd) # "\n" #
                    "      }"
                );
            };
            
            buffer.add(
                "{\n" #
                "      \"tokenSymbol\": \"" # token.tokenSymbol # "\",\n" #
                "      \"totalValueLocked\": " # Float.toText(token.totalValueLocked) # ",\n" #
                "      \"distribution\": " # renderDistribution(token.distribution) # ",\n" #
                "      \"chainLiquidity\": [\n" #
                "      " # Text.join(",\n      ", Buffer.toArray(chainLiquidityBuffer).vals()) # "\n" #
                "      ]\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render distribution array as JSON
    private func renderDistribution(distribution: [Float]) : Text {
        let buffer = Buffer.Buffer<Text>(distribution.size());
        
        for (value in distribution.vals()) {
            buffer.add(Float.toText(value));
        };
        
        "[" # Text.join(", ", Buffer.toArray(buffer).vals()) # "]"
    };
    
    // Render bridges as JSON
    private func renderBridges(bridges: [SimplifiedBridgeLiquidity]) : Text {
        let buffer = Buffer.Buffer<Text>(bridges.size());
        
        for (bridge in bridges.vals()) {
            buffer.add(
                "{\n" #
                "      \"bridgeName\": \"" # bridge.bridgeName # "\",\n" #
                "      \"sourceChain\": \"" # bridge.sourceChain # "\",\n" #
                "      \"destinationChain\": \"" # bridge.destinationChain # "\",\n" #
                "      \"tokenSymbol\": \"" # bridge.tokenSymbol # "\",\n" #
                "      \"totalValueLocked\": " # Float.toText(bridge.totalValueLocked) # ",\n" #
                "      \"successRate\": " # Float.toText(bridge.successRate) # ",\n" #
                "      \"averageTimeSeconds\": " # Int.toText(bridge.averageTimeSeconds) # ",\n" #
                "      \"averageFeeUsd\": " # Float.toText(bridge.averageFeeUsd) # ",\n" #
                "      \"status\": \"" # bridge.status # "\",\n" #
                "      \"healthScore\": " # Float.toText(bridge.healthScore) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render alerts as JSON
    private func renderAlerts(alerts: [SimplifiedAlert]) : Text {
        let buffer = Buffer.Buffer<Text>(alerts.size());
        
        for (alert in alerts.vals()) {
            buffer.add(
                "{\n" #
                "      \"alertType\": \"" # alert.alertType # "\",\n" #
                "      \"severity\": \"" # alert.severity # "\",\n" #
                "      \"chainId\": " # renderOptionalText(alert.chainId) # ",\n" #
                "      \"bridgeId\": " # renderOptionalText(alert.bridgeId) # ",\n" #
                "      \"tokenId\": " # renderOptionalText(alert.tokenId) # ",\n" #
                "      \"description\": \"" # alert.description # "\",\n" #
                "      \"timestamp\": " # Int.toText(alert.timestamp) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render optional Text as JSON
    private func renderOptionalText(optText: ?Text) : Text {
        switch (optText) {
            case (null) { "null" };
            case (?text) { "\"" # text # "\"" };
        }
    };
    
    // Render chain liquidity as JSON
    private func renderChainLiquidity(chainLiquidity: [{
        chainId: Text;
        tokenAddress: Text;
        liquidityUsd: Float;
        volume24h: Float;
        priceUsd: Float;
        marketShare: Float;
    }]) : Text {
        let buffer = Buffer.Buffer<Text>(chainLiquidity.size());
        
        for (chainLiq in chainLiquidity.vals()) {
            buffer.add(
                "{\n" #
                "      \"chainId\": \"" # chainLiq.chainId # "\",\n" #
                "      \"tokenAddress\": \"" # chainLiq.tokenAddress # "\",\n" #
                "      \"liquidityUsd\": " # Float.toText(chainLiq.liquidityUsd) # ",\n" #
                "      \"volume24h\": " # Float.toText(chainLiq.volume24h) # ",\n" #
                "      \"priceUsd\": " # Float.toText(chainLiq.priceUsd) # ",\n" #
                "      \"marketShare\": " # Float.toText(chainLiq.marketShare) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render bridge connections as JSON
    private func renderBridgeConnections(bridgeConnections: [{
        sourceChain: Text;
        destChain: Text;
        bridgeProtocol: Text;
        volumeDaily: Float;
        utilizationRate: Float;
    }]) : Text {
        let buffer = Buffer.Buffer<Text>(bridgeConnections.size());
        
        for (conn in bridgeConnections.vals()) {
            buffer.add(
                "{\n" #
                "      \"sourceChain\": \"" # conn.sourceChain # "\",\n" #
                "      \"destChain\": \"" # conn.destChain # "\",\n" #
                "      \"bridgeProtocol\": \"" # conn.bridgeProtocol # "\",\n" #
                "      \"volumeDaily\": " # Float.toText(conn.volumeDaily) # ",\n" #
                "      \"utilizationRate\": " # Float.toText(conn.utilizationRate) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render detailed bridges as JSON
    private func renderDetailedBridges(bridges: [{
        bridgeName: Text;
        sourceChain: Text;
        destinationChain: Text;
        tokenSymbol: Text;
        sourceChainLocked: Float;
        destChainLocked: Float;
        totalValueLocked: Float;
        utilization24h: Float;
        averageTransferTime: Int;
        successRate: Float;
        volumeBridged24h: Float;
        averageFee: Float;
        status: Text;
        healthScore: Float;
    }]) : Text {
        let buffer = Buffer.Buffer<Text>(bridges.size());
        
        for (bridge in bridges.vals()) {
            buffer.add(
                "{\n" #
                "      \"bridgeName\": \"" # bridge.bridgeName # "\",\n" #
                "      \"sourceChain\": \"" # bridge.sourceChain # "\",\n" #
                "      \"destinationChain\": \"" # bridge.destinationChain # "\",\n" #
                "      \"tokenSymbol\": \"" # bridge.tokenSymbol # "\",\n" #
                "      \"sourceChainLocked\": " # Float.toText(bridge.sourceChainLocked) # ",\n" #
                "      \"destChainLocked\": " # Float.toText(bridge.destChainLocked) # ",\n" #
                "      \"totalValueLocked\": " # Float.toText(bridge.totalValueLocked) # ",\n" #
                "      \"utilization24h\": " # Float.toText(bridge.utilization24h) # ",\n" #
                "      \"averageTransferTime\": " # Int.toText(bridge.averageTransferTime) # ",\n" #
                "      \"successRate\": " # Float.toText(bridge.successRate) # ",\n" #
                "      \"volumeBridged24h\": " # Float.toText(bridge.volumeBridged24h) # ",\n" #
                "      \"averageFee\": " # Float.toText(bridge.averageFee) # ",\n" #
                "      \"status\": \"" # bridge.status # "\",\n" #
                "      \"healthScore\": " # Float.toText(bridge.healthScore) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render best pools as JSON
    private func renderBestPools(pools: [{
        poolId: Text;
        protocol: Text;
        estimatedApy: Float;
        liquidityScore: Float;
        riskScore: Float;
        recommendationReason: Text;
    }]) : Text {
        let buffer = Buffer.Buffer<Text>(pools.size());
        
        for (pool in pools.vals()) {
            buffer.add(
                "{\n" #
                "      \"poolId\": \"" # pool.poolId # "\",\n" #
                "      \"protocol\": \"" # pool.protocol # "\",\n" #
                "      \"estimatedApy\": " # Float.toText(pool.estimatedApy) # ",\n" #
                "      \"liquidityScore\": " # Float.toText(pool.liquidityScore) # ",\n" #
                "      \"riskScore\": " # Float.toText(pool.riskScore) # ",\n" #
                "      \"recommendationReason\": \"" # pool.recommendationReason # "\"\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render best bridge routes as JSON
    private func renderBestBridgeRoutes(routes: [{
        sourceChain: Text;
        destinationChain: Text;
        bridges: [Text];
        overallScore: Float;
    }]) : Text {
        let buffer = Buffer.Buffer<Text>(routes.size());
        
        for (route in routes.vals()) {
            // Render bridges array
            let bridgesBuffer = Buffer.Buffer<Text>(route.bridges.size());
            for (bridge in route.bridges.vals()) {
                bridgesBuffer.add("\"" # bridge # "\"");
            };
            
            buffer.add(
                "{\n" #
                "      \"sourceChain\": \"" # route.sourceChain # "\",\n" #
                "      \"destinationChain\": \"" # route.destinationChain # "\",\n" #
                "      \"bridges\": [" # Text.join(", ", Buffer.toArray(bridgesBuffer).vals()) # "],\n" #
                "      \"overallScore\": " # Float.toText(route.overallScore) # "\n" #
                "    }"
            );
        };
        
        "[\n    " # Text.join(",\n    ", Buffer.toArray(buffer).vals()) # "\n  ]"
    };
    
    // Render warnings as JSON
    private func renderWarnings(warnings: [Text]) : Text {
        let buffer = Buffer.Buffer<Text>(warnings.size());
        
        for (warning in warnings.vals()) {
            buffer.add("\"" # warning # "\"");
        };
        
        "[" # Text.join(", ", Buffer.toArray(buffer).vals()) # "]"
    };
};
