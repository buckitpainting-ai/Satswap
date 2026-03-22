/**
 * multi-ledger.js — ICRC-1/ICRC-2 interactions for all payment token ledgers.
 * Handles balance queries and approve-then-transfer flow.
 */
window.APP = window.APP || {};

window.APP.MultiLedger = (function () {
  'use strict';

  const C = window.APP.CONSTANTS;

  // ── IDL factories ───────────────────────────────────────────────────────────

  function icrc1IDL(IDL) {
    const Account       = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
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
    const TransferResult  = IDL.Variant({ Ok: IDL.Nat, Err: TransferError });
    const ApproveError    = IDL.Variant({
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
    const ApproveResult   = IDL.Variant({ Ok: IDL.Nat, Err: ApproveError });
    const AllowanceArgs   = IDL.Record({ account: Account, spender: Account });
    const AllowanceResult = IDL.Record({ allowance: IDL.Nat, expires_at: IDL.Opt(IDL.Nat64) });
    const ApproveArgs     = IDL.Record({
      from_subaccount : IDL.Opt(IDL.Vec(IDL.Nat8)),
      spender         : Account,
      amount          : IDL.Nat,
      expected_allowance : IDL.Opt(IDL.Nat),
      expires_at      : IDL.Opt(IDL.Nat64),
      fee             : IDL.Opt(IDL.Nat),
      memo            : IDL.Opt(IDL.Vec(IDL.Nat8)),
      created_at_time : IDL.Opt(IDL.Nat64),
    });

    return IDL.Service({
      icrc1_balance_of : IDL.Func([Account],       [IDL.Nat],        ['query']),
      icrc1_fee        : IDL.Func([],               [IDL.Nat],        ['query']),
      icrc1_decimals   : IDL.Func([],               [IDL.Nat8],       ['query']),
      icrc2_approve    : IDL.Func([ApproveArgs],    [ApproveResult],  []),
      icrc2_allowance  : IDL.Func([AllowanceArgs],  [AllowanceResult],['query']),
      icrc1_transfer   : IDL.Func([IDL.Record({
        from_subaccount : IDL.Opt(IDL.Vec(IDL.Nat8)),
        to              : Account,
        amount          : IDL.Nat,
        fee             : IDL.Opt(IDL.Nat),
        memo            : IDL.Opt(IDL.Vec(IDL.Nat8)),
        created_at_time : IDL.Opt(IDL.Nat64),
      })], [TransferResult], []),
    });
  }

  // ── Actor cache ─────────────────────────────────────────────────────────────

  const _actors = {};

  function getLedgerActor(tokenKey, agent) {
    const canisterId = C.LEDGERS[tokenKey];
    if (!canisterId) throw new Error(`Unknown token: ${tokenKey}`);
    const cacheKey = `${tokenKey}-${agent ? 'auth' : 'anon'}`;
    if (!_actors[cacheKey]) {
      _actors[cacheKey] = window.ic.Actor.createActor(
        ({ IDL }) => icrc1IDL(IDL),
        // Use object literal — HttpAgent.createSync does not exist in @dfinity/agent@0.19.x
        { agent: agent || new window.ic.HttpAgent({ host: 'https://ic0.app', verifyQuerySignatures: false }), canisterId }
      );
    }
    return _actors[cacheKey];
  }

  // ── Balance queries ─────────────────────────────────────────────────────────

  async function getBalance(tokenKey, principal) {
    await window.__dfinityReady;
    const actor = getLedgerActor(tokenKey, null);
    const { Principal } = window.ic;
    const p = typeof principal === 'string' ? Principal.fromText(principal) : principal;
    const balance = await actor.icrc1_balance_of({ owner: p, subaccount: [] });
    return balance;
  }

  async function getAllBalances(principal) {
    await window.__dfinityReady;
    const results = await Promise.allSettled(
      C.TOKENS.map(t => getBalance(t.key, principal).then(b => ({ key: t.key, balance: b })))
    );
    const balances = {};
    results.forEach((r, i) => {
      balances[C.TOKENS[i].key] = r.status === 'fulfilled' ? r.value.balance : 0n;
    });
    return balances;
  }

  // ── ICRC-2 Approve ──────────────────────────────────────────────────────────

  /**
   * Approve the platform canister to spend `amount` of `tokenKey` from the user.
   * Must be called before createToken or addZenswapListing.
   */
  async function approve(tokenKey, amount, agent) {
    await window.__dfinityReady;
    const actor = getLedgerActor(tokenKey, agent);
    const { Principal } = window.ic;
    const platformPrincipal = Principal.fromText(C.PLATFORM_CANISTER_ID);

    // Get the ledger fee to add to the approval amount
    const fee = await actor.icrc1_fee();

    const result = await actor.icrc2_approve({
      from_subaccount : [],
      spender         : { owner: platformPrincipal, subaccount: [] },
      amount          : BigInt(amount) + BigInt(fee), // approve amount + 1 fee
      expected_allowance : [],
      expires_at      : [],
      fee             : [],
      memo            : [],
      created_at_time : [],
    });

    if ('Ok' in result) return { ok: true, blockIndex: result.Ok };
    throw new Error(`Approve failed: ${JSON.stringify(result.Err)}`);
  }

  /**
   * Check current allowance the user has granted to the platform.
   */
  async function getAllowance(tokenKey, owner) {
    await window.__dfinityReady;
    const actor = getLedgerActor(tokenKey, null);
    const { Principal } = window.ic;
    const ownerPrin = typeof owner === 'string' ? Principal.fromText(owner) : owner;
    const result = await actor.icrc2_allowance({
      account : { owner: ownerPrin, subaccount: [] },
      spender : { owner: Principal.fromText(C.PLATFORM_CANISTER_ID), subaccount: [] },
    });
    return result.allowance;
  }

  return {
    getBalance,
    getAllBalances,
    approve,
    getAllowance,
  };
})();
