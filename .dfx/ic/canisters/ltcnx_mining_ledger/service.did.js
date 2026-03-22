export const idlFactory = ({ IDL }) => {
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Result_5 = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const LightningInvoice = IDL.Record({
    'mining_bonus' : IDL.Float64,
    'payment_hash' : IDL.Vec(IDL.Nat8),
    'description' : IDL.Opt(IDL.Text),
    'payment_request' : IDL.Text,
    'amount_msat' : IDL.Nat64,
    'expiry' : IDL.Nat64,
  });
  const Result_4 = IDL.Variant({ 'ok' : LightningInvoice, 'err' : IDL.Text });
  const WalletType = IDL.Variant({
    'WalletConnect' : IDL.Null,
    'InternetIdentity' : IDL.Null,
    'UniversalWallet' : IDL.Null,
    'BitfinityWallet' : IDL.Null,
    'LightningWallet' : IDL.Null,
    'StoicWallet' : IDL.Null,
    'MetaMaskBridge' : IDL.Null,
    'PlugWallet' : IDL.Null,
  });
  const Achievement = IDL.Variant({
    'CrossChainPioneer' : IDL.Null,
    'LightningEnthusiast' : IDL.Null,
    'GenesisMinor' : IDL.Null,
    'WhaleInvestor' : IDL.Null,
    'MarathonMiner' : IDL.Null,
    'ThousandBlocks' : IDL.Null,
    'ReferralMaster' : IDL.Null,
    'LightningMaster' : IDL.Null,
    'PoolFounder' : IDL.Null,
    'GenesisElite' : IDL.Null,
    'HundredBlocks' : IDL.Null,
    'LightningPioneer' : IDL.Null,
    'EnergyEfficient' : IDL.Null,
    'LightningPowerhouse' : IDL.Null,
    'FirstBlock' : IDL.Null,
    'SegWitAdopter' : IDL.Null,
  });
  const GenesisLicense = IDL.Record({
    'referralUsed' : IDL.Opt(IDL.Text),
    'licensee' : IDL.Principal,
    'walletType' : WalletType,
    'isActive' : IDL.Bool,
    'lightningChannels' : IDL.Vec(IDL.Text),
    'achievements' : IDL.Vec(Achievement),
    'expirationTime' : IDL.Opt(IDL.Int),
    'licenseNumber' : IDL.Nat,
    'paymentTxHash' : IDL.Text,
    'activationTime' : IDL.Int,
    'lightningBoosts' : IDL.Nat,
  });
  const EnergySystem = IDL.Record({
    'lightningBonus' : IDL.Float64,
    'lastRegenTime' : IDL.Int,
    'regenRate' : IDL.Nat,
    'maxEnergy' : IDL.Nat,
    'currentEnergy' : IDL.Nat,
    'lastMiningTime' : IDL.Int,
  });
  const MiningStat = IDL.Record({
    'bestDifficulty' : IDL.Nat,
    'lightningPayments' : IDL.Nat,
    'totalHashSubmitted' : IDL.Nat,
    'totalRewards' : IDL.Nat,
    'lifetimeEarnings' : IDL.Nat,
    'segwitTransactions' : IDL.Nat,
    'averageHashrate' : IDL.Float64,
    'referralRewards' : IDL.Nat,
    'activeMiningTime' : IDL.Int,
    'achievementBonus' : IDL.Float64,
    'blocksFound' : IDL.Nat,
  });
  const MiningPower = IDL.Record({
    'lightningMultiplier' : IDL.Float64,
    'activityBonus' : IDL.Float64,
    'equipmentBonus' : IDL.Float64,
    'poolBonus' : IDL.Float64,
    'totalPower' : IDL.Float64,
    'basePower' : IDL.Float64,
    'achievementBonus' : IDL.Float64,
    'segwitBonus' : IDL.Float64,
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
  const LightningChannel = IDL.Record({
    'channel_id' : IDL.Text,
    'node_id' : IDL.Text,
    'mining_multiplier' : IDL.Float64,
    'is_active' : IDL.Bool,
    'capacity_sat' : IDL.Nat64,
    'remote_balance' : IDL.Nat64,
    'local_balance' : IDL.Nat64,
  });
  const Result_3 = IDL.Variant({ 'ok' : LightningChannel, 'err' : IDL.Text });
  const ChainType = IDL.Variant({
    'BSC' : IDL.Null,
    'ICP' : IDL.Null,
    'Base' : IDL.Null,
    'Ethereum' : IDL.Null,
    'Solana' : IDL.Null,
    'Lightning' : IDL.Null,
    'Bitcoin' : IDL.Null,
    'Dogecoin' : IDL.Null,
    'Litecoin' : IDL.Null,
    'Polygon' : IDL.Null,
    'Arbitrum' : IDL.Null,
  });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : GenesisLicense, 'err' : IDL.Text });
  const Result = IDL.Variant({
    'ok' : IDL.Record({
      'reward' : IDL.Nat,
      'lightningBonus' : IDL.Float64,
      'blockFound' : IDL.Bool,
    }),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'adminMintLTCNX' : IDL.Func([Account, IDL.Nat, IDL.Text], [Result_5], []),
    'createLightningMiningInvoice' : IDL.Func(
        [IDL.Nat, IDL.Opt(IDL.Text)],
        [Result_4],
        [],
      ),
    'getCurrentGenesisLightningFee' : IDL.Func([], [IDL.Nat], ['query']),
    'getGenesisLightningLicense' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(GenesisLicense)],
        [],
      ),
    'getGlobalLightningMiningInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'genesisMinerCount' : IDL.Nat,
            'currentDifficulty' : IDL.Nat,
            'totalBlocksMined' : IDL.Nat,
            'totalSupply' : IDL.Nat,
            'maxGenesisMiners' : IDL.Nat,
            'lightningChannelsActive' : IDL.Nat,
            'blockReward' : IDL.Nat,
            'genesisLicenseFee' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getLightningEnergySystem' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(EnergySystem)],
        [],
      ),
    'getLightningMinerStats' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(MiningStat)],
        [],
      ),
    'getLightningMiningPower' : IDL.Func(
        [IDL.Opt(IDL.Principal)],
        [IDL.Opt(MiningPower)],
        [],
      ),
    'getLightningTeslaBoostCost' : IDL.Func(
        [IDL.Principal],
        [IDL.Nat],
        ['query'],
      ),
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
    'openLightningMiningChannel' : IDL.Func(
        [IDL.Text, IDL.Nat],
        [Result_3],
        [],
      ),
    'purchaseLightningTeslaBoost' : IDL.Func([ChainType], [Result_2], []),
    'registerGenesisLightningMiner' : IDL.Func(
        [WalletType, IDL.Opt(IDL.Text)],
        [Result_1],
        [],
      ),
    'submitLightningMiningWork' : IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Nat, IDL.Opt(IDL.Text)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
