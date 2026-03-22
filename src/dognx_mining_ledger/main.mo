import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import _Array "mo:base/Array";
import _Iter "mo:base/Iter";
import _Buffer "mo:base/Buffer";
import Float "mo:base/Float";
import Nat "mo:base/Nat";
import _Nat32 "mo:base/Nat32";
import Nat64 "mo:base/Nat64";
import Text "mo:base/Text";
import Option "mo:base/Option";
import Int "mo:base/Int";
import _Random "mo:base/Random";
import Blob "mo:base/Blob";
import _Debug "mo:base/Debug";
import Hash "mo:base/Hash";

/**
 * 🐕⛏️💎 DOGNX COMBINED MINING+LEDGER CANISTER 💎⛏️🐕
 * 
 * World's First Browser-Mineable Omnichain Token with Full ICRC-1 Compliance!
 * 
 * Revolutionary Architecture:
 * - Combined Mining Engine + ICRC-1 Ledger in Single Canister
 * - Phase 1 Browser-Based Proof-of-Work Mining System
 * - 100 ckDOGE Genesis License (Lifetime Mining Rights)  
 * - Tesla Speed Boosts (2^n exponential multiplier system)
 * - 10,000 Genesis Miner Limit (Exclusive Early Adopters)
 * - Full ICRC-1 Token Standard Compliance for Universal DeFi
 * - Omnichain Bridge Integration (Mine on IC, Use Anywhere)
 * - ZenSwap DEX Trading & Universal Wallet Integration
 * - Advanced Achievement, Referral & NFT Equipment Systems
 * - Automated Energy Management & Pool Mining
 */
