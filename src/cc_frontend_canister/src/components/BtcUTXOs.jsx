import React, { useState } from 'react';
import {
  Box, Typography, Button, TextField, Alert, CircularProgress,
  FormControl, InputLabel, Select, MenuItem, Paper, Chip, InputAdornment,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { ccService } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';

const FEE_OPTIONS = [
  { id: 'economy',  label: 'Economy',  desc: '~10th percentile · slow, cheapest' },
  { id: 'standard', label: 'Standard', desc: '~75th percentile · recommended'    },
  { id: 'priority', label: 'Priority', desc: '~95th percentile · fastest'        },
];

/**
 * BtcUTXOs — "Claim BTC UTXOs" panel.
 *
 * Allows a user to sweep all UTXOs sitting in their ICP-derived Bitcoin address
 * (the P2WPKH address controlled by their Internet Identity via threshold ECDSA)
 * to any destination Bitcoin address — identical to the claim feature in Unisat
 * and OKX wallets.
 *
 * The actual sweep is handled by cc_chain_fusion_canister::claim_btc_utxos().
 */
export default function BtcUTXOs() {
  const { isConnected, isICWallet, principal } = useWallet();

  const [recipient,   setRecipient]   = useState('');
  const [amountBtc,   setAmountBtc]   = useState('');   // '' = sweep all
  const [feePriority, setFeePriority] = useState('standard');
  const [loading,     setLoading]     = useState(false);
  const [txid,        setTxid]        = useState(null);
  const [error,       setError]       = useState(null);

  const isSweepAll = !amountBtc.trim();

  const handleClaim = async () => {
    if (!recipient.trim()) { setError('Enter a recipient Bitcoin address'); return; }
    setLoading(true);
    setError(null);
    setTxid(null);
    try {
      let result;
      if (isSweepAll) {
        result = await ccService.claimBtcUtxos(recipient.trim(), feePriority);
        if (result && 'Ok' in result) {
          setTxid(result.Ok);
        } else {
          const errMsg = result?.Err
            ? (typeof result.Err === 'object' ? JSON.stringify(result.Err) : String(result.Err))
            : 'Unknown error';
          setError('Claim failed: ' + errMsg);
        }
      } else {
        const amtFloat = parseFloat(amountBtc);
        if (isNaN(amtFloat) || amtFloat <= 0) { setError('Enter a valid BTC amount'); setLoading(false); return; }
        const amountSats = BigInt(Math.round(amtFloat * 1e8));
        result = await ccService.fundInscriptionAddress(recipient.trim(), amountSats, feePriority, '', 'BTC send');
        if (result?.Err) {
          const errMsg = typeof result.Err === 'string' ? result.Err : Object.values(result.Err)[0] ?? 'Unknown error';
          setError('Send failed: ' + errMsg);
        } else {
          setTxid(typeof result === 'string' ? result : (result?.Ok ?? 'broadcast'));
        }
      }
    } catch (e) {
      setError('Error: ' + e.message);
    } finally {
      setLoading(false);
    }
  };

  if (!isConnected) {
    return (
      <Alert severity="info" sx={{ my: 2 }}>
        Connect your wallet to claim BTC UTXOs.
      </Alert>
    );
  }

  if (!isICWallet) {
    return (
      <Alert severity="warning" sx={{ my: 2 }}>
        Internet Identity or Plug Wallet required to sign the sweep transaction via threshold ECDSA.
      </Alert>
    );
  }

  return (
    <Box>
      <Typography variant="h6" fontWeight={700} gutterBottom>
        ₿ Claim BTC UTXOs
      </Typography>
      <Typography variant="body2" color="text.secondary" mb={3}>
        Sweep all Bitcoin UTXOs from your ICP-derived P2WPKH address to any Bitcoin wallet.
        This uses threshold ECDSA — no private key export required.
      </Typography>

      <Paper sx={{ p: 2, background: alpha('#f7931a', 0.04), border: `1px solid ${alpha('#f7931a', 0.2)}`, borderRadius: 2, mb: 3 }}>
        <Typography variant="caption" color="text.secondary" display="block" mb={0.5}>YOUR ICP-DERIVED BTC ADDRESS</Typography>
        <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all', color: '#f7931a' }}>
          (Derived from principal: {principal?.slice(0, 16)}…)
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mt={0.5}>
          This is a P2WPKH SegWit address (bc1q…) controlled exclusively by your Internet Identity.
          Any BTC received here — from sales, change outputs, etc. — can be swept here.
        </Typography>
      </Paper>

      <Box display="flex" flexDirection="column" gap={2} maxWidth={540}>
        <TextField
          label="Recipient Bitcoin Address"
          placeholder="bc1q…"
          size="small"
          fullWidth
          value={recipient}
          onChange={e => setRecipient(e.target.value)}
          helperText="P2WPKH bech32 recommended (bc1q…)"
        />

        <TextField
          label="Amount to send (BTC)"
          placeholder="Leave blank to sweep ALL UTXOs"
          size="small"
          fullWidth
          type="number"
          value={amountBtc}
          onChange={e => setAmountBtc(e.target.value)}
          InputProps={{ endAdornment: <InputAdornment position="end">BTC</InputAdornment> }}
          helperText={isSweepAll ? 'Blank = sweep all confirmed UTXOs to recipient' : `≈ ${Math.round(parseFloat(amountBtc || '0') * 1e8).toLocaleString()} sats`}
        />

        <Box>
          <Typography variant="caption" color="text.secondary" fontWeight={700} display="block" mb={0.5}>
            TRANSACTION SPEED
          </Typography>
          <Box display="flex" gap={1} flexWrap="wrap">
            {FEE_OPTIONS.map(fp => (
              <Chip key={fp.id} label={fp.label} clickable title={fp.desc}
                onClick={() => setFeePriority(fp.id)}
                sx={{
                  background: alpha(feePriority === fp.id ? '#f7931a' : '#fff', feePriority === fp.id ? 0.15 : 0.04),
                  color: feePriority === fp.id ? '#f7931a' : 'text.secondary',
                  border: `1px solid ${alpha(feePriority === fp.id ? '#f7931a' : '#fff', feePriority === fp.id ? 0.4 : 0.08)}`,
                  fontWeight: feePriority === fp.id ? 700 : 400,
                }}
              />
            ))}
          </Box>
          <Typography variant="caption" color="text.disabled" display="block" mt={0.5}>
            {FEE_OPTIONS.find(fp => fp.id === feePriority)?.desc}
          </Typography>
        </Box>

        {error && <Alert severity="error" onClose={() => setError(null)}>{error}</Alert>}

        {txid && (
          <Alert severity="success">
            <Typography variant="body2" fontWeight={700} gutterBottom>Sweep broadcast! 🎉</Typography>
            <Typography variant="body2" sx={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>
              TXID: {txid}
            </Typography>
            <Typography variant="caption" color="text.secondary" display="block" mt={0.5}>
              Confirm on{' '}
              <Box component="a"
                href={`https://mempool.space/tx/${txid}`}
                target="_blank" rel="noopener noreferrer"
                sx={{ color: '#f7931a' }}
              >
                mempool.space ↗
              </Box>
            </Typography>
          </Alert>
        )}

        <Button
          variant="contained"
          disabled={loading || !recipient.trim()}
          onClick={handleClaim}
          startIcon={loading ? <CircularProgress size={18} color="inherit" /> : null}
          sx={{
            background: loading ? undefined : '#f7931a',
            '&:hover': { background: '#e6821a' },
            alignSelf: 'flex-start',
          }}
        >
          {loading ? 'Broadcasting…' : isSweepAll ? '₿ Sweep All UTXOs' : '₿ Send BTC'}
        </Button>
      </Box>
    </Box>
  );
}
