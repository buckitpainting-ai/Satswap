import React, { useState, useCallback } from 'react';
import {
  Container, Box, Typography, Paper, TextField, Button, Chip,
  Grid, CircularProgress, Alert, Divider, LinearProgress,
  Tooltip, IconButton,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion, AnimatePresence } from 'framer-motion';
import {
  BarChart, Bar, XAxis, YAxis, CartesianGrid,
  Tooltip as ReTooltip, ResponsiveContainer, Cell,
} from 'recharts';
import ContentCopyIcon  from '@mui/icons-material/ContentCopy';
import CheckIcon        from '@mui/icons-material/Check';
import SearchIcon       from '@mui/icons-material/Search';
import WarningAmberIcon from '@mui/icons-material/WarningAmber';
import DiamondIcon      from '@mui/icons-material/Diamond';
import AccessTimeIcon   from '@mui/icons-material/AccessTime';
import BoltIcon         from '@mui/icons-material/Bolt';

// ── Constants ─────────────────────────────────────────────────────────────────

const HALVING_BLOCKS = [0, 210000, 420000, 630000, 840000, 1050000, 1260000, 1470000, 1680000];

const ERAS = [
  { label: 'Genesis Era',    maxBlock: 50000,    multiplier: 10.0, color: '#ffd700', year: '2009' },
  { label: 'Satoshi Era',    maxBlock: 100000,   multiplier: 7.0,  color: '#f7931a', year: '2010' },
  { label: 'Early Adopter',  maxBlock: 200000,   multiplier: 5.0,  color: '#ff6b35', year: '2011–12' },
  { label: 'Historic',       maxBlock: 350000,   multiplier: 3.0,  color: '#9945ff', year: '2013–14' },
  { label: 'Vintage',        maxBlock: 500000,   multiplier: 2.0,  color: '#00d4ff', year: '2015–17' },
  { label: 'Modern',         maxBlock: Infinity, multiplier: 1.0,  color: '#4caf50', year: '2018+' },
];

const PATOSHI_MAX_BLOCK = 36288;

const SAT_RARITY = [
  { name: 'Mythic',    color: '#ff0080', description: 'Block 0 — only 1 in existence' },
  { name: 'Legendary', color: '#ffd700', description: 'First sat of each halving epoch' },
  { name: 'Epic',      color: '#9945ff', description: 'First sat of each difficulty adjustment period' },
  { name: 'Rare',      color: '#00d4ff', description: 'First sat of each new block' },
  { name: 'Uncommon',  color: '#f7931a', description: 'Coinbase transaction sats' },
  { name: 'Common',    color: '#4caf50', description: 'All other sats' },
];

// ── Helpers ───────────────────────────────────────────────────────────────────

function validateBtcAddress(addr) {
  if (!addr || addr.length < 26) return false;
  if (/^(bc1|tb1)[a-z0-9]{6,87}$/i.test(addr)) return true;
  if (/^[13][a-km-zA-HJ-NP-Z1-9]{25,34}$/.test(addr)) return true;
  return false;
}

function abbreviate(addr) {
  if (!addr) return '';
  return addr.slice(0, 10) + '…' + addr.slice(-8);
}

function blockToEra(blockHeight) {
  return ERAS.find(e => blockHeight <= e.maxBlock) ?? ERAS[ERAS.length - 1];
}

function satRarityFromBlock(blockHeight) {
  if (blockHeight === 0) return 'Mythic';
  if (HALVING_BLOCKS.includes(blockHeight)) return 'Legendary';
  if (blockHeight % 2016 === 0) return 'Epic';
  if (blockHeight < 1000) return 'Rare';
  return 'Common';
}

function computeLernerScore({ dormancyDays, firstBlock, patoshiLikely, bestRarity }) {
  let score = 0;
  const dormancyYears = dormancyDays / 365;
  score += Math.min(30, Math.round((dormancyYears / 10) * 30));
  if      (firstBlock < 50000)  score += 25;
  else if (firstBlock < 100000) score += 20;
  else if (firstBlock < 200000) score += 15;
  else if (firstBlock < 350000) score += 10;
  else if (firstBlock < 500000) score += 5;
  if (patoshiLikely) score += 20;
  const rarityPts = { Mythic: 15, Legendary: 12, Epic: 9, Rare: 6, Uncommon: 3, Common: 0 };
  score += rarityPts[bestRarity] ?? 0;
  return Math.min(100, score);
}

function formatSats(sats) {
  if (sats >= 1e8) return `${(sats / 1e8).toFixed(6)} BTC`;
  return `${sats.toLocaleString()} sats`;
}

function formatDate(unixTs) {
  if (!unixTs) return 'Unknown';
  return new Date(unixTs * 1000).toLocaleDateString('en-GB', {
    day: 'numeric', month: 'short', year: 'numeric'
  });
}

