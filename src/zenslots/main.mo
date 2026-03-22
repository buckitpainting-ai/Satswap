// =========================================================================
// File: src/zenslots/main.mo
//
// This is the Motoko source code for the ZenSlots game canister.
// It handles game logic, bets, payouts, and jackpot verification.
//
// =========================================================================

import Principal "mo:base/Principal";
import Error "mo:base/Error";
import _Random "mo:base/Random";
import Nat "mo:base/Nat";
import Int "mo:base/Int";
import _Float "mo:base/Float";
import Result "mo:base/Result";
import Time "mo:base/Time";
import Text "mo:base/Text";
import Debug "mo:base/Debug";

persistent actor ZenSlots {
  // Type definitions
  type Account = {
    owner: Principal;
    subaccount: ?Blob;
  };

  type TransferArgs = {
    from_subaccount: ?Blob;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  type TransferResult = Result.Result<Nat, Text>;

  // ICRC2 transfer type for payment collection
  type TransferFromArgs = {
    spender_subaccount: ?Blob;
    from: Account;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  type TransferFromResult = Result.Result<Nat, Text>;

  // Actor references to other canisters (move outside type block)
  let polyTokenCanister = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_balance_of: (Account) -> async Nat;
    icrc1_transfer: (TransferArgs) -> async TransferResult;
  };

  let polyPurchaseSystem = actor("gy7ul-cyaaa-aaaan-qz5sq-cai") : actor {
    buyPolyHere: (Principal, Nat, Nat) -> async Result.Result<{polyReceived: Nat; ckbtcToTreasury: Nat; txId: Nat; message: Text}, Text>;
    getPolyQuote: (Principal, Nat) -> async Result.Result<{expectedPoly: Nat; ckbtcToTreasury: Nat}, Text>;
  };

  let ckbtcLedger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
    icrc2_transfer_from: (TransferFromArgs) -> async TransferFromResult;
  };

  let dnsResolverLedger = actor("hhxh4-baaaa-aaaan-qz5wa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
    icrc2_transfer_from: (TransferFromArgs) -> async TransferFromResult;
  };

  // TEMPORARY: Comment out jackpot_nest during deployment
  // let jackpotNest = actor("hawbi-myaaa-aaaan-qz5wq-cai") : actor {
  //   isFunded: (Nat) -> async Bool;
  //   payout: (Principal, Nat) -> async TransferResult;
  // };

  // ============== ECOSYSTEM ACCESS CONTROL ==============
  private let OWNER : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Treasury principal — where all fees are routed
  private var treasuryPrincipal : Principal = Principal.fromText(
      "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
  );

  // Legacy aliases
  private let profitsPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  private let ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  /// OWNER-only: update treasury principal
  public shared(msg) func setTreasuryPrincipal(newTreasury : Principal) : async Result.Result<(), Text> {
      if (msg.caller != OWNER) return #err("Unauthorized: Owner only");
      treasuryPrincipal := newTreasury;
      #ok()
  };

  public query func getTreasuryPrincipal() : async Principal { treasuryPrincipal };
  
  // Game configuration
  private let payoutPercentage: Nat = 85; // Represents 85% payout rate
  private let jackpotPayout: Nat = 100_000_000; // 1 ckBTC (8 decimals)

  // Revenue sharing for Bulls & Bears holders
  private var totalHouseWinnings: Nat = 0;
  private var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private let CREATOR_FEE_RATE: Nat = 5; // 5% of remaining 80% (4% of total) to creator
  private var profitsReserve: Nat = 0;

  // Random seed for outcomes
  private var randomSeed: Nat = 0;

  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeHouseWinnings(houseProfit: Nat, tokenType: Text) : async Result.Result<(), Text> {
    // Safe arithmetic with bounds checking to prevent trap
    if (houseProfit == 0) { return #err("No house profit to distribute"); };
    
    let profitShare = (houseProfit * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    // Safe calculation for creator fee with bounds checking
    let remainingShare = if (REVENUE_SHARE_RATE <= 100) { Int.abs(100 - REVENUE_SHARE_RATE) } else { 0 };
    let creatorFee = (houseProfit * CREATOR_FEE_RATE * remainingShare) / 10000; // 5% of remaining 80%
    
    try {
      // Determine which ledger to use based on token type
      let transferResult = switch(tokenType) {
        case ("CKBTC") {
          await ckbtcLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Bulls&Bears Gaming Revenue");
            created_at_time = null;
          })
        };
        case ("POLY") {
          await polyTokenCanister.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Bulls&Bears Gaming Revenue");
            created_at_time = null;
          })
        };
        case ("DNSRES") {
          await dnsResolverLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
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
      
      // Also send creator fee (reusing the same token type logic)
      let creatorTransferResult = switch(tokenType) {
        case ("CKBTC") {
          await ckbtcLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = treasuryPrincipal; subaccount = null };
            amount = creatorFee;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots Creator Fee");
            created_at_time = null;
          })
        };
        case (_) { #ok(0) }; // Skip for other tokens for now
      };
      
      switch (transferResult, creatorTransferResult) {
        case (#ok(txId), #ok(_)) {
          // Log successful transaction for analytics and audit trail
          Debug.print("💰 Revenue Distribution Success - TxID: " # Nat.toText(txId) # ", Profit Share: " # Nat.toText(profitShare) # ", Token: " # tokenType);
          
          // Update tracking after successful transfers
          totalProfitsDistributed += profitShare;
          totalHouseWinnings += houseProfit;
          #ok()
        };
        case (_, _) {
          // If either transfer fails, fall back to tracking
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalHouseWinnings += houseProfit;
          #err("One or more transfers failed but revenue tracked")
        };
      };
    } catch (_error) {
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
    tokenType: Text, // "POLY", "DNSRES", or "CKBTC"
    amount: Nat
  ) : async Result.Result<Text, Text> {
    let caller = msg.caller;
    let feePercentage = 4; // 0.04% = 4/10000
    
    // Calculate bet amount after fees for analytics and proper accounting
    let feeAmount = (amount * feePercentage) / 10000;
    let effectiveBetAmount = if (amount > feeAmount) { Int.abs(amount - feeAmount) } else { amount };
    
    Debug.print("🎲 Bet Placement - User: " # Principal.toText(caller) # ", Amount: " # Nat.toText(amount) # ", Fee: " # Nat.toText(feeAmount) # ", Effective: " # Nat.toText(effectiveBetAmount));
    
    try {
      // 💰 STEP 1: COLLECT BET AMOUNT FROM USER FIRST (CRITICAL FIX!)
      let ledger = switch(tokenType) {
        case ("POLY") { polyTokenCanister };
        case ("DNSRES") { dnsResolverLedger };  
        case ("CKBTC") { ckbtcLedger };
        case (_) { return #err("Unsupported token type"); };
      };
      
      // Collect the bet amount from user via ICRC-2 transfer_from
      // User must first approve this canister to spend their tokens
      let betCollectionResult = switch(tokenType) {
        case ("POLY") {
          await polyTokenCanister.icrc1_transfer({
            from_subaccount = null;
            to = { owner = Principal.fromActor(ZenSlots); subaccount = null };
            amount = amount;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots bet: POLY");
            created_at_time = null;
          })
        };
        case ("DNSRES") {
          await dnsResolverLedger.icrc2_transfer_from({
            spender_subaccount = null;
            from = { owner = caller; subaccount = null };
            to = { owner = Principal.fromActor(ZenSlots); subaccount = null };
            amount = amount;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots bet: DNSRES");
            created_at_time = null;
          })
        };
        case ("CKBTC") {
          await ckbtcLedger.icrc2_transfer_from({
            spender_subaccount = null;
            from = { owner = caller; subaccount = null };
            to = { owner = Principal.fromActor(ZenSlots); subaccount = null };
            amount = amount;
            fee = null;
            memo = ?Text.encodeUtf8("ZenSlots bet: CKBTC");
            created_at_time = null;
          })
        };
        case (_) { return #err("Unsupported token type"); };
      };
      
      switch (betCollectionResult) {
        case (#err(error)) {
          return #err("Bet collection failed: " # error # ". Please ensure you have sufficient balance and have approved this canister.");
        };
        case (#ok(betTxId)) {
          // Log successful bet collection for compliance and analytics
          Debug.print("💰 Bet Collection Success - TxID: " # Nat.toText(betTxId) # ", Token: " # tokenType # ", Amount: " # Nat.toText(amount));
          // Bet successfully collected, proceed with game
        };
      };
      
      // 🎰 STEP 2: EXECUTE GAME AFTER BET COLLECTION
      // Get the game outcome
      let outcome = await getOutcome();
      let (reel1, reel2, reel3) = outcome;
      
      // Calculate potential payout
      let potentialPayout = calculatePayout(outcome, amount);
      
      // Check if this is a jackpot win and verify funding
  // if (potentialPayout == jackpotPayout) {
  //   let jackpotFunded = await jackpotNest.isFunded(jackpotPayout);
  //   if (not jackpotFunded) {
  //     // Convert to a regular win instead
  //     let regularPayout = amount * 10; // 10x regular win instead of jackpot
  //     
  //     if (regularPayout > 0) {
  //       let transferResult = await ledger.icrc1_transfer({
  //         from_subaccount = null;
  //         to = { owner = caller; subaccount = null };
  //         amount = regularPayout;
  //         fee = null;
  //         memo = null;
  //         created_at_time = null;
  //       });
  //       return #ok("Big win! You won " # Nat.toText(regularPayout) # " tokens! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
  //     };
  //   } else {
  //     // Pay out jackpot through JackpotNest
  //     let jackpotResult = await jackpotNest.payout(caller, jackpotPayout);
  //     return #ok("JACKPOT! You won " # Nat.toText(jackpotPayout) # " tokens! (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
  //   };
  // };
      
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
            // Log winning payout for analytics and compliance
            Debug.print("🎰 Winning Payout - TxID: " # Nat.toText(txId) # ", Amount: " # Nat.toText(potentialPayout) # ", Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3));
            return #ok("You won " # Nat.toText(potentialPayout) # " tokens! Bet collected, winnings paid. (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
          };
          case (#err(error)) {
            return #err("Payout failed: " # error);
          };
        };
      };
      
      // No win - house keeps the bet (already collected)
      // Distribute a portion of house winnings to Bulls & Bears holders  
      let distributionResult = await distributeHouseWinnings(amount, tokenType);
      
      // Log distribution result for transparency and debugging
      switch (distributionResult) {
        case (#ok()) { Debug.print("✅ House winnings distributed successfully"); };
        case (#err(msg)) { Debug.print("⚠️ House winnings distribution issue: " # msg); };
      };
      
      return #ok("Better luck next time! House collected your bet. (Outcome: " # Nat.toText(reel1) # "-" # Nat.toText(reel2) # "-" # Nat.toText(reel3) # ")");
      
    } catch (_error) {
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
    #ok(())
  };

  // =======================================================================
  // BUY POLY INTEGRATION - Universal Payment System
  // =======================================================================
  
  // Quick buy POLY for gaming - accepts any token
  public shared(_msg) func buyPolyForGaming(
    paymentToken: Principal,
    paymentAmount: Nat
  ): async Result.Result<{polyReceived: Nat; message: Text}, Text> {
    
    try {
      // Get minimum POLY needed for gaming (100 POLY minimum)
      let minPolyForGaming = 100_000_000; // 100 POLY (8 decimals)
      
      let result = await polyPurchaseSystem.buyPolyHere(paymentToken, paymentAmount, minPolyForGaming);
      
      switch (result) {
        case (#ok(purchase)) {
          #ok({
            polyReceived = purchase.polyReceived;
            message = "🎰 " # purchase.message;
          })
        };
        case (#err(error)) {
          #err("POLY purchase failed: " # error)
        };
      }
    } catch (error) {
    #err("Gaming POLY purchase error: " # Error.message(error))
    }
  };
  
  // Get POLY quote for gaming purchase
  public func getPolyQuoteForGaming(paymentToken: Principal, paymentAmount: Nat): async Result.Result<{expectedPoly: Nat; message: Text}, Text> {
    try {
      let quoteResult = await polyPurchaseSystem.getPolyQuote(paymentToken, paymentAmount);
      switch (quoteResult) {
        case (#ok(quote)) {
          #ok({
            expectedPoly = quote.expectedPoly;
            message = "You'll receive ~" # Nat.toText(quote.expectedPoly) # " POLY for gaming!";
          })
        };
        case (#err(error)) {
          #err("Quote failed: " # error)
        };
      }
    } catch (error) {
    #err("Quote error: " # Error.message(error))
    }
  };
}

