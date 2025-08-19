export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  return IDL.Service({
    'getPrice' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getSupportedTokens' : IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    'getSwapEstimate' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [Result_1],
        ['query'],
      ),
    'swap' : IDL.Func([IDL.Principal, IDL.Principal, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
