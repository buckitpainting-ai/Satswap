export const idlFactory = ({ IDL }) => {
  const OrbitalMeta = IDL.Record({
    'token_id' : IDL.Nat64,
    'owner' : IDL.Text,
    'call_count' : IDL.Nat64,
    'contract_id' : IDL.Text,
    'state_hash' : IDL.Text,
    'wasm_hash' : IDL.Text,
  });
  const IndexError = IDL.Variant({
    'TokenNotFound' : IDL.Null,
    'OwnerMismatch' : IDL.Null,
    'Unauthorized' : IDL.Null,
    'ParseError' : IDL.Text,
    'RateLimited' : IDL.Null,
    'BitcoinRpcError' : IDL.Text,
    'InternalError' : IDL.Text,
  });
  const AtomicalInfo = IDL.Record({
    'owner' : IDL.Text,
    'atom_type' : IDL.Text,
    'atomical_id' : IDL.Text,
    'mint_height' : IDL.Nat32,
    'container' : IDL.Opt(IDL.Text),
    'realm' : IDL.Opt(IDL.Text),
  });
  const Brc20Balance = IDL.Record({
    'ticker' : IDL.Text,
    'available' : IDL.Nat,
    'address' : IDL.Text,
    'overall' : IDL.Nat,
  });
  const BitcoinStandard = IDL.Variant({
    'Stamp' : IDL.Null,
    'Rune' : IDL.Null,
    'Ordinal' : IDL.Null,
    'Brc20' : IDL.Null,
    'Brc20V2' : IDL.Null,
    'Alkane' : IDL.Null,
    'Atomical' : IDL.Null,
  });
  const OwnershipProof = IDL.Record({
    'token_id' : IDL.Text,
    'utxo_txid' : IDL.Text,
    'utxo_vout' : IDL.Nat32,
    'proof_hash' : IDL.Text,
    'owner_address' : IDL.Text,
    'standard' : BitcoinStandard,
    'confirmed_at' : IDL.Nat64,
  });
  const RuneBalance = IDL.Record({
    'decimals' : IDL.Nat8,
    'address' : IDL.Text,
    'amount' : IDL.Nat,
    'rune_id' : IDL.Text,
  });
  const StampInfo = IDL.Record({
    'owner' : IDL.Text,
    'content_hash' : IDL.Text,
    'content_type' : IDL.Text,
    'stamp_id' : IDL.Text,
    'supply' : IDL.Nat64,
  });
  const AlkaneBalance = IDL.Record({
    'decimals' : IDL.Nat8,
    'balance' : IDL.Nat,
    'name' : IDL.Text,
    'alkane_id' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const AtomicalToken = IDL.Record({
    'ticker' : IDL.Opt(IDL.Text),
    'img_url' : IDL.Opt(IDL.Text),
    'atom_type' : IDL.Text,
    'atomical_id' : IDL.Text,
    'mint_height' : IDL.Nat32,
    'container' : IDL.Opt(IDL.Text),
    'realm' : IDL.Opt(IDL.Text),
  });
  const Brc20UserToken = IDL.Record({
    'ticker' : IDL.Text,
    'available' : IDL.Nat,
    'overall' : IDL.Nat,
  });
  const RuneTokenBalance = IDL.Record({
    'decimals' : IDL.Nat8,
    'balance' : IDL.Nat,
    'name' : IDL.Text,
    'rune_id' : IDL.Text,
    'symbol' : IDL.Text,
  });
  const StampToken = IDL.Record({
    'img_url' : IDL.Opt(IDL.Text),
    'cpid' : IDL.Text,
    'content_type' : IDL.Text,
    'stamp_id' : IDL.Text,
    'supply' : IDL.Nat64,
  });
  return IDL.Service({
    'get_admin' : IDL.Func([], [IDL.Text], ['query']),
    'get_alkanes_orbital' : IDL.Func(
        [IDL.Text, IDL.Nat64, IDL.Text],
        [IDL.Variant({ 'Ok' : OrbitalMeta, 'Err' : IndexError })],
        [],
      ),
    'get_atomical' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : AtomicalInfo, 'Err' : IndexError })],
        [],
      ),
    'get_brc20_balance' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : Brc20Balance, 'Err' : IndexError })],
        ['query'],
      ),
    'get_cache_size' : IDL.Func([], [IDL.Nat64], ['query']),
    'get_cache_ttl' : IDL.Func([], [IDL.Nat64], ['query']),
    'get_marketplace' : IDL.Func([], [IDL.Text], ['query']),
    'get_network' : IDL.Func([], [IDL.Text], ['query']),
    'get_ordinals_proof' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : OwnershipProof, 'Err' : IndexError })],
        [],
      ),
    'get_rune_balance' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : RuneBalance, 'Err' : IndexError })],
        ['query'],
      ),
    'get_schnorr_public_key' : IDL.Func(
        [IDL.Vec(IDL.Vec(IDL.Nat8))],
        [IDL.Variant({ 'Ok' : IDL.Vec(IDL.Nat8), 'Err' : IndexError })],
        [],
      ),
    'get_stamp' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : StampInfo, 'Err' : IndexError })],
        [],
      ),
    'get_user_alkanes' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Vec(AlkaneBalance), 'Err' : IndexError })],
        [],
      ),
    'get_user_atomicals' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Vec(AtomicalToken), 'Err' : IndexError })],
        [],
      ),
    'get_user_brc20' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Vec(Brc20UserToken), 'Err' : IndexError })],
        [],
      ),
    'get_user_runes' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Vec(RuneTokenBalance), 'Err' : IndexError })],
        [],
      ),
    'get_user_stamps' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Vec(StampToken), 'Err' : IndexError })],
        [],
      ),
    'purge_cache' : IDL.Func(
        [],
        [IDL.Variant({ 'Ok' : IDL.Nat64, 'Err' : IndexError })],
        [],
      ),
    'set_cache_ttl' : IDL.Func(
        [IDL.Nat64],
        [IDL.Variant({ 'Ok' : IDL.Null, 'Err' : IndexError })],
        [],
      ),
    'set_marketplace' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Null, 'Err' : IndexError })],
        [],
      ),
    'set_network' : IDL.Func(
        [IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Null, 'Err' : IndexError })],
        [],
      ),
    'sign_bitcoin_transaction' : IDL.Func(
        [IDL.Vec(IDL.Nat8), IDL.Vec(IDL.Vec(IDL.Nat8))],
        [IDL.Variant({ 'Ok' : IDL.Vec(IDL.Nat8), 'Err' : IndexError })],
        [],
      ),
    'update_brc20_balance' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Null, 'Err' : IndexError })],
        [],
      ),
    'update_rune_balance' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Null, 'Err' : IndexError })],
        [],
      ),
    'verify_alkane_ownership' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : IDL.Bool, 'Err' : IndexError })],
        [],
      ),
    'verify_brc20_ownership' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [IDL.Variant({ 'Ok' : IDL.Bool, 'Err' : IndexError })],
        [],
      ),
    'verify_ordinals_ownership' : IDL.Func(
        [IDL.Text, IDL.Text],
        [IDL.Variant({ 'Ok' : OwnershipProof, 'Err' : IndexError })],
        [],
      ),
    'verify_rune_ownership' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [IDL.Variant({ 'Ok' : IDL.Bool, 'Err' : IndexError })],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return [IDL.Text, IDL.Text, IDL.Text]; };
