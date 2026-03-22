import React, { useState, useCallback, useEffect } from 'react';
import {
  Box, Typography, TextField, Button, CircularProgress, Alert,
  LinearProgress, InputAdornment, Chip, Tooltip, Collapse, Paper,
  IconButton,
} from '@mui/material';
import SwapHorizIcon from '@mui/icons-material/SwapHoriz';
import SwapVertIcon from '@mui/icons-material/SwapVert';
import RouteIcon from '@mui/icons-material/AltRoute';
import CheckCircleIcon from '@mui/icons-material/CheckCircle';
import SettingsIcon from '@mui/icons-material/Settings';
import { alpha } from '@mui/material/styles';
import { ccService } from '../services/ccService';
import SwapTokenSelectModal from './SwapTokenSelectModal';
import { useWallet } from '../hooks/useWallet';

// Tokens that route through the cross-chain bridge (require extra address input)
const SPL_TOKENS  = new Set([
  'JUP', 'BONK', 'WIF', 'RAY',
  'USDC', 'USDT', 'PYTH', 'ORCA', 'JTO', 'POPCAT',
  'FARTCOIN', 'TRUMP', 'MELANIA', 'AI16Z', 'PENGU', 'PNUT',
  'CHILLGUY', 'MOODENG', 'GIGACHAD', 'GOAT', 'ZEREBRO', 'GRIFFAIN', 'SIGMA', 'DOGGO',
]);
const ERC20_TOKENS = new Set([
  'ETH', 'USDT', 'USDC', 'WBTC', 'LINK', 'UNI', 'PEPE', 'SHIB',
  'POL', 'ARB', 'AAVE', 'MKR', 'LDO', 'ENS', 'CRV', 'IMX',
  'GRT', 'SNX', '1INCH', 'BAT', 'COMP', 'SAND', 'MANA', 'APE', 'DYDX', 'RNDR',
]);
// Rune tokens: symbol → on-chain runeId (block:txIndex)
const RUNE_TOKENS = new Map([
  ['DOG',       '840000:3'   ],
  ['RSIC',      '840000:28'  ],
  ['FEHU',      '840000:1'   ],
  ['UNCOMMGDS', '1:0'        ],
  ['NTESLA',    '844462:155' ],
  ['SWAPNET',   '840785:435' ],
  ['RUNI',      '840035:1060'],
  ['DGBTC',     '846326:1291'],
]);
// BRC-20 tickers recognised by the swap canister
const BRC20_SYMBOLS = new Set(['ORDI', 'SATS', 'RATS', 'MEME', 'NALS']);
// All Bitcoin-side tokens (BTC + named Runes + BRC-20)
const BTC_TOKENS    = new Set(['BTC', ...RUNE_TOKENS.keys(), ...BRC20_SYMBOLS]);

// Does this token require the user to supply an external wallet address for bridging?
function needsExtAddr(symbol) {
  return SPL_TOKENS.has(symbol) || ERC20_TOKENS.has(symbol) || symbol === 'BTC';
}

function isCrossChain(symbol) {
  return SPL_TOKENS.has(symbol) || ERC20_TOKENS.has(symbol) || BTC_TOKENS.has(symbol);
}

function chainLabel(symbol) {
  if (SPL_TOKENS.has(symbol))    return 'Solana SPL';
  if (ERC20_TOKENS.has(symbol))  return 'Ethereum ERC-20';
  if (RUNE_TOKENS.has(symbol))   return 'Bitcoin Rune';
  if (BRC20_SYMBOLS.has(symbol)) return 'Bitcoin BRC-20';
  if (symbol === 'BTC')          return 'Bitcoin';
  return 'IC';
}

