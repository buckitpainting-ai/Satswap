import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import {
  Container, Box, Typography, Grid, Skeleton, Paper,
  Chip, Button,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import NFTCard from '../components/NFTCard';
import ChainBadge from '../components/ChainBadge';
import { ccService, resolveNftImage } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';

export default function CollectionDetail() {
  const { collectionId } = useParams();
  const navigate         = useNavigate();
  const { isConnected }  = useWallet();
  const [info, setInfo]  = useState(null);
  const [listings, setListings] = useState([]);
  const [loading, setLoading]   = useState(true);

  useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const [colInfo, all] = await Promise.all([
          ccService.getCollectionInfo(),
          ccService.getListings(0, 50),
        ]);
        setInfo(colInfo);
        // Filter by collection id if provided and not the primary collection
        const filtered = collectionId && collectionId !== colInfo.symbol
          ? all.filter(l => l.collectionId === collectionId)
          : all;

        // Enrich Ordinal images
        filtered.forEach(l => {
          if (l.nftStandard === 'Ordinal' && !l.imageUrl) l.imageUrl = `https://ord.io/content/${l.tokenId}`;
        });

        // Enrich ICRC-7 / ICP-native NFTs with on-chain metadata
        const icpListings = filtered.filter(l =>
          ['ICRC7', 'Executable', 'PolyArt'].includes(l.nftStandard) && !l.imageUrl
        );
        if (icpListings.length > 0) {
          try {
            const tokenIds = icpListings.map(l => Number(l.tokenId));
            const metaArr  = await ccService.getTokenMetadata(tokenIds);
            tokenIds.forEach((id, i) => {
              const entries = metaArr[i]?.[0] ?? [];
              const get = key => entries.find(([k]) => k === key)?.[1];
              const imgVal  = get('icrc7:image');
              const nameVal = get('icrc7:name');
              const rawImg  = imgVal?.Text ?? imgVal?.text;
              const rawName = nameVal?.Text ?? nameVal?.text;
              const listing = icpListings[i];
              if (rawImg)  listing.imageUrl = resolveNftImage(rawImg);
              if (rawName) listing.name     = rawName;
            });
          } catch (_) {}
        }

        setListings(filtered);
      } catch (_) {}
      setLoading(false);
    })();
  }, [collectionId]);

  const floorListing = listings.filter(l => l.status === 'Active').sort((a, b) => a.price - b.price)[0];
  const totalVolume   = listings.filter(l => l.status === 'Sold').reduce((s, l) => s + l.price, 0);

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      <Button onClick={() => navigate(-1)} color="inherit" sx={{ mb: 2, color: 'text.secondary' }}>
        ← Back
      </Button>

      {/* Collection hero */}
      <Paper
        sx={{
          background: `linear-gradient(135deg, ${alpha('#00d4ff', 0.06)} 0%, ${alpha('#f7931a', 0.04)} 100%)`,
          border: '1px solid #1a2847',
          borderRadius: 3,
          p: { xs: 3, md: 5 },
          mb: 4,
        }}
      >
        {loading ? (
          <Box display="flex" gap={3} alignItems="center">
            <Skeleton variant="circular" width={80} height={80} />
            <Box flex={1}><Skeleton width="40%" height={36} /><Skeleton width="20%" height={24} /></Box>
          </Box>
        ) : (
          <motion.div initial={{ opacity: 0, y: 16 }} animate={{ opacity: 1, y: 0 }}>
            <Box display="flex" gap={3} alignItems="center" flexWrap="wrap">
              <Box
                sx={{
                  width: 80, height: 80, borderRadius: '50%',
                  background: alpha('#00d4ff', 0.12),
                  border: '2px solid #00d4ff',
                  display: 'flex', alignItems: 'center',
                  justifyContent: 'center', fontSize: '2rem', flexShrink: 0,
                }}
              >
                ⬡
              </Box>
              <Box flex={1}>
                <Typography variant="h4" fontWeight={800} gutterBottom>
                  {info?.name ?? collectionId}
                </Typography>
                <Box display="flex" gap={1} flexWrap="wrap">
                  {info?.symbol && <Chip label={info.symbol} size="small" sx={{ color: '#00d4ff', borderColor: alpha('#00d4ff', 0.3) }} variant="outlined" />}
                  <ChainBadge standard="ICRC7" />
                </Box>
              </Box>

              {/* Stats */}
              <Box display="flex" gap={3} flexWrap="wrap">
                {[
                  { label: 'Total NFTs',    value: info?.supply?.toLocaleString() ?? '—' },
                  { label: 'Active',        value: listings.filter(l => l.status === 'Active').length },
                  { label: 'Floor',         value: floorListing ? ccService.formatPrice(floorListing.price) + ' ICP' : '—' },
                  { label: 'Total Volume',  value: ccService.formatPrice(totalVolume) + ' ICP' },
                ].map(s => (
                  <Box key={s.label} textAlign="center">
                    <Typography variant="h6" fontWeight={700}>{s.value}</Typography>
                    <Typography variant="caption" color="text.secondary">{s.label}</Typography>
                  </Box>
                ))}
              </Box>
            </Box>
          </motion.div>
        )}
      </Paper>

      {/* NFT grid */}
      <Typography variant="h5" fontWeight={700} mb={3}>
        {listings.length} NFT{listings.length !== 1 ? 's' : ''}
      </Typography>

      {loading ? (
        <Grid container spacing={2}>
          {Array.from({ length: 8 }).map((_, i) => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
              <Skeleton variant="rectangular" height={320} sx={{ borderRadius: 3 }} />
            </Grid>
          ))}
        </Grid>
      ) : listings.length === 0 ? (
        <Box py={6} textAlign="center">
          <Typography color="text.secondary">No NFTs found in this collection.</Typography>
        </Box>
      ) : (
        <Grid container spacing={2}>
          {listings.map(listing => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={listing.id}>
              <NFTCard listing={listing} />
            </Grid>
          ))}
        </Grid>
      )}
    </Container>
  );
}
