/**
 * NexusAI Mining Platform — Candid IDL Definitions
 *
 * Maps 1:1 to the Motoko canister interfaces.
 * Used by @dfinity/agent Actor.createActor() to generate typed JS clients.
 */

// ===================== ICP LEDGER (ICRC-1) =====================

export const icpLedgerIdlFactory = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const TransferError = IDL.Variant({
    BadFee:              IDL.Record({ expected_fee: IDL.Nat }),
    BadBurn:             IDL.Record({ min_burn_amount: IDL.Nat }),
    InsufficientFunds:   IDL.Record({ balance: IDL.Nat }),
    TooOld:              IDL.Null,
    CreatedInFuture:     IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate:           IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError:        IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: TransferError });
  const TransferArgs = IDL.Record({
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    to:              Account,
    amount:          IDL.Nat,
    fee:             IDL.Opt(IDL.Nat),
    memo:            IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });

  return IDL.Service({
    icrc1_balance_of: IDL.Func([Account], [IDL.Nat], ['query']),
    icrc1_transfer:   IDL.Func([TransferArgs], [TransferResult], []),
    icrc1_name:       IDL.Func([], [IDL.Text], ['query']),
    icrc1_symbol:     IDL.Func([], [IDL.Text], ['query']),
    icrc1_decimals:   IDL.Func([], [IDL.Nat8], ['query']),
    icrc1_fee:        IDL.Func([], [IDL.Nat], ['query']),
  });
};

// ===================== NEXUS AI LEDGER (ICRC-1 + mint) =====================

export const nexusLedgerIdlFactory = ({ IDL }) => {
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const TransferError = IDL.Variant({
    BadFee:              IDL.Record({ expected_fee: IDL.Nat }),
    BadBurn:             IDL.Record({ min_burn_amount: IDL.Nat }),
    InsufficientFunds:   IDL.Record({ balance: IDL.Nat }),
    TooOld:              IDL.Null,
    CreatedInFuture:     IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate:           IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError:        IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: TransferError });
  const TransferArgs = IDL.Record({
    from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
    to:              Account,
    amount:          IDL.Nat,
    fee:             IDL.Opt(IDL.Nat),
    memo:            IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });

  return IDL.Service({
    icrc1_balance_of: IDL.Func([Account], [IDL.Nat], ['query']),
    icrc1_transfer:   IDL.Func([TransferArgs], [TransferResult], []),
    icrc1_name:       IDL.Func([], [IDL.Text], ['query']),
    icrc1_symbol:     IDL.Func([], [IDL.Text], ['query']),
    icrc1_decimals:   IDL.Func([], [IDL.Nat8], ['query']),
    icrc1_fee:        IDL.Func([], [IDL.Nat], ['query']),
    icrc1_total_supply: IDL.Func([], [IDL.Nat], ['query']),
  });
};

// ===================== MCC (Mining Controller) =====================

