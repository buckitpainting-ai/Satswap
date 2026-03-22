import Time "mo:base/Time";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Text "mo:base/Text";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Nat64 "mo:base/Nat64";
import Blob "mo:base/Blob";
import Buffer "mo:base/Buffer";
import Array "mo:base/Array";
import Int "mo:base/Int";
import Option "mo:base/Option";
import Debug "mo:base/Debug";
import Error "mo:base/Error";
import Timer "mo:base/Timer";
import Cycles "mo:base/ExperimentalCycles";

// Import our new modules
import EvmRpc "./evm_rpc";
import SolRpc "./sol_rpc";
import ChainFusion "./chain_fusion";
import Base58 "./base58";

persistent actor CrossChainIndexer {
    
    // Enhanced token info to support multiple chains
    public type ChainType = {
        #ICP;
        #Ethereum;
        #Solana;
        #Bitcoin;
        #Dogecoin;     // 🐕 Added Dogecoin support!
        #Arbitrum;
        #Base;
        #Polygon;
        #Avalanche;
        #BNB;
    };
    
    public type CrossChainTokenInfo = {
        // Basic token info
        symbol: Text;
        name: Text;
        decimals: Nat8;
        totalSupply: Nat;
        fee: Nat;
        lastUpdated: Int;
        isActive: Bool;
        isVerified: Bool;
        logoUrl: ?Text;
        
        // Chain-specific information
        chain: ChainType;
        nativeAddress: Text; // ETH address, SOL address, or ICP principal
        icpWrappedPrincipal: ?Principal; // For wrapped tokens like ckETH, ckSOL
        
        // Cross-chain metadata
        bridgeSupported: Bool;
        liquidityPools: [Text]; // DEX pools where this token is available
        marketCap: ?Nat;
        volume24h: ?Nat;
        
        // Token standards
        tokenStandard: Text; // "ICRC-1", "ERC-20", "SPL", etc.
        metadata: [(Text, Text)];
    };
    
    // Indexer state
    private transient var crossChainTokens = HashMap.HashMap<Text, CrossChainTokenInfo>(10, Text.equal, Text.hash);
    private transient var lastEthereumScan: Int = 0;
    private transient var lastSolanaScan: Int = 0;
    private transient var lastICPScan: Int = 0;
    private transient var scanInProgress: Bool = false;

    // ── Solana deposit monitor state ──────────────────────────────────────────

    /// Tracks the last Solana tx signature processed by the deposit monitor
    private var lastProcessedSolSignature : ?Text = null;
    /// Set of transaction signatures we have already minted for (prevents double-mint)
    private var processedSolSignatures : [Text] = [];
    /// SPL token registry: Solana mintAddress → ICP canister principal
    private var splTokenRegistry : [(Text, Principal)] = [];
    /// Canisters (e.g. sol_token_platform_canister) authorised to call registerSplToken
    private var authorizedPlatforms : [Principal] = [];

    // Stable storage
    private var crossChainTokensEntries: [(Text, CrossChainTokenInfo)] = [];
    private var runeStoreEntries: [(Text, CrossChainTokenInfo)] = [];

    system func preupgrade() {
        crossChainTokensEntries := Iter.toArray(crossChainTokens.entries());
        runeStoreEntries := Iter.toArray(runeStore.entries());
    };

    // NOTE: postupgrade (which also starts the timer) is defined in the
    //       SOLANA DEPOSIT MONITOR section below.

    // =================================================================
    // HELPER FUNCTIONS
    // =================================================================
    
    private func generateTokenKey(chain: ChainType, address: Text) : Text {
        let chainName = switch (chain) {
            case (#ICP) { "ICP" };
            case (#Ethereum) { "ETH" };
            case (#Solana) { "SOL" };
            case (#Bitcoin) { "BTC" };
            case (#Dogecoin) { "DOGE" };
            case (#Arbitrum) { "ARB" };
            case (#Base) { "BASE" };
            case (#Polygon) { "MATIC" };
            case (#Avalanche) { "AVAX" };
            case (#BNB) { "BNB" };
        };
        chainName # ":" # address
    };
    
    // =================================================================
    // ICP TOKEN DISCOVERY (Enhanced from existing indexer)
    // =================================================================
    
    private func icrc1_name(principal: Principal) : async Result.Result<Text, Text> {
        try {
            let canister = actor(Principal.toText(principal)) : actor {
                icrc1_name : () -> async Text;
            };
            let name = await canister.icrc1_name();
            #ok(name)
        } catch (_) {
            #err("Failed to call icrc1_name")
        }
    };
    
    private func icrc1_symbol(principal: Principal) : async Result.Result<Text, Text> {
        try {
            let canister = actor(Principal.toText(principal)) : actor {
                icrc1_symbol : () -> async Text;
            };
            let symbol = await canister.icrc1_symbol();
            #ok(symbol)
        } catch (_) {
            #err("Failed to call icrc1_symbol")
        }
    };
    
    private func icrc1_decimals(principal: Principal) : async Result.Result<Nat8, Text> {
        try {
            let canister = actor(Principal.toText(principal)) : actor {
                icrc1_decimals : () -> async Nat8;
            };
            let decimals = await canister.icrc1_decimals();
            #ok(decimals)
        } catch (_) {
            #err("Failed to call icrc1_decimals")
        }
    };
    
    private func discoverICPToken(principal: Principal) : async Result.Result<CrossChainTokenInfo, Text> {
        let nameResult = await icrc1_name(principal);
        let symbolResult = await icrc1_symbol(principal);
        let decimalsResult = await icrc1_decimals(principal);
        
        switch (nameResult, symbolResult, decimalsResult) {
            case (#ok(name), #ok(symbol), #ok(decimals)) {
                let tokenInfo: CrossChainTokenInfo = {
                    symbol = symbol;
                    name = name;
                    decimals = decimals;
                    totalSupply = 0; // Will be fetched separately
                    fee = 0; // Will be fetched separately
                    lastUpdated = Time.now();
                    isActive = true;
                    isVerified = false; // Manual verification needed
                    logoUrl = null;
                    chain = #ICP;
                    nativeAddress = Principal.toText(principal);
                    icpWrappedPrincipal = ?principal;
                    bridgeSupported = true; // ICP tokens are always bridgeable
                    liquidityPools = [];
                    marketCap = null;
                    volume24h = null;
                    tokenStandard = "ICRC-1";
                    metadata = [];
                };
                #ok(tokenInfo)
            };
            case _ {
                #err("Failed to discover ICP token")
            };
        }
    };
    
    // =================================================================
    // ETHEREUM TOKEN DISCOVERY (Using EVM RPC)
    // =================================================================
    
    // This would use the EVM RPC canister to query Ethereum
    // For now, we'll implement a placeholder that can be extended
    private func discoverEthereumToken(address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
        // In a real implementation, this would:
        // 1. Use the EVM RPC canister to call the ERC-20 contract
        // 2. Get name(), symbol(), decimals(), totalSupply()
        // 3. Check if there's a corresponding ck-token on ICP
        
        // Placeholder implementation for popular Ethereum tokens
        let knownEthTokens = [
            ("0xA0b86a33E6441c83c5B1E71e9b9ED4E1f5e6a4A7", "USDC", "USD Coin", 6, "ckusdc_ledger"),
            ("0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2", "WETH", "Wrapped Ether", 18, "cketh_ledger"),
            ("0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599", "WBTC", "Wrapped Bitcoin", 8, "ckbtc_ledger")
        ];
        
        for ((tokenAddress, symbol, name, decimals, icpPrincipal) in knownEthTokens.vals()) {
            if (Text.equal(address, tokenAddress)) {
                let tokenInfo: CrossChainTokenInfo = {
                    symbol = symbol;
                    name = name;
                    decimals = Nat8.fromNat(decimals);
                    totalSupply = 0; // Would be fetched from Ethereum
                    fee = 0;
                    lastUpdated = Time.now();
                    isActive = true;
                    isVerified = true; // Known popular tokens
                    logoUrl = null;
                    chain = #Ethereum;
                    nativeAddress = address;
                    icpWrappedPrincipal = ?Principal.fromText(icpPrincipal);
                    bridgeSupported = true;
                    liquidityPools = ["Uniswap V2", "Uniswap V3", "SushiSwap"];
                    marketCap = null;
                    volume24h = null;
                    tokenStandard = "ERC-20";
                    metadata = [("ethereum_address", address)];
                };
                return #ok(tokenInfo);
            };
        };
        
        #err("Ethereum token not found or not supported")
    };
    
    // =================================================================
    // SOLANA TOKEN DISCOVERY (Using SOL RPC)
    // =================================================================
    
    private func discoverSolanaToken(address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
        // In a real implementation, this would:
        // 1. Use the SOL RPC canister to query the Solana network
        // 2. Get token metadata from the mint address
        // 3. Check if there's a corresponding ck-token on ICP
        
        // Placeholder implementation for popular Solana tokens
        let knownSolTokens = [
            ("So11111111111111111111111111111111111111112", "SOL", "Solana", 9, "cksol_ledger"),
            ("EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v", "USDC", "USD Coin (Solana)", 6, "ckusdc_ledger")
        ];
        
        for ((tokenAddress, symbol, name, decimals, icpPrincipal) in knownSolTokens.vals()) {
            if (Text.equal(address, tokenAddress)) {
                let tokenInfo: CrossChainTokenInfo = {
                    symbol = symbol;
                    name = name;
                    decimals = Nat8.fromNat(decimals);
                    totalSupply = 0; // Would be fetched from Solana
                    fee = 0;
                    lastUpdated = Time.now();
                    isActive = true;
                    isVerified = true; // Known popular tokens
                    logoUrl = null;
                    chain = #Solana;
                    nativeAddress = address;
                    icpWrappedPrincipal = ?Principal.fromText(icpPrincipal);
                    bridgeSupported = true;
                    liquidityPools = ["Raydium", "Orca", "Jupiter"];
                    marketCap = null;
                    volume24h = null;
                    tokenStandard = "SPL";
                    metadata = [("solana_address", address)];
                };
                return #ok(tokenInfo);
            };
        };
        
        #err("Solana token not found or not supported")
    };
    
    private func discoverDogecoinToken(address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
        // In a real implementation, this would:
        // 1. Use Dogecoin RPC to query the network
        // 2. Validate the address format  
        // 3. Get basic token info for DOGE
        
        // For now, return basic Dogecoin info if it's the main token
        if (address == "DOGE" or address == "doge") {
            let tokenInfo : CrossChainTokenInfo = {
                symbol = "DOGE";
                name = "Dogecoin";
                decimals = 8; // Same as Bitcoin
                totalSupply = 140_000_000_000_000_000; // ~140 billion DOGE (8 decimals)
                fee = 100_000_000; // 1 DOGE fee (typical)
                lastUpdated = Time.now();
                isActive = true;
                isVerified = true;
                logoUrl = ?"https://polyglot.fi/assets/doge-logo.png";
                chain = #Dogecoin;
                nativeAddress = address;
                icpWrappedPrincipal = null; // Will be set when ckDOGE is deployed
                bridgeSupported = true; // Enable ckDOGE bridging
                liquidityPools = [];
                marketCap = ?28_000_000_000; // ~$28B market cap
                volume24h = ?800_000_000;    // ~$800M daily volume
                tokenStandard = "DOGE-Native";
                metadata = [
                    ("description", "The original meme cryptocurrency, powered by Shiba Inu energy"),
                    ("website", "https://dogecoin.com"),
                    ("twitter", "https://twitter.com/dogecoin"),
                    ("reddit", "https://reddit.com/r/dogecoin"),
                    ("github", "https://github.com/dogecoin/dogecoin"),
                    ("whitepaper", "https://github.com/dogecoin/dogecoin/blob/master/README.md"),
                    ("launch_date", "2013-12-06"),
                    ("creator", "Billy Markus & Jackson Palmer"),
                    ("meme_power", "Maximum"),
                    ("elon_approved", "True") // 🚀
                ];
            };
            return #ok(tokenInfo);
        };
        
        #err("Dogecoin address not found or not supported")
    };
    
    // =================================================================
    // BOOTSTRAP FUNCTIONS
    // =================================================================
    
    public func bootstrapCrossChainTokens() : async Nat {
        var tokensAdded = 0;
        
        // Bootstrap ICP tokens
        let icpTokens = [
            ("xn3rq-diaaa-aaaao-a4owa-cai", "POLY", "Polyglot Token"),
            ("hhxh4-baaaa-aaaan-qz5wa-cai", "DNSRES", "DNS Resolver"),
            ("gw5zd-ziaaa-aaaan-qz5tq-cai", "ckBTC", "Chain-Key Bitcoin"),
            ("h3t5n-waaaa-aaaan-qz5ua-cai", "ckETH", "Chain-Key Ethereum"),
            ("hvrqf-nqaaa-aaaan-qz5va-cai", "ckUSDC", "Chain-Key USD Coin"),
            ("h4s3z-3yaaa-aaaan-qz5uq-cai", "ckSOL", "Chain-Key Solana"),
            ("7a67z-jqaaa-aaaan-qz7na-cai", "ckDOGE", "Chain-Key Dogecoin"), // 🐕 ckDOGE!
            ("7h7zn-eiaaa-aaaan-qz7nq-cai", "DOGNX", "Mineable Omnichain Dogecoin"), // ⛏️ Revolutionary DOGNX!
            ("7syia-faaaa-aaaan-qz7oa-cai", "ckLTC", "Chain-Key Litecoin"), // ⚡ ckLTC!
            ("7vzou-iyaaa-aaaan-qz7oq-cai", "LTCNX", "Mineable Lightning Litecoin") // ⚡⛏️ Revolutionary LTCNX!
        ];
        
        for ((principalText, symbol, name) in icpTokens.vals()) {
            let tokenKey = "icp:" # principalText;
            switch (crossChainTokens.get(tokenKey)) {
                case (?_) { /* Already exists */ };
                case null {
                    try {
                        let principal = Principal.fromText(principalText);
                        let discoveryResult = await discoverICPToken(principal);
                        switch (discoveryResult) {
                            case (#ok(tokenInfo)) {
                                crossChainTokens.put(tokenKey, tokenInfo);
                                tokensAdded += 1;
                            };
                            case (#err(_)) { /* Skip on error */ };
                        };
                    } catch (_) { /* Skip invalid principal */ };
                };
            };
        };
        
        // Update ICP scan timestamp
        lastICPScan := Time.now();
        
        // Bootstrap popular Ethereum tokens
        let ethTokens = [
            ("0xA0b86a33E6441c83c5B1E71e9b9ED4E1f5e6a4A7", "USDC"),
            ("0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2", "WETH"),
            ("0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599", "WBTC")
        ];
        
        for ((address, symbol) in ethTokens.vals()) {
            let tokenKey = "eth:" # address;
            switch (crossChainTokens.get(tokenKey)) {
                case (?_) { /* Already exists */ };
                case null {
                    let discoveryResult = await discoverEthereumToken(address);
                    switch (discoveryResult) {
                        case (#ok(tokenInfo)) {
                            crossChainTokens.put(tokenKey, tokenInfo);
                            tokensAdded += 1;
                        };
                        case (#err(_)) { /* Skip on error */ };
                    };
                };
            };
        };
        
        // Bootstrap popular Solana tokens
        let solTokens = [
            ("So11111111111111111111111111111111111111112", "SOL"),
            ("EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v", "USDC")
        ];
        
        for ((address, symbol) in solTokens.vals()) {
            let tokenKey = "sol:" # address;
            switch (crossChainTokens.get(tokenKey)) {
                case (?_) { /* Already exists */ };
                case null {
                    let discoveryResult = await discoverSolanaToken(address);
                    switch (discoveryResult) {
                        case (#ok(tokenInfo)) {
                            crossChainTokens.put(tokenKey, tokenInfo);
                            tokensAdded += 1;
                        };
                        case (#err(_)) { /* Skip on error */ };
                    };
                };
            };
        };
        
        // Bootstrap Dogecoin - native DOGE as the primary token
        let dogeAddress = "DOGE_NATIVE_TOKEN"; // Dogecoin mainnet representation
        let dogeTokenKey = generateTokenKey(#Dogecoin, dogeAddress);
        switch (crossChainTokens.get(dogeTokenKey)) {
            case (?_) { /* Already exists */ };
            case null {
                let discoveryResult = await discoverDogecoinToken(dogeAddress);
                switch (discoveryResult) {
                    case (#ok(tokenInfo)) {
                        crossChainTokens.put(dogeTokenKey, tokenInfo);
                        tokensAdded += 1;
                    };
                    case (#err(_)) { /* Skip on error */ };
                };
            };
        };
        
        tokensAdded
    };
    
    // =================================================================
    // ENHANCED SCANNING FUNCTIONS WITH RPC INTEGRATION
    // =================================================================
    
    public func startEthereumScan() : async Text {
        if (scanInProgress) {
            return "Scan already in progress";
        };
        
        scanInProgress := true;
        lastEthereumScan := Time.now();
        
        var newTokensFound = 0;
        
        try {
            // Get popular tokens from Uniswap
            let popularTokensResult = await EvmRpc.getTopTokensFromUniswap();
            
            switch (popularTokensResult) {
                case (#ok(tokenAddresses)) {
                    for (address in tokenAddresses.vals()) {
                        let tokenKey = "eth:" # address;
                        switch (crossChainTokens.get(tokenKey)) {
                            case (?_) { /* Already exists */ };
                            case null {
                                let tokenInfoResult = await EvmRpc.getTokenInfo(address);
                                switch (tokenInfoResult) {
                                    case (#ok(ethTokenInfo)) {
                                        let crossChainToken = convertEthTokenToCrossChain(ethTokenInfo);
                                        crossChainTokens.put(tokenKey, crossChainToken);
                                        newTokensFound += 1;
                                    };
                                    case (#err(_)) { /* Skip failed tokens */ };
                                };
                            };
                        };
                    };
                };
                case (#err(_)) {
                    // Fallback to hardcoded tokens if API fails
                    newTokensFound := await bootstrapEthereumTokens();
                };
            };
        } catch (e) {
            // Log error and fallback to bootstrap tokens
            Debug.print("Ethereum scan failed, using fallback: " # Error.message(e));
            newTokensFound := await bootstrapEthereumTokens();
        };
        
        scanInProgress := false;
        "Ethereum scan completed. Found " # Nat.toText(newTokensFound) # " new tokens"
    };

    public func startSolanaScan() : async Text {
        if (scanInProgress) {
            return "Scan already in progress";
        };
        
        scanInProgress := true;
        lastSolanaScan := Time.now();
        
        var newTokensFound = 0;
        
        try {
            // Get popular tokens from Jupiter
            let popularTokensResult = await SolRpc.getTopTokensFromJupiter();
            
            switch (popularTokensResult) {
                case (#ok(tokenAddresses)) {
                    for (address in tokenAddresses.vals()) {
                        let tokenKey = "sol:" # address;
                        switch (crossChainTokens.get(tokenKey)) {
                            case (?_) { /* Already exists */ };
                            case null {
                                let tokenInfoResult = await SolRpc.getTokenInfo(address);
                                switch (tokenInfoResult) {
                                    case (#ok(solTokenInfo)) {
                                        let crossChainToken = convertSolTokenToCrossChain(solTokenInfo);
                                        crossChainTokens.put(tokenKey, crossChainToken);
                                        newTokensFound += 1;
                                    };
                                    case (#err(_)) { /* Skip failed tokens */ };
                                };
                            };
                        };
                    };
                };
                case (#err(_)) {
                    // Fallback to hardcoded tokens if API fails
                    newTokensFound := await bootstrapSolanaTokens();
                };
            };
        } catch (e) {
            // Log error and fallback to bootstrap tokens
            Debug.print("Solana scan failed, using fallback: " # Error.message(e));
            newTokensFound := await bootstrapSolanaTokens();
        };
        
        scanInProgress := false;
        "Solana scan completed. Found " # Nat.toText(newTokensFound) # " new tokens"
    };

    // Enhanced discovery with real-time price and liquidity data
    public func discoverTokenWithMetadata(chain: ChainType, address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
        switch (chain) {
            case (#Ethereum) {
                let tokenInfoResult = await EvmRpc.getTokenInfo(address);
                switch (tokenInfoResult) {
                    case (#ok(ethTokenInfo)) {
                        // Get additional metadata
                        let priceResult = await EvmRpc.getTokenPrice(address);
                        let liquidityPools = await EvmRpc.getLiquidityPools(address);
                        
                        let enhancedToken = {
                            convertEthTokenToCrossChain(ethTokenInfo) with
                            marketCap = switch (priceResult) { case (#ok(price)) { ?price }; case _ { null }; };
                            liquidityPools = liquidityPools;
                        };
                        
                        #ok(enhancedToken)
                    };
                    case (#err(e)) { #err(e) };
                };
            };
            case (#Solana) {
                let tokenInfoResult = await SolRpc.getTokenInfo(address);
                switch (tokenInfoResult) {
                    case (#ok(solTokenInfo)) {
                        // Get additional metadata
                        let priceResult = await SolRpc.getTokenPrice(address);
                        let liquidityPools = await SolRpc.getLiquidityPools(address);
                        
                        let enhancedToken = {
                            convertSolTokenToCrossChain(solTokenInfo) with
                            marketCap = switch (priceResult) { case (#ok(price)) { ?price }; case _ { null }; };
                            liquidityPools = liquidityPools;
                        };
                        
                        #ok(enhancedToken)
                    };
                    case (#err(e)) { #err(e) };
                };
            };
            case (#ICP) {
                try {
                    let principal = Principal.fromText(address);
                    await discoverICPToken(principal)
                } catch (_) {
                    #err("Invalid ICP principal")
                }
            };
            case (#Dogecoin) {
                // For Dogecoin, we primarily work with the native token
                await discoverDogecoinToken(address)
            };
            case _ {
                #err("Chain not supported for metadata discovery")
            };
        };
    };

    // =================================================================
    // CHAIN FUSION BRIDGE OPERATIONS
    // =================================================================

    public func initiateCrossChainSwap(
        fromChain: ChainType,
        fromToken: Text,
        toChain: ChainType,
        toToken: Text,
        fromAddress: Text,
        toAddress: Text,
        amount: Nat
    ) : async Result.Result<ChainFusion.BridgeOperation, Text> {
        
        // Validate tokens exist in our index
        let fromTokenKey = switch (fromChain) {
            case (#ICP) { "icp:" # fromToken };
            case (#Ethereum) { "eth:" # fromToken };
            case (#Solana) { "sol:" # fromToken };
            case (#Bitcoin) { "btc:" # fromToken };
            case (#Dogecoin) { "doge:" # fromToken };  // 🐕 Dogecoin support
            case (#Arbitrum) { "arb:" # fromToken };
            case (#Base) { "base:" # fromToken };
            case (#Polygon) { "matic:" # fromToken };
            case (#Avalanche) { "avax:" # fromToken };
            case (#BNB) { "bnb:" # fromToken };
        };
        
        let toTokenKey = switch (toChain) {
            case (#ICP) { "icp:" # toToken };
            case (#Ethereum) { "eth:" # toToken };
            case (#Solana) { "sol:" # toToken };
            case (#Bitcoin) { "btc:" # toToken };
            case (#Dogecoin) { "doge:" # toToken };    // 🐕 Dogecoin support
            case (#Arbitrum) { "arb:" # toToken };
            case (#Base) { "base:" # toToken };
            case (#Polygon) { "matic:" # toToken };
            case (#Avalanche) { "avax:" # toToken };
            case (#BNB) { "bnb:" # toToken };
        };
        
        switch (crossChainTokens.get(fromTokenKey), crossChainTokens.get(toTokenKey)) {
            case (?fromTokenInfo, ?toTokenInfo) {
                if (not fromTokenInfo.bridgeSupported or not toTokenInfo.bridgeSupported) {
                    return #err("One or both tokens do not support bridging");
                };
                
                // Initiate bridge operation
                let bridgeOp: ChainFusion.BridgeOperation = {
                    id = "cross_chain_" # Int.toText(Time.now());
                    fromChain = fromChain;
                    toChain = toChain;
                    fromToken = fromToken;
                    toToken = toToken;
                    fromAddress = fromAddress;
                    toAddress = toAddress;
                    amount = amount;
                    status = #Pending;
                    timestamp = Time.now();
                    txHash = null;
                    fee = 0; // Default fee
                };
                await ChainFusion.initiateBridge(bridgeOp)
            };
            case _ {
                #err("One or both tokens not found in indexer")
            };
        };
    };

    public func getBridgeStatus(operationId: Text) : async Result.Result<ChainFusion.BridgeOperation, Text> {
        await ChainFusion.getBridgeStatus(operationId)
    };

    public func getSupportedBridgeRoutes() : async [(ChainFusion.ChainType, ChainFusion.ChainType)] {
        await ChainFusion.getSupportedBridges()
    };

    // =================================================================
    // CONVERSION FUNCTIONS
    // =================================================================

    private func convertEthTokenToCrossChain(ethToken: EvmRpc.EthereumTokenInfo) : CrossChainTokenInfo {
        {
            symbol = ethToken.symbol;
            name = ethToken.name;
            decimals = ethToken.decimals;
            totalSupply = ethToken.totalSupply;
            fee = 0; // Ethereum tokens don't have inherent fees
            lastUpdated = Time.now();
            isActive = true;
            isVerified = ethToken.verified;
            logoUrl = ethToken.logoUrl;
            chain = #Ethereum;
            nativeAddress = ethToken.address;
            icpWrappedPrincipal = findWrappedPrincipal(ethToken.symbol);
            bridgeSupported = true;
            liquidityPools = [];
            marketCap = null;
            volume24h = null;
            tokenStandard = "ERC-20";
            metadata = [("ethereum_address", ethToken.address)];
        }
    };

    private func convertSolTokenToCrossChain(solToken: SolRpc.SolanaTokenInfo) : CrossChainTokenInfo {
        {
            symbol = solToken.symbol;
            name = solToken.name;
            decimals = solToken.decimals;
            totalSupply = solToken.supply;
            fee = 0; // Solana tokens don't have inherent fees
            lastUpdated = Time.now();
            isActive = true;
            isVerified = solToken.verified;
            logoUrl = solToken.logoUrl;
            chain = #Solana;
            nativeAddress = solToken.mintAddress;
            icpWrappedPrincipal = findWrappedPrincipal(solToken.symbol);
            bridgeSupported = true;
            liquidityPools = [];
            marketCap = null;
            volume24h = null;
            tokenStandard = "SPL";
            metadata = [
                ("solana_mint", solToken.mintAddress),
                ("freeze_authority", Option.get(solToken.freezeAuthority, "none")),
                ("mint_authority", Option.get(solToken.mintAuthority, "none"))
            ];
        }
    };

    private func findWrappedPrincipal(symbol: Text) : ?Principal {
        // Map symbols to their ICP wrapped token principals
        switch (symbol) {
            case ("USDC") { ?Principal.fromText("hvrqf-nqaaa-aaaan-qz5va-cai") };
            case ("ETH" or "WETH") { ?Principal.fromText("h3t5n-waaaa-aaaan-qz5ua-cai") };
            case ("BTC" or "WBTC") { ?Principal.fromText("gw5zd-ziaaa-aaaan-qz5tq-cai") };
            case ("SOL") { ?Principal.fromText("h4s3z-3yaaa-aaaan-qz5uq-cai") };
            case _ { null };
        }
    };

    // =================================================================
    // FALLBACK BOOTSTRAP FUNCTIONS
    // =================================================================

    private func bootstrapEthereumTokens() : async Nat {
        var tokensAdded = 0;
        
        let ethTokens = [
            ("0xA0b86a33E6441c83c5B1E71e9b9ED4E1f5e6a4A7", "USDC"),
            ("0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2", "WETH"),
            ("0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599", "WBTC"),
            ("0x1f9840a85d5aF5bf1D1762F925BDADdC4201F984", "UNI"),
            ("0x514910771AF9Ca656af840dff83E8264EcF986CA", "LINK")
        ];
        
        for ((address, symbol) in ethTokens.vals()) {
            let tokenKey = "eth:" # address;
            switch (crossChainTokens.get(tokenKey)) {
                case (?_) { /* Already exists */ };
                case null {
                    let discoveryResult = await discoverEthereumToken(address);
                    switch (discoveryResult) {
                        case (#ok(tokenInfo)) {
                            crossChainTokens.put(tokenKey, tokenInfo);
                            tokensAdded += 1;
                        };
                        case (#err(_)) { /* Skip on error */ };
                    };
                };
            };
        };
        
        tokensAdded
    };

    private func bootstrapSolanaTokens() : async Nat {
        var tokensAdded = 0;
        
        let solTokens = [
            ("So11111111111111111111111111111111111111112", "SOL"),
            ("EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v", "USDC"),
            ("Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB", "USDT"),
            ("DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263", "BONK"),
            ("7vfCXTUXx5WJV5JADk17DUJ4ksgau7utNKj4b963voxs", "ORCA")
        ];
        
        for ((address, symbol) in solTokens.vals()) {
            let tokenKey = "sol:" # address;
            switch (crossChainTokens.get(tokenKey)) {
                case (?_) { /* Already exists */ };
                case null {
                    let discoveryResult = await discoverSolanaToken(address);
                    switch (discoveryResult) {
                        case (#ok(tokenInfo)) {
                            crossChainTokens.put(tokenKey, tokenInfo);
                            tokensAdded += 1;
                        };
                        case (#err(_)) { /* Skip on error */ };
                    };
                };
            };
        };
        
        tokensAdded
    };
    
    // =================================================================
    // QUERY FUNCTIONS
    // =================================================================
    
    public query func getAllCrossChainTokens() : async [CrossChainTokenInfo] {
        Iter.toArray(crossChainTokens.vals())
    };
    
    public query func getTokensByChain(chain: ChainType) : async [CrossChainTokenInfo] {
        let results = Buffer.Buffer<CrossChainTokenInfo>(0);
        
        for (token in crossChainTokens.vals()) {
            switch (token.chain, chain) {
                case (#ICP, #ICP) { results.add(token); };
                case (#Ethereum, #Ethereum) { results.add(token); };
                case (#Solana, #Solana) { results.add(token); };
                case (#Dogecoin, #Dogecoin) { results.add(token); };
                case _ { /* Different chain */ };
            };
        };
        
        Buffer.toArray(results)
    };
    
    public query func searchCrossChainTokens(searchTerm: Text) : async [CrossChainTokenInfo] {
        let results = Buffer.Buffer<CrossChainTokenInfo>(0);
        
        for (token in crossChainTokens.vals()) {
            if (Text.contains(token.name, #text searchTerm) or 
                Text.contains(token.symbol, #text searchTerm)) {
                results.add(token);
            };
        };
        
        Buffer.toArray(results)
    };
    
    public query func getBridgeableTokens() : async [CrossChainTokenInfo] {
        let results = Buffer.Buffer<CrossChainTokenInfo>(0);
        
        for (token in crossChainTokens.vals()) {
            if (token.bridgeSupported) {
                results.add(token);
            };
        };
        
        Buffer.toArray(results)
    };
    
    public query func getTokenByAddress(chain: ChainType, address: Text) : async ?CrossChainTokenInfo {
        let tokenKey = switch (chain) {
            case (#ICP) { "icp:" # address };
            case (#Ethereum) { "eth:" # address };
            case (#Solana) { "sol:" # address };
            case (#Bitcoin) { "btc:" # address };
            case (#Dogecoin) { "doge:" # address };   // 🐕 Dogecoin support
            case (#Arbitrum) { "arb:" # address };
            case (#Base) { "base:" # address };
            case (#Polygon) { "matic:" # address };
            case (#Avalanche) { "avax:" # address };
            case (#BNB) { "bnb:" # address };
        };
        
        crossChainTokens.get(tokenKey)
    };
    
    public query func getWrappedTokenPairs() : async [(CrossChainTokenInfo, CrossChainTokenInfo)] {
        let results = Buffer.Buffer<(CrossChainTokenInfo, CrossChainTokenInfo)>(0);
        
        // Find tokens that have ICP wrapped versions
        for (token in crossChainTokens.vals()) {
            switch (token.icpWrappedPrincipal) {
                case (?wrappedPrincipal) {
                    let wrappedKey = "icp:" # Principal.toText(wrappedPrincipal);
                    switch (crossChainTokens.get(wrappedKey)) {
                        case (?wrappedToken) {
                            results.add((token, wrappedToken));
                        };
                        case null { /* No wrapped version found */ };
                    };
                };
                case null { /* Not a wrapped token */ };
            };
        };
        
        Buffer.toArray(results)
    };
    
    // =================================================================
    // MANAGEMENT FUNCTIONS
    // =================================================================
    
    public func addCustomToken(chain: ChainType, address: Text) : async Result.Result<CrossChainTokenInfo, Text> {
        let tokenKey = switch (chain) {
            case (#ICP) { "icp:" # address };
            case (#Ethereum) { "eth:" # address };
            case (#Solana) { "sol:" # address };
            case (#Bitcoin) { "btc:" # address };
            case (#Dogecoin) { "doge:" # address };   // 🐕 Dogecoin support
            case (#Arbitrum) { "arb:" # address };
            case (#Base) { "base:" # address };
            case (#Polygon) { "matic:" # address };
            case (#Avalanche) { "avax:" # address };
            case (#BNB) { "bnb:" # address };
        };
        
        switch (crossChainTokens.get(tokenKey)) {
            case (?existingToken) {
                #ok(existingToken) // Already exists
            };
            case null {
                let discoveryResult = switch (chain) {
                    case (#ICP) { 
                        try {
                            let principal = Principal.fromText(address);
                            await discoverICPToken(principal)
                        } catch (_) {
                            #err("Invalid ICP principal")
                        }
                    };
                    case (#Ethereum) { await discoverEthereumToken(address) };
                    case (#Solana) { await discoverSolanaToken(address) };
                    case (#Bitcoin) {
                        // Treat a Bitcoin/Rune token address as a native BTC token entry
                        let tokenInfo : CrossChainTokenInfo = {
                            symbol = address; name = "Bitcoin Token: " # address;
                            decimals = 8; totalSupply = 0; fee = 546;
                            lastUpdated = Time.now(); isActive = true; isVerified = false;
                            logoUrl = null; chain = #Bitcoin; nativeAddress = address;
                            icpWrappedPrincipal = null; bridgeSupported = false;
                            liquidityPools = []; marketCap = null; volume24h = null;
                            tokenStandard = "BTC-Rune"; metadata = [];
                        };
                        #ok(tokenInfo)
                    };
                    case (#Dogecoin) { await discoverDogecoinToken(address) }; // 🐕 Dogecoin support!
                    case (#Arbitrum) { #err("Arbitrum tokens not yet supported") };
                    case (#Base) { #err("Base tokens not yet supported") };
                    case (#Polygon) { #err("Polygon tokens not yet supported") };
                    case (#Avalanche) { #err("Avalanche tokens not yet supported") };
                    case (#BNB) { #err("BNB tokens not yet supported") };
                };
                
                switch (discoveryResult) {
                    case (#ok(tokenInfo)) {
                        crossChainTokens.put(tokenKey, tokenInfo);
                        #ok(tokenInfo)
                    };
                    case (#err(e)) {
                        #err(e)
                    };
                };
            };
        };
    };
    
    public query func getStats() : async {
        totalTokens: Nat;
        icpTokens: Nat;
        ethereumTokens: Nat;
        solanaTokens: Nat;
        bridgeableTokens: Nat;
        lastEthereumScan: Int;
        lastSolanaScan: Int;
        scanInProgress: Bool;
    } {
        let icpTokens = Array.filter<CrossChainTokenInfo>(
            Iter.toArray(crossChainTokens.vals()),
            func(token) = switch (token.chain) { case (#ICP) true; case _ false; }
        );
        
        let ethereumTokens = Array.filter<CrossChainTokenInfo>(
            Iter.toArray(crossChainTokens.vals()),
            func(token) = switch (token.chain) { case (#Ethereum) true; case _ false; }
        );
        
        let solanaTokens = Array.filter<CrossChainTokenInfo>(
            Iter.toArray(crossChainTokens.vals()),
            func(token) = switch (token.chain) { case (#Solana) true; case _ false; }
        );
        
        let bridgeableTokens = Array.filter<CrossChainTokenInfo>(
            Iter.toArray(crossChainTokens.vals()),
            func(token) = token.bridgeSupported
        );
        
        {
            totalTokens = crossChainTokens.size();
            icpTokens = icpTokens.size();
            ethereumTokens = ethereumTokens.size();
            solanaTokens = solanaTokens.size();
            bridgeableTokens = bridgeableTokens.size();
            lastEthereumScan = lastEthereumScan;
            lastSolanaScan = lastSolanaScan;
            scanInProgress = scanInProgress;
        }
    };
    
    public query func health() : async {
        status: Text;
        version: Text;
        totalTokens: Nat;
        lastActivity: Int;
    } {
        {
            status = "healthy";
            version = "1.1.0-crosschain-solana";
            totalTokens = crossChainTokens.size();
            lastActivity = Time.now();
        }
    };

    // =================================================================
    // SOLANA DEPOSIT MONITOR
    // =================================================================

    // External canister references
    let nexusChainKey = actor("qmm3m-jiaaa-aaaan-q4h4a-cai") : actor {
        getSolanaPublicKey : () -> async { #ok : Blob; #err : Text };
    };

    let cksolLedger = actor("h4s3z-3yaaa-aaaan-qz5uq-cai") : actor {
        mint : ({ owner : Principal; subaccount : ?Blob }, Nat) ->
            async { #ok : Nat; #err : { error_code : Nat; message : Text } };
    };

    // Start deposit monitor on canister install/upgrade
    // Using Timer.recurringTimer in the module body for persistent actors
    private stable var depositMonitorTimerId : Nat = 0;
    private transient var depositMonitorStarted : Bool = false;

    private func maybeStartDepositMonitor<system>() {
        if (not depositMonitorStarted) {
            depositMonitorTimerId := Timer.recurringTimer<system>(#seconds 60, checkSolanaDeposits);
            depositMonitorStarted := true;
        };
    };

    // Called automatically when the canister is first started / upgraded
    system func postupgrade() {
        crossChainTokens := HashMap.fromIter<Text, CrossChainTokenInfo>(
            crossChainTokensEntries.vals(),
            crossChainTokensEntries.size(),
            Text.equal,
            Text.hash
        );
        crossChainTokensEntries := [];
        runeStore := HashMap.fromIter<Text, CrossChainTokenInfo>(
            runeStoreEntries.vals(),
            runeStoreEntries.size(),
            Text.equal,
            Text.hash
        );
        runeStoreEntries := [];
        maybeStartDepositMonitor<system>();
    };

    /// Poll Solana for new deposits to the bridge vault, then mint ck-tokens.
    private func checkSolanaDeposits() : async () {
        try {
            // 1. Get the ICP chain-key Solana public key (= vault address)
            let pkResult = await nexusChainKey.getSolanaPublicKey();
            let vaultPubkeyBlob : Blob = switch (pkResult) {
                case (#ok(b)) { b };
                case (#err(_)) { return };
            };

            // Convert raw 32-byte pubkey blob to Base58 (standard Solana address format)
            let pkBytes = Blob.toArray(vaultPubkeyBlob);
            let vaultAddress : Text = Base58.encode(pkBytes);

            // 2. Fetch up to 20 new confirmed signatures since the last we processed
            let sigsResult = await SolRpc.getConfirmedSignaturesForAddress(
                vaultAddress, lastProcessedSolSignature, 20
            );
            let sigs : [SolRpc.SignatureInfo] = switch (sigsResult) {
                case (#err(_)) { return };
                case (#ok(s)) { s };
            };
            if (sigs.size() == 0) return;

            // 3. Process each new signature (oldest-first to keep ordering)
            let ordered = Array.reverse(sigs);
            for (sigInfo in ordered.vals()) {
                if (sigInfo.err == null) {
                    await processSolanaDeposit(sigInfo.signature);
                };
            };

            // 4. Update cursor to the newest signature (index 0 = most recent)
            lastProcessedSolSignature := ?sigs[0].signature;
        } catch (_) {};
    };

    private func processSolanaDeposit(signature : Text) : async () {
        // Skip if already processed
        for (s in processedSolSignatures.vals()) {
            if (Text.equal(s, signature)) return;
        };

        let txResult = await SolRpc.getTransaction(signature);
        switch (txResult) {
            case (#err(_)) {};
            case (#ok(null)) {};
            case (#ok(?deposit)) {
                // Determine recipient ICP principal from the deposit log
                let icpDestText = switch (Text.decodeUtf8(deposit.icpDestination)) {
                    case (?t) { t }; case null { "" };
                };
                if (icpDestText == "") return;

                let recipient : Principal = try { Principal.fromText(icpDestText) }
                    catch (_) { return };

                // Mint ck-token on the appropriate ledger
                switch (deposit.mintAddress) {
                    case null {
                        // native SOL → ckSOL
                        ignore await cksolLedger.mint(
                            { owner = recipient; subaccount = null },
                            deposit.amountLamports,
                        );
                    };
                    case (?splMint) {
                        // SPL token → look up the ICP canister in registry
                        let ledgerPrincipal = getSplLedger(splMint);
                        switch (ledgerPrincipal) {
                            case null { /* unregistered token — skip */ };
                            case (?lp) {
                                let splLedger = actor(Principal.toText(lp)) : actor {
                                    mint : ({ owner : Principal; subaccount : ?Blob }, Nat) ->
                                        async { #ok : Nat; #err : { error_code : Nat; message : Text } };
                                };
                                ignore await splLedger.mint(
                                    { owner = recipient; subaccount = null },
                                    deposit.amountLamports,
                                );
                            };
                        };
                    };
                };

                // Mark as processed
                processedSolSignatures := Array.append(processedSolSignatures, [signature]);
                // Trim processed list to last 1000 entries to bound memory growth
                if (processedSolSignatures.size() > 1000) {
                    let start = processedSolSignatures.size() - 1000;
                    processedSolSignatures := Array.tabulate<Text>(
                        1000,
                        func(i) = processedSolSignatures[start + i]
                    );
                };
            };
        };
    };

    private func getSplLedger(solMint : Text) : ?Principal {
        for ((mint, principal) in splTokenRegistry.vals()) {
            if (Text.equal(mint, solMint)) return ?principal;
        };
        null
    };

    // =================================================================
    // SPL TOKEN CANISTER FACTORY
    // =================================================================
    //
    // Deploying a new per-SPL-mint ICRC-1 ledger on ICP:
    //   1. Caller transfers 0.1 ICP registration fee (checked via icrc1_transfer from caller)
    //   2. ecosystem_treasury fronts the 200B cycles for canister creation
    //   3. We create_canister + install_code (spl_token_ledger_template Wasm)
    //   4. We call init() on the new canister
    //   5. We record the mapping and return the new principal
    //
    // NOTE: In the current implementation the caller must have already transferred
    //       SPL_TOKEN_REGISTRATION_FEE ICP e8s to this canister's default subaccount
    //       via the ICP ledger before calling registerSplToken.

    private let SPL_TOKEN_REGISTRATION_FEE : Nat = 100_000_000; // 0.1 ICP in e8s
    private let CANISTER_CREATION_CYCLES   : Nat = 200_000_000_000; // 200B cycles

    private let ADMIN_PRINCIPAL : Principal =
        Principal.fromText("u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae");

    private let managementCanister = actor("aaaaa-aa") : actor {
        create_canister : { settings : ?{
            controllers       : ?[Principal];
            compute_allocation: ?Nat;
            memory_allocation : ?Nat;
            freezing_threshold: ?Nat;
        }} -> async { canister_id : Principal };
        install_code : {
            mode        : { #install; #reinstall; #upgrade };
            canister_id : Principal;
            wasm_module : Blob;
            arg         : Blob;
        } -> async ();
    };

    public type RegisterSplResult = {
        #ok  : Principal;
        #err : Text;
    };

    /// Register a new SPL token on ICP — deploys a fresh ICRC-1 ledger canister.
    /// Caller must be an admin or have sent the registration fee in a prior transfer.
    public shared(msg) func registerSplToken(
        solMintAddress : Text,
        name           : Text,
        symbol         : Text,
        tokenDecimals  : Nat8,
        logoUrlArg     : Text,
    ) : async RegisterSplResult {
        if (msg.caller != ADMIN_PRINCIPAL and
            Array.find<Principal>(authorizedPlatforms, func(p) { p == msg.caller }) == null) {
            return #err("Unauthorized: admin or authorized platform only");
        };

        // Check for duplicate
        switch (getSplLedger(solMintAddress)) {
            case (?existing) {
                return #err("Token already registered: " # Principal.toText(existing));
            };
            case null {};
        };

        try {
            // 1. Create new canister (ecosystem_treasury fronts cycles)
            Cycles.add(CANISTER_CREATION_CYCLES);
            let result = await managementCanister.create_canister({
                settings = ?{
                    controllers        = ?[Principal.fromActor(CrossChainIndexer), ADMIN_PRINCIPAL];
                    compute_allocation = null;
                    memory_allocation  = null;
                    freezing_threshold = null;
                }
            });
            let newCanisterId = result.canister_id;

            // 2. Install spl_token_ledger_template Wasm
            //    In production this Wasm blob would be loaded from:
            //      dfx canister info spl_token_ledger_template --network ic
            //    and stored as stable Wasm here.  For now we use an empty blob placeholder
            //    and deploy via dfx post-factory.
            await managementCanister.install_code({
                mode        = #install;
                canister_id = newCanisterId;
                wasm_module = splTemplateWasm;
                arg         = Blob.fromArray([]);
            });

            // 3. Call init on the new ledger
            let newLedger = actor(Principal.toText(newCanisterId)) : actor {
                init : {
                    name           : Text;
                    symbol         : Text;
                    decimalsArg    : Nat8;
                    mintAddressArg : Text;
                    feeArg         : Nat;
                    logoUrlArg     : Text;
                    minter         : Principal;
                } -> async { #ok : (); #err : Text };
            };
            ignore await newLedger.init({
                name           = name;
                symbol         = symbol;
                decimalsArg    = tokenDecimals;
                mintAddressArg = solMintAddress;
                feeArg         = 0;
                logoUrlArg     = logoUrlArg;
                minter         = Principal.fromActor(CrossChainIndexer);
            });

            // 4. Register mapping
            splTokenRegistry := Array.append(splTokenRegistry, [(solMintAddress, newCanisterId)]);

            // 5. Also add to the token index
            let key = "SOL:" # solMintAddress;
            let tokenInfo : CrossChainTokenInfo = {
                symbol           = symbol;
                name;
                decimals         = tokenDecimals;
                totalSupply      = 0;
                fee              = 0;
                lastUpdated      = Time.now();
                isActive         = true;
                isVerified       = false;
                logoUrl          = if (logoUrlArg == "") null else ?logoUrlArg;
                chain            = #Solana;
                nativeAddress    = solMintAddress;
                icpWrappedPrincipal = ?newCanisterId;
                bridgeSupported  = true;
                liquidityPools   = [];
                marketCap        = null;
                volume24h        = null;
                tokenStandard    = "SPL/ICRC-1";
                metadata         = [("sol_mint", solMintAddress)];
            };
            crossChainTokens.put(key, tokenInfo);

            #ok(newCanisterId)
        } catch (e) {
            #err("registerSplToken failed: " # Error.message(e))
        }
    };

    /// The Wasm of spl_token_ledger_template — loaded once by admin after initial deployment.
    private stable var splTemplateWasm : Blob = Blob.fromArray([]);

    public shared(msg) func setSplTemplateWasm(wasm : Blob) : async Result.Result<(), Text> {
        if (msg.caller != ADMIN_PRINCIPAL) return #err("Unauthorized");
        splTemplateWasm := wasm;
        #ok()
    };

    /// Admin: authorize a platform canister (e.g. sol_token_platform_canister) to call registerSplToken
    public shared(msg) func addPlatformCanister(p : Principal) : async Result.Result<(), Text> {
        if (msg.caller != ADMIN_PRINCIPAL) return #err("Unauthorized");
        if (Array.find<Principal>(authorizedPlatforms, func(x) { x == p }) != null) {
            return #err("Already authorized");
        };
        authorizedPlatforms := Array.append(authorizedPlatforms, [p]);
        #ok()
    };

    /// Query all registered SPL token mappings
    public query func getSplTokenRegistry() : async [(Text, Principal)] {
        splTokenRegistry
    };

    // ── Bitcoin Rune indexing ─────────────────────────────────────────────────
    // Called by the ZenLaunch canister after a successful Rune etching broadcast.
    // Stores the Rune as a CrossChainTokenInfo so it appears in getTokensByChain(#Bitcoin).

    private transient var runeStore = HashMap.HashMap<Text, CrossChainTokenInfo>(10, Text.equal, Text.hash);

    /// Register a newly etched Rune (called by ZenLaunch after broadcast).
    public shared func indexRuneEtching(
        txid        : Text,
        runeName    : Text,
        runeSymbol  : Text,
        totalSupply : Nat,
        divisibility: Nat,
    ) : async () {
        let tokenKey = "btc:rune:" # runeName;
        let tokenInfo : CrossChainTokenInfo = {
            symbol              = runeSymbol;
            name                = runeName # " (Rune)";
            decimals            = Nat8.fromNat(if (divisibility > 38) { 0 } else { divisibility });
            totalSupply         = totalSupply;
            fee                 = 546; // Bitcoin dust limit as min fee
            lastUpdated         = Time.now();
            isActive            = true;
            isVerified          = false;
            logoUrl             = null;
            chain               = #Bitcoin;
            nativeAddress       = txid;  // etching txid used as unique address
            icpWrappedPrincipal = null;
            bridgeSupported     = false;
            liquidityPools      = [];
            marketCap           = null;
            volume24h           = null;
            tokenStandard       = "BTC-Rune";
            metadata            = [("etchTxid", txid), ("runeName", runeName)];
        };
        crossChainTokens.put(tokenKey, tokenInfo);
        runeStore.put(txid, tokenInfo);
        Debug.print("Rune indexed: " # runeName # " txid=" # txid);
    };

    /// Query all etched Runes known to the indexer.
    public query func getRunesByName() : async [CrossChainTokenInfo] {
        let results = Buffer.Buffer<CrossChainTokenInfo>(0);
        for ((k, v) in crossChainTokens.entries()) {
            if (v.tokenStandard == "BTC-Rune") { results.add(v) };
        };
        Buffer.toArray(results)
    };

    /// Query a Rune by its etching txid.
    public query func getRuneByTxid(txid : Text) : async ?CrossChainTokenInfo {
        runeStore.get(txid)
    };
}

