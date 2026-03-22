import React, { useState, useEffect, useCallback } from 'react';
import { Principal } from '@dfinity/principal';
import { getActor, getLedgerActor, getBalanceLedgerActor } from '../declarations/index.js';
import { useAuth } from '../context/AuthContext.jsx';
import './PaymentModal.css';   // reuse modal chrome styles

const BACKEND_CANISTER_ID = 'zf6un-jyaaa-aaaal-qv5mq-cai';

const TOKENS = [
  { key: 'ckUSDC', label: 'ckUSDC', icon: '💵', decimals: 6  },
  { key: 'ckBTC',  label: 'ckBTC',  icon: '₿',  decimals: 8  },
  { key: 'ICP',    label: 'ICP',    icon: '∞',  decimals: 8  },
  { key: 'ckETH',  label: 'ckETH',  icon: 'Ξ',  decimals: 18 },
];

const SAVINGS = { popular: '20% off', pro: '30% off' };

function principalToSubaccount(principal) {
  const bytes = principal.toUint8Array();
  const sub = new Uint8Array(32);
  sub[0] = bytes.length;
  sub.set(bytes, 1);
  return sub;
}

function formatBalance(raw, decimals) {
  if (raw === null || raw === undefined) return null;
  const n = Number(raw);
  const divisor = Math.pow(10, decimals);
  return (n / divisor).toFixed(Math.min(decimals, 6)).replace(/\.?0+$/, '') || '0';
}

