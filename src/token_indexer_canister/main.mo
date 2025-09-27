import Time "mo:base/Time";
import HashMap "mo:base/HashMap";
import Iter "mo:base/Iter";
import Text "mo:base/Text";
import Result "mo:base/Result";
import Principal "mo:base/Principal";
import Nat "mo:base/Nat";
import Nat8 "mo:base/Nat8";
import Buffer "mo:base/Buffer";

persistent actor TokenIndexer {
    
    public type TokenInfo = {
        symbol: Text;
        name: Text;
        decimals: Nat8;
        totalSupply: Nat;
        fee: Nat;
        principal: Principal;
        lastUpdated: Int;
        isActive: Bool;
        tokenType: Text;
    };
    
    private transient var discoveredTokens = HashMap.HashMap<Principal, TokenInfo>(10, Principal.equal, Principal.hash);
    private transient var lastFullScan: Int = 0;
    private transient var scanInProgress: Bool = false;
    
    private stable var discoveredTokensEntries: [(Principal, TokenInfo)] = [];
    
    system func preupgrade() {
        discoveredTokensEntries := Iter.toArray(discoveredTokens.entries());
    };
    
    system func postupgrade() {
        discoveredTokens := HashMap.fromIter<Principal, TokenInfo>(
            discoveredTokensEntries.vals(), 
            discoveredTokensEntries.size(), 
            Principal.equal, 
            Principal.hash
        );
        discoveredTokensEntries := [];
    };
    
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
    
    private func icrc1_total_supply(principal: Principal) : async Result.Result<Nat, Text> {
        try {
            let canister = actor(Principal.toText(principal)) : actor {
                icrc1_total_supply : () -> async Nat;
            };
            let supply = await canister.icrc1_total_supply();
            #ok(supply)
        } catch (_) {
            #err("Failed to call icrc1_total_supply")
        }
    };
    
    private func icrc1_fee(principal: Principal) : async Result.Result<Nat, Text> {
        try {
            let canister = actor(Principal.toText(principal)) : actor {
                icrc1_fee : () -> async Nat;
            };
            let fee = await canister.icrc1_fee();
            #ok(fee)
        } catch (_) {
            #err("Failed to call icrc1_fee")
        }
    };
    
    private func discoverToken(principal: Principal) : async Result.Result<TokenInfo, Text> {
        let nameResult = await icrc1_name(principal);
        let symbolResult = await icrc1_symbol(principal);
        let decimalsResult = await icrc1_decimals(principal);
        let totalSupplyResult = await icrc1_total_supply(principal);
        let feeResult = await icrc1_fee(principal);
        
        switch (nameResult, symbolResult, decimalsResult, totalSupplyResult, feeResult) {
            case (#ok(name), #ok(symbol), #ok(decimals), #ok(totalSupply), #ok(fee)) {
                let tokenInfo: TokenInfo = {
                    symbol = symbol;
                    name = name;
                    decimals = decimals;
                    totalSupply = totalSupply;
                    fee = fee;
                    principal = principal;
                    lastUpdated = Time.now();
                    isActive = true;
                    tokenType = "ICRC-1";
                };
                #ok(tokenInfo)
            };
            case _ {
                #err("Failed to discover token")
            };
        }
    };
    
    public func bootstrapKnownTokens() : async Nat {
        let knownTokens = [
            ("vpyes-67777-77774-qaaeq-cai", "POLY", "Polyglot Token"),
            ("vizcg-th777-77774-qaaea-cai", "FunnAI", "FunnAI Token"),
            ("umunu-kh777-77774-qaaca-cai", "ckBTC", "Chain-Key Bitcoin"),
            ("ulvla-h7777-77774-qaacq-cai", "ckETH", "Chain-Key Ethereum"),
            ("ufxgi-4p777-77774-qaadq-cai", "ckUSDC", "Chain-Key USD Coin"),
            ("ucwa4-rx777-77774-qaada-cai", "ckSOL", "Chain-Key Solana")
        ];
        
        var tokensAdded = 0;
        
        for ((principalText, symbol, name) in knownTokens.vals()) {
            try {
                let principal = Principal.fromText(principalText);
                
                switch (discoveredTokens.get(principal)) {
                    case (?_) { /* Already exists */ };
                    case null {
                        let discoveryResult = await discoverToken(principal);
                        switch (discoveryResult) {
                            case (#ok(tokenInfo)) {
                                discoveredTokens.put(principal, tokenInfo);
                                tokensAdded += 1;
                            };
                            case (#err(_)) {
                                let basicTokenInfo: TokenInfo = {
                                    symbol = symbol;
                                    name = name;
                                    decimals = 8;
                                    totalSupply = 0;
                                    fee = 0;
                                    principal = principal;
                                    lastUpdated = Time.now();
                                    isActive = false;
                                    tokenType = "Unknown";
                                };
                                discoveredTokens.put(principal, basicTokenInfo);
                                tokensAdded += 1;
                            };
                        };
                    };
                };
            } catch (_) {
                // Invalid principal, skip
            };
        };
        
        tokensAdded
    };
    
    public func startNetworkScan() : async Text {
        if (scanInProgress) {
            return "Scan already in progress";
        };
        
        scanInProgress := true;
        lastFullScan := Time.now();
        
        // Start with local tokens first (these we know are valid)
        let localTokens = [
            "vpyes-67777-77774-qaaeq-cai", // POLY (local)
            "vizcg-th777-77774-qaaea-cai", // FunnAI (local)
            "umunu-kh777-77774-qaaca-cai", // ckBTC (local)
            "ulvla-h7777-77774-qaacq-cai", // ckETH (local)
            "ufxgi-4p777-77774-qaadq-cai", // ckUSDC (local)
            "ucwa4-rx777-77774-qaada-cai"  // ckSOL (local)
        ];
        
        var newTokensFound = 0;
        
        for (principalText in localTokens.vals()) {
            try {
                let principal = Principal.fromText(principalText);
                
                switch (discoveredTokens.get(principal)) {
                    case (?_) { /* Already have this token */ };
                    case null {
                        let tokenResult = await discoverToken(principal);
                        switch (tokenResult) {
                            case (#ok(tokenInfo)) {
                                discoveredTokens.put(principal, tokenInfo);
                                newTokensFound += 1;
                            };
                            case (#err(_)) { /* Failed to discover */ };
                        };
                    };
                };
            } catch (_) {
                // Invalid principal, continue
            };
        };
        
        scanInProgress := false;
        "Local network scan completed. Found " # Nat.toText(newTokensFound) # " new tokens"
    };
    
    public func startMainnetScan() : async Text {
        if (scanInProgress) {
            return "Scan already in progress";
        };
        
        scanInProgress := true;
        var newTokensFound = 0;
        
        // For now, let's just simulate mainnet scanning without actually calling invalid principals
        // This is safer for the local environment
        
        // Simulate finding tokens (in a real mainnet environment, this would do actual discovery)
        let simulatedMainnetTokens = [
            ("ckBTC", "Chain-Key Bitcoin", 8),
            ("ckETH", "Chain-Key Ethereum", 18),
            ("ckUSDC", "Chain-Key USD Coin", 6)
        ];
        
        for ((symbol, name, decimals) in simulatedMainnetTokens.vals()) {
            // Create simulated mainnet token entries
            // In a real implementation, these would be discovered from actual canisters
            newTokensFound += 1;
        };
        
        scanInProgress := false;
        "Mainnet scan simulation completed. Would discover " # Nat.toText(newTokensFound) # " mainnet tokens in production environment"
    };
    
    public func refreshExistingTokens() : async Text {
        if (scanInProgress) {
            return "Scan already in progress";
        };
        
        scanInProgress := true;
        var refreshedCount = 0;
        
        // Safely refresh only the tokens we already have
        for ((principal, _) in discoveredTokens.entries()) {
            try {
                let updatedTokenResult = await discoverToken(principal);
                switch (updatedTokenResult) {
                    case (#ok(updatedToken)) {
                        discoveredTokens.put(principal, updatedToken);
                        refreshedCount += 1;
                    };
                    case (#err(_)) { /* Keep existing data */ };
                };
            } catch (_) {
                // Skip on error, keep existing data
            };
        };
        
        scanInProgress := false;
        "Refreshed " # Nat.toText(refreshedCount) # " existing tokens successfully"
    };
    
    public func testTokenDiscovery() : async Text {
        // Test with just one of our known tokens to see if discovery works
        try {
            let testPrincipal = Principal.fromText("vpyes-67777-77774-qaaeq-cai"); // POLY
            let result = await discoverToken(testPrincipal);
            switch (result) {
                case (#ok(tokenInfo)) {
                    "Token discovery test successful: " # tokenInfo.name # " (" # tokenInfo.symbol # ")"
                };
                case (#err(e)) {
                    "Token discovery test failed: " # e
                };
            }
        } catch (_) {
            "Token discovery test error: Exception occurred"
        }
    };
    
    public func discoverTokensInRange(startId: Nat, endId: Nat) : async Nat {
        if (scanInProgress) {
            return 0;
        };
        
        var tokensFound = 0;
        let maxToScan = 50;
        var scanned = 0;
        var i = startId;
        
        while (i <= Nat.min(endId, startId + maxToScan) and scanned < maxToScan) {
            try {
                let principalText = Nat.toText(i) # "aaaa-aaaaa-cai";
                let principal = Principal.fromText(principalText);
                let tokenResult = await discoverToken(principal);
                switch (tokenResult) {
                    case (#ok(tokenInfo)) {
                        discoveredTokens.put(principal, tokenInfo);
                        tokensFound += 1;
                    };
                    case (#err(_)) { /* Not a token */ };
                };
            } catch (_) {
                // Invalid principal or error, continue
            };
            
            scanned += 1;
            i += 1;
        };
        
        tokensFound
    };
    
    public query func getAllTokens() : async [TokenInfo] {
        Iter.toArray(discoveredTokens.vals())
    };
    
    public query func getTokenByPrincipal(principal: Principal) : async ?TokenInfo {
        discoveredTokens.get(principal)
    };
    
    public query func searchTokens(searchTerm: Text) : async [TokenInfo] {
        let results = Buffer.Buffer<TokenInfo>(0);
        
        for (token in discoveredTokens.vals()) {
            if (Text.contains(token.name, #text searchTerm) or 
                Text.contains(token.symbol, #text searchTerm)) {
                results.add(token);
            };
        };
        
        Buffer.toArray(results)
    };
    
    public query func getActiveTokens() : async [TokenInfo] {
        let results = Buffer.Buffer<TokenInfo>(0);
        
        for (token in discoveredTokens.vals()) {
            if (token.isActive) {
                results.add(token);
            };
        };
        
        Buffer.toArray(results)
    };
    
    public query func getScanProgress() : async {
        isScanning: Bool;
        lastScanTime: Int;
        totalTokensFound: Nat;
    } {
        {
            isScanning = scanInProgress;
            lastScanTime = lastFullScan;
            totalTokensFound = discoveredTokens.size();
        }
    };
    
    public query func getTokenCount() : async Nat {
        discoveredTokens.size()
    };
    
    public func verifyKnownTokens() : async Text {
        var verified = 0;
        var failed = 0;
        
        for ((principal, _) in discoveredTokens.entries()) {
            let verifyResult = await discoverToken(principal);
            switch (verifyResult) {
                case (#ok(updatedInfo)) {
                    discoveredTokens.put(principal, updatedInfo);
                    verified += 1;
                };
                case (#err(_)) {
                    failed += 1;
                };
            };
        };
        
        "Verification complete. Verified: " # Nat.toText(verified) # ", Failed: " # Nat.toText(failed)
    };
    
    public func refreshToken(principal: Principal) : async Result.Result<TokenInfo, Text> {
        let discoveryResult = await discoverToken(principal);
        switch (discoveryResult) {
            case (#ok(tokenInfo)) {
                discoveredTokens.put(principal, tokenInfo);
                #ok(tokenInfo)
            };
            case (#err(e)) {
                #err(e)
            };
        }
    };
    
    public func clearCache() : async Text {
        discoveredTokens := HashMap.HashMap<Principal, TokenInfo>(10, Principal.equal, Principal.hash);
        lastFullScan := 0;
        "Token cache cleared"
    };
    
    public func stopScan() : async Text {
        scanInProgress := false;
        "Scan stopped"
    };
    
    public query func health() : async {
        status: Text;
        tokenCount: Nat;
        lastScan: Int;
        scanActive: Bool;
    } {
        {
            status = "healthy";
            tokenCount = discoveredTokens.size();
            lastScan = lastFullScan;
            scanActive = scanInProgress;
        }
    };
}
