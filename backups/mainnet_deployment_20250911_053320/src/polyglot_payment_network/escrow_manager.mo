// UBER OF CRYPTO PAYMENTS - ESCROW MANAGER CANISTER
// Multi-signature escrow system for secure P2P transactions

import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Debug "mo:base/Debug";
import Iter "mo:base/Iter";
import Nat "mo:base/Nat";
import Types "./types";

actor EscrowManager {

    // ============================================================================
    // STATE MANAGEMENT
    // ============================================================================

    private stable var nextEscrowId: Nat = 1;
    private stable var escrowsEntries: [(Types.EscrowId, Types.EscrowContract)] = [];
    private stable var arbitratorsEntries: [(Principal, ArbitratorProfile)] = [];
    
    private var escrows = HashMap.fromIter<Types.EscrowId, Types.EscrowContract>(
        escrowsEntries.vals(), escrowsEntries.size(), func(x, y) = x == y, func(x) = x
    );
    
    private var arbitrators = HashMap.fromIter<Principal, ArbitratorProfile>(
        arbitratorsEntries.vals(), arbitratorsEntries.size(), Principal.equal, Principal.hash
    );

    // ============================================================================
    // ADDITIONAL TYPES FOR ESCROW SYSTEM
    // ============================================================================

    type ArbitratorProfile = {
        id: Principal;
        totalCases: Nat;
        successfulResolutions: Nat;
        averageResolutionTime: Nat; // hours
        reputation: Float;
        stakeAmount: Nat;
        isActive: Bool;
        specializations: [Text]; // "payment_disputes", "fraud_cases", etc.
        registeredAt: Time.Time;
    };

    type EscrowAction = {
        #Create;
        #FundsDeposited;
        #PaymentProofSubmitted;
        #Released;
        #Disputed;
        #Resolved;
        #Refunded;
        #Expired;
    };

    type EscrowEvent = {
        action: EscrowAction;
        actor: Principal;
        timestamp: Time.Time;
        details: Text;
        txHash: ?Text;
    };

    // ============================================================================
    // SYSTEM UPGRADE HOOKS
    // ============================================================================

    system func preupgrade() {
        escrowsEntries := escrows.entries() |> Iter.toArray(_);
        arbitratorsEntries := arbitrators.entries() |> Iter.toArray(_);
    };

    system func postupgrade() {
        escrowsEntries := [];
        arbitratorsEntries := [];
    };

    // ============================================================================
    // ESCROW CREATION & MANAGEMENT
    // ============================================================================

    public shared(msg) func createEscrow(
        requestId: Types.RequestId,
        buyer: Principal,
        validator: Principal,
        amount: Nat,
        feeRate: Nat
    ) : async Types.EscrowResult {
        let caller = msg.caller;
        
        // Validate that caller is authorized (could be PaymentMatcher canister)
        // For now, we'll allow any caller but in production we'd restrict this
        
        if (amount == 0) {
            return #err(#InvalidAmount);
        };
        
        let escrowId = nextEscrowId;
        nextEscrowId += 1;
        
        let fee = Types.calculateFee(amount, feeRate);
        let now = Time.now();
        let expirationTime = now + (24 * 60 * 60 * 1_000_000_000); // 24 hours
        
        let escrow: Types.EscrowContract = {
            id = escrowId;
            requestId = requestId;
            buyer = buyer;
            validator = validator;
            arbitrator = null; // Assigned if dispute occurs
            amount = amount;
            fee = fee;
            state = #Created;
            createdAt = now;
            expiresAt = expirationTime;
            paymentProof = null;
            signatures = [];
            disputeId = null;
        };
        
        escrows.put(escrowId, escrow);
        
        Debug.print("Escrow created: " # Nat.toText(escrowId) # 
                   " for " # Nat.toText(amount) # " ckUSDC");
        
        #ok(escrow)
    };

    public shared(msg) func depositFunds(escrowId: Types.EscrowId) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                if (escrow.buyer != caller) {
                    return #err(#Unauthorized);
                };
                
                if (escrow.state != #Created) {
                    return #err(#NotFound("Escrow not in created state"));
                };
                
                // In real implementation, we would:
                // 1. Transfer ckUSDC from buyer to escrow canister
                // 2. Verify the transfer was successful
                // For now, we'll simulate this
                
                let updatedEscrow = {
                    escrow with state = #PaymentSent;
                };
                
                escrows.put(escrowId, updatedEscrow);
                
                Debug.print("Funds deposited to escrow: " # Nat.toText(escrowId));
                #ok(true)
            };
            case null #err(#EscrowNotFound);
        }
    };

    public shared(msg) func submitPaymentProof(
        escrowId: Types.EscrowId,
        proof: Types.PaymentProof
    ) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                if (escrow.buyer != caller) {
                    return #err(#Unauthorized);
                };
                
                if (escrow.state != #PaymentSent) {
                    return #err(#NotFound("Escrow not ready for payment proof"));
                };
                
                let updatedEscrow = {
                    escrow with 
                    paymentProof = ?proof;
                };
                
                escrows.put(escrowId, updatedEscrow);
                
                Debug.print("Payment proof submitted for escrow: " # Nat.toText(escrowId));
                #ok(true)
            };
            case null #err(#EscrowNotFound);
        }
    };

    public shared(msg) func confirmPaymentReceived(escrowId: Types.EscrowId) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                if (escrow.validator != caller) {
                    return #err(#Unauthorized);
                };
                
                if (escrow.state != #PaymentSent) {
                    return #err(#NotFound("No payment proof submitted"));
                };
                
                switch (escrow.paymentProof) {
                    case (?proof) {
                        // Validator confirms payment received
                        let now = Time.now();
                        let confirmSignature: Types.Signature = {
                            signer = caller;
                            role = #Validator;
                            timestamp = now;
                            action = #Approve;
                        };
                        
                        let updatedSignatures = Array.append<Types.Signature>(
                            escrow.signatures, 
                            [confirmSignature]
                        );
                        
                        let completedEscrow = {
                            escrow with 
                            state = #Confirmed;
                            signatures = updatedSignatures;
                        };
                        
                        escrows.put(escrowId, completedEscrow);
                        
                        // In real implementation, we would:
                        // 1. Transfer (amount - fee) ckUSDC to buyer
                        // 2. Transfer fee ckUSDC to validator
                        // 3. Record the transactions
                        
                        Debug.print("Payment confirmed, escrow completed: " # Nat.toText(escrowId));
                        #ok(true)
                    };
                    case null #err(#NotFound("No payment proof available"));
                };
            };
            case null #err(#EscrowNotFound);
        }
    };

    // ============================================================================
    // DISPUTE MANAGEMENT
    // ============================================================================

    public shared(msg) func raiseDispute(
        escrowId: Types.EscrowId,
        reason: Types.DisputeReason,
        description: Text
    ) : async Result.Result<Types.DisputeId, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                // Verify caller is involved in the escrow
                if (escrow.buyer != caller and escrow.validator != caller) {
                    return #err(#Unauthorized);
                };
                
                // Check if escrow is in a disputable state
                switch (escrow.state) {
                    case (#PaymentSent or #Confirmed) {};
                    case (_) return #err(#NotFound("Escrow not in disputable state"));
                };
                
                // Assign arbitrator
                let arbitrator = await selectArbitrator();
                
                let disputeId = await createDispute(escrowId, caller, reason, description);
                
                let disputeSignature: Types.Signature = {
                    signer = caller;
                    role = if (caller == escrow.buyer) { #Buyer } else { #Validator };
                    timestamp = Time.now();
                    action = #Dispute;
                };
                
                let updatedSignatures = Array.append<Types.Signature>(
                    escrow.signatures, 
                    [disputeSignature]
                );
                
                let disputedEscrow = {
                    escrow with 
                    state = #Disputed;
                    arbitrator = arbitrator;
                    disputeId = ?disputeId;
                    signatures = updatedSignatures;
                };
                
                escrows.put(escrowId, disputedEscrow);
                
                Debug.print("Dispute raised for escrow: " # Nat.toText(escrowId) # 
                           " Dispute ID: " # Nat.toText(disputeId));
                
                #ok(disputeId)
            };
            case null #err(#EscrowNotFound);
        }
    };

    public shared(msg) func resolveDispute(
        escrowId: Types.EscrowId,
        decision: Types.DisputeResolution
    ) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                // Verify caller is the assigned arbitrator
                switch (escrow.arbitrator) {
                    case (?arbitrator) {
                        if (arbitrator != caller) {
                            return #err(#Unauthorized);
                        };
                    };
                    case null return #err(#NotFound("No arbitrator assigned"));
                };
                
                if (escrow.state != #Disputed) {
                    return #err(#NotFound("Escrow not in disputed state"));
                };
                
                let now = Time.now();
                let resolutionSignature: Types.Signature = {
                    signer = caller;
                    role = #Arbitrator;
                    timestamp = now;
                    action = #Resolve;
                };
                
                let updatedSignatures = Array.append<Types.Signature>(
                    escrow.signatures, 
                    [resolutionSignature]
                );
                
                // Execute the resolution
                let newState = switch (decision.decision) {
                    case (#FavorBuyer) #Refunded;
                    case (#FavorValidator) #Resolved;
                    case (#PartialRefund(_)) #Resolved;
                    case (#Escalate) #Disputed; // Keep in disputed state for escalation
                };
                
                let resolvedEscrow = {
                    escrow with 
                    state = newState;
                    signatures = updatedSignatures;
                };
                
                escrows.put(escrowId, resolvedEscrow);
                
                // In real implementation, we would execute the fund transfers
                // based on the resolution decision
                
                Debug.print("Dispute resolved for escrow: " # Nat.toText(escrowId));
                #ok(true)
            };
            case null #err(#EscrowNotFound);
        }
    };

    // ============================================================================
    // AUTOMATIC TIMEOUT HANDLING
    // ============================================================================

    public func processExpiredEscrows() : async Nat {
        let now = Time.now();
        var processedCount: Nat = 0;
        
        for ((id, escrow) in escrows.entries()) {
            if (now >= escrow.expiresAt and escrow.state == #PaymentSent) {
                // Auto-release to validator if buyer doesn't respond
                let expiredEscrow = {
                    escrow with 
                    state = #Resolved;
                };
                
                escrows.put(id, expiredEscrow);
                processedCount += 1;
                
                Debug.print("Escrow auto-expired: " # Nat.toText(id));
            }
        };
        
        processedCount
    };

    // ============================================================================
    // ARBITRATOR MANAGEMENT
    // ============================================================================

    public shared(msg) func registerArbitrator(
        stakeAmount: Nat,
        specializations: [Text]
    ) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        if (stakeAmount < 50_000_000_000) { // 50K ckUSDC minimum for arbitrators
            return #err(#InsufficientStake);
        };
        
        let arbitratorProfile: ArbitratorProfile = {
            id = caller;
            totalCases = 0;
            successfulResolutions = 0;
            averageResolutionTime = 24; // 24 hours default
            reputation = 5.0;
            stakeAmount = stakeAmount;
            isActive = true;
            specializations = specializations;
            registeredAt = Time.now();
        };
        
        arbitrators.put(caller, arbitratorProfile);
        
        Debug.print("New arbitrator registered: " # Principal.toText(caller));
        #ok(true)
    };

    private func selectArbitrator() : async ?Principal {
        // Find available arbitrators with highest reputation
        var bestArbitrator: ?Principal = null;
        var bestReputation: Float = 0.0;
        
        for ((id, arbitrator) in arbitrators.entries()) {
            if (arbitrator.isActive and arbitrator.reputation > bestReputation) {
                bestArbitrator := ?id;
                bestReputation := arbitrator.reputation;
            }
        };
        
        bestArbitrator
    };

    private func createDispute(
        escrowId: Types.EscrowId,
        claimant: Principal,
        reason: Types.DisputeReason,
        description: Text
    ) : async Types.DisputeId {
        // This would integrate with the DisputeResolver canister
        // For now, we'll return a mock dispute ID
        escrowId * 1000 + 1 // Simple dispute ID generation
    };

    // ============================================================================
    // MULTI-SIGNATURE OPERATIONS
    // ============================================================================

    public shared(msg) func addSignature(
        escrowId: Types.EscrowId,
        action: { #Approve; #Dispute; #Resolve }
    ) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                // Verify caller is authorized to sign
                let role = if (caller == escrow.buyer) { ?#Buyer }
                          else if (caller == escrow.validator) { ?#Validator }
                          else switch (escrow.arbitrator) {
                              case (?arb) if (arb == caller) { ?#Arbitrator };
                              case (_) null;
                          };
                
                switch (role) {
                    case (?validRole) {
                        let signature: Types.Signature = {
                            signer = caller;
                            role = validRole;
                            timestamp = Time.now();
                            action = action;
                        };
                        
                        // Check if signature already exists from this signer
                        let existingSignature = Array.find<Types.Signature>(
                            escrow.signatures,
                            func(sig) = sig.signer == caller and sig.action == action
                        );
                        
                        if (existingSignature != null) {
                            return #err(#NotFound("Signature already exists"));
                        };
                        
                        let updatedSignatures = Array.append<Types.Signature>(
                            escrow.signatures, 
                            [signature]
                        );
                        
                        let updatedEscrow = {
                            escrow with signatures = updatedSignatures;
                        };
                        
                        escrows.put(escrowId, updatedEscrow);
                        
                        // Check if we have enough signatures to proceed
                        await checkAndExecuteMultiSig(escrowId);
                        
                        #ok(true)
                    };
                    case null #err(#Unauthorized);
                };
            };
            case null #err(#EscrowNotFound);
        }
    };

    private func checkAndExecuteMultiSig(escrowId: Types.EscrowId) : async () {
        switch (escrows.get(escrowId)) {
            case (?escrow) {
                let approvalSignatures = Array.filter<Types.Signature>(
                    escrow.signatures,
                    func(sig) = sig.action == #Approve
                );
                
                // For 2-of-3 multisig, we need 2 approval signatures
                if (approvalSignatures.size() >= 2) {
                    let completedEscrow = {
                        escrow with state = #Resolved;
                    };
                    
                    escrows.put(escrowId, completedEscrow);
                    
                    Debug.print("Multi-sig threshold reached, escrow completed: " # Nat.toText(escrowId));
                }
            };
            case null {};
        }
    };

    // ============================================================================
    // QUERY FUNCTIONS
    // ============================================================================

    public query func getEscrow(escrowId: Types.EscrowId) : async Types.EscrowResult {
        switch (escrows.get(escrowId)) {
            case (?escrow) #ok(escrow);
            case null #err(#EscrowNotFound);
        }
    };

    public query func getEscrowsByUser(user: Principal) : async [Types.EscrowContract] {
        let userEscrows = Buffer.Buffer<Types.EscrowContract>(0);
        
        for ((id, escrow) in escrows.entries()) {
            if (escrow.buyer == user or escrow.validator == user) {
                userEscrows.add(escrow);
            }
        };
        
        Buffer.toArray(userEscrows)
    };

    public query func getActiveEscrows() : async [Types.EscrowContract] {
        let activeEscrows = Buffer.Buffer<Types.EscrowContract>(0);
        
        for ((id, escrow) in escrows.entries()) {
            switch (escrow.state) {
                case (#Created or #PaymentSent or #Disputed) {
                    activeEscrows.add(escrow);
                };
                case (_) {};
            }
        };
        
        Buffer.toArray(activeEscrows)
    };

    public query func getEscrowStats() : async {
        totalEscrows: Nat;
        activeEscrows: Nat;
        completedEscrows: Nat;
        disputedEscrows: Nat;
        totalValueLocked: Nat;
        averageResolutionTime: Nat;
    } {
        var totalEscrows: Nat = 0;
        var activeEscrows: Nat = 0;
        var completedEscrows: Nat = 0;
        var disputedEscrows: Nat = 0;
        var totalValueLocked: Nat = 0;
        var totalResolutionTime: Nat = 0;
        var resolvedCount: Nat = 0;
        
        for ((id, escrow) in escrows.entries()) {
            totalEscrows += 1;
            
            switch (escrow.state) {
                case (#Created or #PaymentSent) {
                    activeEscrows += 1;
                    totalValueLocked += escrow.amount;
                };
                case (#Disputed) {
                    disputedEscrows += 1;
                    totalValueLocked += escrow.amount;
                };
                case (#Confirmed or #Resolved) {
                    completedEscrows += 1;
                    // Calculate resolution time
                    let resolutionTime = (Time.now() - escrow.createdAt) / (60 * 60 * 1_000_000_000); // hours
                    totalResolutionTime += Int.abs(resolutionTime);
                    resolvedCount += 1;
                };
                case (_) {};
            }
        };
        
        let averageResolutionTime = if (resolvedCount > 0) {
            totalResolutionTime / resolvedCount
        } else { 0 };
        
        {
            totalEscrows = totalEscrows;
            activeEscrows = activeEscrows;
            completedEscrows = completedEscrows;
            disputedEscrows = disputedEscrows;
            totalValueLocked = totalValueLocked;
            averageResolutionTime = averageResolutionTime;
        }
    };
}
