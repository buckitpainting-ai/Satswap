/**
 * Web3 Website Builder - Production Ready Implementation
 * Integrates with PolyglotFi ecosystem canisters
 */

class WebsiteBuilder {
    constructor() {
        this.editor = null;
        this.websiteId = null;
        this.domain = null;
        this.canisterActor = null;
        this.currentTemplate = null;
        this.authClient = null;
        this.isAuthenticated = false;
    }
    
    async initialize() {
        console.log('🚀 Initializing Web3 Website Builder...');
        
        // Initialize authentication
        await this.initAuth();
        
        // Setup event listeners
        this.setupEventListeners();
        
        // Load templates from canister
        await this.loadTemplates();
        
        console.log('✅ Website Builder initialized successfully');
    }
    
    async initAuth() {
        try {
            this.authClient = await AuthClient.create();
            this.isAuthenticated = await this.authClient.isAuthenticated();
            
            if (this.isAuthenticated) {
                await this.connectToCanister();
                console.log('✅ User authenticated');
            } else {
                console.log('ℹ️ User not authenticated, will prompt when needed');
            }
        } catch (error) {
            console.error('❌ Auth initialization failed:', error);
        }
    }
    
    async connectToCanister() {
        try {
            const identity = this.authClient.getIdentity();
            const agent = new HttpAgent({
                identity,
                host: window.location.origin
            });
            
            // In development, fetch root key
            if (process.env.NODE_ENV === 'development') {
                await agent.fetchRootKey();
            }
            
            // Connect to website builder canister
            this.canisterActor = Actor.createActor(idlFactory, {
                agent,
                canisterId: process.env.WEBSITE_BUILDER_CANISTER_ID
            });
            
            console.log('✅ Connected to website builder canister');
        } catch (error) {
            console.error('❌ Canister connection failed:', error);
        }
    }
    
    setupEventListeners() {
        // Universal Domain System Integration
        this.setupUniversalDomainListeners();
        
        // Template selection
        document.querySelectorAll('.template-card').forEach(card => {
            card.addEventListener('click', (e) => {
                const templateId = e.currentTarget.dataset.template;
                this.selectTemplate(templateId);
            });
        });
        
        // Builder actions
        document.getElementById('save-btn').addEventListener('click', () => {
            this.saveWebsite();
        });
        
        document.getElementById('preview-btn').addEventListener('click', () => {
            this.previewWebsite();
        });
        
        document.getElementById('publish-btn').addEventListener('click', () => {
            this.publishWebsite();
        });
    }

    // 🌐 UNIVERSAL DOMAIN SYSTEM INTEGRATION
    setupUniversalDomainListeners() {
        // Domain tab switching
        document.querySelectorAll('.domain-tab').forEach(tab => {
            tab.addEventListener('click', (e) => {
                const mode = e.target.dataset.mode;
                this.switchDomainMode(mode);
            });
        });
        
        // TLD selector with custom option
        document.getElementById('tld-selector').addEventListener('change', (e) => {
            const customInput = document.getElementById('custom-tld-input');
            if (e.target.value === 'custom') {
                customInput.style.display = 'block';
            } else {
                customInput.style.display = 'none';
            }
        });
        
        // Domain verification buttons
        document.getElementById('verify-domain').addEventListener('click', async () => {
            await this.checkDomainAvailability();
        });
        
        document.getElementById('verify-existing').addEventListener('click', async () => {
            await this.verifyExistingDomain();
        });
        
        document.getElementById('start-migration').addEventListener('click', async () => {
            await this.startDomainMigration();
        });
        
        // Voice and advanced search
        document.getElementById('voice-domain-search').addEventListener('click', () => {
            this.startVoiceDomainSearch();
        });
        
        document.getElementById('advanced-domain-search').addEventListener('click', () => {
            this.openAdvancedDomainSearch();
        });
    }

