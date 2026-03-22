export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_5 = IDL.Variant({
    'ok' : IDL.Tuple(IDL.Text, IDL.Text),
    'err' : IDL.Text,
  });
  const Result_6 = IDL.Variant({
    'ok' : IDL.Tuple(IDL.Text, IDL.Text, IDL.Text, IDL.Text),
    'err' : IDL.Text,
  });
  const PaymentToken = IDL.Variant({
    'POLY' : IDL.Null,
    'ckBTC' : IDL.Null,
    'ckETH' : IDL.Null,
    'ckSOL' : IDL.Null,
    'ckUSDC' : IDL.Null,
  });
  const BitcoinRuneParams = IDL.Record({
    'presaleDuration' : IDL.Opt(IDL.Nat),
    'premine' : IDL.Nat,
    'owner' : IDL.Principal,
    'name' : IDL.Text,
    'whitelistAddresses' : IDL.Vec(IDL.Principal),
    'divisibility' : IDL.Nat,
    'totalSupply' : IDL.Nat,
    'premineAddress' : IDL.Opt(IDL.Text),
    'publicLaunchDelay' : IDL.Opt(IDL.Nat),
    'hasWhitelist' : IDL.Bool,
    'paymentToken' : PaymentToken,
    'symbol' : IDL.Text,
  });
  const InscriptionContent = IDL.Record({
    'content' : IDL.Vec(IDL.Nat8),
    'contentType' : IDL.Text,
  });
  const LaunchType = IDL.Variant({
    'ICToken' : IDL.Null,
    'BitcoinRune' : IDL.Null,
    'NFTCollection' : IDL.Null,
    'CrossChainToken' : IDL.Null,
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
  const Result_3 = IDL.Variant({ 'ok' : LaunchedProject, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const FairLaunchPayCurrency = IDL.Variant({
    'ICP' : IDL.Null,
    'ckBTC' : IDL.Null,
    'ckETH' : IDL.Null,
    'ckSOL' : IDL.Null,
  });
  const FairLaunchTokenType = IDL.Variant({
    'SolanaSPL' : IDL.Null,
    'ICRC' : IDL.Null,
    'BRC20' : IDL.Null,
    'BitcoinRune' : IDL.Null,
    'Alkane' : IDL.Null,
    'ERC20' : IDL.Null,
  });
  const FairLaunchParams = IDL.Record({
    'targetAmountE8s' : IDL.Nat,
    'basePriceE8s' : IDL.Nat,
    'name' : IDL.Text,
    'btcDivisibility' : IDL.Opt(IDL.Nat),
    'description' : IDL.Text,
    'payCurrency' : FairLaunchPayCurrency,
    'tokenDecimals' : IDL.Nat8,
    'totalSupply' : IDL.Nat,
    'imageUrl' : IDL.Text,
    'premineAddress' : IDL.Opt(IDL.Text),
    'tokenType' : FairLaunchTokenType,
    'symbol' : IDL.Text,
    'solMintAuthority' : IDL.Opt(IDL.Text),
  });
  const BuyerPosition = IDL.Record({
    'tokensHeld' : IDL.Nat,
    'totalCostE8s' : IDL.Nat,
  });
  const FairLaunchPool = IDL.Record({
    'id' : IDL.Nat,
    'creator' : IDL.Principal,
    'targetAmountE8s' : IDL.Nat,
    'basePriceE8s' : IDL.Nat,
    'name' : IDL.Text,
    'createdAt' : IDL.Int,
    'tokensSold' : IDL.Nat,
    'graduatedInfo' : IDL.Opt(IDL.Text),
    'btcDivisibility' : IDL.Opt(IDL.Nat),
    'description' : IDL.Text,
    'payCurrency' : IDL.Opt(FairLaunchPayCurrency),
    'tokenDecimals' : IDL.Opt(IDL.Nat8),
    'totalSupply' : IDL.Nat,
    'isActive' : IDL.Bool,
    'imageUrl' : IDL.Text,
    'premineAddress' : IDL.Opt(IDL.Text),
    'isGraduated' : IDL.Bool,
    'raisedAmountE8s' : IDL.Nat,
    'tokenType' : IDL.Opt(FairLaunchTokenType),
    'symbol' : IDL.Text,
    'solMintAuthority' : IDL.Opt(IDL.Text),
  });
  const PendingEtching = IDL.Record({
    'xOnlyKey' : IDL.Vec(IDL.Nat8),
    'p2trScript' : IDL.Vec(IDL.Nat8),
    'createdAt' : IDL.Int,
    'p2trAddress' : IDL.Text,
    'pendingId' : IDL.Nat,
    'btcNetwork' : IDL.Text,
    'premineScript' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'runeCanisterId' : IDL.Principal,
    'keyName' : IDL.Text,
    'params' : BitcoinRuneParams,
  });
  const InscriptionPhase = IDL.Variant({
    'awaitingFunding' : IDL.Record({}),
    'awaitingReveal' : IDL.Record({ 'commitTxid' : IDL.Vec(IDL.Nat8) }),
    'awaitingEtch' : IDL.Record({ 'revealTxid' : IDL.Vec(IDL.Nat8) }),
  });
  const PendingInscription = IDL.Record({
    'etchKeyX' : IDL.Vec(IDL.Nat8),
    'commitAddress' : IDL.Text,
    'inscriptionContent' : InscriptionContent,
    'etchAddress' : IDL.Text,
    'createdAt' : IDL.Int,
    'etchP2trScript' : IDL.Vec(IDL.Nat8),
    'btcNetwork' : IDL.Text,
    'controlBlock' : IDL.Vec(IDL.Nat8),
    'runeCanisterId' : IDL.Principal,
    'keyName' : IDL.Text,
    'inscriptionScript' : IDL.Vec(IDL.Nat8),
    'phase' : InscriptionPhase,
    'commitP2trScript' : IDL.Vec(IDL.Nat8),
    'inscriptionId' : IDL.Nat,
    'params' : BitcoinRuneParams,
    'inscriptionKeyX' : IDL.Vec(IDL.Nat8),
  });
  const Result_4 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Principal),
    'err' : IDL.Text,
  });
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
        [Result_1],
        [],
      ),
    'adminBuildEtchForConfirmedReveal' : IDL.Func(
        [IDL.Vec(IDL.Nat8), IDL.Nat64, IDL.Nat64, IDL.Nat64],
        [Result_5],
        [],
      ),
    'adminCancelAllPendingInscriptions' : IDL.Func([], [IDL.Text], []),
    'adminCancelPendingInscription' : IDL.Func([IDL.Nat], [Result_1], []),
    'adminFindBtcAddressOwner' : IDL.Func([IDL.Text], [IDL.Text], []),
    'adminFindBtcAddressOwnerFast' : IDL.Func([IDL.Text], [IDL.Text], []),
    'adminForceEtch' : IDL.Func(
        [IDL.Nat, IDL.Vec(IDL.Nat8), IDL.Nat32, IDL.Nat64],
        [Result_1],
        [],
      ),
    'adminForceReveal' : IDL.Func(
        [IDL.Nat, IDL.Vec(IDL.Nat8), IDL.Nat32, IDL.Nat64],
        [Result_1],
        [],
      ),
    'adminGetEtchAddressForKey' : IDL.Func([IDL.Text], [Result_1], []),
    'adminGetRevealAndEtchHex' : IDL.Func(
        [IDL.Vec(IDL.Nat8), IDL.Vec(IDL.Nat8), IDL.Nat32, IDL.Nat64],
        [Result_6],
        [],
      ),
    'adminGetRevealAndEtchHexWithFee' : IDL.Func(
        [
          IDL.Vec(IDL.Nat8),
          IDL.Vec(IDL.Nat8),
          IDL.Nat32,
          IDL.Nat64,
          IDL.Vec(IDL.Nat8),
          IDL.Nat32,
          IDL.Nat64,
          IDL.Nat64,
        ],
        [Result_6],
        [],
      ),
    'adminInscribeAndEtch' : IDL.Func(
        [BitcoinRuneParams, InscriptionContent],
        [Result_1],
        [],
      ),
    'adminInscribeAndEtchWithUtxo' : IDL.Func(
        [
          BitcoinRuneParams,
          InscriptionContent,
          IDL.Vec(IDL.Nat8),
          IDL.Nat32,
          IDL.Nat64,
        ],
        [Result_1],
        [],
      ),
    'adminLaunchBitcoinRune' : IDL.Func([BitcoinRuneParams], [Result_3], []),
    'adminProbeKey' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result_1], []),
    'adminSendInscriptionToWallet' : IDL.Func(
        [IDL.Vec(IDL.Nat8), IDL.Nat32, IDL.Nat64, IDL.Text, IDL.Nat64],
        [Result_5],
        [],
      ),
    'adminSetBuyerPosition' : IDL.Func(
        [IDL.Nat, IDL.Principal, IDL.Nat, IDL.Nat],
        [Result],
        [],
      ),
    'adminSweepBtcFromKey' : IDL.Func([IDL.Text, IDL.Text], [Result_1], []),
    'adminTransferCkBtc' : IDL.Func([IDL.Text, IDL.Nat64], [Result_1], []),
    'adminWithdrawCkBtcToEtchAddress' : IDL.Func([IDL.Nat64], [Result_1], []),
    'buyFairLaunch' : IDL.Func([IDL.Nat, IDL.Nat], [Result_2], []),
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
    'createFairLaunch' : IDL.Func([FairLaunchParams], [Result_2], []),
    'debugRawKeys' : IDL.Func(
        [],
        [
          IDL.Record({
            'etchLen' : IDL.Nat,
            'etchRaw' : IDL.Text,
            'inscLen' : IDL.Nat,
            'inscRaw' : IDL.Text,
          }),
        ],
        [],
      ),
    'distributeProfits' : IDL.Func([], [Result_2], []),
    'getAllProjects' : IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
    'getBitcoinEtchTxid' : IDL.Func(
        [IDL.Principal],
        [IDL.Opt(IDL.Text)],
        ['query'],
      ),
    'getBtcGasSat' : IDL.Func([], [IDL.Nat64], ['query']),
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
    'getBuyerPosition' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(BuyerPosition)],
        ['query'],
      ),
    'getBuyerPositionFor' : IDL.Func(
        [IDL.Nat, IDL.Principal],
        [IDL.Opt(BuyerPosition)],
        ['query'],
      ),
    'getCkBtcGasPoolBalance' : IDL.Func([], [IDL.Nat], []),
    'getEstimatedLaunchCost' : IDL.Func(
        [LaunchType, PaymentToken],
        [IDL.Nat],
        [],
      ),
    'getFairLaunchPool' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(FairLaunchPool)],
        ['query'],
      ),
    'getFairLaunchPools' : IDL.Func([], [IDL.Vec(FairLaunchPool)], ['query']),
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
    'getPendingEtchings' : IDL.Func([], [IDL.Vec(PendingEtching)], ['query']),
    'getPendingEtchingsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(PendingEtching)],
        ['query'],
      ),
    'getPendingInscriptions' : IDL.Func(
        [],
        [IDL.Vec(PendingInscription)],
        ['query'],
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
    'getRuneEtchAddress' : IDL.Func([], [IDL.Text], []),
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
    'getTreasuryPrincipal' : IDL.Func([], [IDL.Principal], ['query']),
    'getTrendingProjects' : IDL.Func(
        [IDL.Nat],
        [IDL.Vec(LaunchedProject)],
        ['query'],
      ),
    'getWhitelist' : IDL.Func([IDL.Principal], [Result_4], ['query']),
    'graduateFairLaunch' : IDL.Func([IDL.Nat], [Result_1], []),
    'hasIcrcTemplateWasm' : IDL.Func([], [IDL.Bool], ['query']),
    'isWhitelisted' : IDL.Func(
        [IDL.Principal, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
    'launchBitcoinRune' : IDL.Func([BitcoinRuneParams], [Result_3], []),
    'launchCrossChainToken' : IDL.Func(
        [CrossChainLaunchParams],
        [Result_3],
        [],
      ),
    'launchICToken' : IDL.Func([TokenLaunchParams], [Result_3], []),
    'launchNFTCollection' : IDL.Func([NFTLaunchParams], [Result_3], []),
    'pollPendingEtchings' : IDL.Func([], [IDL.Nat], []),
    'pollPendingInscriptions' : IDL.Func([], [IDL.Text], []),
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
    'sellFairLaunch' : IDL.Func([IDL.Nat, IDL.Nat], [Result_2], []),
    'setBtcGasSat' : IDL.Func([IDL.Nat64], [Result], []),
    'setCustomPricing' : IDL.Func([LaunchType, IDL.Nat], [Result], []),
    'setRuneBtcConfig' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'setTreasuryPrincipal' : IDL.Func([IDL.Principal], [Result], []),
    'togglePresale' : IDL.Func([IDL.Principal, IDL.Bool], [Result_1], []),
    'updateDemandMetrics' : IDL.Func([], [IDL.Float64], []),
    'updateProjectStatus' : IDL.Func(
        [IDL.Nat, IDL.Bool, IDL.Opt(IDL.Nat)],
        [Result],
        [],
      ),
    'uploadIcrcTemplateWasm' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
