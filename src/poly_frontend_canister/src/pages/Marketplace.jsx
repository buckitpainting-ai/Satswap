import React, { useEffect, useState, useCallback } from 'react';
import {
  Box, Grid, Card, CardMedia, CardContent, CardActions,
  Typography, Chip, Button, TextField, MenuItem, Select,
  FormControl, InputLabel, CircularProgress, Alert,
  Dialog, DialogTitle, DialogContent, DialogActions,
  Skeleton, Tooltip, InputAdornment,
} from '@mui/material';
import {
  ShoppingCart, Gavel, LocalOffer, FilterList, Search,
} from '@mui/icons-material';
import ccService from '../../services/canisterCreationsService';

const CURRENCIES = ['ICP', 'ckBTC', 'ckETH', 'ckUSDC'];
const KINDS = ['All', 'Fixed', 'Auction', 'Offer'];

function ListingCard({ listing, onBuy, onBid, onOffer }) {
  const isAuction = listing.kind === 'Auction';
  const isFixed   = !isAuction;
  const price     = ccService.formatPrice(listing.price);

  return (
    <Card sx={{ height: '100%', display: 'flex', flexDirection: 'column', borderRadius: 2 }}>
      <CardMedia
        component="img"
        height="200"
        image={`https://${listing.collectionId}.raw.icp0.io/token/${listing.tokenId}`}
        alt={`NFT #${listing.tokenId}`}
        onError={e => { e.target.src = '/images/cc-mascots/bull2.jpg'; }}
        sx={{ objectFit: 'cover' }}
      />
      <CardContent sx={{ flexGrow: 1 }}>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1, flexWrap: 'wrap', gap: 0.5 }}>
          <Typography variant="subtitle2" color="text.secondary">
            Token #{listing.tokenId}
          </Typography>
          <Chip label={listing.stdLabel ?? listing.nftStandard} size="small" variant="outlined" />
        </Box>
        <Typography variant="h6" fontWeight={700}>
          {price} {listing.currency}
        </Typography>
        <Chip
          label={isAuction ? 'Auction' : 'Fixed'}
          size="small"
          color={isAuction ? 'warning' : 'success'}
          sx={{ mt: 0.5 }}
        />
      </CardContent>
      <CardActions sx={{ p: 2, pt: 0 }}>
        {isFixed   && <Button fullWidth variant="contained"  startIcon={<ShoppingCart />} onClick={() => onBuy(listing.id)}>Buy</Button>}
        {isAuction && <Button fullWidth variant="contained"  color="warning" startIcon={<Gavel />}       onClick={() => onBid(listing)}>Bid</Button>}
        <Button fullWidth variant="outlined" startIcon={<LocalOffer />} onClick={() => onOffer(listing)}>Offer</Button>
      </CardActions>
    </Card>
  );
}

function BidDialog({ open, listing, onClose, onConfirm }) {
  const [amount, setAmount] = useState('');
  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth>
      <DialogTitle>Place Bid — Listing #{listing?.id?.toString()}</DialogTitle>
      <DialogContent>
        <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
          Current price: {listing ? ccService.formatPrice(listing.price) : ''} {listing?.currency}
        </Typography>
        <TextField
          label="Your bid"
          type="number"
          fullWidth
          value={amount}
          onChange={e => setAmount(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{listing?.currency}</InputAdornment> }}
        />
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose}>Cancel</Button>
        <Button variant="contained" onClick={() => onConfirm(amount)} disabled={!amount}>Submit Bid</Button>
      </DialogActions>
    </Dialog>
  );
}

function OfferDialog({ open, listing, onClose, onConfirm }) {
  const [amount, setAmount] = useState('');
  const [ttlHours, setTtl] = useState('24');
  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth>
      <DialogTitle>Make Offer — Listing #{listing?.id?.toString()}</DialogTitle>
      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: 2 }}>
        <Typography variant="body2" color="text.secondary">
          Listed at: {listing ? ccService.formatPrice(listing.price) : ''} {listing?.currency}
        </Typography>
        <TextField
          label="Your offer"
          type="number"
          fullWidth
          value={amount}
          onChange={e => setAmount(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{listing?.currency}</InputAdornment> }}
        />
        <TextField
          label="Offer valid (hours)"
          type="number"
          fullWidth
          value={ttlHours}
          onChange={e => setTtl(e.target.value)}
        />
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose}>Cancel</Button>
        <Button variant="contained" onClick={() => onConfirm(amount, ttlHours)} disabled={!amount}>Submit Offer</Button>
      </DialogActions>
    </Dialog>
  );
}

