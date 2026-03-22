import React, { useState, useEffect, useCallback } from 'react';
import {
  Container, Box, Typography, Grid, Card, CardContent,
  CardActionArea, Button, Skeleton, Chip, Dialog, DialogTitle,
  DialogContent, DialogActions, TextField, Select, MenuItem,
  FormControl, InputLabel, CircularProgress, ToggleButtonGroup,
  ToggleButton, Avatar, Tooltip, InputAdornment,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import AddCircleOutlineIcon from '@mui/icons-material/AddCircleOutline';
import SearchIcon from '@mui/icons-material/Search';
import VerifiedIcon from '@mui/icons-material/Verified';
import { useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import MascotCommentary from '../components/MascotCommentary';
import { ccService, IDS } from '../services/ccService';

const CHAIN_FILTERS = [
  { label: 'All',      value: null       },
  { label: 'ICP',      value: 'ICRC7'    },
  { label: 'Bitcoin',  value: 'Ordinal'  },
  { label: 'Ethereum', value: 'ERC721'   },
  { label: 'Solana',   value: 'SolanaSPL'},
];

const STD_OPTIONS = [
  'ICRC7', 'Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical',
  'Stamp', 'SolanaSPL', 'ERC721', 'ERC1155', 'Executable', 'PolyArt',
];

const CHAIN_COLORS = {
  ICRC7: '#00d4ff', Executable: '#00d4ff', PolyArt: '#00d4ff',
  Ordinal: '#f7931a', Rune: '#f7931a', BRC20: '#f7931a', BRC20V2: '#f7931a',
  Alkane: '#f7931a', Atomical: '#f7931a', Stamp: '#f7931a',
  ERC721: '#627eea', ERC1155: '#627eea',
  SolanaSPL: '#9945ff',
};

function CollectionCard({ col, onClick }) {
  const color = CHAIN_COLORS[col.standard] ?? '#00d4ff';
  return (
    <motion.div whileHover={{ y: -4 }} transition={{ type: 'spring', stiffness: 300 }} style={{ height: '100%' }}>
      <Card sx={{
        background: '#0a1628',
        border: '1px solid #1a2847',
        borderRadius: 3,
        overflow: 'hidden',
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        '&:hover': { borderColor: alpha(color, 0.5), boxShadow: `0 0 24px ${alpha(color, 0.12)}` },
      }}>
        <CardActionArea onClick={onClick} sx={{ flex: 1 }}>
          {col.bannerUrl ? (
            <Box component="img" src={col.bannerUrl} alt=""
              sx={{ width: '100%', height: 80, objectFit: 'cover' }} />
          ) : (
            <Box sx={{
              height: 80,
              background: `linear-gradient(135deg, ${alpha(color, 0.3)} 0%, ${alpha('#0a1628', 0.8)} 100%)`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              {col.logoUrl
                ? <Avatar src={col.logoUrl} sx={{ width: 48, height: 48 }} />
                : <Typography fontSize="2.2rem">⬡</Typography>}
            </Box>
          )}
          <CardContent>
            <Box display="flex" alignItems="center" gap={1} mb={0.5}>
              <Typography variant="h6" fontWeight={800} noWrap sx={{ flex: 1 }}>
                {col.name}
              </Typography>
              {col.verified && (
                <Tooltip title="Verified">
                  <VerifiedIcon sx={{ color, fontSize: 18 }} />
                </Tooltip>
              )}
            </Box>
            <Box display="flex" alignItems="center" gap={1} mb={1.5}>
              {col.symbol && (
                <Typography variant="caption" color="text.secondary">{col.symbol} ·</Typography>
              )}
              <Chip label={col.stdLabel} size="small"
                sx={{ background: alpha(color, 0.1), color, fontSize: '0.65rem' }} />
            </Box>
            {col.description && (
              <Typography variant="caption" color="text.secondary" sx={{
                display: '-webkit-box', WebkitLineClamp: 2,
                WebkitBoxOrient: 'vertical', overflow: 'hidden',
              }}>
                {col.description}
              </Typography>
            )}
            {(col.floorPrice != null || col.listingsCount != null || col.volume24h != null) && (
              <Box display="flex" gap={2} mt={1.5} flexWrap="wrap">
                {col.floorPrice != null && (
                  <Box>
                    <Typography variant="caption" color="text.secondary" display="block" sx={{ fontSize: '0.62rem' }}>Floor</Typography>
                    <Typography variant="caption" fontWeight={700} sx={{ color, fontSize: '0.72rem' }}>{ccService.formatPrice(col.floorPrice)} ICP</Typography>
                  </Box>
                )}
                {col.listingsCount != null && (
                  <Box>
                    <Typography variant="caption" color="text.secondary" display="block" sx={{ fontSize: '0.62rem' }}>Listed</Typography>
                    <Typography variant="caption" fontWeight={700} sx={{ fontSize: '0.72rem' }}>{col.listingsCount}</Typography>
                  </Box>
                )}
                {col.volume24h != null && (
                  <Box>
                    <Typography variant="caption" color="text.secondary" display="block" sx={{ fontSize: '0.62rem' }}>24h Vol</Typography>
                    <Typography variant="caption" fontWeight={700} sx={{ color: '#00ff88', fontSize: '0.72rem' }}>{ccService.formatPrice(col.volume24h)} ICP</Typography>
                  </Box>
                )}
              </Box>
            )}
          </CardContent>
        </CardActionArea>
        <Box px={2} pb={2}>
          <Button fullWidth variant="outlined" size="small" onClick={onClick}
            sx={{ color, borderColor: alpha(color, 0.4), '&:hover': { borderColor: color } }}>
            Browse →
          </Button>
        </Box>
      </Card>
    </motion.div>
  );
}

const EMPTY_FORM = {
  standard: 'ICRC7', name: '', symbol: '', description: '',
  contractId: '', logoUrl: '', bannerUrl: '',
};

export default function Collections() {
  const navigate = useNavigate();
  const [info,        setInfo]        = useState(null);
  const [stats,       setStats]       = useState(null);
  const [collections, setCollections] = useState([]);
  const [loading,     setLoading]     = useState(true);
  const [chainFilter, setChainFilter] = useState(null);
  const [search,      setSearch]      = useState('');
  const [dialogOpen,  setDialogOpen]  = useState(false);
  const [submitting,  setSubmitting]  = useState(false);
  const [form,        setForm]        = useState(EMPTY_FORM);
  const [colTab,      setColTab]      = useState('all');

  const load = useCallback(async () => {
    setLoading(true);
    try {
      const [i, s, cols] = await Promise.all([
        ccService.getCollectionInfo(),
        ccService.getStats(),
        ccService.getCollections(0, 100, chainFilter),
      ]);
      setInfo(i);
      setStats(s);
      setCollections(cols);
    } catch (_) {}
    setLoading(false);
  }, [chainFilter]);

  useEffect(() => { load(); }, [load]);

  async function handleRegister() {
    if (!form.name || !form.contractId) return;
    setSubmitting(true);
    try {
      const res = await ccService.registerCollection(form);
      if ('ok' in res) {
        setDialogOpen(false);
        setForm(EMPTY_FORM);
        load();
      } else {
        alert('Registration failed: ' + JSON.stringify(res.err ?? {}));
      }
    } catch (e) {
      alert('Error: ' + e.message);
    }
    setSubmitting(false);
  }

  const showGenesisCard = !chainFilter || chainFilter === 'ICRC7';
  const filteredCollections = collections.filter(col =>
    !search ||
    col.name.toLowerCase().includes(search.toLowerCase()) ||
    (col.symbol && col.symbol.toLowerCase().includes(search.toLowerCase()))
  );

  const displayedCollections = colTab === 'trending'
    ? [...filteredCollections].sort((a, b) => (b.listingsCount ?? 0) - (a.listingsCount ?? 0))
    : colTab === 'new'
      ? [...filteredCollections].reverse()
      : filteredCollections;

  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      {/* Header */}
      <Box display="flex" alignItems="center" justifyContent="space-between" mb={1} flexWrap="wrap" gap={2}>
        <Typography variant="h4" fontWeight={800}>🖼 Collections</Typography>
        <Button
          variant="contained"
          startIcon={<AddCircleOutlineIcon />}
          onClick={() => setDialogOpen(true)}
          sx={{ background: 'linear-gradient(135deg, #00d4ff 0%, #0099bb 100%)' }}
        >
          Register Collection
        </Button>
      </Box>

      <Typography variant="body2" color="text.secondary" mb={3}>
        NFT collections across all supported chains — ICP, Bitcoin, Ethereum, and Solana.
      </Typography>

      {/* Stats strip at top */}
      {stats && (
        <Box mb={4} p={2.5} sx={{
          background: 'linear-gradient(135deg, rgba(0,212,255,0.04) 0%, rgba(247,147,26,0.04) 100%)',
          border: '1px solid rgba(0,212,255,0.12)',
          borderRadius: 3,
          display: 'flex', gap: 4, flexWrap: 'wrap',
        }}>
          {[
            { label: 'Active Listings', value: stats.activeListings },
            { label: 'Total Volume',    value: ccService.formatPrice(stats.totalVolume) + ' ICP' },
            { label: 'Creators',        value: stats.totalCreators },
            { label: 'Fees Collected',  value: ccService.formatPrice(stats.feesCollected) + ' ICP' },
          ].map(({ label, value }) => (
            <Box key={label}>
              <Typography variant="caption" color="text.secondary">{label}</Typography>
              <Typography variant="body1" fontWeight={700} sx={{ color: '#00d4ff' }}>{String(value)}</Typography>
            </Box>
          ))}
        </Box>
      )}

      {/* Search */}
      <Box mb={3}>
        <TextField
          size="small"
          placeholder="Search collections by name or symbol…"
          value={search}
          onChange={e => setSearch(e.target.value)}
          InputProps={{ startAdornment: <InputAdornment position="start"><SearchIcon sx={{ fontSize: 18, color: 'text.secondary' }} /></InputAdornment> }}
          sx={{ maxWidth: 400 }}
        />
      </Box>

      {/* Chain filter */}
      <ToggleButtonGroup
        value={chainFilter} exclusive size="small"
        onChange={(_, v) => setChainFilter(v)}
        sx={{ mb: 4, flexWrap: 'wrap', gap: 1 }}
      >
        {CHAIN_FILTERS.map(f => (
          <ToggleButton key={String(f.value)} value={f.value} sx={{
            borderRadius: '20px !important', px: 2, fontSize: '0.75rem',
            '&.Mui-selected': {
              background: alpha('#00d4ff', 0.15),
              color: '#00d4ff',
              borderColor: alpha('#00d4ff', 0.4),
            },
          }}>
            {f.label}
          </ToggleButton>
        ))}
      </ToggleButtonGroup>

      {/* Sort tabs — All / Trending / New */}
      <ToggleButtonGroup
        value={colTab} exclusive size="small"
        onChange={(_, v) => v && setColTab(v)}
        sx={{ mb: 3, gap: 1 }}
      >
        {[
          { v: 'all',      l: '🌐 All'      },
          { v: 'trending', l: '🔥 Trending' },
          { v: 'new',      l: '✨ New'       },
        ].map(({ v, l }) => (
          <ToggleButton key={v} value={v} sx={{
            borderRadius: '20px !important', px: 2, fontSize: '0.75rem',
            '&.Mui-selected': {
              background: alpha('#00d4ff', 0.15),
              color: '#00d4ff',
              borderColor: alpha('#00d4ff', 0.4),
            },
          }}>
            {l}
          </ToggleButton>
        ))}
      </ToggleButtonGroup>

      {loading ? (
        <Grid container spacing={3}>
          {[0, 1, 2, 3].map(i => (
            <Grid item xs={12} sm={6} md={4} key={i}>
              <Skeleton variant="rectangular" height={240} sx={{ borderRadius: 3 }} />
            </Grid>
          ))}
        </Grid>
      ) : (
        <Grid container spacing={3}>
          {/* CC Genesis — native ICP collection, always first */}
          {showGenesisCard && (
            <Grid item xs={12} sm={6} md={4}>
              <CollectionCard
                col={{
                  name:        info?.name ?? 'CC Genesis',
                  symbol:      info?.symbol ?? '',
                  description: 'The flagship ICRC-7 NFT collection on Canister Creations.',
                  standard:    'ICRC7',
                  stdLabel:    'ICRC-7',
                  contractId:  IDS.collection,
                  logoUrl:     '',
                  bannerUrl:   '',
                  verified:    true,
                }}
                onClick={() => navigate(`/collections/${IDS.collection}`)}
              />
            </Grid>
          )}

          {/* Registry collections */}
          {displayedCollections.map(col => (
            <Grid item xs={12} sm={6} md={4} key={col.id}>
              <CollectionCard
                col={col}
                onClick={() => navigate(`/collections/${col.contractId}`)}
              />
            </Grid>
          ))}

          {/* Empty state CTA when no registry collections */}
          {displayedCollections.length === 0 && !showGenesisCard && (
            <Grid item xs={12} sm={6} md={4}>
              <Card sx={{
                background: '#0a1628',
                border: `1px dashed ${alpha('#00d4ff', 0.2)}`,
                borderRadius: 3, minHeight: 240,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                <CardContent sx={{ textAlign: 'center' }}>
                  <Typography fontSize="2rem" mb={1}>✨</Typography>
                  <Typography variant="body2" color="text.secondary" mb={2}>
                    Be the first to list your collection
                  </Typography>
                  <Button size="small" variant="outlined" color="primary"
                    onClick={() => setDialogOpen(true)}>
                    Register →
                  </Button>
                </CardContent>
              </Card>
            </Grid>
          )}
        </Grid>
      )}

      {/* Marketplace stats strip is now at the top */}

      {/* Register Collection Dialog */}
      <Dialog
        open={dialogOpen} onClose={() => setDialogOpen(false)}
        maxWidth="sm" fullWidth
        PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}
      >
        <DialogTitle fontWeight={800}>Register Your Collection</DialogTitle>
        <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: '16px !important' }}>
          <FormControl fullWidth size="small">
            <InputLabel>Standard</InputLabel>
            <Select value={form.standard} label="Standard"
              onChange={e => setForm(f => ({ ...f, standard: e.target.value }))}>
              {STD_OPTIONS.map(s => (
                <MenuItem key={s} value={s}>{ccService.stdLabel(s)}</MenuItem>
              ))}
            </Select>
          </FormControl>

          <Box display="flex" gap={2}>
            <TextField label="Name *" size="small" fullWidth value={form.name}
              onChange={e => setForm(f => ({ ...f, name: e.target.value }))} />
            <TextField label="Symbol" size="small" sx={{ width: 120 }} value={form.symbol}
              onChange={e => setForm(f => ({ ...f, symbol: e.target.value }))} />
          </Box>

          <TextField label="Description" size="small" fullWidth multiline rows={2}
            value={form.description}
            onChange={e => setForm(f => ({ ...f, description: e.target.value }))} />

          <TextField
            label="Contract / Canister ID *" size="small" fullWidth value={form.contractId}
            helperText="Canister principal for ICP · contract address for ETH · mint address for Solana"
            onChange={e => setForm(f => ({ ...f, contractId: e.target.value }))} />

          <TextField label="Logo URL" size="small" fullWidth value={form.logoUrl}
            onChange={e => setForm(f => ({ ...f, logoUrl: e.target.value }))} />

          <TextField label="Banner URL" size="small" fullWidth value={form.bannerUrl}
            onChange={e => setForm(f => ({ ...f, bannerUrl: e.target.value }))} />
        </DialogContent>

        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => setDialogOpen(false)} disabled={submitting}>Cancel</Button>
          <Button
            variant="contained" onClick={handleRegister}
            disabled={submitting || !form.name || !form.contractId}
            startIcon={submitting ? <CircularProgress size={14} color="inherit" /> : null}
            sx={{ background: 'linear-gradient(135deg, #00d4ff 0%, #0099bb 100%)' }}
          >
            {submitting ? 'Registering…' : 'Register'}
          </Button>
        </DialogActions>
      </Dialog>

      <Box mt={6}>
        <MascotCommentary animal="bull" context="icp" />
      </Box>
    </Container>
  );
}
