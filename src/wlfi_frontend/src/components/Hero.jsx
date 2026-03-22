import React from 'react';
import './Hero.css';

const TWITTER_TEXT = encodeURIComponent(
  '🔥 Just discovered $WLFI — Where Liars Find Inspiration\n' +
  'The ICP meme token that burns itself into existence.\n' +
  '5% tax · 2% burned forever · Trade on Zenswap\n'
);
const TWITTER_URL = encodeURIComponent('https://ezwfs-hyaaa-aaaan-q44ra-cai.icp0.io/');
const TWITTER_SHARE = `https://twitter.com/intent/tweet?text=${TWITTER_TEXT}&url=${TWITTER_URL}`;

export default function Hero({ stats, statsLoading }) {
  const burned = stats?.burned ?? 0n;
  const total  = stats?.totalSupply ?? 1_000_000_000_00000000n;
  const burnPct = total > 0n ? Number((burned * 10000n) / total) / 100 : 0;

  return (
    <section className="hero section">
      <div className="container hero-inner">
        <div className="hero-text">
          <div className="tag" style={{ marginBottom: '16px' }}>ICP Meme Token · ICRC-1/2</div>
          <h1 className="hero-title">
            Where <span className="gold">Liars</span><br />Find Inspiration
          </h1>
          <p className="hero-subtitle">
            The only token that rewards honesty—by taxing everything else.
            5% tax on every transfer: 2% burned forever, 3% to the cause.
          </p>
          <div className="hero-cta">
            <a href="#swap" className="btn-primary">Swap WLFI</a>
            <a href="#tokenomics" className="btn-secondary">View Tokenomics</a>
            <a href={TWITTER_SHARE} target="_blank" rel="noreferrer" className="btn-twitter">
              𝕏 Share
            </a>
          </div>
        </div>

        <div className="hero-visual">
          <div className="hero-logo-wrap">
            <img
              src="/wlfi-logo-512.png"
              alt="WLFI character"
              className="hero-logo-img"
              onError={e => { e.target.style.display = 'none'; }}
            />
            {/* Nose hover gag SVG overlay */}
            <div className="nose-tooltip">The nose knows 👃</div>
          </div>

          {/* Upside-down chart gag */}
          <div className="upside-chart">
            <div className="chart-label">MOON CRYPTO ✓</div>
            <svg viewBox="0 0 200 80" className="chart-svg" aria-hidden="true">
              <polyline
                points="0,70 20,55 40,60 60,45 80,50 100,35 120,40 140,25 160,18 180,10 200,5"
                fill="none" stroke="#e63946" strokeWidth="2.5" strokeLinejoin="round"
              />
              <polygon points="196,2 204,10 196,10" fill="#e63946" />
            </svg>
            <div className="chart-disclaimer">(chart is upside down — as intended)</div>
          </div>

          {/* Live burn ticker */}
          <div className="burn-ticker card" style={{ marginTop: '16px' }}>
            <span className="burn-label">🔥 Total Burned</span>
            <span className="burn-value gold">
              {statsLoading ? '…' : formatWLFI(burned)}
            </span>
            <span className="muted" style={{ fontSize: '0.75rem' }}>
              {burnPct.toFixed(4)}% of supply
            </span>
          </div>
        </div>
      </div>
    </section>
  );
}

function formatWLFI(raw) {
  if (raw === undefined || raw === null) return '0';
  const n = typeof raw === 'bigint' ? Number(raw) : raw;
  return (n / 1e8).toLocaleString('en-US', { maximumFractionDigits: 2 }) + ' WLFI';
}