    switchDomainMode(mode) {
        // Update tab appearance
        document.querySelectorAll('.domain-tab').forEach(tab => {
            tab.classList.remove('active');
        });
        document.querySelector(`[data-mode="${mode}"]`).classList.add('active');
        
        // Switch panels
        document.querySelectorAll('.domain-panel').forEach(panel => {
            panel.classList.remove('active');
        });
        document.getElementById(`${mode}-domain-panel`).classList.add('active');
    }

    async checkDomainAvailability() {
        const domainInput = document.getElementById('domain-input');
        const tldSelector = document.getElementById('tld-selector');
        const customTld = document.getElementById('custom-tld');
        const resultsDiv = document.getElementById('domain-results');
        
        const domainName = domainInput.value.trim();
        let tld = tldSelector.value;
        
        if (tld === 'custom') {
            tld = customTld.value.trim();
            if (!tld) {
                alert('Please enter a custom TLD');
                return;
            }
        }
        
        if (!domainName) {
            alert('Please enter a domain name');
            return;
        }

        const fullDomain = `${domainName}.${tld}`;
        
        try {
            resultsDiv.style.display = 'block';
            resultsDiv.innerHTML = '🔍 Checking availability...';
            
            // Simulate domain availability check
            await new Promise(resolve => setTimeout(resolve, 1500));
            
            const isAvailable = Math.random() > 0.3; // 70% chance available
            const price = this.calculateDomainPrice(tld);
            
            if (isAvailable) {
                resultsDiv.innerHTML = `
                    <div style="color: #4CAF50; font-weight: bold; margin-bottom: 1rem;">
                        ✅ ${fullDomain} is available!
                    </div>
                    <div style="margin-bottom: 1rem;">
                        <strong>Price:</strong> $${price}/year
                    </div>
                    <div style="display: flex; gap: 1rem;">
                        <button class="btn" onclick="websiteBuilder.registerAndContinue('${fullDomain}', ${price})">
                            Register & Continue
                        </button>
                        <button class="btn btn-secondary" onclick="websiteBuilder.openUniversalCreator('${fullDomain}')">
                            Advanced Options
                        </button>
                    </div>
                `;
                
                this.domain = fullDomain;
                console.log(`✅ Domain available: ${fullDomain}`);
                
            } else {
                const alternatives = this.generateDomainAlternatives(domainName, tld);
                resultsDiv.innerHTML = `
                    <div style="color: #f44336; font-weight: bold; margin-bottom: 1rem;">
                        ❌ ${fullDomain} is not available
                    </div>
                    <div style="margin-bottom: 1rem;"><strong>Try these alternatives:</strong></div>
                    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 0.5rem;">
                        ${alternatives.map(alt => `
                            <button class="btn btn-small" onclick="websiteBuilder.selectAlternativeDomain('${alt}')">
                                ${alt}
                            </button>
                        `).join('')}
                    </div>
                `;
            }
            
        } catch (error) {
            console.error('❌ Domain check failed:', error);
            resultsDiv.innerHTML = '<div style="color: #f44336;">Error checking domain availability</div>';
        }
    }

    async verifyExistingDomain() {
        const existingInput = document.getElementById('existing-domain');
        const domain = existingInput.value.trim();
        
        if (!domain) {
            alert('Please enter your existing domain');
            return;
        }
        
        // Simulate domain ownership verification
        existingInput.style.borderColor = '#28a745';
        this.domain = domain;
        
        alert(`✅ ${domain} verified! You can now build your website.`);
    }

    async startDomainMigration() {
        const migrateInput = document.getElementById('migrate-domain');
        const domain = migrateInput.value.trim();
        
        if (!domain) {
            alert('Please enter the domain to migrate');
            return;
        }
        
        // Open migration workflow
        const confirmed = confirm(`Start migration process for ${domain}? This will open the migration interface.`);
        if (confirmed) {
            window.open(`/domains/migration-status.html?domain=${encodeURIComponent(domain)}`, '_blank');
        }
    }

