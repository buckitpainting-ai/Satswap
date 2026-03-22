// 🏰 DOMAIN MANAGER - Frontend JavaScript
// Connects to PolyArt canister for self-service domain management

// Uses globals from dfinity-shim.js (no ES module imports — loaded as regular script)

// PolyArt Canister Interface
const polyArtInterface = ({ IDL }) => {
  return IDL.Service({
    'getUserDomainConfigs': IDL.Func(
      [IDL.Principal],
      [IDL.Vec(IDL.Tuple(IDL.Text, IDL.Record({
        'targetUrl': IDL.Text,
        'configured': IDL.Bool
      })))],
      ['query']
    ),
    'setDomainRouting': IDL.Func(
      [IDL.Text, IDL.Text],
      [IDL.Variant({
        'ok': IDL.Null,
        'err': IDL.Text
      })],
      []
    ),
    'getDomainRouting': IDL.Func(
      [IDL.Text],
      [IDL.Variant({
        'ok': IDL.Record({
          'targetUrl': IDL.Text,
          'owner': IDL.Principal
        }),
        'err': IDL.Text
      })],
      ['query']
    )
  });
};

class DomainManager {
  constructor() {
    this.agent = null;
    this.actor = null;
    this.principal = null;
    this.domains = [];
    this.canisterId = 'vzfue-giaaa-aaaao-a4oya-cai';
    this.init();
  }

  async init() {
    try {
      // Wait for dfinity-shim to finish loading
      if (window.__dfinityReady) await window.__dfinityReady;

      await this.setupAgent();
      await this.connectWallet();
      await this.loadUserDomains();
      this.renderDomains();
    } catch (error) {
      console.error('Initialization failed:', error);
      this.showError('Failed to connect to Internet Computer. Please refresh and try again.');
    }
  }

  async setupAgent() {
    const HttpAgent = window.ic && window.ic.HttpAgent;
    const Actor = window.ic && window.ic.Actor;
    if (!HttpAgent || !Actor) {
      throw new Error('@dfinity/agent not loaded');
    }

    // Create agent for IC connection
    this.agent = new HttpAgent({
      host: 'https://ic0.app'
    });

    // Create actor for PolyArt canister
    this.actor = Actor.createActor(polyArtInterface, {
      agent: this.agent,
      canisterId: this.canisterId,
    });
  }

  async connectWallet() {
    // Connect to Internet Identity or Plug wallet
    if (window.ic?.plug) {
      // Plug Wallet
      const connected = await window.ic.plug.requestConnect({
        whitelist: [this.canisterId],
        host: 'https://ic0.app'
      });
      
      if (connected) {
        this.principal = await window.ic.plug.agent.getPrincipal();
        this.agent = window.ic.plug.agent;
        this.actor = window.ic.plug.createActor({
          canisterId: this.canisterId,
          interfaceFactory: polyArtInterface
        });
      }
    } else {
      // Fallback: use anonymous identity for read-only
      console.warn('No wallet detected. Using anonymous identity for read-only access.');
      const Principal = window.ic && window.ic.Principal;
      this.principal = Principal ? Principal.anonymous() : null;
    }
  }

  async loadUserDomains() {
    if (!this.principal || !this.actor) {
      throw new Error('Not connected to wallet');
    }

    try {
      const result = await this.actor.getUserDomainConfigs(this.principal);
      
      this.domains = result.map(([domain, config]) => ({
        name: domain,
        configured: config.configured,
        targetUrl: config.targetUrl || '',
        isEditing: false,
        isSaving: false
      }));

      this.updateStats();
      
    } catch (error) {
      console.error('Failed to load domains:', error);
      throw error;
    }
  }

  updateStats() {
    const total = this.domains.length;
    const configured = this.domains.filter(d => d.configured).length;
    const unconfigured = total - configured;

    document.getElementById('totalDomains').textContent = total;
    document.getElementById('configuredDomains').textContent = configured;
    document.getElementById('unconfiguredDomains').textContent = unconfigured;
  }

  renderDomains() {
    const loading = document.getElementById('loading');
    const grid = document.getElementById('domainGrid');
    
    loading.style.display = 'none';
    grid.style.display = 'grid';

    if (this.domains.length === 0) {
      grid.innerHTML = `
        <div style="grid-column: 1 / -1; text-align: center; padding: 40px;">
          <h3>🎯 No domains found</h3>
          <p>You don't own any .btc domains yet. Visit the marketplace to mint some!</p>
        </div>
      `;
      return;
    }

    grid.innerHTML = this.domains.map(domain => this.renderDomainCard(domain)).join('');
  }

