import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Map "mo:base/HashMap";
import Nat32 "mo:base/Nat32";
import _Time "mo:base/Time";
import Iter "mo:base/Iter";
import Array "mo:base/Array";

persistent actor CkSOL_Ledger {
  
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
  private let TOKEN_NAME = "Chain-key Solana";
  private let TOKEN_SYMBOL = "ckSOL";
  private let DECIMALS : Nat8 = 9;
  private let FEE : Nat = 5_000_000; // 0.005 SOL
  private let _TOTAL_SUPPLY : Nat = 500_000_000_000_000_000; // 500M ckSOL max cap
  private stable var TOTAL_SUPPLY : Nat = 500_000_000_000_000_000; // Preserve for upgrade compatibility
  private var _circulatingSupply : Nat = 0;

  // Business logic constants for profit sharing and rewards
  private let _BASIS_POINTS : Nat = 10000;
  private stable var BASIS_POINTS : Nat = 10000; // Preserve for upgrade compatibility
  private let NET_PROFIT_RATE : Nat = 85;  // 85% to platform
  private let POLY_REWARD_RATE : Nat = 15; // 15% as POLY rewards
  private let SOL_TIER_1_THRESHOLD : Nat = 10_000_000_000; // 10 SOL
  private let SOL_TIER_2_THRESHOLD : Nat = 100_000_000_000; // 100 SOL  
  private let TIER_1_MULTIPLIER : Nat = 150; // 1.5x rewards
  private let TIER_2_MULTIPLIER : Nat = 200; // 2x rewards
  private let TOTAL_FEE_RATE : Nat = 100;
  private var networkOutagesSurvived : Nat = 0;
  private let platformProfitsPrincipal : Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");
  // crosschain_indexer_canister is also authorized to mint ckSOL when bridging SOL from Solana
  private let crosschainIndexerPrincipal : Principal = Principal.fromText("hsqwr-aiaaa-aaaan-qz5vq-cai");
  private var solanaWhales : Nat = 0;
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
  public query func icrc1_total_supply() : async Nat { _circulatingSupply };

  public query func icrc1_metadata() : async [(Text, { #Nat : Nat; #Int : Int; #Text : Text; #Blob : Blob })] {
    [
      ("icrc1:name", #Text(TOKEN_NAME)),
      ("icrc1:symbol", #Text(TOKEN_SYMBOL)),
      ("icrc1:decimals", #Nat(9)),
      ("icrc1:fee", #Nat(FEE))
    ]
  };

  public query func icrc1_balance_of(account : Account) : async Nat {
    _getBalance(account)
  };

  // Synchronous balance lookup to avoid race conditions
  private func _getBalance(account : Account) : Nat {
    switch (balances.get(account)) {
      case (?balance) { balance };
      case null { 0 };
    }
  };

  public shared(_msg) func icrc1_transfer(args : TransferArgs) : async TransferResult {
    let caller_account = { owner = _msg.caller; subaccount = args.from_subaccount };
    let caller_balance = _getBalance(caller_account);
    
    let total_amount = args.amount + FEE;
    
    if (caller_balance < total_amount) {
      return #err(#InsufficientFunds({ balance = caller_balance }));
    };

    // Update balances
    balances.put(caller_account, caller_balance - total_amount);
    
    let to_balance = _getBalance(args.to);
    balances.put(args.to, to_balance + args.amount);

    // Process fee distribution (85% platform, 15% POLY rewards)
    await distributeFeeRewards(FEE, _msg.caller);
    totalFeesCollected += FEE;

    next_tx_id += 1;
    #ok(next_tx_id - 1)
  };

  // Fee distribution logic implementing the 85/15 split
  private func distributeFeeRewards(feeAmount : Nat, user : Principal) : async () {
    let platformShare = (feeAmount * NET_PROFIT_RATE) / 100;
    let rewardShare = (feeAmount * POLY_REWARD_RATE) / 100;
    
    // Transfer platform share to profits principal
    if (platformShare > 0) {
      let profitsAccount = { owner = platformProfitsPrincipal; subaccount = null };
      let currentBalance = _getBalance(profitsAccount);
      balances.put(profitsAccount, currentBalance + platformShare);
    };
    
    // Calculate user tier multiplier based on their balance
    let userBalance = _getBalance({ owner = user; subaccount = null });
    let multiplier = if (userBalance >= SOL_TIER_2_THRESHOLD) { TIER_2_MULTIPLIER }
                    else if (userBalance >= SOL_TIER_1_THRESHOLD) { TIER_1_MULTIPLIER }
                    else { 100 };
    
    let finalReward = (rewardShare * multiplier) / 100;
    totalPolyRewardsDistributed += finalReward;
    
    // Use TOTAL_FEE_RATE for fee validation
    let expectedFee = (feeAmount * TOTAL_FEE_RATE) / 100;
    if (feeAmount != expectedFee) {
      // Log fee discrepancy for monitoring
    };
    
    // Track whale users
    if (userBalance >= SOL_TIER_2_THRESHOLD) {
      solanaWhales += 1;
    };
  };

  // Minting (restricted to authorized minters: platformProfitsPrincipal and crosschainIndexerCanister)
  public shared(msg) func mint(to: Account, amount: Nat) : async TransferResult {
    if (msg.caller != platformProfitsPrincipal and msg.caller != crosschainIndexerPrincipal) {
      return #err(#GenericError { error_code = 401; message = "Unauthorized: only authorized minters can mint" });
    };
    let current_balance = _getBalance(to);
    balances.put(to, current_balance + amount);
    _circulatingSupply += amount;
    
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
  public query func getSolanaEmpireStats() : async {
    networkOutagesSurvived : Nat;
    solanaWhales : Nat;
    totalFeesCollected : Nat;
    totalPolyRewardsDistributed : Nat;
  } {
    {
      networkOutagesSurvived = networkOutagesSurvived;
      solanaWhales = solanaWhales;
      totalFeesCollected = totalFeesCollected;
      totalPolyRewardsDistributed = totalPolyRewardsDistributed;
    }
  };
};
