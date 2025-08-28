export const idlFactory = ({ IDL }) => {
  const TokenInfo = IDL.Record({
    'fee' : IDL.Nat,
    'principal' : IDL.Principal,
    'decimals' : IDL.Nat8,
    'name' : IDL.Text,
    'lastUpdated' : IDL.Int,
    'totalSupply' : IDL.Nat,
    'isActive' : IDL.Bool,
    'tokenType' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : TokenInfo, 'err' : IDL.Text });
  return IDL.Service({
    'bootstrapKnownTokens' : IDL.Func([], [IDL.Nat], []),
    'clearCache' : IDL.Func([], [IDL.Text], []),
    'discoverTokensInRange' : IDL.Func([IDL.Nat, IDL.Nat], [IDL.Nat], []),
    'getActiveTokens' : IDL.Func([], [IDL.Vec(TokenInfo)], ['query']),
    'getAllTokens' : IDL.Func([], [IDL.Vec(TokenInfo)], ['query']),
    'getScanProgress' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalTokensFound' : IDL.Nat,
            'lastScanTime' : IDL.Int,
            'isScanning' : IDL.Bool,
          }),
        ],
        ['query'],
      ),
    'getTokenByPrincipal' : IDL.Func(
        [IDL.Principal],
        [IDL.Opt(TokenInfo)],
        ['query'],
      ),
    'getTokenCount' : IDL.Func([], [IDL.Nat], ['query']),
    'health' : IDL.Func(
        [],
        [
          IDL.Record({
            'status' : IDL.Text,
            'tokenCount' : IDL.Nat,
            'scanActive' : IDL.Bool,
            'lastScan' : IDL.Int,
          }),
        ],
        ['query'],
      ),
    'refreshExistingTokens' : IDL.Func([], [IDL.Text], []),
    'refreshToken' : IDL.Func([IDL.Principal], [Result], []),
    'searchTokens' : IDL.Func([IDL.Text], [IDL.Vec(TokenInfo)], ['query']),
    'startMainnetScan' : IDL.Func([], [IDL.Text], []),
    'startNetworkScan' : IDL.Func([], [IDL.Text], []),
    'stopScan' : IDL.Func([], [IDL.Text], []),
    'testTokenDiscovery' : IDL.Func([], [IDL.Text], []),
    'verifyKnownTokens' : IDL.Func([], [IDL.Text], []),
  });
};
export const init = ({ IDL }) => { return []; };
