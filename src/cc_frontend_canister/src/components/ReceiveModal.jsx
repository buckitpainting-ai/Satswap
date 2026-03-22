import React, { useEffect, useRef } from 'react';
import {
  Dialog, DialogTitle, DialogContent,
  Box, Button, Typography, IconButton, Stack,
  Divider, Tooltip, Chip,
} from '@mui/material';
import CloseIcon from '@mui/icons-material/Close';
import ContentCopyIcon from '@mui/icons-material/ContentCopy';
import OpenInNewIcon from '@mui/icons-material/OpenInNew';
import QrCode2Icon from '@mui/icons-material/QrCode2';
import { alpha } from '@mui/material/styles';

// ─── Chain config ──────────────────────────────────────────────────────────
const CHAIN_META = {
  ICP:      { label: 'Internet Computer', color: '#00d4ff', symbol: 'ICP',  explorer: addr => `https://dashboard.internetcomputer.org/account/${addr}` },
  BTC:      { label: 'Bitcoin',           color: '#f7931a', symbol: 'BTC',  explorer: addr => `https://mempool.space/address/${addr}` },
  ETH:      { label: 'Ethereum',          color: '#627EEA', symbol: 'ETH',  explorer: addr => `https://etherscan.io/address/${addr}` },
  SOL:      { label: 'Solana',            color: '#9945ff', symbol: 'SOL',  explorer: addr => `https://solscan.io/account/${addr}` },
};

// ─── Minimal QR renderer (no external lib) ────────────────────────────────
// We use the qr-creator script embedded inline or fall back to a placeholder.
// For production a proper library is strongly preferred — here we load
// qrcode-generator from CDN lazily to avoid adding a dependency.
function QRCanvas({ data, color, size = 200 }) {
  const canvasRef = useRef(null);

  useEffect(() => {
    if (!data || !canvasRef.current) return;
    let cancelled = false;

    async function render() {
      // Lazily load qrcode-generator
      if (!window._qrgen) {
        await new Promise((resolve, reject) => {
          const s = document.createElement('script');
          s.src = 'https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js';
          s.onload = resolve;
          s.onerror = reject;
          document.head.appendChild(s);
        });
        window._qrgen = true;
      }
      if (cancelled) return;
      const canvas = canvasRef.current;
      if (!canvas) return;
      canvas.width = size;
      canvas.height = size;
      const ctx = canvas.getContext('2d');
      // Clear previous
      ctx.clearRect(0, 0, size, size);

      // qrcode.js exposes QRCode as a global
      if (window.QRCode) {
        // Temporarily mount into a hidden div
        const div = document.createElement('div');
        div.style.display = 'none';
        document.body.appendChild(div);
        // eslint-disable-next-line no-new
        new window.QRCode(div, {
          text: data,
          width: size,
          height: size,
          colorDark: color || '#000000',
          colorLight: '#ffffff',
          correctLevel: window.QRCode.CorrectLevel.M,
        });
        const img = div.querySelector('img') || div.querySelector('canvas');
        if (img) {
          await new Promise(r => {
            if (img.tagName === 'CANVAS') {
              ctx.drawImage(img, 0, 0, size, size);
              r();
            } else {
              img.onload = () => { ctx.drawImage(img, 0, 0, size, size); r(); };
              img.src = img.src; // trigger if already loaded
            }
          });
        }
        document.body.removeChild(div);
      }
    }

    render().catch(console.error);
    return () => { cancelled = true; };
  }, [data, color, size]);

  return (
    <Box
      sx={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        p: 1.5,
        background: '#ffffff',
        borderRadius: 2,
        boxShadow: `0 0 24px ${alpha(color || '#00d4ff', 0.3)}`,
      }}
    >
      <canvas ref={canvasRef} style={{ display: 'block', borderRadius: 4 }} />
    </Box>
  );
}

// ─── Component ─────────────────────────────────────────────────────────────
/**
 * @param {{ open: boolean, onClose: () => void, chain: string, address: string }} props
 */
