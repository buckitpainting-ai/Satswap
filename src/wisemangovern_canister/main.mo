import Debug "mo:base/Debug";
import Cycles "mo:base/ExperimentalCycles";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Nat "mo:base/Nat";

// Motoko source for Wiseman Govern Canister
persistent actor WisemanGovern {
  
  // Owner-only cycles withdrawal function
  public shared(msg) func withdrawCycles(amount: Nat) : async Result.Result<Nat, Text> {
    // Check if caller is owner
    let owner = "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae";
    if (msg.caller != Principal.fromText(owner)) {
      return #err("Only owner can withdraw cycles");
    };
    
    // Check available cycles
    let available = Cycles.balance();
    if (amount > available) {
      return #err("Insufficient cycles available");
    };
    
    // Accept cycles to withdraw
    let accepted = Cycles.accept<system>(amount);
    
    Debug.print("Withdrew " # Nat.toText(amount) # " cycles from governance canister");
    #ok(accepted)
  };
  
  // Check cycles balance
  public query func getCyclesBalance() : async Nat {
    Cycles.balance()
  };
  
  // Governance placeholder functions
  public query func getGovernanceStatus() : async Text {
    "Governance canister active with cycles available for future governance features"
  };
}
