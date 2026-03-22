import React, { useState, useMemo } from 'react';
import {
  Dialog, DialogTitle, DialogContent, TextField, Box, Typography,
  List, ListItemButton, ListItemAvatar, ListItemText, Avatar,
  InputAdornment, Chip, IconButton, Divider,
} from '@mui/material';
import SearchIcon from '@mui/icons-material/Search';
import CloseIcon from '@mui/icons-material/Close';

// ── Token catalogue ────────────────────────────────────────────────────────────
const SWAP_TOKENS = {
  'ICP Chain-Key': [
    { symbol: 'ICP',    name: 'Internet Computer',    decimals: 8,  logoUrl: 'https://cryptologos.cc/logos/internet-computer-icp-logo.png' },
    { symbol: 'ckBTC',  name: 'Chain-Key Bitcoin',    decimals: 8,  logoUrl: 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/ckbtc_token_logo_1678464958' },
    { symbol: 'ckETH',  name: 'Chain-Key Ethereum',   decimals: 18, logoUrl: 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/cketh_token_logo_1678464958' },
    { symbol: 'ckUSDC', name: 'Chain-Key USD Coin',   decimals: 6,  logoUrl: 'https://cryptologos.cc/logos/usd-coin-usdc-logo.png' },
    { symbol: 'ckUSDT', name: 'Chain-Key Tether',     decimals: 6,  logoUrl: 'https://cryptologos.cc/logos/tether-usdt-logo.png' },
    { symbol: 'ckSOL',  name: 'Chain-Key Solana',     decimals: 9,  logoUrl: 'https://cryptologos.cc/logos/solana-sol-logo.png' },
    { symbol: 'ckLTC',  name: 'Chain-Key Litecoin',   decimals: 8,  logoUrl: 'https://cryptologos.cc/logos/litecoin-ltc-logo.png' },
    { symbol: 'ckLINK', name: 'Chain-Key Chainlink',  decimals: 18, logoUrl: 'https://cryptologos.cc/logos/chainlink-link-logo.png' },
    { symbol: 'ckWBTC', name: 'Chain-Key Wrapped BTC', decimals: 8, logoUrl: 'https://cryptologos.cc/logos/wrapped-bitcoin-wbtc-logo.png' },
    { symbol: 'ckUNI',  name: 'Chain-Key Uniswap',    decimals: 18, logoUrl: 'https://cryptologos.cc/logos/uniswap-uni-logo.png' },
    { symbol: 'ckPEPE', name: 'Chain-Key PEPE',        decimals: 18, logoUrl: '' },
    { symbol: 'ckSHIB', name: 'Chain-Key Shiba Inu',   decimals: 18, logoUrl: 'https://cryptologos.cc/logos/shiba-inu-shib-logo.png' },
    { symbol: 'ckDOGE', name: 'Chain-Key Dogecoin',    decimals: 8,  logoUrl: 'https://cryptologos.cc/logos/dogecoin-doge-logo.png' },
  ],
  'ICP SNS / DAO': [
    { symbol: 'POLY',    name: 'Polyglot',            decimals: 8,  logoUrl: '' },
    { symbol: 'CREATION',name: '$CREATION',           decimals: 8,  logoUrl: '' },
    { symbol: 'WLFI',    name: 'World Liberty Fi',    decimals: 8,  logoUrl: '' },
    { symbol: 'CHAT',    name: 'OpenChat',            decimals: 8,  logoUrl: 'https://dfinity-dashboard-assets.dashboard.internetcomputer.org/snses/3e3x2-xyaaa-aaaaq-aaalq-cai/logo_1750088799' },
    { symbol: 'OGY',     name: 'ORIGYN',              decimals: 8,  logoUrl: '' },
    { symbol: 'BOOM',    name: 'BOOM DAO',            decimals: 8,  logoUrl: '' },
    { symbol: 'GOLDAO',  name: 'Gold DAO',            decimals: 8,  logoUrl: '' },
    { symbol: 'NTN',     name: 'Neutrinite',          decimals: 8,  logoUrl: '' },
    { symbol: 'WTN',     name: 'WaterNeuron',         decimals: 8,  logoUrl: '' },
    { symbol: 'ICS',     name: 'ICPSwap Token',       decimals: 8,  logoUrl: '' },
    { symbol: 'KONG',    name: 'KongSwap',            decimals: 8,  logoUrl: '' },
    { symbol: 'SNEED',   name: 'Sneed DAO',           decimals: 8,  logoUrl: '' },
    { symbol: 'PANDA',   name: 'ICPanda',             decimals: 8,  logoUrl: '' },
    { symbol: 'DKP',     name: 'Dragginz',            decimals: 8,  logoUrl: '' },
    { symbol: 'DCD',     name: 'DecideAI',            decimals: 8,  logoUrl: '' },
    { symbol: 'ICL',     name: 'ICLighthouse',        decimals: 8,  logoUrl: '' },
    { symbol: 'ELNA',    name: 'ELNA AI',             decimals: 8,  logoUrl: '' },
    { symbol: 'NFIDW',   name: 'NFID Wallet',        decimals: 8,  logoUrl: '' },
    { symbol: 'WELL',    name: 'FomoWell',            decimals: 8,  logoUrl: '' },
    { symbol: 'TACO',    name: 'TACO DAO',            decimals: 8,  logoUrl: '' },
    { symbol: 'KINIC',   name: 'Kinic',               decimals: 8,  logoUrl: '' },
    { symbol: 'NEXUS',   name: 'NexusAI',             decimals: 8,  logoUrl: '' },
    { symbol: 'NEXUSD',  name: 'NexusStable',         decimals: 8,  logoUrl: '' },
    { symbol: 'SYNAPSES',name: 'Synapses',            decimals: 8,  logoUrl: '' },
  ],
  'Solana SPL': [
    { symbol: 'JUP',      name: 'Jupiter',         decimals: 6, logoUrl: 'https://static.jup.ag/jup/icon.png' },
    { symbol: 'BONK',     name: 'Bonk',            decimals: 5, logoUrl: 'https://arweave.net/hQiPZOsRZXGXBJd_82PhVdlM_hABBTpVWsXlkEo8g8w?ext=png' },
    { symbol: 'WIF',      name: 'dogwifhat',       decimals: 6, logoUrl: '' },
    { symbol: 'RAY',      name: 'Raydium',         decimals: 6, logoUrl: 'https://raydium.io/favicon.ico' },
    { symbol: 'USDC',     name: 'USD Coin',        decimals: 6, logoUrl: 'https://cryptologos.cc/logos/usd-coin-usdc-logo.png' },
    { symbol: 'USDT',     name: 'Tether USD',      decimals: 6, logoUrl: 'https://cryptologos.cc/logos/tether-usdt-logo.png' },
    { symbol: 'PYTH',     name: 'Pyth Network',    decimals: 6, logoUrl: '' },
    { symbol: 'ORCA',     name: 'Orca',            decimals: 6, logoUrl: '' },
    { symbol: 'JTO',      name: 'Jito',            decimals: 9, logoUrl: '' },
    { symbol: 'POPCAT',   name: 'POPCAT',          decimals: 9, logoUrl: '' },
    { symbol: 'FARTCOIN', name: 'Fartcoin',        decimals: 6, logoUrl: '' },
    { symbol: 'TRUMP',    name: 'TRUMP',           decimals: 6, logoUrl: '' },
    { symbol: 'MELANIA',  name: 'MELANIA',         decimals: 6, logoUrl: '' },
    { symbol: 'AI16Z',    name: 'ai16z',           decimals: 6, logoUrl: '' },
    { symbol: 'PENGU',    name: 'Pudgy Penguins',  decimals: 6, logoUrl: '' },
    { symbol: 'PNUT',     name: 'Peanut',          decimals: 6, logoUrl: '' },
    { symbol: 'CHILLGUY', name: 'Chill Guy',       decimals: 6, logoUrl: '' },
    { symbol: 'MOODENG',  name: 'Moo Deng',        decimals: 6, logoUrl: '' },
    { symbol: 'GIGACHAD', name: 'Gigachad',        decimals: 6, logoUrl: '' },
    { symbol: 'GOAT',     name: 'Goat',            decimals: 6, logoUrl: '' },
    { symbol: 'ZEREBRO',  name: 'Zerebro',         decimals: 6, logoUrl: '' },
    { symbol: 'GRIFFAIN', name: 'Griffain',        decimals: 6, logoUrl: '' },
    { symbol: 'SIGMA',    name: 'Sigma',           decimals: 6, logoUrl: '' },
    { symbol: 'DOGGO',    name: 'Doggo',           decimals: 6, logoUrl: '' },
  ],
  'Ethereum ERC-20': [
    { symbol: 'ETH',    name: 'Ethereum',          decimals: 18, logoUrl: 'https://cryptologos.cc/logos/ethereum-eth-logo.png' },
    { symbol: 'USDT',   name: 'Tether USD',        decimals: 6,  logoUrl: 'https://cryptologos.cc/logos/tether-usdt-logo.png' },
    { symbol: 'USDC',   name: 'USD Coin',          decimals: 6,  logoUrl: 'https://cryptologos.cc/logos/usd-coin-usdc-logo.png' },
    { symbol: 'WBTC',   name: 'Wrapped Bitcoin',   decimals: 8,  logoUrl: 'https://cryptologos.cc/logos/wrapped-bitcoin-wbtc-logo.png' },
    { symbol: 'LINK',   name: 'Chainlink',         decimals: 18, logoUrl: 'https://cryptologos.cc/logos/chainlink-link-logo.png' },
    { symbol: 'UNI',    name: 'Uniswap',           decimals: 18, logoUrl: 'https://cryptologos.cc/logos/uniswap-uni-logo.png' },
    { symbol: 'PEPE',   name: 'PEPE',              decimals: 18, logoUrl: '' },
    { symbol: 'SHIB',   name: 'Shiba Inu',         decimals: 18, logoUrl: 'https://cryptologos.cc/logos/shiba-inu-shib-logo.png' },
    { symbol: 'POL',    name: 'Polygon',           decimals: 18, logoUrl: 'https://cryptologos.cc/logos/polygon-matic-logo.png' },
    { symbol: 'ARB',    name: 'Arbitrum',          decimals: 18, logoUrl: 'https://cryptologos.cc/logos/arbitrum-arb-logo.png' },
    { symbol: 'AAVE',   name: 'Aave',              decimals: 18, logoUrl: 'https://cryptologos.cc/logos/aave-aave-logo.png' },
    { symbol: 'MKR',    name: 'Maker',             decimals: 18, logoUrl: 'https://cryptologos.cc/logos/maker-mkr-logo.png' },
    { symbol: 'LDO',    name: 'Lido DAO',          decimals: 18, logoUrl: '' },
    { symbol: 'ENS',    name: 'Ethereum Name Svc', decimals: 18, logoUrl: 'https://cryptologos.cc/logos/ethereum-name-service-ens-logo.png' },
    { symbol: 'CRV',    name: 'Curve DAO',         decimals: 18, logoUrl: 'https://cryptologos.cc/logos/curve-dao-token-crv-logo.png' },
    { symbol: 'IMX',    name: 'Immutable X',       decimals: 18, logoUrl: 'https://cryptologos.cc/logos/immutable-x-imx-logo.png' },
    { symbol: 'GRT',    name: 'The Graph',         decimals: 18, logoUrl: 'https://cryptologos.cc/logos/the-graph-grt-logo.png' },
    { symbol: 'SNX',    name: 'Synthetix',         decimals: 18, logoUrl: 'https://cryptologos.cc/logos/synthetix-network-token-snx-logo.png' },
    { symbol: '1INCH',  name: '1inch',             decimals: 18, logoUrl: '' },
    { symbol: 'BAT',    name: 'Basic Attention',   decimals: 18, logoUrl: 'https://cryptologos.cc/logos/basic-attention-token-bat-logo.png' },
    { symbol: 'COMP',   name: 'Compound',          decimals: 18, logoUrl: 'https://cryptologos.cc/logos/compound-comp-logo.png' },
    { symbol: 'SAND',   name: 'The Sandbox',       decimals: 18, logoUrl: 'https://cryptologos.cc/logos/the-sandbox-sand-logo.png' },
    { symbol: 'MANA',   name: 'Decentraland',      decimals: 18, logoUrl: 'https://cryptologos.cc/logos/decentraland-mana-logo.png' },
    { symbol: 'APE',    name: 'ApeCoin',           decimals: 18, logoUrl: 'https://cryptologos.cc/logos/apecoin-ape-logo.png' },
    { symbol: 'DYDX',   name: 'dYdX',             decimals: 18, logoUrl: '' },
    { symbol: 'RNDR',   name: 'Render',            decimals: 18, logoUrl: 'https://cryptologos.cc/logos/render-rndr-logo.png' },
  ],
  'Bitcoin Runes': [
    { symbol: 'BTC',       tokenId: 'BTC',           name: 'Bitcoin (native)',          decimals: 8, logoUrl: 'https://cryptologos.cc/logos/bitcoin-btc-logo.png' },
    { symbol: 'DOG',       tokenId: '840000:3',       name: 'DOG•GO•TO•THE•MOON',       decimals: 5, logoUrl: '' },
    { symbol: 'RSIC',      tokenId: '840000:28',      name: 'RSIC•GENESIS•RUNE',         decimals: 5, logoUrl: '' },
    { symbol: 'FEHU',      tokenId: '840000:1',       name: 'Z•Z•Z•Z•Z•FEHU•Z•Z•Z•Z•Z',  decimals: 0, logoUrl: '' },
    { symbol: 'UNCOMMGDS', tokenId: '1:0',            name: 'UNCOMMON•GOODS',            decimals: 0, logoUrl: '' },
    { symbol: 'NTESLA',    tokenId: '844462:155',     name: 'NIKOLA•TESLA•GOD',           decimals: 0, logoUrl: '' },
    { symbol: 'SWAPNET',   tokenId: '840785:435',     name: 'BITCOIN•SWAP•NET',           decimals: 8, logoUrl: '' },
    { symbol: 'RUNI',      tokenId: '840035:1060',    name: 'RUNI•RUNI•RUNI•RUNI',       decimals: 0, logoUrl: '' },
    { symbol: 'DGBTC',     tokenId: '846326:1291',    name: 'DIGIBYTE•BITCOIN',           decimals: 0, logoUrl: '' },
  ],
  'Bitcoin BRC-20': [
    { symbol: 'ORDI', tokenId: 'ORDI', name: 'Ordinals', decimals: 18, logoUrl: '' },
    { symbol: 'SATS', tokenId: 'SATS', name: 'Satoshis', decimals: 18, logoUrl: '' },
    { symbol: 'RATS', tokenId: 'RATS', name: 'Rats',     decimals: 18, logoUrl: '' },
    { symbol: 'MEME', tokenId: 'MEME', name: 'Meme',     decimals: 18, logoUrl: '' },
    { symbol: 'NALS', tokenId: 'NALS', name: 'Nals',     decimals: 18, logoUrl: '' },
  ],
};

const GROUP_COLORS = {
  'ICP Chain-Key':    '#29ABE2',
  'ICP SNS / DAO':    '#00d4ff',
  'Solana SPL':       '#9945ff',
  'Ethereum ERC-20':  '#627EEA',
  'Bitcoin Runes':    '#f7931a',
  'Bitcoin BRC-20':   '#e3742f',
};

function TokenAvatar({ symbol, logoUrl }) {
  const [failed, setFailed] = React.useState(false);
  if (logoUrl && !failed) {
    return (
      <Avatar src={logoUrl} onError={() => setFailed(true)}
        sx={{ width: 32, height: 32, bgcolor: 'transparent' }} />
    );
  }
  return (
    <Avatar sx={{ width: 32, height: 32, bgcolor: '#1a2847', fontSize: 11, fontWeight: 700 }}>
      {symbol.slice(0, 3)}
    </Avatar>
  );
}

export default function SwapTokenSelectModal({ open, onClose, onSelect, excludeToken, title }) {
  const [search, setSearch] = useState('');

  const filtered = useMemo(() => {
    const q = search.toLowerCase();
    const result = {};
    for (const [group, tokens] of Object.entries(SWAP_TOKENS)) {
      const matches = tokens.filter(t =>
        t.symbol.toLowerCase().includes(q) ||
        t.name.toLowerCase().includes(q)
      ).filter(t => t.symbol !== excludeToken);
      if (matches.length) result[group] = matches;
    }
    return result;
  }, [search, excludeToken]);

  return (
    <Dialog open={open} onClose={onClose} fullWidth maxWidth="xs"
      PaperProps={{ sx: { bgcolor: '#0d1b2a', border: '1px solid #1a2847', borderRadius: 3, maxHeight: '80vh' } }}>
      <DialogTitle sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', pb: 1 }}>
        <Typography fontWeight={700}>{title || 'Select Token'}</Typography>
        <IconButton size="small" onClick={onClose}><CloseIcon fontSize="small" /></IconButton>
      </DialogTitle>
      <Box px={2} pb={1}>
        <TextField size="small" fullWidth placeholder="Search by name or symbol…"
          value={search} onChange={e => setSearch(e.target.value)} autoFocus
          InputProps={{ startAdornment: <InputAdornment position="start"><SearchIcon fontSize="small" /></InputAdornment> }}
          sx={{ '& .MuiOutlinedInput-root': { borderRadius: 2 } }} />
      </Box>
      <DialogContent sx={{ pt: 0, px: 1 }}>
        {Object.entries(filtered).map(([group, tokens]) => (
          <Box key={group} mb={1}>
            <Box px={1.5} py={0.5} display="flex" alignItems="center" gap={1}>
              <Box sx={{ width: 8, height: 8, borderRadius: '50%', bgcolor: GROUP_COLORS[group] }} />
              <Typography variant="caption" color="text.secondary" fontWeight={700} letterSpacing={1} textTransform="uppercase">
                {group}
              </Typography>
            </Box>
            <List dense disablePadding>
              {tokens.map(token => (
                <ListItemButton key={token.symbol} onClick={() => { onSelect(token.symbol, token.tokenId ?? token.symbol); onClose(); }}
                  sx={{ borderRadius: 2, mx: 0.5, '&:hover': { bgcolor: 'rgba(0,212,255,0.06)' } }}>
                  <ListItemAvatar sx={{ minWidth: 44 }}>
                    <TokenAvatar symbol={token.symbol} logoUrl={token.logoUrl} />
                  </ListItemAvatar>
                  <ListItemText
                    primary={<Typography fontWeight={700} fontSize={14}>{token.symbol}</Typography>}
                    secondary={<Typography variant="caption" color="text.secondary">{token.name}</Typography>}
                  />
                  <Chip label={group.split(' ')[0]} size="small"
                    sx={{ fontSize: 10, height: 18, bgcolor: 'rgba(255,255,255,0.06)', color: GROUP_COLORS[group] }} />
                </ListItemButton>
              ))}
            </List>
            <Divider sx={{ borderColor: '#1a2847', mt: 0.5 }} />
          </Box>
        ))}
        {Object.keys(filtered).length === 0 && (
          <Box py={4} textAlign="center">
            <Typography color="text.secondary" variant="body2">No tokens found for "{search}"</Typography>
          </Box>
        )}
      </DialogContent>
    </Dialog>
  );
}
