import React, { useState, useEffect, useCallback } from 'react';
import { Principal } from '@dfinity/principal';
import { useAuth } from '../context/AuthContext.jsx';
import { getBalanceLedgerActor } from '../declarations/index.js';
import BuyCreditsModal from '../components/BuyCreditsModal.jsx';
import './WalletPage.css';

// ICP canister principal for the backend
const CANISTER_ID = process.env.CANISTER_ID || 'zf6un-jyaaa-aaaal-qv5mq-cai';

const TOKENS = [
  { key: 'ckUSDC', label: 'ckUSDC', icon: '💵', decimals: 6,  symbol: 'USDC' },
  { key: 'ckBTC',  label: 'ckBTC',  icon: '₿',  decimals: 8,  symbol: 'BTC'  },
  { key: 'ICP',    label: 'ICP',    icon: '∞',  decimals: 8,  symbol: 'ICP'  },
  { key: 'ckETH',  label: 'ckETH',  icon: 'Ξ',  decimals: 18, symbol: 'ETH'  },
  { key: 'ckSOL',  label: 'ckSOL',  icon: '◎',  decimals: 9,  symbol: 'SOL', comingSoon: true },
];

// Same derivation as Motoko: [len, ...principalBytes, 0...0] (32 bytes)
function principalToSubaccount(principal) {
  const bytes = principal.toUint8Array();
  const sub = new Uint8Array(32);
  sub[0] = bytes.length;
  sub.set(bytes, 1);
  return sub;
}

function subaccountToHex(sub) {
  return Array.from(sub).map((b) => b.toString(16).padStart(2, '0')).join('');
}

function formatBalance(raw, decimals) {
  const divisor = BigInt(10) ** BigInt(decimals);
  const whole   = raw / divisor;
  const frac    = raw % divisor;
  const fracStr = frac.toString().padStart(decimals, '0').replace(/0+$/, '');
  return fracStr.length > 0 ? `${whole}.${fracStr}` : `${whole}`;
}

async function fetchBalance(tokenKey, ownerPrincipal, subaccount) {
  const actor = getBalanceLedgerActor(tokenKey);
  if (!actor) return null;
  try {
    const result = await actor.icrc1_balance_of({
      owner      : ownerPrincipal,
      subaccount : [Array.from(subaccount)],
    });
    return BigInt(result.toString());
  } catch {
    return null;
  }
}

