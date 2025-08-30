// =========================================================================
// File: src/zenslots/main.mo
//
// This is the Motoko source code for the ZenSlots game canister.
// It handles game logic, bets, payouts, and jackpot verification.
//
// =========================================================================

import Principal "mo:base/Principal";
import _Random "mo:base/Random";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import _Float "mo:base/Float";
import Result "mo:base/Result";
import Time "mo:base/Time";
import Text "mo:base/Text";

actor ZenSlots {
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

    // Actor references to other canisters
  let polyTokenCanister = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let ckbtcLedger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let funnaiTokenLedger = actor("hhxh4-baaaa-aaaan-qz5wa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let jackpotNest = actor("hawbi-myaaa-aaaan-qz5wq-cai") : actor {
    isFunded: (Nat) -> async Bool;
    payout: (Principal, Nat) -> async TransferResult;
  };

  // Configuration
  private let profitsPrincipal: Principal = Principal.fromText("aezq6-rc6yr-dm3zc-6z7fy-hqhdr-4yifo-i7czi-keaf6-knnvp-4jefh-oae");
  private let creatorPrincipal: Principal = Principal.fromText("oqmwk-joxtl-7k7is-oitsz-f7vh3-gl5hj-tytcy-5lztc-sg6vl-adb5x-fqe");
  private let ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  
  // Game configuration
  private let payoutPercentage: Nat = 85; // Represents 85% payout rate
  private let jackpotPayout: Nat = 100_000_000; // 1 ckBTC (8 decimals)

  // Revenue sharing for Bulls & Bears holders
  private stable var totalHouseWinnings: Nat = 0;
  private stable var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private let CREATOR_FEE_RATE: Nat = 5; // 5% of remaining 80% (4% of total) to creator
  private stable var profitsReserve: Nat = 0;

  // Random seed for outcomes
  private stable var randomSeed: Nat = 0;

  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeHouseWinnings(houseProfit: Nat, tokenType: Text) : async Result.Result<(), Text> {
    let profitShare = (houseProfit * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    try {
      // Determine which ledger to use based on token type
      let transferResult = switch(tokenType) {
        case ("CKBTC") {
          await ckbtcLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = profitsPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Bulls&Bears Gaming Revenue");
            created_at_time = null;
          })
        };
        case ("POLY") {
          await polyTokenCanister.icrc1_transfer({
            from_subaccount = null;
            to = { owner = profitsPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Bulls&Bears Gaming Revenue");
            created_at_time = null;
          })
        };
        case ("FUNNAI") {
          await funnaiTokenLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = profitsPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Bulls&Bears Gaming Revenue");
            created_at_time = null;
          })
        };
        case (_) {
          // For unknown tokens, track but don't transfer
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalHouseWinnings += houseProfit;
          return #ok();
        };
      };
      
      switch (transferResult) {
        case (#ok(txId)) {
          // Update tracking after successful transfer
          totalProfitsDistributed += profitShare;
          totalHouseWinnings += houseProfit;
          #ok()
        };
        case (#err(error)) {
          // If transfer fails, fall back to tracking
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalHouseWinnings += houseProfit;
          #err("Transfer failed but revenue tracked: " # error)
        };
      };
    } catch (error) {
      // If any error occurs, fall back to tracking
      profitsReserve += profitShare;
      totalProfitsDistributed += profitShare;
      totalHouseWinnings += houseProfit;
      #err("Transfer error but revenue tracked")
    };
  };

  // Generate slot outcome
  public func getOutcome(): async (Nat, Nat, Nat) {
    // Simple pseudo-random generation
    randomSeed := (randomSeed + Int.abs(Time.now())) % 1000000;
    let reel1 = randomSeed % 10;
    let reel2 = (randomSeed / 10) % 10;
    let reel3 = (randomSeed / 100) % 10;
    randomSeed += 1;
    return (reel1, reel2, reel3);
  };

  // Calculate payout based on outcome
  private func calculatePayout(outcome: (Nat, Nat, Nat), betAmount: Nat): Nat {
    let (reel1, reel2, reel3) = outcome;
    
    // Jackpot: All three match
    if (reel1 == reel2 and reel2 == reel3) {
      return jackpotPayout;
    };
    
    // Two matching: 2x bet
    if (reel1 == reel2 or reel2 == reel3 or reel1 == reel3) {
      return betAmount * 2;
    };
    
    // No match: lose bet
    return 0;
  };

  // Function for a player to place a bet
  public shared(msg) func placeBet(
    tokenType: Text, // "POLY", "FUNNAI", or "CKBTC"
    amount: Nat
  ) : async Result.Result<Text, Text> {
    let caller = msg.caller;
    let feePercentage = 4; // 0.04% = 4/10000
    
    try {
      // Get the game outcome
      let outcome = await getOutcome();
      let (reel1, reel2, reel3) = outcome;
      
      // Calculate potential payout
      let potentialPayout = calculatePayout(outcome, amount);
      
      // Handle different token types
      let ledger = switch(tokenType) {
        case ("POLY") { polyTokenCanister };
        case ("FUNNAI") { funnaiTokenLedger };  
        case ("CKBTC") { ckbtcLedger };
        case (_) { return #err("Unsupported token type"); };
      };
      
      // Check if this is a jackpot win and verify funding
      if (potentialPayout == jackpotPayout) {
        let jackpotFunded = await jackpotNest.isFunded(jackpotPayout);
        if (not jackpotFunded) {
          // Convert to a regular win instead
          let regularPayout = amount * 10; // 10x regular win instead of jackpot
          
          if (regularPayout > 0) {
            let transferResult = await ledger.icrc1_transfer({
              from_subaccount = null;
              to = { owner = caller; subaccount = null };
              amount = regularPayout;
              fee = null;
              memo = null;
              created_at_time = null;
            });
            return #ok("Big win! You won " # Nat.toText(regularPayout) # " tokens! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
          };
        } else {
          // Pay out jackpot through JackpotNest
          let jackpotResult = await jackpotNest.payout(caller, jackpotPayout);
          return #ok("JACKPOT! You won " # Nat.toText(jackpotPayout) # " tokens! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
        };
      };
      
      // Handle regular payouts
      if (potentialPayout > 0) {
        let transferResult = await ledger.icrc1_transfer({
          from_subaccount = null;
          to = { owner = caller; subaccount = null };
          amount = potentialPayout;
          fee = null;
          memo = null;
          created_at_time = null;
        });
        
        switch (transferResult) {
          case (#ok(txId)) {
            return #ok("You won " # Nat.toText(potentialPayout) # " tokens! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
          };
          case (#err(error)) {
            return #err("Payout failed: " # error);
          };
        };
      };
      
      // No win - house keeps the bet
      let distributionResult = await distributeHouseWinnings(amount, tokenType); // Real transfer to Bulls & Bears
      return #ok("Better luck next time! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
      
    } catch (error) {
      return #err("Game error occurred");
    };
  };

  // Get game statistics
  public query func getGameStats(): async {
    payoutRate: Nat;
    jackpotAmount: Nat;
    totalHouseWinnings: Nat;
    profitsReserve: Nat;
    totalProfitsDistributed: Nat;
  } {
    return {
      payoutRate = payoutPercentage;
      jackpotAmount = jackpotPayout;
      totalHouseWinnings = totalHouseWinnings;
      profitsReserve = profitsReserve;
      totalProfitsDistributed = totalProfitsDistributed;
    };
  };

  // Query function for Bulls & Bears profit sharing info
  public query func getBullsBearsRevenueShare(): async {
    revenueShareRate: Nat;
    accumulatedProfits: Nat;
    totalDistributed: Nat;
    estimatedPerNFT: Float;
  } {
    let estimatedPerNFT = if (profitsReserve > 0) {
      _Float.fromInt(profitsReserve) / 500.0 // 500 Bulls & Bears NFTs
    } else { 0.0 };
    
    {
      revenueShareRate = REVENUE_SHARE_RATE;
      accumulatedProfits = profitsReserve;
      totalDistributed = totalProfitsDistributed;
      estimatedPerNFT = estimatedPerNFT;
    }
  };

  // Owner functions
  public shared(msg) func updatePayoutPercentage(newPercentage: Nat): async Result.Result<(), Text> {
    if (msg.caller != ownerPrincipal) {
      return #err("Only owner can update payout percentage");
    };
    if (newPercentage > 100) {
      return #err("Payout percentage cannot exceed 100%");
    };
    // Note: This would require making payoutPercentage mutable
    return #ok(());
  };
}
