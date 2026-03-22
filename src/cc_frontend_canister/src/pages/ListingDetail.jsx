import React, { useEffect, useState, useCallback } from 'react';
import { useParams, Link as RouterLink, useNavigate } from 'react-router-dom';
import {
  Box, Container, Grid, Typography, Button, Chip, Divider,
  CircularProgress, Alert, Paper, Skeleton, IconButton, Tooltip,
  Dialog, DialogTitle, DialogContent, DialogActions, TextField,
  InputAdornment,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import ArrowBackIcon      from '@mui/icons-material/ArrowBack';
import OpenInNewIcon      from '@mui/icons-material/OpenInNew';
import ContentCopyIcon    from '@mui/icons-material/ContentCopy';
import CheckCircleIcon    from '@mui/icons-material/CheckCircle';
import VerifiedIcon       from '@mui/icons-material/Verified';
import { motion }         from 'framer-motion';
import ChainBadge, { STANDARD_COLORS } from '../components/ChainBadge';
import PriceDisplay       from '../components/PriceDisplay';
import PaymentDialog      from '../components/PaymentDialog';
import { ccService, resolveNftImage } from '../services/ccService';
import { useWallet }      from '../hooks/useWallet';
import { usePrices }      from '../hooks/usePrices';
import bear1Img  from '../assets/mascots/bear1.jpg';
import bear2Img  from '../assets/mascots/bear2.jpg';
import bull1Img  from '../assets/mascots/bull1.jpg';
import bull2Img  from '../assets/mascots/bull2.jpg';

const FALLBACKS = { bitcoin: bear1Img, solana: bull1Img, eth: bull2Img, icp: bear2Img, unknown: bear1Img };

// ─── helpers ────────────────────────────────────────────────────────────────

function fmtDate(nsTimestamp) {
  if (!nsTimestamp) return '—';
  return new Date(nsTimestamp / 1_000_000).toLocaleString();
}

function truncate(str, len = 20) {
  if (!str) return '—';
  return str.length > len ? str.slice(0, len) + '…' : str;
}

function explorerLinks(listing) {
  const { nftStandard, tokenId, collectionId } = listing;
  const isBtc = ['Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp'].includes(nftStandard);
  if (isBtc) {
    return [
      { label: 'View on ord.io',       url: `https://ord.io/${tokenId}` },
      { label: 'Ordinals Explorer',    url: `https://ordinals.com/inscription/${tokenId}` },
      { label: 'mempool.space',        url: `https://mempool.space/tx/${tokenId.split('i')[0]}` },
    ];
  }
  if (nftStandard === 'SolNFT') {
    return [{ label: 'View on Solscan', url: `https://solscan.io/token/${tokenId}` }];
  }
  if (['ERC721', 'ERC1155'].includes(nftStandard)) {
    return [{ label: 'View on OpenSea', url: `https://opensea.io/assets/ethereum/${collectionId}/${tokenId}` }];
  }
  // ICP native
  return [
    { label: 'View Canister',      url: `https://dashboard.internetcomputer.org/canister/${collectionId}` },
    { label: 'IC Explorer',        url: `https://ic.rocks/principal/${collectionId}` },
  ];
}

// ─── CountdownTimer ─────────────────────────────────────────────────────────

function CountdownTimer({ expiresAt }) {
  const [, rerender] = useState(0);
  React.useEffect(() => {
    const t = setInterval(() => rerender(v => v + 1), 1000);
    return () => clearInterval(t);
  }, []);

  if (!expiresAt) return null;
  const remaining = Math.max(0, expiresAt - Date.now() * 1_000_000);
  const secs = Math.floor(remaining / 1e9);
  if (secs <= 0) return <Chip label="Auction Ended" size="small" color="error" />;
  const h = Math.floor(secs / 3600);
  const m = Math.floor((secs % 3600) / 60);
  const s = secs % 60;
  const urgency = secs < 3600;
  return (
    <Chip
      label={`⏱ ${h > 0 ? `${h}h ${m}m` : `${m}m ${s}s`} remaining`}
      sx={{
        fontWeight: 700,
        background: alpha(urgency ? '#ff4444' : '#f7931a', 0.15),
        color: urgency ? '#ff6666' : '#f7931a',
        border: `1px solid ${alpha(urgency ? '#ff4444' : '#f7931a', 0.3)}`,
      }}
    />
  );
}

// ─── BidDialog / OfferDialog ─────────────────────────────────────────────────

function AmountDialog({ open, title, label, currency, onClose, onConfirm }) {
  const [value, setValue] = useState('');
  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}>
      <DialogTitle>{title}</DialogTitle>
      <DialogContent>
        <TextField
          autoFocus fullWidth label={label} type="number" variant="outlined"
          value={value} onChange={e => setValue(e.target.value)} sx={{ mt: 1 }}
          InputProps={{ endAdornment: <InputAdornment position="end">{currency}</InputAdornment> }}
        />
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onClose} color="inherit">Cancel</Button>
        <Button variant="contained" color="primary"
          onClick={() => { onConfirm(Math.floor(parseFloat(value) * 1e8)); setValue(''); }}
          disabled={!value || isNaN(parseFloat(value)) || parseFloat(value) <= 0}
        >Confirm</Button>
      </DialogActions>
    </Dialog>
  );
}

