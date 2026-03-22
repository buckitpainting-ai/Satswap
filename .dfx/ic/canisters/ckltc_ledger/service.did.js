export const idlFactory = ({ IDL }) => {
  const LitecoinAddress = IDL.Text;
  const Result_2 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const LightningInvoice = IDL.Record({
    'payment_hash' : IDL.Vec(IDL.Nat8),
    'description' : IDL.Opt(IDL.Text),
    'payment_request' : IDL.Text,
    'amount_msat' : IDL.Nat64,
    'expiry' : IDL.Nat64,
  });
  const Result_3 = IDL.Variant({ 'ok' : LightningInvoice, 'err' : IDL.Text });
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const MintStatus = IDL.Variant({
    'Failed' : IDL.Record({ 'reason' : IDL.Text }),
    'Confirmed' : IDL.Null,
    'Minted' : IDL.Record({ 'block_index' : IDL.Nat }),
    'Pending' : IDL.Record({ 'min_confirmations' : IDL.Nat32 }),
  });
  const Satoshi = IDL.Nat64;
  const LitecoinTxId = IDL.Text;
  const MintRequest = IDL.Record({
    'id' : IDL.Nat,
    'confirmations' : IDL.Nat32,
    'destination_account' : Account,
    'status' : MintStatus,
    'ltc_amount' : Satoshi,
    'requester' : IDL.Principal,
    'ckltc_amount' : IDL.Nat,
    'created_at' : IDL.Nat64,
    'ltc_txid' : LitecoinTxId,
  });
  const LitecoinNetwork = IDL.Variant({
    'Mainnet' : IDL.Null,
    'Regtest' : IDL.Null,
    'Testnet' : IDL.Null,
  });
  const RetrievalStatus = IDL.Variant({
    'Failed' : IDL.Record({ 'reason' : IDL.Text }),
    'Processing' : IDL.Null,
    'Completed' : IDL.Record({ 'txid' : LitecoinTxId }),
    'Pending' : IDL.Null,
  });
  const UtxoOutpoint = IDL.Record({
    'txid' : IDL.Vec(IDL.Nat8),
    'vout' : IDL.Nat32,
  });
  const Utxo = IDL.Record({
    'height' : IDL.Nat32,
    'confirmations' : IDL.Nat32,
    'value' : Satoshi,
    'address' : LitecoinAddress,
    'outpoint' : UtxoOutpoint,
  });
  const PendingRetrievalRequest = IDL.Record({
    'id' : IDL.Nat,
    'fee' : IDL.Nat,
    'status' : RetrievalStatus,
    'destination' : LitecoinAddress,
    'ltc_amount' : Satoshi,
    'requester' : IDL.Principal,
    'utxos_reserved' : IDL.Vec(Utxo),
    'created_at' : IDL.Nat64,
    'amount' : IDL.Nat,
  });
  const Value = IDL.Variant({
    'Int' : IDL.Int,
    'Nat' : IDL.Nat,
    'Blob' : IDL.Vec(IDL.Nat8),
    'Text' : IDL.Text,
  });
  const TransferArgs = IDL.Record({
    'to' : Account,
    'fee' : IDL.Opt(IDL.Nat),
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
    'amount' : IDL.Nat,
  });
  const TransferError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'TemporarilyUnavailable' : IDL.Null,
    'BadBurn' : IDL.Record({ 'min_burn_amount' : IDL.Nat }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'BadFee' : IDL.Record({ 'expected_fee' : IDL.Nat }),
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'TooOld' : IDL.Null,
    'InsufficientFunds' : IDL.Record({ 'balance' : IDL.Nat }),
  });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : TransferError });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'burn_ckltc' : IDL.Func([IDL.Nat, LitecoinAddress], [Result_2], []),
    'create_lightning_invoice' : IDL.Func(
        [IDL.Nat, IDL.Opt(IDL.Text)],
        [Result_3],
        [],
      ),
    'get_canister_ltc_address' : IDL.Func(
        [],
        [IDL.Opt(LitecoinAddress)],
        ['query'],
      ),
    'get_ltc_address' : IDL.Func([], [LitecoinAddress], []),
    'get_mint_request' : IDL.Func([IDL.Nat], [IDL.Opt(MintRequest)], ['query']),
    'get_network_info' : IDL.Func(
        [],
        [
          IDL.Record({
            'transfer_fee' : IDL.Nat,
            'network' : LitecoinNetwork,
            'retrieval_fee' : IDL.Nat,
            'utxo_count' : IDL.Nat,
            'min_retrieval_amount' : IDL.Nat,
            'min_confirmations' : IDL.Nat32,
            'total_supply' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'get_retrieval_request' : IDL.Func(
        [IDL.Nat],
        [IDL.Opt(PendingRetrievalRequest)],
        ['query'],
      ),
    'get_utxos' : IDL.Func([], [IDL.Vec(Utxo)], ['query']),
    'icrc1_balance_of' : IDL.Func([Account], [IDL.Nat], ['query']),
    'icrc1_decimals' : IDL.Func([], [IDL.Nat8], ['query']),
    'icrc1_fee' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc1_metadata' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, Value))],
        ['query'],
      ),
    'icrc1_name' : IDL.Func([], [IDL.Text], ['query']),
    'icrc1_symbol' : IDL.Func([], [IDL.Text], ['query']),
    'icrc1_total_supply' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc1_transfer' : IDL.Func([TransferArgs], [TransferResult], []),
    'mint_ckltc' : IDL.Func([LitecoinTxId, IDL.Nat32, Satoshi], [Result_2], []),
    'pay_lightning_invoice' : IDL.Func([IDL.Text], [Result_1], []),
    'refresh_utxos' : IDL.Func([], [IDL.Nat], []),
    'set_fees' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'set_min_confirmations' : IDL.Func([IDL.Nat32], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
