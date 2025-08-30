export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'getBullsBearsRevenueShare' : IDL.Func(
        [],
        [
          IDL.Record({
            'revenueShareRate' : IDL.Nat,
            'totalDistributed' : IDL.Nat,
            'estimatedPerNFT' : IDL.Float64,
            'accumulatedProfits' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getGameStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'profitsReserve' : IDL.Nat,
            'totalHouseWinnings' : IDL.Nat,
            'payoutRate' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
            'jackpotAmount' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getOutcome' : IDL.Func([], [IDL.Nat, IDL.Nat, IDL.Nat], []),
    'placeBet' : IDL.Func([IDL.Text, IDL.Nat], [Result_1], []),
    'updatePayoutPercentage' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