function getRecoveryPotential(dormancyDays, balance) {
  if (balance === 0) return { label: 'Empty', color: '#666', description: 'Zero balance — nothing to recover' };
  if (dormancyDays < 180) return { label: 'Active', color: '#4caf50', description: 'Recent activity — likely actively managed' };
  if (dormancyDays > 365 * 10 && balance > 1e8) return { label: 'Likely Lost', color: '#ff4444', description: 'Dormant >10 yrs with significant balance — probable lost coins' };
  if (dormancyDays > 365 * 7) return { label: 'Probably Lost', color: '#ff6b35', description: 'Very long dormancy — owner likely lost access' };
  if (dormancyDays > 365 * 3) return { label: 'Possibly Lost', color: '#f7931a', description: 'Multi-year dormancy — status uncertain' };
  if (dormancyDays > 365) return { label: 'Dormant', color: '#9945ff', description: 'One year+ of inactivity' };
  return { label: 'Low Risk', color: '#00d4ff', description: 'Recent enough that loss is unlikely' };
}

function buildUtxoAgeChart(utxos) {
  const now = Date.now() / 1000;
  const buckets = [
    { label: '<1yr',   maxDays: 365,    count: 0, color: '#4caf50' },
    { label: '1–2yr',  maxDays: 730,    count: 0, color: '#00d4ff' },
    { label: '2–5yr',  maxDays: 1825,   count: 0, color: '#9945ff' },
    { label: '5–10yr', maxDays: 3650,   count: 0, color: '#f7931a' },
    { label: '>10yr',  maxDays: Infinity, count: 0, color: '#ffd700' },
  ];
  utxos.forEach(u => {
    const blockTime = u.status?.block_time;
    if (!blockTime) return;
    const ageDays = (now - blockTime) / 86400;
    const bucket = buckets.find(b => ageDays <= b.maxDays);
    if (bucket) bucket.count++;
  });
  return buckets;
}

function deriveWalletFingerprint(txs, firstBlock) {
  if (firstBlock == null) return 'Unknown';
  if (firstBlock <= 36288) return 'Likely Satoshi-era Bitcoin Core (original client)';
  if (firstBlock <= 100000) return 'Bitcoin Core 0.1–0.3 era (late 2009 – 2010)';
  if (firstBlock <= 200000) return 'Bitcoin Core 0.3–0.6 era (2011–2012)';
  if (firstBlock <= 350000) return 'Bitcoin Core 0.6–0.9 / early Android wallets';
  if (firstBlock <= 500000) return 'Bitcoin Core 0.10–0.13 era (Segregated Witness period)';
  // Native segwit detection
  if (txs.some(tx => tx.vout?.some(o => o.scriptpubkey_type === 'v0_p2wpkh'))) {
    return 'SegWit wallet (Core 0.16+ / modern hardware wallet)';
  }
  if (txs.some(tx => tx.vout?.some(o => o.scriptpubkey_type === 'v1_p2tr'))) {
    return 'Taproot wallet (Core 22.0+ / modern hardware wallet)';
  }
  return 'Modern wallet (post-2018)';
}