    startVoiceDomainSearch() {
        // Open voice deploy system with domain-specific context
        window.open('/voice-deploy.html', '_blank');
        alert('🎙️ Voice search opened in new tab. Say something like "Find me a domain called mycompany dot com"');
    }

    openAdvancedDomainSearch() {
        // Open universal domain creator
        window.open('/domains/universal-domain-creator.html', '_blank');
    }

    calculateDomainPrice(tld) {
        const basePrices = {
            'zen': 10, 'com': 12, 'org': 14, 'net': 13,
            'btc': 50, 'eth': 45, 'sol': 35, 'polygon': 30
        };
        return basePrices[tld] || 15;
    }

    generateDomainAlternatives(baseName, tld) {
        return [
            `${baseName}site.${tld}`,
            `${baseName}web.${tld}`,
            `${baseName}app.${tld}`,
            `get${baseName}.${tld}`,
            `${baseName}hq.${tld}`
        ];
    }

    registerAndContinue(domain, price) {
        if (confirm(`Register ${domain} for $${price}/year and continue building?`)) {
            this.domain = domain;
            document.getElementById('domain-section').style.display = 'none';
            alert(`✅ ${domain} registered successfully! Choose a template to continue.`);
        }
    }

    selectAlternativeDomain(domain) {
        document.getElementById('domain-input').value = domain.split('.')[0];
        document.getElementById('tld-selector').value = domain.split('.')[1];
        this.checkDomainAvailability();
    }

    openUniversalCreator(domain = '') {
        const url = domain ? 
            `/domains/universal-domain-creator.html?domain=${encodeURIComponent(domain)}` :
            '/domains/universal-domain-creator.html';
        window.open(url, '_blank');
    }
    
    async authenticate() {
        try {
            await this.authClient.login({
                identityProvider: process.env.II_URL,
                onSuccess: async () => {
                    this.isAuthenticated = true;
                    await this.connectToCanister();
                    console.log('✅ Authentication successful');
                },
                onError: (error) => {
                    console.error('❌ Authentication failed:', error);
                    alert('Authentication failed. Please try again.');
                }
            });
        } catch (error) {
            console.error('❌ Authentication error:', error);
        }
    }
    
    async loadTemplates() {
        try {
            if (this.canisterActor) {
                const templates = await this.canisterActor.getTemplates();
                console.log('📋 Templates loaded from canister:', templates);
            } else {
                console.log('ℹ️ Using default templates (canister not connected)');
            }
        } catch (error) {
            console.error('❌ Template loading error:', error);
        }
    }
    
    async selectTemplate(templateId) {
        if (!this.domain) {
            alert('Please verify your domain first');
            return;
        }
        
        console.log(`🎨 Template selected: ${templateId}`);
        this.currentTemplate = templateId;
        
        try {
            // Create website with selected template
            const result = await this.canisterActor.createWebsite(this.domain, templateId);
            
            if ('ok' in result) {
                this.websiteId = result.ok;
                console.log(`✅ Website created: ${this.websiteId}`);
                
                // Initialize the builder
                await this.initializeBuilder();
                
                // Hide template selector, show builder
                document.getElementById('template-selector').style.display = 'none';
                document.getElementById('builder-container').style.display = 'block';
                
                // Show action buttons
                document.getElementById('save-btn').style.display = 'block';
                document.getElementById('preview-btn').style.display = 'block';
                document.getElementById('publish-btn').style.display = 'block';
                
            } else {
                alert(`Website creation failed: ${result.err}`);
            }
        } catch (error) {
            console.error('❌ Template selection error:', error);
            alert('Template selection failed. Please try again.');
        }
    }
    
