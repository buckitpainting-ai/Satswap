import React from 'react';
import { Typography, Box } from '@mui/material';

const CURRENCY_ICONS = {
  ICP:    { symbol: '∞',  color: '#00d4ff' },
  ckBTC:  { symbol: '₿',  color: '#f7931a' },
  ckETH:  { symbol: 'Ξ',  color: '#627eea' },
  ckUSDC: { symbol: '$',  color: '#2775ca' },
  ckSOL:  { symbol: '◎',  color: '#9945ff' },
};

function parseE8s(e8s, currency) {
  const dec = currency === 'ckUSDC' ? 6 : 8;
  const val = Number(e8s) / Math.pow(10, dec);
  if (val === 0) return '0';
  if (val < 0.001) return val.toExponential(2);
  if (val < 1) return val.toFixed(4);
  if (val < 1000) return val.toFixed(2);
  return val.toLocaleString(undefined, { maximumFractionDigits: 2 });
}

function formatUsd(usdValue) {
  if (usdValue === 0) return null;
  if (usdValue < 0.0001) return usdValue.toExponential(2);
  if (usdValue < 0.01)   return usdValue.toFixed(6);
  if (usdValue < 1)      return usdValue.toFixed(4);
  if (usdValue < 10000)  return usdValue.toFixed(2);
  return usdValue.toLocaleString(undefined, { maximumFractionDigits: 0 });
}

export default function PriceDisplay({ e8s, currency = 'ICP', size = 'body1', sx = {}, usdRate }) {
  const meta = CURRENCY_ICONS[currency] ?? { symbol: currency, color: '#7ea8c9' };
  const formatted = parseE8s(e8s, currency);

  const dec = currency === 'ckUSDC' ? 6 : 8;
  const amount = Number(e8s) / Math.pow(10, dec);
  const usdValue = usdRate && amount > 0 ? amount * usdRate : null;
  const usdStr   = usdValue != null ? formatUsd(usdValue) : null;

  return (
    <Box display="inline-flex" flexDirection="column" sx={sx}>
      <Box display="inline-flex" alignItems="baseline" gap={0.4}>
        <Typography
          component="span"
          variant={size}
          sx={{ color: meta.color, fontWeight: 700, fontFamily: '"Space Grotesk", sans-serif' }}
        >
          {meta.symbol}
        </Typography>
        <Typography
          component="span"
          variant={size}
          sx={{ color: 'text.primary', fontWeight: 700, fontFamily: '"Space Grotesk", sans-serif' }}
        >
          {formatted}
        </Typography>
        <Typography component="span" variant="caption" sx={{ color: 'text.secondary', ml: 0.3 }}>
          {currency}
        </Typography>
      </Box>
      {usdStr && (
        <Typography variant="caption" sx={{ color: 'text.disabled', fontSize: '0.67rem', lineHeight: 1.2 }}>
          ≈&nbsp;${usdStr}
        </Typography>
      )}
    </Box>
  );
}