export default function BuyCreditsModal({ onClose, onSuccess, defaultTab = 'external' }) {
  const { getAuthenticatedAgent, principal } = useAuth();
  const [tab,           setTab]           = useState(defaultTab === 'wallet' ? 'wallet' : 'external');
  const [packs,         setPacks]         = useState([]);
  const [selectedPack,  setSelectedPack]  = useState('popular');
  const [selectedToken, setSelectedToken] = useState('ckUSDC');
  const [loading,       setLoading]       = useState(false);
  const [error,         setError]         = useState('');
  const [walletBal,     setWalletBal]     = useState(null);
  const [balLoading,    setBalLoading]    = useState(false);

  useEffect(() => {
    getActor().getCreditPacks()
      .then((ps) => {
        setPacks(ps);
        // Default to 'popular' if present, else first pack
        if (ps.length > 0 && !ps.find(([id]) => id === 'popular')) {
          setSelectedPack(ps[0][0]);
        }
      })
      .catch(() => {});
  }, []);

  // Fetch wallet balance when on the canister-wallet tab
  useEffect(() => {
    if (tab !== 'wallet' || !principal) { setWalletBal(null); return; }
    setBalLoading(true);
    setWalletBal(null);
    const tokenMeta = TOKENS.find((t) => t.key === selectedToken);
    const actor = getBalanceLedgerActor(selectedToken);
    if (!actor) { setBalLoading(false); return; }
    const sub = principalToSubaccount(Principal.fromText(principal));
    actor.icrc1_balance_of({
      owner      : Principal.fromText(BACKEND_CANISTER_ID),
      subaccount : [Array.from(sub)],
    })
      .then((bal) => setWalletBal({ raw: bal, decimals: tokenMeta?.decimals ?? 6 }))
      .catch(() => setWalletBal(null))
      .finally(() => setBalLoading(false));
  }, [tab, selectedToken, principal]);

  const handleBuy = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const agent = getAuthenticatedAgent();
      if (!agent) throw new Error('Wallet not connected. Please connect your wallet first.');

      const actor = getActor();
      const token = { [selectedToken]: null };

      // Get the exact token amount to pre-approve
      const costResult = await actor.getPackTokenCost(selectedPack, token);
      if (costResult.err !== undefined) throw new Error(costResult.err);
      const approveAmt = costResult.ok;

      const canisterId = process.env.CANISTER_ID_POLYGLOT_AI_TWEETING_CANISTER ||
                         process.env.CANISTER_ID;
      const spender    = { owner: Principal.fromText(canisterId), subaccount: [] };

      // Step 1: ICRC-2 approve
      const ledger     = getLedgerActor(selectedToken, agent);
      const approveRes = await ledger.icrc2_approve({
        spender,
        amount            : approveAmt,
        fee               : [],
        memo              : [],
        from_subaccount   : [],
        created_at_time   : [],
        expected_allowance: [],
        expires_at        : [],
      });

      if (approveRes.Err !== undefined) {
        throw new Error('Approve failed: ' + JSON.stringify(approveRes.Err));
      }

      // Step 2: buy credits on-chain
      const buyResult = await actor.buyCredits(selectedPack, token);
      if (buyResult.err !== undefined) throw new Error(buyResult.err);

      onSuccess(Number(buyResult.ok));
    } catch (e) {
      setError(e?.message || 'Purchase failed. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [selectedPack, selectedToken, getAuthenticatedAgent, onSuccess]);

  // Canister-wallet flow — no ICRC-2 approval required
  const handleBuyFromWallet = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const actor = getActor();
      const token = { [selectedToken]: null };
      const buyResult = await actor.buyCreditsFromWallet(selectedPack, token);
      if (buyResult.err !== undefined) throw new Error(buyResult.err);
      onSuccess(Number(buyResult.ok));
    } catch (e) {
      setError(e?.message || 'Purchase failed. Please try again.');
    } finally {
      setLoading(false);
    }
  }, [selectedPack, selectedToken, onSuccess]);

  const packPicker = (
    <>
      <p className="pay-modal__section-label" style={{ marginBottom: 10 }}>Choose a pack</p>
      <div style={{ display: 'flex', gap: 10, marginBottom: 20 }}>
        {packs.length === 0 && (
          <div style={{ color: 'var(--text-muted)', fontSize: 14 }}>
            <span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Loading…
          </div>
        )}
        {packs.map(([id, credits, cents]) => (
          <button
            key={id}
            type="button"
            onClick={() => setSelectedPack(id)}
            disabled={loading}
            style={{
              flex: 1,
              padding: '12px 8px',
              background: selectedPack === id ? 'rgba(124,92,252,0.18)' : 'var(--bg-secondary)',
              border: `2px solid ${selectedPack === id ? 'var(--accent)' : 'var(--border)'}`,
              borderRadius: 'var(--radius-md)',
              cursor: loading ? 'not-allowed' : 'pointer',
              textAlign: 'center',
              transition: 'var(--transition)',
            }}
          >
            <div style={{ fontSize: 20, fontWeight: 700, color: 'var(--accent-light)' }}>
              {Number(credits)} 🎫
            </div>
            <div style={{ fontSize: 13, color: 'var(--text-primary)', marginTop: 4 }}>
              ${(Number(cents) / 100).toFixed(2)}
            </div>
            {SAVINGS[id] && (
              <div style={{ fontSize: 11, color: '#4ade80', marginTop: 2 }}>{SAVINGS[id]}</div>
            )}
          </button>
        ))}
      </div>
    </>
  );

  const tokenPicker = (
    <>
      <p className="pay-modal__section-label" style={{ marginBottom: 10 }}>Pay with</p>
      <div className="pay-modal__token-grid" style={{ gridTemplateColumns: 'repeat(4, 1fr)', marginBottom: 20 }}>
        {TOKENS.map((t) => (
          <button
            key={t.key}
            type="button"
            className={`pay-modal__token ${selectedToken === t.key ? 'pay-modal__token--selected' : ''}`}
            onClick={() => setSelectedToken(t.key)}
            disabled={loading}
          >
            <span className="pay-modal__token-icon">{t.icon}</span>
            <span className="pay-modal__token-label">{t.label}</span>
          </button>
        ))}
      </div>
    </>
  );

  return (
    <div className="pay-modal__overlay" onClick={onClose}>
      <div className="pay-modal" onClick={(e) => e.stopPropagation()} role="dialog" aria-modal="true">
        <div className="pay-modal__header">
          <h2>Buy Credits</h2>
          <button className="pay-modal__close" onClick={onClose} aria-label="Close">✕</button>
        </div>

        {/* Tab switcher */}
        <div style={{ display: 'flex', marginBottom: 24, borderBottom: '1px solid var(--border)' }}>
          {[
            { key: 'external', label: '🔗 External Wallet' },
            { key: 'wallet',   label: '🏦 Canister Wallet' },
          ].map((t) => (
            <button
              key={t.key}
              onClick={() => { setTab(t.key); setError(''); }}
              style={{
                flex: 1, padding: '10px 0', background: 'none', border: 'none',
                borderBottom: `2px solid ${tab === t.key ? 'var(--accent)' : 'transparent'}`,
                color: tab === t.key ? 'var(--accent-light)' : 'var(--text-muted)',
                fontWeight: tab === t.key ? 600 : 400, cursor: 'pointer', fontSize: 13,
                marginBottom: -1, transition: 'var(--transition)',
              }}
            >
              {t.label}
            </button>
          ))}
        </div>

        {/* External wallet tab — ICRC-2 approval flow */}
        {tab === 'external' && (
          <>
            {packPicker}
            {tokenPicker}
            <p className="pay-modal__notice">⚡ One wallet confirmation required. Credits never expire.</p>
            {error && <p className="error-text" style={{ marginBottom: 12 }}>{error}</p>}
            <div className="pay-modal__actions">
              <button className="btn-secondary" onClick={onClose} disabled={loading}>Cancel</button>
              <button className="btn-primary" onClick={handleBuy} disabled={loading || packs.length === 0}>
                {loading
                  ? <><span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Processing…</>
                  : 'Approve & Buy'
                }
              </button>
            </div>
          </>
        )}

        {/* Canister wallet tab — balance from deposited funds, no approval needed */}
        {tab === 'wallet' && (
          <>
            {packPicker}
            {tokenPicker}
            <div style={{
              background: 'var(--bg-secondary)', border: '1px solid var(--border)',
              borderRadius: 'var(--radius-md)', padding: '12px 16px', marginBottom: 20,
              display: 'flex', justifyContent: 'space-between', alignItems: 'center',
            }}>
              <span style={{ fontSize: 13, color: 'var(--text-muted)' }}>Wallet balance ({selectedToken})</span>
              <span style={{ fontSize: 15, fontWeight: 700, color: 'var(--accent-light)', fontFamily: 'monospace' }}>
                {balLoading ? '…' : walletBal ? formatBalance(walletBal.raw, walletBal.decimals) : '—'}
              </span>
            </div>
            <p className="pay-modal__notice">
              🏦 No approval needed — uses tokens deposited to your canister wallet.{' '}
              <a href="/wallet" style={{ color: 'var(--accent-light)' }} onClick={onClose}>Deposit tokens →</a>
            </p>
            {error && <p className="error-text" style={{ marginBottom: 12 }}>{error}</p>}
            <div className="pay-modal__actions">
              <button className="btn-secondary" onClick={onClose} disabled={loading}>Cancel</button>
              <button className="btn-primary" onClick={handleBuyFromWallet} disabled={loading || packs.length === 0}>
                {loading
                  ? <><span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Processing…</>
                  : 'Buy Credits'
                }
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
