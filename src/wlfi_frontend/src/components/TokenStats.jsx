import React from 'react';
import './TokenStats.css';

export default function TokenStats({ stats, loading }) {
  const items = [
    {
      label: 'Total Supply',
      value: stats?.totalSupply,
      format: v => formatWLFI(v),
      icon: '💎',
    },
    {
      label: 'Total Burned 🔥',
      value: stats?.burned,
      format: v => formatWLFI(v),
      icon: '🔥',
      accent: true,
    },
    {
      label: 'Circulating Supply',
      value: stats && stats.totalSupply !== undefined && stats.burned !== undefined
        ? stats.totalSupply - stats.burned
        : undefined,
      format: v => formatWLFI(v),
      icon: '🔄',
    },
    {
      label: 'Max Supply',
      value: 100_000_000_000_000_000n,
      format: v => formatWLFI(v),
      icon: '📊',
    },
    {
      label: 'Transfer Tax',
      value: '5%',
      format: v => v,
      icon: '💸',
    },
    {
      label: 'Burn Rate',
      value: '2% per tx',
      format: v => v,
      icon: '♨️',
      accent: true,
    },
    {
      label: 'Marketing Rate',
      value: '3% per tx',
      format: v => v,
      icon: '📣',
    },
    {
      label: 'Decimals',
      value: '8',
      format: v => v,
      icon: '🔢',
    },
  ];

  return (
    <div className="stats-section">
      <h2 className="stats-heading">Token <span className="gold">Stats</span></h2>
      <div className="stats-grid">
        {items.map(item => (
          <div key={item.label} className={`stat-card card ${item.accent ? 'accent' : ''}`}>
            <div className="stat-icon">{item.icon}</div>
            <div className="stat-label muted">{item.label}</div>
            <div className="stat-value">
              {loading && item.value === undefined
                ? <span className="stat-loading" />
                : item.format(item.value)}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

function formatWLFI(raw) {
  if (raw === undefined || raw === null) return '—';
  const n = typeof raw === 'bigint' ? Number(raw) : Number(raw);
  if (n >= 1e9) return (n / 1e17).toLocaleString('en-US', { maximumFractionDigits: 2 }) + 'B';
  if (n >= 1e6) return (n / 1e14).toLocaleString('en-US', { maximumFractionDigits: 2 }) + 'M';
  return (n / 1e8).toLocaleString('en-US', { maximumFractionDigits: 4 });
}
