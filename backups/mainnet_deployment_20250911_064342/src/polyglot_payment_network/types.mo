// UBER OF CRYPTO PAYMENTS - CORE DATA TYPES
// The foundational types for the Polyglot Payment Network (PPN)

import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Result "mo:base/Result";

module PaymentTypes {

    // ============================================================================
    // CORE ENUMS & TYPES
    // ============================================================================

    public type PaymentMethod = {
        #Venmo;
        #CashApp;
        #Zelle;
        #SEPA;
        #Revolut;
        #Wise;
        #Alipay;
        #WeChatPay;
        #UPI;
        #PIX;
        #MercadoPago;
        #MPesa;
        #Flutterwave;
        #Other: Text;
    };

    public type RequestStatus = {
        #Open;           // Available for validators to accept
        #Accepted;       // Validator accepted, awaiting payment
        #PaymentSent;    // Buyer claims payment sent
        #Confirmed;      // Validator confirmed payment received
        #Disputed;       // Dispute raised, requires arbitration
        #Completed;      // Successfully completed
        #Cancelled;      // Cancelled by buyer or timeout
        #Refunded;       // Refunded due to dispute resolution
    };

    public type ValidatorStatus = {
        #Online;         // Available to accept requests
        #Busy;           // Currently processing payments
        #Offline;        // Not available
        #Suspended;      // Temporarily suspended by network
        #Banned;         // Permanently banned for violations
    };

    // ============================================================================
    // GEOGRAPHIC & LOCATION
    // ============================================================================

    public type Location = {
        country: Text;
        region: Text;     // State/Province
        city: Text;
        latitude: ?Float;
        longitude: ?Float;
    };

    public type GeographicBounds = {
        maxDistanceKm: Nat;
        preferredRegions: [Text];
        restrictedCountries: [Text];
    };

    // ============================================================================
    // PAYMENT REQUEST SYSTEM
    // ============================================================================

    public type RequestId = Nat;

    public type PaymentRequest = {
        id: RequestId;
        buyer: Principal;
        amount: Nat;                    // Amount in ckUSDC (smallest units)
        fiatAmount: Nat;               // Amount in fiat currency (cents)
        currency: Text;                // "USD", "EUR", "GBP", etc.
        paymentMethods: [PaymentMethod]; // Accepted payment methods
        location: Location;
        maxFeePercent: Nat;           // Maximum fee willing to pay (basis points)
        timeoutMinutes: Nat;          // Auto-cancel after N minutes
        createdAt: Time.Time;
        status: RequestStatus;
        acceptedBy: ?Principal;       // Validator who accepted
        completedAt: ?Time.Time;
        metadata: [(Text, Text)];     // Additional key-value data
    };

    public type RequestDetails = {
        amount: Nat;
        fiatAmount: Nat;
        currency: Text;
        paymentMethods: [PaymentMethod];
        location: Location;
        maxFeePercent: Nat;
        timeoutMinutes: Nat;
        metadata: [(Text, Text)];
    };

    // ============================================================================
    // VALIDATOR SYSTEM
    // ============================================================================

    public type ValidatorId = Principal;

    public type ValidatorProfile = {
        id: Principal;
        displayName: Text;
        location: Location;
        supportedMethods: [PaymentMethod];
        supportedCurrencies: [Text];
        minAmount: Nat;               // Minimum transaction amount
        maxAmount: Nat;               // Maximum transaction amount
        dailyLimit: Nat;              // Maximum daily volume
        dailyProcessed: Nat;          // Amount processed today
        feeRate: Nat;                 // Fee in basis points (50 = 0.5%)
        status: ValidatorStatus;
        stakeAmount: Nat;             // ckUSDC staked
        reputation: ReputationScore;
        createdAt: Time.Time;
        lastActiveAt: Time.Time;
        responseTimeMinutes: Nat;     // Average response time
        completionRate: Nat;          // Percentage of successful completions
        totalTransactions: Nat;
        totalVolume: Nat;
        earnings: Nat;                // Total fees earned
        metadata: [(Text, Text)];
    };

    public type ReputationScore = {
        overall: Float;               // 0.0 to 5.0
        totalRatings: Nat;
        fiveStarCount: Nat;
        fourStarCount: Nat;
        threeStarCount: Nat;
        twoStarCount: Nat;
        oneStarCount: Nat;
        averageResponseTime: Nat;     // Minutes
        completionRate: Float;        // 0.0 to 1.0
        disputeRate: Float;           // 0.0 to 1.0
        lastUpdated: Time.Time;
    };

