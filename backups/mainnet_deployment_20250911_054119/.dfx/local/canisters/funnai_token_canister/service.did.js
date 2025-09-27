export const idlFactory = ({ IDL }) => {
  return IDL.Service({
    'getName' : IDL.Func([], [IDL.Text], ['query']),
    'getSymbol' : IDL.Func([], [IDL.Text], ['query']),
  });
};
export const init = ({ IDL }) => { return []; };
