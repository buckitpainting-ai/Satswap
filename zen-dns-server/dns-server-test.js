#!/usr/bin/env node

const dns = require('dns');
const dgram = require('dgram');

const DNS_PORT = 5353;
const FALLBACK_DNS = '8.8.8.8';

// All supported TLDs - Must match canister configuration
const ALL_SUPPORTED_TLDS = [
  'zen', 'btc', 'eth', 'sol', 'icp', 'matic', 'arb', 'op', 'avax', 'dot',
  'atom', 'defi', 'nft', 'dao', 'web3', 'crypto', 'dex', 'swap', 'shop', 
  'store', 'app', 'game', 'ai', 'meme', 'fun', 'cool', 'space', 'pizza', 
  'coffee', 'music', 'art', 'photo',
  'bnb', 'polygon', 'near', 'algo', 'ada', 'link', 'uni', 'cake', 'luna', 
  'terra', 'layer', 'bridge', 'stake', 'yield', 'farm', 'pool', 'node',
  'validator', 'cross', 'chain', 'multi', 'omni', 'inter', 'quantum', 
  'zk', 'rollup', 'scaling', 'gas', 'fee', 'reward', 'metaverse', 
  'virtual', 'online', 'digital', 'tech', 'dev', 'code', 'build', 'mint'
];

// IC Gateway IPs (load balanced)
const IC_GATEWAY_IPS = [
  '209.34.235.20',
  '209.34.235.19', 
  '209.34.235.18',
  '162.247.129.233'
];

// Domain mappings - All domains point to IC Gateway
const ZEN_DOMAINS = {
  'polyglot.zen': IC_GATEWAY_IPS[0], // IC Gateway
  'satoshi.zen': IC_GATEWAY_IPS[0],
  'marketplace.zen': IC_GATEWAY_IPS[0]
};

const BTC_DOMAINS = {
  'polyglot.btc': IC_GATEWAY_IPS[0], // IC Gateway  
  'bitcoin.btc': IC_GATEWAY_IPS[0],
  'zenswap.btc': IC_GATEWAY_IPS[0],
  'trade.btc': IC_GATEWAY_IPS[0],
  'dex.btc': IC_GATEWAY_IPS[0],
  'marketplace.btc': IC_GATEWAY_IPS[0],
  'wallet.btc': IC_GATEWAY_IPS[0],
  'gaming.btc': IC_GATEWAY_IPS[0],
  'satoshi.btc': IC_GATEWAY_IPS[0]
};

const server = dgram.createSocket('udp4');

server.on('message', async (msg, rinfo) => {
  try {
    // Parse DNS query
    const query = parseDNSQuery(msg);
    const domain = query.name;
    
    // Check ALL supported TLDs dynamically
    let domainHandled = false;
    
    for (const tld of ALL_SUPPORTED_TLDS) {
      if (domain.endsWith('.' + tld)) {
        console.log(`🌐 DNS query for .${tld} domain: ${domain}`);
        domainHandled = true;
        
        // Check specific mappings first
        if (tld === 'zen' && ZEN_DOMAINS[domain]) {
          const response = createDNSResponse(query, ZEN_DOMAINS[domain]);
          server.send(response, rinfo.port, rinfo.address);
          return;
        }
        
        if (tld === 'btc' && BTC_DOMAINS[domain]) {
          const response = createDNSResponse(query, BTC_DOMAINS[domain]);
          server.send(response, rinfo.port, rinfo.address);
          return;
        }
        
        // Query PolyArt canister for domain resolution
        const resolved = await resolveZenDomain(domain);
        if (resolved) {
          const response = createDNSResponse(query, resolved);
          server.send(response, rinfo.port, rinfo.address);
          return;
        }
        
        // Default: Route to IC Gateway for all supported TLDs
        const response = createDNSResponse(query, IC_GATEWAY_IPS[0]);
        server.send(response, rinfo.port, rinfo.address);
        return;
      }
    }
    
    if (domainHandled) return;
    
    // Forward to fallback DNS
    forwardDNSQuery(msg, rinfo);
    
  } catch (error) {
    console.error('DNS processing error:', error);
  }
});

async function resolveZenDomain(domain) {
  // This would query your PolyArt canister
  // For now, return your gateway server IP
  return '1.2.3.4';
}

function parseDNSQuery(buffer) {
  // Simplified DNS parsing
  return { name: 'example.zen', type: 'A' };
}

function createDNSResponse(query, ip) {
  // Create DNS response packet
  return Buffer.from([]);
}

function forwardDNSQuery(msg, rinfo) {
  const client = dgram.createSocket('udp4');
  client.send(msg, DNS_PORT, FALLBACK_DNS, (err) => {
    if (err) console.error('Forward error:', err);
    client.close();
  });
}

server.bind(DNS_PORT, () => {
  console.log(`🌐 ZenDNS server running on port ${DNS_PORT}`);
  console.log('📍 Resolving *.zen domains');
});
