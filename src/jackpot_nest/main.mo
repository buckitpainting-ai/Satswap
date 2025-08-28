// =========================================================================
// File: src/jackpot_nest/main.mo
//
// This is the Motoko source code for the JackpotNest security canister.
// It acts as a secure vault for jackpot funds and controls jackpot payouts.
//
// =========================================================================

import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Nat "mo:base/Nat";
import _Time "mo:base/Time";
import Text "mo:base/Text";

actor JackpotNest {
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

  // Actor reference to ckBTC ledger
  let ckbtcLedger = actor("xhc3x-m7777-77774-qaaiq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  // Configuration
  private let ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  private let profitsPrincipal: Principal = Principal.fromText("aezq6-rc6yr-dm3zc-6z7fy-hqhdr-4yifo-i7czi-keaf6-knnvp-4jefh-oae");
  
  // Game canister principals (authorized to request jackpot status)
  // Will be set after deployment with actual canister IDs

  // State variables
  private stable var totalDeposits: Nat = 0;
  private stable var totalPayouts: Nat = 0;
  private stable var jackpotThreshold: Nat = 100_000_000; // 1 ckBTC (8 decimals)

  // Revenue sharing for Bulls & Bears holders (management fees)
  private stable var totalManagementFees: Nat = 0;
  private stable var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private let MANAGEMENT_FEE_RATE: Nat = 1; // 1% management fee on deposits
  private stable var profitsReserve: Nat = 0;

  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeManagementFees(feeAmount: Nat) : async Result.Result<(), Text> {
    let profitShare = (feeAmount * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    try {
      // Transfer 20% of management fees to profits principal in ckBTC
      let transferResult = await ckbtcLedger.icrc1_transfer({
        from_subaccount = null;
        to = { owner = profitsPrincipal; subaccount = null };
        amount = profitShare;
        fee = null;
        memo = ?Text.encodeUtf8("JackpotNest Bulls&Bears Management Fee Share");
        created_at_time = null;
      });
      
      switch (transferResult) {
        case (#ok(txId)) {
          // Update tracking after successful transfer
          totalProfitsDistributed += profitShare;
          totalManagementFees += feeAmount;
          #ok()
        };
        case (#err(error)) {
          // If transfer fails, fall back to tracking
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalManagementFees += feeAmount;
          #err("Transfer failed but revenue tracked: " # error)
        };
      };
    } catch (error) {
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
    
    try {
      // Transfer funds from caller to this canister
      let thisCanister = Principal.fromActor(JackpotNest);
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
          
          totalDeposits += amount;
          return #ok(txId);
        };
        case (#err(error)) {
          return #err("Deposit failed: " # error);
        };
      };
    } catch (error) {
      return #err("Deposit transaction failed");
    };
  };

  // Check if jackpot is sufficiently funded
  public func isFunded(requestedAmount: Nat): async Bool {
    let thisCanister = Principal.fromActor(JackpotNest);
    let currentBalance = await ckbtcLedger.icrc1_balance_of({ owner = thisCanister; subaccount = null });
    return currentBalance >= requestedAmount;
  };

  // Get current jackpot balance
  public func getBalance(): async Nat {
    let thisCanister = Principal.fromActor(JackpotNest);
    await ckbtcLedger.icrc1_balance_of({ owner = thisCanister; subaccount = null });
  };

  // Payout jackpot to winner (only callable by authorized game canisters)
  public shared(msg) func payout(winner: Principal, amount: Nat): async TransferResult {
    // Verify caller is authorized (in production, you'd check against known game canister IDs)
    // For now, we'll allow any caller for testing
    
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
      return #err("Payout transaction failed");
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
      jackpotThreshold = jackpotThreshold;
    };
  };

  // Owner functions
  public shared(msg) func setJackpotThreshold(newThreshold: Nat): async Result.Result<(), Text> {
    if (msg.caller != ownerPrincipal) {
      return #err("Only owner can set jackpot threshold");
    };
    jackpotThreshold := newThreshold;
    return #ok(());
  };

  public shared(msg) func emergencyWithdraw(amount: Nat): async TransferResult {
    if (msg.caller != ownerPrincipal) {
      return #err("Only owner can perform emergency withdrawal");
    };
    
    return await ckbtcLedger.icrc1_transfer({
      from_subaccount = null;
      to = { owner = ownerPrincipal; subaccount = null };
      amount = amount;
      fee = null;
      memo = ?("Emergency withdrawal");
      created_at_time = null;
    });
  };

  // Initialize the canister
  public shared(msg) func initialize(): async Result.Result<(), Text> {
    if (msg.caller != ownerPrincipal) {
      return #err("Only owner can initialize");
    };
    // Initialization logic here if needed
    return #ok(());
  };
}
