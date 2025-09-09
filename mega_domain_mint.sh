#!/bin/bash
# MEGA BULK DOMAIN MINT - All 27 Premium Domains in One Transaction
# Historic blockchain domain portfolio creation!

echo "🚀 Starting MEGA BULK DOMAIN MINT for Polyglot.fi ecosystem..."
echo "📊 Minting 27 premium domains across multiple TLDs"
echo ""

# Build the massive domain array for bulk minting
dfx canister call PolyArt mintDomainsBulk "(
    principal \"u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae\",
    vec {
        (* ECOSYSTEM CORE - 6 domains *)
        record { domain=\"polyglot.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Polyglot.zen\\\", \\\"description\\\": \\\"Main DeFi platform\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"marketplace.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Marketplace.zen\\\", \\\"description\\\": \\\"NFT marketplace\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"wallet.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Wallet.zen\\\", \\\"description\\\": \\\"Crypto wallet\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"satoshi.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Satoshi.zen\\\", \\\"description\\\": \\\"Web3 launchpad\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"gaming.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Gaming.zen\\\", \\\"description\\\": \\\"Casino platform\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"analytics.zen\"; tld=\"zen\"; purchase_price=10000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Analytics.zen\\\", \\\"description\\\": \\\"DeFi analytics\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        
        (* FLAGSHIP PREMIUMS - 3 domains *)
        record { domain=\"bitcoin.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Bitcoin.btc\\\", \\\"description\\\": \\\"Ultimate Bitcoin domain\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"ethereum.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Ethereum.eth\\\", \\\"description\\\": \\\"Ultimate Ethereum domain\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"solana.sol\"; tld=\"sol\"; purchase_price=15000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Solana.sol\\\", \\\"description\\\": \\\"Ultimate Solana domain\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        
        (* HIGH-VALUE SALES - 12 domains *)
        record { domain=\"polyglot.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Polyglot.btc\\\", \\\"description\\\": \\\"Ecosystem on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"polyglot.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Polyglot.eth\\\", \\\"description\\\": \\\"Ecosystem on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"polyglot.sol\"; tld=\"sol\"; purchase_price=15000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Polyglot.sol\\\", \\\"description\\\": \\\"Ecosystem on Solana\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"zen.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Zen.btc\\\", \\\"description\\\": \\\"Zen philosophy on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"zen.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Zen.eth\\\", \\\"description\\\": \\\"Zen philosophy on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"zen.sol\"; tld=\"sol\"; purchase_price=15000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Zen.sol\\\", \\\"description\\\": \\\"Zen philosophy on Solana\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"defi.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"DeFi.btc\\\", \\\"description\\\": \\\"DeFi leader on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"defi.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"DeFi.eth\\\", \\\"description\\\": \\\"DeFi leader on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"defi.sol\"; tld=\"sol\"; purchase_price=15000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"DeFi.sol\\\", \\\"description\\\": \\\"DeFi leader on Solana\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"nft.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"NFT.btc\\\", \\\"description\\\": \\\"NFT leader on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"nft.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"NFT.eth\\\", \\\"description\\\": \\\"NFT leader on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"nft.sol\"; tld=\"sol\"; purchase_price=15000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"NFT.sol\\\", \\\"description\\\": \\\"NFT leader on Solana\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        
        (* STRATEGIC RESERVES - 6 domains *)
        record { domain=\"crypto.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Crypto.btc\\\", \\\"description\\\": \\\"Generic crypto on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"crypto.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Crypto.eth\\\", \\\"description\\\": \\\"Generic crypto on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"dao.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"DAO.btc\\\", \\\"description\\\": \\\"Governance on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"dao.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"DAO.eth\\\", \\\"description\\\": \\\"Governance on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"web3.btc\"; tld=\"btc\"; purchase_price=25000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Web3.btc\\\", \\\"description\\\": \\\"Web3 on Bitcoin\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" };
        record { domain=\"web3.eth\"; tld=\"eth\"; purchase_price=20000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Web3.eth\\\", \\\"description\\\": \\\"Web3 on Ethereum\\\"}\"; image_url=\"https://polyglot.fi/logo.png\" }
    },
    \"zenswap_mega_bulk_mint_$(date +%s)\"
)" --network ic --identity builder_v2

echo ""
echo "🎉 MEGA BULK DOMAIN MINT COMPLETED!"
echo "📊 27 premium domains registered across multiple TLDs"
echo "💰 Total estimated sales value: $400K+"
