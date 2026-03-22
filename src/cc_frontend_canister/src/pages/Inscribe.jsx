import React, { useState, useEffect, useCallback, useRef } from 'react';
import {
  Container, Box, Typography, Button, Tabs, Tab, TextField,
  FormControl, InputLabel, Select, MenuItem, Chip, LinearProgress,
  Paper, Grid, CircularProgress, Alert, InputAdornment,
  ToggleButton, ToggleButtonGroup, IconButton,
  Stepper, Step, StepLabel, Tooltip, Divider, Collapse,
} from '@mui/material';
import ContentCopyIcon from '@mui/icons-material/ContentCopy';
import CheckIcon       from '@mui/icons-material/Check';
import OpenInNewIcon   from '@mui/icons-material/OpenInNew';
import RefreshIcon     from '@mui/icons-material/Refresh';
import { alpha }       from '@mui/material/styles';
import { motion, AnimatePresence } from 'framer-motion';
import { QRCodeSVG }   from 'qrcode.react';
import MascotCommentary from '../components/MascotCommentary';
import { ccService }    from '../services/ccService';
import { useWallet }    from '../hooks/useWallet';

import bear1 from '../assets/mascots/bear1.jpg';
import bull1 from '../assets/mascots/bull1.jpg';

// ── Constants ─────────────────────────────────────────────────────────────────

const TABS = ['Ordinal', 'BRC-20', 'Rune', 'Alkane'];

const FEE_PRIORITIES = [
  { id: 'economy',  label: 'Economy',  satVb: 5,  hint: '~10th percentile · slowest / cheapest' },
  { id: 'standard', label: 'Standard', satVb: 20, hint: '~75th percentile · recommended'         },
  { id: 'priority', label: 'Priority', satVb: 50, hint: '~95th percentile · fastest'             },
];

const BRC20_OPS = [
  { id: 'deploy',   label: 'Deploy'   },
  { id: 'mint',     label: 'Mint'     },
  { id: 'transfer', label: 'Transfer' },
];

const RUNE_OPS = [
  { id: 'etch', label: 'Etch new Rune' },
  { id: 'mint', label: 'Mint existing' },
];

const ALKANE_OPS = [
  { id: 'deploy', label: 'Deploy Contract' },
  { id: 'call',   label: 'Call Contract'   },
];

/** Convert a hex string to Uint8Array — returns empty array for empty / whitespace input. */
function hexToBytes(hex) {
  const clean = hex.replace(/\s+/g, '');
  if (!clean) return new Uint8Array();
  return new Uint8Array((clean.match(/.{1,2}/g) ?? []).map(b => parseInt(b, 16)));
}

// Phases: input → estimating → fund → inscribing → done
const PHASE = {
  INPUT:      'input',
  ESTIMATING: 'estimating',
  FUND:       'fund',
  INSCRIBING: 'inscribing',
  DONE:       'done',
};

// ── Helpers ───────────────────────────────────────────────────────────────────

function satsToBtc(sats) {
  return (Number(sats) / 1e8).toFixed(8);
}

// ── ConfettiBurst (same pattern as Create.jsx) ────────────────────────────────
function ConfettiBurst() {
  const chars = ['₿', 'Ξ', '◎', '∞', '💎', '🍺', '🐻', '🐂'];
  return (
    <Box sx={{ position: 'fixed', inset: 0, pointerEvents: 'none', zIndex: 9999 }}>
      {Array.from({ length: 20 }).map((_, i) => (
        <motion.div
          key={i}
          initial={{ x: Math.random() * window.innerWidth, y: window.innerHeight * 0.5, opacity: 1, scale: 1 }}
          animate={{ y: Math.random() * window.innerHeight * 0.4, x: Math.random() * window.innerWidth, opacity: 0, scale: 0.3, rotate: Math.random() * 360 }}
          transition={{ duration: 1.2 + Math.random(), ease: 'easeOut' }}
          style={{ position: 'absolute', fontSize: '1.8rem' }}
        >
          {chars[i % chars.length]}
        </motion.div>
      ))}
    </Box>
  );
}

// ── Copy-to-clipboard button ──────────────────────────────────────────────────
function CopyButton({ text }) {
  const [copied, setCopied] = useState(false);
  const handleCopy = () => {
    navigator.clipboard.writeText(text).then(() => {
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    });
  };
  return (
    <IconButton size="small" onClick={handleCopy} title="Copy to clipboard">
      {copied ? <CheckIcon fontSize="small" sx={{ color: '#00d4ff' }} /> : <ContentCopyIcon fontSize="small" />}
    </IconButton>
  );
}

// ── FlowStepper ──────────────────────────────────────────────────────────────
const FLOW_STEPS = ['Configure', 'Fund', 'Confirming', 'Done'];
function FlowStepper({ activeStep }) {
  return (
    <Stepper activeStep={activeStep} sx={{ mb: 3 }}>
      {FLOW_STEPS.map((label) => (
        <Step key={label}>
          <StepLabel
            sx={{
              '& .MuiStepLabel-label': { fontSize: '0.78rem', fontWeight: 600 },
              '& .MuiStepIcon-root.Mui-active': { color: '#f7931a' },
              '& .MuiStepIcon-root.Mui-completed': { color: '#f7931a' },
            }}
          >
            {label}
          </StepLabel>
        </Step>
      ))}
    </Stepper>
  );
}

// ── FeeSelector ───────────────────────────────────────────────────────────────
function FeeSelector({ value, onChange }) {
  return (
    <Box>
      <Typography variant="caption" color="text.secondary" fontWeight={700}>BTC FEE SPEED</Typography>
      <Box display="flex" gap={1} mt={0.5} flexWrap="wrap">
        {FEE_PRIORITIES.map(fp => (
          <Chip key={fp.id} label={fp.label} clickable
            onClick={() => onChange(fp)} title={fp.hint}
            sx={{
              background: alpha(value.id === fp.id ? '#f7931a' : '#fff', value.id === fp.id ? 0.15 : 0.04),
              color: value.id === fp.id ? '#f7931a' : 'text.secondary',
              border: `1px solid ${alpha(value.id === fp.id ? '#f7931a' : '#fff', value.id === fp.id ? 0.4 : 0.08)}`,
              fontWeight: value.id === fp.id ? 700 : 400,
            }}
          />
        ))}
      </Box>
      <Typography variant="caption" color="text.disabled" display="block" mt={0.5}>
        {value.hint} · {value.satVb} sat/vB
      </Typography>
    </Box>
  );
}

// ── Helpers for FundingPanel ─────────────────────────────────────────────────
function fmtElapsed(secs) {
  const m = Math.floor(secs / 60);
  const s = secs % 60;
  return m > 0 ? `${m} min ${s} sec` : `${s} sec`;
}

function fmtSecsSince(secs) {
  if (secs < 5)  return 'just now';
  if (secs < 60) return `${secs}s ago`;
  return `${Math.floor(secs / 60)}m ago`;
}

function networkBadge(fastestFee) {
  if (fastestFee == null) return null;
  if (fastestFee <= 10)  return { label: '🟢 Low fees',    color: '#22c55e' };
  if (fastestFee <= 30)  return { label: '🟡 Normal',      color: '#eab308' };
  return                        { label: '🔴 High fees',   color: '#ef4444' };
}

function estWaitLabel(chosenRate, recFees) {
  if (!recFees || !chosenRate) return null;
  if (chosenRate >= recFees.fastestFee) return '~10 min (next block)';
  if (chosenRate >= recFees.halfHourFee) return '~30 min';
  if (chosenRate >= recFees.hourFee)     return '~1 hour';
  return '>1 hour (fee may be too low)';
}

// Returns sat/vB of a txid from mempool.space tx data
function txFeeRate(tx) {
  if (!tx) return null;
  // vsize = weight / 4
  const vsize = tx.weight ? Math.ceil(tx.weight / 4) : null;
  if (!vsize || !tx.fee) return null;
  return Math.round(tx.fee / vsize);
}

// ── FundingPanel ─────────────────────────────────────────────────────────────
// Tuneable thresholds (change here to affect all behaviour)
const WALLET_RETRY_COOLDOWN_MS = 30 * 60 * 1000;  // 30 min — one BTC confirmation window
const STALE_PAGE_THRESHOLD_MS  = 30 * 60 * 1000;  // 30 min — nudge user to refresh frontend

