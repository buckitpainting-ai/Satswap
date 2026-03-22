/**
 * PaymentDialog — Reusable 2-step Approve → Execute dialog.
 * Handles: check balance, ICRC-2 approve, execute (buy / bid).
 * Integrated Zenswap: "Swap to get tokens" when balance is insufficient.
 *
 * Props:
 *   open          {bool}           — dialog open state
 *   mode          {'buy'|'bid'}    — determines which action to call
 *   listing       {object}         — normalized listing (from ccService._normalize)
 *   bidAmount     {number|null}    — e8s, required when mode='bid'
 *   onClose       {fn}             — close handler
 *   onSuccess     {fn(result)}     — called after successful execution
 *   onError       {fn(msg)}        — called on failure
 */
import React, { useState, useEffect, useCallback } from 'react';
import {
  Dialog, DialogTitle, DialogContent, DialogActions,
  Box, Button, Typography, Stepper, Step, StepLabel,
  CircularProgress, Alert, Chip, Divider, TextField,
  InputAdornment, Collapse, LinearProgress,
} from '@mui/material';
import SwapHorizIcon from '@mui/icons-material/SwapHoriz';
import CheckCircleIcon from '@mui/icons-material/CheckCircle';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import { ccService } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';
import ChainBadge, { STANDARD_COLORS } from './ChainBadge';

// BTC/SOL off-chain settlement notice — Ordinal and ERC721 are non-custodial (excluded)
const OFF_CHAIN_STANDARDS = ['Rune', 'BRC20', 'BRC20V2', 'Alkane', 'Atomical', 'Stamp', 'SolanaSPL', 'ERC1155'];
const CHAIN_LABEL = { bitcoin: 'Bitcoin', solana: 'Solana', eth: 'Ethereum' };

const STEPS = ['Check Balance', 'Approve Spend', 'Execute'];

function fmt(e8s, currency = 'ICP') {
  return ccService.formatPrice(e8s, currency);
}

