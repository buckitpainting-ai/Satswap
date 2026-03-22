export const idlFactory = ({ IDL }) => {
  const MetadataValue = IDL.Rec();
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  MetadataValue.fill(
    IDL.Variant({
      'Int' : IDL.Int,
      'Map' : IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue)),
      'Nat' : IDL.Nat,
      'Blob' : IDL.Vec(IDL.Nat8),
      'Bool' : IDL.Bool,
      'Text' : IDL.Text,
      'Array' : IDL.Vec(MetadataValue),
    })
  );
  const MintArg = IDL.Record({
    'to' : Account,
    'token_id' : IDL.Opt(IDL.Nat),
    'metadata' : IDL.Record({
      'name' : IDL.Text,
      'description' : IDL.Text,
      'dynamicUrl' : IDL.Opt(IDL.Text),
      'attributes' : IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue)),
      'image' : IDL.Text,
    }),
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({ 'ok' : IDL.Vec(IDL.Nat), 'err' : IDL.Text });
  const CollectionConfig = IDL.Record({
    'royaltyBps' : IDL.Nat,
    'transferable' : IDL.Bool,
    'logo' : IDL.Text,
    'name' : IDL.Text,
    'description' : IDL.Text,
    'maxSupply' : IDL.Opt(IDL.Nat),
    'mintPrice' : IDL.Nat,
    'symbol' : IDL.Text,
  });
  const ApproveArg = IDL.Record({
    'token_id' : IDL.Nat,
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
    'expires_at' : IDL.Opt(IDL.Nat64),
    'spender' : Account,
  });
  const ApproveError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'NonExistingTokenId' : IDL.Null,
    'Unauthorized' : IDL.Null,
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'TooOld' : IDL.Null,
  });
  const IsApprovedArg = IDL.Record({
    'token_id' : IDL.Nat,
    'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'spender' : Account,
  });
  const TransferArg = IDL.Record({
    'to' : Account,
    'token_id' : IDL.Nat,
    'from' : Account,
    'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
    'created_at_time' : IDL.Opt(IDL.Nat64),
  });
  const TransferError = IDL.Variant({
    'GenericError' : IDL.Record({
      'message' : IDL.Text,
      'error_code' : IDL.Nat,
    }),
    'Duplicate' : IDL.Record({ 'duplicate_of' : IDL.Nat }),
    'NonExistingTokenId' : IDL.Null,
    'Unauthorized' : IDL.Null,
    'CreatedInFuture' : IDL.Record({ 'ledger_time' : IDL.Nat64 }),
    'TooOld' : IDL.Null,
  });
  return IDL.Service({
    'adminMint' : IDL.Func([MintArg, IDL.Nat], [Result_1], []),
    'adminUpdateImage' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'batchMint' : IDL.Func([IDL.Vec(MintArg)], [Result_2], []),
    'getConfig' : IDL.Func([], [CollectionConfig], ['query']),
    'getMintFee' : IDL.Func([IDL.Nat], [IDL.Nat], ['query']),
    'icrc37_approve_tokens' : IDL.Func(
        [IDL.Vec(ApproveArg)],
        [
          IDL.Vec(
            IDL.Opt(IDL.Variant({ 'Ok' : IDL.Nat, 'Err' : ApproveError }))
          ),
        ],
        [],
      ),
    'icrc37_is_approved' : IDL.Func(
        [IDL.Vec(IsApprovedArg)],
        [IDL.Vec(IDL.Opt(IDL.Bool))],
        ['query'],
      ),
    'icrc37_revoke_token_approvals' : IDL.Func(
        [
          IDL.Vec(
            IDL.Record({
              'token_id' : IDL.Nat,
              'memo' : IDL.Opt(IDL.Vec(IDL.Nat8)),
              'from_subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
              'created_at_time' : IDL.Opt(IDL.Nat64),
              'spender' : IDL.Opt(Account),
            })
          ),
        ],
        [
          IDL.Vec(
            IDL.Opt(IDL.Variant({ 'Ok' : IDL.Nat, 'Err' : ApproveError }))
          ),
        ],
        [],
      ),
    'icrc7_balance_of' : IDL.Func(
        [IDL.Vec(Account)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_collection_metadata' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))],
        ['query'],
      ),
    'icrc7_max_supply' : IDL.Func([], [IDL.Opt(IDL.Nat)], ['query']),
    'icrc7_name' : IDL.Func([], [IDL.Text], ['query']),
    'icrc7_owner_of' : IDL.Func(
        [IDL.Vec(IDL.Nat)],
        [IDL.Vec(IDL.Opt(Account))],
        ['query'],
      ),
    'icrc7_symbol' : IDL.Func([], [IDL.Text], ['query']),
    'icrc7_token_metadata' : IDL.Func(
        [IDL.Vec(IDL.Nat)],
        [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))))],
        ['query'],
      ),
    'icrc7_tokens' : IDL.Func(
        [IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_tokens_of' : IDL.Func(
        [Account, IDL.Opt(IDL.Nat), IDL.Opt(IDL.Nat)],
        [IDL.Vec(IDL.Nat)],
        ['query'],
      ),
    'icrc7_total_supply' : IDL.Func([], [IDL.Nat], ['query']),
    'icrc7_transfer' : IDL.Func(
        [IDL.Vec(TransferArg)],
        [
          IDL.Vec(
            IDL.Opt(IDL.Variant({ 'Ok' : IDL.Nat, 'Err' : TransferError }))
          ),
        ],
        [],
      ),
    'mint' : IDL.Func([MintArg], [Result_1], []),
    'setMarketplaceCanister' : IDL.Func([IDL.Text], [Result], []),
    'updateConfig' : IDL.Func([CollectionConfig], [Result], []),
  });
};
export const init = ({ IDL }) => { return []; };