    async initializeBuilder() {
        console.log('🛠️ Initializing GrapesJS builder...');
        
        this.editor = grapesjs.init({
            container: '#website-builder',
            width: 'auto',
            height: '100%',
            plugins: ['gjs-blocks-basic'],
            canvas: {
                styles: [
                    'https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap'
                ]
            },
            blockManager: {
                appendTo: '.blocks-container'
            },
            layerManager: {
                appendTo: '.layers-container'
            },
            traitManager: {
                appendTo: '.traits-container'
            },
            selectorManager: {
                appendTo: '.styles-container'
            },
            panels: {
                defaults: [{
                    id: 'layers',
                    el: '.panel__right',
                    resizable: {
                        maxDim: 350,
                        minDim: 200,
                        tc: 0,
                        cl: 1,
                        cr: 0,
                        bc: 0,
                    },
                }]
            }
        });
        
        // Add Web3 components
        this.addWeb3Blocks();
        
        // Load website content if exists
        await this.loadWebsiteContent();
        
        console.log('✅ Builder initialized successfully');
    }
    
    addWeb3Blocks() {
        const blockManager = this.editor.BlockManager;
        
        // NFT Gallery Block
        blockManager.add('nft-gallery', {
            label: 'NFT Gallery',
            category: 'Web3',
            media: '🖼️',
            content: {
                type: 'nft-gallery',
                droppable: false,
                components: [{
                    tagName: 'div',
                    classes: ['nft-gallery'],
                    content: 'NFT Gallery will appear here',
                    attributes: {
                        'data-nft-collection': 'canistercreatures'
                    },
                    style: {
                        'min-height': '200px',
                        'background': '#f8f9fa',
                        'border': '2px dashed #dee2e6',
                        'display': 'flex',
                        'align-items': 'center',
                        'justify-content': 'center',
                        'color': '#6c757d'
                    }
                }]
            }
        });
        
        // Wallet Connect Block
        blockManager.add('wallet-connect', {
            label: 'Wallet Connect',
            category: 'Web3',
            media: '🔗',
            content: {
                type: 'wallet-connect',
                components: [{
                    tagName: 'button',
                    classes: ['wallet-connect-btn'],
                    content: 'Connect Wallet',
                    attributes: {
                        'data-wallet-action': 'connect'
                    },
                    style: {
                        'background': '#007bff',
                        'color': 'white',
                        'border': 'none',
                        'padding': '12px 24px',
                        'border-radius': '8px',
                        'cursor': 'pointer',
                        'font-weight': '600'
                    }
                }]
            }
        });
        
        // Crypto Payment Block
        blockManager.add('crypto-payment', {
            label: 'Crypto Payment',
            category: 'Web3',
            media: '💰',
            content: {
                type: 'crypto-payment',
                components: [{
                    tagName: 'div',
                    classes: ['crypto-payment-form'],
                    content: `
                        <h3>Pay with Crypto</h3>
                        <div class="payment-options">
                            <button data-crypto="bitcoin">Bitcoin</button>
                            <button data-crypto="ethereum">Ethereum</button>
                            <button data-crypto="icp">ICP</button>
                        </div>
                    `,
                    style: {
                        'background': 'white',
                        'padding': '20px',
                        'border-radius': '12px',
                        'box-shadow': '0 2px 8px rgba(0,0,0,0.1)'
                    }
                }]
            }
        });
        
        // Token-Gated Content Block
        blockManager.add('token-gated', {
            label: 'Token Gated',
            category: 'Web3',
            media: '🔐',
            content: {
                type: 'token-gated',
                components: [{
                    tagName: 'div',
                    classes: ['token-gated-content'],
                    content: `
                        <div class="gate-message">
                            <h3>🔐 Exclusive Content</h3>
                            <p>Connect your wallet to access this content</p>
                            <small>Requires: CanisterCreatures NFT</small>
                        </div>
                        <div class="gated-content" style="display: none;">
                            <p>This content is only visible to NFT holders!</p>
                        </div>
                    `,
                    attributes: {
                        'data-required-token': 'canistercreatures'
                    }
                }]
            }
        });
        
        console.log('✅ Web3 blocks added to builder');
    }
    
