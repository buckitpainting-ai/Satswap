import React, { useState } from 'react';
import './Footer.css';

const WLFI_CANISTER = 'eqvoo-rqaaa-aaaan-q44qq-cai';
const TWITTER_TEXT = encodeURIComponent(
  '🔥 Just discovered $WLFI — Where Liars Find Inspiration\n' +
  'The ICP meme token that burns itself into existence.\n' +
  '5% tax · 2% burned forever · Trade on Zenswap\n'
);
const TWITTER_URL = encodeURIComponent('https://ezwfs-hyaaa-aaaan-q44ra-cai.icp0.io/');
const TWITTER_SHARE = `https://twitter.com/intent/tweet?text=${TWITTER_TEXT}&url=${TWITTER_URL}`;

export default function Footer() {
  const [addrCopied, setAddrCopied] = useState(false);

  function copyTokenAddress() {
    const ta = document.createElement('textarea');
    ta.value = WLFI_CANISTER;
    ta.setAttribute('readonly', '');
    ta.style.cssText = 'position:fixed;top:-9999px;left:-9999px;white-space:pre;width:2em;height:2em;opacity:0';
    document.body.appendChild(ta);
    ta.focus();
    ta.setSelectionRange(0, ta.value.length);
    document.execCommand('copy');
    document.body.removeChild(ta);
    setAddrCopied(true);
    setTimeout(() => setAddrCopied(false), 2000);
  }

  return (
    <footer className="footer">
      <div className="container footer-inner">
        <div className="footer-brand">
          <img src="/wlfi-logo-128.png" alt="WLFI" width="32" height="32" style={{ borderRadius: '50%' }} />
          <span className="gold" style={{ fontWeight: 900, fontSize: '1.1rem' }}>WLFI</span>
        </div>

        <div className="footer-links">
          <a href="https://polyglot.fi" target="_blank" rel="noreferrer">Polyglot.fi</a>
          <a href="https://gy7ul-cyaaa-aaaan-qz5sq-cai.raw.ic0.app" target="_blank" rel="noreferrer">Zenswap</a>
          <a href="https://dashboard.internetcomputer.org" target="_blank" rel="noreferrer">ICP Dashboard</a>
          <a href="#about">About</a>
          <a href={TWITTER_SHARE} target="_blank" rel="noreferrer" className="footer-twitter">
            𝕏 Share on X
          </a>
        </div>

        <div className="footer-token-address">
          <span className="muted" style={{ fontSize: '0.78rem' }}>WLFI Token Address:</span>
          <button className="token-addr-btn" onClick={copyTokenAddress} title="Click to copy WLFI canister ID">
            <code>{WLFI_CANISTER}</code>
            <span className="copy-icon">{addrCopied ? '✓' : '⎘'}</span>
          </button>
        </div>

        <div className="footer-copy muted">
          © {new Date().getFullYear()} WLFI — Satire lives on-chain.
          Not financial advice. The chart is always upside down.
        </div>
      </div>
    </footer>
  );
}
