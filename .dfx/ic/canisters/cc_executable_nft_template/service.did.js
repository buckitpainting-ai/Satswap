export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const GamePhase = IDL.Variant({
    'Idle' : IDL.Null,
    'InGame' : IDL.Null,
    'Completed' : IDL.Null,
  });
  const GameState = IDL.Record({
    'moves' : IDL.Nat,
    'score' : IDL.Nat,
    'boardHash' : IDL.Text,
    'phase' : GamePhase,
  });
  const NftMetadata = IDL.Record({
    'name' : IDL.Text,
    'description' : IDL.Text,
    'templateKind' : IDL.Text,
    'version' : IDL.Nat,
    'attributes' : IDL.Vec(
      IDL.Record({ 'key' : IDL.Text, 'value' : IDL.Text })
    ),
    'image' : IDL.Text,
  });
  const GameMove = IDL.Variant({
    'Up' : IDL.Null,
    'Down' : IDL.Null,
    'Left' : IDL.Null,
    'Action' : IDL.Null,
    'Right' : IDL.Null,
  });
  const Result_2 = IDL.Variant({ 'ok' : GameState, 'err' : IDL.Text });
  return IDL.Service({
    'addHolder' : IDL.Func([IDL.Principal, IDL.Nat], [Result], []),
    'checkEvolution' : IDL.Func([], [Result_1], []),
    'depositRevenue' : IDL.Func([], [Result], []),
    'distributeRevenue' : IDL.Func([], [Result_3], []),
    'generate' : IDL.Func([IDL.Nat], [Result_1], []),
    'getCreator' : IDL.Func([], [IDL.Principal], ['query']),
    'getGameState' : IDL.Func([], [GameState], ['query']),
    'getOwner' : IDL.Func([], [IDL.Principal], ['query']),
    'getRoyaltyBps' : IDL.Func([], [IDL.Nat], ['query']),
    'getTemplateKind' : IDL.Func([], [IDL.Text], ['query']),
    'getTokenId' : IDL.Func([], [IDL.Nat], ['query']),
    'getVersion' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc7_token_metadata' : IDL.Func([], [NftMetadata], []),
    'init' : IDL.Func(
        [
          IDL.Principal,
          IDL.Principal,
          IDL.Principal,
          IDL.Principal,
          IDL.Nat,
          IDL.Text,
          IDL.Nat,
        ],
        [Result],
        [],
      ),
    'playMove' : IDL.Func([GameMove], [Result_2], []),
    'refreshMetadata' : IDL.Func([], [Result_1], []),
    'setBtcPrice' : IDL.Func([IDL.Nat], [Result], []),
    'setCacheTtl' : IDL.Func([IDL.Nat], [Result], []),
    'setOracleUrl' : IDL.Func([IDL.Text], [Result], []),
    'setRoyaltyBps' : IDL.Func([IDL.Nat], [Result], []),
    'setSourceUrl' : IDL.Func([IDL.Text], [Result], []),
    'startGame' : IDL.Func([], [Result], []),
    'transfer' : IDL.Func([IDL.Principal], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
