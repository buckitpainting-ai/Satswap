import { useCallback } from 'react';
import { HttpAgent, Actor } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';
import { idlFactory as zenswapIdl } from '../declarations/zenswap/index.js';

const ZENSWAP_CANISTER_ID = 'gy7ul-cyaaa-aaaan-qz5sq-cai';
const IC_HOST = 'https://ic0.app';

// Ledger canister IDs that support ICRC-2 approve
const TOKEN_LEDGERS = {
  ICP:  'ryjl3-tyaaa-aaaaa-aaaba-cai',
  WLFI: 'eqvoo-rqaaa-aaaan-q44qq-cai',
};

// Minimal inline ICRC-2 IDL — only icrc2_approve is needed here
const icrc2IdlFactory = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const ApproveArgs = IDL.Record({
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    spender: Account,
    amount: IDL.Nat,
    expected_allowance: IDL.Opt(IDL.Nat),
    expires_at: IDL.Opt(IDL.Nat64),
    fee: IDL.Opt(IDL.Nat),
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const ApproveError = IDL.Variant({
    BadFee:              IDL.Record({ expected_fee: IDL.Nat }),
    InsufficientFunds:   IDL.Record({ balance: IDL.Nat }),
    AllowanceChanged:    IDL.Record({ current_allowance: IDL.Nat }),
    Expired:             IDL.Record({ ledger_time: IDL.Nat64 }),
    TooOld:              IDL.Null,
    CreatedInFuture:     IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate:           IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError:        IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  return IDL.Service({
    icrc2_approve: IDL.Func([ApproveArgs], [IDL.Variant({ Ok: IDL.Nat, Err: ApproveError })], []),
  });
};

export function useZenswap(identity) {
  const getActor = useCallback((authenticated = false) => {
    const agent = HttpAgent.createSync({
      host: IC_HOST,
      identity: authenticated && identity ? identity : undefined,
    });
    return Actor.createActor(zenswapIdl, { agent, canisterId: ZENSWAP_CANISTER_ID });
  }, [identity]);

  const getQuote = useCallback(async (fromSymbol, toSymbol, amount) => {
    const actor = getActor(false);
    const amountRaw = BigInt(Math.round(amount * 1e8));
    const result = await actor.getICPSwapQuote(fromSymbol, toSymbol, amountRaw);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }, [getActor]);

  const executeSwap = useCallback(async (fromSymbol, toSymbol, amount) => {
    if (!identity) throw new Error('Not connected');
    const actor = getActor(true);
    const amountRaw = BigInt(Math.round(amount * 1e8));
    const result = await actor.executeSwap(amountRaw, fromSymbol, toSymbol, []);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }, [identity, getActor]);

  const getUserBalances = useCallback(async () => {
    if (!identity) return { icpBalance: 0n, wlfiBalance: 0n };
    const actor = getActor(true);
    return await actor.getUserBalances();
  }, [identity, getActor]);

  const depositToken = useCallback(async (token, amount) => {
    if (!identity) throw new Error('Not connected');
    const actor = getActor(true);
    const amountRaw = BigInt(Math.round(amount * 1e8));
    const result = await actor.depositToken(token, amountRaw);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }, [identity, getActor]);

  const withdrawToken = useCallback(async (token, amount) => {
    if (!identity) throw new Error('Not connected');
    const actor = getActor(true);
    const amountRaw = BigInt(Math.round(amount * 1e8));
    const result = await actor.withdrawToken(token, amountRaw);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }, [identity, getActor]);

  const swapFromInternalBalance = useCallback(async (fromSymbol, toSymbol, amount) => {
    if (!identity) throw new Error('Not connected');
    const actor = getActor(true);
    const amountRaw = BigInt(Math.round(amount * 1e8));
    const result = await actor.swapFromInternalBalance(fromSymbol, toSymbol, amountRaw);
    if ('err' in result) throw new Error(result.err);
    return result.ok;
  }, [identity, getActor]);

  // One-click swap straight from the user's on-chain wallet:
  // 1. icrc2_approve on the token ledger (lets Zenswap pull the funds)
  // 2. executeSwap on Zenswap (pulls & swaps in one canister call)
  // onStep('approving' | 'swapping') is called to update UI progress text.
  const approveAndSwap = useCallback(async (fromSymbol, toSymbol, amount, onStep) => {
    if (!identity) throw new Error('Not connected');
    const ledgerId = TOKEN_LEDGERS[fromSymbol];
    if (!ledgerId) throw new Error(`Unsupported token for direct swap: ${fromSymbol}`);

    const amountRaw = BigInt(Math.round(amount * 1e8));
    // Add 1% buffer so the allowance comfortably covers Zenswap's 0.5% fee
    const approveAmount = amountRaw + amountRaw / 100n;

    const agent = HttpAgent.createSync({ host: IC_HOST, identity });
    const ledger = Actor.createActor(icrc2IdlFactory, { agent, canisterId: ledgerId });

    onStep && onStep('approving');
    const approveResult = await ledger.icrc2_approve({
      from_subaccount:    [],
      spender: { owner: Principal.fromText(ZENSWAP_CANISTER_ID), subaccount: [] },
      amount:             approveAmount,
      expected_allowance: [],
      expires_at:         [],
      fee:                [],
      memo:               [],
      created_at_time:    [],
    });
    if ('Err' in approveResult) {
      const e = approveResult.Err;
      const msg = e.InsufficientFunds
        ? `Insufficient funds (balance: ${(Number(e.InsufficientFunds.balance) / 1e8).toFixed(4)} ${fromSymbol})`
        : e.GenericError ? e.GenericError.message
        : JSON.stringify(e);
      throw new Error(msg);
    }

    onStep && onStep('swapping');
    const zenActor = getActor(true);
    const swapResult = await zenActor.executeSwap(amountRaw, fromSymbol, toSymbol, []);
    if ('err' in swapResult) throw new Error(swapResult.err);
    return swapResult.ok;
  }, [identity, getActor]);

  return { getQuote, executeSwap, getUserBalances, depositToken, withdrawToken, swapFromInternalBalance, approveAndSwap };
}
