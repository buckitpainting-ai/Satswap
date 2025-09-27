export const idlFactory = ({ IDL }) => {
  const Result_3 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Vec(IDL.Text), 'err' : IDL.Text });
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
    'calculateRewards' : IDL.Func([], [Result_3], []),
    'emergencyPause' : IDL.Func([], [Result_2], []),
    'getPlatformRevenue' : IDL.Func([], [Result], []),
    'getPlatformStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'platformAge' : IDL.Int,
            'totalRewardsDistributed' : IDL.Nat,
            'totalValueLocked' : IDL.Nat,
            'totalUsers' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getSupportedTokens' : IDL.Func([], [Result_1], []),
    'getUserPositions' : IDL.Func([], [IDL.Vec(StakingPosition)], ['query']),
    'stakeToken' : IDL.Func([IDL.Text, IDL.Nat, StakingTier], [Result], []),
    'unstakeToken' : IDL.Func([IDL.Text, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
