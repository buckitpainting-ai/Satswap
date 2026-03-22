import React, { useState, useEffect } from 'react';
import {
  Container, Box, Typography, Button, Stepper, Step, StepLabel,
  StepContent, TextField, FormControl, InputLabel, Select, MenuItem,
  Chip, LinearProgress, Paper, Grid, Slider, CircularProgress,
  IconButton, Alert, InputAdornment, Switch, FormControlLabel,
} from '@mui/material';
import AddIcon     from '@mui/icons-material/Add';
import RemoveIcon  from '@mui/icons-material/Remove';
import { alpha }   from '@mui/material/styles';
import { motion, AnimatePresence } from 'framer-motion';
import MascotCommentary from '../components/MascotCommentary';
import NFTPreviewCard   from '../components/NFTPreviewCard';
import { ccService, IDS }  from '../services/ccService';
import { useWallet }    from '../hooks/useWallet';

import bear1 from '../assets/mascots/bear1.jpg';
import bear2 from '../assets/mascots/bear2.jpg';
import bull1 from '../assets/mascots/bull1.jpg';
import bull2 from '../assets/mascots/bull2.jpg';

// ── NFT standard list ─────────────────────────────────────────────────────────
const STD_KEYS = [
  'ICRC7','Ordinal','Rune','BRC20','BRC20V2','Alkane',
  'Atomical','Stamp','SolanaSPL','ERC721','ERC1155','Executable','PolyArt',
];
const BITCOIN_STANDARDS = ['Ordinal','Rune','BRC20','BRC20V2','Alkane','Atomical','Stamp'];

// ── Category templates (C1) ───────────────────────────────────────────────────
const CATEGORIES = [
  {
    id: 'art', label: '🎨 Art',
    traits: [
      { key: 'Background', value: '', type: 'text' },
      { key: 'Medium',     value: '', type: 'text' },
      { key: 'Style',      value: '', type: 'text' },
    ],
  },
  {
    id: 'pfp', label: '🧑 PFP',
    traits: [
      { key: 'Hair Color', value: '', type: 'text' },
      { key: 'Eye Color',  value: '', type: 'text' },
      { key: 'Accessory',  value: '', type: 'text' },
      { key: 'Background', value: '', type: 'text' },
    ],
  },
  {
    id: 'gaming', label: '⚔️ Gaming',
    traits: [
      { key: 'Class',   value: '', type: 'text'   },
      { key: 'Power',   value: '', type: 'number' },
      { key: 'Rarity',  value: '', type: 'text'   },
      { key: 'Element', value: '', type: 'text'   },
    ],
  },
  {
    id: 'music', label: '🎵 Music',
    traits: [
      { key: 'Genre',    value: '', type: 'text'   },
      { key: 'BPM',      value: '', type: 'number' },
      { key: 'Duration', value: '', type: 'number' },
      { key: 'Key',      value: '', type: 'text'   },
    ],
  },
  {
    id: 'custom', label: '📦 Custom',
    traits: [{ key: '', value: '', type: 'text' }],
  },
];

const ATTR_PLACEHOLDERS = {
  text:   { key: 'Trait Name',  value: 'e.g. Gold' },
  number: { key: 'Stat Name',   value: 'e.g. 95'   },
};

const FEE_PRIORITIES = [
  { id: 'economy',  label: 'Economy',  hint: '~10th percentile · slowest / cheapest' },
  { id: 'standard', label: 'Standard', hint: '~75th percentile · recommended'         },
  { id: 'priority', label: 'Priority', hint: '~95th percentile · fastest'             },
];

const STEPS = ['Choose Your Art', 'Make It Valuable', 'Deploy On-Chain'];

// ── Confetti ──────────────────────────────────────────────────────────────────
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

