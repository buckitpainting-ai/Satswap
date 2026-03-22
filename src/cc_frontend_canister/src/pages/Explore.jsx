import React, { useState, useEffect, useCallback, useMemo } from 'react';
import {
  Box, Container, Grid, TextField, MenuItem, Select,
  FormControl, InputLabel, Typography, Button, InputAdornment,
  CircularProgress, Skeleton, Chip, Dialog, DialogTitle,
  DialogContent, DialogActions,
} from '@mui/material';
import SearchIcon    from '@mui/icons-material/Search';
import FilterListIcon from '@mui/icons-material/FilterList';
import { alpha, useTheme } from '@mui/material/styles';
import useMediaQuery from '@mui/material/useMediaQuery';
import Sidebar from '../layout/Sidebar';
import NFTCard from '../components/NFTCard';
import MascotCommentary from '../components/MascotCommentary';
import PaymentDialog from '../components/PaymentDialog';
import { ccService, resolveNftImage } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';

const PAGE_SIZE = 20;

const SORT_OPTIONS = [
  { value: 'newest',     label: 'Newest First' },
  { value: 'price_asc',  label: 'Price: Low → High' },
  { value: 'price_desc', label: 'Price: High → Low' },
  { value: 'ending',     label: 'Ending Soon' },
];

function BidDialog({ open, listing, onClose, onConfirm }) {
  const [amount, setAmount] = useState('');
  if (!listing) return null;
  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
    >
      <DialogTitle>Place Bid — #{listing.tokenId}</DialogTitle>
      <DialogContent>
        <Typography variant="body2" color="text.secondary" gutterBottom>
          Current price: {ccService.formatPrice(listing.price)} {listing.currency}
        </Typography>
        <TextField
          autoFocus fullWidth label="Your bid" type="number" variant="outlined"
          value={amount} onChange={e => setAmount(e.target.value)}
          sx={{ mt: 2 }}
          InputProps={{ endAdornment: <InputAdornment position="end">{listing.currency}</InputAdornment> }}
        />
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onClose} color="inherit">Cancel</Button>
        <Button variant="contained" color="secondary"
          onClick={() => onConfirm(listing.id, Math.floor(parseFloat(amount) * 1e8))}
          disabled={!amount || isNaN(parseFloat(amount))}
        >
          Place Bid
        </Button>
      </DialogActions>
    </Dialog>
  );
}

function OfferDialog({ open, listing, onClose, onConfirm }) {
  const [amount, setAmount] = useState('');
  if (!listing) return null;
  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
    >
      <DialogTitle>Make Offer — #{listing.tokenId}</DialogTitle>
      <DialogContent>
        <Typography variant="body2" color="text.secondary" gutterBottom>
          Listed at: {ccService.formatPrice(listing.price)} {listing.currency}
        </Typography>
        <TextField
          autoFocus fullWidth label="Your offer" type="number" variant="outlined"
          value={amount} onChange={e => setAmount(e.target.value)}
          sx={{ mt: 2 }}
          InputProps={{ endAdornment: <InputAdornment position="end">{listing.currency}</InputAdornment> }}
        />
        <Typography variant="caption" color="text.secondary" display="block" mt={1}>
          Offer valid for 24 hours. ICRC-2 approval required.
        </Typography>
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onClose} color="inherit">Cancel</Button>
        <Button variant="contained" color="primary"
          onClick={() => onConfirm(listing.id, Math.floor(parseFloat(amount) * 1e8))}
          disabled={!amount || isNaN(parseFloat(amount))}
        >
          Submit Offer
        </Button>
      </DialogActions>
    </Dialog>
  );
}

