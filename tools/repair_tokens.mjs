/**
 * repair_tokens.mjs
 * Uploads AICYCLEGUARDIANS.jpg to cc_asset_canister then calls
 * adminUpdateImage on tokens 2-6 on cc_collection_canister.
 *
 * Usage:
 *   dfx identity export builder_v2 > /tmp/b2.pem   # enter passphrase once
 *   node /Polyglot.fi/tools/repair_tokens.mjs
 *   rm /tmp/b2.pem
 */

import { readFileSync, existsSync } from 'fs';
import { createHash } from 'crypto';
import { createRequire } from 'module';
const require = createRequire(import.meta.url);
const { Actor, HttpAgent, SignIdentity } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/agent/lib/cjs/index.js');
const { IDL }       = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@dfinity/candid/lib/cjs/index.js');
const { secp256k1 } = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@noble/curves/secp256k1');
const { sha256 }    = require('/Polyglot.fi/src/cc_frontend_canister/node_modules/@noble/hashes/sha256');

// ── Secp256k1 identity (proven pattern from upload_images.mjs) ───────────────
const SECP256K1_OID = Uint8Array.from([
  0x30, 0x10,
  0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01,
  0x06, 0x05, 0x2b, 0x81, 0x04, 0x00, 0x0a,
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
    return sig.toCompactRawBytes().buffer;
  }
}

function loadIdentityFromPem(pemPath) {
  const pem = readFileSync(pemPath, 'utf8');
  const b64 = pem.replace(/-----[^-]+-----/g, '').replace(/\s/g, '');
  const der = Buffer.from(b64, 'base64');
  const privkeyBytes = der.slice(7, 39);
  const pubkeyBytes  = secp256k1.getPublicKey(privkeyBytes, false);
  const derPub       = derEncodeSecp256k1(pubkeyBytes);
  return new NobleSecp256k1Identity(privkeyBytes, pubkeyBytes, derPub);
}

// ── Config ────────────────────────────────────────────────────────────────────
const PEM_PATH            = '/tmp/b2.pem';
const ASSET_CANISTER      = '5iuf4-2yaaa-aaaan-q46pa-cai';
const COLLECTION_CANISTER = 'ytozn-4iaaa-aaaan-q46qa-cai';
const IMAGE_FILE          = '/Polyglot.fi/src/cc_frontend_canister/src/assets/AICYCLEGUARDIANS.jpg';
const ASSET_KEY           = 'collections/ai-cycle-guardians/AICYCLEGUARDIANS.jpg';
const BROKEN_TOKEN_IDS    = [2, 3, 4, 5, 6];

// ── IDLs ─────────────────────────────────────────────────────────────────────
const assetIDL = ({ IDL }) => IDL.Service({
  initUpload:     IDL.Func([IDL.Text, IDL.Text, IDL.Nat, IDL.Nat, IDL.Vec(IDL.Nat8)],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  uploadChunk:    IDL.Func([IDL.Text, IDL.Nat, IDL.Vec(IDL.Nat8)],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  finalizeUpload: IDL.Func([IDL.Text],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
  removeAsset:    IDL.Func([IDL.Text],
                           [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
});

const collectionIDL = ({ IDL }) => IDL.Service({
  adminUpdateImage: IDL.Func([IDL.Nat, IDL.Text],
                             [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
});

function check(result, step) {
  if ('err' in result) throw new Error(`${step} failed: ${result.err}`);
  console.log(`  ✓ ${step}`);
}

// ── Main ──────────────────────────────────────────────────────────────────────
async function main() {
  if (!existsSync(PEM_PATH)) {
    console.error(`ERROR: PEM not found at ${PEM_PATH}`);
    console.error('Run first:  dfx identity export builder_v2 > /tmp/b2.pem');
    process.exit(1);
  }

  const identity        = loadIdentityFromPem(PEM_PATH);
  const agent           = new HttpAgent({ host: 'https://icp-api.io', identity });
  const assetActor      = Actor.createActor(assetIDL,      { agent, canisterId: ASSET_CANISTER });
  const collectionActor = Actor.createActor(collectionIDL, { agent, canisterId: COLLECTION_CANISTER });

  console.log('Principal:', identity.getPrincipal().toText());

  // ── Upload image ────────────────────────────────────────────────────────────
  const data    = readFileSync(IMAGE_FILE);
  const sha256h = Array.from(createHash('sha256').update(data).digest());
  const bytes   = Array.from(data);

  console.log(`\nUploading ${IMAGE_FILE} (${data.length.toLocaleString()} bytes) as '${ASSET_KEY}'`);

  console.log('[1/4] removeAsset...');
  try {
    const r = await assetActor.removeAsset(ASSET_KEY);
    if ('ok' in r) console.log('  ✓ removed (or did not exist)');
    else console.log(`  (skipped: ${r.err})`);
  } catch (e) { console.log(`  (skipped: ${e.message})`); }

  console.log('[2/4] initUpload...');
  check(await assetActor.initUpload(ASSET_KEY, 'image/jpeg', BigInt(data.length), 1n, sha256h), 'initUpload');

  console.log(`[3/4] uploadChunk (${data.length.toLocaleString()} bytes)...`);
  check(await assetActor.uploadChunk(ASSET_KEY, 0n, bytes), 'uploadChunk');

  console.log('[4/4] finalizeUpload...');
  check(await assetActor.finalizeUpload(ASSET_KEY), 'finalizeUpload');

  const imageUrl = `https://${ASSET_CANISTER}.raw.icp0.io/${ASSET_KEY}`;
  console.log(`\nImage URL: ${imageUrl}`);

  // ── Repair tokens ───────────────────────────────────────────────────────────
  console.log('\nRepairing tokens...');
  for (const tokenId of BROKEN_TOKEN_IDS) {
    process.stdout.write(`  Token #${tokenId}... `);
    const res = await collectionActor.adminUpdateImage(BigInt(tokenId), imageUrl);
    if ('err' in res) console.log(`FAILED: ${res.err}`);
    else console.log('✓');
  }

  console.log('\nDone! All tokens repaired.');
  console.log('Remember: rm /tmp/b2.pem');
}

main().catch(e => { console.error('FATAL:', e.message); process.exit(1); });
