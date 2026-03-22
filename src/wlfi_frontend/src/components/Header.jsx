import React, { useState, useRef, useEffect } from 'react';
import './Header.css';

export default function Header({ principal, connecting, onConnect, onDisconnect }) {
  const [menuOpen, setMenuOpen]     = useState(false);
  const [showPopup, setShowPopup]   = useState(false);
  const [copied, setCopied]         = useState(false);
  const popupRef = useRef(null);
  const btnRef   = useRef(null);

  const shortPrincipal = principal
    ? principal.slice(0, 8) + '…' + principal.slice(-4)
    : null;

  // Close popup when clicking outside
  useEffect(() => {
    function handler(e) {
      if (popupRef.current && !popupRef.current.contains(e.target) &&
          btnRef.current   && !btnRef.current.contains(e.target)) {
        setShowPopup(false);
      }
    }
    document.addEventListener('mousedown', handler);
    return () => document.removeEventListener('mousedown', handler);
  }, []);

  function handleChipClick() {
    setShowPopup(v => !v);
    setCopied(false);
  }

  function handleCopy() {
    if (!principal) return;
    // Try every method available
    const tryExec = () => {
      const ta = document.createElement('textarea');
      ta.value = principal;
      ta.setAttribute('readonly', '');
      ta.style.cssText = 'position:fixed;top:-9999px;left:-9999px;width:2em;height:2em;opacity:0';
      document.body.appendChild(ta);
      ta.focus();
      ta.setSelectionRange(0, principal.length);
      try { document.execCommand('copy'); } catch (_) {}
      document.body.removeChild(ta);
    };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(principal)
        .catch(() => tryExec());
    } else {
      tryExec();
    }
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }

  return (
    <header className="header">
      <div className="header-inner container">
        <a href="#" className="header-logo">
          <img src="/wlfi-logo-128.png" alt="WLFI Logo" width="40" height="40" />
          <span className="header-logo-text">WLFI</span>
        </a>

        <nav className={`header-nav ${menuOpen ? 'open' : ''}`}>
          <a href="#stats"      onClick={() => setMenuOpen(false)}>Stats</a>
          <a href="#swap"       onClick={() => setMenuOpen(false)}>Swap</a>
          <a href="#tokenomics" onClick={() => setMenuOpen(false)}>Tokenomics</a>
          <a href="#about"      onClick={() => setMenuOpen(false)}>About</a>
          <a href="https://polyglot.fi" target="_blank" rel="noreferrer">Polyglot.fi ↗</a>
        </nav>

        <div className="header-actions">
          {principal ? (
            <div className="wallet-info" style={{ position: 'relative' }}>
              <button
                ref={btnRef}
                className="wallet-address copy-btn"
                onClick={handleChipClick}
                title="Click to view &amp; copy your Principal ID"
              >
                {shortPrincipal}
                <span className="copy-icon">⧗</span>
              </button>

              {showPopup && (
                <div className="principal-popup" ref={popupRef}>
                  <div className="principal-popup-label">Your Principal ID</div>
                  <input
                    className="principal-popup-input"
                    type="text"
                    readOnly
                    value={principal}
                    onFocus={e => e.target.select()}
                    onClick={e => e.target.select()}
                  />
                  <button className="principal-popup-copy" onClick={handleCopy}>
                    {copied ? '✓ Copied!' : '⎘ Copy'}
                  </button>
                </div>
              )}

              <button className="btn-secondary" onClick={onDisconnect} style={{ padding: '8px 16px', fontSize: '0.85rem' }}>
                Disconnect
              </button>
            </div>
          ) : (
            <button className="btn-primary" onClick={onConnect} disabled={connecting}
              style={{ padding: '10px 20px', fontSize: '0.9rem' }}>
              {connecting ? <><span className="spinner" />Connecting…</> : 'Connect Wallet'}
            </button>
          )}
          <button className={`hamburger ${menuOpen ? 'active' : ''}`} onClick={() => setMenuOpen(v => !v)}
            aria-label="Toggle menu">
            <span /><span /><span />
          </button>
        </div>
      </div>
    </header>
  );
}
