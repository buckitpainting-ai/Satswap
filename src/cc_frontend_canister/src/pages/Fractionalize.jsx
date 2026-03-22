import React, { useState } from 'react';
import {
  Container, Box, Typography, Paper, Button, Grid,
  Step, Stepper, StepLabel, Chip, Alert, Divider,
} from '@mui/material';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import MascotCommentary from '../components/MascotCommentary';
import bear3 from '../assets/mascots/bear3.jpg';
import bull3 from '../assets/mascots/bull3.jpg';

const STEPS = ['Select NFT', 'Choose Fractions', 'Review'];

const CREATION_CANISTER_ID = '5bxoa-mqaaa-aaaan-q46oq-cai';

const NFT_STANDARDS = ['ICRC7', 'Ordinal', 'Rune', 'Atomical', 'SolanaSPL', 'ERC721', 'ERC1155', 'Executable'];

export default function Fractionalize() {
  const [activeStep, setStep] = useState(0);
  const [selectedStd, setStd] = useState(null);

  return (
    <Container maxWidth="md" sx={{ py: 4 }}>
      <Typography variant="h4" fontWeight={800} gutterBottom>
        ✂️ Fractionalize NFT
      </Typography>
      <Typography variant="body2" color="text.secondary" mb={4}>
        Split ownership of any NFT across multiple wallets using the CREATION token.
      </Typography>

      {/* Coming soon banner */}
      <motion.div
        initial={{ opacity: 0, y: -12 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6 }}
      >
        <Paper
          sx={{
            p: 3, mb: 4,
            background: `linear-gradient(135deg, ${alpha('#f7931a', 0.08)}, ${alpha('#00d4ff', 0.08)})`,
            border: '1px solid',
            borderColor: alpha('#f7931a', 0.25),
            borderRadius: 3,
          }}
        >
          <Box display="flex" gap={2} alignItems="flex-start">
            <Box display="flex" gap={1} flexShrink={0}>
              <motion.div animate={{ y: [0, -5, 0] }} transition={{ duration: 3, repeat: Infinity }}>
                <Box component="img" src={bear3} alt="bear"
                  sx={{ width: 64, height: 64, borderRadius: '50%', objectFit: 'cover',
                    border: '2px solid #f7931a' }} />
              </motion.div>
              <motion.div animate={{ y: [0, -5, 0] }} transition={{ duration: 3, repeat: Infinity, delay: 1.5 }}>
                <Box component="img" src={bull3} alt="bull"
                  sx={{ width: 64, height: 64, borderRadius: '50%', objectFit: 'cover',
                    border: '2px solid #00d4ff' }} />
              </motion.div>
            </Box>
            <Box>
              <Chip label="Coming Soon" size="small"
                sx={{ background: alpha('#f7931a', 0.15), color: '#f7931a', mb: 1, fontWeight: 700 }} />
              <Typography variant="h6" fontWeight={700} gutterBottom>
                On-chain fractionalization is under development
              </Typography>
              <Typography variant="body2" color="text.secondary">
                The <strong style={{ color: '#00d4ff' }}>cc_fractionalize_canister</strong> will deploy
                to mainnet after the current marketplace audit completes. Fractional share trading
                will use the CREATION token (<code style={{ color: '#f7931a' }}>{CREATION_CANISTER_ID}</code>)
                as the settlement layer, enabling trustless on-chain splits for any NFT standard
                — Ordinals, ICRC-7, Runes, Solana SPL, and more.
              </Typography>
              <Box mt={2}>
                <Button
                  variant="outlined"
                  size="small"
                  href="https://dashboard.internetcomputer.org/canister/5bxoa-mqaaa-aaaan-q46oq-cai"
                  target="_blank"
                  rel="noopener noreferrer"
                  sx={{ mr: 1 }}
                >
                  View CREATION Token
                </Button>
                <Button
                  variant="outlined"
                  size="small"
                  color="secondary"
                  href="/explore"
                >
                  Browse Marketplace
                </Button>
              </Box>
            </Box>
          </Box>
        </Paper>
      </motion.div>

      {/* Wireframe preview (disabled) */}
      <Typography variant="overline" color="text.disabled" sx={{ letterSpacing: 2 }}>
        PREVIEW — Interface when live
      </Typography>

      <Box sx={{ opacity: 0.35, pointerEvents: 'none', userSelect: 'none', mt: 1 }}>
        <Stepper activeStep={activeStep} sx={{ mb: 3 }}>
          {STEPS.map(l => (
            <Step key={l}><StepLabel>{l}</StepLabel></Step>
          ))}
        </Stepper>

        <Paper sx={{ p: 3, border: '1px solid #1a2847', borderRadius: 2, mb: 3 }}>
          <Typography variant="subtitle2" color="text.secondary" gutterBottom>
            STEP 1 — Select the NFT you own
          </Typography>
          <Box display="flex" flexWrap="wrap" gap={1} mt={1}>
            {NFT_STANDARDS.map(s => (
              <Chip key={s} label={s} size="small"
                sx={{ background: alpha('#00d4ff', 0.08), color: '#00d4ff' }} />
            ))}
          </Box>
        </Paper>

        <Paper sx={{ p: 3, border: '1px solid #1a2847', borderRadius: 2, mb: 3 }}>
          <Typography variant="subtitle2" color="text.secondary" gutterBottom>
            STEP 2 — Configure fraction parameters
          </Typography>
          <Grid container spacing={2} mt={0}>
            {[
              { label: 'Total Fractions', placeholder: '1000' },
              { label: 'Reserve Price', placeholder: '50 ICP' },
              { label: 'Fraction Price', placeholder: '0.05 ICP each' },
            ].map(f => (
              <Grid item xs={12} sm={4} key={f.label}>
                <Paper sx={{ p: 2, background: '#0a1628', borderRadius: 1.5 }}>
                  <Typography variant="caption" color="text.disabled">{f.label}</Typography>
                  <Typography variant="body2" color="text.secondary">{f.placeholder}</Typography>
                </Paper>
              </Grid>
            ))}
          </Grid>
        </Paper>

        <Paper sx={{ p: 3, border: '1px solid #1a2847', borderRadius: 2 }}>
          <Typography variant="subtitle2" color="text.secondary" gutterBottom>
            STEP 3 — Review and deploy
          </Typography>
          <Typography variant="body2" color="text.disabled">
            Fractional shares are minted as CREATION token sub-accounts and can be traded on
            the CC marketplace immediately after deployment.
          </Typography>
          <Button variant="contained" color="primary" size="small" sx={{ mt: 2 }} disabled>
            Deploy Fraction Contract
          </Button>
        </Paper>
      </Box>

      <Alert severity="info" sx={{ mt: 4 }}>
        Interested in early access? Drop a message in the Polyglot.fi community hub — alpha testers
        will receive a commemorative <strong>Genesis Fractionalizer</strong> NFT.
      </Alert>
    </Container>
  );
}
