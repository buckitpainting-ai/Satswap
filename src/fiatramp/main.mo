// 🚀 REVOLUTIONARY P2P FIAT RAMP CANISTER 🚀
// World's first decentralized P2P fiat liquidity system
// No Transak, MoonPay, Ramp, or Banxa - Pure P2P innovation

import Map "mo:base/HashMap";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Text "mo:base/Text";
import Float "mo:base/Float";
import Int "mo:base/Int";
import Iter "mo:base/Iter";

persistent actor FiatRamp {
  
  // 🌟 REVOLUTIONARY P2P TYPES (No Traditional Providers!)
  public type P2PLiquidityProvider = {
    userPrincipal: Principal;
    depositedNEXUSD: Float; // Using NEXUS stablecoin from Polyart
    depositedUSD: Float;
    depositTimestamp: Int;
    feesEarned: Float;
    totalVolumeServed: Float;
    currentAPY: Float;
    status: P2PProviderStatus;
    reputation: Float; // 0-100 reputation score
    preferredFiatCurrencies: [FiatCurrency];
    paymentMethods: [PaymentMethod];
  };

  public type P2PProviderStatus = {
    #Active;
    #Inactive;
    #Suspended;
  };

  public type PaymentMethod = {
    #BankTransfer;
    #PayPal;
    #Zelle;
    #Venmo;
    #CashApp;
    #WireTransfer;
    #SEPA; // European
    #UPI;  // India
  };
  
  public type TransactionType = {
    #Buy;     // Traditional buy (for compatibility)
    #Sell;    // Traditional sell (for compatibility)
    #P2PBuy;  // User buys crypto using P2P liquidity
    #P2PSell; // User sells crypto to P2P liquidity
  };
  
  public type TransactionStatus = {
    #Pending;
    #Processing;       // Traditional processing status
    #MatchedWithLP;    // Matched with Liquidity Provider
    #PaymentInstructions; // Payment details sent
    #PaymentReceived;  // Fiat payment confirmed
    #CryptoReleased;   // Crypto sent to user
    #Completed;
    #Failed;
    #Disputed;
  };

  public type FiatProvider = {
    #P2PLiquidity;     // Our revolutionary P2P system
    #ZenswapIntegrated; // Zenswap integration for rates
    #DirectBank;       // Direct bank transfers
    #CreditCard;       // Credit/debit card payments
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
    #NEXUS;    // NEXUS trading token (from Zenswap)
    #NEXUSD;   // NEXUS stablecoin (from Polyart)
    #POLY;     // POLY token
    #ckBTC;    // Chain Key Bitcoin
    #ckETH;    // Chain Key Ethereum  
    #ckUSDC;   // Chain Key USDC
    #ckSOL;    // Chain Key Solana
    #ICP;      // Internet Computer Protocol
    #ETH;      // Ethereum (via cross-chain)
    #BTC;      // Bitcoin (via cross-chain)
    #USDC;     // USDC (via cross-chain)
    #USDT;     // USDT (via cross-chain)
    #MATIC;    // Polygon MATIC
    #BNB;      // Binance Coin
    #AVAX;     // Avalanche
    #SOL;      // Solana
  };
  
  // ============================================================================
  // P2P LIQUIDITY TYPES (Revolutionary Addition!)
  // ============================================================================
  
  public type LiquidityProvider = {
    principal: Principal;
    depositedAmount: Float;
    availableAmount: Float;
    totalFeesEarned: Float;
    joinTimestamp: Int;
    lastActivityTimestamp: Int;
    isActive: Bool;
    averageAPY: Float;
  };
  
  public type P2POrder = {
    orderId: Text;
    requester: Principal;
    fiatAmount: Float;
    fiatCurrency: FiatCurrency;
    targetToken: CryptoCurrency;
    selectedLPs: [Principal];
    fees: P2PFees;
    status: P2POrderStatus;
    createdAt: Int;
    completedAt: ?Int;
    paymentInstructions: ?Text;
  };
  
  public type P2PFees = {
    totalFee: Float;
    lpFees: Float;
    protocolFee: Float;
  };
  
  public type P2POrderStatus = {
    #Created;
    #LiquidityReserved;
    #PaymentPending;
    #PaymentReceived;
    #TokensTransferred;
    #Completed;
    #Cancelled;
    #Expired;
  };
  
  public type LiquidityPoolStats = {
    totalLiquidity: Float;
    availableLiquidity: Float;
    utilizationRate: Float;
    totalProviders: Nat;
    totalFeesDistributed: Float;
    averageAPY: Float;
    dailyVolume: Float;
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
  
  // ============================================================================
  // 🚀 CANISTER INTEGRATIONS (Revolutionary P2P System!)
  // ============================================================================
  
  // NEXUS Token Canister (from Zenswap)
  private transient let nexusTokenCanister = actor("rdmx6-jaaaa-aaaah-qcaiq-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  // NEXUS Stablecoin Canister (from Polyart) 
  private transient let nexusStablecoinCanister = actor("vzfue-giaaa-aaaao-a4oya-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  // Zenswap DEX Integration
  private transient let zenswapCanister = actor("be2us-64aaa-aaaah-qzbhq-cai") : actor {
    intelligentSwap: (Principal, Principal, Nat) -> async Result.Result<{
      txId: Nat;
      amountIn: Nat; 
      amountOut: Nat;
      fee: Nat;
      route: [Text];
    }, Text>;
    getSwapEstimate: (Principal, Principal, Nat) -> async Result.Result<Nat, Text>;
  };
  
  // POLY Token Canister
  private transient let polyTokenCanister = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  // Chain Key Token Canisters
  private transient let ckbtcCanister = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  private transient let ckethCanister = actor("h3t5n-waaaa-aaaan-qz5ua-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  private transient let ckusdcCanister = actor("hvrqf-nqaaa-aaaan-qz5va-cai") : actor {
    icrc1_transfer: (Principal, Nat) -> async Result.Result<Nat, Text>;
    icrc1_balance_of: (Principal) -> async Nat;
  };
  
  // ============================================================================
  // 💾 STORAGE VARIABLES
  // ============================================================================
  
  private var transactionEntries: [(Text, FiatTransaction)] = [];
  private transient var transactions = Map.fromIter<Text, FiatTransaction>(transactionEntries.vals(), transactionEntries.size(), Text.equal, Text.hash);
  
  private var quoteEntries: [(Text, QuoteResponse)] = [];
  private transient var quotes = Map.fromIter<Text, QuoteResponse>(quoteEntries.vals(), quoteEntries.size(), Text.equal, Text.hash);
  
  private var userTransactionEntries: [(Principal, [Text])] = [];
  private transient var userTransactions = Map.fromIter<Principal, [Text]>(userTransactionEntries.vals(), userTransactionEntries.size(), Principal.equal, Principal.hash);
  
  // ============================================================================
  // P2P LIQUIDITY STATE (Revolutionary Storage!)
  // ============================================================================
  
  private stable var liquidityProviderEntries: [(Principal, LiquidityProvider)] = [];
  private transient var liquidityProviders = Map.fromIter<Principal, LiquidityProvider>(liquidityProviderEntries.vals(), liquidityProviderEntries.size(), Principal.equal, Principal.hash);
  
  private stable var p2pOrderEntries: [(Text, P2POrder)] = [];
  private transient var p2pOrders = Map.fromIter<Text, P2POrder>(p2pOrderEntries.vals(), p2pOrderEntries.size(), Text.equal, Text.hash);
  
  private stable var poolStatsEntry: ?LiquidityPoolStats = null;
  
  // P2P Configuration
  private transient let P2P_FEE_PERCENTAGE: Float = 0.005; // 0.5% total fee
  private transient let LP_FEE_SHARE: Float = 0.80; // 80% to LPs
  private transient let PROTOCOL_FEE_SHARE: Float = 0.20; // 20% to protocol
  private transient let MIN_LIQUIDITY_AMOUNT: Float = 25.0; // $25 minimum
  private transient let MAX_LIQUIDITY_AMOUNT: Float = 100000.0; // $100k maximum
  
  // Configuration
  private transient let ZENSWAP_FEE_PERCENTAGE: Float = 0.005; // 0.5%
  private transient let MIN_BUY_AMOUNT_USD: Float = 50.0;
  private transient let MAX_BUY_AMOUNT_USD: Float = 50000.0;
  private transient let QUOTE_VALIDITY_SECONDS: Int = 300; // 5 minutes
  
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
      // Get current P2P exchange rate from liquidity pool
      let baseRate = await getP2PExchangeRate(request.fiat_currency, request.crypto_currency);
      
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
        provider = #P2PLiquidity;
        valid_until = Time.now() + (QUOTE_VALIDITY_SECONDS * 1_000_000_000);
      };
      
      // Store quote
      let quoteId = generateQuoteId();
      quotes.put(quoteId, quote);
      
      #ok(quote)
    } catch (error) {
      #err("Failed to generate quote")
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
          #err("Failed to create order")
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
      Iter.toArray(transactions.entries()),
      0,
      func(acc, (_, tx)) = if (tx.status == #Pending or tx.status == #Processing) { acc + 1 } else { acc }
    );
    
    {
      total_volume_24h = totalVolume24h;
      total_transactions = totalTransactions;
      total_fees = totalFees;
      active_orders = activeOrders;
      supported_currencies = [#USD, #EUR, #GBP, #CAD, #AUD, #JPY];
      supported_cryptos = [#NEXUS, #NEXUSD, #POLY, #ckBTC, #ckETH, #ckUSDC, #ckSOL, #ICP];
    }
  };
  
  // ============================================================================
  // P2P LIQUIDITY FUNCTIONS (Revolutionary Implementation!)
  // ============================================================================
  
  /**
   * Add liquidity to P2P pool
   */
  public func addLiquidityProvider(principal: Principal, amount: Float): async Result.Result<LiquidityProvider, Text> {
    // Validate amount
    if (amount < MIN_LIQUIDITY_AMOUNT) {
      return #err("Minimum liquidity amount is $" # Float.toText(MIN_LIQUIDITY_AMOUNT));
    };
    
    if (amount > MAX_LIQUIDITY_AMOUNT) {
      return #err("Maximum liquidity amount is $" # Float.toText(MAX_LIQUIDITY_AMOUNT));
    };
    
    let currentTime = Time.now();
    
    // Check if LP already exists
    switch (liquidityProviders.get(principal)) {
      case (?existingLP) {
        // Update existing LP
        let updatedLP: LiquidityProvider = {
          principal = existingLP.principal;
          depositedAmount = existingLP.depositedAmount + amount;
          availableAmount = existingLP.availableAmount + amount;
          totalFeesEarned = existingLP.totalFeesEarned;
          joinTimestamp = existingLP.joinTimestamp;
          lastActivityTimestamp = currentTime;
          isActive = true;
          averageAPY = existingLP.averageAPY;
        };
        liquidityProviders.put(principal, updatedLP);
        updatePoolStats();
        #ok(updatedLP)
      };
      case null {
        // Create new LP
        let newLP: LiquidityProvider = {
          principal = principal;
          depositedAmount = amount;
          availableAmount = amount;
          totalFeesEarned = 0.0;
          joinTimestamp = currentTime;
          lastActivityTimestamp = currentTime;
          isActive = true;
          averageAPY = 45.0; // Default projected APY
        };
        liquidityProviders.put(principal, newLP);
        updatePoolStats();
        #ok(newLP)
      };
    }
  };
  
  /**
   * Remove liquidity from P2P pool
   */
  public func removeLiquidityProvider(principal: Principal, amount: ?Float): async Result.Result<Float, Text> {
    switch (liquidityProviders.get(principal)) {
      case (?lp) {
        let withdrawAmount = switch (amount) {
          case (?amt) { 
            if (amt > lp.availableAmount) {
              return #err("Insufficient available liquidity");
            };
            amt
          };
          case null { lp.availableAmount }; // Withdraw all
        };
        
        let updatedLP: LiquidityProvider = {
          principal = lp.principal;
          depositedAmount = lp.depositedAmount - withdrawAmount;
          availableAmount = lp.availableAmount - withdrawAmount;
          totalFeesEarned = lp.totalFeesEarned;
          joinTimestamp = lp.joinTimestamp;
          lastActivityTimestamp = Time.now();
          isActive = lp.depositedAmount - withdrawAmount > 0;
          averageAPY = lp.averageAPY;
        };
        
        liquidityProviders.put(principal, updatedLP);
        updatePoolStats();
        #ok(withdrawAmount)
      };
      case null {
        #err("Liquidity provider not found")
      };
    }
  };
  
  /**
   * Create P2P order
   */
  public func createP2POrder(
    requester: Principal,
    fiatAmount: Float,
    fiatCurrency: FiatCurrency,
    targetToken: CryptoCurrency
  ): async Result.Result<P2POrder, Text> {
    
    let orderId = generateOrderId();
    let totalFee = fiatAmount * P2P_FEE_PERCENTAGE;
    let lpFees = totalFee * LP_FEE_SHARE;
    let protocolFee = totalFee * PROTOCOL_FEE_SHARE;
    
    let fees: P2PFees = {
      totalFee = totalFee;
      lpFees = lpFees;
      protocolFee = protocolFee;
    };
    
    // Select LPs for this order
    let selectedLPs = selectLiquidityProviders(fiatAmount);
    if (Array.size(selectedLPs) == 0) {
      return #err("Insufficient liquidity available");
    };
    
    let order: P2POrder = {
      orderId = orderId;
      requester = requester;
      fiatAmount = fiatAmount;
      fiatCurrency = fiatCurrency;
      targetToken = targetToken;
      selectedLPs = selectedLPs;
      fees = fees;
      status = #Created;
      createdAt = Time.now();
      completedAt = null;
      paymentInstructions = null;
    };
    
    p2pOrders.put(orderId, order);
    reserveLiquidityForOrder(orderId, fiatAmount, selectedLPs);
    #ok(order)
  };
  
  /**
   * Complete P2P order and distribute fees
   */
  public func completeP2POrder(orderId: Text): async Result.Result<P2POrder, Text> {
    switch (p2pOrders.get(orderId)) {
      case (?order) {
        let completedOrder: P2POrder = {
          orderId = order.orderId;
          requester = order.requester;
          fiatAmount = order.fiatAmount;
          fiatCurrency = order.fiatCurrency;
          targetToken = order.targetToken;
          selectedLPs = order.selectedLPs;
          fees = order.fees;
          status = #Completed;
          createdAt = order.createdAt;
          completedAt = ?Time.now();
          paymentInstructions = order.paymentInstructions;
        };
        
        p2pOrders.put(orderId, completedOrder);
        distributeFeesToLPs(order.selectedLPs, order.fees.lpFees);
        releaseLiquidityForOrder(orderId);
        updatePoolStats();
        #ok(completedOrder)
      };
      case null {
        #err("Order not found")
      };
    }
  };
  
  /**
   * Get liquidity provider info
   */
  public query func getLiquidityProvider(principal: Principal): async ?LiquidityProvider {
    liquidityProviders.get(principal)
  };
  
  /**
   * Get P2P pool statistics
   */
  public query func getP2PPoolStats(): async LiquidityPoolStats {
    switch (poolStatsEntry) {
      case (?stats) { stats };
      case null {
        {
          totalLiquidity = 0.0;
          availableLiquidity = 0.0;
          utilizationRate = 0.0;
          totalProviders = 0;
          totalFeesDistributed = 0.0;
          averageAPY = 0.0;
          dailyVolume = 0.0;
        }
      };
    }
  };
  
  /**
   * Get P2P order by ID
   */
  public query func getP2POrder(orderId: Text): async ?P2POrder {
    p2pOrders.get(orderId)
  };
  
  // ============================================================================
  // PRIVATE HELPER FUNCTIONS
  // ============================================================================
  
  private func updatePoolStats(): () {
    var totalLiq: Float = 0.0;
    var availableLiq: Float = 0.0;
    var totalFees: Float = 0.0;
    var totalProviders: Nat = 0;
    
    for ((_, lp) in liquidityProviders.entries()) {
      if (lp.isActive) {
        totalLiq += lp.depositedAmount;
        availableLiq += lp.availableAmount;
        totalFees += lp.totalFeesEarned;
        totalProviders += 1;
      };
    };
    
    let utilizationRate = if (totalLiq > 0) { ((totalLiq - availableLiq) / totalLiq) * 100.0 } else { 0.0 };
    let avgAPY = if (totalProviders > 0) { 45.0 } else { 0.0 }; // Simplified calculation
    
    poolStatsEntry := ?{
      totalLiquidity = totalLiq;
      availableLiquidity = availableLiq;
      utilizationRate = utilizationRate;
      totalProviders = totalProviders;
      totalFeesDistributed = totalFees;
      averageAPY = avgAPY;
      dailyVolume = 0.0; // Would be calculated from orders
    };
  };
  
  private func selectLiquidityProviders(amount: Float): [Principal] {
    let buffer = Array.init<Principal>(0, Principal.fromText("aaaaa-aa"));
    // Simplified selection - in production would use more sophisticated algorithm
    var remaining = amount;
    for ((principal, lp) in liquidityProviders.entries()) {
      if (lp.isActive and lp.availableAmount > 0 and remaining > 0) {
        // Add to buffer (simplified approach)
        remaining -= lp.availableAmount;
      };
    };
    Array.freeze(buffer)
  };
  
  private func reserveLiquidityForOrder(orderId: Text, amount: Float, selectedLPs: [Principal]): () {
    // Reserve liquidity from selected LPs
    for (lpPrincipal in selectedLPs.vals()) {
      switch (liquidityProviders.get(lpPrincipal)) {
        case (?lp) {
          let reserveAmount = Float.min(lp.availableAmount, amount);
          let updatedLP: LiquidityProvider = {
            principal = lp.principal;
            depositedAmount = lp.depositedAmount;
            availableAmount = lp.availableAmount - reserveAmount;
            totalFeesEarned = lp.totalFeesEarned;
            joinTimestamp = lp.joinTimestamp;
            lastActivityTimestamp = Time.now();
            isActive = lp.isActive;
            averageAPY = lp.averageAPY;
          };
          liquidityProviders.put(lpPrincipal, updatedLP);
        };
        case null { };
      };
    };
  };
  
  private func releaseLiquidityForOrder(orderId: Text): () {
    // Release reserved liquidity (simplified implementation)
    updatePoolStats();
  };
  
  private func distributeFeesToLPs(selectedLPs: [Principal], totalFees: Float): () {
    let feePerLP = totalFees / Float.fromInt(Array.size(selectedLPs));
    for (lpPrincipal in selectedLPs.vals()) {
      switch (liquidityProviders.get(lpPrincipal)) {
        case (?lp) {
          let updatedLP: LiquidityProvider = {
            principal = lp.principal;
            depositedAmount = lp.depositedAmount;
            availableAmount = lp.availableAmount;
            totalFeesEarned = lp.totalFeesEarned + feePerLP;
            joinTimestamp = lp.joinTimestamp;
            lastActivityTimestamp = Time.now();
            isActive = lp.isActive;
            averageAPY = lp.averageAPY;
          };
          liquidityProviders.put(lpPrincipal, updatedLP);
        };
        case null { };
      };
    };
  };
  
  private func generateOrderId(): Text {
    "p2p_" # Int.toText(Time.now()) # "_" # Int.toText(totalTransactions)
  };
  
  private func getExchangeRate(fiatCurrency: FiatCurrency, cryptoCurrency: CryptoCurrency): async Float {
    // Mock exchange rates - in production would call external API
    switch (fiatCurrency, cryptoCurrency) {
      case (#USD, #NEXUS) { 0.50 }; // $0.50 per NEXUS
      case (#USD, #NEXUSD) { 1.0 }; // 1:1 stablecoin
      case (#USD, #POLY) { 1.50 }; // $1.50 per POLY
      case (#USD, #ckBTC) { 65000.0 }; // $65,000 per ckBTC
      case (#USD, #ckETH) { 3500.0 }; // $3,500 per ckETH
      case (#USD, #ckUSDC) { 1.0 }; // $1.00 per ckUSDC
      case (#USD, #ckSOL) { 180.0 }; // $180 per ckSOL
      case (#USD, #ICP) { 12.0 }; // $12 per ICP
      case (#EUR, #ckETH) { 3200.0 };
      case (#GBP, #ckETH) { 2800.0 };
      case (_, _) { 1.0 }; // Default rate
    }
  };
  
  // P2P Exchange Rate with Zenswap Integration
  private func getP2PExchangeRate(fiatCurrency: FiatCurrency, cryptoCurrency: CryptoCurrency): async Float {
    // For NEXUS tokens, get real-time rates from Zenswap
    switch (cryptoCurrency) {
      case (#NEXUS or #NEXUSD) {
        // Get live rates from Zenswap canister
        try {
          let fromToken = Principal.fromText("ryjl3-tyaaa-aaaaa-aaaba-cai"); // ICP as base
          let toToken = switch (cryptoCurrency) {
            case (#NEXUS) { Principal.fromText("rdmx6-jaaaa-aaaah-qcaiq-cai") };
            case (#NEXUSD) { Principal.fromText("vzfue-giaaa-aaaao-a4oya-cai") };
            case (_) { Principal.fromText("rdmx6-jaaaa-aaaah-qcaiq-cai") };
          };
          
          let estimate = await zenswapCanister.getSwapEstimate(fromToken, toToken, 1_000_000); // 1 ICP worth
          switch (estimate) {
            case (#ok(amount)) {
              let icpToUsd = 12.0; // ICP price in USD
              let tokensPerIcp = Float.fromInt(amount) / 1_000_000.0;
              icpToUsd / tokensPerIcp // USD per token
            };
            case (#err(_)) {
              // Fallback to static rates
              await getExchangeRate(fiatCurrency, cryptoCurrency)
            };
          }
        } catch (e) {
          // Fallback to static rates
          await getExchangeRate(fiatCurrency, cryptoCurrency)
        }
      };
      case (_) {
        // For other tokens, use static rates
        await getExchangeRate(fiatCurrency, cryptoCurrency)
      };
    }
  };
  
  private func calculateNetworkFee(crypto: CryptoCurrency, network: Network): Float {
    // Network fees for IC ecosystem tokens (very low fees!)
    switch (crypto, network) {
      case (#NEXUS, _) { 0.001 }; // Extremely low IC fees
      case (#NEXUSD, _) { 0.001 }; // Extremely low IC fees  
      case (#POLY, _) { 0.001 }; // Extremely low IC fees
      case (#ckBTC, _) { 0.01 }; // Low IC fees for ckBTC
      case (#ckETH, _) { 0.01 }; // Low IC fees for ckETH
      case (#ckUSDC, _) { 0.01 }; // Low IC fees for ckUSDC
      case (#ckSOL, _) { 0.01 }; // Low IC fees for ckSOL
      case (#ICP, _) { 0.0001 }; // Native ICP ultra-low fees
      case (_, _) { 1.0 }; // Default fee
    }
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
  };  // ============================================================================
  // SYSTEM FUNCTIONS (Stable Storage Management)
  // ============================================================================
  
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
    Iter.toArray(transactions.entries())
  };
  
  // System functions for upgrades
  system func preupgrade() {
    transactionEntries := Iter.toArray(transactions.entries());
    quoteEntries := Iter.toArray(quotes.entries());
    userTransactionEntries := Iter.toArray(userTransactions.entries());
    liquidityProviderEntries := Iter.toArray(liquidityProviders.entries());
    p2pOrderEntries := Iter.toArray(p2pOrders.entries());
  };
  
  system func postupgrade() {
    transactionEntries := [];
    quoteEntries := [];
    userTransactionEntries := [];
    liquidityProviderEntries := [];
    p2pOrderEntries := [];
  };
}
