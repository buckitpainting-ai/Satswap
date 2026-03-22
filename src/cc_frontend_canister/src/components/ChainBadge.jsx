import React from 'react';
import { Chip, Tooltip } from '@mui/material';
import { alpha } from '@mui/material/styles';

const STANDARDS = {
  // Bitcoin chain
  Ordinal:   { label: '₿ Ordinal',    color: '#f7931a', group: 'bitcoin' },
  Rune:      { label: '₿ Rune',       color: '#f4a340', group: 'bitcoin' },
  BRC20:     { label: '₿ BRC-20',     color: '#e8891a', group: 'bitcoin' },
  BRC20V2:   { label: '₿ BRC-2.0',   color: '#e8891a', group: 'bitcoin' },
  Alkane:    { label: '₿ Alkane',     color: '#d4730e', group: 'bitcoin' },
  Atomical:  { label: '₿ Atomical',   color: '#fa9f3a', group: 'bitcoin' },
  Stamp:     { label: '₿ Stamp',      color: '#c96e0e', group: 'bitcoin' },
  // Multi-chain
  SolanaSPL: { label: '◎ Solana SPL', color: '#9945ff', group: 'solana' },
  ERC721:    { label: 'Ξ ERC-721',    color: '#627eea', group: 'eth' },
  ERC1155:   { label: 'Ξ ERC-1155',  color: '#4a6ad4', group: 'eth' },
  // ICP native
  ICRC7:     { label: '⬡ ICRC-7',    color: '#00d4ff', group: 'icp' },
  Executable:{ label: '⬡ Executable', color: '#00bfff', group: 'icp' },
  PolyArt:   { label: '⬡ PolyArt',   color: '#00e5ff', group: 'icp' },
};

export default function ChainBadge({ standard, size = 'small', sx = {} }) {
  const meta = STANDARDS[standard] ?? { label: standard, color: '#7ea8c9', group: 'unknown' };
  return (
    <Tooltip title={`${meta.label} NFT Standard`} arrow>
      <Chip
        label={meta.label}
        size={size}
        sx={{
          background: alpha(meta.color, 0.18),
          color: meta.color,
          border: `1px solid ${alpha(meta.color, 0.4)}`,
          fontWeight: 700,
          fontSize: '0.68rem',
          height: 20,
          '& .MuiChip-label': { px: 1 },
          ...sx,
        }}
      />
    </Tooltip>
  );
}

export const STANDARD_COLORS = STANDARDS;
