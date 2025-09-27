// 🚀 FUNNAI TOKEN CANISTER BACKUP - September 15, 2025
// Original P2P Fiat Ramp and Token System
// Backed up before converting canister to DNS Resolver

import HashMap "mo:base/HashMap";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Int "mo:base/Int";
import Debug "mo:base/Debug";
import Nat "mo:base/Nat";
import Float "mo:base/Float";

actor FunnAIToken {

  // Token metadata
  private let tokenName = "FunnAI";
  private let tokenSymbol = "FUNN";
  private let tokenDecimals = 8;
  private let totalSupply = 1000000 * 100000000; // 1M tokens with 8 decimals

  // Stable storage for balances
  private stable var balancesEntries: [(Principal, Nat)] = [];
  private var balances = HashMap.fromIter<Principal, Nat>(balancesEntries.vals(), 10, Principal.equal, Principal.hash);

  // Transaction types for P2P fiat ramp
  public type TransactionType = {
    #BuyOrder;
    #SellOrder;
    #Escrow;
    #Release;
    #Dispute;
  };

  // P2P transaction record
  public type P2PTransaction = {
    id: Nat;
    transactionType: TransactionType;
    buyer: Principal;
    seller: Principal;
    amount: Nat; // Amount in tokens
    fiatAmount: Float; // Amount in fiat currency
    currency: Text; // "USD", "EUR", etc.
    status: Text; // "pending", "escrowed", "completed", "disputed"
    createdAt: Int;
    completedAt: ?Int;
    paymentMethod: Text; // "bank_transfer", "paypal", "cash", etc.
    notes: Text;
  };

  // Stable storage for P2P transactions
  private stable var p2pTransactionsEntries: [(Nat, P2PTransaction)] = [];
  private var p2pTransactions = HashMap.fromIter<Nat, P2PTransaction>(p2pTransactionsEntries.vals(), 10, func(a: Nat, b: Nat) : Bool { a == b }, func(a: Nat) : Nat32 { Nat32.fromNat(a) });
  private stable var nextTransactionId: Nat = 1;

  // Liquidity providers for P2P marketplace
  public type LiquidityProvider = {
    principal: Principal;
    availableTokens: Nat;
    preferredCurrencies: [Text];
    paymentMethods: [Text];
    reputation: Float; // 0.0 to 5.0 rating
    totalTransactions: Nat;
    isActive: Bool;
  };

  private stable var liquidityProvidersEntries: [(Principal, LiquidityProvider)] = [];
  private var liquidityProviders = HashMap.fromIter<Principal, LiquidityProvider>(liquidityProvidersEntries.vals(), 10, Principal.equal, Principal.hash);

  // Initialize with some supply for the deployer
  public func init() : async () {
    let deployer = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Replace with actual deployer
    balances.put(deployer, totalSupply);
  };

  // Standard token functions
  public query func getName() : async Text { tokenName };
  public query func getSymbol() : async Text { tokenSymbol };
  public query func getDecimals() : async Nat { tokenDecimals };
  public query func getTotalSupply() : async Nat { totalSupply };

  public query func balanceOf(account: Principal) : async Nat {
    switch (balances.get(account)) {
      case (?balance) { balance };
      case (null) { 0 };
    }
  };

  public func transfer(to: Principal, amount: Nat) : async Result.Result<(), Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // This should use msg.caller in real implementation
    
    let fromBalance = switch (balances.get(caller)) {
      case (?balance) { balance };
      case (null) { 0 };
    };

    if (fromBalance < amount) {
      return #err("Insufficient balance");
    };

    balances.put(caller, fromBalance - amount);
    
    let toBalance = switch (balances.get(to)) {
      case (?balance) { balance };
      case (null) { 0 };
    };
    
    balances.put(to, toBalance + amount);
    #ok(())
  };

  // P2P Fiat Ramp Functions

  public func createBuyOrder(
    tokenAmount: Nat,
    fiatAmount: Float,
    currency: Text,
    paymentMethod: Text,
    notes: Text
  ) : async Result.Result<Nat, Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    let transaction = {
      id = nextTransactionId;
      transactionType = #BuyOrder;
      buyer = caller;
      seller = Principal.fromText("aaaaa-aa"); // Placeholder, will be filled when matched
      amount = tokenAmount;
      fiatAmount = fiatAmount;
      currency = currency;
      status = "pending";
      createdAt = Time.now();
      completedAt = null;
      paymentMethod = paymentMethod;
      notes = notes;
    };

    p2pTransactions.put(nextTransactionId, transaction);
    nextTransactionId += 1;
    
    #ok(transaction.id)
  };

  public func createSellOrder(
    tokenAmount: Nat,
    fiatAmount: Float,
    currency: Text,
    paymentMethod: Text,
    notes: Text
  ) : async Result.Result<Nat, Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    // Check if seller has enough tokens
    let sellerBalance = switch (balances.get(caller)) {
      case (?balance) { balance };
      case (null) { 0 };
    };

    if (sellerBalance < tokenAmount) {
      return #err("Insufficient token balance");
    };

    let transaction = {
      id = nextTransactionId;
      transactionType = #SellOrder;
      buyer = Principal.fromText("aaaaa-aa"); // Placeholder, will be filled when matched
      seller = caller;
      amount = tokenAmount;
      fiatAmount = fiatAmount;
      currency = currency;
      status = "pending";
      createdAt = Time.now();
      completedAt = null;
      paymentMethod = paymentMethod;
      notes = notes;
    };

    p2pTransactions.put(nextTransactionId, transaction);
    nextTransactionId += 1;
    
    #ok(transaction.id)
  };

  public func matchOrder(transactionId: Nat) : async Result.Result<(), Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    switch (p2pTransactions.get(transactionId)) {
      case (?transaction) {
        switch (transaction.transactionType) {
          case (#BuyOrder) {
            // Caller wants to sell to this buy order
            let sellerBalance = switch (balances.get(caller)) {
              case (?balance) { balance };
              case (null) { 0 };
            };

            if (sellerBalance < transaction.amount) {
              return #err("Insufficient token balance to fulfill order");
            };

            let updatedTransaction = {
              transaction with
              seller = caller;
              status = "matched";
            };
            
            p2pTransactions.put(transactionId, updatedTransaction);
            #ok(())
          };
          case (#SellOrder) {
            // Caller wants to buy from this sell order
            let updatedTransaction = {
              transaction with
              buyer = caller;
              status = "matched";
            };
            
            p2pTransactions.put(transactionId, updatedTransaction);
            #ok(())
          };
          case (_) {
            #err("Cannot match this transaction type")
          };
        }
      };
      case (null) {
        #err("Transaction not found")
      };
    }
  };

  public func escrowTokens(transactionId: Nat) : async Result.Result<(), Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    switch (p2pTransactions.get(transactionId)) {
      case (?transaction) {
        if (transaction.seller != caller) {
          return #err("Only seller can escrow tokens");
        };

        if (transaction.status != "matched") {
          return #err("Transaction must be matched before escrow");
        };

        // Move tokens to escrow (simplified - in real implementation, use proper escrow account)
        let sellerBalance = switch (balances.get(caller)) {
          case (?balance) { balance };
          case (null) { 0 };
        };

        if (sellerBalance < transaction.amount) {
          return #err("Insufficient balance");
        };

        balances.put(caller, sellerBalance - transaction.amount);
        // In real implementation, move to escrow account

        let updatedTransaction = {
          transaction with
          status = "escrowed";
        };
        
        p2pTransactions.put(transactionId, updatedTransaction);
        #ok(())
      };
      case (null) {
        #err("Transaction not found")
      };
    }
  };

  public func releaseEscrow(transactionId: Nat) : async Result.Result<(), Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    switch (p2pTransactions.get(transactionId)) {
      case (?transaction) {
        if (transaction.buyer != caller) {
          return #err("Only buyer can release escrow");
        };

        if (transaction.status != "escrowed") {
          return #err("Tokens must be escrowed before release");
        };

        // Release tokens to buyer
        let buyerBalance = switch (balances.get(caller)) {
          case (?balance) { balance };
          case (null) { 0 };
        };

        balances.put(caller, buyerBalance + transaction.amount);

        let updatedTransaction = {
          transaction with
          status = "completed";
          completedAt = ?Time.now();
        };
        
        p2pTransactions.put(transactionId, updatedTransaction);
        #ok(())
      };
      case (null) {
        #err("Transaction not found")
      };
    }
  };

  // Query functions for P2P marketplace
  public query func getOpenOrders() : async [P2PTransaction] {
    let allTransactions = p2pTransactions.entries() |> Iter.toArray(_);
    Array.mapFilter<(Nat, P2PTransaction), P2PTransaction>(
      allTransactions,
      func((_, transaction)) {
        if (transaction.status == "pending") {
          ?transaction
        } else {
          null
        }
      }
    )
  };

  public query func getMyTransactions(user: Principal) : async [P2PTransaction] {
    let allTransactions = p2pTransactions.entries() |> Iter.toArray(_);
    Array.mapFilter<(Nat, P2PTransaction), P2PTransaction>(
      allTransactions,
      func((_, transaction)) {
        if (transaction.buyer == user or transaction.seller == user) {
          ?transaction
        } else {
          null
        }
      }
    )
  };

  public func registerLiquidityProvider(
    availableTokens: Nat,
    preferredCurrencies: [Text],
    paymentMethods: [Text]
  ) : async Result.Result<(), Text> {
    let caller = Principal.fromText("rdmx6-jaaaa-aaaah-qdrya-cai"); // Should use msg.caller
    
    let provider = {
      principal = caller;
      availableTokens = availableTokens;
      preferredCurrencies = preferredCurrencies;
      paymentMethods = paymentMethods;
      reputation = 0.0;
      totalTransactions = 0;
      isActive = true;
    };

    liquidityProviders.put(caller, provider);
    #ok(())
  };

  public query func getLiquidityProviders() : async [LiquidityProvider] {
    let allProviders = liquidityProviders.entries() |> Iter.toArray(_);
    Array.map<(Principal, LiquidityProvider), LiquidityProvider>(
      allProviders,
      func((_, provider)) { provider }
    )
  };

  // System functions for upgrade persistence
  system func preupgrade() {
    balancesEntries := Iter.toArray(balances.entries());
    p2pTransactionsEntries := Iter.toArray(p2pTransactions.entries());
    liquidityProvidersEntries := Iter.toArray(liquidityProviders.entries());
  };

  system func postupgrade() {
    balances := HashMap.fromIter<Principal, Nat>(balancesEntries.vals(), 10, Principal.equal, Principal.hash);
    p2pTransactions := HashMap.fromIter<Nat, P2PTransaction>(p2pTransactionsEntries.vals(), 10, func(a: Nat, b: Nat) : Bool { a == b }, func(a: Nat) : Nat32 { Nat32.fromNat(a) });
    liquidityProviders := HashMap.fromIter<Principal, LiquidityProvider>(liquidityProvidersEntries.vals(), 10, Principal.equal, Principal.hash);
    
    // Clear entries after loading
    balancesEntries := [];
    p2pTransactionsEntries := [];
    liquidityProvidersEntries := [];
  };
}
