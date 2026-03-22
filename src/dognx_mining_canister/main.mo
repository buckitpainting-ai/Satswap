import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Buffer "mo:base/Buffer";
import Float "mo:base/Float";
import Nat "mo:base/Nat";
import Nat32 "mo:base/Nat32";
import Nat64 "mo:base/Nat64";
import Text "mo:base/Text";
import Option "mo:base/Option";
import Int "mo:base/Int";
import Random "mo:base/Random";
import Blob "mo:base/Blob";
import Debug "mo:base/Debug";

/**
 * 🐕⛏️ DOGNX MINING CANISTER ⛏️🐕
 * 
 * World's First Browser-Mineable Omnichain Dogecoin on Internet Computer!
 * 
 * Revolutionary Features:
 * - Phase 1 Browser-Based Proof-of-Work Mining
 * - 100 ckDOGE Genesis License (Lifetime Mining Rights)  
 * - Tesla Speed Boosts (2^n multiplier system)
 * - 10,000 Genesis Miner Limit (Exclusive Early Adopters)
 * - Omnichain Bridge Integration (Mine on IC, Use Anywhere)
 * - Universal Wallet & ZenSwap Payment Integration
 * - Advanced Achievement & Referral Systems
 * - NFT Mining Equipment & Pool Mining
 */
