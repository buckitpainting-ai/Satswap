#!/bin/bash

# 🎨 DOMAIN NFT ARTWORK GENERATOR
# Creates custom artwork for each domain category with FOR SALE signs

echo "🎨 Generating Custom NFT Artwork for Domain Portfolio..."

# Create artwork directory
mkdir -p /Polyglot.fi/domain-artwork

# Function to create SVG artwork
create_domain_artwork() {
    local domain="$1"
    local tld="$2"
    local category="$3"
    local price="$4"
    local filename="/Polyglot.fi/domain-artwork/${domain}.${tld}.svg"
    
    # Color schemes by category
    case "$category" in
        "singleChar")
            bg_color="#ff6b35"
            accent_color="#f7931e"
            ;;
        "aiRevolution")
            bg_color="#6c5ce7"
            accent_color="#a55eea"
            ;;
        "philosophy")
            bg_color="#9c88ff"
            accent_color="#fbc531"
            ;;
        "geographic")
            bg_color="#ff9ff3"
            accent_color="#54a0ff"
            ;;
        "defiProtocols")
            bg_color="#2ed573"
            accent_color="#1e90ff"
            ;;
        *)
            bg_color="#667eea"
            accent_color="#764ba2"
            ;;
    esac
    
    # Create SVG artwork
    cat > "$filename" << EOF
<svg width="512" height="512" xmlns="http://www.w3.org/2000/svg">
    <defs>
        <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
            <stop offset="0%" style="stop-color:${bg_color};stop-opacity:1" />
            <stop offset="100%" style="stop-color:${accent_color};stop-opacity:1" />
        </linearGradient>
        <linearGradient id="forSaleGrad" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" style="stop-color:#ff6b35;stop-opacity:1" />
            <stop offset="100%" style="stop-color:#f7931e;stop-opacity:1" />
        </linearGradient>
    </defs>
    
    <!-- Background -->
    <rect width="512" height="512" fill="url(#bg)"/>
    
    <!-- Domain Name -->
    <text x="256" y="200" font-family="Arial, sans-serif" font-size="48" font-weight="bold" text-anchor="middle" fill="white">
        ${domain^^}
    </text>
    
    <!-- TLD -->
    <text x="256" y="250" font-family="Arial, sans-serif" font-size="32" text-anchor="middle" fill="white" opacity="0.9">
        .${tld^^}
    </text>
    
    <!-- FOR SALE Sign -->
    <rect x="50" y="300" width="412" height="60" fill="url(#forSaleGrad)" rx="10"/>
    <text x="256" y="340" font-family="Arial, sans-serif" font-size="24" font-weight="bold" text-anchor="middle" fill="white">
        🏷️ FOR SALE - $price POLY
    </text>
    
    <!-- Category Badge -->
    <rect x="150" y="380" width="212" height="40" fill="rgba(255,255,255,0.2)" rx="20"/>
    <text x="256" y="405" font-family="Arial, sans-serif" font-size="16" text-anchor="middle" fill="white">
        ${category^^}
    </text>
    
    <!-- NFT Badge -->
    <circle cx="450" cy="62" r="30" fill="rgba(0,0,0,0.3)"/>
    <text x="450" y="70" font-family="Arial, sans-serif" font-size="16" font-weight="bold" text-anchor="middle" fill="white">
        NFT
    </text>
</svg>
EOF
    
    echo "✅ Created artwork for ${domain}.${tld}"
}

# Generate artwork for premium domains
echo "🚀 Creating Single Character Domain Artwork..."
create_domain_artwork "x" "btc" "singleChar" "3,500,000"
create_domain_artwork "x" "eth" "singleChar" "2,800,000" 
create_domain_artwork "1" "btc" "singleChar" "5,000,000"
create_domain_artwork "0" "eth" "singleChar" "4,200,000"

