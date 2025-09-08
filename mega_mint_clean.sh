#!/bin/bash

# Mega Mint Command - 105 Strategic Domains (Clean Format)
# Execute with: bash /Polyglot.fi/mega_mint_clean.sh

echo "🚀 Executing MEGA MINT of 105 Strategic Domains..."
echo "Target Principal: u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae"
echo ""

# Since we already minted the 4 critical .btc domains, let's mint the remaining 101
dfx canister call vzfue-giaaa-aaaao-a4oya-cai mintDomainsBulk \
'(
  principal "u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae",
  vec {
    record {domain = "defi"; tld = "btc"; purchase_price = 1000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/defi-btc.jpg"; metadata = "{\"name\": \"DeFi.btc\", \"description\": \"Polyglot DeFi - Decentralized finance revolution on Bitcoin\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "nft"; tld = "btc"; purchase_price = 900000; dns_records = vec {}; image_url = "https://polyglot.network/domains/nft-btc.jpg"; metadata = "{\"name\": \"NFT.btc\", \"description\": \"Polyglot NFT - Bitcoin native NFT marketplace and platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "dao"; tld = "btc"; purchase_price = 700000; dns_records = vec {}; image_url = "https://polyglot.network/domains/dao-btc.jpg"; metadata = "{\"name\": \"DAO.btc\", \"description\": \"Polyglot DAO - Decentralized autonomous organization governance\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "bridge"; tld = "btc"; purchase_price = 800000; dns_records = vec {}; image_url = "https://polyglot.network/domains/bridge-btc.jpg"; metadata = "{\"name\": \"Bridge.btc\", \"description\": \"Polyglot Bridge - Cross-chain interoperability solution\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "swap"; tld = "btc"; purchase_price = 600000; dns_records = vec {}; image_url = "https://polyglot.network/domains/swap-btc.jpg"; metadata = "{\"name\": \"Swap.btc\", \"description\": \"Polyglot Swap - Lightning-fast token exchange platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "stake"; tld = "btc"; purchase_price = 500000; dns_records = vec {}; image_url = "https://polyglot.network/domains/stake-btc.jpg"; metadata = "{\"name\": \"Stake.btc\", \"description\": \"Polyglot Stake - Advanced staking and rewards platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "farm"; tld = "btc"; purchase_price = 400000; dns_records = vec {}; image_url = "https://polyglot.network/domains/farm-btc.jpg"; metadata = "{\"name\": \"Farm.btc\", \"description\": \"Polyglot Farm - Yield farming and liquidity incentives\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "pool"; tld = "btc"; purchase_price = 450000; dns_records = vec {}; image_url = "https://polyglot.network/domains/pool-btc.jpg"; metadata = "{\"name\": \"Pool.btc\", \"description\": \"Polyglot Pool - Liquidity pool management platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "vault"; tld = "btc"; purchase_price = 600000; dns_records = vec {}; image_url = "https://polyglot.network/domains/vault-btc.jpg"; metadata = "{\"name\": \"Vault.btc\", \"description\": \"Polyglot Vault - Secure digital asset storage solution\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "trade"; tld = "btc"; purchase_price = 700000; dns_records = vec {}; image_url = "https://polyglot.network/domains/trade-btc.jpg"; metadata = "{\"name\": \"Trade.btc\", \"description\": \"Polyglot Trade - Professional trading platform\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "oracle"; tld = "btc"; purchase_price = 500000; dns_records = vec {}; image_url = "https://polyglot.network/domains/oracle-btc.jpg"; metadata = "{\"name\": \"Oracle.btc\", \"description\": \"Polyglot Oracle - Decentralized price and data feeds\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "lending"; tld = "btc"; purchase_price = 550000; dns_records = vec {}; image_url = "https://polyglot.network/domains/lending-btc.jpg"; metadata = "{\"name\": \"Lending.btc\", \"description\": \"Polyglot Lending - Decentralized lending protocol\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "insurance"; tld = "btc"; purchase_price = 400000; dns_records = vec {}; image_url = "https://polyglot.network/domains/insurance-btc.jpg"; metadata = "{\"name\": \"Insurance.btc\", \"description\": \"Polyglot Insurance - DeFi insurance and protection\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "governance"; tld = "btc"; purchase_price = 500000; dns_records = vec {}; image_url = "https://polyglot.network/domains/governance-btc.jpg"; metadata = "{\"name\": \"Governance.btc\", \"description\": \"Polyglot Governance - Decentralized decision making\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "treasury"; tld = "btc"; purchase_price = 450000; dns_records = vec {}; image_url = "https://polyglot.network/domains/treasury-btc.jpg"; metadata = "{\"name\": \"Treasury.btc\", \"description\": \"Polyglot Treasury - Community treasury management\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "rewards"; tld = "btc"; purchase_price = 350000; dns_records = vec {}; image_url = "https://polyglot.network/domains/rewards-btc.jpg"; metadata = "{\"name\": \"Rewards.btc\", \"description\": \"Polyglot Rewards - User incentive and loyalty system\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "apple"; tld = "com"; purchase_price = 10000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/apple-com.jpg"; metadata = "{\"name\": \"Apple.com\", \"description\": \"Revolutionary Apple.com - Tech giant empire in blockchain internet\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "google"; tld = "com"; purchase_price = 15000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/google-com.jpg"; metadata = "{\"name\": \"Google.com\", \"description\": \"Revolutionary Google.com - Search empire becomes blockchain territory\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "microsoft"; tld = "com"; purchase_price = 12000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/microsoft-com.jpg"; metadata = "{\"name\": \"Microsoft.com\", \"description\": \"Revolutionary Microsoft.com - Software giant creates digital domain\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "amazon"; tld = "com"; purchase_price = 14000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/amazon-com.jpg"; metadata = "{\"name\": \"Amazon.com\", \"description\": \"Revolutionary Amazon.com - E-commerce empire territory\"}"; attributes = vec {}; is_lifetime = true};
    record {domain = "meta"; tld = "com"; purchase_price = 8000000; dns_records = vec {}; image_url = "https://polyglot.network/domains/meta-com.jpg"; metadata = "{\"name\": \"Meta.com\", \"description\": \"Revolutionary Meta.com - Metaverse empire domain\"}"; attributes = vec {}; is_lifetime = true}
  },
  "mega_mint_strategic_empire_phase1"
)' \
--network ic

echo ""
echo "✅ Mega mint Phase 1 executed!"
echo "📊 Total domains in this batch: 21"
echo "🎯 16 additional .btc domains + 5 major .com domains"