export default function MarketplacePage() {
  const [listings, setListings]     = useState([]);
  const [loading, setLoading]       = useState(true);
  const [error, setError]           = useState('');
  const [txMsg, setTxMsg]           = useState('');
  const [search, setSearch]         = useState('');
  const [kindFilter, setKind]       = useState('All');
  const [bidTarget, setBidTarget]   = useState(null);
  const [offerTarget, setOfferTarget] = useState(null);

  const load = useCallback(async () => {
    setLoading(true);
    setError('');
    try {
      const rows = await ccService.getListings(0, 50);
      setListings(rows);
    } catch (e) {
      setError('Failed to load listings: ' + e.message);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { load(); }, [load]);

  const withFeedback = async (fn, successMsg) => {
    setTxMsg('');
    setError('');
    try {
      const res = await fn();
      if (res?.ok !== undefined) setTxMsg(successMsg);
      else setError('Transaction failed: ' + JSON.stringify(res?.err ?? res));
      load();
    } catch (e) {
      setError(e.message);
    }
  };

  const handleBuy  = id => withFeedback(() => ccService.buyNFT(id), '✅ Purchase submitted!');
  const handleBid  = async (listing, amount) => {
    const e8s = Math.round(parseFloat(amount) * 1e8);
    await withFeedback(() => ccService.placeAuctionBid(listing.id, e8s), '✅ Bid placed!');
    setBidTarget(null);
  };
  const handleOffer = async (listing, amount, ttlHours) => {
    const e8s    = Math.round(parseFloat(amount) * 1e8);
    const ttlSec = Math.round(parseFloat(ttlHours) * 3600);
    await withFeedback(() => ccService.makeOffer(listing.id, e8s, listing.currency, ttlSec), '✅ Offer submitted!');
    setOfferTarget(null);
  };

  const filtered = listings.filter(l => {
    const matchKind = kindFilter === 'All' || (kindFilter === 'Auction' ? l.nftStandard === 'Auction' : true);
    const matchText = !search || l.collectionId.includes(search) || String(l.tokenId).includes(search);
    return matchKind && matchText;
  });

  return (
    <Box>
      {/* Header */}
      <Box sx={{ mb: 3, display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: 2 }}>
        <Typography variant="h4" fontWeight={800}>
          Canister Creations Marketplace
        </Typography>
        <Chip label={`${listings.length} listings`} color="primary" />
      </Box>

      {/* Filters */}
      <Box sx={{ display: 'flex', gap: 2, mb: 3, flexWrap: 'wrap' }}>
        <TextField
          size="small"
          placeholder="Search collection / token…"
          value={search}
          onChange={e => setSearch(e.target.value)}
          InputProps={{ startAdornment: <InputAdornment position="start"><Search fontSize="small" /></InputAdornment> }}
          sx={{ minWidth: 240 }}
        />
        <FormControl size="small" sx={{ minWidth: 140 }}>
          <InputLabel>Type</InputLabel>
          <Select value={kindFilter} label="Type" onChange={e => setKind(e.target.value)}>
            {KINDS.map(k => <MenuItem key={k} value={k}>{k}</MenuItem>)}
          </Select>
        </FormControl>
        <Button variant="outlined" size="small" startIcon={<FilterList />} onClick={load}>Refresh</Button>
      </Box>

      {/* Feedback */}
      {error  && <Alert severity="error"   sx={{ mb: 2 }} onClose={() => setError('')}>{error}</Alert>}
      {txMsg  && <Alert severity="success" sx={{ mb: 2 }} onClose={() => setTxMsg('')}>{txMsg}</Alert>}

      {/* Grid */}
      {loading ? (
        <Grid container spacing={3}>
          {[...Array(8)].map((_, i) => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
              <Skeleton variant="rectangular" height={320} sx={{ borderRadius: 2 }} />
            </Grid>
          ))}
        </Grid>
      ) : filtered.length === 0 ? (
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Typography color="text.secondary">No listings found.</Typography>
        </Box>
      ) : (
        <Grid container spacing={3}>
          {filtered.map(l => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={String(l.id)}>
              <ListingCard
                listing={l}
                onBuy={handleBuy}
                onBid={setBidTarget}
                onOffer={setOfferTarget}
              />
            </Grid>
          ))}
        </Grid>
      )}

      {/* Bid Dialog */}
      <BidDialog
        open={Boolean(bidTarget)}
        listing={bidTarget}
        onClose={() => setBidTarget(null)}
        onConfirm={amount => handleBid(bidTarget, amount)}
      />

      {/* Offer Dialog */}
      <OfferDialog
        open={Boolean(offerTarget)}
        listing={offerTarget}
        onClose={() => setOfferTarget(null)}
        onConfirm={(amount, ttlHours) => handleOffer(offerTarget, amount, ttlHours)}
      />
    </Box>
  );
}
