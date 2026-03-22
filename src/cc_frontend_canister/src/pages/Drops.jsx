import React, { useState, useEffect, useCallback } from 'react';
import {
  Container, Box, Typography, Grid, Tabs, Tab,
  Button, Skeleton, Chip, Paper, TextField, Alert, CircularProgress,
  InputAdornment, Dialog, DialogTitle, DialogContent,
  DialogActions, LinearProgress,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import NFTCard from '../components/NFTCard';
import MascotCommentary from '../components/MascotCommentary';
import PaymentDialog from '../components/PaymentDialog';
import { ccService, resolveNftImage } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';

function Countdown({ expiresAt }) {
  const [now, setNow] = React.useState(Date.now());
  React.useEffect(() => {
    const t = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(t);
  }, []);
  const rem = expiresAt - now * 1_000_000;
  if (rem <= 0) return <Chip label="Auction Ended" color="error" size="small" sx={{ fontWeight: 700 }} />;
  const secs = Math.floor(rem / 1e9);
  const h = Math.floor(secs / 3600);
  const m = Math.floor((secs % 3600) / 60);
  const s = secs % 60;
  const urgent = rem < 3_600e9;
  const color  = urgent ? '#ff6b6b' : rem < 86_400e9 ? '#f7931a' : '#00d4ff';
  return (
    <Chip
      label={`⏱ ${h}h ${m}m ${s}s`}
      size="small"
      sx={{
        fontFamily: 'monospace', fontSize: '0.78rem', fontWeight: 700,
        color,
        background: alpha(color, 0.1),
        border: `1px solid ${alpha(color, 0.35)}`,
        animation: urgent ? 'pulse 1s infinite' : 'none',
      }}
    />
  );
}

function AuctionDetailDialog({ open, listing, auction, onClose, onBid, onSettle }) {
  const [bidAmount,   setBidAmount]   = useState('');
  const [settling,    setSettling]    = useState(false);
  const [settleError, setSettleError] = useState('');
  if (!listing) return null;

  const minBid  = auction ? Math.max(auction.startPrice, auction.highBid + 1) : listing.price;
  const isEnded = listing.expiresAt && listing.expiresAt < Date.now() * 1_000_000;

  async function handleSettle() {
    setSettling(true);
    setSettleError('');
    try {
      await ccService.settleAuction(listing.id);
      onSettle?.(listing.id);
      onClose();
    } catch (e) {
      setSettleError(e.message || 'Settlement failed — try again');
    } finally {
      setSettling(false);
    }
  }

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
    >
      <DialogTitle>
        {isEnded ? '🏁 Auction Ended' : 'Live Auction'} — #{listing.tokenId}
      </DialogTitle>
      <DialogContent>
        {auction && (
          <Box sx={{ mb: 2 }}>
            <Typography variant="body2" color="text.secondary">
              Type: {auction.auctionType} price auction
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Start price: {ccService.formatPrice(auction.startPrice)} {listing.currency}
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Reserve: {ccService.formatPrice(auction.reservePrice)} {listing.currency}
            </Typography>
            {auction.highBidder && (
              <Typography variant="body2" color="text.secondary">
                High bidder: {auction.highBidder.slice(0, 12)}…
              </Typography>
            )}
            <Typography variant="h6" sx={{ color: '#f7931a', mt: 1 }}>
              Current bid: {ccService.formatPrice(auction.highBid || auction.startPrice)} {listing.currency}
            </Typography>
          </Box>
        )}
        {!isEnded && (
          <TextField
            autoFocus fullWidth label="Your bid" type="number"
            value={bidAmount} onChange={e => setBidAmount(e.target.value)}
            InputProps={{ endAdornment: <InputAdornment position="end">{listing.currency}</InputAdornment> }}
            helperText={`Minimum bid: ${ccService.formatPrice(minBid)} ${listing.currency}`}
          />
        )}
        {isEnded && (
          <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
            This auction has ended. The seller or highest bidder can settle to finalize the transfer.
          </Typography>
        )}
        {settleError && <Alert severity="error" sx={{ mt: 1.5 }}>{settleError}</Alert>}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onClose} color="inherit">Cancel</Button>
        {isEnded ? (
          <Button
            variant="contained" color="success"
            disabled={settling}
            onClick={handleSettle}
            startIcon={settling ? <CircularProgress size={16} color="inherit" /> : null}
          >
            {settling ? 'Settling…' : 'Settle Auction'}
          </Button>
        ) : (
          <Button
            variant="contained" color="secondary"
            disabled={!bidAmount || parseFloat(bidAmount) * 1e8 < minBid}
            onClick={() => onBid(listing.id, Math.floor(parseFloat(bidAmount) * 1e8))}
          >
            Place Bid
          </Button>
        )}
      </DialogActions>
    </Dialog>
  );
}

