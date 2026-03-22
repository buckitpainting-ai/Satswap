export const idlFactory = ({ IDL }) => {
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const DNSRecord = IDL.Record({
    'ttl' : IDL.Nat,
    'record_type' : IDL.Text,
    'domain' : IDL.Text,
    'value' : IDL.Text,
    'timestamp' : IDL.Int,
    'authority' : IDL.Bool,
  });
  const QueryStats = IDL.Record({
    'avg_response_time_ms' : IDL.Nat,
    'total_queries' : IDL.Nat,
    'cache_misses' : IDL.Nat,
    'cache_hits' : IDL.Nat,
  });
  const Result_4 = IDL.Variant({ 'ok' : IDL.Text, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({ 'ok' : DNSRecord, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Vec(DNSRecord), 'err' : IDL.Text });
  return IDL.Service({
    'addAuthorizedResolver' : IDL.Func([IDL.Principal], [Result], []),
    'clearExpiredRecords' : IDL.Func([], [Result_1], []),
    'getCachedDomains' : IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
    'getDNSRecord' : IDL.Func([IDL.Text], [IDL.Opt(DNSRecord)], ['query']),
    'getResolverInfo' : IDL.Func(
        [],
        [
          IDL.Record({
            'authorized_resolvers' : IDL.Vec(IDL.Principal),
            'canister_id' : IDL.Text,
            'version' : IDL.Text,
            'cached_domains' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getResolverStats' : IDL.Func([], [QueryStats], ['query']),
    'healthCheck' : IDL.Func(
        [],
        [
          IDL.Record({
            'status' : IDL.Text,
            'uptime' : IDL.Int,
            'cache_size' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'migrateDomain' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result_4], []),
    'resolveAndTrack' : IDL.Func([IDL.Text], [Result_2], []),
    'resolveBulk' : IDL.Func(
        [IDL.Vec(IDL.Text)],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Opt(DNSRecord)))],
        ['query'],
      ),
    'resolveByType' : IDL.Func([IDL.Text, IDL.Text], [Result_3], ['query']),
    'resolveDomain' : IDL.Func([IDL.Text], [Result_2], ['query']),
    'updateBulkDNS' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Text, IDL.Nat))],
        [Result_1],
        [],
      ),
    'updateDNSRecord' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result],
        [],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
