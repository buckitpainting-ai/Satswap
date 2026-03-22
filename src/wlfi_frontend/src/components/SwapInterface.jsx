import React, { useState, useEffect, useCallback } from 'react';
import './SwapInterface.css';
import { useZenswap } from '../hooks/useZenswap.js';

const E8S = 1e8;
const toHuman = (raw) => (Number(raw) / E8S).toLocaleString(undefined, { maximumFractionDigits: 4 });

// fundToken / fundAmount: set by parent when user clicks "Fund Zenswap →" in UserWallet
export default function SwapInterface({ identity, principal, onConnect, fundToken, fundAmount, onFundConsumed, onZenswapBalanceChange }) {
  const [fromToken, setFromToken] = useState('ICP');
  const [toToken]                = useState('WLFI');
  const [amount, setAmount]      = useState('');
  const [quote, setQuote]        = useState(null);
  const [quoteLoading, setQuoteLoading] = useState(false);
  const [swapping, setSwapping]  = useState(false);
  const [txResult, setTxResult]  = useState(null);
  const [error, setError]        = useState(null);
  const [swapStep, setSwapStep]   = useState(null); // 'approving' | 'swapping' | null

  // Zenswap internal balance state
  const [zenBalances, setZenBalances] = useState({ icpBalance: 0n, wlfiBalance: 0n });
  const [zenLoading, setZenLoading]   = useState(false);
  const [depositAmt, setDepositAmt]   = useState({ ICP: '', WLFI: '' });
  const [withdrawAmt, setWithdrawAmt] = useState({ ICP: '', WLFI: '' });
  const [walletMsg, setWalletMsg]     = useState(null);
  const [walletErr, setWalletErr]     = useState(null);

  const { getQuote, getUserBalances, depositToken, withdrawToken, swapFromInternalBalance, approveAndSwap } = useZenswap(identity);

  const refreshZenBalances = useCallback(async () => {
    if (!identity) return;
    setZenLoading(true);
    try {
      const b = await getUserBalances();
      setZenBalances(b);
      onZenswapBalanceChange && onZenswapBalanceChange(b);
    } catch (_) {}
    finally { setZenLoading(false); }
  }, [identity, getUserBalances, onZenswapBalanceChange]);

  useEffect(() => { refreshZenBalances(); }, [refreshZenBalances]);

  // When parent signals "Fund Zenswap" for a token, pre-fill deposit amount
  useEffect(() => {
    if (fundToken && fundAmount) {
      setDepositAmt(prev => ({ ...prev, [fundToken]: fundAmount }));
      onFundConsumed && onFundConsumed();
      // Scroll to this section
      document.getElementById('swap')?.scrollIntoView({ behavior: 'smooth' });
    }
  }, [fundToken, fundAmount]);

  // Fetch quote whenever amount changes
  useEffect(() => {
    if (!amount || isNaN(parseFloat(amount)) || parseFloat(amount) <= 0) {
      setQuote(null);
      return;
    }
    const timer = setTimeout(async () => {
      setQuoteLoading(true);
      setError(null);
      try {
        const q = await getQuote(fromToken, toToken, parseFloat(amount));
        setQuote(q);
      } catch (e) {
        setQuote(null);
      } finally {
        setQuoteLoading(false);
      }
    }, 600);
    return () => clearTimeout(timer);
  }, [amount, fromToken]);

  const handleSwap = async () => {
    if (!identity) { onConnect(); return; }
    if (!amount || parseFloat(amount) <= 0) { setError('Enter an amount to swap'); return; }
    if (!quote) { setError('Waiting for quote — please try again in a moment'); return; }
    const val = parseFloat(amount);
    setSwapping(true);
    setSwapStep(null);
    setError(null);
    setTxResult(null);
    try {
      const amountRaw = BigInt(Math.round(val * 1e8));
      // Fast path: if user already has enough in their Zenswap internal balance, skip approval
      const zenBal = fromToken === 'ICP' ? zenBalances.icpBalance : zenBalances.wlfiBalance;
      let result;
      if (zenBal >= amountRaw) {
        setSwapStep('swapping');
        result = await swapFromInternalBalance(fromToken, toToken, val);
      } else {
        // Standard path: approve on ledger, then Zenswap pulls & swaps in one call
        result = await approveAndSwap(fromToken, toToken, val, setSwapStep);
      }
      setTxResult(result);
      setAmount('');
      setQuote(null);
      refreshZenBalances();
    } catch (e) {
      setError(e.message || 'Swap failed');
    } finally {
      setSwapping(false);
      setSwapStep(null);
    }
  };

  const handleWalletAction = async (action, token, amtStr, setAmt) => {
    setWalletMsg(null); setWalletErr(null);
    const val = parseFloat(amtStr);
    if (!val || val <= 0) { setWalletErr('Enter a valid amount'); return; }
    try {
      if (action === 'deposit')  await depositToken(token, val);
      if (action === 'withdraw') await withdrawToken(token, val);
      setAmt(prev => ({ ...prev, [token]: '' }));
      setWalletMsg(`${action === 'deposit' ? 'Deposited' : 'Withdrawn'} ${val} ${token} successfully`);
      refreshZenBalances();
    } catch (e) {
      setWalletErr(e.message || `${action} failed`);
    }
  };

  const grossOut = quote ? Number(quote.amountOut) / E8S : null;
  const netReceive = grossOut !== null ? (grossOut * 0.95).toFixed(4) : null;

  return (
    <div className="swap-section">
      <h2 className="swap-heading">Swap for <span className="gold">WLFI</span></h2>
      <p className="muted" style={{ textAlign: 'center', marginBottom: 32 }}>
        Powered by Zenswap · Runs fully on-chain on the Internet Computer
      </p>

      {/* ── SWAP CARD ── */}
      <div className="swap-card card">
        <div className="tax-banner">
          ⚠️ <strong>5% satire tax</strong> applies on every transfer —
          2% burned 🔥 + 3% to the cause. What you see is what you paid for.
        </div>

        <div className="swap-row">
          <label className="swap-label">You Pay</label>
          <div className="swap-input-row">
            <input
              type="number" min="0" step="any" placeholder="0.00"
              value={amount} onChange={e => setAmount(e.target.value)}
              className="swap-input"
            />
            <select value={fromToken} onChange={e => setFromToken(e.target.value)} className="swap-select">
              <option value="ICP">ICP</option>
            </select>
          </div>
        </div>

        <div className="swap-arrow">↓</div>

        <div className="swap-row">
          <label className="swap-label">You Receive (after 5% tax)</label>
          <div className="swap-input-row">
            <div className="swap-output">
              {quoteLoading ? <span className="spinner" /> : netReceive ?? '—'}
            </div>
            <div className="swap-token-badge">WLFI</div>
          </div>
        </div>

        {quote && (
          <div className="quote-details">
            <div className="quote-row"><span className="muted">Gross receive</span><span>{grossOut.toLocaleString(undefined, { maximumFractionDigits: 4 })} WLFI</span></div>
            <div className="quote-row"><span className="muted">Burned (2%)</span><span className="red">{(grossOut * 0.02).toFixed(4)} WLFI</span></div>
            <div className="quote-row"><span className="muted">Marketing (3%)</span><span>{(grossOut * 0.03).toFixed(4)} WLFI</span></div>
            <div className="quote-row quote-net"><span>Net to wallet</span><span className="gold">{netReceive} WLFI</span></div>
            <div className="quote-row"><span className="muted">Route</span><span>{quote.route?.join(' → ') ?? 'Zenswap'}</span></div>
            <div className="quote-row">
              <span className="muted">Price impact</span>
              <span className={quote.priceImpact > 3 ? 'red' : ''}>{typeof quote.priceImpact === 'number' ? quote.priceImpact.toFixed(2) + '%' : '—'}</span>
            </div>
          </div>
        )}

        {error    && <div className="swap-error">{error}</div>}
        {txResult && <div className="swap-success">✅ Swap complete! Tx #{txResult.txId?.toString()}</div>}

        <button
          className="btn-primary swap-btn" onClick={handleSwap}
          disabled={swapping || quoteLoading || (!amount && !!principal)}
        >
          {swapping
            ? <><span className="spinner" />{swapStep === 'approving' ? 'Approving…' : 'Swapping…'}</>
            : !principal ? 'Connect Wallet to Swap' : 'Swap Now'
          }
        </button>

        <p className="swap-footer muted">
          Zenswap canister: <code>gy7ul-cyaaa-aaaan-qz5sq-cai</code>
        </p>
      </div>

      {/* ── ADVANCED: PRE-FUNDED ZENSWAP BALANCE (collapsed by default) ── */}
      <details style={{ marginTop: 24 }}>
        <summary style={{
          cursor: 'pointer', listStyle: 'none', display: 'flex', alignItems: 'center',
          gap: 8, padding: '10px 0', color: 'var(--muted)', fontSize: '0.85rem', userSelect: 'none',
        }}>
          <span style={{ fontSize: '0.65rem' }}>▶</span>
          <span>Advanced: Pre-funded Zenswap balance</span>
          {principal && (Number(zenBalances.icpBalance) > 0 || Number(zenBalances.wlfiBalance) > 0) && (
            <span style={{ color: 'var(--gold)', fontWeight: 700, marginLeft: 4 }}>
              · {toHuman(zenBalances.icpBalance)} ICP · {toHuman(zenBalances.wlfiBalance)} WLFI
            </span>
          )}
        </summary>
      <div className="card wallet-panel" style={{ marginTop: 12 }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: 4 }}>
          <h3 style={{ fontWeight: 800, display: 'flex', alignItems: 'center', gap: 10 }}>
            Zenswap Balance
            <span style={{ fontSize: '0.7rem', fontWeight: 700, background: 'rgba(100,200,255,0.12)', color: '#64c8ff', border: '1px solid rgba(100,200,255,0.25)', borderRadius: 20, padding: '2px 9px', textTransform: 'uppercase', letterSpacing: '0.04em' }}>DEX</span>
          </h3>
          {principal && <button className="btn-ghost" style={{ fontSize: '0.78rem', padding: '4px 10px' }} onClick={refreshZenBalances}>↻ Refresh</button>}
        </div>
        <p className="muted" style={{ fontSize: '0.83rem', marginBottom: 20 }}>
          Pre-fund once, swap many times without an approval step each time.
          Useful for frequent traders. Withdraw back to your wallet at any time.
        </p>

        {!principal ? (
          <button className="btn-primary" onClick={onConnect} style={{ width: '100%' }}>Connect Wallet</button>
        ) : (
          <>
            <div className="quote-details" style={{ marginBottom: 20 }}>
              <div className="quote-row">
                <span className="muted">ICP in Zenswap</span>
                <span className="gold">{zenLoading ? '…' : toHuman(zenBalances.icpBalance)} ICP</span>
              </div>
              <div className="quote-row">
                <span className="muted">WLFI in Zenswap</span>
                <span className="gold">{zenLoading ? '…' : toHuman(zenBalances.wlfiBalance)} WLFI</span>
              </div>
            </div>

            {[{ token: 'ICP', label: 'ICP' }, { token: 'WLFI', label: 'WLFI' }].map(({ token, label }) => (
              <div key={token} style={{ marginBottom: 16 }}>
                <div className="swap-label" style={{ marginBottom: 6 }}>{label}</div>
                <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
                  <input
                    type="number" min="0" step="any" placeholder="Amount to deposit"
                    value={depositAmt[token]}
                    onChange={e => setDepositAmt(p => ({ ...p, [token]: e.target.value }))}
                    className="swap-input" style={{ flex: 1, minWidth: 100 }}
                  />
                  <button className="btn-primary" style={{ padding: '0 18px', fontSize: '0.9rem', whiteSpace: 'nowrap' }}
                    onClick={() => handleWalletAction('deposit', token, depositAmt[token], setDepositAmt)}>
                    ↓ Deposit
                  </button>
                  <input
                    type="number" min="0" step="any" placeholder="Amount to withdraw"
                    value={withdrawAmt[token]}
                    onChange={e => setWithdrawAmt(p => ({ ...p, [token]: e.target.value }))}
                    className="swap-input" style={{ flex: 1, minWidth: 100 }}
                  />
                  <button className="btn-ghost" style={{ padding: '0 18px', fontSize: '0.9rem', whiteSpace: 'nowrap' }}
                    onClick={() => handleWalletAction('withdraw', token, withdrawAmt[token], setWithdrawAmt)}>
                    ↑ Withdraw
                  </button>
                </div>
              </div>
            ))}

            {walletMsg && <div className="swap-success">{walletMsg}</div>}
            {walletErr && <div className="swap-error">{walletErr}</div>}
          </>
        )}
      </div>
      </details>
    </div>
  );
}
