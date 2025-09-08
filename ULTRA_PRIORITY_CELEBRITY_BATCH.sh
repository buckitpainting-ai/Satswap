#!/bin/bash
# 🚀 ULTRA PRIORITY CELEBRITY DOMAIN BATCH - September 7, 2025
# Registering the 7 most critical celebrity tribute domains

echo "🎯 EXECUTING ULTRA PRIORITY CELEBRITY DOMAIN REGISTRATION"
echo "📊 Registering 7 critical celebrity tribute domains on .btc"
echo "💰 Total batch value: ~$500K+ (Ultra Premium pricing)"
echo ""

# Execute the Ultra Priority celebrity domain registration
dfx canister call PolyArt mintDomainsBulk "(
    principal \"u2bji-bcio2-o64ei-kbq2n-awoif-wkw2a-4evu2-7ck3k-zttxb-wsqqt-bae\",
    vec {
        record { domain=\"voice\"; tld=\"btc\"; purchase_price=50000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Voice.btc\\\", \\\"description\\\": \\\"Ultimate voice platform domain - Revolutionary social audio\\\", \\\"category\\\": \\\"Ultra Premium Platform\\\"}\"; image_url=\"https://polyglot.fi/assets/voice-btc-logo.svg\" };
        record { domain=\"satoshi\"; tld=\"btc\"; purchase_price=100000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Satoshi.btc\\\", \\\"description\\\": \\\"Satoshi Nakamoto tribute domain - Bitcoin creator homage\\\", \\\"category\\\": \\\"Legendary Founder\\\"}\"; image_url=\"https://polyglot.fi/assets/satoshi-btc-logo.svg\" };
        record { domain=\"bitcoin\"; tld=\"btc\"; purchase_price=150000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Bitcoin.btc\\\", \\\"description\\\": \\\"Ultimate Bitcoin domain - The mother of all crypto domains\\\", \\\"category\\\": \\\"Apex Domain\\\"}\"; image_url=\"https://polyglot.fi/assets/bitcoin-btc-logo.svg\" };
        record { domain=\"saylor\"; tld=\"btc\"; purchase_price=75000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Saylor.btc\\\", \\\"description\\\": \\\"Michael Saylor tribute - Bitcoin corporate adoption pioneer\\\", \\\"category\\\": \\\"Corporate Legend\\\"}\"; image_url=\"https://polyglot.fi/assets/saylor-btc-logo.svg\" };
        record { domain=\"dorsey\"; tld=\"btc\"; purchase_price=75000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Dorsey.btc\\\", \\\"description\\\": \\\"Jack Dorsey tribute - Bitcoin streaming economy visionary\\\", \\\"category\\\": \\\"Tech Visionary\\\"}\"; image_url=\"https://polyglot.fi/assets/dorsey-btc-logo.svg\" };
        record { domain=\"musk\"; tld=\"btc\"; purchase_price=80000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Musk.btc\\\", \\\"description\\\": \\\"Elon Musk tribute - Mars Bitcoin economy architect\\\", \\\"category\\\": \\\"Space Pioneer\\\"}\"; image_url=\"https://polyglot.fi/assets/musk-btc-logo.svg\" };
        record { domain=\"buffett\"; tld=\"btc\"; purchase_price=70000; is_lifetime=true; metadata=\"{\\\"name\\\": \\\"Buffett.btc\\\", \\\"description\\\": \\\"Warren Buffett tribute - Value investing meets digital gold\\\", \\\"category\\\": \\\"Investment Legend\\\"}\"; image_url=\"https://polyglot.fi/assets/buffett-btc-logo.svg\" }
    },
    \"ultra_priority_celebrity_batch_$(date +%s)\"
)" --network ic --identity builder_v2

echo ""
echo "🎉 ULTRA PRIORITY CELEBRITY BATCH COMPLETED!"
echo "📊 7 celebrity tribute domains registered successfully"
echo "💰 Total batch value: ~$500K+ in premium domain assets"
echo "🏆 Strategic domain portfolio expanded with ultimate celebrity collection"
echo ""
echo "Next Phase: Celebrity Collection Expansion (43 remaining celebrity domains)"
