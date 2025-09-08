#!/bin/bash

# Test Mint - 4 Critical .btc Domains
# Execute with: bash /Polyglot.fi/test_mint.sh

echo "🚀 Testing MINT of 4 Critical .btc Domains..."
echo "Target Principal: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
echo ""

dfx canister call vzfue-giaaa-aaaao-a4oya-cai mintDomainsBulk \
'(
  principal "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae",
  vec {
    record {domain = "analytics"; tld = "btc"; purchase_price = 500000; dns_records = vec {}; image_url = "https://polyglot.network/domains/analytics-btc.jpg"; metadata = "{\"name\": \"Analytics.btc\", \"description\": \"Polyglot Analytics Platform - Advanced blockchain analytics and data insights\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "marketplace"; tld = "btc"; purchase_price = 750000; dns_records = vec {}; image_url = "https://polyglot.network/domains/marketplace-btc.jpg"; metadata = "{\"name\": \"Marketplace.btc\", \"description\": \"Polyglot Marketplace - Premier NFT and digital asset marketplace\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "launchpad"; tld = "btc"; purchase_price = 600000; dns_records = vec {}; image_url = "https://polyglot.network/domains/launchpad-btc.jpg"; metadata = "{\"name\": \"Launchpad.btc\", \"description\": \"Polyglot Launchpad - Revolutionary token and project launch platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "gaming"; tld = "btc"; purchase_price = 800000; dns_records = vec {}; image_url = "https://polyglot.network/domains/gaming-btc.jpg"; metadata = "{\"name\": \"Gaming.btc\", \"description\": \"Polyglot Gaming - Next-generation blockchain gaming ecosystem\"}"; attributes = vec {}; is_lifetime = true}
  },
  "test_mint_critical_btc_domains"
)' \
--network ic

echo ""
echo "✅ Test mint command executed!"
echo "📊 Total domains: 4"
echo "🎯 Critical .btc subdomains needed for ecosystem"
