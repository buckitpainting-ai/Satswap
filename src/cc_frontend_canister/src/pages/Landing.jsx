import React, { useState, useEffect, useRef } from 'react';
import {
  Box, Container, Typography, Button, Grid, Skeleton,
  Chip, Paper, useMediaQuery,
} from '@mui/material';
import { alpha, useTheme } from '@mui/material/styles';
import { motion, useScroll, useTransform, AnimatePresence } from 'framer-motion';
import { useNavigate } from 'react-router-dom';
import NFTCard from '../components/NFTCard';
import MascotCommentary from '../components/MascotCommentary';
import WalletModal from '../components/WalletModal';
import { ccService } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';

import bear1 from '../assets/mascots/bear1.jpg';
import bear2 from '../assets/mascots/bear2.jpg';
import bull1 from '../assets/mascots/bull1.jpg';
import bull2 from '../assets/mascots/bull2.jpg';

const MARQUEE_ITEMS = [
  '₿ Ordinals', '₿ Runes', '₿ BRC-20', '₿ BRC-2.0', '₿ Alkanes', '₿ Atomicals', '₿ Stamps',
  '◎ Solana SPL', 'Ξ ERC-721', 'Ξ ERC-1155',
  '⬡ ICRC-7', '⬡ Executable NFTs', '⬡ PolyArt',
];

const CURRENCY_EMOJIS = ['₿', 'Ξ', '◎', '∞', '🟣', '💎'];

function StatCard({ label, value, color = '#00d4ff' }) {
  return (
    <Paper
      sx={{
        px: 3, py: 2, textAlign: 'center',
        background: alpha(color, 0.06),
        border: `1px solid ${alpha(color, 0.2)}`,
        borderRadius: 2,
        minWidth: 140,
      }}
    >
      <Typography variant="h5" fontWeight={800} sx={{ color, fontFamily: '"Space Grotesk", sans-serif' }}>
        {value ?? '—'}
      </Typography>
      <Typography variant="caption" color="text.secondary">
        {label}
      </Typography>
    </Paper>
  );
}

function CelebrationParticle({ x, y, char }) {
  return (
    <motion.div
      initial={{ x, y, opacity: 1, scale: 1 }}
      animate={{
        x: x + (Math.random() - 0.5) * 180,
        y: y - Math.random() * 150,
        opacity: 0,
        scale: 0.5,
      }}
      transition={{ duration: 1.2, ease: 'easeOut' }}
      style={{ position: 'fixed', fontSize: '1.4rem', pointerEvents: 'none', zIndex: 9999 }}
    >
      {char}
    </motion.div>
  );
}

