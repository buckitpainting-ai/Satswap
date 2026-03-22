import React, { useState } from 'react';
import {
  Dialog, DialogTitle, DialogContent, DialogActions,
  Box, Button, Typography, TextField, FormControl,
  InputLabel, Select, MenuItem, CircularProgress,
  Alert, Chip, IconButton, Stack, Divider, Tooltip,
} from '@mui/material';
import CloseIcon from '@mui/icons-material/Close';
import AddCircleOutlineIcon from '@mui/icons-material/AddCircleOutline';
import TokenIcon from '@mui/icons-material/Token';
import BoltIcon from '@mui/icons-material/Bolt';
import { alpha } from '@mui/material/styles';
import ccService from '../services/ccService';

// ─── Chain config ──────────────────────────────────────────────────────────
const CHAINS = [
  { id: 'ERC20',  label: 'Ethereum ERC-20', color: '#627EEA', placeholder: '0xA0b86991c6218…' },
  { id: 'SPL',    label: 'Solana SPL',       color: '#9945ff', placeholder: 'EPjFWdd5AufqS…' },
  { id: 'ICP',    label: 'ICP ICRC-1',       color: '#00d4ff', placeholder: 'ryjl3-tyaaa-aaaa…' },
  { id: 'BRC20',  label: 'Bitcoin BRC-20',   color: '#f7931a', placeholder: 'ORDI' },
  { id: 'RUNE',   label: 'Bitcoin Rune',     color: '#ff6b35', placeholder: '840000:3' },
];

// ─── DFinity dashboard logo base ───────────────────────────────────────────
const DASH = 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/ledgers';