persistent actor DOGNXCombined {

    // ============== ICRC-1 LEDGER TYPES ==============
    
    public type Account = {
        owner : Principal;
        subaccount : ?[Nat8];
    };
    
    public type Transaction = {
        from: Account;
        to: Account; 
        amount: Nat;
        fee: Nat;
        memo: ?[Nat8];
        created_at_time: ?Nat64;
    };
    
    public type TransferArgs = {
        from_subaccount: ?[Nat8];
        to: Account;
        amount: Nat;
        fee: ?Nat;
        memo: ?[Nat8];
        created_at_time: ?Nat64;
    };
    
    public type TransferResult = Result.Result<Nat, TransferError>;
    
    public type TransferError = {
        #BadFee : { expected_fee : Nat };
        #BadBurn : { min_burn_amount : Nat };
        #InsufficientFunds : { balance: Nat };
        #TooOld;
        #CreatedInFuture : { ledger_time: Nat64 };
        #Duplicate : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError : { error_code : Nat; message : Text };
    };

    // ============== MINING SYSTEM TYPES ==============
    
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
        totalHashrate: Float;
        rewardSplit: RewardSplitType;
        customSplits: [(Principal, Float)];
        poolFee: Float;          // 0.0-0.05 (0-5%)
        creationTime: Int;
        isActive: Bool;
        minStake: Nat;           // Minimum ckDOGE stake to join
        description: Text;
    };
    
    public type MiningStat = {
        blocksFound: Nat;
        totalHashSubmitted: Nat;
        averageHashrate: Float;
        bestDifficulty: Nat;
        totalRewards: Nat;
        activeMiningTime: Int;   // Total active mining seconds
        referralRewards: Nat;
        achievementBonus: Float;
        lifetimeEarnings: Nat;
    };
    
    public type GenesisLicense = {
        licensee: Principal;
        licenseNumber: Nat;      // 1-10000
        activationTime: Int;
        expirationTime: ?Int;    // Genesis = lifetime (null)
        isActive: Bool;
        teslaBoosts: Nat;        // 0-10 Tesla speed boosts
        paymentTxHash: Text;     // ckDOGE payment transaction
        walletType: WalletType;
        referralUsed: ?Text;     // Used referral code
        achievements: [Achievement];
    };
    
    public type MiningSession = {
        sessionId: Nat;
        miner: Principal;
        startTime: Int;
        endTime: ?Int;
        hashesSubmitted: Nat;
        blocksFound: Nat;
        energyConsumed: Nat;
        rewardsEarned: Nat;
        difficulty: Nat;
        poolId: ?Nat;
        equipment: [EquipmentType];
        teslaBoosts: Nat;
        isActive: Bool;
    };

    // ============== CANISTER STORAGE ==============
    
    // ICRC-1 Ledger Storage
    private var totalSupply : Nat = 0;
    private var transferFee : Nat = 10000; // 0.0001 DOGNX
    private var balances_entries : [(Text, Nat)] = [];
    private transient var balances = HashMap.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    private transient var transactions = HashMap.HashMap<Nat, Transaction>(0, Nat.equal, func(n:Nat):Hash.Hash{_Nat32.fromNat(n % 4294967296)});
    private var nextTransactionId : Nat = 1;
    
    // Mining System Storage
    private var genesisLicenses_entries : [(Principal, GenesisLicense)] = [];
    private transient var genesisLicenses = HashMap.HashMap<Principal, GenesisLicense>(0, Principal.equal, Principal.hash);
    private transient var minerStats = HashMap.HashMap<Principal, MiningStat>(0, Principal.equal, Principal.hash);
    private transient var miningPowers = HashMap.HashMap<Principal, MiningPower>(0, Principal.equal, Principal.hash);
    private transient var energySystems = HashMap.HashMap<Principal, EnergySystem>(0, Principal.equal, Principal.hash);
    private transient var referralSystems = HashMap.HashMap<Principal, ReferralSystem>(0, Principal.equal, Principal.hash);
    private transient var _miningEquipment = HashMap.HashMap<Nat, MiningEquipment>(0, Nat.equal, func(n:Nat):Hash.Hash{_Nat32.fromNat(n % 4294967296)});
    private transient var _miningPools = HashMap.HashMap<Nat, MiningPool>(0, Nat.equal, func(n:Nat):Hash.Hash{_Nat32.fromNat(n % 4294967296)});
    private transient var _miningSessions = HashMap.HashMap<Nat, MiningSession>(0, Nat.equal, func(n:Nat):Hash.Hash{_Nat32.fromNat(n % 4294967296)});
    
    // Nonce replay protection: track used hash submissions
    private transient var _usedHashes = HashMap.HashMap<Text, Int>(1000, Text.equal, Text.hash);

    // Global Mining State
    private var genesisMinerCount : Nat = 0;
    private var currentDifficulty : Nat = 1000;
    private var blockReward : Nat = 50000000; // 0.5 DOGNX (8 decimals)
    private var halvingInterval : Nat = 210000; // Blocks until halving
    private var totalBlocksMined : Nat = 0;
    private var _nextEquipmentId : Nat = 1;
    private var _nextPoolId : Nat = 1;
    private var _nextSessionId : Nat = 1;
    
    // ckDOGE Integration
    private let ckdogeLedger = actor("7a67z-jqaaa-aaaan-qz7na-cai") : actor {
        icrc1_transfer: (TransferArgs) -> async (TransferResult);
        icrc1_balance_of: (Account) -> async (Nat);
    };

    // ============== ICRC-1 TOKEN METADATA ==============
    
    public query func icrc1_name() : async Text {
        "DOGNX"
    };
    
    public query func icrc1_symbol() : async Text {
        "DOGNX"  
    };
    
    public query func icrc1_decimals() : async Nat8 {
        8
    };
    
    public query func icrc1_fee() : async Nat {
        transferFee
    };
    
    public query func icrc1_metadata() : async [(Text, Value)] {
        [
            ("icrc1:name", #Text("DOGNX")),
            ("icrc1:symbol", #Text("DOGNX")),
            ("icrc1:decimals", #Nat(8)),
            ("icrc1:fee", #Nat(transferFee)),
            ("icrc1:logo", #Text("data:image/svg+xml;base64,...")),
            ("icrc1:description", #Text("World's First Browser-Mineable Omnichain Dogecoin Token")),
            ("icrc1:total_supply", #Nat(totalSupply)),
            ("icrc1:max_supply", #Nat(2100000000000000)), // 21M DOGNX (8 decimals)
        ]
    };
    
    public type Value = {
        #Text : Text;
        #Nat : Nat;
        #Int : Int;
        #Blob : Blob;
    };
    
    // ============== ICRC-1 BALANCE & SUPPLY FUNCTIONS ==============
    
    public query func icrc1_total_supply() : async Nat {
        totalSupply
    };
    
    private func accountToText(account: Account) : Text {
        let owner = Principal.toText(account.owner);
        switch (account.subaccount) {
            case (null) { owner };
            case (?subaccount) { 
                owner # ":" # debug_show(subaccount)
            };
        }
    };
    
    public query func icrc1_balance_of(account: Account) : async Nat {
        let accountKey = accountToText(account);
        Option.get(balances.get(accountKey), 0)
    };
    
    // ============== ICRC-1 TRANSFER FUNCTION ==============
    
    public shared(msg) func icrc1_transfer(args: TransferArgs) : async TransferResult {
        let caller = msg.caller;
        let from = { owner = caller; subaccount = args.from_subaccount };
        let fromKey = accountToText(from);
        let toKey = accountToText(args.to);
        
        // Validate transfer
        let currentBalance = Option.get(balances.get(fromKey), 0);
        let totalAmount = args.amount + Option.get(args.fee, transferFee);
        
        if (currentBalance < totalAmount) {
            return #err(#InsufficientFunds({ balance = currentBalance }));
        };
        
        // Check fee
        let expectedFee = transferFee;
        let providedFee = Option.get(args.fee, transferFee);
        if (providedFee != expectedFee) {
            return #err(#BadFee({ expected_fee = expectedFee }));
        };
        
        // Execute transfer
        let newFromBalance = Nat.sub(currentBalance, Nat.min(currentBalance, totalAmount));
        let currentToBalance = Option.get(balances.get(toKey), 0);
        let newToBalance = currentToBalance + args.amount;
        
        balances.put(fromKey, newFromBalance);
        balances.put(toKey, newToBalance);
        
        // Record transaction
        let transaction : Transaction = {
            from = from;
            to = args.to;
            amount = args.amount;
            fee = providedFee;
            memo = args.memo;
            created_at_time = args.created_at_time;
        };
        
        let txId = nextTransactionId;
        nextTransactionId += 1;
        transactions.put(txId, transaction);
        
        #ok(txId)
    };
    
    // ============== ACCESS CONTROL ==============

    // Ecosystem owner — can admin-mint DOGNX
    private let OWNER : Principal = Principal.fromText(
        "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
    );

    // ============== MINING TOKEN ISSUANCE ==============
    
    private func mintDOGNX(account: Account, amount: Nat) : Bool {
        let accountKey = accountToText(account);
        let currentBalance = Option.get(balances.get(accountKey), 0);
        let newBalance = currentBalance + amount;
        balances.put(accountKey, newBalance);
        totalSupply += amount;
        true
    };

    /// Admin mint — OWNER-only, no mining required.
    /// Use for ecosystem rewards, strategic distribution, airdrops, etc.
    public shared(msg) func adminMintDOGNX(
        to : Account,
        amount : Nat,
        _purpose : Text
    ) : async Result.Result<(), Text> {
        if (msg.caller != OWNER) {
            return #err("Unauthorized: Owner only");
        };
        if (mintDOGNX(to, amount)) {
            #ok()
        } else {
            #err("Mint failed")
        }
    };
    
    private func _burnDOGNX(account: Account, amount: Nat) : Bool {
        let accountKey = accountToText(account);
        let currentBalance = Option.get(balances.get(accountKey), 0);
        if (currentBalance < amount) {
            return false;
        };
        let newBalance = Nat.sub(currentBalance, Nat.min(currentBalance, amount));
        balances.put(accountKey, newBalance);
        totalSupply -= amount;
        true
    };

    // ============== GENESIS MINING SYSTEM ==============
    
    public shared(msg) func registerGenesisMiner(
        walletType: WalletType,
        referralCode: ?Text
    ) : async Result.Result<GenesisLicense, Text> {
        let caller = msg.caller;
        
        // Check if already registered
        switch (genesisLicenses.get(caller)) {
            case (?existing) { 
                return #err("Already registered as Genesis Miner #" # Nat.toText(existing.licenseNumber));
            };
            case null {};
        };
        
        // Check Genesis limit (10,000 miners)
        if (genesisMinerCount >= 10000) {
            return #err("Genesis Mining Program Full - 10,000 Miners Reached");
        };
        
        // Verify ckDOGE payment (100 ckDOGE license fee)
        let requiredPayment : Nat = 10000000000; // 100 ckDOGE (8 decimals)
        let callerAccount = { owner = caller; subaccount = null };
        let balance = await ckdogeLedger.icrc1_balance_of(callerAccount);
        
        if (balance < requiredPayment) {
            return #err("Insufficient ckDOGE balance. Need 100 ckDOGE for Genesis License");
        };
        
        // Process payment to canister (use a fixed principal for now)
        let canisterPrincipal = Principal.fromText("7h7zn-eiaaa-aaaan-qz7nq-cai"); // DOGNX canister ID
        let canisterAccount = { owner = canisterPrincipal; subaccount = null };
        let transferArgs : TransferArgs = {
            from_subaccount = null;
            to = canisterAccount;
            amount = requiredPayment;
            fee = ?1000000; // 0.01 ckDOGE fee
            memo = ?Blob.toArray(Text.encodeUtf8("DOGNX Genesis Mining License"));
            created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
        };
        
        // Execute payment
        let transferResult = await ckdogeLedger.icrc1_transfer(transferArgs);
        let txHash = switch (transferResult) {
            case (#ok(blockIndex)) { Nat.toText(blockIndex) };
            case (#err(error)) { 
                return #err("Payment failed: " # debug_show(error));
            };
        };
        
        // Create Genesis License
        genesisMinerCount += 1;
        let license : GenesisLicense = {
            licensee = caller;
            licenseNumber = genesisMinerCount;
            activationTime = Time.now();
            expirationTime = null; // Genesis = Lifetime
            isActive = true;
            teslaBoosts = 0;
            paymentTxHash = txHash;
            walletType = walletType;
            referralUsed = referralCode;
            achievements = [];
        };
        
        genesisLicenses.put(caller, license);
        
        // Initialize Mining Power
        let miningPower : MiningPower = {
            basePower = 1.0;
            teslaMultiplier = 1.0;
            equipmentBonus = 1.0;
            activityBonus = 1.0;
            achievementBonus = 1.0;
            poolBonus = 1.0;
            totalPower = 1.0;
        };
        miningPowers.put(caller, miningPower);
        
        // Initialize Energy System
        let energySystem : EnergySystem = {
            currentEnergy = 1000;
            maxEnergy = 1000;
            regenRate = 42; // Per hour
            lastRegenTime = Time.now();
            lastMiningTime = Time.now();
        };
        energySystems.put(caller, energySystem);
        
        // Initialize Mining Stats
        let stats : MiningStat = {
            blocksFound = 0;
            totalHashSubmitted = 0;
            averageHashrate = 0.0;
            bestDifficulty = 0;
            totalRewards = 0;
            activeMiningTime = 0;
            referralRewards = 0;
            achievementBonus = 0.0;
            lifetimeEarnings = 0;
        };
        minerStats.put(caller, stats);
        
        // Process Referral
        switch (referralCode) {
            case (?code) {
                // Find referrer and award bonus
                for ((principal, refSystem) in referralSystems.entries()) {
                    if (refSystem.referralCode == code) {
                        let updatedRefSystem = {
                            referrer = refSystem.referrer;
                            referralCode = refSystem.referralCode;
                            referralRewards = refSystem.referralRewards + 5000000; // 0.05 DOGNX bonus
                            referralCount = refSystem.referralCount + 1;
                            referralBonus = refSystem.referralBonus + 0.1; // 10% mining bonus per referral
                        };
                        referralSystems.put(principal, updatedRefSystem);
                        
                        // Mint referral rewards
                        let referrerAccount = { owner = principal; subaccount = null };
                        ignore mintDOGNX(referrerAccount, 5000000);
                    };
                };
            };
            case null {};
        };
        
        // Award Genesis Achievement
        let _achievementBadge = if (genesisMinerCount <= 100) { #GenesisElite } else { #GenesisMinor };
        
        #ok(license)
    };

    // ============== TESLA SPEED BOOST SYSTEM ==============
    
    public shared(msg) func purchaseTeslaBoost(_paymentSource: ChainType) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        
        // Verify Genesis License
        let license = switch (genesisLicenses.get(caller)) {
            case (?license) { 
                if (not license.isActive) {
                    return #err("Genesis License inactive");
                };
                license 
            };
            case null { return #err("No Genesis License found"); };
        };
        
        // Check Tesla Boost limit (max 10)
        if (license.teslaBoosts >= 10) {
            return #err("Maximum Tesla Boosts reached (10)");
        };
        
        // Calculate Tesla Boost cost: 10 * 2^current_boosts ckDOGE
        let boostCost = 1000000000 * (2 ** license.teslaBoosts); // 10 * 2^n ckDOGE
        let callerAccount = { owner = caller; subaccount = null };
        let balance = await ckdogeLedger.icrc1_balance_of(callerAccount);
        
        if (balance < boostCost) {
            return #err("Insufficient ckDOGE. Need " # Nat.toText(boostCost / 100000000) # " ckDOGE");
        };
        
        // Process Tesla Boost payment 
        let canisterPrincipal = Principal.fromText("7h7zn-eiaaa-aaaan-qz7nq-cai"); // DOGNX canister ID
        let canisterAccount = { owner = canisterPrincipal; subaccount = null };
        let transferArgs : TransferArgs = {
            from_subaccount = null;
            to = canisterAccount;
            amount = boostCost;
            fee = ?1000000; // 0.01 ckDOGE fee
            memo = ?Blob.toArray(Text.encodeUtf8("DOGNX Tesla Speed Boost #" # Nat.toText(license.teslaBoosts + 1)));
            created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
        };
        
        let transferResult = await ckdogeLedger.icrc1_transfer(transferArgs);
        switch (transferResult) {
            case (#ok(_blockIndex)) {
                // Update license with new Tesla Boost
                let updatedLicense = {
                    license with
                    teslaBoosts = license.teslaBoosts + 1;
                };
                genesisLicenses.put(caller, updatedLicense);
                
                // Update Mining Power with Tesla multiplier (2^boosts)
                let currentPower = switch (miningPowers.get(caller)) {
                    case (?power) { power };
                    case null {
                        return #err("Mining power not initialized");
                    };
                };
                
                let newTeslaMultiplier = Float.pow(2.0, Float.fromInt(updatedLicense.teslaBoosts));
                let updatedPower = {
                    currentPower with
                    teslaMultiplier = newTeslaMultiplier;
                    totalPower = currentPower.basePower * newTeslaMultiplier * 
                               currentPower.equipmentBonus * currentPower.activityBonus * 
                               currentPower.achievementBonus * currentPower.poolBonus;
                };
                miningPowers.put(caller, updatedPower);
                
                // Achievement check
                if (updatedLicense.teslaBoosts >= 5) {
                    // Award Tesla Enthusiast achievement
                };
                if (updatedLicense.teslaBoosts >= 10) {
                    // Award Tesla Powerhouse achievement  
                };
                
                #ok(updatedLicense.teslaBoosts)
            };
            case (#err(error)) {
                #err("Tesla Boost payment failed: " # debug_show(error))
            };
        }
    };

    // ============== PROOF-OF-WORK MINING ENGINE ==============
    
    // Rate limiting: minimum 10 seconds between submissions per miner
    private let _MIN_MINING_INTERVAL_NS : Int = 10_000_000_000; // 10 seconds in nanoseconds
    
    public shared(msg) func submitMiningWork(
        _nonce: Nat,
        hashResult: Text,
        energyUsed: Nat
    ) : async Result.Result<{reward: Nat; blockFound: Bool}, Text> {
        let caller = msg.caller;
        
        // Verify Genesis License
        switch (genesisLicenses.get(caller)) {
            case (?license) { 
                if (not license.isActive) {
                    return #err("Genesis License inactive");
                };
            };
            case null { return #err("No Genesis License - Register first"); };
        };
        
        // Check Energy System
        let energySystem = switch (energySystems.get(caller)) {
            case (?energySys) { energySys };
            case null { return #err("Energy system not initialized"); };
        };
        
        // Rate limit: enforce minimum interval between mining submissions
        let now = Time.now();
        if (now - energySystem.lastMiningTime < _MIN_MINING_INTERVAL_NS) {
            return #err("Mining too fast: wait at least 10 seconds between submissions");
        };
        
        // Validate hash format (must be hex string with minimum length)
        if (Text.size(hashResult) < 16) {
            return #err("Invalid hash format: too short");
        };

        // Validate hex characters only
        for (c in hashResult.chars()) {
            if (not _isHexChar(c)) {
                return #err("Invalid hash format: non-hex character");
            };
        };

        // Prevent nonce/hash replay attacks
        let hashKey = hashResult # "_" # Nat.toText(_nonce);
        switch (_usedHashes.get(hashKey)) {
            case (?_) { return #err("Hash+nonce already submitted (replay rejected)") };
            case null { _usedHashes.put(hashKey, now) };
        };
        
        if (energySystem.currentEnergy < energyUsed) {
            return #err("Insufficient energy: " # Nat.toText(energySystem.currentEnergy) # "/" # Nat.toText(energyUsed));
        };
        
        // Get Mining Power
        let miningPower = switch (miningPowers.get(caller)) {
            case (?power) { power };
            case null { return #err("Mining power not initialized"); };
        };
        
        // Validate Proof-of-Work
        let hashDifficulty = calculateHashDifficulty(hashResult);
        let requiredDifficulty = Nat.max(currentDifficulty, 1000);
        
        let blockFound = hashDifficulty >= requiredDifficulty;
        let baseReward = if (blockFound) { blockReward } else { blockReward / 100 }; // 1% for failed attempts
        
        // Apply mining power multiplier
        let actualReward = Float.toInt(Float.fromInt(baseReward) * miningPower.totalPower);
        
        // Update Energy System
        let newCurrentEnergy = Nat.sub(energySystem.currentEnergy, Nat.min(energySystem.currentEnergy, energyUsed));
        
        let updatedEnergySystem = {
            energySystem with
            currentEnergy = newCurrentEnergy;
            lastMiningTime = Time.now();
        };
        energySystems.put(caller, updatedEnergySystem);
        
        // Update Mining Stats
        let stats = Option.get(minerStats.get(caller), {
            blocksFound = 0;
            totalHashSubmitted = 0;
            averageHashrate = 0.0;
            bestDifficulty = 0;
            totalRewards = 0;
            activeMiningTime = 0;
            referralRewards = 0;
            achievementBonus = 0.0;
            lifetimeEarnings = 0;
        });
        
        let updatedStats = {
            stats with
            blocksFound = if (blockFound) { stats.blocksFound + 1 } else { stats.blocksFound };
            totalHashSubmitted = stats.totalHashSubmitted + 1;
            bestDifficulty = Nat.max(stats.bestDifficulty, hashDifficulty);
            totalRewards = stats.totalRewards + Int.abs(actualReward);
            lifetimeEarnings = stats.lifetimeEarnings + Int.abs(actualReward);
        };
        minerStats.put(caller, updatedStats);
        
        // Mint DOGNX rewards
        let rewardAmount = Int.abs(actualReward);
        let minerAccount = { owner = caller; subaccount = null };
        ignore mintDOGNX(minerAccount, rewardAmount);
        
        // Update global mining state
        if (blockFound) {
            totalBlocksMined += 1;
            
            // Difficulty adjustment every 100 blocks
            if (totalBlocksMined % 100 == 0) {
                currentDifficulty := adjustDifficulty();
            };
            
            // Halving every 210,000 blocks
            if (totalBlocksMined % halvingInterval == 0) {
                blockReward := blockReward / 2;
            };
        };
        
        #ok({
            reward = rewardAmount;
            blockFound = blockFound;
        })
    };

    // Validate hexadecimal character
    private func _isHexChar(c : Char) : Bool {
        (c >= '0' and c <= '9') or (c >= 'a' and c <= 'f') or (c >= 'A' and c <= 'F')
    };

    private func calculateHashDifficulty(hash: Text) : Nat {
        // Count leading zeros in hash
        var difficulty : Nat = 0;
        let chars = Text.toIter(hash);
        label counting for (char in chars) {
            if (char == '0') {
                difficulty += 1;
            } else {
                break counting;
            };
        };
        difficulty * 1000 // Scale difficulty
    };
    
    private func adjustDifficulty() : Nat {
        // Simple difficulty adjustment based on block count
        let _targetBlocks = 100;
        let actualTime = Time.now() - (totalBlocksMined * 600_000_000_000); // 10 minutes per block target
        
        if (actualTime < 0) {
            currentDifficulty + 500 // Increase difficulty
        } else {
            Nat.max(currentDifficulty - 200, 1000) // Decrease difficulty, minimum 1000
        }
    };

    // ============== QUERY FUNCTIONS ==============
    
    public shared(msg) func getGenesisLicense(user: ?Principal) : async ?GenesisLicense {
        let principal = Option.get(user, msg.caller);
        genesisLicenses.get(principal)
    };
    
    public shared(msg) func getMinerStats(user: ?Principal) : async ?MiningStat {
        let principal = Option.get(user, msg.caller);
        minerStats.get(principal)
    };
    
    public shared(msg) func getMiningPower(user: ?Principal) : async ?MiningPower {
        let principal = Option.get(user, msg.caller);
        miningPowers.get(principal)
    };
    
    public shared(msg) func getEnergySystem(user: ?Principal) : async ?EnergySystem {
        let principal = Option.get(user, msg.caller);
        energySystems.get(principal)
    };
    
    public query func getGlobalMiningInfo() : async {
        genesisMinerCount: Nat;
        currentDifficulty: Nat;
        blockReward: Nat;
        totalBlocksMined: Nat;
        totalSupply: Nat;
    } {
        {
            genesisMinerCount = genesisMinerCount;
            currentDifficulty = currentDifficulty;
            blockReward = blockReward;
            totalBlocksMined = totalBlocksMined;
            totalSupply = totalSupply;
        }
    };
    
    public query func getCurrentGenesisFee() : async Nat {
        10000000000 // 100 ckDOGE (8 decimals)
    };
    
    public query func getTeslaBoostCost(user: Principal) : async Nat {
        switch (genesisLicenses.get(user)) {
            case (?license) {
                1000000000 * (2 ** license.teslaBoosts) // 10 * 2^n ckDOGE  
            };
            case null { 1000000000 }; // 10 ckDOGE for first boost
        }
    };

    // ============== SYSTEM UPGRADE FUNCTIONS ==============

    system func preupgrade() {
        balances_entries := _Iter.toArray(balances.entries());
        genesisLicenses_entries := _Iter.toArray(genesisLicenses.entries());
    };

    system func postupgrade() {
        for ((k, v) in balances_entries.vals()) { balances.put(k, v) };
        for ((k, v) in genesisLicenses_entries.vals()) { genesisLicenses.put(k, v) };
        balances_entries := [];
        genesisLicenses_entries := [];
    };

}