  renderDomainCard(domain) {
    const statusClass = domain.configured ? 'status-configured' : 'status-unconfigured';
    const statusText = domain.configured ? 'Configured' : 'Not Configured';
    
    return `
      <div class="domain-card">
        <div class="domain-name">${domain.name}</div>
        
        <div class="domain-status">
          <div class="status-dot ${statusClass}"></div>
          <span>${statusText}</span>
        </div>
        
        ${domain.configured ? `
          <div class="current-target">
            <strong>Current Target:</strong><br>
            ${domain.targetUrl || 'Default (domain info page)'}
          </div>
        ` : ''}
        
        <div class="input-group">
          <label>Routing Type:</label>
          <select id="type-${domain.name}" ${domain.isSaving ? 'disabled' : ''}>
            <option value="url">Custom Website URL</option>
            <option value="canister">IC Canister ID</option>
            <option value="default">Default (Domain Info Page)</option>
          </select>
        </div>
        
        <div class="input-group">
          <label>Target URL or Canister ID:</label>
          <input 
            type="text" 
            id="target-${domain.name}"
            placeholder="https://yoursite.com or canister-id"
            value="${domain.targetUrl}"
            ${domain.isSaving ? 'disabled' : ''}
          >
        </div>
        
        <button 
          class="btn" 
          onclick="domainManager.saveDomainConfig('${domain.name}')"
          ${domain.isSaving ? 'disabled' : ''}
        >
          ${domain.isSaving ? '⏳ Saving...' : '💾 Save Configuration'}
        </button>
        
        ${domain.configured ? `
          <button 
            class="btn" 
            onclick="window.open('https://${domain.name}', '_blank')"
            style="margin-top: 10px; background: linear-gradient(135deg, #10B981, #059669);"
          >
            🌐 Visit Domain
          </button>
        ` : ''}
      </div>
    `;
  }

  async saveDomainConfig(domainName) {
    const domain = this.domains.find(d => d.name === domainName);
    if (!domain) return;

    const typeSelect = document.getElementById(`type-${domainName}`);
    const targetInput = document.getElementById(`target-${domainName}`);
    
    const routingType = typeSelect.value;
    let targetUrl = targetInput.value.trim();

    // Validate and format target URL
    if (routingType === 'default') {
      targetUrl = '';
    } else if (routingType === 'canister') {
      if (!targetUrl) {
        this.showError('Please enter a canister ID');
        return;
      }
      targetUrl = `https://${targetUrl}.ic0.app`;
    } else if (routingType === 'url') {
      if (!targetUrl) {
        this.showError('Please enter a URL');
        return;
      }
      if (!targetUrl.startsWith('http://') && !targetUrl.startsWith('https://')) {
        targetUrl = 'https://' + targetUrl;
      }
    }

    // Set saving state
    domain.isSaving = true;
    this.renderDomains();

    try {
      const result = await this.actor.setDomainRouting(domainName, targetUrl);
      
      if ('ok' in result) {
        // Success
        domain.targetUrl = targetUrl;
        domain.configured = targetUrl !== '';
        domain.isSaving = false;
        
        this.showSuccess(`✅ ${domainName} configuration saved successfully!`);
        this.updateStats();
        this.renderDomains();
        
      } else {
        // Error from canister
        throw new Error(result.err);
      }
      
    } catch (error) {
      console.error('Failed to save domain config:', error);
      domain.isSaving = false;
      this.renderDomains();
      this.showError(`Failed to save configuration: ${error.message}`);
    }
  }

  showError(message) {
    this.showMessage(message, 'error');
  }

  showSuccess(message) {
    this.showMessage(message, 'success');
  }

  showMessage(message, type) {
    // Remove existing messages
    const existing = document.querySelectorAll('.error, .success');
    existing.forEach(el => el.remove());

    // Create new message
    const messageEl = document.createElement('div');
    messageEl.className = type;
    messageEl.textContent = message;
    
    // Insert at top of container
    const container = document.querySelector('.container');
    container.insertBefore(messageEl, container.firstChild);

    // Auto-remove after 5 seconds
    setTimeout(() => {
      messageEl.remove();
    }, 5000);
  }
}

// Initialize when page loads
const domainManager = new DomainManager();

// Make it globally available for button clicks
window.domainManager = domainManager;
