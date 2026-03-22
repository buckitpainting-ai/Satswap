import React, { useState } from 'react';
import {
  Card, CardMedia, CardContent, CardActions,
  Typography, Box, Button, Skeleton, Tooltip, Chip,
} from '@mui/material';
import { motion, AnimatePresence } from 'framer-motion';
import { alpha } from '@mui/material/styles';
import { useNavigate } from 'react-router-dom';
import ChainBadge, { STANDARD_COLORS } from './ChainBadge';
import PriceDisplay from './PriceDisplay';
import { usePrices } from '../hooks/usePrices';
import bear1Img from '../assets/mascots/bear1.jpg';
import bear2Img from '../assets/mascots/bear2.jpg';
import bull1Img from '../assets/mascots/bull1.jpg';
import bull2Img from '../assets/mascots/bull2.jpg';

// Bundled fallback images — no broken external URLs on mobile
const FALLBACK = {
  bitcoin: bear1Img,
  solana:  bull1Img,
  eth:     bull2Img,
  icp:     bear2Img,
  unknown: bear1Img,
};

function getFallback(standard) {
  const meta = STANDARD_COLORS[standard];
  return FALLBACK[meta?.group ?? 'unknown'];
}

function CountdownTimer({ expiresAt }) {
  const [, rerender] = useState(0);
  React.useEffect(() => {
    const t = setInterval(() => rerender(v => v + 1), 1000);
    return () => clearInterval(t);
  }, []);

  if (!expiresAt) return null;
  const remaining = Math.max(0, expiresAt - Date.now() * 1_000_000); // ns
  const secs = Math.floor(remaining / 1e9);
  if (secs <= 0) return <Chip label="Ended" size="small" color="error" sx={{ fontSize: '0.65rem' }} />;

  const h = Math.floor(secs / 3600);
  const m = Math.floor((secs % 3600) / 60);
  const s = secs % 60;
  const display = h > 0 ? `${h}h ${m}m` : `${m}m ${s}s`;
  const urgency = secs < 3600;

  return (
    <Chip
      label={`⏱ ${display}`}
      size="small"
      sx={{
        fontSize: '0.65rem', fontWeight: 700,
        background: alpha(urgency ? '#ff4444' : '#f7931a', 0.15),
        color: urgency ? '#ff6666' : '#f7931a',
        border: `1px solid ${alpha(urgency ? '#ff4444' : '#f7931a', 0.35)}`,
        animation: urgency ? 'pulse 1s infinite' : 'none',
      }}
    />
  );
}

/**
 * Animated / static border wrapper driven by NFT standard.
 * - Ordinal : spinning purple→cyan conic-gradient (4 s)
 * - Rune    : spinning ember orange→gold conic-gradient (3 s)
 * - BTC*    : static thick Bitcoin-orange ring + glow
 * - Solana  : static thick purple ring + glow
 * - Others  : no wrapper (renders children directly)
 */
function AnimatedBorderWrapper({ type, accentColor, children }) {
  if (type === 'ordinal') {
    return (
      <Box sx={{
        position: 'relative', p: '2px', borderRadius: '13px', overflow: 'hidden',
        '&::before': {
          content: '""', position: 'absolute', inset: '-50%',
          background: 'conic-gradient(from 0deg, #a855f7, #3b82f6, #22d3ee, #6366f1, #a855f7)',
          animation: 'spinOrdinal 4s linear infinite',
        },
        '@keyframes spinOrdinal': { to: { transform: 'rotate(360deg)' } },
      }}>
        {children}
      </Box>
    );
  }
  if (type === 'rune') {
    return (
      <Box sx={{
        position: 'relative', p: '2px', borderRadius: '13px', overflow: 'hidden',
        '&::before': {
          content: '""', position: 'absolute', inset: '-50%',
          background: 'conic-gradient(from 0deg, #ff6b00, #ffd700, #ff4500, #ff8c00, #ff6b00)',
          animation: 'spinRune 3s linear infinite',
        },
        '@keyframes spinRune': { to: { transform: 'rotate(360deg)' } },
      }}>
        {children}
      </Box>
    );
  }
  if (['btc-static', 'sol-static', 'eth-static', 'icp-static'].includes(type)) {
    return (
      <Box sx={{
        position: 'relative', p: '2px', borderRadius: '13px',
        background: alpha(accentColor, 0.7),
        boxShadow: `0 0 14px ${alpha(accentColor, 0.45)}`,
      }}>
        {children}
      </Box>
    );
  }
  return <>{children}</>;
}

