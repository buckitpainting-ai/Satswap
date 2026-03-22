import React, { useRef, useEffect, useState } from 'react';
import { Box, Typography, Tooltip } from '@mui/material';
import { alpha, keyframes } from '@mui/system';
import { motion, AnimatePresence } from 'framer-motion';
import { usePrices } from '../hooks/usePrices';

// ── Animations ────────────────────────────────────────────────────────────────

// Spinning conic-gradient border (multi-shade green)
const spinGreen = keyframes`
  from { transform: rotate(0deg); }
  to   { transform: rotate(360deg); }
`;

// Soft pulse on the glow
const glowPulse = keyframes`
  0%, 100% { box-shadow: 0 0 8px 2px rgba(0,255,100,0.35), 0 0 20px 4px rgba(0,200,80,0.18); }
  50%       { box-shadow: 0 0 14px 4px rgba(0,255,100,0.55), 0 0 32px 8px rgba(0,200,80,0.28); }
`;

function formatPrice(usd) {
  if (!usd) return '…';
  if (usd >= 100000) return `$${(usd / 1000).toFixed(1)}k`;
  return '$' + usd.toLocaleString(undefined, { maximumFractionDigits: 0 });
}

/**
 * BtcTicker — live Bitcoin price pill with a spinning multi-green glowing border.
 * Fits in the AppBar. Flash-animates when price changes.
 */
export default function BtcTicker({ sx = {} }) {
  const rates      = usePrices();
  const btcPrice   = rates?.ckBTC ?? null;
  const prevRef    = useRef(btcPrice);
  const [flash, setFlash] = useState(false);

  useEffect(() => {
    if (btcPrice !== null && btcPrice !== prevRef.current) {
      prevRef.current = btcPrice;
      setFlash(true);
      const t = setTimeout(() => setFlash(false), 700);
      return () => clearTimeout(t);
    }
  }, [btcPrice]);

  return (
    <Tooltip title="Live Bitcoin price (CoinGecko, updates every 60s)" arrow>
      {/* Outer spinning gradient ring */}
      <Box sx={{
        position: 'relative',
        borderRadius: '20px',
        p: '2px',
        flexShrink: 0,
        // The pseudo-element trick: we rotate a conic-gradient child
        overflow: 'hidden',
        animation: `${glowPulse} 2.4s ease-in-out infinite`,
        ...sx,
      }}>
        {/* Spinning colour wheel */}
        <Box sx={{
          position: 'absolute',
          inset: '-60%',
          background: 'conic-gradient(from 0deg, #00ff64, #00e040, #39ff14, #7fff00, #00c853, #00e676, #69ff47, #00ff64)',
          animation: `${spinGreen} 3s linear infinite`,
          borderRadius: '50%',
          zIndex: 0,
        }} />

        {/* Inner pill */}
        <Box sx={{
          position: 'relative', zIndex: 1,
          display: 'flex', alignItems: 'center', gap: 0.75,
          background: '#050d1a',
          borderRadius: '18px',
          px: 1.4, py: 0.5,
          cursor: 'default',
        }}>
          {/* Bitcoin ₿ icon */}
          <Typography sx={{
            fontSize: '0.85rem',
            fontWeight: 800,
            color: '#f7931a',
            lineHeight: 1,
            textShadow: '0 0 8px rgba(247,147,26,0.6)',
          }}>
            ₿
          </Typography>

          {/* Price with flash animation */}
          <AnimatePresence mode="wait">
            <motion.span
              key={String(btcPrice)}
              initial={{ opacity: 0, y: -6 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: 6 }}
              transition={{ duration: 0.25 }}
            >
              <Typography sx={{
                fontSize: '0.8rem',
                fontWeight: 700,
                fontFamily: '"Space Grotesk", monospace',
                color: flash ? '#00ff64' : '#e8f5e9',
                letterSpacing: '0.02em',
                lineHeight: 1,
                transition: 'color 0.3s',
                textShadow: flash ? '0 0 10px rgba(0,255,100,0.8)' : 'none',
              }}>
                {formatPrice(btcPrice)}
              </Typography>
            </motion.span>
          </AnimatePresence>
        </Box>
      </Box>
    </Tooltip>
  );
}
