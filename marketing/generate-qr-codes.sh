# QR Code Generation Script for Revolutionary Domains

#!/bin/bash

# Generate QR codes for top revolutionary domains and portal
echo "🚀 Generating QR codes for Revolutionary Internet Portal and top domains..."

# Create QR codes directory
mkdir -p /Polyglot.fi/marketing/qr-codes

# Portal QR Code
echo "Generating Revolutionary Portal QR Code..."
qr "https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app" > /Polyglot.fi/marketing/qr-codes/portal-main.png

# Top Revolutionary Domains QR Codes
echo "Generating domain QR codes..."

# Featured domains from portal
domains=(
    "polyglot.btc:Revolutionary Internet Portal"
    "defi.eth:Decentralized Finance Hub"  
    "nft.sol:NFT Marketplace & Gallery"
    "web3.dao:DAO Governance Tools"
    "gaming.zen:Web3 Gaming Platform"
    "wallet.crypto:Multi-Chain Wallet"
    "marketplace.shop:Decentralized Commerce"
    "art.nft:Digital Art Collection"
)

for domain_info in "${domains[@]}"; do
    domain=$(echo $domain_info | cut -d':' -f1)
    description=$(echo $domain_info | cut -d':' -f2)
    
    # Portal access URL for each domain
    portal_url="https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/visit/${domain}"
    
    # Generate QR code
    qr "$portal_url" > "/Polyglot.fi/marketing/qr-codes/${domain}.png"
    
    echo "✅ Generated QR code for ${domain} - ${description}"
done

# Generate QR code for search functionality
search_url="https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app/?search=true"
qr "$search_url" > /Polyglot.fi/marketing/qr-codes/search-revolutionary-domains.png

echo "✅ Generated search QR code"

# Generate sharing QR codes for social media
social_text="🚀 Revolutionary Internet Portal - Access 956+ decentralized domains that bypass Big Tech DNS! https://vzfue-giaaa-aaaao-a4oya-cai.ic0.app"
qr "$social_text" > /Polyglot.fi/marketing/qr-codes/social-share.png

echo "✅ Generated social sharing QR code"

# Create guerrilla marketing sticker designs
echo "📱 Creating guerrilla marketing materials..."

cat > /Polyglot.fi/marketing/qr-codes/sticker-designs.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Revolutionary Internet QR Stickers</title>
    <style>
        .sticker {
            width: 300px; height: 300px; 
            border: 3px solid #667eea;
            border-radius: 15px;
            margin: 20px;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-align: center;
            font-family: Arial, bold;
            display: inline-block;
        }
        .qr-placeholder {
            width: 150px; height: 150px;
            background: white;
            margin: 10px auto;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: black;
        }
        .sticker h3 { margin: 10px 0 5px 0; font-size: 16px; }
        .sticker p { margin: 5px 0; font-size: 12px; }
    </style>
</head>
<body>
    <h1>Revolutionary Internet QR Stickers - Print & Deploy</h1>
    
    <div class="sticker">
        <h3>🚀 Revolutionary Internet</h3>
        <div class="qr-placeholder">QR CODE</div>
        <p><strong>956+ Decentralized Domains</strong></p>
        <p>Bypass Big Tech DNS</p>
        <p>Scan to Access Portal</p>
    </div>
    
    <div class="sticker">
        <h3>🌟 Secret Internet Found</h3>
        <div class="qr-placeholder">QR CODE</div>
        <p><strong>32 Custom TLDs</strong></p>
        <p>.btc .eth .sol .zen .dao</p>
        <p>Uncensorable Domains</p>
    </div>
    
    <div class="sticker">
        <h3>🔥 DNS Revolution</h3>
        <div class="qr-placeholder">QR CODE</div>
        <p><strong>Blockchain Native</strong></p>
        <p>Community Owned</p>
        <p>Zero Censorship</p>
    </div>
    
    <div class="sticker">
        <h3>⚡ Web3 Infrastructure</h3>
        <div class="qr-placeholder">QR CODE</div>
        <p><strong>Internet Computer</strong></p>
        <p>True Decentralization</p>
        <p>Join the Revolution</p>
    </div>

    <h2>Deployment Instructions:</h2>
    <ol>
        <li>Print on waterproof sticker paper (300x300px each)</li>
        <li>Replace QR CODE placeholders with actual QR images</li>
        <li>Deploy at: Conferences, universities, coffee shops, co-working spaces</li>
        <li>Target: Tech hubs, blockchain events, developer meetups</li>
        <li>Include portal URL: vzfue-giaaa-aaaao-a4oya-cai.ic0.app</li>
    </ol>
