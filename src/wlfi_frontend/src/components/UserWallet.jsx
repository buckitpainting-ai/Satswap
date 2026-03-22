import React, { useState, useCallback } from 'react';
import './UserWallet.css';

const E8S = 1e8;
const fmt = (raw) =>
  (Number(raw) / E8S).toLocaleString(undefined, { minimumFractionDigits: 4, maximumFractionDigits: 4 });

function CopyField({ label, value, hint }) {
  const [copied, setCopied] = useState(false);

  function copy() {
    const tryExec = () => {
      const ta = document.createElement('textarea');
      ta.value = value;
      ta.setAttribute('readonly', '');
      ta.style.cssText = 'position:fixed;top:-9999px;left:-9999px;width:2em;height:2em;opacity:0';
      document.body.appendChild(ta);
      ta.focus();
      ta.setSelectionRange(0, value.length);
      try { document.execCommand('copy'); } catch (_) {}
      document.body.removeChild(ta);
    };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(value).catch(tryExec);
    } else {
      tryExec();
    }
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }

  return (
    <div className="uw-copy-field">
      <div className="uw-copy-label">{label}</div>
      <div className="uw-copy-row">
        <input
          className="uw-copy-input"
          type="text"
          readOnly
          value={value}
          onFocus={e => e.target.select()}
          onClick={e => e.target.select()}
        />
        <button className="uw-copy-btn" onClick={copy} title="Copy to clipboard">
          {copied ? '✓' : '⎘'}
        </button>
      </div>
      {hint && <div className="uw-copy-hint">{hint}</div>}
    </div>
  );
}

export default function UserWallet({
  principal,
  sessionFlushed,
  icpBalance,
  icpLoading,
  wlfiBalance,
  wlfiLoading,
  accountId,
  onRefresh,
  onConnect,
  onSendIcp,
  onSendWlfi,
  onFundZenswap,
}) {
  const [sendToken, setSendToken] = useState('ICP');
  const [sendTo, setSendTo] = useState('');
  const [sendAmount, setSendAmount] = useState('');
  const [sending, setSending] = useState(false);
  const [sendError, setSendError] = useState('');
  const [sendSuccess, setSendSuccess] = useState('');

  async function handleSend() {
    setSendError('');
    setSendSuccess('');
    if (!sendTo.trim()) { setSendError('Enter a recipient Principal ID'); return; }
    if (!sendAmount || Number(sendAmount) <= 0) { setSendError('Enter an amount'); return; }
    setSending(true);
    try {
      const fn = sendToken === 'ICP' ? onSendIcp : onSendWlfi;
      await fn(sendTo.trim(), Number(sendAmount));
      setSendSuccess(`Sent ${sendAmount} ${sendToken} successfully!`);
      setSendTo('');
      setSendAmount('');
      onRefresh && onRefresh();
    } catch (e) {
      setSendError(e.message || 'Send failed');
    } finally {
      setSending(false);
    }
  }

  const maxBalance = Number(sendToken === 'ICP' ? icpBalance : wlfiBalance) / 1e8;
  const maxSendable = sendToken === 'ICP' ? Math.max(0, maxBalance - 0.0001) : maxBalance;
  return (
    <section className="uw-section card" id="wallet">
      <div className="uw-header">
        <h3 className="uw-title">My Wallet <span className="uw-badge">On-chain</span></h3>
        {principal && (
          <button className="uw-refresh" onClick={onRefresh} title="Refresh balances">↻ Refresh</button>
        )}
      </div>

      {!principal ? (
        <div className="uw-connect">
          {sessionFlushed && (
            <div className="uw-notice" style={{ marginBottom: 12 }}>
              <span>🔄</span>
              <span><strong>Security update applied.</strong> Your previous session was reset. Please reconnect to continue.</span>
            </div>
          )}
          <p className="muted">Connect your Internet Identity to view balances and deposit addresses.</p>
          <button className="btn-primary" onClick={onConnect}>Connect Wallet</button>
        </div>
      ) : (
        <>
          {/* Live balances */}
          <div className="uw-balances">
            <div className="uw-balance-row">
              <span className="uw-bal-label">ICP</span>
              <span className="uw-bal-amount">{icpLoading ? '…' : fmt(icpBalance)} <span className="muted">ICP</span></span>
            </div>
            <div className="uw-balance-row">
              <span className="uw-bal-label">WLFI</span>
              <span className="uw-bal-amount">{wlfiLoading ? '…' : fmt(wlfiBalance)} <span className="muted">WLFI</span></span>
            </div>
          </div>

          {/* Receive addresses */}
          <div className="uw-addresses">
            <h4 className="uw-addr-heading">Receive Addresses</h4>

            <CopyField
              label="Principal ID — use for WLFI, ICRC-1 tokens, and NNS wallet transfers"
              value={principal}
              hint="Copy this to receive WLFI or ICP from the NNS Dapp, Plug, or any ICRC-1 compatible wallet."
            />

            {accountId && (
              <CopyField
                label="Account ID (legacy hex) — use for exchanges and legacy ICP wallets"
                value={accountId}
                hint="Some CEX withdrawals and older wallets require this format. This is derived from your Principal with the default subaccount."
              />
            )}
          </div>

          {/* Send */}
          <div className="uw-send">
            <h4 className="uw-addr-heading">Send</h4>
            <div className="uw-send-row">
              <select
                className="uw-send-select"
                value={sendToken}
                onChange={e => { setSendToken(e.target.value); setSendError(''); setSendSuccess(''); }}
              >
                <option value="ICP">ICP</option>
                <option value="WLFI">WLFI</option>
              </select>
            </div>
            <input
              className="uw-send-input"
              type="text"
              placeholder="Recipient Principal ID"
              value={sendTo}
              onChange={e => setSendTo(e.target.value)}
            />
            <div className="uw-send-row">
              <input
                className="uw-send-input"
                style={{ flex: 1 }}
                type="number"
                placeholder="Amount"
                min="0"
                value={sendAmount}
                onChange={e => setSendAmount(e.target.value)}
              />
              <button
                className="uw-copy-btn"
                onClick={() => setSendAmount(String(maxSendable))}
                title="Send maximum available"
              >MAX</button>
            </div>
            {sendError && <div className="uw-send-status uw-send-error">{sendError}</div>}
            {sendSuccess && <div className="uw-send-status uw-send-ok">{sendSuccess}</div>}
            <button
              className="btn-primary"
              style={{ width: '100%', marginTop: 4 }}
              onClick={handleSend}
              disabled={sending}
            >
              {sending ? 'Sending…' : `Send ${sendToken}`}
            </button>
          </div>

          <div className="uw-notice">
            <span>💡</span>
            <span>
              Send ICP or WLFI to your address above. Then head to the <strong>Swap</strong> section
              and click <strong>Swap Now</strong> — funds are pulled directly from your wallet in one step, no pre-funding needed.
            </span>
          </div>
        </>
      )}
    </section>
  );
}
