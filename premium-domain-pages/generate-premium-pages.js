#!/usr/bin/env node

/**
 * Premium Domain Page Generator
 * Generates monetization-focused landing pages for high-value domains
 */

const fs = require('fs');
const path = require('path');

// Premium domain configurations
const PREMIUM_DOMAINS = [
    {
        domain: 'amazon.shop',
        title: 'Amazon.shop - E-commerce Giant Domain',
        value: '$100M+',
        reach: '1B+',
        description: 'The ultimate e-commerce domain. Perfect for Amazon partnerships, e-commerce giants, or building the next trillion-dollar marketplace.',
        industry: 'E-commerce',
        gradient: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
        cta: 'Partnership Inquiry'
    },
    {
        domain: 'opensea.nft',
        title: 'OpenSea.nft - NFT Marketplace Authority',
        value: '$50M+',
        reach: '100M+',
        description: 'The definitive NFT marketplace domain. Perfect for NFT platforms, digital collectible marketplaces, or metaverse commerce.',
        industry: 'NFT/Web3',
        gradient: 'linear-gradient(135deg, #8B5CF6 0%, #EC4899 100%)',
        cta: 'NFT Partnership'
    },
    {
        domain: 'superbowl.nfl',
        title: 'SuperBowl.nfl - Championship Authority',
        value: '$200M+',
        reach: '500M+',
        description: 'The ultimate sports championship domain. Perfect for NFL partnerships, sports betting platforms, or entertainment empires.',
        industry: 'Sports/Entertainment',
        gradient: 'linear-gradient(135deg, #FF6B6B 0%, #4ECDC4 100%)',
        cta: 'Sports Partnership'
    },
    {
        domain: 'tesla.musk',
        title: 'Tesla.musk - Innovation Authority',
        value: '$75M+',
        reach: '250M+',
        description: 'The definitive innovation domain. Perfect for Tesla partnerships, EV platforms, or next-generation technology ventures.',
        industry: 'Technology/Innovation',
        gradient: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)',
        cta: 'Innovation Partnership'
    },
    {
        domain: 'bitcoin.legend',
        title: 'Bitcoin.legend - Cryptocurrency Legend',
        value: '$1B+',
        reach: '1B+',
        description: 'The legendary Bitcoin domain. Perfect for cryptocurrency exchanges, Bitcoin education, or blockchain authority platforms.',
        industry: 'Cryptocurrency',
        gradient: 'linear-gradient(135deg, #f7971e 0%, #ffd200 100%)',
        cta: 'Crypto Partnership'
    },
    {
        domain: 'uniswap.defi',
        title: 'Uniswap.defi - DeFi Protocol Authority',
        value: '$60M+',
        reach: '50M+',
        description: 'The premier DeFi protocol domain. Perfect for decentralized exchange partnerships or DeFi platform development.',
        industry: 'DeFi/Blockchain',
        gradient: 'linear-gradient(135deg, #FF1493 0%, #FF6347 100%)',
        cta: 'DeFi Partnership'
    }
];

