// UBER OF CRYPTO PAYMENTS - VALIDATOR STAKING SYSTEM
// Stake management, rewards distribution, and validator economics

import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Debug "mo:base/Debug";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Float "mo:base/Float";
import Types "./types";

actor ValidatorStaking {

    // ============================================================================
    // STATE MANAGEMENT
    // ============================================================================

    private stable var stakesEntries: [(Principal, Types.StakeRecord)] = [];
    private stable var rewardsEntries: [(Principal, [Types.RewardDistribution])] = [];
    private stable var networkParamsEntries: [(Text, Nat)] = [];
    
    private var stakes = HashMap.fromIter<Principal, Types.StakeRecord>(
        stakesEntries.vals(), stakesEntries.size(), Principal.equal, Principal.hash
    );
    
    private var rewards = HashMap.fromIter<Principal, [Types.RewardDistribution]>(
        rewardsEntries.vals(), rewardsEntries.size(), Principal.equal, Principal.hash
    );
    
    private var networkParams = HashMap.fromIter<Text, Nat>(
        networkParamsEntries.vals(), networkParamsEntries.size(), func(x, y) = x == y, func(x) = x.size()
    );

    // ============================================================================
    // NETWORK PARAMETERS
    // ============================================================================

    private let MIN_VALIDATOR_STAKE: Nat = 10_000_000_000; // 10K ckUSDC
    private let MIN_ARBITRATOR_STAKE: Nat = 50_000_000_000; // 50K ckUSDC
    private let STAKE_TO_CAPACITY_RATIO: Nat = 1000; // $1K capacity per $1 staked
    private let UNSTAKING_LOCK_PERIOD: Int = 7 * 24 * 60 * 60 * 1_000_000_000; // 7 days
    private let SLASHING_PERCENTAGE: Nat = 1000; // 10% in basis points

    // ============================================================================
    // ADDITIONAL TYPES
    // ============================================================================

    type StakingStats = {
        totalStaked: Nat;
        totalValidators: Nat;
        averageStake: Nat;
        totalRewardsDistributed: Nat;
        annualizedReturn: Float;
        networkCapacity: Nat;
    };

    type ValidatorEconomics = {
        validator: Principal;
        stake: Nat;
        dailyCapacity: Nat;
        currentUtilization: Float;
        dailyEarnings: Nat;
        monthlyEarnings: Nat;
        annualizedReturn: Float;
        reputationMultiplier: Float;
        volumeMultiplier: Float;
    };

    // ============================================================================
    // SYSTEM UPGRADE HOOKS
    // ============================================================================

    system func preupgrade() {
        stakesEntries := stakes.entries() |> Iter.toArray(_);
        rewardsEntries := rewards.entries() |> Iter.toArray(_);
        networkParamsEntries := networkParams.entries() |> Iter.toArray(_);
    };

    system func postupgrade() {
        stakesEntries := [];
        rewardsEntries := [];
        networkParamsEntries := [];
        
        // Initialize default network parameters
        networkParams.put("protocolFeeRate", 10); // 0.1% in basis points
        networkParams.put("validatorBaseFeeRate", 50); // 0.5% in basis points
        networkParams.put("reputationBonusRate", 25); // 0.25% bonus for 5-star validators
        networkParams.put("volumeBonusThreshold", 25_000_000_000); // 25K ckUSDC monthly
    };

    // ============================================================================
    // STAKING OPERATIONS
    // ============================================================================

    public shared(msg) func stakeToBeValidator(amount: Nat) : async Result.Result<Types.StakeRecord, Types.ApiError> {
        let caller = msg.caller;
        
        if (amount < MIN_VALIDATOR_STAKE) {
            return #err(#InsufficientStake);
        };
        
        let now = Time.now();
        
        // Check if validator already has a stake
        switch (stakes.get(caller)) {
            case (?existingStake) {
                // Add to existing stake
                let updatedStake = {
                    existingStake with 
                    amount = existingStake.amount + amount;
                    stakedAt = now; // Reset staking time for the additional amount
                };
                
                stakes.put(caller, updatedStake);
                
                Debug.print("Additional stake added for validator: " # Principal.toText(caller) # 
                           " Amount: " # Nat.toText(amount));
                
                #ok(updatedStake)
            };
            case null {
                // Create new stake record
                let stakeRecord: Types.StakeRecord = {
                    validator = caller;
                    amount = amount;
                    stakedAt = now;
                    lockedUntil = null;
                    slashingHistory = [];
                    totalRewards = 0;
                    claimedRewards = 0;
                };
                
                stakes.put(caller, stakeRecord);
                
                Debug.print("New validator stake created: " # Principal.toText(caller) # 
                           " Amount: " # Nat.toText(amount));
                
                #ok(stakeRecord)
            };
        }
    };

    public shared(msg) func initiateUnstaking(amount: Nat) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (stakes.get(caller)) {
            case (?stake) {
                if (amount > stake.amount) {
                    return #err(#InvalidAmount);
                };
                
                // Ensure minimum stake remains after unstaking
                let remainingStake = stake.amount - amount;
                if (remainingStake > 0 and remainingStake < MIN_VALIDATOR_STAKE) {
                    return #err(#InsufficientStake);
                };
                
                let now = Time.now();
                let unlockTime = now + UNSTAKING_LOCK_PERIOD;
                
                let updatedStake = {
                    stake with 
                    amount = remainingStake;
                    lockedUntil = ?unlockTime;
                };
                
                stakes.put(caller, updatedStake);
                
                Debug.print("Unstaking initiated for validator: " # Principal.toText(caller) # 
                           " Amount: " # Nat.toText(amount) # 
                           " Unlock time: " # Int.toText(unlockTime));
                
                #ok(true)
            };
            case null #err(#NotFound("No stake found"));
        }
    };

    public shared(msg) func completeUnstaking() : async Result.Result<Nat, Types.ApiError> {
        let caller = msg.caller;
        let now = Time.now();
        
        switch (stakes.get(caller)) {
            case (?stake) {
                switch (stake.lockedUntil) {
                    case (?unlockTime) {
                        if (now < unlockTime) {
                            return #err(#NotFound("Unstaking period not complete"));
                        };
                        
                        // Calculate amount to return (would be stored separately in real implementation)
                        let amountToReturn = 0; // This would be calculated from unstaking records
                        
                        let updatedStake = {
                            stake with lockedUntil = null;
                        };
                        
                        stakes.put(caller, updatedStake);
                        
                        Debug.print("Unstaking completed for validator: " # Principal.toText(caller));
                        
                        #ok(amountToReturn)
                    };
                    case null #err(#NotFound("No pending unstaking"));
                };
            };
            case null #err(#NotFound("No stake found"));
        }
    };

    // ============================================================================
    // SLASHING MECHANISMS
    // ============================================================================

    public shared(msg) func slashValidator(
        validator: Principal,
        reason: { #DisputeLoss; #Misconduct; #Downtime; #FraudulentActivity },
        evidence: Text
    ) : async Result.Result<Nat, Types.ApiError> {
        let caller = msg.caller;
        
        // In production, this would be called by governance or arbitration system
        // For now, we'll allow any caller but add proper authorization later
        
        switch (stakes.get(validator)) {
            case (?stake) {
                let slashAmount = (stake.amount * SLASHING_PERCENTAGE) / 10000;
                let now = Time.now();
                
                let slashingEvent: Types.SlashingEvent = {
                    reason = reason;
                    amount = slashAmount;
                    timestamp = now;
                    evidence = evidence;
                };
                
                let updatedSlashingHistory = Array.append<Types.SlashingEvent>(
                    stake.slashingHistory,
                    [slashingEvent]
                );
                
                let updatedStake = {
                    stake with 
                    amount = if (stake.amount > slashAmount) { stake.amount - slashAmount } else { 0 };
                    slashingHistory = updatedSlashingHistory;
                };
                
                stakes.put(validator, updatedStake);
                
                Debug.print("Validator slashed: " # Principal.toText(validator) # 
                           " Amount: " # Nat.toText(slashAmount) # 
                           " Reason: " # debug_show(reason));
                
                #ok(slashAmount)
            };
            case null #err(#NotFound("Validator not found"));
        }
    };

    // ============================================================================
    // REWARD DISTRIBUTION
    // ============================================================================

    public shared(msg) func distributeRewards(
        validator: Principal,
        period: { start: Time.Time; end: Time.Time },
        transactionFees: Nat,
        stakingRewards: Nat,
        reputationScore: Float,
        monthlyVolume: Nat
    ) : async Result.Result<Types.RewardDistribution, Types.ApiError> {
        let caller = msg.caller;
        
        // Calculate reputation bonus (up to 0.25% extra for 5-star validators)
        let reputationBonus = if (reputationScore >= 4.5) {
            transactionFees * 25 / 10000 // 0.25% bonus
        } else if (reputationScore >= 4.0) {
            transactionFees * 15 / 10000 // 0.15% bonus
        } else if (reputationScore >= 3.5) {
            transactionFees * 10 / 10000 // 0.10% bonus
        } else { 0 };
        
        // Calculate volume bonus for high-volume validators
        let volumeBonusThreshold = switch (networkParams.get("volumeBonusThreshold")) {
            case (?threshold) threshold;
            case null 25_000_000_000; // Default 25K ckUSDC
        };
        
        let volumeBonus = if (monthlyVolume >= volumeBonusThreshold) {
            transactionFees * 25 / 10000 // 0.25% volume bonus
        } else { 0 };
        
        let totalReward = transactionFees + stakingRewards + reputationBonus + volumeBonus;
        
        let rewardDistribution: Types.RewardDistribution = {
            validator = validator;
            period = period;
            transactionFees = transactionFees;
            stakingRewards = stakingRewards;
            reputationBonus = reputationBonus;
            volumeBonus = volumeBonus;
            totalReward = totalReward;
            distributedAt = Time.now();
        };
        
        // Add to validator's reward history
        let existingRewards = switch (rewards.get(validator)) {
            case (?rewardList) rewardList;
            case null [];
        };
        
        let updatedRewards = Array.append<Types.RewardDistribution>(
            existingRewards,
            [rewardDistribution]
        );
        
        rewards.put(validator, updatedRewards);
        
        // Update stake record with accumulated rewards
        switch (stakes.get(validator)) {
            case (?stake) {
                let updatedStake = {
                    stake with totalRewards = stake.totalRewards + totalReward;
                };
                stakes.put(validator, updatedStake);
            };
            case null {};
        };
        
        Debug.print("Rewards distributed to validator: " # Principal.toText(validator) # 
                   " Total: " # Nat.toText(totalReward));
        
        #ok(rewardDistribution)
    };

    public shared(msg) func claimRewards() : async Result.Result<Nat, Types.ApiError> {
        let caller = msg.caller;
        
        switch (stakes.get(caller)) {
            case (?stake) {
                let unclaimedRewards = stake.totalRewards - stake.claimedRewards;
                
                if (unclaimedRewards == 0) {
                    return #err(#NotFound("No rewards to claim"));
                };
                
                let updatedStake = {
                    stake with claimedRewards = stake.totalRewards;
                };
                
                stakes.put(caller, updatedStake);
                
                // In real implementation, transfer rewards to validator's account
                
                Debug.print("Rewards claimed by validator: " # Principal.toText(caller) # 
                           " Amount: " # Nat.toText(unclaimedRewards));
                
                #ok(unclaimedRewards)
            };
            case null #err(#NotFound("No stake found"));
        }
    };

    // ============================================================================
    // VALIDATOR ECONOMICS CALCULATIONS
    // ============================================================================

    public query func calculateValidatorEconomics(validator: Principal) : async Result.Result<ValidatorEconomics, Types.ApiError> {
        switch (stakes.get(validator)) {
            case (?stake) {
                let dailyCapacity = (stake.amount / 1_000_000_000) * STAKE_TO_CAPACITY_RATIO; // $1K capacity per $1 staked
                
                // Get recent reward data for earnings calculation
                let recentRewards = switch (rewards.get(validator)) {
                    case (?rewardList) {
                        // Filter last 30 days of rewards
                        let now = Time.now();
                        let thirtyDaysAgo = now - (30 * 24 * 60 * 60 * 1_000_000_000);
                        
                        Array.filter<Types.RewardDistribution>(
                            rewardList,
                            func(reward) = reward.distributedAt >= thirtyDaysAgo
                        );
                    };
                    case null [];
                };
                
                // Calculate earnings
                var monthlyEarnings: Nat = 0;
                for (reward in recentRewards.vals()) {
                    monthlyEarnings += reward.totalReward;
                };
                
                let dailyEarnings = monthlyEarnings / 30;
                let annualEarnings = monthlyEarnings * 12;
                
                // Calculate annualized return
                let annualizedReturn = if (stake.amount > 0) {
                    Float.fromInt(annualEarnings) / Float.fromInt(stake.amount) * 100.0
                } else { 0.0 };
                
                // Calculate utilization (this would come from actual transaction data)
                let currentUtilization = 0.75; // Mock 75% utilization
                
                // Calculate multipliers based on reputation and volume
                let reputationMultiplier = 1.0; // Would be calculated from actual reputation
                let volumeMultiplier = if (monthlyEarnings >= 25_000_000_000) { 1.25 } else { 1.0 };
                
                let economics: ValidatorEconomics = {
                    validator = validator;
                    stake = stake.amount;
                    dailyCapacity = dailyCapacity;
                    currentUtilization = currentUtilization;
                    dailyEarnings = dailyEarnings;
                    monthlyEarnings = monthlyEarnings;
                    annualizedReturn = annualizedReturn;
                    reputationMultiplier = reputationMultiplier;
                    volumeMultiplier = volumeMultiplier;
                };
                
                #ok(economics)
            };
            case null #err(#NotFound("Validator not found"));
        }
    };

    public query func getStakingStats() : async StakingStats {
        var totalStaked: Nat = 0;
        var totalValidators: Nat = 0;
        var totalRewardsDistributed: Nat = 0;
        
        for ((validator, stake) in stakes.entries()) {
            totalStaked += stake.amount;
            totalValidators += 1;
            totalRewardsDistributed += stake.totalRewards;
        };
        
        let averageStake = if (totalValidators > 0) {
            totalStaked / totalValidators
        } else { 0 };
        
        let networkCapacity = (totalStaked / 1_000_000_000) * STAKE_TO_CAPACITY_RATIO;
        
        // Calculate annualized return (simplified)
        let annualizedReturn = if (totalStaked > 0) {
            Float.fromInt(totalRewardsDistributed * 12) / Float.fromInt(totalStaked) * 100.0
        } else { 0.0 };
        
        {
            totalStaked = totalStaked;
            totalValidators = totalValidators;
            averageStake = averageStake;
            totalRewardsDistributed = totalRewardsDistributed;
            annualizedReturn = annualizedReturn;
            networkCapacity = networkCapacity;
        }
    };

    // ============================================================================
    // QUERY FUNCTIONS
    // ============================================================================

    public query func getStakeRecord(validator: Principal) : async Result.Result<Types.StakeRecord, Types.ApiError> {
        switch (stakes.get(validator)) {
            case (?stake) #ok(stake);
            case null #err(#NotFound("Stake not found"));
        }
    };

    public query func getValidatorRewards(validator: Principal) : async [Types.RewardDistribution] {
        switch (rewards.get(validator)) {
            case (?rewardList) rewardList;
            case null [];
        }
    };

    public query func getTopValidatorsByStake(limit: Nat) : async [(Principal, Nat)] {
        let validatorStakes = Buffer.Buffer<(Principal, Nat)>(0);
        
        for ((validator, stake) in stakes.entries()) {
            validatorStakes.add((validator, stake.amount));
        };
        
        let sortedStakes = Array.sort<(Principal, Nat)>(
            Buffer.toArray(validatorStakes),
            func(a, b) = if (a.1 > b.1) { #less } else if (a.1 < b.1) { #greater } else { #equal }
        );
        
        let limitedResults = if (sortedStakes.size() <= limit) {
            sortedStakes
        } else {
            Array.subArray<(Principal, Nat)>(sortedStakes, 0, limit)
        };
        
        limitedResults
    };

    public query func isValidatorEligible(validator: Principal) : async Bool {
        switch (stakes.get(validator)) {
            case (?stake) stake.amount >= MIN_VALIDATOR_STAKE;
            case null false;
        }
    };

    public query func isArbitratorEligible(validator: Principal) : async Bool {
        switch (stakes.get(validator)) {
            case (?stake) stake.amount >= MIN_ARBITRATOR_STAKE;
            case null false;
        }
    };

    // ============================================================================
    // NETWORK PARAMETER MANAGEMENT
    // ============================================================================

    public shared(msg) func updateNetworkParameter(key: Text, value: Nat) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        // In production, this would be restricted to governance system
        networkParams.put(key, value);
        
        Debug.print("Network parameter updated: " # key # " = " # Nat.toText(value));
        #ok(true)
    };

    public query func getNetworkParameter(key: Text) : async ?Nat {
        networkParams.get(key)
    };

    public query func getAllNetworkParameters() : async [(Text, Nat)] {
        networkParams.entries() |> Iter.toArray(_)
    };
}