export default function ReceiveModal({ open, onClose, chain = 'ICP', address = '' }) {
  const meta = CHAIN_META[chain] || CHAIN_META.ICP;

  async function copyAddress() {
    try {
      await navigator.clipboard.writeText(address);
    } catch {
      // Fallback
      const el = document.createElement('textarea');
      el.value = address;
      document.body.appendChild(el);
      el.select();
      document.execCommand('copy');
      document.body.removeChild(el);
    }
  }

  function openExplorer() {
    window.open(meta.explorer(address), '_blank', 'noopener,noreferrer');
  }

  return (
    <Dialog
      open={open}
      onClose={onClose}
      maxWidth="xs"
      fullWidth
      PaperProps={{
        sx: {
          background: 'linear-gradient(135deg, #0a1628 0%, #0d1f3c 100%)',
          border: '1px solid #1a2847',
          borderRadius: 3,
        },
      }}
    >
      <DialogTitle sx={{ pb: 1 }}>
        <Stack direction="row" alignItems="center" justifyContent="space-between">
          <Stack direction="row" alignItems="center" gap={1}>
            <QrCode2Icon sx={{ color: meta.color }} />
            <Typography variant="h6" fontWeight={700} color="white">
              Receive {meta.symbol}
            </Typography>
            <Chip
              label={meta.label}
              size="small"
              sx={{
                bgcolor: alpha(meta.color, 0.12),
                color: meta.color,
                fontWeight: 600,
                fontSize: '0.7rem',
              }}
            />
          </Stack>
          <IconButton onClick={onClose} size="small" sx={{ color: '#8899aa' }}>
            <CloseIcon />
          </IconButton>
        </Stack>
      </DialogTitle>

      <Divider sx={{ borderColor: '#1a2847' }} />

      <DialogContent>
        <Stack spacing={3} alignItems="center" sx={{ pt: 1 }}>

          {/* QR code */}
          {address ? (
            <QRCanvas data={address} color={meta.color} size={200} />
          ) : (
            <Box
              sx={{
                width: 200, height: 200,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
                background: alpha(meta.color, 0.05),
                borderRadius: 2,
                border: `1px dashed ${alpha(meta.color, 0.3)}`,
              }}
            >
              <Typography color="#556677" variant="body2">Loading address…</Typography>
            </Box>
          )}

          {/* Address display */}
          <Box
            sx={{
              width: '100%',
              p: 1.5,
              background: alpha(meta.color, 0.05),
              border: `1px solid ${alpha(meta.color, 0.2)}`,
              borderRadius: 2,
            }}
          >
            <Typography
              variant="body2"
              sx={{
                fontFamily: 'monospace',
                wordBreak: 'break-all',
                color: meta.color,
                textAlign: 'center',
                fontSize: '0.75rem',
                lineHeight: 1.6,
              }}
            >
              {address || '—'}
            </Typography>
          </Box>

          {/* Action buttons */}
          <Stack direction="row" gap={1.5} width="100%">
            <Tooltip title="Copy address">
              <Button
                fullWidth
                variant="outlined"
                onClick={copyAddress}
                startIcon={<ContentCopyIcon />}
                disabled={!address}
                sx={{
                  borderColor: '#1a2847',
                  color: meta.color,
                  '&:hover': { borderColor: meta.color, background: alpha(meta.color, 0.08) },
                }}
              >
                Copy
              </Button>
            </Tooltip>
            <Tooltip title="View on explorer">
              <Button
                fullWidth
                variant="outlined"
                onClick={openExplorer}
                startIcon={<OpenInNewIcon />}
                disabled={!address}
                sx={{
                  borderColor: '#1a2847',
                  color: '#8899aa',
                  '&:hover': { borderColor: '#8899aa', background: alpha('#8899aa', 0.08) },
                }}
              >
                Explorer
              </Button>
            </Tooltip>
          </Stack>

          <Typography variant="caption" color="#556677" sx={{ textAlign: 'center', px: 1 }}>
            Only send {meta.symbol} and {meta.label}-compatible tokens to this address.
            Sending other assets may result in permanent loss.
          </Typography>

        </Stack>
      </DialogContent>
    </Dialog>
  );
}
