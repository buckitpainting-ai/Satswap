import React from 'react';
import { Container, Box, Typography, Button } from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import { useNavigate } from 'react-router-dom';
import bear3 from '../assets/mascots/bear3.jpg';
import bull3 from '../assets/mascots/bull3.jpg';

export default function NotFound() {
  const navigate = useNavigate();

  const float = {
    animate: { y: [0, -12, 0], rotate: [0, -4, 4, 0] },
    transition: { duration: 3.5, repeat: Infinity, ease: 'easeInOut' },
  };

  return (
    <Container maxWidth="md">
      <Box
        sx={{
          minHeight: '80vh',
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
          justifyContent: 'center',
          textAlign: 'center',
          gap: 4,
          py: 8,
        }}
      >
        {/* Mascots */}
        <Box sx={{ display: 'flex', gap: 4, alignItems: 'flex-end' }}>
          <motion.div {...float} style={{ transformOrigin: 'bottom center' }}>
            <Box
              component="img"
              src={bear3}
              alt="Lost bear"
              sx={{
                width: 160,
                height: 160,
                borderRadius: '50%',
                border: '3px solid',
                borderColor: 'secondary.main',
                boxShadow: (t) => `0 0 24px ${alpha(t.palette.secondary.main, 0.5)}`,
                filter: 'sepia(0.2)',
              }}
            />
          </motion.div>

          {/* Shrug emoji between them */}
          <motion.div
            animate={{ scale: [1, 1.2, 1], rotate: [0, -10, 10, 0] }}
            transition={{ duration: 2, repeat: Infinity }}
          >
            <Typography sx={{ fontSize: 48 }}>🤷</Typography>
          </motion.div>

          <motion.div
            animate={{ y: [0, -12, 0], rotate: [0, 4, -4, 0] }}
            transition={{ duration: 3.5, repeat: Infinity, ease: 'easeInOut', delay: 0.7 }}
            style={{ transformOrigin: 'bottom center' }}
          >
            <Box
              component="img"
              src={bull3}
              alt="Lost bull"
              sx={{
                width: 160,
                height: 160,
                borderRadius: '50%',
                border: '3px solid',
                borderColor: 'primary.main',
                boxShadow: (t) => `0 0 24px ${alpha(t.palette.primary.main, 0.5)}`,
                filter: 'sepia(0.2)',
              }}
            />
          </motion.div>
        </Box>

        {/* Speech bubbles */}
        <Box sx={{ display: 'flex', gap: 3 }}>
          <Box
            sx={{
              bgcolor: (t) => alpha(t.palette.secondary.main, 0.12),
              border: '1px solid',
              borderColor: 'secondary.main',
              borderRadius: 3,
              px: 2,
              py: 1,
            }}
          >
            <Typography variant="body2" sx={{ color: 'secondary.main' }}>
              "Which chain is this even?"
            </Typography>
          </Box>
          <Box
            sx={{
              bgcolor: (t) => alpha(t.palette.primary.main, 0.12),
              border: '1px solid',
              borderColor: 'primary.main',
              borderRadius: 3,
              px: 2,
              py: 1,
            }}
          >
            <Typography variant="body2" sx={{ color: 'primary.main' }}>
              "Wrong canister, bro!"
            </Typography>
          </Box>
        </Box>

        {/* Error text */}
        <Box>
          <Typography
            variant="h1"
            sx={{
              fontSize: { xs: '6rem', md: '10rem' },
              fontWeight: 900,
              background: 'linear-gradient(135deg, #00d4ff 0%, #f7931a 100%)',
              WebkitBackgroundClip: 'text',
              WebkitTextFillColor: 'transparent',
              lineHeight: 1,
              mb: 1,
            }}
          >
            404
          </Typography>
          <Typography variant="h4" sx={{ fontWeight: 700, mb: 1 }}>
            Navigated to the Wrong Chain
          </Typography>
          <Typography variant="body1" sx={{ color: 'text.secondary', maxWidth: 420, mx: 'auto' }}>
            This canister doesn't exist — or at least not on this route. The bear and bull are
            asking for directions. Let's get you back to ICP.
          </Typography>
        </Box>

        {/* CTA */}
        <Button
          component={motion.button}
          whileHover={{ scale: 1.05 }}
          whileTap={{ scale: 0.97 }}
          variant="contained"
          size="large"
          onClick={() => navigate('/')}
          sx={{
            background: 'linear-gradient(135deg, #00d4ff, #0099bb)',
            color: '#050d1a',
            fontWeight: 800,
            px: 5,
            py: 1.5,
            borderRadius: 3,
            fontSize: '1.1rem',
            boxShadow: '0 0 20px rgba(0, 212, 255, 0.4)',
          }}
        >
          Take Me Back to ICP
        </Button>
      </Box>
    </Container>
  );
}
