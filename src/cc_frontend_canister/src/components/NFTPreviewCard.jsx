import React from 'react';
import { Box, Typography, Chip, Paper } from '@mui/material';
import { alpha } from '@mui/material/styles';
import ChainBadge, { STANDARD_COLORS } from './ChainBadge';
import PriceDisplay from './PriceDisplay';
import { usePrices } from '../hooks/usePrices';

/**
 * NFTPreviewCard — live preview of a minting form's current state.
 * Used as the sticky right-panel in the Create wizard (Track C Phase 3).
 */
export default function NFTPreviewCard({
  name,
  imageUrl,
  standard = 'ICRC7',
  price,
  currency = 'ICP',
  attrs = [],       // [{ key, value, type }]
  editionCount = 1,
}) {
  const usdRates    = usePrices();
  const accentColor = STANDARD_COLORS[standard]?.color ?? '#00d4ff';
  const priceNum    = parseFloat(price || '0');
  const priceE8s    = priceNum > 0 ? BigInt(Math.floor(priceNum * 1e8)) : 0n;

  return (
    <Paper
      elevation={0}
      sx={{
        background: '#0a1628',
        border: `1px solid ${alpha(accentColor, 0.3)}`,
        borderRadius: 3,
        overflow: 'hidden',
        boxShadow: `0 0 24px ${alpha(accentColor, 0.1)}`,
      }}
    >
      {/* Image area */}
      <Box sx={{ position: 'relative', pt: '100%', background: alpha(accentColor, 0.04) }}>
        {imageUrl ? (
          <Box
            component="img" src={imageUrl} alt={name || 'NFT preview'}
            sx={{
              position: 'absolute', top: 0, left: 0,
              width: '100%', height: '100%', objectFit: 'cover',
            }}
          />
        ) : (
          <Box sx={{
            position: 'absolute', top: 0, left: 0, width: '100%', height: '100%',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            flexDirection: 'column', gap: 1,
          }}>
            <Typography sx={{ fontSize: '3rem', opacity: 0.15 }}>🖼️</Typography>
            <Typography variant="caption" color="text.disabled">Upload an image to preview</Typography>
          </Box>
        )}

        {/* Standard badge */}
        <Box sx={{ position: 'absolute', top: 8, right: 8 }}>
          <ChainBadge standard={standard} />
        </Box>

        {/* Edition badge */}
        {editionCount > 1 && (
          <Chip
            label={`×${editionCount} editions`}
            size="small"
            sx={{
              position: 'absolute', bottom: 8, left: 8,
              background: alpha('#fff', 0.14), color: '#fff',
              fontSize: '0.65rem', fontWeight: 700,
            }}
          />
        )}
      </Box>

      {/* Metadata */}
      <Box sx={{ p: 2 }}>
        <Typography variant="body1" fontWeight={700} noWrap sx={{ mb: 1 }}>
          {name
            ? (editionCount > 1 ? `${name} #1 – #${editionCount}` : name)
            : <Box component="span" sx={{ opacity: 0.3 }}>Untitled NFT</Box>
          }
        </Typography>

        {/* Attribute chips */}
        {attrs.length > 0 && (
          <Box display="flex" flexWrap="wrap" gap={0.5} mb={1.5}>
            {attrs.slice(0, 8).map((a, i) => (
              <Chip key={i} size="small"
                label={a.type === 'number' ? `${a.key}: ${a.value}` : a.value || a.key}
                sx={{
                  background: alpha(accentColor, 0.08),
                  color: 'text.secondary',
                  fontSize: '0.65rem',
                  border: `1px solid ${alpha(accentColor, 0.15)}`,
                }}
              />
            ))}
            {attrs.length > 8 && (
              <Chip size="small" label={`+${attrs.length - 8} more`}
                sx={{ background: 'transparent', color: 'text.disabled', fontSize: '0.65rem' }} />
            )}
          </Box>
        )}

        {/* Price */}
        {priceE8s > 0n && (
          <Box sx={{ borderTop: `1px solid ${alpha('#fff', 0.07)}`, pt: 1.5 }}>
            <Typography variant="caption" color="text.secondary" display="block" mb={0.25}>
              {editionCount > 1 ? 'Price per edition' : 'Price'}
            </Typography>
            <PriceDisplay
              e8s={priceE8s}
              currency={currency}
              size="h6"
              usdRate={usdRates?.[currency]}
            />
          </Box>
        )}
      </Box>
    </Paper>
  );
}
