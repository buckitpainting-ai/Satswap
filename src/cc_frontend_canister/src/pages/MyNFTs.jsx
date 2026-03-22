import React, { useState, useEffect } from 'react';
import {
  Container, Box, Typography, Grid, Paper, Button,
  Dialog, DialogTitle, DialogContent, DialogActions,
  TextField, MenuItem, Select, FormControl, InputLabel,
  Stepper, Step, StepLabel, Chip, CircularProgress,
  InputAdornment, List, ListItem, ListItemText, ListItemIcon,
  Skeleton, Divider, Alert, Card, CardMedia, CardContent,
  Tabs, Tab,
} from '@mui/material';
import CheckCircleOutlineIcon from '@mui/icons-material/CheckCircleOutline';
import RadioButtonUncheckedIcon from '@mui/icons-material/RadioButtonUnchecked';
import { alpha } from '@mui/material/styles';
import { motion } from 'framer-motion';
import NFTCard from '../components/NFTCard';
import MascotCommentary from '../components/MascotCommentary';
import ChainBadge from '../components/ChainBadge';
import PriceDisplay from '../components/PriceDisplay';
import { ccService } from '../services/ccService';
import { useWallet } from '../hooks/useWallet';
import bear1Img from '../assets/mascots/bear1.jpg';
import bear2Img from '../assets/mascots/bear2.jpg';
import bear3Img from '../assets/mascots/bear3.jpg';
import bull1Img from '../assets/mascots/bull1.jpg';
import bull2Img from '../assets/mascots/bull2.jpg';
import bull3Img from '../assets/mascots/bull3.jpg';

const MASCOT_IMAGE_MAP = {
  'bear1.jpg': bear1Img, 'bear2.jpg': bear2Img, 'bear3.jpg': bear3Img,
  'bull1.jpg': bull1Img, 'bull2.jpg': bull2Img, 'bull3.jpg': bull3Img,
};
const resolveNftImage = (uri) => MASCOT_IMAGE_MAP[uri.split('/').pop()] ?? uri;

// ── List dialog ───────────────────────────────────────────────────────────────

const NFT_STANDARDS = Object.keys({
  ICRC7:IDL=>IDL, Ordinal:0, Rune:0, BRC20:0, BRC20V2:0,
  Alkane:0, Atomical:0, Stamp:0, SolanaSPL:0, ERC721:0,
  ERC1155:0, Executable:0, PolyArt:0,
});
const STD_KEYS = [
  'ICRC7','Ordinal','Rune','BRC20','BRC20V2','Alkane',
  'Atomical','Stamp','SolanaSPL','ERC721','ERC1155','Executable','PolyArt',
];

function ListDialog({ open, tokenId, onClose, onList, collectionId: collectionIdProp, defaultStandard }) {
  const [standard,    setStd]      = useState(defaultStandard ?? 'ICRC7');
  const [price,       setPrice]    = useState('');
  const [currency,    setCurrency] = useState('ICP');
  const [royalty,     setRoyalty]  = useState(250);
  const [isAuction,   setIsAuction]= useState(false);
  const [duration,    setDuration] = useState(86400);
  const [loading,     setLoading]  = useState(false);
  const [step,        setStep]     = useState(0); // 0=form, 2=done
  const [error,       setError]    = useState(null);
  const [depositAddr,  setDepositAddr]  = useState(null);
  const [depositChain, setDepositChain] = useState(null);
  const [pendingId,    setPendingId]    = useState(null);

  useEffect(() => {
    if (open) {
      setStep(0); setError(null);
      setDepositAddr(null); setDepositChain(null); setPendingId(null);
      if (defaultStandard) setStd(defaultStandard);
    }
  }, [open]);

  const handleConfirm = async () => {
    setLoading(true);
    setError(null);
    try {
      const priceE8s = Math.floor(parseFloat(price) * 1e8);
      const expiresAt = isAuction ? Date.now() * 1_000_000 + duration * 1e9 : null;
      // approveAndListNFT handles ICRC-37 approval automatically before listing
      const effectiveCollectionId = collectionIdProp ?? ccService.canisterIds().collection;
      const res = await ccService.approveAndListNFT(
        standard, effectiveCollectionId, String(tokenId),
        priceE8s, currency, royalty, expiresAt,
      );
      if ('ok' in res) {
        const listingId = res.ok;
        const needsDeposit = ['ERC1155', 'SolanaSPL'].includes(standard);
        if (needsDeposit) {
          // ERC1155 / SolanaSPL still use custodial deposit model
          const chain = standard === 'SolanaSPL' ? 'sol' : 'eth';
          try {
            const addr = await ccService.getDepositAddress(Number(listingId), chain);
            setDepositAddr(addr);
            setDepositChain(chain);
          } catch (_) {}
          setPendingId(listingId);
          setStep(2);
        } else {
          // ERC-721 and ICP-native: no deposit needed
          onList(listingId);
          setStep(2);
        }
      } else {
        const errKey = Object.keys(res.err)[0];
        setError(`Listing failed: ${errKey}`);
      }
    } catch (e) {
      console.error(e);
      setError(e.message || 'Unknown error');
    } finally {
      setLoading(false);
    }
  };

  return (
    <Dialog open={open} onClose={onClose} maxWidth="sm" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
    >
      <DialogTitle>List NFT #{tokenId} for Sale</DialogTitle>
      <DialogContent>
        {step === 2 && depositAddr ? (
          <Box display="flex" flexDirection="column" gap={1.5} mt={1}>
            <Typography variant="body2">
              Listing created! For buyers to verify ownership, send your{' '}
              {depositChain === 'sol' ? 'Solana' : 'Ethereum'} NFT to this custodial address:
            </Typography>
            <Box sx={{ background: '#0d1f3c', borderRadius: 1, p: 1.5, fontFamily: 'monospace', wordBreak: 'break-all', fontSize: '0.78rem', color: '#00d4ff' }}>
              {depositAddr}
            </Box>
            <Button
              variant="outlined" size="small"
              onClick={() => navigator.clipboard.writeText(depositAddr)}
              sx={{ alignSelf: 'flex-start' }}
            >
              Copy Address
            </Button>
          </Box>
        ) : (
        <Box display="flex" flexDirection="column" gap={2} mt={1}>
          {error && (
            <Box sx={{ background: 'rgba(255,60,60,0.1)', border: '1px solid rgba(255,60,60,0.4)', borderRadius: 1, px: 2, py: 1 }}>
              <Typography color="error" variant="body2">{error}</Typography>
            </Box>
          )}
          <FormControl fullWidth size="small">
            <InputLabel>NFT Standard</InputLabel>
            <Select value={standard} onChange={e => setStd(e.target.value)} label="NFT Standard">
              {STD_KEYS.map(s => <MenuItem key={s} value={s}>{ccService.stdLabel(s)}</MenuItem>)}
            </Select>
          </FormControl>
          <Box display="flex" gap={2}>
            <TextField
              label="Price" type="number" size="small" value={price}
              onChange={e => setPrice(e.target.value)} sx={{ flex: 2 }}
              InputProps={{ endAdornment: <InputAdornment position="end">{currency}</InputAdornment> }}
            />
            <FormControl size="small" sx={{ flex: 1 }}>
              <InputLabel>Currency</InputLabel>
              <Select value={currency} onChange={e => setCurrency(e.target.value)} label="Currency">
                {['ICP', 'ckBTC', 'ckETH', 'ckUSDC'].map(c => <MenuItem key={c} value={c}>{c}</MenuItem>)}
              </Select>
            </FormControl>
          </Box>
          <TextField
            label={`Royalty BPS (${royalty / 100}%)`} type="number" size="small"
            value={royalty} onChange={e => setRoyalty(Math.min(1500, Math.max(0, parseInt(e.target.value) || 0)))}
            helperText="Max 1500 BPS (15%)"
          />
          <Box display="flex" gap={2} alignItems="center">
            <Chip
              label={isAuction ? 'Auction' : 'Fixed Price'}
              onClick={() => setIsAuction(v => !v)}
              sx={{
                cursor: 'pointer',
                background: alpha(isAuction ? '#f7931a' : '#00d4ff', 0.1),
                color: isAuction ? '#f7931a' : '#00d4ff',
                border: `1px solid ${alpha(isAuction ? '#f7931a' : '#00d4ff', 0.3)}`,
                fontWeight: 700,
              }}
            />
            {isAuction && (
              <FormControl size="small" sx={{ flex: 1 }}>
                <InputLabel>Duration</InputLabel>
                <Select value={duration} onChange={e => setDuration(e.target.value)} label="Duration">
                  {[{ v: 3600, l: '1 hour' }, { v: 86400, l: '24 hours' }, { v: 259200, l: '3 days' }, { v: 604800, l: '7 days' }].map(d =>
                    <MenuItem key={d.v} value={d.v}>{d.l}</MenuItem>)}
                </Select>
              </FormControl>
            )}
          </Box>
        </Box>
        )}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        {step === 2 && depositAddr ? (
          <Button variant="contained" color="primary" onClick={() => onList(pendingId ?? 0)}>Done</Button>
        ) : (
          <>
            <Button onClick={onClose} color="inherit">Cancel</Button>
            <Button
              variant="contained" color="primary"
              disabled={!price || isNaN(parseFloat(price)) || loading}
              onClick={handleConfirm}
              startIcon={loading ? <CircularProgress size={16} /> : null}
            >
              {loading ? 'Listing...' : 'List for Sale'}
            </Button>
          </>
        )}
      </DialogActions>
    </Dialog>
  );
}

// ── Transfer dialog ───────────────────────────────────────────────────────────

