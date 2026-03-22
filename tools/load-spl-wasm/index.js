#!/usr/bin/env node
/**
 * load-spl-wasm — Admin tool for Sol Token Creator on Internet Computer
 *
 * Reads the compiled spl_token_ledger_template.wasm from the dfx build output
 * and uploads it to sol_token_platform_canister.setSplTemplateWasm().
 *
 * Usage:
 *   cd /Polyglot.fi/tools/load-spl-wasm
 *   npm install
 *   IDENTITY_PEM=/path/to/identity.pem node index.js
 *
 *   Or with dfx:
 *   node index.js --dfx-identity ~/.config/dfx/identity/builder_v2/identity.pem
 */

import { readFileSync, existsSync }  from 'fs';
import { resolve, dirname, join }    from 'path';
import { fileURLToPath }             from 'url';
import { HttpAgent, Actor }          from '@dfinity/agent';
import { Secp256k1KeyIdentity }      from '@dfinity/identity';
import { IDL }                       from '@dfinity/candid';
import { Principal }                 from '@dfinity/principal';

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT      = resolve(__dirname, '../..');   // /Polyglot.fi

// ── Config ────────────────────────────────────────────────────────────────────

const PLATFORM_CANISTER_ID = 'xe7q7-baaaa-aaaan-q4yia-cai';
const IC_HOST              = 'https://ic0.app';

const WASM_PATH = resolve(
  ROOT,
  '.dfx/ic/canisters/spl_token_ledger_template/spl_token_ledger_template.wasm'
);

// ── IDL for setSplTemplateWasm ────────────────────────────────────────────────

const PlatformIDL = ({ IDL }) => {
  return [
    IDL.Service({
      setSplTemplateWasm : IDL.Func([IDL.Vec(IDL.Nat8)], [IDL.Variant({ ok: IDL.Null, err: IDL.Text })], []),
      getCanisterCycles  : IDL.Func([], [IDL.Nat], ['query']),
    })
  ];
};

// ── Identity loader ───────────────────────────────────────────────────────────

function loadIdentity() {
  // 1. env var
  let pemPath = process.env.IDENTITY_PEM;

  // 2. --dfx-identity flag
  if (!pemPath) {
    const idx = process.argv.indexOf('--dfx-identity');
    if (idx !== -1) pemPath = process.argv[idx + 1];
  }

  // 3. dfx default location
  if (!pemPath) {
    const defaults = [
      join(process.env.HOME, '.config/dfx/identity/builder_v2/identity.pem'),
      join(process.env.HOME, '.config/dfx/identity/default/identity.pem'),
    ];
    pemPath = defaults.find(p => existsSync(p));
  }

  if (!pemPath || !existsSync(pemPath)) {
    console.error('ERROR: No identity PEM found. Set IDENTITY_PEM env var or pass --dfx-identity <path>');
    process.exit(1);
  }

  console.log(`Loading identity from: ${pemPath}`);
  const pem = readFileSync(pemPath, 'utf-8');
  return Secp256k1KeyIdentity.fromPem(pem);
}

// ── Main ──────────────────────────────────────────────────────────────────────

async function main() {
  // 1. Load WASM
  if (!existsSync(WASM_PATH)) {
    console.error(`ERROR: WASM not found at:\n  ${WASM_PATH}`);
    console.error('Run `dfx build spl_token_ledger_template --network ic` first.');
    process.exit(1);
  }

  const wasmBytes = readFileSync(WASM_PATH);
  console.log(`WASM loaded: ${wasmBytes.length.toLocaleString()} bytes (${(wasmBytes.length / 1024).toFixed(1)} KB)`);

  // 2. Build agent
  const identity = loadIdentity();
  const agent = HttpAgent.createSync({ host: IC_HOST, identity });
  // No fetchRootKey on mainnet

  // 3. Create actor
  const actor = Actor.createActor(PlatformIDL, {
    agent,
    canisterId: Principal.fromText(PLATFORM_CANISTER_ID),
  });

  // 4. Upload
  console.log(`\nUploading to canister ${PLATFORM_CANISTER_ID}...`);
  const wasmUint8 = Array.from(wasmBytes);

  try {
    const result = await actor.setSplTemplateWasm(wasmUint8);
    if ('ok' in result) {
      console.log('✅ WASM uploaded successfully!');

      const cycles = await actor.getCanisterCycles();
      console.log(`Platform canister cycles: ${cycles.toLocaleString()}`);
    } else {
      console.error('❌ Upload failed:', result.err);
      process.exit(1);
    }
  } catch (err) {
    console.error('❌ Call failed:', err.message || err);
    process.exit(1);
  }
}

main();
