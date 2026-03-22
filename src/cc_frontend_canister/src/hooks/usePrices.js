import { useState, useEffect } from 'react';

// Module-level singleton so all components share one polling interval + one fetch
let _cachedRates = null;
const _subscribers = new Set();
let _timer = null;

const CG_BASE = 'https://api.coingecko.com/api/v3/simple/price?vs_currencies=usd&ids=';

// Batch 1 — ICP ecosystem + ETH-chain tokens
const CG_BATCH1 = CG_BASE + [
  'internet-computer', 'openchat', 'bitcoin', 'ethereum', 'solana',
  'tether', 'usd-coin', 'wrapped-bitcoin', 'shiba-inu', 'chainlink',
  'uniswap', 'matic-network', 'arbitrum', 'pepe', 'aave',
  'maker', 'lido-dao', 'ethereum-name-service', 'curve-dao-token',
  'immutable-x', 'the-graph', 'havven', '1inch', 'basic-attention-token',
  'compound-governance-token', 'the-sandbox', 'decentraland', 'apecoin',
  'dydx', 'render-token', 'litecoin', 'dogecoin',
].join(',');

// Batch 2 — Solana ecosystem tokens
const CG_BATCH2 = CG_BASE + [
  'raydium', 'bonk', 'jupiter-exchange-solana', 'dogwifcoin',
  'pyth-network', 'orca', 'jito-governance-token', 'popcat', 'fartcoin',
  'moo-deng', 'goat', 'official-trump', 'melania-meme', 'ai16z',
  'pengu', 'peanut-the-squirrel', 'just-a-chill-guy', 'gigachad',
  'zerebro', 'griffain',
].join(',');

async function _fetchRates() {
  try {
    const [r1, r2] = await Promise.all([
      fetch(CG_BATCH1).then(r => r.ok ? r.json() : {}),
      fetch(CG_BATCH2).then(r => r.ok ? r.json() : {}),
    ]);
    const d = { ...r1, ...r2 };
    const btcP  = d['bitcoin']?.usd             ?? 0;
    const ethP  = d['ethereum']?.usd            ?? 0;
    const solP  = d['solana']?.usd              ?? 0;
    _cachedRates = {
      // Core
      ICP:      d['internet-computer']?.usd     ?? 0,
      BTC:      btcP,
      ETH:      ethP,
      SOL:      solP,
      LTC:      d['litecoin']?.usd              ?? 0,
      DOGE:     d['dogecoin']?.usd              ?? 0,
      // IC chain-key mirrors
      ckBTC:    btcP,
      ckETH:    ethP,
      ckSOL:    solP,
      ckLTC:    d['litecoin']?.usd              ?? 0,
      ckDOGE:   d['dogecoin']?.usd              ?? 0,
      ckUSDC:   1.0,
      ckUSDT:   1.0,
      ckWBTC:   btcP,
      ckSHIB:   d['shiba-inu']?.usd             ?? 0,
      ckLINK:   d['chainlink']?.usd             ?? 0,
      ckUNI:    d['uniswap']?.usd               ?? 0,
      ckPEPE:   d['pepe']?.usd                  ?? 0,
      // Stablecoins
      USDC:     1.0,
      USDT:     1.0,
      // ETH ERC-20
      WBTC:     btcP,
      SHIB:     d['shiba-inu']?.usd             ?? 0,
      LINK:     d['chainlink']?.usd             ?? 0,
      UNI:      d['uniswap']?.usd               ?? 0,
      POL:      d['matic-network']?.usd         ?? 0,
      ARB:      d['arbitrum']?.usd              ?? 0,
      PEPE:     d['pepe']?.usd                  ?? 0,
      AAVE:     d['aave']?.usd                  ?? 0,
      MKR:      d['maker']?.usd                 ?? 0,
      LDO:      d['lido-dao']?.usd              ?? 0,
      ENS:      d['ethereum-name-service']?.usd ?? 0,
      CRV:      d['curve-dao-token']?.usd       ?? 0,
      IMX:      d['immutable-x']?.usd           ?? 0,
      GRT:      d['the-graph']?.usd             ?? 0,
      SNX:      d['havven']?.usd                ?? 0,
      '1INCH':  d['1inch']?.usd                 ?? 0,
      BAT:      d['basic-attention-token']?.usd ?? 0,
      COMP:     d['compound-governance-token']?.usd ?? 0,
      SAND:     d['the-sandbox']?.usd           ?? 0,
      MANA:     d['decentraland']?.usd          ?? 0,
      APE:      d['apecoin']?.usd               ?? 0,
      DYDX:     d['dydx']?.usd                  ?? 0,
      RNDR:     d['render-token']?.usd          ?? 0,
      // SOL SPL
      RAY:      d['raydium']?.usd               ?? 0,
      BONK:     d['bonk']?.usd                  ?? 0,
      JUP:      d['jupiter-exchange-solana']?.usd ?? 0,
      WIF:      d['dogwifcoin']?.usd            ?? 0,
      PYTH:     d['pyth-network']?.usd          ?? 0,
      ORCA:     d['orca']?.usd                  ?? 0,
      JTO:      d['jito-governance-token']?.usd ?? 0,
      POPCAT:   d['popcat']?.usd                ?? 0,
      FARTCOIN: d['fartcoin']?.usd              ?? 0,
      MOODENG:  d['moo-deng']?.usd              ?? 0,
      GOAT:     d['goat']?.usd                  ?? 0,
      TRUMP:    d['official-trump']?.usd        ?? 0,
      MELANIA:  d['melania-meme']?.usd          ?? 0,
      AI16Z:    d['ai16z']?.usd                 ?? 0,
      PENGU:    d['pengu']?.usd                 ?? 0,
      PNUT:     d['peanut-the-squirrel']?.usd   ?? 0,
      CHILLGUY: d['just-a-chill-guy']?.usd      ?? 0,
      GIGACHAD: d['gigachad']?.usd              ?? 0,
      ZEREBRO:  d['zerebro']?.usd               ?? 0,
      GRIFFAIN: d['griffain']?.usd              ?? 0,
      // ICP ecosystem tokens
      CHAT:     d['openchat']?.usd               ?? 0,
      // Misc
      CREATION: 0,
    };
    _subscribers.forEach(cb => cb({ ..._cachedRates }));
  } catch {
    // Network failures degrade gracefully
  }
}

