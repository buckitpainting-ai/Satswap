/**
 * Genesis Bull NFT Mint Script
 * Mints "Tavern Bull — Genesis #001" to the specified recipient on IC mainnet.
 *
 * Steps:
 *  1. Upload bull2.jpg to the cc_asset_canister
 *  2. Mint the NFT with full metadata on the cc_collection_canister
 *  3. Verify on-chain ownership
 */

import { Actor, HttpAgent } from '@dfinity/agent';
import { IDL }              from '@dfinity/candid';
import { Principal }        from '@dfinity/principal';
import { Secp256k1KeyIdentity } from '@dfinity/identity';
import { createHash }       from 'crypto';
import { readFileSync }     from 'fs';
import { homedir }          from 'os';

// ─── Constants ───────────────────────────────────────────────────────────────

const RECIPIENT     = 'tkswl-padja-vssmr-k2clq-taga7-e7pdu-lsxbp-st2e7-e3q6w-f6czm-oqe';
const COLLECTION_ID = 'ytozn-4iaaa-aaaan-q46qa-cai';
const ASSET_ID      = '5iuf4-2yaaa-aaaan-q46pa-cai';
const ASSET_KEY     = 'genesis/tavern-bull-001.jpg';
const IMAGE_URL     = `https://${ASSET_ID}.raw.icp0.io/${ASSET_KEY}`;
const BULL_PATH     = '/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots/bull2.jpg';
const PEM_PATH      = `${homedir()}/.config/dfx/identity/genesis_minter/identity.pem`;
const IC_HOST       = 'https://icp0.io';

// Max chunk size (1.99 MB in bytes – matches cc_asset_canister limit)
const CHUNK_SIZE    = 1_990_000;

// ─── IDL Factories ───────────────────────────────────────────────────────────

const collectionIDL = ({ IDL }) => {
  const Account       = IDL.Record({ owner: IDL.Principal, subaccount: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const MetadataValue = IDL.Variant({ Text: IDL.Text, Nat: IDL.Nat, Int: IDL.Int, Blob: IDL.Vec(IDL.Nat8) });
  const NFTMetadata   = IDL.Record({
    name:        IDL.Text,
    description: IDL.Text,
    image:       IDL.Text,
    attributes:  IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue)),
    dynamicUrl:  IDL.Opt(IDL.Text),
  });
  const MintArg    = IDL.Record({ to: Account, token_id: IDL.Opt(IDL.Nat), metadata: NFTMetadata, memo: IDL.Opt(IDL.Vec(IDL.Nat8)) });
  const MintResult = IDL.Variant({ ok: IDL.Nat, err: IDL.Text });
  return IDL.Service({
    mint:              IDL.Func([MintArg], [MintResult], []),
    adminMint:         IDL.Func([MintArg, IDL.Nat], [MintResult], []),
    getMintPrice:      IDL.Func([], [IDL.Nat], ['query']),
    icrc7_total_supply:IDL.Func([], [IDL.Nat], ['query']),
    icrc7_owner_of:    IDL.Func([IDL.Vec(IDL.Nat)], [IDL.Vec(IDL.Opt(Account))], ['query']),
    icrc7_token_metadata: IDL.Func(
      [IDL.Vec(IDL.Nat)],
      [IDL.Vec(IDL.Opt(IDL.Vec(IDL.Tuple(IDL.Text, MetadataValue))))],
      ['query']
    ),
  });
};

const assetIDL = ({ IDL }) => {
  const Res = IDL.Variant({ ok: IDL.Null, err: IDL.Text });
  return IDL.Service({
    initUpload:     IDL.Func([IDL.Text, IDL.Text, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Nat8)], [Res], []),
    uploadChunk:    IDL.Func([IDL.Text, IDL.Nat, IDL.Vec(IDL.Nat8)], [Res], []),
    finalizeUpload: IDL.Func([IDL.Text], [Res], []),
    getAssetMetadata: IDL.Func(
      [IDL.Text],
      [IDL.Opt(IDL.Record({ contentType: IDL.Text, totalBytes: IDL.Nat, sha256: IDL.Vec(IDL.Nat8) }))],
      ['query']
    ),
  });
};

// ─── Helpers ─────────────────────────────────────────────────────────────────

function checkResult(result, label) {
  if ('err' in result) throw new Error(`${label} failed: ${result.err}`);
}

function sleep(ms) {
  return new Promise(r => setTimeout(r, ms));
}

// ─── Main ─────────────────────────────────────────────────────────────────────