export default function PaymentDialog({
  open, mode = 'buy', listing, bidAmount = null,
  onClose, onSuccess, onError,
}) {
  const { principal, isConnected, tokenBalances, isICWallet } = useWallet();

  const amount   = mode === 'bid' ? bidAmount : listing?.price;
  const currency = listing?.currency ?? 'ICP';

  const [step,          setStep]          = useState(0); // 0=balance, 1=approve, 2=execute
  const [buyerEthAddr,  setBuyerEthAddr]  = useState('');
  const [buyerBtcAddr,  setBuyerBtcAddr]  = useState('');
  const [balance,       setBalance]       = useState(null);
  const [loadingBal,    setLoadBal]       = useState(false);
  const [approved,      setApproved]      = useState(false);
  const [approving,     setApproving]     = useState(false);
  const [executing,     setExecuting]     = useState(false);
  const [error,         setError]         = useState(null);
  const [success,       setSuccess]       = useState(false);

  // Zenswap panel
  const [showSwap,      setShowSwap]      = useState(false);
  const [swapFrom,      setSwapFrom]      = useState('ICP');
  const [swapQuote,     setSwapQuote]     = useState(null);
  const [quotingSwap,   setQuotingSwap]   = useState(false);
  const [swapping,      setSwapping]      = useState(false);
  const [swapResult,    setSwapResult]    = useState(null);

  const isOffChain  = listing && OFF_CHAIN_STANDARDS.includes(listing.nftStandard);
  const chainGroup  = listing && STANDARD_COLORS[listing.nftStandard]?.group;
  const insufficient = balance !== null && balance < (amount ?? 0);

  // Reset when dialog opens
  useEffect(() => {
    if (open) {
      setStep(0); setApproved(false); setError(null);
      setSuccess(false); setSwapResult(null); setSwapQuote(null);
      setShowSwap(false); setBuyerEthAddr(''); setBuyerBtcAddr(''); loadBalance();
    }
  }, [open]); // eslint-disable-line

  const loadBalance = useCallback(async () => {
    if (!principal || !currency) return;
    setLoadBal(true);
    try {
      // Try cached tokenBalances first (from useWallet), fallback to live query
      const cached = tokenBalances?.[currency];
      if (cached !== undefined) { setBalance(cached); }
      else {
        const live = await ccService.getTokenBalance(currency, principal);
        setBalance(live);
      }
    } catch (_) { setBalance(0); }
    setLoadBal(false);
  }, [principal, currency, tokenBalances]);

  const handleApprove = async () => {
    setApproving(true);
    setError(null);
    try {
      const res = await ccService.approveSpend(currency, ccService.canisterIds().marketplace, amount);
      if ('Err' in res) throw new Error(JSON.stringify(res.Err));
      setApproved(true);
      setStep(2);
    } catch (e) {
      setError('Approval failed: ' + e.message);
    } finally {
      setApproving(false);
    }
  };

  const handleExecute = async () => {
    setExecuting(true);
    setError(null);
    try {
      let res;
      if (mode === 'buy') {
        res = await ccService.buyNFT(listing.id, buyerEthAddr, buyerBtcAddr);
      } else {
        res = await ccService.placeAuctionBid(listing.id, bidAmount);
      }
      if ('ok' in res) {
        setSuccess(true);
        if (onSuccess) onSuccess(res);
      } else {
        throw new Error(JSON.stringify(res.err));
      }
    } catch (e) {
      setError('Transaction failed: ' + e.message);
      if (onError) onError(e.message);
    } finally {
      setExecuting(false);
    }
  };

  const fetchSwapQuote = useCallback(async () => {
    if (!swapFrom || !currency || !amount) return;
    if (swapFrom === currency) return;
    setQuotingSwap(true);
    setSwapQuote(null);
    try {
      const q = await ccService.getZenswapQuote(swapFrom, currency, amount);
      setSwapQuote(q);
    } catch (e) {
      setSwapQuote(null);
    }
    setQuotingSwap(false);
  }, [swapFrom, currency, amount]);

  useEffect(() => {
    if (showSwap) fetchSwapQuote();
  }, [showSwap, swapFrom, fetchSwapQuote]);

  const handleZenswap = async () => {
    if (!swapQuote) return;
    setSwapping(true);
    setError(null);
    try {
      const result = await ccService.zenswapSwap(swapFrom, currency, amount);
      setSwapResult(result);
      setShowSwap(false);
      // Refresh balance
      const newBal = await ccService.getTokenBalance(currency, principal);
      setBalance(newBal);
    } catch (e) {
      setError('Swap failed: ' + e.message);
    } finally {
      setSwapping(false);
    }
  };

  if (!listing) return null;

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}
    >
      <DialogTitle sx={{ pb: 1 }}>
        <Box display="flex" alignItems="center" gap={1}>
          {mode === 'buy' ? '🛒 Purchase NFT' : '🎯 Place Bid'}
          <ChainBadge standard={listing.nftStandard} size="small" />
          <Typography variant="caption" color="text.secondary" sx={{ ml: 'auto' }}>
            #{listing.tokenId}
          </Typography>
        </Box>
      </DialogTitle>

      <DialogContent>
        {/* Off-chain settlement warning */}
        {isOffChain && listing?.nftStandard !== 'ERC721' && (
          <Alert severity="warning" sx={{ mb: 2, background: alpha('#f7931a', 0.08), border: '1px solid', borderColor: alpha('#f7931a', 0.3) }}>
            <Typography variant="body2" fontWeight={700}>
              ⚠️ Off-chain asset — {CHAIN_LABEL[chainGroup] ?? chainGroup} settlement required
            </Typography>
            <Typography variant="caption" color="text.secondary">
              Canister Creations records this sale on the Internet Computer, but the{' '}
              {CHAIN_LABEL[chainGroup] ?? chainGroup} asset must be transferred manually between
              buyer and seller. Only proceed if you trust the seller.
            </Typography>
          </Alert>
        )}
        {listing?.nftStandard === 'ERC721' && mode === 'buy' && (
          <Box mb={2} p={1.5} sx={{ borderRadius: 2, border: '1px solid #1a2847', background: alpha('#00d4ff', 0.03) }}>
            <Typography variant="caption" fontWeight={700} color="primary" display="block" mb={1}>
              📬 Where should this NFT be sent on Ethereum?
            </Typography>
            <Button
              size="small"
              variant={buyerEthAddr === '' ? 'contained' : 'outlined'}
              sx={{ mr: 1, mb: 1, fontSize: '0.7rem' }}
              onClick={() => setBuyerEthAddr('')}
            >
              My ICP-derived ETH address (auto)
            </Button>
            <Button
              size="small"
              variant={buyerEthAddr !== '' ? 'contained' : 'outlined'}
              sx={{ mb: 1, fontSize: '0.7rem' }}
              onClick={() => setBuyerEthAddr(buyerEthAddr || ' ')}
            >
              Custom ETH address
            </Button>
            {buyerEthAddr.trim() !== '' && (
              <TextField
                fullWidth size="small" placeholder="0x..."
                value={buyerEthAddr.trim()}
                onChange={e => setBuyerEthAddr(e.target.value)}
                sx={{ mt: 1 }}
                helperText="NFT will be transferred to this Ethereum address"
              />
            )}
            {buyerEthAddr === '' && (
              <Typography variant="caption" color="text.secondary" display="block" mt={0.5}>
                The NFT will be sent to your wallet's derived ETH address automatically.
              </Typography>
            )}
          </Box>
        )}

        {/* Ordinal BTC recipient selection */}
        {listing?.nftStandard === 'Ordinal' && mode === 'buy' && (
          <Box mb={2} p={1.5} sx={{ borderRadius: 2, border: '1px solid #1a2847', background: alpha('#f7931a', 0.03) }}>
            <Typography variant="caption" fontWeight={700} color="warning.main" display="block" mb={1}>
              ₿ Where should this Ordinal be sent on Bitcoin?
            </Typography>
            <Button
              size="small"
              variant={buyerBtcAddr === '' ? 'contained' : 'outlined'}
              sx={{ mr: 1, mb: 1, fontSize: '0.7rem' }}
              onClick={() => setBuyerBtcAddr('')}
            >
              My ICP-derived BTC address (auto)
            </Button>
            <Button
              size="small"
              variant={buyerBtcAddr !== '' ? 'contained' : 'outlined'}
              sx={{ mb: 1, fontSize: '0.7rem' }}
              onClick={() => setBuyerBtcAddr(buyerBtcAddr || ' ')}
            >
              Custom BTC address
            </Button>
            {buyerBtcAddr.trim() !== '' && (
              <TextField
                fullWidth size="small" placeholder="bc1q..."
                value={buyerBtcAddr.trim()}
                onChange={e => setBuyerBtcAddr(e.target.value)}
                sx={{ mt: 1 }}
                helperText="Ordinal will be transferred to this Bitcoin address"
              />
            )}
            {buyerBtcAddr === '' && (
              <Typography variant="caption" color="text.secondary" display="block" mt={0.5}>
                The Ordinal will be sent to your wallet's derived BTC address automatically.
              </Typography>
            )}
          </Box>
        )}

        {/* Price summary */}
        <Box
          sx={{
            p: 2, mb: 2, borderRadius: 2,
            background: alpha('#00d4ff', 0.04),
            border: '1px solid #1a2847',
          }}
        >
          <Box display="flex" justifyContent="space-between" alignItems="center">
            <Box>
              <Typography variant="caption" color="text.secondary">
                {mode === 'buy' ? 'Purchase price' : 'Bid amount'}
              </Typography>
              <Typography variant="h6" fontWeight={800} sx={{ color: '#f7931a' }}>
                {fmt(amount, currency)} {currency}
              </Typography>
            </Box>
          {loadingBal ? (
            <CircularProgress size={18} />
          ) : (
            <Box textAlign="right">
              <Typography variant="caption" color="text.secondary">Your {currency} balance</Typography>
              <Typography
                variant="body1" fontWeight={700}
                sx={{ color: insufficient ? '#ff4444' : '#00d4ff' }}
              >
                {balance !== null ? `${fmt(balance, currency)} ${currency}` : '—'}
              </Typography>
            </Box>
          )}
          </Box>
          <Typography variant="caption" color="text.disabled" sx={{ display: 'block', mt: 1.5, fontSize: '0.7rem' }}>
            1% platform fee · creator royalty may apply · non-custodial — <strong style={{ color: '#00d4ff' }}>you own it</strong>, unlike some competitors with $0 fee
          </Typography>
        </Box>

        {/* Insufficient balance + Zenswap */}
        {insufficient && !swapResult && (
          <Box mb={2}>
            <Alert severity="error" sx={{ mb: 1 }}>
              Insufficient {currency}. You need {fmt(amount - (balance ?? 0), currency)} more {currency}.
            </Alert>
            <Button
              size="small"
              variant="outlined"
              color="secondary"
              startIcon={<SwapHorizIcon />}
              onClick={() => setShowSwap(v => !v)}
            >
              Swap to get {currency} via Zenswap
            </Button>

            <Collapse in={showSwap}>
              <Box mt={2} p={2} sx={{ borderRadius: 2, border: '1px solid #1a2847', background: alpha('#f7931a', 0.03) }}>
                <Typography variant="caption" fontWeight={700} color="secondary.main">
                  ZENSWAP — SWAP FOR {currency}
                </Typography>
                <Box display="flex" gap={2} mt={1} alignItems="center">
                  <TextField
                    select size="small" label="Swap from" value={swapFrom}
                    onChange={e => setSwapFrom(e.target.value)}
                    SelectProps={{ native: true }}
                    sx={{ flex: 1 }}
                  >
                    {['ICP', 'ckBTC', 'ckETH', 'ckUSDC'].filter(t => t !== currency).map(t => (
                      <option key={t} value={t}>{t}</option>
                    ))}
                  </TextField>
                  <Typography color="text.secondary">→</Typography>
                  <Chip label={currency} size="small" sx={{ background: alpha('#00d4ff', 0.1), color: '#00d4ff' }} />
                </Box>

                {quotingSwap && <LinearProgress sx={{ mt: 1.5, borderRadius: 1 }} />}
                {swapQuote && !quotingSwap && (
                  <Box mt={1.5}>
                    <Typography variant="caption" color="text.secondary">
                      Best route via <strong style={{ color: '#f7931a' }}>{swapQuote.dex}</strong>:{' '}
                      {fmt(amount, swapFrom)} {swapFrom} → {fmt(swapQuote.amountOut, currency)} {currency}
                      {swapQuote.priceImpact > 1 && (
                        <span style={{ color: '#ff4444' }}> ({swapQuote.priceImpact.toFixed(1)}% impact)</span>
                      )}
                    </Typography>
                    {swapQuote.route?.length > 1 && (
                      <Typography variant="caption" color="text.disabled" display="block">
                        Route: {swapQuote.route.join(' → ')}
                      </Typography>
                    )}
                  </Box>
                )}

                <Box mt={1.5} display="flex" gap={1}>
                  <Button
                    size="small" variant="contained" color="secondary"
                    disabled={!swapQuote || swapping}
                    startIcon={swapping ? <CircularProgress size={14} /> : <SwapHorizIcon />}
                    onClick={handleZenswap}
                  >
                    {swapping ? 'Swapping…' : `Swap via Zenswap`}
                  </Button>
                  <Button size="small" onClick={() => setShowSwap(false)}>Cancel</Button>
                </Box>
              </Box>
            </Collapse>
          </Box>
        )}

        {swapResult && (
          <Alert severity="success" sx={{ mb: 2 }}>
            Swapped {fmt(swapResult.amountIn, swapFrom)} {swapFrom} →{' '}
            {fmt(swapResult.amountOut, currency)} {currency} via {' '}
            Zenswap (txId: {swapResult.txId}) 🎉
          </Alert>
        )}

        {/* 2-step flow */}
        {!success && (
          <>
            <Divider sx={{ my: 2, borderColor: '#1a2847' }} />
            <Stepper activeStep={approved ? 1 : 0} sx={{ mb: 2 }}>
              <Step>
                <StepLabel>Approve {currency} spend</StepLabel>
              </Step>
              <Step>
                <StepLabel>{mode === 'buy' ? 'Complete purchase' : 'Submit bid'}</StepLabel>
              </Step>
            </Stepper>

            <Typography variant="caption" color="text.secondary">
              {approved
                ? `✓ Marketplace approved to spend ${fmt(amount, currency)} ${currency}. Now confirm the ${mode === 'buy' ? 'purchase' : 'bid'}.`
                : `Allow the marketplace canister to transfer ${fmt(amount, currency)} ${currency} from your wallet (ICRC-2). This is a one-time approval per transaction.`}
            </Typography>
          </>
        )}

        {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}

        {success && (
          <motion.div initial={{ scale: 0.8 }} animate={{ scale: 1 }}>
            <Box textAlign="center" py={3}>
              <CheckCircleIcon sx={{ fontSize: 56, color: '#00d4ff', mb: 1 }} />
              <Typography variant="h6" fontWeight={700} color="primary">
                {mode === 'buy' ? '🍺 Purchase complete!' : '🐂 Bid placed!'}
              </Typography>
              {isOffChain && (
                <Typography variant="caption" color="text.secondary" display="block" mt={1}>
                  Remember to coordinate the {CHAIN_LABEL[chainGroup]} asset transfer with the seller.
                </Typography>
              )}
            </Box>
          </motion.div>
        )}
      </DialogContent>

      <DialogActions sx={{ px: 3, pb: 2.5, gap: 1 }}>
        <Button onClick={onClose} color="inherit" disabled={approving || executing}>
          {success ? 'Close' : 'Cancel'}
        </Button>

        {!success && !approved && (
          <Button
            variant="contained"
            color="secondary"
            disabled={approving || insufficient && !swapResult}
            startIcon={approving ? <CircularProgress size={16} /> : null}
            onClick={handleApprove}
          >
            {approving ? 'Approving…' : `Step 1: Approve ${currency}`}
          </Button>
        )}

        {!success && approved && (
          <Button
            variant="contained"
            color="primary"
            disabled={executing}
            startIcon={executing ? <CircularProgress size={16} /> : null}
            onClick={handleExecute}
            sx={{ background: 'linear-gradient(135deg, #00d4ff, #0099bb)', color: '#050d1a', fontWeight: 700 }}
          >
            {executing
              ? 'Processing…'
              : mode === 'buy' ? 'Step 2: Complete Purchase' : 'Step 2: Submit Bid'}
          </Button>
        )}
      </DialogActions>
    </Dialog>
  );
}
