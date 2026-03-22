// =========================================================================
// File: src/jackpot_nest/main.mo
//
// JackpotNest Security Canister - NOW WITH POLYFLOW STAKING INTEGRATION
// 
// This canister serves dual purposes:
// 1. Original: Secure vault for jackpot funds and gaming payouts
// 2. NEW: PolyFlow AI-powered multi-token staking platform
//
// PolyFlow Architecture:
// - Accept any token deposits via ZenSwap conversion to POLY
// - AI-managed trading for yield generation  
// - Return profits in original token on withdrawal
// - Revenue sharing: 70% stakers, 20% Bulls & Bears, 10% platform
// =========================================================================

import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Nat "mo:base/Nat";
import Time "mo:base/Time";
import Int "mo:base/Int";
import Debug "mo:base/Debug";
import Text "mo:base/Text";
import Map "mo:base/HashMap";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Error "mo:base/Error";

persistent actor JackpotNest {
  
  // =======================================================================
  // EXTERNAL CANISTER INTEGRATIONS
  // =======================================================================
  
  // ZenSwap integration for token conversions (like PolyFlow)
  private transient let zenSwap = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
    swapTokens: (fromToken: Text, toToken: Text, amount: Nat) -> async Result.Result<Nat, Text>;
    getTokenPrice: (fromToken: Text, toToken: Text) -> async Result.Result<Nat, Text>;
  };
  
  // =======================================================================
  // SHARED TYPE DEFINITIONS (Original + PolyFlow)
  // =======================================================================
  
  // Type definitions
  public type Account = {
    owner: Principal;
    subaccount: ?Blob;
  };

  public type TransferArgs = {
    from_subaccount: ?Blob;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  public type TransferResult = Result.Result<Nat, Text>;

  // =======================================================================
  // POLYFLOW STAKING TYPE DEFINITIONS
  // =======================================================================
  
  public type StakingPosition = {
    user: Principal;
    originalToken: Text;                    // "SUI", "AVAX", "DOGE", etc.
    originalAmount: Nat;                    // Original deposit amount
    polyEquivalent: Nat;                    // POLY tokens after conversion
    stakingStartTime: Int;                  // Unix timestamp
    lastRewardCalculation: Int;             // Last profit calculation
    totalRewards: Nat;                      // Accumulated rewards in POLY
    stakingTier: StakingTier;              // Risk profile
  };
  
  public type StakingTier = {
    #Conservative;    // Lower risk, 8-12% APY
    #Balanced;        // Medium risk, 12-18% APY  
    #Aggressive;      // Higher risk, 18-25% APY
  };

  // =======================================================================
  // EXTERNAL ACTOR REFERENCES
  // =======================================================================
  
  // Original ckBTC ledger for jackpot functionality
  private transient let ckbtcLedger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };
  
  // POLYFLOW INTEGRATION - Actor references for staking
  // POLY token ledger (our unified staking token)  
  private transient let polyLedger = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };
  
  // AI canister for yield optimization
  private transient let aiCanister = actor("sjfbb-7iaaa-aaaan-qz6hq-cai") : actor {
    calculateOptimalYield: (amount: Nat, duration: Int) -> async Nat;
  };
  
  // ZenSwap functions will be called internally (same system)
  // AI functions will be called internally (same system)

  // =======================================================================
  // CONFIGURATION & STATE VARIABLES
  // =======================================================================
  // ============== ECOSYSTEM ACCESS CONTROL ==============
  private transient let OWNER : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Treasury principal — where all fees are routed
  private var treasuryPrincipal : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Legacy alias
  private transient let profitsPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  /// OWNER-only: update treasury principal
  public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
      if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
      treasuryPrincipal := newTreasury;
      #ok()
  };

  public query func getTreasuryPrincipal() : async Principal { treasuryPrincipal };
  // Game canister principals (authorized to request jackpot status)
  // Will be set after deployment with actual canister IDs

  // State variables
  private var totalDeposits: Nat = 0;
  private var totalPayouts: Nat = 0;
  private var jackpotThreshold: Nat = 100_000_000; // 1 ckBTC (8 decimals)

  // Revenue sharing for Bulls & Bears holders (management fees)
  private var totalManagementFees: Nat = 0;
  private var totalProfitsDistributed: Nat = 0;
  private transient let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private transient let CREATOR_FEE_RATE: Nat = 5; // 5% of remaining 80% (4% of total) to creator
  private transient let MANAGEMENT_FEE_RATE: Nat = 1; // 1% management fee on deposits
  private var profitsReserve: Nat = 0;

  // =======================================================================
  // POLYFLOW STAKING STATE VARIABLES
  // =======================================================================
  
  // Staking positions storage
  private var stakingPositionsEntries: [(Principal, [StakingPosition])] = [];
  private transient var stakingPositions = Map.HashMap<Principal, [StakingPosition]>(10, Principal.equal, Principal.hash);
  
  // PolyFlow platform statistics
  private var polyflowTotalValueLocked: Nat = 0;              // Total POLY locked
  private var polyflowTotalUsersServed: Nat = 0;              // Unique staking users
  private var polyflowTotalRewardsDistributed: Nat = 0;       // Total staking rewards paid
  private var polyflowLaunchTime: Int = Time.now();           // PolyFlow start time
  private var totalPolyStaked: Nat = 0;                       // Total POLY staked across all positions
  private var totalPolyRewards: Nat = 0;                      // Total rewards accumulated
  private var polyFlowUsers: Nat = 0;                         // Number of unique PolyFlow users
  
  // PolyFlow revenue sharing configuration
  private transient let POLYFLOW_STAKER_SHARE: Nat = 95;                      // 95% to stakers - MAXIMUM STAKER FOCUS!
  private transient let POLYFLOW_BULLS_BEARS_SHARE: Nat = 1;                  // 1% minimal to Bulls & Bears holders  
  private transient let POLYFLOW_PLATFORM_SHARE: Nat = 4;                     // 4% platform development
  
  // PolyFlow risk management parameters
  private transient let MAX_POSITION_SIZE: Nat = 10_000_000_000_000;          // Max 100,000 POLY per position
  private transient let MIN_STAKE_DURATION: Int = 24 * 60 * 60 * 1000;       // 24 hours minimum
  private var polyflowEmergencyPause: Bool = false;          // Emergency pause switch

  // =======================================================================
  // POLYFLOW UPGRADE HOOKS
  // =======================================================================
  
  system func preupgrade() {
    stakingPositionsEntries := Iter.toArray(stakingPositions.entries());
  };
  
  system func postupgrade() {
    stakingPositions := Map.fromIter<Principal, [StakingPosition]>(
      stakingPositionsEntries.vals(), 
      stakingPositionsEntries.size(), 
      Principal.equal, 
      Principal.hash
    );
    stakingPositionsEntries := [];
  };

  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeManagementFees(feeAmount: Nat) : async Result.Result<(), Text> {
    // Safe arithmetic with bounds checking to prevent trap
    if (feeAmount == 0) { return #err("No fee amount to distribute"); };
    
    let profitShare = (feeAmount * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    // Safe calculation for creator fee with bounds checking to prevent trap
    let remainingShare = if (REVENUE_SHARE_RATE <= 100) { 
      Int.abs(100 - REVENUE_SHARE_RATE) // Use Int.abs to prevent negative trap
    } else { 0 };
    let creatorFee = (feeAmount * CREATOR_FEE_RATE * remainingShare) / 10000; // 5% of remaining 80%
    
    try {
      // Transfer 20% of management fees to treasury in ckBTC
      let transferResult = await ckbtcLedger.icrc1_transfer({
        from_subaccount = null;
        to = { owner = treasuryPrincipal; subaccount = null };
        amount = profitShare;
        fee = null;
        memo = ?Text.encodeUtf8("JackpotNest Bulls&Bears Management Fee Share");
        created_at_time = null;
      });
      
      // Transfer creator fee to treasury
      let creatorTransferResult = await ckbtcLedger.icrc1_transfer({
        from_subaccount = null;
        to = { owner = treasuryPrincipal; subaccount = null };
        amount = creatorFee;
        fee = null;
        memo = ?Text.encodeUtf8("JackpotNest Creator Fee");
        created_at_time = null;
      });
      
      switch (transferResult, creatorTransferResult) {
        case (#ok(txId), #ok(_)) {
          // Log successful fee distribution for compliance and analytics  
          Debug.print("💰 Management Fee Distribution - TxID: " # Nat.toText(txId) # ", Profit Share: " # Nat.toText(profitShare) # ", Fee Amount: " # Nat.toText(feeAmount));
          
          // Update tracking after successful transfers
          totalProfitsDistributed += profitShare;
          totalManagementFees += feeAmount;
          #ok()
        };
        case (_, _) {
          // If either transfer fails, fall back to tracking
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalManagementFees += feeAmount;
          #err("One or more transfers failed but revenue tracked")
        };
      };
    } catch (error) {
      // Log error for debugging and monitoring, then fall back to tracking
      Debug.print("🚨 Management Fee Distribution Error: " # Error.message(error));
      
      // If any error occurs, fall back to tracking
      profitsReserve += profitShare;
      totalProfitsDistributed += profitShare;
      totalManagementFees += feeAmount;
      #err("Transfer error but revenue tracked")
    };
  };

  // Deposit funds into the jackpot nest
  public shared(msg) func deposit(amount: Nat): async Result.Result<Nat, Text> {
    let caller = msg.caller;
    
    // Log deposit attempt for analytics and compliance
    Debug.print("💰 Deposit Attempt - User: " # Principal.toText(caller) # ", Amount: " # Nat.toText(amount));
    
    try {
      // Transfer funds from caller to this canister
      // let thisCanister = Principal.fromActor(JackpotNest);
      let thisCanister = profitsPrincipal; // Temporary workaround
      let transferResult = await ckbtcLedger.icrc1_transfer({
        from_subaccount = null;
        to = { owner = thisCanister; subaccount = null };
        amount = amount;
        fee = null;
        memo = null;
        created_at_time = null;
      });
      
      switch (transferResult) {
        case (#ok(txId)) {
          // Calculate and distribute management fee (1% of deposit)
          let managementFee = (amount * MANAGEMENT_FEE_RATE) / 100;
          let distributionResult = await distributeManagementFees(managementFee);
          
          // Log management fee distribution result for transparency
          switch (distributionResult) {
            case (#ok()) { 
              Debug.print("✅ Management fee distributed successfully for deposit"); 
            };
            case (#err(msg)) { 
              Debug.print("⚠️ Management fee distribution issue: " # msg); 
            };
          };
          
          totalDeposits += amount;
          return #ok(txId);
        };
        case (#err(error)) {
          return #err("Deposit failed: " # error);
        };
      };
    } catch (error) {
      Debug.print("🚨 Deposit Transaction Error: " # Error.message(error));
      return #err("Deposit transaction failed: " # Error.message(error));
    };
  };

  // Check if jackpot is sufficiently funded
  public func isFunded(requestedAmount: Nat): async Bool {
    // let thisCanister = Principal.fromActor(JackpotNest);
    let thisCanister = profitsPrincipal; // Temporary workaround
    let currentBalance = await ckbtcLedger.icrc1_balance_of({ owner = thisCanister; subaccount = null });
    return currentBalance >= requestedAmount;
  };

  // Get current jackpot balance
  public func getBalance(): async Nat {
    // let thisCanister = Principal.fromActor(JackpotNest);
    let thisCanister = profitsPrincipal; // Temporary workaround
    await ckbtcLedger.icrc1_balance_of({ owner = thisCanister; subaccount = null });
  };

  // Payout jackpot to winner (only callable by authorized game canisters)
  public shared(msg) func payout(winner: Principal, amount: Nat): async TransferResult {
    // Log payout attempt for security and analytics
    Debug.print("💰 Payout Request - Caller: " # Principal.toText(msg.caller) # ", Winner: " # Principal.toText(winner) # ", Amount: " # Nat.toText(amount));
    
    // Verify caller is authorized: owner or known game canister (zenslots)
    let zenslotsCanister = Principal.fromText("f5lpa-7qaaa-aaaan-qz5za-cai");
    if (msg.caller != OWNER and msg.caller != zenslotsCanister) {
      return #err("Unauthorized: caller is not an authorized game canister");
    };
    
    try {
      let currentBalance = await getBalance();
      if (currentBalance < amount) {
        return #err("Insufficient funds in jackpot nest");
      };
      
      let transferResult = await ckbtcLedger.icrc1_transfer({
        from_subaccount = null;
        to = { owner = winner; subaccount = null };
        amount = amount;
        fee = null;
        memo = ?("Jackpot payout");
        created_at_time = null;
      });
      
      switch (transferResult) {
        case (#ok(txId)) {
          totalPayouts += amount;
          return #ok(txId);
        };
        case (#err(error)) {
          return #err("Payout transfer failed: " # error);
        };
      };
    } catch (error) {
      Debug.print("🚨 Payout Transaction Error: " # Error.message(error));
      return #err("Payout transaction failed: " # Error.message(error));
    };
  };

  // Get jackpot statistics
  public func getStats(): async {
    totalDeposits: Nat;
    totalPayouts: Nat;
    currentBalance: Nat;
    jackpotThreshold: Nat;
    totalManagementFees: Nat;
    profitsReserve: Nat;
    totalProfitsDistributed: Nat;
  } {
    let balance = await getBalance();
    return {
      totalDeposits = totalDeposits;
      totalPayouts = totalPayouts;
      currentBalance = balance;
      jackpotThreshold = jackpotThreshold;
      totalManagementFees = totalManagementFees;
      profitsReserve = profitsReserve;
      totalProfitsDistributed = totalProfitsDistributed;
    };
  };

  // Query function for Bulls & Bears profit sharing info
  public func getBullsBearsRevenueShare(): async {
    revenueShareRate: Nat;
    accumulatedProfits: Nat;
    totalDistributed: Nat;
    managementFeeRate: Nat;
  } {
    {
      revenueShareRate = REVENUE_SHARE_RATE;
      accumulatedProfits = profitsReserve;
      totalDistributed = totalProfitsDistributed;
      managementFeeRate = MANAGEMENT_FEE_RATE;
    }
  };

  // Owner functions
  public shared(msg) func setJackpotThreshold(newThreshold: Nat): async Result.Result<(), Text> {
    if (msg.caller != profitsPrincipal) {
      return #err("Only owner can set jackpot threshold");
    };
    jackpotThreshold := newThreshold;
    return #ok(());
  };

  public shared(msg) func emergencyWithdraw(amount: Nat): async TransferResult {
    if (msg.caller != profitsPrincipal) {
      return #err("Only owner can perform emergency withdrawal");
    };
    
    return await ckbtcLedger.icrc1_transfer({
      from_subaccount = null;
      to = { owner = profitsPrincipal; subaccount = null };
      amount = amount;
      fee = null;
      memo = ?("Emergency withdrawal");
      created_at_time = null;
    });
  };

  // Initialize the canister
  public shared(msg) func initialize(): async Result.Result<(), Text> {
    if (msg.caller != profitsPrincipal) {
      return #err("Only owner can initialize");
    };
    // Initialization logic here if needed
    return #ok(());
  };

  // =======================================================================
  // POLYFLOW - AI-POWERED MULTI-TOKEN STAKING EXTENSION
  // =======================================================================
  
  // PolyFlow external actor references
  // (Already declared above, using same instances)
  
  // =======================================================================
  // POLYFLOW CORE STAKING FUNCTIONS
  // =======================================================================
  
  // Stake any token - converts to POLY and starts earning
  public shared(msg) func polyFlowStake(
    tokenSymbol: Text, 
    amount: Nat, 
    tier: StakingTier
  ): async Result.Result<Nat, Text> {
    
    let caller = msg.caller;
    let currentTime = Time.now();
    
    // Validate inputs
    if (amount == 0) {
      return #err("Amount must be greater than zero");
    };
    
    try {
      // Step 1: Convert deposited token to POLY via ZenSwap
      let conversionResult = await zenSwap.swapTokens(tokenSymbol, "POLY", amount);
      
      switch (conversionResult) {
        case (#err(error)) {
          return #err("Token conversion failed: " # error);
        };
        case (#ok(polyAmount)) {
          
          // Validate converted amount
          if (polyAmount > MAX_POSITION_SIZE) {
            return #err("Position size exceeds maximum limit");
          };
          
          // Step 2: Create staking position
          let newPosition: StakingPosition = {
            user = caller;
            originalToken = tokenSymbol;
            originalAmount = amount;
            polyEquivalent = polyAmount;
            stakingStartTime = currentTime;
            lastRewardCalculation = currentTime;
            totalRewards = 0;
            stakingTier = tier;
          };
          
          // Step 3: Add to user's positions
          switch (stakingPositions.get(caller)) {
            case null {
              stakingPositions.put(caller, [newPosition]);
              polyFlowUsers += 1;
            };
            case (?existingPositions) {
              let updatedPositions = Array.append(existingPositions, [newPosition]);
              stakingPositions.put(caller, updatedPositions);
            };
          };
          
          // Step 4: Update platform statistics
          totalPolyStaked += polyAmount;
          
          // Step 5: Distribute management fee (1% to Bulls & Bears holders)
          let managementFee = (polyAmount * MANAGEMENT_FEE_RATE) / 100;
          ignore await distributeManagementFees(managementFee);
          
          return #ok(polyAmount);
        };
      };
      
    } catch (error) {
      Debug.print("🚨 PolyFlow Staking Error: " # Error.message(error));
      return #err("PolyFlow staking transaction failed: " # Error.message(error));
    };
  };
  
  // Calculate current rewards for a user's positions
  public shared(msg) func polyFlowCalculateRewards(): async Result.Result<[(Text, Nat)], Text> {
    
    let caller = msg.caller;
    
    switch (stakingPositions.get(caller)) {
      case null {
        return #err("No PolyFlow staking positions found");
      };
      case (?positions) {
        
        var rewardsByToken: [(Text, Nat)] = [];
        
        for (position in positions.vals()) {
          
          // Calculate time-based rewards using AI
          let stakingDuration = Time.now() - position.stakingStartTime;
          let aiRewards = await aiCanister.calculateOptimalYield(position.polyEquivalent, stakingDuration);
          
          // Apply tier-based multipliers
          let tierMultiplier = switch (position.stakingTier) {
            case (#Conservative) { 80 };   // 80% of base rate
            case (#Balanced) { 100 };      // 100% of base rate
            case (#Aggressive) { 130 };    // 130% of base rate
          };
          
          let adjustedRewards = (aiRewards * tierMultiplier) / 100;
          rewardsByToken := Array.append(rewardsByToken, [(position.originalToken, adjustedRewards)]);
        };
        
        return #ok(rewardsByToken);
      };
    };
  };
  
  // Unstake and convert back to original token
  public shared(msg) func polyFlowUnstake(
    tokenSymbol: Text, 
    positionIndex: Nat
  ): async Result.Result<Nat, Text> {
    
    let caller = msg.caller;
    let currentTime = Time.now();
    
    switch (stakingPositions.get(caller)) {
      case null {
        return #err("No PolyFlow staking positions found");
      };
      case (?positions) {
        
        if (positionIndex >= positions.size()) {
          return #err("Invalid position index");
        };
        
        let position = positions[positionIndex];
        
        // Validate minimum staking duration
        if ((currentTime - position.stakingStartTime) < MIN_STAKE_DURATION) {
          return #err("Minimum staking duration not met");
        };
        
        // Validate token matches
        if (position.originalToken != tokenSymbol) {
          return #err("Token symbol mismatch");
        };
        
        try {
          // Calculate final rewards
          let stakingDuration = currentTime - position.stakingStartTime;
          let finalRewards = await aiCanister.calculateOptimalYield(position.polyEquivalent, stakingDuration);
          
          // Total POLY to convert back
          let totalPoly = position.polyEquivalent + finalRewards;
          
          // Convert POLY back to original token
          let conversionResult = await zenSwap.swapTokens("POLY", tokenSymbol, totalPoly);
          
          switch (conversionResult) {
            case (#err(error)) {
              return #err("Token conversion failed: " # error);
            };
            case (#ok(finalAmount)) {
              
              // Remove position from user's array
              let remainingPositions = Array.filter<StakingPosition>(
                positions, 
                func(p) { 
                  p.stakingStartTime != position.stakingStartTime or 
                  p.polyEquivalent != position.polyEquivalent 
                }
              );
              
              stakingPositions.put(caller, remainingPositions);
              
              // Update platform statistics
              totalPolyStaked -= position.polyEquivalent;
              totalPolyRewards += finalRewards;
              
              return #ok(finalAmount);
            };
          };
          
        } catch (error) {
          Debug.print("🚨 PolyFlow Unstaking Error: " # Error.message(error));
          return #err("PolyFlow unstaking transaction failed: " # Error.message(error));
        };
      };
    };
  };

  // =======================================================================
  // POLYFLOW QUERY FUNCTIONS
  // =======================================================================
  
  // Get user's PolyFlow staking positions
  public query(msg) func polyFlowGetUserPositions(): async [StakingPosition] {
    let caller = msg.caller;
    
    switch (stakingPositions.get(caller)) {
      case null { [] };
      case (?positions) { positions };
    };
  };
  
  // Get PolyFlow platform statistics
  public query func polyFlowGetStats(): async {
    totalPolyStaked: Nat;
    totalUsers: Nat;
    totalRewardsDistributed: Nat;
    averageAPY: Nat;
    totalValueLocked: Nat;
    platformLaunchTime: Int;
    emergencyPauseStatus: Bool;
  } {
    let averageAPY = if (totalPolyStaked > 0) {
      (totalPolyRewards * 100) / totalPolyStaked
    } else { 0 };
    
    {
      totalPolyStaked = totalPolyStaked;
      totalUsers = polyFlowUsers;
      totalRewardsDistributed = totalPolyRewards;
      averageAPY = averageAPY;
      totalValueLocked = polyflowTotalValueLocked;
      platformLaunchTime = polyflowLaunchTime;
      emergencyPauseStatus = polyflowEmergencyPause;
    };
  };
  
  // Get comprehensive PolyFlow analytics using all tracking parameters
  public func getPolyFlowAnalytics(): async Result.Result<{
    totalValueLocked: Nat;
    totalUsersServed: Nat;
    totalRewardsDistributed: Nat;
    platformLaunchTime: Int;
    stakerShareRate: Nat;
    bullsBearsShareRate: Nat;
    platformShareRate: Nat;
    currentPolyBalance: Nat;
    emergencyPauseStatus: Bool;
  }, Text> {
    try {
      // Get current POLY balance from ledger for real-time analytics
      let currentBalance = await polyLedger.icrc1_balance_of({
        owner = Principal.fromActor(JackpotNest);
        subaccount = null;
      });
      
      #ok({
        totalValueLocked = polyflowTotalValueLocked;
        totalUsersServed = polyflowTotalUsersServed;
        totalRewardsDistributed = polyflowTotalRewardsDistributed;
        platformLaunchTime = polyflowLaunchTime;
        stakerShareRate = POLYFLOW_STAKER_SHARE;
        bullsBearsShareRate = POLYFLOW_BULLS_BEARS_SHARE;
        platformShareRate = POLYFLOW_PLATFORM_SHARE;
        currentPolyBalance = currentBalance;
        emergencyPauseStatus = polyflowEmergencyPause;
      })
    } catch (error) {
      #err("Analytics error: " # Error.message(error))
    }
  };
  
  // Get supported tokens for PolyFlow staking
  public func polyFlowGetSupportedTokens(): async Result.Result<[Text], Text> {
    // This integrates with ZenSwap to get supported tokens
    #ok([
      "ckBTC", "ckETH", "ICP", "ckUSDC", "CHAT", "SNS-1", 
      "SUI", "AVAX", "DOGE", "SOL", "MATIC", "ADA", "DOT",
      "BNB", "LINK", "UNI", "AAVE", "MKR", "CRV", "COMP"
    ]);
  };

  // =======================================================================
  // BUY POLY INTEGRATION - Secure Vault & Staking Platform
  // =======================================================================
  
  // Buy POLY for vault deposits and staking - accepts any token
  public shared(msg) func buyPolyForStaking(
    paymentToken: Principal,
    paymentAmount: Nat
  ): async Result.Result<{polyReceived: Nat; message: Text}, Text> {
    
    // Log staking purchase for analytics and compliance
    Debug.print("🏦 POLY Staking Purchase - User: " # Principal.toText(msg.caller) # ", Payment Token: " # Principal.toText(paymentToken) # ", Amount: " # Nat.toText(paymentAmount));
    
    try {
      // Staking requires reasonable minimum (200 POLY)
      let minPolyForStaking = 200_000_000; // 200 POLY (8 decimals)
      
      // Use ZenSwap to convert payment token to POLY for staking
      let result = await zenSwap.swapTokens(Principal.toText(paymentToken), "POLY", paymentAmount);
      
      switch (result) {
        case (#ok(polyReceived)) {
          if (polyReceived < minPolyForStaking) {
            #err("Insufficient POLY received for staking. Minimum required: " # Nat.toText(minPolyForStaking) # " POLY, received: " # Nat.toText(polyReceived) # " POLY")
          } else {
            #ok({
              polyReceived = polyReceived;
              message = "🏦 POLY purchased for staking! Ready to earn yields in the Jackpot Nest! Purchased: " # Nat.toText(polyReceived) # " POLY";
            })
          }
        };
        case (#err(error)) {
          #err("POLY purchase failed: " # error)
        };
      }
    } catch (error) {
      #err("Staking POLY purchase error: " # Error.message(error))
    }
  };
  
  // Buy POLY for multi-token staking (PolyFlow integration)
  public shared(msg) func buyPolyForPolyFlow(
    paymentToken: Principal,
    paymentAmount: Nat
  ): async Result.Result<{polyReceived: Nat; message: Text}, Text> {
    
    // Log PolyFlow purchase for analytics and compliance
    Debug.print("🤖 PolyFlow Purchase - User: " # Principal.toText(msg.caller) # ", Payment Token: " # Principal.toText(paymentToken) # ", Amount: " # Nat.toText(paymentAmount));
    
    try {
      // PolyFlow multi-token staking requires higher minimum (300 POLY)
      let minPolyForPolyFlow = 300_000_000; // 300 POLY (8 decimals)
      
      let result = await zenSwap.swapTokens(Principal.toText(paymentToken), "POLY", paymentAmount);
      
      switch (result) {
        case (#ok(polyReceived)) {
          // Validate minimum requirement for PolyFlow staking
          if (polyReceived < minPolyForPolyFlow) {
            Debug.print("⚠️ PolyFlow Minimum Not Met - Required: " # Nat.toText(minPolyForPolyFlow) # ", Received: " # Nat.toText(polyReceived));
            #err("Insufficient POLY for PolyFlow staking. Minimum required: " # Nat.toText(minPolyForPolyFlow) # " POLY, received: " # Nat.toText(polyReceived) # " POLY")
          } else {
            #ok({
              polyReceived = polyReceived;
              message = "🤖 POLY purchased for PolyFlow! AI-powered multi-token staking unlocked! Purchased: " # Nat.toText(polyReceived) # " POLY";
            })
          }
        };
        case (#err(error)) {
          #err("POLY swap failed: " # error)
        };
      }
    } catch (error) {
      #err("PolyFlow POLY purchase error: " # Error.message(error))
    }
  };
  
  // Get POLY quote for staking
  public func getPolyQuoteForStaking(paymentToken: Principal, paymentAmount: Nat): async Result.Result<{expectedPoly: Nat; message: Text}, Text> {
    try {
      let tokenText = Principal.toText(paymentToken);
      let quoteResult = await zenSwap.getTokenPrice(tokenText, "POLY");
      switch (quoteResult) {
        case (#ok(priceNat)) {
          // Log price data for analytics and validation
          Debug.print("💹 Price Quote - Token: " # tokenText # ", Price: " # Nat.toText(priceNat) # ", Amount: " # Nat.toText(paymentAmount));
          
          // Simple calculation based on price (this is a basic implementation)
          let expectedPoly = paymentAmount; // Simplified - should calculate based on actual price
          #ok({
            expectedPoly = expectedPoly;
            message = "You'll receive ~" # Nat.toText(expectedPoly) # " POLY for staking and yields! (Price: " # Nat.toText(priceNat) # ")";
          })
        };
        case (#err(error)) {
          #err("Failed to get price quote: " # error)
        };
      }
    } catch (error) {
      #err("Quote error: " # Error.message(error))
    }
  };

}
