export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const RequestStatus = IDL.Variant({
    'Disputed' : IDL.Null,
    'Open' : IDL.Null,
    'Accepted' : IDL.Null,
    'Cancelled' : IDL.Null,
    'Completed' : IDL.Null,
  });
  const Location = IDL.Record({
    'region' : IDL.Text,
    'latitude' : IDL.Opt(IDL.Float64),
    'country' : IDL.Text,
    'city' : IDL.Text,
    'longitude' : IDL.Opt(IDL.Float64),
  });
  const PaymentRequest = IDL.Record({
    'id' : IDL.Text,
    'status' : RequestStatus,
    'completedAt' : IDL.Opt(IDL.Int),
    'tokenPrincipal' : IDL.Principal,
    'metadata' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'createdAt' : IDL.Int,
    'timeoutMinutes' : IDL.Nat,
    'currency' : IDL.Text,
    'maxFeePercent' : IDL.Nat,
    'fiatAmount' : IDL.Nat,
    'buyer' : IDL.Principal,
    'acceptedBy' : IDL.Opt(IDL.Principal),
    'amount' : IDL.Nat,
    'location' : Location,
    'paymentMethods' : IDL.Vec(IDL.Text),
  });
  const SwapQuote = IDL.Record({
    'priceImpact' : IDL.Float64,
    'outputToken' : IDL.Principal,
    'inputToken' : IDL.Principal,
    'inputAmount' : IDL.Nat,
    'outputAmount' : IDL.Nat,
    'route' : IDL.Vec(IDL.Principal),
  });
  return IDL.Service({
    'acceptRequest' : IDL.Func([IDL.Text], [Result], []),
    'acceptRequestWithSwap' : IDL.Func([IDL.Text, IDL.Principal], [Result], []),
    'confirmPaymentReceived' : IDL.Func([IDL.Text], [Result], []),
    'discoverUserTokens' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Nat))],
        [],
      ),
    'getBalance' : IDL.Func([IDL.Principal, IDL.Text], [IDL.Nat], []),
    'getOpenRequests' : IDL.Func([], [IDL.Vec(PaymentRequest)], ['query']),
    'getPlatformStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalVolume' : IDL.Nat,
            'completedRequests' : IDL.Nat,
            'validatorCount' : IDL.Nat,
            'totalFees' : IDL.Nat,
            'activeRequests' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getPrice' : IDL.Func([IDL.Principal], [IDL.Nat], []),
    'getSupportedTokens' : IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
    'getSwapQuote' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat],
        [SwapQuote],
        [],
      ),
    'getUniversalPortfolio' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat, IDL.Nat))],
        [],
      ),
    'getUserRequests' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(PaymentRequest)],
        ['query'],
      ),
    'postBuyRequest' : IDL.Func(
        [
          IDL.Principal,
          IDL.Nat,
          IDL.Nat,
          IDL.Text,
          IDL.Vec(IDL.Text),
          Location,
          IDL.Nat,
          IDL.Nat,
          IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
        ],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