export const mccIdlFactory = ({ IDL }) => {
  const MinerStatus = IDL.Variant({
    Active:    IDL.Null,
    Inactive:  IDL.Null,
    Suspended: IDL.Null,
  });

  const MiningTier = IDL.Variant({
    Low:    IDL.Null,
    Medium: IDL.Null,
    High:   IDL.Null,
  });

  const MinerRegistration = IDL.Record({
    minerCanisterId: IDL.Principal,
    ownerPrincipal:  IDL.Principal,
    registeredAt:    IDL.Int,
    status:          MinerStatus,
    totalRewards:    IDL.Nat,
    blocksFound:     IDL.Nat,
    currentStake:    IDL.Nat,
    miningTier:      MiningTier,
  });

  const MiningChallenge = IDL.Record({
    challengeId:  IDL.Text,
    previousHash: IDL.Text,
    seed:         IDL.Vec(IDL.Nat8),
    difficulty:   IDL.Nat,
    blockHeight:  IDL.Nat,
    issuedAt:     IDL.Nat64,
    expiresAt:    IDL.Nat64,
  });

  const ProofOfWork = IDL.Record({
    challengeId:   IDL.Text,
    nonce:         IDL.Nat,
    hash:          IDL.Text,
    minerCanister: IDL.Principal,
    computeTimeMs: IDL.Nat,
  });

  const BlockReward = IDL.Record({
    blockHeight:    IDL.Nat,
    reward:         IDL.Nat,
    minerCanister:  IDL.Principal,
    minerPrincipal: IDL.Principal,
    difficulty:     IDL.Nat,
    timestamp:      IDL.Int,
  });

  const NetworkStats = IDL.Record({
    totalMiners:              IDL.Nat,
    activeMiners:             IDL.Nat,
    totalBlocks:              IDL.Nat,
    currentDifficulty:        IDL.Nat,
    averageBlockTime:         IDL.Float64,
    totalNexusMinted:         IDL.Nat,
    currentBlockReward:       IDL.Nat,
    halvingCountdown:         IDL.Nat,
    networkHashRate:          IDL.Nat,
    nextDifficultyAdjustment: IDL.Nat,
    maxSupply:                IDL.Nat,
    minerCreationCostICP:     IDL.Nat,
    maxMinersPerUser:         IDL.Nat,
  });

  const PurchaseResult = IDL.Record({
    minerCanisterId: IDL.Principal,
    cyclesAllocated: IDL.Nat,
    paymentTxId:     IDL.Nat,
  });

  const TopUpResult = IDL.Record({
    minerCanisterId: IDL.Principal,
    icpReceived:     IDL.Nat,
    treasuryFee:     IDL.Nat,
    cyclePortion:    IDL.Nat,
    cyclesDeposited: IDL.Nat,
  });

  const Result_MinerReg = IDL.Variant({ ok: MinerRegistration, err: IDL.Text });
  const Result_Purchase  = IDL.Variant({ ok: PurchaseResult,   err: IDL.Text });
  const Result_TopUp     = IDL.Variant({ ok: TopUpResult,      err: IDL.Text });
  const Result_Challenge = IDL.Variant({ ok: MiningChallenge,  err: IDL.Text });
  const Result_Reward    = IDL.Variant({ ok: IDL.Opt(BlockReward), err: IDL.Text });
  const Result_Unit      = IDL.Variant({ ok: IDL.Null, err: IDL.Text });
  const Result_Nat       = IDL.Variant({ ok: IDL.Nat,  err: IDL.Text });

  const TicketStatus = IDL.Variant({ Open: IDL.Null, Resolved: IDL.Null });
  const SupportTicket = IDL.Record({
    id:            IDL.Text,
    owner:         IDL.Principal,
    subject:       IDL.Text,
    body:          IDL.Text,
    submittedAt:   IDL.Int,
    status:        TicketStatus,
    adminResponse: IDL.Opt(IDL.Text),
    respondedAt:   IDL.Opt(IDL.Int),
  });
  const PurchaseQuote = IDL.Record({
    icpE8s:        IDL.Nat,
    tier:          IDL.Text,
    usdApprox:     IDL.Text,
    foundersSlots: IDL.Nat,
    xdrPermyriad:  IDL.Nat64,
  });
  const Result_Quote   = IDL.Variant({ ok: PurchaseQuote,          err: IDL.Text });
  const Result_Tickets = IDL.Variant({ ok: IDL.Vec(SupportTicket), err: IDL.Text });

  return IDL.Service({
    // Purchase
    purchaseMiner:        IDL.Func([IDL.Nat], [Result_Purchase], []),
    getPurchaseQuote:     IDL.Func([], [Result_Quote], ['query']),
    refreshXdrRate:       IDL.Func([], [IDL.Variant({ ok: IDL.Nat64, err: IDL.Text })], []),

    // Support tickets
    submitTicket:         IDL.Func([IDL.Text, IDL.Text], [Result_Nat], []),
    getMyTickets:         IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
    adminGetAllTickets:   IDL.Func([IDL.Opt(TicketStatus)], [Result_Tickets], []),
    adminRespondTicket:   IDL.Func([IDL.Text, IDL.Text], [Result_Unit], []),

    // Cycle top-up (2% fee deducted, rest → cycles via CMC)
    topUpMiner:           IDL.Func([IDL.Nat, IDL.Principal, IDL.Nat], [Result_TopUp], []),

    // Registry
    registerMiner:        IDL.Func([IDL.Principal], [Result_MinerReg], []),
    getMinersByOwner:     IDL.Func([IDL.Principal], [IDL.Vec(MinerRegistration)], ['query']),
    getMinerInfo:         IDL.Func([IDL.Principal], [IDL.Opt(MinerRegistration)], ['query']),
    getMinerCount:        IDL.Func([IDL.Principal], [IDL.Nat], ['query']),

    // Mining
    requestChallenge:     IDL.Func([IDL.Principal], [Result_Challenge], []),
    submitProof:          IDL.Func([ProofOfWork], [Result_Reward], []),

    // Stats
    getNetworkStats:      IDL.Func([], [NetworkStats], ['query']),
    getRecentBlocks:      IDL.Func([IDL.Nat], [IDL.Vec(BlockReward)], ['query']),
    getMCCBalance:        IDL.Func([], [IDL.Nat], []),
    getMCCCycles:         IDL.Func([], [IDL.Nat], ['query']),

    // Admin
    setMinerWasm:         IDL.Func([IDL.Vec(IDL.Nat8)], [Result_Unit], []),
    getMCCPrincipal:      IDL.Func([], [IDL.Principal], ['query']),
    suspendMiner:         IDL.Func([IDL.Principal], [Result_Unit], []),
    setDifficulty:        IDL.Func([IDL.Nat], [Result_Unit], []),
    adminCreateMiner:     IDL.Func([IDL.Principal], [Result_Purchase], []),
  });
};

