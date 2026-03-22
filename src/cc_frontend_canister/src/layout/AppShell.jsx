import React, { useState } from 'react';
import {
  AppBar, Toolbar, Box, Button, Typography, IconButton,
  Drawer, List, ListItemButton, ListItemText, ListSubheader,
  Chip, useMediaQuery, alpha, Tooltip, Fab,
} from '@mui/material';
import MenuIcon            from '@mui/icons-material/Menu';
import CloseIcon           from '@mui/icons-material/Close';
import AccountBalanceWalletIcon from '@mui/icons-material/AccountBalanceWallet';
import CurrencyBitcoinIcon from '@mui/icons-material/CurrencyBitcoin';
import { useTheme }   from '@mui/material/styles';
import { Link, useLocation } from 'react-router-dom';
import { motion }     from 'framer-motion';
import WalletModal    from '../components/WalletModal';
import BtcTicker     from '../components/BtcTicker';
import { useWallet }  from '../hooks/useWallet';

// NFT Marketplace navigation group
const NAV_MARKET = [
  { label: 'Explore',     path: '/explore'     },
  { label: 'Drops',       path: '/drops'       },
  { label: 'Collections', path: '/collections' },
  { label: 'My NFTs',     path: '/my-nfts'     },
  { label: 'Create',      path: '/create'      },
];

// Bitcoin Layer navigation group
const NAV_BTC_LAYER = [
  { label: 'SAT•SWAP',        path: '/wallet'        },
  { label: 'Inscribe',         path: '/inscribe'      },
  { label: 'Fair Launch',      path: '/fairlaunch'    },
  { label: 'Lerner Protocol',  path: '/archaeology'   },
  { label: 'Fractionalize',    path: '/fractionalize' },
];

function CreationBalance({ balance }) {
  if (balance === null || balance === undefined) return null;
  const display = balance >= 1e12
    ? `${(balance / 1e12).toFixed(1)}T`
    : balance >= 1e6
    ? `${(balance / 1e6).toFixed(1)}M`
    : balance.toLocaleString();
  return (
    <Chip
      label={`${display} $CREATION`}
      size="small"
      sx={{
        background: alpha('#00d4ff', 0.1),
        color: '#00d4ff',
        border: `1px solid ${alpha('#00d4ff', 0.25)}`,
        fontWeight: 700,
        fontSize: '0.7rem',
      }}
    />
  );
}