/**
 * NFTCard — displays a marketplace listing.
 * Props: listing (normalized), onBuy, onBid, onOffer, onList (for my-nfts mode)
 */
export default function NFTCard({ listing, onBuy, onBid, onOffer, compact = false }) {
  const [imgError, setImgError]     = useState(false);
  const [popped, setPopped]         = useState(false);
  const [actionLoading, setLoading] = useState(false);
  const usdRates  = usePrices();
  const navigate  = useNavigate();

  const goToDetail = (e) => {
    // Don't navigate if user clicked a button inside the card
    if (e.target.closest('button, a')) return;
    // Unlisted mock entries (MyNFTs owned but not listed) have no marketplace record
    if (listing.status === 'Unlisted') return;
    navigate(`/listing/${listing.id}`);
  };

  const {
    id, nftStandard, tokenId, collectionId,
    price, currency, status, expiresAt, stdLabel,
    name: listingName, imageUrl: listingImageUrl,
  } = listing;

  // For Bitcoin standards (Ordinal, Rune, BRC20, etc.), construct ord.io content URL if no imageUrl provided
  const isBitcoinStandard = ['Ordinal', 'Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp'].includes(nftStandard);
  const defaultUrl = isBitcoinStandard
    ? `https://ord.io/content/${tokenId}`
    : `https://${collectionId}.raw.icp0.io/token/${tokenId}`;
  const resolvedUrl = listingImageUrl || defaultUrl;
  const prevUrl = React.useRef(resolvedUrl);
  React.useEffect(() => {
    if (resolvedUrl !== prevUrl.current) {
      setImgError(false);
      prevUrl.current = resolvedUrl;
    }
  }, [resolvedUrl]);

  const imageUrl = imgError ? getFallback(nftStandard) : resolvedUrl;

  const isActive    = status === 'Active';
  const isAuction   = expiresAt != null;
  const isEnded     = expiresAt && expiresAt < Date.now() * 1_000_000;
  const accentColor = STANDARD_COLORS[nftStandard]?.color ?? '#00d4ff';
  const borderType  =
    nftStandard === 'Ordinal'   ? 'ordinal' :
    nftStandard === 'Rune'      ? 'rune' :
    ['BRC20', 'BRC20V2', 'Stamp', 'Alkane', 'Atomical'].includes(nftStandard) ? 'btc-static' :
    nftStandard === 'SolanaSPL' ? 'sol-static' :
    nftStandard === 'ERC721'    ? 'eth-static' :
    nftStandard === 'ICRC7'     ? 'icp-static' : null;

  const handleBuy = async () => {
    if (!onBuy) return;
    setLoading(true);
    try {
      await onBuy(id);
      setPopped(true);
      setTimeout(() => setPopped(false), 2000);
    } finally {
      setLoading(false);
    }
  };

  return (
    <motion.div
      whileHover={{ y: -4, scale: 1.02 }}
      transition={{ type: 'spring', stiffness: 300, damping: 20 }}
      style={{ display: 'block', cursor: 'pointer' }}
      onClick={goToDetail}
    >
      <AnimatedBorderWrapper type={borderType} accentColor={accentColor}>
      <Card
        sx={{
          position: 'relative',
          background: '#0a1628',
          border: borderType ? 'none' : '1px solid #1a2847',
          borderRadius: borderType ? 'inherit' : undefined,
          transition: 'border-color 0.2s, box-shadow 0.2s',
          '&:hover': {
            borderColor: borderType ? undefined : alpha(accentColor, 0.5),
            boxShadow: `0 0 24px ${alpha(accentColor, 0.15)}`,
          },
          ...(compact ? { maxWidth: 200 } : {}),
        }}
      >
        {/* Chain badge — top right */}
        <Box sx={{ position: 'absolute', top: 8, right: 8, zIndex: 1 }}>
          <ChainBadge standard={nftStandard} />
        </Box>

        {/* Status badge */}
        {!isActive && (
          <Chip
            label={status}
            size="small"
            sx={{
              position: 'absolute', top: 8, left: 8, zIndex: 1,
              fontSize: '0.65rem', fontWeight: 700,
              background: alpha('#ff4444', 0.2), color: '#ff6666',
            }}
          />
        )}

        {/* NFT Image — clicking navigates to detail page */}
        <Box sx={{ position: 'relative', pt: compact ? '100%' : '80%', overflow: 'hidden', bgcolor: '#06111f' }}>
          <CardMedia
            component="img"
            image={imageUrl}
            alt={`NFT #${tokenId}`}
            onError={() => setImgError(true)}
            sx={{
              position: 'absolute', top: 0, left: 0,
              width: '100%', height: '100%',
              objectFit: 'cover',
              transition: 'transform 0.4s',
              '&:hover': { transform: 'scale(1.06)' },
            }}
          />
          {/* Auction timer overlay */}
          {isAuction && isActive && (
            <Box sx={{ position: 'absolute', bottom: 8, left: 8 }}>
              <CountdownTimer expiresAt={expiresAt} />
            </Box>
          )}
        </Box>

        <CardContent sx={{ pb: 1 }}>
          <Typography variant="caption" color="text.secondary" noWrap>
            {collectionId.slice(0, 16)}… · #{tokenId}
          </Typography>
          <Typography variant="body2" fontWeight={700} noWrap>
            {listingName || `NFT #${tokenId}`}
          </Typography>
        <Box mt={0.5}>
            <PriceDisplay e8s={price} currency={currency} size="body1" usdRate={usdRates?.[currency]} />
          </Box>
        </CardContent>

        {!compact && isActive && (
          <CardActions sx={{ pt: 0, px: 2, pb: 2, gap: 1 }}>
            {isAuction ? (
              <>
                <Button
                  size="small" variant="contained" color="secondary"
                  fullWidth disabled={isEnded || actionLoading}
                  onClick={() => onBid?.(listing)}
                  sx={{ fontSize: '0.75rem' }}
                >
                  Place Bid
                </Button>
              </>
            ) : (
              <>
                <Button
                  size="small" variant="contained" color="primary"
                  disabled={actionLoading}
                  onClick={handleBuy}
                  sx={{ flex: 1, fontSize: '0.75rem' }}
                >
                  Buy
                </Button>
                <Button
                  size="small" variant="outlined"
                  disabled={actionLoading}
                  onClick={() => onOffer?.(listing)}
                  sx={{ flex: 1, fontSize: '0.75rem' }}
                >
                  Offer
                </Button>
              </>
            )}
          </CardActions>
        )}

        {/* Can pop celebration */}
        <AnimatePresence>
          {popped && (
            <motion.div
              initial={{ scale: 0, opacity: 1 }}
              animate={{ scale: 1.5, opacity: 0 }}
              exit={{ opacity: 0 }}
              transition={{ duration: 0.6 }}
              style={{
                position: 'absolute', top: '50%', left: '50%',
                transform: 'translate(-50%,-50%)',
                fontSize: '2.5rem', pointerEvents: 'none',
                zIndex: 10,
              }}
            >
              🍺
            </motion.div>
          )}
        </AnimatePresence>
      </Card>
      </AnimatedBorderWrapper>
    </motion.div>
  );
}
