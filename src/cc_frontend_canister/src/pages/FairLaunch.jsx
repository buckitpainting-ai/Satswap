import React, { useState, useEffect, useCallback } from 'react';
import {
  Container, Box, Typography, Grid, Button, Skeleton,
  LinearProgress, Chip, Dialog, DialogTitle, DialogContent,
  DialogActions, TextField, InputAdornment, Alert, Tooltip,
  Paper, IconButton, ToggleButton, ToggleButtonGroup, MenuItem, Select,
  FormControl, InputLabel, Divider,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import RocketLaunchIcon  from '@mui/icons-material/RocketLaunch';
import AddIcon           from '@mui/icons-material/Add';
import RefreshIcon       from '@mui/icons-material/Refresh';
import TrendingUpIcon    from '@mui/icons-material/TrendingUp';
import CheckCircleIcon   from '@mui/icons-material/CheckCircle';
import OpenInNewIcon     from '@mui/icons-material/OpenInNew';
import ShareIcon         from '@mui/icons-material/Share';
import { ccService }     from '../services/ccService';
import { useWallet }     from '../hooks/useWallet';

// ─── Chain / token-type config ────────────────────────────────────────────────
const TOKEN_TYPES = [
  { key: 'ICRC',        label: 'ICP / ICRC',      chain: 'ICP',      color: '#29b6f6', emoji: '∞' },
  { key: 'BitcoinRune', label: 'Bitcoin Rune',     chain: 'Bitcoin',  color: '#f7931a', emoji: '᚛' },
  { key: 'BRC20',       label: 'BRC-20',           chain: 'Bitcoin',  color: '#f7931a', emoji: '₿' },
  { key: 'Alkane',      label: 'Alkane',           chain: 'Bitcoin',  color: '#ff8f00', emoji: '⬡' },
  { key: 'SolanaSPL',   label: 'Solana SPL',       chain: 'Solana',   color: '#9945ff', emoji: '◎' },
  { key: 'ERC20',       label: 'Ethereum ERC-20',  chain: 'Ethereum', color: '#627eea', emoji: 'Ξ' },
];

const PAY_CURRENCIES = [
  { key: 'ICP',   label: 'ICP',   color: '#29b6f6', decimals: 8,  suffix: 'ICP' },
  { key: 'ckBTC', label: 'ckBTC', color: '#f7931a', decimals: 8,  suffix: 'ckBTC' },
  { key: 'ckETH', label: 'ckETH', color: '#627eea', decimals: 18, suffix: 'ckETH' },
  { key: 'ckSOL', label: 'ckSOL', color: '#9945ff', decimals: 9,  suffix: 'ckSOL' },
];

function tokenTypeMeta(key) {
  return TOKEN_TYPES.find(t => t.key === key) ?? TOKEN_TYPES[0];
}
function payCurrencyMeta(key) {
  return PAY_CURRENCIES.find(c => c.key === key) ?? PAY_CURRENCIES[0];
}

// BTC-based token types that need a BTC premine address
const BTC_TYPES = new Set(['BitcoinRune', 'BRC20', 'Alkane']);
// SPL type needs mint authority
const SPL_TYPE = 'SolanaSPL';

// ─── Twitter/X share helper ───────────────────────────────────────────────────
const LAUNCHPAD_URL = 'https://xvo6e-viaaa-aaaan-q47wa-cai.icp0.io/fair-launch';
const ICP_TAGS = '#AI #PolyglotAI #ICP #InternetComputer #FairLaunch #GHOST #BOOM #CHAT #NTN #DOGMI #SNEED #KINIC #OpenChat #Dragginz #CYCLES #ICPanda #WTN #ELNA #MOTOKO #dfinity';

function buildShareUrl(pool, tokensReceived = null) {
  let text;
  if (tokensReceived !== null) {
    text =
      `🎉 Just bought ${fmtTokens(tokensReceived)} $${pool.symbol} on @CanisterCreations!\n\n` +
      `Live on the NFT Marketplace & Bitcoin Layer Launchpad — powered by Zenswap on ICP 🔥\n\n` +
      `Early buyers get the best price 📈 #${pool.symbol} ${ICP_TAGS}`;
  } else {
    text =
      `🚀 $${pool.symbol} (${pool.name}) is LIVE on @CanisterCreations!\n\n` +
      `NFT Marketplace + Bitcoin Layer Launchpad + Zenswap DEX — all on ICP 💎\n\n` +
      `Bonding curve fair launch — early buyers win 📈 #${pool.symbol} ${ICP_TAGS}`;
  }
  // trim to keep under 280 chars when combined with URL
  const maxText = 230;
  if (text.length > maxText) text = text.slice(0, maxText - 1) + '…';
  return `https://twitter.com/intent/tweet?text=${encodeURIComponent(text)}&url=${encodeURIComponent(LAUNCHPAD_URL)}`;
}

function buildLongPost(pool, tokensReceived = null) {
  if (tokensReceived !== null) {
    return (
      `🎉 Just bought ${fmtTokens(tokensReceived)} $${pool.symbol} (${pool.name}) on Canister Creations Fair Launch!\n\n` +
      `$${pool.symbol} is live on the Canister Creations NFT Marketplace and Bitcoin Layer Launchpad, connected to Zenswap on the Internet Computer Protocol.\n\n` +
      `Bonding curve — every buy pushes the price up. Early buyers get the best deal. Get in before $${pool.symbol} graduates to Zenswap DEX and full trading opens! 🤖⚡\n\n` +
      `No insiders. No pre-sales. Pure community launch.\n\n` +
      (pool.imageUrl ? `${pool.imageUrl}\n\n` : '') +
      `👉 ${LAUNCHPAD_URL}\n\n` +
      `#${pool.symbol} ${ICP_TAGS}`
    );
  } else {
    const desc = pool.description ? pool.description.slice(0, 200) + (pool.description.length > 200 ? '…' : '') : '';
    return (
      `🚀 ${pool.name} ($${pool.symbol}) is now LIVE on Canister Creations Fair Launch!\n\n` +
      `$${pool.symbol} is live on the Canister Creations NFT Marketplace and Bitcoin Layer Launchpad, connected to Zenswap on the Internet Computer Protocol.\n\n` +
      (desc ? `${desc}\n\n` : '') +
      `Fair launch with a linear bonding curve — the earlier you buy, the better your price. When the target is reached, $${pool.symbol} graduates to Zenswap DEX for full trading.\n\n` +
      `No insiders. No pre-sales. Pure community. 🤖⚡\n\n` +
      (pool.imageUrl ? `${pool.imageUrl}\n\n` : '') +
      `👉 ${LAUNCHPAD_URL}\n\n` +
      `#${pool.symbol} ${ICP_TAGS}`
    );
  }
}

// ─── Bonding-curve helpers ────────────────────────────────────────────────────
function currentPrice(pool) {
  if (pool.targetAmountE8s === 0) return pool.basePriceE8s;
  return pool.basePriceE8s + Math.floor(pool.raisedAmountE8s * pool.basePriceE8s / pool.targetAmountE8s);
}

function tokensForAmount(pool, amountUnits) {
  const price = currentPrice(pool);
  return price > 0 ? Math.floor(amountUnits / price) : 0;
}

function fmtUnits(units, decimals, suffix) {
  const val = units / Math.pow(10, decimals);
  const fmt = val >= 1000 ? `${(val / 1000).toFixed(2)}k` :
              val >= 1    ? val.toFixed(4) :
                            val.toFixed(decimals > 8 ? 8 : decimals);
  return `${fmt} ${suffix}`;
}

function fmtTokens(n) {
  if (n >= 1e9) return `${(n / 1e9).toFixed(2)}B`;
  if (n >= 1e6) return `${(n / 1e6).toFixed(2)}M`;
  if (n >= 1e3) return `${(n / 1e3).toFixed(1)}K`;
  return String(n);
}

function pct(a, b) { return b > 0 ? Math.min((a / b) * 100, 100) : 0; }

// ─── Copy long post to clipboard ─────────────────────────────────────────────
function CopyPostButton({ pool, tokensReceived = null, size = 'small' }) {
  const [copied, setCopied] = useState(false);
  function handleCopy() {
    navigator.clipboard.writeText(buildLongPost(pool, tokensReceived));
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }
  return (
    <Button size={size} variant="text" onClick={handleCopy}
      sx={{
        flex: 1, fontSize: '0.72rem', letterSpacing: 0.3, minWidth: 0,
        color: copied ? '#00c853' : alpha('#fff', 0.35),
        '&:hover': { color: '#a78bfa', background: alpha('#a78bfa', 0.07) },
      }}>
      {copied ? '✓ Copied!' : 'Copy Post'}
    </Button>
  );
}

// ─── Position badge (PnL strip below each card) ──────────────────────────────
function PositionBadge({ pool, onSell }) {
  const { isConnected, principalText } = useWallet();
  const [pos, setPos] = useState(null);

  useEffect(() => {
    if (!isConnected || !principalText) { setPos(null); return; }
    ccService.getBuyerPosition(pool.id).then(setPos).catch(() => setPos(null));
  }, [isConnected, principalText, pool.id, pool.raisedAmountE8s]);

  if (!pos || pos.tokensHeld === 0) return null;

  const curMeta    = payCurrencyMeta(pool.payCurrency);
  const ttMeta     = tokenTypeMeta(pool.tokenType);
  const currentPx  = currentPrice(pool);
  const nowValue   = pos.tokensHeld * currentPx;
  const pnlE8s     = nowValue - pos.totalCostE8s;
  const pnlPct     = pos.totalCostE8s > 0 ? (pnlE8s / pos.totalCostE8s * 100).toFixed(1) : '0.0';
  const isUp       = pnlE8s >= 0;
  const color      = isUp ? '#00c853' : '#ff5252';
  const held       = fmtTokens(pos.tokensHeld);

  return (
    <Box sx={{
      mt: 0.5, p: 1.5, borderRadius: 2,
      background: alpha(color, 0.05),
      border: `1px solid ${alpha(color, 0.2)}`,
      display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 1,
    }}>
      <Box>
        <Typography variant="caption" color="text.secondary" display="block">Your Position</Typography>
        <Typography variant="body2" sx={{ fontWeight: 700, color: ttMeta.color }}>
          {held} {pool.symbol}
        </Typography>
      </Box>
      <Box sx={{ textAlign: 'right' }}>
        <Typography variant="caption" color="text.secondary" display="block">PnL</Typography>
        <Typography variant="body2" sx={{ fontWeight: 700, color }}>
          {isUp ? '+' : ''}{pnlPct}%
        </Typography>
      </Box>
      {pool.isActive && !pool.isGraduated && (
        <Button size="small" variant="outlined"
          onClick={() => onSell(pool)}
          sx={{ ml: 1, fontWeight: 700, py: 0.4, px: 1.2,
            borderColor: alpha('#ff5252', 0.5), color: '#ff5252', fontSize: '0.7rem',
            '&:hover': { background: alpha('#ff5252', 0.08), borderColor: '#ff5252' } }}>
          Sell
        </Button>
      )}
    </Box>
  );
}

// ─── Pool card ────────────────────────────────────────────────────────────────
function PoolCard({ pool, onBuy, onGraduate, onSell, identity }) {
  const raised    = pct(pool.raisedAmountE8s, pool.targetAmountE8s);
  const sold      = pct(pool.tokensSold, pool.totalSupply);
  const progress  = Math.max(raised, sold);
  const price     = currentPrice(pool);
  const ttMeta    = tokenTypeMeta(pool.tokenType);
  const curMeta   = payCurrencyMeta(pool.payCurrency);
  const isCreator = identity && pool.creator === identity;
  const canGraduate = isCreator && !pool.isActive && !pool.isGraduated;

  return (
    <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}
      whileHover={{ y: -4 }} transition={{ duration: 0.25 }}>
      <Paper sx={{
        p: 3, height: '100%', display: 'flex', flexDirection: 'column',
        background: 'linear-gradient(135deg, #0d1f3c 0%, #0a1628 100%)',
        border: `1px solid ${alpha(ttMeta.color, pool.isActive ? 0.3 : 0.12)}`,
        borderRadius: 3, position: 'relative', overflow: 'hidden',
      }}>
        {/* Chain badge */}
        <Chip label={`${ttMeta.emoji} ${ttMeta.label}`} size="small"
          sx={{ position: 'absolute', top: 12, left: 12, height: 20, fontSize: '0.68rem', fontWeight: 700,
            background: alpha(ttMeta.color, 0.15), color: ttMeta.color,
            border: `1px solid ${alpha(ttMeta.color, 0.3)}` }} />

        {/* Graduated badge */}
        {pool.isGraduated && (
          <Chip icon={<CheckCircleIcon sx={{ fontSize: 13 }} />}
            label="Graduated" size="small"
            sx={{ position: 'absolute', top: 12, right: 12, height: 20, fontSize: '0.68rem', fontWeight: 700,
              background: alpha('#00c853', 0.15), color: '#00c853',
              border: `1px solid ${alpha('#00c853', 0.3)}` }} />
        )}

        {/* Token icon + name */}
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 2, mt: 3 }}>
          <Box component="a" href={LAUNCHPAD_URL} target="_blank" rel="noopener noreferrer"
            sx={{ display: 'block', flexShrink: 0, textDecoration: 'none' }}>
            {pool.imageUrl ? (
              <Box component="img" src={pool.imageUrl} alt={pool.symbol}
                sx={{ width: 44, height: 44, borderRadius: '50%', objectFit: 'cover',
                  border: `2px solid ${alpha(ttMeta.color, 0.4)}`,
                  transition: 'transform 0.2s', '&:hover': { transform: 'scale(1.08)' } }} />
            ) : (
              <Box sx={{
                width: 44, height: 44, borderRadius: '50%', display: 'flex',
                alignItems: 'center', justifyContent: 'center',
                background: `linear-gradient(135deg, ${alpha(ttMeta.color, 0.3)}, ${alpha(ttMeta.color, 0.1)})`,
                border: `2px solid ${alpha(ttMeta.color, 0.35)}`,
                fontSize: '1.3rem',
                transition: 'transform 0.2s', '&:hover': { transform: 'scale(1.08)' },
              }}>
                {ttMeta.emoji}
              </Box>
            )}
          </Box>
          <Box>
            <Typography component="a" href={LAUNCHPAD_URL} target="_blank" rel="noopener noreferrer"
              variant="h6" sx={{ fontWeight: 700, lineHeight: 1.2, color: 'inherit',
                textDecoration: 'none', '&:hover': { color: ttMeta.color } }}>
              {pool.name}
            </Typography>
            <Chip label={`$${pool.symbol}`} size="small"
              sx={{ height: 18, fontSize: '0.68rem', fontWeight: 700,
                background: alpha(ttMeta.color, 0.1), color: ttMeta.color,
                border: `1px solid ${alpha(ttMeta.color, 0.2)}` }} />
          </Box>
        </Box>

        {pool.description && (
          <Typography variant="body2" color="text.secondary"
            sx={{ mb: 2, overflow: 'hidden', display: '-webkit-box',
              WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', flexGrow: 1 }}>
            {pool.description}
          </Typography>
        )}
        <Box sx={{ flexGrow: pool.description ? 0 : 1 }} />

        {/* Progress */}
        <Box sx={{ mb: 2 }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
            <Typography variant="caption" color="text.secondary">Progress</Typography>
            <Typography variant="caption" sx={{ color: ttMeta.color, fontWeight: 700 }}>
              {progress.toFixed(1)}%
            </Typography>
          </Box>
          <LinearProgress variant="determinate" value={progress}
            sx={{ height: 6, borderRadius: 3, bgcolor: alpha(ttMeta.color, 0.1),
              '& .MuiLinearProgress-bar': { borderRadius: 3,
                background: pool.isGraduated
                  ? 'linear-gradient(90deg, #00c853, #69f0ae)'
                  : `linear-gradient(90deg, ${ttMeta.color}, ${alpha(ttMeta.color, 0.5)})` } }} />
          <Box sx={{ display: 'flex', justifyContent: 'space-between', mt: 0.5 }}>
            <Typography variant="caption" color="text.secondary">
              {fmtUnits(pool.raisedAmountE8s, curMeta.decimals, curMeta.suffix)} raised
            </Typography>
            <Typography variant="caption" color="text.secondary">
              {fmtUnits(pool.targetAmountE8s, curMeta.decimals, curMeta.suffix)} target
            </Typography>
          </Box>
        </Box>

        {/* Current price */}
        <Box sx={{
          display: 'flex', justifyContent: 'space-between', alignItems: 'center',
          p: 1.5, borderRadius: 2, mb: 2,
          background: alpha(ttMeta.color, 0.05), border: `1px solid ${alpha(ttMeta.color, 0.1)}`,
        }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
            <TrendingUpIcon sx={{ fontSize: 13, color: ttMeta.color }} />
            <Typography variant="caption" color="text.secondary">Price</Typography>
          </Box>
          <Typography sx={{ fontWeight: 700, fontSize: '0.82rem', color: ttMeta.color }}>
            {fmtUnits(price, curMeta.decimals, curMeta.suffix)}/token
          </Typography>
        </Box>

        {/* Supply stats */}
        <Box sx={{ display: 'flex', gap: 1, mb: 2 }}>
          {[
            { label: 'Sold',  val: fmtTokens(pool.tokensSold) },
            { label: 'Total', val: fmtTokens(pool.totalSupply) },
          ].map(({ label, val }) => (
            <Box key={label} sx={{ flex: 1, textAlign: 'center', p: 1, borderRadius: 1.5,
              background: alpha('#fff', 0.03) }}>
              <Typography variant="caption" color="text.secondary" display="block">{label}</Typography>
              <Typography variant="body2" sx={{ fontWeight: 700 }}>{val}</Typography>
            </Box>
          ))}
        </Box>

        {/* Graduated info link */}
        {pool.isGraduated && pool.graduatedInfo && (
          <Typography variant="caption" color="text.secondary"
            sx={{ mb: 1.5, wordBreak: 'break-all', fontSize: '0.65rem' }}>
            {pool.graduatedInfo}
          </Typography>
        )}

        {/* Action button */}
        {canGraduate ? (
          <Button fullWidth variant="outlined"
            onClick={() => onGraduate(pool)}
            startIcon={<OpenInNewIcon />}
            sx={{ fontWeight: 700, py: 1.2, borderRadius: 2,
              borderColor: alpha('#00c853', 0.5), color: '#00c853',
              '&:hover': { background: alpha('#00c853', 0.08), borderColor: '#00c853' } }}>
            Graduate Pool
          </Button>
        ) : (
          <Box sx={{ display: 'flex', gap: 1 }}>
            <Button fullWidth variant="contained"
              disabled={!pool.isActive || pool.isGraduated}
              onClick={() => onBuy(pool)}
              startIcon={<RocketLaunchIcon />}
              sx={{ fontWeight: 700, py: 1.2, borderRadius: 2,
                background: pool.isGraduated ? alpha('#00c853', 0.2)
                  : `linear-gradient(135deg, ${ttMeta.color}, ${alpha(ttMeta.color, 0.6)})`,
                color: pool.isGraduated ? '#00c853' : '#fff',
                '&:hover': { filter: 'brightness(1.15)' },
                '&.Mui-disabled': { background: alpha('#fff', 0.05), color: alpha('#fff', 0.3) },
              }}>
              {pool.isGraduated ? 'Graduated ✓' : pool.isActive ? 'Buy' : 'Filled'}
            </Button>
            {pool.isActive && !pool.isGraduated && (
              <Button variant="outlined"
                onClick={() => onSell(pool)}
                sx={{ fontWeight: 700, py: 1.2, borderRadius: 2, minWidth: 72,
                  borderColor: alpha('#ff5252', 0.5), color: '#ff5252',
                  '&:hover': { background: alpha('#ff5252', 0.08), borderColor: '#ff5252' },
                }}>
                Sell
              </Button>
            )}
          </Box>
        )}

        {/* Share row */}
        <Box sx={{ mt: 1, display: 'flex', gap: 0.5 }}>
          <Button
            size="small" variant="text"
            component="a"
            href={buildShareUrl(pool)}
            target="_blank"
            rel="noopener noreferrer"
            startIcon={<ShareIcon sx={{ fontSize: 13 }} />}
            sx={{
              flex: 1, fontSize: '0.72rem', letterSpacing: 0.3,
              color: alpha('#fff', 0.35), minWidth: 0,
              '&:hover': { color: '#1da1f2', background: alpha('#1da1f2', 0.07) },
            }}
          >
            Share on X
          </Button>
          <CopyPostButton pool={pool} size="small" />
        </Box>

        {/* PnL / position strip */}
        <PositionBadge pool={pool} onSell={onSell} />
      </Paper>
    </motion.div>
  );
}

// ─── Sell dialog ─────────────────────────────────────────────────────────────
function SellDialog({ open, pool, onClose, onSuccess }) {
  const { isConnected, isICWallet, principalText } = useWallet();
  const [amount, setAmount]   = useState('');
  const [selling, setSelling] = useState(false);
  const [error, setError]     = useState(null);
  const [txResult, setTxResult] = useState(null);
  const [position, setPosition] = useState(null);
  const [loadingPos, setLoadingPos] = useState(false);

  const curMeta   = payCurrencyMeta(pool?.payCurrency);
  const ttMeta    = tokenTypeMeta(pool?.tokenType);
  // tokensHeld is stored in bonding-curve units (amountPaid / price), NOT ledger base units
  const tokenAmt  = Math.floor(parseFloat(amount || 0));
  const price     = pool ? currentPrice(pool) : 0;
  const refundOut = tokenAmt * price;

  // Load position whenever dialog opens
  useEffect(() => {
    if (!open || !pool || !isConnected) { setPosition(null); return; }
    setLoadingPos(true);
    ccService.getBuyerPosition(pool.id)
      .then(setPosition)
      .catch(() => setPosition(null))
      .finally(() => setLoadingPos(false));
  }, [open, pool?.id, isConnected, principalText]);

  function reset() { setAmount(''); setError(null); setTxResult(null); setSelling(false); setPosition(null); }
  function handleClose() { reset(); onClose(); }

  async function handleSell() {
    if (!isConnected || !isICWallet) {
      setError('Connect an ICP wallet to sell.');
      return;
    }
    if (!position || position.tokensHeld === 0) {
      setError('No recorded position. Only purchases made after the sell feature was enabled are trackable.');
      return;
    }
    if (tokenAmt > position.tokensHeld) {
      setError('Amount exceeds your balance.');
      return;
    }
    setSelling(true); setError(null);
    try {
      const refund = await ccService.sellFairLaunch(pool, tokenAmt);
      setTxResult(refund);
      onSuccess?.();
    } catch (e) {
      setError(e.message || 'Sell failed.');
    } finally {
      setSelling(false);
    }
  }

  if (!pool) return null;
  const heldDisplay = position
    ? fmtTokens(position.tokensHeld)
    : loadingPos ? '…' : '0';

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}>
      <DialogTitle sx={{ pb: 1 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Box sx={{ fontSize: '1.4rem' }}>{ttMeta.emoji}</Box>
          Sell {pool.symbol}
          <Chip label={`Balance: ${heldDisplay}`} size="small"
            sx={{ ml: 'auto', height: 20, fontSize: '0.68rem', fontWeight: 700,
              background: alpha('#ff5252', 0.15), color: '#ff5252',
              border: `1px solid ${alpha('#ff5252', 0.3)}` }} />
        </Box>
      </DialogTitle>
      <DialogContent>
        {txResult !== null ? (
          <Box sx={{ textAlign: 'center', py: 2 }}>
            <CheckCircleIcon sx={{ fontSize: 56, color: '#00c853', mb: 1 }} />
            <Typography variant="h6" sx={{ fontWeight: 700, mb: 0.5 }}>Sold!</Typography>
            <Typography color="text.secondary">
              You received <strong style={{ color: curMeta.color ?? '#00d4ff' }}>
                {fmtUnits(txResult, curMeta.decimals, curMeta.suffix)}
              </strong>
            </Typography>
          </Box>
        ) : (
          <>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              Sell back to the bonding curve at the current price.
              Tokens return to the pool and the price falls slightly.
            </Typography>
            <TextField
              autoFocus fullWidth label={`${pool.symbol} Amount`} type="number"
              value={amount} onChange={e => setAmount(e.target.value)}
              InputProps={{ endAdornment: <InputAdornment position="end">{pool.symbol}</InputAdornment> }}
              inputProps={{ min: 0, step: 1 }}
              sx={{ mb: 2 }}
            />
            {tokenAmt > 0 && (
              <Box sx={{ p: 2, borderRadius: 2, background: alpha('#ff5252', 0.05),
                border: `1px solid ${alpha('#ff5252', 0.15)}`, mb: 2 }}>
                {[
                  ['Current price', fmtUnits(price, curMeta.decimals, curMeta.suffix), null],
                  ['You receive',   fmtUnits(refundOut, curMeta.decimals, curMeta.suffix), '#00c853'],
                ].map(([label, val, color]) => (
                  <Box key={label} sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
                    <Typography variant="body2" color="text.secondary">{label}</Typography>
                    <Typography variant="body2" sx={color ? { fontWeight: 700, color } : {}}>{val}</Typography>
                  </Box>
                ))}
              </Box>
            )}
            {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}
          </>
        )}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        {txResult !== null ? (
          <Button fullWidth variant="contained" onClick={handleClose}
            sx={{ background: 'linear-gradient(135deg, #00c853, #69f0ae)', color: '#000', fontWeight: 700 }}>
            Close
          </Button>
        ) : (
          <>
            <Button onClick={handleClose} color="inherit">Cancel</Button>
            <Button variant="contained" disabled={selling || tokenAmt <= 0} onClick={handleSell}
              sx={{ fontWeight: 700, background: 'linear-gradient(135deg, #ff5252, #ff1744)',
                '&:hover': { filter: 'brightness(1.15)' } }}>
              {selling ? 'Processing…' : `Sell ${pool.symbol}`}
            </Button>
          </>
        )}
      </DialogActions>
    </Dialog>
  );
}

// ─── Buy dialog ───────────────────────────────────────────────────────────────
function BuyDialog({ open, pool, onClose, onSuccess }) {
  const { isConnected, isICWallet, principalText } = useWallet();
  const [amount, setAmount]   = useState('');
  const [buying, setBuying]   = useState(false);
  const [error, setError]     = useState(null);
  const [txResult, setTxResult] = useState(null);

  const curMeta   = payCurrencyMeta(pool?.payCurrency);
  const ttMeta    = tokenTypeMeta(pool?.tokenType);
  const amountUnits = Math.floor(parseFloat(amount || 0) * Math.pow(10, curMeta.decimals));
  const price       = pool ? currentPrice(pool) : 0;
  const tokensOut   = pool ? tokensForAmount(pool, amountUnits) : 0;
  const newRaised   = pool ? pool.raisedAmountE8s + amountUnits : 0;
  const newPrice    = pool
    ? pool.basePriceE8s + Math.floor(newRaised * pool.basePriceE8s / Math.max(pool.targetAmountE8s, 1))
    : 0;
  const priceImpact = price > 0 ? ((newPrice - price) / price * 100).toFixed(2) : '0.00';

  function reset() { setAmount(''); setError(null); setTxResult(null); setBuying(false); }
  function handleClose() { reset(); onClose(); }

  async function handleBuy() {
    if (!isConnected || !isICWallet) {
      setError('Connect an ICP wallet (Internet Identity or Plug) to buy.');
      return;
    }
    setBuying(true); setError(null);
    try {
      const received = await ccService.approveAndBuyFairLaunch(pool, amountUnits);
      setTxResult(received);
      onSuccess?.();
    } catch (e) {
      setError(e.message || 'Transaction failed.');
    } finally {
      setBuying(false);
    }
  }

  if (!pool) return null;

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}>
      <DialogTitle sx={{ pb: 1 }}>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          <Box sx={{ fontSize: '1.4rem' }}>{ttMeta.emoji}</Box>
          Buy {pool.symbol}
          <Chip label={ttMeta.label} size="small"
            sx={{ ml: 'auto', height: 20, fontSize: '0.68rem', fontWeight: 700,
              background: alpha(ttMeta.color, 0.15), color: ttMeta.color,
              border: `1px solid ${alpha(ttMeta.color, 0.3)}` }} />
        </Box>
      </DialogTitle>
      <DialogContent>
        {txResult !== null ? (
          <Box sx={{ textAlign: 'center', py: 2 }}>
            <CheckCircleIcon sx={{ fontSize: 56, color: '#00c853', mb: 1 }} />
            <Typography variant="h6" sx={{ fontWeight: 700, mb: 0.5 }}>Purchase successful!</Typography>
            <Typography color="text.secondary" sx={{ mb: 2 }}>
              You received <strong style={{ color: ttMeta.color }}>{fmtTokens(txResult)} {pool.symbol}</strong>
            </Typography>
            <Box sx={{ display: 'flex', gap: 1, justifyContent: 'center' }}>
              <Button
                component="a"
                href={buildShareUrl(pool, txResult)}
                target="_blank"
                rel="noopener noreferrer"
                variant="outlined"
                size="small"
                startIcon={<ShareIcon sx={{ fontSize: 14 }} />}
                sx={{
                  borderColor: alpha('#1da1f2', 0.5), color: '#1da1f2', fontWeight: 700,
                  '&:hover': { background: alpha('#1da1f2', 0.08), borderColor: '#1da1f2' },
                }}
              >
                Share on X
              </Button>
              <CopyPostButton pool={pool} tokensReceived={txResult} />
            </Box>
          </Box>
        ) : (
          <>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              Price rises linearly as {curMeta.label} is raised. Early buyers get the best price.
            </Typography>
            <TextField
              autoFocus fullWidth label={`${curMeta.label} Amount`} type="number"
              value={amount} onChange={e => setAmount(e.target.value)}
              InputProps={{ endAdornment: <InputAdornment position="end">{curMeta.suffix}</InputAdornment> }}
              inputProps={{ min: 0, step: Math.pow(10, -Math.min(curMeta.decimals, 6)) }}
              sx={{ mb: 2 }}
            />
            {amountUnits > 0 && (
              <Box sx={{ p: 2, borderRadius: 2, background: alpha(ttMeta.color, 0.05),
                border: `1px solid ${alpha(ttMeta.color, 0.15)}`, mb: 2 }}>
                {[
                  ['Tokens received', `${fmtTokens(tokensOut)} ${pool.symbol}`, ttMeta.color],
                  ['Current price',   fmtUnits(price, curMeta.decimals, curMeta.suffix), null],
                  ['Price after buy', `${fmtUnits(newPrice, curMeta.decimals, curMeta.suffix)} (+${priceImpact}%)`, '#f7931a'],
                ].map(([label, val, color]) => (
                  <Box key={label} sx={{ display: 'flex', justifyContent: 'space-between', mb: 0.5 }}>
                    <Typography variant="body2" color="text.secondary">{label}</Typography>
                    <Typography variant="body2" sx={color ? { fontWeight: 700, color } : {}}>
                      {val}
                    </Typography>
                  </Box>
                ))}
              </Box>
            )}
            {error && <Alert severity="error" sx={{ mb: 2 }}>{error}</Alert>}
            <Typography variant="caption" color="text.secondary">
              You need to approve this canister to spend {curMeta.label} on your behalf.
              The approval and transfer happen in two steps automatically.
            </Typography>
          </>
        )}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        {txResult !== null ? (
          <Button fullWidth variant="contained" onClick={handleClose}
            sx={{ background: `linear-gradient(135deg, ${ttMeta.color}, ${alpha(ttMeta.color, 0.6)})`, fontWeight: 700 }}>
            Close
          </Button>
        ) : (
          <>
            <Button onClick={handleClose} color="inherit">Cancel</Button>
            <Button variant="contained" disabled={buying || amountUnits <= 0} onClick={handleBuy}
              sx={{ fontWeight: 700,
                background: `linear-gradient(135deg, ${ttMeta.color}, ${alpha(ttMeta.color, 0.6)})`,
                '&:hover': { filter: 'brightness(1.15)' } }}>
              {buying ? 'Processing…' : `Buy ${pool.symbol}`}
            </Button>
          </>
        )}
      </DialogActions>
    </Dialog>
  );
}