// ─── Popular tokens per chain (all verified from live sources March 2026) ─
const POPULAR_TOKENS = {
  ERC20: [
    { tokenId: '0xdAC17F958D2ee523a2206206994597C13D831ec7', symbol: 'USDT',  name: 'Tether USD',        decimals: 6, logoUrl: 'https://tokens.1inch.io/0xdac17f958d2ee523a2206206994597c13d831ec7.png' },
    { tokenId: '0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48', symbol: 'USDC',  name: 'USD Coin',          decimals: 6, logoUrl: 'https://tokens.1inch.io/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48.png' },
    { tokenId: '0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599', symbol: 'WBTC',  name: 'Wrapped Bitcoin',   decimals: 8, logoUrl: 'https://tokens.1inch.io/0x2260fac5e5542a773aa44fbcfedf7c193bc2c599.png' },
  ],

  SPL: [
    { tokenId: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v', symbol: 'USDC',  name: 'USD Coin',     decimals: 6, logoUrl: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v/logo.png' },
    { tokenId: 'Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB', symbol: 'USDT',  name: 'Tether USD',   decimals: 6, logoUrl: 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB/logo.svg' },
    { tokenId: 'JUPyiwrYJFskUPiHa7hkeR8VUtAeFoSYbKedZNsDvCN',  symbol: 'JUP',   name: 'Jupiter',      decimals: 6, logoUrl: 'https://static.jup.ag/jup/icon.png' },
    { tokenId: 'DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263', symbol: 'BONK',  name: 'Bonk',         decimals: 5, logoUrl: 'https://arweave.net/hQiPZOsRZXGXBJd_82PhVdlM_hABBTpVWsXlkEo8g8w?ext=png' },
    { tokenId: 'EKpQGSJtjMFqKZ9KQanSqYXRcF8fBopzLHYxdM65zcjm', symbol: 'WIF',   name: 'dogwifhat',    decimals: 6, logoUrl: '' },
  ],

  ICP: [
    // Chain-Key tokens — ledger canisters verified from DFINITY dashboard March 2026
    { tokenId: 'mxzaz-hqaaa-aaaar-qaada-cai', symbol: 'ckBTC',   name: 'Chain-Key Bitcoin',         decimals: 8,  logoUrl: `${DASH}/mxzaz-hqaaa-aaaar-qaada-cai/icrc_logo_1773797912` },
    { tokenId: 'ss2fx-dyaaa-aaaar-qacoq-cai', symbol: 'ckETH',   name: 'Chain-Key Ethereum',        decimals: 18, logoUrl: `${DASH}/ss2fx-dyaaa-aaaar-qacoq-cai/icrc_logo_1773798011` },
    { tokenId: 'xevnm-gaaaa-aaaar-qafnq-cai', symbol: 'ckUSDC',  name: 'Chain-Key USD Coin',        decimals: 6,  logoUrl: `${DASH}/xevnm-gaaaa-aaaar-qafnq-cai/icrc_logo_1773798031` },
    { tokenId: 'cngnf-vqaaa-aaaar-qag4q-cai', symbol: 'ckUSDT',  name: 'Chain-Key Tether',          decimals: 6,  logoUrl: `${DASH}/cngnf-vqaaa-aaaar-qag4q-cai/icrc_logo_1773798022` },
    { tokenId: 'g4tto-rqaaa-aaaar-qageq-cai', symbol: 'ckLINK',  name: 'Chain-Key Chainlink',       decimals: 18, logoUrl: `${DASH}/g4tto-rqaaa-aaaar-qageq-cai/icrc_logo_1773798031` },
    { tokenId: 'bptq2-faaaa-aaaar-qagxq-cai', symbol: 'ckWBTC',  name: 'Chain-Key Wrapped BTC',     decimals: 8,  logoUrl: `${DASH}/bptq2-faaaa-aaaar-qagxq-cai/icrc_logo_1773798011` },
    { tokenId: 'etik7-oiaaa-aaaar-qagia-cai', symbol: 'ckPEPE',  name: 'Chain-Key PEPE',            decimals: 18, logoUrl: `${DASH}/etik7-oiaaa-aaaar-qagia-cai/icrc_logo_1773798006` },
    { tokenId: 'fxffn-xiaaa-aaaar-qagoa-cai', symbol: 'ckSHIB',  name: 'Chain-Key Shiba Inu',       decimals: 18, logoUrl: `${DASH}/fxffn-xiaaa-aaaar-qagoa-cai/icrc_logo_1773798006` },
    { tokenId: 'efmc5-wyaaa-aaaar-qb3wa-cai', symbol: 'ckDOGE',  name: 'Chain-Key Dogecoin',        decimals: 8,  logoUrl: `${DASH}/efmc5-wyaaa-aaaar-qb3wa-cai/icrc_logo_1773798021` },
    { tokenId: 'ilzky-ayaaa-aaaar-qahha-cai', symbol: 'ckUNI',   name: 'Chain-Key Uniswap',         decimals: 18, logoUrl: `${DASH}/ilzky-ayaaa-aaaar-qahha-cai/icrc_logo_1773798037` },
    // SNS / DAO tokens — ledger canisters verified from DFINITY dashboard March 2026
    { tokenId: '2ouva-viaaa-aaaaq-aaamq-cai', symbol: 'CHAT',    name: 'OpenChat',                  decimals: 8,  logoUrl: 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/snses/3e3x2-xyaaa-aaaaq-aaalq-cai/logo_1750088799' },
    { tokenId: 'lkwrt-vyaaa-aaaaq-aadhq-cai', symbol: 'OGY',     name: 'ORIGYN',                    decimals: 8,  logoUrl: `${DASH}/lkwrt-vyaaa-aaaaq-aadhq-cai/icrc_logo_1773798068` },
    { tokenId: 'vtrom-gqaaa-aaaaq-aabia-cai', symbol: 'BOOM',    name: 'BOOM DAO',                  decimals: 8,  logoUrl: `${DASH}/vtrom-gqaaa-aaaaq-aabia-cai/icrc_logo_1773798045` },
    { tokenId: 'tyyy3-4aaaa-aaaaq-aab7a-cai', symbol: 'GOLDAO',  name: 'Gold DAO',                  decimals: 8,  logoUrl: `${DASH}/tyyy3-4aaaa-aaaaq-aab7a-cai/icrc_logo_1758563281` },
    { tokenId: 'f54if-eqaaa-aaaaq-aacea-cai', symbol: 'NTN',     name: 'Neutrinite',                decimals: 8,  logoUrl: `${DASH}/f54if-eqaaa-aaaaq-aacea-cai/icrc_logo_1773798067` },
    { tokenId: 'jcmow-hyaaa-aaaaq-aadlq-cai', symbol: 'WTN',     name: 'WaterNeuron',               decimals: 8,  logoUrl: `${DASH}/jcmow-hyaaa-aaaaq-aadlq-cai/icrc_logo_1773798076` },
    { tokenId: 'ca6gz-lqaaa-aaaaq-aacwa-cai', symbol: 'ICS',     name: 'ICPSwap Token',             decimals: 8,  logoUrl: `${DASH}/ca6gz-lqaaa-aaaaq-aacwa-cai/icrc_logo_1773798062` },
    { tokenId: 'o7oak-iyaaa-aaaaq-aadzq-cai', symbol: 'KONG',    name: 'KongSwap',                  decimals: 8,  logoUrl: `${DASH}/o7oak-iyaaa-aaaaq-aadzq-cai/icrc_logo_1773798063` },
    { tokenId: 'hvgxa-wqaaa-aaaaq-aacia-cai', symbol: 'SNEED',   name: 'Sneed DAO',                 decimals: 8,  logoUrl: `${DASH}/hvgxa-wqaaa-aaaaq-aacia-cai/icrc_logo_1773798076` },
    { tokenId: 'druyg-tyaaa-aaaaq-aactq-cai', symbol: 'PANDA',   name: 'ICPanda',                   decimals: 8,  logoUrl: `${DASH}/druyg-tyaaa-aaaaq-aactq-cai/icrc_logo_1773798059` },
    { tokenId: 'zfcdd-tqaaa-aaaaq-aaaga-cai', symbol: 'DKP',     name: 'Dragginz Karma Points',     decimals: 8,  logoUrl: `${DASH}/zfcdd-tqaaa-aaaaq-aaaga-cai/icrc_logo_1773798046` },
    { tokenId: 'xsi2v-cyaaa-aaaaq-aabfq-cai', symbol: 'DCD',     name: 'DecideAI',                  decimals: 8,  logoUrl: `${DASH}/xsi2v-cyaaa-aaaaq-aabfq-cai/icrc_logo_1773798047` },
    { tokenId: 'hhaaz-2aaaa-aaaaq-aacla-cai', symbol: 'ICL',     name: 'ICLighthouse DAO',          decimals: 8,  logoUrl: `${DASH}/hhaaz-2aaaa-aaaaq-aacla-cai/icrc_logo_1773798054` },
    { tokenId: 'gemj7-oyaaa-aaaaq-aacnq-cai', symbol: 'ELNA',    name: 'ELNA AI',                   decimals: 8,  logoUrl: `${DASH}/gemj7-oyaaa-aaaaq-aacnq-cai/icrc_logo_1773798054` },
    { tokenId: 'mih44-vaaaa-aaaaq-aaekq-cai', symbol: 'NFIDW',  name: 'NFID Wallet',               decimals: 8,  logoUrl: `${DASH}/mih44-vaaaa-aaaaq-aaekq-cai/icrc_logo_1773798068` },
    { tokenId: 'o4zzi-qaaaa-aaaaq-aaeeq-cai', symbol: 'WELL',    name: 'FomoWell',                  decimals: 8,  logoUrl: `${DASH}/o4zzi-qaaaa-aaaaq-aaeeq-cai/icrc_logo_1773798055` },
    { tokenId: 'kknbx-zyaaa-aaaaq-aae4a-cai', symbol: 'TACO',    name: 'TACO DAO',                  decimals: 8,  logoUrl: `${DASH}/kknbx-zyaaa-aaaaq-aae4a-cai/icrc_logo_1773798077` },
    { tokenId: '73mez-iiaaa-aaaaq-aaasq-cai', symbol: 'KINIC',   name: 'Kinic',                     decimals: 8,  logoUrl: 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/snses/7jkta-eyaaa-aaaaq-aaarq-cai/logo_1750088287' },
  ],

  BRC20: [
    { tokenId: 'ORDI', symbol: 'ORDI', name: 'Ordinals',    decimals: 18, logoUrl: '' },
    { tokenId: 'SATS', symbol: 'SATS', name: 'Satoshis',    decimals: 18, logoUrl: '' },
    { tokenId: 'RATS', symbol: 'RATS', name: 'Rats',        decimals: 18, logoUrl: '' },
    { tokenId: 'MEME', symbol: 'MEME', name: 'Meme',        decimals: 18, logoUrl: '' },
    { tokenId: 'NALS', symbol: 'NALS', name: 'Nals',        decimals: 18, logoUrl: '' },
  ],

  RUNE: [
    // Rune IDs verified from UniSat March 2026
    { tokenId: '1:0',         symbol: '⧉',  name: 'UNCOMMON•GOODS',            decimals: 0, logoUrl: '' },
    { tokenId: '840000:3',    symbol: '🐕', name: 'DOG•GO•TO•THE•MOON',        decimals: 5, logoUrl: '' },
    { tokenId: '840000:1',    symbol: 'ᚠ',  name: 'Z•Z•Z•Z•Z•FEHU•Z•Z•Z•Z•Z', decimals: 0, logoUrl: '' },
    { tokenId: '840000:28',   symbol: '⧈',  name: 'RSIC•GENESIS•RUNE',         decimals: 5, logoUrl: '' },
    { tokenId: '844462:155',  symbol: '🌏', name: 'NIKOLA•TESLA•GOD',          decimals: 0, logoUrl: '' },
    { tokenId: '840785:435',  symbol: '4',  name: 'BITCOIN•SWAP•NET',           decimals: 8, logoUrl: '' },
    { tokenId: '846326:1291', symbol: 'D',  name: 'DIGIBYTE•BITCOIN',           decimals: 0, logoUrl: '' },
    { tokenId: '840035:1060', symbol: 'R',  name: 'RUNI•RUNI•RUNI•RUNI',       decimals: 0, logoUrl: '' },
  ],
};

// ─── Token metadata fetched via ccService (chain fusion canister HTTPS outcalls) ─

// ─── Component ─────────────────────────────────────────────────────────────
export default function AddTokenModal({ open, onClose, onAdded }) {
  const [chain, setChain]         = useState('ERC20');
  const [tokenId, setTokenId]     = useState('');
  const [name, setName]           = useState('');
  const [symbol, setSymbol]       = useState('');
  const [decimals, setDecimals]   = useState('');
  const [logoUrl, setLogoUrl]     = useState('');
  const [fetching, setFetching]   = useState(false);
  const [saving, setSaving]       = useState(false);
  const [preview, setPreview]     = useState(null);
  const [error, setError]         = useState('');
  const [failedLogos, setFailedLogos] = useState(new Set());

  const chainCfg = CHAINS.find(c => c.id === chain);

  function reset() {
    setTokenId(''); setName(''); setSymbol('');
    setDecimals(''); setLogoUrl(''); setPreview(null); setError('');
  }

  function handleChainChange(e) {
    setChain(e.target.value);
    reset();
  }

  async function handleLookup() {
    if (!tokenId.trim()) return;
    setError(''); setFetching(true); setPreview(null);
    try {
      if (chain === 'ERC20') {
        if (!/^0x[0-9a-fA-F]{40}$/.test(tokenId.trim())) {
          setError('Invalid ERC-20 address (must be 0x + 40 hex chars)');
          return;
        }
        const meta = await ccService.getErc20Metadata(tokenId.trim());
        if (!meta.symbol) throw new Error('Contract returned empty symbol — is this an ERC-20?');
        setName(meta.name || '');
        setSymbol(meta.symbol || '');
        setDecimals(String(meta.decimals ?? 18));
        const metaLogo = Array.isArray(meta.logo_url) ? meta.logo_url[0] : (meta.logo_url || meta.logoUrl || '');
        setLogoUrl(metaLogo || `https://tokens.1inch.io/${tokenId.trim().toLowerCase()}.png`);
        setPreview(meta);
      } else if (chain === 'SPL') {
        const meta = await ccService.getSplMetadata(tokenId.trim());
        setName(meta.name || '');
        setSymbol(meta.symbol || '');
        setDecimals(String(meta.decimals ?? 9));
        const metaLogo = Array.isArray(meta.logo_url) ? meta.logo_url[0] : (meta.logo_url || meta.logoUrl || '');
        setLogoUrl(metaLogo || '');
        setPreview(meta);
      } else if (chain === 'RUNE') {
        const meta = await ccService.getRuneMetadata(tokenId.trim());
        setName(meta.name || '');
        setSymbol(meta.symbol || '');
        setDecimals(String(meta.decimals ?? 0));
        setLogoUrl('');
        setPreview(meta);
      } else {
        // For ICP, BRC20: user fills in manually; just advance to the form
        setPreview({ manual: true });
      }
    } catch (e) {
      setError(e.message || 'Lookup failed — fill in details manually');
      setPreview({ manual: true });
    } finally {
      setFetching(false);
    }
  }

  async function handleAdd() {
    if (!symbol.trim() || !name.trim()) {
      setError('Name and Symbol are required');
      return;
    }
    const dec = parseInt(decimals, 10);
    if (isNaN(dec) || dec < 0 || dec > 18) {
      setError('Decimals must be 0–18');
      return;
    }
    setSaving(true); setError('');
    try {
      await ccService.addCustomToken({
        chain,
        tokenId: tokenId.trim(),
        name: name.trim(),
        symbol: symbol.trim(),
        decimals: dec,
        logoUrl: logoUrl.trim(),
      });
      onAdded?.();
      onClose();
      reset();
    } catch (e) {
      setError(e.message || 'Failed to save token');
    } finally {
      setSaving(false);
    }
  }

  function handleClose() {
    reset();
    onClose();
  }

  const showManualFields = preview !== null;
  const canAdd = showManualFields && name && symbol && decimals !== '';

  return (
    <Dialog
      open={open}
      onClose={handleClose}
      maxWidth="sm"
      fullWidth
      PaperProps={{
        sx: {
          background: 'linear-gradient(135deg, #0a1628 0%, #0d1f3c 100%)',
          border: '1px solid #1a2847',
          borderRadius: 3,
        },
      }}
    >
      <DialogTitle sx={{ pb: 1 }}>
        <Stack direction="row" alignItems="center" justifyContent="space-between">
          <Stack direction="row" alignItems="center" gap={1}>
            <AddCircleOutlineIcon sx={{ color: '#00d4ff' }} />
            <Typography variant="h6" fontWeight={700} color="white">
              Add Custom Token
            </Typography>
          </Stack>
          <IconButton onClick={handleClose} size="small" sx={{ color: '#8899aa' }}>
            <CloseIcon />
          </IconButton>
        </Stack>
      </DialogTitle>

      <Divider sx={{ borderColor: '#1a2847' }} />

      <DialogContent sx={{ pt: 2.5 }}>
        <Stack spacing={2.5}>

          {/* Chain selector */}
          <FormControl fullWidth size="small">
            <InputLabel sx={{ color: '#8899aa' }}>Network / Chain</InputLabel>
            <Select
              value={chain}
              label="Network / Chain"
              onChange={handleChainChange}
              sx={selectSx}
            >
              {CHAINS.map(c => (
                <MenuItem key={c.id} value={c.id}>
                  <Stack direction="row" alignItems="center" gap={1}>
                    <Box
                      sx={{
                        width: 10, height: 10, borderRadius: '50%',
                        backgroundColor: c.color, flexShrink: 0,
                      }}
                    />
                    <span>{c.label}</span>
                  </Stack>
                </MenuItem>
              ))}
            </Select>
          </FormControl>

          {/* Popular quick-add tokens */}
          {POPULAR_TOKENS[chain]?.length > 0 && (
            <Box>
              <Stack direction="row" alignItems="center" gap={0.5} mb={1}>
                <BoltIcon sx={{ color: '#f0b429', fontSize: 16 }} />
                <Typography variant="caption" fontWeight={700} color="#8899aa" sx={{ textTransform: 'uppercase', letterSpacing: 1 }}>
                  Popular
                </Typography>
              </Stack>
              <Box sx={{ overflowX: 'auto', pb: 0.5,
                '&::-webkit-scrollbar': { height: 4 },
                '&::-webkit-scrollbar-thumb': { borderRadius: 2, background: '#1a2847' },
              }}>
                <Stack direction="row" gap={1} sx={{ width: 'max-content' }}>
                  {POPULAR_TOKENS[chain].map(tok => (
                    <Tooltip key={tok.tokenId} title={`${tok.name} — click to fill`} placement="top" arrow>
                      <Box
                        onClick={() => {
                          setTokenId(tok.tokenId);
                          setName(tok.name);
                          setSymbol(tok.symbol);
                          setDecimals(String(tok.decimals));
                          setLogoUrl(tok.logoUrl);
                          setPreview({ manual: true });
                          setError('');
                        }}
                        sx={{
                          display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 0.5,
                          p: '8px 10px', borderRadius: 2, minWidth: 64, cursor: 'pointer',
                          border: `1px solid ${alpha(chainCfg?.color ?? '#00d4ff', tokenId === tok.tokenId ? 0.7 : 0.18)}`,
                          background: tokenId === tok.tokenId
                            ? alpha(chainCfg?.color ?? '#00d4ff', 0.15)
                            : alpha('#ffffff', 0.03),
                          transition: 'all 0.15s',
                          '&:hover': {
                            border: `1px solid ${alpha(chainCfg?.color ?? '#00d4ff', 0.55)}`,
                            background: alpha(chainCfg?.color ?? '#00d4ff', 0.08),
                          },
                        }}
                      >
                        {tok.logoUrl && !failedLogos.has(tok.tokenId) ? (
                          <Box
                            component="img"
                            src={tok.logoUrl}
                            alt={tok.symbol}
                            onError={() => setFailedLogos(prev => new Set([...prev, tok.tokenId]))}
                            sx={{ width: 28, height: 28, borderRadius: '50%', objectFit: 'cover', flexShrink: 0 }}
                          />
                        ) : (
                          <Box sx={{
                            width: 28, height: 28, borderRadius: '50%', flexShrink: 0,
                            display: 'flex', alignItems: 'center', justifyContent: 'center',
                            background: alpha(chainCfg?.color ?? '#00d4ff', 0.22),
                            fontSize: 11, fontWeight: 800,
                            color: chainCfg?.color ?? '#00d4ff',
                          }}>
                            {tok.symbol.replace(/[^A-Z0-9•⧉ᚠ⧈🐕🌏]/gi, '').slice(0, 2).toUpperCase() || tok.symbol.slice(0, 1)}
                          </Box>
                        )}
                        <Typography variant="caption" color="white" fontWeight={700} noWrap sx={{ maxWidth: 60, fontSize: '0.65rem' }}>
                          {tok.symbol}
                        </Typography>
                      </Box>
                    </Tooltip>
                  ))}
                </Stack>
              </Box>
            </Box>
          )}

          {/* Token ID input + Lookup */}
          <Stack direction="row" gap={1} alignItems="flex-start">
            <TextField
              fullWidth
              size="small"
              label={chain === 'ERC20' ? 'Contract Address' : chain === 'SPL' ? 'Mint Address' : chain === 'ICP' ? 'Canister ID' : chain === 'BRC20' ? 'Ticker' : 'Rune ID (block:tx)'}
              placeholder={chainCfg?.placeholder}
              value={tokenId}
              onChange={e => { setTokenId(e.target.value); setPreview(null); setError(''); }}
              sx={textFieldSx}
            />
            <Button
              variant="outlined"
              onClick={handleLookup}
              disabled={!tokenId.trim() || fetching}
              sx={{
                borderColor: '#1a2847',
                color: '#00d4ff',
                whiteSpace: 'nowrap',
                minWidth: 90,
                height: 40,
                '&:hover': { borderColor: '#00d4ff', background: alpha('#00d4ff', 0.08) },
              }}
            >
              {fetching ? <CircularProgress size={16} sx={{ color: '#00d4ff' }} /> : 'Look up'}
            </Button>
          </Stack>

          {/* ERC-20 auto-filled preview chip */}
          {preview && !preview.manual && (
            <Box
              sx={{
                p: 1.5,
                borderRadius: 2,
                background: alpha('#00d4ff', 0.06),
                border: `1px solid ${alpha('#00d4ff', 0.2)}`,
              }}
            >
              <Stack direction="row" alignItems="center" gap={1} flexWrap="wrap">
                {logoUrl && (
                  <Box
                    component="img"
                    src={logoUrl}
                    alt={symbol}
                    sx={{ width: 28, height: 28, borderRadius: '50%', objectFit: 'cover' }}
                    onError={e => { e.target.style.display = 'none'; }}
                  />
                )}
                <Typography color="white" fontWeight={600}>{name}</Typography>
                <Chip label={symbol} size="small" sx={{ bgcolor: alpha(chainCfg?.color ?? '#00d4ff', 0.15), color: chainCfg?.color, fontWeight: 700 }} />
                <Chip label={`${decimals} decimals`} size="small" variant="outlined" sx={{ borderColor: '#1a2847', color: '#8899aa' }} />
              </Stack>
            </Box>
          )}

          {/* Manual fields (shown for non-ERC20 or failed lookups) */}
          {showManualFields && (
            <Stack spacing={2}>
              <Stack direction="row" gap={2}>
                <TextField
                  fullWidth size="small" label="Token Name"
                  value={name} onChange={e => setName(e.target.value)}
                  sx={textFieldSx}
                />
                <TextField
                  fullWidth size="small" label="Symbol"
                  value={symbol} onChange={e => setSymbol(e.target.value.toUpperCase())}
                  sx={textFieldSx}
                  inputProps={{ maxLength: 12 }}
                />
              </Stack>
              <Stack direction="row" gap={2}>
                <TextField
                  fullWidth size="small" label="Decimals"
                  type="number" value={decimals}
                  onChange={e => setDecimals(e.target.value)}
                  sx={textFieldSx}
                  inputProps={{ min: 0, max: 18 }}
                />
                <TextField
                  fullWidth size="small" label="Logo URL (optional)"
                  value={logoUrl} onChange={e => setLogoUrl(e.target.value)}
                  sx={textFieldSx}
                />
              </Stack>
            </Stack>
          )}

          {!showManualFields && !fetching && (
            <Typography variant="body2" color="#556677" sx={{ textAlign: 'center', py: 1 }}>
              {chain === 'ERC20'
                ? 'Enter a contract address and click Look up to auto-fill token details.'
                : 'Enter the token identifier and click Look up to continue.'}
            </Typography>
          )}

          {error && <Alert severity="error" sx={alertSx}>{error}</Alert>}

        </Stack>
      </DialogContent>

      <DialogActions sx={{ px: 3, pb: 3, pt: 1 }}>
        <Button onClick={handleClose} sx={{ color: '#8899aa' }}>Cancel</Button>
        <Button
          variant="contained"
          onClick={handleAdd}
          disabled={!canAdd || saving}
          startIcon={saving ? <CircularProgress size={14} color="inherit" /> : <TokenIcon />}
          sx={{
            background: `linear-gradient(135deg, ${chainCfg?.color ?? '#00d4ff'} 0%, ${alpha(chainCfg?.color ?? '#00d4ff', 0.7)} 100%)`,
            color: '#000',
            fontWeight: 700,
            '&:hover': { opacity: 0.9 },
            '&:disabled': { opacity: 0.4 },
          }}
        >
          {saving ? 'Saving…' : 'Add Token'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

// ─── Shared styles ──────────────────────────────────────────────────────────
const textFieldSx = {
  '& .MuiOutlinedInput-root': {
    color: 'white',
    '& fieldset': { borderColor: '#1a2847' },
    '&:hover fieldset': { borderColor: '#2a3a57' },
    '&.Mui-focused fieldset': { borderColor: '#00d4ff' },
  },
  '& .MuiInputLabel-root': { color: '#8899aa' },
  '& .MuiInputLabel-root.Mui-focused': { color: '#00d4ff' },
};

const selectSx = {
  color: 'white',
  '& .MuiOutlinedInput-notchedOutline': { borderColor: '#1a2847' },
  '&:hover .MuiOutlinedInput-notchedOutline': { borderColor: '#2a3a57' },
  '&.Mui-focused .MuiOutlinedInput-notchedOutline': { borderColor: '#00d4ff' },
  '& .MuiSvgIcon-root': { color: '#8899aa' },
};

const alertSx = {
  background: alpha('#ff4444', 0.1),
  border: '1px solid',
  borderColor: alpha('#ff4444', 0.3),
  color: '#ff8888',
  '& .MuiAlert-icon': { color: '#ff4444' },
};
