import React, { useState, useEffect } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { useAuth, WALLETS } from '../context/AuthContext.jsx';
import { getActor } from '../declarations/index.js';
import './Navbar.css';

export default function Navbar() {
  const { pathname } = useLocation();
  const { isConnected, principal, walletType, disconnect, setShowModal } = useAuth();
  const [credits, setCredits] = useState(null);

  useEffect(() => {
    if (!isConnected) { setCredits(null); return; }
    getActor().getMyCredits().then((n) => setCredits(Number(n))).catch(() => {});
  }, [isConnected]);

  const walletInfo = WALLETS.find((w) => w.id === walletType);
  const shortPrincipal = principal
    ? principal.slice(0, 5) + '…' + principal.slice(-3)
    : '';

  return (
    <header className="navbar">
      <div className="navbar__inner">
        <Link to="/" className="navbar__brand">
          <span className="navbar__logo">🌐</span>
          <span className="navbar__title">
            <span className="navbar__poly">Polyglot</span>
            <span className="navbar__ai"> AI Tweeting</span>
          </span>
        </Link>

        <nav className="navbar__links">
          <a
            href="https://polyglot.fi"
            target="_blank"
            rel="noopener noreferrer"
            className="navbar__link"
          >
            Polyglot.fi
          </a>
          <a
            href="https://twitter.com/PolyglotAITweet"
            target="_blank"
            rel="noopener noreferrer"
            className="navbar__link navbar__link--twitter"
          >
            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
              <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-4.714-6.231-5.401 6.231H2.747l7.73-8.835L1.254 2.25H8.08l4.259 5.63 5.905-5.63zm-1.161 17.52h1.833L7.084 4.126H5.117z"/>
            </svg>
            @PolyglotAITweet
          </a>
        </nav>

        <div className="navbar__right">
          {isConnected ? (
            <div className="navbar__wallet-row">
              {credits !== null && (
                <Link to="/wallet" className="navbar__credits-badge" title="Wallet & credits" style={{ textDecoration: 'none' }}>
                  🎫 {credits}
                </Link>
              )}
              <span className="navbar__wallet-badge" title={principal}>
                {walletInfo?.icon} {shortPrincipal}
              </span>
              <button className="navbar__disconnect" onClick={disconnect} title="Disconnect wallet">
                Disconnect
              </button>
            </div>
          ) : (
            <button
              className="btn-secondary navbar__connect-btn"
              onClick={() => setShowModal(true)}
            >
              Connect Wallet
            </button>
          )}

          <Link
            to="/create"
            className={`btn-primary navbar__cta ${pathname === '/create' ? 'navbar__cta--active' : ''}`}
          >
            Create Video
          </Link>
        </div>
      </div>
    </header>
  );
}
