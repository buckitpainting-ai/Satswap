// ============================================================================
// POLYGLOT AI TWEETING — PAYMENTS MODULE
// ICRC-2 based payment flow:
//   1. Frontend calls icrc2_approve on the token ledger (user approves canister)
//   2. Frontend calls createJob() on this canister
//   3. Canister calls icrc2_transfer_from to pull the exact fee
//   4. On failure anywhere in the pipeline, canister calls icrc1_transfer to refund
//
// Fees are stored in ckUSDC micro-units (6 decimals).
// Other tokens use an admin-configurable exchange rate (updated periodically).
// ============================================================================

import Jobs "Jobs";

module Payments {

    // -------------------------------------------------------------------------
    // ICRC-1 / ICRC-2 types needed for cross-canister calls
    // (Defined here so main.mo can build the actor interfaces)
    // -------------------------------------------------------------------------

    public type Account = {
        owner    : Principal;
        subaccount : ?Blob;
    };

    public type TransferArg = {
        from_subaccount : ?Blob;
        to              : Account;
        amount          : Nat;
        fee             : ?Nat;
        memo            : ?Blob;
        created_at_time : ?Nat64;
    };

    public type TransferFromArgs = {
        spender_subaccount : ?Blob;
        from               : Account;
        to                 : Account;
        amount             : Nat;
        fee                : ?Nat;
        memo               : ?Blob;
        created_at_time    : ?Nat64;
    };

    public type TransferResult = {
        #Ok  : Nat;
        #Err : TransferError;
    };

    public type TransferFromResult = {
        #Ok  : Nat;
        #Err : TransferFromError;
    };

    public type TransferError = {
        #BadFee              : { expected_fee : Nat };
        #BadBurn             : { min_burn_amount : Nat };
        #InsufficientFunds   : { balance : Nat };
        #TooOld;
        #CreatedInFuture     : { ledger_time : Nat64 };
        #Duplicate           : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError        : { error_code : Nat; message : Text };
    };

    public type TransferFromError = {
        #BadFee              : { expected_fee : Nat };
        #BadBurn             : { min_burn_amount : Nat };
        #InsufficientFunds   : { balance : Nat };
        #InsufficientAllowance : { allowance : Nat };
        #TooOld;
        #CreatedInFuture     : { ledger_time : Nat64 };
        #Duplicate           : { duplicate_of : Nat };
        #TemporarilyUnavailable;
        #GenericError        : { error_code : Nat; message : Text };
    };

    // -------------------------------------------------------------------------
    // Known token ledger canister IDs (mainnet)
    // -------------------------------------------------------------------------

    public let CKUSDC_LEDGER : Text = "xevnm-gaaaa-aaaar-qafnq-cai";
    public let CKBTC_LEDGER  : Text = "mxzaz-hqaaa-aaaar-qaada-cai";
    public let ICP_LEDGER    : Text = "ryjl3-tyaaa-aaaaa-aaaba-cai";
    public let CKSOL_LEDGER  : Text = "bkyz2-fmaaa-aaaaa-qaaaq-cai"; // placeholder
    public let CKETH_LEDGER  : Text = "ss2fx-dyaaa-aaaar-qacoq-cai";

    // Transaction fees charged by each ledger per transfer (in token units)
    // ckUSDC: 10000 (0.01 USDC), ICP: 10000 (0.0001 ICP), etc.
    public func ledgerFee(token : Jobs.SupportedToken) : Nat {
        switch token {
            case (#ckUSDC) { 10_000   };
            case (#ckBTC)  { 10       };
            case (#ICP)    { 10_000   };
            case (#ckSOL)  { 1_000    };
            case (#ckETH)  { 2_000_000_000_000 }; // 0.000002 ETH
        }
    };

    // Get the canister ID for a token's ledger
    public func ledgerCanisterId(token : Jobs.SupportedToken) : Text {
        switch token {
            case (#ckUSDC) { CKUSDC_LEDGER };
            case (#ckBTC)  { CKBTC_LEDGER  };
            case (#ICP)    { ICP_LEDGER    };
            case (#ckSOL)  { CKSOL_LEDGER  };
            case (#ckETH)  { CKETH_LEDGER  };
        }
    };

    public func tokenSymbol(token : Jobs.SupportedToken) : Text {
        switch token {
            case (#ckUSDC) { "ckUSDC" };
            case (#ckBTC)  { "ckBTC"  };
            case (#ICP)    { "ICP"    };
            case (#ckSOL)  { "ckSOL"  };
            case (#ckETH)  { "ckETH"  };
        }
    };

    // Token decimals for display
    public func tokenDecimals(token : Jobs.SupportedToken) : Nat {
        switch token {
            case (#ckUSDC) { 6 };
            case (#ckBTC)  { 8 };
            case (#ICP)    { 8 };
            case (#ckSOL)  { 9 };
            case (#ckETH)  { 18 };
        }
    };

    // -------------------------------------------------------------------------
    // Fee conversion helpers
    // -------------------------------------------------------------------------

    // Convert ckUSDC micro-units (reference fee) to another token's units
    // using admin-supplied exchange rate (usdcUnitsPerOneToken with 6 decimal precision).
    // e.g. if ICP = $5.00, usdcUnitsPerOneToken = 5_000_000
    // feeInUsdc=1_500_000 ($1.50) → fee in ICP = 1_500_000 * 10^8 / 5_000_000 = 30_000_000 (0.30 ICP)
    public func convertFee(
        feeInUsdc          : Nat,
        token              : Jobs.SupportedToken,
        usdcUnitsPerToken  : Nat,    // admin-set rate: 1 token = X ckUSDC micro-units
    ) : Nat {
        if (token == #ckUSDC) { return feeInUsdc };
        if (usdcUnitsPerToken == 0) { return 0 };
        let decimals : Nat = tokenDecimals(token);
        // amount_in_token = feeInUsdc * 10^decimals / usdcUnitsPerToken
        (feeInUsdc * pow10(decimals)) / usdcUnitsPerToken
    };

    // 10^n helper
    func pow10(n : Nat) : Nat {
        var result : Nat = 1;
        var i : Nat = 0;
        while (i < n) { result *= 10; i += 1 };
        result
    };

    // -------------------------------------------------------------------------
    // Refund memo
    // -------------------------------------------------------------------------
    public func refundMemo(jobId : Text) : Blob {
        let encoded = "REFUND:" # jobId;
        let bytes = encodeUtf8(encoded);
        bytes
    };

    func encodeUtf8(s : Text) : Blob {
        // Motoko's Text.encodeUtf8 is not available as standalone in older moc;
        // we reference it from main.mo via the import of Text. Here we return a
        // simple placeholder blob; main.mo will use Text.encodeUtf8 directly.
        "\00" : Blob
    };

    // -------------------------------------------------------------------------
    // Payment record stored per job
    // -------------------------------------------------------------------------
    public type PaymentRecord = {
        jobId         : Text;
        payer         : Principal;
        token         : Jobs.SupportedToken;
        amountCharged : Nat;     // in token's smallest unit
        txId          : ?Nat;    // ICRC ledger transaction ID on success
        refundTxId    : ?Nat;    // Set if refunded
        status        : PaymentStatus;
    };

    public type PaymentStatus = {
        #Pending;
        #Confirmed;
        #Refunded;
        #RefundFailed;
    };
}
