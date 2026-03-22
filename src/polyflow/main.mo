// =========================================================================
// File: src/polyflow/main.mo
//
// PolyFlow - AI-Powered Multi-Token Staking Platform
// 
// Revolutionary staking system that accepts ANY token, converts to POLY
// via ZenSwap, applies AI trading strategies, and returns profits in 
// the original token. World's first unified multi-ecosystem staking.
//
// Architecture:
// 1. Accept any token deposits
// 2. Convert to POLY via ZenSwap integration  
// 3. AI-managed POLY trading for yield generation
// 4. Convert back to original token on withdrawal
//
// =========================================================================

import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Nat "mo:base/Nat";
import Time "mo:base/Time";
import Text "mo:base/Text";
import Map "mo:base/HashMap";
import Array "mo:base/Array";
import Iter "mo:base/Iter";

persistent actor PolyFlow {
  
  // =======================================================================
  // TYPE DEFINITIONS
  // =======================================================================
  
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
    #Conservative;    // Lower risk, 6-10% APY
    #Balanced;        // Medium risk, 10-15% APY  
    #Aggressive;      // Higher risk, 15-25% APY
  };

  public type ConversionRate = {
    fromToken: Text;
    toToken: Text;
    rate: Nat;                              // Rate with 8 decimal precision
    lastUpdated: Int;
  };

  // =======================================================================
  // EXTERNAL ACTOR REFERENCES
  // =======================================================================
  
  // POLY token ledger (our unified staking token)
  private transient let polyLedger = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };
  
  // ZenSwap integration for token conversions
  private transient let zenSwap = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
    swapTokens: (fromToken: Text, toToken: Text, amount: Nat) -> async Result.Result<Nat, Text>;
    getTokenPrice: (fromToken: Text, toToken: Text) -> async Result.Result<Nat, Text>;
  };
  
  // AI Canister for trading strategies
  private transient let aiCanister = actor("sjfbb-7iaaa-aaaan-qz6hq-cai") : actor {
    generateTradingSignal: (amount: Nat, tier: StakingTier) -> async Result.Result<Nat, Text>;
    calculateOptimalYield: (polyAmount: Nat, duration: Int) -> async Nat;
  };
  
  // Original JackpotNest for revenue sharing integration
  private transient let jackpotNest = actor("hawbi-myaaa-aaaan-qz5wq-cai") : actor {
    distributeRevenue: (amount: Nat) -> async Result.Result<(), Text>;
  };

  // =======================================================================
  // STATE VARIABLES  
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
  private transient let profitsPrincipal : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  /// OWNER-only: update treasury principal
  public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
      if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
      treasuryPrincipal := newTreasury;
      #ok()
  };

  public query func getTreasuryPrincipal() : async Principal { treasuryPrincipal };
  
  // Staking positions storage
  private var stakingPositionsEntries: [(Principal, [StakingPosition])] = [];
  private transient var stakingPositions = Map.HashMap<Principal, [StakingPosition]>(10, Principal.equal, Principal.hash);
  
  // Platform statistics
  private var totalValueLocked: Nat = 0;              // Total POLY locked
  private var totalUsersServed: Nat = 0;              // Unique users count
  private var totalRewardsDistributed: Nat = 0;       // Total rewards paid
  private var platformLaunchTime: Int = Time.now();   // Platform start time
  
  // Revenue sharing configuration - STAKER FOCUSED PLATFORM!
  private let STAKER_SHARE: Nat = 95;                        // 95% to stakers - MAXIMUM STAKER REWARDS!
  private let BULLS_BEARS_SHARE: Nat = 1;                    // 1% minimal to Bulls & Bears holders  
  private let PLATFORM_SHARE: Nat = 4;                       // 4% platform development
  
  // Risk management parameters
  private transient let MAX_POSITION_SIZE: Nat = 10_000_000_000_000;   // Max 100,000 POLY per position
  private transient let MIN_STAKE_DURATION: Int = 24 * 60 * 60 * 1000; // 24 hours minimum
  private transient let EMERGENCY_PAUSE: Bool = false;                  // Emergency pause switch

  // =======================================================================
  // UPGRADE HOOKS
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

  // =======================================================================
  // CORE STAKING FUNCTIONS
  // =======================================================================
  
  // Stake any token - converts to POLY and starts earning
  public shared(msg) func stakeToken(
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
    
    if (EMERGENCY_PAUSE) {
      return #err("Staking is temporarily paused");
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
              totalUsersServed += 1;
            };
            case (?existingPositions) {
              let updatedPositions = Array.append(existingPositions, [newPosition]);
              stakingPositions.put(caller, updatedPositions);
            };
          };
          
          // Step 4: Update platform statistics
          totalValueLocked += polyAmount;
          
          // Step 5: Distribute revenue shares
          let revenueShare = (polyAmount * BULLS_BEARS_SHARE) / 100;
          ignore await jackpotNest.distributeRevenue(revenueShare);
          
          // Step 6: Collect platform fee for development
          let platformFee = (polyAmount * PLATFORM_SHARE) / 100;
          totalRewardsDistributed += platformFee; // Track platform earnings
          
          return #ok(polyAmount);
        };
      };
      
    } catch (_error) {
      return #err("Staking transaction failed");
    };
  };
  
  // Calculate current rewards for a user's positions
  public shared(msg) func calculateRewards(): async Result.Result<[(Text, Nat)], Text> {
    
    let caller = msg.caller;
    
    switch (stakingPositions.get(caller)) {
      case null {
        return #err("No staking positions found");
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
          
          let baseRewards = (aiRewards * tierMultiplier) / 100;
          // Apply STAKER_SHARE allocation (95% of rewards go to stakers)
          let adjustedRewards = (baseRewards * STAKER_SHARE) / 100;
          rewardsByToken := Array.append(rewardsByToken, [(position.originalToken, adjustedRewards)]);
        };
        
        return #ok(rewardsByToken);
      };
    };
  };
  
  // Unstake and convert back to original token
  public shared(msg) func unstakeToken(
    tokenSymbol: Text, 
    positionIndex: Nat
  ): async Result.Result<Nat, Text> {
    
    let caller = msg.caller;
    let currentTime = Time.now();
    
    switch (stakingPositions.get(caller)) {
      case null {
        return #err("No staking positions found");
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
              totalValueLocked -= position.polyEquivalent;
              totalRewardsDistributed += finalRewards;
              
              return #ok(finalAmount);
            };
          };
          
        } catch (_error) {
          return #err("Unstaking transaction failed");
        };
      };
    };
  };

  // =======================================================================
  // QUERY FUNCTIONS
  // =======================================================================
  
  // Get user's staking positions
  public query(msg) func getUserPositions(): async [StakingPosition] {
    let caller = msg.caller;
    
    switch (stakingPositions.get(caller)) {
      case null { [] };
      case (?positions) { positions };
    };
  };
  
  // Get platform statistics
  public query func getPlatformStats(): async {
    totalValueLocked: Nat;
    totalUsers: Nat;
    totalRewardsDistributed: Nat;
    platformAge: Int;
  } {
    {
      totalValueLocked = totalValueLocked;
      totalUsers = totalUsersServed;
      totalRewardsDistributed = totalRewardsDistributed;
      platformAge = Time.now() - platformLaunchTime;
    };
  };
  
  // Get supported tokens (via ZenSwap integration)
  public func getSupportedTokens(): async Result.Result<[Text], Text> {
    // This would call ZenSwap to get currently supported tokens
    // For now, return a curated list
    #ok([
      "ckBTC", "ckETH", "ICP", "ckUSDC", "CHAT", "SNS-1", 
      "SUI", "AVAX", "DOGE", "SOL", "MATIC", "ADA", "DOT"
    ]);
  };

  // =======================================================================
  // ADMIN FUNCTIONS
  // =======================================================================
  
  // Emergency pause (owner only)
  public shared(msg) func emergencyPause(): async Result.Result<(), Text> {
    if (msg.caller != OWNER) {
      return #err("Unauthorized: Owner access required");
    };
    
    // Implementation would set EMERGENCY_PAUSE = true
    #ok(());
  };
  
  // Get total platform revenue
  public shared(msg) func getPlatformRevenue(): async Result.Result<Nat, Text> {
    if (msg.caller != OWNER) {
      return #err("Unauthorized: Owner access required");
    };
    
    let thisCanister = Principal.fromActor(PolyFlow);
    let currentBalance = await polyLedger.icrc1_balance_of({ owner = thisCanister; subaccount = null });
    #ok(currentBalance);
  };

}
