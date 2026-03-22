import React, { useState, useCallback, useEffect } from 'react';
import {
  Container, Box, Typography, Grid, Paper, Button, TextField,
  InputAdornment, CircularProgress, Alert, LinearProgress,
  Divider, Chip, IconButton, Tooltip, Collapse, Link,
  Stack, Fab,
} from '@mui/material';
import AccountBalanceWalletIcon from '@mui/icons-material/AccountBalanceWallet';
import SendIcon from '@mui/icons-material/Send';
import SwapHorizIcon from '@mui/icons-material/SwapHoriz';
import LockIcon from '@mui/icons-material/Lock';
import ContentCopyIcon from '@mui/icons-material/ContentCopy';
import OpenInNewIcon from '@mui/icons-material/OpenInNew';
import AddCircleIcon from '@mui/icons-material/AddCircle';
import QrCode2Icon from '@mui/icons-material/QrCode2';
import DeleteOutlineIcon from '@mui/icons-material/DeleteOutline';
import ExpandMoreIcon from '@mui/icons-material/ExpandMore';
import ExpandLessIcon from '@mui/icons-material/ExpandLess';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import { ccService } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';
import { usePrices, toUsd } from '../hooks/usePrices';
import BtcUTXOs from '../components/BtcUTXOs';
import AddTokenModal from '../components/AddTokenModal';
import ReceiveModal from '../components/ReceiveModal';
import ZenswapPanel from '../components/ZenswapPanel';

const TOKEN_COLORS = {
  ICP:      '#29ABE2',
  ckBTC:    '#f7931a',
  ckETH:    '#627EEA',
  ckUSDC:   '#2775CA',
  ckUSDT:   '#26A17B',
  ckSOL:    '#9945FF',
  POLY:     '#00d4ff',
  WLFI:     '#1a6cff',
  NEXUS:    '#ff6b35',
  CHAT:     '#f15a24',
  CREATION: '#00d4ff',
};
const TOKEN_ICONS = {
  ICP:      '∞',
  ckBTC:    '₿',
  ckETH:    'Ξ',
  ckUSDC:   '$',
  ckUSDT:   '$',
  ckSOL:    '◎',
  POLY:     '⬡',
  WLFI:     'Ⓦ',
  NEXUS:    '⬢',
  CHAT:     '💬',
  CREATION: '◎',
};

// IC token grid — shown as balance cards
const IC_TOKENS = ['ICP', 'ckBTC', 'ckETH', 'ckUSDC', 'ckUSDT', 'ckSOL', 'POLY', 'WLFI', 'NEXUS', 'CHAT'];

// ── Ethereum ERC-20 tokens ────────────────────────────────────────────────────
// contract: checksummed ETH mainnet address, decimals: token decimals, cgKey: rates lookup key
const ETH_TOKENS = {
  USDT:   { contract: '0xdAC17F958D2ee523a2206206994597C13D831ec7', decimals: 6,  color: '#26A17B', icon: '$',  cgKey: 'USDT'   },
  USDC:   { contract: '0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48', decimals: 6,  color: '#2775CA', icon: '$',  cgKey: 'USDC'   },
  WBTC:   { contract: '0x2260FAC5E5542a773AA44fBCfeDf7C193bc2C599', decimals: 8,  color: '#f7931a', icon: '₿',  cgKey: 'WBTC'   },
  SHIB:   { contract: '0x95aD61b0a150d79219dCF64E1E6Cc01f0B64C4cE', decimals: 18, color: '#ffa409', icon: '🐕', cgKey: 'SHIB'   },
  LINK:   { contract: '0x514910771AF9Ca656af840dff83E8264EcF986CA', decimals: 18, color: '#375bd2', icon: '⬡',  cgKey: 'LINK'   },
  UNI:    { contract: '0x1f9840a85d5aF5bf1D1762F925BDADdC4201F984', decimals: 18, color: '#FF007A', icon: '🦄', cgKey: 'UNI'    },
  POL:    { contract: '0x7D1AfA7B718fb893dB30A3aBc0Cfc608AaCfeBB0', decimals: 18, color: '#8247e5', icon: '⬡',  cgKey: 'POL'    },
  ARB:    { contract: '0xB50721BCf8d664c30412Cfbc6cf7a15145234ad1', decimals: 18, color: '#28a0f0', icon: 'A',  cgKey: 'ARB'    },
  PEPE:   { contract: '0x6982508145454Ce325dDbE47a25d4ec3d2311933', decimals: 18, color: '#3abf2e', icon: '🐸', cgKey: 'PEPE'   },
  AAVE:   { contract: '0x7Fc66500c84A76Ad7e9c93437bFc5Ac33E2DDaE9', decimals: 18, color: '#B6509E', icon: '👻', cgKey: 'AAVE'   },
  MKR:    { contract: '0x9f8F72aA9304c8B593d555f12eF6589cC3A579A2', decimals: 18, color: '#1aab9b', icon: 'M',  cgKey: 'MKR'    },
  LDO:    { contract: '0x5A98FcBEA516Cf06857215779Fd812CA3beF1b32', decimals: 18, color: '#00a3ff', icon: 'L',  cgKey: 'LDO'    },
  ENS:    { contract: '0xC18360217D8F7Ab5e7c516566761Ea12Ce7F9D72', decimals: 18, color: '#5298FF', icon: 'E',  cgKey: 'ENS'    },
  CRV:    { contract: '0xD533a949740bb3306d119CC777fa900ba034cd52', decimals: 18, color: '#ff0000', icon: 'C',  cgKey: 'CRV'    },
  IMX:    { contract: '0xF57e7e7c23978C3cAEC3C3548E3D615c346e79fF', decimals: 18, color: '#00d8ff', icon: 'I',  cgKey: 'IMX'    },
  GRT:    { contract: '0xc944E90C64B2c07662A292be6244BDf05Cda44a7', decimals: 18, color: '#6747ed', icon: 'G',  cgKey: 'GRT'    },
  SNX:    { contract: '0xC011a73ee8576Fb46F5E1c5751cA3B9Fe0af2a6f', decimals: 18, color: '#00d1ff', icon: 'S',  cgKey: 'SNX'    },
  '1INCH':{ contract: '0x111111111117dC0aa78b770fA6A738034120C302', decimals: 18, color: '#d82122', icon: '1',  cgKey: '1INCH'  },
  BAT:    { contract: '0x0D8775F648430679A709E98d2b0Cb6250d2887EF', decimals: 18, color: '#ff5000', icon: 'B',  cgKey: 'BAT'    },
  COMP:   { contract: '0xc00e94Cb662C3520282E6f5717214004A7f26888', decimals: 18, color: '#00d395', icon: 'C',  cgKey: 'COMP'   },
  SAND:   { contract: '0x3845badAde8e6dFF049820680d1F14bD3903a5d0', decimals: 18, color: '#00adef', icon: '⬡',  cgKey: 'SAND'   },
  MANA:   { contract: '0x0F5D2fB29fb7d3CfEE444a200298f468908cC942', decimals: 18, color: '#ff2d55', icon: '⬡',  cgKey: 'MANA'   },
  APE:    { contract: '0x4d224452801ACEd8B2F0aebE155379bb5D594381', decimals: 18, color: '#0054f9', icon: '🐒', cgKey: 'APE'    },
  DYDX:   { contract: '0x92D6C1e31e14520e676a687F0a93788B716BEff5', decimals: 18, color: '#6966ff', icon: 'D',  cgKey: 'DYDX'   },
  RNDR:   { contract: '0x6De037ef9aD2725EB40118Bb1702EBb27e4Aeb24', decimals: 18, color: '#e84142', icon: 'R',  cgKey: 'RNDR'   },
};

// ── Solana SPL tokens ─────────────────────────────────────────────────────────
// mint: base58 SPL mint address, decimals: token decimals, cgKey: rates lookup key
const SOL_TOKENS = {
  USDC:     { mint: 'EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v', decimals: 6,  color: '#2775CA', icon: '$',  cgKey: 'USDC'     },
  USDT:     { mint: 'Es9vMFrzaCERmJfrF4H2FYD4KCoNkY11McCe8BenwNYB', decimals: 6,  color: '#26A17B', icon: '$',  cgKey: 'USDT'     },
  RAY:      { mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R', decimals: 6,  color: '#e84040', icon: '◎',  cgKey: 'RAY'      },
  BONK:     { mint: 'DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263', decimals: 5,  color: '#f7931a', icon: '🐕', cgKey: 'BONK'     },
  JUP:      { mint: 'JUPyiwrYJFskUPiHa7hkeR8VUtAeFoSYbKedZNsDvCN',  decimals: 6,  color: '#C7F284', icon: 'J',  cgKey: 'JUP'      },
  WIF:      { mint: 'EKpQGSJtjMFqKZ9KQanSqYXRcF8fBopzLHYxdM65zcjm', decimals: 6,  color: '#d79921', icon: '🎩', cgKey: 'WIF'      },
  PYTH:     { mint: 'HZ1JovNiVvGqewg9qPV5mEnD2cRCXQpHJfA5GFZTQWpfo', decimals: 6, color: '#e6daa6', icon: 'P',  cgKey: 'PYTH'     },
  ORCA:     { mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE',  decimals: 6,  color: '#00d5f7', icon: '🐋', cgKey: 'ORCA'     },
  JTO:      { mint: 'jtojtomepa8beP8AuQc6eEt5jJyNjLymvdnv2jFsHFu',  decimals: 9,  color: '#84cc16', icon: 'J',  cgKey: 'JTO'      },
  POPCAT:   { mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr', decimals: 9,  color: '#fb923c', icon: '🐱', cgKey: 'POPCAT'   },
  FARTCOIN: { mint: '9BB6NFEcjBCtnNLFko2FqVQBq8HHM13kCyYcdQbgpump', decimals: 6,  color: '#a3e635', icon: '💨', cgKey: 'FARTCOIN' },
  TRUMP:    { mint: '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN', decimals: 6,  color: '#de2910', icon: 'T',  cgKey: 'TRUMP'    },
  MELANIA:  { mint: 'FUAfBo2jgks6gB4Z4LfZkqSZgzNucisEHqnNebaRxM1P', decimals: 6,  color: '#c9a227', icon: 'M',  cgKey: 'MELANIA'  },
  AI16Z:    { mint: 'HeLp6NuQkmYB4pYWo2zYs22mESHXPQYzXbB8n4V98jwC', decimals: 6,  color: '#8b5cf6', icon: 'A',  cgKey: 'AI16Z'    },
  PENGU:    { mint: '2zMMhcVQEXDtdE6vsFS7S7D5oUodfJHE8vd1gnBouauv', decimals: 6,  color: '#38bdf8', icon: '🐧', cgKey: 'PENGU'    },
  PNUT:     { mint: '2qEHjDLDLbuBgRYvsxhc5D6uDWAivNFZGan56P1tpump', decimals: 6,  color: '#a78b71', icon: '🥜', cgKey: 'PNUT'     },
  CHILLGUY: { mint: 'Df6yfrKC8kZE3KNkrHERkzABjanjJdd5CYSmbgwAuZ45', decimals: 6,  color: '#60a5fa', icon: '😎', cgKey: 'CHILLGUY' },
  MOODENG:  { mint: 'ED5nyyWEzpPPiWimP8vYm7sD7TD3LAt3Q3gRTWHzc8eu', decimals: 6,  color: '#f97316', icon: '🦛', cgKey: 'MOODENG'  },
  GIGACHAD: { mint: '63LfDmNb3MQ8mw9MtZ2To9bEA2M71kZUUGq5tiJxcqj9', decimals: 6,  color: '#facc15', icon: '💪', cgKey: 'GIGACHAD' },
  GOAT:     { mint: 'CzLSujWBLFsSjncfkh59rUFqvafWcY5tzedWJSuypump', decimals: 6,  color: '#4ade80', icon: '🐐', cgKey: 'GOAT'     },
  ZEREBRO:  { mint: '8x5VqbHA8D7NkD52uNuS5nnt3PwA8pLD34ymskeSo2Wn', decimals: 6,  color: '#a78bfa', icon: '🧠', cgKey: 'ZEREBRO'  },
  GRIFFAIN: { mint: 'KMNo3nJsBXfcpJTVhZcXLW7RmTwTt4GVFE7suUBo9sS', decimals: 6,  color: '#34d399', icon: 'G',  cgKey: 'GRIFFAIN' },
  SIGMA:    { mint: '5SVG3T9CNQsm2kEwzbRq6hASqh1oGfjBpyNCTSCKBonk', decimals: 6,  color: '#94a3b8', icon: 'Σ',  cgKey: 'SIGMA'    },
  DOGGO:    { mint: 'METAewgxyPbgwsseH8T16a39CQ5VyVxZi9zXiDPY18m',  decimals: 6,  color: '#fb7185', icon: '🐕', cgKey: 'DOGGO'    },
};

// ERC-20 balanceOf selector (Keccak-256 of "balanceOf(address)")
const BALANCE_OF_SELECTOR = '0x70a08231';

/** Fetch all ETH ERC-20 token balances for a given Ethereum address. Returns { SYMBOL: humanFloat } */
async function fetchEthTokenBalances(ethAddr) {
  if (!ethAddr) return {};
  // Pad address to 32 bytes (remove 0x, left-pad to 64 hex chars)
  const padded = '000000000000000000000000' + ethAddr.replace(/^0x/, '').toLowerCase();
  const callData = BALANCE_OF_SELECTOR + padded;

  const results = await Promise.allSettled(
    Object.entries(ETH_TOKENS).map(async ([symbol, meta]) => {
      const res = await fetch('https://cloudflare-eth.com', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          jsonrpc: '2.0', id: 1,
          method: 'eth_call',
          params: [{ to: meta.contract, data: callData }, 'latest'],
        }),
      });
      const data = await res.json();
      const raw = data.result && data.result !== '0x' ? BigInt(data.result) : 0n;
      return [symbol, Number(raw) / Math.pow(10, meta.decimals)];
    })
  );

  const out = {};
  results.forEach(r => {
    if (r.status === 'fulfilled') out[r.value[0]] = r.value[1];
  });
  return out;
}