export default function Landing() {
  const theme    = useTheme();
  const navigate = useNavigate();
  const { isConnected } = useWallet();
  const [walletOpen, setWalletOpen]     = useState(false);
  const [stats, setStats]               = useState(null);
  const [trending, setTrending]         = useState([]);
  const [loadingStats, setLoadingStats] = useState(true);
  const [bearActive, setBearActive]     = useState(false);
  const [bullActive, setBullActive]     = useState(false);
  const [particles, setParticles]       = useState([]);
  const heroRef = useRef(null);
  const { scrollY } = useScroll();
  const heroOpacity = useTransform(scrollY, [0, 400], [1, 0.3]);
  const heroY       = useTransform(scrollY, [0, 400], [0, 80]);

  useEffect(() => {
    (async () => {
      try {
        const [s, listings] = await Promise.all([
          ccService.getStats(),
          ccService.getListings(0, 6),
        ]);
        setStats(s);
        setTrending(listings);
      } catch (_) {}
      setLoadingStats(false);
    })();
  }, []);

  const triggerParticles = (e) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const cx = rect.left + rect.width / 2;
    const cy = rect.top  + rect.height / 2;
    const chars = CURRENCY_EMOJIS;
    setParticles(Array.from({ length: 12 }, (_, i) => ({
      id: Date.now() + i,
      x: cx + (Math.random() - 0.5) * 80,
      y: cy,
      char: chars[Math.floor(Math.random() * chars.length)],
    })));
    setTimeout(() => setParticles([]), 1400);
  };

  const bearSrc = bearActive ? bear2 : bear1;
  const bullSrc = bullActive ? bull2 : bull1;

  return (
    <Box sx={{ overflowX: 'hidden' }}>
      {/* ── Hero ── */}
      <motion.div style={{ opacity: heroOpacity, y: heroY }}>
        <Box
          ref={heroRef}
          sx={{
            minHeight: '92vh',
            position: 'relative',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            overflow: 'hidden',
            background: 'linear-gradient(160deg, #050d1a 0%, #071524 50%, #060e20 100%)',
          }}
        >
          {/* Circuit-board SVG bg */}
          <Box
            sx={{
              position: 'absolute', inset: 0,
              backgroundImage: `radial-gradient(circle at 20% 30%, ${alpha('#00d4ff', 0.04)} 0%, transparent 50%),
                               radial-gradient(circle at 80% 70%, ${alpha('#f7931a', 0.04)} 0%, transparent 50%)`,
              pointerEvents: 'none',
            }}
          />

          <Container maxWidth="lg">
            <Box display="flex" alignItems="center" justifyContent="center" gap={{ xs: 2, md: 6 }}>
              {/* Bear */}
              <Box
                sx={{ display: { xs: 'none', md: 'block' }, flex: '0 0 auto' }}
                onMouseEnter={() => setBearActive(true)}
                onMouseLeave={() => setBearActive(false)}
                onClick={triggerParticles}
              >
                <motion.div
                  animate={{ y: [0, -10, 0] }}
                  transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut' }}
                  whileHover={{ scale: 1.08 }}
                  style={{ cursor: 'pointer' }}
                >
                  <Box
                    component="img"
                    src={bearSrc}
                    alt="Bear mascot"
                    sx={{
                      width: 220, height: 220,
                      borderRadius: '50%',
                      objectFit: 'cover',
                      border: '3px solid #f7931a',
                      boxShadow: `0 0 40px ${alpha('#f7931a', 0.35)}, 0 0 80px ${alpha('#f7931a', 0.15)}`,
                      transition: 'src 0.2s',
                    }}
                  />
                </motion.div>
              </Box>

              {/* Center text */}
              <Box textAlign="center" flex={1} maxWidth={560}>
                <motion.div
                  initial={{ opacity: 0, y: 30 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ duration: 0.7 }}
                >
                  <Typography
                    variant="h1"
                    sx={{
                      fontSize: { xs: '2.6rem', md: '4rem', lg: '5rem' },
                      fontFamily: '"Space Grotesk", sans-serif',
                      fontWeight: 800,
                      color: '#00d4ff',
                      textShadow: '0 0 30px rgba(0,212,255,0.5), 0 0 60px rgba(0,212,255,0.2)',
                      lineHeight: 1.1,
                      mb: 1,
                    }}
                  >
                    Canister<br />Creations
                  </Typography>
                  <Typography
                    variant="h5"
                    color="text.secondary"
                    sx={{ fontWeight: 400, mb: 3, fontSize: { xs: '1rem', md: '1.2rem' } }}
                  >
                    Where Bitcoin Bears &amp; Multi-Chain Bulls trade NFTs
                  </Typography>

                  {/* CTA buttons */}
                  <Box display="flex" gap={2} justifyContent="center" flexWrap="wrap">
                    <motion.div whileTap={{ scale: 0.95 }}>
                      <Button
                        variant="contained" color="primary"
                        size="large"
                        onClick={(e) => { triggerParticles(e); setWalletOpen(true); }}
                        sx={{ px: 4, py: 1.5, fontSize: '1rem', borderRadius: 3 }}
                      >
                        Connect Wallet
                      </Button>
                    </motion.div>
                    <motion.div whileTap={{ scale: 0.95 }}>
                      <Button
                        variant="outlined" color="primary"
                        size="large"
                        onClick={() => navigate('/drops')}
                        sx={{
                          px: 4, py: 1.5, fontSize: '1rem', borderRadius: 3,
                          animation: 'pulse 2s infinite',
                          '@keyframes pulse': {
                            '0%,100%': { borderColor: alpha('#00d4ff', 0.5) },
                            '50%':     { borderColor: '#00d4ff', boxShadow: `0 0 12px ${alpha('#00d4ff', 0.3)}` },
                          },
                        }}
                      >
                        Browse Drops
                      </Button>
                    </motion.div>
                    <motion.div whileTap={{ scale: 0.95 }}>
                      <Button
                        variant="contained" color="secondary"
                        size="large"
                        onClick={() => navigate('/create')}
                        sx={{ px: 4, py: 1.5, fontSize: '1rem', borderRadius: 3 }}
                      >
                        Mint Now
                      </Button>
                    </motion.div>
                  </Box>
                </motion.div>
              </Box>

              {/* Bull */}
              <Box
                sx={{ display: { xs: 'none', md: 'block' }, flex: '0 0 auto' }}
                onMouseEnter={() => setBullActive(true)}
                onMouseLeave={() => setBullActive(false)}
                onClick={triggerParticles}
              >
                <motion.div
                  animate={{ y: [0, -10, 0] }}
                  transition={{ duration: 4, repeat: Infinity, ease: 'easeInOut', delay: 2 }}
                  whileHover={{ scale: 1.08 }}
                  style={{ cursor: 'pointer' }}
                >
                  <Box
                    component="img"
                    src={bullSrc}
                    alt="Bull mascot"
                    sx={{
                      width: 220, height: 220,
                      borderRadius: '50%',
                      objectFit: 'cover',
                      border: '3px solid #00d4ff',
                      boxShadow: `0 0 40px ${alpha('#00d4ff', 0.35)}, 0 0 80px ${alpha('#00d4ff', 0.15)}`,
                    }}
                  />
                </motion.div>
              </Box>
            </Box>
          </Container>
        </Box>
      </motion.div>

      {/* Standards marquee */}
      <Box
        sx={{
          background: '#060e1c',
          borderTop: '1px solid #1a2847',
          borderBottom: '1px solid #1a2847',
          overflow: 'hidden',
          py: 1.5,
        }}
      >
        <motion.div
          animate={{ x: [0, -2000] }}
          transition={{ duration: 30, repeat: Infinity, ease: 'linear' }}
          style={{ display: 'flex', gap: 32, whiteSpace: 'nowrap' }}
        >
          {[...MARQUEE_ITEMS, ...MARQUEE_ITEMS, ...MARQUEE_ITEMS].map((item, i) => (
            <Typography key={i} variant="body2" sx={{ color: 'text.secondary', flexShrink: 0 }}>
              {item}
              <Box component="span" sx={{ mx: 3, color: '#1a2847' }}>•</Box>
            </Typography>
          ))}
        </motion.div>
      </Box>

      {/* Stats strip */}
      <Container maxWidth="lg" sx={{ py: 5 }}>
        <Box display="flex" gap={2} flexWrap="wrap" justifyContent="center">
          {loadingStats ? (
            Array.from({ length: 4 }).map((_, i) => (
              <Skeleton key={i} variant="rectangular" width={140} height={72} sx={{ borderRadius: 2 }} />
            ))
          ) : (
            <>
              <StatCard label="Total Minted"     value={stats?.totalNFTs?.toLocaleString() ?? '—'} color="#00d4ff" />
              <StatCard label="Active Listings"  value={stats?.activeListings?.toLocaleString() ?? '—'} color="#f7931a" />
              <StatCard label="Total Creators"   value={stats?.totalCreators?.toLocaleString() ?? '—'} color="#9945ff" />
              <StatCard label="Total Volume"     value={stats ? ccService.formatPrice(stats.totalVolume) + ' ICP' : '—'} color="#627eea" />
            </>
          )}
        </Box>
      </Container>

      {/* Trending */}
      <Container maxWidth="lg" sx={{ pb: 8 }}>
        <Box mb={3} display="flex" alignItems="center" justifyContent="space-between" flexWrap="wrap" gap={1}>
          <Typography variant="h4" fontWeight={700}>
            🔥 Trending Now
          </Typography>
          <MascotCommentary animal="bear" context="browse" />
        </Box>

        {trending.length === 0 && !loadingStats ? (
          <Box py={6} textAlign="center">
            <MascotCommentary animal="bull" context="empty" sx={{ justifyContent: 'center' }} />
          </Box>
        ) : (
          <Grid container spacing={2}>
            {(loadingStats ? Array.from({ length: 6 }) : trending).map((listing, i) => (
              <Grid item xs={12} sm={6} md={4} key={listing?.id ?? i}>
                {loadingStats ? (
                  <Skeleton variant="rectangular" height={320} sx={{ borderRadius: 3 }} />
                ) : (
                  <NFTCard listing={listing} />
                )}
              </Grid>
            ))}
          </Grid>
        )}

        <Box textAlign="center" mt={4}>
          <Button
            variant="outlined" color="primary" size="large"
            onClick={() => navigate('/explore')}
            sx={{ px: 6, borderRadius: 3 }}
          >
            Explore All NFTs →
          </Button>
        </Box>
      </Container>

      {/* Floating particles */}
      <AnimatePresence>
        {particles.map(p => (
          <CelebrationParticle key={p.id} x={p.x} y={p.y} char={p.char} />
        ))}
      </AnimatePresence>

      <WalletModal open={walletOpen} onClose={() => setWalletOpen(false)} />
    </Box>
  );
}