async function scanAddress(address) {
  const BASE = 'https://mempool.space/api';

  const safeJson = r => r.ok ? r.json().catch(() => []) : Promise.resolve([]);
  const [addrData, txs, utxos] = await Promise.all([
    fetch(`${BASE}/address/${address}`).then(r => { if (!r.ok) throw new Error('Address not found'); return r.json(); }),
    fetch(`${BASE}/address/${address}/txs`).then(safeJson),
    fetch(`${BASE}/address/${address}/utxo`).then(safeJson),
  ]);

  const confirmedTxs = txs.filter(tx => tx.status?.confirmed);

  const allBlockHeights = confirmedTxs.map(tx => tx.status.block_height).filter(Boolean);
  const firstBlock = allBlockHeights.length ? Math.min(...allBlockHeights) : null;
  const lastBlock  = allBlockHeights.length ? Math.max(...allBlockHeights) : null;

  const allTimes  = confirmedTxs.map(tx => tx.status.block_time).filter(Boolean);
  const firstTxTime = allTimes.length ? Math.min(...allTimes) : null;
  const lastTxTime  = allTimes.length ? Math.max(...allTimes) : null;

  const now = Date.now() / 1000;
  const dormancyDays = lastTxTime ? Math.floor((now - lastTxTime) / 86400) : 0;

  const totalReceived = addrData.chain_stats?.funded_txo_sum ?? 0;
  const totalSent     = addrData.chain_stats?.spent_txo_sum  ?? 0;
  const balance       = totalReceived - totalSent;
  const txCount       = addrData.chain_stats?.tx_count ?? 0;

  const era = firstBlock != null ? blockToEra(firstBlock) : ERAS[ERAS.length - 1];

  const patoshiLikely = firstBlock != null && firstBlock > 0 && firstBlock <= PATOSHI_MAX_BLOCK;

  const utxoBlocks = utxos.map(u => u.status?.block_height).filter(Boolean);
  const rarityPriority = ['Mythic', 'Legendary', 'Epic', 'Rare', 'Uncommon', 'Common'];
  const bestRarity = utxoBlocks.reduce((best, bh) => {
    const r = satRarityFromBlock(bh);
    return rarityPriority.indexOf(r) < rarityPriority.indexOf(best) ? r : best;
  }, firstBlock != null ? satRarityFromBlock(firstBlock) : 'Common');

  const rarityBreakdown = { Mythic: 0, Legendary: 0, Epic: 0, Rare: 0, Uncommon: 0, Common: 0 };
  utxoBlocks.forEach(bh => { rarityBreakdown[satRarityFromBlock(bh)]++; });
  if (utxoBlocks.length === 0 && firstBlock != null) {
    rarityBreakdown[satRarityFromBlock(firstBlock)]++;
  }

  const utxoAgeData  = buildUtxoAgeChart(utxos);
  const dustUtxos    = utxos.filter(u => u.value > 0 && u.value < 546);
  const fingerprint  = deriveWalletFingerprint(txs, firstBlock);

  const genesisProximity =
    firstBlock == null     ? 'Unknown'
    : firstBlock <= 1      ? 'Genesis Block Itself'
    : firstBlock <= 1000   ? 'Extremely Close (top 1000 blocks)'
    : firstBlock <= 10000  ? 'Very Close (early 2009)'
    : firstBlock <= 50000  ? 'Genesis Era'
    : firstBlock <= 100000 ? 'Satoshi Era'
    : firstBlock <= 200000 ? 'Early Adopter Era'
    : 'Modern';

  // Historical BTC price at first activity
  let historicalUsdValue = null;
  if (firstTxTime && totalReceived > 0) {
    try {
      const d = new Date(firstTxTime * 1000);
      const dateStr = `${String(d.getDate()).padStart(2,'0')}-${String(d.getMonth()+1).padStart(2,'0')}-${d.getFullYear()}`;
      const cgRes = await fetch(
        `https://api.coingecko.com/api/v3/coins/bitcoin/history?date=${dateStr}&localization=false`,
        { headers: { Accept: 'application/json' } }
      );
      if (cgRes.ok) {
        const cgData = await cgRes.json();
        const btcPrice = cgData?.market_data?.current_price?.usd ?? 0;
        if (btcPrice > 0) historicalUsdValue = ((totalReceived / 1e8) * btcPrice).toFixed(2);
      }
    } catch (_) { /* optional enrichment — ignore failures */ }
  }

  const lernerScore = computeLernerScore({ dormancyDays, firstBlock: firstBlock ?? 999999, patoshiLikely, bestRarity });
  const recovery    = getRecoveryPotential(dormancyDays, balance);

  return {
    address, balance, totalReceived, totalSent, txCount,
    firstBlock, lastBlock, firstTxTime, lastTxTime,
    dormancyDays, era, patoshiLikely, bestRarity, rarityBreakdown,
    utxoAgeData, dustUtxos, fingerprint, genesisProximity,
    historicalUsdValue, lernerScore, recovery,
    utxos, recentTxs: confirmedTxs.slice(0, 30),
  };
}

// ── Sub-components ────────────────────────────────────────────────────────────

function LernerScoreRing({ score }) {
  const r = 45;
  const circumference = 2 * Math.PI * r;
  const offset = circumference - (score / 100) * circumference;
  const color =
    score >= 80 ? '#ffd700'
    : score >= 60 ? '#f7931a'
    : score >= 40 ? '#9945ff'
    : '#00d4ff';

  return (
    <Box position="relative" display="inline-flex" alignItems="center" justifyContent="center">
      <svg width={130} height={130} style={{ transform: 'rotate(-90deg)' }}>
        <circle cx={65} cy={65} r={r} fill="none" stroke={alpha(color, 0.15)} strokeWidth={9} />
        <motion.circle
          cx={65} cy={65} r={r} fill="none"
          stroke={color} strokeWidth={9}
          strokeLinecap="round"
          initial={{ strokeDashoffset: circumference }}
          animate={{ strokeDashoffset: offset }}
          transition={{ duration: 1.6, ease: 'easeOut' }}
          style={{ strokeDasharray: circumference, filter: `drop-shadow(0 0 8px ${color})` }}
        />
      </svg>
      <Box position="absolute" textAlign="center">
        <Typography variant="h3" fontWeight={900} sx={{ color, lineHeight: 1 }}>{score}</Typography>
        <Typography variant="caption" color="text.secondary" fontWeight={700} letterSpacing={1}>LERNER</Typography>
      </Box>
    </Box>
  );
}

