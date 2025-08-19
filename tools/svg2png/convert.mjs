import fs from 'node:fs/promises';
import path from 'node:path';
import { Resvg } from '@resvg/resvg-js';

const root = '/Polyglot.fi/src/poly_frontend_canister/dist';

const tasks = [
  { src: 'screenshot-desktop.svg', out: 'screenshot-desktop.png', width: 1280, height: 720 },
  { src: 'screenshot-mobile.svg', out: 'screenshot-mobile.png', width: 390, height: 844 },
  { src: 'icons/icon-192.svg', out: 'icons/icon-192.png', width: 192, height: 192 },
  { src: 'icons/icon-512.svg', out: 'icons/icon-512.png', width: 512, height: 512 }
];

async function ensureDir(dir) {
  await fs.mkdir(dir, { recursive: true });
}

async function convertOne({ src, out, width, height }) {
  const inPath = path.join(root, src);
  const outPath = path.join(root, out);
  await ensureDir(path.dirname(outPath));
  const svg = await fs.readFile(inPath, 'utf8');
  const resvg = new Resvg(svg, {
    fitTo: { mode: 'width', value: width },
    background: 'rgba(10,10,10,0)'
  });
  const rendered = resvg.render();
  const pngData = rendered.asPng();
  // Note: for exact height control, we rely on viewBox; our SVGs match target aspect ratios.
  await fs.writeFile(outPath, pngData);
  console.log(`Created ${outPath}`);
}

try {
  for (const t of tasks) {
    await convertOne(t);
  }
  console.log('All PNGs created.');
} catch (err) {
  console.error('Conversion failed:', err);
  process.exit(1);
}
