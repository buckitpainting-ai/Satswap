// ZenSwap Fiat Ramp Backend Integration
// Handles fiat transactions, compliance, and Transak API integration

import Map "mo:base/HashMap";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Text "mo:base/Text";
import Float "mo:base/Float";
import Int "mo:base/Int";

actor FiatRampBackend {
  
  // Types
  public type FiatProvider = {
    #Transak;
    #MoonPay;
    #Ramp;
    #Banxa;
  };
  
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
  };
  
  public type FiatCurrency = {
    #USD;
    #EUR;
    #GBP;
    #CAD;
    #AUD;
    #JPY;
  };
  
  public type CryptoCurrency = {
    #ETH;
    #BTC;
    #USDC;
    #USDT;
    #MATIC;
    #BNB;
    #AVAX;
    #SOL;
  };
  
  public type Network = {
    #Ethereum;
    #Polygon;
    #BSC;
    #Arbitrum;
    #Optimism;
    #Avalanche;
    #Solana;
  };
  
  public type FiatTransaction = {
    id: Text;
    user_principal: Principal;
    user_address: Text;
    transaction_type: TransactionType;
    provider: FiatProvider;
    partner_order_id: Text;
    
    // Amounts
    fiat_amount: Float;
    fiat_currency: FiatCurrency;
    crypto_amount: Float;
    crypto_currency: CryptoCurrency;
    network: Network;
    
    // Fees
    network_fee: Float;
    processing_fee: Float;
    zenswap_fee: Float;
    total_fee: Float;
    
    // Status and timestamps
    status: TransactionStatus;
    created_at: Int;
    updated_at: Int;
    completed_at: ?Int;
    
    // Transaction details
    transaction_hash: ?Text;
    wallet_address: Text;
    email: Text;
    failure_reason: ?Text;
    
    // Metadata
    user_country: ?Text;
    payment_method: ?Text;
    ip_address: ?Text;
  };
  
  public type QuoteRequest = {
    fiat_amount: Float;
    fiat_currency: FiatCurrency;
    crypto_currency: CryptoCurrency;
    network: Network;
    user_country: ?Text;
  };
  
  public type QuoteResponse = {
    fiat_amount: Float;
    crypto_amount: Float;
    exchange_rate: Float;
    network_fee: Float;
    processing_fee: Float;
    zenswap_fee: Float;
    total_cost: Float;
    provider: FiatProvider;
    valid_until: Int;
  };
  
  public type BuyOrderRequest = {
    quote_id: Text;
    wallet_address: Text;
    email: Text;
    user_country: ?Text;
  };
  
  public type OrderResponse = {
    success: Bool;
    order_id: ?Text;
    payment_url: ?Text;
    error: ?Text;
  };
  
  // State
  private stable var transactionEntries: [(Text, FiatTransaction)] = [];
  private var transactions = Map.fromIter<Text, FiatTransaction>(transactionEntries.vals(), transactionEntries.size(), Text.equal, Text.hash);
  
  private stable var quoteEntries: [(Text, QuoteResponse)] = [];
  private var quotes = Map.fromIter<Text, QuoteResponse>(quoteEntries.vals(), quoteEntries.size(), Text.equal, Text.hash);
  
  private stable var userTransactionEntries: [(Principal, [Text])] = [];
  private var userTransactions = Map.fromIter<Principal, [Text]>(userTransactionEntries.vals(), userTransactionEntries.size(), Principal.equal, Principal.hash);
  
  // Configuration
  private let ZENSWAP_FEE_PERCENTAGE: Float = 0.005; // 0.5%
  private let MIN_BUY_AMOUNT_USD: Float = 50.0;
  private let MAX_BUY_AMOUNT_USD: Float = 50000.0;
  private let QUOTE_VALIDITY_SECONDS: Int = 300; // 5 minutes
  
  // Statistics
  private stable var totalVolume24h: Float = 0.0;
  private stable var totalTransactions: Nat = 0;
  private stable var totalFees: Float = 0.0;
  
  /**
   * Get fiat to crypto quote
   */
  public func getFiatToCryptoQuote(request: QuoteRequest): async Result.Result<QuoteResponse, Text> {
    // Validate request
    if (request.fiat_amount < MIN_BUY_AMOUNT_USD) {
      return #err("Minimum purchase amount is $" # Float.toText(MIN_BUY_AMOUNT_USD));
    };
    
    if (request.fiat_amount > MAX_BUY_AMOUNT_USD) {
      return #err("Maximum purchase amount is $" # Float.toText(MAX_BUY_AMOUNT_USD));
    };
    
    try {
      // Get base exchange rate (mock for now - in production would call Transak API)
      let baseRate = await getExchangeRate(request.fiat_currency, request.crypto_currency);
      
      // Calculate amounts
      let grossCryptoAmount = request.fiat_amount / baseRate;
      let networkFee = calculateNetworkFee(request.crypto_currency, request.network);
      let processingFee = request.fiat_amount * 0.025; // 2.5% processing fee
      let zenswapFee = request.fiat_amount * ZENSWAP_FEE_PERCENTAGE;
      let totalFees = networkFee + processingFee + zenswapFee;
      let netCryptoAmount = grossCryptoAmount * (1.0 - ZENSWAP_FEE_PERCENTAGE);
      
      let quote: QuoteResponse = {
        fiat_amount = request.fiat_amount;
        crypto_amount = netCryptoAmount;
        exchange_rate = baseRate;
        network_fee = networkFee;
        processing_fee = processingFee;
        zenswap_fee = zenswapFee;
        total_cost = request.fiat_amount + totalFees;
        provider = #Transak;
        valid_until = Time.now() + (QUOTE_VALIDITY_SECONDS * 1_000_000_000);
      };
      
      // Store quote
      let quoteId = generateQuoteId();
      quotes.put(quoteId, quote);
      
      #ok(quote)
    } catch (error) {
      #err("Failed to generate quote: " # debug_show(error))
    }
  };
  
  /**
   * Create buy order
   */
  public func createBuyOrder(caller: Principal, request: BuyOrderRequest): async Result.Result<OrderResponse, Text> {
    // Validate quote
    switch (quotes.get(request.quote_id)) {
      case null {
        return #err("Invalid or expired quote");
      };
      case (?quote) {
        if (Time.now() > quote.valid_until) {
          return #err("Quote has expired");
        };
        
        // Validate wallet address
        if (not isValidWalletAddress(request.wallet_address)) {
          return #err("Invalid wallet address");
        };
        
        // Validate email
        if (not isValidEmail(request.email)) {
          return #err("Invalid email address");
        };
        
        try {
          // Generate order ID
          let orderId = generateOrderId();
          let partnerOrderId = "zenswap_" # orderId;
          
          // Create transaction record
          let transaction: FiatTransaction = {
            id = orderId;
            user_principal = caller;
            user_address = request.wallet_address;
            transaction_type = #Buy;
            provider = quote.provider;
            partner_order_id = partnerOrderId;
            
            fiat_amount = quote.fiat_amount;
            fiat_currency = #USD; // From quote request
            crypto_amount = quote.crypto_amount;
            crypto_currency = #ETH; // From quote request
            network = #Ethereum; // From quote request
            
            network_fee = quote.network_fee;
            processing_fee = quote.processing_fee;
            zenswap_fee = quote.zenswap_fee;
            total_fee = quote.network_fee + quote.processing_fee + quote.zenswap_fee;
            
            status = #Pending;
            created_at = Time.now();
            updated_at = Time.now();
            completed_at = null;
            
            transaction_hash = null;
            wallet_address = request.wallet_address;
            email = request.email;
            failure_reason = null;
            
            user_country = request.user_country;
            payment_method = null;
            ip_address = null;
          };
          
          // Store transaction
          transactions.put(orderId, transaction);
          
          // Update user transactions
          switch (userTransactions.get(caller)) {
            case null {
              userTransactions.put(caller, [orderId]);
            };
            case (?existing) {
              userTransactions.put(caller, Array.append(existing, [orderId]));
            };
          };
          
          // Generate payment URL (mock for now)
          let paymentUrl = "https://transak.com/pay?order_id=" # partnerOrderId;
          
          // Update statistics
          totalTransactions += 1;
          
          #ok({
            success = true;
            order_id = ?orderId;
            payment_url = ?paymentUrl;
            error = null;
          })
        } catch (error) {
          #err("Failed to create order: " # debug_show(error))
        }
      };
    };
  };
  
  /**
   * Update transaction status (called by webhook)
   */
  public func updateTransactionStatus(
    orderId: Text,
    status: TransactionStatus,
    transactionHash: ?Text,
    failureReason: ?Text
  ): async Result.Result<(), Text> {
    switch (transactions.get(orderId)) {
      case null {
        return #err("Transaction not found");
      };
      case (?transaction) {
        let updatedTransaction = {
          transaction with
          status = status;
          updated_at = Time.now();
          completed_at = if (status == #Completed) { ?Time.now() } else { transaction.completed_at };
          transaction_hash = transactionHash;
          failure_reason = failureReason;
        };
        
        transactions.put(orderId, updatedTransaction);
        
        // Update statistics if completed
        if (status == #Completed) {
          totalVolume24h += transaction.fiat_amount;
          totalFees += transaction.zenswap_fee;
        };
        
        #ok()
      };
    };
  };
  
  /**
   * Get transaction by ID
   */
  public query func getTransaction(orderId: Text): async ?FiatTransaction {
    transactions.get(orderId)
  };
  
  /**
   * Get user's transaction history
   */
  public query func getUserTransactions(user: Principal): async [FiatTransaction] {
    switch (userTransactions.get(user)) {
      case null { [] };
      case (?orderIds) {
        Array.mapFilter<Text, FiatTransaction>(orderIds, func(id) = transactions.get(id))
      };
    };
  };
  
  /**
   * Get fiat ramp statistics
   */
  public query func getFiatStats(): async {
    total_volume_24h: Float;
    total_transactions: Nat;
    total_fees: Float;
    active_orders: Nat;
    supported_currencies: [FiatCurrency];
    supported_cryptos: [CryptoCurrency];
  } {
    let activeOrders = Array.foldLeft<(Text, FiatTransaction), Nat>(
      transactions.entries(),
      0,
      func(acc, (_, tx)) = if (tx.status == #Pending or tx.status == #Processing) { acc + 1 } else { acc }
    );
    
    {
      total_volume_24h = totalVolume24h;
      total_transactions = totalTransactions;
      total_fees = totalFees;
      active_orders = activeOrders;
      supported_currencies = [#USD, #EUR, #GBP, #CAD, #AUD, #JPY];
      supported_cryptos = [#ETH, #BTC, #USDC, #USDT, #MATIC, #BNB, #AVAX, #SOL];
    }
  };
  
  /**
   * Get supported currencies for country
   */
  public query func getSupportedCurrencies(country: ?Text): async {
    fiat_currencies: [FiatCurrency];
    crypto_currencies: [CryptoCurrency];
    payment_methods: [Text];
  } {
    // In production, this would be based on country regulations
    {
      fiat_currencies = [#USD, #EUR, #GBP, #CAD, #AUD, #JPY];
      crypto_currencies = [#ETH, #BTC, #USDC, #USDT, #MATIC, #BNB, #AVAX, #SOL];
      payment_methods = ["credit_debit_card", "bank_transfer", "apple_pay", "google_pay"];
    }
  };
  
  /**
   * Admin function to get all transactions
   */
  public query func getAllTransactions(): async [(Text, FiatTransaction)] {
    transactions.entries()
  };
  
  // Private helper functions
  private func getExchangeRate(fiatCurrency: FiatCurrency, cryptoCurrency: CryptoCurrency): async Float {
    // Mock exchange rates - in production would call external API
    switch (fiatCurrency, cryptoCurrency) {
      case (#USD, #ETH) { 2500.0 };
      case (#USD, #BTC) { 45000.0 };
      case (#USD, #USDC) { 1.0 };
      case (#USD, #USDT) { 1.0 };
      case (#EUR, #ETH) { 2300.0 };
      case (#GBP, #ETH) { 2000.0 };
      case (_, _) { 1.0 }; // Default rate
    }
  };
  
  private func calculateNetworkFee(crypto: CryptoCurrency, network: Network): Float {
    // Mock network fees - in production would be dynamic
    switch (crypto, network) {
      case (#ETH, #Ethereum) { 25.0 }; // $25 in gas
      case (#USDC, #Ethereum) { 15.0 }; // $15 in gas
      case (#MATIC, #Polygon) { 0.1 }; // Very low polygon fees
      case (#BNB, #BSC) { 0.5 }; // Low BSC fees
      case (_, _) { 5.0 }; // Default fee
    }
  };
  
  private func generateOrderId(): Text {
    let timestamp = Int.toText(Time.now());
    let random = Int.toText(Time.now() % 999999);
    "zen_" # timestamp # "_" # random
  };
  
  private func generateQuoteId(): Text {
    let timestamp = Int.toText(Time.now());
    let random = Int.toText(Time.now() % 999999);
    "quote_" # timestamp # "_" # random
  };
  
  private func isValidWalletAddress(address: Text): Bool {
    // Basic wallet address validation
    Text.size(address) >= 40 and Text.startsWith(address, #text("0x"))
  };
  
  private func isValidEmail(email: Text): Bool {
    // Basic email validation
    Text.contains(email, #text("@")) and Text.contains(email, #text("."))
  };
  
  // System functions for upgrades
  system func preupgrade() {
    transactionEntries := transactions.entries();
    quoteEntries := quotes.entries();
    userTransactionEntries := userTransactions.entries();
  };
  
  system func postupgrade() {
    transactionEntries := [];
    quoteEntries := [];
    userTransactionEntries := [];
  };
}
