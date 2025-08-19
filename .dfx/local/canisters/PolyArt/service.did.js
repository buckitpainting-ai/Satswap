export const idlFactory = ({ IDL }) => {
  const NFT = IDL.Record({
    'id' : IDL.Nat,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'is_bitcoin_ordinal' : IDL.Bool,
    'artist' : IDL.Principal,
    'royalty' : IDL.Nat,
    'ordinal_id' : IDL.Opt(IDL.Text),
  });
  const Result_2 = IDL.Variant({ 'ok' : NFT, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Principal, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  return IDL.Service({
    'getAllNFTs' : IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, NFT))], ['query']),
    'getLimitedEditionInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'total' : IDL.Nat,
            'minted' : IDL.Nat,
            'remaining' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'icrc7_metadata' : IDL.Func([IDL.Nat], [Result_2], ['query']),
    'icrc7_owner_of' : IDL.Func([IDL.Nat], [Result_1], ['query']),
    'mint' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text],
        [Result],
        [],
      ),
    'mintBitcoinOrdinal' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Text],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
