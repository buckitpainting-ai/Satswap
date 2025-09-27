/**
 * Web3 Components for Website Builder
 * Custom HTML elements for blockchain functionality
 */

// NFT Gallery Component
class NFTGallery extends HTMLElement {
    constructor() {
        super();
        this.collection = this.getAttribute('data-nft-collection') || 'canistercreatures';
        this.nfts = [];
    }
    
    async connectedCallback() {
        await this.loadNFTs();
        this.render();
    }
    
    async loadNFTs() {
        try {
            // In production, this would connect to the NFT marketplace canister
            // For now, use mock data
            this.nfts = [
                {
                    id: '1',
                    name: 'Legendary Dragon',
                    image: 'https://via.placeholder.com/200x200/667eea/ffffff?text=Dragon',
                    rarity: 'Legendary'
                },
                {
                    id: '2',
                    name: 'Mystic Unicorn',
                    image: 'https://via.placeholder.com/200x200/764ba2/ffffff?text=Unicorn',
                    rarity: 'Ultra-rare'
                },
                {
                    id: '3',
                    name: 'Fire Phoenix',
                    image: 'https://via.placeholder.com/200x200/f093fb/ffffff?text=Phoenix',
                    rarity: 'Rare'
                }
            ];
        } catch (error) {
            console.error('Error loading NFTs:', error);
        }
    }
    
    render() {
        this.innerHTML = `
            <div class="nft-gallery-container">
                <h3 class="gallery-title">My NFT Collection</h3>
                <div class="nft-grid">
                    ${this.nfts.map(nft => `
                        <div class="nft-card" data-nft-id="${nft.id}">
                            <img src="${nft.image}" alt="${nft.name}" loading="lazy">
                            <div class="nft-info">
                                <h4 class="nft-name">${nft.name}</h4>
                                <span class="nft-rarity rarity-${nft.rarity.toLowerCase()}">${nft.rarity}</span>
                            </div>
                        </div>
                    `).join('')}
                </div>
            </div>
            <style>
                .nft-gallery-container {
                    padding: 20px;
                }
                .gallery-title {
                    text-align: center;
                    margin-bottom: 30px;
                    font-size: 24px;
                    color: #333;
                }
                .nft-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
                    gap: 20px;
                    max-width: 1200px;
                    margin: 0 auto;
                }
                .nft-card {
                    background: white;
                    border-radius: 12px;
                    overflow: hidden;
                    box-shadow: 0 4px 12px rgba(0,0,0,0.1);
                    transition: transform 0.3s ease;
                    cursor: pointer;
                }
                .nft-card:hover {
                    transform: translateY(-5px);
                }
                .nft-card img {
                    width: 100%;
                    height: 200px;
                    object-fit: cover;
                }
                .nft-info {
                    padding: 15px;
                }
                .nft-name {
                    margin: 0 0 8px 0;
                    font-size: 16px;
                    font-weight: 600;
                }
                .nft-rarity {
                    padding: 4px 8px;
                    border-radius: 12px;
                    font-size: 12px;
                    font-weight: 600;
                }
                .rarity-legendary { background: #ffd700; color: #b8860b; }
                .rarity-ultra-rare { background: #e6e6fa; color: #4b0082; }
                .rarity-rare { background: #add8e6; color: #000080; }
                .rarity-common { background: #f0f0f0; color: #666; }
            </style>
        `;
    }
}

// Wallet Connect Component
class WalletConnect extends HTMLElement {
    constructor() {
        super();
        this.isConnected = false;
        this.walletAddress = null;
    }
    
    connectedCallback() {
        this.render();
        this.setupEventListeners();
    }
    
    setupEventListeners() {
        this.querySelector('.wallet-connect-btn').addEventListener('click', () => {
            this.connectWallet();
        });
    }
    
    async connectWallet() {
        try {
            // In production, this would connect to actual wallets
            // For demo purposes, simulate connection
            this.isConnected = true;
            this.walletAddress = 'user123...abc';
            this.render();
            
            this.dispatchEvent(new CustomEvent('wallet-connected', {
                detail: { address: this.walletAddress }
            }));
        } catch (error) {
            console.error('Wallet connection error:', error);
        }
    }
    
    render() {
        if (this.isConnected) {
            this.innerHTML = `
                <div class="wallet-status connected">
                    <span class="status-indicator"></span>
                    <span class="wallet-address">${this.walletAddress}</span>
                    <button class="disconnect-btn">Disconnect</button>
                </div>
                <style>
                    .wallet-status {
                        display: flex;
                        align-items: center;
                        gap: 10px;
                        padding: 12px;
                        background: #d4edda;
                        border: 1px solid #c3e6cb;
                        border-radius: 8px;
                        font-family: monospace;
                    }
                    .status-indicator {
                        width: 8px;
                        height: 8px;
                        background: #28a745;
                        border-radius: 50%;
                    }
                    .disconnect-btn {
                        background: #dc3545;
                        color: white;
                        border: none;
                        padding: 6px 12px;
                        border-radius: 4px;
                        cursor: pointer;
                        font-size: 12px;
                    }
                </style>
            `;
        } else {
            this.innerHTML = `
                <button class="wallet-connect-btn">
                    Connect Wallet
                </button>
                <style>
                    .wallet-connect-btn {
                        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                        color: white;
                        border: none;
                        padding: 12px 24px;
                        border-radius: 8px;
                        cursor: pointer;
                        font-weight: 600;
                        font-size: 16px;
                        transition: transform 0.2s ease;
                    }
                    .wallet-connect-btn:hover {
                        transform: translateY(-2px);
                    }
                </style>
            `;
        }
    }
}

