import React from 'react';
import {
  Dialog, DialogTitle, DialogContent, IconButton,
  Box, Button, Typography, Divider, CircularProgress, Alert,
} from '@mui/material';
import CloseIcon from '@mui/icons-material/Close';
import AccountBalanceWalletIcon from '@mui/icons-material/AccountBalanceWallet';
import CheckCircleIcon from '@mui/icons-material/CheckCircle';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import { useNavigate } from 'react-router-dom';
import { useWallet } from '../hooks/useWallet';

const ICP_WALLETS = [
  { id: 'ii',   name: 'Internet Identity', description: 'Anonymous ICP native login',         color: '#00d4ff', icon: '🔒', chain: 'ICP'     },
  { id: 'plug', name: 'Plug Wallet',        description: 'ICP wallet with dapp connections',   color: '#ff7f50', icon: '🔌', chain: 'ICP'     },
];

const EXT_WALLETS = [
  { id: 'metamask', name: 'MetaMask',  description: 'Ethereum ERC-20 tokens',              color: '#f6851b', icon: '🦊', chain: 'Ethereum' },
  { id: 'phantom',  name: 'Phantom',   description: 'Solana SPL & multi-chain',             color: '#9945ff', icon: '👻', chain: 'Solana'   },
  { id: 'xverse',   name: 'Xverse',    description: 'Bitcoin Ordinals, Runes & BRC-20',     color: '#f7931a', icon: '₿',  chain: 'Bitcoin'  },
];

function WalletButton({ w, active, onConnect, onDisconnect, connecting }) {
  return (
    <motion.div
      initial={{ opacity: 0, x: -10 }}
      animate={{ opacity: 1, x: 0 }}
    >
      <Button
        variant="outlined"
        fullWidth
        disabled={connecting && !active}
        onClick={active ? onDisconnect : onConnect}
        sx={{
          justifyContent: 'flex-start',
          gap: 2, py: 1.5, px: 2,
          borderColor: active ? w.color : alpha(w.color, 0.3),
          color: 'text.primary',
          background: active ? alpha(w.color, 0.1) : alpha(w.color, 0.04),
          '&:hover': { borderColor: w.color, background: alpha(w.color, 0.1) },
        }}
      >
        <Box sx={{ width: 38, height: 38, borderRadius: '50%', background: alpha(w.color, 0.15), display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: '1.3rem', flexShrink: 0 }}>
          {w.icon}
        </Box>
        <Box textAlign="left" flex={1}>
          <Typography variant="body2" fontWeight={700}>{w.name}</Typography>
          <Typography variant="caption" color="text.secondary">{w.description}</Typography>
        </Box>
        {active
          ? <CheckCircleIcon sx={{ color: w.color, fontSize: 18 }} />
          : <Typography variant="caption" sx={{ color: w.color, fontWeight: 700, fontSize: '0.65rem' }}>{w.chain}</Typography>
        }
        {connecting && !active && <CircularProgress size={16} sx={{ color: w.color }} />}
      </Button>
    </motion.div>
  );
}

export default function WalletModal({ open, onClose }) {
  const { connect, connecting, error, isConnected, walletType, disconnect,
          displayPrincipal, ethWallet, solAddress, btcAddress,
          connectMetaMask, disconnectEthWallet } = useWallet();
  const navigate = useNavigate();

  const handleICPConnect = async (id) => {
    await connect(id);
  };

  const handleExtConnect = async (id) => {
    if (id === 'metamask') { await connectMetaMask(); return; }
    await connect(id);
  };

  const handleExtDisconnect = (id) => {
    if (id === 'metamask') { disconnectEthWallet(); return; }
    // Phantom / Xverse: only disconnect if that's the active IC wallet
    if (walletType === id) disconnect();
  };

  const isExtActive = (id) => {
    if (id === 'metamask') return !!ethWallet;
    if (id === 'phantom')  return !!(walletType === 'phantom' || solAddress);
    if (id === 'xverse')   return !!(walletType === 'xverse'  || btcAddress);
    return false;
  };

  return (
    <Dialog
      open={open}
      onClose={onClose}
      maxWidth="xs"
      fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847', borderRadius: 3 } }}
    >
      <DialogTitle sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <Typography variant="h6" fontWeight={700}>
          {isConnected ? 'Wallet Connected' : 'Connect Wallet'}
        </Typography>
        <IconButton size="small" onClick={onClose} sx={{ color: 'text.secondary' }}>
          <CloseIcon fontSize="small" />
        </IconButton>
      </DialogTitle>

      <DialogContent>
        {error && (
          <Alert severity="error" sx={{ mb: 2, fontSize: '0.8rem' }}>{error}</Alert>
        )}

        {/* ICP Wallet section — required for app access */}
        <Typography variant="overline" color="text.secondary" sx={{ px: 0.5 }}>
          ICP Wallet
        </Typography>
        {isConnected ? (
          <Box sx={{ background: alpha('#00d4ff', 0.06), border: '1px solid #1a2847', borderRadius: 2, p: 2, mb: 2, mt: 0.5 }}>
            <Typography variant="body2" color="text.secondary" gutterBottom>
              Connected via {[...ICP_WALLETS].find(w => w.id === walletType)?.name ?? walletType}
            </Typography>
            <Typography variant="body1" fontWeight={700} sx={{ wordBreak: 'break-all', fontFamily: 'monospace', mb: 1.5 }}>
              {displayPrincipal}
            </Typography>
            <Button variant="contained" color="primary" fullWidth startIcon={<AccountBalanceWalletIcon />} sx={{ mb: 1 }} onClick={() => { onClose(); navigate('/wallet'); }}>
              View Wallet
            </Button>
            <Button variant="outlined" color="error" fullWidth onClick={() => { disconnect(); onClose(); }}>
              Disconnect
            </Button>
          </Box>
        ) : (
          <Box display="flex" flexDirection="column" gap={1} sx={{ mt: 0.5, mb: 2 }}>
            {ICP_WALLETS.map(w => (
              <WalletButton key={w.id} w={w} active={false} connecting={connecting}
                onConnect={() => handleICPConnect(w.id)} onDisconnect={() => {}} />
            ))}
          </Box>
        )}

        <Divider sx={{ my: 1 }} />

        {/* External wallets — optional, independent of IC wallet */}
        <Typography variant="overline" color="text.secondary" sx={{ px: 0.5 }}>
          External Wallets <Typography component="span" variant="caption" color="text.secondary">(Optional)</Typography>
        </Typography>
        <Box display="flex" flexDirection="column" gap={1} sx={{ mt: 0.5 }}>
          {EXT_WALLETS.map(w => (
            <WalletButton key={w.id} w={w} active={isExtActive(w.id)} connecting={connecting}
              onConnect={() => handleExtConnect(w.id)}
              onDisconnect={() => handleExtDisconnect(w.id)} />
          ))}
        </Box>

        <Divider sx={{ my: 1 }} />
        <Typography variant="caption" color="text.secondary" display="block" textAlign="center">
          Non-custodial — we never hold your keys.
        </Typography>
      </DialogContent>
    </Dialog>
  );
}

