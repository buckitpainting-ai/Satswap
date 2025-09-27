export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Listing = IDL.Record({
    'id' : IDL.Nat,
    'is_moderated' : IDL.Bool,
    'seller' : IDL.Principal,
    'nftId' : IDL.Nat,
    'price' : IDL.Nat,
  });
  return IDL.Service({
    'buyNFT' : IDL.Func([IDL.Nat], [Result], []),
    'getListings' : IDL.Func([], [IDL.Vec(Listing)], ['query']),
    'listNFT' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'mintNFT' : IDL.Func([], [Result], []),
    'removeListing' : IDL.Func([IDL.Nat], [IDL.Text], []),
  });
};
export const init = ({ IDL }) => { return []; };
