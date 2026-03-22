// =========================================================================
// File: src/ai_canister/cross_chain_optimizer_integration.mo
//
// Integration module for connecting the Cross-Chain Fee Optimization
// with other Polyglot.fi components
//
// =========================================================================

import Array "mo:base/Array";
import Debug "mo:base/Debug";
import Float "mo:base/Float";
import HashMap "mo:base/HashMap";
import Int "mo:base/Int";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Option "mo:base/Option";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Time "mo:base/Time";

import CrossChainFeeOptimization "./cross_chain_fee_optimization";
import Types "./types";

module {
    // Import needed types
    type ChainId = CrossChainFeeOptimization.ChainId;
    type TokenSymbol = CrossChainFeeOptimization.TokenSymbol;
    type FeeStrategy = CrossChainFeeOptimization.FeeStrategy;
    type TimingStrategy = CrossChainFeeOptimization.TimingStrategy;
    type MevProtectionParams = CrossChainFeeOptimization.MevProtectionParams;
    type CrossChainFeeOptimizationResult = CrossChainFeeOptimization.CrossChainFeeOptimizationResult;
    type CrossChainOperation = CrossChainFeeOptimization.CrossChainOperation;
    
    // Types needed for integration
    public type TransactionType = {
        #Transfer;
        #Swap;
        #Bridge;
        #Lend;
        #Borrow;
        #Stake;
        #Unstake;
        #ClaimRewards;
        #Custom: Text;
    };
    
    public type OptimizationPreference = {
        costSensitivity: Float;  // 0.0-1.0: how much to prioritize cost vs. speed
        timePreference: Float;   // 0.0-1.0: time sensitivity
        mevProtectionLevel: Float; // 0.0-1.0: level of MEV protection desired
    };
    
    public type UserRiskProfile = {
        riskTolerance: Float;  // 0.0-1.0: lower = more conservative
        valueAtRisk: Float;    // USD value at risk in transaction
        securityPreference: Float; // 0.0-1.0: security importance
    };
    
    public type OptimizationRequest = {
        sourceChain: ChainId;
        destChain: ChainId;
        sourceToken: TokenSymbol;
        destToken: TokenSymbol;
        amount: Float;
        userPreferences: ?OptimizationPreference;
        riskProfile: ?UserRiskProfile;
        transactionType: TransactionType;
        urgency: { #High; #Medium; #Low };
    };
    
    public type OptimizationResponse = {
        optimizationResult: CrossChainFeeOptimizationResult;
        explanation: Text;
        alternativeRoutes: ?[CrossChainFeeOptimizationResult];
        historicalComparison: ?{
            averageFee: Float;
            percentileFee: Float;
            recommendation: Text;
        };
    };
    
    // =========================================================================
    // Integration Functions
    // =========================================================================
    
    // Map user preferences to optimization parameters
    private func mapUserPreferences(
        preferences: ?OptimizationPreference, 
        riskProfile: ?UserRiskProfile,
        urgency: { #High; #Medium; #Low },
        transactionValue: Float
    ) : (FeeStrategy, TimingStrategy, MevProtectionParams) {
        
        // Default values
        var feeStrategy: FeeStrategy = #Balanced;
        var timingStrategy: TimingStrategy = #BalancedTiming;
        var mevProtection: MevProtectionParams = {
            enabled = true;
            protectionLevel = #Standard;
            privateTransaction = false;
            estimatedCostIncrease = 5.0;
        };
        
        // Apply user preferences if available
        switch (preferences) {
            case (?prefs) {
                // Map cost sensitivity to fee strategy
                feeStrategy := if (prefs.costSensitivity > 0.8) {
                    #Economic
                } else if (prefs.costSensitivity > 0.4) {
                    #Balanced
                } else {
                    #Aggressive
                };
                
                // Map time preference to timing strategy
                timingStrategy := if (prefs.timePreference > 0.8) {
                    #FastConfirmation
                } else if (prefs.timePreference > 0.4) {
                    #BalancedTiming
                } else {
                    #MinimumFee
                };
                
                // Map MEV protection level
                mevProtection := {
                    enabled = prefs.mevProtectionLevel > 0.2;
                    protectionLevel = if (prefs.mevProtectionLevel > 0.8) {
                        #Maximum
                    } else if (prefs.mevProtectionLevel > 0.4) {
                        #Strong
                    } else {
                        #Standard
                    };
                    privateTransaction = prefs.mevProtectionLevel > 0.7;
                    estimatedCostIncrease = prefs.mevProtectionLevel * 20.0;
                };
            };
            case (null) {
                // Use transaction urgency as a fallback
                feeStrategy := switch (urgency) {
                    case (#High) { #Aggressive };
                    case (#Medium) { #Balanced };
                    case (#Low) { #Economic };
                };
            };
        };
        
        // Apply risk profile if available
        switch (riskProfile) {
            case (?profile) {
                // Higher value at risk = more protection
                if (profile.valueAtRisk > 1000.0 or transactionValue > 1000.0) {
                    mevProtection := {
                        enabled = true;
                        protectionLevel = #Strong;
                        privateTransaction = true;
                        estimatedCostIncrease = 10.0;
                    };
                };
                
                // Lower risk tolerance = more conservative strategy
                if (profile.riskTolerance < 0.3) {
                    feeStrategy := #Aggressive;
                    timingStrategy := #FastConfirmation;
                    mevProtection := {
                        enabled = true;
                        protectionLevel = #Maximum;
                        privateTransaction = true;
                        estimatedCostIncrease = 20.0;
                    };
                };
                
                // Higher security preference = more protection
                if (profile.securityPreference > 0.7) {
                    mevProtection := {
                        enabled = true;
                        protectionLevel = #Maximum;
                        privateTransaction = true;
                        estimatedCostIncrease = 20.0;
                    };
                };
            };
            case (null) {};
        };
        
        (feeStrategy, timingStrategy, mevProtection)
    };
    
    // Generate appropriate explanation based on optimization results
    private func generateExplanation(
        result: CrossChainFeeOptimizationResult, 
        request: OptimizationRequest
    ) : Text {
        // Calculate total savings percentage
        let savingsPercent = if (result.totalCost > 0) {
            (result.savingsVsDefault / result.totalCost) * 100.0
        } else {
            0.0
        };
        
        // Format timing recommendation
        let timingText = switch (result.timingRecommendation) {
            case (#ExecuteNow) { "Execute now for optimal fees" };
            case (#Wait(seconds)) {
                if (seconds < 3600) {
                    "Wait " # Int.toText(seconds / 60) # " minutes for better fees"
                } else {
                    "Wait " # Int.toText(seconds / 3600) # " hours for better fees"
                }
            };
            case (#SpecificTime(timestamp)) {
                let currentTime = Time.now();
                let waitSeconds = (timestamp - currentTime) / 1000000000;
                if (waitSeconds < 3600) {
                    "Execute in " # Int.toText(waitSeconds / 60) # " minutes for optimal fees"
                } else {
                    "Execute in " # Int.toText(waitSeconds / 3600) # " hours for optimal fees"
                }
            };
        };
        
        // MEV protection info
        let mevText = if (result.mevProtectionEnabled) {
            "MEV protection is enabled to safeguard your transaction"
        } else {
            "MEV protection is not needed for this transaction"
        };
        
        // Build the explanation
        var explanation = "Polyglot AI has optimized your " # transactionTypeToText(request.transactionType) # 
                          " from " # request.sourceChain # " to " # request.destChain # ".\n";
                          
        explanation #= "Total estimated cost: $" # formatFloat(result.totalCost, 2) # 
                      " (saving $" # formatFloat(result.savingsVsDefault, 2) # 
                      ", or " # formatFloat(savingsPercent, 1) # "%).\n";
                      
        explanation #= "Timing recommendation: " # timingText # ".\n";
        explanation #= mevText # ".\n";
        
        // Add route information
        if (result.operation.path.size() > 0) {
            explanation #= "This transaction will use " # Int.toText(result.operation.path.size()) # 
                          " hop(s) across different protocols:\n";
                          
            for (i in Iter.range(0, result.operation.path.size() - 1)) {
                let hop = result.operation.path[i];
                explanation #= "- Hop " # Int.toText(i + 1) # ": " # 
                              hop.fromChain # " (" # hop.fromToken # ") → " # 
                              hop.toChain # " (" # hop.toToken # ") via " # hop.protocol # "\n";
            };
        } else {
            explanation #= "This is a direct transaction on " # request.sourceChain # ".\n";
        };
        
        explanation #= "This optimization will remain valid for " # 
                      Int.toText(result.validityPeriodSeconds) # " seconds.";
                      
        explanation
    };
    
    // Helper to convert transaction type to text
    private func transactionTypeToText(txType: TransactionType) : Text {
        switch (txType) {
            case (#Transfer) { "transfer" };
            case (#Swap) { "token swap" };
            case (#Bridge) { "bridge transaction" };
            case (#Lend) { "lending deposit" };
            case (#Borrow) { "borrowing withdrawal" };
            case (#Stake) { "staking transaction" };
            case (#Unstake) { "unstaking transaction" };
            case (#ClaimRewards) { "rewards claim" };
            case (#Custom(text)) { text };
        }
    };
    
    // Format a float to the specified number of decimal places
    private func formatFloat(value: Float, decimals: Nat) : Text {
        let factor = Float.pow(10, Float.fromInt(decimals));
        let scaled = Int.abs(Float.toInt(value * factor));
        
        let whole = scaled / Int.abs(Float.toInt(factor));
        let part = scaled % Int.abs(Float.toInt(factor));
        
        let wholeText = Int.toText(whole);
        var partText = Int.toText(part);
        
        // Pad with leading zeros if needed
        while (partText.size() < decimals) {
            partText := "0" # partText;
        };
        
        wholeText # "." # partText
    };
    
    // Generate historical comparison data
    private func generateHistoricalComparison(
        result: CrossChainFeeOptimizationResult
    ) : ?{
        averageFee: Float;
        percentileFee: Float;
        recommendation: Text;
    } {
        // This would normally use historical data - mocked for now
        let mockAverageFee = result.totalCost * 1.15; // 15% higher than optimized
        let mockPercentile = 25.0; // 25th percentile (good)
        
        let recommendation = if (result.totalCost < mockAverageFee * 0.9) {
            "Current fees are lower than average. Good time to transact."
        } else if (result.totalCost > mockAverageFee * 1.1) {
            "Current fees are higher than average. Consider waiting if not urgent."
        } else {
            "Current fees are close to average."
        };
        
        ?{
            averageFee = mockAverageFee;
            percentileFee = mockPercentile;
            recommendation = recommendation;
        }
    };
    
    // Main entry point for fee optimization
    public func optimizeFees(request: OptimizationRequest) : OptimizationResponse {
        // Get token price for value calculation
        let tokenPrice = switch(request.sourceToken) {
            case ("ETH") { 3400.0 };
            case ("BTC") { 58000.0 };
            case ("USDC") { 1.0 };
            case ("USDT") { 1.0 };
            case ("ICP") { 125.0 };
            case ("AVAX") { 32.0 };
            case ("MATIC") { 0.95 };
            case ("SOL") { 72.0 };
            case ("BNB") { 400.0 };
            case _ { 10.0 }; // Default
        };
        
        let transactionValue = request.amount * tokenPrice;
        
        // Map user preferences to optimization parameters
        let (feeStrategy, timingStrategy, mevProtection) = mapUserPreferences(
            request.userPreferences,
            request.riskProfile,
            request.urgency,
            transactionValue
        );
        
        // Create cross-chain operation
        let operation = if (request.sourceToken == request.destToken and request.sourceChain == request.destChain) {
            // Simple transfer within the same chain
            CrossChainFeeOptimization.getSampleCrossChainOperation(
                request.sourceChain,
                request.destChain,
                request.sourceToken,
                request.amount
            )
        } else {
            // Complex operation with potential multi-hop path
            CrossChainFeeOptimization.getSampleComplexOperation(
                request.sourceChain,
                request.destChain,
                request.sourceToken,
                request.destToken,
                request.amount
            )
        };
        
        // Get primary optimization result
        let result = CrossChainFeeOptimization.optimizeCrossChainFees(
            operation,
            feeStrategy,
            timingStrategy,
            mevProtection
        );
        
        // Generate explanation
        let explanation = generateExplanation(result, request);
        
        // Get historical comparison
        let historicalComparison = generateHistoricalComparison(result);
        
        // For complex operations, generate alternative routes
        let alternativeRoutes = if (operation.path.size() > 1) {
            // Generate alternative routes with different strategies
            let altStrategies = [
                (#Economic, #MinimumFee),
                (#Aggressive, #FastConfirmation)
            ];
            
            let altRoutes = Array.map<(FeeStrategy, TimingStrategy), CrossChainFeeOptimizationResult>(
                altStrategies,
                func((altFee, altTiming)) {
                    CrossChainFeeOptimization.optimizeCrossChainFees(
                        operation,
                        altFee,
                        altTiming,
                        mevProtection
                    )
                }
            );
            
            ?altRoutes
        } else {
            null
        };
        
        // Return complete optimization response
        {
            optimizationResult = result;
            explanation = explanation;
            alternativeRoutes = alternativeRoutes;
            historicalComparison = historicalComparison;
        }
    };

    // Helper function to get quick fee recommendation for simple cases
    public func getQuickFeeRecommendation(
        chainId: ChainId,
        urgency: { #High; #Medium; #Low }
    ) : {
        baseFee: Float;
        priorityFee: Float;
        gasUnit: Text;
        estimatedConfirmationSeconds: Int;
        usdCostForStandardTx: Float;
    } {
        let strategy = switch (urgency) {
            case (#High) { #Aggressive };
            case (#Medium) { #Balanced };
            case (#Low) { #Economic };
        };
        
        let recommendation = CrossChainFeeOptimization.recommendFee(chainId, strategy);
        
        {
            baseFee = recommendation.recommendedGasPrice;
            priorityFee = recommendation.priorityFee;
            gasUnit = recommendation.gasUnit;
            estimatedConfirmationSeconds = recommendation.estimatedTimeSeconds;
            usdCostForStandardTx = recommendation.usdCost;
        }
    };
    
    // Get MEV protection recommendation
    public func getMevProtectionRecommendation(
        chainId: ChainId,
        tokenSymbol: TokenSymbol,
        amount: Float
    ) : {
        recommendedProtection: Bool;
        protectionLevel: { #Standard; #Strong; #Maximum; #None };
        costIncreasePercentage: Float;
        costIncreaseUsd: Float;
    } {
        let analysis = CrossChainFeeOptimization.getMevProtectionAnalysis(chainId, tokenSymbol, amount);
        
        let costDiff = switch (analysis.recommendedLevel) {
            case (#Standard) { analysis.withStandardProtection - analysis.withoutProtection };
            case (#Strong) { analysis.withStrongProtection - analysis.withoutProtection };
            case (#Maximum) { analysis.withMaximumProtection - analysis.withoutProtection };
            case (#None) { 0.0 };
        };
        
        let costPercentage = if (analysis.withoutProtection > 0.0) {
            (costDiff / analysis.withoutProtection) * 100.0
        } else {
            0.0
        };
        
        {
            recommendedProtection = analysis.recommendedLevel != #None;
            protectionLevel = analysis.recommendedLevel;
            costIncreasePercentage = costPercentage;
            costIncreaseUsd = costDiff;
        }
    };
    
    // Get best time to execute transaction
    public func getOptimalTransactionTime(
        chainId: ChainId
    ) : {
        currentHour: Int;
        bestTimeToExecute: { #Now; #SpecificHour: Int };
        congestionLevel: Text;
        potentialSavingsPercent: Float;
    } {
        let analysis = CrossChainFeeOptimization.getTimingAnalysisForChain(chainId);
        
        {
            currentHour = analysis.currentHour;
            bestTimeToExecute = analysis.bestExecutionWindow;
            congestionLevel = analysis.congestionLevel;
            potentialSavingsPercent = analysis.feeDifference;
        }
    };
    
    // Get a fee comparison summary for all supported chains
    public func getCrossChainFeeSummary() : [(ChainId, Float, Float, Text)] {
        let feeComparison = CrossChainFeeOptimization.getFeeComparisonAllChains();
        
        Array.map<(ChainId, CrossChainFeeOptimization.FeeRecommendation, 
                  CrossChainFeeOptimization.FeeRecommendation, 
                  CrossChainFeeOptimization.FeeRecommendation), 
                 (ChainId, Float, Float, Text)>(
            feeComparison,
            func((chain, slow, avg, fast)) {
                (
                    chain,
                    avg.usdCost,
                    fast.estimatedTimeSeconds > 0 ? 
                        Float.fromInt(avg.estimatedTimeSeconds) / Float.fromInt(fast.estimatedTimeSeconds) : 1.0,
                    avg.gasUnit
                )
            }
        )
    };
};
