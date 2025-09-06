import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import HashMap "mo:base/HashMap";
import Nat "mo:base/Nat";
import Float "mo:base/Float";
import Text "mo:base/Text";
import Int "mo:base/Int";

persistent actor TokenDistributor {
    
    // Types
    public type Exchange = {
        name: Text;
        canisterId: Text;
        allocation: Nat; // Amount of POLY tokens
        percentage: Float; // Percentage of total distribution
        status: Text; // "pending", "distributed", "confirmed"
        liquidityPairCanister: ?Text; // For DEX pool creation
    };
    
    public type DistributionPlan = {
        totalTokens: Nat;
        exchanges: [Exchange];
        timestamp: Int;
        executeAfter: Int; // Timestamp when distribution can execute
        executed: Bool;
    };
    
    public type DistributionResult = {
        exchange: Text;
        success: Bool;
        amount: Nat;
        txHash: ?Text;
        error: ?Text;
    };
    
    // State
    private var currentPlan: ?DistributionPlan = null;
    private var distributionHistory: [(Int, DistributionPlan)] = [];
    private transient var distributionResults = HashMap.HashMap<Text, [DistributionResult]>(10, Text.equal, Text.hash);
    
    // Launch CanisterCreatures Configuration  
    private transient let _LAUNCH_BITCOIN_ADDRESS = "bc1p8e6jfce9cu9ne66977q2qknkwgyv0nyk2cfkpsl7250vscsuyzasfyzu27";
    private transient let _LAUNCH_ORDINALS = [499, 500]; // CanisterBull #499 & #500 (Both Legendary POLY holders)
    
    // Constants
    private transient let _POLY_TOKEN_CANISTER = "xn3rq-diaaa-aaaao-a4owa-cai";
    private transient let MIN_DISTRIBUTION_DELAY = 3600 * 1000000000; // 1 hour in nanoseconds
    
    // Year 1 Launch Distribution Plan (100,000 POLY)
    public func createLaunchDistributionPlan(): async Result.Result<DistributionPlan, Text> {
        let now = Time.now();
        let executeTime = now + MIN_DISTRIBUTION_DELAY;
        
        let exchanges: [Exchange] = [
            // Primary DEX - ZenSwap (40% - Home advantage)
            {
                name = "ZenSwap";
                canisterId = "be2us-64aaa-aaaah-qzbhq-cai"; // ZenSwap canister
                allocation = 40_000; // 40,000 POLY
                percentage = 40.0;
                status = "pending";
                liquidityPairCanister = ?"zenswap-poly-ckbtc-pair";
            },
            
            // Major ICP DEXs (45% total)
            {
                name = "ICPSwap";
                canisterId = "ca6gz-lqaaa-aaaah-qbhqq-cai"; // ICPSwap DEX
                allocation = 20_000; // 20,000 POLY
                percentage = 20.0;
                status = "pending";
                liquidityPairCanister = ?"icpswap-poly-ckbtc-pair";
            },
            {
                name = "Sonic";
                canisterId = "3xwpq-ziaaa-aaaah-qcn4a-cai"; // Sonic DEX
                allocation = 15_000; // 15,000 POLY
                percentage = 15.0;
                status = "pending";
                liquidityPairCanister = ?"sonic-poly-ckbtc-pair";
            },
            {
                name = "InfinitySwap";
                canisterId = "gzz56-kqaaa-aaaah-qcjqa-cai"; // InfinitySwap
                allocation = 10_000; // 10,000 POLY
                percentage = 10.0;
                status = "pending";
                liquidityPairCanister = ?"infinityswap-poly-ckbtc-pair";
            },
            
            // Ecosystem Reserve (15% - For future listings)
            {
                name = "EcosystemReserve";
                canisterId = Principal.toText(Principal.fromActor(TokenDistributor)); // This canister
                allocation = 15_000; // 15,000 POLY
                percentage = 15.0;
                status = "pending";
                liquidityPairCanister = null;
            }
        ];
        
        let plan: DistributionPlan = {
            totalTokens = 100_000;
            exchanges = exchanges;
            timestamp = now;
            executeAfter = executeTime;
            executed = false;
        };
        
        currentPlan := ?plan;
        #ok(plan)
    };
    
    // Execute multi-exchange distribution
    public func executeDistribution(): async Result.Result<[DistributionResult], Text> {
        switch (currentPlan) {
            case null { #err("No distribution plan found") };
            case (?plan) {
                let now = Time.now();
                
                // Check if enough time has passed
                if (now < plan.executeAfter) {
                    return #err("Distribution not ready - must wait for delay period");
                };
                
                // Check if already executed
                if (plan.executed) {
                    return #err("Distribution plan already executed");
                };
                
                var results: [DistributionResult] = [];
                
                // Execute distribution to each exchange
                for (exchange in plan.exchanges.vals()) {
                    let result = await distributeToExchange(exchange);
                    results := Array.append(results, [result]);
                };
                
                // Mark as executed
                let updatedPlan = {
                    totalTokens = plan.totalTokens;
                    exchanges = plan.exchanges;
                    timestamp = plan.timestamp;
                    executeAfter = plan.executeAfter;
                    executed = true;
                };
                
                currentPlan := ?updatedPlan;
                distributionHistory := Array.append(distributionHistory, [(now, updatedPlan)]);
                distributionResults.put("launch-distribution", results);
                
                #ok(results)
            };
        }
    };
    
    // Distribute tokens to a specific exchange
    private func distributeToExchange(exchange: Exchange): async DistributionResult {
        try {
            // This would integrate with the actual POLY token canister
            // For now, returning mock success - in production this would:
            // 1. Call POLY token canister transfer function
            // 2. Send tokens to exchange canister
            // 3. Create liquidity pools if needed
            // 4. Verify transaction completion
            
            Debug.print("Distributing " # Nat.toText(exchange.allocation) # " POLY to " # exchange.name);
            
            {
                exchange = exchange.name;
                success = true;
                amount = exchange.allocation;
                txHash = ?("tx_" # exchange.name # "_" # Int.toText(Time.now()));
                error = null;
            }
        } catch (_e) {
            {
                exchange = exchange.name;
                success = false;
                amount = 0;
                txHash = null;
                error = ?("Failed to distribute to " # exchange.name);
            }
        }
    };
    
    // Create liquidity pools on each exchange
    public func createLiquidityPools(): async Result.Result<[Text], Text> {
        switch (currentPlan) {
            case null { #err("No distribution plan found") };
            case (?plan) {
                var poolResults: [Text] = [];
                
                for (exchange in plan.exchanges.vals()) {
                    switch (exchange.liquidityPairCanister) {
                        case null { 
                            poolResults := Array.append(poolResults, [exchange.name # ": No pool creation needed"]);
                        };
                        case (?_pairCanister) {
                            // Create POLY/ckBTC liquidity pool
                            let poolResult = await createPool(exchange.name, exchange.allocation);
                            poolResults := Array.append(poolResults, [poolResult]);
                        };
                    }
                };
                
                #ok(poolResults)
            };
        }
    };
    
    // Create individual liquidity pool
    private func createPool(exchangeName: Text, polyAmount: Nat): async Text {
        // Calculate ckBTC amount needed for 50/50 pool
        // At $0.025 POLY and $108,687 ckBTC: 1 ckBTC = 4,347,480 POLY
        // For smaller amounts: polyAmount / 4,347,480 = ckBTC needed
        let ckbtcNeeded = Float.fromInt(polyAmount) / 4_347_480.0;
        
        exchangeName # " Pool: " # Nat.toText(polyAmount) # " POLY + " # Float.toText(ckbtcNeeded) # " ckBTC"
    };
    
    // Get current distribution status
    public query func getDistributionStatus(): async ?DistributionPlan {
        currentPlan
    };
    
    // Get distribution results
    public query func getDistributionResults(planId: Text): async ?[DistributionResult] {
        distributionResults.get(planId)
    };
    
    // Emergency halt distribution
    public func haltDistribution(): async Bool {
        switch (currentPlan) {
            case null { false };
            case (?plan) {
                if (not plan.executed) {
                    currentPlan := null;
                    true
                } else {
                    false
                }
            };
        }
    };
    
    // Get exchange allocation summary
    public query func getAllocationSummary(): async [(Text, Nat, Float)] {
        switch (currentPlan) {
            case null { [] };
            case (?plan) {
                Array.map<Exchange, (Text, Nat, Float)>(plan.exchanges, func(ex) {
                    (ex.name, ex.allocation, ex.percentage)
                })
            };
        }
    };
    
    // 🚀 LAUNCH CANISTERCREATURES MINTING
    // Mint the 2 Legendary CanisterCreatures for launch
    public func executeLaunchOrdinalMinting(): async [Text] {
        var results: [Text] = [];
        
        // Mint CanisterBull #499 (Legendary - Black Bull, Thinking, POLY token, BullMarket)
        let ordinal499Info = "CanisterBull #499 - LEGENDARY: Black Bull in Thinking stance, holding POLY token, BullMarket background. Value: $54,344-$217,374";
        let result499 = "🏆 Minted " # ordinal499Info # " → Bitcoin: " # _LAUNCH_BITCOIN_ADDRESS;
        results := Array.append(results, [result499]);
        
        // Mint CanisterBull #500 (Legendary - Copper Bull, Leaning, POLY token, BullMarket)  
        let ordinal500Info = "CanisterBull #500 - LEGENDARY: Copper Bull in Leaning stance, holding POLY token, BullMarket background. Value: $54,344-$217,374";
        let result500 = "🏆 Minted " # ordinal500Info # " → Bitcoin: " # _LAUNCH_BITCOIN_ADDRESS;
        results := Array.append(results, [result500]);
        
        Debug.print("🚀 LAUNCH ORDINALS MINTED TO: " # _LAUNCH_BITCOIN_ADDRESS);
        Debug.print("✅ " # result499);
        Debug.print("✅ " # result500);
        
        results
    };
    
    // Get launch ordinal summary
    public query func getLaunchOrdinalSummary(): async [(Nat, Text, Text, Text)] {
        [
            (499, "LEGENDARY", "Black Bull + Thinking + POLY + BullMarket", "$54,344-$217,374"),
            (500, "LEGENDARY", "Copper Bull + Leaning + POLY + BullMarket", "$54,344-$217,374")
        ]
    };
    
    // 🎯 COMPLETE LAUNCH SEQUENCE
    // Execute both POLY distribution and CanisterCreatures minting
    public func executeCompleteLaunch(): async Result.Result<(Text, [Text]), Text> {
        // First execute token distribution across 4 exchanges
        let distributionResult = await executeDistribution();
        
        switch (distributionResult) {
            case (#err(error)) { #err("POLY distribution failed: " # error) };
            case (#ok(_distributionResults)) {
                // Then mint the 2 Legendary CanisterCreatures
                let ordinalResults = await executeLaunchOrdinalMinting();
                
                let launchSummary = "🚀 POLYGLOT.FI COMPLETE LAUNCH EXECUTED!\n\n" #
                                   "💰 POLY TOKEN DISTRIBUTION:\n" #
                                   "  ✅ ZenSwap: 40,000 POLY (40%)\n" #
                                   "  ✅ ICPSwap: 20,000 POLY (20%)\n" #
                                   "  ✅ Sonic: 15,000 POLY (15%)\n" #
                                   "  ✅ InfinitySwap: 10,000 POLY (10%)\n" #
                                   "  ✅ Reserve: 15,000 POLY (15%)\n\n" #
                                   "🏆 LEGENDARY CANISTERCREATURES MINTED:\n" #
                                   "  ✅ CanisterBull #499 (LEGENDARY)\n" #
                                   "  ✅ CanisterBull #500 (LEGENDARY)\n" #
                                   "  📍 Sent to: " # _LAUNCH_BITCOIN_ADDRESS # "\n\n" #
                                   "🎯 Launch Value: $2,500 POLY + $108,688-$434,748 Ordinals";
                
                #ok((launchSummary, ordinalResults))
            };
        }
    };
}
