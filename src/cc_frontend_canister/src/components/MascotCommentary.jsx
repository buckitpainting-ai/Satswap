import React, { useState } from 'react';
import { Box, Typography } from '@mui/material';
import { motion, AnimatePresence } from 'framer-motion';
import { alpha } from '@mui/material/styles';

// Import mascot images — Vite handles the ?url import
import bear1 from '../assets/mascots/bear1.jpg';
import bear2 from '../assets/mascots/bear2.jpg';
import bear3 from '../assets/mascots/bear3.jpg';
import bull1 from '../assets/mascots/bull1.jpg';
import bull2 from '../assets/mascots/bull2.jpg';
import bull3 from '../assets/mascots/bull3.jpg';

const QUIPS = {
  bear: {
    browse:  ["These Ordinals are hittin' different 🍺", "Sip slow, ape carefully 🐻", "Always DYOR before you FOMO 🍻"],
    buy:     ["You bought that? Based move 💪", "Cheers to on-chain ownership 🍺", "Bitcoin bear approves 🐾"],
    empty:   ["Nothing here… go create something! 🐻", "The keg is empty. Mint some NFTs! 🍺"],
    loading: ["Pouring from the canister... 🍺", "Fetching from the blockchain… 🐻"],
    bitcoin: ["Ordinals on Bitcoin? That's my jam 🍺", "BRC-20 season is BACK 🐾", "Maxis don't know what they're missing"],
  },
  bull: {
    browse:  ["ICP speed + permanence? LFG 💪", "Multi-chain alpha leaking... 🐂", "Every chain's got gems fren"],
    buy:     ["BULLISH on that pick 🐂", "To the moon and back — onchain forever 🚀", "Canister power, no gas fees 💪"],
    empty:   ["No listings yet… be first! 🐂", "The floor is yours to set 🤙"],
    loading: ["Charging up the bull run... 🐂", "Syncing cross-chain... 💪"],
    icp:     ["ICRC-7 gang 💪", "Executable NFTs are the future 🐂", "No gas fees, maximum vibe"],
  },
};

function pickQuip(animal, context) {
  const pool = QUIPS[animal]?.[context] ?? QUIPS[animal]?.browse ?? ["Let's go!"];
  return pool[Math.floor(Date.now() / 8000) % pool.length];
}

/**
 * @param {'bear'|'bull'} animal - which mascot to show
 * @param {'browse'|'buy'|'empty'|'loading'|'bitcoin'|'icp'} context
 * @param {string} [override] - custom quip text
 * @param {'left'|'right'} [direction] - speech bubble direction
 */
export default function MascotCommentary({ animal = 'bear', context = 'browse', override, direction = 'right', sx = {} }) {
  const [isAnimating, setIsAnimating] = useState(false);

  const images = animal === 'bear'
    ? { idle: bear1, active: bear2, sad: bear3 }
    : { idle: bull1, active: bull2, sad: bull3 };

  const imgSrc = context === 'empty' || context === 'loading' ? images.idle : images.idle;
  const quip   = override ?? pickQuip(animal, context);
  const isLeft = direction === 'left';

  return (
    <Box
      display="flex"
      alignItems="center"
      gap={1.5}
      flexDirection={isLeft ? 'row-reverse' : 'row'}
      sx={{ py: 1.5, ...sx }}
    >
      {/* Mascot avatar */}
      <motion.div
        animate={{ y: [0, -4, 0] }}
        transition={{ duration: 3, repeat: Infinity, ease: 'easeInOut' }}
        style={{ flexShrink: 0 }}
      >
        <Box
          component="img"
          src={imgSrc}
          alt={animal}
          sx={{
            width: 64, height: 64,
            borderRadius: '50%',
            objectFit: 'cover',
            border: `2px solid ${animal === 'bear' ? '#f7931a' : '#00d4ff'}`,
            boxShadow: `0 0 12px ${alpha(animal === 'bear' ? '#f7931a' : '#00d4ff', 0.4)}`,
            cursor: 'pointer',
          }}
          onClick={() => setIsAnimating(v => !v)}
        />
      </motion.div>

      {/* Speech bubble */}
      <AnimatePresence mode="wait">
        <motion.div
          key={quip}
          initial={{ opacity: 0, x: isLeft ? 10 : -10, scale: 0.95 }}
          animate={{ opacity: 1, x: 0, scale: 1 }}
          exit={{ opacity: 0, scale: 0.95 }}
          transition={{ duration: 0.3 }}
        >
          <Box
            sx={{
              background: alpha(animal === 'bear' ? '#f7931a' : '#00d4ff', 0.08),
              border: `1px solid ${alpha(animal === 'bear' ? '#f7931a' : '#00d4ff', 0.3)}`,
              borderRadius: 3,
              px: 2, py: 1,
              position: 'relative',
              maxWidth: 280,
              '&::before': {
                content: '""',
                position: 'absolute',
                top: '50%',
                [isLeft ? 'right' : 'left']: -7,
                transform: 'translateY(-50%)',
                border: '6px solid transparent',
                [isLeft ? 'borderLeftColor' : 'borderRightColor']: alpha(animal === 'bear' ? '#f7931a' : '#00d4ff', 0.3),
              },
            }}
          >
            <Typography variant="body2" sx={{ color: 'text.primary', fontStyle: 'italic', lineHeight: 1.4 }}>
              {quip}
            </Typography>
          </Box>
        </motion.div>
      </AnimatePresence>
    </Box>
  );
}
