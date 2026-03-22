export const idlFactory = ({ IDL }) => {
  const Result_2 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const PurchaseResult = IDL.Record({
    'cyclesAllocated' : IDL.Nat,
    'minerCanisterId' : IDL.Principal,
    'paymentTxId' : IDL.Nat,
  });
  const Result_7 = IDL.Variant({ 'ok' : PurchaseResult, 'err' : IDL.Text });
  const TicketStatus = IDL.Variant({
    'Open' : IDL.Null,
    'Resolved' : IDL.Null,
  });
  const SupportTicket = IDL.Record({
    'id' : IDL.Text,
    'status' : TicketStatus,
    'subject' : IDL.Text,
    'owner' : IDL.Principal,
    'body' : IDL.Text,
    'submittedAt' : IDL.Int,
    'respondedAt' : IDL.Opt(IDL.Int),
    'adminResponse' : IDL.Opt(IDL.Text),
  });
  const Result_10 = IDL.Variant({
    'ok' : IDL.Vec(SupportTicket),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_9 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const MinerStatus = IDL.Variant({
    'Inactive' : IDL.Null,
    'Active' : IDL.Null,
    'Suspended' : IDL.Null,
  });
  const MiningTier = IDL.Variant({
    'Low' : IDL.Null,
    'High' : IDL.Null,
    'Medium' : IDL.Null,
  });
  const MinerRegistration = IDL.Record({
    'status' : MinerStatus,
    'ownerPrincipal' : IDL.Principal,
    'totalRewards' : IDL.Nat,
    'minerCanisterId' : IDL.Principal,
    'miningTier' : MiningTier,
    'currentStake' : IDL.Nat,
    'registeredAt' : IDL.Int,
    'blocksFound' : IDL.Nat,
  });
  const NetworkStats = IDL.Record({
    'totalMiners' : IDL.Nat,
    'currentDifficulty' : IDL.Nat,
    'currentBlockReward' : IDL.Nat,
    'minerCreationCostICP' : IDL.Nat,
    'nextDifficultyAdjustment' : IDL.Nat,
    'halvingCountdown' : IDL.Nat,
    'totalBlocks' : IDL.Nat,
    'maxMinersPerUser' : IDL.Nat,
    'networkHashRate' : IDL.Nat,
    'averageBlockTime' : IDL.Float64,
    'totalNexusMinted' : IDL.Nat,
    'activeMiners' : IDL.Nat,
    'maxSupply' : IDL.Nat,
  });
  const PurchaseQuote = IDL.Record({
    'usdApprox' : IDL.Text,
    'icpE8s' : IDL.Nat,
    'tier' : IDL.Text,
    'xdrPermyriad' : IDL.Nat64,
    'foundersSlots' : IDL.Nat,
  });
  const Result_8 = IDL.Variant({ 'ok' : PurchaseQuote, 'err' : IDL.Text });
  const BlockReward = IDL.Record({
    'reward' : IDL.Nat,
    'difficulty' : IDL.Nat,
    'minerCanister' : IDL.Principal,
    'blockHeight' : IDL.Nat,
    'timestamp' : IDL.Int,
    'minerPrincipal' : IDL.Principal,
  });
  const Result_6 = IDL.Variant({ 'ok' : IDL.Nat64, 'err' : IDL.Text });
  const Result_5 = IDL.Variant({ 'ok' : MinerRegistration, 'err' : IDL.Text });
  const MiningChallenge = IDL.Record({
    'expiresAt' : IDL.Nat64,
    'difficulty' : IDL.Nat,
    'seed' : IDL.Vec(IDL.Nat8),
    'challengeId' : IDL.Text,
    'blockHeight' : IDL.Nat,
    'issuedAt' : IDL.Nat64,
    'previousHash' : IDL.Text,
  });
  const Result_4 = IDL.Variant({ 'ok' : MiningChallenge, 'err' : IDL.Text });
  const ProofOfWork = IDL.Record({
    'hash' : IDL.Text,
    'minerCanister' : IDL.Principal,
    'computeTimeMs' : IDL.Nat,
    'challengeId' : IDL.Text,
    'nonce' : IDL.Nat,
  });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Opt(BlockReward),
    'err' : IDL.Text,
  });
  const TopUpResult = IDL.Record({
    'cyclesDeposited' : IDL.Nat,
    'icpReceived' : IDL.Nat,
    'treasuryFee' : IDL.Nat,
    'minerCanisterId' : IDL.Principal,
    'cyclePortion' : IDL.Nat,
  });
  const Result = IDL.Variant({ 'ok' : TopUpResult, 'err' : IDL.Text });
  return IDL.Service({
    'adminAddController' : IDL.Func([IDL.Principal], [Result_2], []),
    'adminCreateMiner' : IDL.Func([IDL.Principal], [Result_7], []),
    'adminGetAllTickets' : IDL.Func([IDL.Opt(TicketStatus)], [Result_10], []),
    'adminInstallWasm' : IDL.Func(
        [IDL.Principal, IDL.Principal],
        [Result_2],
        [],
      ),
    'adminRespondTicket' : IDL.Func([IDL.Text, IDL.Text], [Result_1], []),
    'adminTransferICP' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result_9],
        [],
      ),
    'getMCCBalance' : IDL.Func([], [IDL.Nat], []),
    'getMCCCycles' : IDL.Func([], [IDL.Nat], ['query']),
    'getMCCPrincipal' : IDL.Func([], [IDL.Principal], ['query']),
    'getMinerCount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getMinerInfo' : IDL.Func(
        [IDL.Principal],
        [IDL.Opt(MinerRegistration)],
        ['query'],
      ),
    'getMinersByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(MinerRegistration)],
        ['query'],
      ),
    'getMyTickets' : IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
    'getNetworkStats' : IDL.Func([], [NetworkStats], ['query']),
    'getPurchaseQuote' : IDL.Func([], [Result_8], ['query']),
    'getRecentBlocks' : IDL.Func([IDL.Nat], [IDL.Vec(BlockReward)], ['query']),
    'purchaseMiner' : IDL.Func([IDL.Nat], [Result_7], []),
    'refreshXdrRate' : IDL.Func([], [Result_6], []),
    'registerMiner' : IDL.Func([IDL.Principal], [Result_5], []),
    'requestChallenge' : IDL.Func([IDL.Principal], [Result_4], []),
    'setDifficulty' : IDL.Func([IDL.Nat], [Result_1], []),
    'setMinerWasm' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result_1], []),
    'submitProof' : IDL.Func([ProofOfWork], [Result_3], []),
    'submitTicket' : IDL.Func([IDL.Text, IDL.Text], [Result_2], []),
    'suspendMiner' : IDL.Func([IDL.Principal], [Result_1], []),
    'topUpMiner' : IDL.Func([IDL.Nat, IDL.Principal, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
