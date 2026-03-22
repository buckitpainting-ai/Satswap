export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Account = IDL.Record({
    'owner' : IDL.Principal,
    'subaccount' : IDL.Opt(IDL.Vec(IDL.Nat8)),
  });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({ 'failed' : IDL.Nat, 'succeeded' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const TransferResult = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const DepositRecord = IDL.Record({
    'token' : IDL.Principal,
    'source' : IDL.Principal,
    'memo' : IDL.Text,
    'timestamp' : IDL.Int,
    'amount' : IDL.Nat,
  });
  const TreasuryStats = IDL.Record({
    'uptimeSince' : IDL.Int,
    'totalDepositCount' : IDL.Nat,
    'authorizedDepositorCount' : IDL.Nat,
    'tokenTypesTracked' : IDL.Nat,
  });
  const TokenInterface = IDL.Variant({
    'GroupA' : IDL.Null,
    'GroupB' : IDL.Null,
  });
  const TokenInfo = IDL.Record({
    'decimals' : IDL.Nat8,
    'ledger' : IDL.Principal,
    'iface' : TokenInterface,
    'symbol' : IDL.Text,
  });
  return IDL.Service({
    'addAuthorizedDepositor' : IDL.Func([IDL.Principal], [Result], []),
    'addAuthorizedDepositors' : IDL.Func(
        [IDL.Vec(IDL.Principal)],
        [Result_1],
        [],
      ),
    'batchWithdraw' : IDL.Func(
        [
          IDL.Principal,
          IDL.Vec(
            IDL.Record({
              'to' : Account,
              'memo' : IDL.Opt(IDL.Text),
              'amount' : IDL.Nat,
            })
          ),
        ],
        [Result_2],
        [],
      ),
    'convertICPtoCycles' : IDL.Func([IDL.Nat], [Result], []),
    'emergencyDrain' : IDL.Func([IDL.Principal], [TransferResult], []),
    'emergencyDrainAll' : IDL.Func(
        [],
        [
          IDL.Vec(
            IDL.Record({ 'result' : TransferResult, 'symbol' : IDL.Text })
          ),
        ],
        [],
      ),
    'getAllBalances' : IDL.Func(
        [],
        [
          IDL.Vec(
            IDL.Record({
              'balance' : IDL.Nat,
              'ledger' : IDL.Principal,
              'symbol' : IDL.Text,
            })
          ),
        ],
        [],
      ),
    'getAuthorizedDepositors' : IDL.Func(
        [],
        [IDL.Vec(IDL.Principal)],
        ['query'],
      ),
    'getBalance' : IDL.Func([IDL.Principal], [IDL.Nat], []),
    'getBalanceBySymbol' : IDL.Func([IDL.Text], [Result_1], []),
    'getDepositTotals' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat))],
        ['query'],
      ),
    'getDeposits' : IDL.Func(
        [IDL.Nat, IDL.Nat],
        [IDL.Record({ 'total' : IDL.Nat, 'records' : IDL.Vec(DepositRecord) })],
        ['query'],
      ),
    'getICPBalance' : IDL.Func([], [IDL.Nat], []),
    'getOwner' : IDL.Func([], [IDL.Principal], ['query']),
    'getRecentDeposits' : IDL.Func(
        [IDL.Nat],
        [IDL.Vec(DepositRecord)],
        ['query'],
      ),
    'getSourceTotals' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat))],
        ['query'],
      ),
    'getStats' : IDL.Func([], [TreasuryStats], ['query']),
    'getTokenRegistry' : IDL.Func([], [IDL.Vec(TokenInfo)], ['query']),
    'getTreasuryPrincipal' : IDL.Func([], [IDL.Principal], ['query']),
    'healthCheck' : IDL.Func(
        [],
        [
          IDL.Record({
            'owner' : IDL.Principal,
            'self' : IDL.Principal,
            'depositorCount' : IDL.Nat,
            'tokenTypes' : IDL.Nat,
            'totalDeposits' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'registerDeposit' : IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'removeAuthorizedDepositor' : IDL.Func([IDL.Principal], [Result], []),
    'withdraw' : IDL.Func(
        [IDL.Principal, Account, IDL.Nat, IDL.Opt(IDL.Text)],
        [TransferResult],
        [],
      ),
    'withdrawBySymbol' : IDL.Func(
        [IDL.Text, Account, IDL.Nat, IDL.Opt(IDL.Text)],
        [TransferResult],
        [],
      ),
    'withdrawToOwner' : IDL.Func(
        [IDL.Principal, IDL.Nat],
        [TransferResult],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