// ── Main component ────────────────────────────────────────────────────────────
export default function Create() {
  const { isConnected, principal, isICWallet } = useWallet();
  const [activeStep, setStep]      = useState(0);

  // Step 1 state
  const [file,        setFile]     = useState(null);
  const [previewUrl,  setPreview]  = useState(null);
  const [uploadProg,  setUpProg]   = useState(null);
  const [uploadedUrl, setUpUrl]    = useState(null);
  const [standard,    setStd]      = useState('ICRC7');
  const [name,        setName]     = useState('');
  const [desc,        setDesc]     = useState('');
  const [category,    setCategory] = useState('art');
  const [attrs,       setAttrs]    = useState(CATEGORIES[0].traits);
  const [editionCount, setEditions]= useState(1);

  // Step 2 state
  const [price,       setPrice]    = useState('');
  const [currency,    setCurrency] = useState('ICP');
  const [royaltyBps,  setRoyalty]  = useState(250);
  const [isAuction,   setAuction]  = useState(false);
  const [duration,    setDurr]     = useState(86400);
  const [listNow,     setListNow]  = useState(true);
  const [feePriority, setFeePri]   = useState('standard');
  const [dynamicUrl,  setDynUrl]   = useState('');

  // Step 3 state
  const [minting,     setMinting]  = useState(false);
  const [mintResult,  setMintRes]  = useState(null);
  const [tokenId,     setTokenId]  = useState(null);
  const [celebrating, setCelebrate]= useState(false);
  const [error,       setError]    = useState(null);
  const [listError,   setListError]= useState(null);

  // Cross-chain address derivation
  const [userEthAddr, setUserEthAddr] = useState(null);
  const [userSolAddr, setUserSolAddr] = useState(null);
  const [addrLoading, setAddrLoading] = useState(false);

  const isBitcoin = BITCOIN_STANDARDS.includes(standard);

  useEffect(() => {
    if (!principal || !isICWallet) return;
    if (standard === 'ERC721') {
      setAddrLoading(true);
      ccService.getUserEthAddress(principal)
        .then(addr => { setUserEthAddr(addr); setAddrLoading(false); })
        .catch(() => setAddrLoading(false));
    } else if (standard === 'SolanaSPL') {
      setAddrLoading(true);
      ccService.getUserSolAddress(principal)
        .then(addr => { setUserSolAddr(addr); setAddrLoading(false); })
        .catch(() => setAddrLoading(false));
    }
  }, [standard, principal, isICWallet]);

  // (C1) Category change resets attrs to template
  const handleCategoryChange = (newCat) => {
    setCategory(newCat);
    const tmpl = CATEGORIES.find(c => c.id === newCat)?.traits ?? [];
    setAttrs(tmpl.map(t => ({ ...t })));
  };

  const handleFileChange = async (e) => {
    const f = e.target.files?.[0];
    if (!f) return;
    setFile(f);
    setPreview(URL.createObjectURL(f));
    setUpUrl(null);
    setUpProg(0);
    setError(null);
    if (!principal) {
      setError('Connect your wallet before selecting a file.');
      setUpProg(null);
      return;
    }
    const assetId = `${principal}/${Date.now()}/${f.name}`;
    try {
      const url = await ccService.uploadAsset(assetId, f, (p) => setUpProg(p));
      setUpUrl(url);
      setUpProg(1);
    } catch (err) {
      setError('Image upload failed: ' + err.message);
      setUpProg(null);
    }
  };

  const addAttr    = () => setAttrs(prev => [...prev, { key: '', value: '', type: 'text' }]);
  const removeAttr = (i) => setAttrs(prev => prev.filter((_, idx) => idx !== i));
  const updateAttr = (i, field, val) => setAttrs(prev => prev.map((a, idx) => idx === i ? { ...a, [field]: val } : a));

  const handleMint = async () => {
    if (!isConnected || !principal) { setError('Connect wallet first'); return; }
    if (!isICWallet) { setError('Internet Identity or Plug wallet required to mint'); return; }
    setMinting(true);
    setError(null);
    setListError(null);
    try {
      // Auto-upload if user selected a file but didn't click "Upload" manually.
      // This prevents blob: URLs (session-only) from being stored on-chain.
      let finalUploadedUrl = uploadedUrl;
      if (!finalUploadedUrl && file && principal) {
        const assetId = `${principal}/${Date.now()}/${file.name}`;
        try {
          finalUploadedUrl = await ccService.uploadAsset(assetId, file, (p) => setUpProg(p));
          setUpUrl(finalUploadedUrl);
        } catch (uploadErr) {
          setError('Image upload failed — please try the Upload button manually first. ' + uploadErr.message);
          setMinting(false);
          return;
        }
      }
      if (!finalUploadedUrl && !previewUrl) {
        setError('Please upload an image before minting.');
        setMinting(false);
        return;
      }
      const tokenUri  = finalUploadedUrl ?? '';
      const priceE8s  = Math.floor(parseFloat(price || '0') * 1e8);
      const expiresAtNs = isAuction
        ? String(BigInt(Date.now()) * 1000000n + BigInt(duration) * 1000000000n)
        : null;
      const filteredAttrs = attrs.filter(a => a.key).map(a => [a.key, a.value, a.type]);

      if (standard === 'ERC721') {
        const txHash = await ccService.mintERC721ForUser(principal, tokenUri);
        setTokenId(txHash);
        setMintRes('cross-chain');
        setCelebrate(true);
        setTimeout(() => setCelebrate(false), 2000);
        if (listNow) {
          try { await ccService.listNFT(standard, 'eth-polyglot', txHash, priceE8s, currency, royaltyBps, expiresAtNs); }
          catch (e) { setListError(e.message || 'Listing failed'); }
        }

      } else if (standard === 'SolanaSPL') {
        if (!userSolAddr) throw new Error('Could not derive your Solana address — try again');
        const txSig = await ccService.mintSolNFT(userSolAddr, tokenUri);
        setTokenId(txSig);
        setMintRes('cross-chain');
        setCelebrate(true);
        setTimeout(() => setCelebrate(false), 2000);
        if (listNow) {
          try { await ccService.listNFT(standard, 'sol-polyglot', txSig, priceE8s, currency, royaltyBps, expiresAtNs); }
          catch (e) { setListError(e.message || 'Listing failed'); }
        }

      } else {
        // ICRC-7 — batch mint all editions in one tiered-fee call
        const metadataArray = Array.from({ length: editionCount }, (_, i) => ({
          name: editionCount > 1 ? `${name} #${i + 1}` : name,
          description: desc,
          image: tokenUri,
          attributes: filteredAttrs,
          dynamicUrl: dynamicUrl || null,
        }));
        const res = await ccService.approveAndBatchMint(principal, metadataArray);
        if ('ok' in res) {
          const tokenIds = res.ok.map(Number);
          const lastTokenId = tokenIds[tokenIds.length - 1];
          if (listNow && priceE8s > 0) {
            for (const tid of tokenIds) {
              try { await ccService.listNFT(standard, IDS.collection, String(tid), priceE8s, currency, royaltyBps, expiresAtNs); }
              catch (e) { setListError(e.message || 'Listing failed'); }
            }
          }
          setTokenId(lastTokenId);
        } else {
          throw new Error('Mint failed: ' + JSON.stringify(res.err));
        }
        setMintRes('success');
        setCelebrate(true);
        setTimeout(() => setCelebrate(false), 2000);
      }
    } catch (e) {
      setError('Mint error: ' + e.message);
    } finally {
      setMinting(false);
    }
  };

  // Require an on-chain URL — never allow a bare blob: preview to proceed
  const canStep1 = name && desc && uploadedUrl;
  const canStep2 = price && !isNaN(parseFloat(price));
  const previewAttrs = attrs.filter(a => a.key && a.value);

  // ── Guard: not connected ──
  if (!isConnected) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <MascotCommentary animal="bear" context="empty" override="Connect your wallet to start minting! 🐻" sx={{ justifyContent: 'center', mb: 3 }} />
        <Typography variant="h5" fontWeight={700} gutterBottom>Create an NFT</Typography>
        <Typography color="text.secondary">Connect your wallet to start the minting wizard.</Typography>
      </Container>
    );
  }

  // ── Guard: non-IC wallet ──
  if (!isICWallet) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <Alert severity="warning" sx={{ mb: 3, maxWidth: 540, mx: 'auto', textAlign: 'left' }}>
          <Typography variant="subtitle1" fontWeight={700} gutterBottom>Internet Computer Wallet Required</Typography>
          Minting NFTs requires signing IC transactions. Xverse and Phantom wallets cannot do this.
          Connect with <strong>Internet Identity</strong> or <strong>Plug Wallet</strong>.
        </Alert>
        <Button variant="outlined" href="/">← Back to Explore</Button>
      </Container>
    );
  }

  // ── Main wizard ──
  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      <Typography variant="h4" fontWeight={800} gutterBottom>🎨 Create NFT</Typography>
      <Typography variant="body2" color="text.secondary" mb={4}>
        Mint on ICP, Ethereum, Solana, or Bitcoin — all from one wizard.
      </Typography>

      <Grid container spacing={4}>

        {/* ─── Left: wizard steps ─── */}
        <Grid item xs={12} md={7}>
          <Stepper activeStep={activeStep} orientation="vertical">

            {/* ══ Step 1: Art ══ */}
            <Step>
              <StepLabel>
                <Typography fontWeight={activeStep === 0 ? 700 : 400}>🐻 {STEPS[0]}</Typography>
              </StepLabel>
              <StepContent>
                <Box display="flex" gap={3} flexWrap="wrap">
                  {/* Bear mascot */}
                  <Box sx={{ display: { xs: 'none', sm: 'block' }, flexShrink: 0 }}>
                    <motion.div animate={{ y: [0, -6, 0] }} transition={{ duration: 3, repeat: Infinity }}>
                      <Box component="img" src={uploadedUrl ? bear2 : bear1} alt="bear"
                        sx={{ width: 100, height: 100, borderRadius: '50%', objectFit: 'cover',
                          border: '2px solid #f7931a', boxShadow: `0 0 20px ${alpha('#f7931a', 0.3)}` }}
                      />
                    </motion.div>
                    <MascotCommentary animal="bear" context="bitcoin" sx={{ mt: 1 }} />
                  </Box>

                  {/* Form */}
                  <Box flex={1} display="flex" flexDirection="column" gap={2} minWidth={0}>

                    {/* Image drop zone */}
                    <input type="file" id="nft-file" accept="image/*,video/*,audio/*"
                      style={{ display: 'none' }} onChange={handleFileChange} />
                    <Box component="label" htmlFor="nft-file" sx={{
                      display: 'block', border: `2px dashed ${alpha('#00d4ff', 0.3)}`,
                      borderRadius: 2, p: 3, textAlign: 'center', cursor: 'pointer',
                      background: alpha('#00d4ff', 0.03),
                      '&:hover': { borderColor: '#00d4ff', background: alpha('#00d4ff', 0.06) },
                    }}>
                      {previewUrl
                        ? <Box component="img" src={previewUrl} alt="preview"
                            sx={{ maxHeight: 200, borderRadius: 1, objectFit: 'contain' }} />
                        : <>
                            <Typography color="text.secondary">Click to upload image / video / audio</Typography>
                            <Typography variant="caption" color="text.disabled">PNG, JPG, GIF, MP4, MP3</Typography>
                          </>
                      }
                    </Box>
                    {file && uploadProg !== null && uploadProg < 1 && (
                      <Box sx={{ mt: 1 }}>
                        <LinearProgress variant="determinate" value={uploadProg * 100} sx={{ borderRadius: 1 }} />
                        <Typography variant="caption" color="text.secondary" sx={{ mt: 0.5, display: 'block' }}>
                          Uploading on-chain… {Math.round(uploadProg * 100)}%
                        </Typography>
                      </Box>
                    )}
                    {uploadedUrl && (
                      <Chip label="✓ Uploaded on-chain" size="small"
                        sx={{ background: alpha('#00d4ff', 0.1), color: '#00d4ff', alignSelf: 'flex-start' }} />
                    )}

                    {/* NFT Standard */}
                    <FormControl fullWidth size="small">
                      <InputLabel>NFT Standard</InputLabel>
                      <Select value={standard} onChange={e => setStd(e.target.value)} label="NFT Standard">
                        {STD_KEYS.map(s => <MenuItem key={s} value={s}>{ccService.stdLabel(s)}</MenuItem>)}
                      </Select>
                    </FormControl>

                    {/* (C6) Bitcoin context */}
                    {isBitcoin && (
                      <Alert severity="info" icon={false} sx={{ py: 0.75, fontSize: '0.75rem' }}>
                        <Typography variant="caption" fontWeight={700} display="block" mb={0.25}>
                          ₿ Bitcoin Ordinal / Inscription
                        </Typography>
                        The <code>tokenId</code> field is your inscription ID.
                        Metadata is stored on ICP; the on-chain Bitcoin inscription is managed off-chain by you.
                        Payments settle in any currency on ICP.
                      </Alert>
                    )}

                    {/* ETH derived address */}
                    {standard === 'ERC721' && (
                      <Alert severity="info" icon={false} sx={{ py: 0.5, fontSize: '0.75rem' }}>
                        {addrLoading ? '⬡ Deriving your Ethereum address…' : (
                          userEthAddr
                            ? <>⬡ Your ETH wallet: <strong style={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>{userEthAddr}</strong><br /><span style={{ opacity: 0.7 }}>Derived from your Internet Identity — no MetaMask needed</span></>
                            : '⬡ Could not derive ETH address — ensure chain fusion is configured'
                        )}
                      </Alert>
                    )}

                    {/* SOL derived address */}
                    {standard === 'SolanaSPL' && (
                      <Alert severity="info" icon={false} sx={{ py: 0.5, fontSize: '0.75rem' }}>
                        {addrLoading ? '◎ Deriving your Solana address…' : (
                          userSolAddr
                            ? <>◎ Your SOL wallet: <strong style={{ fontFamily: 'monospace', wordBreak: 'break-all' }}>{userSolAddr}</strong><br /><span style={{ opacity: 0.7 }}>Derived from your Internet Identity — no Phantom needed</span></>
                            : '◎ Could not derive SOL address — ensure chain fusion is configured'
                        )}
                      </Alert>
                    )}

                    <TextField label="Name" size="small" fullWidth value={name} onChange={e => setName(e.target.value)} />
                    <TextField label="Description" size="small" fullWidth multiline rows={3} value={desc} onChange={e => setDesc(e.target.value)} />

                    {/* (C1) Category chips */}
                    <Box>
                      <Typography variant="caption" color="text.secondary" fontWeight={700}>CATEGORY</Typography>
                      <Box display="flex" flexWrap="wrap" gap={0.75} mt={0.5}>
                        {CATEGORIES.map(cat => (
                          <Chip key={cat.id} label={cat.label} clickable
                            onClick={() => handleCategoryChange(cat.id)}
                            sx={{
                              background: alpha(category === cat.id ? '#00d4ff' : '#fff', category === cat.id ? 0.15 : 0.04),
                              color: category === cat.id ? '#00d4ff' : 'text.secondary',
                              border: `1px solid ${alpha(category === cat.id ? '#00d4ff' : '#fff', category === cat.id ? 0.4 : 0.08)}`,
                              fontWeight: category === cat.id ? 700 : 400, transition: 'all 0.2s',
                            }}
                          />
                        ))}
                      </Box>
                    </Box>

                    {/* (C2) Properties */}
                    <Box>
                      <Typography variant="caption" color="text.secondary" fontWeight={700}>PROPERTIES</Typography>
                      {/* Inline chip preview */}
                      {previewAttrs.length > 0 && (
                        <Box display="flex" flexWrap="wrap" gap={0.5} mt={0.5} mb={1}>
                          {previewAttrs.map((a, i) => (
                            <Chip key={i} size="small"
                              label={a.type === 'number' ? `${a.key}: ${a.value}` : a.value}
                              sx={{ background: alpha('#00d4ff', 0.08), color: 'text.secondary', fontSize: '0.7rem' }}
                            />
                          ))}
                        </Box>
                      )}
                      {attrs.map((a, i) => (
                        <Box key={i} display="flex" gap={1} alignItems="flex-end" mb={1}>
                          <TextField size="small" value={a.key}
                            placeholder={ATTR_PLACEHOLDERS[a.type]?.key ?? 'Property'}
                            onChange={e => updateAttr(i, 'key', e.target.value)}
                            sx={{ flex: 1 }} />
                          <TextField size="small" value={a.value}
                            placeholder={ATTR_PLACEHOLDERS[a.type]?.value ?? 'Value'}
                            type={a.type === 'number' ? 'number' : 'text'}
                            onChange={e => updateAttr(i, 'value', e.target.value)}
                            sx={{ flex: 1 }} />
                          {/* T/# type toggle */}
                          <Chip size="small" label={a.type === 'number' ? '#' : 'T'} clickable
                            onClick={() => updateAttr(i, 'type', a.type === 'number' ? 'text' : 'number')}
                            sx={{
                              background: alpha(a.type === 'number' ? '#f7931a' : '#00d4ff', 0.12),
                              color: a.type === 'number' ? '#f7931a' : '#00d4ff',
                              fontSize: '0.75rem', fontWeight: 700, minWidth: 36, mb: 0.5,
                            }}
                          />
                          <IconButton size="small" onClick={() => removeAttr(i)} disabled={attrs.length === 1} sx={{ mb: 0.5 }}>
                            <RemoveIcon fontSize="small" />
                          </IconButton>
                        </Box>
                      ))}
                      <Button size="small" startIcon={<AddIcon />} onClick={addAttr}>Add Property</Button>
                    </Box>

                    {/* (C5) Edition count */}
                    <Box>
                      <Typography variant="caption" color="text.secondary" fontWeight={700}>EDITION COUNT</Typography>
                      <Box display="flex" gap={2} alignItems="center" mt={0.5}>
                        <TextField size="small" type="number" value={editionCount}
                          onChange={e => setEditions(Math.max(1, Math.min(100, parseInt(e.target.value) || 1)))}
                          InputProps={{ inputProps: { min: 1, max: 100 } }}
                          sx={{ width: 90 }} />
                        {editionCount > 1 && (
                          <Typography variant="caption" color="text.secondary">
                            Mint "{name || '…'} #1" through "…#{editionCount}"
                          </Typography>
                        )}
                      </Box>
                    </Box>
                  </Box>
                </Box>

                {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}
                <Box mt={2}>
                  <Button variant="contained" color="primary" disabled={!canStep1} onClick={() => setStep(1)}>
                    Next: Set Value →
                  </Button>
                </Box>
              </StepContent>
            </Step>

            {/* ══ Step 2: Value ══ */}
            <Step>
              <StepLabel>
                <Typography fontWeight={activeStep === 1 ? 700 : 400}>🐂 {STEPS[1]}</Typography>
              </StepLabel>
              <StepContent>
                <Box display="flex" gap={3} flexWrap="wrap">
                  <Box sx={{ display: { xs: 'none', sm: 'block' }, flexShrink: 0 }}>
                    <motion.div animate={{ y: [0, -6, 0] }} transition={{ duration: 3, repeat: Infinity, delay: 1 }}>
                      <Box component="img" src={price ? bull2 : bull1} alt="bull"
                        sx={{ width: 100, height: 100, borderRadius: '50%', objectFit: 'cover',
                          border: '2px solid #00d4ff', boxShadow: `0 0 20px ${alpha('#00d4ff', 0.3)}` }}
                      />
                    </motion.div>
                    <MascotCommentary animal="bull" context="icp" sx={{ mt: 1 }} />
                  </Box>

                  <Box flex={1} display="flex" flexDirection="column" gap={2} minWidth={0}>
                    <Box display="flex" gap={2}>
                      <TextField label="Price" type="number" size="small" value={price}
                        onChange={e => setPrice(e.target.value)} sx={{ flex: 2 }}
                        InputProps={{ endAdornment: <InputAdornment position="end">{currency}</InputAdornment> }} />
                      <FormControl size="small" sx={{ flex: 1 }}>
                        <InputLabel>Currency</InputLabel>
                        <Select value={currency} onChange={e => setCurrency(e.target.value)} label="Currency">
                          {['ICP','ckBTC','ckETH','ckUSDC'].map(c => <MenuItem key={c} value={c}>{c}</MenuItem>)}
                        </Select>
                      </FormControl>
                    </Box>

                    <Box>
                      <Typography variant="body2" fontWeight={700} gutterBottom>
                        Royalty: {(royaltyBps / 100).toFixed(1)}%
                      </Typography>
                      <Slider value={royaltyBps} min={0} max={1500} step={25}
                        onChange={(_, v) => setRoyalty(v)}
                        marks={[{ value: 0, label: '0%' }, { value: 750, label: '7.5%' }, { value: 1500, label: '15%' }]}
                        sx={{ color: '#f7931a' }} />
                    </Box>

                    {/* Auction vs fixed */}
                    <Box display="flex" gap={2} flexWrap="wrap" alignItems="center">
                      <Chip label={isAuction ? '⏱ Auction' : '💰 Fixed Price'}
                        onClick={() => setAuction(v => !v)} clickable
                        sx={{
                          background: alpha(isAuction ? '#f7931a' : '#00d4ff', 0.1),
                          color: isAuction ? '#f7931a' : '#00d4ff',
                          border: `1px solid ${alpha(isAuction ? '#f7931a' : '#00d4ff', 0.35)}`,
                          fontWeight: 700,
                        }} />
                      {isAuction && (
                        <FormControl size="small" sx={{ flex: 1, minWidth: 120 }}>
                          <InputLabel>Duration</InputLabel>
                          <Select value={duration} onChange={e => setDurr(e.target.value)} label="Duration">
                            {[{v:3600,l:'1 hour'},{v:86400,l:'24 hours'},{v:259200,l:'3 days'},{v:604800,l:'7 days'}]
                              .map(d => <MenuItem key={d.v} value={d.v}>{d.l}</MenuItem>)}
                          </Select>
                        </FormControl>
                      )}
                    </Box>

                    {/* (C4) List now toggle */}
                    <FormControlLabel
                      control={<Switch checked={listNow} onChange={e => setListNow(e.target.checked)} size="small" />}
                      label={
                        <Typography variant="body2" color={listNow ? 'text.primary' : 'text.secondary'}>
                          {listNow ? '🟢 List on marketplace immediately' : '⏸ Mint only — list manually later'}
                        </Typography>
                      }
                    />

                    {/* (C6) BTC fee priority — Bitcoin standards only */}
                    {isBitcoin && (
                      <Box>
                        <Typography variant="caption" color="text.secondary" fontWeight={700}>BTC TRANSACTION SPEED</Typography>
                        <Box display="flex" gap={1} mt={0.5} flexWrap="wrap">
                          {FEE_PRIORITIES.map(fp => (
                            <Chip key={fp.id} label={fp.label} clickable
                              onClick={() => setFeePri(fp.id)} title={fp.hint}
                              sx={{
                                background: alpha(feePriority === fp.id ? '#f7931a' : '#fff', feePriority === fp.id ? 0.15 : 0.04),
                                color: feePriority === fp.id ? '#f7931a' : 'text.secondary',
                                border: `1px solid ${alpha(feePriority === fp.id ? '#f7931a' : '#fff', feePriority === fp.id ? 0.4 : 0.08)}`,
                                fontWeight: feePriority === fp.id ? 700 : 400,
                              }} />
                          ))}
                        </Box>
                        <Typography variant="caption" color="text.disabled" display="block" mt={0.5}>
                          {FEE_PRIORITIES.find(fp => fp.id === feePriority)?.hint}
                        </Typography>
                      </Box>
                    )}

                    <TextField label="Dynamic Metadata URL (optional — for Executable NFTs)"
                      size="small" fullWidth value={dynamicUrl}
                      onChange={e => setDynUrl(e.target.value)} placeholder="https://..." />
                  </Box>
                </Box>

                <Box mt={2} display="flex" gap={2}>
                  <Button onClick={() => setStep(0)}>Back</Button>
                  <Button variant="contained" color="primary" disabled={!canStep2} onClick={() => setStep(2)}>
                    Next: Deploy →
                  </Button>
                </Box>
              </StepContent>
            </Step>

            {/* ══ Step 3: Deploy ══ */}
            <Step>
              <StepLabel>
                <Typography fontWeight={activeStep === 2 ? 700 : 400}>🚀 {STEPS[2]}</Typography>
              </StepLabel>
              <StepContent>
                {mintResult === 'success' ? (
                  <motion.div initial={{ scale: 0.8, opacity: 0 }} animate={{ scale: 1, opacity: 1 }}>
                    <Box textAlign="center" py={4}>
                      <Typography variant="h4" sx={{ color: '#00d4ff', mb: 1 }}>🍺 Minted on-chain!</Typography>
                      <Typography color="text.secondary">
                        {editionCount > 1 ? `${editionCount} editions minted` : `Token #${tokenId} is live`} on the Internet Computer.
                      </Typography>
                      {listError && (
                        <Alert severity="warning" sx={{ mt: 2, textAlign: 'left' }}>
                          NFT minted ✓ but auto-listing failed: {listError} — you can list it manually from My NFTs.
                        </Alert>
                      )}
                      <Box display="flex" gap={2} justifyContent="center" mt={3}>
                        <Button variant="contained" color="primary" href="/my-nfts">View My NFTs</Button>
                        <Button variant="outlined" onClick={() => { setStep(0); setMintRes(null); setPreview(null); setUpUrl(null); setFile(null); setName(''); setDesc(''); setEditions(1); }}>
                          Mint Another
                        </Button>
                      </Box>
                    </Box>
                  </motion.div>
                ) : mintResult === 'cross-chain' ? (
                  <motion.div initial={{ scale: 0.8, opacity: 0 }} animate={{ scale: 1, opacity: 1 }}>
                    <Box textAlign="center" py={4}>
                      <Typography variant="h4" sx={{ color: '#f7931a', mb: 1 }}>
                        {standard === 'ERC721' ? '⬡ Minted on Ethereum!' : '◎ Minted on Solana!'}
                      </Typography>
                      <Typography color="text.secondary" variant="body2" sx={{ wordBreak: 'break-all', maxWidth: 480, mx: 'auto', mt: 1 }}>
                        {standard === 'ERC721' ? 'ETH tx: ' : 'SOL sig: '}{tokenId}
                      </Typography>
                      {listError && (
                        <Alert severity="warning" sx={{ mt: 2, textAlign: 'left' }}>
                          NFT minted ✓ but auto-listing failed: {listError} — you can list it manually from My NFTs.
                        </Alert>
                      )}
                      <Box display="flex" gap={2} justifyContent="center" mt={3}>
                        <Button variant="contained" color="primary" href="/my-nfts">View My NFTs</Button>
                        <Button variant="outlined" onClick={() => { setStep(0); setMintRes(null); setPreview(null); setUpUrl(null); setFile(null); setName(''); setDesc(''); }}>
                          Mint Another
                        </Button>
                      </Box>
                    </Box>
                  </motion.div>
                ) : (
                  <Box>
                    {/* Summary card */}
                    <Paper sx={{ p: 2, background: alpha('#00d4ff', 0.04), border: '1px solid #1a2847', borderRadius: 2, mb: 3 }}>
                      <Typography variant="subtitle2" color="text.secondary" gutterBottom>SUMMARY</Typography>
                      <Grid container spacing={1}>
                        {[
                          { l: 'Name',     v: editionCount > 1 ? `${name} ×${editionCount}` : name },
                          { l: 'Standard', v: ccService.stdLabel(standard) },
                          { l: 'Price',    v: `${price} ${currency}` },
                          { l: 'Royalty',  v: `${(royaltyBps / 100).toFixed(1)}%` },
                          { l: 'Sale',     v: isAuction ? `Auction (${duration / 3600}h)` : 'Fixed' },
                          { l: 'Listing',  v: listNow ? 'Immediate' : 'Manual later' },
                          ...(isBitcoin ? [{ l: 'BTC fee', v: feePriority }] : []),
                        ].map(({ l, v }) => (
                          <Grid item xs={6} key={l}>
                            <Typography variant="caption" color="text.secondary">{l}</Typography>
                            <Typography variant="body2" fontWeight={700}>{v}</Typography>
                          </Grid>
                        ))}
                      </Grid>
                    </Paper>

                    <Box display="flex" gap={2} alignItems="center" mb={2}>
                      <motion.div animate={{ y: [0, -8, 0] }} transition={{ duration: 2, repeat: Infinity }}>
                        <Box component="img" src={bear1} sx={{ width: 60, height: 60, borderRadius: '50%', objectFit: 'cover', border: '2px solid #f7931a' }} />
                      </motion.div>
                      <motion.div animate={{ y: [0, -8, 0] }} transition={{ duration: 2, repeat: Infinity, delay: 1 }}>
                        <Box component="img" src={bull1} sx={{ width: 60, height: 60, borderRadius: '50%', objectFit: 'cover', border: '2px solid #00d4ff' }} />
                      </motion.div>
                      <Typography variant="body2" color="text.secondary">
                        Both the bear and bull are cheering for your drop!
                      </Typography>
                    </Box>

                    {error && <Alert severity="error" sx={{ mt: 2 }}>{error}</Alert>}
                    {standard === 'ICRC7' && (
                      <Alert severity="info" icon={false} sx={{ mt: 2, py: 0.75, fontSize: '0.8rem' }}>
                        <strong>Mint fee:</strong>{' '}
                        {editionCount === 1 ? '0.1 ICP' : editionCount < 5 ? '0.4 ICP total' : '1.0 ICP total'}
                        {' '}— paid once for all editions. Fees go to the platform treasury.
                      </Alert>
                    )}
                    <Box mt={3} display="flex" gap={2}>
                      <Button onClick={() => setStep(1)}>Back</Button>
                      <Button variant="contained" color="secondary" size="large"
                        disabled={minting} onClick={handleMint}
                        startIcon={minting ? <CircularProgress size={18} /> : null}
                        sx={{ px: 5 }}
                      >
                        {minting
                          ? 'Minting…'
                          : `🍺 Mint${editionCount > 1 ? ` ×${editionCount}` : ''} On-Chain!`}
                      </Button>
                    </Box>
                  </Box>
                )}
              </StepContent>
            </Step>
          </Stepper>
        </Grid>

        {/* ─── Right: sticky live preview (C3) ─── */}
        <Grid item xs={12} md={5} sx={{ display: { xs: 'none', md: 'block' } }}>
          <Box sx={{ position: 'sticky', top: 88 }}>
            <Typography variant="overline" color="text.secondary" fontWeight={700} display="block" mb={1}>
              Live Preview
            </Typography>
            <NFTPreviewCard
              name={name}
              imageUrl={previewUrl || uploadedUrl}
              standard={standard}
              price={price}
              currency={currency}
              attrs={previewAttrs}
              editionCount={editionCount}
            />
          </Box>
        </Grid>

      </Grid>

      {celebrating && <ConfettiBurst />}
    </Container>
  );
}
