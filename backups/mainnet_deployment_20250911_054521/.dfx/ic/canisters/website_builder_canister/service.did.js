export const idlFactory = ({ IDL }) => {
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({
    'ok' : IDL.Record({
      'vpsId' : IDL.Text,
      'price' : IDL.Text,
      'transactionId' : IDL.Text,
    }),
    'err' : IDL.Text,
  });
  const Website = IDL.Record({
    'id' : IDL.Text,
    'domain' : IDL.Text,
    'owner' : IDL.Principal,
    'html' : IDL.Text,
    'name' : IDL.Text,
    'createdAt' : IDL.Int,
    'updatedAt' : IDL.Int,
  });
  return IDL.Service({
    'createWebsite' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result_1], []),
    'deployWebsite' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'getWebsite' : IDL.Func([IDL.Text], [IDL.Opt(Website)], ['query']),
    'http_request' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'listWebsites' : IDL.Func([], [IDL.Vec(Website)], ['query']),
  });
};
export const init = ({ IDL }) => { return []; };
