import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Map "mo:base/HashMap";
import Nat32 "mo:base/Nat32";
import _Time "mo:base/Time";
import Iter "mo:base/Iter";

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
  private stable let TOKEN_NAME = "Chain-key Ethereum";
  private stable let TOKEN_SYMBOL = "ckETH";
  private stable let DECIMALS : Nat8 = 18;
  private stable let FEE : Nat = 2_000_000_000_000_000; // 0.002 ETH
  private stable let TOTAL_SUPPLY : Nat = 120_000_000_000_000_000_000_000_000; // 120M ckETH

  // Account balances
  private stable var balances_entries: [(Account, Nat)] = [];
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
  private stable var next_tx_id: Nat = 0;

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

    next_tx_id += 1;
    #ok(next_tx_id - 1)
  };

  // Additional helper functions for minting (for testing)
  public shared(_msg) func mint(to: Account, amount: Nat) : async TransferResult {
    let current_balance = await icrc1_balance_of(to);
    balances.put(to, current_balance + amount);
    next_tx_id += 1;
    #ok(next_tx_id - 1)
  };
};
