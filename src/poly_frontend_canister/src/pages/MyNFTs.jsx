import React, { useEffect, useState } from 'react';
import {
  Box, Grid, Card, CardMedia, CardContent, CardActions,
  Typography, Button, Chip, CircularProgress, Alert,
  Dialog, DialogTitle, DialogContent, DialogActions,
  TextField, InputAdornment, MenuItem, Select,
  FormControl, InputLabel, Skeleton, Divider,
} from '@mui/material';
import { AddCircleOutline, Sell, Info } from '@mui/icons-material';
import { Principal } from '@dfinity/principal';
import ccService from '../../services/canisterCreationsService';

const CURRENCIES = ['ICP', 'ckBTC', 'ckETH', 'ckUSDC'];
const NFT_STANDARDS = ['ICRC7','Ordinal','Rune','BRC20','BRC20V2','Alkane','Atomical','Stamp','SolanaSPL','ERC721','ERC1155','Executable','PolyArt'];

function NFTCard({ tokenId, metadata, onList }) {
  const name  = metadata?.find(([k]) => k === 'icrc7:name')?.[1]?.Text  ?? `NFT #${tokenId}`;
  const image = metadata?.find(([k]) => k === 'icrc7:image')?.[1]?.Text ?? '/images/cc-mascots/bull2.jpg';

  return (
    <Card sx={{ borderRadius: 2, height: '100%', display: 'flex', flexDirection: 'column' }}>
      <CardMedia
        component="img"
        height="180"
        image={image}
        alt={name}
        onError={e => { e.target.src = '/images/cc-mascots/bull2.jpg'; }}
        sx={{ objectFit: 'cover' }}
      />
      <CardContent sx={{ flexGrow: 1 }}>
        <Typography variant="subtitle1" fontWeight={700}>{name}</Typography>
        <Typography variant="caption" color="text.secondary">Token #{tokenId}</Typography>
      </CardContent>
      <CardActions sx={{ p: 2, pt: 0 }}>
        <Button fullWidth variant="outlined" startIcon={<Sell />} onClick={() => onList(tokenId)}>
          List for Sale
        </Button>
      </CardActions>
    </Card>
  );
}

function ListDialog({ open, tokenId, onClose, onConfirm }) {
  const [price, setPrice]     = useState('');
  const [currency, setCur]    = useState('ICP');
  const [standard, setStd]    = useState('ICRC7');
  const [kind, setKind]       = useState('Fixed');
  const [hours, setHours]     = useState('');

  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth>
      <DialogTitle>List NFT #{tokenId}</DialogTitle>
      <DialogContent sx={{ display: 'flex', flexDirection: 'column', gap: 2, pt: 2 }}>
        <FormControl fullWidth size="small">
          <InputLabel>NFT Standard</InputLabel>
          <Select value={standard} label="NFT Standard" onChange={e => setStd(e.target.value)}>
            {NFT_STANDARDS.map(s => <MenuItem key={s} value={s}>{ccService.stdLabel(s)}</MenuItem>)}
          </Select>
        </FormControl>
        <FormControl fullWidth size="small">
          <InputLabel>Sale type</InputLabel>
          <Select value={kind} label="Sale type" onChange={e => setKind(e.target.value)}>
            <MenuItem value="Fixed">Fixed Price</MenuItem>
            <MenuItem value="Auction">Auction</MenuItem>
          </Select>
        </FormControl>
        <TextField
          label="Price"
          type="number"
          fullWidth size="small"
          value={price}
          onChange={e => setPrice(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{currency}</InputAdornment> }}
        />
        <FormControl fullWidth size="small">
          <InputLabel>Currency</InputLabel>
          <Select value={currency} label="Currency" onChange={e => setCur(e.target.value)}>
            {CURRENCIES.map(c => <MenuItem key={c} value={c}>{c}</MenuItem>)}
          </Select>
        </FormControl>
        {kind === 'Auction' && (
          <TextField
            label="Duration (hours)"
            type="number"
            fullWidth size="small"
            value={hours}
            onChange={e => setHours(e.target.value)}
          />
        )}
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose}>Cancel</Button>
        <Button
          variant="contained"
          disabled={!price}
          onClick={() => onConfirm({ price, currency, kind, hours, standard })}
        >
          List
        </Button>
      </DialogActions>
    </Dialog>
  );
}

