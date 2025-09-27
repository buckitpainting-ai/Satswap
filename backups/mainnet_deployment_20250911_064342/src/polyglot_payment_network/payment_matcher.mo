// UBER OF CRYPTO PAYMENTS - PAYMENT MATCHER CANISTER
// Core payment matching system for the Polyglot Payment Network (PPN)

import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";
import Array "mo:base/Array";
import Buffer "mo:base/Buffer";
import HashMap "mo:base/HashMap";
import Debug "mo:base/Debug";
import Types "./types";

actor PaymentMatcher {

    // ============================================================================
    // STATE MANAGEMENT
    // ============================================================================

    private stable var nextRequestId: Nat = 1;
    private stable var requestsEntries: [(Types.RequestId, Types.PaymentRequest)] = [];
    private stable var validatorsEntries: [(Principal, Types.ValidatorProfile)] = [];
    
    private var requests = HashMap.fromIter<Types.RequestId, Types.PaymentRequest>(
        requestsEntries.vals(), requestsEntries.size(), func(x, y) = x == y, func(x) = x
    );
    
    private var validators = HashMap.fromIter<Principal, Types.ValidatorProfile>(
        validatorsEntries.vals(), validatorsEntries.size(), Principal.equal, Principal.hash
    );

    // ============================================================================
    // SYSTEM UPGRADE HOOKS
    // ============================================================================

    system func preupgrade() {
        requestsEntries := requests.entries() |> Iter.toArray(_);
        validatorsEntries := validators.entries() |> Iter.toArray(_);
    };

    system func postupgrade() {
        requestsEntries := [];
        validatorsEntries := [];
    };

    // ============================================================================
    // PAYMENT REQUEST MANAGEMENT
    // ============================================================================

    public shared(msg) func postBuyRequest(details: Types.RequestDetails) : async Types.RequestResult {
        let caller = msg.caller;
        
        // Validate request details
        if (details.amount == 0) {
            return #err(#InvalidAmount);
        };
        
        if (details.fiatAmount == 0) {
            return #err(#InvalidAmount);
        };
        
        if (not Types.isValidCurrency(details.currency)) {
            return #err(#NotFound("Invalid currency"));
        };
        
        if (details.paymentMethods.size() == 0) {
            return #err(#NotFound("No payment methods specified"));
        };
        
        // Create new payment request
        let requestId = nextRequestId;
        nextRequestId += 1;
        
        let request: Types.PaymentRequest = {
            id = requestId;
            buyer = caller;
            amount = details.amount;
            fiatAmount = details.fiatAmount;
            currency = details.currency;
            paymentMethods = details.paymentMethods;
            location = details.location;
            maxFeePercent = details.maxFeePercent;
            timeoutMinutes = details.timeoutMinutes;
            createdAt = Time.now();
            status = #Open;
            acceptedBy = null;
            completedAt = null;
            metadata = details.metadata;
        };
        
        requests.put(requestId, request);
        
        Debug.print("New payment request created: " # Nat.toText(requestId) # 
                   " for " # Nat.toText(details.amount) # " ckUSDC");
        
        #ok(request)
    };

    public query func getRequest(requestId: Types.RequestId) : async Types.RequestResult {
        switch (requests.get(requestId)) {
            case (?request) #ok(request);
            case null #err(#NotFound("Request not found"));
        }
    };

    public query func getOpenRequests() : async [Types.PaymentRequest] {
        let openRequests = Buffer.Buffer<Types.PaymentRequest>(0);
        
        for ((id, request) in requests.entries()) {
            if (request.status == #Open) {
                // Check if request has timed out
                let now = Time.now();
                let timeoutNanos = request.timeoutMinutes * 60 * 1_000_000_000;
                
                if (now - request.createdAt < timeoutNanos) {
                    openRequests.add(request);
                }
            }
        };
        
        Buffer.toArray(openRequests)
    };

    public shared(msg) func cancelRequest(requestId: Types.RequestId) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (requests.get(requestId)) {
            case (?request) {
                if (request.buyer != caller) {
                    return #err(#Unauthorized);
                };
                
                if (request.status != #Open and request.status != #Accepted) {
                    return #err(#NotFound("Request cannot be cancelled"));
                };
                
                let updatedRequest = {
                    request with 
                    status = #Cancelled;
                    completedAt = ?Time.now();
                };
                
                requests.put(requestId, updatedRequest);
                #ok(true)
            };
            case null #err(#NotFound("Request not found"));
        }
    };

    // ============================================================================
    // VALIDATOR MANAGEMENT
    // ============================================================================

    public shared(msg) func registerValidator(profile: Types.ValidatorProfile) : async Types.ValidatorResult {
        let caller = msg.caller;
        
        // Validate minimum stake requirement
        if (profile.stakeAmount < 10_000_000_000) { // 10K ckUSDC minimum
            return #err(#InsufficientStake);
        };
        
        // Create validator profile
        let validatorProfile = {
            profile with 
            id = caller;
            createdAt = Time.now();
            lastActiveAt = Time.now();
            status = #Online;
            totalTransactions = 0;
            totalVolume = 0;
            earnings = 0;
            dailyProcessed = 0;
            reputation = {
                overall = 5.0;
                totalRatings = 0;
                fiveStarCount = 0;
                fourStarCount = 0;
                threeStarCount = 0;
                twoStarCount = 0;
                oneStarCount = 0;
                averageResponseTime = 5;
                completionRate = 1.0;
                disputeRate = 0.0;
                lastUpdated = Time.now();
            };
        };
        
        validators.put(caller, validatorProfile);
        
        Debug.print("New validator registered: " # Principal.toText(caller));
        
        #ok(validatorProfile)
    };

    public shared(msg) func updateValidatorStatus(status: Types.ValidatorStatus) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (validators.get(caller)) {
            case (?validator) {
                let updatedValidator = {
                    validator with 
                    status = status;
                    lastActiveAt = Time.now();
                };
                
                validators.put(caller, updatedValidator);
                #ok(true)
            };
            case null #err(#NotFound("Validator not found"));
        }
    };

    public query func getValidator(validatorId: Principal) : async Types.ValidatorResult {
        switch (validators.get(validatorId)) {
            case (?validator) #ok(validator);
            case null #err(#NotFound("Validator not found"));
        }
    };

    public query func getAvailableValidators() : async [Types.ValidatorProfile] {
        let availableValidators = Buffer.Buffer<Types.ValidatorProfile>(0);
        
        for ((id, validator) in validators.entries()) {
            if (validator.status == #Online and 
                validator.dailyProcessed < validator.dailyLimit) {
                availableValidators.add(validator);
            }
        };
        
        Buffer.toArray(availableValidators)
    };

    // ============================================================================
    // SMART MATCHING ALGORITHM
    // ============================================================================

    public query func findMatchingValidators(requestId: Types.RequestId) : async [Types.ValidatorMatch] {
        switch (requests.get(requestId)) {
            case (?request) {
                let matches = Buffer.Buffer<Types.ValidatorMatch>(0);
                
                for ((id, validator) in validators.entries()) {
                    // Check basic availability
                    if (validator.status != #Online or 
                        validator.dailyProcessed >= validator.dailyLimit) {
                        continue;
                    };
                    
                    // Check amount limits
                    if (request.amount < validator.minAmount or 
                        request.amount > validator.maxAmount) {
                        continue;
                    };
                    
                    // Check payment method compatibility
                    let hasCompatibleMethod = Array.find<Types.PaymentMethod>(
                        request.paymentMethods,
                        func(method) = Array.find<Types.PaymentMethod>(
                            validator.supportedMethods,
                            func(supported) = method == supported
                        ) != null
                    ) != null;
                    
                    if (not hasCompatibleMethod) {
                        continue;
                    };
                    
                    // Check currency support
                    let supportsCurrency = Array.find<Text>(
                        validator.supportedCurrencies,
                        func(currency) = currency == request.currency
                    ) != null;
                    
                    if (not supportsCurrency) {
                        continue;
                    };
                    
                    // Calculate compatibility score
                    let compatibility = calculateCompatibility(request, validator);
                    
                    // Calculate estimated fee
                    let estimatedFee = Types.calculateFee(request.amount, validator.feeRate);
                    
                    // Calculate distance (if location data available)
                    let distance = calculateDistance(request.location, validator.location);
                    
                    let match: Types.ValidatorMatch = {
                        validator = validator;
                        estimatedFee = estimatedFee;
                        responseTime = validator.responseTimeMinutes;
                        distance = distance;
                        compatibility = compatibility;
                    };
                    
                    matches.add(match);
                };
                
                // Sort by compatibility score (highest first)
                let sortedMatches = Array.sort<Types.ValidatorMatch>(
                    Buffer.toArray(matches),
                    func(a, b) = if (a.compatibility > b.compatibility) { #less } 
                                else if (a.compatibility < b.compatibility) { #greater }
                                else { #equal }
                );
                
                sortedMatches
            };
            case null [];
        }
    };

    // ============================================================================
    // REQUEST ACCEPTANCE & PROCESSING
    // ============================================================================

    public shared(msg) func acceptRequest(requestId: Types.RequestId) : async Result.Result<Types.PaymentRequest, Types.ApiError> {
        let caller = msg.caller;
        
        // Verify validator is registered and available
        switch (validators.get(caller)) {
            case (?validator) {
                if (validator.status != #Online) {
                    return #err(#ValidatorUnavailable);
                };
                
                if (validator.dailyProcessed >= validator.dailyLimit) {
                    return #err(#ValidatorUnavailable);
                };
            };
            case null return #err(#NotFound("Validator not registered"));
        };
        
        // Get and validate request
        switch (requests.get(requestId)) {
            case (?request) {
                if (request.status != #Open) {
                    return #err(#RequestExpired);
                };
                
                // Check if request has timed out
                let now = Time.now();
                let timeoutNanos = request.timeoutMinutes * 60 * 1_000_000_000;
                
                if (now - request.createdAt >= timeoutNanos) {
                    // Mark as expired
                    let expiredRequest = {
                        request with 
                        status = #Cancelled;
                        completedAt = ?now;
                    };
                    requests.put(requestId, expiredRequest);
                    return #err(#RequestExpired);
                };
                
                // Accept the request
                let acceptedRequest = {
                    request with 
                    status = #Accepted;
                    acceptedBy = ?caller;
                };
                
                requests.put(requestId, acceptedRequest);
                
                // Update validator status to busy
                switch (validators.get(caller)) {
                    case (?validator) {
                        let updatedValidator = {
                            validator with 
                            status = #Busy;
                            lastActiveAt = now;
                        };
                        validators.put(caller, updatedValidator);
                    };
                    case null {}; // Should not happen
                };
                
                Debug.print("Request " # Nat.toText(requestId) # " accepted by " # Principal.toText(caller));
                
                #ok(acceptedRequest)
            };
            case null #err(#NotFound("Request not found"));
        }
    };

    public shared(msg) func markPaymentSent(requestId: Types.RequestId) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (requests.get(requestId)) {
            case (?request) {
                if (request.buyer != caller) {
                    return #err(#Unauthorized);
                };
                
                if (request.status != #Accepted) {
                    return #err(#NotFound("Request not in accepted state"));
                };
                
                let updatedRequest = {
                    request with status = #PaymentSent;
                };
                
                requests.put(requestId, updatedRequest);
                #ok(true)
            };
            case null #err(#NotFound("Request not found"));
        }
    };

    public shared(msg) func confirmPaymentReceived(requestId: Types.RequestId) : async Result.Result<Bool, Types.ApiError> {
        let caller = msg.caller;
        
        switch (requests.get(requestId)) {
            case (?request) {
                switch (request.acceptedBy) {
                    case (?validator) {
                        if (validator != caller) {
                            return #err(#Unauthorized);
                        };
                    };
                    case null return #err(#NotFound("Request not accepted"));
                };
                
                if (request.status != #PaymentSent) {
                    return #err(#NotFound("Payment not marked as sent"));
                };
                
                let now = Time.now();
                let completedRequest = {
                    request with 
                    status = #Completed;
                    completedAt = ?now;
                };
                
                requests.put(requestId, completedRequest);
                
                // Update validator statistics
                switch (validators.get(caller)) {
                    case (?validator) {
                        let fee = Types.calculateFee(request.amount, validator.feeRate);
                        let updatedValidator = {
                            validator with 
                            status = #Online;
                            lastActiveAt = now;
                            totalTransactions = validator.totalTransactions + 1;
                            totalVolume = validator.totalVolume + request.amount;
                            earnings = validator.earnings + fee;
                            dailyProcessed = validator.dailyProcessed + request.amount;
                        };
                        validators.put(caller, updatedValidator);
                    };
                    case null {}; // Should not happen
                };
                
                Debug.print("Payment confirmed for request " # Nat.toText(requestId));
                
                #ok(true)
            };
            case null #err(#NotFound("Request not found"));
        }
    };

    // ============================================================================
    // NETWORK STATISTICS
    // ============================================================================

    public query func getNetworkStats() : async Types.NetworkStats {
        var totalValidators: Nat = 0;
        var activeValidators: Nat = 0;
        var totalStaked: Nat = 0;
        var totalTransactions: Nat = 0;
        var totalFees: Nat = 0;
        var totalFeeRates: Nat = 0;
        var totalResponseTimes: Nat = 0;
        var completedTransactions: Nat = 0;
        
        // Calculate validator statistics
        for ((id, validator) in validators.entries()) {
            totalValidators += 1;
            if (validator.status == #Online) {
                activeValidators += 1;
            };
            totalStaked += validator.stakeAmount;
            totalTransactions += validator.totalTransactions;
            totalFees += validator.earnings;
            totalFeeRates += validator.feeRate;
            totalResponseTimes += validator.responseTimeMinutes;
        };
        
        // Calculate request statistics
        var dailyVolume: Nat = 0;
        var monthlyVolume: Nat = 0;
        let now = Time.now();
        let dayNanos: Int = 24 * 60 * 60 * 1_000_000_000;
        let monthNanos: Int = 30 * dayNanos;
        
        for ((id, request) in requests.entries()) {
            if (request.status == #Completed) {
                completedTransactions += 1;
                
                switch (request.completedAt) {
                    case (?completedTime) {
                        if (now - completedTime < dayNanos) {
                            dailyVolume += request.amount;
                        };
                        if (now - completedTime < monthNanos) {
                            monthlyVolume += request.amount;
                        };
                    };
                    case null {};
                };
            }
        };
        
        // Calculate averages
        let averageFee = if (totalValidators > 0) {
            Float.fromInt(totalFeeRates) / Float.fromInt(totalValidators) / 100.0
        } else { 0.0 };
        
        let averageResponseTime = if (totalValidators > 0) {
            totalResponseTimes / totalValidators
        } else { 0 };
        
        let successRate = if (totalTransactions > 0) {
            Float.fromInt(completedTransactions) / Float.fromInt(totalTransactions)
        } else { 1.0 };
        
        {
            totalValidators = totalValidators;
            activeValidators = activeValidators;
            totalStaked = totalStaked;
            dailyVolume = dailyVolume;
            monthlyVolume = monthlyVolume;
            averageFee = averageFee;
            averageResponseTime = averageResponseTime;
            successRate = successRate;
            totalTransactions = totalTransactions;
            totalFees = totalFees;
            lastUpdated = now;
        }
    };

    // ============================================================================
    // UTILITY FUNCTIONS
    // ============================================================================

    private func calculateCompatibility(request: Types.PaymentRequest, validator: Types.ValidatorProfile) : Float {
        var score: Float = 0.0;
        
        // Reputation score (40% of total)
        score += validator.reputation.overall * 0.08;
        
        // Response time (20% of total) - lower is better
        let responseScore = if (validator.responseTimeMinutes <= 5) { 1.0 }
                           else if (validator.responseTimeMinutes <= 15) { 0.8 }
                           else if (validator.responseTimeMinutes <= 30) { 0.6 }
                           else { 0.4 };
        score += responseScore * 0.2;
        
        // Fee competitiveness (20% of total) - lower is better
        let estimatedFee = Types.calculateFee(request.amount, validator.feeRate);
        let feePercent = Float.fromInt(estimatedFee * 10000) / Float.fromInt(request.amount);
        let feeScore = if (feePercent <= 50.0) { 1.0 }        // 0.5%
                      else if (feePercent <= 100.0) { 0.8 }   // 1.0%
                      else if (feePercent <= 150.0) { 0.6 }   // 1.5%
                      else { 0.4 };
        score += feeScore * 0.2;
        
        // Completion rate (10% of total)
        score += validator.reputation.completionRate * 0.1;
        
        // Transaction volume history (10% of total)
        let volumeScore = if (validator.totalVolume > 1_000_000_000_000) { 1.0 }      // >1M ckUSDC
                         else if (validator.totalVolume > 100_000_000_000) { 0.8 }     // >100K ckUSDC
                         else if (validator.totalVolume > 10_000_000_000) { 0.6 }      // >10K ckUSDC
                         else { 0.4 };
        score += volumeScore * 0.1;
        
        score
    };

    private func calculateDistance(loc1: Types.Location, loc2: Types.Location) : ?Float {
        switch (loc1.latitude, loc1.longitude, loc2.latitude, loc2.longitude) {
            case (?lat1, ?lon1, ?lat2, ?lon2) {
                // Simplified distance calculation (Haversine formula approximation)
                let earthRadiusKm: Float = 6371.0;
                let dLat = (lat2 - lat1) * 3.14159 / 180.0;
                let dLon = (lon2 - lon1) * 3.14159 / 180.0;
                
                let a = dLat * dLat / 4.0 + dLon * dLon / 4.0;
                let c = 2.0 * earthRadiusKm;
                let distance = c * a; // Simplified calculation
                
                ?distance
            };
            case (_, _, _, _) null;
        }
    };
}
