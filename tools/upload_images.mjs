#!/usr/bin/env node
/**
 * Upload genesis NFT images directly via @dfinity/agent.
 * No dfx passphrase prompts per call — reads an exported plaintext PEM once.
 *
 * Usage:
 *   dfx identity export builder_v2 > /tmp/b2.pem   # enter passphrase once
 *   node /Polyglot.fi/tools/upload_images.mjs
 *   rm /tmp/b2.pem
 */
import { readFileSync, existsSync } from 'fs';
import { createHash } from 'crypto';
import { createRequire } from 'module';
const require = createRequire(import.meta.url);
const { Actor, HttpAgent, SignIdentity } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/agent/lib/cjs/index.js');
const { PublicKey, DerEncodedPublicKey } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/agent/lib/cjs/index.js');
const { IDL } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/candid/lib/cjs/index.js');
const { Principal } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/principal/lib/cjs/index.js');
const { secp256k1 } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@noble/curves/secp256k1');
const { sha256 } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@noble/hashes/sha256');

// ── Secp256k1 identity built on @noble/curves ──────────────────────────────
// (SignIdentity already imported on line 15)

// OID for secp256k1: 1.3.132.0.10
const SECP256K1_OID = Uint8Array.from([
  0x30, 0x10,
  0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, // OID ecPublicKey
  0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x0a,              // OID secp256k1
]);

function derEncodeSecp256k1(rawPub) {
  const bitstring = new Uint8Array(rawPub.length + 1);
  bitstring[0] = 0x00;
  bitstring.set(rawPub, 1);
  const inner = new Uint8Array(SECP256K1_OID.length + 2 + bitstring.length);
  inner.set(SECP256K1_OID);
  inner[SECP256K1_OID.length] = 0x03;
  inner[SECP256K1_OID.length + 1] = bitstring.length;
  inner.set(bitstring, SECP256K1_OID.length + 2);
  const spki = new Uint8Array(inner.length + 2);
  spki[0] = 0x30;
  spki[1] = inner.length;
  spki.set(inner, 2);
  return spki;
}

class NobleSecp256k1Identity extends SignIdentity {
  constructor(privkeyBytes, pubkeyBytes, derPub) {
    super();
    this._priv   = privkeyBytes;
    this._derPub = derPub;
    this._pubRaw = pubkeyBytes;
  }
  getPublicKey() {
    const derPub = this._derPub;
    const rawPub = this._pubRaw;
    return { toDer: () => derPub, toRaw: () => rawPub };
  }
  async sign(blob) {
    const msgHash = sha256(new Uint8Array(blob));
    const sig = secp256k1.sign(msgHash, this._priv, { lowS: true });
    // IC expects raw r‖s (64 bytes), not DER
    return sig.toCompactRawBytes().buffer;
  }
}

function loadIdentityFromPem(pemPath) {
  const pem = readFileSync(pemPath, 'utf8');
  const b64 = pem.replace(/-----[^-]+-----/g, '').replace(/\s/g, '');
  const der = Buffer.from(b64, 'base64');
  // SEC1 EC PRIVATE KEY: 30 ?? 02 01 01 04 20 [32-byte privkey] ...
  const privkeyBytes = der.slice(7, 39);
  const pubkeyBytes  = secp256k1.getPublicKey(privkeyBytes, false); // uncompressed
  const derPub       = derEncodeSecp256k1(pubkeyBytes);
  return new NobleSecp256k1Identity(privkeyBytes, pubkeyBytes, derPub);
}

const PEM_PATH       = '/tmp/b2.pem';
const ASSET_CANISTER = '5iuf4-2yaaa-aaaan-q46pa-cai';
const ASSETS_DIR     = '/Polyglot.fi/src/cc_frontend_canister/src/assets/mascots';

const UPLOADS = [
  { key: 'genesis/tavern-bull-001.jpg', file: `${ASSETS_DIR}/bull1.jpg` },
  { key: 'genesis/tavern-bull-002.jpg', file: `${ASSETS_DIR}/bull2.jpg` },
];

// ── IDL ────────────────────────────────────────────────────────────────────
const assetIDL = ({ IDL }) => IDL.Service({
  initUpload:     IDL.Func([IDL.Text, IDL.Text, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Nat8)],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  uploadChunk:    IDL.Func([IDL.Text, IDL.Nat, IDL.Vec(IDL.Nat8)],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  finalizeUpload: IDL.Func([IDL.Text],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  removeAsset:    IDL.Func([IDL.Text],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  getAssetMetadata: IDL.Func([IDL.Text],
                             [IDL.Opt(IDL.Record({ finalized: IDL.Bool, chunkCount: IDL.Nat }))],
                             ['query']),
});

function check(result, step) {
  if ('err' in result) throw new Error(`${step} failed: ${result.err}`);
  console.log(`  ✓ ${step}`);
}

async function uploadOne(actor, { key, file }) {
  console.log(`\n${'='.repeat(60)}`);
  console.log(`Key  : ${key}`);
  console.log(`File : ${file}`);

  const data   = readFileSync(file);
  const sha256 = Array.from(createHash('sha256').update(data).digest());
  const bytes  = Array.from(data);

  console.log(`Size : ${data.length.toLocaleString()} bytes`);

  // 1. Remove any broken existing entry
  console.log('\n[1/4] removeAsset ...');
  try {
    const r = await actor.removeAsset(key);
    if ('ok' in r) console.log('  ✓ removed (or did not exist)');
    else console.log(`  (skipped: ${r.err})`);
  } catch (e) { console.log(`  (skipped: ${e.message})`); }

  // 2. initUpload
  console.log('[2/4] initUpload ...');
  check(await actor.initUpload(key, 'image/jpeg', BigInt(data.length), 1n, sha256), 'initUpload');

  // 3. uploadChunk — binary array, no text encoding overhead
  console.log(`[3/4] uploadChunk (${data.length.toLocaleString()} bytes) ...`);
  check(await actor.uploadChunk(key, 0n, bytes), 'uploadChunk');

  // 4. finalizeUpload
  console.log('[4/4] finalizeUpload ...');
  check(await actor.finalizeUpload(key), 'finalizeUpload');

  console.log(`\n  URL: https://${ASSET_CANISTER}.raw.icp0.io/${key}`);
}

async function main() {
  if (!existsSync(PEM_PATH)) {
    console.error(`ERROR: PEM file not found at ${PEM_PATH}`);
    console.error('Run first:  dfx identity export builder_v2 > /tmp/b2.pem');
    process.exit(1);
  }

  const identity = loadIdentityFromPem(PEM_PATH);
  const agent    = new HttpAgent({ host: 'https://icp-api.io', identity });
  const actor    = Actor.createActor(assetIDL, { agent, canisterId: ASSET_CANISTER });

  console.log(`Principal: ${identity.getPrincipal().toText()}`);

  for (const u of UPLOADS) {
    await uploadOne(actor, u);
  }

  console.log(`\n${'='.repeat(60)}`);
  console.log('All uploads complete! Check My NFTs in the browser.');
}

main().catch(e => { console.error('FATAL:', e.message); process.exit(1); });