// Crypto Stats Widget
class CryptoStats extends HTMLElement {
    constructor() {
        super();
        this.stats = {};
    }
    
    async connectedCallback() {
        await this.loadStats();
        this.render();
    }
    
    async loadStats() {
        // Mock crypto stats - in production would fetch real data
        this.stats = {
            portfolio_value: '$12,345.67',
            total_nfts: '15',
            staked_tokens: '1,234.56 ICP',
            yield_earned: '$567.89'
        };
    }
    
    render() {
        this.innerHTML = `
            <div class="crypto-stats-widget">
                <h3 class="stats-title">Portfolio Overview</h3>
                <div class="stats-grid">
                    <div class="stat-item">
                        <div class="stat-value">${this.stats.portfolio_value}</div>
                        <div class="stat-label">Total Value</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-value">${this.stats.total_nfts}</div>
                        <div class="stat-label">NFTs Owned</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-value">${this.stats.staked_tokens}</div>
                        <div class="stat-label">Staked</div>
                    </div>
                    <div class="stat-item">
                        <div class="stat-value">${this.stats.yield_earned}</div>
                        <div class="stat-label">Yield Earned</div>
                    </div>
                </div>
            </div>
            <style>
                .crypto-stats-widget {
                    background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
                    color: white;
                    padding: 30px;
                    border-radius: 16px;
                    margin: 20px 0;
                }
                .stats-title {
                    text-align: center;
                    margin-bottom: 25px;
                    font-size: 24px;
                    font-weight: 700;
                }
                .stats-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
                    gap: 20px;
                }
                .stat-item {
                    text-align: center;
                    background: rgba(255,255,255,0.1);
                    padding: 20px;
                    border-radius: 12px;
                }
                .stat-value {
                    font-size: 20px;
                    font-weight: 700;
                    margin-bottom: 5px;
                }
                .stat-label {
                    font-size: 14px;
                    opacity: 0.8;
                }
            </style>
        `;
    }
}

// DAO Governance Widget
class DAOGovernance extends HTMLElement {
    constructor() {
        super();
        this.proposals = [];
    }
    
    async connectedCallback() {
        await this.loadProposals();
        this.render();
    }
    
    async loadProposals() {
        // Mock proposals - in production would fetch from DAO canister
        this.proposals = [
            {
                id: 1,
                title: 'Increase Staking Rewards',
                status: 'active',
                votes_for: 1234,
                votes_against: 567,
                ends_in: '2 days'
            },
            {
                id: 2,
                title: 'Treasury Fund Allocation',
                status: 'active',
                votes_for: 890,
                votes_against: 234,
                ends_in: '5 days'
            }
        ];
    }
    
    render() {
        this.innerHTML = `
            <div class="dao-governance-widget">
                <h3 class="governance-title">Active Proposals</h3>
                <div class="proposals-list">
                    ${this.proposals.map(proposal => `
                        <div class="proposal-card">
                            <div class="proposal-header">
                                <h4 class="proposal-title">${proposal.title}</h4>
                                <span class="proposal-status ${proposal.status}">${proposal.status}</span>
                            </div>
                            <div class="vote-stats">
                                <div class="vote-bar">
                                    <div class="votes-for" style="width: ${(proposal.votes_for / (proposal.votes_for + proposal.votes_against)) * 100}%"></div>
                                </div>
                                <div class="vote-numbers">
                                    <span class="for">👍 ${proposal.votes_for}</span>
                                    <span class="against">👎 ${proposal.votes_against}</span>
                                </div>
                            </div>
                            <div class="proposal-footer">
                                <span class="time-left">Ends in ${proposal.ends_in}</span>
                                <button class="vote-btn">Vote</button>
                            </div>
                        </div>
                    `).join('')}
                </div>
            </div>
            <style>
                .dao-governance-widget {
                    background: white;
                    border-radius: 16px;
                    padding: 25px;
                    box-shadow: 0 4px 12px rgba(0,0,0,0.1);
                }
                .governance-title {
                    margin-bottom: 20px;
                    color: #333;
                }
                .proposal-card {
                    border: 1px solid #e1e5e9;
                    border-radius: 12px;
                    padding: 20px;
                    margin-bottom: 15px;
                }
                .proposal-header {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    margin-bottom: 15px;
                }
                .proposal-title {
                    margin: 0;
                    font-size: 16px;
                }
                .proposal-status {
                    padding: 4px 8px;
                    border-radius: 12px;
                    font-size: 12px;
                    background: #28a745;
                    color: white;
                }
                .vote-bar {
                    height: 8px;
                    background: #f8d7da;
                    border-radius: 4px;
                    overflow: hidden;
                    margin-bottom: 8px;
                }
                .votes-for {
                    height: 100%;
                    background: #28a745;
                    transition: width 0.3s ease;
                }
                .vote-numbers {
                    display: flex;
                    justify-content: space-between;
                    font-size: 14px;
                    margin-bottom: 15px;
                }
                .proposal-footer {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                }
                .vote-btn {
                    background: #007bff;
                    color: white;
                    border: none;
                    padding: 8px 16px;
                    border-radius: 6px;
                    cursor: pointer;
                }
            </style>
        `;
    }
}

// Register all custom elements
customElements.define('nft-gallery', NFTGallery);
customElements.define('wallet-connect-component', WalletConnect);
customElements.define('crypto-stats-widget', CryptoStats);
customElements.define('dao-governance-widget', DAOGovernance);

console.log('✅ Web3 components registered successfully');