</body>
</html>
EOF

echo "✅ Created guerrilla sticker designs"

# Generate social media graphics templates
cat > /Polyglot.fi/marketing/qr-codes/social-graphics.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Revolutionary Internet Social Graphics</title>
    <style>
        .social-graphic {
            width: 1200px; height: 630px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            font-family: Arial, bold;
            padding: 50px;
            margin: 20px 0;
            position: relative;
            border-radius: 20px;
        }
        .social-graphic h1 { font-size: 48px; margin-bottom: 20px; }
        .social-graphic h2 { font-size: 32px; margin-bottom: 15px; }
        .social-graphic p { font-size: 24px; margin-bottom: 10px; }
        .qr-corner {
            position: absolute;
            bottom: 30px; right: 30px;
            width: 120px; height: 120px;
            background: white;
            border-radius: 10px;
        }
        .stats { display: flex; gap: 40px; margin: 20px 0; }
        .stat { text-align: center; }
        .stat .number { font-size: 36px; color: #FFD700; }
        .stat .label { font-size: 18px; }
    </style>
</head>
<body>
    <h1>Revolutionary Internet Social Media Graphics</h1>
    
    <!-- Main Portal Graphic -->
    <div class="social-graphic">
        <h1>🚀 Revolutionary Internet Portal</h1>
        <h2>Access 956+ Decentralized Domains</h2>
        <div class="stats">
            <div class="stat">
                <div class="number">956+</div>
                <div class="label">Domains</div>
            </div>
            <div class="stat">
                <div class="number">32</div>
                <div class="label">Custom TLDs</div>
            </div>
            <div class="stat">
                <div class="number">100%</div>
                <div class="label">Uncensorable</div>
            </div>
        </div>
        <p>✅ Bypass Big Tech DNS</p>
        <p>✅ Blockchain Native Infrastructure</p>
        <p>✅ Community Owned & Operated</p>
        <div class="qr-corner">QR</div>
    </div>
    
    <!-- Domain Categories Graphic -->
    <div class="social-graphic">
        <h1>🌟 Revolutionary Domain Categories</h1>
        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin: 30px 0;">
            <div>
                <p>🟠 .btc - Bitcoin Ecosystem (150+)</p>
                <p>🔵 .eth - Ethereum Projects (120+)</p>
                <p>🟣 .sol - Solana Network (90+)</p>
                <p>🟢 .zen - Wellness Content (80+)</p>
            </div>
            <div>
                <p>🔴 .dao - Governance (75+)</p>
                <p>🟡 .defi - Finance (65+)</p>
                <p>🔷 .nft - Digital Art (60+)</p>
                <p>⚪ .web3 - Infrastructure (55+)</p>
            </div>
        </div>
        <p style="text-align: center; font-size: 28px;">Plus 24 more revolutionary TLDs!</p>
        <div class="qr-corner">QR</div>
    </div>
    
    <!-- Technical Features Graphic -->
    <div class="social-graphic">
        <h1>⚡ Technical Revolution</h1>
        <h2>Built on Internet Computer</h2>
        <div style="margin: 40px 0;">
            <p>🚫 No ICANN Control</p>
            <p>🚫 No Government Seizure</p>
            <p>🚫 No Censorship Risk</p>
            <p>🚫 No Annual Fees</p>
            <p>✅ True Ownership</p>
            <p>✅ Blockchain Security</p>
            <p>✅ Community Governance</p>
        </div>
        <div class="qr-corner">QR</div>
    </div>

    <h2>Usage Instructions:</h2>
    <ul>
        <li>Perfect for Twitter, LinkedIn, Facebook posts</li>
        <li>1200x630px optimized for social sharing</li>
        <li>Replace QR placeholders with actual portal QR codes</li>
        <li>Use for organic posts and paid social advertising</li>
        <li>Include portal URL in post text</li>
    </ul>
</body>
</html>
EOF

echo "✅ Created social media graphics templates"
echo "🎯 Guerrilla QR warfare materials ready for deployment!"
echo ""
echo "📊 Generated:"
echo "  - Portal main QR code"
echo "  - 8 featured domain QR codes"  
echo "  - Search functionality QR code"
echo "  - Social sharing QR code"
echo "  - Guerrilla sticker designs"
echo "  - Social media graphics templates"
echo ""
echo "🚀 Deploy these QR codes everywhere for viral discovery!"
