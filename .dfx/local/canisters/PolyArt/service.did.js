export const idlFactory = ({ IDL }) => {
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
  const Result_5 = IDL.Variant({
    'ok' : IDL.Record({ 'creatures' : IDL.Vec(CanisterCreature) }),
    'err' : IDL.Text,
  });
  const Result_4 = IDL.Variant({ 'ok' : NFT, 'err' : IDL.Text });
  const Result_3 = IDL.Variant({ 'ok' : IDL.Principal, 'err' : IDL.Text });
  const Result_1 = IDL.Variant({ 'ok' : IDL.Nat, 'err' : IDL.Text });
  const Result_2 = IDL.Variant({
    'ok' : IDL.Record({ 'tokenId' : IDL.Nat }),
    'err' : IDL.Text,
  });
  return IDL.Service({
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
    'getAllNFTs' : IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, NFT))], ['query']),
    'getDomainsByOwner' : IDL.Func(
        [IDL.Principal],
        [IDL.Vec(DomainNFT)],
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
    'getTradingDiscount' : IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
    'getUserCanisterCreatures' : IDL.Func([IDL.Text], [Result_5], ['query']),
    'icrc7_metadata' : IDL.Func([IDL.Nat], [Result_4], ['query']),
    'icrc7_owner_of' : IDL.Func([IDL.Nat], [Result_3], ['query']),
    'isDomainAvailable' : IDL.Func([IDL.Text], [IDL.Bool], ['query']),
    'mint' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'mintBitcoinOrdinal' : IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [Result_1],
        [],
      ),
    'mintCanisterCreature' : IDL.Func(
        [IDL.Principal, CreatureType, RarityTier, IDL.Text, IDL.Text, IDL.Text],
        [Result_1],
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
        [Result_1],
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
        [Result_2],
        [],
      ),
    'purchaseCanisterCreature' : IDL.Func(
        [IDL.Nat, IDL.Text, CreatureType, RarityTier, IDL.Float64],
        [Result_1],
        [],
      ),
    'recordEcosystemRevenue' : IDL.Func([IDL.Nat], [Result], []),
    'stakeCanisterCreature' : IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
    'transferCanisterCreature' : IDL.Func(
        [IDL.Nat, IDL.Principal],
        [Result],
        [],
      ),
    'transferDomain' : IDL.Func([IDL.Text, IDL.Principal], [Result], []),
    'verifyDomainOwnership' : IDL.Func(
        [IDL.Text, IDL.Principal],
        [IDL.Bool],
        ['query'],
      ),
  });
};
export const init = ({ IDL }) => { return []; };