function TransferDialog({ open, tokenId, onClose, onTransferred }) {
  const [toPrincipal, setTo]      = useState('');
  const [loading,     setLoading] = useState(false);
  const [error,       setError]   = useState(null);
  const [done,        setDone]    = useState(false);

  const handleTransfer = async () => {
    setLoading(true);
    setError(null);
    try {
      await ccService.transferNFT(tokenId, toPrincipal.trim());
      setDone(true);
      if (onTransferred) onTransferred(tokenId);
    } catch (e) {
      console.error(e);
      setError(e.message || 'Transfer failed');
    } finally {
      setLoading(false);
    }
  };

  const handleClose = () => { setDone(false); setError(null); setTo(''); onClose(); };

  return (
    <Dialog open={open} onClose={handleClose} maxWidth="xs" fullWidth
      PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
    >
      <DialogTitle>Transfer NFT #{tokenId}</DialogTitle>
      <DialogContent>
        {done ? (
          <Typography color="success.main" sx={{ mt: 1 }}>NFT #{tokenId} transferred successfully.</Typography>
        ) : (
          <Box display="flex" flexDirection="column" gap={2} mt={1}>
            {error && (
              <Box sx={{ background: 'rgba(255,60,60,0.1)', border: '1px solid rgba(255,60,60,0.4)', borderRadius: 1, px: 2, py: 1 }}>
                <Typography color="error" variant="body2">{error}</Typography>
              </Box>
            )}
            <TextField
              autoFocus fullWidth label="Recipient Principal" size="small"
              value={toPrincipal} onChange={e => setTo(e.target.value)}
              placeholder="xxxxx-xxxxx-xxxxx-xxxxx-xxx"
            />
          </Box>
        )}
      </DialogContent>
      <DialogActions sx={{ px: 3, pb: 2 }}>
        <Button onClick={handleClose} color="inherit">Cancel</Button>
        {!done && (
          <Button
            variant="contained" color="primary"
            disabled={!toPrincipal.trim() || loading}
            onClick={handleTransfer}
            startIcon={loading ? <CircularProgress size={16} /> : null}
          >
            {loading ? 'Transferring...' : 'Transfer'}
          </Button>
        )}
      </DialogActions>
    </Dialog>
  );
}

// ── Main component ────────────────────────────────────────────────────────────

