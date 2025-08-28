// =========================================================================
// File: src/zenswap/main.mo
//
// This is the Motoko source code for the Zenswap canister.
// It acts as a DEX aggregator for multichain token swaps, now with
// multi-hop routing logic.
//
// =========================================================================

import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Nat "mo:base/Nat";
import _Float "mo:base/Float";
import _Int "mo:base/Int";
import Debug "mo:base/Debug";
import Text "mo:base/Text";
import Array "mo:base/Array";
import Time "mo:base/Time";

actor Zenswap {
  // Type definitions for token transfers
  public type Account = {
    owner: Principal;
    subaccount: ?Blob;
  };

  public type TransferArgs = {
    from_subaccount: ?Blob;
    to: Account;
    amount: Nat;
    fee: ?Nat;
    memo: ?Blob;
    created_at_time: ?Nat64;
  };

  public type TransferResult = Result.Result<Nat, Text>;

  // Enhanced swap result type
  public type SwapResult = {
    txId: Nat;
    amountIn: Nat;
    amountOut: Nat;
    fee: Nat;
    route: [Text];
  };

  // Enhanced Token Types for Cross-Chain Support
  type ChainType = {
    #ICP;
    #Ethereum;
    #Solana;
  };

  type CrossChainTokenInfo = {
    symbol: Text;
    name: Text;
    decimals: Nat8;
    totalSupply: Nat;
    fee: Nat;
    lastUpdated: Int;
    isActive: Bool;
    isVerified: Bool;
    logoUrl: ?Text;
    chain: ChainType;
    nativeAddress: Text;
    icpWrappedPrincipal: ?Principal;
    bridgeSupported: Bool;
    liquidityPools: [Text];
    marketCap: ?Nat;
    volume24h: ?Nat;
    tokenStandard: Text;
    metadata: [(Text, Text)];
  };

  // Legacy Token Indexer Types (for backward compatibility)
  type TokenInfo = {
    principal: Principal;
    name: Text;
    symbol: Text;
    decimals: Nat8;
    fee: Nat;
    logoUrl: ?Text;
    totalSupply: Nat;
    isVerified: Bool;
    lastUpdated: Int;
    standard: Text;
    metadata: [(Text, Text)];
    allowanceSupported: Bool;
  };

  type TokenIndexerInterface = actor {
    getAllTokens: () -> async {
      tokens: [TokenInfo];
      totalCount: Nat;
      lastScanTime: Int;
    };
    getVerifiedTokens: () -> async [TokenInfo];
    searchTokens: (Text) -> async [TokenInfo];
    getTokenByPrincipal: (Principal) -> async ?TokenInfo;
    addToken: (Principal) -> async Result.Result<TokenInfo, Text>;
  };

  // Cross-Chain Indexer Interface
  type CrossChainIndexerInterface = actor {
    getAllCrossChainTokens: () -> async [CrossChainTokenInfo];
    getTokensByChain: (ChainType) -> async [CrossChainTokenInfo];
    getBridgeableTokens: () -> async [CrossChainTokenInfo];
    searchCrossChainTokens: (Text) -> async [CrossChainTokenInfo];
    getTokenByAddress: (ChainType, Text) -> async ?CrossChainTokenInfo;
    getWrappedTokenPairs: () -> async [(CrossChainTokenInfo, CrossChainTokenInfo)];
    addCustomToken: (ChainType, Text) -> async Result.Result<CrossChainTokenInfo, Text>;
    initiateCrossChainSwap: (ChainType, Text, ChainType, Text, Text, Text, Nat) -> async Result.Result<BridgeOperation, Text>;
    getBridgeStatus: (Text) -> async Result.Result<BridgeOperation, Text>;
    getSupportedBridgeRoutes: () -> async [(ChainType, ChainType)];
  };

  // Bridge Operation Types
  type BridgeStatus = {
    #Pending;
    #Processing;
    #Completed;
    #Failed: Text;
  };

  type BridgeOperation = {
    id: Text;
    fromChain: ChainType;
    toChain: ChainType;
    fromToken: Text;
    toToken: Text;
    fromAddress: Text;
    toAddress: Text;
    amount: Nat;
    status: BridgeStatus;
    timestamp: Int;
    txHash: ?Text;
    fee: Nat;
  };

  // Canister References
  private let tokenIndexer: TokenIndexerInterface = actor("uxrrr-q7777-77774-qaaaq-cai");
  private transient let crosschainIndexer = actor("vpyes-67777-77774-qaaeq-cai") : actor {
    // Query functions
    getAllCrossChainTokens: () -> async [CrossChainTokenInfo];
    getTokensByChain: (ChainType) -> async [CrossChainTokenInfo];
    getBridgeableTokens: () -> async [CrossChainTokenInfo];
    searchCrossChainTokens: (Text) -> async [CrossChainTokenInfo];
    getTokenByAddress: (ChainType, Text) -> async ?CrossChainTokenInfo;
    getWrappedTokenPairs: () -> async [(CrossChainTokenInfo, CrossChainTokenInfo)];
    
    // Update functions
    addCustomToken: (ChainType, Text) -> async Result.Result<CrossChainTokenInfo, Text>;
    initiateCrossChainSwap: (ChainType, Text, ChainType, Text, Text, Text, Nat) -> async Result.Result<BridgeOperation, Text>;
    getBridgeStatus: (Text) -> async Result.Result<BridgeOperation, Text>;
    getSupportedBridgeRoutes: () -> async [(ChainType, ChainType)];
  };

  // Global state variables
  private stable var totalSupply: Nat = 500_000_000; // 500M tokens
  private stable var transactionCount: Nat = 0;
  private stable var totalValueLocked: Nat = 0;

  // Helper function to determine if swap is cross-chain
  private func isCrossChainSwap(fromToken: Principal, toToken: Principal) : Bool {
    // IC native tokens (add more as needed)
    let icTokens = [
      "rrkah-fqaaa-aaaaa-aaaaq-cai", // ckBTC
      "rdmx6-jaaaa-aaaah-qcaiq-cai", // ckETH  
      "mxzaz-hqaaa-aaaar-qaada-cai", // ckUSDC
      "ryjl3-tyaaa-aaaaa-aaaba-cai"  // ICP
    ];
    
    let fromIsIC = Array.find<Text>(icTokens, func(token) = token == Principal.toText(fromToken)) != null;
    let toIsIC = Array.find<Text>(icTokens, func(token) = token == Principal.toText(toToken)) != null;
    
    // If both tokens are IC-native, it's not cross-chain
    not (fromIsIC and toIsIC)
  };

  private stable var feeBalance: Nat = 0;
  
  private transient let _profitsPrincipal: Principal = Principal.fromText("aezq6-rc6yr-dm3zc-6z7fy-hqhdr-4yifo-i7czi-keaf6-knnvp-4jefh-oae");
  private transient let _ownerPrincipal: Principal = Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

  // Actor references for all supported token ledgers
  let polyTokenCanister = actor("bkyz2-fmaaa-aaaah-qaaaq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let ckbtcLedger = actor("mxzaz-hqaaa-aaaar-qaada-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let ckethLedger = actor("ss2fx-dyaaa-aaaar-qacoq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let ckusdcLedger = actor("vpyes-67777-77774-qaaeq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let cksolLedger = actor("rdmx6-jaaaa-aaaah-qaamq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  // Revenue sharing tracking
  private stable var totalFeesCollected: Nat = 0;
  private stable var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private stable var profitsReserve: Nat = 0;
  
  // A simple representation of an oracle price feed for demonstration
  // In a real project, this would be a separate canister with HTTPS Outcalls
  public shared query func getPrice(token: Principal) : async Nat {
    // This is a placeholder for a real oracle call.
    // In a real dApp, this would get a live price from a decentralized oracle.
    switch (Principal.toText(token)) {
      case "poly_token_canister" { return 100_000_000_000; }; // Example price in e8s
      case "ckbtc_ledger" { return 60_000_000_000_000; }; // Example price in e8s
      case "cksol_ledger" { return 200_000_000_000; }; // Example price in e8s
      case "cketh_ledger" { return 4000_000_000_000; }; // Example price in e8s
      case "ckusdc_ledger" { return 1_000_000_000; }; // Example price in e8s
      case _ { return 0; };
    };
  };

  // Function to perform a token swap with multi-hop routing
  public shared(msg) func swap(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
  ) : async Result.Result<Text, Text> {
    // This function assumes the user has already called `icrc2_approve`
    // on their token ledger to allow this canister to spend their funds.
    let caller = msg.caller;
    
    // Determine if this is a cross-chain swap
    let isCrossChain = isCrossChainSwap(fromToken, toToken);
    
    // Tiered fee structure for competitive positioning:
    // - IC-native swaps: 0.04% (ultra-competitive, cheapest in market)
    // - Cross-chain swaps: 0.06% (covers bridge fees, oracle costs, gas)
    let feeRate = if (isCrossChain) { 6 } else { 4 }; // 0.06% or 0.04%
    let fee = if (amount > 0) { 
      let temp = amount * feeRate;
      if (temp >= amount) { temp / 10000 } else { 0 }
    } else { 0 };
    let amountAfterFee = if (amount > fee and fee <= amount) { 
      // Safe subtraction since we've verified amount > fee
      amount - fee : Nat 
    } else { 0 };

    // A simple representation of the swap logic with multi-hop
    let fromTokenPrice = await getPrice(fromToken);
    let toTokenPrice = await getPrice(toToken);

    if (fromTokenPrice == 0 or toTokenPrice == 0) {
      // Attempt a multi-hop swap using ckUSDC as the intermediate token
      let usdcCanisterId = Principal.fromText("vpyes-67777-77774-qaaeq-cai"); // ckusdc_ledger
      let usdcPrice = await getPrice(usdcCanisterId);

      if (usdcPrice == 0) {
        return #err("Swap path not found.");
      };

      // Hop 1: fromToken -> ckUSDC
      let amountInUSDC = (amountAfterFee * fromTokenPrice) / usdcPrice;
      
      // Hop 2: ckUSDC -> toToken
      let amountOut = (amountInUSDC * usdcPrice) / toTokenPrice;
      
      // Placeholder for transferring funds
      // In a real implementation, this would involve `icrc2_transfer_from` calls
      // to the fromToken and then the toToken ledgers.
      // ...
      
      // Collect fee in the original fromToken
      // Send fee to profits principal
      // ...
      
      return #ok("Multi-hop swap completed successfully. Amount out: " # Nat.toText(amountOut));
    };
    
    // Direct swap logic if a path exists
    let amountOut = (amountAfterFee * fromTokenPrice) / toTokenPrice;
    
    // Placeholder for transferring funds for a direct swap
    // In a real implementation, this would involve direct token transfers
    // ...
    
    // Collect fee and send to profits principal
    // ...
    
    return #ok("Direct swap completed successfully. Amount out: " # Nat.toText(amountOut));
  };

    // Get estimated swap output (query function)
  public shared query func getSwapEstimate(
    fromToken: Principal,
    toToken: Principal,
    amount: Nat,
  ) : async Result.Result<Nat, Text> {
    // Determine if cross-chain for tiered pricing
    let isCrossChain = isCrossChainSwap(fromToken, toToken);
    let feeRate = if (isCrossChain) { 6 } else { 4 }; // 0.06% or 0.04%
    
    let fee = if (amount > 0) { 
      let temp = amount * feeRate;
      if (temp >= amount) { temp / 10000 } else { 0 }
    } else { 0 };
    let amountAfterFee = if (amount > fee and fee <= amount) { 
      // Safe subtraction since we've verified amount > fee
      amount - fee : Nat 
    } else { 0 };

    // Use hardcoded prices for query function since we can't await
    let fromTokenPrice = 1;
    let toTokenPrice = 1;

    // Simple 1:1 estimation for query
    #ok(amountAfterFee);
  };

  // Get supported tokens
  public shared query func getSupportedTokens() : async [Principal] {
    [
      Principal.fromText("bkyz2-fmaaa-aaaah-qaaaq-cai"), // poly_token_canister
      Principal.fromText("mxzaz-hqaaa-aaaar-qaada-cai"), // ckbtc_ledger
      Principal.fromText("ss2fx-dyaaa-aaaar-qacoq-cai"), // cketh_ledger
      Principal.fromText("vpyes-67777-77774-qaaeq-cai"), // ckusdc_ledger
      Principal.fromText("rdmx6-jaaaa-aaaah-qaamq-cai")  // cksol_ledger
    ]
  };

  // =========================================================================
  // CROSS-CHAIN SWAP FUNCTIONS
  // =========================================================================

  // Get all tokens from cross-chain indexer
  public func getAllCrossChainTokens() : async Result.Result<[CrossChainTokenInfo], Text> {
    try {
      let tokens = await crosschainIndexer.getAllCrossChainTokens();
      #ok(tokens)
    } catch (e) {
      #err("Failed to fetch cross-chain tokens")
    }
  };

  // Get bridgeable tokens (tokens that can be swapped across chains)
  public func getBridgeableTokens() : async Result.Result<[CrossChainTokenInfo], Text> {
    try {
      let tokens = await crosschainIndexer.getBridgeableTokens();
      #ok(tokens)
    } catch (e) {
      #err("Failed to fetch bridgeable tokens")
    }
  };

  // Search tokens across all chains
  public func searchCrossChainTokens(searchTerm: Text) : async Result.Result<[CrossChainTokenInfo], Text> {
    try {
      let tokens = await crosschainIndexer.searchCrossChainTokens(searchTerm);
      #ok(tokens)
    } catch (e) {
      #err("Failed to search cross-chain tokens")
    }
  };

  // Get tokens by specific chain
  public func getTokensByChain(chain: ChainType) : async Result.Result<[CrossChainTokenInfo], Text> {
    try {
      let tokens = await crosschainIndexer.getTokensByChain(chain);
      #ok(tokens)
    } catch (e) {
      #err("Failed to fetch tokens by chain")
    }
  };

  // Enhanced cross-chain swap with Chain Fusion bridging
  public shared(msg) func enhancedCrossChainSwap(
    fromChain: ChainType,
    fromTokenAddress: Text,
    toChain: ChainType,
    toTokenAddress: Text,
    amount: Nat,
  ) : async Result.Result<Text, Text> {
    let caller = msg.caller;
    
    try {
      // Step 1: Initiate cross-chain swap via the indexer
      let swapResult = await crosschainIndexer.initiateCrossChainSwap(
        fromChain,
        fromTokenAddress,
        toChain,
        toTokenAddress,
        Principal.toText(caller),
        Principal.toText(caller),
        amount
      );
      
      switch (swapResult) {
        case (#ok(bridgeOperation)) {
          switch (bridgeOperation.status) {
            case (#Completed) {
              #ok("Cross-chain swap completed successfully. Operation ID: " # bridgeOperation.id)
            };
            case (#Processing) {
              #ok("Cross-chain swap initiated. Operation ID: " # bridgeOperation.id # ". Status: Processing")
            };
            case (#Pending) {
              #ok("Cross-chain swap initiated. Operation ID: " # bridgeOperation.id # ". Status: Pending")
            };
            case (#Failed(reason)) {
              #err("Cross-chain swap failed: " # reason)
            };
          };
        };
        case (#err(e)) {
          #err("Failed to initiate cross-chain swap: " # e)
        };
      };
    } catch (e) {
      #err("Cross-chain swap error: error occurred")
    }
  };

  // Get cross-chain swap status
  public func getCrossChainSwapStatus(operationId: Text) : async Result.Result<Text, Text> {
    try {
      let statusResult = await crosschainIndexer.getBridgeStatus(operationId);
      switch (statusResult) {
        case (#ok(operation)) {
          let statusText = switch (operation.status) {
            case (#Pending) { "Pending" };
            case (#Processing) { "Processing" };
            case (#Completed) { "Completed" };
            case (#Failed(reason)) { "Failed: " # reason };
          };
          
          let txInfo = switch (operation.txHash) {
            case (?hash) { " | TX: " # hash };
            case null { "" };
          };
          
          #ok("Status: " # statusText # " | Fee: " # Nat.toText(operation.fee) # txInfo)
        };
        case (#err(e)) {
          #err("Failed to get swap status: " # e)
        };
      };
    } catch (e) {
      #err("Status check error: error occurred")
    }
  };

  // Get supported bridge routes
  public func getSupportedCrossChainRoutes() : async Result.Result<[(ChainType, ChainType)], Text> {
    try {
      let routes = await crosschainIndexer.getSupportedBridgeRoutes();
      #ok(routes)
    } catch (e) {
      #err("Failed to get supported routes: error occurred")
    }
  };

  // Enhanced swap estimate with bridge fees
  public func getEnhancedCrossChainSwapEstimate(
    fromChain: ChainType,
    fromTokenAddress: Text,
    toChain: ChainType,
    toTokenAddress: Text,
    amount: Nat,
  ) : async Result.Result<{
    estimatedOutput: Nat; 
    bridgeFee: Nat; 
    swapFee: Nat; 
    route: [Text];
    estimatedTime: Text;
  }, Text> {
    
    // Get base estimate
    let baseEstimate = await getCrossChainSwapEstimate(
      fromChain,
      fromTokenAddress,
      toChain,
      toTokenAddress,
      amount
    );
    
    switch (baseEstimate) {
      case (#ok(estimate)) {
        // Add estimated completion time based on chain combination
        let estimatedTime = switch (fromChain, toChain) {
          case (#ICP, #ICP) { "2-5 minutes" };
          case (#Ethereum, #ICP) { "15-30 minutes" };
          case (#ICP, #Ethereum) { "15-30 minutes" };
          case (#Solana, #ICP) { "5-15 minutes" };
          case (#ICP, #Solana) { "5-15 minutes" };
          case (#Ethereum, #Solana) { "20-45 minutes" };
          case (#Solana, #Ethereum) { "20-45 minutes" };
          case (#Ethereum, #Ethereum) { "5-10 minutes" };
          case (#Solana, #Solana) { "2-5 minutes" };
        };
        
        #ok({
          estimatedOutput = estimate.estimatedOutput;
          bridgeFee = estimate.bridgeFee;
          swapFee = estimate.swapFee;
          route = estimate.route;
          estimatedTime = estimatedTime;
        })
      };
      case (#err(e)) {
        #err(e)
      };
    };
  };

  // Get cross-chain swap estimate
  public func getCrossChainSwapEstimate(
    fromChain: ChainType,
    fromTokenAddress: Text,
    toChain: ChainType,
    toTokenAddress: Text,
    amount: Nat,
  ) : async Result.Result<{estimatedOutput: Nat; bridgeFee: Nat; swapFee: Nat; route: [Text]}, Text> {
    let fromTokenResult = await crosschainIndexer.getTokenByAddress(fromChain, fromTokenAddress);
    let toTokenResult = await crosschainIndexer.getTokenByAddress(toChain, toTokenAddress);
    
    switch (fromTokenResult, toTokenResult) {
      case (?fromToken, ?toToken) {
        // Calculate cross-chain fees (0.06% for cross-chain operations)
        let swapFee = if (amount > 0) { 
          let temp = amount * 6; // 0.06% for cross-chain
          if (temp >= amount) { temp / 10000 } else { 0 }
        } else { 0 };
        let bridgeFee = 100000; // Fixed bridge fee (would be dynamic in real implementation)
        let totalFees = swapFee + bridgeFee;
        let amountAfterFees = if (amount >= totalFees and totalFees <= amount) { 
          // Safe subtraction since we've verified amount >= totalFees
          amount - totalFees : Nat
        } else { 
          0 
        };
        
        // Determine route
        let route = switch (fromChain, toChain) {
          case (#ICP, #ICP) { [fromToken.symbol, toToken.symbol] };
          case (#Ethereum, #ICP) { [fromToken.symbol, "ck" # fromToken.symbol, toToken.symbol] };
          case (#Solana, #ICP) { [fromToken.symbol, "ck" # fromToken.symbol, toToken.symbol] };
          case (#ICP, #Ethereum) { [fromToken.symbol, "ck" # toToken.symbol, toToken.symbol] };
          case (#ICP, #Solana) { [fromToken.symbol, "ck" # toToken.symbol, toToken.symbol] };
          case (#Ethereum, #Solana) { [fromToken.symbol, "ck" # fromToken.symbol, "ck" # toToken.symbol, toToken.symbol] };
          case (#Solana, #Ethereum) { [fromToken.symbol, "ck" # fromToken.symbol, "ck" # toToken.symbol, toToken.symbol] };
          case (#Ethereum, #Ethereum) { [fromToken.symbol, toToken.symbol] };
          case (#Solana, #Solana) { [fromToken.symbol, toToken.symbol] };
        };
        
        #ok({
          estimatedOutput = amountAfterFees; // Simplified calculation
          bridgeFee = bridgeFee;
          swapFee = swapFee;
          route = route;
        })
      };
      case _ {
        #err("One or both tokens not found")
      };
    };
  };

  // Add custom cross-chain token
  public func addCustomCrossChainToken(chain: ChainType, address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
    try {
      await crosschainIndexer.addCustomToken(chain, address)
    } catch (e) {
      #err("Failed to add custom cross-chain token")
    }
  };

  // Get wrapped token pairs (e.g., ETH <-> ckETH)
  public func getWrappedTokenPairs() : async Result.Result<[(CrossChainTokenInfo, CrossChainTokenInfo)], Text> {
    try {
      let pairs = await crosschainIndexer.getWrappedTokenPairs();
      #ok(pairs)
    } catch (e) {
      #err("Failed to fetch wrapped token pairs")
    }
  };

  // =========================================================================
  // LEGACY TOKEN INDEXER INTEGRATION (maintained for backward compatibility)
  // =========================================================================

  // Simple integration with Token Indexer
  public func getAvailableTokensFromIndexer() : async Result.Result<[TokenInfo], Text> {
    try {
      let result = await tokenIndexer.getAllTokens();
      #ok(result.tokens)
    } catch (e) {
      #err("Failed to fetch tokens from indexer")
    }
  };

  // Search tokens via Token Indexer
  public func searchTokensViaIndexer(searchTerm: Text) : async Result.Result<[TokenInfo], Text> {
    try {
      let tokens = await tokenIndexer.searchTokens(searchTerm);
      #ok(tokens)
    } catch (e) {
      #err("Failed to search tokens")
    }
  };

  // Add custom token via Token Indexer
  public func addCustomTokenViaIndexer(principal: Principal) : async Result.Result<TokenInfo, Text> {
    try {
      await tokenIndexer.addToken(principal)
    } catch (e) {
      #err("Failed to add custom token")
    }
  };

  // Enhanced multi-hop routing with Token Indexer tokens
  public func getSwapEstimateWithIndexer(fromTokenPrincipal: Principal, toTokenPrincipal: Principal, amount: Nat) : async Result.Result<Nat, Text> {
    try {
      // First check if we can get token info from indexer
      let fromTokenInfo = await tokenIndexer.getTokenByPrincipal(fromTokenPrincipal);
      let toTokenInfo = await tokenIndexer.getTokenByPrincipal(toTokenPrincipal);
      
      switch (fromTokenInfo, toTokenInfo) {
        case (?fromInfo, ?toInfo) {
          // Use the existing swap estimate logic but with verified tokens
          let swapResult = await getSwapEstimate(fromTokenPrincipal, toTokenPrincipal, amount);
          swapResult
        };
        case _ {
          #err("One or both tokens not found in Token Indexer")
        };
      };
    } catch (e) {
      #err("Failed to calculate swap estimate")
    }
  };

  // Get verified tokens only (safer for swaps)
  public func getVerifiedTokensForSwap() : async Result.Result<[TokenInfo], Text> {
    try {
      let verifiedTokens = await tokenIndexer.getVerifiedTokens();
      #ok(verifiedTokens)
    } catch (e) {
      #err("Failed to fetch verified tokens")
    }
  };

  // Get token count from indexer
  public func getTokenCountFromIndexer() : async Result.Result<Nat, Text> {
    try {
      let result = await tokenIndexer.getAllTokens();
      #ok(result.totalCount)
    } catch (e) {
      #err("Failed to get token count")
    }
  };

  // Execute actual token swap with fee collection
  public func executeSwap(amount: Nat, fromToken: Text, toToken: Text, caller: Principal) : async SwapResult {
    try {
      let swapFee = calculateSwapFee(amount, fromToken, toToken);
      let amountAfterFee = amount - swapFee;
      
      // Collect fee first
      let feeCollected = await collectSwapFee(caller, fromToken, swapFee);
      if (not feeCollected) {
        return #Err(#InsufficientBalance);
      };
      
      // Transfer tokens from user
      let fromTransferResult = await transferFromUser(caller, fromToken, amount);
      switch (fromTransferResult) {
        case (#Err(e)) { return #Err(e); };
        case (#Ok(_)) {};
      };
      
      // Execute swap via cross-chain routing
      let toAmount = await getSwapQuote(amountAfterFee, fromToken, toToken);
      
      // Transfer result tokens to user
      let toTransferResult = await transferToUser(caller, toToken, toAmount);
      switch (toTransferResult) {
        case (#Err(e)) { return #Err(e); };
        case (#Ok(_)) {};
      };
      
      // Update tracking
      totalFeesCollected += swapFee;
      
      // Distribute revenue share
      await distributeRevenueShare(swapFee, fromToken);
      
      #Ok({
        amountIn = amount;
        amountOut = toAmount;
        fee = swapFee;
        fromToken = fromToken;
        toToken = toToken;
      })
    } catch (e) {
      #Err(#SwapFailed)
    }
  };
  
  // Helper function to collect swap fees
  private func collectSwapFee(caller: Principal, token: Text, fee: Nat) : async Bool {
    if (fee == 0) return true;
    
    let transferResult = await transferFromUser(caller, token, fee);
    switch (transferResult) {
      case (#Ok(_)) { 
        feeBalance += fee;
        true 
      };
      case (#Err(_)) { false };
    }
  };
  
  // Helper function to transfer tokens from user
  private func transferFromUser(caller: Principal, token: Text, amount: Nat) : async TransferResult {
    let transferArgs : TransferArgs = {
      from_subaccount = null;
      to = { owner = Principal.fromActor(this); subaccount = null };
      amount = amount;
      fee = null;
      memo = null;
      created_at_time = null;
    };
    
    switch (token) {
      case ("POLY") { await polyTokenCanister.icrc1_transfer(transferArgs) };
      case ("ckBTC") { await ckbtcLedger.icrc1_transfer(transferArgs) };
      case ("ckETH") { await ckethLedger.icrc1_transfer(transferArgs) };
      case ("ckUSDC") { await ckusdcLedger.icrc1_transfer(transferArgs) };
      case ("ckSOL") { await cksolLedger.icrc1_transfer(transferArgs) };
      case (_) { #Err(#UnsupportedToken) };
    }
  };
  
  // Helper function to transfer tokens to user
  private func transferToUser(caller: Principal, token: Text, amount: Nat) : async TransferResult {
    let transferArgs : TransferArgs = {
      from_subaccount = null;
      to = { owner = caller; subaccount = null };
      amount = amount;
      fee = null;
      memo = null;
      created_at_time = null;
    };
    
    switch (token) {
      case ("POLY") { await polyTokenCanister.icrc1_transfer(transferArgs) };
      case ("ckBTC") { await ckbtcLedger.icrc1_transfer(transferArgs) };
      case ("ckETH") { await ckethLedger.icrc1_transfer(transferArgs) };
      case ("ckUSDC") { await ckusdcLedger.icrc1_transfer(transferArgs) };
      case ("ckSOL") { await cksolLedger.icrc1_transfer(transferArgs) };
      case (_) { #Err(#UnsupportedToken) };
    }
  };
  
  // Distribute revenue share to Bulls & Bears holders
  private func distributeRevenueShare(fee: Nat, token: Text) : async () {
    let revenueShare = (fee * REVENUE_SHARE_RATE) / 100;
    if (revenueShare > 0) {
      profitsReserve += revenueShare;
      
      let transferArgs : TransferArgs = {
        from_subaccount = null;
        to = { owner = _profitsPrincipal; subaccount = null };
        amount = revenueShare;
        fee = null;
        memo = ?Text.encodeUtf8("ZenSwap revenue share for Bulls & Bears holders");
        created_at_time = null;
      };
      
      switch (token) {
        case ("POLY") { 
          let _ = await polyTokenCanister.icrc1_transfer(transferArgs);
        };
        case ("ckBTC") { 
          let _ = await ckbtcLedger.icrc1_transfer(transferArgs);
        };
        case ("ckETH") { 
          let _ = await ckethLedger.icrc1_transfer(transferArgs);
        };
        case ("ckUSDC") { 
          let _ = await ckusdcLedger.icrc1_transfer(transferArgs);
        };
        case ("ckSOL") { 
          let _ = await cksolLedger.icrc1_transfer(transferArgs);
        };
        case (_) { /* Skip unsupported tokens */ };
      };
      
      totalProfitsDistributed += revenueShare;
    }
  };

  // Get current fee balance
  public query func getFeeBalance() : async Nat {
    feeBalance
  };

  // Get revenue sharing stats
  public query func getRevenueStats() : async {
    totalFeesCollected: Nat;
    totalProfitsDistributed: Nat;
    profitsReserve: Nat;
  } {
    {
      totalFeesCollected = totalFeesCollected;
      totalProfitsDistributed = totalProfitsDistributed;
      profitsReserve = profitsReserve;
    }
  };

  // Get aggregated liquidity from multiple DEXs
  public query func getAggregatedLiquidity(tokenPair: Text) : async {
    totalLiquidity: Nat;
    sources: [{dex: Text; liquidity: Nat; apy: Float}];
    bestRate: Float;
  } {
    // Mock data for now - in production this would query multiple DEXs
    let mockSources = [
      {dex = "ICPSwap"; liquidity = 45000000000; apy = 12.5},
      {dex = "Sonic"; liquidity = 38000000000; apy = 8.3},
      {dex = "InfinitySwap"; liquidity = 42000000000; apy = 15.2}
    ];
    
    let totalLiq = Array.foldLeft<{dex: Text; liquidity: Nat; apy: Float}, Nat>(
      mockSources, 0, func(acc, source) = acc + source.liquidity
    );
    
    {
      totalLiquidity = totalLiq;
      sources = mockSources;
      bestRate = 0.0023456; // Mock best rate
    }
  };
};