function _subscribe(cb) {
  _subscribers.add(cb);
  if (!_timer) {
    _fetchRates();
    _timer = setInterval(_fetchRates, 60_000);
  }
  return () => {
    _subscribers.delete(cb);
    if (_subscribers.size === 0 && _timer) {
      clearInterval(_timer);
      _timer = null;
    }
  };
}

/**
 * Returns live USD exchange rates keyed by token symbol.
 * Keys: ICP, BTC, ETH, SOL, ck* mirrors, ERC-20 (USDT, WBTC, LINK, UNI, POL, ARB, PEPE, AAVE ...),
 *       SPL (RAY, BONK, JUP, WIF, PYTH, ORCA, JTO, POPCAT, FARTCOIN ...), CREATION
 * Returns null while the first fetch is in-flight.
 */
export function usePrices() {
  const [rates, setRates] = useState(_cachedRates);

  useEffect(() => {
    if (_cachedRates) setRates({ ..._cachedRates });
    const unsub = _subscribe(setRates);
    return unsub;
  }, []);

  return rates;
}

/**
 * Convert a raw token amount to a formatted USD string.
 * @param {number|bigint} rawAmount  Amount in smallest unit (e8s, lamports, wei…)
 * @param {string}        symbol     Token symbol key (e.g. 'ICP', 'ETH')
 * @param {object|null}   rates      Object from usePrices()
 * @param {number}        [decimals] Token decimals (default 8; use 18 for ETH)
 */
export function toUsd(rawAmount, symbol, rates, decimals = 8) {
  if (!rates || rawAmount == null) return null;
  const price = rates[symbol] ?? 0;
  if (!price) return null;
  const amount = Number(rawAmount) / Math.pow(10, decimals);
  return (amount * price).toFixed(2);
}
