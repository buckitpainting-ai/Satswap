export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'deposit' : IDL.Func([IDL.Nat], [Result_1], []),
    'emergencyWithdraw' : IDL.Func([IDL.Nat], [TransferResult], []),
    'getBalance' : IDL.Func([], [IDL.Nat], []),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'currentBalance' : IDL.Nat,
            'totalPayouts' : IDL.Nat,
            'totalDeposits' : IDL.Nat,
            'jackpotThreshold' : IDL.Nat,
          }),
        ],
        [],
      ),
    'initialize' : IDL.Func([], [Result], []),
    'isFunded' : IDL.Func([IDL.Nat], [IDL.Bool], []),
    'payout' : IDL.Func([IDL.Principal, IDL.Nat], [TransferResult], []),
    'setJackpotThreshold' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
