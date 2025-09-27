import Time "mo:base/Time";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Text "mo:base/Text";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Buffer "mo:base/Buffer";
import Array "mo:base/Array";
import Int "mo:base/Int";
import Option "mo:base/Option";

// Import our new modules
import EvmRpc "./evm_rpc";
import SolRpc "./sol_rpc";
import ChainFusion "./chain_fusion";

persistent actor CrossChainIndexer {
    
    // Enhanced token info to support multiple chains
    public type ChainType = {
        #ICP;
        #Ethereum;
        #Solana;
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
    
    // Stable storage
    private var crossChainTokensEntries: [(Text, CrossChainTokenInfo)] = [];
    
    system func preupgrade() {
        crossChainTokensEntries := Iter.toArray(crossChainTokens.entries());
    };
    
    system func postupgrade() {
        crossChainTokens := HashMap.fromIter<Text, CrossChainTokenInfo>(
            crossChainTokensEntries.vals(), 
            crossChainTokensEntries.size(), 
            Text.equal, 
            Text.hash
        );
        crossChainTokensEntries := [];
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
    
    // =================================================================
    // BOOTSTRAP FUNCTIONS
    // =================================================================
    
    public func bootstrapCrossChainTokens() : async Nat {
        var tokensAdded = 0;
        
        // Bootstrap ICP tokens
        let icpTokens = [
            ("vpyes-67777-77774-qaaeq-cai", "POLY", "Polyglot Token"),
            ("vizcg-th777-77774-qaaea-cai", "FunnAI", "FunnAI Token"),
            ("umunu-kh777-77774-qaaca-cai", "ckBTC", "Chain-Key Bitcoin"),
            ("ulvla-h7777-77774-qaacq-cai", "ckETH", "Chain-Key Ethereum"),
            ("ufxgi-4p777-77774-qaadq-cai", "ckUSDC", "Chain-Key USD Coin"),
            ("ucwa4-rx777-77774-qaada-cai", "ckSOL", "Chain-Key Solana")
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
            // Fallback on any error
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
            // Fallback on any error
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
        };
        
        let toTokenKey = switch (toChain) {
            case (#ICP) { "icp:" # toToken };
            case (#Ethereum) { "eth:" # toToken };
            case (#Solana) { "sol:" # toToken };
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

    public func getSupportedBridgeRoutes() : async [(ChainType, ChainType)] {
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
            case ("USDC") { ?Principal.fromText("ufxgi-4p777-77774-qaadq-cai") };
            case ("ETH" or "WETH") { ?Principal.fromText("ulvla-h7777-77774-qaacq-cai") };
            case ("BTC" or "WBTC") { ?Principal.fromText("umunu-kh777-77774-qaaca-cai") };
            case ("SOL") { ?Principal.fromText("ucwa4-rx777-77774-qaada-cai") };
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
            version = "1.0.0-crosschain";
            totalTokens = crossChainTokens.size();
            lastActivity = Time.now();
        }
    };
}
