import React from 'react';
import { useAuth, WALLETS } from '../context/AuthContext.jsx';
import './WalletModal.css';

export default function WalletModal() {
  const { connect, connecting, connectError, setShowModal } = useAuth();

  return (
    <div className="wallet-modal__overlay" onClick={() => setShowModal(false)}>
      <div className="wallet-modal" onClick={(e) => e.stopPropagation()} role="dialog" aria-modal="true" aria-label="Connect Wallet">
        <div className="wallet-modal__header">
          <h2>Connect Wallet</h2>
          <button className="wallet-modal__close" onClick={() => setShowModal(false)} aria-label="Close">✕</button>
        </div>

        <p className="wallet-modal__subtitle">
          Choose how you want to sign in and pay for your video tweets.
        </p>

        <div className="wallet-modal__list">
          {WALLETS.map((w) => (
            <button
              key={w.id}
              className="wallet-modal__option"
              onClick={() => connect(w.id)}
              disabled={connecting}
              style={{ '--wallet-color': w.color }}
            >
              <span className="wallet-modal__icon">{w.icon}</span>
              <span className="wallet-modal__info">
                <span className="wallet-modal__name">{w.name}</span>
                <span className="wallet-modal__desc">{w.desc}</span>
              </span>
              {connecting ? (
                <span className="spinner wallet-modal__spinner" />
              ) : (
                <span className="wallet-modal__arrow">→</span>
              )}
            </button>
          ))}
        </div>

        {connectError && (
          <p className="wallet-modal__error">{connectError}</p>
        )}

        <p className="wallet-modal__footer">
          By connecting you agree to the{' '}
          <a href="https://polyglot.fi/terms" target="_blank" rel="noopener noreferrer">Terms of Service</a>.
          Your wallet is never stored on our servers.
        </p>
      </div>
    </div>
  );
}
