import { IDL } from '@dfinity/candid';

// Minimal IDL factory stub for poly_backend_canister (cross-chain liquidity hooks)
export const idlFactory = ({ IDL }) => {
  return IDL.Service({
    getLiquidityMetrics: IDL.Func([], [IDL.Record({
      totalLiquidity: IDL.Nat,
      volume24h:      IDL.Nat,
      activePools:    IDL.Nat,
    })], ['query']),
    getTokenData: IDL.Func([IDL.Text], [IDL.Opt(IDL.Record({
      symbol:   IDL.Text,
      price:    IDL.Float64,
      liquidity:IDL.Nat,
    }))], ['query']),
    getBridgeData: IDL.Func([], [IDL.Vec(IDL.Record({
      from:   IDL.Text,
      to:     IDL.Text,
      volume: IDL.Nat,
    }))], ['query']),
  });
};

export const canisterId = process.env.REACT_APP_BACKEND_CANISTER_ID || '';