function FundingPanel({ address, estimatedSats, onConfirm, onBack, loading, walletBtcBal, walletBtcBalLoading, onRefreshWalletBal, feePriorityId, onPayFromWallet, feeSatVb, sweepTxid, onSweepTxid }) {
  const [funded,        setFunded]        = useState(false);
  const [sweeping,      setSweeping]      = useState(false);
  const [sweepErr,      setSweepErr]      = useState(null);

  // Cooldown after a failed "Pay from My Wallet" attempt
  const [cooldownUntil, setCooldownUntil] = useState(0);   // Unix ms

  // Stale-page banner
  const mountTime       = useRef(Date.now());
  const [staleDismissed, setStaleDismissed] = useState(false);

  // Last-checked timestamp + ticking counter
  const [lastChecked,   setLastChecked]   = useState(null);   // Date
  const [secsSince,     setSecsSince]     = useState(0);
  const [manualRefresh, setManualRefresh] = useState(false);

  // TX details from mempool.space
  const [txData,        setTxData]        = useState(null);   // raw tx object
  const [blockHeight,   setBlockHeight]   = useState(null);
  const [recFees,       setRecFees]       = useState(null);
  const [nextBlockMin,  setNextBlockMin]  = useState(null);   // minutes since last block

  // Elapsed time since payment broadcast
  const [elapsedSecs,   setElapsedSecs]   = useState(0);
  const broadcastTimeRef = useRef(null);

  // Sound opt-in
  const [soundEnabled,  setSoundEnabled]  = useState(() => {
    try { return localStorage.getItem('inscribe_sound') !== 'off'; } catch { return true; }
  });

  const isMobile = typeof navigator !== 'undefined' && navigator.maxTouchPoints > 0;

  // inscription address balance state (confirmed + mempool)
  const [addrStats, setAddrStats] = useState(null); // { confirmed, mempool }

  // ── Core UTXO check ──────────────────────────────────────────────────────────
  const checkUtxos = useCallback(async () => {
    if (!address) return;
    try {
      // Fetch address stats for balance display (confirmed + mempool incoming)
      const statsRes = await fetch(`https://mempool.space/api/address/${address}`);
      if (statsRes.ok) {
        const stats = await statsRes.json();
        const confirmed = (stats.chain_stats?.funded_txo_sum  ?? 0)
                        - (stats.chain_stats?.spent_txo_sum   ?? 0);
        const mempool   = (stats.mempool_stats?.funded_txo_sum ?? 0)
                        - (stats.mempool_stats?.spent_txo_sum  ?? 0);
        setAddrStats({ confirmed, mempool });
        setLastChecked(new Date());
        setSecsSince(0);
        if (confirmed > 0) setFunded(true);
      }
    } catch (_) {}
  }, [address]);

  // Auto-poll every 15 s
  useEffect(() => {
    if (!address || funded) return;
    checkUtxos();
    const id = setInterval(checkUtxos, 15_000);
    return () => clearInterval(id);
  }, [address, funded, checkUtxos]);

  // Tick secsSince every second
  useEffect(() => {
    const id = setInterval(() => {
      setSecsSince(s => s + 1);
    }, 1_000);
    return () => clearInterval(id);
  }, []);

  // Tick elapsedSecs once broadcast
  useEffect(() => {
    if (!sweepTxid) return;
    if (!broadcastTimeRef.current) broadcastTimeRef.current = Date.now();
    const id = setInterval(() => {
      setElapsedSecs(Math.floor((Date.now() - broadcastTimeRef.current) / 1000));
    }, 1_000);
    return () => clearInterval(id);
  }, [sweepTxid]);

  // ── Fetch TX details from mempool.space while pending ───────────────────────
  useEffect(() => {
    if (!sweepTxid || funded) return;
    const fetchTx = async () => {
      try {
        const [txRes, heightRes] = await Promise.all([
          fetch(`https://mempool.space/api/tx/${sweepTxid}`),
          fetch('https://mempool.space/api/blocks/tip/height'),
        ]);
        if (txRes.ok)     setTxData(await txRes.json());
        if (heightRes.ok) setBlockHeight(Number(await heightRes.text()));
      } catch (_) {}
    };
    fetchTx();
    const id = setInterval(fetchTx, 15_000);
    return () => clearInterval(id);
  }, [sweepTxid, funded]);

  // ── Fetch recommended fees + next-block estimate once ───────────────────────
  useEffect(() => {
    const fetchFees = async () => {
      try {
        const [feeRes, blockRes] = await Promise.all([
          fetch('https://mempool.space/api/v1/fees/recommended'),
          fetch('https://mempool.space/api/blocks?limit=1'),
        ]);
        if (feeRes.ok)   setRecFees(await feeRes.json());
        if (blockRes.ok) {
          const blocks = await blockRes.json();
          if (blocks?.[0]?.timestamp) {
            const minAgo = Math.round((Date.now() / 1000 - blocks[0].timestamp) / 60);
            setNextBlockMin(minAgo);
          }
        }
      } catch (_) {}
    };
    fetchFees();
  }, []);

  // ── Sound chime on confirmation ──────────────────────────────────────────────
  const prevFunded = useRef(false);
  useEffect(() => {
    if (funded && !prevFunded.current && soundEnabled) {
      try {
        const ctx = new (window.AudioContext || window.webkitAudioContext)();
        [523.25, 659.25, 783.99].forEach((freq, i) => {
          const osc  = ctx.createOscillator();
          const gain = ctx.createGain();
          osc.connect(gain);
          gain.connect(ctx.destination);
          osc.frequency.value = freq;
          osc.type = 'sine';
          const t = ctx.currentTime + i * 0.15;
          gain.gain.setValueAtTime(0.18, t);
          gain.gain.exponentialRampToValueAtTime(0.001, t + 0.5);
          osc.start(t);
          osc.stop(t + 0.5);
        });
      } catch (_) {}
    }
    prevFunded.current = funded;
  }, [funded, soundEnabled]);

  // ── Derived display values ───────────────────────────────────────────────────
  const confirmations = txData?.status?.confirmed && blockHeight != null
    ? blockHeight - txData.status.block_height + 1
    : 0;
  const txFeeRateSatVb = txFeeRate(txData);
  const badge          = networkBadge(recFees?.fastestFee);
  const waitLabel      = estWaitLabel(feeSatVb, recFees);
  const feeTooLow      = recFees && feeSatVb != null && feeSatVb < (recFees.minimumFee ?? 1);
  const bitcoinUri     = `bitcoin:${address}?amount=${satsToBtc(estimatedSats)}`;

  // Cooldown / stale derived values — re-evaluated every second via secsSince tick
  const nowMs            = Date.now();
  const inCooldown       = nowMs < cooldownUntil;
  const cooldownSecsLeft = inCooldown ? Math.ceil((cooldownUntil - nowMs) / 1000) : 0;
  const isStale          = !staleDismissed && (nowMs - mountTime.current) >= STALE_PAGE_THRESHOLD_MS;

  // ── Manual refresh handler ───────────────────────────────────────────────────
  const handleManualRefresh = async () => {
    setManualRefresh(true);
    await checkUtxos();
    setManualRefresh(false);
  };

  return (
    <Paper sx={{ p: 3, background: alpha('#f7931a', 0.04), border: '1px solid #2a1f0a', borderRadius: 2 }}>

      {/* ── Stale-page banner (shown after 30 min open) ── */}
      {isStale && (
        <Alert
          severity="warning"
          onClose={() => setStaleDismissed(true)}
          sx={{ mb: 2, fontSize: '0.8rem' }}
          action={
            <Button
              color="inherit"
              size="small"
              onClick={() => window.location.reload()}
              sx={{ fontWeight: 700, whiteSpace: 'nowrap' }}
            >
              Refresh now
            </Button>
          }
        >
          This page has been open for 30+ minutes. Refresh to ensure you have the latest inscription address and frontend version.
        </Alert>
      )}

      {/* ── Title row with network badge ── */}
      <Box display="flex" alignItems="center" gap={1.5} mb={2} flexWrap="wrap">
        <Typography variant="h6" fontWeight={700}>₿ Fund the Inscription Address</Typography>
        {badge && (
          <Chip
            label={badge.label}
            size="small"
            sx={{ fontSize: '0.7rem', fontWeight: 700, color: badge.color,
                  border: `1px solid ${badge.color}`, background: alpha(badge.color, 0.08) }}
          />
        )}
        {/* Sound toggle */}
        <Tooltip title={soundEnabled ? 'Sound on — click to mute' : 'Sound off — click to enable'}>
          <IconButton
            size="small"
            onClick={() => {
              const next = !soundEnabled;
              setSoundEnabled(next);
              try { localStorage.setItem('inscribe_sound', next ? 'on' : 'off'); } catch {}
            }}
            sx={{ ml: 'auto', opacity: 0.5, fontSize: '1rem' }}
          >
            {soundEnabled ? '🔔' : '🔕'}
          </IconButton>
        </Tooltip>
      </Box>

      {/* ── Fee-too-low warning ── */}
      {feeTooLow && (
        <Alert severity="warning" sx={{ mb: 2, fontSize: '0.78rem', py: 0.5 }}>
          ⚠ Your selected fee ({feeSatVb} sat/vB) is below the current minimum relay fee
          ({recFees.minimumFee} sat/vB). The transaction may not propagate — consider
          switching to Standard or Priority fee.
        </Alert>
      )}

      {/* ── Numbered instructions ── */}
      <Box sx={{
        mb: 2.5, p: 2, borderRadius: 1.5,
        background: alpha('#1a2847', 0.6),
        border: '1px solid #1e3a5f',
      }}>
        <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={1}>
          STEPS TO INSCRIBE
        </Typography>
        {[
          { n: 1, text: <>Copy the address below (or scan the QR code)</> },
          { n: 2, text: <>
            Send exactly <strong style={{ color: '#f7931a' }}>{satsToBtc(estimatedSats)} BTC</strong>{' '}
            ({Number(estimatedSats).toLocaleString()} sats){' '}
            {waitLabel && <span style={{ color: '#94a3b8' }}>· est. wait {waitLabel}</span>}
            {nextBlockMin != null && <span style={{ color: '#64748b' }}> · last block {nextBlockMin}m ago</span>}
          </> },
          { n: 3, text: <>Wait for <strong>1 Bitcoin block</strong> (~10 min) — this page auto-checks every 15 s</> },
          { n: 4, text: <>Click <strong style={{ color: '#f7931a' }}>Continue →</strong> to inscribe on-chain</> },
        ].map(({ n, text }) => (
          <Box key={n} display="flex" gap={1.5} mb={0.75} alignItems="flex-start">
            <Box sx={{
              minWidth: 22, height: 22, borderRadius: '50%',
              background: alpha('#f7931a', 0.15), border: '1px solid #f7931a',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: '0.7rem', fontWeight: 800, color: '#f7931a', flexShrink: 0, mt: '1px',
            }}>
              {n}
            </Box>
            <Typography variant="body2" color="text.secondary">{text}</Typography>
          </Box>
        ))}
      </Box>

      {/* ── QR code (larger, animated pulse while waiting, bitcoin: deep-link) ── */}
      {
        // eslint-disable-next-line no-constant-condition
        true && (
          <Box display="flex" flexDirection="column" alignItems="center" mb={2}>
            <Box
              component="a"
              href={bitcoinUri}
              title="Tap to open in your Bitcoin wallet"
              sx={{
                p: 1.5, background: '#fff', borderRadius: 1.5, display: 'inline-block',
                textDecoration: 'none', cursor: isMobile ? 'pointer' : 'default',
                boxShadow: funded || sweepTxid ? 'none' : undefined,
                animation: funded || sweepTxid ? 'none' : 'btcPulse 2.4s ease-in-out infinite',
                '@keyframes btcPulse': {
                  '0%,100%': { boxShadow: '0 0 0 0 rgba(247,147,26,0)' },
                  '50%': { boxShadow: '0 0 0 8px rgba(247,147,26,0.18)' },
                },
              }}
            >
              <QRCodeSVG value={address} size={isMobile ? 210 : 230} />
            </Box>
            {isMobile && (
              <Typography variant="caption" color="text.disabled" mt={0.75}>
                Tap QR to open in your Bitcoin wallet
              </Typography>
            )}
          </Box>
        )
      }

      {/* ── Address box with pulse border ── */}
      <Box sx={{
        background: alpha('#f7931a', 0.06), borderRadius: 1,
        p: 2, mb: 1, display: 'flex', alignItems: 'center', gap: 1,
        border: funded ? '1px solid #f7931a' : '1px solid #3a2a0f',
        transition: 'border-color 0.4s',
      }}>
        <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1 }}>
          {address}
        </Typography>
        <CopyButton text={address} />
      </Box>

      {/* ── Inscription address balance status ── */}
      <Box display="flex" alignItems="center" gap={1} mb={1} flexWrap="wrap">
        {addrStats === null ? (
          <Typography variant="caption" color="text.disabled" sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
            <CircularProgress size={10} sx={{ color: '#f7931a' }} /> Checking balance…
          </Typography>
        ) : addrStats.confirmed > 0 ? (
          <Chip
            label={`✓ ${addrStats.confirmed.toLocaleString()} sats confirmed`}
            size="small"
            sx={{ background: alpha('#22c55e', 0.15), color: '#22c55e', fontWeight: 700, fontSize: '0.72rem' }}
          />
        ) : addrStats.mempool > 0 ? (
          <Chip
            label={`⏳ ${addrStats.mempool.toLocaleString()} sats incoming (unconfirmed — waiting for 1 block)`}
            size="small"
            sx={{ background: alpha('#f7931a', 0.12), color: '#f7931a', fontWeight: 700, fontSize: '0.72rem',
                  animation: 'chipBlink 1.6s ease-in-out infinite',
                  '@keyframes chipBlink': { '0%,100%': { opacity: 1 }, '50%': { opacity: 0.55 } } }}
          />
        ) : (
          <Typography variant="caption" color="text.disabled">
            0 sats — waiting for payment…
          </Typography>
        )}
      </Box>

      {/* ── Last-checked row + manual refresh ── */}
      <Box display="flex" alignItems="center" justifyContent="space-between" mb={2}>
        <Typography variant="caption" color="text.disabled">
          {lastChecked
            ? `Auto-checked ${fmtSecsSince(secsSince)} · next in ${Math.max(0, 15 - secsSince)}s`
            : 'Checking…'}
        </Typography>
        <Tooltip title="Check now">
          <span>
            <IconButton size="small" onClick={handleManualRefresh} disabled={manualRefresh || funded}
              sx={{ color: '#f7931a', opacity: manualRefresh ? 0.5 : 0.8 }}>
              {manualRefresh
                ? <CircularProgress size={16} sx={{ color: '#f7931a' }} />
                : <RefreshIcon fontSize="small" />}
            </IconButton>
          </span>
        </Tooltip>
      </Box>

      <Alert severity="warning" icon={false} sx={{ mb: 2, fontSize: '0.78rem', py: 0.75 }}>
        ⚠ Single-use address — derived specifically for this inscription.
        Send only the required amount; excess sats are returned as change.
      </Alert>

      {/* ── Pay from My Wallet ── Always shown when connected + not yet swept ── */}
      {onPayFromWallet && !sweepTxid && (
        <Box sx={{ mb: 2, p: 2, borderRadius: 2, border: `1px solid ${alpha('#f7931a', 0.3)}`, background: alpha('#f7931a', 0.04) }}>
          <Box display="flex" alignItems="center" justifyContent="space-between" mb={0.5}>
            <Typography variant="caption" color="text.secondary" fontWeight={700}>
              ⚡ PAY FROM MY WALLET
            </Typography>
            <Tooltip title="Refresh wallet balance">
              <span>
                <IconButton
                  size="small"
                  onClick={onRefreshWalletBal}
                  disabled={walletBtcBalLoading}
                  sx={{ color: '#f7931a', opacity: walletBtcBalLoading ? 0.5 : 0.8 }}
                >
                  {walletBtcBalLoading
                    ? <CircularProgress size={14} sx={{ color: '#f7931a' }} />
                    : <RefreshIcon fontSize="small" />}
                </IconButton>
              </span>
            </Tooltip>
          </Box>

          {/* Balance status row */}
          {walletBtcBal === null ? (
            <Typography variant="caption" color="text.disabled" display="block" mb={1}>
              Checking your ICP-derived Bitcoin wallet balance…
            </Typography>
          ) : walletBtcBal === 0 ? (
            <Alert severity="info" sx={{ mb: 1.5, py: 0.5, fontSize: '0.78rem' }}>
              Your ICP-derived Bitcoin wallet (<strong>bc1q…</strong>) currently shows <strong>0 BTC</strong>.
              If you recently received funds, they may still be unconfirmed (~10–60 min). Click ↺ above to refresh.
            </Alert>
          ) : (
            <Typography variant="caption" color="text.disabled" display="block" mb={1.5}>
              Your ICP-derived Bitcoin wallet has{' '}
              <strong style={{ color: '#f7931a' }}>{walletBtcBal.toFixed(8)} BTC</strong>.
              Click below to send exactly{' '}
              <strong style={{ color: '#f7931a' }}>{satsToBtc(estimatedSats)} BTC</strong>{' '}
              ({Number(estimatedSats).toLocaleString()} sats) — change returns to your wallet automatically.
            </Typography>
          )}
          {sweepErr && (
            <Alert
              severity="error"
              onClose={() => setSweepErr(null)}
              sx={{ mb: 1, py: 0.5, fontSize: '0.78rem' }}
            >
              {sweepErr}
            </Alert>
          )}
          <Button
            variant="contained"
            size="small"
            disabled={sweeping || funded || inCooldown || !walletBtcBal || walletBtcBal <= 0}
            startIcon={sweeping ? <CircularProgress size={14} /> : null}
            onClick={async () => {
              setSweeping(true);
              // Keep previous error visible until we know outcome
              try {
                const res = await onPayFromWallet();
                setSweepErr(null); // Only clear on success
                if (res) { onSweepTxid(res); broadcastTimeRef.current = Date.now(); }
              } catch (e) {
                const msg = (e.message || '').toLowerCase();
                const isUnconfirmed =
                  msg.includes('insufficient') ||
                  msg.includes('no spendable') ||
                  msg.includes('no utxo') ||
                  msg.includes('unconfirmed') ||
                  msg.includes('not enough');
                setSweepErr(
                  isUnconfirmed
                    ? 'Your wallet has no confirmed BTC yet — the incoming payment is likely still unconfirmed (Bitcoin takes 10–60 min per block). Please wait and try again.'
                    : e.message
                );
                setCooldownUntil(Date.now() + WALLET_RETRY_COOLDOWN_MS);
              } finally {
                setSweeping(false);
              }
            }}
            sx={{ background: '#f7931a', '&:hover': { background: '#e07b0a' }, fontWeight: 700 }}
          >
            {sweeping
              ? 'Sending payment…'
              : funded
              ? '✓ Funded!'
              : inCooldown
              ? `Retry in ${Math.floor(cooldownSecsLeft / 60)}m ${cooldownSecsLeft % 60}s`
              : 'Pay from My Wallet'}
          </Button>
          {inCooldown && !sweeping && (
            <Typography variant="caption" color="text.disabled" display="block" mt={1}>
              Bitcoin transactions take ~10–60 min to confirm. The retry button will unlock when the cooldown expires.
            </Typography>
          )}
        </Box>
      )}

      {/* ── TX Status Card ── */}
      {sweepTxid && (
        <Box sx={{
          mb: 2, p: 2, borderRadius: 2,
          border: `1px solid ${funded ? '#22c55e' : alpha('#f7931a', 0.35)}`,
          background: alpha(funded ? '#22c55e' : '#f7931a', 0.05),
          transition: 'all 0.4s',
        }}>
          {/* Header */}
          <Box display="flex" alignItems="center" gap={1} mb={1.5}>
            {funded
              ? <Chip label="✓ 1 / 1 Confirmed" size="small"
                  sx={{ background: alpha('#22c55e', 0.15), color: '#22c55e', fontWeight: 700, fontSize: '0.72rem' }} />
              : <Chip label={`0 / 1 confirmations`} size="small" variant="outlined"
                  sx={{ color: '#f7931a', borderColor: '#f7931a', fontWeight: 700, fontSize: '0.72rem',
                        animation: 'chipBlink 1.6s ease-in-out infinite',
                        '@keyframes chipBlink': { '0%,100%': { opacity: 1 }, '50%': { opacity: 0.55 } } }} />
            }
            {!funded && elapsedSecs > 0 && (
              <Typography variant="caption" color="text.disabled">
                Waiting {fmtElapsed(elapsedSecs)}…
              </Typography>
            )}
          </Box>

          <Divider sx={{ mb: 1.5, borderColor: alpha('#f7931a', 0.15) }} />

          {/* TXID */}
          <Box display="flex" alignItems="center" gap={0.5} mb={1}>
            <Typography variant="caption" color="text.disabled" sx={{ minWidth: 80 }}>TXID</Typography>
            <Typography variant="caption" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1, fontSize: '0.7rem' }}>
              {sweepTxid}
            </Typography>
            <CopyButton text={sweepTxid} />
            <IconButton size="small" component="a"
              href={`https://mempool.space/tx/${sweepTxid}`} target="_blank" rel="noopener noreferrer">
              <OpenInNewIcon sx={{ fontSize: 14 }} />
            </IconButton>
          </Box>

          {/* Fee paid */}
          {txData?.fee != null && (
            <Box display="flex" gap={0.5} mb={0.75}>
              <Typography variant="caption" color="text.disabled" sx={{ minWidth: 80 }}>Fee paid</Typography>
              <Typography variant="caption" color="text.secondary">
                {txData.fee.toLocaleString()} sats
                {txFeeRateSatVb != null && ` (${txFeeRateSatVb} sat/vB)`}
              </Typography>
            </Box>
          )}

          {/* Change returned estimate */}
          {txData?.vout && (() => {
            const changeOut = txData.vout.find(o => !o.scriptpubkey_address || o.scriptpubkey_address !== address);
            return changeOut ? (
              <Box display="flex" gap={0.5} mb={0.75}>
                <Typography variant="caption" color="text.disabled" sx={{ minWidth: 80 }}>Change</Typography>
                <Typography variant="caption" color="text.secondary">
                  {changeOut.value.toLocaleString()} sats returned to your wallet
                </Typography>
              </Box>
            ) : null;
          })()}

          {/* Est. wait if not confirmed */}
          {!funded && waitLabel && (
            <Box display="flex" gap={0.5}>
              <Typography variant="caption" color="text.disabled" sx={{ minWidth: 80 }}>Est. wait</Typography>
              <Typography variant="caption" color="text.secondary">{waitLabel}</Typography>
            </Box>
          )}

          {/* Confirmed success line */}
          {funded && (
            <Typography variant="caption" sx={{ color: '#22c55e', fontWeight: 700 }}>
              ✓ Confirmed on-chain — click Continue to inscribe!
            </Typography>
          )}
        </Box>
      )}

      {/* ── Confirmed alert (external wallet, no sweepTxid) ── */}
      {funded && !sweepTxid && (
        <Alert severity="success" sx={{ mb: 2, fontSize: '0.82rem', py: 0.5 }}>
          ✓ Funding confirmed on-chain! Click <em>Continue</em> to inscribe.
        </Alert>
      )}

      <Box display="flex" gap={2} mt={1}>
        <Button variant="outlined" onClick={onBack} disabled={loading || sweeping}>Back</Button>
        <Button variant="contained" color="warning" onClick={onConfirm}
          disabled={loading || !funded}
          startIcon={loading ? <CircularProgress size={16} /> : null}
          sx={{ px: 4 }}
        >
          {loading ? 'Inscribing…' : 'Continue →'}
        </Button>
      </Box>
    </Paper>
  );
}