async function main() {
  // --- Load identity ---
  console.log('Loading genesis_minter identity from PEM...');
  const pem      = readFileSync(PEM_PATH, 'utf8');
  const identity = Secp256k1KeyIdentity.fromPem(pem);
  console.log('  Caller principal:', identity.getPrincipal().toText());

  // --- Create agent ---
  const agent = new HttpAgent({ identity, host: IC_HOST });
  // Do NOT call fetchRootKey() on mainnet

  // --- Create actors ---
  const collection = Actor.createActor(collectionIDL, { agent, canisterId: COLLECTION_ID });
  const assetActor = Actor.createActor(assetIDL,      { agent, canisterId: ASSET_ID });

  // ── Step 1: Check mint price ────────────────────────────────────────────────
  console.log('\n[0/3] Pre-flight checks...');
  const mintPrice   = await collection.getMintPrice();
  const totalSupply = await collection.icrc7_total_supply();
  console.log(`  Mint price   : ${mintPrice} (must be 0)`);
  console.log(`  Total supply : ${totalSupply}`);
  if (mintPrice !== 0n) throw new Error('Mint price is not 0 — aborting.');

  // ── Step 2: Upload image ────────────────────────────────────────────────────
  console.log('\n[1/3] Uploading bull2.jpg to cc_asset_canister...');
  const fileBytes = readFileSync(BULL_PATH);
  const sha256    = new Uint8Array(createHash('sha256').update(fileBytes).digest());
  const totalSize = fileBytes.length;
  const numChunks = Math.ceil(totalSize / CHUNK_SIZE);
  console.log(`  File size  : ${totalSize} bytes`);
  console.log(`  SHA-256    : ${Buffer.from(sha256).toString('hex')}`);
  console.log(`  Chunks     : ${numChunks}`);
  console.log(`  Asset key  : ${ASSET_KEY}`);

  // initUpload
  const initRes = await assetActor.initUpload(
    ASSET_KEY,
    'image/jpeg',
    BigInt(totalSize),
    BigInt(CHUNK_SIZE),
    Array.from(sha256),
  );
  checkResult(initRes, 'initUpload');
  console.log('  initUpload  : ok');

  // uploadChunk(s)
  for (let i = 0; i < numChunks; i++) {
    const start = i * CHUNK_SIZE;
    const chunk = new Uint8Array(fileBytes.buffer, start, Math.min(CHUNK_SIZE, totalSize - start));
    const chunkRes = await assetActor.uploadChunk(ASSET_KEY, BigInt(i), Array.from(chunk));
    checkResult(chunkRes, `uploadChunk[${i}]`);
    console.log(`  uploadChunk[${i}]: ok (${chunk.length} bytes)`);
  }

  // finalizeUpload
  const finalRes = await assetActor.finalizeUpload(ASSET_KEY);
  checkResult(finalRes, 'finalizeUpload');
  console.log('  finalizeUpload: ok');
  console.log(`  Public URL   : ${IMAGE_URL}`);

  // Short pause to let the asset propagate
  await sleep(1500);

  // ── Step 3: Mint ────────────────────────────────────────────────────────────
  console.log('\n[2/3] Minting Tavern Bull — Genesis #001...');

  const attributes = [
    ['Edition',     { Text: 'Genesis' }],
    ['Series',      { Text: 'Crypto Tavern Originals' }],
    ['Type',        { Text: '1/1 — One of One' }],
    ['Rarity',      { Text: 'Mythic' }],
    ['Animal',      { Text: 'Bull' }],
    ['Mood',        { Text: 'Charging' }],
    ['Chain',       { Text: 'Internet Computer' }],
    ['Standard',    { Text: 'ICRC-7 + ICRC-37' }],
    ['Platform',    { Text: 'Canister Creations' }],
    ['Mint Date',   { Text: '2026-03-07' }],
    ['Artist',      { Text: 'Canister Creations Collective' }],
    ['Utility',     { Text: 'Platform Mascot · Governance Symbol' }],
    ['Background',  { Text: 'Crypto Tavern' }],
    ['Power Level', { Text: 'Over 9000 🐂' }],
  ];

  const mintArg = {
    to: {
      owner:      Principal.fromText(RECIPIENT),
      subaccount: [],
    },
    token_id: [],   // auto-assign
    memo:     [],
    metadata: {
      name:        'Tavern Bull — Genesis #001',
      description: 'The original Crypto Tavern Bull — the guardian mascot of Canister Creations. ' +
                   'Minted at the platform\'s genesis on the Internet Computer, this 1-of-1 commemorates ' +
                   'the first drop on a native multi-chain NFT marketplace. ' +
                   'No intermediaries. No off-chain risk. Just raw, unstoppable art — living forever in a canister.',
      image:       IMAGE_URL,
      attributes,
      dynamicUrl:  [],
    },
  };

  const mintResult = await collection.mint(mintArg);
  if ('err' in mintResult) throw new Error(`mint failed: ${mintResult.err}`);
  const tokenId = mintResult.ok;
  console.log(`  Minted! Token ID: ${tokenId}`);

  // ── Step 4: Verify ──────────────────────────────────────────────────────────
  console.log('\n[3/3] Verifying on-chain ownership...');
  const owners = await collection.icrc7_owner_of([tokenId]);
  const owner  = owners[0];
  if (!owner || owner.length === 0) {
    console.error('  WARNING: icrc7_owner_of returned null for token', tokenId);
  } else {
    const ownerPrincipal = owner[0].owner.toText();
    const match          = ownerPrincipal === RECIPIENT;
    console.log(`  Token   : ${tokenId}`);
    console.log(`  Owner   : ${ownerPrincipal}`);
    console.log(`  Match   : ${match ? '✓ CORRECT' : '✗ MISMATCH — expected ' + RECIPIENT}`);
    if (!match) process.exit(1);
  }

  // Also print metadata summary
  const metaArray = await collection.icrc7_token_metadata([tokenId]);
  const meta      = metaArray[0];
  if (meta && meta.length > 0) {
    console.log('\n  On-chain metadata:');
    for (const [k, v] of meta[0]) {
      const val = 'Text' in v ? v.Text : 'Nat' in v ? v.Nat.toString() : JSON.stringify(v);
      console.log(`    ${k.padEnd(16)} : ${val}`);
    }
  }

  console.log('\n✅ Genesis Bull NFT successfully minted and verified!');
  console.log(`   Token ID   : ${tokenId}`);
  console.log(`   Owner      : ${RECIPIENT}`);
  console.log(`   Image URL  : ${IMAGE_URL}`);
}

main().catch(err => {
  console.error('\n❌ Error:', err.message || err);
  process.exit(1);
});
