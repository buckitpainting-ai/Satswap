export const idlFactory = ({ IDL }) => {
  const ChainType = IDL.Variant({
    'ICP' : IDL.Null,
    'Ethereum' : IDL.Null,
    'Solana' : IDL.Null,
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
  const Result_1 = IDL.Variant({
    'ok' : CrossChainTokenInfo,
    'err' : IDL.Text,
  });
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
  const Result = IDL.Variant({ 'ok' : BridgeOperation, 'err' : IDL.Text });
  return IDL.Service({
    'addCustomToken' : IDL.Func([ChainType, IDL.Text], [Result_1], []),
    'bootstrapCrossChainTokens' : IDL.Func([], [IDL.Nat], []),
    'discoverTokenWithMetadata' : IDL.Func(
        [ChainType, IDL.Text],
        [Result_1],
        [],
      ),
    'getAllCrossChainTokens' : IDL.Func(
        [],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'getBridgeStatus' : IDL.Func([IDL.Text], [Result], []),
    'getBridgeableTokens' : IDL.Func(
        [],
        [IDL.Vec(CrossChainTokenInfo)],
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
    'initiateCrossChainSwap' : IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result],
        [],
      ),
    'searchCrossChainTokens' : IDL.Func(
        [IDL.Text],
        [IDL.Vec(CrossChainTokenInfo)],
        ['query'],
      ),
    'startEthereumScan' : IDL.Func([], [IDL.Text], []),
    'startSolanaScan' : IDL.Func([], [IDL.Text], []),
  });
};
export const init = ({ IDL }) => { return []; };