export default function MyNFTsPage() {
  const [tokens, setTokens]         = useState([]);
  const [metadata, setMeta]         = useState({});
  const [loading, setLoading]       = useState(false);
  const [error, setError]           = useState('');
  const [txMsg, setTxMsg]           = useState('');
  const [principal, setPrincipal]   = useState('');
  const [listTarget, setListTarget] = useState(null);

  const loadNFTs = async () => {
    if (!principal) return;
    setLoading(true);
    setError('');
    try {
      // Validate principal first
      Principal.fromText(principal);
      const ids = await ccService.getTokensByOwner(principal);
      setTokens(ids.map(Number));
      if (ids.length > 0) {
        const metas = await ccService.getTokenMetadata(ids);
        const map = {};
        ids.forEach((id, i) => { map[Number(id)] = metas[i] ?? null; });
        setMeta(map);
      }
    } catch (e) {
      setError(e.message);
    } finally {
      setLoading(false);
    }
  };

  const handleList = async ({ price, currency, kind, hours, standard }) => {
    const tokenId = listTarget;
    setListTarget(null);
    const e8s = Math.round(parseFloat(price) * 1e8);
    const expiresAtNs = hours
      ? Date.now() * 1_000_000 + Math.round(parseFloat(hours) * 3_600_000_000_000)
      : null;
    const collId = ccService.canisterIds().collection;
    try {
      const res = await ccService.listNFT(
        standard,          // nftStandard
        collId,            // collectionId
        String(tokenId),   // tokenId (Text in canister)
        e8s,               // price in e8s
        currency,
        250,               // default 2.5% royalty
        expiresAtNs,
      );
      if (res?.ok !== undefined || res?.Ok !== undefined) {
        setTxMsg('✅ NFT listed successfully!');
      } else {
        setError('Listing failed: ' + JSON.stringify(res?.err ?? res?.Err ?? res));
      }
    } catch (e) {
      setError(e.message);
    }
  };

  return (
    <Box>
      <Typography variant="h4" fontWeight={800} sx={{ mb: 3 }}>My NFTs</Typography>

      {/* Principal input */}
      <Box sx={{ display: 'flex', gap: 2, mb: 3, alignItems: 'center', flexWrap: 'wrap' }}>
        <TextField
          label="Your Principal ID"
          size="small"
          value={principal}
          onChange={e => setPrincipal(e.target.value)}
          sx={{ minWidth: 340 }}
          placeholder="xxxxx-xxxxx-xxxxx-xxxxx-xxx"
        />
        <Button variant="contained" onClick={loadNFTs} disabled={!principal || loading}>
          {loading ? <CircularProgress size={18} /> : 'Load My NFTs'}
        </Button>
      </Box>

      {error  && <Alert severity="error"   sx={{ mb: 2 }} onClose={() => setError('')}>{error}</Alert>}
      {txMsg  && <Alert severity="success" sx={{ mb: 2 }} onClose={() => setTxMsg('')}>{txMsg}</Alert>}

      {loading ? (
        <Grid container spacing={3}>
          {[...Array(4)].map((_, i) => (
            <Grid item xs={12} sm={6} md={4} key={i}>
              <Skeleton variant="rectangular" height={260} sx={{ borderRadius: 2 }} />
            </Grid>
          ))}
        </Grid>
      ) : tokens.length === 0 && principal ? (
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Typography color="text.secondary">No NFTs found for this principal.</Typography>
        </Box>
      ) : (
        <Grid container spacing={3}>
          {tokens.map(id => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={id}>
              <NFTCard
                tokenId={id}
                metadata={metadata[id]}
                onList={setListTarget}
              />
            </Grid>
          ))}
        </Grid>
      )}

      <ListDialog
        open={listTarget !== null}
        tokenId={listTarget}
        onClose={() => setListTarget(null)}
        onConfirm={handleList}
      />
    </Box>
  );
}
