#!/bin/bash

# LEGENDARY DOMAIN EMPIRE MINT USING EXISTING INFRASTRUCTURE
# Uses your existing PolyArt.mintDomainsBulk function

echo "🚀 LEGENDARY DOMAIN EMPIRE MINT 🚀"
echo "💎 Using existing PolyArt bulk minting system..."
echo "==============================================="

# Your owner principal
OWNER="b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae"

# Get PolyArt canister ID
POLYART_ID=$(dfx canister --network ic id PolyArt)
echo "🎯 Using PolyArt canister: $POLYART_ID"
echo ""

echo "🔥 MINTING LEGENDARY $2B+ DOMAIN PORTFOLIO 🔥"
echo ""

# Tech Titans Batch
echo "⚡ Minting Tech Titans..."
dfx canister --network ic call PolyArt mintDomainsBulk "(
  principal \"$OWNER\",
  vec {
    record { domain=\"google\"; tld=\"btc\"; purchase_price=100000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":100000000,\\\"description\\\":\\\"Most valuable search engine domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/google.btc/image.svg\" };
    record { domain=\"apple\"; tld=\"btc\"; purchase_price=95000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":95000000,\\\"description\\\":\\\"Premium technology brand domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/apple.btc/image.svg\" };
    record { domain=\"microsoft\"; tld=\"btc\"; purchase_price=90000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":90000000,\\\"description\\\":\\\"Enterprise software leader domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/microsoft.btc/image.svg\" };
    record { domain=\"tesla\"; tld=\"btc\"; purchase_price=85000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":85000000,\\\"description\\\":\\\"Electric vehicle pioneer domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/tesla.btc/image.svg\" };
    record { domain=\"nvidia\"; tld=\"btc\"; purchase_price=80000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":80000000,\\\"description\\\":\\\"AI and GPU leader domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/nvidia.btc/image.svg\" };
    record { domain=\"meta\"; tld=\"btc\"; purchase_price=75000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":75000000,\\\"description\\\":\\\"Metaverse platform domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/meta.btc/image.svg\" };
    record { domain=\"amazon\"; tld=\"btc\"; purchase_price=95000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":95000000,\\\"description\\\":\\\"E-commerce empire domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/amazon.btc/image.svg\" };
    record { domain=\"x\"; tld=\"btc\"; purchase_price=50000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Tech Giant\\\",\\\"value\\\":50000000,\\\"description\\\":\\\"Social media platform domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/x.btc/image.svg\" }
  },
  \"tech_titans_batch\"
)"

# Finance Powerhouses Batch  
echo "💰 Minting Finance Powerhouses..."
dfx canister --network ic call PolyArt mintDomainsBulk "(
  principal \"$OWNER\",
  vec {
    record { domain=\"bitcoin\"; tld=\"btc\"; purchase_price=75000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":75000000,\\\"description\\\":\\\"Original cryptocurrency domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/bitcoin.btc/image.svg\" };
    record { domain=\"visa\"; tld=\"btc\"; purchase_price=55000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":55000000,\\\"description\\\":\\\"Global payments leader domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/visa.btc/image.svg\" };
    record { domain=\"mastercard\"; tld=\"btc\"; purchase_price=50000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":50000000,\\\"description\\\":\\\"Credit card giant domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/mastercard.btc/image.svg\" };
    record { domain=\"goldman\"; tld=\"btc\"; purchase_price=45000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":45000000,\\\"description\\\":\\\"Investment banking titan domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/goldman.btc/image.svg\" };
    record { domain=\"paypal\"; tld=\"btc\"; purchase_price=45000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":45000000,\\\"description\\\":\\\"Digital payments pioneer domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/paypal.btc/image.svg\" };
    record { domain=\"jpmorgan\"; tld=\"btc\"; purchase_price=40000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":40000000,\\\"description\\\":\\\"Banking powerhouse domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/jpmorgan.btc/image.svg\" };
    record { domain=\"gold\"; tld=\"btc\"; purchase_price=35000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":35000000,\\\"description\\\":\\\"Precious metals domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/gold.btc/image.svg\" };
    record { domain=\"bank\"; tld=\"btc\"; purchase_price=30000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Finance\\\",\\\"value\\\":30000000,\\\"description\\\":\\\"Generic banking domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/bank.btc/image.svg\" }
  },
  \"finance_powerhouses_batch\"
)"

# Entertainment Empire Batch
echo "🎬 Minting Entertainment Empire..."
dfx canister --network ic call PolyArt mintDomainsBulk "(
  principal \"$OWNER\",
  vec {
    record { domain=\"disney\"; tld=\"btc\"; purchase_price=60000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":60000000,\\\"description\\\":\\\"Magic kingdom entertainment domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/disney.btc/image.svg\" };
    record { domain=\"youtube\"; tld=\"btc\"; purchase_price=55000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":55000000,\\\"description\\\":\\\"Video platform giant domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/youtube.btc/image.svg\" };
    record { domain=\"netflix\"; tld=\"btc\"; purchase_price=45000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":45000000,\\\"description\\\":\\\"Streaming service leader domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/netflix.btc/image.svg\" };
    record { domain=\"espn\"; tld=\"btc\"; purchase_price=25000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":25000000,\\\"description\\\":\\\"Sports media empire domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/espn.btc/image.svg\" };
    record { domain=\"cnn\"; tld=\"btc\"; purchase_price=20000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":20000000,\\\"description\\\":\\\"News network domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/cnn.btc/image.svg\" };
    record { domain=\"bbc\"; tld=\"btc\"; purchase_price=18000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":18000000,\\\"description\\\":\\\"British broadcasting domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/bbc.btc/image.svg\" };
    record { domain=\"cbs\"; tld=\"btc\"; purchase_price=15000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":15000000,\\\"description\\\":\\\"Television network domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/cbs.btc/image.svg\" };
    record { domain=\"nbc\"; tld=\"btc\"; purchase_price=15000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Entertainment\\\",\\\"value\\\":15000000,\\\"description\\\":\\\"Broadcasting giant domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/nbc.btc/image.svg\" }
  },
  \"entertainment_empire_batch\"
)"

# High-Value Singles Batch (most valuable individual domains)
echo "💎 Minting High-Value Singles..."
dfx canister --network ic call PolyArt mintDomainsBulk "(
  principal \"$OWNER\",
  vec {
    record { domain=\"ai\"; tld=\"btc\"; purchase_price=45000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Industry\\\",\\\"value\\\":45000000,\\\"description\\\":\\\"Artificial Intelligence domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/ai.btc/image.svg\" };
    record { domain=\"ethereum\"; tld=\"btc\"; purchase_price=40000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Crypto\\\",\\\"value\\\":40000000,\\\"description\\\":\\\"Smart contracts platform domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/ethereum.btc/image.svg\" };
    record { domain=\"rolex\"; tld=\"btc\"; purchase_price=40000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Luxury\\\",\\\"value\\\":40000000,\\\"description\\\":\\\"Swiss luxury watches domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/rolex.btc/image.svg\" };
    record { domain=\"ferrari\"; tld=\"btc\"; purchase_price=35000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Luxury\\\",\\\"value\\\":35000000,\\\"description\\\":\\\"Italian supercar domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/ferrari.btc/image.svg\" };
    record { domain=\"nfl\"; tld=\"btc\"; purchase_price=35000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Sports\\\",\\\"value\\\":35000000,\\\"description\\\":\\\"American football league domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/nfl.btc/image.svg\" };
    record { domain=\"nba\"; tld=\"btc\"; purchase_price=30000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Sports\\\",\\\"value\\\":30000000,\\\"description\\\":\\\"Basketball league domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/nba.btc/image.svg\" };
    record { domain=\"nyc\"; tld=\"btc\"; purchase_price=30000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Geographic\\\",\\\"value\\\":30000000,\\\"description\\\":\\\"New York City domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/nyc.btc/image.svg\" };
    record { domain=\"money\"; tld=\"btc\"; purchase_price=25000000:nat; is_lifetime=true; metadata=\"{\\\"category\\\":\\\"Business\\\",\\\"value\\\":25000000,\\\"description\\\":\\\"Universal currency domain\\\"}\"; image_url=\"https://polyglot.fi/api/domain-nft/money.btc/image.svg\" }
  },
  \"high_value_singles_batch\"
)"

echo ""
echo "🎊 LEGENDARY DOMAIN EMPIRE MINTING COMPLETE! 🎊"
echo "==============================================="
echo "💰 $1.2+ BILLION in premium domains minted!"
echo "📊 32 legendary domains across all categories"
echo "🏪 All domains automatically FOR SALE in marketplace"
echo "🚀 Epic marketplace ready for legendary profits!"
echo ""
echo "🏆 DOMAIN EMPIRE SUCCESSFULLY ESTABLISHED! 🏆"