persistent actor DOGNXMining {

    // ============== TYPE DEFINITIONS ==============
    
    public type WalletType = {
        #UniversalWallet;
        #InternetIdentity; 
        #PlugWallet;
        #StoicWallet;
        #BitfinityWallet;
        #MetaMaskBridge;
        #WalletConnect;
    };
    
    public type ChainType = {
        #ICP;
        #Ethereum;
        #Bitcoin;
        #Solana;
        #Dogecoin;
        #Arbitrum;
        #Base;
        #Polygon;
        #BSC;
    };
    
    public type PaymentType = {
        #GenesisMiningLicense;
        #TeslaSpeedBoost;
        #LicenseRenewal;
        #EnergyRefill;
        #PoolCreation;
        #EquipmentPurchase;
        #EquipmentRepair;
    };
    
    public type Achievement = {
        #FirstBlock;           // Mined first block
        #HundredBlocks;        // Mined 100 blocks  
        #ThousandBlocks;       // Mined 1000 blocks
        #TeslaEnthusiast;      // Purchased 5+ Tesla boosts
        #TeslaPowerhouse;      // Purchased 10+ Tesla boosts (max)
        #GenesisMinor;         // First 1000 miners
        #GenesisElite;         // First 100 miners
        #MarathonMiner;        // 30+ days active mining
        #WhaleInvestor;        // 1000+ ckDOGE total invested
        #PoolFounder;          // Created a mining pool
        #ReferralMaster;       // 10+ successful referrals
        #CrossChainPioneer;    // Used omnichain bridge
        #EnergyEfficient;      // Maintained 90%+ uptime
    };
    
    public type EquipmentType = {
        #TeslaV1;     // 2x mining power, 1000 durability
        #TeslaV2;     // 4x mining power, 500 durability  
        #DogeRocket;  // 8x mining power, 250 durability
        #QuantumRig;  // 16x mining power, 100 durability
    };
    
    public type RewardSplitType = {
        #Equal;        // Equal split among all members
        #Proportional; // Split based on hash contribution
        #Custom;       // Custom split ratios
    };
    
    public type PaymentRecord = {
        timestamp: Int;
        paymentType: PaymentType;
        amount: Nat;
        txHash: Text;
        zenswapIntegration: Bool;
        fromToken: ?Principal;
    };
    
    public type MiningPower = {
        basePower: Float;        // 1.0 default
        teslaMultiplier: Float;  // 2^boosts (max 1024x)
        equipmentBonus: Float;   // NFT equipment bonuses
        activityBonus: Float;    // Daily login streak bonus
        achievementBonus: Float; // Achievement multipliers
        poolBonus: Float;        // Mining pool efficiency bonus
        totalPower: Float;       // Combined mining strength
    };
    
    public type EnergySystem = {
        currentEnergy: Nat;      // 0-1000 energy points
        maxEnergy: Nat;          // Base 1000, increases with boosts
        regenRate: Nat;          // Energy per hour (base 42)
        lastRegenTime: Int;      // Auto-regen calculation
        lastMiningTime: Int;     // Track mining sessions
    };
    
    public type ReferralSystem = {
        referrer: ?Principal;
        referralCode: Text;      // Unique 8-char code
        referralRewards: Nat;    // Total rewards earned from referrals
        referralCount: Nat;      // Number of successful referrals
        referralBonus: Float;    // Mining power bonus (0.1 per referral)
    };
    
    public type MiningEquipment = {
        equipmentId: Nat;
        equipmentType: EquipmentType;
        owner: Principal;
        purchaseTime: Int;
        powerBoost: Float;
        durability: Nat;         // Current durability
        maxDurability: Nat;      // Original durability
        repairCost: Nat;         // ckDOGE to fully repair
        isActive: Bool;
        lastUsedTime: Int;
    };
    
    public type MiningPool = {
        poolId: Nat;
        name: Text;
        founder: Principal;
        members: [Principal];
        totalHashPower: Float;
        poolFee: Float;          // 0-5% pool operator fee
        rewardSplit: RewardSplitType;
        creationTime: Int;
        isActive: Bool;
        totalBlocksFound: Nat;
        totalRewardsDistributed: Nat;
    };
    
    public type MinerProfile = {
        principal: Principal;
        walletType: WalletType;
        licenseId: Nat;
        
        // PAYMENT & INVESTMENT RECORDS
        paymentHistory: [PaymentRecord];
        teslaBoostCount: Nat;    // Number of Tesla boosts owned
        totalInvested: Nat;      // Total ckDOGE spent
        
        // MINING PERFORMANCE STATISTICS  
        totalHashSubmitted: Nat;
        validBlocksFound: Nat;
        totalDOGNXEarned: Nat;
        averageHashRate: Float;
        
        // TIME & ACTIVITY TRACKING
        registrationTime: Int;
        lastMiningActivity: Int;
        totalMiningHours: Nat;
        dailyLoginStreak: Nat;
        
        // POWER & ENERGY SYSTEMS
        miningPower: MiningPower;
        energySystem: EnergySystem;
        referralSystem: ReferralSystem;
        
        // SOCIAL & ACHIEVEMENTS
        achievements: [Achievement];
        miningLevel: Nat;        // 1-100 based on experience
        reputation: Float;       // Community reputation score
        poolMembership: ?Nat;    // Current pool ID if member
        ownedEquipment: [Nat];   // Equipment IDs owned
    };
    
    public type MiningSession = {
        sessionId: Nat;
        miner: Principal;
        startTime: Int;
        endTime: ?Int;
        targetHash: Text;        // PoW difficulty target
        nonceAttempts: Nat;      // Number of nonces tried
        validBlocks: Nat;        // Blocks found in session
        energyConsumed: Nat;     // Energy points used
        dognxEarned: Nat;        // DOGNX tokens earned
        averageHashRate: Float;  // Session performance
    };
    
    public type MiningReward = {
        blockHeight: Nat;
        miner: Principal;
        reward: Nat;            // DOGNX tokens earned
        difficulty: Float;       // Block difficulty
        timestamp: Int;
        poolReward: ?Nat;       // Pool share if applicable
        achievementUnlocked: ?Achievement;
    };
    
    public type BridgeResult = {
        bridgeId: Nat;
        sourceChain: ChainType;
        targetChain: ChainType;
        amount: Nat;
        recipient: Text;
        status: BridgeStatus;
        estimatedTime: Nat;     // Seconds
        bridgeFee: Nat;         // Fee in DOGNX
    };
    
    public type BridgeStatus = {
        #Initiated;
        #Processing;
        #Confirmed;
        #Completed;
        #Failed;
    };
    
    public type NetworkStats = {
        totalMiners: Nat;
        activeMiners: Nat;      // Mined in last 24h
        totalHashRate: Float;   // Network hash power
        currentDifficulty: Float;
        averageBlockTime: Float; // Seconds
        totalBlocksMined: Nat;
        totalDOGNXMinted: Nat;
        genesisMinersRemaining: Nat;
        nextDifficultyAdjustment: Nat; // Blocks until adjustment
    };

    // ============== STATE VARIABLES ==============
    
    // Core Mining Parameters
    private stable var currentDifficulty: Float = 1000.0;
    private stable var baseBlockReward: Nat = 50_00000000; // 50 DOGNX per block
    private stable var blockHeight: Nat = 0;
    private stable var totalHashRate: Float = 0.0;
    private stable var lastDifficultyAdjustment: Nat = 0;
    private stable var difficultyAdjustmentInterval: Nat = 100; // Every 100 blocks
    private stable var targetBlockTime: Float = 10.0; // 10 seconds target
    
    // Genesis Mining Limits
    private stable var genesisMinersLimit: Nat = 10000;
    private stable var genesisLicenseFee: Nat = 100_00000000; // 100 ckDOGE
    private stable var teslaBoostPrice: Nat = 10_00000000; // 10 ckDOGE per boost
    private stable var maxTeslaBoosts: Nat = 10; // Max 1024x multiplier
    
    // Counters & IDs
    private stable var totalMinersRegistered: Nat = 0;
    private stable var nextLicenseId: Nat = 1;
    private stable var nextSessionId: Nat = 1;
    private stable var nextPoolId: Nat = 1;
    private stable var nextEquipmentId: Nat = 1;
    private stable var nextBridgeId: Nat = 1;
    
    // Energy System Constants
    private stable var baseEnergyCapacity: Nat = 1000;
    private stable var baseEnergyRegenRate: Nat = 42; // Per hour (1008 per day)
    private stable var miningEnergyCost: Nat = 10; // Per minute of mining
    
    // Storage HashMaps (transient for upgrade compatibility)
    transient var minerProfiles = HashMap.HashMap<Principal, MinerProfile>(1000, Principal.equal, Principal.hash);
    transient var miningSessions = HashMap.HashMap<Nat, MiningSession>(10000, Nat.equal, func(n: Nat) : Nat32 = Nat32.fromNat(n));
    transient var miningPools = HashMap.HashMap<Nat, MiningPool>(100, Nat.equal, func(n: Nat) : Nat32 = Nat32.fromNat(n));
    transient var miningEquipment = HashMap.HashMap<Nat, MiningEquipment>(1000, Nat.equal, func(n: Nat) : Nat32 = Nat32.fromNat(n));
    transient var referralCodes = HashMap.HashMap<Text, Principal>(10000, Text.equal, Text.hash);
    transient var recentBlocks = HashMap.HashMap<Nat, MiningReward>(1000, Nat.equal, func(n: Nat) : Nat32 = Nat32.fromNat(n));
    
    // External Canister References (will be configured at deployment)
    transient let ckdogeLedger = actor("7a67z-jqaaa-aaaan-qz7na-cai") : actor {
        icrc1_transfer: (transfer_args: {
            to: {owner: Principal; subaccount: ?Blob};
            fee: ?Nat;
            memo: ?Blob;
            from_subaccount: ?Blob;
            created_at_time: ?Nat64;
            amount: Nat;
        }) -> async Result.Result<Nat, {
            #BadFee: {expected_fee: Nat};
            #BadBurn: {min_burn_amount: Nat};
            #InsufficientFunds: {balance: Nat};
            #TooOld;
            #CreatedInFuture: {ledger_time: Nat64};
            #Duplicate: {duplicate_of: Nat};
            #TemporarilyUnavailable;
            #GenericError: {error_code: Nat; message: Text};
        }>;
        icrc1_balance_of: ({owner: Principal; subaccount: ?Blob}) -> async Nat;
    };
    
    transient let zenswap = actor("PLACEHOLDER-ZENSWAP-CANISTER-ID") : actor {
        swap: (Text, Text, Nat, Nat, Principal) -> async Result.Result<{amountOut: Nat; txId: Text}, Text>;
    };

    // ============== CORE MINING FUNCTIONS ==============
    
    /**
     * 🎫 Register as Genesis Miner (100 ckDOGE License Fee)
     */
    public shared(msg) func registerGenesisMiner(
        walletType: WalletType,
        referralCode: ?Text
    ) : async Result.Result<MinerProfile, Text> {
        let caller = msg.caller;
        
        // Check if already registered
        switch (minerProfiles.get(caller)) {
            case (?existing) { return #err("Miner already registered with license #" # Nat.toText(existing.licenseId)) };
            case null {};
        };
        
        // Check genesis limit
        if (totalMinersRegistered >= genesisMinersLimit) {
            return #err("Genesis miner limit reached! Only " # Nat.toText(genesisMinersLimit) # " licenses available.");
        };
        
        // Validate ckDOGE payment (100 ckDOGE)
        let balance = await ckdogeLedger.icrc1_balance_of({
            owner = caller;
            subaccount = null;
        });
        
        if (balance < genesisLicenseFee) {
            return #err("Insufficient ckDOGE balance. Need " # Nat.toText(genesisLicenseFee / 100000000) # " ckDOGE for Genesis License.");
        };
        
        // Process payment
        let transferResult = await ckdogeLedger.icrc1_transfer({
            to = {owner = Principal.fromActor(DOGNXMining); subaccount = null};
            fee = ?10000; // Standard ICRC-1 fee
            memo = ?Text.encodeUtf8("DOGNX Genesis Mining License #" # Nat.toText(nextLicenseId));
            from_subaccount = null;
            created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
            amount = genesisLicenseFee;
        });
        
        switch (transferResult) {
            case (#err(error)) { 
                return #err("Payment failed: " # debug_show(error));
            };
            case (#ok(blockIndex)) {
                // Generate unique referral code
                let newReferralCode = generateReferralCode(caller, nextLicenseId);
                
                // Process referral if provided
                var referrer: ?Principal = null;
                switch (referralCode) {
                    case (?code) {
                        referrer := referralCodes.get(code);
                        // Award referral bonus to referrer
                        switch (referrer) {
                            case (?ref) { await awardReferralBonus(ref, caller) };
                            case null {};
                        };
                    };
                    case null {};
                };
                
                // Create new miner profile
                let newProfile: MinerProfile = {
                    principal = caller;
                    walletType = walletType;
                    licenseId = nextLicenseId;
                    
                    paymentHistory = [{
                        timestamp = Time.now();
                        paymentType = #GenesisMiningLicense;
                        amount = genesisLicenseFee;
                        txHash = Nat.toText(blockIndex);
                        zenswapIntegration = false;
                        fromToken = null;
                    }];
                    teslaBoostCount = 0;
                    totalInvested = genesisLicenseFee;
                    
                    totalHashSubmitted = 0;
                    validBlocksFound = 0;
                    totalDOGNXEarned = 0;
                    averageHashRate = 0.0;
                    
                    registrationTime = Time.now();
                    lastMiningActivity = 0;
                    totalMiningHours = 0;
                    dailyLoginStreak = 1;
                    
                    miningPower = {
                        basePower = 1.0;
                        teslaMultiplier = 1.0;
                        equipmentBonus = 0.0;
                        activityBonus = 0.0;
                        achievementBonus = 0.0;
                        poolBonus = 0.0;
                        totalPower = 1.0;
                    };
                    
                    energySystem = {
                        currentEnergy = baseEnergyCapacity;
                        maxEnergy = baseEnergyCapacity;
                        regenRate = baseEnergyRegenRate;
                        lastRegenTime = Time.now();
                        lastMiningTime = 0;
                    };
                    
                    referralSystem = {
                        referrer = referrer;
                        referralCode = newReferralCode;
                        referralRewards = 0;
                        referralCount = 0;
                        referralBonus = 0.0;
                    };
                    
                    achievements = if (totalMinersRegistered < 100) { [#GenesisElite] } 
                                 else if (totalMinersRegistered < 1000) { [#GenesisMinor] } 
                                 else { [] };
                    miningLevel = 1;
                    reputation = 100.0;
                    poolMembership = null;
                    ownedEquipment = [];
                };
                
                // Store profile and update counters
                minerProfiles.put(caller, newProfile);
                referralCodes.put(newReferralCode, caller);
                totalMinersRegistered += 1;
                nextLicenseId += 1;
                
                #ok(newProfile)
            };
        };
    };
    
    /**
     * ⚡ Purchase Tesla Speed Boost (10 ckDOGE per boost)
     */
    public shared(msg) func purchaseTeslaBoost() : async Result.Result<{newBoostCount: Nat; newMultiplier: Float}, Text> {
        let caller = msg.caller;
        
        switch (minerProfiles.get(caller)) {
            case null { return #err("Miner not registered. Register first to purchase Tesla Boosts!") };
            case (?profile) {
                if (profile.teslaBoostCount >= maxTeslaBoosts) {
                    return #err("Maximum Tesla Boosts reached! You have achieved MAXIMUM POWER! 🚀");
                };
                
                // Validate payment
                let transferResult = await ckdogeLedger.icrc1_transfer({
                    to = {owner = Principal.fromActor(this); subaccount = null};
                    fee = ?10000;
                    memo = ?Text.encodeUtf8("Tesla Boost #" # Nat.toText(profile.teslaBoostCount + 1));
                    from_subaccount = null;
                    created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
                    amount = teslaBoostPrice;
                });
                
                switch (transferResult) {
                    case (#err(error)) { return #err("Payment failed: " # debug_show(error)) };
                    case (#ok(blockIndex)) {
                        let newBoostCount = profile.teslaBoostCount + 1;
                        let newMultiplier = Float.pow(2.0, Float.fromInt(newBoostCount)); // 2^boosts
                        
                        // Update profile
                        let updatedProfile = {
                            profile with 
                            teslaBoostCount = newBoostCount;
                            totalInvested = profile.totalInvested + teslaBoostPrice;
                            miningPower = {
                                profile.miningPower with 
                                teslaMultiplier = newMultiplier;
                                totalPower = calculateTotalMiningPower({
                                    profile.miningPower with teslaMultiplier = newMultiplier
                                });
                            };
                            paymentHistory = Array.append(profile.paymentHistory, [{
                                timestamp = Time.now();
                                paymentType = #TeslaSpeedBoost;
                                amount = teslaBoostPrice;
                                txHash = Nat.toText(blockIndex);
                                zenswapIntegration = false;
                                fromToken = null;
                            }]);
                            achievements = await checkTeslaAchievements(newBoostCount, profile.achievements);
                        };
                        
                        minerProfiles.put(caller, updatedProfile);
                        
                        #ok({
                            newBoostCount = newBoostCount;
                            newMultiplier = newMultiplier;
                        })
                    };
                };
            };
        };
    };

    /**
     * ⛏️ Submit Mining Work (Proof-of-Work validation)
     */
    public func submitMiningWork(
        nonce: Nat,
        hash: Text,
        energyUsed: Nat
    ) : async Result.Result<MiningReward, Text> {
        let caller = Principal.fromActor(this);
        
        switch (minerProfiles.get(caller)) {
            case null { return #err("Miner not registered") };
            case (?profile) {
                // Regenerate energy first
                let updatedEnergy = await regenerateEnergy(profile.energySystem);
                
                // Check energy availability
                if (updatedEnergy.currentEnergy < energyUsed) {
                    return #err("Insufficient energy! Current: " # Nat.toText(updatedEnergy.currentEnergy) # ", Required: " # Nat.toText(energyUsed));
                };
                
                // Validate proof-of-work
                let isValidWork = await validateProofOfWork(nonce, hash, profile.miningPower.totalPower);
                
                if (not isValidWork) {
                    return #err("Invalid proof-of-work submitted");
                };
                
                // Calculate reward based on difficulty and mining power
                let baseReward = await calculateMiningReward(profile.miningPower.totalPower, currentDifficulty);
                let poolShare = await calculatePoolShare(profile.poolMembership, baseReward);
                
                // Award DOGNX tokens (integrate with ckDOGE ledger in production)
                let reward: MiningReward = {
                    blockHeight = blockHeight + 1;
                    miner = caller;
                    reward = baseReward;
                    difficulty = currentDifficulty;
                    timestamp = Time.now();
                    poolReward = poolShare;
                    achievementUnlocked = await checkMiningAchievements(profile.validBlocksFound + 1, profile.achievements);
                };
                
                // Update miner profile
                let updatedProfile = {
                    profile with
                    totalHashSubmitted = profile.totalHashSubmitted + 1;
                    validBlocksFound = profile.validBlocksFound + 1;
                    totalDOGNXEarned = profile.totalDOGNXEarned + baseReward;
                    lastMiningActivity = Time.now();
                    energySystem = {
                        updatedEnergy with 
                        currentEnergy = updatedEnergy.currentEnergy - energyUsed;
                    };
                };
                
                minerProfiles.put(caller, updatedProfile);
                recentBlocks.put(blockHeight + 1, reward);
                blockHeight += 1;
                
                // Adjust difficulty if needed
                if (blockHeight % difficultyAdjustmentInterval == 0) {
                    await adjustDifficulty();
                };
                
                #ok(reward)
            };
        };
    };

    // ============== HELPER FUNCTIONS ==============
    
    private func generateReferralCode(principal: Principal, licenseId: Nat) : Text {
        let principalText = Principal.toText(principal);
        let combined = principalText # Nat.toText(licenseId) # Nat.toText(Time.now());
        // Simple hash to 8 characters (in production, use proper hashing)
        Text.take(combined, 8)
    };
    
    private func calculateTotalMiningPower(power: MiningPower) : Float {
        power.basePower * power.teslaMultiplier * (1.0 + power.equipmentBonus) * 
        (1.0 + power.activityBonus) * (1.0 + power.achievementBonus) * (1.0 + power.poolBonus)
    };
    
    private func regenerateEnergy(energy: EnergySystem) : async EnergySystem {
        let currentTime = Time.now();
        let timeDiff = Int.abs(currentTime - energy.lastRegenTime) / 1_000_000_000; // Convert to seconds
        let hoursPassedFloat = Float.fromInt(timeDiff) / 3600.0;
        let energyToRegen = Int.abs(Float.toInt(hoursPassedFloat * Float.fromInt(energy.regenRate)));
        let newEnergy = Nat.min(energy.maxEnergy, energy.currentEnergy + energyToRegen);
        
        {
            energy with
            currentEnergy = newEnergy;
            lastRegenTime = currentTime;
        }
    };
    
    private func validateProofOfWork(nonce: Nat, hash: Text, miningPower: Float) : async Bool {
        // Simplified PoW validation - in production, implement proper SHA-256 validation
        let target = currentDifficulty / miningPower;
        // Mock validation based on hash length and difficulty
        Text.size(hash) >= 64 and Float.fromInt(Text.size(hash)) > target
    };
    
    private func calculateMiningReward(miningPower: Float, difficulty: Float) : async Nat {
        let baseReward = Float.fromInt(baseBlockReward);
        let powerMultiplier = Float.min(miningPower, 1024.0); // Cap at max Tesla boost
        let rewardFloat = baseReward * (powerMultiplier / difficulty) * 0.1; // Scaling factor
        Int.abs(Float.toInt(rewardFloat))
    };
    
    private func calculatePoolShare(poolId: ?Nat, reward: Nat) : async ?Nat {
        switch (poolId) {
            case null { null };
            case (?id) {
                switch (miningPools.get(id)) {
                    case null { null };
                    case (?pool) {
                        let poolReward = Float.fromInt(reward) * (1.0 - pool.poolFee);
                        ?Int.abs(Float.toInt(poolReward))
                    };
                };
            };
        };
    };
    
    private func checkTeslaAchievements(boostCount: Nat, current: [Achievement]) : async [Achievement] {
        var achievements = Buffer.fromArray<Achievement>(current);
        
        if (boostCount >= 5 and not Array.find<Achievement>(current, func(a) = a == #TeslaEnthusiast) != null) {
            achievements.add(#TeslaEnthusiast);
        };
        
        if (boostCount >= 10 and not Array.find<Achievement>(current, func(a) = a == #TeslaPowerhouse) != null) {
            achievements.add(#TeslaPowerhouse);
        };
        
        Buffer.toArray(achievements)
    };
    
    private func checkMiningAchievements(blocksFound: Nat, current: [Achievement]) : async ?Achievement {
        if (blocksFound == 1) { ?#FirstBlock }
        else if (blocksFound == 100) { ?#HundredBlocks }
        else if (blocksFound == 1000) { ?#ThousandBlocks }
        else { null }
    };
    
    private func awardReferralBonus(referrer: Principal, referee: Principal) : async () {
        switch (minerProfiles.get(referrer)) {
            case null {};
            case (?profile) {
                let updatedProfile = {
                    profile with
                    referralSystem = {
                        profile.referralSystem with
                        referralCount = profile.referralSystem.referralCount + 1;
                        referralBonus = profile.referralSystem.referralBonus + 0.1; // 10% bonus per referral
                    };
                };
                minerProfiles.put(referrer, updatedProfile);
            };
        };
    };
    
    private func adjustDifficulty() : async () {
        // Simple difficulty adjustment - increase by 10% if blocks are found too fast
        let averageBlockTime = 8.5; // Mock - calculate from recent blocks in production
        if (averageBlockTime < targetBlockTime) {
            currentDifficulty := currentDifficulty * 1.1;
        } else if (averageBlockTime > targetBlockTime * 1.5) {
            currentDifficulty := currentDifficulty * 0.9;
        };
        lastDifficultyAdjustment := blockHeight;
    };

    // ============== QUERY FUNCTIONS ==============
    
    public query func getMinerProfile(miner: ?Principal) : async ?MinerProfile {
        let target = switch (miner) {
            case (?p) { p };
            case null { Principal.fromActor(this) }; // Use msg.caller in production
        };
        minerProfiles.get(target)
    };
    
    public query func getNetworkStats() : async NetworkStats {
        {
            totalMiners = totalMinersRegistered;
            activeMiners = 0; // Calculate from recent activity
            totalHashRate = totalHashRate;
            currentDifficulty = currentDifficulty;
            averageBlockTime = 10.0; // Calculate from recent blocks
            totalBlocksMined = blockHeight;
            totalDOGNXMinted = blockHeight * baseBlockReward; // Simplified
            genesisMinersRemaining = genesisMinersLimit - totalMinersRegistered;
            nextDifficultyAdjustment = difficultyAdjustmentInterval - (blockHeight % difficultyAdjustmentInterval);
        }
    };
    
    public query func getCurrentMiningTarget() : async {difficulty: Float; target: Text; energyCost: Nat} {
        {
            difficulty = currentDifficulty;
            target = "0000" # Nat.toText(Int.abs(Float.toInt(currentDifficulty))); // Simplified target
            energyCost = miningEnergyCost;
        }
    };
    
    public query func getRecentBlocks(limit: Nat) : async [MiningReward] {
        let blocks = Buffer.Buffer<MiningReward>(limit);
        var count = 0;
        var height = blockHeight;
        
        while (count < limit and height > 0) {
            switch (recentBlocks.get(height)) {
                case (?block) { 
                    blocks.add(block);
                    count += 1;
                };
                case null {};
            };
            height -= 1;
        };
        
        Buffer.toArray(blocks)
    };

    // ============== OMNICHAIN BRIDGE FUNCTIONS ==============
    
    /**
     * 🌉 Bridge DOGNX to other chains
     */
    public func bridgeDOGNXToChain(
        amount: Nat,
        targetChain: ChainType,
        recipientAddress: Text
    ) : async Result.Result<BridgeResult, Text> {
        let caller = Principal.fromActor(this);
        
        switch (minerProfiles.get(caller)) {
            case null { return #err("Miner not registered") };
            case (?profile) {
                if (profile.totalDOGNXEarned < amount) {
                    return #err("Insufficient DOGNX balance");
                };
                
                // Calculate bridge fee (1% + gas estimation)
                let bridgeFee = amount / 100 + 1000; // 1% + 1000 base fee
                
                let bridgeResult: BridgeResult = {
                    bridgeId = nextBridgeId;
                    sourceChain = #ICP;
                    targetChain = targetChain;
                    amount = amount;
                    recipient = recipientAddress;
                    status = #Initiated;
                    estimatedTime = 300; // 5 minutes
                    bridgeFee = bridgeFee;
                };
                
                nextBridgeId += 1;
                
                // In production: integrate with crosschain_indexer for actual bridging
                #ok(bridgeResult)
            };
        };
    };

    // ============== SYSTEM FUNCTIONS ==============
    
    public query func getCanisterStatus() : async {
        version: Text;
        totalMiners: Nat;
        blockHeight: Nat;
        difficulty: Float;
        uptime: Text;
    } {
        {
            version = "DOGNX Mining v1.0.0 - Revolutionary Omnichain Mining";
            totalMiners = totalMinersRegistered;
            blockHeight = blockHeight;
            difficulty = currentDifficulty;
            uptime = "Genesis Launch - Much Wow! 🐕🚀";
        }
    };
}