export default function AppShell({ children }) {
  const theme              = useTheme();
  const isMobile           = useMediaQuery(theme.breakpoints.down('md'));
  const { pathname }       = useLocation();
  const [drawerOpen, setDrawerOpen]   = useState(false);
  const [walletOpen, setWalletOpen]   = useState(false);
  const { isConnected, displayPrincipal, creationBalance, walletType } = useWallet();

  const walletIcon = walletType === 'xverse' ? '₿' : walletType === 'phantom' ? '👻' : walletType === 'plug' ? '🔌' : '🔒';

  return (
    <Box sx={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', bgcolor: 'background.default' }}>
      {/* ── Header ── */}
      <AppBar
        position="sticky"
        elevation={0}
        sx={{
          background: alpha('#050d1a', 0.92),
          backdropFilter: 'blur(12px)',
          borderBottom: `1px solid #1a2847`,
          zIndex: theme.zIndex.appBar,
        }}
      >
        <Toolbar sx={{ minHeight: 64, gap: 2 }}>
          {/* Logo */}
          <Box
            component={Link}
            to="/"
            sx={{
              display: 'flex', alignItems: 'center', gap: 1,
              textDecoration: 'none', flexShrink: 0,
            }}
          >
            <motion.div
              animate={{ rotate: [0, 5, -5, 0] }}
              transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
            >
              <Typography sx={{ fontSize: '1.5rem', lineHeight: 1 }}>🍺</Typography>
            </motion.div>
            <Typography
              variant="h6"
              sx={{
                fontFamily: '"Space Grotesk", sans-serif',
                fontWeight: 800,
                color: '#00d4ff',
                textShadow: '0 0 16px rgba(0,212,255,0.5)',
                display: { xs: 'none', sm: 'block' },
              }}
            >
              Canister Creations
            </Typography>
          </Box>

          {/* Nav links — desktop: NFT Marketplace | ₿ Bitcoin Layer */}
          {!isMobile && (
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.25, flex: 1, justifyContent: 'center' }}>
              {NAV_MARKET.map(n => {
                const active = pathname.startsWith(n.path);
                return (
                  <Button key={n.path} component={Link} to={n.path} size="small"
                    sx={{
                      color: active ? '#00d4ff' : 'text.secondary',
                      fontWeight: active ? 700 : 400,
                      position: 'relative', px: 1.5,
                      '&::after': active ? {
                        content: '""', position: 'absolute',
                        bottom: 0, left: 8, right: 8, height: 2,
                        background: '#00d4ff', borderRadius: 1,
                        boxShadow: '0 0 8px #00d4ff',
                      } : {},
                      '&:hover': { color: '#00d4ff', background: alpha('#00d4ff', 0.06) },
                    }}
                  >{n.label}</Button>
                );
              })}

              {/* ₿ Bitcoin Layer divider badge */}
              <Chip
                label="₿"
                size="small"
                sx={{
                  mx: 0.5, height: 20, fontSize: '0.7rem', fontWeight: 900,
                  background: alpha('#f7931a', 0.12),
                  color: '#f7931a',
                  border: `1px solid ${alpha('#f7931a', 0.3)}`,
                  pointerEvents: 'none',
                }}
              />

              {NAV_BTC_LAYER.map(n => {
                const active = pathname === n.path || (n.path !== '/wallet' && pathname.startsWith(n.path));
                return (
                  <Button key={n.path} component={Link} to={n.path} size="small"
                    sx={{
                      color: active ? '#f7931a' : 'text.secondary',
                      fontWeight: active ? 700 : 400,
                      position: 'relative', px: 1.5,
                      '&::after': active ? {
                        content: '""', position: 'absolute',
                        bottom: 0, left: 8, right: 8, height: 2,
                        background: 'linear-gradient(90deg,#f7931a,#ffcd3c)',
                        borderRadius: 1,
                        boxShadow: '0 0 8px rgba(247,147,26,0.7)',
                      } : {},
                      '&:hover': { color: '#f7931a', background: alpha('#f7931a', 0.06) },
                    }}
                  >{n.label}</Button>
                );
              })}
            </Box>
          )}

          <Box sx={{ flex: isMobile ? 1 : 0 }} />

          {/* $CREATION balance */}
          {!isMobile && <CreationBalance balance={creationBalance} />}

          {/* Wallet link (when connected) */}
          {isConnected && !isMobile && (
            <Tooltip title="My Wallet — token balances &amp; send">
              <IconButton
                component={Link}
                to="/wallet"
                size="small"
                sx={{ color: alpha('#00d4ff', 0.7), '&:hover': { color: '#00d4ff' } }}
              >
                <AccountBalanceWalletIcon sx={{ fontSize: 20 }} />
              </IconButton>
            </Tooltip>
          )}

          {/* Live BTC price ticker */}
          {!isMobile && <BtcTicker />}

          {/* Wallet pill */}
          <Button
            variant={isConnected ? 'outlined' : 'contained'}
            color="primary"
            size="small"
            onClick={() => setWalletOpen(true)}
            sx={{
              fontSize: '0.78rem',
              whiteSpace: 'nowrap',
              ...(isConnected ? {
                borderColor: alpha('#00d4ff', 0.4),
                color: '#00d4ff',
              } : {}),
            }}
          >
            {isConnected
              ? `${walletIcon} ${displayPrincipal}`
              : 'Connect Wallet'}
          </Button>

          {/* Mobile hamburger */}
          {isMobile && (
            <IconButton onClick={() => setDrawerOpen(true)} sx={{ color: 'text.secondary' }}>
              <MenuIcon />
            </IconButton>
          )}
        </Toolbar>
      </AppBar>

      {/* Mobile drawer */}
      <Drawer
        anchor="right"
        open={drawerOpen}
        onClose={() => setDrawerOpen(false)}
        PaperProps={{ sx: { background: '#0a1628', width: 240, borderLeft: '1px solid #1a2847' } }}
      >
        <Box sx={{ display: 'flex', justifyContent: 'flex-end', p: 1 }}>
          <IconButton onClick={() => setDrawerOpen(false)} sx={{ color: 'text.secondary' }}>
            <CloseIcon />
          </IconButton>
        </Box>
        {isConnected && (
          <Box px={2} pb={2}>
            <CreationBalance balance={creationBalance} />
          </Box>
        )}
        <List>
          {/* NFT Marketplace group */}
          {NAV_MARKET.map(n => (
            <ListItemButton
              key={n.path}
              component={Link}
              to={n.path}
              selected={pathname.startsWith(n.path)}
              onClick={() => setDrawerOpen(false)}
              sx={{ '&.Mui-selected': { background: alpha('#00d4ff', 0.1), color: '#00d4ff' } }}
            >
              <ListItemText primary={n.label} />
            </ListItemButton>
          ))}

          {/* ₿ Bitcoin Layer group */}
          <ListSubheader
            sx={{
              background: 'transparent',
              color: '#f7931a',
              fontWeight: 900,
              fontSize: '0.65rem',
              letterSpacing: '0.12em',
              lineHeight: '2.2',
              borderTop: `1px solid ${alpha('#f7931a', 0.2)}`,
              mt: 0.5,
            }}
          >
            ₿ BITCOIN LAYER
          </ListSubheader>

          {NAV_BTC_LAYER.map(n => (
            <ListItemButton
              key={n.path}
              component={Link}
              to={n.path}
              selected={pathname === n.path || (n.path !== '/wallet' && pathname.startsWith(n.path))}
              onClick={() => setDrawerOpen(false)}
              sx={{ '&.Mui-selected': { background: alpha('#f7931a', 0.12), color: '#f7931a' } }}
            >
              <ListItemText primary={n.label} />
            </ListItemButton>
          ))}
        </List>
      </Drawer>

      {/* Wallet modal */}
      <WalletModal open={walletOpen} onClose={() => setWalletOpen(false)} />

      {/* ₿ Bitcoin Layer quick-access strip — shown on all pages except landing + wallet */}
      {pathname !== '/' && pathname !== '/wallet' && (
        <Box
          sx={{
            display: 'flex', alignItems: 'center', flexWrap: 'wrap', gap: { xs: 0.5, md: 1.5 },
            px: { xs: 2, md: 4 }, py: 0.8,
            background: `linear-gradient(90deg, ${alpha('#f7931a', 0.1)} 0%, transparent 80%)`,
            borderBottom: `1px solid ${alpha('#f7931a', 0.18)}`,
          }}
        >
          <Typography
            variant="caption"
            sx={{ color: '#f7931a', fontWeight: 900, letterSpacing: '0.1em', flexShrink: 0, fontSize: '0.65rem' }}
          >
            ₿ BITCOIN LAYER
          </Typography>
          {[
            { label: 'SAT•SWAP ⚡', path: '/wallet'        },
            { label: 'Inscribe',    path: '/inscribe'      },
            { label: 'Fair Launch', path: '/fairlaunch'    },
            { label: 'Fractionalize', path: '/fractionalize' },
          ].map(({ label, path }) => (
            <Button
              key={path}
              component={Link}
              to={path}
              size="small"
              sx={{
                fontSize: '0.68rem', px: 1, py: 0.2, minWidth: 0, borderRadius: 1,
                color: (pathname === path || (path !== '/wallet' && pathname.startsWith(path)))
                  ? '#f7931a' : alpha('#f7931a', 0.55),
                fontWeight: (pathname === path || (path !== '/wallet' && pathname.startsWith(path))) ? 800 : 400,
                '&:hover': { color: '#f7931a', background: alpha('#f7931a', 0.08) },
              }}
            >
              {label}
            </Button>
          ))}
        </Box>
      )}

      {/* Page content */}
      <Box component="main" sx={{ flex: 1 }}>
        {children}
      </Box>

      {/* SAT•SWAP pulsing FAB — visible on all pages except landing and wallet */}
      {pathname !== '/' && pathname !== '/wallet' && (
        <Tooltip title="Swap ICP, Bitcoin Runes, BRC-20s & SPL tokens instantly via SAT•SWAP" placement="left">
          <motion.div
            initial={{ scale: 0, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            transition={{ type: 'spring', stiffness: 260, damping: 20, delay: 0.5 }}
            style={{ position: 'fixed', bottom: 24, right: 24, zIndex: 1300 }}
          >
            <Fab
              variant="extended"
              component={Link}
              to="/wallet"
              sx={{
                background: 'linear-gradient(135deg, #f7931a 0%, #ffcd3c 100%)',
                color: '#000',
                fontWeight: 900,
                fontSize: '0.82rem',
                letterSpacing: '0.05em',
                gap: 0.75,
                '@keyframes satswap-pulse': {
                  '0%, 100%': { boxShadow: '0 4px 20px rgba(247,147,26,0.45)' },
                  '50%':      { boxShadow: '0 4px 32px rgba(247,147,26,0.9), 0 0 0 8px rgba(247,147,26,0.1)' },
                },
                animation: 'satswap-pulse 2.4s ease-in-out infinite',
                '&:hover': {
                  background: 'linear-gradient(135deg, #ffcd3c 0%, #f7931a 100%)',
                  color: '#000',
                },
              }}
            >
              <CurrencyBitcoinIcon sx={{ fontSize: '1.1rem' }} />
              SAT•SWAP
            </Fab>
          </motion.div>
        </Tooltip>
      )}

      {/* Footer */}
      <Box
        component="footer"
        sx={{
          borderTop: '1px solid #1a2847',
          py: 3, px: 4,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: 1,
          background: '#060e1c',
        }}
      >
        <Typography variant="caption" color="text.secondary">
          🍺 Canister Creations — Powered by the{' '}
          <Box component="span" sx={{ color: '#00d4ff' }}>Internet Computer</Box>
        </Typography>
        <Box display="flex" gap={2}>
          {['Marketplace', 'Docs', 'GitHub'].map(l => (
            <Typography key={l} variant="caption" sx={{ color: 'text.secondary', cursor: 'pointer', '&:hover': { color: '#00d4ff' } }}>
              {l}
            </Typography>
          ))}
        </Box>
      </Box>
    </Box>
  );
}
