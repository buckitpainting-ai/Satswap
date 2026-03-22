// ============================================================================
// CANISTER DECLARATIONS — Polyglot AI Tweeting
// Creates an @dfinity/agent Actor for the polyglot_ai_tweeting_canister.
// The IDL matches the public interface declared in main.mo.
// ============================================================================

import { Actor, HttpAgent } from '@dfinity/agent';
import { IDL } from '@dfinity/candid';

// ── Candid types ─────────────────────────────────────────────────────────────

const CharacterType = IDL.Variant({
  Cartoon        : IDL.Null,
  Animal         : IDL.Null,
  Fantasy        : IDL.Null,
  HistoricalStyle: IDL.Null,
  UserUploaded   : IDL.Null,
});

const PricingTier = IDL.Variant({
  Basic   : IDL.Null,
  Standard: IDL.Null,
  Premium : IDL.Null,
});

const Character = IDL.Record({
  id              : IDL.Text,
  name            : IDL.Text,
  description     : IDL.Text,
  characterType   : CharacterType,
  pricingTier     : PricingTier,
  avatarImageUrl  : IDL.Text,
  previewVideoUrl : IDL.Text,
  thumbnailUrl    : IDL.Text,
  voiceMap        : IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text)),
  defaultVoiceId  : IDL.Text,
  isActive        : IDL.Bool,
  isUserUploaded  : IDL.Bool,
  ownerPrincipal  : IDL.Opt(IDL.Text),
  createdAt       : IDL.Int,
});

const JobStatus = IDL.Variant({
  Queued    : IDL.Null,
  Processing: IDL.Null,
  VideoReady: IDL.Null,
  Posting   : IDL.Null,
  Posted    : IDL.Null,
  Failed    : IDL.Null,
  Refunded  : IDL.Null,
});

const SupportedToken = IDL.Variant({
  ckUSDC: IDL.Null,
  ckBTC  : IDL.Null,
  ICP    : IDL.Null,
  ckSOL  : IDL.Null,
  ckETH  : IDL.Null,
});

const PostingMode = IDL.Variant({
  ServiceAccount: IDL.Null,
  UserAccount   : IDL.Text,   // OAuth access token
});

const JobSummary = IDL.Record({
  id           : IDL.Text,
  status       : JobStatus,
  characterId  : IDL.Text,
  languageCode : IDL.Text,
  postingMode  : IDL.Text,    // "service" | "user"
  tweetId      : IDL.Opt(IDL.Text),
  tweetUrl     : IDL.Opt(IDL.Text),
  failureReason: IDL.Opt(IDL.Text),
  createdAt    : IDL.Int,
  updatedAt    : IDL.Int,
});

const FeeEstimate = IDL.Record({
  feeAmount    : IDL.Nat,
  tokenSymbol  : IDL.Text,
  usdEquivalent: IDL.Text,
});

const CanisterInfo = IDL.Record({
  version      : IDL.Text,
  totalJobs    : IDL.Nat,
  totalChars   : IDL.Nat,
  serviceHandle: IDL.Text,
});

const Result_Text = IDL.Variant({ ok: IDL.Text, err: IDL.Text });
const Result_Nat  = IDL.Variant({ ok: IDL.Nat,  err: IDL.Text });

// ── IDL Factory ──────────────────────────────────────────────────────────────

const idlFactory = () => {
  return IDL.Service({
    // Queries (no caller param — derived from msg.caller on backend)
    getCharacters        : IDL.Func([], [IDL.Vec(Character)], ['query']),
    getCharacter         : IDL.Func([IDL.Text], [IDL.Opt(Character)], ['query']),
    getSupportedLanguages: IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Text))], ['query']),
    getJob               : IDL.Func([IDL.Text], [IDL.Opt(JobSummary)], ['query']),
    getMyJobs            : IDL.Func([], [IDL.Vec(JobSummary)], ['query']),
    getFeeEstimate       : IDL.Func([IDL.Text, SupportedToken, IDL.Bool], [IDL.Opt(FeeEstimate)], ['query']),
    getInfo              : IDL.Func([], [CanisterInfo], ['query']),
    getTwitterAuthUrl    : IDL.Func([], [IDL.Text], ['query']),
    hasTwitterConnected  : IDL.Func([], [IDL.Bool], ['query']),
    getCreditPacks       : IDL.Func([], [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Nat, IDL.Nat))], ['query']),
    getMyCredits         : IDL.Func([], [IDL.Nat], ['query']),
    getPackTokenCost     : IDL.Func([IDL.Text, SupportedToken], [Result_Nat], ['query']),
    getMyDepositAccount  : IDL.Func([], [IDL.Record({ owner: IDL.Text, subaccount: IDL.Vec(IDL.Nat8) })], ['query']),
    // Updates
    createJob            : IDL.Func(
      [IDL.Text, IDL.Text, IDL.Text, PostingMode, IDL.Opt(IDL.Text)],
      [Result_Text],
      []
    ),
    buyCredits           : IDL.Func([IDL.Text, SupportedToken], [Result_Nat], []),
    buyCreditsFromWallet : IDL.Func([IDL.Text, SupportedToken], [Result_Nat], []),
    adminGrantCredits    : IDL.Func([IDL.Text, IDL.Nat], [Result_Text], []),
    storeUserTwitterToken    : IDL.Func([IDL.Text], [Result_Text], []),
    disconnectTwitter         : IDL.Func([], [], []),
    registerUserCharacter     : IDL.Func(
      [IDL.Text, IDL.Text, IDL.Text, IDL.Text],
      [Result_Text],
      []
    ),
    storeUserAvatarBlob       : IDL.Func(
      [IDL.Vec(IDL.Nat8), IDL.Text],  // [imageBytes, contentType]
      [Result_Text],                   // ok = public https URL
      []
    ),
  });
};