export default function Drops() {
  const { isConnected, isICWallet } = useWallet();
  const [tab, setTab]           = useState(0);
  const [listings, setListings] = useState([]);
  const [auctions, setAuctions] = useState({});
  const [loading, setLoading]   = useState(true);
  const [selected, setSelected] = useState(null);
  const [selAuction, setSelAuc] = useState(null);
  const [bidPayData, setBidPay] = useState(null); // { listing, amountE8s } → PaymentDialog

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const all = await ccService.getListings(0, 100);

        // Enrich ICRC-7 listings with on-chain image metadata
        const icpListings = all.filter(l =>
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
            all.forEach(l => {
              if (metaMap[Number(l.tokenId)] != null) l.imageUrl = resolveNftImage(metaMap[Number(l.tokenId)]);
            });
          } catch (_) {}
        }

        // Enrich Bitcoin Ordinal listings with ord.io content URLs
        all.forEach(l => {
          if (l.nftStandard === 'Ordinal' && !l.imageUrl) {
            l.imageUrl = `https://ord.io/content/${l.tokenId}`;
          }
        });

        // Set listings first, then enrich ERC-721 images progressively
        setListings(all);
        ccService.enrichErc721Listings(all, (id, imageUrl) => {
          setListings(prev => prev.map(l => l.id === id ? { ...l, imageUrl } : l));
        });

        // Fetch auction data for any active auction listings
        const auctionListings = all.filter(l => l.expiresAt && l.status === 'Active');
        const auctionData = {};
        await Promise.all(auctionListings.map(async (l) => {
          try {
            const a = await ccService.getAuction(l.id);
            if (a) auctionData[l.id] = a;
          } catch (_) {}
        }));
        setAuctions(auctionData);
      } catch (_) {}
      setLoading(false);
    })();
  }, []);

  const now = Date.now() * 1_000_000;
  const live    = listings.filter(l => l.expiresAt && l.status === 'Active' && l.expiresAt > now);
  const ending  = live.filter(l => l.expiresAt - now < 24 * 3_600 * 1e9);
  const recent  = listings.filter(l => l.status === 'Sold').slice(0, 12);

  const sections = [
    { label: `Live Auctions (${live.length})`, items: live, animal: 'bull', context: 'icp' },
    { label: `Ending Soon (${ending.length})`, items: ending, animal: 'bear', context: 'bitcoin' },
    { label: `Recent Sales (${recent.length})`, items: recent, animal: 'bear', context: 'buy' },
  ];

  // AuctionDetailDialog collects bid amount → PaymentDialog handles approve+execute
  const handleBidConfirm = async (id, amountE8s) => {
    const listing = listings.find(l => l.id === id);
    setSelected(null);
    setSelAuc(null);
    if (listing) setBidPay({ listing, amountE8s });
  };

  const handleBidSuccess = async (result) => {
    setBidPay(null);
    // Refresh auction data for that listing
    if (bidPayData?.listing) {
      try {
        const a = await ccService.getAuction(bidPayData.listing.id);
        if (a) setAuctions(prev => ({ ...prev, [bidPayData.listing.id]: a }));
      } catch (_) {}
    }
  };

  const handleSettleAuction = (listingId) => {
    setListings(prev => prev.map(l => l.id === listingId ? { ...l, status: 'Settled' } : l));
    setSelected(null);
    setSelAuc(null);
  };

  const openAuction = async (listing) => {
    setSelected(listing);
    const a = auctions[listing.id] ?? null;
    setSelAuc(a);
    if (!a) {
      try {
        const fetched = await ccService.getAuction(listing.id);
        setSelAuc(fetched);
      } catch (_) {}
    }
  };

  const current = sections[tab];

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      {/* Hero banner */}
      <Box
        sx={{
          background: `linear-gradient(135deg, ${alpha('#f7931a', 0.08)} 0%, ${alpha('#00d4ff', 0.08)} 100%)`,
          border: '1px solid #1a2847',
          borderRadius: 3,
          p: { xs: 3, md: 5 },
          mb: 4,
          position: 'relative',
          overflow: 'hidden',
        }}
      >
        <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}>
          <Typography variant="h3" fontWeight={800} gutterBottom>
            🔥 Live Drops
          </Typography>
          <Typography variant="h6" color="text.secondary" mb={2}>
            Real-time auctions &amp; limited drops across all chains
          </Typography>
          <MascotCommentary animal="bull" context="icp" />
        </motion.div>
      </Box>

      {/* Tabs */}
      <Tabs
        value={tab}
        onChange={(_, v) => setTab(v)}
        sx={{
          mb: 3,
          '& .MuiTabs-indicator': { background: '#00d4ff', height: 3 },
          '& .MuiTab-root': { color: 'text.secondary', '&.Mui-selected': { color: '#00d4ff' } },
        }}
      >
        {sections.map((s, i) => <Tab key={i} label={s.label} />)}
      </Tabs>

      {/* Content */}
      {loading ? (
        <Grid container spacing={2}>
          {Array.from({ length: 8 }).map((_, i) => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
              <Skeleton variant="rectangular" height={320} sx={{ borderRadius: 3 }} />
            </Grid>
          ))}
        </Grid>
      ) : current.items.length === 0 ? (
        <Box py={8} textAlign="center">
          <MascotCommentary
            animal={current.animal}
            context="empty"
            override="Nothing here yet — check back soon!"
            sx={{ justifyContent: 'center' }}
          />
        </Box>
      ) : (
        <Grid container spacing={2}>
          {current.items.map(listing => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={listing.id}>
              <NFTCard
                listing={listing}
                onBid={isICWallet ? () => openAuction(listing) : undefined}
              />
              {listing.expiresAt && (
                <Box mt={0.5} display="flex" justifyContent="center">
                  <Countdown expiresAt={listing.expiresAt} />
                </Box>
              )}
              {listing.supply > 0 && (
                <Box mt={0.5} px={1}>
                  <LinearProgress
                    variant="determinate"
                    value={Math.min(100, ((listing.minted ?? 0) / listing.supply) * 100)}
                    sx={{
                      height: 6, borderRadius: 3,
                      background: alpha('#1a2847', 0.8),
                      '& .MuiLinearProgress-bar': {
                        background: 'linear-gradient(90deg, #00d4ff 0%, #9945ff 100%)',
                      },
                    }}
                  />
                  <Box display="flex" justifyContent="space-between" mt={0.25}>
                    <Typography variant="caption" color="text.secondary" sx={{ fontSize: '0.6rem' }}>
                      {listing.minted ?? 0} minted
                    </Typography>
                    <Typography variant="caption" color="text.secondary" sx={{ fontSize: '0.6rem' }}>
                      {listing.supply} supply
                    </Typography>
                  </Box>
                </Box>
              )}
            </Grid>
          ))}
        </Grid>
      )}

      <AuctionDetailDialog
        open={!!selected}
        listing={selected}
        auction={selAuction}
        onClose={() => { setSelected(null); setSelAuc(null); }}
        onBid={handleBidConfirm}
        onSettle={handleSettleAuction}
      />

      {/* PaymentDialog: approve+execute the bid after amount confirmed */}
      <PaymentDialog
        open={!!bidPayData}
        mode="bid"
        listing={bidPayData?.listing ?? null}
        bidAmount={bidPayData?.amountE8s ?? null}
        onClose={() => setBidPay(null)}
        onSuccess={handleBidSuccess}
        onError={() => setBidPay(null)}
      />
    </Container>
  );
}
