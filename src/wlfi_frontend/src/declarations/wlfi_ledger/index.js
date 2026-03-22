export const idlFactory = ({ IDL }) => {
  const Subaccount = IDL.Vec(IDL.Nat8);
  const Account = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(Subaccount) });
  const Value = IDL.Variant({ Nat: IDL.Nat, Int: IDL.Int, Text: IDL.Text, Blob: IDL.Vec(IDL.Nat8) });

  const TransferArgs = IDL.Record({
    from_subaccount: IDL.Opt(Subaccount),
    to: Account,
    amount: IDL.Nat,
    fee: IDL.Opt(IDL.Nat),
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const TransferError = IDL.Variant({
    BadFee: IDL.Record({ expected_fee: IDL.Nat }),
    BadBurn: IDL.Record({ min_burn_amount: IDL.Nat }),
    InsufficientFunds: IDL.Record({ balance: IDL.Nat }),
    TooOld: IDL.Null,
    CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError: IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: TransferError });

  const ApproveArgs = IDL.Record({
    from_subaccount: IDL.Opt(Subaccount),
    spender: Account,
    amount: IDL.Nat,
    expected_allowance: IDL.Opt(IDL.Nat),
    expires_at: IDL.Opt(IDL.Nat64),
    fee: IDL.Opt(IDL.Nat),
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const ApproveError = IDL.Variant({
    BadFee: IDL.Record({ expected_fee: IDL.Nat }),
    InsufficientFunds: IDL.Record({ balance: IDL.Nat }),
    AllowanceChanged: IDL.Record({ current_allowance: IDL.Nat }),
    Expired: IDL.Record({ ledger_time: IDL.Nat64 }),
    TooOld: IDL.Null,
    CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError: IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  const ApproveResult = IDL.Variant({ Ok: IDL.Nat, Err: ApproveError });
  const Allowance = IDL.Record({ allowance: IDL.Nat, expires_at: IDL.Opt(IDL.Nat64) });

  const TransferFromArgs = IDL.Record({
    spender_subaccount: IDL.Opt(Subaccount),
    from: Account,
    to: Account,
    amount: IDL.Nat,
    fee: IDL.Opt(IDL.Nat),
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
    created_at_time: IDL.Opt(IDL.Nat64),
  });
  const TransferFromError = IDL.Variant({
    BadFee: IDL.Record({ expected_fee: IDL.Nat }),
    BadBurn: IDL.Record({ min_burn_amount: IDL.Nat }),
    InsufficientFunds: IDL.Record({ balance: IDL.Nat }),
    InsufficientAllowance: IDL.Record({ allowance: IDL.Nat }),
    TooOld: IDL.Null,
    CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
    Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
    TemporarilyUnavailable: IDL.Null,
    GenericError: IDL.Record({ error_code: IDL.Nat, message: IDL.Text }),
  });
  const TransferFromResult = IDL.Variant({ Ok: IDL.Nat, Err: TransferFromError });

  const Transaction = IDL.Record({
    kind: IDL.Text,
    timestamp: IDL.Nat64,
    from: IDL.Opt(Account),
    to: IDL.Opt(Account),
    spender: IDL.Opt(Account),
    amount: IDL.Nat,
    fee: IDL.Opt(IDL.Nat),
    memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const MintBurnResult = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
  const UnitResult = IDL.Variant({ ok: IDL.Null, err: IDL.Text });

  return IDL.Service({
    icrc1_name:             IDL.Func([], [IDL.Text], ['query']),
    icrc1_symbol:           IDL.Func([], [IDL.Text], ['query']),
    icrc1_decimals:         IDL.Func([], [IDL.Nat8], ['query']),
    icrc1_fee:              IDL.Func([], [IDL.Nat], ['query']),
    icrc1_total_supply:     IDL.Func([], [IDL.Nat], ['query']),
    icrc1_minting_account:  IDL.Func([], [IDL.Opt(Account)], ['query']),
    icrc1_balance_of:       IDL.Func([Account], [IDL.Nat], ['query']),
    icrc1_metadata:         IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, Value))], ['query']),
    icrc1_supported_standards: IDL.Func([], [IDL.Vec(IDL.Record({ name: IDL.Text, url: IDL.Text }))], ['query']),
    icrc1_transfer:         IDL.Func([TransferArgs], [TransferResult], []),
    icrc2_approve:          IDL.Func([ApproveArgs], [ApproveResult], []),
    icrc2_allowance:        IDL.Func([IDL.Record({ account: Account, spender: Account })], [Allowance], ['query']),
    icrc2_transfer_from:    IDL.Func([TransferFromArgs], [TransferFromResult], []),
    mint:                   IDL.Func([Account, IDL.Nat, IDL.Opt(IDL.Vec(IDL.Nat8))], [MintBurnResult], []),
    burn:                   IDL.Func([IDL.Record({ from_subaccount: IDL.Opt(Subaccount), amount: IDL.Nat, memo: IDL.Opt(IDL.Vec(IDL.Nat8)) })], [MintBurnResult], []),
    setMarketingWallet:     IDL.Func([IDL.Principal], [UnitResult], []),
    setTaxPaused:           IDL.Func([IDL.Bool], [UnitResult], []),
    addWhitelist:           IDL.Func([IDL.Principal], [UnitResult], []),
    removeWhitelist:        IDL.Func([IDL.Principal], [UnitResult], []),
    updateWebsite:          IDL.Func([IDL.Text], [UnitResult], []),
    updateLogo:             IDL.Func([IDL.Text], [UnitResult], []),
    getMarketingWallet:     IDL.Func([], [IDL.Principal], ['query']),
    isTaxPaused:            IDL.Func([], [IDL.Bool], ['query']),
    getWhitelist:           IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    get_transactions:       IDL.Func([IDL.Record({ start: IDL.Nat, length: IDL.Nat })], [IDL.Record({ transactions: IDL.Vec(Transaction), total: IDL.Nat })], ['query']),
    get_transaction:        IDL.Func([IDL.Nat], [IDL.Opt(Transaction)], ['query']),
  });
};

export const init = ({ IDL }) => [];