// Placeholder — update after deployment
export const MCC_CANISTER_ID = 'gjaco-ryaaa-aaaar-qb4hq-cai';

// ===================== MINER TEMPLATE =====================

export const minerTemplateIdlFactory = ({ IDL }) => {
  const MinerStatus = IDL.Variant({
    Active:    IDL.Null,
    Paused:    IDL.Null,
    Suspended: IDL.Null,
    LowCycles: IDL.Null,
  });

  const ChallengeRecord = IDL.Record({
    challengeId:  IDL.Text,
    difficulty:   IDL.Nat,
    receivedAt:   IDL.Int,
    solved:       IDL.Bool,
    solutionHash: IDL.Opt(IDL.Text),
    nonce:        IDL.Opt(IDL.Nat),
    reward:       IDL.Nat,
    solvedAt:     IDL.Opt(IDL.Int),
  });

  const WalletTransaction = IDL.Record({
    tokenLedger:  IDL.Principal,
    direction:    IDL.Variant({ Deposit: IDL.Null, Withdrawal: IDL.Null }),
    amount:       IDL.Nat,
    counterparty: IDL.Principal,
    timestamp:    IDL.Int,
    txId:         IDL.Opt(IDL.Nat),
    memo:         IDL.Opt(IDL.Text),
  });

  const MinerStats = IDL.Record({
    canisterId:      IDL.Principal,
    owner:           IDL.Principal,
    status:          MinerStatus,
    totalChallenges: IDL.Nat,
    totalSolved:     IDL.Nat,
    totalRewards:    IDL.Nat,
    cycleBalance:    IDL.Nat,
    createdAt:       IDL.Int,
    lastActivityAt:  IDL.Int,
    icpBalance:      IDL.Nat,
    nexusBalance:    IDL.Nat,
  });

  const Result_Unit = IDL.Variant({ ok: IDL.Null, err: IDL.Text });
  const Result_Nat  = IDL.Variant({ ok: IDL.Nat,  err: IDL.Text });

  return IDL.Service({
    // Wallet — ICP
    getICPBalance:    IDL.Func([], [IDL.Nat], []),
    withdrawICP:      IDL.Func([IDL.Principal, IDL.Nat], [Result_Nat], []),

    // Wallet — NEXUS
    getNexusBalance:  IDL.Func([], [IDL.Nat], []),
    withdrawNexus:    IDL.Func([IDL.Principal, IDL.Nat], [Result_Nat], []),

    // Wallet — history
    getWalletHistory: IDL.Func([IDL.Nat], [IDL.Vec(WalletTransaction)], ['query']),

    // Mining
    receiveChallenge:    IDL.Func([IDL.Text, IDL.Nat], [Result_Unit], []),
    recordSolution:      IDL.Func([IDL.Text, IDL.Text, IDL.Nat, IDL.Nat], [Result_Unit], []),
    getChallengeHistory: IDL.Func([IDL.Nat], [IDL.Vec(ChallengeRecord)], ['query']),

    // Status
    getStats:         IDL.Func([], [MinerStats], []),
    getStatus:        IDL.Func([], [MinerStatus], ['query']),
    getCycleBalance:  IDL.Func([], [IDL.Nat], ['query']),
    getOwner:         IDL.Func([], [IDL.Principal], ['query']),
    getCanisterId:    IDL.Func([], [IDL.Principal], ['query']),
    isHealthy:        IDL.Func([], [IDL.Bool], ['query']),

    // Controls
    pause:              IDL.Func([], [Result_Unit], []),
    resume:             IDL.Func([], [Result_Unit], []),
    transferOwnership:  IDL.Func([IDL.Principal], [Result_Unit], []),
    acceptCycles:       IDL.Func([], [IDL.Nat], []),
  });
};