/** Fetch SOL SPL token balances for a given Solana address. Returns { SYMBOL: humanFloat } */
async function fetchSolTokenBalances(solAddr) {
  if (!solAddr) return {};
  try {
    const res = await fetch('https://solana-mainnet.g.alchemy.com/v2/demo', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        jsonrpc: '2.0', id: 1,
        method: 'getTokenAccountsByOwner',
        params: [
          solAddr,
          { programId: 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA' },
          { encoding: 'jsonParsed' },
        ],
      }),
    });
    const data = await res.json();
    // Build reverse lookup: mint → [symbol, decimals]
    const mintToSymbol = {};
    Object.entries(SOL_TOKENS).forEach(([sym, m]) => { mintToSymbol[m.mint] = [sym, m.decimals]; });
    const out = {};
    (data.result?.value ?? []).forEach(acct => {
      const info = acct?.account?.data?.parsed?.info;
      if (!info) return;
      const mintKey = info.mint;
      const [sym] = mintToSymbol[mintKey] ?? [null];
      if (!sym) return;
      const raw = Number(info.tokenAmount?.amount ?? '0');
      const dec = info.tokenAmount?.decimals ?? SOL_TOKENS[sym].decimals;
      out[sym] = raw / Math.pow(10, dec);
    });
    return out;
  } catch (_) { return {}; }
}

/** Fetch Runes + BRC-20 balances for a BTC address via Hiro public API.
 *  Returns { runes: [{name, symbol, divisibility, balance}], brc20: [{ticker, available, overall}] }
 */
async function fetchBtcRunesBrc20(btcAddr) {
  if (!btcAddr) return { runes: [], brc20: [] };
  try {
    const hiroFetch = (url) => fetch(url, { mode: 'cors' })
      .then(r => r.ok ? r.json() : null)
      .catch(() => null);
    const [runesRes, brcRes] = await Promise.allSettled([
      hiroFetch(`https://api.hiro.so/ordinals/v1/runes/balances?address=${btcAddr}&limit=60`),
      hiroFetch(`https://api.hiro.so/ordinals/v1/brc-20/balances?address=${btcAddr}&limit=60`),
    ]);
    const runesData = runesRes.status === 'fulfilled' ? runesRes.value : null;
    const brcData   = brcRes.status === 'fulfilled'   ? brcRes.value   : null;
    const runes = (runesData?.results ?? []).map(r => ({
      rune_id:      r.rune?.id          ?? '',
      name:         r.rune?.name        ?? r.name        ?? '?',
      spaced_name:  r.rune?.spaced_name ?? r.rune?.name  ?? r.name ?? '?',
      symbol:       r.rune?.symbol      ?? r.symbol      ?? '?',
      divisibility: r.rune?.divisibility ?? r.divisibility ?? 0,
      balance:      r.balance           ?? '0',
    }));
    const brc20 = (brcData?.results ?? []).map(b => ({
      ticker:    b.ticker     ?? '?',
      available: b.available  ?? '0',
      overall:   b.overall    ?? '0',
    }));
    return { runes, brc20 };
  } catch (_) { return { runes: [], brc20: [] }; }
}

// ── Cross-chain balance helpers ───────────────────────────────────────────
async function fetchEthBalance(address) {
  try {
    const res = await fetch('https://cloudflare-eth.com', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ jsonrpc: '2.0', method: 'eth_getBalance', params: [address, 'latest'], id: 1 }),
    });
    const data = await res.json();
    if (data.result) return Number(BigInt(data.result)) / 1e18;
  } catch (_) {}
  return 0;
}

async function fetchSolBalance(address) {
  try {
    const res = await fetch('https://solana-mainnet.g.alchemy.com/v2/demo', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ jsonrpc: '2.0', method: 'getBalance', params: [address], id: 1 }),
    });
    const data = await res.json();
    if (data.result?.value !== undefined) return data.result.value / 1e9;
  } catch (_) {}
  return 0;
}

async function fetchBtcBalance(address) {
  try {
    const res = await fetch(`https://mempool.space/api/address/${address}`);
    const data = await res.json();
    const confirmed = (data.chain_stats?.funded_txo_sum ?? 0) - (data.chain_stats?.spent_txo_sum ?? 0);
    const unconfirmed = (data.mempool_stats?.funded_txo_sum ?? 0) - (data.mempool_stats?.spent_txo_sum ?? 0);
    return (confirmed + unconfirmed) / 1e8;
  } catch (_) {}
  return 0;
}

const CHAIN_META = {
  BTC: {
    label: 'Bitcoin',
    symbol: 'BTC',
    icon: '₿',
    color: '#f7931a',
    explorerBase: 'https://mempool.space/address/',
    explorerLabel: 'mempool.space',
  },
  ETH: {
    label: 'Ethereum',
    symbol: 'ETH',
    icon: 'Ξ',
    color: '#627EEA',
    explorerBase: 'https://etherscan.io/address/',
    explorerLabel: 'Etherscan',
  },
  SOL: {
    label: 'Solana',
    symbol: 'SOL',
    icon: '◎',
    color: '#9945FF',
    explorerBase: 'https://solscan.io/account/',
    explorerLabel: 'Solscan',
  },
};

// ── CrossChainTokenRow ────────────────────────────────────────────────────
// Compact row: colored chip | symbol | balance | USD | Send button
function CrossChainTokenRow({ symbol, meta, balance, rates, onSend, sendActive }) {
  const hasBalance = balance > 0;
  const usdVal = rates && balance && meta.cgKey
    ? (balance * (rates[meta.cgKey] ?? 0)).toFixed(2)
    : null;

  return (
    <Box sx={{ opacity: hasBalance ? 1 : 0.4, transition: 'opacity 0.2s' }}>
      <Paper variant="outlined" sx={{
        px: 1.5, py: 1, display: 'flex', alignItems: 'center', gap: 1.5,
        borderColor: hasBalance ? alpha(meta.color, 0.35) : '#1a2847',
        background: hasBalance ? alpha(meta.color, 0.05) : 'transparent',
        borderRadius: 1.5,
      }}>
        <Chip
          label={meta.icon}
          size="small"
          sx={{ background: alpha(meta.color, 0.18), color: meta.color, fontWeight: 700, minWidth: 34, height: 26, border: `1px solid ${alpha(meta.color, 0.3)}` }}
        />
        <Box flex={1} minWidth={0}>
          <Typography variant="body2" fontWeight={700} sx={{ color: hasBalance ? meta.color : 'text.secondary', lineHeight: 1.2 }}>
            {symbol}
          </Typography>
          {hasBalance && usdVal && (
            <Typography variant="caption" color="text.disabled">≈ ${usdVal}</Typography>
          )}
        </Box>
        <Typography variant="body2" fontWeight={600} sx={{ color: hasBalance ? meta.color : 'text.disabled', textAlign: 'right', minWidth: 80 }}>
          {hasBalance
            ? balance < 0.0001
              ? balance.toExponential(2)
              : balance.toLocaleString(undefined, { maximumFractionDigits: 6 })
            : '0'}
        </Typography>
        <Tooltip title={`Send ${symbol}`}>
          <span>
            <IconButton size="small" disabled={!hasBalance} onClick={onSend}
              sx={{ color: sendActive ? meta.color : 'text.disabled', border: `1px solid ${sendActive ? alpha(meta.color, 0.4) : alpha('#fff', 0.08)}`, borderRadius: 1, p: 0.4, '&:hover': { background: alpha(meta.color, 0.1), borderColor: alpha(meta.color, 0.4) } }}>
              <SendIcon sx={{ fontSize: 14 }} />
            </IconButton>
          </span>
        </Tooltip>
      </Paper>
    </Box>
  );
}

