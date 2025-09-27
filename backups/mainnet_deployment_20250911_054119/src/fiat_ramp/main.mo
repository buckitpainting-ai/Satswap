import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Result "mo:base/Result";
import HashMap "mo:base/HashMap";
import Text "mo:base/Text";
import Float "mo:base/Float";
import Option "mo:base/Option";
import Debug "mo:base/Debug";

/**
 * ZenSwap Fiat On/Off Ramp Service
 * Interfaces with Transak API to provide branded fiat experience
 */
actor FiatRampService {
    
    // Types
    public type FiatCurrency = Text; // 'USD', 'EUR', etc.
    public type CryptoCurrency = Text; // 'ETH', 'BTC', etc.
    public type Network = Text; // 'ethereum', 'polygon', etc.
    
    public type TransactionType = {
        #Buy;
        #Sell;
    };
    
    public type TransactionStatus = {
        #Pending;
        #Processing;
        #Completed;
        #Failed;
        #Cancelled;
        #KYCRequired;
    };
    
    public type PaymentMethod = {
        #CreditDebitCard;
        #BankTransfer;
        #ApplePay;
        #GooglePay;
        #SEPA;
        #Sofort;
        #Ideal;
    };
    
    public type FiatQuote = {
        quoteId: Text;
        fiatAmount: Float;
        fiatCurrency: FiatCurrency;
        cryptoAmount: Float;
        cryptoSymbol: CryptoCurrency;
        exchangeRate: Float;
        transakFee: Float;
        networkFee: Float;
        zenCommission: Float; // Our commission
        totalFees: Float;
        netAmount: Float;
        validUntil: Int;
        paymentMethods: [PaymentMethod];
        processingTime: Text; // "5-10 minutes"
    };
    
    public type FiatTransaction = {
        id: Text;
        userId: Principal;
        transactionType: TransactionType;
        status: TransactionStatus;
        
        // Quote details
        quote: FiatQuote;
        
        // Transaction details
        walletAddress: ?Text; // For buy transactions
        depositAddress: ?Text; // For sell transactions
        transactionHash: ?Text;
        
        // Transak details
        transakOrderId: ?Text;
        transakStatus: ?Text;
        
        // Timing
        createdAt: Int;
        updatedAt: Int;
        completedAt: ?Int;
        
        // Failure info
        failureReason: ?Text;
        retryCount: Nat;
    };
    
    public type KYCStatus = {
        isVerified: Bool;
        verificationLevel: Text; // 'basic', 'intermediate', 'full'
        dailyLimit: Float;
        monthlyLimit: Float;
        requiredDocuments: [Text];
        rejectionReason: ?Text;
    };
    
    public type UserLocation = {
        country: Text;
        region: Text;
        currency: FiatCurrency;
    };
    
    // State
    private stable var transactionIdCounter: Nat = 0;
    private var transactions = HashMap.HashMap<Text, FiatTransaction>(100, Text.equal, Text.hash);
    private var userKYCStatus = HashMap.HashMap<Principal, KYCStatus>(100, Principal.equal, Principal.hash);
    private var userTransactionHistory = HashMap.HashMap<Principal, [Text]>(100, Principal.equal, Principal.hash);
    
    // Configuration
    private let TRANSAK_API_KEY = "your-transak-api-key"; // Set via environment
    private let TRANSAK_SECRET = "your-transak-secret"; // Set via environment
    private let ZEN_COMMISSION_RATE: Float = 0.005; // 0.5% commission
    private let MAX_TRANSACTION_AMOUNT: Float = 50000.0;
    private let MIN_TRANSACTION_AMOUNT: Float = 50.0;
    
    /**
     * Get buy quote from Transak
     */
    public func getBuyQuote(
        fiatAmount: Float,
        fiatCurrency: FiatCurrency,
        cryptoSymbol: CryptoCurrency,
        network: Network,
        userLocation: UserLocation,
        paymentMethod: PaymentMethod
    ): async Result.Result<FiatQuote, Text> {
        
        // Validate inputs
        if (fiatAmount < MIN_TRANSACTION_AMOUNT or fiatAmount > MAX_TRANSACTION_AMOUNT) {
            return #err("Amount must be between $" # Float.toText(MIN_TRANSACTION_AMOUNT) # " and $" # Float.toText(MAX_TRANSACTION_AMOUNT));
        };
        
        try {
            // Make HTTP call to Transak API
            let transakResponse = await callTransakQuoteAPI({
                fiatAmount = fiatAmount;
                fiatCurrency = fiatCurrency;
                cryptoCurrency = cryptoSymbol;
                network = network;
                country = userLocation.country;
                paymentMethod = paymentMethod;
            });
            
            // Calculate our commission
            let zenCommission = fiatAmount * ZEN_COMMISSION_RATE;
            let totalFees = transakResponse.transakFee + transakResponse.networkFee + zenCommission;
            
            let quote: FiatQuote = {
                quoteId = generateQuoteId();
                fiatAmount = fiatAmount;
                fiatCurrency = fiatCurrency;
                cryptoAmount = transakResponse.cryptoAmount;
                cryptoSymbol = cryptoSymbol;
                exchangeRate = transakResponse.exchangeRate;
                transakFee = transakResponse.transakFee;
                networkFee = transakResponse.networkFee;
                zenCommission = zenCommission;
                totalFees = totalFees;
                netAmount = transakResponse.cryptoAmount;
                validUntil = Time.now() + (15 * 60 * 1_000_000_000); // 15 minutes
                paymentMethods = transakResponse.availablePaymentMethods;
                processingTime = transakResponse.processingTime;
            };
            
            #ok(quote)
        } catch (error) {
            Debug.print("Transak API error: " # debug_show(error));
            #err("Unable to get quote from provider. Please try again.")
        }
    };
    
    /**
     * Get sell quote from Transak
     */
    public func getSellQuote(
        cryptoAmount: Float,
        cryptoSymbol: CryptoCurrency,
        fiatCurrency: FiatCurrency,
        network: Network,
        userLocation: UserLocation
    ): async Result.Result<FiatQuote, Text> {
        
        try {
            let transakResponse = await callTransakSellQuoteAPI({
                cryptoAmount = cryptoAmount;
                cryptoCurrency = cryptoSymbol;
                fiatCurrency = fiatCurrency;
                network = network;
                country = userLocation.country;
            });
            
            let zenCommission = transakResponse.fiatAmount * ZEN_COMMISSION_RATE;
            let totalFees = transakResponse.transakFee + transakResponse.networkFee + zenCommission;
            let netFiatAmount = transakResponse.fiatAmount - totalFees;
            
            let quote: FiatQuote = {
                quoteId = generateQuoteId();
                fiatAmount = netFiatAmount;
                fiatCurrency = fiatCurrency;
                cryptoAmount = cryptoAmount;
                cryptoSymbol = cryptoSymbol;
                exchangeRate = transakResponse.exchangeRate;
                transakFee = transakResponse.transakFee;
                networkFee = transakResponse.networkFee;
                zenCommission = zenCommission;
                totalFees = totalFees;
                netAmount = netFiatAmount;
                validUntil = Time.now() + (15 * 60 * 1_000_000_000);
                paymentMethods = []; // Not applicable for sell
                processingTime = transakResponse.processingTime;
            };
            
            #ok(quote)
        } catch (error) {
            Debug.print("Transak sell quote error: " # debug_show(error));
            #err("Unable to get sell quote. Please try again.")
        }
    };
    
    /**
     * Create buy transaction
     */
    public func createBuyTransaction(
        caller: Principal,
        quoteId: Text,
        walletAddress: Text,
        paymentMethod: PaymentMethod
    ): async Result.Result<FiatTransaction, Text> {
        
        // Validate quote is still valid
        // In production, you'd store quotes temporarily
        
        // Check KYC status
        let kycStatus = getUserKYCStatus(caller);
        if (not kycStatus.isVerified) {
            return #err("KYC verification required for this transaction amount.");
        };
        
        try {
            transactionIdCounter += 1;
            let transactionId = "zen_buy_" # Nat.toText(transactionIdCounter);
            
            // Create order with Transak
            let transakOrder = await createTransakBuyOrder({
                quoteId = quoteId;
                walletAddress = walletAddress;
                paymentMethod = paymentMethod;
                webhookUrl = "https://your-webhook-endpoint.com/transak";
            });
            
            // Create mock quote for now (in production, retrieve stored quote)
            let mockQuote: FiatQuote = {
                quoteId = quoteId;
                fiatAmount = 1000.0;
                fiatCurrency = "USD";
                cryptoAmount = 0.4;
                cryptoSymbol = "ETH";
                exchangeRate = 2500.0;
                transakFee = 30.0;
                networkFee = 15.0;
                zenCommission = 5.0;
                totalFees = 50.0;
                netAmount = 0.4;
                validUntil = Time.now() + (15 * 60 * 1_000_000_000);
                paymentMethods = [#CreditDebitCard];
                processingTime = "5-10 minutes";
            };
            
            let transaction: FiatTransaction = {
                id = transactionId;
                userId = caller;
                transactionType = #Buy;
                status = #Pending;
                quote = mockQuote;
                walletAddress = ?walletAddress;
                depositAddress = null;
                transactionHash = null;
                transakOrderId = ?transakOrder.orderId;
                transakStatus = ?transakOrder.status;
                createdAt = Time.now();
                updatedAt = Time.now();
                completedAt = null;
                failureReason = null;
                retryCount = 0;
            };
            
            // Store transaction
            transactions.put(transactionId, transaction);
            
            // Add to user's transaction history
            addTransactionToUserHistory(caller, transactionId);
            
            #ok(transaction)
        } catch (error) {
            Debug.print("Create buy transaction error: " # debug_show(error));
            #err("Failed to create buy transaction. Please try again.")
        }
    };
    
    /**
     * Create sell transaction
     */
    public func createSellTransaction(
        caller: Principal,
        quoteId: Text,
        fromAddress: Text,
        bankAccountDetails: Text // Encrypted bank details
    ): async Result.Result<FiatTransaction, Text> {
        
        let kycStatus = getUserKYCStatus(caller);
        if (not kycStatus.isVerified) {
            return #err("KYC verification required for sell transactions.");
        };
        
        try {
            transactionIdCounter += 1;
            let transactionId = "zen_sell_" # Nat.toText(transactionIdCounter);
            
            let transakOrder = await createTransakSellOrder({
                quoteId = quoteId;
                fromAddress = fromAddress;
                bankAccountDetails = bankAccountDetails;
                webhookUrl = "https://your-webhook-endpoint.com/transak";
            });
            
            // Mock quote for now
            let mockQuote: FiatQuote = {
                quoteId = quoteId;
                fiatAmount = 950.0; // Net after fees
                fiatCurrency = "USD";
                cryptoAmount = 0.4;
                cryptoSymbol = "ETH";
                exchangeRate = 2500.0;
                transakFee = 30.0;
                networkFee = 15.0;
                zenCommission = 5.0;
                totalFees = 50.0;
                netAmount = 950.0;
                validUntil = Time.now() + (15 * 60 * 1_000_000_000);
                paymentMethods = [];
                processingTime = "1-3 business days";
            };
            
            let transaction: FiatTransaction = {
                id = transactionId;
                userId = caller;
                transactionType = #Sell;
                status = #Pending;
                quote = mockQuote;
                walletAddress = null;
                depositAddress = ?transakOrder.depositAddress;
                transactionHash = null;
                transakOrderId = ?transakOrder.orderId;
                transakStatus = ?transakOrder.status;
                createdAt = Time.now();
                updatedAt = Time.now();
                completedAt = null;
                failureReason = null;
                retryCount = 0;
            };
            
            transactions.put(transactionId, transaction);
            addTransactionToUserHistory(caller, transactionId);
            
            #ok(transaction)
        } catch (error) {
            Debug.print("Create sell transaction error: " # debug_show(error));
            #err("Failed to create sell transaction. Please try again.")
        }
    };
    
    /**
     * Get transaction status
     */
    public query func getTransactionStatus(transactionId: Text): async ?FiatTransaction {
        transactions.get(transactionId)
    };
    
    /**
     * Get user's transaction history
     */
    public query func getUserTransactionHistory(caller: Principal, limit: Nat, offset: Nat): async [FiatTransaction] {
        switch (userTransactionHistory.get(caller)) {
            case (?transactionIds) {
                let startIndex = if (offset >= transactionIds.size()) { transactionIds.size() } else { offset };
                let endIndex = if (startIndex + limit >= transactionIds.size()) { transactionIds.size() } else { startIndex + limit };
                
                let relevantIds = Array.subArray(transactionIds, startIndex, endIndex - startIndex);
                
                Array.mapFilter<Text, FiatTransaction>(relevantIds, func(id) {
                    transactions.get(id)
                })
            };
            case null { [] };
        }
    };
    
    /**
     * Update transaction status (called by webhook)
     */
    public func updateTransactionStatus(
        transactionId: Text,
        newStatus: TransactionStatus,
        transactionHash: ?Text,
        failureReason: ?Text
    ): async Result.Result<(), Text> {
        switch (transactions.get(transactionId)) {
            case (?transaction) {
                let updatedTransaction = {
                    transaction with
                    status = newStatus;
                    transactionHash = transactionHash;
                    failureReason = failureReason;
                    updatedAt = Time.now();
                    completedAt = if (newStatus == #Completed) { ?Time.now() } else { null };
                };
                
                transactions.put(transactionId, updatedTransaction);
                #ok()
            };
            case null {
                #err("Transaction not found")
            };
        }
    };
    
    /**
     * Get KYC status for user
     */
    public query func getUserKYCStatus(caller: Principal): async KYCStatus {
        switch (userKYCStatus.get(caller)) {
            case (?status) { status };
            case null {
                // Default unverified status
                {
                    isVerified = false;
                    verificationLevel = "none";
                    dailyLimit = 0.0;
                    monthlyLimit = 0.0;
                    requiredDocuments = ["ID", "Address Proof"];
                    rejectionReason = null;
                }
            };
        }
    };
    
    /**
     * Start KYC verification (integrate with Transak's KYC)
     */
    public func startKYCVerification(caller: Principal): async Result.Result<Text, Text> {
        try {
            // Call Transak KYC API
            let kycSession = await initializeTransakKYC(caller);
            
            #ok(kycSession.verificationUrl)
        } catch (error) {
            Debug.print("KYC initialization error: " # debug_show(error));
            #err("Failed to start KYC verification.")
        }
    };
    
    // Helper functions
    private func generateQuoteId(): Text {
        "quote_" # Int.toText(Time.now()) # "_" # Nat.toText(transactionIdCounter)
    };
    
    private func addTransactionToUserHistory(userId: Principal, transactionId: Text) {
        switch (userTransactionHistory.get(userId)) {
            case (?existingHistory) {
                let updatedHistory = Array.append([transactionId], existingHistory);
                userTransactionHistory.put(userId, updatedHistory);
            };
            case null {
                userTransactionHistory.put(userId, [transactionId]);
            };
        }
    };
    
    // Mock Transak API calls (replace with actual HTTP outcalls in production)
    private func callTransakQuoteAPI(params: {
        fiatAmount: Float;
        fiatCurrency: Text;
        cryptoCurrency: Text;
        network: Text;
        country: Text;
        paymentMethod: PaymentMethod;
    }): async {
        cryptoAmount: Float;
        exchangeRate: Float;
        transakFee: Float;
        networkFee: Float;
        availablePaymentMethods: [PaymentMethod];
        processingTime: Text;
    } {
        // Mock response - replace with actual Transak API call
        {
            cryptoAmount = params.fiatAmount / 2500.0; // Mock ETH price
            exchangeRate = 2500.0;
            transakFee = params.fiatAmount * 0.03; // 3% fee
            networkFee = 15.0; // Mock network fee
            availablePaymentMethods = [#CreditDebitCard, #BankTransfer];
            processingTime = "5-10 minutes";
        }
    };
    
    private func callTransakSellQuoteAPI(params: {
        cryptoAmount: Float;
        cryptoCurrency: Text;
        fiatCurrency: Text;
        network: Text;
        country: Text;
    }): async {
        fiatAmount: Float;
        exchangeRate: Float;
        transakFee: Float;
        networkFee: Float;
        processingTime: Text;
    } {
        // Mock response
        {
            fiatAmount = params.cryptoAmount * 2500.0; // Mock ETH price
            exchangeRate = 2500.0;
            transakFee = params.cryptoAmount * 2500.0 * 0.03;
            networkFee = 15.0;
            processingTime = "1-3 business days";
        }
    };
    
    private func createTransakBuyOrder(params: {
        quoteId: Text;
        walletAddress: Text;
        paymentMethod: PaymentMethod;
        webhookUrl: Text;
    }): async {
        orderId: Text;
        status: Text;
    } {
        // Mock Transak order creation
        {
            orderId = "transak_" # Int.toText(Time.now());
            status = "pending";
        }
    };
    
    private func createTransakSellOrder(params: {
        quoteId: Text;
        fromAddress: Text;
        bankAccountDetails: Text;
        webhookUrl: Text;
    }): async {
        orderId: Text;
        status: Text;
        depositAddress: Text;
    } {
        // Mock Transak sell order creation
        {
            orderId = "transak_sell_" # Int.toText(Time.now());
            status = "pending";
            depositAddress = "0x1234567890123456789012345678901234567890"; // Mock deposit address
        }
    };
    
    private func initializeTransakKYC(userId: Principal): async {
        verificationUrl: Text;
        sessionId: Text;
    } {
        // Mock KYC initialization
        {
            verificationUrl = "https://transak.com/kyc?session=" # Principal.toText(userId);
            sessionId = "kyc_" # Principal.toText(userId);
        }
    };
}