// HTML template function
function generatePremiumPage(config) {
    return `<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${config.title} | Premium Domain</title>
    <meta name="description" content="Ultra-premium ${config.domain} domain available for lease/partnership. ${config.description}">
    
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: ${config.gradient};
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .premium-container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 60px;
            max-width: 900px;
            text-align: center;
            box-shadow: 0 25px 50px rgba(0, 0, 0, 0.2);
            border: 2px solid rgba(255, 215, 0, 0.3);
        }
        
        .domain-title {
            font-size: 4rem;
            font-weight: 900;
            background: linear-gradient(45deg, #ff6b6b, #4ecdc4, #45b7d1);
            background-size: 400% 400%;
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
            animation: gradientShift 3s ease infinite;
            margin-bottom: 20px;
        }
        
        @keyframes gradientShift {
            0% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
            100% { background-position: 0% 50%; }
        }
        
        .premium-badge {
            display: inline-block;
            background: linear-gradient(45deg, #ffd700, #ffed4e);
            color: #333;
            padding: 15px 30px;
            border-radius: 50px;
            font-weight: bold;
            font-size: 1.2rem;
            margin-bottom: 30px;
            box-shadow: 0 10px 20px rgba(255, 215, 0, 0.3);
            animation: glow 2s ease-in-out infinite alternate;
        }
        
        @keyframes glow {
            from { box-shadow: 0 10px 20px rgba(255, 215, 0, 0.3); }
            to { box-shadow: 0 15px 30px rgba(255, 215, 0, 0.6); }
        }
        
        .value-proposition {
            font-size: 1.5rem;
            color: #333;
            margin-bottom: 40px;
            line-height: 1.6;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 30px;
            margin: 40px 0;
        }
        
        .stat-card {
            background: ${config.gradient};
            color: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }
        
        .stat-number {
            font-size: 2.5rem;
            font-weight: 900;
            margin-bottom: 10px;
        }
        
        .stat-label {
            font-size: 1rem;
            opacity: 0.9;
        }
        
        .cta-section {
            margin-top: 50px;
        }
        
        .cta-button {
            display: inline-block;
            background: linear-gradient(45deg, #ff6b6b, #ee5a52);
            color: white;
            padding: 20px 40px;
            border-radius: 50px;
            text-decoration: none;
            font-size: 1.3rem;
            font-weight: bold;
            margin: 15px;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            box-shadow: 0 10px 30px rgba(238, 90, 82, 0.4);
        }
        
        .cta-button:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 40px rgba(238, 90, 82, 0.6);
        }
        
        .cta-secondary {
            background: linear-gradient(45deg, #4ecdc4, #44a08d);
            box-shadow: 0 10px 30px rgba(78, 205, 196, 0.4);
        }
        
        .cta-secondary:hover {
            box-shadow: 0 20px 40px rgba(78, 205, 196, 0.6);
        }
        
        .cross-chain-section {
            margin: 40px 0;
            padding: 30px;
            background: rgba(139, 92, 246, 0.1);
            border-radius: 15px;
        }
        
        .cross-chain-badge {
            background: linear-gradient(45deg, #8B5CF6, #EC4899);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            font-size: 0.9rem;
            margin: 10px 5px;
            display: inline-block;
        }
        
        .contact-info {
            margin-top: 40px;
            padding-top: 30px;
            border-top: 2px solid #eee;
            color: #666;
        }
        
        .revenue-potential {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 30px;
            border-radius: 15px;
            margin: 30px 0;
        }
        
        @media (max-width: 768px) {
            .premium-container {
                padding: 40px 30px;
                margin: 20px;
            }
            
            .domain-title {
                font-size: 2.5rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="premium-container">
        <h1 class="domain-title">${config.domain}</h1>
        
        <div class="premium-badge">
            💎 ULTRA-PREMIUM ${config.industry.toUpperCase()} DOMAIN
        </div>
        
        <div class="value-proposition">
            <strong>${config.description}</strong>
        </div>
        
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-number">${config.value}</div>
                <div class="stat-label">Annual Lease Value</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-number">${config.reach}</div>
                <div class="stat-label">Potential Reach</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-number">99.9%</div>
                <div class="stat-label">Brand Authority</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-number">24/7</div>
                <div class="stat-label">Global Recognition</div>
            </div>
        </div>
        
        <div class="revenue-potential">
            <h3>🚀 Revenue Potential</h3>
            <p>This premium domain is part of a 1,219-domain empire with multi-billion dollar valuation. Cross-chain integration ready with any token, any blockchain.</p>
        </div>
        
        <div class="cross-chain-section">
            <h3>🌍 Cross-Chain Integration Ready</h3>
            <p>Built on Internet Computer Protocol with native support for:</p>
            <div class="cross-chain-badge">Ethereum</div>
            <div class="cross-chain-badge">Bitcoin</div>
            <div class="cross-chain-badge">Solana</div>
            <div class="cross-chain-badge">ICP</div>
            <div class="cross-chain-badge">Base L2</div>
            <div class="cross-chain-badge">All Tokens</div>
            <div class="cross-chain-badge">Any Chain</div>
        </div>
        
        <div class="cta-section">
            <a href="mailto:partnerships@polyglot.fi?subject=${encodeURIComponent(config.domain)}%20Premium%20Domain%20Partnership" class="cta-button">
                🤝 ${config.cta}
            </a>
            
            <a href="https://polyglot.fi/marketplace.html" class="cta-button cta-secondary">
                🏪 Visit Platform
            </a>
            
            <a href="https://polyglot.fi/domain-manager.html" class="cta-button cta-secondary">
                📊 Domain Portfolio
            </a>
        </div>
        
        <div class="contact-info">
            <p><strong>Domain Authority:</strong> Part of 1,219-domain empire across 28 TLDs</p>
            <p><strong>Technology:</strong> Internet Computer Protocol with cross-chain integration</p>
            <p><strong>Contact:</strong> partnerships@polyglot.fi | Domain Acquisition Hotline</p>
        </div>
    </div>
    
    <script>
        // Premium domain analytics
        console.log('Premium domain ${config.domain} visited:', new Date());
        
        // Conversion tracking
        document.querySelectorAll('.cta-button').forEach(button => {
            button.addEventListener('click', function(e) {
                console.log('${config.domain} CTA clicked:', this.textContent);
                // Analytics integration here
            });
        });
        
        // Engagement tracking
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    console.log('${config.domain} engagement:', entry.target.className);
                }
            });
        });
        
        document.querySelectorAll('.stat-card').forEach(card => observer.observe(card));
    </script>
</body>
</html>`;
}

// Generate all premium pages
PREMIUM_DOMAINS.forEach(config => {
    const fileName = config.domain.replace(/\./g, '-') + '.html';
    const filePath = path.join(__dirname, fileName);
    const htmlContent = generatePremiumPage(config);
    
    fs.writeFileSync(filePath, htmlContent);
    console.log(`✅ Generated premium page: ${fileName}`);
});

console.log(`🎉 Generated ${PREMIUM_DOMAINS.length} premium domain pages!`);
console.log('📍 Pages created in /Polyglot.fi/premium-domain-pages/');
