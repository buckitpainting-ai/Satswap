import React from 'react';
import {
  Box, List, ListItem, ListItemButton, ListItemText,
  Typography, Divider, Chip, IconButton,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import ChevronLeftIcon from '@mui/icons-material/ChevronLeft';

const CHAIN_GROUPS = [
  {
    label: '🐻 Bitcoin',
    color: '#f7931a',
    standards: [
      { key: 'btc',      label: 'Ordinals' },
      { key: 'rune',     label: 'Runes' },
      { key: 'brc20',    label: 'BRC-20 / BRC-2.0' },
      { key: 'alkane',   label: 'Alkanes' },
      { key: 'atomical', label: 'Atomicals' },
      { key: 'stamp',    label: 'Stamps' },
    ],
  },
  {
    label: '🐂 Multi-Chain',
    color: '#9945ff',
    standards: [
      { key: 'sol', label: 'Solana SPL' },
      { key: 'eth', label: 'ETH NFTs (ERC-721/1155)' },
    ],
  },
  {
    label: '⬡ ICP Native',
    color: '#00d4ff',
    standards: [
      { key: 'icp', label: 'ICP / ICRC-7 / PolyArt' },
    ],
  },
];

export default function Sidebar({ selected, onSelect, open = true, onClose = () => {} }) {
  const handleClick = (key) => {
    onSelect(selected === key ? null : key);
  };

  const handleGroupClick = (group) => {
    // Select all keys in the group — for simplicity toggle the group label
    onSelect(null);
  };

  return (
    <Box sx={{ width: { xs: open ? 200 : 0, md: 200 }, flexShrink: 0, transition: 'width 0.25s ease', overflow: 'hidden' }}>
    <Box
      sx={{
        width: 200,
        background: '#060e1c',
        border: '1px solid #1a2847',
        borderRadius: 2,
        py: 1,
        position: 'sticky',
        top: 80,
        maxHeight: 'calc(100vh - 100px)',
        overflowY: 'auto',
        '&::-webkit-scrollbar': { width: 4 },
        '&::-webkit-scrollbar-thumb': { background: '#1a2847', borderRadius: 2 },
      }}
    >
      {/* Mobile close button */}
      <Box sx={{ display: { xs: 'flex', md: 'none' }, justifyContent: 'flex-end', px: 0.5 }}>
        <IconButton size="small" onClick={onClose} sx={{ color: 'text.secondary' }}>
          <ChevronLeftIcon fontSize="small" />
        </IconButton>
      </Box>
      {/* All */}
      <ListItemButton
        selected={!selected}
        onClick={() => onSelect(null)}
        sx={{
          borderRadius: 1, mx: 0.5, mb: 0.5,
          '&.Mui-selected': {
            background: alpha('#00d4ff', 0.1),
            '&::before': {
              content: '""',
              position: 'absolute',
              left: 0,
              top: 4, bottom: 4,
              width: 3,
              background: '#00d4ff',
              borderRadius: 2,
            },
          },
        }}
      >
        <ListItemText
          primary="All"
          primaryTypographyProps={{ variant: 'body2', fontWeight: selected ? 400 : 700, color: selected ? 'text.secondary' : 'text.primary' }}
        />
      </ListItemButton>

      {CHAIN_GROUPS.map(group => (
        <Box key={group.label}>
          <Divider sx={{ my: 0.5 }} />
          <Box px={1.5} py={0.5}>
            <Typography variant="caption" fontWeight={700} sx={{ color: group.color, letterSpacing: 0.5 }}>
              {group.label}
            </Typography>
          </Box>
          {group.standards.map(s => (
            <ListItemButton
              key={s.key}
              selected={selected === s.key}
              onClick={() => handleClick(s.key)}
              sx={{
                borderRadius: 1, mx: 0.5, py: 0.4,
                '&.Mui-selected': {
                  background: alpha(group.color, 0.1),
                  '& .MuiListItemText-primary': { color: group.color, fontWeight: 700 },
                },
                '&:hover': { background: alpha(group.color, 0.06) },
              }}
            >
              <ListItemText
                primary={s.label}
                primaryTypographyProps={{ variant: 'body2', color: 'text.secondary', fontSize: '0.78rem' }}
              />
            </ListItemButton>
          ))}
        </Box>
      ))}
    </Box>
    </Box>
  );
}