// ─── Graduate dialog ──────────────────────────────────────────────────────────
function GraduateDialog({ open, pool, onClose, onSuccess }) {
  const [graduating, setGraduating] = useState(false);
  const [error, setError]           = useState(null);
  const [result, setResult]         = useState(null);

  const ttMeta = tokenTypeMeta(pool?.tokenType);

  async function handleGraduate() {
    setGraduating(true); setError(null);
    try {
      const info = await ccService.graduateFairLaunch(pool.id);
      setResult(info);
      onSuccess?.();
    } catch (e) {
      setError(e.message || 'Graduation failed.');
    } finally {
      setGraduating(false);
    }
  }

  if (!pool) return null;

  return (
    <Dialog open={open} onClose={onClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}>
      <DialogTitle>Graduate {pool.symbol}</DialogTitle>
      <DialogContent>
        {result ? (
          <Box sx={{ textAlign: 'center', py: 2 }}>
            <CheckCircleIcon sx={{ fontSize: 56, color: '#00c853', mb: 1 }} />
            <Typography variant="h6" sx={{ fontWeight: 700, mb: 1 }}>Graduation successful!</Typography>
            <Typography variant="caption" color="text.secondary" sx={{ wordBreak: 'break-all' }}>
              {result}
            </Typography>
          </Box>
        ) : (
          <>
            <Alert severity="info" sx={{ mb: 2 }}>
              This will deploy <strong>{pool.symbol}</strong> as a <strong>{ttMeta.label}</strong> token on-chain.
              The raised funds stay in the Zenlaunch treasury and will be routed to the DEX.
            </Alert>
            {error && <Alert severity="error">{error}</Alert>}
          </>
        )}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        {result ? (
          <Button fullWidth variant="contained" onClick={onClose}
            sx={{ background: 'linear-gradient(135deg, #00c853, #69f0ae)', color: '#000', fontWeight: 700 }}>
            Done
          </Button>
        ) : (
          <>
            <Button onClick={onClose} color="inherit" disabled={graduating}>Cancel</Button>
            <Button variant="contained" disabled={graduating} onClick={handleGraduate}
              startIcon={<OpenInNewIcon />}
              sx={{ fontWeight: 700, background: 'linear-gradient(135deg, #00c853, #69f0ae)', color: '#000',
                '&:hover': { filter: 'brightness(0.9)' } }}>
              {graduating ? 'Deploying…' : 'Deploy Token'}
            </Button>
          </>
        )}
      </DialogActions>
    </Dialog>
  );
}

