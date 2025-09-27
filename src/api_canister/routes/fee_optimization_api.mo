// =========================================================================
// File: src/api_canister/routes/fee_optimization_api.mo
//
// HTTP API endpoints for cross-chain fee optimization functionality
//
// =========================================================================

import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";
import Array "mo:base/Array";

import CrossChainFeeOptimization "../../ai_canister/cross_chain_fee_optimization";
import CrossChainOptimizerIntegration "../../ai_canister/cross_chain_optimizer_integration";
import Types "../../ai_canister/types";

module {
    type HttpRequest = Types.HttpRequest;
    type HttpResponse = Types.HttpResponse;
    
    type OptimizationRequest = CrossChainOptimizerIntegration.OptimizationRequest;
    type OptimizationResponse = CrossChainOptimizerIntegration.OptimizationResponse;
    
    type ChainId = CrossChainFeeOptimization.ChainId;
    type TokenSymbol = CrossChainFeeOptimization.TokenSymbol;
    
    // =========================================================================
    // HTTP API Handler
    // =========================================================================

    // Handle HTTP requests for fee optimization
    public func handleRequest(request: HttpRequest) : HttpResponse {
        // Parse the URL path and method
        let path = request.url;
        let method = request.method;
        
        // Process the request
        if (method == "POST") {
            // POST endpoints
            if (path == "/api/v1/fee/optimize") {
                return handleOptimizeFeesRequest(request);
            } else if (path == "/api/v1/fee/quickrecommend") {
                return handleQuickRecommendationRequest(request);
            } else if (path == "/api/v1/fee/mevprotection") {
                return handleMevProtectionRequest(request);
            };
        } else if (method == "GET") {
            // GET endpoints
            if (path == "/api/v1/fee/summary") {
                return handleFeeSummaryRequest();
            } else if (Text.startsWith(path, "/api/v1/fee/timing")) {
                return handleTimingRequest(request);
            };
        };
        
        // Return 404 for unknown endpoints
        return {
            status_code = 404;
            headers = [("Content-Type", "application/json")];
            body = "{ \"error\": \"Endpoint not found\" }";
        };
    };
    
    // =========================================================================
    // API Endpoint Handlers
    // =========================================================================
    
    // Handle POST /api/v1/fee/optimize
    private func handleOptimizeFeesRequest(request: HttpRequest) : HttpResponse {
        // Parse the request body as JSON
        let requestBody = request.body;
        
        // Sample request format:
        // {
        //   "sourceChain": "ETH",
        //   "destChain": "AVAX",
        //   "sourceToken": "USDC",
        //   "destToken": "USDC",
        //   "amount": 1000.0,
        //   "userPreferences": {
        //     "costSensitivity": 0.7,
        //     "timePreference": 0.3,
        //     "mevProtectionLevel": 0.5
        //   },
        //   "riskProfile": {
        //     "riskTolerance": 0.5,
        //     "valueAtRisk": 1000.0,
        //     "securityPreference": 0.6
        //   },
        //   "transactionType": "Bridge",
        //   "urgency": "Medium"
        // }

        // Mock parsing the JSON (in a real implementation, we would use a JSON library)
        // For now, we'll create a hardcoded sample request
        
        let sampleRequest : OptimizationRequest = {
            sourceChain = "ETH";
            destChain = "AVAX";
            sourceToken = "USDC";
            destToken = "USDC";
            amount = 1000.0;
            userPreferences = ?{
                costSensitivity = 0.7;
                timePreference = 0.3;
                mevProtectionLevel = 0.5;
            };
            riskProfile = ?{
                riskTolerance = 0.5;
                valueAtRisk = 1000.0;
                securityPreference = 0.6;
            };
            transactionType = #Bridge;
            urgency = #Medium;
        };
        
        // Process the optimization request
        let result = CrossChainOptimizerIntegration.optimizeFees(sampleRequest);
        
        // Convert the result to JSON
        let jsonResult = optimizationResponseToJson(result);
        
        // Return the result
        return {
            status_code = 200;
            headers = [("Content-Type", "application/json")];
            body = jsonResult;
        };
    };
    
    // Handle POST /api/v1/fee/quickrecommend
    private func handleQuickRecommendationRequest(request: HttpRequest) : HttpResponse {
        // Parse request body
        // Sample request:
        // {
        //   "chainId": "ETH",
        //   "urgency": "Medium"
        // }
        
        // In a real implementation, parse the JSON body
        
        // Mock request
        let chainId = "ETH";
        let urgency = #Medium;
        
        // Get recommendation
        let recommendation = CrossChainOptimizerIntegration.getQuickFeeRecommendation(
            chainId,
            urgency
        );
        
        // Convert to JSON
        let jsonResult = "{ " # 
            "\"baseFee\": " # Float.toText(recommendation.baseFee) # ", " #
            "\"priorityFee\": " # Float.toText(recommendation.priorityFee) # ", " #
            "\"gasUnit\": \"" # recommendation.gasUnit # "\", " #
            "\"estimatedConfirmationSeconds\": " # Int.toText(recommendation.estimatedConfirmationSeconds) # ", " #
            "\"usdCostForStandardTx\": " # Float.toText(recommendation.usdCostForStandardTx) # 
            " }";
        
        return {
            status_code = 200;
            headers = [("Content-Type", "application/json")];
            body = jsonResult;
        };
    };
    
    // Handle POST /api/v1/fee/mevprotection
    private func handleMevProtectionRequest(request: HttpRequest) : HttpResponse {
        // Parse request body
        // Sample request:
        // {
        //   "chainId": "ETH",
        //   "token": "ETH",
        //   "amount": 1.5
        // }
        
        // Mock request
        let chainId = "ETH";
        let tokenSymbol = "ETH";
        let amount = 1.5;
        
        // Get recommendation
        let protectionRec = CrossChainOptimizerIntegration.getMevProtectionRecommendation(
            chainId,
            tokenSymbol,
            amount
        );
        
        // Convert protection level to string
        let protectionLevelStr = switch (protectionRec.protectionLevel) {
            case (#None) { "None" };
            case (#Standard) { "Standard" };
            case (#Strong) { "Strong" };
            case (#Maximum) { "Maximum" };
        };
        
        // Convert to JSON
        let jsonResult = "{ " # 
            "\"recommendedProtection\": " # (if (protectionRec.recommendedProtection) "true" else "false") # ", " #
            "\"protectionLevel\": \"" # protectionLevelStr # "\", " #
            "\"costIncreasePercentage\": " # Float.toText(protectionRec.costIncreasePercentage) # ", " #
            "\"costIncreaseUsd\": " # Float.toText(protectionRec.costIncreaseUsd) # 
            " }";
        
        return {
            status_code = 200;
            headers = [("Content-Type", "application/json")];
            body = jsonResult;
        };
    };
    
    // Handle GET /api/v1/fee/summary
    private func handleFeeSummaryRequest() : HttpResponse {
        // Get cross-chain fee summary
        let summary = CrossChainOptimizerIntegration.getCrossChainFeeSummary();
        
        // Convert to JSON
        var jsonResult = "{ \"chains\": [ ";
        
        var isFirst = true;
        for ((chainId, usdCost, speedRatio, unit) in summary.vals()) {
            if (not isFirst) {
                jsonResult #= ", ";
            };
            
            jsonResult #= "{ " #
                "\"chainId\": \"" # chainId # "\", " #
                "\"standardUsdCost\": " # Float.toText(usdCost) # ", " #
                "\"speedRatio\": " # Float.toText(speedRatio) # ", " #
                "\"gasUnit\": \"" # unit # "\" " #
                "}";
            
            isFirst := false;
        };
        
        jsonResult #= " ] }";
        
        return {
            status_code = 200;
            headers = [("Content-Type", "application/json")];
            body = jsonResult;
        };
    };
    
    // Handle GET /api/v1/fee/timing?chainId=<chainId>
    private func handleTimingRequest(request: HttpRequest) : HttpResponse {
        // Extract chainId from query params
        let queryParams = parseQueryString(request.url);
        
        let chainId = switch (getParam(queryParams, "chainId")) {
            case (?id) { id };
            case (null) { "ETH" }; // Default to ETH
        };
        
        // Get optimal timing
        let timing = CrossChainOptimizerIntegration.getOptimalTransactionTime(chainId);
        
        // Convert best time to JSON format
        let bestTimeJson = switch (timing.bestTimeToExecute) {
            case (#Now) { "\"now\"" };
            case (#SpecificHour(hour)) { "{ \"hour\": " # Int.toText(hour) # " }" };
        };
        
        // Convert to JSON
        let jsonResult = "{ " # 
            "\"chainId\": \"" # chainId # "\", " #
            "\"currentHour\": " # Int.toText(timing.currentHour) # ", " #
            "\"bestTimeToExecute\": " # bestTimeJson # ", " #
            "\"congestionLevel\": \"" # timing.congestionLevel # "\", " #
            "\"potentialSavingsPercent\": " # Float.toText(timing.potentialSavingsPercent) # 
            " }";
        
        return {
            status_code = 200;
            headers = [("Content-Type", "application/json")];
            body = jsonResult;
        };
    };
    
    // =========================================================================
    // Helper Functions
    // =========================================================================
    
    // Helper to convert OptimizationResponse to JSON string
    private func optimizationResponseToJson(response: OptimizationResponse) : Text {
        var jsonResult = "{ " #
            "\"optimizationResult\": " # optimizationResultToJson(response.optimizationResult) # ", " #
            "\"explanation\": \"" # escapeJsonString(response.explanation) # "\"";
        
        // Add alternativeRoutes if present
        switch (response.alternativeRoutes) {
            case (?routes) {
                jsonResult #= ", \"alternativeRoutes\": [ ";
                
                var isFirst = true;
                for (route in routes.vals()) {
                    if (not isFirst) {
                        jsonResult #= ", ";
                    };
                    
                    jsonResult #= optimizationResultToJson(route);
                    isFirst := false;
                };
                
                jsonResult #= " ]";
            };
            case (null) {};
        };
        
        // Add historicalComparison if present
        switch (response.historicalComparison) {
            case (?comparison) {
                jsonResult #= ", \"historicalComparison\": { " #
                    "\"averageFee\": " # Float.toText(comparison.averageFee) # ", " #
                    "\"percentileFee\": " # Float.toText(comparison.percentileFee) # ", " #
                    "\"recommendation\": \"" # escapeJsonString(comparison.recommendation) # "\" " #
                    "}";
            };
            case (null) {};
        };
        
        jsonResult #= " }";
        jsonResult
    };
    
    // Helper to convert CrossChainFeeOptimizationResult to JSON string
    private func optimizationResultToJson(result: CrossChainFeeOptimization.CrossChainFeeOptimizationResult) : Text {
        // Format timing recommendation
        let timingJson = switch (result.timingRecommendation) {
            case (#ExecuteNow) { "{ \"type\": \"ExecuteNow\" }" };
            case (#Wait(seconds)) { 
                "{ \"type\": \"Wait\", \"seconds\": " # Int.toText(seconds) # " }" 
            };
            case (#SpecificTime(timestamp)) { 
                "{ \"type\": \"SpecificTime\", \"timestamp\": " # Int.toText(timestamp) # " }" 
            };
        };
        
        // Format recommendations array
        var recsJson = "[ ";
        var isFirst = true;
        
        for (rec in result.recommendations.vals()) {
            if (not isFirst) {
                recsJson #= ", ";
            };
            
            recsJson #= "{ " #
                "\"chainId\": \"" # rec.chainId # "\", " #
                "\"recommendedGasPrice\": " # Float.toText(rec.recommendedGasPrice) # ", " #
                "\"priorityFee\": " # Float.toText(rec.priorityFee) # ", " #
                "\"gasLimit\": " # Nat.toText(rec.gasLimit) # ", " #
                "\"usdCost\": " # Float.toText(rec.usdCost) # ", " #
                "\"nextBlockProbability\": " # Float.toText(rec.nextBlockProbability) # " " #
                "}";
            
            isFirst := false;
        };
        
        recsJson #= " ]";
        
        // Format operation path
        var pathJson = "[ ";
        isFirst := true;
        
        for (hop in result.operation.path.vals()) {
            if (not isFirst) {
                pathJson #= ", ";
            };
            
            pathJson #= "{ " #
                "\"fromChain\": \"" # hop.fromChain # "\", " #
                "\"toChain\": \"" # hop.toChain # "\", " #
                "\"fromToken\": \"" # hop.fromToken # "\", " #
                "\"toToken\": \"" # hop.toToken # "\", " #
                "\"protocol\": \"" # hop.protocol # "\", " #
                "\"estimatedGasUsed\": " # Nat.toText(hop.estimatedGasUsed) # " " #
                "}";
            
            isFirst := false;
        };
        
        pathJson #= " ]";
        
        // Build full result JSON
        "{ " #
            "\"totalCost\": " # Float.toText(result.totalCost) # ", " #
            "\"savingsVsDefault\": " # Float.toText(result.savingsVsDefault) # ", " #
            "\"mevProtectionEnabled\": " # (if (result.mevProtectionEnabled) "true" else "false") # ", " #
            "\"timingRecommendation\": " # timingJson # ", " #
            "\"validityPeriodSeconds\": " # Int.toText(result.validityPeriodSeconds) # ", " #
            "\"timestamp\": " # Int.toText(result.timestamp) # ", " #
            "\"recommendations\": " # recsJson # ", " #
            "\"operation\": { " #
                "\"sourceChain\": \"" # result.operation.sourceChain # "\", " #
                "\"destinationChain\": \"" # result.operation.destinationChain # "\", " #
                "\"sourceToken\": \"" # result.operation.sourceToken # "\", " #
                "\"destinationToken\": \"" # result.operation.destinationToken # "\", " #
                "\"amount\": " # Float.toText(result.operation.amount) # ", " #
                "\"estimatedUsdValue\": " # Float.toText(result.operation.estimatedUsdValue) # ", " #
                "\"path\": " # pathJson # " " #
                "} " #
            "}"
    };
    
    // Parse query string into key-value pairs
    private func parseQueryString(url: Text) : [(Text, Text)] {
        let parts = Text.split(url, #char('?'));
        
        if (parts.size() < 2) {
            return [];
        };
        
        let queryPart = parts[1];
        let paramParts = Text.split(queryPart, #char('&'));
        
        let params = Array.map<Text, (Text, Text)>(
            paramParts,
            func(paramPart) {
                let keyValue = Text.split(paramPart, #char('='));
                
                if (keyValue.size() >= 2) {
                    (keyValue[0], keyValue[1])
                } else if (keyValue.size() == 1) {
                    (keyValue[0], "")
                } else {
                    ("", "")
                }
            }
        );
        
        params
    };
    
    // Get a parameter value from query parameters
    private func getParam(params: [(Text, Text)], name: Text) : ?Text {
        for ((key, value) in params.vals()) {
            if (key == name) {
                return ?value;
            };
        };
        
        null
    };
    
    // Escape special characters in JSON strings
    private func escapeJsonString(text: Text) : Text {
        var result = "";
        
        for (c in text.chars()) {
            switch (c) {
                case '\"' { result #= "\\\"" };
                case '\\' { result #= "\\\\" };
                case '\n' { result #= "\\n" };
                case '\r' { result #= "\\r" };
                case '\t' { result #= "\\t" };
                case _ { 
                    if (Nat32.toNat(c) < 32) {
                        // Format control characters as unicode escape
                        let hex = "000" # Nat32.toText(c, 16);
                        result #= "\\u" # Text.substring(hex, hex.size() - 4, hex.size());
                    } else {
                        result #= Text.fromChar(c);
                    }
                };
            };
        };
        
        result
    };
};
