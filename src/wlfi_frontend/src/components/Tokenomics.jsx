import React from 'react';
import './Tokenomics.css';

const SLICES = [
  { label: 'Recipients (net)',      pct: 95, color: '#FFD700' },
  { label: 'Auto-Burn 🔥',         pct: 2,  color: '#e63946' },
  { label: 'Marketing / Dev',       pct: 3,  color: '#4ecdc4' },
];

export default function Tokenomics({ stats }) {
  const burned    = stats?.burned    ?? 0n;
  const maxSupply = 100_000_000_000_000_000n;
  const burnPct   = maxSupply > 0n ? Number((burned * 10000n) / maxSupply) / 100 : 0;

  return (
    <div className="tokenomics-section">
      <h2 className="tok-heading">Token<span className="gold">omics</span></h2>
      <p className="muted" style={{ textAlign: 'center', marginBottom: 40 }}>
        Every transfer distributes automatically — no middleman, fully on-chain.
      </p>

      <div className="tok-grid">
        {/* Donut chart */}
        <div className="tok-donut-wrap card">
          <h3 className="tok-sub">Per-Transfer Split</h3>
          <svg viewBox="0 0 200 200" className="tok-donut">
            <DonutSlices slices={SLICES} />
            <text x="100" y="95" textAnchor="middle" fill="#FFD700" fontSize="22" fontWeight="900">5%</text>
            <text x="100" y="115" textAnchor="middle" fill="#888" fontSize="11">total tax</text>
          </svg>
          <div className="tok-legend">
            {SLICES.map(s => (
              <div key={s.label} className="tok-legend-item">
                <span className="tok-dot" style={{ background: s.color }} />
                <span>{s.label}</span>
                <span className="tok-pct" style={{ color: s.color }}>{s.pct}%</span>
              </div>
            ))}
          </div>
        </div>

        {/* Supply breakdown */}
        <div className="tok-supply card">
          <h3 className="tok-sub">Supply Schedule</h3>
          <div className="supply-rows">
            <SupplyRow label="Max Supply"        value="1,000,000,000 WLFI" accent />
            <SupplyRow label="Initial Mint"      value="1,000,000,000 WLFI" />
            <SupplyRow label="Burned to Date"    value={formatWLFI(burned)} red />
            <SupplyRow label="Burn %"            value={burnPct.toFixed(4) + '%'} red />
            <SupplyRow label="Decimals"          value="8" />
            <SupplyRow label="Protocol Fee"      value="0 (tax in logic)" />
          </div>

          <div className="burn-bar-wrap">
            <div className="burn-bar-label">
              <span>Supply burned</span>
              <span style={{ color: '#e63946' }}>{burnPct.toFixed(4)}%</span>
            </div>
            <div className="burn-bar-track">
              <div className="burn-bar-fill" style={{ width: Math.min(burnPct * 5, 100) + '%' }} />
            </div>
          </div>

          <div className="tok-whitelist-note">
            <strong className="gold">Tax-Exempt:</strong> Zenswap liquidity ops are whitelisted so LP
            seeding and routing don't eat the 5% tax — you only pay it on direct wallet-to-wallet
            transfers and user swaps.
          </div>
        </div>
      </div>
    </div>
  );
}

// ── Simple SVG donut chart ────────────────────────────────────────────────────
function DonutSlices({ slices }) {
  const r = 70, cx = 100, cy = 100;
  const circumference = 2 * Math.PI * r;
  let cumulative = 0;
  return (
    <>
      {slices.map(s => {
        const dash   = (s.pct / 100) * circumference;
        const offset = -(cumulative / 100) * circumference;
        cumulative += s.pct;
        return (
          <circle
            key={s.label}
            cx={cx} cy={cy} r={r}
            fill="none"
            stroke={s.color}
            strokeWidth="28"
            strokeDasharray={`${dash} ${circumference}`}
            strokeDashoffset={offset}
            transform="rotate(-90 100 100)"
          />
        );
      })}
    </>
  );
}

function SupplyRow({ label, value, accent, red }) {
  return (
    <div className="supply-row">
      <span className="muted">{label}</span>
      <span style={{ color: accent ? '#FFD700' : red ? '#e63946' : 'var(--text)', fontWeight: 600 }}>
        {value}
      </span>
    </div>
  );
}

function formatWLFI(raw) {
  if (!raw && raw !== 0n) return '0 WLFI';
  const n = Number(raw) / 1e8;
  return n.toLocaleString('en-US', { maximumFractionDigits: 2 }) + ' WLFI';
}