    // ============================================================================
    // ESCROW SYSTEM
    // ============================================================================

    public type EscrowId = Nat;

    public type EscrowState = {
        #Created;        // Escrow created, funds locked
        #PaymentSent;    // Buyer claims payment sent
        #Confirmed;      // Validator confirmed, funds released
        #Disputed;       // Dispute raised
        #Resolved;       // Dispute resolved
        #Refunded;       // Funds returned to buyer
        #Expired;        // Timeout reached
    };

    public type EscrowContract = {
        id: EscrowId;
        requestId: RequestId;
        buyer: Principal;
        validator: Principal;
        arbitrator: ?Principal;       // Assigned for disputes
        amount: Nat;                  // ckUSDC amount in escrow
        fee: Nat;                     // Validator fee
        state: EscrowState;
        createdAt: Time.Time;
        expiresAt: Time.Time;
        paymentProof: ?PaymentProof;
        signatures: [Signature];
        disputeId: ?DisputeId;
    };

    public type PaymentProof = {
        proofType: {
            #Screenshot;
            #TransactionId;
            #Receipt;
            #Other: Text;
        };
        data: Blob;                   // Image or document data
        description: Text;
        submittedBy: Principal;
        submittedAt: Time.Time;
        verified: Bool;
    };

    public type Signature = {
        signer: Principal;
        role: { #Buyer; #Validator; #Arbitrator };
        timestamp: Time.Time;
        action: { #Approve; #Dispute; #Resolve };
    };

    // ============================================================================
    // DISPUTE RESOLUTION
    // ============================================================================

    public type DisputeId = Nat;

    public type DisputeReason = {
        #PaymentNotReceived;
        #IncorrectAmount;
        #FraudulentProof;
        #ValidatorUnresponsive;
        #BuyerUnresponsive;
        #TechnicalIssue;
        #Other: Text;
    };

    public type DisputeStatus = {
        #Open;           // Dispute submitted, awaiting arbitration
        #UnderReview;    // Arbitrator assigned, reviewing evidence
        #VotingOpen;     // Community voting in progress
        #Resolved;       // Decision made, action taken
        #Appealed;       // Decision appealed to higher tier
        #Final;          // Final resolution, no more appeals
    };

    public type Dispute = {
        id: DisputeId;
        escrowId: EscrowId;
        claimant: Principal;         // Who raised the dispute
        defendant: Principal;        // Who is being disputed
        reason: DisputeReason;
        description: Text;
        evidence: [Evidence];
        arbitrator: ?Principal;
        status: DisputeStatus;
        createdAt: Time.Time;
        resolvedAt: ?Time.Time;
        resolution: ?DisputeResolution;
        communityVotes: [CommunityVote];
    };

    public type Evidence = {
        evidenceType: {
            #PaymentScreenshot;
            #BankStatement;
            #ChatLog;
            #TransactionHistory;
            #Other: Text;
        };
        data: Blob;
        description: Text;
        submittedBy: Principal;
        submittedAt: Time.Time;
    };

    public type DisputeResolution = {
        decision: {
            #FavorBuyer;      // Refund to buyer
            #FavorValidator;  // Release to validator
            #PartialRefund: Nat; // Partial refund amount
            #Escalate;        // Escalate to higher tier
        };
        reasoning: Text;
        resolvedBy: Principal;
        resolvedAt: Time.Time;
        communitySupport: Float;  // Percentage of community votes supporting
    };

    public type CommunityVote = {
        voter: Principal;
        stake: Nat;               // Voting power based on stake
        decision: {
            #FavorBuyer;
            #FavorValidator;
            #NeedMoreEvidence;
        };
        reasoning: ?Text;
        votedAt: Time.Time;
    };

    // ============================================================================
    // STAKING & REWARDS
    // ============================================================================

    public type StakeRecord = {
        validator: Principal;
        amount: Nat;              // ckUSDC staked
        stakedAt: Time.Time;
        lockedUntil: ?Time.Time; // Unstaking lock period
        slashingHistory: [SlashingEvent];
        totalRewards: Nat;
        claimedRewards: Nat;
    };

    public type SlashingEvent = {
        reason: {
            #DisputeLoss;
            #Misconduct;
            #Downtime;
            #FraudulentActivity;
        };
        amount: Nat;              // Amount slashed
        timestamp: Time.Time;
        evidence: Text;
    };

    public type RewardDistribution = {
        validator: Principal;
        period: { start: Time.Time; end: Time.Time };
        transactionFees: Nat;     // Fees from transactions
        stakingRewards: Nat;      // Protocol rewards for staking
        reputationBonus: Nat;     // Bonus for high reputation
        volumeBonus: Nat;         // Bonus for high volume
        totalReward: Nat;
        distributedAt: Time.Time;
    };

    // ============================================================================
    // NETWORK GOVERNANCE
    // ============================================================================

    public type ProposalId = Nat;

    public type ProposalType = {
        #ParameterChange: { parameter: Text; newValue: Text };
        #ValidatorSlashing: { validator: Principal; reason: Text };
        #NetworkUpgrade: { description: Text; codeHash: Text };
        #FeeAdjustment: { newFeeStructure: Text };
        #Other: Text;
    };

    public type Proposal = {
        id: ProposalId;
        proposer: Principal;
        proposalType: ProposalType;
        title: Text;
        description: Text;
        votingStartTime: Time.Time;
        votingEndTime: Time.Time;
        votesFor: Nat;            // Total stake voting for
        votesAgainst: Nat;        // Total stake voting against
        status: {
            #Open;                // Voting in progress
            #Passed;              // Proposal passed
            #Rejected;            // Proposal rejected
            #Executed;            // Proposal executed
        };
        votes: [(Principal, { stake: Nat; vote: Bool; timestamp: Time.Time })];
    };

    // ============================================================================
    // API RESPONSES & RESULTS
    // ============================================================================

    public type ApiError = {
        #NotFound: Text;
        #Unauthorized;
        #InsufficientStake;
        #InvalidAmount;
        #RequestExpired;
        #ValidatorUnavailable;
        #EscrowNotFound;
        #DisputeNotFound;
        #InvalidSignature;
        #InternalError: Text;
    };

    public type RequestResult = Result.Result<PaymentRequest, ApiError>;
    public type ValidatorResult = Result.Result<ValidatorProfile, ApiError>;
    public type EscrowResult = Result.Result<EscrowContract, ApiError>;
    public type DisputeResult = Result.Result<Dispute, ApiError>;

    public type ValidatorMatch = {
        validator: ValidatorProfile;
        estimatedFee: Nat;        // Estimated fee for this transaction
        responseTime: Nat;        // Expected response time in minutes
        distance: ?Float;         // Distance in km if location available
        compatibility: Float;     // 0.0-1.0 compatibility score
    };

    public type NetworkStats = {
        totalValidators: Nat;
        activeValidators: Nat;
        totalStaked: Nat;
        dailyVolume: Nat;
        monthlyVolume: Nat;
        averageFee: Float;
        averageResponseTime: Nat;
        successRate: Float;
        totalTransactions: Nat;
        totalFees: Nat;
        lastUpdated: Time.Time;
    };

    // ============================================================================
    // UTILITY FUNCTIONS
    // ============================================================================

    public func isValidPaymentMethod(method: PaymentMethod) : Bool {
        switch(method) {
            case (#Venmo or #CashApp or #Zelle or #SEPA or #Revolut or #Wise or 
                  #Alipay or #WeChatPay or #UPI or #PIX or #MercadoPago or 
                  #MPesa or #Flutterwave) true;
            case (#Other(text)) text.size() > 0 and text.size() <= 50;
        }
    };

    public func calculateFee(amount: Nat, feeRate: Nat) : Nat {
        // feeRate is in basis points (e.g., 50 = 0.5%)
        (amount * feeRate) / 10000
    };

    public func isValidCurrency(currency: Text) : Bool {
        switch(currency) {
            case ("USD" or "EUR" or "GBP" or "CAD" or "AUD" or "JPY" or 
                  "CNY" or "INR" or "BRL" or "MXN" or "KES") true;
            case (_) false;
        }
    };

    public func formatAmount(amount: Nat, currency: Text) : Text {
        let decimals = switch(currency) {
            case ("JPY" or "KRW") 0;  // No decimal places
            case (_) 2;               // Most currencies use 2 decimal places
        };
        
        if (decimals == 0) {
            Nat.toText(amount)
        } else {
            let wholePart = amount / (10 ** decimals);
            let fractionalPart = amount % (10 ** decimals);
            Nat.toText(wholePart) # "." # 
            (if (fractionalPart < 10) "0" else "") # Nat.toText(fractionalPart)
        }
    };
}
