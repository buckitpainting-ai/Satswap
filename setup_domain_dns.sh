#!/bin/bash
echo "🌐 Setting up DNS records for ecosystem domains..."

# Set polyglot.zen to point to main frontend
dfx canister call PolyArt setDNSRecord '("polyglot.zen", "CNAME", "houma-xiaaa-aaaan-qz5xq-cai.ic0.app")'

# Set satoshi.zen to point to launchpad
dfx canister call PolyArt setDNSRecord '("satoshi.zen", "CNAME", "houma-xiaaa-aaaan-qz5xq-cai.ic0.app")'

# Set marketplace.zen 
dfx canister call PolyArt setDNSRecord '("marketplace.zen", "CNAME", "houma-xiaaa-aaaan-qz5xq-cai.ic0.app")'

# Set wallet.zen
dfx canister call PolyArt setDNSRecord '("wallet.zen", "CNAME", "houma-xiaaa-aaaan-qz5xq-cai.ic0.app")'

# Set gaming.zen
dfx canister call PolyArt setDNSRecord '("gaming.zen", "CNAME", "houma-xiaaa-aaaan-qz5xq-cai.ic0.app")'

echo "✅ DNS records configured!"
echo "🔍 To verify, run: dfx canister call PolyArt getDNSRecords '(\"polyglot.zen\")'"
