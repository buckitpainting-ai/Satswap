export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const LaunchType = IDL.Variant({
    'ICToken' : IDL.Null,
    'BitcoinRune' : IDL.Null,
    'NFTCollection' : IDL.Null,
    'CrossChainToken' : IDL.Null,
  });
  const PaymentToken = IDL.Variant({
    'POLY' : IDL.Null,
    'ckBTC' : IDL.Null,
    'ckETH' : IDL.Null,
    'ckSOL' : IDL.Null,
    'ckUSDC' : IDL.Null,
  });
  const LaunchedProject = IDL.Record({
    'id' : IDL.Nat,
    'feeAmount' : IDL.Nat,
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'canisterIds' : IDL.Vec(IDL.Principal),
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'totalSupply' : IDL.Opt(IDL.Nat),
    'isActive' : IDL.Bool,
    'presaleEndTime' : IDL.Opt(IDL.Int),
    'isInstantLaunch' : IDL.Bool,
    'marketplaceListingId' : IDL.Opt(IDL.Text),
    'liquidityAmount' : IDL.Nat,
    'publicLaunchTime' : IDL.Opt(IDL.Int),
    'hasWhitelist' : IDL.Bool,
    'launchType' : LaunchType,
    'paymentToken' : PaymentToken,
    'presaleActive' : IDL.Bool,
    'symbol' : IDL.Text,
    'zenswapPairId' : IDL.Opt(IDL.Text),
    'launchTimestamp' : IDL.Int,
  });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Principal),
    'err' : IDL.Text,
  });
  const BitcoinRuneParams = IDL.Record({
    'presaleDuration' : IDL.Opt(IDL.Nat),
    'premine' : IDL.Nat,
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'divisibility' : IDL.Nat,
    'totalSupply' : IDL.Nat,
    'publicLaunchDelay' : IDL.Opt(IDL.Nat),
    'hasWhitelist' : IDL.Bool,
    'paymentToken' : PaymentToken,
    'symbol' : IDL.Text,
  });
  const Result_1 = IDL.Variant({ 'ok' : LaunchedProject, 'err' : IDL.Text });
  const CrossChainLaunchParams = IDL.Record({
    'presaleDuration' : IDL.Opt(IDL.Nat),
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'totalSupply' : IDL.Nat,
    'hasWhitelist' : IDL.Bool,
    'chains' : IDL.Vec(IDL.Text),
    'paymentToken' : PaymentToken,
    'symbol' : IDL.Text,
  });
  const TokenLaunchParams = IDL.Record({
    'presaleDuration' : IDL.Opt(IDL.Nat),
    'decimals' : IDL.Nat,
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'totalSupply' : IDL.Nat,
    'publicLaunchDelay' : IDL.Opt(IDL.Nat),
    'hasWhitelist' : IDL.Bool,
    'paymentToken' : PaymentToken,
    'symbol' : IDL.Text,
  });
  const NFTLaunchParams = IDL.Record({
    'files' : IDL.Vec(IDL.Text),
    'presaleDuration' : IDL.Opt(IDL.Nat),
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'maxWhitelistMint' : IDL.Opt(IDL.Nat),
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'hasWhitelist' : IDL.Bool,
    'paymentToken' : PaymentToken,
    'maxSupply' : IDL.Nat,
    'symbol' : IDL.Text,
    'royaltyRate' : IDL.Nat,
  });
  return IDL.Service({
    'addToWhitelist' : IDL.Func(
        [IDL.Principal, IDL.Vec(IDL.Principal)],
        [Result],
        [],
      ),
    'calculateLaunchCost' : IDL.Func(
        [LaunchType, PaymentToken, IDL.Vec(IDL.Text)],
        [
          IDL.Record({
            'feeUSD' : IDL.Nat,
            'feeInTokens' : IDL.Nat,
            'savings' : IDL.Nat,
          }),
        ],
        [],
      ),
    'getLaunchStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'activeProjects' : IDL.Nat,
            'totalProjects' : IDL.Nat,
            'totalRevenue' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getLaunchedProjects' : IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
    'getProjectById' : IDL.Func(
        [IDL.Principal],
        [IDL.Opt(LaunchedProject)],
        ['query'],
      ),
    'getProjectsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'getWhitelist' : IDL.Func([IDL.Principal], [Result_2], ['query']),
    'isWhitelisted' : IDL.Func(
        [IDL.Principal, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
    'launchBitcoinRune' : IDL.Func([BitcoinRuneParams], [Result_1], []),
    'launchCrossChainToken' : IDL.Func(
        [CrossChainLaunchParams],
        [Result_1],
        [],
      ),
    'launchICToken' : IDL.Func([TokenLaunchParams], [Result_1], []),
    'launchNFTCollection' : IDL.Func([NFTLaunchParams], [Result_1], []),
    'removeFromWhitelist' : IDL.Func(
        [IDL.Principal, IDL.Vec(IDL.Principal)],
        [Result],
        [],
      ),
    'togglePresale' : IDL.Func([IDL.Principal, IDL.Bool], [Result], []),
    'updateDemandMetrics' : IDL.Func([], [IDL.Float64], []),
  });
};
export const init = ({ IDL }) => { return []; };
