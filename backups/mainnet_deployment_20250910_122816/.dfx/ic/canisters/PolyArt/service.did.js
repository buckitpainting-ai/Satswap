export const idlFactory = ({ IDL }) => {
  const Result_12 = IDL.Variant({
    'ok' : IDL.Record({ 'successCount' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_7 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_11 = IDL.Variant({
    'ok' : IDL.Record({
      'skipped' : IDL.Nat,
      'errors' : IDL.Nat,
      'registered' : IDL.Nat,
    }),
    'err' : IDL.Text,
  });
  const Result = IDL.Variant({ 'ok' : IDL.Null, 'err' : IDL.Text });
  const CreatureType = IDL.Variant({ 'Bear' : IDL.Null, 'Bull' : IDL.Null });
  const RarityTier = IDL.Variant({
    'Epic' : IDL.Null,
    'Rare' : IDL.Null,
    'Legendary' : IDL.Null,
    'Common' : IDL.Null,
  });
  const CanisterCreature = IDL.Record({
    'id' : IDL.Nat,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'accumulated_revenue' : IDL.Nat,
    'staking_multiplier' : IDL.Nat,
    'minted_timestamp' : IDL.Int,
    'trading_fee_discount' : IDL.Nat,
    'creature_type' : CreatureType,
    'last_claim_timestamp' : IDL.Int,
    'is_staked' : IDL.Bool,
    'rarity' : RarityTier,
    'ordinal_id' : IDL.Text,
    'stake_unlock_time' : IDL.Opt(IDL.Int),
  });
  const DomainNFT = IDL.Record({
    'id' : IDL.Nat,
    'tld' : IDL.Text,
    'purchase_price' : IDL.Nat,
    'dns_records' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'domain' : IDL.Text,
    'image_url' : IDL.Text,
    'owner' : IDL.Principal,
    'metadata' : IDL.Text,
    'last_resolution_check' : IDL.Int,
    'transfer_count' : IDL.Nat,
    'expiry_timestamp' : IDL.Opt(IDL.Int),
    'registrar' : IDL.Principal,
    'registration_timestamp' : IDL.Int,
    'is_lifetime' : IDL.Bool,
  });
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
  const Result_10 = IDL.Variant({
    'ok' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
    'err' : IDL.Text,
  });
  const Result_9 = IDL.Variant({ 'ok' : NFT, 'err' : IDL.Text });
  const Result_8 = IDL.Variant({ 'ok' : IDL.Principal, 'err' : IDL.Text });
  const Result_4 = IDL.Variant({
    'ok' : IDL.Record({ 'tokenId' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_5 = IDL.Variant({
    'ok' : IDL.Record({ 'tokenIds' : IDL.Vec(IDL.Nat), 'count' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_3 = IDL.Variant({
    'ok' : IDL.Record({
      'tokenId' : IDL.Nat,
      'price' : IDL.Nat,
      'transactionId' : IDL.Text,
    }),
    'err' : IDL.Text,
  });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({ 'recovered' : IDL.Nat, 'skipped' : IDL.Nat }),
    'err' : IDL.Text,
  });
  const Result_1 = IDL.Variant({
    'ok' : IDL.Record({
      'records' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
      'owner' : IDL.Principal,
    }),
    'err' : IDL.Text,
  });
  return IDL.Service({
    'batchSetDNSRecords' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Text))],
        [Result_12],
        [],
      ),
    'batchUpdateDomainImages' : IDL.Func(
        [IDL.Vec(IDL.Tuple(IDL.Nat, IDL.Text))],
        [Result_7],
        [],
      ),
    'bulkRegisterDomainsGlobally' : IDL.Func([], [Result_11], []),
    'calculateRevenueShare' : IDL.Func([IDL.Nat], [IDL.Nat], ['query']),
    'distributeListingRevenue' : IDL.Func(
        [IDL.Text, IDL.Nat, IDL.Text],
        [Result],
        [],
      ),
    'distributeRevenue' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'getAllCanisterCreatures' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, CanisterCreature))],
        ['query'],
      ),
    'getAllDomainNFTs' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getAllDomainsIncludingOld' : IDL.Func(
        [],
        [
          IDL.Record({
            'current_storage' : IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT)),
            'total_count' : IDL.Nat,
            'old_storage' : IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT)),
          }),
        ],
        ['query'],
      ),
    'getAllNFTs' : IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, NFT))], ['query']),
    'getDNSRecords' : IDL.Func([IDL.Text], [Result_10], ['query']),
    'getDomainsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getEcosystemStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalCreatures' : IDL.Nat,
            'lastDistribution' : IDL.Int,
            'totalHolders' : IDL.Nat,
            'totalRevenue' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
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
    'getOldStorageDomains' : IDL.Func(
        [],
        [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))],
        ['query'],
      ),
    'getPortalDomains' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalDomains' : IDL.Nat,
            'featuredDomains' : IDL.Vec(
              IDL.Record({
                'tld' : IDL.Text,
                'domain' : IDL.Text,
                'description' : IDL.Text,
              })
            ),
            'tldCounts' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
          }),
        ],
        ['query'],
      ),
    'getPortalStats' : IDL.Func(
        [],
        [
          IDL.Record({
            'totalDomains' : IDL.Nat,
            'totalTLDs' : IDL.Nat,
            'recentDomains' : IDL.Vec(
              IDL.Record({
                'tld' : IDL.Text,
                'domain' : IDL.Text,
                'timestamp' : IDL.Int,
              })
            ),
            'totalOwners' : IDL.Nat,
          }),
        ],
        ['query'],
      ),
    'getTLDStats' : IDL.Func(
        [],
        [
          IDL.Vec(
            IDL.Tuple(
              IDL.Text,
              IDL.Record({ 'featured' : IDL.Bool, 'count' : IDL.Nat }),
            )
          ),
        ],
        ['query'],
      ),
    'getTradingDiscount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'http_request' : IDL.Func(
        [
          IDL.Record({
            'url' : IDL.Text,
            'method' : IDL.Text,
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
          }),
        ],
        [
          IDL.Record({
            'body' : IDL.Vec(IDL.Nat8),
            'headers' : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            'streaming_strategy' : IDL.Opt(
              IDL.Record({ 'callback' : IDL.Func([], [], []) })
            ),
            'status_code' : IDL.Nat16,
          }),
        ],
        ['query'],
      ),
    'icrc7_metadata' : IDL.Func([IDL.Nat], [Result_9], ['query']),
    'icrc7_owner_of' : IDL.Func([IDL.Nat], [Result_8], ['query']),
    'isDomainAvailable' : IDL.Func([IDL.Text], [IDL.Bool], ['query']),
    'mint' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Nat],
        [Result_7],
        [],
      ),
    'mintBitcoinOrdinal' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_7],
        [],
      ),
    'mintCanisterCreature' : IDL.Func(
        [IDL.Principal, CreatureType, RarityTier, IDL.Text, IDL.Text, IDL.Text],
        [Result_7],
        [],
      ),
    'mintDomain' : IDL.Func(
        [
          IDL.Principal,
          IDL.Text,
          IDL.Text,
          IDL.Nat,
          IDL.Bool,
          IDL.Text,
          IDL.Text,
        ],
        [Result_4],
        [],
      ),
    'mintDomainsBulk' : IDL.Func(
        [
          IDL.Principal,
          IDL.Vec(
            IDL.Record({
              'tld' : IDL.Text,
              'purchase_price' : IDL.Nat,
              'domain' : IDL.Text,
              'image_url' : IDL.Text,
              'metadata' : IDL.Text,
              'is_lifetime' : IDL.Bool,
            })
          ),
          IDL.Text,
        ],
        [Result_5],
        [],
      ),
    'mintLaunchCanisterCreature' : IDL.Func(
        [
          IDL.Record({
            'image_url' : IDL.Text,
            'owner' : IDL.Record({ 'principal' : IDL.Text }),
            'metadata' : IDL.Text,
            'creature_type' : CreatureType,
            'rarity' : RarityTier,
            'ordinal_id' : IDL.Text,
          }),
        ],
        [Result_4],
        [],
      ),
    'purchaseDomain' : IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Bool],
        [Result_3],
        [],
      ),
    'recordEcosystemRevenue' : IDL.Func([IDL.Nat], [Result], []),
    'recoverDomainsFromOldStorage' : IDL.Func([], [Result_2], []),
    'resolveDomain' : IDL.Func([IDL.Text], [Result_1], ['query']),
    'searchDomains' : IDL.Func(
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
    'setDNSRecord' : IDL.Func([IDL.Text, IDL.Text, IDL.Text], [Result], []),
    'setEcosystemDomainRouting' : IDL.Func([IDL.Text, IDL.Text], [Result], []),
    'stakeCanisterCreature' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'transferCanisterCreature' : IDL.Func(
        [IDL.Nat, IDL.Principal],
        [Result],
        [],
      ),
    'transferDomain' : IDL.Func([IDL.Nat, IDL.Principal], [Result], []),
    'updateDomainImage' : IDL.Func([IDL.Nat, IDL.Text], [Result], []),
    'verifyDomainOwnership' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
