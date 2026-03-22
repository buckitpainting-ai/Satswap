export const idlFactory = ({ IDL }) => {
  const ChallengeRecord = IDL.Record({
    'reward' : IDL.Nat,
    'solvedAt' : IDL.Opt(IDL.Int),
    'solved' : IDL.Bool,
    'difficulty' : IDL.Nat,
    'challengeId' : IDL.Text,
    'receivedAt' : IDL.Int,
    'nonce' : IDL.Opt(IDL.Nat),
    'solutionHash' : IDL.Opt(IDL.Text),
  });
  const MinerStatus = IDL.Variant({
    'Paused' : IDL.Null,
    'Active' : IDL.Null,
    'Suspended' : IDL.Null,
    'LowCycles' : IDL.Null,
  });
  const MinerStats = IDL.Record({
    'status' : MinerStatus,
    'cycleBalance' : IDL.Nat,
    'owner' : IDL.Principal,
    'nexusBalance' : IDL.Nat,
    'createdAt' : IDL.Int,
    'totalRewards' : IDL.Nat,
    'icpBalance' : IDL.Nat,
    'totalChallenges' : IDL.Nat,
    'lastActivityAt' : IDL.Int,
    'totalSolved' : IDL.Nat,
    'canisterId' : IDL.Principal,
  });
  const WalletTransaction = IDL.Record({
    'direction' : IDL.Variant({
      'Deposit' : IDL.Null,
      'Withdrawal' : IDL.Null,
    }),
    'tokenLedger' : IDL.Principal,
    'memo' : IDL.Opt(IDL.Text),
    'txId' : IDL.Opt(IDL.Nat),
    'counterparty' : IDL.Principal,
    'timestamp' : IDL.Int,
    'amount' : IDL.Nat,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  return IDL.Service({
    'acceptCycles' : IDL.Func([], [IDL.Nat], []),
    'getCanisterId' : IDL.Func([], [IDL.Principal], []),
    'getChallengeHistory' : IDL.Func(
        [IDL.Nat],
        [IDL.Vec(ChallengeRecord)],
        ['query'],
      ),
    'getCycleBalance' : IDL.Func([], [IDL.Nat], ['query']),
    'getICPBalance' : IDL.Func([], [IDL.Nat], []),
    'getNexusBalance' : IDL.Func([], [IDL.Nat], []),
    'getOwner' : IDL.Func([], [IDL.Principal], ['query']),
    'getStats' : IDL.Func([], [MinerStats], []),
    'getStatus' : IDL.Func([], [MinerStatus], ['query']),
    'getWalletHistory' : IDL.Func(
        [IDL.Nat],
        [IDL.Vec(WalletTransaction)],
        ['query'],
      ),
    'init' : IDL.Func([IDL.Principal, IDL.Principal], [Result_1], []),
    'isHealthy' : IDL.Func([], [IDL.Bool], ['query']),
    'pause' : IDL.Func([], [Result_1], []),
    'receiveChallenge' : IDL.Func([IDL.Text, IDL.Nat], [Result_1], []),
    'recordSolution' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat, IDL.Nat],
        [Result_1],
        [],
      ),
    'resume' : IDL.Func([], [Result_1], []),
    'transferOwnership' : IDL.Func([IDL.Principal], [Result_1], []),
    'withdrawICP' : IDL.Func([IDL.Principal, IDL.Nat], [Result], []),
    'withdrawNexus' : IDL.Func([IDL.Principal, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
