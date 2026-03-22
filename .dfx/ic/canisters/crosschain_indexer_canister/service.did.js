export const idlFactory = ({ IDL }) => {
  const ChainType = IDL.Variant({
    'BNB' : IDL.Null,
    'ICP' : IDL.Null,
    'Base' : IDL.Null,
    'Ethereum' : IDL.Null,
    'Solana' : IDL.Null,
    'Bitcoin' : IDL.Null,
    'Dogecoin' : IDL.Null,
    'Polygon' : IDL.Null,
    'Arbitrum' : IDL.Null,
    'Avalanche' : IDL.Null,
  });
  const CrossChainTokenInfo = IDL.Record({
    'fee' : IDL.Nat,
    'decimals' : IDL.Nat8,
    'icpWrappedPrincipal' : IDL.Opt(IDL.Principal),
    'marketCap' : IDL.Opt(IDL.Nat),
    'tokenStandard' : IDL.Text,
    'metadata' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'chain' : ChainType,
    'name' : IDL.Text,
    'lastUpdated' : IDL.Int,
    'nativeAddress' : IDL.Text,
    'volume24h' : IDL.Opt(IDL.Nat),
    'totalSupply' : IDL.Nat,
    'isActive' : IDL.Bool,
    'bridgeSupported' : IDL.Bool,
    'logoUrl' : IDL.Opt(IDL.Text),
    'isVerified' : IDL.Bool,
    'symbol' : IDL.Text,
    'liquidityPools' : IDL.Vec(IDL.Text),
  });
  const Result_2 = IDL.Variant({
    'ok' : CrossChainTokenInfo,
    'err' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const BridgeStatus = IDL.Variant({
    'Failed' : IDL.Text,
    'Processing' : IDL.Null,
    'Completed' : IDL.Null,
    'Pending' : IDL.Null,
  });
  const BridgeOperation = IDL.Record({
    'id' : IDL.Text,
    'fee' : IDL.Nat,
    'status' : BridgeStatus,
    'toChain' : ChainType,
    'fromAddress' : IDL.Text,
    'timestamp' : IDL.Int,
    'txHash' : IDL.Opt(IDL.Text),
    'fromToken' : IDL.Text,
    'toAddress' : IDL.Text,
    'amount' : IDL.Nat,
    'toToken' : IDL.Text,
    'fromChain' : ChainType,
  });
  const Result_1 = IDL.Variant({ 'ok' : BridgeOperation, 'err' : IDL.Text });
  const RegisterSplResult = IDL.Variant({
    'ok' : IDL.Principal,
    'err' : IDL.Text,
  });
  return IDL.Service({
    'addCustomToken' : IDL.Func([ChainType, IDL.Text], [Result_2], []),
    'addPlatformCanister' : IDL.Func([IDL.Principal], [Result], []),
    'bootstrapCrossChainTokens' : IDL.Func([], [IDL.Nat], []),
    'discoverTokenWithMetadata' : IDL.Func(
        [ChainType, IDL.Text],
        [Result_2],
        [],
      ),
    'getAllCrossChainTokens' : IDL.Func(
        [],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'getBridgeStatus' : IDL.Func([IDL.Text], [Result_1], []),
    'getBridgeableTokens' : IDL.Func(
        [],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'getRuneByTxid' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(CrossChainTokenInfo)],
        ['query'],
      ),
    'getRunesByName' : IDL.Func([], [IDL.Vec(CrossChainTokenInfo)], ['query']),
    'getSplTokenRegistry' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Principal))],
        ['query'],
      ),
    'getStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'lastSolanaScan' : IDL.Int,
            'totalTokens' : IDL.Nat,
            'ethereumTokens' : IDL.Nat,
            'scanInProgress' : IDL.Bool,
            'solanaTokens' : IDL.Nat,
            'icpTokens' : IDL.Nat,
            'lastEthereumScan' : IDL.Int,
            'bridgeableTokens' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getSupportedBridgeRoutes' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(ChainType, ChainType))],
        [],
      ),
    'getTokenByAddress' : IDL.Func(
        [ChainType, IDL.Text],
        [IDL.Opt(CrossChainTokenInfo)],
        ['query'],
      ),
    'getTokensByChain' : IDL.Func(
        [ChainType],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'getWrappedTokenPairs' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(CrossChainTokenInfo, CrossChainTokenInfo))],
        ['query'],
      ),
    'health' : IDL.Func(
        [],
        [
          IDL.Record({
            'status' : IDL.Text,
            'lastActivity' : IDL.Int,
            'totalTokens' : IDL.Nat,
            'version' : IDL.Text,
          }),
        ],
        ['query'],
      ),
    'indexRuneEtching' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat, IDL.Nat],
        [],
        [],
      ),
    'initiateCrossChainSwap' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'registerSplToken' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat8, IDL.Text],
        [RegisterSplResult],
        [],
      ),
    'searchCrossChainTokens' : IDL.Func(
        [IDL.Text],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'setSplTemplateWasm' : IDL.Func([IDL.Vec(IDL.Nat8)], [Result], []),
    'startEthereumScan' : IDL.Func([], [IDL.Text], []),
    'startSolanaScan' : IDL.Func([], [IDL.Text], []),
  });
};
export const init = ({ IDL }) => { return []; };
