export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  return IDL.Service({
    'getCyclesBalance' : IDL.Func([], [IDL.Nat], ['query']),
    'getGovernanceStatus' : IDL.Func([], [IDL.Text], ['query']),
    'withdrawCycles' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
