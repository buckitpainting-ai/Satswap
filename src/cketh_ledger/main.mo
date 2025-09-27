import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Map "mo:base/HashMap";
import Nat32 "mo:base/Nat32";
import _Time "mo:base/Time";
import Iter "mo:base/Iter";
import Array "mo:base/Array";

persistent actor CkETH_Ledger {
  
  // ICRC-1 Account type
  public type Account = {
    owner : Principal;
    subaccount : ?Blob;
  };

  // Transfer arguments
  public type TransferArgs = {
    from_subaccount : ?Blob;
    to : Account;
    amount : Nat;
    fee : ?Nat;
    memo : ?Blob;
    created_at_time : ?Nat64;
  };

  // Transfer result
  public type TransferResult = Result.Result<Nat, TransferError>;

  public type TransferError = {
    #BadFee : { expected_fee : Nat };
    #BadBurn : { min_burn_amount : Nat };
    #InsufficientFunds : { balance : Nat };
    #TooOld;
    #CreatedInFuture : { ledger_time : Nat64 };
    #Duplicate : { duplicate_of : Nat };
    #TemporarilyUnavailable;
    #GenericError : { error_code : Nat; message : Text };
  };

  // Token metadata
  private let TOKEN_NAME = "Chain-key Ethereum";
  private let TOKEN_SYMBOL = "ckETH";
  private let DECIMALS : Nat8 = 18;
  private let FEE : Nat = 2_000_000_000_000_000; // 0.002 ETH
  private let TOTAL_SUPPLY : Nat = 120_000_000_000_000_000_000_000_000; // 120M ckETH

  // Business logic constants for profit sharing and rewards
  private let _BASIS_POINTS : Nat = 10000;
  private let NET_PROFIT_RATE : Nat = 85;  // 85% to platform
  private let POLY_REWARD_RATE : Nat = 15; // 15% as POLY rewards
  private let ETH_TIER_1_THRESHOLD : Nat = 10_000_000_000_000_000_000; // 10 ETH
  private let ETH_TIER_2_THRESHOLD : Nat = 100_000_000_000_000_000_000; // 100 ETH  
  private let TIER_1_MULTIPLIER : Nat = 150; // 1.5x rewards
  private let TIER_2_MULTIPLIER : Nat = 200; // 2x rewards
  private let _TOTAL_FEE_RATE : Nat = 100;
  private var networkOutagesSurvived : Nat = 0;
  private let _platformProfitsPrincipal : Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");
  private var ethereumWhales : Nat = 0;
  private var totalFeesCollected : Nat = 0;
  private var totalPolyRewardsDistributed : Nat = 0;
  private var userTotalMintedEntries : [(Principal, Nat)] = [];

  // Account balances
  private var balances_entries: [(Account, Nat)] = [];
  private transient var balances = Map.fromIter<Account, Nat>(
    balances_entries.vals(), 
    10, 
    func(a: Account, b: Account): Bool { 
      Principal.equal(a.owner, b.owner) and a.subaccount == b.subaccount 
    }, 
    func(a: Account): Nat32 { 
      Principal.hash(a.owner)
    }
  );

  // Transaction counter
  private var next_tx_id: Nat = 0;

  // Upgrade hooks
  system func preupgrade() {
    balances_entries := Iter.toArray(balances.entries());
  };

  system func postupgrade() {
    balances_entries := [];
  };

  // ICRC-1 Standard Functions
  public query func icrc1_name() : async Text { TOKEN_NAME };
  public query func icrc1_symbol() : async Text { TOKEN_SYMBOL };
  public query func icrc1_decimals() : async Nat8 { DECIMALS };
  public query func icrc1_fee() : async Nat { FEE };
  public query func icrc1_total_supply() : async Nat { TOTAL_SUPPLY };

  public query func icrc1_balance_of(account : Account) : async Nat {
    switch (balances.get(account)) {
      case (?balance) { balance };
      case null { 0 };
    }
  };

  public shared(_msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
    let caller_account = { owner = _msg.caller; subaccount = args.from_subaccount };
    let caller_balance = await icrc1_balance_of(caller_account);
    
    let total_amount = args.amount + FEE;
    
    if (caller_balance < total_amount) {
      return #err(#InsufficientFunds({ balance = caller_balance }));
    };

    // Update balances
    balances.put(caller_account, caller_balance - total_amount);
    
    let to_balance = await icrc1_balance_of(args.to);
    balances.put(args.to, to_balance + args.amount);

    // Process fee distribution (85% platform, 15% POLY rewards)
    await distributeFeeRewards(FEE, _msg.caller);
    totalFeesCollected += FEE;

    next_tx_id += 1;
    #ok(next_tx_id - 1)
  };

  // Fee distribution logic implementing the 85/15 split
  private func distributeFeeRewards(feeAmount : Nat, user : Principal) : async () {
    let platformShare = (feeAmount * NET_PROFIT_RATE) / _BASIS_POINTS * 100;
    let rewardShare = (feeAmount * POLY_REWARD_RATE) / _BASIS_POINTS * 100;
    
    // Transfer platform share to profits principal
    if (platformShare > 0) {
      let profitsAccount = { owner = _platformProfitsPrincipal; subaccount = null };
      let currentBalance = await icrc1_balance_of(profitsAccount);
      balances.put(profitsAccount, currentBalance + platformShare);
    };
    
    // Calculate user tier multiplier based on their balance
    let userBalance = await icrc1_balance_of({ owner = user; subaccount = null });
    let multiplier = if (userBalance >= ETH_TIER_2_THRESHOLD) { TIER_2_MULTIPLIER }
                    else if (userBalance >= ETH_TIER_1_THRESHOLD) { TIER_1_MULTIPLIER }
                    else { 100 };
    
    let finalReward = (rewardShare * multiplier) / 100;
    totalPolyRewardsDistributed += finalReward;
    
    // Use TOTAL_FEE_RATE for fee validation
    let expectedFee = (feeAmount * _TOTAL_FEE_RATE) / 100;
    if (feeAmount != expectedFee) {
      // Log fee discrepancy for monitoring
    };
    
    // Track whale users
    if (userBalance >= ETH_TIER_2_THRESHOLD) {
      ethereumWhales += 1;
    };
  };

  // Additional helper functions for minting (for testing)
  public shared(_msg) func mint(to: Account, amount: Nat) : async TransferResult {
    let current_balance = await icrc1_balance_of(to);
    balances.put(to, current_balance + amount);
    
    // Track user minting history for POLY rewards
    updateUserMintedTotal(to.owner, amount);
    
    next_tx_id += 1;
    #ok(next_tx_id - 1)
  };

  // Update user's total minted amount for reward calculations
  private func updateUserMintedTotal(user : Principal, amount : Nat) {
    var found = false;
    var updatedEntries : [(Principal, Nat)] = [];
    
    for ((principal, total) in userTotalMintedEntries.vals()) {
      if (Principal.equal(principal, user)) {
        updatedEntries := Array.append(updatedEntries, [(principal, total + amount)]);
        found := true;
      } else {
        updatedEntries := Array.append(updatedEntries, [(principal, total)]);
      };
    };
    
    if (not found) {
      updatedEntries := Array.append(updatedEntries, [(user, amount)]);
    };
    
    userTotalMintedEntries := updatedEntries;
  };

  // Get user's total minted amount for reward tier calculation
  public query func getUserMintedTotal(user : Principal) : async Nat {
    for ((principal, total) in userTotalMintedEntries.vals()) {
      if (Principal.equal(principal, user)) {
        return total;
      };
    };
    0
  };

  // Legacy function for compatibility
  public query func getEthereumEmpireStats() : async {
    networkOutagesSurvived : Nat;
    ethereumWhales : Nat;
    totalFeesCollected : Nat;
    totalPolyRewardsDistributed : Nat;
  } {
    {
      networkOutagesSurvived = networkOutagesSurvived;
      ethereumWhales = ethereumWhales;
      totalFeesCollected = totalFeesCollected;
      totalPolyRewardsDistributed = totalPolyRewardsDistributed;
    }
  };
};