export default function WalletPage() {
  const { isConnected, principal } = useAuth();
  const [balances,       setBalances]       = useState({});
  const [loading,        setLoading]        = useState(false);
  const [showBuyCredits, setShowBuyCredits] = useState(false);
  const [credits,        setCredits]        = useState(null);
  const [copied,         setCopied]         = useState('');

  // Derived deposit info (no backend call needed — fully deterministic)
  const depositInfo = isConnected && principal ? (() => {
    const p   = Principal.fromText(principal);
    const sub = principalToSubaccount(p);
    return { canisterId: CANISTER_ID, subaccountHex: subaccountToHex(sub), subarray: sub, principalObj: p };
  })() : null;

  const refreshBalances = useCallback(async () => {
    if (!depositInfo) return;
    setLoading(true);
    const results = {};
    await Promise.all(
      TOKENS.filter(t => !t.comingSoon).map(async (t) => {
        const raw = await fetchBalance(t.key, Principal.fromText(CANISTER_ID), depositInfo.subarray);
        results[t.key] = raw;
      })
    );
    setBalances(results);
    setLoading(false);
  }, [depositInfo]);

  useEffect(() => {
    if (isConnected && depositInfo) refreshBalances();
  }, [isConnected, refreshBalances]);

  const copyToClipboard = (text, id) => {
    navigator.clipboard.writeText(text).then(() => {
      setCopied(id);
      setTimeout(() => setCopied(''), 2000);
    });
  };

  if (!isConnected) {
    return (
      <div className="wallet-page wallet-page--disconnected">
        <div className="wallet-page__empty">
          <div className="wallet-page__empty-icon">🔑</div>
          <h2>Connect your wallet to view your deposit address</h2>
          <p>Your deposit address is unique to your Internet Identity principal. Once connected, send any supported token to fund your Polyglot AI credits.</p>
        </div>
      </div>
    );
  }

  return (
    <div className="wallet-page">
      <div className="wallet-page__inner">
        <div className="wallet-page__header">
          <h1>Canister Wallet</h1>
          <p className="wallet-page__subtitle">
            Send tokens to your unique deposit address. Balances are held by the canister under your principal and can be used to buy credits instantly — no approval transaction needed.
          </p>
        </div>

        {/* Deposit address card */}
        <div className="wallet-page__card">
          <h2 className="wallet-page__card-title">Your Deposit Address</h2>
          <p className="wallet-page__card-hint">Use the same address for all tokens.</p>

          <div className="wallet-page__field">
            <label>Canister (owner)</label>
            <div className="wallet-page__copy-row">
              <code className="wallet-page__addr">{CANISTER_ID}</code>
              <button
                className={`wallet-page__copy-btn ${copied === 'owner' ? 'wallet-page__copy-btn--done' : ''}`}
                onClick={() => copyToClipboard(CANISTER_ID, 'owner')}
                title="Copy canister ID"
              >
                {copied === 'owner' ? '✓ Copied' : 'Copy'}
              </button>
            </div>
          </div>

          <div className="wallet-page__field">
            <label>Subaccount (your principal-derived, hex)</label>
            <div className="wallet-page__copy-row">
              <code className="wallet-page__addr wallet-page__addr--sub">
                {depositInfo?.subaccountHex}
              </code>
              <button
                className={`wallet-page__copy-btn ${copied === 'sub' ? 'wallet-page__copy-btn--done' : ''}`}
                onClick={() => copyToClipboard(depositInfo?.subaccountHex, 'sub')}
                title="Copy subaccount hex"
              >
                {copied === 'sub' ? '✓ Copied' : 'Copy'}
              </button>
            </div>
          </div>

          <div className="wallet-page__field">
            <label>Your principal</label>
            <code className="wallet-page__addr wallet-page__addr--muted">{principal}</code>
          </div>
        </div>

        {/* Balances */}
        <div className="wallet-page__card">
          <div className="wallet-page__balances-header">
            <h2 className="wallet-page__card-title">Balances</h2>
            <button
              className={`wallet-page__refresh-btn ${loading ? 'wallet-page__refresh-btn--spinning' : ''}`}
              onClick={refreshBalances}
              disabled={loading}
              title="Refresh balances"
            >
              ↻
            </button>
          </div>

          <div className="wallet-page__token-list">
            {TOKENS.map((t) => (
              <div key={t.key} className={`wallet-page__token-row ${t.comingSoon ? 'wallet-page__token-row--dim' : ''}`}>
                <span className="wallet-page__token-icon">{t.icon}</span>
                <span className="wallet-page__token-label">{t.label}</span>
                {t.comingSoon ? (
                  <span className="wallet-page__token-soon">coming soon</span>
                ) : (
                  <span className="wallet-page__token-balance">
                    {loading
                      ? <span className="wallet-page__spinner" />
                      : balances[t.key] != null
                        ? `${formatBalance(balances[t.key], t.decimals)} ${t.symbol}`
                        : '—'
                    }
                  </span>
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Buy Credits CTA */}
        <div className="wallet-page__cta-row">
          <button
            className="btn-primary wallet-page__buy-btn"
            onClick={() => setShowBuyCredits(true)}
          >
            🎫 Buy Credits from Wallet Balance
          </button>
          {credits !== null && (
            <span className="wallet-page__credits-note">Current balance: {credits} credits</span>
          )}
        </div>

        <p className="wallet-page__note">
          💡 To withdraw unused funds, contact support or use the canister's public interface.
        </p>
      </div>

      {showBuyCredits && (
        <BuyCreditsModal
          defaultTab="wallet"
          onClose={() => setShowBuyCredits(false)}
          onSuccess={(newBal) => {
            setCredits(newBal);
            setShowBuyCredits(false);
            refreshBalances();
          }}
        />
      )}
    </div>
  );
}
