/**
 * platform-service.js — Actor wrapper for sol_token_platform_canister
 * Includes full Candid IDL and helper methods.
 */
window.APP = window.APP || {};

window.APP.PlatformService = (function () {
  'use strict';

  const C = window.APP.CONSTANTS;

  // ── Candid IDL ──────────────────────────────────────────────────────────────

  function createIDL(IDL) {
    const Tier = IDL.Variant({
      Starter  : IDL.Null,
      Standard : IDL.Null,
      Premium  : IDL.Null,
    });

    const PaymentToken = IDL.Variant({
      ICP          : IDL.Null,
      ckSOL        : IDL.Null,
      ckBTC        : IDL.Null,
      ckUSDC       : IDL.Null,
      ckETH        : IDL.Null,
      NEXUS_AI     : IDL.Null,
      NEXUS_STABLE : IDL.Null,
      POLY         : IDL.Null,
      SYNAPSES     : IDL.Null,
    });

    const TokenMeta = IDL.Record({
      name          : IDL.Text,
      symbol        : IDL.Text,
      totalSupply   : IDL.Nat,
      decimals      : IDL.Nat8,
      description   : IDL.Text,
      websiteUrl    : IDL.Text,
      twitterHandle : IDL.Text,
      telegramLink  : IDL.Text,
      discordLink   : IDL.Text,
      logoUrl       : IDL.Text,
    });

    const TokenRecord = IDL.Record({
      id                 : IDL.Nat,
      meta               : TokenMeta,
      tier               : Tier,
      creatorPrincipal   : IDL.Principal,
      solMintAddress     : IDL.Text,
      icpCanisterId      : IDL.Opt(IDL.Principal),
      zenswapListed      : IDL.Bool,
      createdAt          : IDL.Int,
      paymentToken       : PaymentToken,
      paymentAmountRaw   : IDL.Nat,

    });

    const CreatorSettings = IDL.Record({
      transferFeeBps : IDL.Nat,
      buyFeeBps      : IDL.Nat,
      sellFeeBps     : IDL.Nat,
      feeRecipient   : IDL.Principal,
      locked         : IDL.Bool,
    });

    const TicketStatus = IDL.Variant({
      Open       : IDL.Null,
      InProgress : IDL.Null,
      Resolved   : IDL.Null,
    });

    const SupportTicket = IDL.Record({
      id         : IDL.Nat,
      caller     : IDL.Principal,
      subject    : IDL.Text,
      message    : IDL.Text,
      tokenId    : IDL.Opt(IDL.Nat),
      status     : TicketStatus,
      createdAt  : IDL.Int,
      adminNotes : IDL.Text,
    });

    const NatResult = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
    const TextResult = IDL.Variant({ ok: IDL.Text, err: IDL.Text });

    const FeeQuote = IDL.Record({
      paymentToken : PaymentToken,
      amount       : IDL.Nat,
      usdCents     : IDL.Nat,
      validForSecs : IDL.Nat,
    });

    const CreateResult = IDL.Variant({
      ok  : TokenRecord,
      err : IDL.Text,
    });

    const SimpleResult = IDL.Variant({
      ok  : IDL.Null,
      err : IDL.Text,
    });

    const TopUpResult = IDL.Variant({
      ok  : IDL.Nat,   // cycles added
      err : IDL.Text,
    });

    const Stats = IDL.Record({
      totalTokens    : IDL.Nat,
      starterCount   : IDL.Nat,
      standardCount  : IDL.Nat,
      premiumCount   : IDL.Nat,
      cyclesBalance  : IDL.Nat,
      splTemplateSet : IDL.Bool,
      totalListings  : IDL.Nat,
    });

    // ── Marketplace types ──────────────────────────────────────────────────────

    const Listing = IDL.Record({
      id              : IDL.Nat,
      tokenId         : IDL.Nat,
      seller          : IDL.Principal,
      tokenLedger     : IDL.Principal,
      tokensDeposited : IDL.Nat,
      tokensRemaining : IDL.Nat,
      pricePerUnitE8s : IDL.Nat,
      listedAt        : IDL.Int,
      active          : IDL.Bool,
      totalIcpRaised  : IDL.Nat,
      tradeCount      : IDL.Nat,
    });

    const Trade = IDL.Record({
      id          : IDL.Nat,
      listingId   : IDL.Nat,
      buyer       : IDL.Principal,
      tokenAmount : IDL.Nat,
      icpPaid     : IDL.Nat,
      platformFee : IDL.Nat,
      timestamp   : IDL.Int,
    });

    const ListResult   = IDL.Variant({ ok: Listing, err: IDL.Text });
    const BuyResult    = IDL.Variant({ ok: Trade,   err: IDL.Text });
    const DelistResult = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });

    const MarketStats = IDL.Record({
      totalListings  : IDL.Nat,
      activeListings : IDL.Nat,
      totalTrades    : IDL.Nat,
      totalIcpVolume : IDL.Nat,
    });

    return IDL.Service({
      // Queries — creation
      quoteFee         : IDL.Func([Tier, PaymentToken], [FeeQuote], ['query']),
      quoteAllTokens   : IDL.Func([Tier], [IDL.Vec(FeeQuote)], ['query']),
      getUserTokens    : IDL.Func([IDL.Principal], [IDL.Vec(TokenRecord)], ['query']),
      getAllTokens      : IDL.Func([IDL.Nat, IDL.Nat], [IDL.Vec(TokenRecord)], ['query']),
      getToken         : IDL.Func([IDL.Nat], [IDL.Opt(TokenRecord)], ['query']),
      getStats         : IDL.Func([], [Stats], ['query']),
      getCanisterCycles: IDL.Func([IDL.Principal], [TopUpResult], []),
      previewMintAddress : IDL.Func([IDL.Principal, IDL.Nat], [TextResult], []),
      // Updates — creation
      createToken       : IDL.Func([TokenMeta, Tier, PaymentToken, IDL.Opt(IDL.Text), IDL.Opt(IDL.Text)], [CreateResult], []),
      addZenswapListing : IDL.Func([IDL.Nat, PaymentToken], [SimpleResult], []),
      topUpCanister     : IDL.Func([IDL.Principal, IDL.Nat], [TopUpResult], []),
      // Queries — marketplace
      getActiveListings    : IDL.Func([IDL.Nat, IDL.Nat], [IDL.Vec(Listing)], ['query']),
      getListingsByToken   : IDL.Func([IDL.Nat], [IDL.Vec(Listing)], ['query']),
      getListing           : IDL.Func([IDL.Nat], [IDL.Opt(Listing)], ['query']),
      getTradeHistory      : IDL.Func([IDL.Nat, IDL.Nat, IDL.Nat], [IDL.Vec(Trade)], ['query']),
      getBuyHistory        : IDL.Func([IDL.Principal, IDL.Nat, IDL.Nat], [IDL.Vec(Trade)], ['query']),
      getTrendingListings  : IDL.Func([IDL.Nat], [IDL.Vec(Listing)], ['query']),
      getListingFeeQuote   : IDL.Func([IDL.Nat, IDL.Nat, IDL.Nat8], [IDL.Nat], ['query']),
      getMarketplaceStats  : IDL.Func([], [MarketStats], ['query']),
      // Updates — marketplace
      listTokenForSale          : IDL.Func([IDL.Nat, IDL.Nat, IDL.Nat], [ListResult], []),
      buyTokens                 : IDL.Func([IDL.Nat, IDL.Nat], [BuyResult], []),
      delistToken               : IDL.Func([IDL.Nat], [DelistResult], []),
      adminUpdateListingPrice   : IDL.Func([IDL.Nat, IDL.Nat], [SimpleResult], []),
      adminSetListingUsdPeg     : IDL.Func([IDL.Nat, IDL.Nat], [SimpleResult], []),
      getListingUsdPeg          : IDL.Func([IDL.Nat], [IDL.Opt(IDL.Nat)], ['query']),
      // Bridge
      bridgeToSolana   : IDL.Func([IDL.Nat, IDL.Nat, IDL.Text, IDL.Text], [TextResult], []),
      // Creator settings
      updateTokenSettings : IDL.Func([IDL.Nat, CreatorSettings], [SimpleResult], []),
      getCreatorSettings  : IDL.Func([IDL.Nat], [IDL.Opt(CreatorSettings)], ['query']),
      // Support tickets
      submitSupportTicket : IDL.Func([IDL.Text, IDL.Text, IDL.Opt(IDL.Nat)], [NatResult], []),
      adminListTickets    : IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
      getMyTickets        : IDL.Func([], [IDL.Vec(SupportTicket)], ['query']),
      adminUpdateTicket   : IDL.Func([IDL.Nat, TicketStatus, IDL.Text], [SimpleResult], []),
    });
  }

  // ── Variant helpers ─────────────────────────────────────────────────────────

  /** Convert tier key string → Candid variant object */
  function tierVariant(key) {
    return { [key]: null };
  }

  /** Convert payment token key string → Candid variant object */
  function tokenVariant(key) {
    return { [key]: null };
  }

  /** Unwrap first key of a variant returned from the canister */
  function variantKey(v) {
    return Object.keys(v)[0];
  }

  // ── Actor factory ───────────────────────────────────────────────────────────

  let _anonAgent = null;

  async function _getAnonAgent() {
    if (_anonAgent) return _anonAgent;
    const { HttpAgent } = window.ic;
    // v3: use createSync with fetchRootKey:false (mainnet root key is hardcoded)
    if (HttpAgent.createSync) {
      _anonAgent = HttpAgent.createSync({ host: 'https://icp-api.io' });
    } else {
      _anonAgent = new HttpAgent({ host: 'https://icp-api.io' });
    }
    return _anonAgent;
  }

  async function getActor(options = {}) {
    await window.__dfinityReady;
    const { Actor } = window.ic;
    const IDL = window.ic.IDL;

    const agent = options.agent || await _getAnonAgent();
    return Actor.createActor(
      ({ IDL: _IDL }) => createIDL(_IDL || IDL),
      { agent, canisterId: C.PLATFORM_CANISTER_ID }
    );
  }

  // ── Public API ──────────────────────────────────────────────────────────────

  return {
    tierVariant,
    tokenVariant,
    variantKey,
    getActor,

    async quoteAllTokens(tierKey) {
      const actor = await getActor();
      const quotes = await actor.quoteAllTokens(tierVariant(tierKey));
      return quotes.map(q => ({
        ...q,
        tokenKey: variantKey(q.paymentToken),
        amountBigInt: q.amount,
        usdCents: Number(q.usdCents),
      }));
    },

    async quoteFee(tierKey, tokenKey) {
      const actor = await getActor();
      const q = await actor.quoteFee(tierVariant(tierKey), tokenVariant(tokenKey));
      return {
        ...q,
        tokenKey,
        amountBigInt: q.amount,
        usdCents: Number(q.usdCents),
      };
    },

    async createToken(meta, tierKey, tokenKey, mintAuthority, metadataPda, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.createToken(
        meta,
        tierVariant(tierKey),
        tokenVariant(tokenKey),
        mintAuthority || [],
        metadataPda   || []
      );
      if ('ok' in result) return { ok: result.ok };
      return { err: result.err };
    },

    async bridgeToSolana(tokenId, amount, phantomWallet, ataAddress, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.bridgeToSolana(
        BigInt(tokenId), BigInt(amount), phantomWallet, ataAddress
      );
      if ('ok' in result) return { ok: result.ok };
      return { err: result.err };
    },

    async updateTokenSettings(tokenId, settings, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const { Principal } = window.ic;
      const result = await actor.updateTokenSettings(BigInt(tokenId), {
        transferFeeBps : BigInt(settings.transferFeeBps || 0),
        buyFeeBps      : BigInt(settings.buyFeeBps  || 0),
        sellFeeBps     : BigInt(settings.sellFeeBps || 0),
        feeRecipient   : Principal.fromText(settings.feeRecipient),
        locked         : settings.locked || false,
      });
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    async getCreatorSettings(tokenId) {
      const actor = await getActor();
      const result = await actor.getCreatorSettings(BigInt(tokenId));
      return result.length > 0 ? result[0] : null;
    },

    async submitSupportTicket(subject, message, tokenId, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.submitSupportTicket(
        subject, message, tokenId != null ? [BigInt(tokenId)] : []
      );
      if ('ok' in result) return { ok: Number(result.ok) };
      return { err: result.err };
    },

    async adminListTickets(agentOpts) {
      const actor = await getActor(agentOpts || {});
      return actor.adminListTickets();
    },

    async getMyTickets(agentOpts) {
      const actor = await getActor(agentOpts || {});
      return actor.getMyTickets();
    },

    async adminUpdateTicket(ticketId, status, adminNotes, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.adminUpdateTicket(
        BigInt(ticketId), { [status]: null }, adminNotes
      );
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    async addZenswapListing(tokenId, tokenKey, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.addZenswapListing(BigInt(tokenId), tokenVariant(tokenKey));
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    async topUpCanister(targetCanisterId, icpE8s, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const { Principal } = window.ic;
      const result = await actor.topUpCanister(
        Principal.fromText(targetCanisterId),
        BigInt(icpE8s)
      );
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    async getUserTokens(principal, agentOpts) {
      const actor = await getActor(agentOpts || {});
      return actor.getUserTokens(principal);
    },

    async getAllTokens(offset = 0, limit = 20) {
      const actor = await getActor();
      return actor.getAllTokens(BigInt(offset), BigInt(limit));
    },

    async getToken(tokenId) {
      const actor = await getActor();
      const result = await actor.getToken(BigInt(tokenId));
      // Returns Opt — unwrap the array
      return result.length > 0 ? result[0] : null;
    },

    async getStats() {
      const actor = await getActor();
      return actor.getStats();
    },

    // ── Marketplace queries ────────────────────────────────────────────────────

    async getActiveListings(offset = 0, limit = 20) {
      const actor = await getActor();
      return actor.getActiveListings(BigInt(offset), BigInt(limit));
    },

    async getListingsByToken(tokenId) {
      const actor = await getActor();
      return actor.getListingsByToken(BigInt(tokenId));
    },

    async getListing(id) {
      const actor = await getActor();
      const result = await actor.getListing(BigInt(id));
      return result.length > 0 ? result[0] : null;
    },

    async getTradeHistory(listingId, offset = 0, limit = 20) {
      const actor = await getActor();
      return actor.getTradeHistory(BigInt(listingId), BigInt(offset), BigInt(limit));
    },

    async getTrendingListings(limit = 10) {
      const actor = await getActor();
      return actor.getTrendingListings(BigInt(limit));
    },

    async getListingFeeQuote(tokensToDeposit, pricePerUnitE8s, tokenDecimals = 8) {
      const actor = await getActor();
      return actor.getListingFeeQuote(BigInt(tokensToDeposit), BigInt(pricePerUnitE8s), tokenDecimals);
    },

    async getMarketplaceStats() {
      const actor = await getActor();
      return actor.getMarketplaceStats();
    },

    // ── Marketplace updates ────────────────────────────────────────────────────

    async listTokenForSale(tokenId, tokensToDeposit, pricePerUnitE8s, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.listTokenForSale(
        BigInt(tokenId), BigInt(tokensToDeposit), BigInt(pricePerUnitE8s)
      );
      if ('ok' in result) return { ok: result.ok };
      return { err: result.err };
    },

    async buyTokens(listingId, tokenAmount, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.buyTokens(BigInt(listingId), BigInt(tokenAmount));
      if ('ok' in result) return { ok: result.ok };
      return { err: result.err };
    },

    async delistToken(listingId, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.delistToken(BigInt(listingId));
      if ('ok' in result) return { ok: Number(result.ok) };
      return { err: result.err };
    },

    /**
     * Admin: set a fixed ICP e8s price on a listing (no auto-update).
     * newPricePerUnitE8s = ICP e8s per 1 display token.
     * Use adminSetListingUsdPeg for a live oracle-pegged price instead.
     */
    async adminUpdateListingPrice(listingId, newPricePerUnitE8s, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.adminUpdateListingPrice(
        BigInt(listingId),
        BigInt(newPricePerUnitE8s)
      );
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    /**
     * Admin: peg a listing price to a fixed USD target — auto-updates every ~5 min.
     * nanodollarsPerDisplayToken: $0.000001 = 1_000, $0.00001 = 10_000, etc.
     * Pass 0 to remove the peg.
     */
    async adminSetListingUsdPeg(listingId, nanodollarsPerDisplayToken, agentOpts) {
      const actor = await getActor(agentOpts || {});
      const result = await actor.adminSetListingUsdPeg(
        BigInt(listingId),
        BigInt(nanodollarsPerDisplayToken)
      );
      if ('ok' in result) return { ok: true };
      return { err: result.err };
    },

    async getListingUsdPeg(listingId) {
      const actor = await getActor();
      const result = await actor.getListingUsdPeg(BigInt(listingId));
      return result.length > 0 ? Number(result[0]) : null;
    },
  };
})();
