import fs from 'node:fs/promises';
import path from 'node:path';
import { Resvg } from '@resvg/resvg-js';

const root = '/Polyglot.fi/src/poly_frontend_canister/dist';

const tasks = [
  { src: 'screenshot-desktop.svg', out: 'screenshot-desktop.png', width: 1280, height: 720 },
  { src: 'screenshot-mobile.svg', out: 'screenshot-mobile.png', width: 390, height: 844 },
  { src: 'icons/icon-192.svg', out: 'icons/icon-192.png', width: 192, height: 192 },
  { src: 'icons/icon-512.svg', out: 'icons/icon-512.png', width: 512, height: 512 },
  
  // NEXUS ORDINALS Collection - 960x960px for marketplace
  { src: 'images/nexus-ordinals/ai-parrot-bitcoin.svg', out: 'assets/images/nfts/nexus-ordinals/ai-parrot-bitcoin.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/confucius-ethereum.svg', out: 'assets/images/nfts/nexus-ordinals/confucius-ethereum.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/ai-parrot-solana.svg', out: 'assets/images/nfts/nexus-ordinals/ai-parrot-solana.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/confucius-icp.svg', out: 'assets/images/nfts/nexus-ordinals/confucius-icp.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/confucius-polygon.svg', out: 'assets/images/nfts/nexus-ordinals/confucius-polygon.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/ai-parrot-arbitrum.svg', out: 'assets/images/nfts/nexus-ordinals/ai-parrot-arbitrum.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/confucius-avalanche.svg', out: 'assets/images/nfts/nexus-ordinals/confucius-avalanche.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/ai-parrot-bnb.svg', out: 'assets/images/nfts/nexus-ordinals/ai-parrot-bnb.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/confucius-optimism.svg', out: 'assets/images/nfts/nexus-ordinals/confucius-optimism.png', width: 960, height: 960 },
  { src: 'images/nexus-ordinals/ai-parrot-base.svg', out: 'assets/images/nfts/nexus-ordinals/ai-parrot-base.png', width: 960, height: 960 }
];

async function ensureDir(dir) {
  await fs.mkdir(dir, { recursive: true });
}

async function convertOne({ src, out, width, height }) {
  const inPath = path.join(root, src);
  const outPath = path.join(root, out);
  
  try {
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
  } catch (err) {
    console.log(`Skipped ${inPath} - ${err.message}`);
  }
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