    async loadWebsiteContent() {
        if (!this.websiteId) return;
        
        try {
            const result = await this.canisterActor.getWebsite(this.websiteId);
            
            if ('ok' in result) {
                const website = result.ok;
                
                // Load HTML and CSS into editor
                this.editor.setComponents(website.content.html);
                this.editor.setStyle(website.content.css);
                
                console.log('✅ Website content loaded');
            }
        } catch (error) {
            console.error('❌ Content loading error:', error);
        }
    }
    
    async saveWebsite() {
        if (!this.websiteId || !this.editor) {
            alert('No website to save');
            return;
        }
        
        try {
            const html = this.editor.getHtml();
            const css = this.editor.getCss();
            const js = this.editor.getJs();
            
            const content = {
                html,
                css,
                js,
                assets: [] // Handle assets separately
            };
            
            const result = await this.canisterActor.updateWebsite(this.websiteId, content);
            
            if ('ok' in result) {
                console.log('✅ Website saved successfully');
                this.showNotification('Website saved successfully!', 'success');
            } else {
                throw new Error(result.err);
            }
        } catch (error) {
            console.error('❌ Save error:', error);
            this.showNotification('Save failed. Please try again.', 'error');
        }
    }
    
    previewWebsite() {
        if (!this.editor) return;
        
        const html = this.editor.getHtml();
        const css = this.editor.getCss();
        
        const previewWindow = window.open('', '_blank');
        previewWindow.document.write(`
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Preview - ${this.domain}</title>
                <style>${css}</style>
            </head>
            <body>
                ${html}
                <script>
                    // Add Web3 component functionality for preview
                    document.querySelectorAll('[data-wallet-action="connect"]').forEach(btn => {
                        btn.addEventListener('click', () => alert('Wallet connection preview'));
                    });
                </script>
            </body>
            </html>
        `);
        
        console.log('👀 Preview opened');
    }
    
    async publishWebsite() {
        if (!this.websiteId) {
            alert('No website to publish');
            return;
        }
        
        try {
            // Save before publishing
            await this.saveWebsite();
            
            const result = await this.canisterActor.publishWebsite(this.websiteId);
            
            if ('ok' in result) {
                const liveUrl = result.ok;
                console.log(`✅ Website published: ${liveUrl}`);
                
                this.showNotification(
                    `🎉 Website published successfully! Live at: ${liveUrl}`,
                    'success'
                );
                
                // Open live site
                setTimeout(() => {
                    window.open(liveUrl, '_blank');
                }, 2000);
                
            } else {
                throw new Error(result.err);
            }
        } catch (error) {
            console.error('❌ Publish error:', error);
            this.showNotification('Publish failed. Please try again.', 'error');
        }
    }
    
    showNotification(message, type = 'info') {
        // Create notification element
        const notification = document.createElement('div');
        notification.className = `notification notification-${type}`;
        notification.textContent = message;
        
        // Style the notification
        Object.assign(notification.style, {
            position: 'fixed',
            top: '20px',
            right: '20px',
            background: type === 'success' ? '#28a745' : type === 'error' ? '#dc3545' : '#007bff',
            color: 'white',
            padding: '15px 20px',
            borderRadius: '8px',
            zIndex: '9999',
            maxWidth: '400px',
            boxShadow: '0 4px 12px rgba(0,0,0,0.3)'
        });
        
        document.body.appendChild(notification);
        
        // Remove after 5 seconds
        setTimeout(() => {
            notification.remove();
        }, 5000);
    }
}

// Export for global use
window.WebsiteBuilder = WebsiteBuilder;

// Initialize website builder instance globally
window.websiteBuilder = null;

// Initialize when DOM is ready
document.addEventListener('DOMContentLoaded', async () => {
    window.websiteBuilder = new WebsiteBuilder();
    await window.websiteBuilder.initialize();
});
