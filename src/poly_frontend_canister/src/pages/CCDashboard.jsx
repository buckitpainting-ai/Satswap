import React, { useEffect, useState } from 'react';
import {
  Box, Grid, Card, CardContent, Typography, Chip,
  LinearProgress, CircularProgress, Alert, Divider,
  Table, TableBody, TableCell, TableHead, TableRow, Paper,
} from '@mui/material';
import {
  Collections, Token, ShoppingCart, TrendingUp,
} from '@mui/icons-material';
import ccService from '../../services/canisterCreationsService';

function StatCard({ icon, label, value, color = 'primary.main' }) {
  return (
    <Card sx={{ borderRadius: 2, p: 1 }}>
      <CardContent sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
        <Box sx={{ color, fontSize: 40 }}>{icon}</Box>
        <Box>
          <Typography variant="body2" color="text.secondary">{label}</Typography>
          <Typography variant="h5" fontWeight={800}>{value ?? '—'}</Typography>
        </Box>
      </CardContent>
    </Card>
  );
}

export default function CCDashboard() {
  const [collection, setCollection] = useState(null);
  const [listings, setListings]     = useState([]);
  const [loading, setLoading]       = useState(true);
  const [error, setError]           = useState('');

  useEffect(() => {
    (async () => {
      try {
        const [col, lst] = await Promise.all([
          ccService.getCollectionInfo(),
          ccService.getListings(0, 5),
        ]);
        setCollection(col);
        setListings(lst);
      } catch (e) {
        setError(e.message);
      } finally {
        setLoading(false);
      }
    })();
  }, []);

  const ids = ccService.canisterIds();

  if (loading) return <Box sx={{ pt: 4 }}><LinearProgress /></Box>;

  return (
    <Box>
      <Typography variant="h4" fontWeight={800} sx={{ mb: 1 }}>
        Canister Creations
      </Typography>
      <Typography variant="body1" color="text.secondary" sx={{ mb: 3 }}>
        ICP-native NFT marketplace — ICRC-7 collections, Bitcoin-standard indexing, ICRC-2 payments.
      </Typography>

      {error && <Alert severity="warning" sx={{ mb: 2 }}>{error}</Alert>}

      {/* Stats */}
      <Grid container spacing={3} sx={{ mb: 4 }}>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard icon={<Collections />} label="Collection" value={collection?.name ?? '…'} color="primary.main" />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard icon={<Token />} label="Total NFTs Minted" value={collection?.supply?.toLocaleString() ?? '…'} color="secondary.main" />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard icon={<ShoppingCart />} label="Active Listings" value={listings.length} color="success.main" />
        </Grid>
        <Grid item xs={12} sm={6} md={3}>
          <StatCard icon={<TrendingUp />} label="Symbol" value={collection?.symbol ?? '…'} color="warning.main" />
        </Grid>
      </Grid>

      {/* Recent listings */}
      <Typography variant="h6" fontWeight={700} sx={{ mb: 2 }}>Recent Listings</Typography>
      {listings.length === 0 ? (
        <Typography color="text.secondary" sx={{ mb: 4 }}>No listings yet — be the first to list!</Typography>
      ) : (
        <Paper sx={{ mb: 4, borderRadius: 2, overflow: 'hidden' }}>
          <Table size="small">
            <TableHead>
              <TableRow>
                <TableCell>ID</TableCell>
                <TableCell>Token</TableCell>
                <TableCell>Type</TableCell>
                <TableCell>Price</TableCell>
                <TableCell>Currency</TableCell>
                <TableCell>Status</TableCell>
              </TableRow>
            </TableHead>
            <TableBody>
              {listings.map(l => (
                <TableRow key={String(l.id)} hover>
                  <TableCell>{String(l.id)}</TableCell>
                  <TableCell>#{String(l.tokenId)}</TableCell>
                  <TableCell>
                    <Chip label={l.stdLabel ?? l.nftStandard} size="small"
                      color={l.nftStandard === 'Ordinal' ? 'warning' : l.nftStandard === 'ICRC7' ? 'success' : 'info'} />
                  </TableCell>
                  <TableCell>{ccService.formatPrice(l.price)}</TableCell>
                  <TableCell>{l.currency}</TableCell>
                  <TableCell>{l.status}</TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </Paper>
      )}

      {/* Canister addresses */}
      <Typography variant="h6" fontWeight={700} sx={{ mb: 2 }}>Deployed Canisters</Typography>
      <Paper sx={{ borderRadius: 2, overflow: 'hidden' }}>
        <Table size="small">
          <TableHead>
            <TableRow>
              <TableCell>Canister</TableCell>
              <TableCell>ID</TableCell>
              <TableCell>Network</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {Object.entries(ids).map(([name, id]) => (
              <TableRow key={name} hover>
                <TableCell sx={{ fontWeight: 500 }}>{name}</TableCell>
                <TableCell>
                  <Typography variant="caption" fontFamily="monospace">
                    <a href={`https://dashboard.internetcomputer.org/canister/${id}`} target="_blank" rel="noreferrer">
                      {id}
                    </a>
                  </Typography>
                </TableCell>
                <TableCell><Chip label="IC Mainnet" size="small" color="primary" /></TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </Paper>
    </Box>
  );
}