export default function MyNFTs() {
  const { isConnected, principal } = useWallet();
  const [tokens,    setTokens]     = useState([]);
  const [myListings, setMyListings]= useState([]);
  const [loading,   setLoading]    = useState(false);
  const [listTarget, setList]      = useState(null);
  const [transferTarget, setTx]    = useState(null);
  const [ethListTarget, setEthListTarget] = useState(null);
  const [ordinalListTarget, setOrdinalListTarget] = useState(null);
  const [solListTarget, setSolListTarget] = useState(null);
  const [tokenMeta,  setTokenMeta]  = useState({});
  const [fetchError, setFetchError] = useState(null);
  const [listingOffers, setListingOffers] = useState({});  // { listingId: Offer[] }
  const [acceptingOffer, setAcceptingOffer] = useState(null);

  // ERC-721 (Ethereum) NFTs
  const [ethNFTs,        setEthNFTs]        = useState([]);
  const [ethNFTsLoading, setEthNFTsLoading] = useState(false);
  const [ethFetchError,  setEthFetchError]  = useState(null);
  const [derivedEthAddr, setDerivedEthAddr] = useState(null);
  const [derivedSolAddr, setDerivedSolAddr] = useState(null);
  const [solNFTs,         setSolNFTs]        = useState([]);
  const [solNFTsLoading,  setSolNFTsLoading] = useState(false);
  const [solNFTsErr,      setSolNFTsErr]     = useState(null);

  // Bitcoin Ordinals
  const [ordinals,        setOrdinals]        = useState([]);
  const [ordinalsLoading, setOrdinalsLoading] = useState(false);
  const [ordinalsFetchError, setOrdinalsFetchError] = useState(null);
  const [derivedBtcAddr,  setDerivedBtcAddr]  = useState(null);
  const [btcSatsTotal,    setBtcSatsTotal]    = useState(null);

  // Seller-path (escrow) ordinals — locked here after a cancelled listing
  const [sellerBtcAddr,         setSellerBtcAddr]         = useState(null);
  const [sellerOrdinals,        setSellerOrdinals]        = useState([]);
  const [sellerOrdinalsLoading, setSellerOrdinalsLoading] = useState(false);
  const [claimOpen,             setClaimOpen]             = useState(false);
  const [claimOrdinal,          setClaimOrdinal]          = useState(null);
  const [claimTo,               setClaimTo]               = useState('');
  const [claimFee,              setClaimFee]              = useState('economy');
  const [claimDoing,            setClaimDoing]            = useState(false);
  const [claimResult,           setClaimResult]           = useState(null);
  // Tab navigation: 0=All, 1=ICP, 2=Bitcoin, 3=ETH, 4=SOL, 5=Listed
  const [activeTab,             setActiveTab]             = useState(0);

  // Seller-path ETH escrow — ERC-721s trapped here after a cancelled listing
  const [sellerEthAddr,         setSellerEthAddr]         = useState(null);
  const [sellerEthNFTs,         setSellerEthNFTs]         = useState([]);
  const [sellerEthLoading,      setSellerEthLoading]      = useState(false);
  const [claimEthOpen,          setClaimEthOpen]          = useState(false);
  const [claimEthNFT,           setClaimEthNFT]           = useState(null); // { contract, token_id, name, image }
  const [claimEthTo,            setClaimEthTo]            = useState('');
  const [claimEthDoing,         setClaimEthDoing]         = useState(false);
  const [claimEthResult,        setClaimEthResult]        = useState(null);

  // Seller-path SOL escrow — SPL NFTs trapped here after a cancelled listing
  const [sellerSolAddr,         setSellerSolAddr]         = useState(null);
  const [sellerSolNFTs,         setSellerSolNFTs]         = useState([]);
  const [sellerSolLoading,      setSellerSolLoading]      = useState(false);
  const [claimSolOpen,          setClaimSolOpen]          = useState(false);
  const [claimSolNFT,           setClaimSolNFT]           = useState(null); // { mint, name, image }
  const [claimSolTo,            setClaimSolTo]            = useState('');
  const [claimSolDoing,         setClaimSolDoing]         = useState(false);
  const [claimSolResult,        setClaimSolResult]        = useState(null);

  // Runes (Bitcoin)
  const [runes,         setRunes]         = useState([]);
  const [runesLoading,  setRunesLoading]  = useState(false);
  const [runesFetchErr, setRunesFetchErr] = useState(null);

  // BRC-20 tokens (Bitcoin)
  const [brc20,         setBrc20]         = useState([]);
  const [brc20Loading,  setBrc20Loading]  = useState(false);
  const [brc20FetchErr, setBrc20FetchErr] = useState(null);

  // Alkanes / Protorunes (Bitcoin)
  const [alkanes,         setAlkanes]         = useState([]);
  const [alkanesLoading,  setAlkanesLoading]  = useState(false);
  const [alkanesFetchErr, setAlkanesFetchErr] = useState(null);

  // Atomicals (Bitcoin)
  const [atomicals,         setAtomicals]         = useState([]);
  const [atomicalsLoading,  setAtomicalsLoading]  = useState(false);
  const [atomicalsFetchErr, setAtomicalsFetchErr] = useState(null);

  // Bitcoin Stamps
  const [stamps,         setStamps]         = useState([]);
  const [stampsLoading,  setStampsLoading]  = useState(false);
  const [stampsFetchErr, setStampsFetchErr] = useState(null);

  const fetchOrdinals = async () => {
    if (!isConnected || !principal) return;
    setOrdinalsLoading(true);
    setOrdinalsFetchError(null);
    try {
      const res = await ccService.getUserOrdinals(principal);
      setDerivedBtcAddr(res.address);
      setOrdinals(res.tokens);
      // Fetch BTC balance for fee warning
      try {
        const mRes = await fetch(`https://mempool.space/api/address/${res.address}`);
        const mData = await mRes.json();
        const total = (mData.chain_stats?.funded_txo_sum ?? 0) - (mData.chain_stats?.spent_txo_sum ?? 0)
                    + (mData.mempool_stats?.funded_txo_sum ?? 0) - (mData.mempool_stats?.spent_txo_sum ?? 0);
        setBtcSatsTotal(total);
      } catch (_) { setBtcSatsTotal(null); }
    } catch (e) {
      console.error('fetchOrdinals failed:', e);
      setOrdinalsFetchError(String(e));
    }
    setOrdinalsLoading(false);
  };

  const fetchSellerOrdinals = async () => {
    if (!isConnected) return;
    setSellerOrdinalsLoading(true);
    try {
      const addr = await ccService.getSellerBtcAddress();
      setSellerBtcAddr(addr);
      // Try ordinals.com API first (CORS-friendly), fall back to Hiro
      let j = { results: [] };
      try {
        const r1 = await fetch(
          `https://turbo.ordinals.com/v1/inscriptions?address=${encodeURIComponent(addr)}&limit=60`,
          { headers: { Accept: 'application/json' } },
        );
        if (r1.ok) j = await r1.json();
      } catch (_) {}
      if (!j.results?.length) {
        try {
          const r2 = await fetch(
            `https://api.hiro.so/ordinals/v1/inscriptions?address=${encodeURIComponent(addr)}&limit=60`,
            { headers: { Accept: 'application/json' } },
          );
          if (r2.ok) j = await r2.json();
        } catch (_) {}
      }
      setSellerOrdinals((j.results ?? []).map(i => ({
        inscription_id: i.id,
        number:         i.number ?? 0,
        content_type:   i.content_type   ?? '',
        content_url:    `https://api.hiro.so/ordinals/v1/inscriptions/${i.id}/content`,
      })));
    } catch (e) { console.error('fetchSellerOrdinals failed:', e); }
    setSellerOrdinalsLoading(false);
  };

  const fetchSellerEthNFTs = async () => {
    if (!isConnected) return;
    setSellerEthLoading(true);
    try {
      const addr = await ccService.getSellerEthAddress();
      setSellerEthAddr(addr);
      // Use Alchemy/Moralis-compatible public endpoint — falls back gracefully to empty
      const contractAddr = ccService.canisterIds().erc721Collection ?? '';
      if (!contractAddr) { setSellerEthNFTs([]); return; }
      const nfts = await ccService.getUserErc721Tokens(addr);
      setSellerEthNFTs(nfts.map(t => ({
        contract:  contractAddr,
        token_id:  t.token_id,
        name:      t.name    ?? `Token #${t.token_id}`,
        image:     t.image   ?? t.token_uri ?? null,
      })));
    } catch (e) { console.error('fetchSellerEthNFTs failed:', e); setSellerEthNFTs([]); }
    setSellerEthLoading(false);
  };

  const fetchSellerSolNFTs = async () => {
    if (!isConnected) return;
    setSellerSolLoading(true);
    try {
      const addr = await ccService.getSellerSolAddress();
      setSellerSolAddr(addr);
      const nfts = await ccService.getUserSolNFTs(addr);
      setSellerSolNFTs(nfts.map(n => ({
        mint:  n.mint,
        name:  n.name  ?? n.mint,
        image: n.image ?? null,
      })));
    } catch (e) { console.error('fetchSellerSolNFTs failed:', e); setSellerSolNFTs([]); }
    setSellerSolLoading(false);
  };

  const fetchRunes = async (btcAddr) => {
    if (!btcAddr) return;
    setRunesLoading(true);
    setRunesFetchErr(null);
    try {
      setRunes(await ccService.getUserRunes(btcAddr));
    } catch (e) { console.error('fetchRunes failed:', e); setRunesFetchErr(String(e)); }
    setRunesLoading(false);
  };

  const fetchBrc20 = async (btcAddr) => {
    if (!btcAddr) return;
    setBrc20Loading(true);
    setBrc20FetchErr(null);
    try {
      setBrc20(await ccService.getUserBrc20(btcAddr));
    } catch (e) { console.error('fetchBrc20 failed:', e); setBrc20FetchErr(String(e)); }
    setBrc20Loading(false);
  };

  const fetchAlkanes = async (btcAddr) => {
    if (!btcAddr) return;
    setAlkanesLoading(true);
    setAlkanesFetchErr(null);
    try {
      // Fetch directly from browser — ICP HTTP outcalls can't reach mainnet.alkanes.xyz
      const res = await fetch('https://mainnet.alkanes.xyz/', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
        body: JSON.stringify({
          jsonrpc: '2.0', id: 1,
          method: 'alkanes_protorunesbyaddress',
          params: { protocolTag: '1', address: btcAddr, name: null, height: 0 },
        }),
      });
      const data = await res.json();
      const raw = data?.result?.alkanes ?? data?.result ?? [];
      setAlkanes((Array.isArray(raw) ? raw : []).map(a => ({
        alkane_id: a.alkane_id || a.id || '',
        name:      a.name   || '',
        symbol:    a.symbol || '',
        balance:   Number(a.balance ?? 0),
        decimals:  Number(a.decimals ?? 8),
      })));
    } catch (e) { console.error('fetchAlkanes failed:', e); setAlkanesFetchErr(String(e)); }
    setAlkanesLoading(false);
  };

  const fetchAtomicals = async (btcAddr) => {
    if (!btcAddr) return;
    setAtomicalsLoading(true);
    setAtomicalsFetchErr(null);
    try {
      // Fetch directly from browser — ICP HTTP outcalls can't reach ep.atomicals.xyz
      const res = await fetch(
        `https://ep.atomicals.xyz/proxy/atomicals-address/${encodeURIComponent(btcAddr)}?verbose=false`,
        { headers: { 'Accept': 'application/json' } },
      );
      const data = await res.json();
      const raw = data?.result?.atomicals ?? data?.atomicals ?? {};
      setAtomicals(Object.values(raw).map(a => ({
        atomical_id: a.atomical_id || String(a.atomical_number ?? ''),
        atom_type:   a.type || 'NFT',
        realm:       a.request_realm     ? [a.request_realm]     : [],
        container:   a.request_container ? [a.request_container] : [],
        ticker:      a.request_ticker    ? [a.request_ticker]    : [],
        mint_height: a.mint_info?.commit_height ?? 0,
        img_url:     a.data?.image_url   ? [a.data.image_url]    : [],
      })));
    } catch (e) { console.error('fetchAtomicals failed:', e); setAtomicalsFetchErr(String(e)); }
    setAtomicalsLoading(false);
  };

  const fetchStamps = async (btcAddr) => {
    if (!btcAddr) return;
    setStampsLoading(true);
    setStampsFetchErr(null);
    try {
      // Stampchain API v2 `owner=` param is ignored and returns ALL stamps (~26k).
      // The only working address filter is `creator=` which returns stamps minted by this address.
      // Counterparty node APIs (the only source for secondary-market holdings) block CORS in browsers.
      const res = await fetch(
        `https://stampchain.io/api/v2/stamps?creator=${encodeURIComponent(btcAddr)}&limit=50&page=1`,
        { headers: { 'Accept': 'application/json' } },
      );
      const data = await res.json();
      const raw = data?.data ?? data?.stamps ?? [];
      setStamps((Array.isArray(raw) ? raw : []).map(s => ({
        stamp_id:     String(s.stamp ?? s.stamp_id ?? ''),
        cpid:         s.cpid         || '',
        content_type: s.stamp_mimetype || s.content_type || '',
        img_url:      s.stamp_url    ? [s.stamp_url]    : [],
        supply:       Number(s.supply ?? 0),
      })));
    } catch (e) { console.error('fetchStamps failed:', e); setStampsFetchErr(String(e)); }
    setStampsLoading(false);
  };

  /** Fetch all Bitcoin-native standards (Runes, BRC-20, Alkanes, Atomicals, Stamps) in parallel. */
  const fetchAllBitcoinExtras = async () => {
    if (!isConnected || !principal) return;
    try {
      const btcAddr = await ccService.getUserBtcAddress(principal);
      setDerivedBtcAddr(prev => prev || btcAddr);
      fetchRunes(btcAddr);
      fetchBrc20(btcAddr);
      fetchAlkanes(btcAddr);
      fetchAtomicals(btcAddr);
      fetchStamps(btcAddr);
    } catch (e) {
      console.error('fetchAllBitcoinExtras: could not get BTC address', e);
    }
  };

  const fetchSolAddress = async () => {
    if (!isConnected || !principal) return;
    setSolNFTsLoading(true);
    setSolNFTsErr(null);
    try {
      const solAddr = await ccService.getUserSolAddress(principal);
      setDerivedSolAddr(solAddr);
      const nfts = await ccService.getUserSolNFTs(solAddr);
      setSolNFTs(nfts);
    } catch (e) {
      console.error('fetchSolAddress failed:', e);
      setSolNFTsErr(String(e));
    }
    setSolNFTsLoading(false);
  };

  const fetchEthNFTs = async () => {
    if (!isConnected || !principal) return;
    setEthNFTsLoading(true);
    setEthFetchError(null);
    try {
      // Public RPCs with CORS support — tried in order
      const RPCS = [
        'https://eth.llamarpc.com',
        'https://ethereum.publicnode.com',
        'https://cloudflare-eth.com',
      ];

      // 1. Derive this user's ETH address from their ICP principal
      const ethAddr = await ccService.getUserEthAddress(principal);
      const ethAddrLower = ethAddr.toLowerCase();
      setDerivedEthAddr(ethAddr);

      // Pad an address into a 32-byte topic
      const addrTopic = (addr) => '0x' + addr.replace('0x', '').toLowerCase().padStart(64, '0');

      // ERC-721 Transfer(address indexed from, address indexed to, uint256 indexed tokenId)
      const TRANSFER_TOPIC = '0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef';

      const rpcReq = async (method, params) => {
        for (const rpc of RPCS) {
          try {
            const r = await fetch(rpc, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              body: JSON.stringify({ jsonrpc: '2.0', id: 1, method, params }),
            });
            const j = await r.json();
            if (j.error || !j.result) continue;
            return j.result;
          } catch (_) { /* try next Rpc */ }
        }
        return null;
      };

      // ABI helpers
      const decodeAddr = (hex) => '0x' + (hex || '').slice(-40);
      const decodeString = (hex) => {
        try {
          const raw = (hex || '').startsWith('0x') ? hex.slice(2) : hex;
          const offset = parseInt(raw.slice(0, 64), 16) * 2;
          const len    = parseInt(raw.slice(offset, offset + 64), 16) * 2;
          const strHex = raw.slice(offset + 64, offset + 64 + len);
          return decodeURIComponent(strHex.replace(/../g, '%$&'));
        } catch { return ''; }
      };
      const encodeCall = (selector, tokenIdHex) =>
        selector + tokenIdHex.replace('0x', '').padStart(64, '0');

      // 2. Get all Transfer events TO this address (inbound) across all contracts
      //    Use eth_getLogs from block 0 to latest — finds every ERC-721 ever received
      const inboundLogs = await rpcReq('eth_getLogs', [{
        fromBlock: '0x0',
        toBlock:   'latest',
        topics:    [TRANSFER_TOPIC, null, addrTopic(ethAddr)],
      }]) ?? [];

      // Also get all Transfer events FROM this address (outbound) to detect sold/transferred tokens
      const outboundLogs = await rpcReq('eth_getLogs', [{
        fromBlock: '0x0',
        toBlock:   'latest',
        topics:    [TRANSFER_TOPIC, addrTopic(ethAddr), null],
      }]) ?? [];

      // Build a set of (contract, tokenId) pairs that were sent OUT
      const sentSet = new Set(
        outboundLogs.map(l => `${l.address.toLowerCase()}:${l.topics[3] || l.topics[2]}`)
      );

      // Collect unique (contract, tokenId) pairs that are still owned:
      // received but never sent out again
      const candidates = new Map(); // key → { contract, tokenId }
      for (const log of inboundLogs) {
        const contract = log.address.toLowerCase();
        // tokenId is topics[3] for ERC-721 (indexed), topics[2] is "to" — guard both layouts
        const tokenIdHex = log.topics[3] ?? log.topics[2];
        if (!tokenIdHex) continue;
        const key = `${contract}:${tokenIdHex}`;
        if (!sentSet.has(key)) {
          candidates.set(key, { contract, tokenIdHex });
        }
      }

      // 3. For each candidate, confirm ownership on-chain with ownerOf()
      //    and fetch tokenURI() — batch 8 at a time to avoid overwhelming RPCs
      const confirmed = [];
      const entries = [...candidates.values()];
      const BATCH = 8;
      for (let i = 0; i < entries.length; i += BATCH) {
        const batch = entries.slice(i, i + BATCH);
        const results = await Promise.all(batch.map(async ({ contract, tokenIdHex }) => {
          const tokenIdDec = BigInt(tokenIdHex).toString();
          // ownerOf(uint256) selector 0x6352211e
          const ownerHex = await rpcReq('eth_call', [
            { to: contract, data: encodeCall('0x6352211e', tokenIdHex) }, 'latest',
          ]);
          if (!ownerHex) return null;
          const owner = decodeAddr(ownerHex).toLowerCase();
          if (owner !== ethAddrLower) return null; // no longer owned

          // tokenURI(uint256) selector 0xc87b56dd
          const uriHex = await rpcReq('eth_call', [
            { to: contract, data: encodeCall('0xc87b56dd', tokenIdHex) }, 'latest',
          ]);
          const uri = uriHex ? decodeString(uriHex) : '';

          // name() selector 0x06fdde03 — get collection name
          const nameHex = await rpcReq('eth_call', [{ to: contract, data: '0x06fdde03' }, 'latest']);
          const collectionName = nameHex ? decodeString(nameHex) : contract.slice(0, 8) + '…';

          return {
            contract,
            token_id:    tokenIdDec,
            token_uri:   uri,
            image:       resolveNftImage(uri),
            name:        `${collectionName} #${tokenIdDec}`,
            collection:  collectionName,
          };
        }));
        confirmed.push(...results.filter(Boolean));
      }

      setEthNFTs(confirmed);
    } catch (e) {
      console.error('fetchEthNFTs failed:', e);
      setEthFetchError(String(e));
    }
    setEthNFTsLoading(false);
  };

  const fetchTokens = async () => {
    if (!isConnected || !principal) return;
    setLoading(true);
    setFetchError(null);
    try {
      const [tokenIds, listings] = await Promise.all([
        ccService.getTokensByOwner(principal, null, 50).catch(() => []),
        ccService.getListingsBySeller(principal).catch(() => []),
      ]);

      const ownedIds  = tokenIds.map(id => Number(id));
      const listedIds = listings
        .filter(l => l.status === 'Active')
        .map(l => Number(l.tokenId))
        .filter(id => !isNaN(id));

      // Keep listed NFTs visible in "My Collection" even after transfer to marketplace
      const allIds = [...new Set([...ownedIds, ...listedIds])];
      setTokens(allIds);
      setMyListings(listings);

      if (allIds.length > 0) {
        try {
          const metaArr = await ccService.getTokenMetadata(allIds);
          const metaMap = {};
          allIds.forEach((id, i) => {
            const entries = metaArr[i]?.[0] ?? [];
            const get = key => entries.find(([k]) => k === key)?.[1];
            const imgVal  = get('icrc7:image');
            const nameVal = get('icrc7:name');
            metaMap[id] = {
              imageUrl: imgVal?.Text ?? imgVal?.text ?? null,
              name:     nameVal?.Text ?? nameVal?.text ?? `NFT #${id}`,
            };
          });
          setTokenMeta(metaMap);
          // Enrich listing objects with image/name for the Active Listings cards
          const enrichedListings = listings.map(l => ({
            ...l,
            imageUrl: l.imageUrl ?? metaMap[Number(l.tokenId)]?.imageUrl ?? null,
            name:     l.name     ?? metaMap[Number(l.tokenId)]?.name     ?? `NFT #${l.tokenId}`,
          }));
          setMyListings(enrichedListings);
          fetchOffersForListings(enrichedListings);
        } catch (e) {
          console.error('getTokenMetadata failed:', e);
        }
      }
    } catch (e) {
      console.error('fetchTokens failed:', e);
      setFetchError(String(e));
    }
    setLoading(false);
  };

  useEffect(() => {
    fetchTokens();
    fetchEthNFTs();
    fetchOrdinals();
    fetchSellerOrdinals();
    fetchSellerEthNFTs();
    fetchSellerSolNFTs();
    fetchAllBitcoinExtras();
    fetchSolAddress();
  }, [isConnected, principal]);

  const fetchOffersForListings = async (listings) => {
    const active = listings.filter(l => l.status === 'Active');
    if (!active.length) return;
    try {
      const results = await Promise.all(active.map(l => ccService.getOffers(l.id).catch(() => [])));
      const map = {};
      active.forEach((l, i) => { if (results[i]?.length) map[l.id] = results[i]; });
      setListingOffers(map);
    } catch (_) {}
  };

  const handleAcceptOffer = async (offerId, listingId) => {
    setAcceptingOffer(offerId);
    try {
      const res = await ccService.acceptOffer(offerId);
      if ('ok' in res) {
        setMyListings(prev => prev.filter(l => l.id !== listingId));
        setListingOffers(prev => { const n = { ...prev }; delete n[listingId]; return n; });
      }
    } catch (e) { console.error('acceptOffer failed:', e); }
    setAcceptingOffer(null);
  };

  const handleCancelListing = async (listingId) => {
    const res = await ccService.cancelListing(listingId);
    if ('ok' in res) setMyListings(prev => prev.map(l => l.id === listingId ? { ...l, status: 'Cancelled' } : l));
  };

  if (!isConnected) {
    return (
      <Container maxWidth="md" sx={{ py: 8, textAlign: 'center' }}>
        <MascotCommentary
          animal="bear"
          context="empty"
          override="Connect your wallet to see your NFTs 🐻"
          sx={{ justifyContent: 'center', mb: 3 }}
        />
        <Typography variant="h5" fontWeight={700} gutterBottom>Your NFTs</Typography>
        <Typography color="text.secondary">Connect a wallet to view your collection.</Typography>
      </Container>
    );
  }

  return (
    <Container maxWidth="xl" sx={{ py: 4 }}>
      <Typography variant="h4" fontWeight={800} gutterBottom>My NFTs</Typography>
      <Typography variant="body2" color="text.secondary" mb={2} sx={{ wordBreak: 'break-all', fontFamily: 'monospace' }}>
        {principal}
      </Typography>

      {/* Portfolio overview */}
      <Box display="flex" gap={1.5} flexWrap="wrap" mb={3}>
        {[
          { label: 'ICP NFTs',  value: loading         ? '…' : tokens.length,                              color: '#00d4ff' },
          { label: 'Ordinals',  value: ordinalsLoading ? '…' : ordinals.length,                            color: '#f7931a' },
          { label: 'Runes',     value: runesLoading    ? '…' : runes.length,                               color: '#f7931a' },
          { label: 'ETH NFTs',  value: ethNFTsLoading  ? '…' : ethNFTs.length,                             color: '#627eea' },
          { label: 'SOL NFTs',  value: solNFTsLoading  ? '…' : solNFTs.length,                             color: '#9945ff' },
          { label: 'Listed',    value: myListings.filter(l => l.status === 'Active').length,                color: '#00ff88' },
        ].map(({ label, value, color }) => (
          <Box key={label} sx={{ px: 2, py: 1, borderRadius: 2, background: alpha(color, 0.08), border: `1px solid ${alpha(color, 0.25)}` }}>
            <Typography variant="caption" color="text.secondary" display="block" sx={{ fontSize: '0.68rem' }}>{label}</Typography>
            <Typography variant="h6" fontWeight={800} sx={{ color, lineHeight: 1.1, fontSize: '1.1rem' }}>{value}</Typography>
          </Box>
        ))}
      </Box>

      {/* Chain tabs */}
      <Box sx={{ borderBottom: 1, borderColor: '#1a2847', mb: 4 }}>
        <Tabs
          value={activeTab}
          onChange={(_, v) => setActiveTab(v)}
          variant="scrollable"
          scrollButtons="auto"
          allowScrollButtonsMobile
          sx={{
            '& .MuiTabs-indicator': { background: '#00d4ff', height: 3 },
            '& .MuiTab-root': { color: 'text.secondary', minWidth: 80, fontSize: '0.8rem', '&.Mui-selected': { color: '#00d4ff', fontWeight: 700 } },
          }}
        >
          <Tab label="All" />
          <Tab label={`◎ ICP (${tokens.length})`} />
          <Tab label={`₿ Bitcoin (${ordinals.length + runes.length + stamps.length})`} />
          <Tab label={`Ξ ETH (${ethNFTs.length})`} />
          <Tab label={`◎ SOL (${solNFTs.length})`} />
          <Tab label={`📋 Listed (${myListings.filter(l => l.status === 'Active').length})`} />
        </Tabs>
      </Box>

      {/* Active listings */}
      {(activeTab === 0 || activeTab === 5) && myListings.length > 0 && (
        <Box mb={5}>
          <Typography variant="h5" fontWeight={700} mb={2}>
            📋 Active Listings ({myListings.filter(l => l.status === 'Active').length})
          </Typography>
          <Grid container spacing={2}>
            {myListings.filter(l => l.status === 'Active').map(listing => {
              const tid = Number(listing.tokenId);
              const enriched = {
                ...listing,
                imageUrl: listing.imageUrl ?? tokenMeta[tid]?.imageUrl ?? null,
                name:     listing.name     ?? tokenMeta[tid]?.name     ?? `NFT #${listing.tokenId}`,
              };
              return (
                <Grid item xs={12} sm={6} md={4} lg={3} key={listing.id}>
                  <NFTCard listing={enriched} />
                  <Box mt={1} display="flex" gap={1}>
                    <Button
                      size="small" variant="outlined" color="error" fullWidth
                      onClick={() => handleCancelListing(listing.id)}
                      sx={{ fontSize: '0.72rem' }}
                    >
                      Delist
                    </Button>
                  </Box>
                  {listingOffers[listing.id]?.length > 0 && (
                    <Box mt={1} sx={{ border: `1px solid ${alpha('#f7931a', 0.35)}`, borderRadius: 2, p: 1.5 }}>
                      <Typography variant="caption" fontWeight={700} color="warning.main" display="block" mb={1}>
                        📬 {listingOffers[listing.id].length} Offer{listingOffers[listing.id].length > 1 ? 's' : ''}
                      </Typography>
                      {listingOffers[listing.id].map(offer => (
                        <Box key={offer.id} display="flex" alignItems="center" justifyContent="space-between" gap={1} mb={0.75}>
                          <Box flex={1} sx={{ overflow: 'hidden' }}>
                            <Typography variant="caption" display="block" sx={{ fontFamily: 'monospace', fontSize: '0.68rem', overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                              {offer.buyer.slice(0, 16)}…
                            </Typography>
                            <Typography variant="caption" color="warning.main" fontWeight={700}>
                              {ccService.formatPrice(offer.amount)} {offer.currency}
                            </Typography>
                          </Box>
                          <Button
                            size="small" color="success" variant="contained"
                            sx={{ fontSize: '0.65rem', minWidth: 0, px: 1, py: 0.5, flexShrink: 0 }}
                            disabled={acceptingOffer === offer.id}
                            onClick={() => handleAcceptOffer(offer.id, listing.id)}
                          >
                            {acceptingOffer === offer.id ? '…' : 'Accept'}
                          </Button>
                        </Box>
                      ))}
                    </Box>
                  )}
                </Grid>
              );
            })}
          </Grid>
        </Box>
      )}

      {/* Bitcoin Ordinals */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ₿ Bitcoin Ordinals ({ordinalsLoading ? '…' : ordinals.length})
          <Button size="small" onClick={fetchOrdinals} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Ordinal inscriptions at your ICP-derived Bitcoin address
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {ordinalsFetchError && (
          <Typography variant="caption" color="error" display="block" mb={1}>⚠ {ordinalsFetchError}</Typography>
        )}
        {derivedBtcAddr && btcSatsTotal !== null && btcSatsTotal < 2500 && (
          <Alert severity="warning" sx={{ mb: 2, fontSize: '0.8rem' }}>
            ⚠️ Only {btcSatsTotal} sats at your BTC address — you need at least 2,500 sats to cover
            Bitcoin network fees when selling. Send BTC to:{' '}
            <strong style={{ fontFamily: 'monospace' }}>{derivedBtcAddr}</strong>
          </Alert>
        )}
        {ordinalsLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={300} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : ordinals.length === 0 ? (
          <Box py={3}>
            <Typography variant="body2" color="text.disabled">No Ordinals found at your derived BTC address.</Typography>
          </Box>
        ) : (
          <Grid container spacing={2}>
            {ordinals.map(ord => {
              const mockListing = {
                id: ord.inscription_id,
                seller: principal,
                nftStandard: 'Ordinal',
                stdLabel: 'Ordinal (BTC)',
                collectionId: derivedBtcAddr,
                tokenId: ord.inscription_id,
                price: 0,
                currency: 'ckBTC',
                royaltyBps: 0,
                status: 'Unlisted',
                listedAt: 0,
                expiresAt: null,
                imageUrl: ord.content_type?.startsWith('image/') ? ord.content_url : null,
                name: `Inscription #${ord.number}`,
              };
              return (
                <Grid item xs={12} sm={6} md={4} lg={3} key={ord.inscription_id}>
                  <NFTCard listing={mockListing} compact={false} />
                  <Box mt={1}>
                    <Button
                      size="small" variant="contained" color="primary"
                      fullWidth sx={{ fontSize: '0.72rem' }}
                      onClick={() => setOrdinalListTarget(ord)}
                    >
                      List for Sale
                    </Button>
                  </Box>
                </Grid>
              );
            })}
          </Grid>
        )}
      </Box>

      {/* ── Escrowed Ordinals (seller-path) ──────────────────────────────── */}
      {(activeTab === 0 || activeTab === 2) && sellerOrdinals.length > 0 && (
        <Box mb={5}>
          <Alert severity="warning" sx={{ mb: 2, background: alpha('#f7931a', 0.08), border: `1px solid ${alpha('#f7931a', 0.35)}` }}>
            <Typography variant="body2" fontWeight={700}>🔒 Escrowed Ordinals</Typography>
            <Typography variant="caption" color="text.secondary">
              These inscriptions are held in your ICP-derived seller escrow address after a cancelled listing.
              Use <strong>Claim Back</strong> to sweep them to any Bitcoin wallet you control.
            </Typography>
          </Alert>
          <Grid container spacing={2}>
            {sellerOrdinals.map(ord => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={ord.inscription_id}>
                <Card sx={{ background: alpha('#f7931a', 0.06), border: `1px solid ${alpha('#f7931a', 0.35)}`, borderRadius: 3 }}>
                  <CardMedia
                    component="img"
                    image={ord.image || '/placeholder.png'}
                    alt={`#${ord.number}`}
                    sx={{ height: 180, objectFit: 'cover', borderRadius: '12px 12px 0 0' }}
                    onError={e => { e.target.onerror = null; e.target.src = '/placeholder.png'; }}
                  />
                  <CardContent sx={{ p: 1.5 }}>
                    <Typography variant="body2" fontWeight={700}>Inscription #{ord.number}</Typography>
                    <Chip
                      label={`${ord.inscription_id.slice(0, 10)}…`}
                      size="small"
                      sx={{ mt: 0.5, fontFamily: 'monospace', fontSize: '0.65rem' }}
                    />
                    <Button
                      fullWidth size="small" variant="outlined"
                      sx={{ mt: 1.5, color: '#f7931a', borderColor: '#f7931a' }}
                      onClick={() => { setClaimOpen(true); setClaimOrdinal(ord); }}
                    >
                      🔓 Claim Back
                    </Button>
                  </CardContent>
                </Card>
              </Grid>
            ))}
          </Grid>
        </Box>
      )}

      {/* Bitcoin Runes */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ᚱ Bitcoin Runes ({runesLoading ? '…' : runes.length})
          <Button size="small" onClick={() => derivedBtcAddr && fetchRunes(derivedBtcAddr)} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Rune token balances at your ICP-derived Bitcoin address
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {runesFetchErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {runesFetchErr}</Typography>}
        {runesLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={140} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : runes.length === 0 ? (
          <Box py={2}><Typography variant="body2" color="text.disabled">No Rune balances found at your derived BTC address.</Typography></Box>
        ) : (
          <Grid container spacing={2}>
            {runes.map(r => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={r.rune_id}>
                <Paper variant="outlined" sx={{ p: 2, borderRadius: 3 }}>
                  <Typography fontWeight={700} fontSize="0.95rem" noWrap>{r.symbol || r.name}</Typography>
                  <Typography variant="caption" color="text.secondary" display="block">{r.rune_id}</Typography>
                  <Chip label={`Balance: ${r.balance.toLocaleString()}`} size="small" sx={{ mt: 1 }} />
                  {r.decimals > 0 && <Chip label={`Decimals: ${r.decimals}`} size="small" sx={{ mt: 1, ml: 0.5 }} />}
                </Paper>
              </Grid>
            ))}
          </Grid>
        )}
      </Box>

      {/* BRC-20 Tokens */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ₿ BRC-20 Tokens ({brc20Loading ? '…' : brc20.length})
          <Button size="small" onClick={() => derivedBtcAddr && fetchBrc20(derivedBtcAddr)} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          BRC-20 inscribed tokens at your ICP-derived Bitcoin address
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {brc20FetchErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {brc20FetchErr}</Typography>}
        {brc20Loading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={140} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : brc20.length === 0 ? (
          <Box py={2}><Typography variant="body2" color="text.disabled">No BRC-20 balances found at your derived BTC address.</Typography></Box>
        ) : (
          <Grid container spacing={2}>
            {brc20.map(t => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={t.ticker}>
                <Paper variant="outlined" sx={{ p: 2, borderRadius: 3 }}>
                  <Typography fontWeight={700} fontSize="0.95rem">{t.ticker}</Typography>
                  <Typography variant="caption" color="text.secondary" display="block">BRC-20</Typography>
                  <Chip label={`Available: ${t.available.toLocaleString()}`} size="small" color="success" sx={{ mt: 1 }} />
                  {t.overall !== t.available && <Chip label={`Overall: ${t.overall.toLocaleString()}`} size="small" sx={{ mt: 1, ml: 0.5 }} />}
                </Paper>
              </Grid>
            ))}
          </Grid>
        )}
      </Box>

      {/* BRC-2.0 — Coming Soon */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ₿ BRC-2.0 <Chip label="Coming Soon" size="small" color="warning" sx={{ ml: 1, fontSize: '0.7rem' }} />
        </Typography>
        <Typography variant="body2" color="text.disabled">
          BRC-2.0 smart inscriptions are not yet supported — no mature public indexer API is available. Stay tuned.
        </Typography>
      </Box>

      {/* Alkanes (Protorunes) */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ⚗ Alkanes ({alkanesLoading ? '…' : alkanes.length})
          <Button size="small" onClick={() => derivedBtcAddr && fetchAlkanes(derivedBtcAddr)} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Alkane (Protorunes) tokens at your ICP-derived Bitcoin address
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {alkanesFetchErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {alkanesFetchErr}</Typography>}
        {alkanesLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={140} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : alkanes.length === 0 ? (
          <Box py={2}><Typography variant="body2" color="text.disabled">No Alkane tokens found at your derived BTC address.</Typography></Box>
        ) : (
          <Grid container spacing={2}>
            {alkanes.map(a => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={a.alkane_id}>
                <Paper variant="outlined" sx={{ p: 2, borderRadius: 3 }}>
                  <Typography fontWeight={700} fontSize="0.95rem" noWrap>{a.symbol || a.name}</Typography>
                  <Typography variant="caption" color="text.secondary" display="block">{a.alkane_id}</Typography>
                  <Chip label={`Balance: ${a.balance.toLocaleString()}`} size="small" sx={{ mt: 1 }} />
                </Paper>
              </Grid>
            ))}
          </Grid>
        )}
      </Box>

      {/* Atomicals */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ⚛ Atomicals ({atomicalsLoading ? '…' : atomicals.length})
          <Button size="small" onClick={() => derivedBtcAddr && fetchAtomicals(derivedBtcAddr)} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Atomicals (ARC-20, Realms, Containers, NFTs) at your ICP-derived Bitcoin address
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {atomicalsFetchErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {atomicalsFetchErr}</Typography>}
        {atomicalsLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={160} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : atomicals.length === 0 ? (
          <Box py={2}><Typography variant="body2" color="text.disabled">No Atomicals found at your derived BTC address.</Typography></Box>
        ) : (
          <Grid container spacing={2}>
            {atomicals.map(at => {
              const label = at.realm?.[0] || at.container?.[0] || at.ticker?.[0] || at.atomical_id;
              const imgSrc = at.img_url?.[0];
              return (
                <Grid item xs={12} sm={6} md={4} lg={3} key={at.atomical_id}>
                  <Paper variant="outlined" sx={{ p: 2, borderRadius: 3 }}>
                    {imgSrc && <Box component="img" src={imgSrc} alt={label} sx={{ width: '100%', borderRadius: 2, mb: 1, maxHeight: 160, objectFit: 'cover' }} />}
                    <Typography fontWeight={700} fontSize="0.95rem" noWrap>{label}</Typography>
                    <Chip label={at.atom_type} size="small" color={at.atom_type === 'NFT' ? 'primary' : 'default'} sx={{ mt: 1 }} />
                    {at.realm?.[0] && <Chip label={`Realm: +${at.realm[0]}`} size="small" sx={{ mt: 1, ml: 0.5 }} />}
                  </Paper>
                </Grid>
              );
            })}
          </Grid>
        )}
      </Box>

      {/* Bitcoin Stamps */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 2) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          🔖 Bitcoin Stamps ({stampsLoading ? '…' : stamps.length})
          <Button size="small" onClick={() => derivedBtcAddr && fetchStamps(derivedBtcAddr)} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Stamps created/minted by your ICP-derived Bitcoin address (secondary holdings require a Counterparty node)
          {derivedBtcAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedBtcAddr}</span></>}
        </Typography>
        {stampsFetchErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {stampsFetchErr}</Typography>}
        {stampsLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={200} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : stamps.length === 0 ? (
          <Box py={2}><Typography variant="body2" color="text.disabled">No Stamps created by your derived BTC address.</Typography></Box>
        ) : (
          <Grid container spacing={2}>
            {stamps.map(s => {
              const imgSrc = s.img_url?.[0];
              return (
                <Grid item xs={12} sm={6} md={4} lg={3} key={s.stamp_id}>
                  <Paper variant="outlined" sx={{ p: 2, borderRadius: 3 }}>
                    {imgSrc
                      ? <Box component="img" src={imgSrc} alt={`STAMP #${s.stamp_id}`} sx={{ width: '100%', borderRadius: 2, mb: 1, maxHeight: 200, objectFit: 'contain' }} />
                      : <Box sx={{ height: 120, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: 'action.hover', borderRadius: 2, mb: 1 }}>
                          <Typography variant="h6" color="text.disabled">#{s.stamp_id}</Typography>
                        </Box>}
                    <Typography fontWeight={700} fontSize="0.95rem">STAMP #{s.stamp_id}</Typography>
                    <Typography variant="caption" color="text.secondary" display="block">{s.cpid}</Typography>
                    {s.supply > 1 && <Chip label={`Supply: ${s.supply}`} size="small" sx={{ mt: 1 }} />}
                  </Paper>
                </Grid>
              );
            })}
          </Grid>
        )}
      </Box>

      {/* Solana SPL NFTs */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 4) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ◎ Solana NFTs ({solNFTsLoading ? '…' : solNFTs.length})
          <Button size="small" onClick={fetchSolAddress} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          Metaplex NFTs owned by your ICP-derived Solana address
          {derivedSolAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedSolAddr}</span></>}
        </Typography>
        {solNFTsErr && <Typography variant="caption" color="error" display="block" mb={1}>⚠ {solNFTsErr}</Typography>}
        {solNFTsLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={300} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : solNFTs.length === 0 ? (
          <Box py={3}>
            <Typography variant="body2" color="text.secondary">
              {derivedSolAddr ? 'No Metaplex NFTs found at this address.' : 'Connect your wallet to view Solana NFTs.'}
            </Typography>
          </Box>
        ) : (
          <Grid container spacing={2}>
            {solNFTs.map((nft) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={nft.mint}>
                <Card sx={{ background: 'rgba(255,255,255,0.04)', border: '1px solid rgba(255,255,255,0.08)', borderRadius: 3, height: '100%' }}>
                  {nft.image ? (
                    <CardMedia component="img" height="200" image={nft.image}
                      alt={nft.name} sx={{ objectFit: 'cover', borderRadius: '12px 12px 0 0' }}
                      onError={e => { e.target.style.display = 'none'; }} />
                  ) : (
                    <Box sx={{ height: 200, display: 'flex', alignItems: 'center', justifyContent: 'center',
                      bgcolor: 'action.hover', borderRadius: '12px 12px 0 0' }}>
                      <Typography variant="h4">◎</Typography>
                    </Box>
                  )}
                  <CardContent>
                    <Typography variant="subtitle2" fontWeight={700} noWrap>{nft.name || nft.mint}</Typography>
                    {nft.symbol && <Typography variant="caption" color="text.secondary" display="block">{nft.symbol}</Typography>}
                    <Typography variant="caption" color="text.disabled" display="block" sx={{ fontFamily: 'monospace', fontSize: '0.65rem', mt: 0.5 }}
                      title={nft.mint}>{nft.mint.slice(0, 8)}…{nft.mint.slice(-4)}</Typography>
                    <Button
                      size="small" variant="outlined" fullWidth
                      sx={{ mt: 1, borderColor: 'rgba(0,255,163,0.4)', color: '#00ffa3', fontSize: '0.7rem' }}
                      onClick={() => setSolListTarget(nft)}
                    >
                      List for Sale
                    </Button>
                  </CardContent>
                </Card>
              </Grid>
            ))}
          </Grid>
        )}
      </Box>

      {/* ── Escrowed Solana NFTs (seller-path) ───────────────────────────── */}
      {(activeTab === 0 || activeTab === 4) && sellerSolNFTs.length > 0 && (
        <Box mb={5}>
          <Alert severity="warning" sx={{ mb: 2, background: alpha('#9945ff', 0.08), border: `1px solid ${alpha('#9945ff', 0.35)}` }}>
            <Typography variant="body2" fontWeight={700}>🔒 Escrowed Solana NFTs</Typography>
            <Typography variant="caption" color="text.secondary">
              These SPL NFTs are held in your ICP-derived seller escrow address ({sellerSolAddr}) after a cancelled listing.
              Use <strong>Claim Back</strong> to transfer them to any Solana wallet you control.
            </Typography>
          </Alert>
          <Grid container spacing={2}>
            {sellerSolNFTs.map(nft => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={nft.mint}>
                <Card sx={{ background: alpha('#9945ff', 0.06), border: `1px solid ${alpha('#9945ff', 0.35)}`, borderRadius: 3 }}>
                  <CardMedia
                    component="img"
                    image={nft.image || '/placeholder.png'}
                    alt={nft.name}
                    sx={{ height: 180, objectFit: 'cover', borderRadius: '12px 12px 0 0' }}
                    onError={e => { e.target.onerror = null; e.target.src = '/placeholder.png'; }}
                  />
                  <CardContent sx={{ p: 1.5 }}>
                    <Typography variant="body2" fontWeight={700} noWrap>{nft.name || nft.mint}</Typography>
                    <Chip label={`${nft.mint.slice(0, 8)}…`} size="small" sx={{ mt: 0.5, fontFamily: 'monospace', fontSize: '0.65rem' }} />
                    <Button
                      fullWidth
                      size="small"
                      variant="outlined"
                      sx={{ mt: 1.5, color: '#9945ff', borderColor: '#9945ff' }}
                      onClick={() => { setClaimSolOpen(true); setClaimSolNFT(nft); }}
                    >
                      🔓 Claim Back
                    </Button>
                  </CardContent>
                </Card>
              </Grid>
            ))}
          </Grid>
        </Box>
      )}

      {/* Ethereum ERC-721 NFTs */}
      <Box mb={5} sx={{ display: (activeTab === 0 || activeTab === 3) ? '' : 'none' }}>
        <Typography variant="h5" fontWeight={700} mb={1}>
          ⟠ Ethereum NFTs ({ethNFTsLoading ? '…' : ethNFTs.length})
          <Button size="small" onClick={fetchEthNFTs} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
        </Typography>
        <Typography variant="caption" color="text.disabled" display="block" mb={2}>
          ERC-721 tokens owned by your ICP-derived ETH address on Ethereum mainnet
          {derivedEthAddr && <> — <span style={{ fontFamily: 'monospace', fontSize: '0.75em' }}>{derivedEthAddr}</span></>}
        </Typography>
        {ethFetchError && (
          <Typography variant="caption" color="error" display="block" mb={1}>⚠ {ethFetchError}</Typography>
        )}
        {ethNFTsLoading ? (
          <Grid container spacing={2}>
            {Array.from({ length: 3 }).map((_, i) => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
                <Skeleton variant="rectangular" height={300} sx={{ borderRadius: 3 }} />
              </Grid>
            ))}
          </Grid>
        ) : ethNFTs.length === 0 ? (
          <Box py={3}>
            <Typography variant="body2" color="text.disabled">No Ethereum NFTs found for your derived ETH address.</Typography>
          </Box>
        ) : (
          <Grid container spacing={2}>
            {ethNFTs.map(nft => {
              const mockListing = {
                id: nft.token_id,
                seller: principal,
                nftStandard: 'ERC721',
                stdLabel: 'ERC-721 (ETH)',
                collectionId: nft.contract,
                tokenId: nft.token_id,
                price: 0,
                currency: 'ICP',
                royaltyBps: 0,
                status: 'Unlisted',
                listedAt: 0,
                expiresAt: null,
                imageUrl: nft.image ?? nft.token_uri,
                name: `Token #${nft.token_id}`,
              };
              return (
                <Grid item xs={12} sm={6} md={4} lg={3} key={nft.token_id}>
                  <NFTCard listing={mockListing} compact={false} />
                  <Box mt={1}>
                    <Button
                      size="small" variant="contained" color="primary"
                      fullWidth sx={{ fontSize: '0.72rem' }}
                      onClick={() => setEthListTarget(nft)}
                    >
                      List for Sale
                    </Button>
                  </Box>
                </Grid>
              );
            })}
          </Grid>
        )}
      </Box>

      {/* ── Escrowed ETH NFTs (seller-path) ─────────────────────────────── */}
      {(activeTab === 0 || activeTab === 3) && sellerEthNFTs.length > 0 && (
        <Box mb={5}>
          <Alert severity="warning" sx={{ mb: 2, background: alpha('#627eea', 0.08), border: `1px solid ${alpha('#627eea', 0.35)}` }}>
            <Typography variant="body2" fontWeight={700}>🔒 Escrowed Ethereum NFTs</Typography>
            <Typography variant="caption" color="text.secondary">
              These ERC-721s are held in your ICP-derived seller escrow address ({sellerEthAddr}) after a cancelled listing.
              Use <strong>Claim Back</strong> to transfer them to any Ethereum wallet you control.
            </Typography>
          </Alert>
          <Grid container spacing={2}>
            {sellerEthNFTs.map(nft => (
              <Grid item xs={12} sm={6} md={4} lg={3} key={`${nft.contract}:${nft.token_id}`}>
                <Card sx={{ background: alpha('#627eea', 0.06), border: `1px solid ${alpha('#627eea', 0.35)}`, borderRadius: 3 }}>
                  {nft.image ? (
                    <Box component="img" src={nft.image} alt={nft.name}
                      sx={{ width: '100%', height: 160, objectFit: 'cover', borderRadius: '12px 12px 0 0' }}
                      onError={e => { e.target.style.display = 'none'; }} />
                  ) : (
                    <Box sx={{ height: 160, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: 'action.hover', borderRadius: '12px 12px 0 0' }}>
                      <Typography variant="h4">⟠</Typography>
                    </Box>
                  )}
                  <CardContent>
                    <Typography variant="subtitle2" fontWeight={700} noWrap>{nft.name}</Typography>
                    <Typography variant="caption" sx={{ fontFamily: 'monospace', fontSize: '0.65rem', color: '#888', wordBreak: 'break-all' }}>
                      {nft.contract.slice(0, 8)}…{nft.contract.slice(-4)} #{nft.token_id}
                    </Typography>
                    <Chip label="Escrowed" size="small" sx={{ mt: 1, background: alpha('#627eea', 0.15), color: '#627eea', display: 'block' }} />
                    <Button
                      size="small" variant="contained" fullWidth
                      sx={{ mt: 1.5, background: '#627eea', '&:hover': { background: '#4a5fd4' }, fontSize: '0.72rem' }}
                      onClick={() => { setClaimEthNFT(nft); setClaimEthTo(''); setClaimEthResult(null); setClaimEthOpen(true); }}
                    >
                      🔓 Claim Back
                    </Button>
                  </CardContent>
                </Card>
              </Grid>
            ))}
          </Grid>
        </Box>
      )}

      <Divider sx={{ display: (activeTab === 0 || activeTab === 1) ? '' : 'none', borderColor: '#1a2847', mb: 4 }} />

      {(activeTab === 0 || activeTab === 1) && <>
      {/* Owned tokens */}
      <Typography variant="h5" fontWeight={700} mb={2}>
        🎨 My ICP Collection ({loading ? '…' : tokens.length})
        <Button size="small" onClick={fetchTokens} sx={{ ml: 2, fontSize: '0.7rem' }}>↻ Refresh</Button>
      </Typography>

      {loading ? (
        <Grid container spacing={2}>
          {Array.from({ length: 8 }).map((_, i) => (
            <Grid item xs={12} sm={6} md={4} lg={3} key={i}>
              <Skeleton variant="rectangular" height={300} sx={{ borderRadius: 3 }} />
            </Grid>
          ))}
        </Grid>
      ) : tokens.length === 0 ? (
        <Box py={6} display="flex" justifyContent="center">
          <MascotCommentary
            animal="bull"
            context="empty"
            override="No NFTs yet — head to Create to mint your first! 🐂"
          />
        </Box>
      ) : (
        <Grid container spacing={2}>
          {tokens.map(tokenId => {
            const listed = myListings.find(l => l.tokenId === String(tokenId) && l.status === 'Active');
            const mockListing = {
              id: listed ? listed.id : tokenId,
              seller: principal,
              nftStandard: 'ICRC7',
              stdLabel: 'ICRC-7 (ICP)',
              collectionId: ccService.canisterIds().collection,
              tokenId: String(tokenId),
              price: 0,
              currency: 'ICP',
              royaltyBps: 250,
              status: listed ? 'Active' : 'Unlisted',
              listedAt: 0,
              expiresAt: null,
              imageUrl: tokenMeta[tokenId]?.imageUrl ?? null,
              name:     tokenMeta[tokenId]?.name ?? `NFT #${tokenId}`,
            };
            return (
              <Grid item xs={12} sm={6} md={4} lg={3} key={tokenId}>
                <NFTCard listing={mockListing} compact={false} />
                {!listed && (
                  <Box mt={1} display="flex" gap={1}>
                    <Button
                      size="small" variant="contained" color="primary" sx={{ flex: 1, fontSize: '0.72rem' }}
                      onClick={() => setList(tokenId)}
                    >
                      List
                    </Button>
                    <Button
                      size="small" variant="outlined" sx={{ flex: 1, fontSize: '0.72rem' }}
                      onClick={() => setTx(tokenId)}
                    >
                      Transfer
                    </Button>
                  </Box>
                )}
              </Grid>
            );
          })}
        </Grid>
      )}
      </>}

      <ListDialog
        open={listTarget !== null} tokenId={listTarget}
        onClose={() => setList(null)}
        onList={(listingId) => { setList(null); /* refresh listings */ }}
      />
      <ListDialog
        open={ethListTarget !== null}
        tokenId={ethListTarget?.token_id ?? ''}
        collectionId={ethListTarget ? `${ethListTarget.contract}:${derivedEthAddr}` : undefined}
        defaultStandard="ERC721"
        onClose={() => setEthListTarget(null)}
        onList={() => { setEthListTarget(null); fetchEthNFTs(); }}
      />
      <ListDialog
        open={ordinalListTarget !== null}
        tokenId={ordinalListTarget?.inscription_id ?? ''}
        collectionId={derivedBtcAddr ?? undefined}
        defaultStandard="Ordinal"
        onClose={() => setOrdinalListTarget(null)}
        onList={() => { setOrdinalListTarget(null); fetchOrdinals(); }}
      />
      <ListDialog
        open={solListTarget !== null}
        tokenId={solListTarget?.mint ?? ''}
        collectionId={solListTarget ? `${solListTarget.mint}:${derivedSolAddr}` : undefined}
        defaultStandard="SolanaSPL"
        onClose={() => setSolListTarget(null)}
        onList={() => { setSolListTarget(null); fetchSolAddress(); }}
      />
      <TransferDialog
        open={transferTarget !== null} tokenId={transferTarget}
        onClose={() => setTx(null)}
        onTransferred={(id) => { setTx(null); setTokens(prev => prev.filter(t => t !== id)); fetchTokens(); }}
      />

      {/* Claim Back dialog — sweep seller-path escrow ordinal to a user-controlled BTC wallet */}
      <Dialog
        open={claimOpen}
        onClose={() => { setClaimOpen(false); setClaimResult(null); }}
        maxWidth="sm" fullWidth
        PaperProps={{ sx: { background: '#0a1628', border: '1px solid #1a2847' } }}
      >
        <DialogTitle>🔓 Claim Back Ordinal</DialogTitle>
        <DialogContent>
          {claimResult ? (
            <Box>
              <Typography
                color={claimResult.startsWith('Error') ? 'error' : 'success.main'}
                gutterBottom
              >
                {claimResult.startsWith('Error') ? '❌ Failed' : '✅ Transaction broadcast!'}
              </Typography>
              <Box sx={{ background: '#0d1f3c', borderRadius: 1, p: 1.5, fontFamily: 'monospace', wordBreak: 'break-all', fontSize: '0.78rem', color: claimResult.startsWith('Error') ? '#ff6b6b' : '#f7931a' }}>
                {claimResult}
              </Box>
              {!claimResult.startsWith('Error') && (
                <Typography variant="caption" color="text.secondary" display="block" mt={1}>
                  The ordinal will appear in your wallet once confirmed (~10 min).
                </Typography>
              )}
            </Box>
          ) : (
            <Box display="flex" flexDirection="column" gap={2} mt={1}>
              <Typography variant="body2" color="text.secondary">
                This sweeps all UTXOs from your ICP escrow address to your personal Bitcoin wallet.
                Ensure you enter a Bitcoin address you fully control.
              </Typography>
              {claimOrdinal && (
                <Box sx={{ background: alpha('#f7931a', 0.08), border: `1px solid ${alpha('#f7931a', 0.3)}`, borderRadius: 1, p: 1.5 }}>
                  <Typography variant="caption" color="text.secondary" display="block">Inscription</Typography>
                  <Typography variant="body2" fontWeight={700}>#{claimOrdinal.number}</Typography>
                  <Typography variant="caption" sx={{ fontFamily: 'monospace', fontSize: '0.7rem', color: '#888', wordBreak: 'break-all' }}>
                    {claimOrdinal.inscription_id}
                  </Typography>
                </Box>
              )}
              <TextField
                autoFocus fullWidth label="Your Bitcoin address" size="small"
                value={claimTo} onChange={e => setClaimTo(e.target.value)}
                placeholder="bc1q… or bc1p… or 3… or 1…"
              />
              <FormControl size="small" fullWidth>
                <InputLabel>Fee priority</InputLabel>
                <Select value={claimFee} onChange={e => setClaimFee(e.target.value)} label="Fee priority">
                  <MenuItem value="economy">Economy (~1 sat/vB, slower)</MenuItem>
                  <MenuItem value="priority">Priority (~100 sat/vB, fast)</MenuItem>
                </Select>
              </FormControl>
            </Box>
          )}
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => { setClaimOpen(false); setClaimResult(null); }} color="inherit">
            {claimResult ? 'Close' : 'Cancel'}
          </Button>
          {!claimResult && (
            <Button
              variant="contained" color="warning"
              disabled={!claimTo.trim() || claimDoing}
              onClick={async () => {
                setClaimDoing(true);
                try {
                  const txid = await ccService.claimSellerBtc(claimTo.trim(), claimFee);
                  setClaimResult(txid);
                  fetchSellerOrdinals();
                } catch (e) {
                  setClaimResult('Error: ' + (e.message || String(e)));
                }
                setClaimDoing(false);
              }}
              startIcon={claimDoing ? <CircularProgress size={16} color="inherit" /> : null}
            >
              {claimDoing ? 'Broadcasting…' : 'Claim Back'}
            </Button>
          )}
        </DialogActions>
      </Dialog>

      {/* ── Claim ETH NFT dialog ──────────────────────────────────────────── */}
      <Dialog open={claimEthOpen} onClose={() => { setClaimEthOpen(false); setClaimEthResult(null); }} maxWidth="sm" fullWidth>
        <DialogTitle sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          ⟠ Claim Back Escrowed Ethereum NFT
        </DialogTitle>
        <DialogContent dividers>
          {claimEthResult ? (
            <Box>
              <Alert severity={claimEthResult.startsWith('Error') ? 'error' : 'success'} sx={{ wordBreak: 'break-all' }}>
                {claimEthResult}
              </Alert>
              {!claimEthResult.startsWith('Error') && (
                <Typography variant="caption" color="text.secondary" display="block" mt={1}>
                  The NFT transfer will be confirmed on Ethereum mainnet shortly.
                </Typography>
              )}
            </Box>
          ) : (
            <Box display="flex" flexDirection="column" gap={2} mt={1}>
              <Typography variant="body2" color="text.secondary">
                This transfers the ERC-721 token from your ICP-derived seller escrow address to any Ethereum wallet you control.
              </Typography>
              {claimEthNFT && (
                <Box sx={{ background: alpha('#627eea', 0.08), border: `1px solid ${alpha('#627eea', 0.3)}`, borderRadius: 1, p: 1.5 }}>
                  <Typography variant="caption" color="text.secondary" display="block">Contract</Typography>
                  <Typography variant="body2" fontWeight={700} sx={{ fontFamily: 'monospace', fontSize: '0.8rem', wordBreak: 'break-all' }}>{claimEthNFT.contract}</Typography>
                  <Typography variant="caption" color="text.secondary" display="block" mt={1}>Token ID</Typography>
                  <Typography variant="body2" fontWeight={700}>{claimEthNFT.token_id}</Typography>
                </Box>
              )}
              <TextField
                autoFocus fullWidth label="Recipient Ethereum address" size="small"
                value={claimEthTo} onChange={e => setClaimEthTo(e.target.value)}
                placeholder="0x…"
              />
            </Box>
          )}
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => { setClaimEthOpen(false); setClaimEthResult(null); }} color="inherit">
            {claimEthResult ? 'Close' : 'Cancel'}
          </Button>
          {!claimEthResult && (
            <Button
              variant="contained"
              disabled={!claimEthTo.trim() || claimEthDoing}
              sx={{ background: '#627eea' }}
              onClick={async () => {
                setClaimEthDoing(true);
                try {
                  const txHash = await ccService.claimSellerEthNft(claimEthNFT.contract, claimEthNFT.token_id, claimEthTo.trim());
                  setClaimEthResult(txHash);
                  fetchSellerEthNFTs();
                } catch (e) {
                  setClaimEthResult('Error: ' + (e.message || String(e)));
                }
                setClaimEthDoing(false);
              }}
              startIcon={claimEthDoing ? <CircularProgress size={16} color="inherit" /> : null}
            >
              {claimEthDoing ? 'Transferring…' : 'Claim Back'}
            </Button>
          )}
        </DialogActions>
      </Dialog>

      {/* ── Claim SOL NFT dialog ──────────────────────────────────────────── */}
      <Dialog open={claimSolOpen} onClose={() => { setClaimSolOpen(false); setClaimSolResult(null); }} maxWidth="sm" fullWidth>
        <DialogTitle sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
          ◎ Claim Back Escrowed Solana NFT
        </DialogTitle>
        <DialogContent dividers>
          {claimSolResult ? (
            <Box>
              <Alert severity={claimSolResult.startsWith('Error') ? 'error' : 'success'} sx={{ wordBreak: 'break-all' }}>
                {claimSolResult}
              </Alert>
              {!claimSolResult.startsWith('Error') && (
                <Typography variant="caption" color="text.secondary" display="block" mt={1}>
                  The NFT transfer will be confirmed on Solana shortly.
                </Typography>
              )}
            </Box>
          ) : (
            <Box display="flex" flexDirection="column" gap={2} mt={1}>
              <Typography variant="body2" color="text.secondary">
                This transfers the SPL NFT from your ICP-derived seller escrow address to any Solana wallet you control.
              </Typography>
              {claimSolNFT && (
                <Box sx={{ background: alpha('#9945ff', 0.08), border: `1px solid ${alpha('#9945ff', 0.3)}`, borderRadius: 1, p: 1.5 }}>
                  <Typography variant="caption" color="text.secondary" display="block">Mint Address</Typography>
                  <Typography variant="body2" fontWeight={700} sx={{ fontFamily: 'monospace', fontSize: '0.8rem', wordBreak: 'break-all' }}>{claimSolNFT.mint}</Typography>
                  {claimSolNFT.name && <Typography variant="body2" mt={1}>{claimSolNFT.name}</Typography>}
                </Box>
              )}
              <TextField
                autoFocus fullWidth label="Recipient Solana address" size="small"
                value={claimSolTo} onChange={e => setClaimSolTo(e.target.value)}
                placeholder="Any Solana wallet address…"
              />
            </Box>
          )}
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2 }}>
          <Button onClick={() => { setClaimSolOpen(false); setClaimSolResult(null); }} color="inherit">
            {claimSolResult ? 'Close' : 'Cancel'}
          </Button>
          {!claimSolResult && (
            <Button
              variant="contained"
              disabled={!claimSolTo.trim() || claimSolDoing}
              sx={{ background: '#9945ff' }}
              onClick={async () => {
                setClaimSolDoing(true);
                try {
                  const sig = await ccService.claimSellerSolNft(claimSolNFT.mint, claimSolTo.trim());
                  setClaimSolResult(sig);
                  fetchSellerSolNFTs();
                } catch (e) {
                  setClaimSolResult('Error: ' + (e.message || String(e)));
                }
                setClaimSolDoing(false);
              }}
              startIcon={claimSolDoing ? <CircularProgress size={16} color="inherit" /> : null}
            >
              {claimSolDoing ? 'Transferring…' : 'Claim Back'}
            </Button>
          )}
        </DialogActions>
      </Dialog>
    </Container>
  );
}
