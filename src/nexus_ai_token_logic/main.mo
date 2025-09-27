import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Float "mo:base/Float";
import Array "mo:base/Array";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Buffer "mo:base/Buffer";

/**
 * NEXUS AI-Optimized ICO Canister
 * Revolutionary AI-powered token distribution system
 * Built on Internet Computer for infinite scalability
 */
actor NexusAIICO {

    // ============== TYPE DEFINITIONS ==============
    
    public type ICOPhase = {
        phase: Nat;
        pricePerToken: Float;
        tokensAvailable: Nat;
        tokensSold: Nat;
        startTime: Int;
        endTime: Int;
        active: Bool;
    };

    public type PurchaseRecord = {
        buyer: Principal;
        amount: Nat;
        tokensPurchased: Nat;
        phase: Nat;
        timestamp: Int;
        aiBonus: Float;
        transactionId: Text;
    };

    public type AIPrediction = {
        predictionId: Text;
        marketPair: Text;
        predictedPrice: Float;
        confidence: Float;
        timeframe: Int;
        bullish: Bool;
        timestamp: Int;
        resolved: Bool;
        accurate: Bool;
    };

    public type UserProfile = {
        principal: Principal;
        totalTokensPurchased: Nat;
        totalSpent: Float;
        aiPredictionsUsed: Nat;
        bonusTokensEarned: Nat;
        registrationTime: Int;
        walletType: Text;
    };

    // ============== STATE VARIABLES ==============

    private stable var totalSupply: Nat = 6_300_000;
    private stable var tokensDistributed: Nat = 0;
    private stable var currentPhase: Nat = 1;
    private stable var aiConfidenceScore: Float = 0.985; // 98.5%
    private stable var totalParticipants: Nat = 0;
    private stable var totalPredictions: Nat = 0;
    private stable var successfulPredictions: Nat = 0;

    // ICO Phase Configuration
    private stable var icoPhases: [ICOPhase] = [
        {
            phase = 1;
            pricePerToken = 3.50;
            tokensAvailable = 500_000;
            tokensSold = 0;
            startTime = 1725840000000000000; // September 9, 2025
            endTime = 1726444800000000000;   // Two weeks later
            active = true;
        },
        {
            phase = 2;
            pricePerToken = 4.50;
            tokensAvailable = 1_200_000;
            tokensSold = 0;
            startTime = 1726444800000000000;
            endTime = 1728259200000000000;   // Three weeks later
            active = false;
        },
        {
            phase = 3;
            pricePerToken = 6.00;
            tokensAvailable = 2_100_000;
            tokensSold = 0;
            startTime = 1728259200000000000;
            endTime = 1730678400000000000;   // Four weeks later
            active = false;
        },
        {
            phase = 4;
            pricePerToken = 7.00;
            tokensAvailable = 2_500_000;
            tokensSold = 0;
            startTime = 1730678400000000000;
            endTime = 0; // Open-ended
            active = false;
        }
    ];

    // Data Storage
    private var purchases = HashMap.HashMap<Text, PurchaseRecord>(100, Text.equal, Text.hash);
    private var userProfiles = HashMap.HashMap<Principal, UserProfile>(100, Principal.equal, Principal.hash);
    private var aiPredictions = HashMap.HashMap<Text, AIPrediction>(100, Text.equal, Text.hash);
    private var whitelistedUsers = HashMap.HashMap<Principal, Bool>(100, Principal.equal, Principal.hash);

    // ============== CORE ICO FUNCTIONS ==============

    /**
     * Purchase NEXUS tokens in current active phase
     */
    public func purchaseTokens(
        paymentAmount: Float,
        walletType: Text,
        referralCode: ?Text
    ) : async Result.Result<{tokensReceived: Nat; transactionId: Text; aiBonus: Float}, Text> {
        
        let currentTime = Time.now();
        let caller = Principal.toText(Principal.fromActor(NexusAIICO));
        
        // Get current active phase
        let activePhase = await getCurrentActivePhase();
        switch (activePhase) {
            case (null) { #err("No active ICO phase") };
            case (?phase) {
                
                // Calculate base tokens
                let baseTokens = Int.abs(Float.toInt(paymentAmount / phase.pricePerToken));
                
                // Apply AI bonus (5-15% based on confidence and timing)
                let aiBonus = calculateAIBonus(currentTime, phase.phase);
                let bonusTokens = Int.abs(Float.toInt(Float.fromInt(baseTokens) * aiBonus));
                let totalTokens = baseTokens + bonusTokens;
                
                // Check availability
                if (phase.tokensSold + totalTokens > phase.tokensAvailable) {
                    return #err("Insufficient tokens available in current phase");
                };
                
                // Generate transaction ID
                let transactionId = await generateTransactionId(caller, paymentAmount, currentTime);
                
                // Record purchase
                let purchaseRecord: PurchaseRecord = {
                    buyer = Principal.fromText(caller);
                    amount = Int.abs(Float.toInt(paymentAmount));
                    tokensPurchased = totalTokens;
                    phase = phase.phase;
                    timestamp = currentTime;
                    aiBonus = aiBonus;
                    transactionId = transactionId;
                };
                
                purchases.put(transactionId, purchaseRecord);
                
                // Update user profile
                await updateUserProfile(Principal.fromText(caller), totalTokens, paymentAmount, walletType);
                
                // Update phase statistics
                await updatePhaseStatistics(phase.phase, totalTokens);
                
                #ok({
                    tokensReceived = totalTokens;
                    transactionId = transactionId;
                    aiBonus = aiBonus;
                })
            };
        }
    };

    /**
     * Get AI market prediction for enhanced user experience
     */
    public func getAIPrediction(marketPair: Text, timeframe: Int) : async Result.Result<AIPrediction, Text> {
        
        if (aiConfidenceScore < 0.85) {
            return #err("AI confidence below minimum threshold");
        };
        
        let predictionId = await generatePredictionId(marketPair, timeframe);
        let currentTime = Time.now();
        
        // Simulate AI analysis (in production, this would call actual AI models)
        let prediction = await simulateAIAnalysis(marketPair, timeframe);
        
        let aiPrediction: AIPrediction = {
            predictionId = predictionId;
            marketPair = marketPair;
            predictedPrice = prediction.price;
            confidence = prediction.confidence;
            timeframe = timeframe;
            bullish = prediction.bullish;
            timestamp = currentTime;
            resolved = false;
            accurate = false;
        };
        
        aiPredictions.put(predictionId, aiPrediction);
        totalPredictions += 1;
        
        #ok(aiPrediction)
    };

    /**
     * Resolve AI prediction with actual market outcome
     */
    public func resolvePrediction(predictionId: Text, actualPrice: Float) : async Result.Result<Bool, Text> {
        
        switch (aiPredictions.get(predictionId)) {
            case (null) { #err("Prediction not found") };
            case (?prediction) {
                
                let accurate = if (prediction.bullish) {
                    actualPrice >= prediction.predictedPrice
                } else {
                    actualPrice <= prediction.predictedPrice
                };
                
                let updatedPrediction: AIPrediction = {
                    predictionId = prediction.predictionId;
                    marketPair = prediction.marketPair;
                    predictedPrice = prediction.predictedPrice;
                    confidence = prediction.confidence;
                    timeframe = prediction.timeframe;
                    bullish = prediction.bullish;
                    timestamp = prediction.timestamp;
                    resolved = true;
                    accurate = accurate;
                };
                
                aiPredictions.put(predictionId, updatedPrediction);
                
                if (accurate) {
                    successfulPredictions += 1;
                    // Update AI confidence based on accuracy
                    await updateAIConfidence();
                };
                
                #ok(accurate)
            };
        }
    };

    // ============== PHASE MANAGEMENT ==============

    /**
     * Get current active ICO phase
     */
    public func getCurrentActivePhase() : async ?ICOPhase {
        let currentTime = Time.now();
        
        for (phase in icoPhases.vals()) {
            if (phase.active and currentTime >= phase.startTime and 
                (phase.endTime == 0 or currentTime <= phase.endTime)) {
                return ?phase;
            };
        };
        
        null
    };

    /**
     * Advance to next ICO phase
     */
    public func advancePhase() : async Result.Result<ICOPhase, Text> {
        
        if (currentPhase >= 4) {
            return #err("All phases completed");
        };
        
        // Deactivate current phase
        let updatedPhases = Array.map<ICOPhase, ICOPhase>(icoPhases, func(phase) {
            if (phase.phase == currentPhase) {
                {
                    phase = phase.phase;
                    pricePerToken = phase.pricePerToken;
                    tokensAvailable = phase.tokensAvailable;
                    tokensSold = phase.tokensSold;
                    startTime = phase.startTime;
                    endTime = phase.endTime;
                    active = false;
                }
            } else if (phase.phase == currentPhase + 1) {
                {
                    phase = phase.phase;
                    pricePerToken = phase.pricePerToken;
                    tokensAvailable = phase.tokensAvailable;
                    tokensSold = phase.tokensSold;
                    startTime = Time.now();
                    endTime = phase.endTime;
                    active = true;
                }
            } else {
                phase
            }
        });
        
        icoPhases := updatedPhases;
        currentPhase += 1;
        
        switch (await getCurrentActivePhase()) {
            case (null) { #err("Failed to activate next phase") };
            case (?phase) { #ok(phase) };
        }
    };

    // ============== AI OPTIMIZATION FUNCTIONS ==============

    /**
     * Calculate AI bonus based on market conditions and timing
     */
    private func calculateAIBonus(timestamp: Int, phase: Nat) : Float {
        let baseBonus = 0.05; // 5% base AI bonus
        
        // Early bird bonus (first 48 hours of phase)
        let earlyBirdMultiplier = 1.2;
        
        // AI confidence multiplier
        let confidenceMultiplier = aiConfidenceScore;
        
        // Phase-specific multipliers
        let phaseMultiplier = switch (phase) {
            case (1) { 1.3 }; // 30% bonus for early adopters
            case (2) { 1.2 }; // 20% bonus
            case (3) { 1.1 }; // 10% bonus
            case (_) { 1.0 }; // No phase bonus for final phase
        };
        
        baseBonus * confidenceMultiplier * phaseMultiplier
    };

    /**
     * Update AI confidence based on prediction accuracy
     */
    private func updateAIConfidence() : async () {
        if (totalPredictions > 0) {
            let accuracy = Float.fromInt(successfulPredictions) / Float.fromInt(totalPredictions);
            
            // Exponential moving average for confidence updates
            aiConfidenceScore := (aiConfidenceScore * 0.9) + (accuracy * 0.1);
            
            // Ensure confidence stays within bounds
            if (aiConfidenceScore > 1.0) {
                aiConfidenceScore := 1.0;
            };
            if (aiConfidenceScore < 0.5) {
                aiConfidenceScore := 0.5;
            };
        };
    };

    /**
     * Simulate AI market analysis (placeholder for production AI models)
     */
    private func simulateAIAnalysis(marketPair: Text, timeframe: Int) : async {
        price: Float;
        confidence: Float;
        bullish: Bool;
    } {
        // This would integrate with actual AI models in production
        // For now, simulate based on current confidence and market conditions
        
        let basePrediction = switch (marketPair) {
            case ("BTC/USD") { 45000.0 };
            case ("ETH/USD") { 2500.0 };
            case ("ICP/USD") { 12.0 };
            case ("NEXUS/USD") { 5.25 }; // Average of phase prices
            case (_) { 100.0 };
        };
        
        // Add AI "intelligence" - slight price movement prediction
        let priceMovement = if (aiConfidenceScore > 0.9) { 1.05 } else { 0.98 };
        let predictedPrice = basePrediction * priceMovement;
        
        {
            price = predictedPrice;
            confidence = aiConfidenceScore;
            bullish = priceMovement > 1.0;
        }
    };

    // ============== UTILITY FUNCTIONS ==============

    /**
     * Generate unique transaction ID
     */
    private func generateTransactionId(buyer: Text, amount: Float, timestamp: Int) : async Text {
        buyer # "-" # Float.toText(amount) # "-" # Int.toText(timestamp)
    };

    /**
     * Generate unique prediction ID
     */
    private func generatePredictionId(marketPair: Text, timeframe: Int) : async Text {
        marketPair # "-" # Int.toText(timeframe) # "-" # Int.toText(Time.now())
    };

    /**
     * Update user profile with purchase information
     */
    private func updateUserProfile(
        user: Principal,
        tokens: Nat,
        amount: Float,
        walletType: Text
    ) : async () {
        
        switch (userProfiles.get(user)) {
            case (null) {
                let newProfile: UserProfile = {
                    principal = user;
                    totalTokensPurchased = tokens;
                    totalSpent = amount;
                    aiPredictionsUsed = 0;
                    bonusTokensEarned = 0;
                    registrationTime = Time.now();
                    walletType = walletType;
                };
                userProfiles.put(user, newProfile);
                totalParticipants += 1;
            };
            case (?existingProfile) {
                let updatedProfile: UserProfile = {
                    principal = existingProfile.principal;
                    totalTokensPurchased = existingProfile.totalTokensPurchased + tokens;
                    totalSpent = existingProfile.totalSpent + amount;
                    aiPredictionsUsed = existingProfile.aiPredictionsUsed;
                    bonusTokensEarned = existingProfile.bonusTokensEarned;
                    registrationTime = existingProfile.registrationTime;
                    walletType = walletType;
                };
                userProfiles.put(user, updatedProfile);
            };
        };
    };

    /**
     * Update phase statistics
     */
    private func updatePhaseStatistics(phase: Nat, tokensSold: Nat) : async () {
        tokensDistributed += tokensSold;
        
        let updatedPhases = Array.map<ICOPhase, ICOPhase>(icoPhases, func(p) {
            if (p.phase == phase) {
                {
                    phase = p.phase;
                    pricePerToken = p.pricePerToken;
                    tokensAvailable = p.tokensAvailable;
                    tokensSold = p.tokensSold + tokensSold;
                    startTime = p.startTime;
                    endTime = p.endTime;
                    active = p.active;
                }
            } else {
                p
            }
        });
        
        icoPhases := updatedPhases;
    };

    // ============== QUERY FUNCTIONS ==============

    /**
     * Get ICO statistics
     */
    public query func getICOStats() : async {
        totalSupply: Nat;
        tokensDistributed: Nat;
        currentPhase: Nat;
        totalParticipants: Nat;
        aiConfidenceScore: Float;
        predictionAccuracy: Float;
    } {
        let accuracy = if (totalPredictions > 0) {
            Float.fromInt(successfulPredictions) / Float.fromInt(totalPredictions)
        } else { 0.0 };

        {
            totalSupply = totalSupply;
            tokensDistributed = tokensDistributed;
            currentPhase = currentPhase;
            totalParticipants = totalParticipants;
            aiConfidenceScore = aiConfidenceScore;
            predictionAccuracy = accuracy;
        }
    };

    /**
     * Get user's profile and purchase history
     */
    public query func getUserProfile(user: Principal) : async ?UserProfile {
        userProfiles.get(user)
    };

    /**
     * Get all ICO phases information
     */
    public query func getAllPhases() : async [ICOPhase] {
        icoPhases
    };

    /**
     * Get AI prediction by ID
     */
    public query func getPrediction(predictionId: Text) : async ?AIPrediction {
        aiPredictions.get(predictionId)
    };

    // ============== ADMIN FUNCTIONS ==============

    /**
     * Add user to whitelist (admin only)
     */
    public func addToWhitelist(user: Principal) : async Result.Result<(), Text> {
        // In production, add proper admin authentication
        whitelistedUsers.put(user, true);
        #ok(())
    };

    /**
     * Emergency pause ICO (admin only)
     */
    public func pauseICO() : async Result.Result<(), Text> {
        // In production, add proper admin authentication
        let pausedPhases = Array.map<ICOPhase, ICOPhase>(icoPhases, func(phase) {
            {
                phase = phase.phase;
                pricePerToken = phase.pricePerToken;
                tokensAvailable = phase.tokensAvailable;
                tokensSold = phase.tokensSold;
                startTime = phase.startTime;
                endTime = phase.endTime;
                active = false;
            }
        });
        
        icoPhases := pausedPhases;
        #ok(())
    };
}
