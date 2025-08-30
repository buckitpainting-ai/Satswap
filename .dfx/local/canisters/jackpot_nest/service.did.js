export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Vec(IDL.Text), 'err' : IDL.Text });
  const StakingTier = IDL.Variant({
    'Aggressive' : IDL.Null,
    'Balanced' : IDL.Null,
    'Conservative' : IDL.Null,
  });
  const StakingPosition = IDL.Record({
    'originalAmount' : IDL.Nat,
    'stakingStartTime' : IDL.Int,
    'user' : IDL.Principal,
    'totalRewards' : IDL.Nat,
    'stakingTier' : StakingTier,
    'originalToken' : IDL.Text,
    'polyEquivalent' : IDL.Nat,
    'lastRewardCalculation' : IDL.Int,
  });
  return IDL.Service({
    'deposit' : IDL.Func([IDL.Nat], [Result_1], []),
    'emergencyWithdraw' : IDL.Func([IDL.Nat], [TransferResult], []),
    'getBalance' : IDL.Func([], [IDL.Nat], []),
    'getBullsBearsRevenueShare' : IDL.Func(
        [],
        [
          IDL.Record({
            'revenueShareRate' : IDL.Nat,
            'totalDistributed' : IDL.Nat,
            'managementFeeRate' : IDL.Nat,
            'accumulatedProfits' : IDL.Nat,
          }),
        ],
        [],
      ),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'currentBalance' : IDL.Nat,
            'totalManagementFees' : IDL.Nat,
            'profitsReserve' : IDL.Nat,
            'totalPayouts' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
            'totalDeposits' : IDL.Nat,
            'jackpotThreshold' : IDL.Nat,
          }),
        ],
        [],
      ),
    'initialize' : IDL.Func([], [Result], []),
    'isFunded' : IDL.Func([IDL.Nat], [IDL.Bool], []),
    'payout' : IDL.Func([IDL.Principal, IDL.Nat], [TransferResult], []),
    'polyFlowCalculateRewards' : IDL.Func([], [Result_3], []),
    'polyFlowGetStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalRewardsDistributed' : IDL.Nat,
            'totalPolyStaked' : IDL.Nat,
            'averageAPY' : IDL.Nat,
            'totalUsers' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'polyFlowGetSupportedTokens' : IDL.Func([], [Result_2], []),
    'polyFlowGetUserPositions' : IDL.Func(
        [],
        [IDL.Vec(StakingPosition)],
        ['query'],
      ),
    'polyFlowStake' : IDL.Func(
        [IDL.Text, IDL.Nat, StakingTier],
        [Result_1],
        [],
      ),
    'polyFlowUnstake' : IDL.Func([IDL.Text, IDL.Nat], [Result_1], []),
    'setJackpotThreshold' : IDL.Func([IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
