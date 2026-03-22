#!/usr/bin/env node
// Resize WLFI.jpeg to PNG assets for the frontend
// Usage: node tools/resize-wlfi-logo.js
// Outputs:
//   src/wlfi_frontend/public/wlfi-logo-128.png  (token metadata logo)
//   src/wlfi_frontend/public/wlfi-logo-512.png  (hero image)

const sharp = require('sharp');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const INPUT = path.join(ROOT, 'WLFI.jpeg');
const PUBLIC = path.join(ROOT, 'src', 'wlfi_frontend', 'public');

async function resize(size) {
  const outPath = path.join(PUBLIC, `wlfi-logo-${size}.png`);
  await sharp(INPUT)
    .resize(size, size, { fit: 'cover', position: 'centre' })
    .png({ compressionLevel: 9, quality: 100 })
    .toFile(outPath);
  console.log(`✓ Created ${outPath}`);
}

(async () => {
  try {
    await resize(128);
    await resize(512);
    console.log('Done.');
  } catch (err) {
    console.error('Error resizing image:', err.message);
    process.exit(1);
  }
})();
