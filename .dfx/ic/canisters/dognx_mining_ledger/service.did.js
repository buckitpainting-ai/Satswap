export const idlFactory = ({ IDL }) => {
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const EnergySystem = IDL.Record({
    'lastRegenTime' : IDL.Int,
    'regenRate' : IDL.Nat,
    'maxEnergy' : IDL.Nat,
    'currentEnergy' : IDL.Nat,
    'lastMiningTime' : IDL.Int,
  });
  const WalletType = IDL.Variant({
    'WalletConnect' : IDL.Null,
    'InternetIdentity' : IDL.Null,
    'UniversalWallet' : IDL.Null,
    'BitfinityWallet' : IDL.Null,
    'StoicWallet' : IDL.Null,
    'MetaMaskBridge' : IDL.Null,
    'PlugWallet' : IDL.Null,
  });
  const Achievement = IDL.Variant({
    'CrossChainPioneer' : IDL.Null,
    'TeslaEnthusiast' : IDL.Null,
    'GenesisMinor' : IDL.Null,
    'WhaleInvestor' : IDL.Null,
    'MarathonMiner' : IDL.Null,
    'ThousandBlocks' : IDL.Null,
    'ReferralMaster' : IDL.Null,
    'PoolFounder' : IDL.Null,
    'GenesisElite' : IDL.Null,
    'HundredBlocks' : IDL.Null,
    'EnergyEfficient' : IDL.Null,
    'TeslaPowerhouse' : IDL.Null,
    'FirstBlock' : IDL.Null,
  });
  const GenesisLicense = IDL.Record({
    'referralUsed' : IDL.Opt(IDL.Text),
    'licensee' : IDL.Principal,
    'walletType' : WalletType,
    'isActive' : IDL.Bool,
    'teslaBoosts' : IDL.Nat,
    'achievements' : IDL.Vec(Achievement),
    'expirationTime' : IDL.Opt(IDL.Int),
    'licenseNumber' : IDL.Nat,
    'paymentTxHash' : IDL.Text,
    'activationTime' : IDL.Int,
  });
  const MiningStat = IDL.Record({
    'bestDifficulty' : IDL.Nat,
    'totalHashSubmitted' : IDL.Nat,
    'totalRewards' : IDL.Nat,
    'lifetimeEarnings' : IDL.Nat,
    'averageHashrate' : IDL.Float64,
    'referralRewards' : IDL.Nat,
    'activeMiningTime' : IDL.Int,
    'achievementBonus' : IDL.Float64,
    'blocksFound' : IDL.Nat,
  });
  const MiningPower = IDL.Record({
    'teslaMultiplier' : IDL.Float64,
    'activityBonus' : IDL.Float64,
    'equipmentBonus' : IDL.Float64,
    'poolBonus' : IDL.Float64,
    'totalPower' : IDL.Float64,
    'basePower' : IDL.Float64,
    'achievementBonus' : IDL.Float64,
  });
  const Value = IDL.Variant({
    'Int' : IDL.Int,
    'Nat' : IDL.Nat,
    'Blob' : IDL.Vec(IDL.Nat8),
    'Text' : IDL.Text,
  });
  const TransferArgs = IDL.Record({
    'to' : Account,
    'fee' : IDL.Opt(IDL.Nat),
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
    'amount' : IDL.Nat,
  });
  const TransferError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'TemporarilyUnavailable' : IDL.Null,
    'BadBurn' : IDL.Record({ 'min_burn_amount' : IDL.Nat }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'BadFee' : IDL.Record({ 'expected_fee' : IDL.Nat }),
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'TooOld' : IDL.Null,
    'InsufficientFunds' : IDL.Record({ 'balance' : IDL.Nat }),
  });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : TransferError });
  const ChainType = IDL.Variant({
    'BSC' : IDL.Null,
    'ICP' : IDL.Null,
    'Base' : IDL.Null,
    'Ethereum' : IDL.Null,
    'Solana' : IDL.Null,
    'Bitcoin' : IDL.Null,
    'Dogecoin' : IDL.Null,
    'Polygon' : IDL.Null,
    'Arbitrum' : IDL.Null,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : GenesisLicense, 'err' : IDL.Text });
  const Result = IDL.Variant({
    'ok' : IDL.Record({ 'reward' : IDL.Nat, 'blockFound' : IDL.Bool }),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'adminMintDOGNX' : IDL.Func([Account, IDL.Nat, IDL.Text], [Result_3], []),
    'getCurrentGenesisFee' : IDL.Func([], [IDL.Nat], ['query']),
    'getEnergySystem' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(EnergySystem)],
        [],
      ),
    'getGenesisLicense' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(GenesisLicense)],
        [],
      ),
    'getGlobalMiningInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'genesisMinerCount' : IDL.Nat,
            'currentDifficulty' : IDL.Nat,
            'totalBlocksMined' : IDL.Nat,
            'totalSupply' : IDL.Nat,
            'blockReward' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getMinerStats' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(MiningStat)],
        [],
      ),
    'getMiningPower' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(MiningPower)],
        [],
      ),
    'getTeslaBoostCost' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'icrc1_balance_of' : IDL.Func([Account], [IDL.Nat], ['query']),
    'icrc1_decimals' : IDL.Func([], [IDL.Nat8], ['query']),
    'icrc1_fee' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc1_metadata' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, Value))],
        ['query'],
      ),
    'icrc1_name' : IDL.Func([], [IDL.Text], ['query']),
    'icrc1_symbol' : IDL.Func([], [IDL.Text], ['query']),
    'icrc1_total_supply' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc1_transfer' : IDL.Func([TransferArgs], [TransferResult], []),
    'purchaseTeslaBoost' : IDL.Func([ChainType], [Result_2], []),
    'registerGenesisMiner' : IDL.Func(
        [WalletType, IDL.Opt(IDL.Text)],
        [Result_1],
        [],
      ),
    'submitMiningWork' : IDL.Func([IDL.Nat, IDL.Text, IDL.Nat], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
