// =========================================================================
// POLYGLOT.FI — Canister IDL Factories (Production)
// Candid interface definitions for all ecosystem canisters.
// Generated from Motoko source files.
// =========================================================================
(function () {
  'use strict';

  // Resolve IDL namespace from @dfinity CDN or Plug wallet extension
  function getIDL() {
    if (window.ic && window.ic.candid && window.ic.candid.IDL) return window.ic.candid.IDL;
    if (window.IDL) return window.IDL;
    // Fallback: try to find IDL on any loaded @dfinity module
    try {
      if (window.ic && window.ic.agent) {
        const mod = window.ic.agent;
        if (mod.IDL) return mod.IDL;
      }
    } catch (_) { /* noop */ }
    return null;
  }

  // ─── ICRC-1 Ledger (standard interface) ────────────────────────────
  function icrc1LedgerIdlFactory({ IDL }) {
    const Account = IDL.Record({
      owner: IDL.Principal,
      subaccount: IDL.Opt(IDL.Vec(IDL.Nat8))
    });
    const TransferArgs = IDL.Record({
      from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
      to: Account,
      amount: IDL.Nat,
      fee: IDL.Opt(IDL.Nat),
      memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
      created_at_time: IDL.Opt(IDL.Nat64)
    });
    const TransferError = IDL.Variant({
      BadFee: IDL.Record({ expected_fee: IDL.Nat }),
      BadBurn: IDL.Record({ min_burn_amount: IDL.Nat }),
      InsufficientFunds: IDL.Record({ balance: IDL.Nat }),
      TooOld: IDL.Null,
      CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
      Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
      TemporarilyUnavailable: IDL.Null,
      GenericError: IDL.Record({ error_code: IDL.Nat, message: IDL.Text })
    });
    const TransferResult = IDL.Variant({ Ok: IDL.Nat, Err: TransferError });
    const MetadataValue = IDL.Variant({
      Nat: IDL.Nat, Int: IDL.Int, Text: IDL.Text, Blob: IDL.Vec(IDL.Nat8)
    });
    return IDL.Service({
      icrc1_name: IDL.Func([], [IDL.Text], ['query']),
      icrc1_symbol: IDL.Func([], [IDL.Text], ['query']),
      icrc1_decimals: IDL.Func([], [IDL.Nat8], ['query']),
      icrc1_fee: IDL.Func([], [IDL.Nat], ['query']),
      icrc1_total_supply: IDL.Func([], [IDL.Nat], ['query']),
      icrc1_balance_of: IDL.Func([Account], [IDL.Nat], ['query']),
      icrc1_transfer: IDL.Func([TransferArgs], [TransferResult], []),
      icrc1_metadata: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))], ['query']),
      icrc1_supported_standards: IDL.Func([], [IDL.Vec(IDL.Record({ name: IDL.Text, url: IDL.Text }))], ['query']),
      icrc1_minting_account: IDL.Func([], [IDL.Opt(Account)], ['query'])
    });
  }

  // ─── NFT Marketplace ───────────────────────────────────────────────
  function nftMarketplaceIdlFactory({ IDL }) {
    const Listing = IDL.Record({
      id: IDL.Nat,
      nftId: IDL.Nat,
      price: IDL.Nat,
      seller: IDL.Principal,
      is_moderated: IDL.Bool
    });
    const Result = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
    return IDL.Service({
      listNFT: IDL.Func([IDL.Nat, IDL.Nat], [Result], []),
      buyNFT: IDL.Func([IDL.Nat], [Result], []),
      removeListing: IDL.Func([IDL.Nat], [IDL.Text], []),
      getListings: IDL.Func([], [IDL.Vec(Listing)], ['query'])
    });
  }

  // ─── PolyArt (NFTs, Domains, CanisterCreatures, Stablecoins) ──────
  function polyartIdlFactory({ IDL }) {
    const CreatureType = IDL.Variant({ Bull: IDL.Null, Bear: IDL.Null });
    const RarityTier = IDL.Variant({
      Common: IDL.Null, Rare: IDL.Null, Epic: IDL.Null, Legendary: IDL.Null
    });
    const NFT = IDL.Record({
      id: IDL.Nat, owner: IDL.Principal, artist: IDL.Principal,
      royalty: IDL.Nat, metadata: IDL.Text, image_url: IDL.Text,
      is_bitcoin_ordinal: IDL.Bool, ordinal_id: IDL.Opt(IDL.Text)
    });
    const CanisterCreature = IDL.Record({
      id: IDL.Nat, owner: IDL.Principal, creature_type: CreatureType,
      rarity: RarityTier, metadata: IDL.Text, image_url: IDL.Text,
      ordinal_id: IDL.Text, minted_timestamp: IDL.Int,
      trading_fee_discount: IDL.Nat, accumulated_revenue: IDL.Nat,
      staking_multiplier: IDL.Nat, last_claim_timestamp: IDL.Int,
      is_staked: IDL.Bool, stake_unlock_time: IDL.Opt(IDL.Int)
    });
    const DomainNFT = IDL.Record({
      id: IDL.Nat, owner: IDL.Principal, domain: IDL.Text, tld: IDL.Text,
      registrar: IDL.Principal, registration_timestamp: IDL.Int,
      expiry_timestamp: IDL.Opt(IDL.Int), metadata: IDL.Text,
      image_url: IDL.Text, purchase_price: IDL.Nat, is_lifetime: IDL.Bool,
      transfer_count: IDL.Nat, last_resolution_check: IDL.Int,
      dns_records: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
    });
    const WisemanTransferType = IDL.Variant({
      Sale: IDL.Nat, Transfer: IDL.Null, Gift: IDL.Null, Inheritance: IDL.Null
    });
    const WisemanTransferRecord = IDL.Record({
      from: IDL.Principal, to: IDL.Principal,
      timestamp: IDL.Int, transferType: WisemanTransferType
    });
    const WisemanDomainMetadata = IDL.Record({
      description: IDL.Text, category: IDL.Text,
      tags: IDL.Vec(IDL.Text), customData: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
    });
    const WisemanDomainInfo = IDL.Record({
      domain: IDL.Text, tld: IDL.Text, owner: IDL.Principal,
      registeredAt: IDL.Int, expiresAt: IDL.Opt(IDL.Int), isLifetime: IDL.Bool,
      metadata: WisemanDomainMetadata,
      transferHistory: IDL.Vec(WisemanTransferRecord)
    });
    const WisemanPortfolioStats = IDL.Record({
      totalDomains: IDL.Nat, lifetimeDomains: IDL.Nat,
      expiringDomains: IDL.Nat, totalValue: IDL.Nat,
      topTLDs: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat)),
      recentActivity: IDL.Vec(WisemanTransferRecord)
    });
    const MintCreatureParams = IDL.Record({
      owner: IDL.Record({ principal: IDL.Text }),
      creature_type: CreatureType, rarity: RarityTier,
      metadata: IDL.Text, image_url: IDL.Text, ordinal_id: IDL.Text
    });
    const TokenIdentifier = IDL.Variant({
      NexusAI: IDL.Null, NexusStable: IDL.Null, SYNAPSES: IDL.Null
    });
    const Account = IDL.Record({
      owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8))
    });
    const TransferArgs = IDL.Record({
      from_subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)),
      to: Account, amount: IDL.Nat, fee: IDL.Opt(IDL.Nat),
      memo: IDL.Opt(IDL.Vec(IDL.Nat8)),
      created_at_time: IDL.Opt(IDL.Nat64)
    });
    const TransferResult = IDL.Variant({
      Ok: IDL.Nat,
      Err: IDL.Variant({
        BadFee: IDL.Record({ expected_fee: IDL.Nat }),
        InsufficientFunds: IDL.Record({ balance: IDL.Nat }),
        TooOld: IDL.Null,
        CreatedInFuture: IDL.Record({ ledger_time: IDL.Nat64 }),
        Duplicate: IDL.Record({ duplicate_of: IDL.Nat }),
        TemporarilyUnavailable: IDL.Null,
        GenericError: IDL.Record({ error_code: IDL.Nat, message: IDL.Text })
      })
    });
    const ResultUnit = IDL.Variant({ ok: IDL.Null, err: IDL.Text });
    const ResultNat = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
    const ResultText = IDL.Variant({ ok: IDL.Text, err: IDL.Text });

    return IDL.Service({
      // NFT operations
      mint: IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Nat],
        [ResultNat], []
      ),
      mintBitcoinOrdinal: IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [ResultNat], []
      ),
      icrc7_metadata: IDL.Func([IDL.Nat], [IDL.Variant({ ok: NFT, err: IDL.Text })], ['query']),
      icrc7_owner_of: IDL.Func([IDL.Nat], [IDL.Variant({ ok: IDL.Principal, err: IDL.Text })], ['query']),
      getAllNFTs: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, NFT))], ['query']),

      // CanisterCreatures
      mintCanisterCreature: IDL.Func(
        [IDL.Principal, CreatureType, RarityTier, IDL.Text, IDL.Text, IDL.Text],
        [ResultNat], []
      ),
      mintLaunchCanisterCreature: IDL.Func(
        [MintCreatureParams],
        [IDL.Variant({ ok: IDL.Record({ tokenId: IDL.Nat }), err: IDL.Text })], []
      ),
      getAllCanisterCreatures: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Nat, CanisterCreature))], ['query']),
      getTradingDiscount: IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
      stakeCanisterCreature: IDL.Func([IDL.Nat, IDL.Nat], [ResultUnit], []),
      transferCanisterCreature: IDL.Func([IDL.Nat, IDL.Principal], [ResultUnit], []),
      getLimitedEditionInfo: IDL.Func(
        [], [IDL.Record({ total: IDL.Nat, minted: IDL.Nat, remaining: IDL.Nat })], ['query']
      ),
      getEcosystemStats: IDL.Func(
        [],
        [IDL.Record({
          totalRevenue: IDL.Nat, totalHolders: IDL.Nat,
          totalCreatures: IDL.Nat, lastDistribution: IDL.Int
        })],
        ['query']
      ),
      recordEcosystemRevenue: IDL.Func([IDL.Nat], [ResultUnit], []),
      distributeRevenue: IDL.Func([IDL.Nat, IDL.Text], [ResultUnit], []),
      distributeListingRevenue: IDL.Func([IDL.Text, IDL.Nat, IDL.Text], [ResultUnit], []),

      // Domain operations
      purchaseDomain: IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Bool],
        [IDL.Variant({
          ok: IDL.Record({ tokenId: IDL.Nat, transactionId: IDL.Text, price: IDL.Nat }),
          err: IDL.Text
        })], []
      ),
      isDomainAvailable: IDL.Func([IDL.Text, IDL.Text], [IDL.Bool], ['query']),
      getDomainInfo: IDL.Func([IDL.Text], [IDL.Opt(WisemanDomainInfo)], ['query']),
      getAllDomainsBy: IDL.Func([IDL.Principal], [IDL.Vec(WisemanDomainInfo)], ['query']),
      getDomainsByOwner: IDL.Func(
        [IDL.Principal], [IDL.Vec(IDL.Tuple(IDL.Nat, DomainNFT))], ['query']
      ),
      getTotalDomains: IDL.Func([], [IDL.Nat], ['query']),
      searchDomains: IDL.Func(
        [IDL.Text],
        [IDL.Vec(IDL.Record({
          domain: IDL.Text, tld: IDL.Text, owner: IDL.Principal, matchType: IDL.Text
        }))],
        ['query']
      ),
      resolveDomain: IDL.Func(
        [IDL.Text],
        [IDL.Variant({
          ok: IDL.Record({
            records: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
            owner: IDL.Principal
          }),
          err: IDL.Text
        })],
        ['query']
      ),
      setDNSRecord: IDL.Func([IDL.Text, IDL.Text, IDL.Text], [ResultUnit], []),
      transferDomain: IDL.Func([IDL.Nat, IDL.Principal], [ResultUnit], []),
      getPortfolioStats: IDL.Func([IDL.Principal], [WisemanPortfolioStats], []),

      // Nexus Ordinals
      mintNexusOrdinal: IDL.Func(
        [IDL.Text, IDL.Text, IDL.Text, IDL.Text, IDL.Variant({
          ICP: IDL.Null, Ethereum: IDL.Null, Bitcoin: IDL.Null,
          Solana: IDL.Null, Polygon: IDL.Null, Avalanche: IDL.Null
        }), IDL.Opt(IDL.Record({
          domain: IDL.Text, tld: IDL.Text, chain: IDL.Text
        }))],
        [ResultNat], []
      ),
      getNexusOrdinalsByOwner: IDL.Func(
        [IDL.Principal], [IDL.Vec(IDL.Record({
          id: IDL.Nat, owner: IDL.Principal, name: IDL.Text,
          description: IDL.Text, imageUrl: IDL.Text, createdAt: IDL.Int
        }))], ['query']
      ),
      getNexusOrdinalsStats: IDL.Func(
        [],
        [IDL.Record({
          totalMinted: IDL.Nat, totalSupply: IDL.Nat, uniqueOwners: IDL.Nat,
          supportedChains: IDL.Vec(IDL.Text), totalDomainBindings: IDL.Nat
        })],
        ['query']
      ),

      // ICRC-1 token operations (PolyArt hosts NexusAI, NexusStable, Synapses)
      icrc1_balance_of: IDL.Func([TokenIdentifier, Account], [IDL.Nat], ['query']),
      icrc1_transfer: IDL.Func([TokenIdentifier, TransferArgs], [TransferResult], []),
      icrc1_total_supply: IDL.Func([TokenIdentifier], [IDL.Nat], ['query']),
      icrc1_fee: IDL.Func([TokenIdentifier], [IDL.Nat], ['query']),
      icrc1_name: IDL.Func([TokenIdentifier], [IDL.Text], ['query']),
      icrc1_symbol: IDL.Func([TokenIdentifier], [IDL.Text], ['query']),

      // System
      getVersion: IDL.Func([], [IDL.Text], ['query']),
      getSystemHealth: IDL.Func([], [IDL.Text], ['query']),
      getAvailableMethods: IDL.Func([], [IDL.Vec(IDL.Text)], ['query'])
    });
  }

  // ─── ZenSwap DEX ──────────────────────────────────────────────────
  function zenswapIdlFactory({ IDL }) {
    const ChainType = IDL.Variant({ ICP: IDL.Null, Ethereum: IDL.Null, Solana: IDL.Null });
    const SwapResult = IDL.Record({
      txId: IDL.Nat, amountIn: IDL.Nat, amountOut: IDL.Nat,
      fee: IDL.Nat, route: IDL.Vec(IDL.Text)
    });
    const SwapQuote = IDL.Record({
      dex: IDL.Text, amountOut: IDL.Nat, priceImpact: IDL.Float64,
      estimatedGas: IDL.Nat, route: IDL.Vec(IDL.Text)
    });
    const CrossChainTokenInfo = IDL.Record({
      symbol: IDL.Text, name: IDL.Text, decimals: IDL.Nat8,
      totalSupply: IDL.Nat, fee: IDL.Nat, lastUpdated: IDL.Int,
      isActive: IDL.Bool, isVerified: IDL.Bool, logoUrl: IDL.Opt(IDL.Text),
      chain: ChainType, nativeAddress: IDL.Text,
      icpWrappedPrincipal: IDL.Opt(IDL.Principal),
      bridgeSupported: IDL.Bool, liquidityPools: IDL.Vec(IDL.Text),
      marketCap: IDL.Opt(IDL.Nat), volume24h: IDL.Opt(IDL.Nat),
      tokenStandard: IDL.Text,
      metadata: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
    });
    const TokenInfo = IDL.Record({
      principal: IDL.Principal, name: IDL.Text, symbol: IDL.Text,
      decimals: IDL.Nat8, fee: IDL.Nat, logoUrl: IDL.Opt(IDL.Text),
      totalSupply: IDL.Nat, isVerified: IDL.Bool, lastUpdated: IDL.Int,
      standard: IDL.Text,
      metadata: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
      allowanceSupported: IDL.Bool
    });
    const RevenueStats = IDL.Record({
      period: IDL.Text, totalFees: IDL.Nat, totalTransactions: IDL.Nat,
      totalVolume: IDL.Nat, averageFeePerTx: IDL.Float64,
      profitMargin: IDL.Float64,
      topTokenPairs: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Nat)),
      gasOptimizationSavings: IDL.Nat, nexusRoutingSuccessRate: IDL.Float64
    });
    const EcosystemMetrics = IDL.Record({
      dailyActiveUsers: IDL.Nat, totalValueLocked: IDL.Nat,
      averageTransactionTime: IDL.Float64, systemUptime: IDL.Float64,
      revenueGrowthRate: IDL.Float64, userRetentionRate: IDL.Float64,
      marketShare: IDL.Float64
    });
    const ResultText = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
    const ResultNat = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });

    return IDL.Service({
      // Core swaps
      executeSwap: IDL.Func(
        [IDL.Nat, IDL.Text, IDL.Text, IDL.Opt(IDL.Principal)],
        [IDL.Variant({ ok: SwapResult, err: IDL.Text })], []
      ),
      swap: IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat], [ResultText], []
      ),
      swapTokens: IDL.Func([IDL.Text, IDL.Text, IDL.Nat], [ResultNat], []),

      // Quotes & estimation
      getSwapEstimate: IDL.Func(
        [IDL.Principal, IDL.Principal, IDL.Nat], [ResultNat], ['query']
      ),
      getPrice: IDL.Func([IDL.Principal], [IDL.Nat], ['query']),
      getTokenPrice: IDL.Func([IDL.Text, IDL.Text], [ResultNat], []),
      getBestQuoteFromAllDEXs: IDL.Func(
        [IDL.Text, IDL.Text, IDL.Nat],
        [IDL.Variant({
          ok: IDL.Record({
            bestQuote: SwapQuote,
            allQuotes: IDL.Vec(SwapQuote),
            savingsPercent: IDL.Float64
          }),
          err: IDL.Text
        })], []
      ),

      // Token discovery
      getSupportedTokens: IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
      getAllSupportedDexs: IDL.Func([], [IDL.Vec(IDL.Text)], ['query']),
      getAllCrossChainTokens: IDL.Func(
        [], [IDL.Variant({ ok: IDL.Vec(CrossChainTokenInfo), err: IDL.Text })], []
      ),
      getAvailableTokensFromIndexer: IDL.Func(
        [], [IDL.Variant({ ok: IDL.Vec(TokenInfo), err: IDL.Text })], []
      ),
      getVerifiedTokensForSwap: IDL.Func(
        [], [IDL.Variant({ ok: IDL.Vec(TokenInfo), err: IDL.Text })], []
      ),
      searchCrossChainTokens: IDL.Func(
        [IDL.Text], [IDL.Variant({ ok: IDL.Vec(CrossChainTokenInfo), err: IDL.Text })], []
      ),

      // Metrics & stats
      getLiveMetrics: IDL.Func(
        [],
        [IDL.Record({
          transactionsToday: IDL.Nat, activeUsersToday: IDL.Nat,
          nexusOptimizationRate: IDL.Float64,
          averageSavingsDelivered: IDL.Float64,
          systemStatus: IDL.Text
        })],
        ['query']
      ),
      getEcosystemMetrics: IDL.Func([], [EcosystemMetrics], ['query']),
      getRevenueStats: IDL.Func([IDL.Text], [RevenueStats], ['query']),
      getTotalRevenue: IDL.Func(
        [],
        [IDL.Record({
          totalFees: IDL.Nat, dailyRevenue: IDL.Nat,
          weeklyRevenue: IDL.Nat, monthlyRevenue: IDL.Nat,
          gasSavingsDelivered: IDL.Nat, userCount: IDL.Nat,
          transactionCount: IDL.Nat
        })], []
      ),
      getTotalRevenueStats: IDL.Func(
        [],
        [IDL.Record({
          totalFeesCollected: IDL.Nat, totalProfitsDistributed: IDL.Nat,
          profitsReserve: IDL.Nat
        })],
        ['query']
      ),
      getFeeBalance: IDL.Func([], [IDL.Nat], ['query']),

      // Cross-chain
      getBridgeableTokens: IDL.Func(
        [], [IDL.Variant({ ok: IDL.Vec(CrossChainTokenInfo), err: IDL.Text })], []
      ),
      getSupportedCrossChainRoutes: IDL.Func(
        [], [IDL.Variant({ ok: IDL.Vec(IDL.Tuple(ChainType, ChainType)), err: IDL.Text })], []
      ),

      // Utility
      buyPolyHere: IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat],
        [IDL.Variant({
          ok: IDL.Record({
            polyReceived: IDL.Nat, ckbtcToTreasury: IDL.Nat,
            txId: IDL.Nat, message: IDL.Text
          }),
          err: IDL.Text
        })], []
      )
    });
  }

  // ─── ZenLaunch (Launchpad) ─────────────────────────────────────────
  function zenlaunchIdlFactory({ IDL }) {
    const LaunchType = IDL.Variant({
      ICToken: IDL.Null, CrossChainToken: IDL.Null,
      NFTCollection: IDL.Null, BitcoinRune: IDL.Null
    });
    const PaymentToken = IDL.Variant({
      POLY: IDL.Null, ckBTC: IDL.Null, ckETH: IDL.Null,
      ckSOL: IDL.Null, ckUSDC: IDL.Null
    });
    const LaunchedProject = IDL.Record({
      id: IDL.Nat, name: IDL.Text, symbol: IDL.Text,
      owner: IDL.Principal, launchType: LaunchType,
      canisterIds: IDL.Vec(IDL.Principal),
      launchTimestamp: IDL.Int, liquidityAmount: IDL.Nat,
      zenswapPairId: IDL.Opt(IDL.Text),
      marketplaceListingId: IDL.Opt(IDL.Text),
      totalSupply: IDL.Opt(IDL.Nat), isActive: IDL.Bool,
      paymentToken: PaymentToken, feeAmount: IDL.Nat,
      hasWhitelist: IDL.Bool, whitelistAddresses: IDL.Vec(IDL.Principal),
      presaleActive: IDL.Bool, presaleEndTime: IDL.Opt(IDL.Int),
      publicLaunchTime: IDL.Opt(IDL.Int), isInstantLaunch: IDL.Bool,
      targetAmount: IDL.Nat, raisedAmount: IDL.Nat
    });
    const TokenLaunchParams = IDL.Record({
      name: IDL.Text, symbol: IDL.Text, totalSupply: IDL.Nat,
      decimals: IDL.Nat, owner: IDL.Principal,
      paymentToken: PaymentToken, hasWhitelist: IDL.Bool,
      whitelistAddresses: IDL.Vec(IDL.Principal),
      presaleDuration: IDL.Opt(IDL.Nat),
      publicLaunchDelay: IDL.Opt(IDL.Nat)
    });
    const NFTLaunchParams = IDL.Record({
      name: IDL.Text, symbol: IDL.Text, maxSupply: IDL.Nat,
      royaltyRate: IDL.Nat, owner: IDL.Principal,
      paymentToken: PaymentToken, files: IDL.Vec(IDL.Text),
      hasWhitelist: IDL.Bool, whitelistAddresses: IDL.Vec(IDL.Principal),
      presaleDuration: IDL.Opt(IDL.Nat), maxWhitelistMint: IDL.Opt(IDL.Nat)
    });
    const BitcoinRuneParams = IDL.Record({
      name: IDL.Text, symbol: IDL.Text, totalSupply: IDL.Nat,
      divisibility: IDL.Nat, premine: IDL.Nat, owner: IDL.Principal,
      paymentToken: PaymentToken, hasWhitelist: IDL.Bool,
      whitelistAddresses: IDL.Vec(IDL.Principal),
      presaleDuration: IDL.Opt(IDL.Nat),
      publicLaunchDelay: IDL.Opt(IDL.Nat)
    });
    const ResultProject = IDL.Variant({ ok: LaunchedProject, err: IDL.Text });
    const ResultText = IDL.Variant({ ok: IDL.Text, err: IDL.Text });

    return IDL.Service({
      launchICToken: IDL.Func([TokenLaunchParams], [ResultProject], []),
      launchNFTCollection: IDL.Func([NFTLaunchParams], [ResultProject], []),
      launchBitcoinRune: IDL.Func([BitcoinRuneParams], [ResultProject], []),
      getLaunchedProjects: IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
      getAllProjects: IDL.Func([], [IDL.Vec(LaunchedProject)], ['query']),
      getProjectByNumericId: IDL.Func([IDL.Nat], [IDL.Opt(LaunchedProject)], ['query']),
      getProjectsByOwner: IDL.Func([IDL.Principal], [IDL.Vec(LaunchedProject)], ['query']),
      getProjectsByType: IDL.Func([LaunchType], [IDL.Vec(LaunchedProject)], ['query']),
      getTrendingProjects: IDL.Func([IDL.Nat], [IDL.Vec(LaunchedProject)], ['query']),
      searchProjects: IDL.Func([IDL.Text, IDL.Nat], [IDL.Vec(LaunchedProject)], ['query']),
      getStats: IDL.Func(
        [],
        [IDL.Record({
          totalLaunches: IDL.Nat, activeLaunches: IDL.Nat,
          totalTokensLaunched: IDL.Nat, totalNFTsLaunched: IDL.Nat,
          totalRunesLaunched: IDL.Nat, totalCrossChainLaunched: IDL.Nat,
          totalFeesCollected: IDL.Nat
        })],
        ['query']
      ),
      getLaunchStats: IDL.Func(
        [],
        [IDL.Record({
          totalLaunches: IDL.Nat, activeLaunches: IDL.Nat,
          totalTokensLaunched: IDL.Nat, totalNFTsLaunched: IDL.Nat,
          totalRunesLaunched: IDL.Nat, totalCrossChainLaunched: IDL.Nat,
          totalFeesCollected: IDL.Nat
        })],
        ['query']
      ),
      addToWhitelist: IDL.Func([IDL.Principal, IDL.Vec(IDL.Principal)], [ResultText], []),
      removeFromWhitelist: IDL.Func([IDL.Principal, IDL.Vec(IDL.Principal)], [ResultText], []),
      isWhitelisted: IDL.Func([IDL.Principal, IDL.Principal], [IDL.Bool], ['query']),
      togglePresale: IDL.Func([IDL.Principal, IDL.Bool], [ResultText], []),
      distributeProfits: IDL.Func([], [IDL.Variant({ ok: IDL.Nat, err: IDL.Text })], [])
    });
  }

  // ─── Crosschain Indexer ────────────────────────────────────────────
  function crosschainIndexerIdlFactory({ IDL }) {
    const ChainType = IDL.Variant({ ICP: IDL.Null, Ethereum: IDL.Null, Solana: IDL.Null });
    const CrossChainTokenInfo = IDL.Record({
      symbol: IDL.Text, name: IDL.Text, decimals: IDL.Nat8,
      totalSupply: IDL.Nat, fee: IDL.Nat, lastUpdated: IDL.Int,
      isActive: IDL.Bool, isVerified: IDL.Bool, logoUrl: IDL.Opt(IDL.Text),
      chain: ChainType, nativeAddress: IDL.Text,
      icpWrappedPrincipal: IDL.Opt(IDL.Principal),
      bridgeSupported: IDL.Bool, liquidityPools: IDL.Vec(IDL.Text),
      marketCap: IDL.Opt(IDL.Nat), volume24h: IDL.Opt(IDL.Nat),
      tokenStandard: IDL.Text,
      metadata: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
    });
    const BridgeStatus = IDL.Variant({
      Pending: IDL.Null, Processing: IDL.Null,
      Completed: IDL.Null, Failed: IDL.Text
    });
    const BridgeOperation = IDL.Record({
      id: IDL.Text, fromChain: ChainType, toChain: ChainType,
      fromToken: IDL.Text, toToken: IDL.Text,
      fromAddress: IDL.Text, toAddress: IDL.Text,
      amount: IDL.Nat, status: BridgeStatus, timestamp: IDL.Int,
      txHash: IDL.Opt(IDL.Text), fee: IDL.Nat
    });
    return IDL.Service({
      getAllCrossChainTokens: IDL.Func([], [IDL.Vec(CrossChainTokenInfo)], ['query']),
      getTokensByChain: IDL.Func([ChainType], [IDL.Vec(CrossChainTokenInfo)], ['query']),
      searchCrossChainTokens: IDL.Func([IDL.Text], [IDL.Vec(CrossChainTokenInfo)], ['query']),
      getBridgeableTokens: IDL.Func([], [IDL.Vec(CrossChainTokenInfo)], ['query']),
      getWrappedTokenPairs: IDL.Func(
        [], [IDL.Vec(IDL.Tuple(CrossChainTokenInfo, CrossChainTokenInfo))], ['query']
      ),
      initiateCrossChainSwap: IDL.Func(
        [ChainType, IDL.Text, ChainType, IDL.Text, IDL.Text, IDL.Text, IDL.Nat],
        [IDL.Variant({ ok: BridgeOperation, err: IDL.Text })], []
      ),
      getBridgeStatus: IDL.Func(
        [IDL.Text], [IDL.Variant({ ok: BridgeOperation, err: IDL.Text })], []
      ),
      getSupportedBridgeRoutes: IDL.Func([], [IDL.Vec(IDL.Tuple(ChainType, ChainType))], []),
      getStats: IDL.Func(
        [],
        [IDL.Record({
          totalTokens: IDL.Nat, icpTokens: IDL.Nat,
          ethereumTokens: IDL.Nat, solanaTokens: IDL.Nat,
          bridgeableTokens: IDL.Nat, lastEthereumScan: IDL.Int,
          lastSolanaScan: IDL.Int, scanInProgress: IDL.Bool
        })],
        ['query']
      ),
      health: IDL.Func(
        [],
        [IDL.Record({
          status: IDL.Text, version: IDL.Text,
          totalTokens: IDL.Nat, lastActivity: IDL.Int
        })],
        ['query']
      )
    });
  }

  // ─── Poly Wallet (P2P Payments) ───────────────────────────────────
  function polyWalletIdlFactory({ IDL }) {
    const Location = IDL.Record({
      country: IDL.Text, state: IDL.Opt(IDL.Text), city: IDL.Opt(IDL.Text)
    });
    const RequestStatus = IDL.Variant({
      Open: IDL.Null, Accepted: IDL.Null, PaymentSent: IDL.Null,
      PaymentConfirmed: IDL.Null, TokensReleased: IDL.Null,
      Completed: IDL.Null, Disputed: IDL.Null, Cancelled: IDL.Null
    });
    const PaymentRequest = IDL.Record({
      id: IDL.Text, buyer: IDL.Principal, tokenPrincipal: IDL.Principal,
      amount: IDL.Nat, fiatAmount: IDL.Nat, currency: IDL.Text,
      paymentMethods: IDL.Vec(IDL.Text), location: Location,
      maxFeePercent: IDL.Nat, timeoutMinutes: IDL.Nat, createdAt: IDL.Int,
      status: RequestStatus, acceptedBy: IDL.Opt(IDL.Principal),
      completedAt: IDL.Opt(IDL.Int),
      metadata: IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))
    });
    const ResultText = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
    return IDL.Service({
      getSupportedTokens: IDL.Func([], [IDL.Vec(IDL.Principal)], ['query']),
      postBuyRequest: IDL.Func(
        [IDL.Principal, IDL.Nat, IDL.Nat, IDL.Text, IDL.Vec(IDL.Text),
         Location, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))],
        [ResultText], []
      ),
      acceptRequest: IDL.Func([IDL.Text], [ResultText], []),
      confirmPaymentReceived: IDL.Func([IDL.Text], [ResultText], []),
      getOpenRequests: IDL.Func([], [IDL.Vec(PaymentRequest)], ['query']),
      getUserRequests: IDL.Func([IDL.Principal], [IDL.Vec(PaymentRequest)], ['query']),
      getPlatformStats: IDL.Func(
        [],
        [IDL.Record({
          totalVolume: IDL.Nat, totalFees: IDL.Nat,
          activeRequests: IDL.Nat, completedRequests: IDL.Nat,
          validatorCount: IDL.Nat
        })],
        ['query']
      ),
      getBalance: IDL.Func([IDL.Principal, IDL.Text], [IDL.Nat], []),
      getPrice: IDL.Func([IDL.Principal], [IDL.Nat], []),
      getUniversalPortfolio: IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat, IDL.Nat))], []
      ),
      discoverUserTokens: IDL.Func(
        [IDL.Principal],
        [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text, IDL.Nat))], []
      )
    });
  }

  // ─── CC Chain Fusion Canister (native BTC wallet) ──────────────────
  function ccChainFusionIdlFactory({ IDL }) {
    const TextResult = IDL.Variant({ Ok: IDL.Text, Err: IDL.Text });
    return IDL.Service({
      get_user_btc_address:  IDL.Func([], [TextResult], []),
      claim_btc_utxos:       IDL.Func([IDL.Text, IDL.Text], [TextResult], []),
      fund_inscription_address: IDL.Func([IDL.Text, IDL.Nat64, IDL.Text], [TextResult], []),
      get_btc_balance:       IDL.Func([IDL.Text], [IDL.Nat64], ['query'])
    });
  }

  // ─── Generic/minimal IDL for AI & Bitcoin canisters ────────────────
  function genericCanisterIdlFactory({ IDL }) {
    return IDL.Service({
      getVersion: IDL.Func([], [IDL.Text], ['query']),
      getSystemHealth: IDL.Func([], [IDL.Text], ['query'])
    });
  }

  // ═══════════════════════════════════════════════════════════════════
  // Registry: canisterId → IDL factory
  // ═══════════════════════════════════════════════════════════════════
  const IDL_REGISTRY = {
    // PolyArt (NFTs, Domains, CanisterCreatures, Stablecoins)
    'vzfue-giaaa-aaaao-a4oya-cai': polyartIdlFactory,
    // NFT Marketplace
    'hjvku-2qaaa-aaaan-qz5xa-cai': nftMarketplaceIdlFactory,
    // ZenSwap DEX
    'gy7ul-cyaaa-aaaan-qz5sq-cai': zenswapIdlFactory,
    // ZenLaunch (Launchpad)
    'g76s7-paaaa-aaaan-qz5sa-cai': zenlaunchIdlFactory,
    // Poly Wallet (P2P Payments)
    'ftjci-eaaaa-aaaan-qz5ya-cai': polyWalletIdlFactory,
    // Crosschain Indexer
    'hsqwr-aiaaa-aaaan-qz5vq-cai': crosschainIndexerIdlFactory,
    // Token Indexer (uses same interface as crosschain)
    'fuie4-jyaaa-aaaan-qz5yq-cai': crosschainIndexerIdlFactory,
    // Ledger canisters (ICRC-1 standard)
    'gw5zd-ziaaa-aaaan-qz5tq-cai': icrc1LedgerIdlFactory,  // ckBTC
    'h3t5n-waaaa-aaaan-qz5ua-cai': icrc1LedgerIdlFactory,  // ckETH
    'hvrqf-nqaaa-aaaan-qz5va-cai': icrc1LedgerIdlFactory,  // ckUSDC
    'h4s3z-3yaaa-aaaan-qz5uq-cai': icrc1LedgerIdlFactory,  // ckSOL
    '7a67z-jqaaa-aaaan-qz7na-cai': icrc1LedgerIdlFactory,  // ckDOGE
    '7syia-faaaa-aaaan-qz7oa-cai': icrc1LedgerIdlFactory,  // ckLTC
    '7h7zn-eiaaa-aaaan-qz7nq-cai': icrc1LedgerIdlFactory,  // DOGNX mining
    '7vzou-iyaaa-aaaan-qz7oq-cai': icrc1LedgerIdlFactory,  // LTCNX mining
    // AI Canister (minimal)
    'sjfbb-7iaaa-aaaan-qz6hq-cai': genericCanisterIdlFactory,
    // Bitcoin L2 (minimal)
    'qb76e-niaaa-aaaan-qz6lq-cai': genericCanisterIdlFactory,
    // CC Chain Fusion Canister (native Bitcoin wallet — claim_btc_utxos)
    'ohphf-rqaaa-aaaan-q5avq-cai': ccChainFusionIdlFactory,
    // DNS Resolver
    'hhxh4-baaaa-aaaan-qz5wa-cai': genericCanisterIdlFactory,
    // Analytics
    'gr47x-uqaaa-aaaan-qz5ta-cai': genericCanisterIdlFactory,
    // WisemanGovern
    'xk2xe-oqaaa-aaaao-a4owq-cai': genericCanisterIdlFactory,
    // ZenSlots
    'f5lpa-7qaaa-aaaan-qz5za-cai': genericCanisterIdlFactory,
    // JackpotNest
    'hawbi-myaaa-aaaan-qz5wq-cai': genericCanisterIdlFactory,
    // POLY Token
    'xn3rq-diaaa-aaaao-a4owa-cai': icrc1LedgerIdlFactory
  };

  // Expose globally
  window.CANISTER_IDL = {
    registry: IDL_REGISTRY,
    factories: {
      icrc1Ledger: icrc1LedgerIdlFactory,
      nftMarketplace: nftMarketplaceIdlFactory,
      polyart: polyartIdlFactory,
      zenswap: zenswapIdlFactory,
      zenlaunch: zenlaunchIdlFactory,
      crosschainIndexer: crosschainIndexerIdlFactory,
      polyWallet: polyWalletIdlFactory,
      ccChainFusion: ccChainFusionIdlFactory,
      generic: genericCanisterIdlFactory
    },
    getIDL: getIDL
  };

})();