// ── DonePanel ────────────────────────────────────────────────────────────────
function DonePanel({ result, tab, brcOp, feePriority, onReset, celebrating }) {
  const inscriptionId  = result?.inscription_id  ?? '';
  const commitTxid     = result?.commit_txid      ?? '';
  const revealTxid     = result?.reveal_txid      ?? result ?? '';   // mint_rune returns plain txid string

  const isPlainTxid = typeof result === 'string';

  // ── BRC-20 transfer step 2 state ────────────────────────────────────────────
  const showStep2 = tab === 1 && brcOp === 'transfer' && inscriptionId;
  const [step2Addr,    setStep2Addr]    = useState('');
  const [step2Busy,    setStep2Busy]    = useState(false);
  const [step2Result,  setStep2Result]  = useState(null);
  const [step2Error,   setStep2Error]   = useState(null);

  const handleStep2Send = async () => {
    if (!step2Addr.trim()) return;
    setStep2Busy(true);
    setStep2Error(null);
    try {
      const txid = await ccService.transferOrdinalWallet(inscriptionId, step2Addr.trim(), feePriority?.satVb ?? 0);
      setStep2Result(txid);
    } catch (e) {
      setStep2Error(e.message);
    } finally {
      setStep2Busy(false);
    }
  };

  return (
    <motion.div initial={{ scale: 0.85, opacity: 0 }} animate={{ scale: 1, opacity: 1 }}>
      <Box textAlign="center" py={4}>
        {celebrating && <ConfettiBurst />}
        <Typography variant="h4" sx={{ color: '#f7931a', mb: 1 }}>₿ Inscribed on Bitcoin!</Typography>

        <Paper sx={{ p: 2, background: alpha('#f7931a', 0.05), border: '1px solid #2a1f0a', borderRadius: 2, mb: 3, textAlign: 'left', maxWidth: 520, mx: 'auto' }}>
          {!isPlainTxid && inscriptionId && (
            <Box mb={1.5}>
              <Typography variant="caption" color="text.secondary" fontWeight={700}>INSCRIPTION ID</Typography>
              <Box display="flex" alignItems="center" gap={0.5}>
                <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1 }}>
                  {inscriptionId}
                </Typography>
                <CopyButton text={inscriptionId} />
                <IconButton size="small" component="a"
                  href={`https://ordinals.com/inscription/${inscriptionId}`} target="_blank" rel="noopener noreferrer">
                  <OpenInNewIcon fontSize="small" />
                </IconButton>
              </Box>
            </Box>
          )}

          {!isPlainTxid && commitTxid && (
            <Box mb={1.5}>
              <Typography variant="caption" color="text.secondary" fontWeight={700}>COMMIT TX</Typography>
              <Box display="flex" alignItems="center" gap={0.5}>
                <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1 }}>
                  {commitTxid}
                </Typography>
                <CopyButton text={commitTxid} />
                <IconButton size="small" component="a"
                  href={`https://mempool.space/tx/${commitTxid}`} target="_blank" rel="noopener noreferrer">
                  <OpenInNewIcon fontSize="small" />
                </IconButton>
              </Box>
            </Box>
          )}

          {(isPlainTxid || revealTxid) && (
            <Box>
              <Typography variant="caption" color="text.secondary" fontWeight={700}>
                {isPlainTxid ? 'TXID' : 'REVEAL TX'}
              </Typography>
              <Box display="flex" alignItems="center" gap={0.5}>
                <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1 }}>
                  {isPlainTxid ? result : revealTxid}
                </Typography>
                <CopyButton text={isPlainTxid ? result : revealTxid} />
                <IconButton size="small" component="a"
                  href={`https://mempool.space/tx/${isPlainTxid ? result : revealTxid}`} target="_blank" rel="noopener noreferrer">
                  <OpenInNewIcon fontSize="small" />
                </IconButton>
              </Box>
            </Box>
          )}
        </Paper>

        <Box display="flex" gap={2} justifyContent="center">
          <Button variant="contained" color="primary" href="/my-nfts">View My NFTs</Button>
          <Button variant="outlined" onClick={onReset}>Inscribe Another</Button>
        </Box>

        {/* ── BRC-20 Transfer Step 2 ── */}
        {showStep2 && !step2Result && (
          <Paper sx={{ mt: 4, p: 2.5, maxWidth: 520, mx: 'auto', background: alpha('#29ABE2', 0.06), border: '1px solid #1a3a4a', borderRadius: 2, textAlign: 'left' }}>
            <Typography variant="subtitle2" fontWeight={700} color="#29ABE2" gutterBottom>
              Step 2 — Send Inscription UTXO to Recipient
            </Typography>
            <Typography variant="body2" color="text.secondary" mb={2}>
              Your &ldquo;transfer&rdquo; inscription is now in your chain-fusion wallet. Enter the recipient&rsquo;s BTC address to send it.
            </Typography>
            <TextField
              fullWidth
              size="small"
              label="Recipient BTC Address"
              placeholder="bc1p… or bc1q…"
              value={step2Addr}
              onChange={e => setStep2Addr(e.target.value)}
              sx={{ mb: 1.5 }}
            />
            {step2Error && <Alert severity="error" sx={{ mb: 1.5, py: 0.5 }}>{step2Error}</Alert>}
            <Button
              variant="contained"
              disabled={!step2Addr.trim() || step2Busy}
              onClick={handleStep2Send}
              startIcon={step2Busy ? <CircularProgress size={16} sx={{ color: '#fff' }} /> : null}
              sx={{ background: '#29ABE2', '&:hover': { background: '#1a8fc4' } }}
            >
              {step2Busy ? 'Sending…' : '₿ Send to Recipient'}
            </Button>
          </Paper>
        )}

        {showStep2 && step2Result && (
          <Paper sx={{ mt: 4, p: 2.5, maxWidth: 520, mx: 'auto', background: alpha('#22c55e', 0.06), border: '1px solid #14532d', borderRadius: 2, textAlign: 'left' }}>
            <Typography variant="subtitle2" fontWeight={700} color="#22c55e" gutterBottom>
              ✓ Transfer Sent!
            </Typography>
            <Box display="flex" alignItems="center" gap={0.5}>
              <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', flex: 1 }}>{step2Result}</Typography>
              <CopyButton text={step2Result} />
              <IconButton size="small" component="a" href={`https://mempool.space/tx/${step2Result}`} target="_blank" rel="noopener noreferrer">
                <OpenInNewIcon fontSize="small" />
              </IconButton>
            </Box>
          </Paper>
        )}
      </Box>
    </motion.div>
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// Main component
// ══════════════════════════════════════════════════════════════════════════════
export default function Inscribe() {
  const { isConnected, principal, isICWallet } = useWallet();

  // ── Shared state ────────────────────────────────────────────────────────────
  const [tab,         setTab]         = useState(0);
  const [phase,       setPhase]       = useState(PHASE.INPUT);
  const [feePriority, setFeePriority] = useState(FEE_PRIORITIES[1]);   // standard
  const [destAddr,    setDestAddr]    = useState('');
  const [destLoading, setDestLoading] = useState(false);
  const [error,       setError]       = useState(null);
  const [celebrating, setCelebrate]   = useState(false);

  // Phase data
  const [fundAddress,    setFundAddress]    = useState('');
  const [estimatedSats,  setEstimatedSats]  = useState(0n);
  const [inscribeResult, setInscribeResult] = useState(null);

  // ── Ordinal state ────────────────────────────────────────────────────────────
  const [ordFile,        setOrdFile]        = useState(null);
  const [ordPreviewUrl,  setOrdPreviewUrl]  = useState(null);
  const [ordContent,     setOrdContent]     = useState(null);   // Uint8Array
  const [ordContentType, setOrdContentType] = useState('');
  const [ordUploadProg,  setOrdUploadProg]  = useState(null);

  // ── BRC-20 state ─────────────────────────────────────────────────────────────
  const [brcOp,       setBrcOp]       = useState('deploy');
  const [brcTicker,   setBrcTicker]   = useState('');
  const [brcMaxSup,   setBrcMaxSup]   = useState('21000000');
  const [brcPerMint,  setBrcPerMint]  = useState('1000');
  const [brcMintAmt,  setBrcMintAmt]  = useState('1000');
  const [brcXferAmt,  setBrcXferAmt]  = useState('100');

  // ── Rune state ───────────────────────────────────────────────────────────────
  const [runeOp,       setRuneOp]       = useState('etch');
  const [runeName,     setRuneName]     = useState('');
  const [runeSymbol,   setRuneSymbol]   = useState('');
  const [runeDivisibility, setRuneDiv]  = useState(0);
  const [runePremine,  setRunePremine]  = useState('0');
  const [runeCap,      setRuneCap]      = useState('0');
  const [runeAmt,      setRuneAmt]      = useState('1000');
  const [runeImgFile,  setRuneImgFile]  = useState(null);
  const [runeImgContent, setRuneImgContent] = useState(null);
  const [runeImgType,  setRuneImgType]  = useState('');
  const [runeBlock,    setRuneBlock]    = useState('');
  const [runeTxIndex,  setRuneTxIndex]  = useState('0');

  // ── Alkane state ─────────────────────────────────────────────────────────────
  const [alkOp,         setAlkOp]         = useState('deploy');
  const [alkName,       setAlkName]       = useState('');
  const [alkSymbol,     setAlkSymbol]     = useState('');
  const [alkFile,       setAlkFile]       = useState(null);
  const [alkContent,    setAlkContent]    = useState(null);   // Uint8Array
  const [alkContractId, setAlkContractId] = useState('');
  const [alkMethod,     setAlkMethod]     = useState('');
  const [alkCallArgs,   setAlkCallArgs]   = useState('');   // hex string

  // ── Live cost estimate ───────────────────────────────────────────────────────
  const [liveEstimateSats, setLiveEstimateSats] = useState(null);   // null = not yet computed

  // ── Platform ICP fee (fetched from canister on mount) ────────────────────────
  const [platformFee, setPlatformFee] = useState(null);   // {singleIcp, pack3Icp, pack10Icp, singleSats, ...}

  useEffect(() => {
    ccService.getPlatformFee().then(setPlatformFee).catch(() => {});
  }, []);

  // ── Derive user's ICP-derived BTC wallet address on connect ──────────────────
  // Stored separately from destAddr so balance tracking is never affected by
  // the user editing the inscription-recipient field.
  const [userWalletAddr, setUserWalletAddr] = useState('');

  useEffect(() => {
    if (!principal || !isICWallet) return;
    setDestLoading(true);
    ccService.getUserBtcAddress(principal.toString())
      .then(addr => {
        setUserWalletAddr(addr);
        // Pre-fill destination with wallet address only if user hasn't typed one yet
        setDestAddr(prev => prev || addr);
        setDestLoading(false);
      })
      .catch(() => setDestLoading(false));
  }, [principal, isICWallet]);

  // ── Fetch wallet BTC balance — always tracks userWalletAddr, not destAddr ─────
  const [walletBtcBal,        setWalletBtcBal]        = useState(null);
  const [walletBtcBalLoading, setWalletBtcBalLoading] = useState(false);

  const fetchWalletBal = useCallback(async (addr) => {
    if (!addr) return;
    setWalletBtcBalLoading(true);
    try {
      const r = await fetch(`https://mempool.space/api/address/${addr}`);
      const d = await r.json();
      const confirmed   = (d.chain_stats?.funded_txo_sum   ?? 0) - (d.chain_stats?.spent_txo_sum   ?? 0);
      const unconfirmed = (d.mempool_stats?.funded_txo_sum ?? 0) - (d.mempool_stats?.spent_txo_sum ?? 0);
      setWalletBtcBal((confirmed + unconfirmed) / 1e8);
    } catch (_) {
      // don't reset to 0 on network error — keep last known value
    } finally {
      setWalletBtcBalLoading(false);
    }
  }, []);

  // Initial fetch when wallet address is derived
  useEffect(() => { fetchWalletBal(userWalletAddr); }, [userWalletAddr, fetchWalletBal]);

  // Poll every 30 s while on the Fund screen so balance stays live
  useEffect(() => {
    if (phase !== PHASE.FUND || !userWalletAddr) return;
    fetchWalletBal(userWalletAddr); // immediate refresh on entering fund phase
    const id = setInterval(() => fetchWalletBal(userWalletAddr), 30_000);
    return () => clearInterval(id);
  }, [phase, userWalletAddr, fetchWalletBal]);

  // ── Lifted sweepTxid (shared with FundingPanel for persistence) ─────────────
  const [sweepTxid, setSweepTxid] = useState(null);

  // ── My Inscriptions records (fetched from canister) ─────────────────────────
  const [myRecords,         setMyRecords]         = useState([]);
  const [recordsLoading,    setRecordsLoading]    = useState(false);
  const [recordsOpen,       setRecordsOpen]       = useState(false);
  const [revealTxStatuses,  setRevealTxStatuses]  = useState({}); // txid → { confirmed, block_height } | { error }

  const fetchMyRecords = useCallback(async () => {
    if (!isConnected) return;
    setRecordsLoading(true);
    try {
      const res = await ccService.getMyInscriptions();
      if (res?.Ok) setMyRecords([...res.Ok].reverse()); // newest first
      else setMyRecords([]);
    } catch (_) { setMyRecords([]); }
    finally { setRecordsLoading(false); }
  }, [isConnected]);

  useEffect(() => { fetchMyRecords(); }, [fetchMyRecords]);

  // Live on-chain check: hit mempool.space for every reveal_txid
  useEffect(() => {
    const txids = [...new Set(myRecords.filter(r => r.reveal_txid).map(r => r.reveal_txid))];
    if (!txids.length) return;
    Promise.all(
      txids.map(async (txid) => {
        try {
          const res = await fetch(`https://mempool.space/api/tx/${txid}`);
          if (!res.ok) return [txid, { error: true }];
          const json = await res.json();
          return [txid, { confirmed: json.status?.confirmed ?? false, block_height: json.status?.block_height ?? null }];
        } catch { return [txid, { error: true }]; }
      })
    ).then(entries => setRevealTxStatuses(Object.fromEntries(entries)));
  }, [myRecords]);

  const handleCancelRecord = useCallback(async (fundingAddr) => {
    try {
      await ccService.cancelInscription(fundingAddr);
      await fetchMyRecords();
    } catch (e) { console.error('cancelInscription', e); }
  }, [fetchMyRecords]);

  const [retryingAddr, setRetryingAddr] = useState(null);
  const [retryResult,  setRetryResult]  = useState(null); // { addr, ok, msg }

  const handleRetryInscription = useCallback(async (fundingAddr) => {
    setRetryingAddr(fundingAddr);
    setRetryResult(null);
    try {
      const res = await ccService.retryInscription(fundingAddr, 0);
      if (res?.Ok) {
        setRetryResult({ addr: fundingAddr, ok: true, msg: `Reveal TX: ${res.Ok.reveal_txid}` });
        await fetchMyRecords();
      } else {
        const errMsg = res?.Err ? JSON.stringify(res.Err) : 'Unknown error';
        setRetryResult({ addr: fundingAddr, ok: false, msg: errMsg });
      }
    } catch (e) {
      setRetryResult({ addr: fundingAddr, ok: false, msg: e?.message ?? String(e) });
    } finally {
      setRetryingAddr(null);
    }
  }, [fetchMyRecords]);

  const handleResumeRecord = useCallback((rec) => {
    setFundAddress(rec.funding_addr);
    setEstimatedSats(rec.amount_sats);
    setPhase(PHASE.FUND);
  }, []);

  // ── localStorage session persistence ─────────────────────────────────────────
  // Key is scoped to the principal so two users on the same device don't collide.
  const draftKey = principal ? `inscribe_draft_${principal}` : null;
  const [hasDraft, setHasDraft] = useState(false);

  // Detect an existing draft whenever the principal is resolved
  useEffect(() => {
    if (!draftKey) return;
    try {
      const raw = localStorage.getItem(draftKey);
      if (raw) {
        const d = JSON.parse(raw);
        if (d.phase === PHASE.FUND) setHasDraft(true);
      }
    } catch {}
  }, [draftKey]);

  // Save draft whenever we're on the Input or Fund screen
  useEffect(() => {
    if (!draftKey || (phase !== PHASE.FUND && phase !== PHASE.INPUT)) return;
    const toB64 = (arr) => arr ? btoa(String.fromCharCode(...arr)) : null;
    try {
      localStorage.setItem(draftKey, JSON.stringify({
        phase,
        tab,
        feePriorityId:  feePriority.id,
        destAddr,
        fundAddress,
        estimatedSats:  estimatedSats.toString(),
        ordContent:     toB64(ordContent),
        ordContentType,
        brcOp, brcTicker, brcMaxSup, brcPerMint, brcMintAmt, brcXferAmt,
        runeOp, runeName, runeSymbol, runeDivisibility,
        runePremine, runeCap, runeAmt, runeBlock, runeTxIndex,
        runeImgContent: toB64(runeImgContent),
        runeImgType,
        alkOp, alkName, alkSymbol, alkContractId, alkMethod,
        alkContent:     toB64(alkContent),
        sweepTxid:      sweepTxid || '',
        savedAt:        Date.now(),
      }));
    } catch {}
  }, [
    draftKey, phase, tab, feePriority, destAddr, fundAddress, estimatedSats,
    ordContent, ordContentType,
    brcOp, brcTicker, brcMaxSup, brcPerMint, brcMintAmt, brcXferAmt,
    runeOp, runeName, runeSymbol, runeDivisibility, runePremine, runeCap,
    runeAmt, runeBlock, runeTxIndex, runeImgContent, runeImgType,
    alkOp, alkName, alkSymbol, alkContractId, alkMethod, alkContent,
    sweepTxid,
  ]);

  const resumeDraft = useCallback(() => {
    if (!draftKey) return;
    try {
      const raw = localStorage.getItem(draftKey);
      if (!raw) return;
      const d = JSON.parse(raw);
      const fromB64 = (b64) =>
        b64 ? new Uint8Array(atob(b64).split('').map(c => c.charCodeAt(0))) : null;
      setTab(d.tab ?? 0);
      setFeePriority(FEE_PRIORITIES.find(f => f.id === d.feePriorityId) ?? FEE_PRIORITIES[1]);
      setDestAddr(d.destAddr ?? '');
      setFundAddress(d.fundAddress ?? '');
      setEstimatedSats(BigInt(d.estimatedSats ?? '0'));
      setOrdContent(fromB64(d.ordContent));
      setOrdContentType(d.ordContentType ?? '');
      setBrcOp(d.brcOp ?? 'deploy');
      setBrcTicker(d.brcTicker ?? '');
      setBrcMaxSup(d.brcMaxSup ?? '21000000');
      setBrcPerMint(d.brcPerMint ?? '1000');
      setBrcMintAmt(d.brcMintAmt ?? '1000');
      setBrcXferAmt(d.brcXferAmt ?? '100');
      setRuneOp(d.runeOp ?? 'etch');
      setRuneName(d.runeName ?? '');
      setRuneSymbol(d.runeSymbol ?? '');
      setRuneDiv(d.runeDivisibility ?? 0);
      setRunePremine(d.runePremine ?? '0');
      setRuneCap(d.runeCap ?? '0');
      setRuneAmt(d.runeAmt ?? '1000');
      setRuneBlock(d.runeBlock ?? '');
      setRuneTxIndex(d.runeTxIndex ?? '0');
      setRuneImgContent(fromB64(d.runeImgContent));
      setRuneImgType(d.runeImgType ?? '');
      setAlkOp(d.alkOp ?? 'deploy');
      setAlkName(d.alkName ?? '');
      setAlkSymbol(d.alkSymbol ?? '');
      setAlkContractId(d.alkContractId ?? '');
      setAlkMethod(d.alkMethod ?? '');
      setAlkContent(fromB64(d.alkContent));
      setSweepTxid(d.sweepTxid || null);
      setPhase(d.phase === PHASE.INPUT ? PHASE.INPUT : PHASE.FUND);
      setHasDraft(false);
    } catch {}
  }, [draftKey]);

  const discardDraft = useCallback(() => {
    if (draftKey) localStorage.removeItem(draftKey);
    setHasDraft(false);
  }, [draftKey]);

  // ── Reset phase when tab changes ─────────────────────────────────────────────
  const handleTabChange = (_, newTab) => {
    setTab(newTab);
    setPhase(PHASE.INPUT);
    setError(null);
    setFundAddress('');
    setEstimatedSats(0n);
    setInscribeResult(null);
    setCelebrate(false);
    setAlkOp('deploy');
    setLiveEstimateSats(null);
  };

  // ── File reading helpers ─────────────────────────────────────────────────────
  const readFileBytes = (file) => new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload  = (e) => resolve(new Uint8Array(e.target.result));
    reader.onerror = reject;
    reader.readAsArrayBuffer(file);
  });

  const handleOrdFileChange = async (e) => {
    const f = e.target.files?.[0];
    if (!f) return;
    setOrdFile(f);
    setOrdContentType(f.type || 'application/octet-stream');
    if (f.type.startsWith('image/')) setOrdPreviewUrl(URL.createObjectURL(f));
    else setOrdPreviewUrl(null);
    setOrdUploadProg(0);
    try {
      const bytes = await readFileBytes(f);
      setOrdContent(bytes);
      setOrdUploadProg(1);
    } catch {
      setError('Failed to read file');
      setOrdUploadProg(null);
    }
  };

  const handleRuneImgChange = async (e) => {
    const f = e.target.files?.[0];
    if (!f) return;
    setRuneImgFile(f);
    setRuneImgType(f.type || 'image/png');
    try {
      const bytes = await readFileBytes(f);
      setRuneImgContent(bytes);
    } catch {
      setError('Failed to read image file');
    }
  };

  const handleAlkFileChange = async (e) => {
    const f = e.target.files?.[0];
    if (!f) return;
    setAlkFile(f);
    try {
      const bytes = await readFileBytes(f);
      setAlkContent(bytes);
    } catch {
      setError('Failed to read WASM file');
    }
  };

  // ── Live cost estimate (debounced 400ms — this is a query, no cycles consumed) ─
  useEffect(() => {
    let contentLen = 0;
    if      (tab === 0) contentLen = ordContent?.length ?? 0;
    else if (tab === 1) contentLen = 220;                                     // BRC-20 JSON ~220 B
    else if (tab === 2) contentLen = runeOp === 'etch' ? (runeImgContent?.length ?? 220) : 60;
    else if (tab === 3 && alkOp === 'deploy') contentLen = alkContent?.length ?? 0;
    else if (tab === 3 && alkOp === 'call')   contentLen = 280;               // call JSON ~280 B
    if (contentLen === 0) { setLiveEstimateSats(null); return; }
    const id = setTimeout(async () => {
      try {
        const sats = await ccService.estimateInscriptionCost(contentLen, 0, feePriority.satVb);
        setLiveEstimateSats(Number(sats));
      } catch (_) { setLiveEstimateSats(null); }
    }, 400);
    return () => clearTimeout(id);
  }, [tab, feePriority, ordContent, alkContent, alkOp, runeOp, runeImgContent]);

  // ── PHASE: estimate + get funding address ────────────────────────────────────
  const handleProceedToFund = useCallback(async () => {
    setError(null);
    setPhase(PHASE.ESTIMATING);
    try {
      let addr;
      let estSats;

      if (tab === 0) {
        // Ordinal — register intent first so canister timer can auto-reveal
        estSats = await ccService.estimateInscriptionCost(ordContent.length, 0, feePriority.satVb);
        addr = await ccService.registerInscriptionIntent(
          ordContentType, ordContent, destAddr, feePriority.satVb,
          Number(estSats), ordFile?.name ? `Ordinal: ${ordFile.name}` : 'Ordinal',
        );

      } else if (tab === 1) {
        // BRC-20 — derive address using exact same JSON the canister will build
        if (brcOp === 'deploy') {
          addr = await ccService.getDeployBrc20Address(brcTicker.toUpperCase(), BigInt(brcMaxSup || '0'), BigInt(brcPerMint || '0'));
          const jsonLen = JSON.stringify({p:'brc-20',op:'deploy',tick:brcTicker,max:brcMaxSup,lim:brcPerMint}).length;
          estSats = await ccService.estimateInscriptionCost(jsonLen, 0, feePriority.satVb);
        } else if (brcOp === 'mint') {
          addr = await ccService.getMintBrc20Address(brcTicker.toUpperCase(), BigInt(brcMintAmt || '0'));
          const jsonLen = JSON.stringify({p:'brc-20',op:'mint',tick:brcTicker,amt:brcMintAmt}).length;
          estSats = await ccService.estimateInscriptionCost(jsonLen, 0, feePriority.satVb);
        } else {
          addr = await ccService.getTransferBrc20Address(brcTicker.toUpperCase(), BigInt(brcXferAmt || '0'));
          const jsonLen = JSON.stringify({p:'brc-20',op:'transfer',tick:brcTicker,amt:brcXferAmt}).length;
          estSats = await ccService.estimateInscriptionCost(jsonLen, 0, feePriority.satVb);
        }

      } else if (tab === 2) {
        if (runeOp === 'etch') {
          // Use the dedicated canister function — builds real runestone bytes internally
          // so the P2TR address matches execute_inscription exactly
          addr = await ccService.getEtchRuneAddress({
            runeName:      runeName.toUpperCase(),
            symbol:        runeSymbol.slice(0, 5) || '•',
            divisibility:  Number(runeDivisibility),
            premine:       runePremine || '0',
            cap:           runeCap     || '0',
            amountPerMint: runeAmt     || '0',
            imageContentType: runeImgType,
            imageContent:     runeImgContent ?? new Uint8Array(),
          });
          // Estimate: image bytes + ~200 bytes for runestone + inscription envelope
          const estContentLen = (runeImgContent?.length ?? 0) + 200;
          estSats = await ccService.estimateInscriptionCost(estContentLen, 0, feePriority.satVb);
        } else {
          // mint — address is derived from "mint:<block>:<tx>" content, same as canister
          addr = await ccService.getMintRuneAddress(runeBlock, Number(runeTxIndex));
          estSats = await ccService.estimateInscriptionCost(50, 0, feePriority.satVb);
        }

      } else {
        // Alkane
        if (alkOp === 'call') {
          const dummyContent = new Uint8Array(280); // call JSON ~280 bytes
          addr = await ccService.getInscriptionAddress('text/plain;charset=utf-8', dummyContent);
          estSats = await ccService.estimateInscriptionCost(280, 0, feePriority.satVb);
        } else {
          addr = await ccService.getInscriptionAddress('application/wasm', alkContent);
          estSats = await ccService.estimateInscriptionCost(alkContent.length, 0, feePriority.satVb);
        }
      }

      setFundAddress(addr);
      setEstimatedSats(estSats);
      setPhase(PHASE.FUND);
    } catch (e) {
      setError('Could not fetch funding address: ' + e.message);
      setPhase(PHASE.INPUT);
    }
  }, [tab, ordContent, ordContentType, feePriority, runeOp, runeImgContent, runeName, runeSymbol,
      runeDivisibility, runePremine, runeCap, runeAmt, runeImgType, runeBlock, runeTxIndex,
      alkContent, alkOp, brcOp, brcTicker, brcMaxSup, brcPerMint, brcMintAmt, brcXferAmt]);

  // ── PHASE: inscribe ──────────────────────────────────────────────────────────
  const handleInscribe = useCallback(async () => {
    setError(null);
    setPhase(PHASE.INSCRIBING);
    const feeRate = feePriority.satVb;
    try {
      // Approve platform ICP fee before the canister transfers it
      const feeE8s = platformFee?.singleIcp ?? 10_000_000;
      const approveRes = await ccService.approveInscriptionFee(feeE8s + 10_000);
      if (approveRes?.Err) throw new Error('ICP fee approval failed: ' + JSON.stringify(approveRes.Err));

      let result;

      if (tab === 0) {
        result = await ccService.inscribeOrdinal(ordContentType, ordContent, destAddr, feeRate);

      } else if (tab === 1) {
        if (brcOp === 'deploy') {
          result = await ccService.deployBrc20(
            brcTicker.toUpperCase(), BigInt(brcMaxSup), BigInt(brcPerMint), destAddr, feeRate,
          );
        } else if (brcOp === 'mint') {
          result = await ccService.mintBrc20(brcTicker.toUpperCase(), BigInt(brcMintAmt), destAddr, feeRate);
        } else {
          result = await ccService.transferBrc20Inscribe(brcTicker.toUpperCase(), BigInt(brcXferAmt), destAddr, feeRate);
        }

      } else if (tab === 2) {
        if (runeOp === 'etch') {
          result = await ccService.etchRune({
            runeName:         runeName.toUpperCase(),
            symbol:           runeSymbol.slice(0, 5) || '•',
            divisibility:     Number(runeDivisibility),
            premine:          BigInt(runePremine || '0'),
            cap:              BigInt(runeCap || '0'),
            amountPerMint:    BigInt(runeAmt || '0'),
            imageContentType: runeImgType,
            imageContent:     runeImgContent ?? new Uint8Array(),
            destBtcAddr:      destAddr,
            feeRate,
          });
        } else {
          result = await ccService.mintRune(BigInt(runeBlock), Number(runeTxIndex), destAddr, feeRate);
        }

      } else {
        if (alkOp === 'deploy') {
          result = await ccService.deployAlkane(alkName, alkSymbol, alkContent, destAddr, feeRate);
        } else {
          result = await ccService.executeAlkane(
            alkContractId, alkMethod, hexToBytes(alkCallArgs), destAddr, feeRate,
          );
        }
      }

      setInscribeResult(result);
      setPhase(PHASE.DONE);
      setCelebrate(true);
      setTimeout(() => setCelebrate(false), 2000);
      fetchMyRecords(); // update inscription status to "inscribed"
    } catch (e) {
      setError('Inscription failed: ' + e.message);
      setPhase(PHASE.FUND);   // Allow retry from fund phase
    }
  }, [
    tab, feePriority, destAddr, platformFee,
    ordContentType, ordContent,
    brcOp, brcTicker, brcMaxSup, brcPerMint, brcMintAmt, brcXferAmt,
    runeOp, runeName, runeSymbol, runeDivisibility, runePremine, runeCap, runeAmt, runeImgType, runeImgContent, runeBlock, runeTxIndex,
    alkOp, alkName, alkSymbol, alkContent, alkContractId, alkMethod, alkCallArgs,
    fetchMyRecords,
  ]);

  // ── Reset ────────────────────────────────────────────────────────────────────
  const handleReset = () => {
    if (draftKey) localStorage.removeItem(draftKey);
    setPhase(PHASE.INPUT);
    setSweepTxid(null);
    setError(null);
    setFundAddress('');
    setEstimatedSats(0n);
    setInscribeResult(null);
    setCelebrate(false);
    setOrdFile(null); setOrdPreviewUrl(null); setOrdContent(null); setOrdContentType(''); setOrdUploadProg(null);
    setBrcTicker(''); setBrcMaxSup('21000000'); setBrcPerMint('1000'); setBrcMintAmt('1000'); setBrcXferAmt('100');
    setRuneName(''); setRuneSymbol(''); setRunePremine('0'); setRuneCap('0'); setRuneAmt('1000'); setRuneBlock(''); setRuneImgFile(null); setRuneImgContent(null);
    setAlkOp('deploy'); setAlkName(''); setAlkSymbol(''); setAlkFile(null); setAlkContent(null);
    setAlkContractId(''); setAlkMethod(''); setAlkCallArgs('');
    setLiveEstimateSats(null);
  };

  // ── Validation ────────────────────────────────────────────────────────────────
  const destOk = destAddr.trim().length > 5;

  const canProceed = (() => {
    if (!destOk) return false;
    if (tab === 0) return !!ordContent;
    if (tab === 1) {
      const t = brcTicker.trim();
      if (!t || t.length > 5) return false;
      if (brcOp === 'deploy') return !!brcMaxSup && !!brcPerMint;
      if (brcOp === 'mint')   return !!brcMintAmt;
      return !!brcXferAmt;
    }
    if (tab === 2) {
      if (runeOp === 'etch') {
        const letters = runeName.replace(/[^A-Z]/g, '');
        return letters.length >= 1 && runeSymbol.trim().length >= 1;
      }
      return !!runeBlock && !isNaN(Number(runeBlock));
    }
    // Alkane
    if (alkOp === 'call') return !!alkContractId.trim() && !!alkMethod.trim();
    return !!alkContent && !!alkName.trim() && !!alkSymbol.trim();
  })();

  // ── Guards ────────────────────────────────────────────────────────────────────
  if (!isConnected) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <MascotCommentary animal="bear" context="empty" override="Connect your wallet to inscribe on Bitcoin! 🐻" sx={{ justifyContent: 'center', mb: 3 }} />
        <Typography variant="h5" fontWeight={700} gutterBottom>Bitcoin Inscription Studio</Typography>
        <Typography color="text.secondary">Connect your wallet to get started.</Typography>
      </Container>
    );
  }

  if (!isICWallet) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <Alert severity="warning" sx={{ mb: 3, maxWidth: 540, mx: 'auto', textAlign: 'left' }}>
          <Typography variant="subtitle1" fontWeight={700} gutterBottom>Internet Computer Wallet Required</Typography>
          Inscriptions use threshold Schnorr signing on ICP to create Bitcoin transactions.
          Xverse and Phantom wallets cannot sign IC calls.{' '}
          Connect with <strong>Internet Identity</strong> or <strong>Plug Wallet</strong>.
        </Alert>
        <Button variant="outlined" href="/">← Back to Explore</Button>
      </Container>
    );
  }

  // ── Done phase ────────────────────────────────────────────────────────────────
  if (phase === PHASE.DONE) {
    return (
      <Container maxWidth="md" sx={{ py: 6 }}>
        <FlowStepper activeStep={3} />
        <DonePanel result={inscribeResult} tab={tab} brcOp={brcOp} feePriority={feePriority} onReset={handleReset} celebrating={celebrating} />
      </Container>
    );
  }

  // ── Fund phase ────────────────────────────────────────────────────────────────
  if (phase === PHASE.FUND || phase === PHASE.INSCRIBING) {
    // activeStep: 1 = Fund (waiting), 2 = Confirming (inscribing)
    const stepperStep = phase === PHASE.INSCRIBING ? 2 : 1;
    return (
      <Container maxWidth="md" sx={{ py: 6 }}>
        <Typography variant="h4" fontWeight={800} gutterBottom>₿ Bitcoin Inscription Studio</Typography>
        <FlowStepper activeStep={stepperStep} />
        {tab === 0 && (
          <Alert severity="info" sx={{ mb: 2, fontSize: '0.82rem', background: alpha('#f7931a', 0.07), border: '1px solid #5a3a0a', color: '#e0a060', '& .MuiAlert-icon': { color: '#f7931a' } }}>
            ⚡ <strong>Auto-reveal queued</strong> — the canister checks every ~15 min and will complete your inscription automatically once funded. Or click <strong>Continue →</strong> now for an immediate reveal.
          </Alert>
        )}
        <FundingPanel
          address={fundAddress}
          estimatedSats={estimatedSats}
          loading={phase === PHASE.INSCRIBING}
          onConfirm={handleInscribe}
          onBack={() => {
            if (draftKey) localStorage.removeItem(draftKey);
            setSweepTxid(null);
            setPhase(PHASE.INPUT);
          }}
          walletBtcBal={walletBtcBal}
          walletBtcBalLoading={walletBtcBalLoading}
          onRefreshWalletBal={() => fetchWalletBal(userWalletAddr)}
          feePriorityId={feePriority.id}
          feeSatVb={feePriority.satVb}
          sweepTxid={sweepTxid}
          onSweepTxid={setSweepTxid}
          onPayFromWallet={isConnected ? async () => {
            const label =
              tab === 0 ? `Ordinal${ordFile ? ': ' + ordFile.name : ''}`
              : tab === 1 ? `BRC-20: ${brcOp} ${brcTicker || ''}`.trim()
              : tab === 2 ? `Rune: ${runeOp === 'etch' ? (runeName || 'New Rune') : 'Mint'}`
              : `Alkane: ${alkOp} ${alkName || ''}`.trim();
            const ct = tab === 0 ? (ordContentType || '') : '';
            const res = await ccService.fundInscriptionAddress(fundAddress, estimatedSats, feePriority.id, ct, label);
            if (res?.Err) {
              const errMsg = typeof res.Err === 'string' ? res.Err : Object.values(res.Err)[0] ?? 'Unknown error';
              throw new Error(errMsg);
            }
            fetchMyRecords(); // refresh inscription dashboard in background
            return typeof res === 'string' ? res : (res?.Ok ?? null);
          } : null}
        />
        {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}
      </Container>
    );
  }

  // ── Input phase (+ estimating overlay) ───────────────────────────────────────
  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      <Typography variant="h4" fontWeight={800} gutterBottom>₿ Bitcoin Inscription Studio</Typography>
      <Typography variant="body2" color="text.secondary" mb={3}>
        Inscribe Ordinals, deploy BRC-20 tokens, etch Runes, or launch Alkane WASM modules — all via ICP threshold Schnorr.
      </Typography>

      <Grid container spacing={4}>
        {/* ─── Resume draft banner ─── */}
        {hasDraft && (
          <Grid item xs={12}>
            <Alert
              severity="info"
              action={
                <Box display="flex" gap={1} alignItems="center">
                  <Button size="small" variant="contained" onClick={resumeDraft}>Resume</Button>
                  <Button size="small" variant="outlined" onClick={discardDraft}>Discard</Button>
                </Box>
              }
            >
              You have an in-progress inscription waiting for Bitcoin confirmation — tap <strong>Resume</strong> to return to the funding screen.
            </Alert>
          </Grid>
        )}

        {/* ─── My Inscriptions dashboard ─── */}
        {isConnected && (
          <Grid item xs={12}>
            <Paper sx={{ background: alpha('#f7931a', 0.03), border: '1px solid #2a1f0a', borderRadius: 2 }}>
              {/* Header row */}
              <Box
                display="flex" alignItems="center" justifyContent="space-between"
                sx={{ px: 2.5, py: 1.5, cursor: 'pointer', userSelect: 'none' }}
                onClick={() => setRecordsOpen(o => !o)}
              >
                <Box display="flex" alignItems="center" gap={1}>
                  <Typography variant="subtitle2" fontWeight={700} color="#f7931a">
                    My Inscriptions
                  </Typography>
                  {myRecords.length > 0 && (
                    <Chip
                      label={myRecords.length}
                      size="small"
                      sx={{ height: 18, fontSize: '0.7rem', background: alpha('#f7931a', 0.18), color: '#f7931a' }}
                    />
                  )}
                  {recordsLoading && <CircularProgress size={14} sx={{ color: '#f7931a' }} />}
                </Box>
                <Box display="flex" alignItems="center" gap={1}>
                  <IconButton size="small" onClick={(e) => { e.stopPropagation(); fetchMyRecords(); }} title="Refresh">
                    <RefreshIcon fontSize="small" />
                  </IconButton>
                  <Typography variant="caption" color="text.disabled">
                    {recordsOpen ? '▲' : '▼'}
                  </Typography>
                </Box>
              </Box>

              <Collapse in={recordsOpen}>
                <Divider sx={{ borderColor: '#2a1f0a' }} />
                {myRecords.length === 0 ? (
                  <Typography variant="body2" color="text.disabled" sx={{ px: 2.5, py: 2 }}>
                    No inscriptions yet. Fund an inscription to see it here.
                  </Typography>
                ) : (
                  <Box sx={{ px: 2, py: 1.5, display: 'flex', flexDirection: 'column', gap: 1.5 }}>
                    {myRecords.map((rec) => {
                      const statusColor =
                        rec.status === 'inscribed'  ? '#22c55e' :
                        rec.status === 'cancelled'  ? '#6b7280' :
                        rec.status === 'funded'     ? '#3b82f6' : '#f59e0b'; // waiting
                      const statusLabel =
                        rec.status === 'inscribed'  ? '✓ Inscribed'  :
                        rec.status === 'cancelled'  ? '✗ Cancelled'  :
                        rec.status === 'funded'     ? '⚡ Funded'    : '⏳ Waiting';
                      const createdDate = new Date(Number(rec.created_at) / 1_000_000);
                      const shortAddr = rec.funding_addr
                        ? rec.funding_addr.slice(0, 10) + '…' + rec.funding_addr.slice(-6)
                        : '—';
                      return (
                        <Paper key={String(rec.id)} variant="outlined" sx={{
                          p: 1.5,
                          borderColor: '#2a1f0a',
                          background: alpha('#000', 0.25),
                          borderRadius: 1.5,
                        }}>
                          <Box display="flex" alignItems="flex-start" justifyContent="space-between" gap={1} flexWrap="wrap">
                            <Box flex={1} minWidth={0}>
                              <Box display="flex" alignItems="center" gap={1} flexWrap="wrap" mb={0.5}>
                                <Chip
                                  label={statusLabel}
                                  size="small"
                                  sx={{ height: 20, fontSize: '0.7rem', background: alpha(statusColor, 0.15), color: statusColor, fontWeight: 700, border: `1px solid ${alpha(statusColor, 0.3)}` }}
                                />
                                <Typography variant="body2" fontWeight={600} noWrap sx={{ maxWidth: 260 }}>
                                  {rec.label || 'Inscription'}
                                </Typography>
                              </Box>
                              <Typography variant="caption" color="text.disabled" display="block">
                                {Number(rec.amount_sats).toLocaleString()} sats · {shortAddr} · {createdDate.toLocaleDateString()}
                              </Typography>
                              {rec.sweep_txid && (
                                <Box display="flex" alignItems="center" gap={0.5} mt={0.5}>
                                  <Typography variant="caption" color="text.disabled">Fund tx:</Typography>
                                  <Tooltip title={rec.sweep_txid}>
                                    <Typography
                                      component="a"
                                      href={`https://mempool.space/tx/${rec.sweep_txid}`}
                                      target="_blank" rel="noreferrer"
                                      variant="caption" sx={{ color: '#f7931a', textDecoration: 'none', '&:hover': { textDecoration: 'underline' } }}
                                    >
                                      {rec.sweep_txid.slice(0, 8)}…{rec.sweep_txid.slice(-6)}
                                    </Typography>
                                  </Tooltip>
                                  <OpenInNewIcon sx={{ fontSize: 11, color: '#f7931a' }} />
                                </Box>
                              )}
                              {rec.reveal_txid && (() => {
                                const txStat = revealTxStatuses[rec.reveal_txid];
                                const chainBadgeLabel = !txStat ? '🔍 Checking…'
                                  : txStat.error ? '⚠ Unverifiable'
                                  : txStat.confirmed ? `⛓ On-chain ✓${txStat.block_height ? ' (block ' + txStat.block_height + ')' : ''}`
                                  : '⏳ Not yet confirmed';
                                const chainBadgeColor = !txStat ? '#9ca3af'
                                  : txStat.error ? '#f59e0b'
                                  : txStat.confirmed ? '#22c55e'
                                  : '#f59e0b';
                                const showRetry = rec.content_b64 && !txStat?.confirmed;
                                return (
                                  <>
                                    <Box display="flex" alignItems="center" gap={0.5} mt={0.25}>
                                      <Typography variant="caption" color="text.disabled">Reveal tx:</Typography>
                                      <Tooltip title={rec.reveal_txid}>
                                        <Typography
                                          component="a"
                                          href={`https://mempool.space/tx/${rec.reveal_txid}`}
                                          target="_blank" rel="noreferrer"
                                          variant="caption" sx={{ color: '#22c55e', textDecoration: 'none', '&:hover': { textDecoration: 'underline' } }}
                                        >
                                          {rec.reveal_txid.slice(0, 8)}…{rec.reveal_txid.slice(-6)}
                                        </Typography>
                                      </Tooltip>
                                      <OpenInNewIcon sx={{ fontSize: 11, color: '#22c55e' }} />
                                    </Box>
                                    <Box mt={0.25} display="flex" alignItems="center" gap={1} flexWrap="wrap">
                                      <Chip
                                        label={chainBadgeLabel}
                                        size="small"
                                        sx={{ height: 18, fontSize: '0.65rem', background: alpha(chainBadgeColor, 0.12), color: chainBadgeColor, border: `1px solid ${alpha(chainBadgeColor, 0.3)}`, fontWeight: 600 }}
                                      />
                                      {showRetry && (
                                        <Button
                                          size="small" variant="outlined"
                                          disabled={retryingAddr === rec.funding_addr}
                                          onClick={() => handleRetryInscription(rec.funding_addr)}
                                          sx={{ fontSize: '0.65rem', py: 0, px: 1, minWidth: 0, height: 18, borderColor: '#f7931a', color: '#f7931a', '&:hover': { borderColor: '#f7931a', background: alpha('#f7931a', 0.08) } }}
                                        >
                                          {retryingAddr === rec.funding_addr ? '⏳ Retrying…' : '↺ Retry Reveal'}
                                        </Button>
                                      )}
                                    </Box>
                                    {retryResult?.addr === rec.funding_addr && (
                                      <Typography variant="caption" sx={{ color: retryResult.ok ? '#22c55e' : '#ef4444', mt: 0.25, display: 'block', wordBreak: 'break-all' }}>
                                        {retryResult.ok ? `✓ ${retryResult.msg}` : `✗ ${retryResult.msg}`}
                                      </Typography>
                                    )}
                                  </>
                                );
                              })()}
                            </Box>
                            {rec.status === 'waiting' && (
                              <Box display="flex" flexDirection="column" gap={0.75} alignItems="flex-end">
                                <Button
                                  size="small" variant="outlined" color="warning"
                                  onClick={() => handleResumeRecord(rec)}
                                  sx={{ fontSize: '0.7rem', py: 0.25, px: 1.25, minWidth: 0 }}
                                >
                                  Resume
                                </Button>
                                <Button
                                  size="small" variant="text" color="error"
                                  onClick={() => handleCancelRecord(rec.funding_addr)}
                                  sx={{ fontSize: '0.7rem', py: 0.25, px: 1.25, minWidth: 0 }}
                                >
                                  Cancel
                                </Button>
                              </Box>
                            )}
                            {/* Retry button for inscribed records stuck with no confirmed reveal TX */}
                            {rec.status === 'inscribed' && rec.content_b64 && !rec.reveal_txid && (
                              <Box display="flex" flexDirection="column" gap={0.75} alignItems="flex-end">
                                <Button
                                  size="small" variant="outlined"
                                  disabled={retryingAddr === rec.funding_addr}
                                  onClick={() => handleRetryInscription(rec.funding_addr)}
                                  sx={{ fontSize: '0.7rem', py: 0.25, px: 1.25, minWidth: 0, borderColor: '#f7931a', color: '#f7931a', '&:hover': { borderColor: '#f7931a', background: alpha('#f7931a', 0.08) } }}
                                >
                                  {retryingAddr === rec.funding_addr ? '⏳ Retrying…' : '↺ Retry Reveal'}
                                </Button>
                              </Box>
                            )}
                          </Box>
                        </Paper>
                      );
                    })}
                  </Box>
                )}
              </Collapse>
            </Paper>
          </Grid>
        )}

        {/* ─── Left: form ─── */}
        <Grid item xs={12} md={8}>

          {/* Tab bar */}
          <Tabs
            value={tab}
            onChange={handleTabChange}
            variant="scrollable"
            scrollButtons="auto"
            sx={{ mb: 3, borderBottom: '1px solid #1a2847' }}
          >
            {TABS.map((label, i) => (
              <Tab key={i} label={label} sx={{ fontWeight: 700, textTransform: 'none' }} />
            ))}
          </Tabs>

          {/* ══ Tab 0: Ordinal ══ */}
          <AnimatePresence mode="wait">
            {tab === 0 && (
              <motion.div key="ordinal"
                initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -10 }}
                transition={{ duration: 0.2 }}
              >
                <Box display="flex" flexDirection="column" gap={2}>
                  <Typography variant="subtitle1" fontWeight={700} color="text.secondary">
                    INSCRIBE AN ORDINAL
                  </Typography>

                  {/* File drop zone */}
                  <input type="file" id="ord-file"
                    accept="image/*,text/*,application/json,application/wasm,application/octet-stream"
                    style={{ display: 'none' }} onChange={handleOrdFileChange} />
                  <Box component="label" htmlFor="ord-file" sx={{
                    display: 'block', border: `2px dashed ${alpha('#f7931a', 0.3)}`,
                    borderRadius: 2, p: 3, textAlign: 'center', cursor: 'pointer',
                    background: alpha('#f7931a', 0.03),
                    '&:hover': { borderColor: '#f7931a', background: alpha('#f7931a', 0.06) },
                  }}>
                    {ordPreviewUrl
                      ? <Box component="img" src={ordPreviewUrl} alt="preview"
                          sx={{ maxHeight: 200, borderRadius: 1, objectFit: 'contain' }} />
                      : ordFile
                        ? <Typography color="text.secondary">{ordFile.name} ({Math.round(ordFile.size / 1024)} KB)</Typography>
                        : <>
                            <Typography color="text.secondary">Click to upload content to inscribe</Typography>
                            <Typography variant="caption" color="text.disabled">PNG, JPG, GIF, SVG, TXT, JSON, WASM, etc.</Typography>
                          </>
                    }
                  </Box>

                  {ordUploadProg !== null && ordUploadProg < 1 && (
                    <Box>
                      <LinearProgress variant="indeterminate" sx={{ borderRadius: 1 }} />
                      <Typography variant="caption" color="text.secondary">Reading file…</Typography>
                    </Box>
                  )}
                  {ordContent && (
                    <Chip label={`✓ ${ordFile.name} ready (${ordContent.length.toLocaleString()} bytes)`}
                      size="small"
                      sx={{ background: alpha('#f7931a', 0.1), color: '#f7931a', alignSelf: 'flex-start' }} />
                  )}

                  <TextField label="Content Type (MIME)" size="small" value={ordContentType}
                    onChange={e => setOrdContentType(e.target.value)}
                    placeholder="image/png" />
                </Box>
              </motion.div>
            )}

            {/* ══ Tab 1: BRC-20 ══ */}
            {tab === 1 && (
              <motion.div key="brc20"
                initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -10 }}
                transition={{ duration: 0.2 }}
              >
                <Box display="flex" flexDirection="column" gap={2}>
                  <Typography variant="subtitle1" fontWeight={700} color="text.secondary">
                    BRC-20 TOKEN OPERATION
                  </Typography>

                  {/* Operation radio */}
                  <ToggleButtonGroup value={brcOp} exclusive onChange={(_, v) => v && setBrcOp(v)} size="small">
                    {BRC20_OPS.map(op => (
                      <ToggleButton key={op.id} value={op.id}
                        sx={{ textTransform: 'none', fontWeight: 700,
                          '&.Mui-selected': { background: alpha('#f7931a', 0.12), color: '#f7931a' } }}>
                        {op.label}
                      </ToggleButton>
                    ))}
                  </ToggleButtonGroup>

                  {/* Ticker — always shown */}
                  <TextField label="Ticker (1–5 chars)" size="small" value={brcTicker}
                    onChange={e => setBrcTicker(e.target.value.toUpperCase().slice(0, 5))}
                    placeholder="PEPE" />

                  {brcOp === 'deploy' && (
                    <>
                      <TextField label="Max Supply" size="small" type="number" value={brcMaxSup}
                        onChange={e => setBrcMaxSup(e.target.value)} />
                      <TextField label="Limit per Mint" size="small" type="number" value={brcPerMint}
                        onChange={e => setBrcPerMint(e.target.value)} />
                    </>
                  )}
                  {brcOp === 'mint' && (
                    <TextField label="Mint Amount" size="small" type="number" value={brcMintAmt}
                      onChange={e => setBrcMintAmt(e.target.value)} />
                  )}
                  {brcOp === 'transfer' && (
                    <TextField label="Transfer Amount" size="small" type="number" value={brcXferAmt}
                      onChange={e => setBrcXferAmt(e.target.value)} />
                  )}
                </Box>
              </motion.div>
            )}

            {/* ══ Tab 2: Rune ══ */}
            {tab === 2 && (
              <motion.div key="rune"
                initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -10 }}
                transition={{ duration: 0.2 }}
              >
                <Box display="flex" flexDirection="column" gap={2}>
                  <Typography variant="subtitle1" fontWeight={700} color="text.secondary">
                    RUNE OPERATION
                  </Typography>

                  <ToggleButtonGroup value={runeOp} exclusive onChange={(_, v) => v && setRuneOp(v)} size="small">
                    {RUNE_OPS.map(op => (
                      <ToggleButton key={op.id} value={op.id}
                        sx={{ textTransform: 'none', fontWeight: 700,
                          '&.Mui-selected': { background: alpha('#f7931a', 0.12), color: '#f7931a' } }}>
                        {op.label}
                      </ToggleButton>
                    ))}
                  </ToggleButtonGroup>

                  {runeOp === 'etch' && (
                    <>
                      <TextField
                        label="Rune Name (use • as spacer)"
                        size="small" value={runeName}
                        onChange={e => {
                          // Only allow A-Z and • (spacer); spaces auto-convert to •
                          const val = e.target.value
                            .toUpperCase()
                            .replace(/ /g, '•')
                            .replace(/[^A-Z•]/g, '');
                          setRuneName(val);
                        }}
                        placeholder="DOG•GO•TO•THE•MOON"
                        helperText="Letters A–Z only. Use • to separate words (e.g. MY•RUNE)."
                      />
                      <TextField label="Symbol (1–5 chars)" size="small" value={runeSymbol}
                        onChange={e => setRuneSymbol(e.target.value.slice(0, 5))}
                        placeholder="💎" />

                      <Grid container spacing={2}>
                        <Grid item xs={6}>
                          <TextField label="Divisibility (0–38)" size="small" fullWidth type="number"
                            value={runeDivisibility}
                            onChange={e => setRuneDiv(Math.max(0, Math.min(38, parseInt(e.target.value) || 0)))}
                            InputProps={{ inputProps: { min: 0, max: 38 } }} />
                        </Grid>
                        <Grid item xs={6}>
                          <TextField label="Premine amount" size="small" fullWidth type="number"
                            value={runePremine} onChange={e => setRunePremine(e.target.value)} />
                        </Grid>
                        <Grid item xs={6}>
                          <TextField label="Open-mint cap (0 = none)" size="small" fullWidth type="number"
                            value={runeCap} onChange={e => setRuneCap(e.target.value)} />
                        </Grid>
                        <Grid item xs={6}>
                          <TextField label="Units per mint" size="small" fullWidth type="number"
                            value={runeAmt} onChange={e => setRuneAmt(e.target.value)} />
                        </Grid>
                      </Grid>

                      {/* Optional icon */}
                      <Box>
                        <Typography variant="caption" color="text.secondary" fontWeight={700}>
                          RUNE ICON (optional)
                        </Typography>
                        <input type="file" id="rune-img" accept="image/*"
                          style={{ display: 'none' }} onChange={handleRuneImgChange} />
                        <Box component="label" htmlFor="rune-img" sx={{
                          display: 'inline-block', mt: 0.5, cursor: 'pointer',
                          border: `1px dashed ${alpha('#f7931a', 0.35)}`,
                          borderRadius: 1, px: 2, py: 1, fontSize: '0.8rem', color: 'text.secondary',
                          '&:hover': { borderColor: '#f7931a', color: '#f7931a' },
                        }}>
                          {runeImgFile ? runeImgFile.name : '+ Attach icon'}
                        </Box>
                      </Box>
                    </>
                  )}

                  {runeOp === 'mint' && (
                    <>
                      <Alert severity="info" icon={false} sx={{ fontSize: '0.78rem', py: 0.75 }}>
                        Enter the Rune ID of the existing open Rune you want to mint.
                        The ID is the block number and tx index of the etching transaction separated by a colon (e.g. <code>840000:3</code>).
                      </Alert>
                      <Box display="flex" gap={2}>
                        <TextField label="Etching Block" size="small" type="number" value={runeBlock}
                          onChange={e => setRuneBlock(e.target.value)} sx={{ flex: 2 }} />
                        <TextField label="Tx Index" size="small" type="number" value={runeTxIndex}
                          onChange={e => setRuneTxIndex(e.target.value)} sx={{ flex: 1 }} />
                      </Box>
                    </>
                  )}
                </Box>
              </motion.div>
            )}

            {/* ══ Tab 3: Alkane ══ */}
            {tab === 3 && (
              <motion.div key="alkane"
                initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }} exit={{ opacity: 0, y: -10 }}
                transition={{ duration: 0.2 }}
              >
                <Box display="flex" flexDirection="column" gap={2}>
                  <Typography variant="subtitle1" fontWeight={700} color="text.secondary">
                    ALKANE (PROTORUNE WASM MODULE)
                  </Typography>

                  {/* Deploy / Call toggle */}
                  <ToggleButtonGroup value={alkOp} exclusive onChange={(_, v) => v && setAlkOp(v)} size="small">
                    {ALKANE_OPS.map(op => (
                      <ToggleButton key={op.id} value={op.id}
                        sx={{ textTransform: 'none', fontWeight: 700,
                          '&.Mui-selected': { background: alpha('#f7931a', 0.12), color: '#f7931a' } }}>
                        {op.label}
                      </ToggleButton>
                    ))}
                  </ToggleButtonGroup>

                  {alkOp === 'deploy' && (
                    <>
                      <Alert severity="info" icon={false} sx={{ fontSize: '0.78rem', py: 0.75 }}>
                        Alkanes / Orbitals are WASM programs inscribed on Bitcoin using the Protorune
                        metaprotocol. Upload your compiled <code>.wasm</code> binary below.
                      </Alert>

                      <Grid container spacing={2}>
                        <Grid item xs={6}>
                          <TextField label="Name" size="small" fullWidth value={alkName}
                            onChange={e => setAlkName(e.target.value)} placeholder="MyAlkane" />
                        </Grid>
                        <Grid item xs={6}>
                          <TextField label="Symbol" size="small" fullWidth value={alkSymbol}
                            onChange={e => setAlkSymbol(e.target.value.slice(0, 8))} placeholder="MAL" />
                        </Grid>
                      </Grid>

                      {/* WASM upload */}
                      <input type="file" id="alk-file" accept=".wasm,application/wasm"
                        style={{ display: 'none' }} onChange={handleAlkFileChange} />
                      <Box component="label" htmlFor="alk-file" sx={{
                        display: 'block', border: `2px dashed ${alpha('#f7931a', 0.3)}`,
                        borderRadius: 2, p: 3, textAlign: 'center', cursor: 'pointer',
                        background: alpha('#f7931a', 0.03),
                        '&:hover': { borderColor: '#f7931a', background: alpha('#f7931a', 0.06) },
                      }}>
                        {alkFile
                          ? <>{alkFile.name} ({Math.round(alkFile.size / 1024)} KB)</>
                          : <>
                              <Typography color="text.secondary">Click to upload WASM module</Typography>
                              <Typography variant="caption" color="text.disabled">.wasm</Typography>
                            </>
                        }
                      </Box>
                      {alkContent && (
                        <Chip label={`✓ ${alkFile.name} ready (${alkContent.length.toLocaleString()} bytes)`}
                          size="small"
                          sx={{ background: alpha('#f7931a', 0.1), color: '#f7931a', alignSelf: 'flex-start' }} />
                      )}
                    </>
                  )}

                  {alkOp === 'call' && (
                    <>
                      <Alert severity="info" icon={false} sx={{ fontSize: '0.78rem', py: 0.75 }}>
                        Calls a method on an already-deployed Alkane contract. The call is encoded as a
                        Protorune-compatible JSON inscription and broadcast to Bitcoin.
                      </Alert>
                      <TextField
                        label="Contract Inscription ID"
                        size="small"
                        value={alkContractId}
                        onChange={e => setAlkContractId(e.target.value.trim())}
                        placeholder="abc123…i0"
                        helperText="The inscription_id of the deployed Alkane contract (reveal txid + 'i0')"
                      />
                      <TextField
                        label="Method Name"
                        size="small"
                        value={alkMethod}
                        onChange={e => setAlkMethod(e.target.value.trim())}
                        placeholder="transfer"
                      />
                      <TextField
                        label="Arguments (hex, optional)"
                        size="small"
                        value={alkCallArgs}
                        onChange={e => setAlkCallArgs(e.target.value.replace(/[^0-9a-fA-F\s]/g, ''))}
                        placeholder="0a1b2c… (leave blank for no-arg calls)"
                        helperText="ABI-encoded argument bytes as a hex string. Leave blank if the method takes no arguments."
                      />
                    </>
                  )}
                </Box>
              </motion.div>
            )}
          </AnimatePresence>

          {/* ── Shared: destination address + fee ─── */}
          <Box mt={3} display="flex" flexDirection="column" gap={2}>
            <TextField
              label="Your Bitcoin receive address"
              size="small"
              value={destAddr}
              onChange={e => setDestAddr(e.target.value)}
              placeholder="bc1p… or bc1q…"
              InputProps={{
                endAdornment: destLoading
                  ? <InputAdornment position="end"><CircularProgress size={14} /></InputAdornment>
                  : null,
              }}
              helperText="The inscription will be sent to this address. Auto-derived from your ICP principal."
            />

            <FeeSelector value={feePriority} onChange={setFeePriority} />

            {/* Live cost estimate — updates as content size / fee priority changes */}
            {liveEstimateSats != null && (
              <Box sx={{
                mt: 1, px: 2, py: 1.5, borderRadius: 1.5,
                background: alpha('#f7931a', 0.07),
                border: `1px solid ${alpha('#f7931a', 0.22)}`,
              }}>
                <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={0.25}>
                  ESTIMATED COST
                </Typography>
                <Box display="flex" alignItems="baseline" gap={1}>
                  <Typography variant="h6" sx={{ color: '#f7931a', fontWeight: 800, lineHeight: 1.2 }}>
                    ~{Number(liveEstimateSats).toLocaleString()} sats
                  </Typography>
                  <Typography variant="caption" color="text.disabled">
                    ≈ {satsToBtc(liveEstimateSats)} BTC
                  </Typography>
                </Box>
                <Typography variant="caption" color="text.disabled" display="block">
                  Commit + reveal fees · 546 sat dust output · at {feePriority.satVb} sat/vB
                </Typography>
                {platformFee && (
                  <Box display="flex" alignItems="center" gap={0.5} mt={0.5}>
                    <Typography variant="caption" color="text.disabled">+ Platform fee:</Typography>
                    <Typography variant="caption" sx={{ color: '#29ABE2', fontWeight: 700 }}>
                      {(platformFee.singleIcp / 1e8).toFixed(2)} ICP
                    </Typography>
                  </Box>
                )}
              </Box>
            )}

            {/* BRC-20 transfer — surface the 2-step process */}
            {tab === 1 && brcOp === 'transfer' && (
              <Alert severity="warning" icon={false} sx={{ fontSize: '0.78rem', py: 0.75, mt: 0.5 }}>
                <strong>BRC-20 Transfer — 2 steps:</strong> This inscribes a &ldquo;transfer&rdquo; inscription
                to your address (step 1). You then send that inscription UTXO to the recipient (step 2).
                The marketplace handles step 2 automatically for listed tokens.
              </Alert>
            )}
          </Box>

          {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}

          {/* ── Proceed button ─── */}
          <Box mt={3} display="flex" gap={2} alignItems="center">
            <motion.div animate={{ y: [0, -6, 0] }} transition={{ duration: 3, repeat: Infinity }}>
              <Box component="img" src={bear1} alt="bear"
                sx={{ width: 52, height: 52, borderRadius: '50%', objectFit: 'cover', border: '2px solid #f7931a' }} />
            </motion.div>
            <motion.div animate={{ y: [0, -6, 0] }} transition={{ duration: 3, repeat: Infinity, delay: 1 }}>
              <Box component="img" src={bull1} alt="bull"
                sx={{ width: 52, height: 52, borderRadius: '50%', objectFit: 'cover', border: '2px solid #00d4ff' }} />
            </motion.div>

            <Button
              variant="contained"
              color="warning"
              size="large"
              disabled={!canProceed || phase === PHASE.ESTIMATING}
              onClick={handleProceedToFund}
              startIcon={phase === PHASE.ESTIMATING ? <CircularProgress size={18} sx={{ color: '#fff' }} /> : null}
              sx={{ px: 5 }}
            >
              {phase === PHASE.ESTIMATING ? 'Estimating…' : '₿ Get Funding Address →'}
            </Button>
          </Box>
        </Grid>

        {/* ─── Right: info sidebar ─── */}
        <Grid item xs={12} md={4} sx={{ display: { xs: 'none', md: 'block' } }}>
          <Box sx={{ position: 'sticky', top: 88 }}>
            <Paper sx={{ p: 2.5, background: alpha('#f7931a', 0.04), border: '1px solid #2a1f0a', borderRadius: 2 }}>
              <Typography variant="subtitle2" fontWeight={700} color="#f7931a" gutterBottom>
                How it works
              </Typography>
              <Box component="ol" sx={{ pl: 2, m: 0, '& li': { mb: 1 } }}>
                <Typography component="li" variant="body2" color="text.secondary">
                  Fill in your inscription details above.
                </Typography>
                <Typography component="li" variant="body2" color="text.secondary">
                  Click <strong>Get Funding Address</strong> — ICP derives a unique P2TR address.
                </Typography>
                <Typography component="li" variant="body2" color="text.secondary">
                  Send the required BTC amount to that address.
                </Typography>
                <Typography component="li" variant="body2" color="text.secondary">
                  Click <strong>Continue</strong> — the ICP canister broadcasts the commit & reveal transactions using threshold Schnorr.
                </Typography>
                <Typography component="li" variant="body2" color="text.secondary">
                  Your inscription appears on Bitcoin within a few blocks.
                </Typography>
              </Box>

              {liveEstimateSats != null && (
                <Box sx={{ mt: 2, pt: 2, borderTop: '1px solid #2a1f0a' }}>
                  <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={0.25}>
                    ESTIMATED COST
                  </Typography>
                  <Typography variant="h5" sx={{ color: '#f7931a', fontWeight: 800 }}>
                    ~{Number(liveEstimateSats).toLocaleString()} sats
                  </Typography>
                  <Typography variant="caption" color="text.disabled">
                    {satsToBtc(liveEstimateSats)} BTC &middot; {feePriority.satVb} sat/vB
                  </Typography>
                  {platformFee && (
                    <Typography variant="caption" sx={{ color: '#29ABE2', fontWeight: 600, display: 'block', mt: 0.5 }}>
                      + {(platformFee.singleIcp / 1e8).toFixed(2)} ICP platform fee
                    </Typography>
                  )}
                </Box>
              )}

              <Box sx={{ mt: 2, pt: 2, borderTop: '1px solid #2a1f0a' }}>
                <Typography variant="caption" color="text.disabled">
                  Powered by ICP Chain Fusion · Threshold Schnorr BIP-340 · No private keys leave the network
                </Typography>
              </Box>
            </Paper>

            <Box mt={2}>
              <MascotCommentary animal="bear" context="bitcoin" sx={{ mt: 1 }} />
            </Box>
          </Box>
        </Grid>
      </Grid>
    </Container>
  );
}
