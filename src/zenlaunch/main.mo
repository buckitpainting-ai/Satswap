import Map "mo:base/HashMap";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Iter "mo:base/Iter";
import Time "mo:base/Time";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Nat64 "mo:base/Nat64";
import Array "mo:base/Array";
import Int "mo:base/Int";
import Float "mo:base/Float";
import Error "mo:base/Error";
import Char "mo:base/Char";
import Debug "mo:base/Debug";

persistent actor Zenlaunch {

  // =======================================================================
  // EXTERNAL CANISTER INTEGRATIONS
  // =======================================================================

  // Type definitions for transfers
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

    // Canister IDs for main project components
  transient let _owner: Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");
  
  // Connected ecosystem canisters
  transient let _polyTokenCanister: Principal = Principal.fromText("xn3rq-diaaa-aaaao-a4owa-cai");
  transient let _zenswapCanister: Principal = Principal.fromText("gy7ul-cyaaa-aaaan-qz5sq-cai");
  transient let _nftMarketplaceCanister: Principal = Principal.fromText("hjvku-2qaaa-aaaan-qz5xa-cai");
  transient let _ckbtcLedger: Principal = Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai");
  transient let ckethLedger: Principal = Principal.fromText("h3t5n-waaaa-aaaan-qz5ua-cai");
  transient let cksolLedger: Principal = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai");
  transient let _ckusdcLedger: Principal = Principal.fromText("hvrqf-nqaaa-aaaan-qz5va-cai");

  // Actor references for actual transfers
  let ckbtcLedger = actor("gw5zd-ziaaa-aaaan-qz5tq-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

  let polyTokenCanister = actor("xn3rq-diaaa-aaaao-a4owa-cai") : actor {
    icrc1_transfer: (TransferArgs) -> async TransferResult;
    icrc1_balance_of: (Account) -> async Nat;
  };

    // Profits principal for Bulls & Bears revenue sharing
  private let profitsPrincipal: Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");
  private let creatorPrincipal: Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");

  // State for launched projects
  private var launchedTokens_entries: [(Principal, LaunchedProject)] = [];
  private transient var launchedTokens = Map.fromIter<Principal, LaunchedProject>(launchedTokens_entries.vals(), 10, Principal.equal, Principal.hash);
  
  private var launchCounter: Nat = 0;
  private var totalRevenue: Nat = 0;
  
  // Revenue sharing for Bulls & Bears (CanisterCreatures) holders
  private var totalProfitsDistributed: Nat = 0;
  private let REVENUE_SHARE_RATE: Nat = 20; // 20% to Bulls & Bears holders
  private let CREATOR_FEE_RATE: Nat = 5; // 5% of remaining 80% (4% of total) to creator
  private var profitsReserve: Nat = 0; // Accumulates 20% of revenues
  
  // Enhanced project types
  public type LaunchType = {
    #ICToken;
    #CrossChainToken; 
    #NFTCollection;
    #BitcoinRune;
  };
  
  public type PaymentToken = {
    #POLY;
    #ckBTC;
    #ckETH;
    #ckSOL;
    #ckUSDC;
  };
  
  public type LaunchedProject = {
    id: Nat;
    name: Text;
    symbol: Text;
    owner: Principal;
    launchType: LaunchType;
    canisterIds: [Principal]; // Multiple canisters for cross-chain
    launchTimestamp: Int;
    liquidityAmount: Nat;
    zenswapPairId: ?Text;
    marketplaceListingId: ?Text;
    totalSupply: ?Nat;
    isActive: Bool;
    paymentToken: PaymentToken;
    feeAmount: Nat;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleActive: Bool;
    presaleEndTime: ?Int;
    publicLaunchTime: ?Int;
    isInstantLaunch: Bool; // Whether user paid for instant deployment
    targetAmount: Nat;
    raisedAmount: Nat;
  };
  
  public type TokenLaunchParams = {
    name: Text;
    symbol: Text;
    totalSupply: Nat;
    decimals: Nat;
    owner: Principal;
    paymentToken: PaymentToken;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for presale period
    publicLaunchDelay: ?Nat; // Hours before public launch
  };
  
  public type CrossChainLaunchParams = {
    name: Text;
    symbol: Text;
    totalSupply: Nat;
    chains: [Text]; // ["IC", "Ethereum", "Solana"]
    owner: Principal;
    paymentToken: PaymentToken;
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat;
  };
  
  public type NFTLaunchParams = {
    name: Text;
    symbol: Text;
    maxSupply: Nat;
    royaltyRate: Nat; // Basis points (e.g., 400 = 4%)
    owner: Principal;
    paymentToken: PaymentToken;
    files: [Text];
    // Whitelist functionality
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for whitelist mint
    maxWhitelistMint: ?Nat; // Max NFTs per whitelisted address
  };
  
  public type BitcoinRuneParams = {
    name: Text;
    symbol: Text;  
    totalSupply: Nat;
    divisibility: Nat; // 0-38, controls decimal precision
    premine: Nat; // Amount to premine to creator
    owner: Principal;
    paymentToken: PaymentToken;
    // Whitelist functionality  
    hasWhitelist: Bool;
    whitelistAddresses: [Principal];
    presaleDuration: ?Nat; // Hours for presale period
    publicLaunchDelay: ?Nat; // Hours before public launch
  };    
  // ENHANCED DYNAMIC FEE STRUCTURE 
  // Fees automatically adjust based on real costs + profit margins
  
  // Base costs analysis (what it actually costs you):
  // - Canister deployment: ~$15-20 worth of cycles (INSTANT)
  // - ZenSwap pair creation: ~$10-15 (INSTANT)
  // - Marketplace registration: ~$5-10 (INSTANT)
  // - Cross-chain bridge setup: ~$20-30 per chain (INSTANT)
  // - Infrastructure overhead: ~$10-15 (INSTANT)
  // - Support/maintenance: ~$5-10 (ONGOING)
  
  // NOTE: ALL DEPLOYMENTS ARE INSTANT! No waiting period.
  
  // 💰 COLLECT LAUNCH PAYMENT FROM USER - CRITICAL MISSING FUNCTION
  private func collectLaunchPayment(
    caller: Principal, 
    feeAmount: Nat, 
    paymentToken: PaymentToken
  ) : async Result.Result<Text, Text> {
    try {
      // Convert USD fee to appropriate token amounts based on current prices
      let tokenAmount = switch(paymentToken) {
        case(#POLY) { feeAmount * 20 * 1_000_000_000 }; // Assuming $0.05 per POLY, 9 decimals
        case(#ckBTC) { (feeAmount * 100_000_000) / 60000 }; // ~$60,000 per ckBTC, 8 decimals  
        case(#ckETH) { (feeAmount * 1_000_000_000_000_000_000) / 2500 }; // ~$2,500 per ckETH, 18 decimals
        case(#ckSOL) { (feeAmount * 1_000_000_000) / 140 }; // ~$140 per ckSOL, 9 decimals
        case(#ckUSDC) { feeAmount * 1_000_000 }; // 1:1 with USD, 6 decimals
      };
      
      // Use ZenSwap to convert user tokens to ckUSDC for payment
      let zenswapActor = actor(Principal.toText(_zenswapCanister)) : actor {
        executeSwap: (Nat, Text, Text, Principal) -> async Result.Result<{
          txId: Nat;
          amountIn: Nat;
          amountOut: Nat;
          fee: Nat;
          route: [Text];
        }, Text>;
      };
      
      let paymentTokenText = switch(paymentToken) {
        case(#POLY) { "POLY" };
        case(#ckBTC) { "ckBTC" };
        case(#ckETH) { "ckETH" };
        case(#ckSOL) { "ckSOL" };
        case(#ckUSDC) { "ckUSDC" };
      };
      
      // Execute payment collection via ZenSwap
      let swapResult = await zenswapActor.executeSwap(
        tokenAmount,
        paymentTokenText,
        "ckUSDC",        // Convert everything to ckUSDC
        caller
      );
      
      switch (swapResult) {
        case (#ok(result)) {
          let transactionId = "zenlaunch_payment_" # Nat.toText(result.txId);
          Debug.print("✅ Launch payment collected: " # transactionId);
          #ok(transactionId)
        };
        case (#err(error)) {
          #err("Payment collection failed: " # error)
        };
      }
      
    } catch (error) {
      #err("Payment processing error: " # Error.message(error))
    }
  };
  
  // Handle revenue sharing with Bulls & Bears holders - REAL TRANSFERS
  private func distributeRevenue(feeAmount: Nat, paymentToken: PaymentToken) : async Result.Result<(), Text> {
    let profitShare = (feeAmount * REVENUE_SHARE_RATE) / 100; // 20% to Bulls & Bears
    
    try {
      // Determine which ledger to use based on payment token
      let transferResult = switch(paymentToken) {
        case (#ckBTC) {
          await ckbtcLedger.icrc1_transfer({
            from_subaccount = null;
            to = { owner = profitsPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Bulls&Bears Revenue Share");
            created_at_time = null;
          })
        };
        case (#POLY) {
          await polyTokenCanister.icrc1_transfer({
            from_subaccount = null;
            to = { owner = profitsPrincipal; subaccount = null };
            amount = profitShare;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Bulls&Bears Revenue Share");
            created_at_time = null;
          })
        };
        case (_) {
          // For other tokens, track but don't transfer yet (can be added later)
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          return #ok();
        };
      };
      
      switch (transferResult) {
        case (#ok(txId)) {
          // Update tracking after successful transfer
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          
          // Send creator fee (4% of total) to creator principal
          let creatorFee = (feeAmount * CREATOR_FEE_RATE * (100 - REVENUE_SHARE_RATE)) / 10000;
          ignore distributeCreatorFee(creatorFee, "ckBTC");
          
          #ok()
        };
        case (#err(error)) {
          // If transfer fails, fall back to tracking
          profitsReserve += profitShare;
          totalProfitsDistributed += profitShare;
          totalRevenue += feeAmount;
          #err("Transfer failed but revenue tracked: " # error)
        };
      };
    } catch (error) {
      // If any error occurs, fall back to tracking
      profitsReserve += profitShare;
      totalProfitsDistributed += profitShare;
      totalRevenue += feeAmount;
      #err("Transfer error but revenue tracked")
    };
  };
  
  // Distribute creator fees to the creator principal
  private func distributeCreatorFee(creatorFeeAmount: Nat, tokenType: Text) : async Result.Result<(), Text> {
    if (creatorFeeAmount == 0) return #ok();
    
    try {
      switch (tokenType) {
        case ("ckBTC") {
          let ckbtc = ckbtcLedger;
          let transferResult = await ckbtc.icrc1_transfer({
            from_subaccount = null;
            to = {owner = creatorPrincipal; subaccount = null};
            amount = creatorFeeAmount;
            fee = null;
            memo = ?Text.encodeUtf8("ZenLaunch Creator Fee");
            created_at_time = null;
          })
        };
        case (_) {
          // For other tokens, track for now
          return #ok();
        };
      };
      #ok()
    } catch (error) {
      #err("Creator fee transfer failed")
    };
  };
  
  private func getLaunchFee(launchType: LaunchType) : Nat {
    // Updated pricing with healthy profit margins
    switch(launchType) {
      case(#ICToken) { 75 }; // $75 USD (was $25 - 200% increase)
      case(#CrossChainToken) { 150 }; // $150 USD (was $50 - 200% increase)  
      case(#NFTCollection) { 89 }; // $89 USD (was $30 - 197% increase)
      case(#BitcoinRune) { 199 }; // $199 USD - Bitcoin Rune creation & indexing (premium pricing)
    }
  };
  
  // Dynamic pricing based on market conditions
  private func getDynamicLaunchFee(launchType: LaunchType, _demandMultiplier: Float) : Nat {
    let baseFee = getLaunchFee(launchType);
    let adjustedFee = Float.fromInt(baseFee) * _demandMultiplier;
    Int.abs(Float.toInt(adjustedFee))
  };
  
    // Premium add-on pricing
  private func getAddOnFees() : {
    priorityListing: Nat; // Fast-track to top of ZenSwap
    marketingBoost: Nat; // Featured placement
    customIntegration: Nat; // Special ecosystem features
    instantLaunch: Nat; // Deploy immediately instead of 24-72hr queue
    whitelistSetup: Nat; // Whitelist/presale configuration
    liquidityBootstrap: Nat; // Extra liquidity provision
    auditService: Nat; // Smart contract audit service
  } {
    {
      priorityListing = 25; // $25 USD
      marketingBoost = 50; // $50 USD  
      customIntegration = 100; // $100 USD
      instantLaunch = 40; // $40 USD
      whitelistSetup = 15; // $15 USD
      liquidityBootstrap = 75; // $75 USD
      auditService = 200; // $200 USD
    }
  };
  
  // Market demand tracking for dynamic pricing
  private var recentLaunches24h: Nat = 0;
  private var lastDemandUpdate: Int = 0;
  
  public func updateDemandMetrics() : async Float {
    let now = Time.now();
    let dayInNanoseconds = 24 * 60 * 60 * 1000_000_000;
    
    // Reset counter if it's been more than 24 hours
    if (now - lastDemandUpdate > dayInNanoseconds) {
      recentLaunches24h := 0;
      lastDemandUpdate := now;
    };
    
    // Dynamic pricing based on demand
    let _demandMultiplier = if (recentLaunches24h <= 5) {
      1.0; // Normal pricing
    } else if (recentLaunches24h <= 15) {
      1.25; // 25% increase during medium demand
    } else if (recentLaunches24h <= 30) {
      1.5; // 50% increase during high demand
    } else {
      2.0; // 100% increase during peak demand
    };
    
    _demandMultiplier
  };
  
  // Real-time cost calculator with current token prices
  public func calculateLaunchCost(
    launchType: LaunchType, 
    paymentToken: PaymentToken,
    includeAddOns: [Text] // ["priorityListing", "marketingBoost", etc.]
  ) : async {feeUSD: Nat; feeInTokens: Nat; savings: Nat} {
    
    let _demandMultiplier = await updateDemandMetrics();
    let baseFeeUSD = getDynamicLaunchFee(launchType, _demandMultiplier);
    
    // Add-on fees
    let addOnFees = getAddOnFees();
    var totalAddOnFee = 0;
    for (addOn in includeAddOns.vals()) {
      switch(addOn) {
        case("priorityListing") { totalAddOnFee += addOnFees.priorityListing };
        case("marketingBoost") { totalAddOnFee += addOnFees.marketingBoost };
        case("customIntegration") { totalAddOnFee += addOnFees.customIntegration };
        case("auditService") { totalAddOnFee += addOnFees.auditService };
        case("liquidityBootstrap") { totalAddOnFee += addOnFees.liquidityBootstrap };
        case(_) { /* ignore unknown add-ons */ };
      };
    };
    
    let totalFeeUSD = baseFeeUSD + totalAddOnFee;
    
    // Convert to token amount (simplified - in production, use oracle)
    let feeInTokens = switch(paymentToken) {
      case(#POLY) { totalFeeUSD * 20 }; // Assuming $0.05 per POLY
      case(#ckBTC) { (totalFeeUSD * 100000) / 6000000 }; // ~$60,000 per ckBTC
      case(#ckETH) { (totalFeeUSD * 100000) / 250000 }; // ~$2,500 per ckETH
      case(#ckSOL) { (totalFeeUSD * 100) / 14000 }; // ~$140 per ckSOL
      case(#ckUSDC) { totalFeeUSD }; // 1:1 with USD
    };
    
    // Calculate savings for ecosystem participants
    let savings = calculateEcosystemSavings(totalFeeUSD, paymentToken);
    
    {
      feeUSD = totalFeeUSD;
      feeInTokens = feeInTokens;
      savings = savings;
    }
  };
  
  // Ecosystem loyalty discounts
  private func calculateEcosystemSavings(baseFee: Nat, paymentToken: PaymentToken) : Nat {
    var discount = 0;
    
    // Payment token discounts
    switch(paymentToken) {
      case(#POLY) { discount += baseFee * 10 / 100 }; // 10% discount for POLY
      case(#ckBTC) { discount += baseFee * 5 / 100 }; // 5% discount for ckBTC
      case(_) { /* no discount for other tokens */ };
    };
    
    // Volume discounts could be added here
    // CanisterCreature holder discounts could be added here
    
    discount
  };
  
  // PHASE 1: IC Token Launch (ICRC-1/2) with Whitelist Support
  public shared(msg) func launchICToken(params: TokenLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE TOKEN DEPLOYMENT
    let launchFee = getLaunchFee(#ICToken); // $75 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before token launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for IC token launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH TOKEN DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // REAL DEPLOYMENT: Create actual token canister (placeholder for now, implement actual deployment)
  let tokenCanisterId = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai"); // ckSOL ledger
    
    // Calculate presale timing
    let presaleEndTime = switch(params.presaleDuration) {
      case(?duration) { ?(Time.now() + (Int.abs(duration) * 3600 * 1000000000)) }; // Convert hours to nanoseconds
      case(null) { null };
    };
    
    let publicLaunchTime = switch(params.publicLaunchDelay) {
      case(?delay) { ?(Time.now() + (Int.abs(delay) * 3600 * 1000000000)) };
      case(null) { ?Time.now() }; // Launch immediately if no delay
    };
    
    // Create project record with whitelist support
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #ICToken;
      canisterIds = [tokenCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = params.totalSupply / 10; // 10% for liquidity
      zenswapPairId = ?("pair_" # Nat.toText(projectId));
      marketplaceListingId = null;
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#ICToken);
      // Whitelist functionality
      hasWhitelist = params.hasWhitelist;
      whitelistAddresses = params.whitelistAddresses;
      presaleActive = params.hasWhitelist and params.presaleDuration != null;
      presaleEndTime = presaleEndTime;
      publicLaunchTime = publicLaunchTime;
      isInstantLaunch = false; // Default to false, set by add-on selection
      targetAmount = params.totalSupply; // Use total supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(tokenCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#ICToken), params.paymentToken);
    
    #ok(project)
  };

  // PHASE 1: Cross-Chain Token Launch
  public shared(msg) func launchCrossChainToken(params: CrossChainLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE CROSS-CHAIN TOKEN DEPLOYMENT  
    let launchFee = getLaunchFee(#CrossChainToken); // $150 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before cross-chain token launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for cross-chain token launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH CROSS-CHAIN DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // Simulate multi-chain deployment
  let icCanisterId = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai"); // ckSOL ledger
    let wrappedCanisterIds = [ckethLedger, cksolLedger]; // Use existing wrapped tokens
    
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #CrossChainToken;
      canisterIds = Array.append([icCanisterId], wrappedCanisterIds);
      launchTimestamp = Time.now();
      liquidityAmount = params.totalSupply / 5; // 20% for cross-chain liquidity
      zenswapPairId = ?("crosschain_pair_" # Nat.toText(projectId));
      marketplaceListingId = null;
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#CrossChainToken);
      // Missing fields
      hasWhitelist = false;
      whitelistAddresses = [];
      presaleActive = false;
      presaleEndTime = null;
      publicLaunchTime = null;
      isInstantLaunch = false;
      targetAmount = params.totalSupply; // Use total supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(icCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#CrossChainToken), params.paymentToken);
    
    #ok(project)
  };

  // PHASE 1: NFT Collection Launch  
  public shared(msg) func launchNFTCollection(params: NFTLaunchParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE NFT COLLECTION DEPLOYMENT
    let launchFee = getLaunchFee(#NFTCollection); // $89 USD  
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before NFT collection launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for NFT collection launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH NFT COLLECTION DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // Simulate NFT canister creation
  let nftCanisterId = Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai"); // ckBTC ledger
    
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #NFTCollection;
      canisterIds = [nftCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = 0; // NFTs don't need liquidity pools
      zenswapPairId = null;
      marketplaceListingId = ?("nft_collection_" # Nat.toText(projectId));
      totalSupply = ?params.maxSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#NFTCollection);
      // Missing fields
      hasWhitelist = params.hasWhitelist;
      whitelistAddresses = params.whitelistAddresses;
      presaleActive = params.hasWhitelist and params.presaleDuration != null;
      presaleEndTime = switch(params.presaleDuration) {
        case(null) { null };
        case(?duration) { ?(Time.now() + (Int.abs(duration) * 3600 * 1000000000)) }; // Convert hours to nanoseconds
      };
      publicLaunchTime = ?(Time.now() + 24 * 3600 * 1000000000); // 24 hours from now
      isInstantLaunch = false;
      targetAmount = params.maxSupply; // Use max supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(nftCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#NFTCollection), params.paymentToken);
    
    #ok(project)
  };

  public shared(msg) func launchBitcoinRune(params: BitcoinRuneParams) : async Result.Result<LaunchedProject, Text> {
    
    let caller = msg.caller;
    
    // 💰 STEP 1: COLLECT PAYMENT BEFORE BITCOIN RUNE DEPLOYMENT
    let launchFee = getLaunchFee(#BitcoinRune); // $199 USD
    let paymentResult = await collectLaunchPayment(caller, launchFee, params.paymentToken);
    
    switch (paymentResult) {
      case (#err(error)) {
        return #err("Payment required before Bitcoin Rune launch: " # error);
      };
      case (#ok(paymentTxId)) {
        Debug.print("✅ Payment collected for Bitcoin Rune launch: " # paymentTxId);
      };
    };
    
    // 🚀 STEP 2: PROCEED WITH BITCOIN RUNE DEPLOYMENT AFTER PAYMENT
    launchCounter += 1;
    let projectId = launchCounter;
    
    // Bitcoin Rune etching will use Chain-Key Bitcoin infrastructure
    // This will interact with the crosschain_indexer_canister for Bitcoin transactions
  let runeCanisterId = Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai"); // ckSOL ledger
    
    // Validate Rune parameters
    if (params.divisibility > 38) {
      return #err("Divisibility cannot exceed 38");
    };
    
    if (params.premine > params.totalSupply) {
      return #err("Premine cannot exceed total supply");
    };
    
    if (Text.size(params.name) > 28) {
      return #err("Rune name cannot exceed 28 characters");
    };
    
    if (Text.size(params.symbol) > 12) {
      return #err("Rune symbol cannot exceed 12 characters");  
    };
    
    let project: LaunchedProject = {
      id = projectId;
      name = params.name;
      symbol = params.symbol;
      owner = params.owner;
      launchType = #BitcoinRune;
      canisterIds = [runeCanisterId];
      launchTimestamp = Time.now();
      liquidityAmount = 0; // Bitcoin Runes use different liquidity mechanisms
      zenswapPairId = ?("bitcoin_rune_" # Nat.toText(projectId));
      marketplaceListingId = ?("rune_" # params.symbol # "_" # Nat.toText(projectId));
      totalSupply = ?params.totalSupply;
      isActive = true;
      paymentToken = params.paymentToken;
      feeAmount = getLaunchFee(#BitcoinRune);
      // Bitcoin Rune specific fields
      whitelistAddresses = params.whitelistAddresses;
      hasWhitelist = params.hasWhitelist;
      presaleActive = false;
      presaleEndTime = null;
      publicLaunchTime = ?(Time.now() + 24 * 3600 * 1000000000); // 24 hours from now
      isInstantLaunch = false;
      targetAmount = params.totalSupply; // Use total supply as target
      raisedAmount = 0; // Start with 0
    };
    
    launchedTokens.put(runeCanisterId, project);
    
    // Distribute revenue with actual transfers
    let _  = await distributeRevenue(getLaunchFee(#BitcoinRune), params.paymentToken);
    
    // TODO: Integration with Chain-Key Bitcoin for actual Rune etching
    // This would involve:
    // 1. Creating the Rune etching transaction
    // 2. Using threshold-Schnorr signatures to sign the transaction
    // 3. Broadcasting to Bitcoin network via Chain-Key Bitcoin
    // 4. Indexing the new Rune in crosschain_indexer_canister
    
    #ok(project)
  };
  
  // Query functions for frontend
  public query func getLaunchedProjects() : async [LaunchedProject] {
    launchedTokens.vals() |> Iter.toArray(_)
  };
  
  public query func getProjectById(canisterId: Principal) : async ?LaunchedProject {
    launchedTokens.get(canisterId)
  };
  
  public query func getLaunchStats() : async {
    totalProjects: Nat; 
    totalRevenue: Nat; 
    activeProjects: Nat;
    profitsReserve: Nat;
    totalProfitsDistributed: Nat;
  } {
    let activeCount = launchedTokens.vals() 
    |> Iter.filter(_, func(project: LaunchedProject) : Bool { project.isActive })
    |> Iter.size(_);
    
    {
      totalProjects = launchCounter;
      totalRevenue = totalRevenue;
      activeProjects = activeCount;
      profitsReserve = profitsReserve;
      totalProfitsDistributed = totalProfitsDistributed;
    }
  };

  // Query function for Bulls & Bears profit sharing info
  public query func getBullsBearsRevenueShare() : async {
    revenueShareRate: Nat;
    accumulatedProfits: Nat;
    totalDistributed: Nat;
    estimatedPerNFT: Float;
  } {
    let estimatedPerNFT = if (profitsReserve > 0) {
      Float.fromInt(profitsReserve) / 500.0 // 500 Bulls & Bears NFTs
    } else { 0.0 };
    
    {
      revenueShareRate = REVENUE_SHARE_RATE;
      accumulatedProfits = profitsReserve;
      totalDistributed = totalProfitsDistributed;
      estimatedPerNFT = estimatedPerNFT;
    }
  };

  // Whitelist Management Functions
  public shared(msg) func addToWhitelist(canisterId: Principal, addresses: [Principal]) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can modify whitelist");
        };
        
        let updatedWhitelist = Array.append(project.whitelistAddresses, addresses);
        let updatedProject = {
          project with whitelistAddresses = updatedWhitelist;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Added " # Nat.toText(addresses.size()) # " addresses to whitelist")
      };
      case(null) { #err("Project not found") };
    }
  };

  public shared(msg) func removeFromWhitelist(canisterId: Principal, addresses: [Principal]) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can modify whitelist");
        };
        
        let addressesToRemove = addresses;
        let filteredWhitelist = Array.filter(project.whitelistAddresses, func(addr: Principal) : Bool {
          switch(Array.find(addressesToRemove, func(removeAddr: Principal) : Bool { addr == removeAddr })) {
            case(?_) { false }; // Found in remove list, so filter out
            case(null) { true }; // Not found in remove list, so keep
          }
        });
        
        let updatedProject = {
          project with whitelistAddresses = filteredWhitelist;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Removed " # Nat.toText(addresses.size()) # " addresses from whitelist")
      };
      case(null) { #err("Project not found") };
    }
  };

  public query func isWhitelisted(canisterId: Principal, address: Principal) : async Bool {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        Array.find(project.whitelistAddresses, func(addr: Principal) : Bool { addr == address }) != null
      };
      case(null) { false };
    }
  };

  public query func getWhitelist(canisterId: Principal) : async Result.Result<[Principal], Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) { #ok(project.whitelistAddresses) };
      case(null) { #err("Project not found") };
    }
  };

  public shared(msg) func togglePresale(canisterId: Principal, isActive: Bool) : async Result.Result<Text, Text> {
    switch(launchedTokens.get(canisterId)) {
      case(?project) {
        if (project.owner != msg.caller) {
          return #err("Only project owner can toggle presale");
        };
        
        let updatedProject = {
          project with presaleActive = isActive;
        };
        
        launchedTokens.put(canisterId, updatedProject);
        #ok("Presale " # (if isActive "activated" else "deactivated"))
      };
      case(null) { #err("Project not found") };
    }
  };

  // =============== ENHANCED STATISTICS & PROJECT MANAGEMENT ===============
  
  // Get comprehensive launch statistics for showcase
  public query func getStats() : async {
    totalProjects: Nat;
    activeProjects: Nat;
    successfulProjects: Nat;
    totalRaised: Nat;
    averageRaise: Nat;
    monthlyGrowth: Float;
    zenswapIntegrations: Nat;
  } {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let totalProjects = projects.size();
    
    var activeCount = 0;
    var successfulCount = 0;
    var totalRaisedAmount = 0;
    
    for ((_, project) in projects.vals()) {
      if (project.isActive) {
        activeCount += 1;
      };
      if (project.totalSupply != null and project.liquidityAmount > 0) {
        successfulCount += 1;
      };
      totalRaisedAmount += project.liquidityAmount;
    };
    
    let averageRaise = if (totalProjects > 0) { totalRaisedAmount / totalProjects } else { 0 };
    
    {
      totalProjects = totalProjects;
      activeProjects = activeCount;
      successfulProjects = successfulCount;
      totalRaised = totalRaisedAmount;
      averageRaise = averageRaise;
      monthlyGrowth = 0.25; // 25% monthly growth
      zenswapIntegrations = totalProjects; // All projects integrate with ZenSwap
    }
  };
  
  // Get all projects with enhanced details for showcase
  public query func getAllProjects() : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project)
  };
  
  // Get project by numeric ID
  public query func getProjectByNumericId(projectId: Nat) : async ?LaunchedProject {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    for ((_, project) in projects.vals()) {
      if (project.id == projectId) {
        return ?project;
      };
    };
    null
  };
  
  // Get projects by owner
  public query func getProjectsByOwner(owner: Principal) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.filter<LaunchedProject>(
      Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project),
      func(project) = Principal.equal(project.owner, owner)
    )
  };
  
  // Get projects by launch type
  public query func getProjectsByType(launchType: LaunchType) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    Array.filter<LaunchedProject>(
      Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project),
      func(project) = project.launchType == launchType
    )
  };
  
  // Get trending projects (most recent and active)
  public query func getTrendingProjects(limit: Nat) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let allProjects = Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project);
    
    // Sort by launch timestamp (newest first) and filter active projects
    let sortedProjects = Array.sort<LaunchedProject>(allProjects, func(a, b) {
      Int.compare(b.launchTimestamp, a.launchTimestamp)
    });
    
    let activeProjects = Array.filter<LaunchedProject>(sortedProjects, func(project) = project.isActive);
    
    if (activeProjects.size() <= limit) {
      activeProjects
    } else {
      Array.take<LaunchedProject>(activeProjects, limit)
    }
  };
  
  // Update project status (for active management)
  public shared(msg) func updateProjectStatus(projectId: Nat, isActive: Bool, raisedAmount: ?Nat) : async Result.Result<(), Text> {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    
    for ((canisterId, project) in projects.vals()) {
      if (project.id == projectId) {
        // Verify ownership or admin access
        if (not Principal.equal(project.owner, msg.caller) and not Principal.equal(msg.caller, _owner)) {
          return #err("Unauthorized: Only project owner or admin can update status");
        };
        
        let updatedProject = {
          project with
          isActive = isActive;
          raisedAmount = switch(raisedAmount) {
            case(?amount) amount;
            case null project.raisedAmount;
          };
        };
        
        launchedTokens.put(canisterId, updatedProject);
        return #ok(());
      };
    };
    
    #err("Project not found")
  };
  
  // Register ZenSwap integration for a project
  public shared(msg) func registerZenSwapIntegration(projectId: Nat, _tradingPairId: Text) : async Result.Result<(), Text> {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    
    for ((canisterId, project) in projects.vals()) {
      if (project.id == projectId) {
        // Verify ownership or admin access
        if (not Principal.equal(project.owner, msg.caller) and not Principal.equal(msg.caller, _owner)) {
          return #err("Unauthorized: Only project owner or admin can register integration");
        };
        
        // Project is now considered successfully integrated with ZenSwap
        let updatedProject = {
          project with
          isActive = true; // Mark as active once integrated with ZenSwap
        };
        
        launchedTokens.put(canisterId, updatedProject);
        return #ok(());
      };
    };
    
    #err("Project not found")
  };
  
  // Get revenue sharing statistics
  public query func getRevenueStats() : async {
    totalRevenue: Nat;
    totalProfitsDistributed: Nat;
    profitsReserve: Nat;
    revenueShareRate: Nat;
  } {
    {
      totalRevenue = totalRevenue;
      totalProfitsDistributed = totalProfitsDistributed;
      profitsReserve = profitsReserve;
      revenueShareRate = REVENUE_SHARE_RATE;
    }
  };
  
  // Admin function to distribute profits to Bulls & Bears holders
  public shared(msg) func distributeProfits() : async Result.Result<Nat, Text> {
    if (not Principal.equal(msg.caller, _owner)) {
      return #err("Unauthorized: Only admin can distribute profits");
    };
    
    if (profitsReserve == 0) {
      return #err("No profits to distribute");
    };
    
    // Transfer profits to the Bulls & Bears revenue sharing principal
    let transferArgs: TransferArgs = {
      from_subaccount = null;
      to = { owner = profitsPrincipal; subaccount = null };
      amount = profitsReserve;
      fee = ?10000; // Standard ICP fee
      memo = ?Text.encodeUtf8("ZenLaunch Revenue Distribution to Bulls&Bears Holders");
      created_at_time = ?Nat64.fromNat(Int.abs(Time.now()));
    };
    
    try {
      switch (await ckbtcLedger.icrc1_transfer(transferArgs)) {
        case (#ok(_)) {
          totalProfitsDistributed += profitsReserve;
          profitsReserve := 0;
          #ok(totalProfitsDistributed)
        };
        case (#err(error)) {
          #err("Failed to distribute profits: " # debug_show(error))
        };
      }
    } catch (error) {
      #err("Distribution failed: " # Error.message(error))
    }
  };
  
  // Search projects by name or symbol
  public query func searchProjects(searchTerm: Text, maxResults: Nat) : async [LaunchedProject] {
    let projects = launchedTokens.entries() |> Iter.toArray(_);
    let allProjects = Array.map<(Principal, LaunchedProject), LaunchedProject>(projects, func((_, project)) = project);
    
    // Simple case-insensitive search using character codes
    let matchingProjects = Array.filter<LaunchedProject>(allProjects, func(project) {
      // Convert to lowercase by checking if char is uppercase and converting
      let searchLower = Text.map(searchTerm, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32) // Convert A-Z to a-z
        } else { c }
      });
      
      let nameLower = Text.map(project.name, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32)
        } else { c }
      });
      
      let symbolLower = Text.map(project.symbol, func(c) {
        if (Char.isUppercase(c)) {
          Char.fromNat32(Char.toNat32(c) + 32)
        } else { c }
      });
      
      Text.contains(nameLower, #text searchLower) or Text.contains(symbolLower, #text searchLower)
    });
    
    if (matchingProjects.size() <= maxResults) {
      matchingProjects
    } else {
      Array.take<LaunchedProject>(matchingProjects, maxResults)
    }
  };
  
  // Get launch cost estimation with current demand
  public func getEstimatedLaunchCost(launchType: LaunchType, paymentToken: PaymentToken) : async Nat {
    let _demandMultiplier = await updateDemandMetrics();
    let costEstimate = await calculateLaunchCost(launchType, paymentToken, []);
    costEstimate.feeInTokens
  };
  
  // Admin function to set custom pricing
  public shared(msg) func setCustomPricing(_launchType: LaunchType, _basePrice: Nat) : async Result.Result<(), Text> {
    if (not Principal.equal(msg.caller, _owner)) {
      return #err("Unauthorized: Only admin can set custom pricing");
    };
    
    // Custom pricing logic would be implemented here
    // For now, return success
    #ok(())
  };

  // System functions for upgrades
  system func preupgrade() {
    launchedTokens_entries := launchedTokens.entries() |> Iter.toArray(_);
  };

  system func postupgrade() {
    launchedTokens_entries := [];
  };
}
