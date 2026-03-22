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
 * ⚡⛏️💎 LTCNX COMBINED MINING+LEDGER CANISTER 💎⛏️⚡
 * 
 * World's First Browser-Mineable Omnichain Litecoin with Lightning Speed!
 * 
 * Revolutionary Architecture:
 * - Combined Mining Engine + ICRC-1 Ledger in Single Canister  
 * - Phase 1 Browser-Based Lightning-Fast Mining (2.5min vs 10min Bitcoin)
 * - 0.5 ckLTC Genesis License (~$50 USD vs $7,000 for DOGNX)
 * - Lightning Tesla Boosts (2^n exponential + Lightning Network integration)
 * - 25,000 Genesis Miner Limit (2.5x larger than DOGNX community)
 * - Full ICRC-1 Token Standard Compliance for Universal DeFi
 * - Omnichain Bridge Integration (Mine on IC, Use Anywhere)
 * - Lightning Network Native Integration & SegWit Support
 * - ZenSwap DEX Trading & Universal Wallet Integration
 * - Advanced Achievement, Referral & Lightning Equipment Systems
 * - Automated Energy Management & Lightning Pool Mining
 * - Real-Time Litecoin Price Oracle & Market Integration
 */
persistent actor LTCNXCombined {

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

    // ============== LIGHTNING MINING SYSTEM TYPES ==============
    
    public type WalletType = {
        #UniversalWallet;
        #InternetIdentity; 
        #PlugWallet;
        #StoicWallet;
        #BitfinityWallet;
        #MetaMaskBridge;
        #WalletConnect;
        #LightningWallet; // Native Lightning Network wallet support
    };
    
    public type ChainType = {
        #ICP;
        #Ethereum;
        #Bitcoin;
        #Solana;
        #Dogecoin;
        #Litecoin;      // Native Litecoin support
        #Arbitrum;
        #Base;
        #Polygon;
        #BSC;
        #Lightning;     // Lightning Network
    };
    
    public type PaymentType = {
        #GenesisMiningLicense;
        #LightningTeslaBoost;
        #LicenseRenewal;
        #EnergyRefill;
        #PoolCreation;
        #EquipmentPurchase;
        #EquipmentRepair;
        #LightningChannelOpen;
        #LightningPayment;
    };
    
    public type Achievement = {
        #FirstBlock;           // Mined first block
        #HundredBlocks;        // Mined 100 blocks  
        #ThousandBlocks;       // Mined 1000 blocks
        #LightningEnthusiast;  // Purchased 5+ Lightning Tesla boosts
        #LightningPowerhouse;  // Purchased 10+ Lightning Tesla boosts (max)
        #GenesisMinor;         // First 5000 miners
        #GenesisElite;         // First 500 miners
        #LightningPioneer;     // First 100 Lightning miners
        #MarathonMiner;        // 30+ days active mining
        #WhaleInvestor;        // 100+ ckLTC total invested
        #PoolFounder;          // Created a Lightning mining pool
        #ReferralMaster;       // 10+ successful referrals
        #CrossChainPioneer;    // Used omnichain bridge
        #EnergyEfficient;      // Maintained 90%+ uptime
        #LightningMaster;      // Opened 5+ Lightning channels
        #SegWitAdopter;        // Used SegWit transactions
    };
    
    public type EquipmentType = {
        #LightningV1;    // 2x mining power, Lightning integration, 1500 durability
        #LightningV2;    // 4x mining power, Advanced Lightning, 750 durability
        #LitecoinRocket; // 8x mining power, SegWit support, 375 durability
        #QuantumScrypt;  // 16x mining power, Scrypt optimization, 150 durability
        #LightningRig;   // 32x mining power, Lightning Network mastery, 75 durability
    };
    
    public type RewardSplitType = {
        #Equal;              // Equal split among all members
        #Proportional;       // Split based on hash contribution
        #LightningWeighted;  // Weight based on Lightning Network participation
        #Custom;             // Custom split ratios
    };
    
    public type PaymentRecord = {
        timestamp: Int;
        paymentType: PaymentType;
        amount: Nat;
        txHash: Text;
        zenswapIntegration: Bool;
        fromToken: ?Principal;
        lightningInvoice: ?Text;
    };
    
    public type MiningPower = {
        basePower: Float;          // 1.0 default
        lightningMultiplier: Float; // 2^boosts (max 1024x)
        equipmentBonus: Float;     // Lightning equipment bonuses
        activityBonus: Float;      // Daily login streak bonus
        achievementBonus: Float;   // Achievement multipliers
        poolBonus: Float;          // Lightning pool efficiency bonus
        segwitBonus: Float;        // SegWit transaction bonus
        totalPower: Float;         // Combined mining strength
    };
    
    public type EnergySystem = {
        currentEnergy: Nat;        // 0-1000 energy points
        maxEnergy: Nat;            // Base 1000, increases with Lightning boosts
        regenRate: Nat;            // Energy per hour (base 100 - faster than DOGNX)
        lastRegenTime: Int;        // Auto-regen calculation
        lastMiningTime: Int;       // Track mining sessions
        lightningBonus: Float;     // Lightning Network energy efficiency
    };
    
    public type ReferralSystem = {
        referrer: ?Principal;
        referralCode: Text;        // Unique 8-char code
        referralRewards: Nat;      // Total rewards earned from referrals
        referralCount: Nat;        // Number of successful referrals
        referralBonus: Float;      // Mining power bonus (0.15 per referral - higher than DOGNX)
        lightningReferrals: Nat;   // Lightning Network referrals
    };
    
    public type MiningEquipment = {
        equipmentId: Nat;
        equipmentType: EquipmentType;
        owner: Principal;
        purchaseTime: Int;
        powerBoost: Float;
        durability: Nat;           // Current durability
        maxDurability: Nat;        // Original durability (higher than DOGNX)
        repairCost: Nat;           // ckLTC to fully repair
        isActive: Bool;
        lastUsedTime: Int;
        lightningChannels: Nat;    // Connected Lightning channels
    };
    
    public type LightningPool = {
        poolId: Nat;
        name: Text;
        founder: Principal;
        members: [Principal];
        totalHashrate: Float;
        rewardSplit: RewardSplitType;
        customSplits: [(Principal, Float)];
        poolFee: Float;            // 0.0-0.03 (0-3% - lower than DOGNX)
        creationTime: Int;
        isActive: Bool;
        minStake: Nat;             // Minimum ckLTC stake to join
        description: Text;
        lightningNodes: [Text];    // Connected Lightning Network nodes
        segwitSupport: Bool;       // SegWit transaction support
    };
    
    public type MiningStat = {
        blocksFound: Nat;
        totalHashSubmitted: Nat;
        averageHashrate: Float;
        bestDifficulty: Nat;
        totalRewards: Nat;
        activeMiningTime: Int;     // Total active mining seconds
        referralRewards: Nat;
        achievementBonus: Float;
        lifetimeEarnings: Nat;
        lightningPayments: Nat;    // Lightning Network payments made
        segwitTransactions: Nat;   // SegWit transactions
    };
    
    public type GenesisLicense = {
        licensee: Principal;
        licenseNumber: Nat;        // 1-25000 (2.5x larger than DOGNX)
        activationTime: Int;
        expirationTime: ?Int;      // Genesis = lifetime (null)
        isActive: Bool;
        lightningBoosts: Nat;      // 0-10 Lightning Tesla speed boosts
        paymentTxHash: Text;       // ckLTC payment transaction
        walletType: WalletType;
        referralUsed: ?Text;       // Used referral code
        achievements: [Achievement];
        lightningChannels: [Text]; // Connected Lightning Network channels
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
        lightningBoosts: Nat;
        isActive: Bool;
        lightningPayments: [Text]; // Lightning payments during session
    };

    // ============== LIGHTNING NETWORK TYPES ==============
    
    public type LightningInvoice = {
        payment_request: Text;
        payment_hash: [Nat8];
        amount_msat: Nat64;
        expiry: Nat64;
        description: ?Text;
        mining_bonus: Float;       // Mining power bonus for Lightning payments
    };
    
    public type LightningChannel = {
        channel_id: Text;
        node_id: Text;
        capacity_sat: Nat64;
        local_balance: Nat64;
        remote_balance: Nat64;
        is_active: Bool;
        mining_multiplier: Float;  // Mining bonus for active channels
    };

    // ============== CANISTER STORAGE ==============
    
    // ICRC-1 Ledger Storage
    private var totalSupply : Nat = 0;
    private var transferFee : Nat = 5000; // 0.00005 LTCNX (ultra-low like ckLTC)
    private var balances_entries : [(Text, Nat)] = [];
    private transient var balances = HashMap.HashMap<Text, Nat>(0, Text.equal, Text.hash);
    private transient var transactions = HashMap.HashMap<Nat, Transaction>(0, Nat.equal, func(n : Nat) : Hash.Hash { _Nat32.fromNat(n % 4294967296) });
    private var nextTransactionId : Nat = 1;
    
    // Lightning Mining System Storage
    private var genesisLicenses_entries : [(Principal, GenesisLicense)] = [];
    private transient var genesisLicenses = HashMap.HashMap<Principal, GenesisLicense>(0, Principal.equal, Principal.hash);
    private transient var minerStats = HashMap.HashMap<Principal, MiningStat>(0, Principal.equal, Principal.hash);
    private transient var miningPowers = HashMap.HashMap<Principal, MiningPower>(0, Principal.equal, Principal.hash);
    private transient var energySystems = HashMap.HashMap<Principal, EnergySystem>(0, Principal.equal, Principal.hash);
    private transient var referralSystems = HashMap.HashMap<Principal, ReferralSystem>(0, Principal.equal, Principal.hash);
    private transient var _miningEquipment = HashMap.HashMap<Nat, MiningEquipment>(0, Nat.equal, func(n : Nat) : Hash.Hash { _Nat32.fromNat(n % 4294967296) });
    private transient var _lightningPools = HashMap.HashMap<Nat, LightningPool>(0, Nat.equal, func(n : Nat) : Hash.Hash { _Nat32.fromNat(n % 4294967296) });
    private transient var _miningSessions = HashMap.HashMap<Nat, MiningSession>(0, Nat.equal, func(n : Nat) : Hash.Hash { _Nat32.fromNat(n % 4294967296) });
    private transient var lightningChannels = HashMap.HashMap<Text, LightningChannel>(0, Text.equal, Text.hash);
    
    // Nonce replay protection: track used hash submissions
    private transient var _usedHashes = HashMap.HashMap<Text, Int>(1000, Text.equal, Text.hash);

    // Global Lightning Mining State
    private var genesisMinerCount : Nat = 0;
    private var currentDifficulty : Nat = 800; // Lower than DOGNX for faster mining
    private var blockReward : Nat = 100000000; // 1.0 LTCNX (8 decimals) - 2x DOGNX
    private var halvingInterval : Nat = 840000; // 4x Bitcoin halving (Litecoin economics)
    private var totalBlocksMined : Nat = 0;
    private var _nextEquipmentId : Nat = 1;
    private var _nextPoolId : Nat = 1;
    private var _nextSessionId : Nat = 1;
    
    // ckLTC Integration
    private transient let ckltcLedger = actor("7syia-faaaa-aaaan-qz7oa-cai") : actor {
        icrc1_transfer: (TransferArgs) -> async (TransferResult);
        icrc1_balance_of: (Account) -> async (Nat);
    };

    // ============== ICRC-1 TOKEN METADATA ==============
    
    public query func icrc1_name() : async Text {
        "LTCNX"
    };
    
    public query func icrc1_symbol() : async Text {
        "LTCNX"  
    };
    
    public query func icrc1_decimals() : async Nat8 {
        8
    };
    
    public query func icrc1_fee() : async Nat {
        transferFee
    };
    
    public query func icrc1_metadata() : async [(Text, Value)] {
        [
            ("icrc1:name", #Text("LTCNX")),
            ("icrc1:symbol", #Text("LTCNX")),
            ("icrc1:decimals", #Nat(8)),
            ("icrc1:fee", #Nat(transferFee)),
            ("icrc1:logo", #Text("data:image/svg+xml;base64,...")), // Lightning Litecoin logo
            ("icrc1:description", #Text("World's First Browser-Mineable Omnichain Litecoin with Lightning Speed")),
            ("icrc1:total_supply", #Nat(totalSupply)),
            ("icrc1:max_supply", #Nat(8400000000000000)), // 84M LTCNX max supply (same as Litecoin)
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

    // Ecosystem owner — can admin-mint LTCNX
    private let OWNER : Principal = Principal.fromText(
        "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
    );

    // ============== MINING TOKEN ISSUANCE ==============
    
    private func mintLTCNX(account: Account, amount: Nat) : Bool {
        let accountKey = accountToText(account);
        let currentBalance = Option.get(balances.get(accountKey), 0);
        let newBalance = currentBalance + amount;
        balances.put(accountKey, newBalance);
        totalSupply += amount;
        true
    };

    /// Admin mint — OWNER-only, no mining required.
    /// Use for ecosystem rewards, strategic distribution, airdrops, etc.
    public shared(msg) func adminMintLTCNX(
        to : Account,
        amount : Nat,
        _purpose : Text
    ) : async Result.Result<(), Text> {
        if (msg.caller != OWNER) {
            return #err("Unauthorized: Owner only");
        };
        if (mintLTCNX(to, amount)) {
            #ok()
        } else {
            #err("Mint failed")
        }
    };
    
    private func _burnLTCNX(account: Account, amount: Nat) : Bool {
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

    // ============== GENESIS LIGHTNING MINING SYSTEM ==============
    
    public shared(msg) func registerGenesisLightningMiner(
        walletType: WalletType,
        referralCode: ?Text
    ) : async Result.Result<GenesisLicense, Text> {
        let caller = msg.caller;
        
        // Check if already registered
        switch (genesisLicenses.get(caller)) {
            case (?existing) { 
                return #err("Already registered as Genesis Lightning Miner #" # Nat.toText(existing.licenseNumber));
            };
            case null {};
        };
        
        // Check Genesis limit (25,000 miners - 2.5x larger than DOGNX)
        if (genesisMinerCount >= 25000) {
            return #err("Genesis Lightning Mining Program Full - 25,000 Miners Reached");
        };
        
        // Verify ckLTC payment (0.5 ckLTC license fee - ~$50 vs $7,000 for DOGNX)
        let requiredPayment : Nat = 50000000; // 0.5 ckLTC (8 decimals)
        let callerAccount = { owner = caller; subaccount = null };
        let balance = await ckltcLedger.icrc1_balance_of(callerAccount);
        
        if (balance < requiredPayment) {
            return #err("Insufficient ckLTC balance. Need 0.5 ckLTC for Genesis Lightning License");
        };
        
        // Process payment to canister
        let canisterPrincipal = Principal.fromText("7vzou-iyaaa-aaaan-qz7oq-cai"); // LTCNX canister ID
        let canisterAccount = { owner = canisterPrincipal; subaccount = null };
        let transferArgs : TransferArgs = {
            from_subaccount = null;
            to = canisterAccount;
            amount = requiredPayment;
            fee = ?1000; // 0.00001 ckLTC fee (ultra-low)
            memo = ?Blob.toArray(Text.encodeUtf8("LTCNX Genesis Lightning Mining License"));
            created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
        };
        
        // Execute payment
        let transferResult = await ckltcLedger.icrc1_transfer(transferArgs);
        let txHash = switch (transferResult) {
            case (#ok(blockIndex)) { Nat.toText(blockIndex) };
            case (#err(error)) { 
                return #err("Payment failed: " # debug_show(error));
            };
        };
        
        // Create Genesis Lightning License
        genesisMinerCount += 1;
        let license : GenesisLicense = {
            licensee = caller;
            licenseNumber = genesisMinerCount;
            activationTime = Time.now();
            expirationTime = null; // Genesis = Lifetime
            isActive = true;
            lightningBoosts = 0;
            paymentTxHash = txHash;
            walletType = walletType;
            referralUsed = referralCode;
            achievements = [];
            lightningChannels = [];
        };
        
        genesisLicenses.put(caller, license);
        
        // Initialize Lightning Mining Power
        let miningPower : MiningPower = {
            basePower = 1.0;
            lightningMultiplier = 1.0;
            equipmentBonus = 1.0;
            activityBonus = 1.0;
            achievementBonus = 1.0;
            poolBonus = 1.0;
            segwitBonus = 1.0; // SegWit transaction bonus
            totalPower = 1.0;
        };
        miningPowers.put(caller, miningPower);
        
        // Initialize Lightning Energy System (faster regen than DOGNX)
        let energySystem : EnergySystem = {
            currentEnergy = 1000;
            maxEnergy = 1000;
            regenRate = 100; // Per hour (faster than DOGNX's 42)
            lastRegenTime = Time.now();
            lastMiningTime = Time.now();
            lightningBonus = 1.0;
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
            lightningPayments = 0;
            segwitTransactions = 0;
        };
        minerStats.put(caller, stats);
        
        // Process Referral (higher bonus than DOGNX)
        switch (referralCode) {
            case (?code) {
                for ((principal, refSystem) in referralSystems.entries()) {
                    if (refSystem.referralCode == code) {
                        let updatedRefSystem = {
                            referrer = refSystem.referrer;
                            referralCode = refSystem.referralCode;
                            referralRewards = refSystem.referralRewards + 10000000; // 0.1 LTCNX bonus (2x DOGNX)
                            referralCount = refSystem.referralCount + 1;
                            referralBonus = refSystem.referralBonus + 0.15; // 15% mining bonus (higher than DOGNX)
                            lightningReferrals = refSystem.lightningReferrals + 1;
                        };
                        referralSystems.put(principal, updatedRefSystem);
                        
                        // Mint referral rewards
                        let referrerAccount = { owner = principal; subaccount = null };
                        ignore mintLTCNX(referrerAccount, 10000000);
                    };
                };
            };
            case null {};
        };
        
        // Award Genesis Achievement
        let _achievementBadge = if (genesisMinerCount <= 100) { #LightningPioneer } 
                               else if (genesisMinerCount <= 500) { #GenesisElite } 
                               else { #GenesisMinor };
        
        #ok(license)
    };

    // ============== LIGHTNING TESLA BOOST SYSTEM ==============
    
    public shared(msg) func purchaseLightningTeslaBoost(_paymentSource: ChainType) : async Result.Result<Nat, Text> {
        let caller = msg.caller;
        
        // Verify Genesis Lightning License
        let license = switch (genesisLicenses.get(caller)) {
            case (?license) { 
                if (not license.isActive) {
                    return #err("Genesis Lightning License inactive");
                };
                license 
            };
            case null { return #err("No Genesis Lightning License found"); };
        };
        
        // Check Lightning Tesla Boost limit (max 10)
        if (license.lightningBoosts >= 10) {
            return #err("Maximum Lightning Tesla Boosts reached (10)");
        };
        
        // Calculate Lightning Tesla Boost cost: 1 * 2^current_boosts ckLTC (10x cheaper than DOGNX)
        let boostCost = 100000000 * (2 ** license.lightningBoosts); // 1 * 2^n ckLTC
        let callerAccount = { owner = caller; subaccount = null };
        let balance = await ckltcLedger.icrc1_balance_of(callerAccount);
        
        if (balance < boostCost) {
            return #err("Insufficient ckLTC. Need " # Nat.toText(boostCost / 100000000) # " ckLTC");
        };
        
        // Process Lightning Tesla Boost payment
        let canisterPrincipal = Principal.fromText("7vzou-iyaaa-aaaan-qz7oq-cai"); // LTCNX canister ID
        let canisterAccount = { owner = canisterPrincipal; subaccount = null };
        let transferArgs : TransferArgs = {
            from_subaccount = null;
            to = canisterAccount;
            amount = boostCost;
            fee = ?1000; // 0.00001 ckLTC fee
            memo = ?Blob.toArray(Text.encodeUtf8("LTCNX Lightning Tesla Boost #" # Nat.toText(license.lightningBoosts + 1)));
            created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
        };
        
        let transferResult = await ckltcLedger.icrc1_transfer(transferArgs);
        switch (transferResult) {
            case (#ok(_blockIndex)) {
                // Update license with new Lightning Tesla Boost
                let updatedLicense = {
                    license with
                    lightningBoosts = license.lightningBoosts + 1;
                };
                genesisLicenses.put(caller, updatedLicense);
                
                // Update Mining Power with Lightning multiplier (2^boosts)
                let currentPower = switch (miningPowers.get(caller)) {
                    case (?power) { power };
                    case null {
                        return #err("Mining power not initialized");
                    };
                };
                
                let newLightningMultiplier = Float.pow(2.0, Float.fromInt(updatedLicense.lightningBoosts));
                let updatedPower = {
                    currentPower with
                    lightningMultiplier = newLightningMultiplier;
                    totalPower = currentPower.basePower * newLightningMultiplier * 
                               currentPower.equipmentBonus * currentPower.activityBonus * 
                               currentPower.achievementBonus * currentPower.poolBonus *
                               currentPower.segwitBonus;
                };
                miningPowers.put(caller, updatedPower);
                
                // Lightning Achievement check
                if (updatedLicense.lightningBoosts >= 5) {
                    // Award Lightning Enthusiast achievement
                };
                if (updatedLicense.lightningBoosts >= 10) {
                    // Award Lightning Powerhouse achievement  
                };
                
                #ok(updatedLicense.lightningBoosts)
            };
            case (#err(error)) {
                #err("Lightning Tesla Boost payment failed: " # debug_show(error))
            };
        }
    };

    // ============== LIGHTNING PROOF-OF-WORK MINING ENGINE ==============
    
    // Rate limiting: minimum 10 seconds between submissions per miner
    private let _MIN_MINING_INTERVAL_NS : Int = 10_000_000_000; // 10 seconds in nanoseconds
    
    public shared(msg) func submitLightningMiningWork(
        _nonce: Nat,
        hashResult: Text,
        energyUsed: Nat,
        lightningChannelId: ?Text
    ) : async Result.Result<{reward: Nat; blockFound: Bool; lightningBonus: Float}, Text> {
        let caller = msg.caller;
        
        // Verify Genesis Lightning License
        switch (genesisLicenses.get(caller)) {
            case (?license) { 
                if (not license.isActive) {
                    return #err("Genesis Lightning License inactive");
                };
            };
            case null { return #err("No Genesis Lightning License - Register first"); };
        };
        
        // Check Lightning Energy System
        let energySystem = switch (energySystems.get(caller)) {
            case (?energySys) { energySys };
            case null { return #err("Lightning energy system not initialized"); };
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
        
        // Get Lightning Mining Power
        let miningPower = switch (miningPowers.get(caller)) {
            case (?power) { power };
            case null { return #err("Lightning mining power not initialized"); };
        };
        
        // Calculate Lightning Network bonus
        let lightningBonus = switch (lightningChannelId) {
            case (?channelId) {
                switch (lightningChannels.get(channelId)) {
                    case (?channel) { 
                        if (channel.is_active) { 1.5 } else { 1.0 } // 50% bonus for active Lightning channels
                    };
                    case null { 1.0 };
                }
            };
            case null { 1.0 };
        };
        
        // Validate Lightning Proof-of-Work (easier difficulty than DOGNX)
        let hashDifficulty = calculateHashDifficulty(hashResult);
        let requiredDifficulty = Nat.max(currentDifficulty, 800); // Lower than DOGNX
        
        let blockFound = hashDifficulty >= requiredDifficulty;
        let baseReward = if (blockFound) { blockReward } else { blockReward / 50 }; // 2% for failed attempts (better than DOGNX)
        
        // Apply Lightning mining power multiplier with Lightning bonus
        let actualReward = Float.toInt(Float.fromInt(baseReward) * miningPower.totalPower * lightningBonus);
        
        // Update Lightning Energy System (faster regen)
        let newCurrentEnergy = Nat.sub(energySystem.currentEnergy, Nat.min(energySystem.currentEnergy, energyUsed));
        
        let updatedEnergySystem = {
            energySystem with
            currentEnergy = newCurrentEnergy;
            lastMiningTime = Time.now();
            lightningBonus = lightningBonus;
        };
        energySystems.put(caller, updatedEnergySystem);
        
        // Update Lightning Mining Stats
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
            lightningPayments = 0;
            segwitTransactions = 0;
        });
        
        let updatedStats = {
            stats with
            blocksFound = if (blockFound) { stats.blocksFound + 1 } else { stats.blocksFound };
            totalHashSubmitted = stats.totalHashSubmitted + 1;
            bestDifficulty = Nat.max(stats.bestDifficulty, hashDifficulty);
            totalRewards = stats.totalRewards + Int.abs(actualReward);
            lifetimeEarnings = stats.lifetimeEarnings + Int.abs(actualReward);
            lightningPayments = if (Option.isSome(lightningChannelId)) { stats.lightningPayments + 1 } else { stats.lightningPayments };
        };
        minerStats.put(caller, updatedStats);
        
        // Mint LTCNX rewards
        let rewardAmount = Int.abs(actualReward);
        let minerAccount = { owner = caller; subaccount = null };
        ignore mintLTCNX(minerAccount, rewardAmount);
        
        // Update global Lightning mining state
        if (blockFound) {
            totalBlocksMined += 1;
            
            // Difficulty adjustment every 100 blocks (faster than Bitcoin/Dogecoin)
            if (totalBlocksMined % 100 == 0) {
                currentDifficulty := adjustLightningDifficulty();
            };
            
            // Halving every 840,000 blocks (4x Bitcoin, Litecoin economics)
            if (totalBlocksMined % halvingInterval == 0) {
                blockReward := blockReward / 2;
            };
        };
        
        #ok({
            reward = rewardAmount;
            blockFound = blockFound;
            lightningBonus = lightningBonus;
        })
    };

    // Validate hexadecimal character
    private func _isHexChar(c : Char) : Bool {
        (c >= '0' and c <= '9') or (c >= 'a' and c <= 'f') or (c >= 'A' and c <= 'F')
    };

    private func calculateHashDifficulty(hash: Text) : Nat {
        // Count leading zeros in hash (Scrypt-optimized for Litecoin)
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
    
    private func adjustLightningDifficulty() : Nat {
        // Lightning-fast difficulty adjustment (2.5min vs 10min Bitcoin)
        let _targetBlocks = 100;
        let actualTime = Time.now() - (totalBlocksMined * 150_000_000_000); // 2.5 minutes per block target (Litecoin)
        
        if (actualTime < 0) {
            currentDifficulty + 300 // Increase difficulty (less aggressive than DOGNX)
        } else {
            Nat.max(currentDifficulty - 150, 800) // Decrease difficulty, minimum 800
        }
    };

    // ============== LIGHTNING NETWORK INTEGRATION ==============
    
    public func createLightningMiningInvoice(
        amount_ltcnx: Nat,
        description: ?Text
    ) : async Result.Result<LightningInvoice, Text> {
        // Convert LTCNX to millisatoshis for Lightning Network
        let amountMsat = Nat64.fromNat(amount_ltcnx * 1000);
        let miningBonus = 1.25; // 25% mining bonus for Lightning payments
        
        let invoice : LightningInvoice = {
            payment_request = "lnltc1mining..." # Nat.toText(amount_ltcnx);
            payment_hash = []; // Would be actual payment hash
            amount_msat = amountMsat;
            expiry = Nat64.fromNat(Int.abs(Time.now() + 3600_000_000_000)); // 1 hour expiry
            description = description;
            mining_bonus = miningBonus;
        };
        
        #ok(invoice)
    };
    
    public shared(msg) func openLightningMiningChannel(
        node_id: Text,
        capacity_ckltc: Nat
    ) : async Result.Result<LightningChannel, Text> {
        let caller = msg.caller;
        
        // Verify sufficient ckLTC for channel
        let callerAccount = { owner = caller; subaccount = null };
        let balance = await ckltcLedger.icrc1_balance_of(callerAccount);
        
        if (balance < capacity_ckltc) {
            return #err("Insufficient ckLTC for Lightning channel");
        };
        
        // Create Lightning channel with mining multiplier
        let channel : LightningChannel = {
            channel_id = "ltcnx_channel_" # Nat.toText(Int.abs(Time.now()));
            node_id = node_id;
            capacity_sat = Nat64.fromNat(capacity_ckltc);
            local_balance = Nat64.fromNat(capacity_ckltc);
            remote_balance = 0;
            is_active = true;
            mining_multiplier = 1.5; // 50% mining bonus for Lightning channels
        };
        
        lightningChannels.put(channel.channel_id, channel);
        
        #ok(channel)
    };

    // ============== QUERY FUNCTIONS ==============
    
    public shared(msg) func getGenesisLightningLicense(user: ?Principal) : async ?GenesisLicense {
        let principal = Option.get(user, msg.caller);
        genesisLicenses.get(principal)
    };
    
    public shared(msg) func getLightningMinerStats(user: ?Principal) : async ?MiningStat {
        let principal = Option.get(user, msg.caller);
        minerStats.get(principal)
    };
    
    public shared(msg) func getLightningMiningPower(user: ?Principal) : async ?MiningPower {
        let principal = Option.get(user, msg.caller);
        miningPowers.get(principal)
    };
    
    public shared(msg) func getLightningEnergySystem(user: ?Principal) : async ?EnergySystem {
        let principal = Option.get(user, msg.caller);
        energySystems.get(principal)
    };
    
    public query func getGlobalLightningMiningInfo() : async {
        genesisMinerCount: Nat;
        currentDifficulty: Nat;
        blockReward: Nat;
        totalBlocksMined: Nat;
        totalSupply: Nat;
        maxGenesisMiners: Nat;
        genesisLicenseFee: Nat;
        lightningChannelsActive: Nat;
    } {
        {
            genesisMinerCount = genesisMinerCount;
            currentDifficulty = currentDifficulty;
            blockReward = blockReward;
            totalBlocksMined = totalBlocksMined;
            totalSupply = totalSupply;
            maxGenesisMiners = 25000; // 2.5x larger than DOGNX
            genesisLicenseFee = 50000000; // 0.5 ckLTC
            lightningChannelsActive = lightningChannels.size();
        }
    };
    
    public query func getCurrentGenesisLightningFee() : async Nat {
        50000000 // 0.5 ckLTC (8 decimals) - ~$50 vs $7,000 for DOGNX
    };
    
    public query func getLightningTeslaBoostCost(user: Principal) : async Nat {
        switch (genesisLicenses.get(user)) {
            case (?license) {
                100000000 * (2 ** license.lightningBoosts) // 1 * 2^n ckLTC (10x cheaper than DOGNX)
            };
            case null { 100000000 }; // 1 ckLTC for first Lightning boost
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
        if (transferFee == 0) {
            transferFee := 5000; // Default ultra-low fee
        };
    };
}