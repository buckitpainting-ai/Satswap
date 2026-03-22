import { createTheme, alpha } from '@mui/material/styles';

const CYAN   = '#00d4ff';
const ORANGE = '#f7931a';
const BG     = '#050d1a';
const PAPER  = '#0a1628';
const BORDER = '#1a2847';

const theme = createTheme({
  palette: {
    mode: 'dark',
    primary:    { main: CYAN,   light: '#33dcff', dark: '#00a8cc', contrastText: '#000' },
    secondary:  { main: ORANGE, light: '#f9ab4b', dark: '#c4730f', contrastText: '#000' },
    background: { default: BG, paper: PAPER },
    divider:    BORDER,
    text: {
      primary:   '#e8f4fd',
      secondary: '#7ea8c9',
      disabled:  '#3a5070',
    },
    btc:     { main: ORANGE },
    eth:     { main: '#627eea' },
    solana:  { main: '#9945ff' },
    icp:     { main: CYAN },
  },
  typography: {
    fontFamily: '"Inter", "Segoe UI", system-ui, sans-serif',
    h1: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 800 },
    h2: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 700 },
    h3: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 700 },
    h4: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    h5: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
    h6: { fontFamily: '"Space Grotesk", sans-serif', fontWeight: 600 },
  },
  shape: { borderRadius: 12 },
  components: {
    MuiCssBaseline: {
      styleOverrides: {
        '::-webkit-scrollbar': { width: 6 },
        '::-webkit-scrollbar-track': { background: BG },
        '::-webkit-scrollbar-thumb': { background: BORDER, borderRadius: 3 },
        '::selection': { background: alpha(CYAN, 0.25) },
      },
    },
    MuiCard: {
      styleOverrides: {
        root: {
          backgroundImage: 'none',
          border: `1px solid ${BORDER}`,
          transition: 'border-color 0.2s, box-shadow 0.2s',
          '&:hover': {
            borderColor: alpha(CYAN, 0.4),
            boxShadow: `0 0 24px ${alpha(CYAN, 0.12)}`,
          },
        },
      },
    },
    MuiButton: {
      styleOverrides: {
        root: { textTransform: 'none', fontWeight: 600, letterSpacing: 0.3 },
        containedPrimary: {
          background: `linear-gradient(135deg, ${CYAN} 0%, #0099bb 100%)`,
          color: '#000',
          boxShadow: `0 0 16px ${alpha(CYAN, 0.35)}`,
          '&:hover': { boxShadow: `0 0 28px ${alpha(CYAN, 0.55)}` },
        },
        containedSecondary: {
          background: `linear-gradient(135deg, ${ORANGE} 0%, #d4780e 100%)`,
          color: '#000',
          boxShadow: `0 0 16px ${alpha(ORANGE, 0.35)}`,
          '&:hover': { boxShadow: `0 0 28px ${alpha(ORANGE, 0.55)}` },
        },
        outlinedPrimary: {
          borderColor: alpha(CYAN, 0.5),
          '&:hover': { borderColor: CYAN, background: alpha(CYAN, 0.06) },
        },
      },
    },
    MuiChip: {
      styleOverrides: {
        root: { fontWeight: 600 },
      },
    },
    MuiTextField: {
      styleOverrides: {
        root: {
          '& .MuiOutlinedInput-root': {
            '& fieldset': { borderColor: BORDER },
            '&:hover fieldset': { borderColor: alpha(CYAN, 0.4) },
            '&.Mui-focused fieldset': { borderColor: CYAN },
          },
        },
      },
    },
    MuiPaper: {
      styleOverrides: {
        root: { backgroundImage: 'none' },
      },
    },
    MuiDivider: {
      styleOverrides: { root: { borderColor: BORDER } },
    },
  },
});

// Convenience neon glow for headings
export const neonText = (color = CYAN) => ({
  color,
  textShadow: `0 0 20px ${alpha(color, 0.6)}, 0 0 40px ${alpha(color, 0.3)}`,
});

export default theme;