export default function ZenswapPanel({ principal }) {
  const { ethWallet, solAddress } = useWallet();

  const [fromToken,   setFrom]      = useState('ICP');
  const [toToken,     setTo]        = useState('ckBTC');
  const [amountStr,   setAmount]    = useState('');
  const [extAddr,     setExtAddr]   = useState('');   // external chain address (SPL/ERC-20)
  const [quote,       setQuote]     = useState(null);
  const [hops,        setHops]      = useState([]);
  const [quoting,     setQuoting]   = useState(false);
  const [swapping,    setSwapping]  = useState(false);
  const [swapMode,    setSwapMode]  = useState(null); // 'kong' | 'best'
  const [swapResult,  setSRes]      = useState(null);
  const [bridgeOpId,  setBridgeOp]  = useState(null); // pending cross-chain op
  const [error,       setError]     = useState(null);
  const [fromOpen,    setFromOpen]  = useState(false);
  const [toOpen,      setToOpen]    = useState(false);
  // Slippage + deadline settings
  const [showSettings, setShowSettings] = useState(false);
  const [slippage,     setSlippage]     = useState('0.5');   // percent, default 0.5%
  const [deadline,     setDeadline]     = useState('20');    // minutes
  // Balance of the from-token for the connected wallet
  const [fromBalance,  setFromBalance]  = useState(null);   // in base units
  const [balLoading,   setBalLoading]   = useState(false);
  const [btcDecimals,  setBtcDecimals]  = useState(8);      // decimals for current BTC-side fromToken

  const fromCrossChain = isCrossChain(fromToken);
  const isBtcNative    = RUNE_TOKENS.has(fromToken) || BRC20_SYMBOLS.has(fromToken);
  // Show balance for IC-native + Rune/BRC-20 (not for SPL / ERC-20 / raw BTC)
  const showBalance    = !!principal && !SPL_TOKENS.has(fromToken) && !ERC20_TOKENS.has(fromToken) && fromToken !== 'BTC';

  // Fetch balance whenever principal or fromToken changes
  useEffect(() => {
    if (!principal) { setFromBalance(null); return; }
    if (SPL_TOKENS.has(fromToken) || ERC20_TOKENS.has(fromToken) || fromToken === 'BTC') {
      setFromBalance(null); // can't fetch cross-chain balance from IC side
      return;
    }
    setBalLoading(true);
    if (RUNE_TOKENS.has(fromToken)) {
      const runeId = RUNE_TOKENS.get(fromToken);
      ccService.getUserBtcAddress(principal)
        .then(async (btcAddr) => {
          const runes = await ccService.getUserRunes(btcAddr);
          const match = runes.find(r => r.rune_id === runeId);
          if (match) {
            setBtcDecimals(Number(match.decimals));
            setFromBalance(Number(match.balance));
          } else {
            setFromBalance(0);
          }
        })
        .catch(() => setFromBalance(null))
        .finally(() => setBalLoading(false));
    } else if (BRC20_SYMBOLS.has(fromToken)) {
      ccService.getUserBtcAddress(principal)
        .then(async (btcAddr) => {
          const brc20s = await ccService.getUserBrc20(btcAddr);
          const match  = brc20s.find(t => t.ticker === fromToken);
          setBtcDecimals(0); // BRC-20 amounts are integers from indexer
          setFromBalance(match ? Number(match.available) : 0);
        })
        .catch(() => setFromBalance(null))
        .finally(() => setBalLoading(false));
    } else {
      // IC-native token
      ccService.getTokenBalance(fromToken, principal)
        .then(bal => setFromBalance(bal))
        .catch(() => setFromBalance(null))
        .finally(() => setBalLoading(false));
    }
  }, [principal, fromToken]);

  // Auto-fill extAddr from connected secondary wallet when token type matches
  useEffect(() => {
    if (SPL_TOKENS.has(fromToken) && solAddress && !extAddr) {
      setExtAddr(solAddress);
    } else if (ERC20_TOKENS.has(fromToken) && ethWallet?.address && !extAddr) {
      setExtAddr(ethWallet.address);
    }
  }, [fromToken, solAddress, ethWallet, extAddr]);

  const fetchQuote = useCallback(async () => {
    if (!amountStr || isNaN(parseFloat(amountStr))) return;
    setQuoting(true); setQuote(null); setError(null);
    try {
      const amountE8s = Math.floor(parseFloat(amountStr) * 1e8);
      // Get optimal hops from backend
      const hopPath = await ccService.computeSwapHops(fromToken, toToken);
      setHops(hopPath);
      // Get best quote
      const q = await ccService.getZenswapQuote(fromToken, toToken, amountE8s);
      setQuote(q);
    } catch (e) {
      setError(e.message);
    }
    setQuoting(false);
  }, [fromToken, toToken, amountStr]);

  // Shared preflight balance check for IC-native tokens
  const _icPreflightCheck = async (amountE8s) => {
    if (!fromCrossChain && principal) {
      try {
        const currentBal = await ccService.getTokenBalance(fromToken, principal);
        setFromBalance(currentBal);
        const ledgerFee = 10_000;
        const swapFee = Math.ceil(amountE8s * 0.005);
        const totalNeeded = amountE8s + swapFee + ledgerFee * 4;
        if (currentBal < totalNeeded) {
          const needed = ((totalNeeded - currentBal) / 1e8).toFixed(6);
          setError(`Insufficient ${fromToken}. You need ~${needed} more ${fromToken} (includes 0.5% swap fee + network fees).`);
          return false;
        }
      } catch (_) {}
    }
    return true;
  };

  // Fast path: KongSwap only, no quote aggregation
  const handleKongSwap = async () => {
    if (!amountStr || isNaN(parseFloat(amountStr))) return;
    setSwapping(true); setSwapMode('kong'); setError(null); setQuote(null);
    const amountE8s = Math.floor(parseFloat(amountStr) * 1e8);
    if (!(await _icPreflightCheck(amountE8s))) { setSwapping(false); setSwapMode(null); return; }
    try {
      const result = await ccService.zenswapSwapKongFast(fromToken, toToken, amountE8s);
      setSRes(result);
      if (principal) ccService.getTokenBalance(fromToken, principal).then(setFromBalance).catch(() => {});
    } catch (e) {
      setError(e.message);
    }
    setSwapping(false); setSwapMode(null);
  };

  // Best-quote path: aggregates all DEXes then auto-executes
  const handleBestQuoteSwap = async () => {
    if (!amountStr || isNaN(parseFloat(amountStr))) return;
    setSwapping(true); setSwapMode('best'); setError(null);
    const amountE8s = Math.floor(parseFloat(amountStr) * 1e8);
    if (!(await _icPreflightCheck(amountE8s))) { setSwapping(false); setSwapMode(null); return; }
    try {
      const hopPath = await ccService.computeSwapHops(fromToken, toToken);
      setHops(hopPath);
      const q = await ccService.getZenswapQuote(fromToken, toToken, amountE8s);
      setQuote(q);
      let result;
      if (hopPath.length > 2) {
        result = await ccService.zenswapMultiHop(amountE8s, hopPath);
      } else {
        result = await ccService.zenswapSwap(fromToken, toToken, amountE8s);
      }
      setSRes(result);
      if (principal) ccService.getTokenBalance(fromToken, principal).then(setFromBalance).catch(() => {});
    } catch (e) {
      setError(e.message);
    }
    setSwapping(false); setSwapMode(null);
  };

  // Legacy cross-chain / BTC swap handler (unchanged logic, renamed from handleSwap)
  const handleSwap = async () => {
    if (!quote) return;
    setSwapping(true); setError(null);
    const amountE8s = Math.floor(parseFloat(amountStr) * 1e8);
    try {
      if (fromCrossChain) {
        if (needsExtAddr(fromToken) && !extAddr) { setError('Enter your ' + chainLabel(fromToken) + ' address'); setSwapping(false); return; }
        let opId;
        if (SPL_TOKENS.has(fromToken)) {
          opId = await ccService.initiateSpLSwap(extAddr, fromToken, toToken, amountE8s);
        } else if (ERC20_TOKENS.has(fromToken)) {
          opId = await ccService.initiateErc20Swap(extAddr, fromToken, toToken, amountE8s);
        } else {
          const btcFrom = RUNE_TOKENS.has(fromToken) ? RUNE_TOKENS.get(fromToken) : fromToken;
          const btcTo   = RUNE_TOKENS.has(toToken)   ? RUNE_TOKENS.get(toToken)   : toToken;
          const result = await ccService.executeBitcoinSwap(amountE8s, btcFrom, btcTo);
          setSRes(result); setSwapping(false); return;
        }
        setBridgeOp(opId);
        setError(null);
      } else if (hops.length > 2) {
        const result = await ccService.zenswapMultiHop(amountE8s, hops);
        setSRes(result);
      } else {
        const result = await ccService.zenswapSwap(fromToken, toToken, amountE8s);
        setSRes(result);
      }
      if (!fromCrossChain && principal) {
        ccService.getTokenBalance(fromToken, principal).then(setFromBalance).catch(() => {});
      }
    } catch (e) {
      setError(e.message);
    }
    setSwapping(false);
  };

  const handleCompleteBridge = async () => {
    if (!bridgeOpId) return;
    setSwapping(true); setError(null);
    try {
      const result = SPL_TOKENS.has(fromToken) || ERC20_TOKENS.has(fromToken)
        ? await ccService.completeSpLSwap(bridgeOpId, toToken)
        : null;
      if (result) { setSRes(result); setBridgeOp(null); }
    } catch (e) {
      setError(e.message);
    }
    setSwapping(false);
  };

  const flip = () => {
    setFrom(toToken); setTo(fromToken);
    setQuote(null); setHops([]);
  };

  // ── Success screen ─────────────────────────────────────────────────────────
  if (swapResult) return (
    <Box textAlign="center" py={2}>
      <CheckCircleIcon sx={{ color: '#4caf50', fontSize: 40, mb: 1 }} />
      <Typography variant="h6" sx={{ color: '#00d4ff' }}>Swap complete!</Typography>
      <Typography variant="body2" color="text.secondary" mt={0.5}>
        {(swapResult.amountIn / 1e8).toFixed(6)} {fromToken}
        {' → '}
        {(swapResult.amountOut / 1e8).toFixed(6)} {toToken}
      </Typography>
      {swapResult.route?.length > 0 && (
        <Typography variant="caption" color="text.disabled" display="block" mt={0.5}>
          Route: {swapResult.route.join(' → ')} · Tx #{swapResult.txId}
        </Typography>
      )}
      <Box mt={2}>
        <Button size="small" onClick={() => { setSRes(null); setAmount(''); setQuote(null); setHops([]); }}>
          Swap Again
        </Button>
      </Box>
    </Box>
  );

  // ── Bridge pending screen ──────────────────────────────────────────────────
  if (bridgeOpId) return (
    <Box py={2}>
      <Alert severity="info" sx={{ mb: 2 }}>
        <Typography variant="body2" fontWeight={700}>Bridge in progress</Typography>
        <Typography variant="caption" display="block" mt={0.5}>
          Op ID: <code style={{ fontSize: 11 }}>{bridgeOpId}</code>
        </Typography>
        <Typography variant="caption" color="text.secondary" display="block" mt={0.5}>
          Send your {fromToken} to the address provided by the bridge. Once the transaction
          confirms on {chainLabel(fromToken)}, click "Complete Swap" below.
        </Typography>
      </Alert>
      {error && <Alert severity="error" sx={{ mb: 1, py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button size="small" variant="outlined" color="secondary" onClick={() => setBridgeOp(null)}>
          Cancel
        </Button>
        <Button size="small" variant="contained" color="primary"
          onClick={handleCompleteBridge} disabled={swapping}
          startIcon={swapping ? <CircularProgress size={14} /> : null}>
          {swapping ? 'Checking…' : 'Complete Swap'}
        </Button>
      </Box>
    </Box>
  );

  // ── Main swap UI ───────────────────────────────────────────────────────────
  return (
    <Box display="flex" flexDirection="column" gap={2}>

      {/* Settings toggle row */}
      <Box display="flex" justifyContent="flex-end">
        <Tooltip title="Slippage & deadline settings">
          <IconButton
            size="small"
            onClick={() => setShowSettings(v => !v)}
            sx={{ color: showSettings ? '#00d4ff' : 'text.secondary', opacity: 0.7 }}
          >
            <SettingsIcon fontSize="small" />
          </IconButton>
        </Tooltip>
      </Box>

      {/* Advanced settings panel */}
      <Collapse in={showSettings}>
        <Paper variant="outlined" sx={{ p: 1.5, borderRadius: 2, borderColor: '#1a2847', background: alpha('#00d4ff', 0.03) }}>
          <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={1}>
            SWAP SETTINGS
          </Typography>
          <Box display="flex" gap={2} flexWrap="wrap">
            <Box flex={1} minWidth={120}>
              <TextField
                size="small" fullWidth label="Slippage tolerance" type="number"
                value={slippage} onChange={e => setSlippage(e.target.value)}
                InputProps={{ endAdornment: <InputAdornment position="end">%</InputAdornment> }}
                inputProps={{ min: 0.01, max: 50, step: 0.1 }}
                helperText="Default 0.5% — raise for volatile pairs"
                sx={{ '& .MuiOutlinedInput-root': { borderRadius: 2 } }}
              />
            </Box>
            <Box flex={1} minWidth={120}>
              <TextField
                size="small" fullWidth label="Transaction deadline" type="number"
                value={deadline} onChange={e => setDeadline(e.target.value)}
                InputProps={{ endAdornment: <InputAdornment position="end">min</InputAdornment> }}
                inputProps={{ min: 1, max: 120, step: 1 }}
                helperText="Cancel if not filled within this time"
                sx={{ '& .MuiOutlinedInput-root': { borderRadius: 2 } }}
              />
            </Box>
          </Box>
          <Box display="flex" gap={1} mt={1} flexWrap="wrap">
            {['0.1', '0.5', '1.0', '3.0'].map(s => (
              <Chip key={s} label={`${s}%`} size="small" clickable
                onClick={() => setSlippage(s)}
                sx={{
                  background: alpha('#00d4ff', slippage === s ? 0.15 : 0.04),
                  color: slippage === s ? '#00d4ff' : 'text.secondary',
                  border: `1px solid ${alpha('#00d4ff', slippage === s ? 0.4 : 0.1)}`,
                  fontWeight: slippage === s ? 700 : 400,
                }}
              />
            ))}
          </Box>
        </Paper>
      </Collapse>

      {/* Token selectors */}
      <Box display="flex" gap={1} alignItems="center">
        <Box flex={1}>
          <Typography variant="caption" color="text.secondary">From</Typography>
          <Button fullWidth variant="outlined" size="small"
            onClick={() => setFromOpen(true)}
            sx={{ justifyContent: 'flex-start', textTransform: 'none',
                  border: '1px solid #1a2847', borderRadius: 2, px: 1.5,
                  '&:hover': { border: '1px solid #00d4ff' } }}>
            <Box display="flex" alignItems="center" gap={1}>
              <Typography fontWeight={700}>{fromToken}</Typography>
              {fromCrossChain && (
                <Chip label={chainLabel(fromToken)} size="small"
                  sx={{ height: 16, fontSize: 9, bgcolor: 'rgba(255,255,255,0.08)' }} />
              )}
            </Box>
          </Button>
        </Box>

        <Tooltip title="Flip tokens">
          <Button size="small" onClick={flip} sx={{ minWidth: 36, mt: 2.5, color: 'text.secondary' }}>
            <SwapVertIcon />
          </Button>
        </Tooltip>

        <Box flex={1}>
          <Typography variant="caption" color="text.secondary">To</Typography>
          <Button fullWidth variant="outlined" size="small"
            onClick={() => setToOpen(true)}
            sx={{ justifyContent: 'flex-start', textTransform: 'none',
                  border: '1px solid #1a2847', borderRadius: 2, px: 1.5,
                  '&:hover': { border: '1px solid #00d4ff' } }}>
            <Typography fontWeight={700}>{toToken}</Typography>
          </Button>
        </Box>
      </Box>

      {/* External address required for SPL / ERC-20 / native BTC only */}
      <Collapse in={needsExtAddr(fromToken)}>
        <TextField size="small" fullWidth
          label={`Your ${chainLabel(fromToken)} wallet address`}
          value={extAddr} onChange={e => setExtAddr(e.target.value)}
          placeholder={SPL_TOKENS.has(fromToken) ? 'Solana address (base58)' : ERC20_TOKENS.has(fromToken) ? '0x…' : 'Bitcoin address (bc1…)'}
          sx={{ '& .MuiOutlinedInput-root': { borderRadius: 2 } }} />
      </Collapse>

      {/* Rune / BRC-20: ICP threshold ECDSA controls the BTC address — no external input needed */}
      <Collapse in={isBtcNative}>
        <Box sx={{ px: 1.5, py: 1, bgcolor: alpha('#f7931a', 0.07), border: '1px solid', borderColor: alpha('#f7931a', 0.22), borderRadius: 2 }}>
          <Typography variant="caption" sx={{ color: '#f7931a', fontWeight: 700, display: 'block', mb: 0.25 }}>
            ₿ ICP-Controlled Bitcoin Address
          </Typography>
          <Typography variant="caption" color="text.secondary">
            Your {chainLabel(fromToken)} assets live on your ICP-derived BTC address — no external wallet needed. The chain fusion canister executes the transfer via threshold ECDSA.
          </Typography>
        </Box>
      </Collapse>

      {/* Amount input */}
      <TextField size="small" fullWidth label="Amount" type="number"
        value={amountStr} onChange={e => setAmount(e.target.value)}
        onBlur={fromCrossChain || isBtcNative ? fetchQuote : undefined}
        InputProps={{ endAdornment: <InputAdornment position="end">{fromToken}</InputAdornment> }}
        helperText={
          showBalance
            ? balLoading
              ? 'Loading balance…'
              : fromBalance !== null
                ? `Balance: ${
                    isBtcNative
                      ? (fromBalance / Math.pow(10, btcDecimals)).toLocaleString(undefined, { maximumFractionDigits: Math.min(btcDecimals, 6) })
                      : (fromBalance / 1e8).toFixed(6)
                  } ${fromToken}` +
                  (!isBtcNative && amountStr && !isNaN(parseFloat(amountStr)) &&
                   fromBalance < Math.floor(parseFloat(amountStr) * 1e8)
                    ? ' — ⚠ Insufficient balance'
                    : '')
                : 'Balance unavailable'
            : undefined
        }
        FormHelperTextProps={{
          sx: {
            color: showBalance && !isBtcNative && fromBalance !== null &&
                   amountStr && !isNaN(parseFloat(amountStr)) &&
                   fromBalance < Math.floor(parseFloat(amountStr) * 1e8)
              ? '#ff4444' : 'text.secondary'
          }
        }}
        sx={{ '& .MuiOutlinedInput-root': { borderRadius: 2 } }} />

      {quoting && <LinearProgress sx={{ borderRadius: 1 }} />}

      {/* Route display */}
      <Collapse in={hops.length > 2 && !quoting}>
        <Box display="flex" alignItems="center" gap={0.5} flexWrap="wrap">
          <RouteIcon sx={{ fontSize: 14, color: 'text.secondary' }} />
          <Typography variant="caption" color="text.secondary">Route:</Typography>
          {hops.map((h, i) => (
            <React.Fragment key={h}>
              {i > 0 && <Typography variant="caption" color="text.disabled">→</Typography>}
              <Chip label={h} size="small"
                sx={{ height: 18, fontSize: 10,
                      bgcolor: i === 0 || i === hops.length - 1 ? 'rgba(0,212,255,0.12)' : 'rgba(255,255,255,0.07)',
                      color: i === 0 || i === hops.length - 1 ? '#00d4ff' : 'text.secondary' }} />
            </React.Fragment>
          ))}
        </Box>
      </Collapse>

      {/* Quote display */}
      {quote && !quoting && (
        <Paper variant="outlined" sx={{ p: 1.5, background: alpha('#00d4ff', 0.04), borderColor: '#1a2847', borderRadius: 2 }}>
          <Typography variant="caption" color="text.secondary">
            Best route via <strong style={{ color: '#f7931a' }}>{quote.dex}</strong>
            {quote.priceImpact > 0 && (
              <span style={{ color: quote.priceImpact > parseFloat(slippage || '0.5') ? '#ff4444' : quote.priceImpact > 1 ? '#f7931a' : '#aaa' }}>
                {' '}· {quote.priceImpact.toFixed(2)}% impact
              </span>
            )}
            {quote.savingsPercent > 0 && (
              <span style={{ color: '#4caf50' }}>
                {' '}· saves {quote.savingsPercent.toFixed(1)}% vs other DEXes
              </span>
            )}
          </Typography>
          <Typography variant="caption" color="text.secondary" display="block" mt={0.5}>
            You receive:{' '}
            <strong style={{ color: '#00d4ff' }}>
              {(quote.amountOut / 1e8).toFixed(6)} {toToken}
            </strong>
          </Typography>
          {/* Total cost breakdown */}
          {!fromCrossChain && amountStr && !isNaN(parseFloat(amountStr)) && (
            <Typography variant="caption" color="text.disabled" display="block" mt={0.3}>
              Total deducted: ~{((Math.floor(parseFloat(amountStr) * 1e8) * 1.005 + 40_000) / 1e8).toFixed(6)} {fromToken}{' '}
              <span style={{ color: '#aaa' }}>(amount + 0.5% fee + network fees)</span>
            </Typography>
          )}
          {/* Minimum received after slippage */}
          {quote.amountOut > 0 && (
            <Typography variant="caption" color="text.disabled" display="block" mt={0.3}>
              Min. received (after {slippage}% slippage):{' '}
              <strong style={{ color: quote.priceImpact > parseFloat(slippage || '0.5') ? '#ff4444' : 'inherit' }}>
                {((quote.amountOut / 1e8) * (1 - parseFloat(slippage || '0.5') / 100)).toFixed(6)} {toToken}
              </strong>
            </Typography>
          )}
          {quote.route?.length > 0 && (
            <Typography variant="caption" color="text.disabled" display="block" mt={0.3}>
              {quote.route.join(' → ')}
            </Typography>
          )}
          {/* High impact warning */}
          {quote.priceImpact > parseFloat(slippage || '0.5') && (
            <Alert severity="warning" sx={{ mt: 1, py: 0.25, fontSize: '0.76rem' }}>
              ⚠ Price impact ({quote.priceImpact.toFixed(2)}%) exceeds your slippage tolerance ({slippage}%). Increase tolerance or reduce amount.
            </Alert>
          )}
        </Paper>
      )}

      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}

      {/* Action buttons */}
      {(!fromCrossChain && !isBtcNative) ? (
        <>
          <Box display="flex" gap={1}>
            <Button size="small" variant="contained" color="secondary"
              disabled={!principal || swapping || !amountStr}
              startIcon={swapping && swapMode === 'kong' ? <CircularProgress size={14} /> : <SwapHorizIcon />}
              onClick={handleKongSwap}
              sx={{ flex: 1 }}>
              {swapping && swapMode === 'kong' ? 'Swapping…' : 'Swap'}
            </Button>
            <Button size="small" variant="outlined" color="secondary"
              disabled={!principal || swapping || !amountStr}
              startIcon={swapping && swapMode === 'best' ? <CircularProgress size={14} /> : <RouteIcon />}
              onClick={handleBestQuoteSwap}
              sx={{ flex: 1 }}>
              {swapping && swapMode === 'best' ? 'Finding best…' : 'Get Best Quote'}
            </Button>
          </Box>
          {swapping && (
            <Box display="flex" alignItems="center" gap={0.5} mt={0.75}>
              <Typography variant="caption" color="text.secondary" sx={{ lineHeight: 1.3 }}>
                Hey this will take a minute, saving you money. Making you money! 🚀😊
              </Typography>
            </Box>
          )}
        </>
      ) : (
        <Box display="flex" gap={1}>
          <Button size="small" variant="outlined" color="secondary"
            onClick={fetchQuote} disabled={quoting}>
            Get Quote
          </Button>
          <Button size="small" variant="contained" color="secondary"
            disabled={!principal || !quote || swapping}
            startIcon={swapping ? <CircularProgress size={14} /> : <SwapHorizIcon />}
            onClick={handleSwap}
            sx={{ flex: 1 }}>
            {swapping ? 'Swapping…' : !principal ? 'Connect wallet to swap'
              : isBtcNative ? 'Swap via Zenswap'
              : 'Initiate Cross-Chain Swap'}
          </Button>
        </Box>
      )}

      {/* Token select modals */}
      <SwapTokenSelectModal open={fromOpen} onClose={() => setFromOpen(false)}
        title="Select From Token" excludeToken={toToken}
        onSelect={(sym) => { setFrom(sym); setQuote(null); setHops([]); }} />
      <SwapTokenSelectModal open={toOpen} onClose={() => setToOpen(false)}
        title="Select To Token" excludeToken={fromToken}
        onSelect={(sym) => { setTo(sym); setQuote(null); setHops([]); }} />
    </Box>
  );
}
