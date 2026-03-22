import React from 'react';
import './About.css';

export default function About() {
  return (
    <div className="about-section">
      <h2 className="about-heading">About <span className="gold">WLFI</span></h2>

      <div className="about-grid">
        <div className="card about-card">
          <h3>🎭 The Lore</h3>
          <p>
            Somewhere between a cartoonist's studio and a Senate hearing, <strong>WLFI</strong> was born.
            Our mascot — a golden-haired caricature clutching an upside-down moon chart — embodies the
            eternal truth: the market is always right, except when it isn't, and especially when someone
            tells you it definitely is.
          </p>
          <p>
            "Where Liars Find Inspiration" is not just a token name. It is a mirror.
          </p>
        </div>

        <div className="card about-card">
          <h3>⚙️ How It Works</h3>
          <ul className="about-list">
            <li>Built on <strong>Internet Computer Protocol (ICP)</strong> — fully on-chain, no bridges, no validators</li>
            <li>ICRC-1 + ICRC-2 standard — compatible with every ICP wallet and DEX</li>
            <li>5% transfer tax: <span style={{ color: '#e63946' }}>2% burned</span> + <span style={{ color: '#4ecdc4' }}>3% to dev/marketing</span></li>
            <li>Tax logic runs entirely in the canister smart contract — trustless and transparent</li>
            <li>Zenswap whitelisted: LP seeding and DEX routing are tax-free</li>
            <li>Owner can pause tax for safe LP bootstrapping</li>
          </ul>
        </div>

        <div className="card about-card">
          <h3>📜 Disclaimer</h3>
          <p>
            WLFI is a <strong>satirical meme token</strong>. It is creative commentary in the grand tradition
            of political cartoons, parody, and the First Amendment. No actual politicians were harmed in the
            making of this token — only their credibility, and only metaphorically.
          </p>
          <p>
            This is not financial advice. The chart is intentionally upside down. Past performance is a
            lie. Future performance is also probably a lie. Trade responsibly. Or don't — we're a meme, not
            your financial advisor.
          </p>
        </div>

        <div className="card about-card">
          <h3>🔗 Ecosystem</h3>
          <ul className="about-list">
            <li><a href="https://polyglot.fi" target="_blank" rel="noreferrer">Polyglot.fi ↗</a> — Ecosystem home</li>
            <li><a href="https://app.zenswap.io" target="_blank" rel="noreferrer">Zenswap ↗</a> — Primary DEX</li>
            <li>
              Ledger canister: <code className="code-tag">eqvoo-rqaaa-aaaan-q44qq-cai</code>
            </li>
            <li>
              Frontend canister: <code className="code-tag">ezwfs-hyaaa-aaaan-q44ra-cai</code>
            </li>
          </ul>
        </div>
      </div>
    </div>
  );
}
