/**
 * marketplace-service.js — High-level orchestration for the on-chain marketplace.
 *
 * Responsibilities:
 *   • ICRC-2 approve on arbitrary token ledgers (not just the fixed CONSTANTS.LEDGERS map)
 *   • Multi-step listing flow:  quote fee → approve ICP (fee) → approve token → listTokenForSale
 *   • Multi-step buy flow:      calculate cost → approve ICP → buyTokens
 *   • Delist flow:              delistToken
 *   • All query helpers re-exported from PlatformService for convenience
 *
 * Depends on: constants.js, platform-service.js, multi-ledger.js
 */
window.APP = window.APP || {};

window.APP.MarketplaceService = (function () {
  'use strict';

  const C  = window.APP.CONSTANTS;
  const PS = window.APP.PlatformService;

  // ── ICRC-1/2 IDL helpers ──────────────────────────────────────────────────────
  //
  // Two flavours:
  //   icrc12IDL       — NNS / ck-token ledgers (Rust, ICRC standard): uppercase Ok/Err
  //   icrc12MotokoIDL — Motoko spl_token_ledger_template instances:   lowercase ok/err
  //
  // Candid field hashes:  Ok=17724  ok=24860  Err=3456837  err=5048165

  function _icrc12Base(IDL) {
    const Account     = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
    const ApproveArgs = IDL.Record({
      from_subaccount    : IDL.Opt(IDL.Vec(IDL.Nat8)),
      spender            : Account,
      amount             : IDL.Nat,
      expected_allowance : IDL.Opt(IDL.Nat),
      expires_at         : IDL.Opt(IDL.Nat64),
      fee                : IDL.Opt(IDL.Nat),
      memo               : IDL.Opt(IDL.Vec(IDL.Nat8)),
      created_at_time    : IDL.Opt(IDL.Nat64),
    });
    const TransferArgs = IDL.Record({
      from_subaccount : IDL.Opt(IDL.Vec(IDL.Nat8)),
      to              : Account,
      amount          : IDL.Nat,
      fee             : IDL.Opt(IDL.Nat),
      memo            : IDL.Opt(IDL.Vec(IDL.Nat8)),
      created_at_time : IDL.Opt(IDL.Nat64),
    });
    return { Account, ApproveArgs, TransferArgs };
  }

  /** ICRC-1/2 IDL for NNS ICP ledger and Rust ck-token ledgers (uppercase Ok/Err) */
  function icrc12IDL(IDL) {
    const { Account, ApproveArgs, TransferArgs } = _icrc12Base(IDL);
    const ApproveError  = IDL.Variant({
      BadFee             : IDL.Record({ expected_fee: IDL.Nat }),
      InsufficientFunds  : IDL.Record({ balance: IDL.Nat }),
      AllowanceChanged   : IDL.Record({ current_allowance: IDL.Nat }),
      Expired            : IDL.Record({ ledger_time: IDL.Nat64 }),
      TooOld             : IDL.Null,
      CreatedInFuture    : IDL.Record({ ledger_time: IDL.Nat64 }),
      Duplicate          : IDL.Record({ duplicate_of: IDL.Nat }),
      TemporarilyUnavailable : IDL.Null,
      GenericError       : IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
    });
    const TransferError = IDL.Variant({
      BadFee             : IDL.Record({ expected_fee: IDL.Nat }),
      BadBurn            : IDL.Record({ min_burn_amount: IDL.Nat }),
      InsufficientFunds  : IDL.Record({ balance: IDL.Nat }),
      TooOld             : IDL.Null,
      CreatedInFuture    : IDL.Record({ ledger_time: IDL.Nat64 }),
      Duplicate          : IDL.Record({ duplicate_of: IDL.Nat }),
      TemporarilyUnavailable : IDL.Null,
      GenericError       : IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
    });
    return IDL.Service({
      icrc1_fee        : IDL.Func([], [IDL.Nat], ['query']),
      icrc1_balance_of : IDL.Func([Account], [IDL.Nat], ['query']),
      icrc1_transfer   : IDL.Func([TransferArgs], [IDL.Variant({ Ok: IDL.Nat, Err: TransferError })], []),
      icrc2_approve    : IDL.Func([ApproveArgs], [IDL.Variant({ Ok: IDL.Nat, Err: ApproveError })], []),
    });
  }

  /**
   * ICRC-1/2 IDL for Motoko spl_token_ledger_template canisters.
   * Motoko's Result.Result<A,B> uses lowercase #ok/#err, not ICRC-standard Ok/Err.
   */
  function icrc12MotokoIDL(IDL) {
    const { Account, ApproveArgs, TransferArgs } = _icrc12Base(IDL);
    const ApproveError  = IDL.Variant({
      BadFee             : IDL.Record({ expected_fee: IDL.Nat }),
      InsufficientFunds  : IDL.Record({ balance: IDL.Nat }),
      AllowanceChanged   : IDL.Record({ current_allowance: IDL.Nat }),
      Expired            : IDL.Record({ ledger_time: IDL.Nat64 }),
      TooOld             : IDL.Null,
      CreatedInFuture    : IDL.Record({ ledger_time: IDL.Nat64 }),
      Duplicate          : IDL.Record({ duplicate_of: IDL.Nat }),
      TemporarilyUnavailable : IDL.Null,
      GenericError       : IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
    });
    const TransferError = IDL.Variant({
      BadFee             : IDL.Record({ expected_fee: IDL.Nat }),
      BadBurn            : IDL.Record({ min_burn_amount: IDL.Nat }),
      InsufficientFunds  : IDL.Record({ balance: IDL.Nat }),
      TooOld             : IDL.Null,
      CreatedInFuture    : IDL.Record({ ledger_time: IDL.Nat64 }),
      Duplicate          : IDL.Record({ duplicate_of: IDL.Nat }),
      TemporarilyUnavailable : IDL.Null,
      GenericError       : IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
    });
    return IDL.Service({
      icrc1_fee        : IDL.Func([], [IDL.Nat], ['query']),
      icrc1_balance_of : IDL.Func([Account], [IDL.Nat], ['query']),
      icrc1_transfer   : IDL.Func([TransferArgs], [IDL.Variant({ ok: IDL.Nat, err: TransferError })], []),
      icrc2_approve    : IDL.Func([ApproveArgs], [IDL.Variant({ ok: IDL.Nat, err: ApproveError })], []),
    });
  }

  const _ledgerActors = {};
  let _anonLedgerAgent = null;

  async function _ensureAnonAgent() {
    if (_anonLedgerAgent) return _anonLedgerAgent;
    const { HttpAgent } = window.ic;
    if (HttpAgent.createSync) {
      _anonLedgerAgent = HttpAgent.createSync({ host: 'https://icp-api.io' });
    } else {
      _anonLedgerAgent = new HttpAgent({ host: 'https://icp-api.io' });
    }
    return _anonLedgerAgent;
  }

  /** Unwrap a result that may use uppercase Ok/Err (ICRC standard) or lowercase ok/err (Motoko Result.Result). */
  function _resultOk(r)  { return 'Ok' in r ? r.Ok  : 'ok'  in r ? r.ok  : undefined; }
  function _resultErr(r) { return 'Err' in r ? r.Err : 'err' in r ? r.err : undefined; }
  function _isOk(r)      { return 'Ok' in r || 'ok' in r; }

  /**
   * Get or create an ICRC-1/2 actor for any canister principal string.
   * @param {boolean} motoko – true for Motoko spl_token_ledger_template canisters (lowercase ok/err)
   */
  async function _getLedgerActor(canisterIdText, agent, motoko = false) {
    const key = `${canisterIdText}-${agent ? 'auth' : 'anon'}-${motoko ? 'mo' : 'std'}`;
    if (!_ledgerActors[key]) {
      const { Actor, Principal, IDL } = window.ic;
      const a = agent || await _ensureAnonAgent();
      const idlFn = motoko ? icrc12MotokoIDL : icrc12IDL;
      _ledgerActors[key] = Actor.createActor(
        ({ IDL: _IDL }) => idlFn(_IDL || IDL),
        { agent: a, canisterId: Principal.fromText(canisterIdText) }
      );
    }
    return _ledgerActors[key];
  }

  /**
   * Approve `amount` of a specific canister ledger for the platform to spend.
   * @param {boolean} motoko – true for Motoko spl_token_ledger_template canisters
   */
  async function _approve(canisterIdText, amountRaw, agent, motoko = false) {
    await window.__dfinityReady;
    const { Principal } = window.ic;
    const actor = await _getLedgerActor(canisterIdText, agent, motoko);
    const fee   = await actor.icrc1_fee();
    const result = await actor.icrc2_approve({
      from_subaccount    : [],
      spender            : { owner: Principal.fromText(C.PLATFORM_CANISTER_ID), subaccount: [] },
      amount             : BigInt(amountRaw) + BigInt(fee),
      expected_allowance : [],
      expires_at         : [],
      fee                : [],
      memo               : [],
      created_at_time    : [],
    });
    if (_isOk(result)) return { ok: true, blockIndex: _resultOk(result) };
    throw new Error(`Approve failed: ${JSON.stringify(_resultErr(result))}`);
  }

  // ICP ledger principal
  const ICP_LEDGER_ID = 'ryjl3-tyaaa-aaaaa-aaaba-cai';

  // ── Public: Balance query ─────────────────────────────────────────────────────

  /**
   * Fetch the ICRC-1 token balance for a given principal on any ledger.
   * Returns a BigInt of raw token units.
   */
  async function getTokenBalance(canisterIdText, principalText, agent) {
    await window.__dfinityReady;
    const { Principal } = window.ic;
    const actor = await _getLedgerActor(canisterIdText, agent);
    return await actor.icrc1_balance_of({
      owner      : Principal.fromText(principalText),
      subaccount : [],
    });
  }

  // ── Public: Send tokens ───────────────────────────────────────────────────────

  /**
   * Send raw token units from the authenticated user to any principal.
   * @param {string} canisterIdText  – ICRC-1 ledger canister
   * @param {string} toPrincipalText – recipient principal
   * @param {bigint} rawAmount       – atomic units to send
   * @param {object} agent           – authenticated agent
   */
  /**
   * Send raw token units. motoko=true for spl_token_ledger_template instances (lowercase ok/err).
   * Defaults to true since sendTokens is always called on platform-created Motoko token canisters.
   */
  async function sendTokens(canisterIdText, toPrincipalText, rawAmount, agent, motoko = true) {
    await window.__dfinityReady;
    const { Principal } = window.ic;
    const actor = await _getLedgerActor(canisterIdText, agent, motoko);
    const result = await actor.icrc1_transfer({
      from_subaccount : [],
      to              : { owner: Principal.fromText(toPrincipalText), subaccount: [] },
      amount          : BigInt(rawAmount),
      fee             : [],
      memo            : [],
      created_at_time : [],
    });
    if (_isOk(result)) return _resultOk(result);
    throw new Error('Transfer failed: ' + JSON.stringify(_resultErr(result)));
  }

  // ── Public: Listing flow ──────────────────────────────────────────────────────

  /**
   * List tokens for sale. Full flow:
   *   1. Get the listing fee quote from the canister
   *   2. Approve ICP ledger for the listing fee
   *   3. Approve the TOKEN's ledger for tokensToDeposit
   *   4. Call listTokenForSale on the platform canister
   *
   * @param {number}  tokenId         – TokenRecord.id
   * @param {string}  tokenLedgerId   – Principal text of the token's ICRC-1 canister
   * @param {bigint}  tokensToDeposit – raw token units to list (respects decimals)
   * @param {bigint}  pricePerUnitE8s – ICP e8s charged per 1 raw token unit
   * @param {object}  agentOpts       – { agent } from icp-auth, must be authenticated
   * @param {Function} onStatus       – progress callback(string message)
   */
  async function listTokenForSale(
    { tokenId, tokenLedgerId, tokensToDeposit, pricePerUnitE8s, tokenDecimals = 8, agentOpts, onStatus }
  ) {
    onStatus = onStatus || (() => {});

    // Step 1 — Get fee quote
    onStatus('Fetching listing fee…');
    const listFeeRaw = await PS.getListingFeeQuote(
      Number(tokensToDeposit),
      Number(pricePerUnitE8s),
      tokenDecimals
    );
    const listFee = BigInt(listFeeRaw);
    onStatus(`Listing fee: ${_formatIcp(listFee)} ICP`);

    // Step 2 — Approve ICP for the listing fee (NNS ledger = standard uppercase Ok/Err)
    onStatus('Approving ICP for listing fee (approve 1/2)…');
    await _approve(ICP_LEDGER_ID, listFee, agentOpts?.agent, false);

    // Step 3 — Approve the token ledger (Motoko spl_token_ledger_template = lowercase ok/err)
    onStatus('Approving token deposit (approve 2/2)…');
    await _approve(tokenLedgerId, BigInt(tokensToDeposit), agentOpts?.agent, true);

    // Step 4 — Call canister
    onStatus('Submitting listing to canister…');
    const result = await PS.listTokenForSale(
      tokenId,
      tokensToDeposit,
      pricePerUnitE8s,
      agentOpts
    );
    if ('err' in result) throw new Error(result.err);

    onStatus('Listed successfully!');
    return result.ok;
  }

  // ── Public: Buy flow ──────────────────────────────────────────────────────────

  /**
   * Buy tokens from a listing. Full flow:
   *   1. Calculate total ICP cost = tokenAmount × listing.pricePerUnitE8s
   *   2. Approve ICP ledger for that amount
   *   3. Call buyTokens on the platform canister
   *
   * @param {object}  listing      – Listing object (from getActiveListings etc.)
   * @param {bigint}  tokenAmount  – raw token units to buy
   * @param {object}  agentOpts    – { agent } must be authenticated
   * @param {Function} onStatus    – progress callback
   */
  async function buyTokens({ listing, tokenAmount, tokenDecimals = 8, agentOpts, onStatus }) {
    // tokenAmount = display token units (not raw atomic units)
    onStatus = onStatus || (() => {});

    const rawAmount    = BigInt(tokenAmount) * BigInt(10) ** BigInt(tokenDecimals);
    const totalIcpCost = BigInt(listing.pricePerUnitE8s) * BigInt(tokenAmount);
    onStatus(`Approving ${_formatIcp(totalIcpCost)} ICP for purchase…`);
    await _approve(ICP_LEDGER_ID, totalIcpCost, agentOpts?.agent);

    onStatus('Sending buy transaction…');
    const result = await PS.buyTokens(Number(listing.id), rawAmount, agentOpts);
    if ('err' in result) throw new Error(result.err);

    onStatus('Purchase complete!');
    return result.ok;
  }

  // ── Public: Delist ────────────────────────────────────────────────────────────

  async function delistToken(listingId, agentOpts) {
    const result = await PS.delistToken(listingId, agentOpts);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }

  // ── Utility formatters ────────────────────────────────────────────────────────

  function _formatIcp(e8s) {
    const n = typeof e8s === 'bigint' ? Number(e8s) : e8s;
    return (n / 1e8).toFixed(4);
  }

  /** Format raw token units to human-readable (with decimals). */
  function formatTokenAmount(rawAmount, decimals) {
    const n = typeof rawAmount === 'bigint' ? Number(rawAmount) : rawAmount;
    const d = decimals || 8;
    return (n / Math.pow(10, d)).toLocaleString(undefined, {
      maximumFractionDigits: d,
    });
  }

  /** Format ICP e8s to display string. */
  function formatIcp(e8s) { return _formatIcp(e8s); }

  /** Calculate total cost for buying `amount` tokens from a listing. */
  function calcCost(listing, tokenAmount) {
    const amt   = typeof tokenAmount === 'bigint' ? tokenAmount : BigInt(tokenAmount);
    const price = typeof listing.pricePerUnitE8s === 'bigint'
      ? listing.pricePerUnitE8s
      : BigInt(listing.pricePerUnitE8s);
    return amt * price;
  }

  // ── Pass-through queries ──────────────────────────────────────────────────────

  return {
    // Flows
    listTokenForSale,
    buyTokens,
    delistToken,
    getTokenBalance,
    sendTokens,
    // Queries (delegate to PlatformService)
    getActiveListings  : (o, l) => PS.getActiveListings(o, l),
    getListingsByToken : (id)   => PS.getListingsByToken(id),
    getListing         : (id)   => PS.getListing(id),
    getTradeHistory    : (id, o, l) => PS.getTradeHistory(id, o, l),
    getTrendingListings: (l)    => PS.getTrendingListings(l),
    getListingFeeQuote : (t, p, d) => PS.getListingFeeQuote(t, p, d),
    getMarketplaceStats: ()     => PS.getMarketplaceStats(),
    // Helpers
    formatIcp,
    formatTokenAmount,
    calcCost,
  };
})();
