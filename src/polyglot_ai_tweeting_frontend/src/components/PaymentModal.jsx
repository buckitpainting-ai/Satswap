import React from 'react';
import './PaymentModal.css';

export default function PaymentModal({
  character,
  languageCode,
  messageText,
  postingMode,
  creditCost,
  creditBalance,
  onConfirm,
  onCancel,
  disabled,
  onBuyCredits,
}) {
  const hasEnough = creditBalance >= creditCost;

  return (
    <div className="pay-modal__overlay" onClick={onCancel}>
      <div className="pay-modal" onClick={(e) => e.stopPropagation()} role="dialog" aria-modal="true">
        <div className="pay-modal__header">
          <h2>Confirm Video</h2>
          <button className="pay-modal__close" onClick={onCancel} aria-label="Close">✕</button>
        </div>

        <div className="pay-modal__summary">
          <div className="pay-modal__summary-row">
            <span>Character</span>
            <strong>{character?.name}</strong>
          </div>
          <div className="pay-modal__summary-row">
            <span>Language</span>
            <strong>{languageCode?.toUpperCase()}</strong>
          </div>
          <div className="pay-modal__summary-row">
            <span>Post to</span>
            <strong>{postingMode === 'own' ? 'My Twitter account' : '@PolyglotAITweet'}</strong>
          </div>
          <div className="pay-modal__summary-row pay-modal__summary-row--message">
            <span>Message</span>
            <em>"{messageText?.slice(0, 80)}{messageText?.length > 80 ? '…' : ''}"</em>
          </div>
        </div>

        <div className="pay-modal__fee">
          <div className="pay-modal__fee-amount">🎫 {creditCost} credit{creditCost !== 1 ? 's' : ''}</div>
          <div className="pay-modal__fee-usd">Your balance: {creditBalance} credit{creditBalance !== 1 ? 's' : ''}</div>
        </div>

        {!hasEnough && (
          <p className="pay-modal__notice" style={{ color: 'var(--error, #f87171)', borderLeft: '3px solid var(--error, #f87171)', paddingLeft: 10 }}>
            ⚠️ Not enough credits.{' '}
            <button
              onClick={onBuyCredits}
              style={{ color: 'var(--accent-light)', textDecoration: 'underline', background: 'none', border: 'none', cursor: 'pointer', padding: 0, font: 'inherit' }}
            >
              Buy more →
            </button>
          </p>
        )}

        <div className="pay-modal__actions">
          <button className="btn-secondary" onClick={onCancel} disabled={disabled}>Cancel</button>
          <button
            className="btn-primary"
            onClick={onConfirm}
            disabled={disabled || !hasEnough}
          >
            {disabled
              ? <><span className="spinner" style={{ width: 14, height: 14, marginRight: 8 }} />Creating…</>
              : `🎬 Start (${creditCost} credit${creditCost !== 1 ? 's' : ''})`
            }
          </button>
        </div>
      </div>
    </div>
  );
}