export default function Explore() {
  const { isConnected, principal, isICWallet } = useWallet();
  const theme     = useTheme();
  const isMobile  = useMediaQuery(theme.breakpoints.down('md'));
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [listings, setListings]   = useState([]);
  const [loading, setLoading]     = useState(true);
  const [loadingMore, setLMore]   = useState(false);
  const [hasMore, setHasMore]     = useState(true);
  const [search, setSearch]       = useState('');
  const [sort, setSort]           = useState('newest');
  const [chainFilter, setChain]   = useState(null);
  const [bidTarget, setBid]       = useState(null);
  const [bidPayData, setBidPay]   = useState(null); // { listing, amountE8s }
  const [payTarget, setPay]       = useState(null); // listing for buy
  const [offerTarget, setOffer]   = useState(null);
  const [actionResult, setResult] = useState(null);
  const [stats, setStats]         = useState(null);

  useEffect(() => {
    ccService.getStats().then(s => setStats(s)).catch(() => {});
  }, []);

  const fetchListings = useCallback(async (reset = false) => {
    const skip = reset ? 0 : listings.length;
    if (!reset) setLMore(true);
    else setLoading(true);
    try {
      const data = await ccService.getListings(skip, PAGE_SIZE, chainFilter);
      // Enrich ICRC-7 listings with on-chain image metadata
      const icpListings = data.filter(l =>
        ['ICRC7', 'Executable', 'PolyArt'].includes(l.nftStandard) && !l.imageUrl
      );
      if (icpListings.length > 0) {
        try {
          const tokenIds = icpListings.map(l => Number(l.tokenId));
          const metaArr  = await ccService.getTokenMetadata(tokenIds);
          const metaMap  = {};
          tokenIds.forEach((id, i) => {
            const entries = metaArr[i]?.[0] ?? [];
            const get = key => entries.find(([k]) => k === key)?.[1];
            const imgVal = get('icrc7:image');
            metaMap[id] = imgVal?.Text ?? imgVal?.text ?? null;
          });
          data.forEach(l => {
            if (metaMap[Number(l.tokenId)] != null) {
              l.imageUrl = resolveNftImage(metaMap[Number(l.tokenId)]);
            }
          });
        } catch (_) {}
      }
      // Enrich Bitcoin Ordinal listings with ord.io content URLs
      data.forEach(l => {
        if (l.nftStandard === 'Ordinal' && !l.imageUrl) {
          l.imageUrl = `https://ord.io/content/${l.tokenId}`;
        }
      });
      // Enrich ERC-721/ERC-1155 listings with on-chain tokenURI images — set listings first
      // then update images progressively as each eth_call resolves
      setListings(prev => reset ? data : [...prev, ...data]);
      ccService.enrichErc721Listings(data, (id, imageUrl) => {
        setListings(prev => prev.map(l => l.id === id ? { ...l, imageUrl } : l));
      });
      setHasMore(data.length === PAGE_SIZE);
    } catch (e) {
      console.error(e);
    } finally {
      setLoading(false);
      setLMore(false);
    }
  }, [chainFilter, listings.length]);

  useEffect(() => { fetchListings(true); }, [chainFilter]);

  // Client-side search + sort
  const filtered = listings
    .filter(l => !search || l.tokenId.includes(search) || l.collectionId.includes(search)
      || l.stdLabel.toLowerCase().includes(search.toLowerCase()))
    .sort((a, b) => {
      if (sort === 'price_asc')  return a.price - b.price;
      if (sort === 'price_desc') return b.price - a.price;
      if (sort === 'ending')     return (a.expiresAt ?? Infinity) - (b.expiresAt ?? Infinity);
      return b.listedAt - a.listedAt; // newest
    });

  const trendingCols = useMemo(() => {
    const byColl = {};
    listings.forEach(l => {
      if (!byColl[l.collectionId]) {
        byColl[l.collectionId] = { id: l.collectionId, count: 0, floor: Infinity, standard: l.nftStandard };
      }
      byColl[l.collectionId].count++;
      if (l.price < byColl[l.collectionId].floor) byColl[l.collectionId].floor = l.price;
    });
    return Object.values(byColl).sort((a, b) => b.count - a.count).slice(0, 8);
  }, [listings]);

  // Buy: open PaymentDialog (approve+pay) instead of calling canister directly
  const handleBuyClick = (id) => {
    const listing = listings.find(l => l.id === id);
    if (listing) setPay(listing);
  };

  // Bid: BidDialog collects amount → PaymentDialog handles approve+execute
  const handleBidConfirm = (id, amountE8s) => {
    const listing = listings.find(l => l.id === id);
    setBid(null);
    if (listing) setBidPay({ listing, amountE8s });
  };

  const handleOffer = async (id, amountE8s) => {
    setOffer(null);
    const res = await ccService.makeOffer(id, amountE8s, 'ICP');
    setResult('ok' in res ? 'Offer submitted! 🐻' : `Error: ${JSON.stringify(res.err)}`);
  };

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      {/* Marketplace stats banner */}
      {stats && (
        <Box
          display="flex" gap={3} flexWrap="wrap" mb={4} px={3} py={2}
          sx={{
            background: 'linear-gradient(135deg, rgba(0,212,255,0.04) 0%, rgba(247,147,26,0.04) 100%)',
            border: '1px solid rgba(0,212,255,0.12)',
            borderRadius: 3,
          }}
        >
          {[
            { label: 'Active Listings', value: stats.activeListings,                                      color: '#00d4ff' },
            { label: 'Total NFTs',      value: stats.totalNFTs,                                           color: '#00d4ff' },
            { label: 'Total Volume',    value: ccService.formatPrice(stats.totalVolume) + ' ICP',          color: '#f7931a' },
            { label: 'Creators',        value: stats.totalCreators,                                       color: '#9945ff' },
            { label: 'Fees Collected',  value: ccService.formatPrice(stats.feesCollected) + ' ICP',       color: '#00ff88' },
          ].map(({ label, value, color }) => (
            <Box key={label} flex={1} minWidth={100}>
              <Typography variant="h5" fontWeight={800} sx={{ color }}>{String(value)}</Typography>
              <Typography variant="caption" color="text.secondary" sx={{ fontSize: '0.72rem' }}>{label}</Typography>
            </Box>
          ))}
        </Box>
      )}

      {/* 🔥 Trending Collections */}
      {trendingCols.length >= 2 && (
        <Box mb={3}>
          <Typography variant="subtitle2" fontWeight={700} mb={1.5} color="text.secondary">
            🔥 Trending Collections
          </Typography>
          <Box
            display="flex" gap={1.5}
            sx={{
              overflowX: 'auto', pb: 1,
              '&::-webkit-scrollbar': { height: 4 },
              '&::-webkit-scrollbar-track': { background: 'transparent' },
              '&::-webkit-scrollbar-thumb': { background: '#1a2847', borderRadius: 2 },
            }}
          >
            {trendingCols.map(c => (
              <Box
                key={c.id}
                onClick={() => setChain(c.standard)}
                sx={{
                  flexShrink: 0, cursor: 'pointer',
                  background: alpha('#00d4ff', 0.05),
                  border: '1px solid #1a2847',
                  borderRadius: 2, px: 2, py: 1.5, minWidth: 160,
                  transition: 'border-color 0.2s',
                  '&:hover': { borderColor: alpha('#00d4ff', 0.4) },
                }}
              >
                <Typography variant="caption" fontWeight={700} noWrap display="block" sx={{ color: '#00d4ff' }}>
                  {c.id.length > 20 ? c.id.slice(0, 8) + '\u2026' + c.id.slice(-4) : c.id}
                </Typography>
                <Typography variant="caption" color="text.secondary">
                  {c.count} listing{c.count !== 1 ? 's' : ''}
                </Typography>
                {c.floor !== Infinity && (
                  <Typography variant="caption" display="block" sx={{ color: '#00ff88', fontSize: '0.7rem' }}>
                    {ccService.formatPrice(c.floor)} ICP floor
                  </Typography>
                )}
              </Box>
            ))}
          </Box>
        </Box>
      )}

      <Box display="flex" gap={3}>
        {/* Sidebar */}
        <Sidebar selected={chainFilter} onSelect={setChain} open={sidebarOpen} onClose={() => setSidebarOpen(false)} />

        {/* Main */}
        <Box flex={1} minWidth={0}>
          {/* Toolbar */}
          <Box display="flex" gap={2} mb={3} flexWrap="wrap" alignItems="center">
            {/* Mobile filter toggle */}
            {isMobile && (
              <Button
                size="small"
                variant="outlined"
                startIcon={<FilterListIcon />}
                onClick={() => setSidebarOpen(v => !v)}
                sx={{ flexShrink: 0, borderColor: alpha('#00d4ff', 0.4), color: '#00d4ff' }}
              >
                {sidebarOpen ? 'Hide' : 'Filters'}
              </Button>
            )}
            <TextField
              size="small"
              placeholder="Search by token ID, collection, standard…"
              value={search}
              onChange={e => setSearch(e.target.value)}
              sx={{ flex: 1, minWidth: 200 }}
              InputProps={{ startAdornment: <InputAdornment position="start"><SearchIcon sx={{ fontSize: 18, color: 'text.secondary' }} /></InputAdornment> }}
            />
            <FormControl size="small" sx={{ minWidth: 180 }}>
              <InputLabel>Sort</InputLabel>
              <Select value={sort} onChange={e => setSort(e.target.value)} label="Sort">
                {SORT_OPTIONS.map(o => <MenuItem key={o.value} value={o.value}>{o.label}</MenuItem>)}
              </Select>
            </FormControl>
            <Chip
              label={`${filtered.length} listing${filtered.length !== 1 ? 's' : ''}`}
              sx={{ background: alpha('#00d4ff', 0.1), color: '#00d4ff', fontWeight: 700 }}
            />
          </Box>

          {/* Result snackbar */}
          {actionResult && (
            <Box
              sx={{
                mb: 2, p: 1.5, borderRadius: 2,
                background: alpha('#00d4ff', 0.08), border: '1px solid #1a2847',
                display: 'flex', justifyContent: 'space-between', alignItems: 'center',
              }}
            >
              <Typography variant="body2">{actionResult}</Typography>
              <Button size="small" onClick={() => setResult(null)}>✕</Button>
            </Box>
          )}

          {/* Grid */}
          {loading ? (
            <Grid container spacing={2}>
              {Array.from({ length: 12 }).map((_, i) => (
                <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                  <Skeleton variant="rectangular" height={320} sx={{ borderRadius: 3 }} />
                </Grid>
              ))}
            </Grid>
          ) : filtered.length === 0 ? (
            <Box py={8} display="flex" justifyContent="center">
              <MascotCommentary animal="bear" context="empty" />
            </Box>
          ) : (
            <>
              <Grid container spacing={2}>
                {filtered.map(listing => (
                  <Grid item xs={12} sm={6} md={4} lg={3} key={listing.id}>
                    <NFTCard
                      listing={listing}
                      onBuy={isICWallet ? handleBuyClick : undefined}
                      onBid={isICWallet ? (l) => setBid(l) : undefined}
                      onOffer={isICWallet ? (l) => setOffer(l) : undefined}
                    />
                  </Grid>
                ))}
              </Grid>

              {hasMore && (
                <Box textAlign="center" mt={4}>
                  <Button
                    variant="outlined" color="primary"
                    disabled={loadingMore}
                    onClick={() => fetchListings(false)}
                    startIcon={loadingMore ? <CircularProgress size={16} /> : null}
                  >
                    {loadingMore ? 'Loading…' : 'Load More'}
                  </Button>
                </Box>
              )}
            </>
          )}
        </Box>
      </Box>

      {/* Bid: amount collected by BidDialog, approve+execute via PaymentDialog */}
      <BidDialog
        open={!!bidTarget} listing={bidTarget}
        onClose={() => setBid(null)}
        onConfirm={handleBidConfirm}
      />
      <PaymentDialog
        open={!!bidPayData}
        mode="bid"
        listing={bidPayData?.listing ?? null}
        bidAmount={bidPayData?.amountE8s ?? null}
        onClose={() => setBidPay(null)}
        onSuccess={() => { setBidPay(null); setResult('Bid placed! 🐂'); fetchListings(true); }}
        onError={(msg) => setResult(`Bid error: ${msg}`)}
      />

      {/* Buy: approve+execute via PaymentDialog */}
      <PaymentDialog
        open={!!payTarget}
        mode="buy"
        listing={payTarget}
        onClose={() => setPay(null)}
        onSuccess={() => { setPay(null); setResult('Purchase complete! 🍺'); fetchListings(true); }}
        onError={(msg) => setResult(`Buy error: ${msg}`)}
      />

      <OfferDialog
        open={!!offerTarget} listing={offerTarget}
        onClose={() => setOffer(null)}
        onConfirm={handleOffer}
      />
    </Container>
  );
}