// ── EthTokenSendPanel ─────────────────────────────────────────────────────
function EthTokenSendPanel({ symbol, meta, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [gwei,      setGwei]      = useState('20');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txHash,    setTxHash]    = useState(null);

  if (txHash) return (
    <Box py={2} textAlign="center">
      <Typography variant="h6" sx={{ color: meta.color }}>✓ Sent!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', mt: 0.5 }}>{txHash}</Typography>
      <Button size="small" sx={{ mt: 1 }} onClick={onClose}>Close</Button>
    </Box>
  );

  const handleSend = async () => {
    setSending(true); setError(null);
    try {
      const amountWei = BigInt(Math.round(parseFloat(amount) * Math.pow(10, meta.decimals)));
      const res = await ccService.sendErc20(meta.contract, recipient.trim(), amountWei.toString(), parseFloat(gwei) || 20);
      setTxHash(res);
      onSuccess?.();
    } catch (e) {
      setError(e.message);
    } finally {
      setSending(false);
    }
  };

  return (
    <Box display="flex" flexDirection="column" gap={1.5} pt={1.5} px={0.5}>
      <TextField size="small" fullWidth label="Recipient ETH Address" placeholder="0x…"
        value={recipient} onChange={e => setRecipient(e.target.value)} />
      <Box display="flex" gap={1}>
        <TextField size="small" label="Amount" type="number" sx={{ flex: 2 }}
          value={amount} onChange={e => setAmount(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{symbol}</InputAdornment> }} />
        <TextField size="small" label="Gas (Gwei)" type="number" sx={{ flex: 1 }}
          value={gwei} onChange={e => setGwei(e.target.value)} />
      </Box>
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button size="small" variant="contained" disabled={sending || !recipient || !amount}
          startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
          onClick={handleSend}
          sx={{ background: meta.color, '&:hover': { background: alpha(meta.color, 0.8) } }}>
          {sending ? 'Sending…' : `Send ${symbol}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Box>
    </Box>
  );
}

// ── SolTokenSendPanel ─────────────────────────────────────────────────────
function SolTokenSendPanel({ symbol, meta, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [sig,       setSig]       = useState(null);

  if (sig) return (
    <Box py={2} textAlign="center">
      <Typography variant="h6" sx={{ color: meta.color }}>✓ Sent!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', mt: 0.5 }}>{sig}</Typography>
      <Button size="small" sx={{ mt: 1 }} onClick={onClose}>Close</Button>
    </Box>
  );

  const handleSend = async () => {
    setSending(true); setError(null);
    try {
      const rawAmt = BigInt(Math.round(parseFloat(amount) * Math.pow(10, meta.decimals)));
      const res = await ccService.sendSplToken(meta.mint, recipient.trim(), rawAmt.toString());
      setSig(res);
      onSuccess?.();
    } catch (e) {
      setError(e.message);
    } finally {
      setSending(false);
    }
  };

  return (
    <Box display="flex" flexDirection="column" gap={1.5} pt={1.5} px={0.5}>
      <TextField size="small" fullWidth label="Recipient Solana Address" placeholder="Base58 address…"
        value={recipient} onChange={e => setRecipient(e.target.value)} />
      <TextField size="small" fullWidth label="Amount" type="number"
        value={amount} onChange={e => setAmount(e.target.value)}
        InputProps={{ endAdornment: <InputAdornment position="end">{symbol}</InputAdornment> }} />
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button size="small" variant="contained" disabled={sending || !recipient || !amount}
          startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
          onClick={handleSend}
          sx={{ background: meta.color, '&:hover': { background: alpha(meta.color, 0.8) } }}>
          {sending ? 'Sending…' : `Send ${symbol}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Box>
    </Box>
  );
}

// ── CrossChainCard ────────────────────────────────────────────────────────
function CrossChainCard({ chain, address, balance, loading, onSend }) {
  const [copied, setCopied] = useState(false);
  const meta = CHAIN_META[chain];

  const copyAddr = () => {
    const fallback = () => {
      const el = document.createElement('textarea');
      el.value = address;
      el.style.cssText = 'position:fixed;top:0;left:0;opacity:0;pointer-events:none';
      document.body.appendChild(el);
      el.focus(); el.select();
      try { document.execCommand('copy'); } catch (_) {}
      document.body.removeChild(el);
    };
    try {
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(address).catch(fallback);
      } else {
        fallback();
      }
    } catch (_) { fallback(); }
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const short = address ? `${address.slice(0, 8)}…${address.slice(-6)}` : '—';
  const displayBalance = balance === null
    ? null
    : `${balance === 0 ? '0' : balance.toFixed(6).replace(/\.?0+$/, '')} ${meta.symbol}`;

  return (
    <motion.div whileHover={{ y: -3, scale: 1.01 }} transition={{ type: 'spring', stiffness: 300, damping: 20 }}>
      <Paper sx={{
        p: 2.5, borderRadius: 3,
        border: `1px solid ${alpha(meta.color, 0.25)}`,
        background: `linear-gradient(135deg, ${alpha(meta.color, 0.06)} 0%, ${alpha('#050d1a', 0.9)} 100%)`,
        boxShadow: `0 0 20px ${alpha(meta.color, 0.08)}`,
      }}>
        <Box display="flex" justifyContent="space-between" alignItems="flex-start" mb={1.5}>
          <Box display="flex" alignItems="center" gap={1}>
            <Typography fontSize="1.4rem">{meta.icon}</Typography>
            <Box>
              <Typography variant="subtitle2" fontWeight={800} sx={{ color: meta.color, lineHeight: 1.2 }}>
                {meta.label}
              </Typography>
              <Typography variant="caption" color="text.disabled">{meta.symbol} · native</Typography>
            </Box>
          </Box>
          <Box display="flex" alignItems="center" gap={1}>
            <Typography variant="h5" fontWeight={900} sx={{ color: meta.color, textShadow: `0 0 12px ${alpha(meta.color, 0.4)}` }}>
              {loading || balance === null
                ? <CircularProgress size={18} sx={{ color: meta.color }} />
                : displayBalance}
            </Typography>
            {onSend && (
              <Tooltip title={`Send ${meta.symbol}`}>
                <IconButton size="small" onClick={onSend} disabled={!address}
                  sx={{
                    color: meta.color,
                    border: `1px solid ${alpha(meta.color, 0.3)}`,
                    '&:hover': { background: alpha(meta.color, 0.1) },
                  }}>
                  <SendIcon fontSize="small" />
                </IconButton>
              </Tooltip>
            )}
          </Box>
        </Box>

        {/* Address row */}
        <Box sx={{
          p: '6px 10px',
          background: alpha(meta.color, 0.05),
          border: `1px solid ${alpha(meta.color, 0.15)}`,
          borderRadius: 1.5,
          display: 'flex', alignItems: 'center', gap: 1,
        }}>
          <Typography
            variant="caption" fontFamily="monospace" color="text.secondary"
            sx={{ flex: 1, userSelect: 'all', wordBreak: 'break-all' }}
          >
            {loading && !address ? <CircularProgress size={10} sx={{ color: meta.color }} /> : short}
          </Typography>
          <Tooltip title={copied ? '✓ Copied!' : 'Copy address'}>
            <IconButton size="small" onClick={copyAddr} disabled={!address}
              sx={{
                p: 0.4, flexShrink: 0, color: copied ? meta.color : 'text.disabled',
                background: copied ? alpha(meta.color, 0.12) : 'transparent',
                border: '1px solid', borderRadius: 1,
                borderColor: copied ? alpha(meta.color, 0.4) : alpha('#ffffff', 0.08),
                transition: 'all 0.2s',
                '&:hover': { background: alpha(meta.color, 0.1), borderColor: alpha(meta.color, 0.3) },
              }}>
              <ContentCopyIcon sx={{ fontSize: 12 }} />
            </IconButton>
          </Tooltip>
          {address && (
            <Tooltip title={`View on ${meta.explorerLabel}`}>
              <IconButton
                size="small" component="a"
                href={`${meta.explorerBase}${address}`} target="_blank" rel="noopener noreferrer"
                sx={{ p: 0.4, flexShrink: 0, color: 'text.disabled', border: '1px solid', borderRadius: 1, borderColor: alpha('#ffffff', 0.08), '&:hover': { color: meta.color, borderColor: alpha(meta.color, 0.3) } }}>
                <OpenInNewIcon sx={{ fontSize: 12 }} />
              </IconButton>
            </Tooltip>
          )}
        </Box>

        <Typography variant="caption" color="text.disabled" sx={{ mt: 0.75, display: 'block' }}>
          ICP threshold-derived · unique to your identity · no seed phrase needed
        </Typography>
      </Paper>
    </motion.div>
  );
}

// ── SendPanel ─────────────────────────────────────────────────────────────
function SendPanel({ token, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txId,      setTxId]      = useState(null);

  if (txId) return (
    <Box textAlign="center" py={2}>
      <Typography variant="h6" sx={{ color: '#00d4ff' }}>✓ Sent!</Typography>
      <Typography variant="caption" color="text.secondary" display="block">Tx #{txId}</Typography>
      <Button size="small" sx={{ mt: 1 }} onClick={onClose}>Close</Button>
    </Box>
  );

  const handleSend = async () => {
    setSending(true); setError(null);
    try {
      const amountE8s = Math.floor(parseFloat(amount) * 1e8);
      const res = await ccService.transferToken(token, recipient.trim(), amountE8s);
      if ('Ok' in res || 'ok' in res) {
        setTxId(String(res.Ok ?? res.ok));
        onSuccess?.();
      } else {
        throw new Error(JSON.stringify(res.Err ?? res.err));
      }
    } catch (e) {
      setError(e.message);
    } finally {
      setSending(false);
    }
  };

  return (
    <Box display="flex" flexDirection="column" gap={2} pt={1}>
      <TextField
        size="small" fullWidth label="Recipient Principal"
        value={recipient} onChange={e => setRecipient(e.target.value)}
        placeholder="aaaaa-aa… or xxxx-xx-cai"
      />
      <TextField
        size="small" fullWidth label="Amount" type="number"
        value={amount} onChange={e => setAmount(e.target.value)}
        InputProps={{ endAdornment: <InputAdornment position="end">{token}</InputAdornment> }}
      />
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button
          size="small" variant="contained" color="primary"
          disabled={sending || !recipient || !amount}
          startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
          onClick={handleSend}
        >
          {sending ? 'Sending…' : `Send ${token}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Box>
    </Box>
  );
}

// ── TokenCard ─────────────────────────────────────────────────────────────
function TokenCard({ token, balance, onSend }) {
  const color = TOKEN_COLORS[token] ?? '#00d4ff';
  const formatted = balance !== null ? ccService.formatPrice(balance, token) : null;

  return (
    <motion.div whileHover={{ y: -3, scale: 1.01 }} transition={{ type: 'spring', stiffness: 300, damping: 20 }}>
      <Paper sx={{
        p: 2.5, borderRadius: 3, border: `1px solid ${alpha(color, 0.25)}`,
        background: `linear-gradient(135deg, ${alpha(color, 0.06)} 0%, ${alpha('#050d1a', 0.9)} 100%)`,
        boxShadow: `0 0 20px ${alpha(color, 0.08)}`,
      }}>
        <Box display="flex" justifyContent="space-between" alignItems="flex-start">
          <Box>
            <Box display="flex" alignItems="center" gap={1} mb={0.5}>
              <Typography fontSize="1.4rem">{TOKEN_ICONS[token]}</Typography>
              <Typography variant="subtitle2" fontWeight={800} sx={{ color }}>{token}</Typography>
            </Box>
            <Typography variant="h5" fontWeight={900}
              sx={{ color, textShadow: `0 0 12px ${alpha(color, 0.4)}` }}
            >
              {balance === null ? <CircularProgress size={18} sx={{ color }} /> : `${formatted}`}
            </Typography>
          </Box>
          <Tooltip title={`Send ${token}`}>
            <IconButton
              size="small"
              onClick={() => onSend(token)}
              sx={{ color, border: `1px solid ${alpha(color, 0.3)}`, '&:hover': { background: alpha(color, 0.1) } }}
            >
              <SendIcon fontSize="small" />
            </IconButton>
          </Tooltip>
        </Box>
      </Paper>
    </motion.div>
  );
}

// ── ZenswapPanel extracted to src/components/ZenswapPanel.jsx ──────────────

// ── RuneSendPanel ────────────────────────────────────────────────────────
function RuneSendPanel({ rune, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [feeRate,   setFeeRate]   = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txid,      setTxid]      = useState(null);

  if (txid) return (
    <Box py={2} textAlign="center">
      <Typography variant="h6" sx={{ color: '#f7931a' }}>✓ Sent!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', mt: 0.5 }}>{txid}</Typography>
      <Button size="small" sx={{ mt: 1 }} onClick={onClose}>Close</Button>
    </Box>
  );

  const handleSend = async () => {
    setSending(true); setError(null);
    try {
      const divisor = Math.pow(10, rune.divisibility ?? 0);
      const rawAmt = Math.round(parseFloat(amount) * divisor);
      const result = await ccService.transferRune(rune.rune_id, rawAmt, recipient.trim(), feeRate ? parseInt(feeRate, 10) : 0);
      setTxid(typeof result === 'string' ? result : JSON.stringify(result));
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  return (
    <Box display="flex" flexDirection="column" gap={1.5} pt={1.5} px={0.5}>
      <TextField size="small" fullWidth label="Recipient Bitcoin Address" placeholder="bc1q… or 3…"
        value={recipient} onChange={e => setRecipient(e.target.value)} />
      <Box display="flex" gap={1}>
        <TextField size="small" label="Amount" type="number" sx={{ flex: 2 }}
          value={amount} onChange={e => setAmount(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{rune.symbol ?? '⧉'}</InputAdornment> }} />
        <TextField size="small" label="Fee (sat/vB)" type="number" sx={{ flex: 1 }}
          value={feeRate} onChange={e => setFeeRate(e.target.value)} placeholder="auto" />
      </Box>
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button size="small" variant="contained" disabled={sending || !recipient || !amount}
          startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
          onClick={handleSend}
          sx={{ background: '#f7931a', '&:hover': { background: alpha('#f7931a', 0.8) } }}>
          {sending ? 'Sending…' : `Send ${rune.spaced_name ?? rune.name}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Box>
    </Box>
  );
}

// ── Brc20SendPanel ────────────────────────────────────────────────────────
function Brc20SendPanel({ token, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [feeRate,   setFeeRate]   = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txid,      setTxid]      = useState(null);

  if (txid) return (
    <Box py={2} textAlign="center">
      <Typography variant="h6" sx={{ color: '#627EEA' }}>✓ Transfer Inscribed!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', mt: 0.5 }}>{txid}</Typography>
      <Button size="small" sx={{ mt: 1 }} onClick={onClose}>Close</Button>
    </Box>
  );

  const handleSend = async () => {
    setSending(true); setError(null);
    try {
      const res = await ccService.transferBrc20Inscribe(
        token.ticker, Math.floor(parseFloat(amount)), recipient.trim(), feeRate ? parseInt(feeRate, 10) : 0,
      );
      setTxid(res?.reveal_txid ?? res?.inscription_id ?? res ?? 'broadcast');
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  return (
    <Box display="flex" flexDirection="column" gap={1.5} pt={1.5} px={0.5}>
      <TextField size="small" fullWidth label="Recipient Bitcoin Address" placeholder="bc1q… or 3…"
        value={recipient} onChange={e => setRecipient(e.target.value)} />
      <Box display="flex" gap={1}>
        <TextField size="small" label="Amount" type="number" sx={{ flex: 2 }}
          value={amount} onChange={e => setAmount(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">{token.ticker}</InputAdornment> }} />
        <TextField size="small" label="Fee (sat/vB)" type="number" sx={{ flex: 1 }}
          value={feeRate} onChange={e => setFeeRate(e.target.value)} placeholder="auto" />
      </Box>
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Box display="flex" gap={1}>
        <Button size="small" variant="contained" disabled={sending || !recipient || !amount}
          startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
          onClick={handleSend}
          sx={{ background: '#627EEA', '&:hover': { background: alpha('#627EEA', 0.8) } }}>
          {sending ? 'Inscribing…' : `Send ${token.ticker}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Box>
    </Box>
  );
}

// ── BtcSendPanel ─────────────────────────────────────────────────────────
function BtcSendPanel({ address, balance, onClose, onSuccess }) {
  const [recipient,   setRecipient]   = useState('');
  const [amountBtc,   setAmountBtc]   = useState('');   // '' = sweep all
  const [feePriority, setFeePriority] = useState('standard');
  const [sending,     setSending]     = useState(false);
  const [error,       setError]       = useState(null);
  const [txid,        setTxid]        = useState(null);

  const isSweepAll = !amountBtc.trim();

  const FEE_OPTS = [
    { id: 'economy',  label: 'Economy',  desc: 'Slow · cheapest' },
    { id: 'standard', label: 'Standard', desc: 'Recommended' },
    { id: 'priority', label: 'Priority', desc: 'Fast · most expensive' },
  ];

  // Accepts bc1q (P2WPKH), bc1p (P2TR), 1... (P2PKH), 3... (P2SH)
  const isValidBtcAddr = addr => /^(bc1[a-z0-9]{6,87}|[13][a-zA-HJ-NP-Z0-9]{24,33})$/.test(addr.trim());

  const extractFusionErr = (err) => {
    if (!err) return 'Unknown error';
    if (typeof err === 'string') return err;
    // FusionError is a variant: { InvalidInput: "msg" } | { Unauthorized: null } | etc.
    const key = Object.keys(err)[0];
    const val = err[key];
    if (val === null || val === undefined) return key;
    return `${key}: ${val}`;
  };

  const handleSend = async () => {
    if (!isValidBtcAddr(recipient)) { setError('Enter a valid Bitcoin address (bc1q…, 1…, or 3…)'); return; }
    setSending(true); setError(null);
    try {
      let txidResult;
      if (isSweepAll) {
        console.log('[BTC Send] sweep all to', recipient.trim(), 'fee:', feePriority);
        const result = await ccService.claimBtcUtxos(recipient.trim(), feePriority);
        console.log('[BTC Send] claimBtcUtxos result:', JSON.stringify(result));
        if (result && 'Ok' in result) {
          txidResult = result.Ok;
        } else {
          throw new Error(extractFusionErr(result?.Err));
        }
      } else {
        const amtFloat = parseFloat(amountBtc);
        if (isNaN(amtFloat) || amtFloat <= 0) { setError('Enter a valid BTC amount'); setSending(false); return; }
        const amountSats = BigInt(Math.round(amtFloat * 1e8));
        console.log('[BTC Send] fundInscription to', recipient.trim(), 'sats:', amountSats.toString(), 'fee:', feePriority);
        const result = await ccService.fundInscriptionAddress(recipient.trim(), amountSats, feePriority, '', 'BTC send');
        console.log('[BTC Send] fundInscriptionAddress result:', JSON.stringify(result, (_, v) => typeof v === 'bigint' ? v.toString() : v));
        if (!result) throw new Error('No response from canister');
        if ('Err' in result) throw new Error(extractFusionErr(result.Err));
        if (!('Ok' in result)) throw new Error('Unexpected response: ' + JSON.stringify(result));
        txidResult = result.Ok;
      }
      console.log('[BTC Send] txid:', txidResult);
      setTxid(txidResult);
      onSuccess?.();
    } catch (e) {
      console.error('[BTC Send] error:', e);
      setError('Send failed: ' + (e?.message || String(e)));
    } finally {
      setSending(false);
    }
  };

  if (txid) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#f7931a', 0.05), border: `1px solid ${alpha('#f7931a', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#f7931a' }} gutterBottom>✓ Transaction broadcast!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" gutterBottom>
        TXID: <span style={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>{txid}</span>
      </Typography>
      <Button size="small" component="a"
        href={`https://mempool.space/tx/${txid}`} target="_blank" rel="noopener noreferrer"
        startIcon={<OpenInNewIcon sx={{ fontSize: 12 }} />}
        sx={{ color: '#f7931a', mr: 1, fontSize: '0.72rem' }}>View on mempool.space</Button>
      <Button size="small" onClick={onClose}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2, background: alpha('#f7931a', 0.02) }}>
      <Alert icon={false} sx={{ mb: 1.5, py: 0.5, fontSize: '0.73rem', background: alpha('#f7931a', 0.06), color: alpha('#f7931a', 0.85), border: `1px solid ${alpha('#f7931a', 0.18)}`, borderRadius: 1.5, '& .MuiAlert-message': { p: 0 } }}>
        ₿ Requires ≥ 1 Bitcoin confirmation (~10 min after receipt). Supports bc1q, bc1p, 1… and 3… addresses.
      </Alert>
      <Typography variant="caption" color="text.secondary" display="block" mb={0.5}>
        FROM: <span style={{ fontFamily: 'monospace', color: '#f7931a' }}>{address ?? 'Loading…'}</span>
      </Typography>
      {balance !== null && balance > 0 && (
        <Typography variant="caption" color="text.disabled" display="block" mb={1.5}>
          Balance: <strong style={{ color: '#f7931a' }}>{balance.toFixed(8)} BTC</strong>
          {isSweepAll && ' — all UTXOs will be swept to the recipient'}
        </Typography>
      )}

      <Box display="flex" flexDirection="column" gap={1.5}>
        <TextField
          size="small" fullWidth
          label="Recipient Bitcoin Address"
          placeholder="bc1q…"
          value={recipient}
          onChange={e => setRecipient(e.target.value)}
          error={!!recipient && !isValidBtcAddr(recipient)}
          helperText={recipient && !isValidBtcAddr(recipient) ? 'Invalid Bitcoin address format' : 'P2WPKH (bc1q…), P2TR (bc1p…), P2PKH (1…), or P2SH (3…)'}
        />

        <TextField
          size="small" fullWidth
          label="Amount (leave blank to sweep all)"
          placeholder="0.001"
          type="number"
          value={amountBtc}
          onChange={e => setAmountBtc(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">BTC</InputAdornment> }}
          helperText={isSweepAll ? 'Blank = sweep all confirmed UTXOs' : `≈ ${Math.round(parseFloat(amountBtc || '0') * 1e8).toLocaleString()} sats`}
        />

        <Box>
          <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={0.5}>
            FEE SPEED
          </Typography>
          <Box display="flex" gap={1}>
            {FEE_OPTS.map(fp => (
              <Chip key={fp.id} label={fp.label} size="small" clickable title={fp.desc}
                onClick={() => setFeePriority(fp.id)}
                sx={{
                  background: alpha('#f7931a', feePriority === fp.id ? 0.15 : 0.04),
                  color: feePriority === fp.id ? '#f7931a' : 'text.secondary',
                  border: `1px solid ${alpha('#f7931a', feePriority === fp.id ? 0.4 : 0.1)}`,
                  fontWeight: feePriority === fp.id ? 700 : 400,
                }}
              />
            ))}
          </Box>
        </Box>

        {error && <Alert severity="error" sx={{ py: 0.5, fontSize: '0.8rem' }}>{error}</Alert>}

        <Box display="flex" gap={1}>
          <Button
            variant="contained" size="small"
            disabled={sending || !recipient || !isValidBtcAddr(recipient)}
            startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
            onClick={handleSend}
            sx={{ background: '#f7931a', '&:hover': { background: '#e07b0a' }, fontWeight: 700 }}
          >
            {sending ? 'Broadcasting…' : isSweepAll ? 'Sweep All BTC' : 'Send BTC'}
          </Button>
          <Button size="small" onClick={onClose}>Cancel</Button>
        </Box>
      </Box>
    </Box>
  );
}

// ── EthSendPanel ─────────────────────────────────────────────────────────
function EthSendPanel({ address, balance, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amountEth, setAmountEth] = useState('');
  const [gasTier,   setGasTier]   = useState('standard');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txHash,    setTxHash]    = useState(null);

  const GAS_OPTS = [
    { id: 'economy',  label: 'Economy',  gwei: 5  },
    { id: 'standard', label: 'Standard', gwei: 20 },
    { id: 'priority', label: 'Priority', gwei: 50 },
  ];

  const isValidEthAddr = addr => /^0x[0-9a-fA-F]{40}$/.test(addr.trim());

  const ethToWei = (ethStr) => {
    const [whole = '0', frac = ''] = ethStr.toString().split('.');
    const fracPadded = frac.padEnd(18, '0').slice(0, 18);
    return (BigInt(whole) * 1_000_000_000_000_000_000n + BigInt(fracPadded || '0')).toString();
  };

  const handleSend = async () => {
    if (!isValidEthAddr(recipient)) { setError('Enter a valid Ethereum address (0x…)'); return; }
    if (!amountEth || parseFloat(amountEth) <= 0) { setError('Enter a valid ETH amount'); return; }
    setSending(true); setError(null);
    try {
      const weiStr = ethToWei(amountEth);
      const gwei = GAS_OPTS.find(g => g.id === gasTier)?.gwei ?? 20;
      const hash = await ccService.sendEthNative(recipient.trim(), weiStr, gwei);
      setTxHash(hash);
      onSuccess?.();
    } catch (e) {
      setError(e.message);
    } finally {
      setSending(false);
    }
  };

  if (txHash) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#627EEA', 0.05), border: `1px solid ${alpha('#627EEA', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#627EEA' }} gutterBottom>✓ Transaction broadcast!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" gutterBottom>
        TX: <span style={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>{txHash}</span>
      </Typography>
      <Button size="small" component="a" href={`https://etherscan.io/tx/${txHash}`}
        target="_blank" rel="noopener noreferrer"
        startIcon={<OpenInNewIcon sx={{ fontSize: 12 }} />}
        sx={{ color: '#627EEA', mr: 1, fontSize: '0.72rem' }}>View on Etherscan</Button>
      <Button size="small" onClick={onClose}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2, background: alpha('#627EEA', 0.02) }}>
      <Typography variant="caption" color="text.secondary" display="block" mb={0.5}>
        FROM: <span style={{ fontFamily: 'monospace', color: '#627EEA' }}>{address ?? 'Loading…'}</span>
      </Typography>
      {balance !== null && balance > 0 && (
        <Typography variant="caption" color="text.disabled" display="block" mb={1.5}>
          Balance: <strong style={{ color: '#627EEA' }}>{balance.toFixed(6)} ETH</strong>
        </Typography>
      )}
      <Box display="flex" flexDirection="column" gap={1.5}>
        <TextField size="small" fullWidth label="Recipient Ethereum Address" placeholder="0x…"
          value={recipient} onChange={e => setRecipient(e.target.value)}
          error={!!recipient && !isValidEthAddr(recipient)}
          helperText={recipient && !isValidEthAddr(recipient) ? 'Invalid Ethereum address' : 'Any EVM-compatible address'} />
        <TextField size="small" fullWidth label="Amount" type="number" placeholder="0.001"
          value={amountEth} onChange={e => setAmountEth(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">ETH</InputAdornment> }} />
        <Box>
          <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={0.5}>GAS SPEED</Typography>
          <Box display="flex" gap={1} flexWrap="wrap">
            {GAS_OPTS.map(g => (
              <Chip key={g.id} label={`${g.label} (${g.gwei} gwei)`} size="small" clickable
                onClick={() => setGasTier(g.id)}
                sx={{
                  background: alpha('#627EEA', gasTier === g.id ? 0.15 : 0.04),
                  color: gasTier === g.id ? '#627EEA' : 'text.secondary',
                  border: `1px solid ${alpha('#627EEA', gasTier === g.id ? 0.4 : 0.1)}`,
                  fontWeight: gasTier === g.id ? 700 : 400,
                }} />
            ))}
          </Box>
        </Box>
        {error && <Alert severity="error" sx={{ py: 0.5, fontSize: '0.8rem' }}>{error}</Alert>}
        <Box display="flex" gap={1}>
          <Button variant="contained" size="small"
            disabled={sending || !recipient || !amountEth || !isValidEthAddr(recipient)}
            startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
            onClick={handleSend}
            sx={{ background: '#627EEA', '&:hover': { background: '#4a6cd8' }, fontWeight: 700 }}>
            {sending ? 'Broadcasting…' : 'Send ETH'}
          </Button>
          <Button size="small" onClick={onClose}>Cancel</Button>
        </Box>
      </Box>
    </Box>
  );
}

// ── SolSendPanel ──────────────────────────────────────────────────────────
function SolSendPanel({ address, balance, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amountSol, setAmountSol] = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txSig,     setTxSig]     = useState(null);

  // Base58 Solana address: 32–44 chars from the base58 alphabet
  const isValidSolAddr = addr => /^[1-9A-HJ-NP-Za-km-z]{32,44}$/.test(addr.trim());

  const handleSend = async () => {
    if (!isValidSolAddr(recipient)) { setError('Enter a valid Solana address'); return; }
    const amt = parseFloat(amountSol);
    if (!amountSol || amt <= 0) { setError('Enter a valid SOL amount'); return; }
    setSending(true); setError(null);
    try {
      const lamports = BigInt(Math.round(amt * 1_000_000_000));
      const sig = await ccService.sendSolNative(recipient.trim(), lamports);
      setTxSig(sig);
      onSuccess?.();
    } catch (e) {
      setError(e.message);
    } finally {
      setSending(false);
    }
  };

  if (txSig) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#9945FF', 0.05), border: `1px solid ${alpha('#9945FF', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#9945FF' }} gutterBottom>✓ Transaction broadcast!</Typography>
      <Typography variant="caption" color="text.secondary" display="block" gutterBottom>
        Signature: <span style={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>{txSig}</span>
      </Typography>
      <Button size="small" component="a" href={`https://solscan.io/tx/${txSig}`}
        target="_blank" rel="noopener noreferrer"
        startIcon={<OpenInNewIcon sx={{ fontSize: 12 }} />}
        sx={{ color: '#9945FF', mr: 1, fontSize: '0.72rem' }}>View on Solscan</Button>
      <Button size="small" onClick={onClose}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2, background: alpha('#9945FF', 0.02) }}>
      <Typography variant="caption" color="text.secondary" display="block" mb={0.5}>
        FROM: <span style={{ fontFamily: 'monospace', color: '#9945FF' }}>{address ?? 'Loading…'}</span>
      </Typography>
      {balance !== null && balance > 0 && (
        <Typography variant="caption" color="text.disabled" display="block" mb={1.5}>
          Balance: <strong style={{ color: '#9945FF' }}>{balance.toFixed(6)} SOL</strong>
        </Typography>
      )}
      <Box display="flex" flexDirection="column" gap={1.5}>
        <TextField size="small" fullWidth label="Recipient Solana Address" placeholder="Base58 address…"
          value={recipient} onChange={e => setRecipient(e.target.value.trim())}
          error={!!recipient && !isValidSolAddr(recipient)}
          helperText={recipient && !isValidSolAddr(recipient) ? 'Invalid Solana address' : 'Any Solana wallet address'} />
        <TextField size="small" fullWidth label="Amount" type="number" placeholder="0.01"
          value={amountSol} onChange={e => setAmountSol(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">SOL</InputAdornment> }} />
        {error && <Alert severity="error" sx={{ py: 0.5, fontSize: '0.8rem' }}>{error}</Alert>}
        <Box display="flex" gap={1}>
          <Button variant="contained" size="small"
            disabled={sending || !recipient || !amountSol || !isValidSolAddr(recipient)}
            startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />}
            onClick={handleSend}
            sx={{ background: '#9945FF', '&:hover': { background: '#7c38d4' }, fontWeight: 700 }}>
            {sending ? 'Broadcasting…' : 'Send SOL'}
          </Button>
          <Button size="small" onClick={onClose}>Cancel</Button>
        </Box>
      </Box>
    </Box>
  );
}

// ── Erc20SendPanel ────────────────────────────────────────────────────────
function Erc20SendPanel({ tokenId, symbol, decimals, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [gasGwei,   setGasGwei]   = useState('20');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txHash,    setTxHash]    = useState(null);

  const isValidAddr = a => /^0x[0-9a-fA-F]{40}$/.test(a.trim());

  const handleSend = async () => {
    if (!isValidAddr(recipient)) { setError('Enter a valid 0x Ethereum address'); return; }
    const amt = parseFloat(amount);
    if (!amount || amt <= 0) { setError('Enter a valid amount'); return; }
    setSending(true); setError(null);
    try {
      const amountWei = (BigInt(Math.round(amt * Math.pow(10, decimals)))).toString();
      const hash = await ccService.sendErc20(tokenId, recipient.trim(), amountWei, parseInt(gasGwei) || 20);
      setTxHash(hash);
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  if (txHash) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#627EEA', 0.05), border: `1px solid ${alpha('#627EEA', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#627EEA' }}>✓ {symbol} sent!</Typography>
      <Typography variant="caption" fontFamily="monospace" sx={{ wordBreak: 'break-all', color: 'text.secondary', display: 'block' }}>{txHash}</Typography>
      <Button size="small" component="a" href={`https://etherscan.io/tx/${txHash}`} target="_blank" rel="noopener noreferrer" sx={{ color: '#627EEA', mt: 0.5 }}>View on Etherscan</Button>
      <Button size="small" onClick={onClose} sx={{ ml: 1 }}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2 }} display="flex" flexDirection="column" gap={1.5}>
      <TextField size="small" fullWidth label="Recipient (0x…)" value={recipient} onChange={e => setRecipient(e.target.value)} error={!!recipient && !isValidAddr(recipient)} />
      <Stack direction="row" gap={1}>
        <TextField size="small" fullWidth label="Amount" type="number" value={amount} onChange={e => setAmount(e.target.value)} InputProps={{ endAdornment: <InputAdornment position="end">{symbol}</InputAdornment> }} />
        <TextField size="small" sx={{ width: 130 }} label="Gas (gwei)" type="number" value={gasGwei} onChange={e => setGasGwei(e.target.value)} />
      </Stack>
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Stack direction="row" gap={1}>
        <Button variant="contained" size="small" disabled={sending || !recipient || !amount} onClick={handleSend} startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />} sx={{ background: '#627EEA', '&:hover': { background: '#4a6cd8' } }}>
          {sending ? 'Sending…' : `Send ${symbol}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Stack>
    </Box>
  );
}

// ── SplSendPanel ──────────────────────────────────────────────────────────
function SplSendPanel({ tokenId, symbol, decimals, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txSig,     setTxSig]     = useState(null);

  const isValidSolAddr = a => /^[1-9A-HJ-NP-Za-km-z]{32,44}$/.test(a.trim());

  const handleSend = async () => {
    if (!isValidSolAddr(recipient)) { setError('Enter a valid Solana address'); return; }
    const amt = parseFloat(amount);
    if (!amount || amt <= 0) { setError('Enter a valid amount'); return; }
    setSending(true); setError(null);
    try {
      const lamports = BigInt(Math.round(amt * Math.pow(10, decimals)));
      const sig = await ccService.sendSplToken(tokenId, recipient.trim(), lamports);
      setTxSig(sig);
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  if (txSig) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#9945ff', 0.05), border: `1px solid ${alpha('#9945ff', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#9945ff' }}>✓ {symbol} sent!</Typography>
      <Typography variant="caption" fontFamily="monospace" sx={{ wordBreak: 'break-all', color: 'text.secondary', display: 'block' }}>{txSig}</Typography>
      <Button size="small" component="a" href={`https://solscan.io/tx/${txSig}`} target="_blank" rel="noopener noreferrer" sx={{ color: '#9945ff', mt: 0.5 }}>View on Solscan</Button>
      <Button size="small" onClick={onClose} sx={{ ml: 1 }}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2 }} display="flex" flexDirection="column" gap={1.5}>
      <TextField size="small" fullWidth label="Recipient (base58…)" value={recipient} onChange={e => setRecipient(e.target.value)} error={!!recipient && !isValidSolAddr(recipient)} />
      <TextField size="small" fullWidth label="Amount" type="number" value={amount} onChange={e => setAmount(e.target.value)} InputProps={{ endAdornment: <InputAdornment position="end">{symbol}</InputAdornment> }} />
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Stack direction="row" gap={1}>
        <Button variant="contained" size="small" disabled={sending || !recipient || !amount} onClick={handleSend} startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />} sx={{ background: '#9945ff', '&:hover': { background: '#7c38d4' } }}>
          {sending ? 'Sending…' : `Send ${symbol}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Stack>
    </Box>
  );
}

// ── RuneTransferPanel ─────────────────────────────────────────────────────
function RuneTransferPanel({ runeId, symbol, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [amount,    setAmount]    = useState('');
  const [feeRate,   setFeeRate]   = useState('10');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txid,      setTxid]      = useState(null);

  const isValidBtcAddr = a => /^(bc1|[13])[a-zA-HJ-NP-Z0-9]{25,62}$/.test(a.trim());

  const handleSend = async () => {
    if (!isValidBtcAddr(recipient)) { setError('Enter a valid Bitcoin address'); return; }
    if (!amount || BigInt(amount) <= 0n) { setError('Enter a valid amount'); return; }
    setSending(true); setError(null);
    try {
      const result = await ccService.transferRune(runeId, BigInt(amount), recipient.trim(), parseInt(feeRate) || 10);
      setTxid(result);
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  if (txid) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#ff6b35', 0.05), border: `1px solid ${alpha('#ff6b35', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#ff6b35' }}>✓ Rune sent!</Typography>
      <Typography variant="caption" fontFamily="monospace" sx={{ wordBreak: 'break-all', color: 'text.secondary', display: 'block' }}>{txid}</Typography>
      <Button size="small" component="a" href={`https://mempool.space/tx/${txid}`} target="_blank" rel="noopener noreferrer" sx={{ color: '#ff6b35', mt: 0.5 }}>View on mempool.space</Button>
      <Button size="small" onClick={onClose} sx={{ ml: 1 }}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2 }} display="flex" flexDirection="column" gap={1.5}>
      <TextField size="small" fullWidth label="Recipient Bitcoin Address (bc1…)" value={recipient} onChange={e => setRecipient(e.target.value)} error={!!recipient && !isValidBtcAddr(recipient)} />
      <Stack direction="row" gap={1}>
        <TextField size="small" fullWidth label="Amount (base units)" value={amount} onChange={e => setAmount(e.target.value)} />
        <TextField size="small" sx={{ width: 140 }} label="Fee rate (sat/vB)" type="number" value={feeRate} onChange={e => setFeeRate(e.target.value)} />
      </Stack>
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Stack direction="row" gap={1}>
        <Button variant="contained" size="small" disabled={sending || !recipient || !amount} onClick={handleSend} startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />} sx={{ background: '#ff6b35', '&:hover': { background: '#e0541a' } }}>
          {sending ? 'Sending…' : `Send ${symbol}`}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Stack>
    </Box>
  );
}

// ── OrdinalTransferPanel ──────────────────────────────────────────────────
function OrdinalTransferPanel({ inscriptionId, onClose, onSuccess }) {
  const [recipient, setRecipient] = useState('');
  const [feeRate,   setFeeRate]   = useState('10');
  const [sending,   setSending]   = useState(false);
  const [error,     setError]     = useState(null);
  const [txid,      setTxid]      = useState(null);

  const isValidBtcAddr = a => /^(bc1|[13])[a-zA-HJ-NP-Z0-9]{25,62}$/.test(a.trim());

  const handleSend = async () => {
    if (!isValidBtcAddr(recipient)) { setError('Enter a valid Bitcoin address'); return; }
    setSending(true); setError(null);
    try {
      const result = await ccService.transferOrdinalWallet(inscriptionId, recipient.trim(), parseInt(feeRate) || 10);
      setTxid(result);
      onSuccess?.();
    } catch (e) { setError(e.message); }
    finally { setSending(false); }
  };

  if (txid) return (
    <Box sx={{ p: 2, borderRadius: 2, background: alpha('#f7931a', 0.05), border: `1px solid ${alpha('#f7931a', 0.2)}` }}>
      <Typography variant="subtitle2" sx={{ color: '#f7931a' }}>✓ Ordinal transferred!</Typography>
      <Typography variant="caption" fontFamily="monospace" sx={{ wordBreak: 'break-all', color: 'text.secondary', display: 'block' }}>{txid}</Typography>
      <Button size="small" component="a" href={`https://mempool.space/tx/${txid}`} target="_blank" rel="noopener noreferrer" sx={{ color: '#f7931a', mt: 0.5 }}>View on mempool.space</Button>
      <Button size="small" onClick={onClose} sx={{ ml: 1 }}>Close</Button>
    </Box>
  );

  return (
    <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2 }} display="flex" flexDirection="column" gap={1.5}>
      <Typography variant="caption" color="text.secondary" display="block">
        Inscription: <span style={{ fontFamily: 'monospace', color: '#f7931a' }}>{inscriptionId}</span>
      </Typography>
      <TextField size="small" fullWidth label="Recipient Bitcoin Address (bc1…)" value={recipient} onChange={e => setRecipient(e.target.value)} error={!!recipient && !isValidBtcAddr(recipient)} />
      <TextField size="small" sx={{ width: 180 }} label="Fee rate (sat/vB)" type="number" value={feeRate} onChange={e => setFeeRate(e.target.value)} />
      {error && <Alert severity="error" sx={{ py: 0.5 }}>{error}</Alert>}
      <Stack direction="row" gap={1}>
        <Button variant="contained" size="small" disabled={sending || !recipient} onClick={handleSend} startIcon={sending ? <CircularProgress size={14} /> : <SendIcon />} sx={{ background: '#f7931a', '&:hover': { background: '#e07b0a' } }}>
          {sending ? 'Sending…' : 'Transfer Ordinal'}
        </Button>
        <Button size="small" onClick={onClose}>Cancel</Button>
      </Stack>
    </Box>
  );
}

// ── CustomTokenRow ────────────────────────────────────────────────────────
function CustomTokenRow({ token, rates, onRemove }) {
  const [showSend,  setShowSend]  = useState(false);
  const [removing,  setRemoving]  = useState(false);

  const CHAIN_COLORS = { ERC20: '#627EEA', SPL: '#9945ff', ICP: '#00d4ff', BRC20: '#f7931a', RUNE: '#ff6b35' };
  const color = CHAIN_COLORS[token.chain] ?? '#00d4ff';

  const handleRemove = async () => {
    setRemoving(true);
    try { await ccService.removeCustomToken(token.chain, token.token_id); onRemove?.(); }
    catch (_) { }
    finally { setRemoving(false); }
  };

  return (
    <Box>
      <Box
        sx={{
          display: 'flex', alignItems: 'center', gap: 1.5, p: 1.5,
          borderRadius: 2, border: `1px solid ${alpha(color, 0.2)}`,
          background: alpha(color, 0.04),
        }}
      >
        {token.logo_url && (
          <Box component="img" src={token.logo_url} alt={token.symbol}
            sx={{ width: 28, height: 28, borderRadius: '50%', objectFit: 'cover', flexShrink: 0 }}
            onError={e => { e.target.style.display = 'none'; }} />
        )}
        <Box flex={1} minWidth={0}>
          <Stack direction="row" alignItems="center" gap={0.75}>
            <Typography variant="subtitle2" fontWeight={700} sx={{ color }} noWrap>{token.symbol}</Typography>
            <Chip label={token.chain} size="small" sx={{ bgcolor: alpha(color, 0.12), color, fontSize: '0.65rem', height: 18, fontWeight: 700 }} />
          </Stack>
          <Typography variant="caption" color="text.disabled" noWrap>{token.name}</Typography>
        </Box>
        <Tooltip title={`Send ${token.symbol}`}>
          <IconButton size="small" onClick={() => setShowSend(v => !v)}
            sx={{ color, border: `1px solid ${alpha(color, 0.3)}`, '&:hover': { background: alpha(color, 0.1) } }}>
            <SendIcon sx={{ fontSize: 14 }} />
          </IconButton>
        </Tooltip>
        <Tooltip title="Remove token">
          <IconButton size="small" onClick={handleRemove} disabled={removing}
            sx={{ color: '#556677', '&:hover': { color: '#ff4444', background: alpha('#ff4444', 0.1) } }}>
            {removing ? <CircularProgress size={14} /> : <DeleteOutlineIcon sx={{ fontSize: 14 }} />}
          </IconButton>
        </Tooltip>
      </Box>
      <Collapse in={showSend}>
        {token.chain === 'ERC20' && (
          <Erc20SendPanel tokenId={token.token_id} symbol={token.symbol} decimals={token.decimals}
            onClose={() => setShowSend(false)} onSuccess={() => setShowSend(false)} />
        )}
        {token.chain === 'SPL' && (
          <SplSendPanel tokenId={token.token_id} symbol={token.symbol} decimals={token.decimals}
            onClose={() => setShowSend(false)} onSuccess={() => setShowSend(false)} />
        )}
        {token.chain === 'RUNE' && (
          <RuneTransferPanel runeId={token.token_id} symbol={token.symbol}
            onClose={() => setShowSend(false)} onSuccess={() => setShowSend(false)} />
        )}
        {(token.chain === 'ICP' || token.chain === 'BRC20') && (
          <Box sx={{ mt: 1, p: 2, border: '1px solid #1a2847', borderRadius: 2 }}>
            <Typography variant="caption" color="text.secondary">
              {token.chain === 'ICP' ? 'Use the ICP token send panel above.' : 'BRC-20 transfers must be done via a Bitcoin inscription transaction — coming soon.'}
            </Typography>
            <Button size="small" onClick={() => setShowSend(false)} sx={{ ml: 1 }}>Close</Button>
          </Box>
        )}
      </Collapse>
    </Box>
  );
}

// ── Main Wallet page ──────────────────────────────────────────────────────
export default function Wallet() {
  const { isConnected, principal, displayPrincipal, tokenBalances, isICWallet } = useWallet();
  const rates = usePrices();
  const [balances,      setBalances]  = useState({ ICP: null, ckBTC: null, ckETH: null, ckUSDC: null, CREATION: null });
  const [sendToken,     setSendToken] = useState(null);
  const [copied,        setCopied]    = useState(false);
  const [creationLocked, setLocked]   = useState(null);
  const [locking,       setLocking]   = useState(false);
  const [lockAmount,    setLockAmt]   = useState('');
  const [lockMsg,       setLockMsg]   = useState(null);
  const [showSwap,      setShowSwap]     = useState(false);
  const [showBtcUtxos,  setShowBtcUtxos] = useState(false);
  const [showBtcSend,   setShowBtcSend]  = useState(false);
  const [showEthSend,   setShowEthSend]  = useState(false);
  const [showSolSend,   setShowSolSend]  = useState(false);

  // Custom token registry
  const [customTokens,  setCustomTokens] = useState([]);
  const [showAddToken,  setShowAddToken] = useState(false);

  // Receive modal
  const [receiveChain,   setReceiveChain]   = useState('ICP');
  const [receiveAddress, setReceiveAddress] = useState('');
  const [showReceive,    setShowReceive]    = useState(false);

  // Cross-chain derived addresses + native balances
  const [ethAddress,     setEthAddress]     = useState(null);
  const [solAddress,     setSolAddress]     = useState(null);
  const [btcAddress,     setBtcAddress]     = useState(null);
  const [nativeEthBal,   setNativeEthBal]   = useState(null);
  const [nativeSolBal,   setNativeSolBal]   = useState(null);
  const [nativeBtcBal,   setNativeBtcBal]   = useState(null);
  const [crossChainLoad, setCrossChainLoad] = useState(false);
  const [ethTokenBals,   setEthTokenBals]   = useState({});
  const [solTokenBals,   setSolTokenBals]   = useState({});
  const [btcRunes,       setBtcRunes]       = useState([]);
  const [btcBrc20,       setBtcBrc20]       = useState([]);
  const [tokenBalsLoad,  setTokenBalsLoad]  = useState(false);
  const [sendBtcItem,    setSendBtcItem]    = useState(null); // { type:'rune'|'brc20', key:string, data:object }
  const [ethSectionOpen, setEthSectionOpen] = useState(false);
  const [solSectionOpen, setSolSectionOpen] = useState(false);

  const loadBalances = useCallback(async () => {
    if (!principal) return;
    const tokens = [...IC_TOKENS, 'CREATION'];
    const results = await Promise.allSettled(
      tokens.map(t => ccService.getTokenBalance(t, principal))
    );
    const updated = {};
    tokens.forEach((t, i) => {
      updated[t] = results[i].status === 'fulfilled' ? results[i].value : 0;
    });
    setBalances(updated);
  }, [principal]);

  const loadLockedBalance = useCallback(async () => {
    if (!principal) return;
    try {
      const locked = await ccService.creationToken.lockedBalanceOf(principal);
      setLocked(Number(locked));
    } catch (_) {}
  }, [principal]);

  const loadCrossChainData = useCallback(async () => {
    if (!principal) return;
    setCrossChainLoad(true);
    try {
      const [eth, sol, btc] = await Promise.allSettled([
        ccService.getUserEthAddress(principal),
        ccService.getUserSolAddress(principal),
        ccService.getUserBtcAddress(principal),
      ]);
      const ethAddr = eth.status === 'fulfilled' ? eth.value : null;
      const solAddr = sol.status === 'fulfilled' ? sol.value : null;
      const btcAddr = btc.status === 'fulfilled' ? btc.value : null;
      setEthAddress(ethAddr);
      setSolAddress(solAddr);
      setBtcAddress(btcAddr);
      // Fetch native balances in parallel
      const [ethBal, solBal, btcBal] = await Promise.allSettled([
        ethAddr ? fetchEthBalance(ethAddr) : Promise.resolve(0),
        solAddr ? fetchSolBalance(solAddr) : Promise.resolve(0),
        btcAddr ? fetchBtcBalance(btcAddr) : Promise.resolve(0),
      ]);
      setNativeEthBal(ethBal.status === 'fulfilled' ? ethBal.value : 0);
      setNativeSolBal(solBal.status === 'fulfilled' ? solBal.value : 0);
      setNativeBtcBal(btcBal.status === 'fulfilled' ? btcBal.value : 0);

      // Fetch ERC-20, SPL, and BTC Runes/BRC-20 token balances in parallel
      setTokenBalsLoad(true);
      const [ethTok, solTok, btcTok] = await Promise.allSettled([
        fetchEthTokenBalances(ethAddr),
        fetchSolTokenBalances(solAddr),
        fetchBtcRunesBrc20(btcAddr),
      ]);
      if (ethTok.status === 'fulfilled') setEthTokenBals(ethTok.value);
      if (solTok.status === 'fulfilled') setSolTokenBals(solTok.value);
      if (btcTok.status === 'fulfilled') {
        setBtcRunes(btcTok.value.runes);
        setBtcBrc20(btcTok.value.brc20);
      }
      setTokenBalsLoad(false);
    } catch (_) {}
    setCrossChainLoad(false);
  }, [principal]);

  const loadCustomTokens = useCallback(async () => {
    try {
      const tokens = await ccService.getCustomTokens();
      if (Array.isArray(tokens)) setCustomTokens(tokens);
    } catch (_) {}
  }, []);

  useEffect(() => {
    if (isConnected && principal) {
      loadBalances();
      loadLockedBalance();
      loadCrossChainData();
      loadCustomTokens();
    }
  }, [isConnected, principal, loadBalances, loadLockedBalance, loadCrossChainData, loadCustomTokens]);

  // Merge with live tokenBalances from context when available
  useEffect(() => {
    if (tokenBalances) {
      setBalances(prev => ({ ...prev, ...tokenBalances }));
    }
  }, [tokenBalances]);

  const copyPrincipal = () => {
    // Robust copy: works in ICP canister context where clipboard API may be restricted
    try {
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(principal).then(() => {
          setCopied(true);
          setTimeout(() => setCopied(false), 2000);
        }).catch(() => fallbackCopy());
      } else {
        fallbackCopy();
      }
    } catch (_) { fallbackCopy(); }
  };

  const fallbackCopy = () => {
    const el = document.createElement('textarea');
    el.value = principal;
    el.style.cssText = 'position:fixed;top:0;left:0;opacity:0;pointer-events:none';
    document.body.appendChild(el);
    el.focus(); el.select();
    try { document.execCommand('copy'); } catch (_) {}
    document.body.removeChild(el);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const handleLock = async () => {
    if (!lockAmount) return;
    setLocking(true); setLockMsg(null);
    try {
      const amountE8s = Math.floor(parseFloat(lockAmount) * 1e8);
      const res = await ccService.creationToken.lockForGovernance(BigInt(amountE8s));
      if ('ok' in res) {
        setLockMsg('✓ Locked for governance voting!');
        loadBalances();
        loadLockedBalance();
      } else {
        setLockMsg('Error: ' + JSON.stringify(res.err));
      }
    } catch (e) {
      setLockMsg('Error: ' + e.message);
    } finally {
      setLocking(false);
    }
  };

  if (!isConnected) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <AccountBalanceWalletIcon sx={{ fontSize: 64, color: '#00d4ff', mb: 2, opacity: 0.4 }} />
        <Typography variant="h5" fontWeight={700} gutterBottom>Your Wallet</Typography>
        <Typography color="text.secondary">Connect your wallet to view balances and send tokens.</Typography>
      </Container>
    );
  }

  return (
    <Container maxWidth="md" sx={{ py: 4 }}>
      <motion.div initial={{ opacity: 0, y: 20 }} animate={{ opacity: 1, y: 0 }}>

        {/* Header */}
        <Box display="flex" alignItems="center" gap={2} mb={4}>
          <AccountBalanceWalletIcon sx={{ fontSize: 36, color: '#00d4ff' }} />
          <Box flex={1}>
            <Typography variant="h4" fontWeight={800}>My Wallet</Typography>
            {/* Full principal — selectable + copy button */}
            <Box
              sx={{
                mt: 0.5, p: '6px 10px',
                background: alpha('#00d4ff', 0.05),
                border: '1px solid #1a2847',
                borderRadius: 1.5,
                display: 'flex', alignItems: 'center', gap: 1,
                maxWidth: 540,
              }}
            >
              <Typography
                variant="caption"
                fontFamily="monospace"
                color="text.secondary"
                sx={{ wordBreak: 'break-all', userSelect: 'all', flex: 1 }}
              >
                {principal}
              </Typography>
              <Tooltip title={copied ? '✓ Copied!' : 'Copy address'}>
                <IconButton
                  size="small"
                  onClick={copyPrincipal}
                  sx={{
                    p: 0.5, flexShrink: 0,
                    color: copied ? '#00d4ff' : 'text.secondary',
                    background: copied ? alpha('#00d4ff', 0.12) : 'transparent',
                    border: '1px solid',
                    borderColor: copied ? alpha('#00d4ff', 0.4) : alpha('#ffffff', 0.08),
                    borderRadius: 1,
                    transition: 'all 0.2s',
                    '&:hover': { background: alpha('#00d4ff', 0.1), borderColor: alpha('#00d4ff', 0.3) },
                  }}
                >
                  <ContentCopyIcon sx={{ fontSize: 14 }} />
                </IconButton>
              </Tooltip>
            </Box>
          </Box>
          <Button size="small" variant="outlined" disabled={!principal} onClick={() => { loadBalances(); loadCrossChainData(); loadCustomTokens(); }}>
            Refresh
          </Button>
        </Box>

        {/* Portfolio total */}
        {rates && (
          <Box sx={{ mb: 3, p: 2, borderRadius: 2, background: alpha('#00d4ff', 0.04), border: '1px solid #1a2847', display: 'inline-block' }}>
            {(() => {
              const icpUsd   = toUsd(balances.ICP,     'ICP',    rates) ?? 0;
              const ckBtcUsd = toUsd(balances.ckBTC,   'ckBTC',  rates) ?? 0;
              const ckEthUsd = toUsd(balances.ckETH,   'ckETH',  rates) ?? 0;
              const usdcUsd  = toUsd(balances.ckUSDC,  'ckUSDC', rates) ?? 0;
              const usdtUsd  = toUsd(balances.ckUSDT,  'ckUSDT', rates) ?? 0;
              const ckSolUsd = toUsd(balances.ckSOL,   'ckSOL',  rates) ?? 0;
              const btcUsd   = nativeBtcBal ? (nativeBtcBal * (rates.BTC ?? 0)).toFixed(2) : 0;
              const ethUsd   = nativeEthBal ? (nativeEthBal * (rates.ETH ?? 0)).toFixed(2) : 0;
              const solUsd   = nativeSolBal ? (nativeSolBal * (rates.SOL ?? 0)).toFixed(2) : 0;
              const total    = [icpUsd, ckBtcUsd, ckEthUsd, usdcUsd, usdtUsd, ckSolUsd, btcUsd, ethUsd, solUsd]
                .reduce((s, v) => s + parseFloat(v || 0), 0);
              return (
                <Stack direction="row" alignItems="baseline" gap={1}>
                  <Typography variant="caption" color="text.secondary">Portfolio Value</Typography>
                  <Typography variant="h5" fontWeight={800} sx={{ color: '#00d4ff' }}>
                    ${total.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}
                  </Typography>
                  <Typography variant="caption" color="text.disabled">USD</Typography>
                </Stack>
              );
            })()}
          </Box>
        )}

        {/* Token balance cards */}
        <Typography variant="overline" color="text.secondary" fontWeight={700} display="block" mb={1.5}>
          Token Balances
        </Typography>
        <Grid container spacing={2} mb={4}>
          {IC_TOKENS.map(token => (
            <Grid item xs={12} sm={6} key={token}>
              <TokenCard token={token} balance={balances[token] ?? null}
                onSend={(t) => setSendToken(prev => prev === t ? null : t)} />
              <Collapse in={sendToken === token}>
                <Box mt={1} p={2} sx={{ border: '1px solid #1a2847', borderRadius: 2, background: alpha('#00d4ff', 0.02) }}>
                  <SendPanel token={token} senderPrincipal={principal}
                    onClose={() => setSendToken(null)}
                    onSuccess={() => { setSendToken(null); loadBalances(); }} />
                </Box>
              </Collapse>
            </Grid>
          ))}
        </Grid>

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* Cross-chain native balances */}
        <Typography variant="overline" color="text.secondary" fontWeight={700} display="block" mb={1.5}>
          Cross-Chain Wallets — Native Balances
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Every Internet Identity user receives a unique Ethereum and Solana wallet, derived from their ICP principal via threshold cryptography — no MetaMask or seed phrase required.
        </Typography>
        <Grid container spacing={2} mb={4}>
          <Grid item xs={12} sm={6} md={4}>
            <CrossChainCard
              chain="BTC"
              address={btcAddress}
              balance={nativeBtcBal}
              loading={crossChainLoad}
              onSend={() => setShowBtcSend(v => !v)}
            />
            <Stack direction="row" gap={1} mt={0.75}>
              <Button size="small" startIcon={<QrCode2Icon />} onClick={() => { setReceiveChain('BTC'); setReceiveAddress(btcAddress ?? ''); setShowReceive(true); }}
                disabled={!btcAddress} sx={{ color: '#f7931a', borderColor: '#f7931a', flex: 1 }} variant="outlined">
                Receive BTC
              </Button>
            </Stack>
            <Collapse in={showBtcSend}>
              <BtcSendPanel
                address={btcAddress}
                balance={nativeBtcBal}
                onClose={() => setShowBtcSend(false)}
                onSuccess={() => { setShowBtcSend(false); loadCrossChainData(); }}
              />
            </Collapse>
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <CrossChainCard
              chain="ETH"
              address={ethAddress}
              balance={nativeEthBal}
              loading={crossChainLoad}
              onSend={() => setShowEthSend(v => !v)}
            />
            <Stack direction="row" gap={1} mt={0.75}>
              <Button size="small" startIcon={<QrCode2Icon />} onClick={() => { setReceiveChain('ETH'); setReceiveAddress(ethAddress ?? ''); setShowReceive(true); }}
                disabled={!ethAddress} sx={{ color: '#627EEA', borderColor: '#627EEA', flex: 1 }} variant="outlined">
                Receive ETH
              </Button>
            </Stack>
            <Collapse in={showEthSend}>
              <EthSendPanel
                address={ethAddress}
                balance={nativeEthBal}
                onClose={() => setShowEthSend(false)}
                onSuccess={() => { setShowEthSend(false); loadCrossChainData(); }}
              />
            </Collapse>
          </Grid>
          <Grid item xs={12} sm={6} md={4}>
            <CrossChainCard
              chain="SOL"
              address={solAddress}
              balance={nativeSolBal}
              loading={crossChainLoad}
              onSend={() => setShowSolSend(v => !v)}
            />
            <Stack direction="row" gap={1} mt={0.75}>
              <Button size="small" startIcon={<QrCode2Icon />} onClick={() => { setReceiveChain('SOL'); setReceiveAddress(solAddress ?? ''); setShowReceive(true); }}
                disabled={!solAddress} sx={{ color: '#9945ff', borderColor: '#9945ff', flex: 1 }} variant="outlined">
                Receive SOL
              </Button>
            </Stack>
            <Collapse in={showSolSend}>
              <SolSendPanel
                address={solAddress}
                balance={nativeSolBal}
                onClose={() => setShowSolSend(false)}
                onSuccess={() => { setShowSolSend(false); loadCrossChainData(); }}
              />
            </Collapse>
          </Grid>
        </Grid>

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* ── Ethereum Token Balances ── */}
        <Box
          onClick={() => setEthSectionOpen(v => !v)}
          sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', cursor: 'pointer', mb: 0.5, userSelect: 'none' }}
        >
          <Typography variant="overline" color="text.secondary" fontWeight={700}>
            Ethereum Token Balances
          </Typography>
          <IconButton size="small" sx={{ color: 'text.secondary' }}>
            {ethSectionOpen ? <ExpandLessIcon fontSize="small" /> : <ExpandMoreIcon fontSize="small" />}
          </IconButton>
        </Box>
        <Collapse in={ethSectionOpen}>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          ERC-20 tokens held in your ICP-derived Ethereum address. Non-zero balances are highlighted.
        </Typography>
        {!ethAddress ? (
          <Typography variant="body2" color="text.disabled" mb={4}>Connect wallet to see Ethereum tokens.</Typography>
        ) : (
          <Grid container spacing={1.5} mb={4}>
            {Object.entries(ETH_TOKENS)
              .sort(([aS], [bS]) => {
                const aB = ethTokenBals[aS] ?? 0;
                const bB = ethTokenBals[bS] ?? 0;
                return bB - aB;
              })
              .map(([symbol, meta]) => {
                const balance = ethTokenBals[symbol] ?? 0;
                const isActive = sendToken === `ETH:${symbol}`;
                return (
                  <Grid item xs={12} sm={6} md={4} key={symbol}>
                    <CrossChainTokenRow
                      symbol={symbol}
                      meta={meta}
                      balance={balance}
                      rates={rates}
                      onSend={() => setSendToken(prev => prev === `ETH:${symbol}` ? null : `ETH:${symbol}`)}
                      sendActive={isActive}
                    />
                    <Collapse in={isActive}>
                      <Box mt={0.75} p={1.5} sx={{ border: '1px solid #1a2847', borderRadius: 1.5, background: alpha(meta.color, 0.02) }}>
                        <EthTokenSendPanel symbol={symbol} meta={meta}
                          onClose={() => setSendToken(null)}
                          onSuccess={() => { setSendToken(null); loadCrossChainData(); }} />
                      </Box>
                    </Collapse>
                  </Grid>
                );
              })}
          </Grid>
        )}
        </Collapse>

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* ── Solana Token Balances ── */}
        <Box
          onClick={() => setSolSectionOpen(v => !v)}
          sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', cursor: 'pointer', mb: 0.5, userSelect: 'none' }}
        >
          <Typography variant="overline" color="text.secondary" fontWeight={700}>
            Solana Token Balances
          </Typography>
          <IconButton size="small" sx={{ color: 'text.secondary' }}>
            {solSectionOpen ? <ExpandLessIcon fontSize="small" /> : <ExpandMoreIcon fontSize="small" />}
          </IconButton>
        </Box>
        <Collapse in={solSectionOpen}>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          SPL tokens held in your ICP-derived Solana address.
        </Typography>
        {!solAddress ? (
          <Typography variant="body2" color="text.disabled" mb={4}>Connect wallet to see Solana tokens.</Typography>
        ) : (
          <Grid container spacing={1.5} mb={4}>
            {Object.entries(SOL_TOKENS)
              .sort(([aS], [bS]) => {
                const aB = solTokenBals[aS] ?? 0;
                const bB = solTokenBals[bS] ?? 0;
                return bB - aB;
              })
              .map(([symbol, meta]) => {
                const balance = solTokenBals[symbol] ?? 0;
                const isActive = sendToken === `SOL:${symbol}`;
                return (
                  <Grid item xs={12} sm={6} md={4} key={symbol}>
                    <CrossChainTokenRow
                      symbol={symbol}
                      meta={meta}
                      balance={balance}
                      rates={rates}
                      onSend={() => setSendToken(prev => prev === `SOL:${symbol}` ? null : `SOL:${symbol}`)}
                      sendActive={isActive}
                    />
                    <Collapse in={isActive}>
                      <Box mt={0.75} p={1.5} sx={{ border: '1px solid #1a2847', borderRadius: 1.5, background: alpha(meta.color, 0.02) }}>
                        <SolTokenSendPanel symbol={symbol} meta={meta}
                          onClose={() => setSendToken(null)}
                          onSuccess={() => { setSendToken(null); loadCrossChainData(); }} />
                      </Box>
                    </Collapse>
                  </Grid>
                );
              })}
          </Grid>
        )}
        </Collapse>

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* ── Bitcoin Assets: Runes + BRC-20 ── */}
        <Typography variant="overline" color="text.secondary" fontWeight={700} display="block" mb={0.5}>
          Bitcoin Assets — Runes &amp; BRC-20
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Tokens held in your ICP-derived Bitcoin address, fetched from the Hiro Ordinals API.
        </Typography>
        {!btcAddress ? (
          <Typography variant="body2" color="text.disabled" mb={4}>Connect wallet to see Bitcoin assets.</Typography>
        ) : (
          <Box mb={4}>
            {/* Runes */}
            <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={1}>
              Runes
            </Typography>
            {btcRunes.length === 0 ? (
              <Typography variant="body2" color="text.disabled" mb={2}>No Runes found in this address.</Typography>
            ) : (
              <Grid container spacing={1.5} mb={2}>
                {btcRunes.map((rune, i) => {
                  const divisor = Math.pow(10, rune.divisibility ?? 0);
                  const amount = Number(rune.balance ?? rune.total_balance ?? 0) / divisor;
                  const runeKey = rune.name || String(i);
                  const isRuneSendActive = sendBtcItem?.type === 'rune' && sendBtcItem?.key === runeKey;
                  return (
                    <Grid item xs={12} sm={6} md={4} key={i}>
                      <Paper variant="outlined" sx={{ px: 1.5, py: 1, borderColor: isRuneSendActive ? alpha('#f7931a', 0.5) : alpha('#f7931a', 0.3), background: alpha('#f7931a', 0.04), borderRadius: 1.5 }}>
                        <Box display="flex" alignItems="center" justifyContent="space-between" gap={1}>
                          <Box minWidth={0}>
                            <Typography variant="body2" fontWeight={700} sx={{ color: '#f7931a', fontFamily: 'monospace', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                              {rune.spaced_name ?? rune.name}
                            </Typography>
                            <Typography variant="caption" color="text.disabled">
                              {amount.toLocaleString(undefined, { maximumFractionDigits: rune.divisibility ?? 0 })} {rune.symbol ?? '⧉'}
                            </Typography>
                          </Box>
                          <Box display="flex" gap={0.5} flexShrink={0}>
                            <Tooltip title={`Send ${rune.spaced_name ?? rune.name}`}>
                              <span>
                                <IconButton size="small"
                                  onClick={() => setSendBtcItem(prev => (prev?.type === 'rune' && prev?.key === runeKey) ? null : { type: 'rune', key: runeKey, data: rune })}
                                  sx={{ p: 0.4, border: `1px solid ${isRuneSendActive ? '#f7931a' : '#2a1f0a'}`, borderRadius: 1, color: isRuneSendActive ? '#f7931a' : 'text.disabled' }}>
                                  <SendIcon sx={{ fontSize: 12 }} />
                                </IconButton>
                              </span>
                            </Tooltip>
                            <Tooltip title="Copy rune name">
                              <IconButton size="small" onClick={() => navigator.clipboard?.writeText(rune.spaced_name ?? rune.name)}
                                sx={{ p: 0.4, border: '1px solid #2a1f0a', borderRadius: 1 }}>
                                <ContentCopyIcon sx={{ fontSize: 12 }} />
                              </IconButton>
                            </Tooltip>
                            <Tooltip title="View on Hiro Explorer">
                              <IconButton size="small" component="a"
                                href={`https://explorer.hiro.so/runes/${(rune.spaced_name ?? rune.name).replace(/•/g, '')}`}
                                target="_blank" rel="noopener noreferrer"
                                sx={{ p: 0.4, border: '1px solid #2a1f0a', borderRadius: 1 }}>
                                <OpenInNewIcon sx={{ fontSize: 12 }} />
                              </IconButton>
                            </Tooltip>
                          </Box>
                        </Box>
                      </Paper>
                      <Collapse in={isRuneSendActive}>
                        <Box mt={0.75} p={1.5} sx={{ border: '1px solid #2a1f0a', borderRadius: 1.5, background: alpha('#f7931a', 0.02) }}>
                          <RuneSendPanel rune={rune}
                            onClose={() => setSendBtcItem(null)}
                            onSuccess={() => { setSendBtcItem(null); loadCrossChainData(); }} />
                        </Box>
                      </Collapse>
                    </Grid>
                  );
                })}
              </Grid>
            )}

            {/* BRC-20 */}
            <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={1}>
              BRC-20
            </Typography>
            {btcBrc20.length === 0 ? (
              <Typography variant="body2" color="text.disabled" mb={2}>No BRC-20 tokens found in this address.</Typography>
            ) : (
              <Grid container spacing={1.5} mb={2}>
                {btcBrc20.map((token, i) => {
                  const available = parseFloat(token.available_balance ?? token.available ?? 0);
                  const overall   = parseFloat(token.overall_balance   ?? token.overall   ?? 0);
                  const brcKey = token.ticker || String(i);
                  const isBrcSendActive = sendBtcItem?.type === 'brc20' && sendBtcItem?.key === brcKey;
                  return (
                    <Grid item xs={12} sm={6} md={4} key={i}>
                      <Paper variant="outlined" sx={{ px: 1.5, py: 1, borderColor: isBrcSendActive ? alpha('#627EEA', 0.5) : alpha('#627EEA', 0.3), background: alpha('#627EEA', 0.04), borderRadius: 1.5 }}>
                        <Box display="flex" alignItems="center" justifyContent="space-between" gap={1}>
                          <Box minWidth={0}>
                            <Typography variant="body2" fontWeight={700} sx={{ color: '#627EEA', fontFamily: 'monospace' }}>
                              {token.ticker}
                            </Typography>
                            <Typography variant="caption" color="text.disabled">
                              {available.toLocaleString()} avail / {overall.toLocaleString()} total
                            </Typography>
                          </Box>
                          <Box display="flex" gap={0.5} flexShrink={0}>
                            <Tooltip title={`Send ${token.ticker}`}>
                              <span>
                                <IconButton size="small"
                                  onClick={() => setSendBtcItem(prev => (prev?.type === 'brc20' && prev?.key === brcKey) ? null : { type: 'brc20', key: brcKey, data: token })}
                                  sx={{ p: 0.4, border: `1px solid ${isBrcSendActive ? '#627EEA' : '#1a2847'}`, borderRadius: 1, color: isBrcSendActive ? '#627EEA' : 'text.disabled' }}>
                                  <SendIcon sx={{ fontSize: 12 }} />
                                </IconButton>
                              </span>
                            </Tooltip>
                            <Tooltip title="Copy ticker">
                              <IconButton size="small" onClick={() => navigator.clipboard?.writeText(token.ticker)}
                                sx={{ p: 0.4, border: '1px solid #1a2847', borderRadius: 1 }}>
                                <ContentCopyIcon sx={{ fontSize: 12 }} />
                              </IconButton>
                            </Tooltip>
                            <Tooltip title="View on Ordinals.com">
                              <IconButton size="small" component="a"
                                href={`https://ordinals.com/search?q=${token.ticker}`}
                                target="_blank" rel="noopener noreferrer"
                                sx={{ p: 0.4, border: '1px solid #1a2847', borderRadius: 1 }}>
                                <OpenInNewIcon sx={{ fontSize: 12 }} />
                              </IconButton>
                            </Tooltip>
                          </Box>
                        </Box>
                      </Paper>
                      <Collapse in={isBrcSendActive}>
                        <Box mt={0.75} p={1.5} sx={{ border: '1px solid #1a2847', borderRadius: 1.5, background: alpha('#627EEA', 0.02) }}>
                          <Brc20SendPanel token={token}
                            onClose={() => setSendBtcItem(null)}
                            onSuccess={() => { setSendBtcItem(null); loadCrossChainData(); }} />
                        </Box>
                      </Collapse>
                    </Grid>
                  );
                })}
              </Grid>
            )}

            <Typography variant="caption" color="text.disabled">
              Data from{' '}
              <Link href={`https://explorer.hiro.so/address/${btcAddress}`} target="_blank" rel="noopener noreferrer" sx={{ color: '#f7931a' }}>
                Hiro Ordinals API
              </Link>
              {' '}· Use the Send button on each token to transfer. You can also create new tokens on the{' '}
              <Link href="/inscribe" sx={{ color: '#f7931a' }}>Inscribe</Link> page.
            </Typography>
          </Box>
        )}

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* Custom tokens */}
        <Box display="flex" alignItems="center" justifyContent="space-between" mb={1.5}>
          <Box>
            <Typography variant="overline" color="text.secondary" fontWeight={700}>
              Custom Tokens
            </Typography>
            {customTokens.length > 0 && (
              <Typography variant="caption" color="text.disabled" display="block">
                {customTokens.length} token{customTokens.length !== 1 ? 's' : ''} tracked
              </Typography>
            )}
          </Box>
          <Button size="small" variant="outlined" startIcon={<AddCircleIcon />}
            onClick={() => setShowAddToken(true)}
            sx={{ borderColor: '#00d4ff', color: '#00d4ff', '&:hover': { background: alpha('#00d4ff', 0.08) } }}>
            Add Token
          </Button>
        </Box>
        {customTokens.length === 0 ? (
          <Box sx={{ p: 3, textAlign: 'center', border: '1px dashed #1a2847', borderRadius: 2, mb: 4 }}>
            <Typography variant="body2" color="text.disabled">
              No custom tokens yet. Add ERC-20, SPL, Rune, or BRC-20 tokens to track them here.
            </Typography>
            <Button size="small" variant="outlined" startIcon={<AddCircleIcon />} sx={{ mt: 1.5, borderColor: '#00d4ff', color: '#00d4ff' }}
              onClick={() => setShowAddToken(true)}>
              Add your first token
            </Button>
          </Box>
        ) : (
          <Stack spacing={1} mb={4}>
            {customTokens.map(t => (
              <CustomTokenRow key={`${t.chain}:${t.token_id}`} token={t} rates={rates}
                onRemove={loadCustomTokens} />
            ))}
          </Stack>
        )}

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* $CREATION governance section */}
        <Typography variant="overline" color="text.secondary" fontWeight={700} display="block" mb={1.5}>
          $CREATION Token — Governance
        </Typography>
        <Paper sx={{ p: 3, border: `1px solid ${alpha('#00d4ff', 0.2)}`, background: alpha('#00d4ff', 0.04), borderRadius: 3, mb: 4 }}>
          <Grid container spacing={2} alignItems="flex-start">
            <Grid item xs={12} sm={4}>
              <Typography variant="caption" color="text.secondary">Available</Typography>
              <Typography variant="h6" fontWeight={800} sx={{ color: '#00d4ff' }}>
                {balances.CREATION !== null ? ccService.formatPrice(balances.CREATION, 'CREATION') + ' ◎' : '—'}
              </Typography>
            </Grid>
            <Grid item xs={12} sm={4}>
              <Typography variant="caption" color="text.secondary">Locked (voting)</Typography>
              <Typography variant="h6" fontWeight={800} sx={{ color: '#f7931a' }}>
                {creationLocked !== null ? ccService.formatPrice(creationLocked, 'CREATION') + ' ◎' : '—'}
              </Typography>
            </Grid>
            <Grid item xs={12} sm={4}>
              <Typography variant="caption" color="text.secondary">Send $CREATION</Typography>
              <IconButton
                size="small"
                onClick={() => setSendToken(prev => prev === 'CREATION' ? null : 'CREATION')}
                sx={{ color: '#00d4ff', border: '1px solid', borderColor: alpha('#00d4ff', 0.3), ml: 0.5 }}
              >
                <SendIcon fontSize="small" />
              </IconButton>
            </Grid>
          </Grid>

          <Collapse in={sendToken === 'CREATION'}>
            <Box mt={2}>
              <SendPanel token="CREATION" senderPrincipal={principal}
                onClose={() => setSendToken(null)}
                onSuccess={() => { setSendToken(null); loadBalances(); }} />
            </Box>
          </Collapse>

          {isICWallet && (
            <>
              <Divider sx={{ my: 2, borderColor: alpha('#00d4ff', 0.1) }} />
              <Typography variant="subtitle2" fontWeight={700} gutterBottom>Lock for Governance Voting</Typography>
              <Box display="flex" gap={1} alignItems="center" flexWrap="wrap">
                <TextField
                  size="small" label="Amount to lock" type="number"
                  value={lockAmount} onChange={e => setLockAmt(e.target.value)}
                  sx={{ flex: 1, minWidth: 160 }}
                  InputProps={{ endAdornment: <InputAdornment position="end">◎</InputAdornment> }}
                />
                <Button
                  variant="outlined" size="small"
                  startIcon={locking ? <CircularProgress size={14} /> : <LockIcon />}
                  disabled={locking || !lockAmount}
                  onClick={handleLock}
                  sx={{ borderColor: '#f7931a', color: '#f7931a', '&:hover': { borderColor: '#f7931a', background: alpha('#f7931a', 0.06) } }}
                >
                  {locking ? 'Locking…' : 'Lock'}
                </Button>
              </Box>
              {lockMsg && (
                <Alert severity={lockMsg.startsWith('✓') ? 'success' : 'error'} sx={{ mt: 1, py: 0.5 }}>
                  {lockMsg}
                </Alert>
              )}
            </>
          )}
        </Paper>

        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />

        {/* SAT•SWAP panel */}
        <Box display="flex" alignItems="center" justifyContent="space-between" mb={1.5}>
          {/* Left: gradient title + "via Zenswap" badge */}
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Typography
              variant="h6"
              fontWeight={900}
              sx={{
                background: 'linear-gradient(90deg, #f7931a 0%, #ffcd3c 55%, #ff6b35 100%)',
                WebkitBackgroundClip: 'text',
                WebkitTextFillColor: 'transparent',
                backgroundClip: 'text',
                letterSpacing: '0.05em',
                lineHeight: 1,
              }}
            >
              SAT•SWAP
            </Typography>
            <Chip
              label="via Zenswap"
              size="small"
              sx={{
                background: alpha('#f7931a', 0.07),
                color: alpha('#f7931a', 0.65),
                border: `1px solid ${alpha('#f7931a', 0.2)}`,
                fontSize: '0.62rem',
                height: 18,
              }}
            />
          </Box>

          {/* Right: X/Twitter share + hide/open toggle */}
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.75 }}>
            <Tooltip
              title={
                <>
                  <strong>Share SAT•SWAP on X</strong>
                  <br />
                  &quot;Swap ICP, Runes, BRC-20s &amp; SPL tokens—powered by ICP Chain Fusion&quot;
                </>
              }
              placement="top"
            >
              <IconButton
                component="a"
                href={`https://twitter.com/intent/tweet?text=${encodeURIComponent(
                  '🔥 Just used SAT•SWAP on @CanisterCreations — swap ICP tokens, Bitcoin Runes, BRC-20s & Solana SPL tokens all from one interface.\n\nPowered by #ICP Chain Fusion ⚡₿\n\nNo bridge drama. No external wallets needed for Runes.\n\nhttps://xvo6e-viaaa-aaaan-q47wa-cai.icp0.io #Bitcoin #ICP #Runes #BRC20 #Web3'
                )}`}
                target="_blank"
                rel="noopener noreferrer"
                size="small"
                sx={{
                  color: alpha('#fff', 0.4),
                  transition: 'color 0.2s',
                  '&:hover': { color: '#fff' },
                }}
              >
                <Typography sx={{ fontWeight: 900, fontSize: '0.9rem', lineHeight: 1, fontFamily: 'serif' }}>𝕏</Typography>
              </IconButton>
            </Tooltip>

            <Chip
              icon={<SwapHorizIcon sx={{ fontSize: '1rem !important' }} />}
              label={showSwap ? 'Hide' : 'Open'}
              size="small"
              clickable
              onClick={() => setShowSwap(v => !v)}
              sx={{ background: alpha('#f7931a', 0.1), color: '#f7931a', borderColor: alpha('#f7931a', 0.3) }}
            />
          </Box>
        </Box>
        <Collapse in={showSwap}>
          <Paper sx={{ p: 3, border: '1px solid #1a2847', borderRadius: 3, mb: 4 }}>
            {isICWallet ? (
              <ZenswapPanel principal={principal} />
            ) : (
              <Alert severity="info">
                Zenswap swaps require Internet Identity or Plug Wallet (IC transaction signing).
              </Alert>
            )}
          </Paper>
        </Collapse>

        {/* ── Advanced BTC sweep ── */}
        <Divider sx={{ borderColor: '#1a2847', mb: 3 }} />
        <Box display="flex" alignItems="center" justifyContent="space-between" mb={1.5}>
          <Box>
            <Typography variant="overline" color="text.secondary" fontWeight={700}>
              Advanced: Sweep All Bitcoin UTXOs
            </Typography>
            <Typography variant="caption" color="text.disabled" display="block">
              Same as Send BTC above — use this if you need to sweep from the address directly.
            </Typography>
          </Box>
          <Chip
            label={showBtcUtxos ? 'Hide' : 'Open'}
            size="small"
            clickable
            onClick={() => setShowBtcUtxos(v => !v)}
            sx={{ background: alpha('#f7931a', 0.1), color: '#f7931a', borderColor: alpha('#f7931a', 0.3) }}
          />
        </Box>
        <Collapse in={showBtcUtxos}>
          <Paper sx={{ p: 3, border: '1px solid #1a2847', borderRadius: 3, mb: 4 }}>
            <BtcUTXOs />
          </Paper>
        </Collapse>

      </motion.div>

      {/* Modals */}
      <AddTokenModal
        open={showAddToken}
        onClose={() => setShowAddToken(false)}
        onAdded={loadCustomTokens}
      />
      <ReceiveModal
        open={showReceive}
        onClose={() => setShowReceive(false)}
        chain={receiveChain}
        address={receiveAddress}
      />

      {/* Floating Add Token button */}
      <Fab
        size="medium"
        onClick={() => setShowAddToken(true)}
        sx={{
          position: 'fixed', bottom: 32, right: 32,
          background: 'linear-gradient(135deg, #00d4ff 0%, #0099bb 100%)',
          color: '#000',
          boxShadow: '0 4px 24px rgba(0,212,255,0.4)',
          '&:hover': { background: 'linear-gradient(135deg, #00eeff 0%, #00aad4 100%)' },
          zIndex: 1200,
        }}
      >
        <AddCircleIcon />
      </Fab>

    </Container>
  );
}