// ─── Create pool dialog ───────────────────────────────────────────────────────
const DEFAULTS = {
  name: '', symbol: '', description: '', imageUrl: '',
  totalSupply: '1000000000', targetAmount: '100',
  tokenType: 'ICRC', payCurrency: 'ICP', tokenDecimals: '8',
  btcDivisibility: '', solMintAuthority: '', premineAddress: '',
};

function CreateDialog({ open, onClose, onCreated }) {
  const [form, setForm]         = useState(DEFAULTS);
  const [creating, setCreating] = useState(false);
  const [error, setError]       = useState(null);

  const set = k => e => setForm(f => ({ ...f, [k]: e.target.value }));
  const curMeta = payCurrencyMeta(form.payCurrency);
  const ttMeta  = tokenTypeMeta(form.tokenType);

  const autoPrice = form.totalSupply && form.targetAmount
    ? Math.max(1, Math.floor((parseFloat(form.targetAmount) * Math.pow(10, curMeta.decimals)) / parseFloat(form.totalSupply)))
    : 0;

  async function handleCreate() {
    if (!form.name || !form.symbol) { setError('Name and symbol are required.'); return; }
    setError(null); setCreating(true);
    try {
      const id = await ccService.createFairLaunch({
        name:             form.name.trim(),
        symbol:           form.symbol.trim().toUpperCase(),
        description:      form.description.trim(),
        imageUrl:         form.imageUrl.trim(),
        totalSupply:      Math.floor(parseFloat(form.totalSupply)),
        targetAmountE8s:  Math.floor(parseFloat(form.targetAmount) * Math.pow(10, curMeta.decimals)),
        basePriceE8s:     autoPrice,
        tokenType:        form.tokenType,
        payCurrency:      form.payCurrency,
        tokenDecimals:    parseInt(form.tokenDecimals, 10),
        btcDivisibility:  form.btcDivisibility ? parseInt(form.btcDivisibility, 10) : null,
        solMintAuthority: form.solMintAuthority || null,
        premineAddress:   form.premineAddress   || null,
      });
      onCreated?.(id);
      setForm(DEFAULTS);
      onClose();
    } catch (e) {
      setError(e.message || 'Failed to create pool.');
    } finally {
      setCreating(false);
    }
  }

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}>
      <DialogTitle sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
        <AddIcon sx={{ color: '#00d4ff' }} /> Create Fair Launch Pool
      </DialogTitle>
      <DialogContent>
        <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
          Launch your token with a bonding curve. Select the target blockchain and payment currency.
        </Typography>
        <Grid container spacing={2}>
          {/* Token type */}
          <Grid item xs={12}>
            <Typography variant="caption" color="text.secondary" sx={{ mb: 1, display: 'block' }}>
              Token Chain & Type
            </Typography>
            <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 1 }}>
              {TOKEN_TYPES.map(tt => (
                <Chip key={tt.key} label={`${tt.emoji} ${tt.label}`} clickable
                  variant={form.tokenType === tt.key ? 'filled' : 'outlined'}
                  onClick={() => setForm(f => ({
                    ...f, tokenType: tt.key,
                    tokenDecimals: tt.key === 'ERC20' ? '18' : tt.key === 'SolanaSPL' ? '9' : '8',
                  }))}
                  sx={form.tokenType === tt.key
                    ? { background: alpha(tt.color, 0.2), color: tt.color,
                        border: `1px solid ${alpha(tt.color, 0.5)}`, fontWeight: 700 }
                    : { borderColor: alpha('#fff', 0.12), color: 'text.secondary' }} />
              ))}
            </Box>
          </Grid>

          {/* Payment currency */}
          <Grid item xs={12}>
            <Typography variant="caption" color="text.secondary" sx={{ mb: 1, display: 'block' }}>
              Payment Currency (what buyers spend)
            </Typography>
            <Box sx={{ display: 'flex', gap: 1 }}>
              {PAY_CURRENCIES.map(cur => (
                <Chip key={cur.key} label={cur.label} clickable
                  variant={form.payCurrency === cur.key ? 'filled' : 'outlined'}
                  onClick={() => setForm(f => ({ ...f, payCurrency: cur.key }))}
                  sx={form.payCurrency === cur.key
                    ? { background: alpha(cur.color, 0.2), color: cur.color,
                        border: `1px solid ${alpha(cur.color, 0.5)}`, fontWeight: 700 }
                    : { borderColor: alpha('#fff', 0.12), color: 'text.secondary' }} />
              ))}
            </Box>
          </Grid>

          <Grid item xs={12}><Divider sx={{ borderColor: alpha('#fff', 0.07) }} /></Grid>

          {/* Name & Symbol */}
          <Grid item xs={8}>
            <TextField fullWidth label="Token Name" value={form.name} onChange={set('name')}
              placeholder="My Awesome Token" required />
          </Grid>
          <Grid item xs={4}>
            <TextField fullWidth label="Symbol" value={form.symbol} onChange={set('symbol')}
              placeholder="MAT" required inputProps={{ maxLength: 8 }} />
          </Grid>

          {/* Description */}
          <Grid item xs={12}>
            <TextField fullWidth multiline rows={2} label="Description" value={form.description}
              onChange={set('description')} placeholder="Describe your token…" />
          </Grid>

          {/* Image URL */}
          <Grid item xs={12}>
            <TextField fullWidth label="Image URL (optional)" value={form.imageUrl}
              onChange={set('imageUrl')} placeholder="https://…" />
          </Grid>

          {/* Supply & target */}
          <Grid item xs={6}>
            <TextField fullWidth label="Total Supply" type="number" value={form.totalSupply}
              onChange={set('totalSupply')} inputProps={{ min: 1 }}
              helperText="Tokens to distribute" />
          </Grid>
          <Grid item xs={6}>
            <TextField fullWidth label={`Raise Target (${curMeta.suffix})`} type="number"
              value={form.targetAmount} onChange={set('targetAmount')}
              inputProps={{ min: 0 }}
              helperText={`Total ${curMeta.suffix} to raise`} />
          </Grid>

          {/* Decimals */}
          <Grid item xs={4}>
            <TextField fullWidth label="Token Decimals" type="number" value={form.tokenDecimals}
              onChange={set('tokenDecimals')} inputProps={{ min: 0, max: 18 }} />
          </Grid>

          {/* BTC-specific: divisibility + premine address */}
          {BTC_TYPES.has(form.tokenType) && (
            <>
              {form.tokenType === 'BitcoinRune' && (
                <Grid item xs={4}>
                  <TextField fullWidth label="Divisibility (0-38)" type="number"
                    value={form.btcDivisibility} onChange={set('btcDivisibility')}
                    inputProps={{ min: 0, max: 38 }}
                    helperText="Rune decimal places" />
                </Grid>
              )}
              <Grid item xs={form.tokenType === 'BitcoinRune' ? 12 : 8}>
                <TextField fullWidth label="Premine BTC Address" value={form.premineAddress}
                  onChange={set('premineAddress')} placeholder="bc1p… or bc1q…"
                  helperText="Bitcoin address to receive premine" />
              </Grid>
            </>
          )}

          {/* SPL-specific: mint authority */}
          {form.tokenType === SPL_TYPE && (
            <Grid item xs={8}>
              <TextField fullWidth label="Mint Authority (Solana wallet, optional)"
                value={form.solMintAuthority} onChange={set('solMintAuthority')}
                placeholder="Base58 Solana address"
                helperText="Defaults to platform key if blank" />
            </Grid>
          )}

          {/* Price preview */}
          <Grid item xs={12}>
            <Box sx={{ p: 2, borderRadius: 2,
              background: alpha(ttMeta.color, 0.06), border: `1px solid ${alpha(ttMeta.color, 0.2)}` }}>
              <Typography variant="body2" sx={{ fontWeight: 700, mb: 0.5, color: ttMeta.color }}>
                {ttMeta.emoji} {ttMeta.label} · Paid in {curMeta.label}
              </Typography>
              <Typography variant="body2" sx={{ fontWeight: 700, mb: 0.3 }}>
                Starting price: {fmtUnits(autoPrice, curMeta.decimals, curMeta.suffix)}/token
              </Typography>
              <Typography variant="caption" color="text.secondary">
                Price doubles linearly from start to fill. Graduates to Zenswap DEX when target is reached.
              </Typography>
            </Box>
          </Grid>
        </Grid>
        {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={onClose} color="inherit">Cancel</Button>
        <Button variant="contained" disabled={creating} onClick={handleCreate}
          startIcon={<RocketLaunchIcon />}
          sx={{ fontWeight: 700, background: `linear-gradient(135deg, ${ttMeta.color}, ${alpha(ttMeta.color, 0.6)})`,
            '&:hover': { filter: 'brightness(1.15)' } }}>
          {creating ? 'Creating…' : 'Launch Pool'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────
export default function FairLaunch() {
  const { isConnected, principalText } = useWallet();
  const [pools, setPools]           = useState([]);
  const [loading, setLoading]       = useState(true);
  const [buyPool, setBuyPool]       = useState(null);
  const [graduatePool, setGraduate] = useState(null);
  const [sellPool, setSellPool]     = useState(null);   // pool object
  const [createOpen, setCreate]     = useState(false);
  const [filter, setFilter]         = useState('active');
  const [chainFilter, setChainFilter] = useState('all');

  const loadPools = useCallback(async () => {
    setLoading(true);
    try {
      const data = await ccService.getFairLaunchPools();
      setPools(data.sort((a, b) => b.createdAt - a.createdAt));
    } catch (e) {
      console.error('getFairLaunchPools:', e);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { loadPools(); }, [loadPools]);

  const CHAINS = ['all', 'ICP', 'Bitcoin', 'Solana', 'Ethereum'];

  const displayed = pools.filter(p => {
    const ttm = tokenTypeMeta(p.tokenType);
    const chainOk = chainFilter === 'all' || ttm.chain === chainFilter;
    const statusOk = filter === 'all' ? true
      : filter === 'active'    ? (p.isActive && !p.isGraduated)
      : filter === 'graduated' ? p.isGraduated
      : filter === 'filled'    ? (!p.isActive && !p.isGraduated)
      : true;
    return chainOk && statusOk;
  });

  const activeCount    = pools.filter(p => p.isActive && !p.isGraduated).length;
  const graduatedCount = pools.filter(p => p.isGraduated).length;
  const filledCount    = pools.filter(p => !p.isActive && !p.isGraduated).length;

  const CHAIN_COLORS = { ICP: '#29b6f6', Bitcoin: '#f7931a', Solana: '#9945ff', Ethereum: '#627eea' };

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      {/* Header */}
      <Box sx={{ mb: 5 }}>
        <motion.div initial={{ opacity: 0, y: -20 }} animate={{ opacity: 1, y: 0 }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 1 }}>
            <RocketLaunchIcon sx={{ fontSize: 38, color: '#00d4ff' }} />
            <Typography variant="h3" sx={{ fontWeight: 900, letterSpacing: -1,
              background: 'linear-gradient(135deg, #00d4ff, #7c4dff)',
              WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
              Fair Launch
            </Typography>
          </Box>
          <Typography color="text.secondary" sx={{ maxWidth: 620, mb: 3 }}>
            Community-driven token launches across ICP, Bitcoin (Rune · BRC-20 · Alkane), Solana SPL,
            and Ethereum ERC-20 — powered by a linear bonding curve. Early buyers get the best price.
            Pools graduate to Zenswap DEX once the target is reached.
          </Typography>
        </motion.div>

        {/* Stats */}
        <Box sx={{ display: 'flex', gap: 2, flexWrap: 'wrap', mb: 3 }}>
          {[
            { label: 'Active',     value: activeCount },
            { label: 'Graduated',  value: graduatedCount },
            { label: 'Filled',     value: filledCount },
          ].map(({ label, value }) => (
            <Box key={label} sx={{ px: 2.5, py: 1.5, borderRadius: 2,
              background: alpha('#00d4ff', 0.06), border: `1px solid ${alpha('#00d4ff', 0.15)}` }}>
              <Typography variant="caption" color="text.secondary" display="block">{label}</Typography>
              <Typography variant="h6" sx={{ fontWeight: 800, color: '#00d4ff' }}>{value}</Typography>
            </Box>
          ))}
        </Box>

        {/* Chain filter */}
        <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', mb: 1.5 }}>
          {CHAINS.map(c => (
            <Chip key={c} label={c === 'all' ? 'All Chains' : c} clickable
              variant={chainFilter === c ? 'filled' : 'outlined'}
              onClick={() => setChainFilter(c)}
              sx={chainFilter === c
                ? { background: alpha(CHAIN_COLORS[c] || '#00d4ff', 0.2),
                    color: CHAIN_COLORS[c] || '#00d4ff',
                    border: `1px solid ${alpha(CHAIN_COLORS[c] || '#00d4ff', 0.5)}`, fontWeight: 700 }
                : { borderColor: alpha('#fff', 0.12), color: 'text.secondary' }} />
          ))}
        </Box>

        {/* Status filter + controls */}
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, flexWrap: 'wrap' }}>
          {[
            { key: 'active',    label: `Active (${activeCount})` },
            { key: 'filled',    label: `Filled (${filledCount})` },
            { key: 'graduated', label: `Graduated (${graduatedCount})` },
            { key: 'all',       label: `All (${pools.length})` },
          ].map(({ key, label }) => (
            <Chip key={key} label={label} clickable size="small"
              variant={filter === key ? 'filled' : 'outlined'}
              onClick={() => setFilter(key)}
              sx={filter === key
                ? { background: alpha('#00d4ff', 0.18), color: '#00d4ff',
                    border: `1px solid ${alpha('#00d4ff', 0.4)}`, fontWeight: 700 }
                : { borderColor: alpha('#fff', 0.1), color: 'text.secondary' }} />
          ))}
          <Box sx={{ flexGrow: 1 }} />
          <Tooltip title="Refresh">
            <IconButton size="small" onClick={loadPools} sx={{ color: 'text.secondary' }}>
              <RefreshIcon />
            </IconButton>
          </Tooltip>
          {isConnected && (
            <Button variant="outlined" startIcon={<AddIcon />} onClick={() => setCreate(true)}
              sx={{ borderColor: alpha('#7c4dff', 0.4), color: '#7c4dff', fontWeight: 700,
                '&:hover': { borderColor: '#7c4dff', background: alpha('#7c4dff', 0.08) } }}>
              Create Pool
            </Button>
          )}
        </Box>
      </Box>

      {/* Grid */}
      {loading ? (
        <Grid container spacing={3}>
          {[...Array(6)].map((_, i) => (
            <Grid key={i} item xs={12} sm={6} md={4}>
              <Skeleton variant="rounded" height={420} sx={{ bgcolor: alpha('#fff', 0.04), borderRadius: 3 }} />
            </Grid>
          ))}
        </Grid>
      ) : displayed.length === 0 ? (
        <Box sx={{ textAlign: 'center', py: 12 }}>
          <RocketLaunchIcon sx={{ fontSize: 72, color: alpha('#00d4ff', 0.15), mb: 2 }} />
          <Typography variant="h5" sx={{ fontWeight: 700, mb: 1, color: alpha('#fff', 0.4) }}>
            No pools here yet
          </Typography>
          {isConnected && filter === 'active' && chainFilter === 'all' && (
            <Button variant="contained" startIcon={<RocketLaunchIcon />} onClick={() => setCreate(true)}
              sx={{ fontWeight: 700, mt: 2, background: 'linear-gradient(135deg, #00d4ff, #7c4dff)' }}>
              Launch First Pool
            </Button>
          )}
        </Box>
      ) : (
        <Grid container spacing={3}>
          {displayed.map(pool => (
            <Grid key={pool.id} item xs={12} sm={6} md={4} lg={3}>
              <PoolCard pool={pool} onBuy={setBuyPool} onGraduate={setGraduate}
                onSell={(p) => setSellPool(p)}
                identity={principalText} />
            </Grid>
          ))}
        </Grid>
      )}

      {/* Dialogs */}
      <BuyDialog open={Boolean(buyPool)} pool={buyPool}
        onClose={() => setBuyPool(null)}
        onSuccess={() => { setBuyPool(null); loadPools(); }} />
      <SellDialog open={Boolean(sellPool)} pool={sellPool ?? null}
        onClose={() => setSellPool(null)}
        onSuccess={() => { setSellPool(null); loadPools(); }} />
      <GraduateDialog open={Boolean(graduatePool)} pool={graduatePool}
        onClose={() => setGraduate(null)}
        onSuccess={() => { setGraduate(null); loadPools(); }} />
      <CreateDialog open={createOpen} onClose={() => setCreate(false)}
        onCreated={() => loadPools()} />
    </Container>
  );
}