// ── ICRC-2 ledger IDL (for approve calls) ─────────────────────────────────

const Icrc2ApproveArgs = IDL.Record({
  spender            : IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) }),
  amount             : IDL.Nat,
  fee                : IDL.Opt(IDL.Nat),
  memo               : IDL.Opt(IDL.Vec(IDL.Nat8)),
  from_subaccount    : IDL.Opt(IDL.Vec(IDL.Nat8)),
  created_at_time    : IDL.Opt(IDL.Nat64),
  expected_allowance : IDL.Opt(IDL.Nat),
  expires_at         : IDL.Opt(IDL.Nat64),
});

const Icrc2ApproveResult = IDL.Variant({ Ok: IDL.Nat, Err: IDL.Record({ message: IDL.Text }) });

const icrc2IdlFactory = () => IDL.Service({
  icrc2_approve    : IDL.Func([Icrc2ApproveArgs], [Icrc2ApproveResult], []),
  icrc1_balance_of : IDL.Func(
    [IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) })],
    [IDL.Nat],
    ['query']
  ),
});

// Mainnet ledger canister IDs
export const LEDGER_IDS = {
  ckUSDC : 'xevnm-gaaaa-aaaar-qafnq-cai',
  ckBTC  : 'mxzaz-hqaaa-aaaar-qaada-cai',
  ICP    : 'ryjl3-tyaaa-aaaaa-aaaba-cai',
  ckETH  : 'ss2fx-dyaaa-aaaar-qacoq-cai',
  ckSOL  : null, // mainnet ledger not yet available
};

// Ledger transfer fees (in token base units)
export const LEDGER_FEES = {
  ckUSDC : 10_000n,
  ckBTC  : 10n,
  ICP    : 10_000n,
  ckETH  : 2_000_000_000_000n,
};

// ── Agent + Actor creation ─────────────────────────────────────────────────

// Authenticated actor (set after wallet connect)
let _authActor = null;

// Called by AuthContext after identity is established
export function getActorWithIdentity(identity, walletType) {
  const canisterId = process.env.CANISTER_ID;
  const host       = process.env.IC_HOST;

  if (walletType === 'plug' && window.ic?.plug?.agent) {
    _authActor = Actor.createActor(idlFactory, {
      agent     : window.ic.plug.agent,
      canisterId,
    });
    return _authActor;
  }

  if (walletType === 'bitfinity' && window.ic?.bitfinityWallet?.agent) {
    _authActor = Actor.createActor(idlFactory, {
      agent     : window.ic.bitfinityWallet.agent,
      canisterId,
    });
    return _authActor;
  }

  if (identity) {
    const agent = new HttpAgent({ identity, host });
    _authActor = Actor.createActor(idlFactory, { agent, canisterId });
    return _authActor;
  }

  return null;
}

// Returns authenticated actor if connected, otherwise a fresh anonymous actor
// for public queries (getCharacters, getFeeEstimate, etc.)
export function getActor() {
  if (_authActor) return _authActor;
  const canisterId = process.env.CANISTER_ID;
  const host       = process.env.IC_HOST;
  const agent = new HttpAgent({ host });
  return Actor.createActor(idlFactory, { agent, canisterId });
}

// Creates an actor for a token ledger (for ICRC-2 approve)
export function getLedgerActor(tokenKey, agent) {
  const ledgerId = LEDGER_IDS[tokenKey];
  if (!ledgerId) throw new Error(`No ledger for token ${tokenKey}`);
  return Actor.createActor(icrc2IdlFactory, { agent, canisterId: ledgerId });
}

// Creates an anonymous ledger actor for icrc1_balance_of queries (no auth needed)
export function getBalanceLedgerActor(tokenKey) {
  const ledgerId = LEDGER_IDS[tokenKey];
  if (!ledgerId) return null;
  const host  = process.env.IC_HOST;
  const agent = new HttpAgent({ host });
  return Actor.createActor(icrc2IdlFactory, { agent, canisterId: ledgerId });
}

export function resetActor() { _authActor = null; }

export default getActor;