echo "🤖 Creating AI Revolution Domain Artwork..."
create_domain_artwork "ai" "ai" "aiRevolution" "10,000,000"
create_domain_artwork "openai" "ai" "aiRevolution" "5,500,000"
create_domain_artwork "chatgpt" "ai" "aiRevolution" "3,500,000"
create_domain_artwork "gpt" "ai" "aiRevolution" "2,500,000"
create_domain_artwork "claude" "ai" "aiRevolution" "1,400,000"

echo "🙏 Creating Philosophy Domain Artwork..."
create_domain_artwork "god" "zen" "philosophy" "3,500,000"
create_domain_artwork "love" "zen" "philosophy" "2,500,000"
create_domain_artwork "peace" "zen" "philosophy" "1,800,000"
create_domain_artwork "wisdom" "zen" "philosophy" "1,400,000"

echo "🌍 Creating Geographic Domain Artwork..."
create_domain_artwork "ny" "btc" "geographic" "1,400,000"
create_domain_artwork "la" "eth" "geographic" "1,200,000"
create_domain_artwork "sf" "sol" "geographic" "1,000,000"
create_domain_artwork "london" "eth" "geographic" "900,000"

echo "🏦 Creating DeFi Protocol Artwork..."
create_domain_artwork "uniswap" "dex" "defiProtocols" "1,500,000"
create_domain_artwork "compound" "defi" "defiProtocols" "900,000"
create_domain_artwork "aave" "defi" "defiProtocols" "800,000"
create_domain_artwork "swap" "defi" "defiProtocols" "1,200,000"

echo "🚀 Creating Space Domain Artwork..."
create_domain_artwork "mars" "space" "spaceExploration" "1,000,000"
create_domain_artwork "moon" "space" "spaceExploration" "850,000"

# Generate HTML gallery
cat > /Polyglot.fi/domain-artwork/gallery.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🎨 Domain NFT Artwork Gallery</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            margin: 0;
            padding: 20px;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        h1 { text-align: center; font-size: 3em; margin-bottom: 40px; }
        .gallery {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 30px;
        }
        .artwork-card {
            background: rgba(255,255,255,0.1);
            border-radius: 20px;
            padding: 20px;
            text-align: center;
            transition: transform 0.3s ease;
        }
        .artwork-card:hover { transform: scale(1.05); }
        .artwork-card img {
            width: 100%;
            max-width: 250px;
            border-radius: 15px;
            margin-bottom: 15px;
        }
        .domain-name {
            font-size: 1.5em;
            font-weight: bold;
            color: #ffd700;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎨 Domain NFT Artwork Gallery</h1>
        <div class="gallery" id="gallery">
            <!-- Gallery items will be populated by JavaScript -->
        </div>
    </div>
    
    <script>
        const domains = [
            { name: 'x.btc', price: '3,500,000' },
            { name: '1.btc', price: '5,000,000' },
            { name: '0.eth', price: '4,200,000' },
            { name: 'ai.ai', price: '10,000,000' },
            { name: 'openai.ai', price: '5,500,000' },
            { name: 'god.zen', price: '3,500,000' },
            { name: 'love.zen', price: '2,500,000' },
            { name: 'ny.btc', price: '1,400,000' },
            { name: 'mars.space', price: '1,000,000' }
        ];
        
        const gallery = document.getElementById('gallery');
        
        domains.forEach(domain => {
            const card = document.createElement('div');
            card.className = 'artwork-card';
            card.innerHTML = `
                <img src="${domain.name}.svg" alt="${domain.name}" />
                <div class="domain-name">${domain.name}</div>
                <div style="color: #00ff88; font-size: 1.2em; font-weight: bold;">$${domain.price}</div>
            `;
            gallery.appendChild(card);
        });
    </script>
</body>
</html>
EOF

echo ""
echo "🎨 SUCCESS! Custom NFT Artwork Generated!"
echo "📁 Artwork saved in: /Polyglot.fi/domain-artwork/"
echo "🌐 Gallery available at: domain-artwork/gallery.html"
echo "🏷️ All artwork includes FOR SALE signs with pricing"
echo "✨ Ready for marketplace integration!"