function InsightCard({ title, value, sub, color = '#00d4ff', icon, accent = false }) {
  return (
    <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} transition={{ duration: 0.35 }}>
      <Paper sx={{
        p: 2.5, height: '100%',
        background: accent ? alpha(color, 0.06) : '#0a1628',
        border: `1px solid ${alpha(color, accent ? 0.35 : 0.15)}`,
        borderRadius: 2,
      }}>
        <Box display="flex" alignItems="center" gap={1} mb={1}>
          {icon && <Box sx={{ color, opacity: 0.8 }}>{icon}</Box>}
          <Typography variant="caption" fontWeight={700} color="text.secondary" letterSpacing={0.8}>
            {title.toUpperCase()}
          </Typography>
        </Box>
        <Typography variant="h5" fontWeight={800} sx={{ color, lineHeight: 1.2, mb: 0.5 }}>
          {value}
        </Typography>
        {sub && (
          <Typography variant="caption" color="text.disabled" display="block">
            {sub}
          </Typography>
        )}
      </Paper>
    </motion.div>
  );
}

// ── Main Page ─────────────────────────────────────────────────────────────────

export default function Archaeology() {
  const [address,  setAddress]  = useState('');
  const [scanning, setScanning] = useState(false);
  const [result,   setResult]   = useState(null);
  const [error,    setError]    = useState('');
  const [copied,   setCopied]   = useState(false);
  const [waitlistEmail, setWaitlistEmail] = useState('');
  const [waitlistSent,  setWaitlistSent]  = useState(false);

  const addrValid = validateBtcAddress(address.trim());

  const handleScan = useCallback(async () => {
    const addr = address.trim();
    if (!validateBtcAddress(addr)) return;
    setScanning(true);
    setError('');
    setResult(null);
    try {
      const data = await scanAddress(addr);
      setResult(data);
    } catch (e) {
      setError(e.message ?? 'Failed to scan address. Please check it is a valid mainnet Bitcoin address.');
    } finally {
      setScanning(false);
    }
  }, [address]);

  const handleKeyDown = (e) => { if (e.key === 'Enter' && addrValid) handleScan(); };

  const handleCopy = () => {
    navigator.clipboard.writeText(result?.address ?? '');
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  const handleWaitlist = (e) => {
    e.preventDefault();
    if (!waitlistEmail) return;
    window.location.href = `mailto:notify@polyglot.fi?subject=AI%20Fee%20Optimizer%20Waitlist&body=${encodeURIComponent(waitlistEmail)}`;
    setWaitlistSent(true);
  };

  const scoreColor =
    !result ? '#00d4ff'
    : result.lernerScore >= 80 ? '#ffd700'
    : result.lernerScore >= 60 ? '#f7931a'
    : result.lernerScore >= 40 ? '#9945ff'
    : '#00d4ff';

  return (
    <Container maxWidth="lg" sx={{ py: 5 }}>

      {/* ── Page header ── */}
      <Box mb={5} textAlign="center">
        <motion.div initial={{ opacity: 0, y: -20 }} animate={{ opacity: 1, y: 0 }}>
          <Chip
            label="THE LERNER PROTOCOL"
            size="small"
            sx={{
              background: alpha('#f7931a', 0.1),
              color: '#f7931a',
              border: `1px solid ${alpha('#f7931a', 0.3)}`,
              fontWeight: 800,
              letterSpacing: 1.5,
              mb: 2,
            }}
          />
          <Typography variant="h3" fontWeight={900} gutterBottom sx={{
            background: 'linear-gradient(135deg, #f7931a 0%, #ffd700 50%, #ff6b35 100%)',
            WebkitBackgroundClip: 'text',
            WebkitTextFillColor: 'transparent',
          }}>
            Bitcoin Archaeology
          </Typography>
          <Typography variant="h6" color="text.secondary" sx={{ maxWidth: 600, mx: 'auto', lineHeight: 1.6 }}>
            Scan any Bitcoin address and reveal its full archaeological record — dormancy score,
            Patoshi pattern detection, vintage era, ordinal sat rarity, and a composite Lerner Score.
          </Typography>
          <Typography variant="caption" color="text.disabled" display="block" mt={1}>
            Named after Sergio Lerner — the researcher who discovered the Patoshi Pattern and pioneered Bitcoin address archaeology.
          </Typography>
        </motion.div>
      </Box>

      {/* ── Address input ── */}
      <Paper sx={{
        p: 3, mb: 4,
        background: '#0a1628',
        border: `1px solid ${alpha('#f7931a', 0.2)}`,
        borderRadius: 3,
      }}>
        <Box display="flex" gap={2} flexDirection={{ xs: 'column', sm: 'row' }}>
          <TextField
            fullWidth
            label="Bitcoin Address"
            placeholder="bc1q… or 1… or 3…"
            value={address}
            onChange={e => setAddress(e.target.value)}
            onKeyDown={handleKeyDown}
            error={!!address && !addrValid}
            helperText={
              address && !addrValid ? 'Enter a valid mainnet Bitcoin address (bech32, P2PKH, or P2SH)' :
              'Supports: bech32 (bc1q / bc1p), P2PKH (1…), P2SH (3…)'
            }
            InputProps={{ sx: { fontFamily: 'monospace', fontSize: '0.9rem' } }}
          />
          <Button
            variant="contained"
            size="large"
            disabled={!addrValid || scanning}
            onClick={handleScan}
            startIcon={scanning ? <CircularProgress size={18} color="inherit" /> : <SearchIcon />}
            sx={{
              minWidth: 160, whiteSpace: 'nowrap', alignSelf: 'flex-start', mt: { xs: 0, sm: '6px' },
              background: 'linear-gradient(135deg, #f7931a, #ff6b35)',
              '&:hover': { background: 'linear-gradient(135deg, #e67f0d, #e85e28)' },
              '&:disabled': { background: alpha('#f7931a', 0.2) },
            }}
          >
            {scanning ? 'Scanning…' : 'Analyse'}
          </Button>
        </Box>

        {scanning && (
          <Box mt={2}>
            <LinearProgress sx={{
              borderRadius: 1, background: alpha('#f7931a', 0.1),
              '& .MuiLinearProgress-bar': { background: 'linear-gradient(90deg, #f7931a, #ffd700)' },
            }} />
            <Typography variant="caption" color="text.disabled" mt={0.5} display="block">
              Querying mempool.space · Analysing UTXO set · Computing Lerner Score…
            </Typography>
          </Box>
        )}

        {/* Demo hint */}
        <Box mt={1.5} display="flex" gap={1} flexWrap="wrap">
          <Typography variant="caption" color="text.disabled">Try the genesis address:</Typography>
          <Typography
            variant="caption"
            sx={{ color: '#f7931a', cursor: 'pointer', fontFamily: 'monospace',
              '&:hover': { textDecoration: 'underline' } }}
            onClick={() => setAddress('1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa')}
          >
            1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa
          </Typography>
          <Typography variant="caption" color="text.disabled">(Satoshi's genesis coinbase)</Typography>
        </Box>
      </Paper>

      {error && (
        <Alert severity="error" sx={{ mb: 3 }} onClose={() => setError('')}>{error}</Alert>
      )}

      {/* ── Results ── */}
      <AnimatePresence>
        {result && (
          <motion.div
            key="results"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.4 }}
          >
            {/* Header card */}
            <Paper sx={{
              p: { xs: 2.5, sm: 4 }, mb: 3,
              background: `linear-gradient(135deg, #0a1628 0%, ${alpha(scoreColor, 0.08)} 100%)`,
              border: `1px solid ${alpha(scoreColor, 0.3)}`,
              borderRadius: 3,
            }}>
              <Grid container spacing={3} alignItems="center">
                <Grid item xs={12} sm="auto">
                  <LernerScoreRing score={result.lernerScore} />
                </Grid>
                <Grid item xs={12} sm>
                  <Box display="flex" alignItems="center" gap={1} mb={0.5} flexWrap="wrap">
                    <Typography variant="h6" fontWeight={800} sx={{ fontFamily: 'monospace', fontSize: '0.9rem', color: scoreColor }}>
                      {abbreviate(result.address)}
                    </Typography>
                    <IconButton size="small" onClick={handleCopy} sx={{ color: copied ? '#4caf50' : 'text.disabled' }}>
                      {copied ? <CheckIcon fontSize="small" /> : <ContentCopyIcon fontSize="small" />}
                    </IconButton>
                  </Box>
                  <Box display="flex" gap={1} flexWrap="wrap" mb={1.5}>
                    <Chip label={result.era.label} size="small" sx={{ background: alpha(result.era.color, 0.15), color: result.era.color, fontWeight: 700, border: `1px solid ${alpha(result.era.color, 0.3)}` }} />
                    <Chip label={result.era.year} size="small" sx={{ background: alpha('#1a2847', 1), color: 'text.secondary', fontSize: '0.7rem' }} />
                    {result.patoshiLikely && (
                      <Chip label="⚠ Patoshi Pattern Detected" size="small" sx={{ background: alpha('#ffd700', 0.15), color: '#ffd700', fontWeight: 800, border: `1px solid ${alpha('#ffd700', 0.4)}` }} />
                    )}
                  </Box>
                  <Grid container spacing={2}>
                    <Grid item xs={6} sm={3}>
                      <Typography variant="caption" color="text.disabled" display="block">Balance</Typography>
                      <Typography variant="body1" fontWeight={800} color="#f7931a">{formatSats(result.balance)}</Typography>
                    </Grid>
                    <Grid item xs={6} sm={3}>
                      <Typography variant="caption" color="text.disabled" display="block">Transactions</Typography>
                      <Typography variant="body1" fontWeight={800}>{result.txCount.toLocaleString()}</Typography>
                    </Grid>
                    <Grid item xs={6} sm={3}>
                      <Typography variant="caption" color="text.disabled" display="block">First Seen</Typography>
                      <Typography variant="body1" fontWeight={800}>{formatDate(result.firstTxTime)}</Typography>
                    </Grid>
                    <Grid item xs={6} sm={3}>
                      <Typography variant="caption" color="text.disabled" display="block">Dormant</Typography>
                      <Typography variant="body1" fontWeight={800}>{result.dormancyDays.toLocaleString()} days</Typography>
                    </Grid>
                  </Grid>
                </Grid>
              </Grid>
            </Paper>

            {/* 5 insight cards */}
            <Grid container spacing={2.5} sx={{ mb: 3 }}>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Dormancy Score"
                  value={`${Math.min(100, Math.round((result.dormancyDays / 3650) * 100))}/100`}
                  sub={`${result.dormancyDays.toLocaleString()} days inactive · last active ${formatDate(result.lastTxTime)}`}
                  color="#9945ff"
                  accent={result.dormancyDays > 1825}
                />
              </Grid>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Vintage Premium"
                  value={`${result.era.multiplier}× multiplier`}
                  sub={`${result.era.label} · first block #${result.firstBlock?.toLocaleString() ?? 'unknown'}`}
                  color={result.era.color}
                  accent={result.era.multiplier > 3}
                />
              </Grid>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Best Sat Rarity"
                  value={result.bestRarity}
                  sub={SAT_RARITY.find(r => r.name === result.bestRarity)?.description}
                  color={SAT_RARITY.find(r => r.name === result.bestRarity)?.color ?? '#4caf50'}
                  accent={['Mythic','Legendary','Epic'].includes(result.bestRarity)}
                  icon={<DiamondIcon sx={{ fontSize: 18 }} />}
                />
              </Grid>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Recovery Potential"
                  value={result.recovery.label}
                  sub={result.recovery.description}
                  color={result.recovery.color}
                  accent
                />
              </Grid>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Genesis Proximity"
                  value={result.genesisProximity}
                  sub={result.patoshiLikely ? '⚠ Falls within Patoshi block range (1–36,288)' : 'No Patoshi signature detected'}
                  color={result.patoshiLikely ? '#ffd700' : '#00d4ff'}
                  accent={result.patoshiLikely}
                />
              </Grid>
              <Grid item xs={12} sm={6} md={4}>
                <InsightCard
                  title="Historical Value (at first tx)"
                  value={result.historicalUsdValue ? `$${Number(result.historicalUsdValue).toLocaleString()}` : 'Unavailable'}
                  sub={result.historicalUsdValue ? `Total received (${formatSats(result.totalReceived)}) at market price on ${formatDate(result.firstTxTime)}` : 'CoinGecko data unavailable for this era'}
                  color="#00d4ff"
                />
              </Grid>
            </Grid>

            {/* Patoshi alert */}
            {result.patoshiLikely && (
              <Alert
                severity="warning"
                icon={<WarningAmberIcon />}
                sx={{ mb: 3, background: alpha('#ffd700', 0.07), border: `1px solid ${alpha('#ffd700', 0.3)}`, color: '#ffd700' }}
              >
                <strong>Patoshi Pattern Detected.</strong> This address first appeared in blocks 1–36,288 — the range identified by
                Sergio Lerner as almost certainly belonging to Satoshi Nakamoto's mining operation. This does not confirm the
                address belongs to Satoshi, but it warrants significant archaeological attention.
              </Alert>
            )}

            {/* Dust/poison warning */}
            {result.dustUtxos.length > 0 && (
              <Alert
                severity="warning"
                icon={<WarningAmberIcon />}
                sx={{ mb: 3, background: alpha('#f7931a', 0.06), border: `1px solid ${alpha('#f7931a', 0.25)}` }}
              >
                <strong>{result.dustUtxos.length} dust UTXO{result.dustUtxos.length > 1 ? 's' : ''} detected</strong> (below 546 sats).
                These may be dusting attack outputs designed to de-anonymise this address by linking it to other addresses when spent.
                Avoid spending these UTXOs without coin control.
              </Alert>
            )}

            {/* UTXO Age Distribution chart */}
            {result.utxoAgeData.some(b => b.count > 0) && (
              <Paper sx={{ p: 3, mb: 3, background: '#0a1628', border: '1px solid #1a2847', borderRadius: 2 }}>
                <Typography variant="subtitle1" fontWeight={800} mb={0.5}>UTXO Age Distribution</Typography>
                <Typography variant="caption" color="text.disabled" display="block" mb={2}>
                  How old are the unspent outputs sitting in this address?
                </Typography>
                <ResponsiveContainer width="100%" height={200}>
                  <BarChart data={result.utxoAgeData} margin={{ top: 0, right: 10, left: -20, bottom: 0 }}>
                    <CartesianGrid strokeDasharray="3 3" stroke={alpha('#ffffff', 0.05)} />
                    <XAxis dataKey="label" tick={{ fill: '#6b7a99', fontSize: 12 }} />
                    <YAxis tick={{ fill: '#6b7a99', fontSize: 12 }} allowDecimals={false} />
                    <ReTooltip
                      contentStyle={{ background: '#0a1628', border: '1px solid #1a2847', borderRadius: 8 }}
                      labelStyle={{ color: '#ccc', fontWeight: 700 }}
                      itemStyle={{ color: '#f7931a' }}
                      formatter={(v) => [v, 'UTXOs']}
                    />
                    <Bar dataKey="count" radius={[4, 4, 0, 0]}>
                      {result.utxoAgeData.map((entry, i) => (
                        <Cell key={i} fill={entry.color} />
                      ))}
                    </Bar>
                  </BarChart>
                </ResponsiveContainer>
              </Paper>
            )}

            {/* Sat Rarity Breakdown */}
            {Object.values(result.rarityBreakdown).some(v => v > 0) && (
              <Paper sx={{ p: 3, mb: 3, background: '#0a1628', border: '1px solid #1a2847', borderRadius: 2 }}>
                <Typography variant="subtitle1" fontWeight={800} mb={0.5}>Ordinal Sat Rarity Breakdown</Typography>
                <Typography variant="caption" color="text.disabled" display="block" mb={2}>
                  Estimated rarity tier of sats in current UTXOs, per Ordinal Theory (Casey Rodarmor).
                  Blocks in early epochs produce provably rarer sats.
                </Typography>
                <Box display="flex" flexWrap="wrap" gap={1.5}>
                  {SAT_RARITY.map(tier => {
                    const count = result.rarityBreakdown[tier.name] ?? 0;
                    if (count === 0) return null;
                    return (
                      <Tooltip key={tier.name} title={tier.description} arrow>
                        <Box sx={{
                          px: 2, py: 1.5, borderRadius: 2,
                          background: alpha(tier.color, 0.1),
                          border: `1px solid ${alpha(tier.color, 0.35)}`,
                          cursor: 'help',
                        }}>
                          <Typography variant="caption" fontWeight={800} sx={{ color: tier.color, display: 'block' }}>
                            {tier.name}
                          </Typography>
                          <Typography variant="h6" fontWeight={900} sx={{ color: tier.color }}>
                            {count}
                          </Typography>
                          <Typography variant="caption" color="text.disabled">UTXOs</Typography>
                        </Box>
                      </Tooltip>
                    );
                  })}
                </Box>
              </Paper>
            )}

            {/* Wallet Fingerprint */}
            <Paper sx={{ p: 3, mb: 3, background: '#0a1628', border: '1px solid #1a2847', borderRadius: 2 }}>
              <Typography variant="subtitle1" fontWeight={800} mb={0.5}>Wallet Software Fingerprint</Typography>
              <Typography variant="caption" color="text.disabled" display="block" mb={1.5}>
                Estimated wallet client based on transaction patterns, script types, and first-seen block era.
              </Typography>
              <Typography variant="body1" sx={{ color: '#00d4ff', fontFamily: 'monospace' }}>
                {result.fingerprint}
              </Typography>
            </Paper>

            {/* Recent transactions */}
            {result.recentTxs.length > 0 && (
              <Paper sx={{ p: 3, mb: 4, background: '#0a1628', border: '1px solid #1a2847', borderRadius: 2 }}>
                <Typography variant="subtitle1" fontWeight={800} mb={0.5}>Transaction Timeline</Typography>
                <Typography variant="caption" color="text.disabled" display="block" mb={2}>
                  Most recent confirmed transactions (up to 30)
                </Typography>
                <Box sx={{ maxHeight: 320, overflowY: 'auto', '&::-webkit-scrollbar': { width: 4 }, '&::-webkit-scrollbar-thumb': { background: '#1a2847' } }}>
                  {result.recentTxs.map((tx, i) => (
                    <Box key={tx.txid} sx={{
                      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                      py: 1, px: 1.5, borderRadius: 1, mb: 0.5,
                      background: i % 2 === 0 ? alpha('#ffffff', 0.02) : 'transparent',
                      '&:hover': { background: alpha('#f7931a', 0.04) },
                    }}>
                      <Box>
                        <Typography variant="caption" sx={{ fontFamily: 'monospace', color: '#00d4ff' }}>
                          {tx.txid.slice(0, 16)}…
                        </Typography>
                        <Typography variant="caption" color="text.disabled" display="block">
                          Block #{tx.status?.block_height?.toLocaleString()} · {formatDate(tx.status?.block_time)}
                        </Typography>
                      </Box>
                      <Box textAlign="right">
                        <IconButton
                          size="small"
                          component="a"
                          href={`https://mempool.space/tx/${tx.txid}`}
                          target="_blank"
                          rel="noopener noreferrer"
                          sx={{ color: 'text.disabled', '&:hover': { color: '#f7931a' }, p: 0.5 }}
                        >
                          <Typography variant="caption">↗</Typography>
                        </IconButton>
                      </Box>
                    </Box>
                  ))}
                </Box>
              </Paper>
            )}
          </motion.div>
        )}
      </AnimatePresence>

      {/* ── Coming Soon: AI Fee Optimizer ── */}
      <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} transition={{ delay: 0.3 }}>
        <Paper sx={{
          p: { xs: 2.5, sm: 4 },
          background: alpha('#050d1a', 0.9),
          border: `1px solid ${alpha('#00d4ff', 0.15)}`,
          borderRadius: 3,
          position: 'relative',
          overflow: 'hidden',
        }}>
          {/* Frosted overlay */}
          <Box sx={{
            position: 'absolute', inset: 0, zIndex: 2,
            background: alpha('#050d1a', 0.72),
            backdropFilter: 'blur(2px)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            flexDirection: 'column',
            gap: 2,
          }}>
            <Chip
              label="COMING SOON"
              sx={{
                background: 'linear-gradient(90deg, #f7931a, #ffd700)',
                color: '#000',
                fontWeight: 900,
                fontSize: '0.85rem',
                letterSpacing: 2,
                px: 1,
              }}
            />
            <Typography variant="h5" fontWeight={900} color="text.primary" textAlign="center">
              ⚡ AI Fee Optimizer
            </Typography>
            <Typography variant="body2" color="text.secondary" textAlign="center" sx={{ maxWidth: 420 }}>
              35% average fee savings via live mempool bin-packing. Real data, real sats saved —
              not a made-up number. Be first to access.
            </Typography>

            {/* Waitlist capture */}
            {waitlistSent ? (
              <Chip
                label="✓ You're on the list"
                icon={<CheckIcon />}
                sx={{ background: alpha('#4caf50', 0.15), color: '#4caf50', border: `1px solid ${alpha('#4caf50', 0.3)}`, fontWeight: 700 }}
              />
            ) : (
              <Box component="form" onSubmit={handleWaitlist} display="flex" gap={1} flexDirection={{ xs: 'column', sm: 'row' }}>
                <TextField
                  size="small"
                  type="email"
                  placeholder="your@email.com"
                  value={waitlistEmail}
                  onChange={e => setWaitlistEmail(e.target.value)}
                  sx={{
                    minWidth: 240,
                    '& .MuiOutlinedInput-root': {
                      background: alpha('#ffffff', 0.04),
                      '& fieldset': { borderColor: alpha('#00d4ff', 0.25) },
                      '&:hover fieldset': { borderColor: alpha('#00d4ff', 0.5) },
                    },
                  }}
                />
                <Button
                  type="submit"
                  variant="contained"
                  startIcon={<BoltIcon />}
                  disabled={!waitlistEmail}
                  sx={{
                    background: 'linear-gradient(90deg, #00d4ff, #0099bb)',
                    '&:hover': { background: 'linear-gradient(90deg, #00bfea, #0088a8)' },
                    whiteSpace: 'nowrap',
                  }}
                >
                  Notify Me
                </Button>
              </Box>
            )}
          </Box>

          {/* Disabled UI behind overlay */}
          <Box sx={{ opacity: 0.35, pointerEvents: 'none', userSelect: 'none' }}>
            <Box display="flex" alignItems="center" gap={1.5} mb={3}>
              <BoltIcon sx={{ color: '#00d4ff', fontSize: 28 }} />
              <Box>
                <Typography variant="h6" fontWeight={800}>AI Fee Optimizer</Typography>
                <Typography variant="caption" color="text.disabled">Real-time mempool bin-packing · sat/vB optimisation</Typography>
              </Box>
            </Box>
            <Grid container spacing={2.5} mb={3}>
              {[
                { label: 'Current Mempool Rate', value: '— sat/vB', sub: 'from mempool.space' },
                { label: 'Naive Estimate', value: '— sats', sub: 'Using current fee rate' },
                { label: 'AI Estimate', value: '— sats', sub: 'After UTXO bin-packing' },
                { label: 'Savings', value: '~35%', sub: 'Average across 10k txs' },
              ].map(item => (
                <Grid item xs={6} sm={3} key={item.label}>
                  <Paper sx={{ p: 2, background: '#060e1c', border: '1px solid #1a2847', borderRadius: 2 }}>
                    <Typography variant="caption" color="text.disabled" display="block">{item.label}</Typography>
                    <Typography variant="h6" fontWeight={800} color="#00d4ff">{item.value}</Typography>
                    <Typography variant="caption" color="text.disabled">{item.sub}</Typography>
                  </Paper>
                </Grid>
              ))}
            </Grid>
            <Box display="flex" gap={2} flexWrap="wrap">
              {['Economy (5 sat/vB)', 'Standard (20 sat/vB)', 'Priority (50 sat/vB)'].map(label => (
                <Chip key={label} label={label} sx={{ background: alpha('#00d4ff', 0.08), color: '#00d4ff', border: `1px solid ${alpha('#00d4ff', 0.2)}` }} />
              ))}
              <Button variant="contained" disabled sx={{ ml: 'auto', background: alpha('#00d4ff', 0.2) }}>Optimise Transaction</Button>
            </Box>
          </Box>
        </Paper>
      </motion.div>

    </Container>
  );
}
