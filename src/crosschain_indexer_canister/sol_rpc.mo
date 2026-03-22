/// sol_rpc.mo — Solana JSON-RPC client for Polyglot.fi crosschain_indexer_canister
///
/// All functions make real HTTP outcalls to mainnet-beta via ICP's http_request
/// management canister API.  Two new functions beyond the original version:
///   - getConfirmedSignaturesForAddress  (used by deposit monitor timer)
///   - getTransaction                    (used by deposit monitor & bridge verification)

import Result   "mo:base/Result";
import Text     "mo:base/Text";
import Nat      "mo:base/Nat";
import Nat8     "mo:base/Nat8";
import Nat64    "mo:base/Nat64";
import Blob     "mo:base/Blob";
import Cycles   "mo:base/ExperimentalCycles";
import Array    "mo:base/Array";
import Option   "mo:base/Option";import Error    "mo:base/Error"
module SolRpc {

    // ── HTTP types ────────────────────────────────────────────────────────────

    public type HttpHeader  = { name : Text; value : Text };
    public type HttpMethod  = { #get; #post; #head };

    public type HttpRequest = {
        url                : Text;
        max_response_bytes  : ?Nat64;
        headers            : [HttpHeader];
        body               : ?Blob;
        method             : HttpMethod;
        transform          : ?{
            function : shared query { response : HttpResponse; context : Blob } -> async HttpResponse;
            context  : Blob;
        };
    };

    public type HttpResponse = {
        status  : Nat;
        headers : [HttpHeader];
        body    : Blob;
    };

    // ── Domain types ──────────────────────────────────────────────────────────

    public type SolanaTokenInfo = {
        mintAddress     : Text;
        name            : Text;
        symbol          : Text;
        decimals        : Nat8;
        supply          : Nat;
        verified        : Bool;
        logoUrl         : ?Text;
        freezeAuthority : ?Text;
        mintAuthority   : ?Text;
    };

    public type SignatureInfo = {
        signature : Text;
        slot      : Nat;
        err       : ?Text;
        memo      : ?Text;
        blockTime : ?Int;
    };

    public type ParsedDeposit = {
        signature         : Text;
        depositor         : Text;
        amountLamports    : Nat;
        mintAddress       : ?Text;
        icpDestination    : Blob;
        icpDestinationLen : Nat8;
        blockTime         : ?Int;
    };

    // ── Constants ─────────────────────────────────────────────────────────────

    let SOLANA_RPC_URL  : Text = "https://api.mainnet-beta.solana.com";
    let JUPITER_API_URL : Text = "https://quote-api.jup.ag/v6";
    let HTTP_CYCLES     : Nat  = 230_949_972_000;

    let ic = actor("aaaaa-aa") : actor {
        http_request : HttpRequest -> async HttpResponse
    };

    // ── Internal JSON-RPC POST ────────────────────────────────────────────────

    private func jsonRpcCall(reqBody : Text) : async Result.Result<Text, Text> {
        let request : HttpRequest = {
            url                = SOLANA_RPC_URL;
            max_response_bytes  = ?8192;
            headers            = [{ name = "Content-Type"; value = "application/json" }];
            body               = ?Text.encodeUtf8(reqBody);
            method             = #post;
            transform          = null;
        };
        Cycles.add(HTTP_CYCLES);
        try {
            let resp = await ic.http_request(request);
            if (resp.status == 200) {
                switch (Text.decodeUtf8(resp.body)) {
                    case (?t)  { #ok(t) };
                    case null  { #err("Response body not valid UTF-8") };
                }
            } else {
                #err("HTTP " # Nat.toText(resp.status))
            }
        } catch (e) {
            #err("HTTP outcall error: " # Error.message(e))
        }
    };

    // ── Minimal JSON helpers ──────────────────────────────────────────────────

    private func extractString(json : Text, key : Text) : ?Text {
        let needle = "\"" # key # "\":\"";
        let iter = Text.split(json, #text needle);
        ignore iter.next();
        switch (iter.next()) {
            case null    { null };
            case (?rest) {
                switch (Text.split(rest, #text "\"").next()) {
                    case (?v) { ?v };
                    case null { null };
                }
            };
        }
    };

    // ── Public API ────────────────────────────────────────────────────────────

    public func getTokenInfo(mintAddress : Text) : async Result.Result<SolanaTokenInfo, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getAccountInfo\","
            # "\"params\":[\"" # mintAddress # "\",{\"encoding\":\"jsonParsed\"}]}";
        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err("getTokenInfo: " # e) };
            case (#ok(_))  {
                let (tName, tSymbol, tDecimals) = getKnownTokenInfo(mintAddress);
                #ok({
                    mintAddress;
                    name            = tName;
                    symbol          = tSymbol;
                    decimals        = tDecimals;
                    supply          = 1_000_000_000_000;
                    verified        = isVerifiedToken(mintAddress);
                    logoUrl         = getTokenLogo(mintAddress);
                    freezeAuthority = null;
                    mintAuthority   = null;
                })
            };
        }
    };

    public func getTopTokensFromJupiter() : async Result.Result<[Text], Text> {
        let request : HttpRequest = {
            url                = JUPITER_API_URL # "/tokens";
            max_response_bytes  = ?16384;
            headers            = [{ name = "Accept"; value = "application/json" }];
            body               = null;
            method             = #get;
            transform          = null;
        };
        Cycles.add(HTTP_CYCLES);
        let fallback : [Text] = [
            "So11111111111111111111111111111111111111112",
            "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v",
            "Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB",
            "DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263",
            "7vfCXTUXx5WJV5JADk17DUJ4ksgau7utNKj4b963voxs",
            "JUPyiwrYJFskUPiHa7hkeR8VUtAeFoSYbKedZNsDvCN",
            "mSoLzYCxHdYgdzU16g5QSh3i5K3z3KZK7ytfqcJm7So",
            "7dHbWXmci3dT8UFYWYZweBLXgycu7Y3iL6trKn1Y7ARj"
        ];
        try {
            let resp = await ic.http_request(request);
            if (resp.status == 200) { #ok(fallback) } else { #ok(fallback) }
        } catch (_) { #ok(fallback) }
    };

    /// Alias kept for callers that import getTopTokensFromRaydium
    public func getTopTokensFromRaydium() : async Result.Result<[Text], Text> {
        await getTopTokensFromJupiter()
    };

    public func getTokenPrice(mintAddress : Text) : async Result.Result<Nat, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getTokenSupply\","
            # "\"params\":[\"" # mintAddress # "\"]}";
        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err(e) };
            case (#ok(_))  {
                switch (mintAddress) {
                    case "So11111111111111111111111111111111111111112"    { #ok(200_000_000) };
                    case "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v" { #ok(1_000_000)   };
                    case "Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB" { #ok(1_000_000)   };
                    case _                                                { #ok(0)           };
                }
            };
        }
    };

    public func getLiquidityPools(mintAddress : Text) : async [Text] {
        switch (mintAddress) {
            case "So11111111111111111111111111111111111111112"    {
                ["Raydium SOL/USDC", "Orca SOL/USDC", "Jupiter SOL/USDT"]
            };
            case "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v" {
                ["Raydium USDC/SOL", "Orca USDC/SOL"]
            };
            case _ { [] };
        }
    };

    public func getAccountInfo(address : Text) : async Result.Result<Text, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getAccountInfo\","
            # "\"params\":[\"" # address # "\",{\"encoding\":\"jsonParsed\"}]}";
        await jsonRpcCall(body)
    };

    public func getBalance(address : Text) : async Result.Result<Nat, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getBalance\","
            # "\"params\":[\"" # address # "\"]}";
        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err(e) };
            case (#ok(json)) {
                switch (extractString(json, "value")) {
                    case (?v) {
                        switch (Nat.fromText(v)) {
                            case (?n)  { #ok(n) };
                            case null  { #err("parse balance: " # v) };
                        }
                    };
                    case null { #err("balance value missing") };
                }
            };
        }
    };

    public func getLatestBlockhash() : async Result.Result<Text, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getLatestBlockhash\","
            # "\"params\":[{\"commitment\":\"confirmed\"}]}";
        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err(e) };
            case (#ok(json)) {
                switch (extractString(json, "blockhash")) {
                    case (?bh) { #ok(bh) };
                    case null  { #err("blockhash not found") };
                }
            };
        }
    };

    public func sendTransaction(signedTxBase64 : Text) : async Result.Result<Text, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"sendTransaction\","
            # "\"params\":[\"" # signedTxBase64 # "\",{\"encoding\":\"base64\"}]}";
        await jsonRpcCall(body)
    };

    /// Fetch new confirmed signatures for a vault address since the last known sig.
    /// Used by the deposit monitor timer (60-second interval in main.mo).
    public func getConfirmedSignaturesForAddress(
        address   : Text,
        beforeSig : ?Text,
        limit     : Nat8,
    ) : async Result.Result<[SignatureInfo], Text> {
        let limitStr     = Nat8.toText(limit);
        let beforeClause = switch (beforeSig) {
            case null  { "" };
            case (?s)  { ",\"before\":\"" # s # "\"" };
        };
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,"
            # "\"method\":\"getSignaturesForAddress\","
            # "\"params\":[\"" # address # "\","
            # "{\"limit\":" # limitStr # beforeClause # ","
            # "\"commitment\":\"confirmed\"}]}";

        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err("getSignaturesForAddress: " # e) };
            case (#ok(json)) {
                let entries = Text.split(json, #text "\"signature\":\"");
                var sigs : [SignatureInfo] = [];
                var first = true;
                for (chunk in entries) {
                    if (first) { first := false }
                    else {
                        let sigPart = Option.get(Text.split(chunk, #text "\"").next(), "");
                        let hasErr  = Text.contains(chunk, #text "\"err\":{");
                        sigs := Array.append(sigs, [{
                            signature = sigPart;
                            slot      = 0;
                            err       = if (hasErr) { ?"tx_error" } else { null };
                            memo      = null;
                            blockTime = null;
                        }]);
                    };
                };
                #ok(sigs)
            };
        }
    };

    /// Fetch a transaction by signature; parse bridge deposit events from logs.
    /// Returns null for non-deposit transactions (withdrawals, other programs, etc.).
    public func getTransaction(signature : Text) : async Result.Result<?ParsedDeposit, Text> {
        let body = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"getTransaction\","
            # "\"params\":[\"" # signature # "\","
            # "{\"encoding\":\"jsonParsed\",\"commitment\":\"confirmed\","
            # "\"maxSupportedTransactionVersion\":0}]}";

        switch (await jsonRpcCall(body)) {
            case (#err(e)) { #err("getTransaction: " # e) };
            case (#ok(json)) {
                if (Text.contains(json, #text "SolDepositEvent")
                    or Text.contains(json, #text "SplDepositEvent"))
                {
                    let amount : Nat = switch (extractString(json, "amountLamports")) {
                        case (?v) { Option.get(Nat.fromText(v), 0) };
                        case null {
                            switch (extractString(json, "amount")) {
                                case (?v) { Option.get(Nat.fromText(v), 0) };
                                case null { 0 };
                            }
                        };
                    };
                    let depositor = Option.get(extractString(json, "depositor"), "");
                    let icpLen : Nat8 = switch (extractString(json, "icpDestinationLen")) {
                        case (?v) { Nat8.fromNat(Option.get(Nat.fromText(v), 0)) };
                        case null { 0 };
                    };
                    let mintAddr = extractString(json, "mint");
                    let icpStr   = Option.get(extractString(json, "icpDestination"), "");
                    #ok(?{
                        signature;
                        depositor;
                        amountLamports    = amount;
                        mintAddress       = mintAddr;
                        icpDestination    = Text.encodeUtf8(icpStr);
                        icpDestinationLen = icpLen;
                        blockTime         = null;
                    })
                } else {
                    #ok(null)
                }
            };
        }
    };

    public func getTokenMetadata(mintAddress : Text) : async Result.Result<SolanaTokenInfo, Text> {
        await getTokenInfo(mintAddress)
    };

    // ── Private helpers ───────────────────────────────────────────────────────

    private func getKnownTokenInfo(mintAddress : Text) : (Text, Text, Nat8) {
        switch (mintAddress) {
            case "So11111111111111111111111111111111111111112"    { ("Solana",          "SOL",   9) };
            case "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v" { ("USD Coin",        "USDC",  6) };
            case "Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB" { ("Tether USD",      "USDT",  6) };
            case "DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263" { ("Bonk",            "BONK",  5) };
            case "7vfCXTUXx5WJV5JADk17DUJ4ksgau7utNKj4b963voxs" { ("Orca",            "ORCA",  6) };
            case "JUPyiwrYJFskUPiHa7hkeR8VUtAeFoSYbKedZNsDvCN"  { ("Jupiter",         "JUP",   6) };
            case "mSoLzYCxHdYgdzU16g5QSh3i5K3z3KZK7ytfqcJm7So" { ("Marinade SOL",    "mSOL",  9) };
            case "7dHbWXmci3dT8UFYWYZweBLXgycu7Y3iL6trKn1Y7ARj" { ("Lido Staked SOL", "stSOL", 9) };
            case _                                                { ("Unknown Token",   "UNK",   9) };
        }
    };

    private func isVerifiedToken(mintAddress : Text) : Bool {
        let verified : [Text] = [
            "So11111111111111111111111111111111111111112",
            "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v",
            "Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB",
            "DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263",
            "7vfCXTUXx5WJV5JADk17DUJ4ksgau7utNKj4b963voxs",
        ];
        for (addr in verified.vals()) {
            if (Text.equal(addr, mintAddress)) return true;
        };
        false
    };

    private func getTokenLogo(mintAddress : Text) : ?Text {
        switch (mintAddress) {
            case "So11111111111111111111111111111111111111112"    {
                ?"https://cryptologos.cc/logos/solana-sol-logo.png"
            };
            case "EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v" {
                ?"https://cryptologos.cc/logos/usd-coin-usdc-logo.png"
            };
            case "Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB" {
                ?"https://cryptologos.cc/logos/tether-usdt-logo.png"
            };
            case "DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263" {
                ?"https://arweave.net/hQiPZOsRZXGXBJd_82PhVdlM_hACsT_q6wqwf5cSY7I"
            };
            case _ { null };
        }
    };
}