// ─── Media viewer ────────────────────────────────────────────────────────────

function MediaViewer({ listing }) {
  const [imgError, setImgError] = useState(false);
  const { nftStandard, tokenId, collectionId } = listing;
  const isBtc = ['Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp'].includes(nftStandard);
  const accentColor = STANDARD_COLORS[nftStandard]?.color ?? '#00d4ff';
  const group = STANDARD_COLORS[nftStandard]?.group ?? 'unknown';

  const fallbackImg = FALLBACKS[group];
  const resolvedUrl = listing.imageUrl || (isBtc
    ? `https://ord.io/content/${tokenId}`
    : `https://${collectionId}.raw.icp0.io/token/${tokenId}`);

  return (
    <Box sx={{
      borderRadius: 3, overflow: 'hidden',
      border: `1px solid ${alpha(accentColor, 0.3)}`,
      background: '#06111f',
      boxShadow: `0 0 40px ${alpha(accentColor, 0.12)}`,
      aspectRatio: '1 / 1',
      position: 'relative',
    }}>
      {/* For Ordinals use iframe so HTML/SVG/text inscriptions render correctly */}
      {isBtc && !imgError ? (
        <Box
          component="iframe"
          src={resolvedUrl}
          sandbox="allow-scripts"
          title={`Inscription #${tokenId}`}
          onError={() => setImgError(true)}
          sx={{
            width: '100%', height: '100%',
            border: 'none', display: 'block',
            borderRadius: 'inherit',
          }}
        />
      ) : (
        <Box
          component="img"
          src={imgError ? fallbackImg : resolvedUrl}
          alt={`#${tokenId}`}
          onError={() => setImgError(true)}
          sx={{ width: '100%', height: '100%', objectFit: 'cover', display: 'block' }}
        />
      )}
    </Box>
  );
}

// ─── CopyRow ──────────────────────────────────────────────────────────────────

function CopyRow({ label, value, url }) {
  const [copied, setCopied] = useState(false);
  const handleCopy = () => {
    navigator.clipboard.writeText(value).catch(() => {});
    setCopied(true);
    setTimeout(() => setCopied(false), 1500);
  };
  return (
    <Box sx={{ mb: 1.5 }}>
      <Typography variant="caption" color="text.secondary" sx={{ mb: 0.25, display: 'block', fontWeight: 600, letterSpacing: 0.5 }}>
        {label}
      </Typography>
      <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
        <Typography variant="body2" sx={{ fontFamily: 'monospace', fontSize: '0.75rem', wordBreak: 'break-all', flex: 1, color: 'text.primary' }}>
          {value || '—'}
        </Typography>
        {value && (
          <Tooltip title={copied ? 'Copied!' : 'Copy'}>
            <IconButton size="small" onClick={handleCopy}>
              {copied ? <CheckCircleIcon fontSize="small" color="success" /> : <ContentCopyIcon fontSize="small" />}
            </IconButton>
          </Tooltip>
        )}
        {url && (
          <Tooltip title="Open in explorer">
            <IconButton size="small" component="a" href={url} target="_blank" rel="noopener noreferrer">
              <OpenInNewIcon fontSize="small" />
            </IconButton>
          </Tooltip>
        )}
      </Box>
    </Box>
  );
}

// ─── Main component ───────────────────────────────────────────────────────────

