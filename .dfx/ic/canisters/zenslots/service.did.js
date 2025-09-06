export const idlFactory = ({ IDL }) => {
  const Result_3 = IDL.Variant({
    'ok' : IDL.Record({ 'polyReceived' : IDL.Nat, 'message' : IDL.Text }),
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({ 'message' : IDL.Text, 'expectedPoly' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'buyPolyForGaming' : IDL.Func([IDL.Principal, IDL.Nat], [Result_3], []),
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
    'getPolyQuoteForGaming' : IDL.Func(
        [IDL.Principal, IDL.Nat],
        [Result_2],
        [],
      ),
    'placeBet' : IDL.Func([IDL.Text, IDL.Nat], [Result_1], []),
    'updatePayoutPercentage' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
