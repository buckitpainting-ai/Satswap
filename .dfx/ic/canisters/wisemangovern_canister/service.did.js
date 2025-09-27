export const idlFactory = ({ IDL }) => {
  const DomainMetadata = IDL.Record({
    'website_url' : IDL.Opt(IDL.Text),
    'purchase_price' : IDL.Nat,
    'market_value' : IDL.Opt(IDL.Nat),
    'image_url' : IDL.Text,
    'name' : IDL.Text,
    'tags' : IDL.Vec(IDL.Text),
    'description' : IDL.Text,
    'social_links' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
  });
  const TransferType = IDL.Variant({
    'Inheritance' : IDL.Null,
    'Gift' : IDL.Null,
    'Sale' : IDL.Nat,
    'Transfer' : IDL.Null,
  });
  const TransferRecord = IDL.Record({
    'toOwner' : IDL.Principal,
    'transferType' : TransferType,
    'timestamp' : IDL.Int,
    'txHash' : IDL.Opt(IDL.Text),
    'fromOwner' : IDL.Principal,
  });
  const DomainInfo = IDL.Record({
    'tld' : IDL.Text,
    'expiresAt' : IDL.Opt(IDL.Int),
    'domain' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : DomainMetadata,
    'transferHistory' : IDL.Vec(TransferRecord),
    'registeredAt' : IDL.Int,
    'isLifetime' : IDL.Bool,
  });
  const BatchResult = IDL.Record({
    'successful' : IDL.Vec(IDL.Text),
    'failed' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
  });
  const PortfolioStats = IDL.Record({
    'totalValue' : IDL.Nat,
    'totalDomains' : IDL.Nat,
    'recentActivity' : IDL.Vec(TransferRecord),
    'lifetimeDomains' : IDL.Nat,
    'expiringDomains' : IDL.Nat,
    'topTLDs' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  return IDL.Service({
    'batchDomainCheck' : IDL.Func(
        [IDL.Vec(IDL.Text)],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Opt(IDL.Principal)))],
        ['query'],
      ),
    'batchRegisterDomains' : IDL.Func([IDL.Vec(DomainInfo)], [BatchResult], []),
    'batchVerifyOwnership' : IDL.Func(
        [IDL.Vec(IDL.Text), IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Bool))],
        ['query'],
      ),
    'findDomainsBySLD' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'findDomainsByTLD' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'findExactDomain' : IDL.Func(
        [IDL.Text],
        [
          IDL.Opt(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'getAllDomainsBy' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(DomainInfo)],
        ['query'],
      ),
    'getCelebrityDomains' : IDL.Func([], [IDL.Vec(DomainInfo)], ['query']),
    'getCriticalDomains' : IDL.Func([], [IDL.Vec(DomainInfo)], ['query']),
    'getDomainCount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getDomainInfo' : IDL.Func([IDL.Text], [IDL.Opt(DomainInfo)], ['query']),
    'getDomainOwner' : IDL.Func(
        [IDL.Text],
        [IDL.Opt(IDL.Principal)],
        ['query'],
      ),
    'getPortfolioStats' : IDL.Func([IDL.Principal], [PortfolioStats], []),
    'getSystemHealth' : IDL.Func([], [IDL.Text], ['query']),
    'getTotalDomains' : IDL.Func([], [IDL.Nat], ['query']),
    'getVersion' : IDL.Func([], [IDL.Text], ['query']),
    'registerDomain' : IDL.Func([DomainInfo], [Result], []),
    'searchDomains' : IDL.Func(
        [IDL.Text, IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'searchDomainsAdvanced' : IDL.Func(
        [IDL.Text],
        [
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'matchType' : IDL.Text,
              'domain' : IDL.Text,
              'owner' : IDL.Principal,
            })
          ),
        ],
        ['query'],
      ),
    'transferDomain' : IDL.Func(
        [IDL.Text, IDL.Principal, TransferType],
        [Result],
        [],
      ),
    'verifyDomainOwnership' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