export default function ListingDetail() {
  const { id }      = useParams();
  const navigate    = useNavigate();
  const { isConnected, principal } = useWallet();
  const usdRates    = usePrices();

  const [listing,   setListing]   = useState(null);
  const [loading,   setLoading]   = useState(true);
  const [error,     setError]     = useState('');
  const [payTarget, setPayTarget] = useState(null);    // for PaymentDialog buy
  const [bidPay,    setBidPay]    = useState(null);    // { listing, amountE8s } for bid
  const [showBid,   setShowBid]   = useState(false);
  const [showOffer, setShowOffer] = useState(false);
  const [actionMsg, setActionMsg] = useState('');
  const [settling,  setSettling]  = useState(false);
  const [settleErr, setSettleErr] = useState('');

  useEffect(() => {
    (async () => {
      try {
        setLoading(true);
        const l = await ccService.getListing(Number(id));
        if (!l) throw new Error('Listing not found or has been removed.');
        // Enrich Ordinal image
        if (l.nftStandard === 'Ordinal' && !l.imageUrl) {
          l.imageUrl = `https://ord.io/content/${l.tokenId}`;
        }
        // Enrich ICRC-7 / ICP-native NFTs with on-chain metadata (marketplace doesn't store images)
        if (['ICRC7', 'Executable', 'PolyArt'].includes(l.nftStandard) && !l.imageUrl) {
          try {
            const tokenIdNum = Number(l.tokenId);
            const metaArr = await ccService.getTokenMetadata([tokenIdNum]);
            const entries = metaArr[0]?.[0] ?? [];
            const get = key => entries.find(([k]) => k === key)?.[1];
            const imgVal  = get('icrc7:image');
            const nameVal = get('icrc7:name');
            const descVal = get('icrc7:description');
            const rawImg  = imgVal?.Text ?? imgVal?.text;
            if (rawImg)  l.imageUrl    = resolveNftImage(rawImg);
            const rawName = nameVal?.Text ?? nameVal?.text;
            if (rawName) l.name        = rawName;
            const rawDesc = descVal?.Text ?? descVal?.text;
            if (rawDesc) l.description = rawDesc;
          } catch (_) { /* non-fatal */ }
        }
        setListing(l);
      } catch (e) {
        setError(e.message ?? String(e));
      } finally {
        setLoading(false);
      }
    })();
  }, [id]);

  const handleBuyClick = () => { if (listing) setPayTarget(listing); };
  const handleBidConfirm = (amountE8s) => {
    setShowBid(false);
    if (listing) setBidPay({ listing, amountE8s });
  };
  const handleOfferConfirm = async (amountE8s) => {
    setShowOffer(false);
    try {
      const res = await ccService.makeOffer(listing.id, amountE8s, listing.currency);
      setActionMsg('ok' in res ? '✅ Offer submitted!' : `Error: ${JSON.stringify(res.err)}`);
    } catch (e) {
      setActionMsg('Error: ' + (e.message ?? String(e)));
    }
  };

  const handleSettle = async () => {
    setSettling(true);
    setSettleErr('');
    try {
      await ccService.settleAuction(Number(id));
      const updated = await ccService.getListing(Number(id)).catch(() => null);
      if (updated) setListing(updated);
      setActionMsg('✅ Auction settled successfully!');
    } catch (e) {
      setSettleErr(e.message || 'Settlement failed — please try again');
    } finally {
      setSettling(false);
    }
  };

  // ── loading state ──────────────────────────────────────────────────────────
  if (loading) {
    return (
      <Container maxWidth="lg" sx={{ py: 6 }}>
        <Grid container spacing={4}>
          <Grid item xs={12} md={6}>
            <Skeleton variant="rectangular" sx={{ aspectRatio: '1/1', borderRadius: 3 }} />
          </Grid>
          <Grid item xs={12} md={6}>
            {[200, 120, 60, 80, 150, 50].map((w, i) => (
              <Skeleton key={i} width={w} sx={{ mb: 1.5 }} />
            ))}
          </Grid>
        </Grid>
      </Container>
    );
  }

  if (error) {
    return (
      <Container maxWidth="md" sx={{ py: 6 }}>
        <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>
        <Button startIcon={<ArrowBackIcon />} onClick={() => navigate(-1)}>Back to Explore</Button>
      </Container>
    );
  }

  const {
    nftStandard, stdLabel, tokenId, collectionId,
    price, currency, status, listedAt, expiresAt,
    seller, royaltyBps, depositAddress,
  } = listing;

  const accentColor = STANDARD_COLORS[nftStandard]?.color ?? '#00d4ff';
  const isActive    = status === 'Active';
  const isAuction   = expiresAt != null;
  const isEnded     = expiresAt && expiresAt < Date.now() * 1_000_000;
  const isSeller    = !!principal && !!seller && principal === seller;
  const isBtc       = ['Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp'].includes(nftStandard);
  const links       = explorerLinks(listing);

  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      {/* Back button */}
      <Button
        startIcon={<ArrowBackIcon />}
        component={RouterLink}
        to="/explore"
        sx={{ mb: 3, color: 'text.secondary', '&:hover': { color: 'text.primary' } }}
      >
        Back to Explore
      </Button>

      <Grid container spacing={4}>
        {/* ── LEFT: media ── */}
        <Grid item xs={12} md={6}>
          <motion.div initial={{ opacity: 0, scale: 0.97 }} animate={{ opacity: 1, scale: 1 }} transition={{ duration: 0.35 }}>
            <MediaViewer listing={listing} />

            {/* Explorer links below image */}
            <Box sx={{ mt: 2, display: 'flex', flexWrap: 'wrap', gap: 1 }}>
              {links.map(l => (
                <Button
                  key={l.label}
                  size="small"
                  variant="outlined"
                  endIcon={<OpenInNewIcon fontSize="small" />}
                  component="a"
                  href={l.url}
                  target="_blank"
                  rel="noopener noreferrer"
                  sx={{ fontSize: '0.72rem', borderColor: alpha(accentColor, 0.35), color: accentColor,
                    '&:hover': { background: alpha(accentColor, 0.07), borderColor: accentColor } }}
                >
                  {l.label}
                </Button>
              ))}
            </Box>
          </motion.div>
        </Grid>

        {/* ── RIGHT: details & actions ── */}
        <Grid item xs={12} md={6}>
          <motion.div initial={{ opacity: 0, x: 16 }} animate={{ opacity: 1, x: 0 }} transition={{ duration: 0.35, delay: 0.05 }}>

            {/* Standard badge + status */}
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1.5, flexWrap: 'wrap' }}>
              <ChainBadge standard={nftStandard} />
              <Chip
                label={status}
                size="small"
                sx={{
                  fontWeight: 700, fontSize: '0.7rem',
                  background: alpha(isActive ? '#22c55e' : '#888', 0.15),
                  color: isActive ? '#22c55e' : '#888',
                  border: `1px solid ${alpha(isActive ? '#22c55e' : '#888', 0.3)}`,
                }}
              />
              {isAuction && <CountdownTimer expiresAt={expiresAt} />}
            </Box>

            {/* Title */}
            <Typography variant="h4" fontWeight={800} sx={{ mb: 0.5, wordBreak: 'break-all' }}>
              {listing.name || `#${tokenId}`}
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mb: listing.description ? 1 : 3, fontFamily: 'monospace', wordBreak: 'break-all' }}>
              {stdLabel} · {truncate(collectionId, 30)}
            </Typography>
            {listing.description && (
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3, lineHeight: 1.6 }}>
                {listing.description}
              </Typography>
            )}

            {/* Price */}
            <Paper sx={{ p: 2.5, mb: 3, background: alpha(accentColor, 0.06), border: `1px solid ${alpha(accentColor, 0.2)}`, borderRadius: 2 }}>
              <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ letterSpacing: 0.5 }}>
                {isAuction ? 'STARTING BID' : 'PRICE'}
              </Typography>
              <Box sx={{ mt: 0.5 }}>
                <PriceDisplay e8s={price} currency={currency} size="h5" usdRate={usdRates?.[currency]} />
              </Box>
              {royaltyBps > 0 && (
                <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5, display: 'block' }}>
                  {(royaltyBps / 100).toFixed(1)}% royalty to creator
                </Typography>
              )}
            </Paper>

            {/* Action buttons */}
            {isActive && (
              <Box sx={{ display: 'flex', gap: 1.5, mb: 3, flexWrap: 'wrap' }}>
                {isAuction ? (
                  <Button
                    variant="contained" color="secondary" size="large" fullWidth
                    disabled={isEnded || !isConnected}
                    onClick={() => setShowBid(true)}
                    sx={{ fontWeight: 700 }}
                  >
                    {isConnected ? 'Place Bid' : 'Connect Wallet to Bid'}
                  </Button>
                ) : (
                  <>
                    <Button
                      variant="contained" color="primary" size="large" sx={{ flex: 1, fontWeight: 700 }}
                      disabled={!isConnected}
                      onClick={handleBuyClick}
                    >
                      {isConnected ? `Buy Now` : 'Connect Wallet'}
                    </Button>
                    <Button
                      variant="outlined" size="large" sx={{ flex: 1, fontWeight: 700 }}
                      disabled={!isConnected}
                      onClick={() => setShowOffer(true)}
                    >
                      Make Offer
                    </Button>
                  </>
                )}
              </Box>
            )}

            {isAuction && isEnded && isSeller && (
              <Box sx={{ mb: 2 }}>
                <Button
                  variant="contained" color="success" size="large" fullWidth
                  disabled={settling}
                  onClick={handleSettle}
                  startIcon={settling ? <CircularProgress size={16} color="inherit" /> : null}
                  sx={{ fontWeight: 700 }}
                >
                  {settling ? 'Settling…' : '🏁 Settle Auction'}
                </Button>
                {settleErr && <Alert severity="error" sx={{ mt: 1 }}>{settleErr}</Alert>}
              </Box>
            )}
            {actionMsg && (
              <Alert
                severity={actionMsg.startsWith('✅') ? 'success' : 'error'}
                onClose={() => setActionMsg('')}
                sx={{ mb: 2 }}
              >
                {actionMsg}
              </Alert>
            )}

            <Divider sx={{ mb: 2.5 }} />

            {/* Details */}
            <Typography variant="subtitle2" fontWeight={700} sx={{ mb: 1.5 }}>
              Details
            </Typography>
            <CopyRow label="TOKEN ID" value={tokenId} url={isBtc ? `https://ord.io/${tokenId}` : null} />
            <CopyRow label="COLLECTION / CONTRACT" value={collectionId} />
            <CopyRow label="SELLER" value={seller} />
            {depositAddress && (
              <CopyRow label="DEPOSIT ADDRESS" value={depositAddress} />
            )}

            <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 2, mt: 0.5 }}>
              <Box>
                <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ letterSpacing: 0.5 }}>LISTED</Typography>
                <Typography variant="body2">{fmtDate(listedAt)}</Typography>
              </Box>
              {expiresAt && (
                <Box>
                  <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ letterSpacing: 0.5 }}>EXPIRES</Typography>
                  <Typography variant="body2">{fmtDate(expiresAt)}</Typography>
                </Box>
              )}
              <Box>
                <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ letterSpacing: 0.5 }}>STANDARD</Typography>
                <Typography variant="body2">{stdLabel}</Typography>
              </Box>
            </Box>

            {/* How to buy info for Bitcoin standards */}
            {isBtc && isActive && (
              <Paper sx={{ mt: 3, p: 2, background: alpha('#f7931a', 0.06), border: `1px solid ${alpha('#f7931a', 0.2)}`, borderRadius: 2 }}>
                <Typography variant="caption" color="text.secondary" fontWeight={600} sx={{ display: 'block', mb: 0.5 }}>
                  ₿ BITCOIN PAYMENTS
                </Typography>
                <Typography variant="caption" color="text.secondary">
                  Payment is handled trustlessly via ICP threshold signing. Your BTC is released to the seller only after the inscription is verified as transferred to your Bitcoin address.
                </Typography>
              </Paper>
            )}
          </motion.div>
        </Grid>
      </Grid>

      {/* Dialogs */}
      <AmountDialog
        open={showBid}
        title={`Place Bid — #${tokenId}`}
        label="Your bid amount"
        currency={currency}
        onClose={() => setShowBid(false)}
        onConfirm={handleBidConfirm}
      />
      <AmountDialog
        open={showOffer}
        title={`Make Offer — #${tokenId}`}
        label="Your offer amount"
        currency={currency}
        onClose={() => setShowOffer(false)}
        onConfirm={handleOfferConfirm}
      />
      <PaymentDialog
        open={!!payTarget}
        listing={payTarget}
        onClose={() => setPayTarget(null)}
        onSuccess={() => { setPayTarget(null); setActionMsg('✅ Purchase complete!'); }}
      />
      <PaymentDialog
        open={!!bidPay}
        listing={bidPay?.listing ?? null}
        overrideAmount={bidPay?.amountE8s}
        onClose={() => setBidPay(null)}
        onSuccess={() => { setBidPay(null); setActionMsg('✅ Bid placed!'); }}
      />
    </Container>
  );
}
