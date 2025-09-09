export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Record({ 'polyReceived' : IDL.Nat, 'message' : IDL.Text }),
    'err' : IDL.Text,
  });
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
  const Result_5 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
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
    'targetAmount' : IDL.Nat,
    'raisedAmount' : IDL.Nat,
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
  const Result_4 = IDL.Variant({
    'ok' : IDL.Record({ 'message' : IDL.Text, 'expectedPoly' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_3 = IDL.Variant({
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
  const Result_2 = IDL.Variant({ 'ok' : LaunchedProject, 'err' : IDL.Text });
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
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'addToWhitelist' : IDL.Func(
        [IDL.Principal, IDL.Vec(IDL.Principal)],
        [Result_1],
        [],
      ),
    'buyPolyForLaunches' : IDL.Func([IDL.Principal, IDL.Nat], [Result_6], []),
    'buyPolyForPremiumLaunches' : IDL.Func(
        [IDL.Principal, IDL.Nat],
        [Result_6],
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
    'distributeProfits' : IDL.Func([], [Result_5], []),
    'getAllProjects' : IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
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
    'getEstimatedLaunchCost' : IDL.Func(
        [LaunchType, PaymentToken],
        [IDL.Nat],
        [],
      ),
    'getLaunchStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'activeProjects' : IDL.Nat,
            'profitsReserve' : IDL.Nat,
            'totalProjects' : IDL.Nat,
            'totalRevenue' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getLaunchedProjects' : IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
    'getPolyQuoteForLaunch' : IDL.Func(
        [IDL.Principal, IDL.Nat],
        [Result_4],
        [],
      ),
    'getProjectById' : IDL.Func(
        [IDL.Principal],
        [IDL.Opt(LaunchedProject)],
        ['query'],
      ),
    'getProjectByNumericId' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(LaunchedProject)],
        ['query'],
      ),
    'getProjectsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'getProjectsByType' : IDL.Func(
        [LaunchType],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'getRevenueStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'revenueShareRate' : IDL.Nat,
            'profitsReserve' : IDL.Nat,
            'totalRevenue' : IDL.Nat,
            'totalProfitsDistributed' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'activeProjects' : IDL.Nat,
            'averageRaise' : IDL.Nat,
            'totalProjects' : IDL.Nat,
            'totalRaised' : IDL.Nat,
            'monthlyGrowth' : IDL.Float64,
            'successfulProjects' : IDL.Nat,
            'zenswapIntegrations' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getTrendingProjects' : IDL.Func(
        [IDL.Nat],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'getWhitelist' : IDL.Func([IDL.Principal], [Result_3], ['query']),
    'isWhitelisted' : IDL.Func(
        [IDL.Principal, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
    'launchBitcoinRune' : IDL.Func([BitcoinRuneParams], [Result_2], []),
    'launchCrossChainToken' : IDL.Func(
        [CrossChainLaunchParams],
        [Result_2],
        [],
      ),
    'launchICToken' : IDL.Func([TokenLaunchParams], [Result_2], []),
    'launchNFTCollection' : IDL.Func([NFTLaunchParams], [Result_2], []),
    'registerZenSwapIntegration' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'removeFromWhitelist' : IDL.Func(
        [IDL.Principal, IDL.Vec(IDL.Principal)],
        [Result_1],
        [],
      ),
    'searchProjects' : IDL.Func(
        [IDL.Text, IDL.Nat],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'setCustomPricing' : IDL.Func([LaunchType, IDL.Nat], [Result], []),
    'togglePresale' : IDL.Func([IDL.Principal, IDL.Bool], [Result_1], []),
    'updateDemandMetrics' : IDL.Func([], [IDL.Float64], []),
    'updateProjectStatus' : IDL.Func(
        [IDL.Nat, IDL.Bool, IDL.Opt(IDL.Nat)],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
