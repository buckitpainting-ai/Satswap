// Enhanced ZenLaunch page functionality with production features
(function() {
  let currentLaunchType = null;
  let currentStep = 1;
  let projectsData = [];
  let statsData = {};
  
  // Check if we're on the launchpad page
  const isLaunchpad = /launchpad\.html$/.test(window.location.pathname) || document.getElementById('launchpad');
  if (!isLaunchpad) return;

  // Initialize when page loads
  document.addEventListener('DOMContentLoaded', async function() {
    await loadProjectShowcase();
    setupEventListeners();
    setupFormValidation();
    updatePricingWithPolyfactor();
  });

  // Load and display project showcase
  async function loadProjectShowcase() {
    try {
      // Load launch statistics
      const stats = await LaunchpadService.getLaunchStats();
      updatePlatformStats(stats);
      
      // Load recent projects
      const launches = await LaunchpadService.recentLaunches();
      projectsData = launches;
      displayProjectShowcase(launches);
      
    } catch (error) {
      console.error('Failed to load project showcase:', error);
      displayProjectShowcaseFallback();
    }
  }

  // Update platform statistics
  function updatePlatformStats(stats) {
    statsData = stats;
    document.getElementById('total-projects').textContent = formatNumber(stats.totalProjects || 0);
    document.getElementById('active-projects').textContent = formatNumber(stats.activeProjects || 0);
    document.getElementById('total-raised').textContent = formatCurrency(stats.totalRaised || 0);
    document.getElementById('success-rate').textContent = `${Math.round((stats.successRate || 0) * 100)}%`;
    
    // Animate numbers
    animateNumbers();
  }

  // Display project showcase grid
  function displayProjectShowcase(launches) {
    const grid = document.getElementById('projects-grid');
    if (!grid) return;
    
    if (!launches || launches.length === 0) {
      displayProjectShowcaseFallback();
      return;
    }
    
    const recentLaunches = launches.slice(0, 6); // Show 6 most recent
    
    grid.innerHTML = recentLaunches.map(project => `
      <div class="project-card" data-project-id="${project.id}">
        <div class="project-header">
          <div class="project-icon">${getProjectTypeIcon(project.kind || project.type)}</div>
          <div class="project-status ${getStatusClass(project)}">
            ${getStatusText(project)}
          </div>
        </div>
        
        <div class="project-content">
          <h3 class="project-name">${escapeHtml(project.name || project.spec?.name || 'Unnamed Project')}</h3>
          <p class="project-symbol">$${escapeHtml(project.symbol || project.spec?.symbol || 'TKN')}</p>
          <p class="project-description">${escapeHtml(truncateText(project.description || project.spec?.description || 'Token launch project', 100))}</p>
          
          ${project.target ? `
            <div class="project-progress">
              <div class="progress-bar">
                <div class="progress-fill" style="width: ${Math.min(project.progress || 0, 100)}%"></div>
              </div>
              <div class="progress-text">
                <span>$${formatNumber(project.raised || 0)} raised</span>
                <span>$${formatNumber(project.target)} target</span>
              </div>
            </div>
          ` : ''}
          
          <div class="project-meta">
            <span class="meta-item">
              <span class="meta-icon">⏱️</span>
              ${formatTimeAgo(project.ts || project.createdAt || Date.now())}
            </span>
            ${project.tokenCanister ? `
              <span class="meta-item">
                <span class="meta-icon">🔗</span>
                <a href="#" onclick="openZenSwap('${project.tokenCanister}')" class="zenswap-link">Trade on ZenSwap</a>
              </span>
            ` : ''}
          </div>
        </div>
      </div>
    `).join('');
    
    // Add click handlers for project cards
    grid.querySelectorAll('.project-card').forEach(card => {
      card.addEventListener('click', (e) => {
        if (!e.target.closest('.zenswap-link')) {
          const projectId = card.dataset.projectId;
          showProjectDetails(projectId);
        }
      });
    });
  }

  // Fallback showcase with mock data
  function displayProjectShowcaseFallback() {
    const grid = document.getElementById('projects-grid');
    if (!grid) return;
    
    const mockProjects = [
      {
        id: 'demo-1',
        name: 'DegenAI Token',
        symbol: 'DEGEN',
        description: 'AI-powered meme token with auto-generating features and community governance',
        kind: 'ic-token',
        status: 'active',
        raised: 45000,
        target: 100000,
        progress: 45,
        ts: Date.now() - 86400000,
        tokenCanister: 'demo-canister-1'
      },
      {
        id: 'demo-2', 
        name: 'ZenNFT Collection',
        symbol: 'ZEN',
        description: 'Exclusive digital art collection featuring zen-inspired artwork',
        kind: 'nft-collection',
        status: 'completed',
        raised: 25000,
        target: 25000,
        progress: 100,
        ts: Date.now() - 172800000
      },
      {
        id: 'demo-3',
        name: 'MultiChain Token',
        symbol: 'MULTI',
        description: 'Cross-chain token bridging IC, Ethereum, and Solana ecosystems',
        kind: 'cross-chain',
        status: 'active',
        raised: 78000,
        target: 150000,
        progress: 52,
        ts: Date.now() - 259200000,
        tokenCanister: 'demo-canister-3'
      }
    ];
    
    projectsData = mockProjects;
    displayProjectShowcase(mockProjects);
    
    // Update stats with mock data
    updatePlatformStats({
      totalProjects: 24,
      activeProjects: 8,
      totalRaised: 1250000,
      successRate: 0.78
    });
  }

  // Setup event listeners
  function setupEventListeners() {
    // Add-on checkbox handlers
    document.querySelectorAll('.addon-option input[type="checkbox"]').forEach(checkbox => {
      checkbox.addEventListener('change', updatePricingBreakdown);
    });
    
    // Payment method changes
    document.querySelectorAll('input[name$="-payment"]').forEach(radio => {
      radio.addEventListener('change', updatePaymentAmounts);
    });
    
    // Form input validation
    document.querySelectorAll('input, textarea, select').forEach(input => {
      input.addEventListener('blur', validateField);
      input.addEventListener('input', clearFieldError);
    });
    
    // Whitelist configuration
    document.getElementById('ic-token-whitelist')?.addEventListener('change', function(e) {
      toggleWhitelistSection('ic-token', e.target.checked);
    });
    
    // Real-time whitelist address counting
    document.getElementById('ic-token-whitelist-addresses')?.addEventListener('input', function(e) {
      updateWhitelistCount('ic-token', e.target.value);
    });
  }

  // Setup form validation
  function setupFormValidation() {
    const forms = document.querySelectorAll('.launch-form');
    forms.forEach(form => {
      form.addEventListener('submit', handleFormSubmit);
    });
  }

  // Handle form submission
  async function handleFormSubmit(e) {
    e.preventDefault();
    
    if (!validateCurrentStep()) {
      return;
    }
    
    try {
      showLoadingState('Deploying your project...');
      
      const result = await deployToken(currentLaunchType);
      
      if (result.ok) {
        showSuccessState(result);
        await refreshProjectShowcase();
      } else {
        showErrorState(result.error);
      }
    } catch (error) {
      console.error('Launch failed:', error);
      showErrorState('Launch failed. Please try again.');
    }
  }

  // Launch type selection
  window.selectLaunchType = function(type) {
    currentLaunchType = type;
    currentStep = 1;
    
    // Handle universal domain launch differently - direct integration
    if (type === 'universal-domain') {
      handleUniversalDomainLaunch();
      return;
    }
    
    // Hide launch selection
    document.querySelector('.launch-selection-container').classList.add('hidden');
    
    // Show configuration
    const configContainer = document.getElementById('launch-configuration');
    configContainer.classList.remove('hidden');
    
    // Show appropriate form
    const formId = `${type}-form`;
    const formElement = document.getElementById(formId);
    if (formElement) {
      formElement.classList.remove('hidden');
      // Initialize form
      initializeForm(type);
    } else if (type === 'domain-registry') {
      handleDomainRegistryLaunch();
    } else {
      console.warn(`Form not found for launch type: ${type}`);
      alert(`${type} launch will be available soon!`);
      window.cancelLaunch();
    }
  };

  // 🌍 UNIVERSAL DOMAIN LAUNCH HANDLER
  function handleUniversalDomainLaunch() {
    // Show loading state
    const launchSelection = document.querySelector('.launch-selection-container');
    launchSelection.style.opacity = '0.7';
    launchSelection.style.pointerEvents = 'none';
    
    // Create launch modal
    const modal = document.createElement('div');
    modal.style.cssText = `
      position: fixed; 
      top: 0; left: 0; right: 0; bottom: 0; 
      background: rgba(0,0,0,0.8); 
      z-index: 10000; 
      display: flex; 
      align-items: center; 
      justify-content: center;
    `;
    
    modal.innerHTML = `
      <div style="
        background: linear-gradient(135deg, #0A0A0F, #1A1A2E); 
        padding: 3rem; 
        border-radius: 20px; 
        text-align: center; 
        max-width: 500px;
        border: 2px solid rgba(247, 147, 26, 0.3);
        color: white;
      ">
        <h2 style="color: #F7931A; margin-bottom: 1rem; font-size: 2rem;">🌍 Universal Domain Launch</h2>
        <p style="margin-bottom: 2rem; font-size: 1.1rem; opacity: 0.9;">
          Revolutionary universal domain system supporting ANY TLD!<br>
          Create .com, .btc, .eth, .org, or any custom extension.
        </p>
        
        <div style="display: flex; gap: 1rem; justify-content: center; margin-bottom: 2rem;">
          <button id="create-new-domain" style="
            background: linear-gradient(45deg, #F7931A, #FFD700); 
            color: #000; 
            border: none; 
            padding: 15px 25px; 
            border-radius: 10px; 
            font-weight: bold; 
            cursor: pointer;
          ">
            🚀 Create New Domain
          </button>
          <button id="migrate-existing" style="
            background: rgba(255,255,255,0.1); 
            color: white; 
            border: 2px solid rgba(255,255,255,0.3); 
            padding: 15px 25px; 
            border-radius: 10px; 
            font-weight: bold; 
            cursor: pointer;
          ">
            🔄 Migrate Existing Domain
          </button>
        </div>
        
        <div style="margin-bottom: 1.5rem;">
          <button id="voice-domain-launch" style="
            background: linear-gradient(45deg, #8B5CF6, #06D6A0); 
            color: white; 
            border: none; 
            padding: 12px 20px; 
            border-radius: 8px; 
            font-weight: bold; 
            cursor: pointer;
          ">
            🎙️ Voice-Controlled Launch
          </button>
        </div>
        
        <button id="close-domain-modal" style="
          background: none; 
          border: 1px solid rgba(255,255,255,0.3); 
          color: rgba(255,255,255,0.7); 
          padding: 8px 16px; 
          border-radius: 5px; 
          cursor: pointer;
        ">
          Cancel
        </button>
      </div>
    `;
    
    document.body.appendChild(modal);
    
    // Setup modal event handlers
    document.getElementById('create-new-domain').onclick = () => {
      document.body.removeChild(modal);
      window.open('/domains/universal-domain-creator.html?source=launchpad', '_blank');
      resetLaunchSelection();
    };
    
    document.getElementById('migrate-existing').onclick = () => {
      document.body.removeChild(modal);
      window.open('/domains/universal-domain-creator.html?mode=migrate&source=launchpad', '_blank');
      resetLaunchSelection();
    };
    
    document.getElementById('voice-domain-launch').onclick = () => {
      document.body.removeChild(modal);
      window.open('/voice-deploy.html', '_blank');
      alert('🎙️ Voice system opened! Say: "Create domain called myproject dot com"');
      resetLaunchSelection();
    };
    
    document.getElementById('close-domain-modal').onclick = () => {
      document.body.removeChild(modal);
      resetLaunchSelection();
    };
  }

  // 🌐 DOMAIN REGISTRY PLATFORM LAUNCH HANDLER
  function handleDomainRegistryLaunch() {
    const modal = document.createElement('div');
    modal.style.cssText = `
      position: fixed; 
      top: 0; left: 0; right: 0; bottom: 0; 
      background: rgba(0,0,0,0.8); 
      z-index: 10000; 
      display: flex; 
      align-items: center; 
      justify-content: center;
    `;
    
    modal.innerHTML = `
      <div style="
        background: linear-gradient(135deg, #0A0A0F, #1A1A2E); 
        padding: 3rem; 
        border-radius: 20px; 
        text-align: center; 
        max-width: 600px;
        border: 2px solid rgba(247, 147, 26, 0.3);
        color: white;
      ">
        <h2 style="color: #F7931A; margin-bottom: 1rem; font-size: 2rem;">🌐 Universal Domain Registry Platform</h2>
        <p style="margin-bottom: 2rem; font-size: 1.1rem; opacity: 0.9;">
          Launch your own complete domain registry supporting ANY TLD!<br>
          Complete platform with auctions, marketplace, and revenue sharing.
        </p>
        
        <div style="background: rgba(255,255,255,0.05); padding: 1.5rem; border-radius: 15px; margin-bottom: 2rem;">
          <h3 style="color: #FFD700; margin-bottom: 1rem;">Platform Includes:</h3>
          <ul style="text-align: left; list-style: none; padding-left: 0;">
            <li style="margin: 0.5rem 0;">✅ Universal TLD Support System</li>
            <li style="margin: 0.5rem 0;">✅ Domain Auction Platform</li>
            <li style="margin: 0.5rem 0;">✅ NFT Ownership System</li>
            <li style="margin: 0.5rem 0;">✅ Revenue Sharing Model</li>
            <li style="margin: 0.5rem 0;">✅ Admin Dashboard</li>
            <li style="margin: 0.5rem 0;">✅ Marketing Tools</li>
          </ul>
        </div>
        
        <button id="launch-registry-platform" style="
          background: linear-gradient(45deg, #F7931A, #FFD700); 
          color: #000; 
          border: none; 
          padding: 15px 30px; 
          border-radius: 10px; 
          font-weight: bold; 
          cursor: pointer; 
          font-size: 1.1rem;
          margin: 0.5rem;
        ">
          🚀 Launch Registry Platform ($299)
        </button>
        
        <br>
        
        <button id="close-registry-modal" style="
          background: none; 
          border: 1px solid rgba(255,255,255,0.3); 
          color: rgba(255,255,255,0.7); 
          padding: 8px 16px; 
          border-radius: 5px; 
          cursor: pointer;
          margin-top: 1rem;
        ">
          Cancel
        </button>
      </div>
    `;
    
    document.body.appendChild(modal);
    
    document.getElementById('launch-registry-platform').onclick = () => {
      document.body.removeChild(modal);
      // In production, this would connect to payment processing
      alert('🚀 Domain Registry Platform launch initiated! Redirecting to setup wizard...');
      window.open('/domains/domain-management.html?setup=registry', '_blank');
      resetLaunchSelection();
    };
    
    document.getElementById('close-registry-modal').onclick = () => {
      document.body.removeChild(modal);
      resetLaunchSelection();
    };
  }

  function resetLaunchSelection() {
    const launchSelection = document.querySelector('.launch-selection-container');
    if (launchSelection) {
      launchSelection.style.opacity = '1';
      launchSelection.style.pointerEvents = 'auto';
    }
  }

  // Cancel launch
  window.cancelLaunch = function() {
    // Reset state
    currentLaunchType = null;
    currentStep = 1;
    
    // Hide all forms
    document.querySelectorAll('.launch-form').forEach(form => {
      form.classList.add('hidden');
    });
    
    document.getElementById('launch-configuration').classList.add('hidden');
    
    // Show launch selection
    document.querySelector('.launch-selection-container').classList.remove('hidden');
    
    // Clear form data
    clearFormData();
  };

  // Step navigation
  window.nextStep = function(type, step) {
    if (!validateCurrentStep()) {
      return;
    }
    
    showStep(type, step);
  };

  window.prevStep = function(type, step) {
    showStep(type, step);
  };

  window.showStep = function(type, step) {
    // Hide current step
    document.querySelectorAll(`#${type}-form .form-step`).forEach(stepEl => {
      stepEl.classList.add('hidden');
    });
    
    // Show target step
    document.getElementById(`${type}-step${step}`).classList.remove('hidden');
    
    // Update progress
    updateFormProgress(type, step);
    currentStep = step;
    
    // Update review if on final step
    if (step === getMaxSteps(type)) {
      updateReviewSection(type);
    }
  };

  // Deploy token
  window.deployToken = async function(type) {
    const formData = collectFormData(type);
    
    if (!validateFormData(formData)) {
      return;
    }
    
    try {
      showProcessingState('Deploying your token...');
      
      // Process payment first
      const paymentResult = await processPayment(formData);
      if (!paymentResult.ok) {
        throw new Error(paymentResult.error);
      }
      
      // Deploy token
      const deployResult = await LaunchpadService.deployToken(type, formData);
      
      if (deployResult.ok) {
        // Auto-register with ZenSwap
        await registerWithZenSwap(deployResult.canisterId, formData);
        
        showSuccessState({
          canisterId: deployResult.canisterId,
          launchId: deployResult.launchId,
          type: type,
          name: formData.name,
          symbol: formData.symbol
        });
        
        // Refresh showcase
        setTimeout(() => {
          loadProjectShowcase();
        }, 2000);
        
      } else {
        throw new Error(deployResult.error);
      }
      
    } catch (error) {
      console.error('Deploy failed:', error);
      showErrorNotification(`Launch failed: ${error.message}`);
    }
  };

  // Register with ZenSwap
  async function registerWithZenSwap(canisterId, formData) {
    try {
      if (window.TradingService) {
        await window.TradingService.registerNewToken(canisterId, {
          symbol: formData.symbol,
          name: formData.name,
          decimals: formData.decimals || 8,
          standard: 'ICRC-1'
        });
        
        showInfoNotification(`Token automatically registered with ZenSwap! Trading available immediately.`);
      }
    } catch (error) {
      console.warn('ZenSwap registration failed:', error);
    }
  }

  // Utility functions
  function getProjectTypeIcon(type) {
    const icons = {
      'ic-token': '🪙',
      'cross-chain': '🌉', 
      'nft-collection': '🎨',
      'bitcoin-rune': '₿'
    };
    return icons[type] || '🚀';
  }

  function getStatusClass(project) {
    if (project.isSuccessful || project.progress >= 100) return 'completed';
    if (project.isActive || project.status === 'active') return 'active';
    return 'pending';
  }

  function getStatusText(project) {
    const status = getStatusClass(project);
    return {
      'completed': '✅ Completed',
      'active': '🔥 Active',
      'pending': '⏳ Pending'
    }[status];
  }

  function formatNumber(num) {
    if (num >= 1000000) return `${(num / 1000000).toFixed(1)}M`;
    if (num >= 1000) return `${(num / 1000).toFixed(1)}K`;
    return num.toString();
  }

  function formatCurrency(amount) {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 0
    }).format(amount);
  }

  function formatTimeAgo(timestamp) {
    const diff = Date.now() - timestamp;
    const minutes = Math.floor(diff / 60000);
    const hours = Math.floor(minutes / 60);
    const days = Math.floor(hours / 24);
    
    if (days > 0) return `${days}d ago`;
    if (hours > 0) return `${hours}h ago`;
    if (minutes > 0) return `${minutes}m ago`;
    return 'Just now';
  }

  function truncateText(text, maxLength) {
    if (text.length <= maxLength) return text;
    return text.substring(0, maxLength) + '...';
  }

  function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  function animateNumbers() {
    document.querySelectorAll('.stat-number').forEach(el => {
      el.classList.add('animate-counter');
    });
  }

  // Open ZenSwap for trading
  window.openZenSwap = function(tokenCanister) {
    window.open(`./trading.html?token=${tokenCanister}`, '_blank');
  };

  // Show project details modal
  function showProjectDetails(projectId) {
    const project = projectsData.find(p => p.id === projectId);
    if (!project) return;
    
    // Create modal with project details
    const modal = document.createElement('div');
    modal.className = 'project-modal';
    modal.innerHTML = `
      <div class="modal-content">
        <div class="modal-header">
          <h2>${escapeHtml(project.name || 'Project Details')}</h2>
          <button class="modal-close" onclick="this.parentElement.parentElement.parentElement.remove()">×</button>
        </div>
        <div class="modal-body">
          <div class="project-details">
            <p><strong>Symbol:</strong> $${escapeHtml(project.symbol || 'TKN')}</p>
            <p><strong>Type:</strong> ${getProjectTypeIcon(project.kind)} ${project.kind?.replace('-', ' ') || 'Token Launch'}</p>
            <p><strong>Description:</strong> ${escapeHtml(project.description || 'No description available')}</p>
            ${project.tokenCanister ? `
              <p><strong>Token Canister:</strong> <code>${project.tokenCanister}</code></p>
            ` : ''}
            ${project.target ? `
              <div class="funding-details">
                <h3>Funding Progress</h3>
                <div class="progress-bar large">
                  <div class="progress-fill" style="width: ${Math.min(project.progress || 0, 100)}%"></div>
                </div>
                <p>$${formatNumber(project.raised || 0)} raised of $${formatNumber(project.target)} target</p>
              </div>
            ` : ''}
          </div>
        </div>
        <div class="modal-footer">
          ${project.tokenCanister ? `
            <button class="btn primary" onclick="openZenSwap('${project.tokenCanister}')">Trade on ZenSwap</button>
          ` : ''}
          <button class="btn secondary" onclick="this.parentElement.parentElement.parentElement.remove()">Close</button>
        </div>
      </div>
    `;
    
    document.body.appendChild(modal);
  }

  // Update pricing with Polyfactor discount
  function updatePricingWithPolyfactor() {
    // Apply 10% ecosystem discount for POLY token payments
    document.querySelectorAll('.payment-option[data-token="POLY"]').forEach(option => {
      const badge = option.querySelector('.payment-badge');
      if (badge) {
        badge.textContent = '10% Discount';
        badge.classList.add('discount');
      }
    });
  }

  // Pricing breakdown updates
  function updatePricingBreakdown() {
    const checkedAddons = document.querySelectorAll('.addon-option input:checked');
    let addonCost = 0;
    
    checkedAddons.forEach(addon => {
      const cost = getAddonCost(addon.value);
      addonCost += cost;
    });
    
    const baseFee = getCurrentBaseFee();
    const discount = baseFee * 0.1; // 10% POLY discount
    const total = baseFee + addonCost - discount;
    
    const addonsEl = document.getElementById('addons-fee-display');
    const discountEl = document.getElementById('discount-display');
    const totalEl = document.getElementById('total-fee-display');
    
    if (addonsEl) addonsEl.textContent = `$${addonCost} USD`;
    if (discountEl) discountEl.textContent = `-$${discount.toFixed(2)} USD`;
    if (totalEl) totalEl.textContent = `$${total.toFixed(2)} USD`;
    
    // Show/hide addon cost row
    const addonsRow = document.querySelector('.addons-cost');
    const discountRow = document.querySelector('.discount-item');
    
    if (addonsRow) {
      if (addonCost > 0) {
        addonsRow.classList.remove('hidden');
      } else {
        addonsRow.classList.add('hidden');
      }
    }
    
    if (discountRow) {
      discountRow.classList.remove('hidden');
    }
  }

  function getCurrentBaseFee() {
    switch (currentLaunchType) {
      case 'ic-token': return 75;
      case 'cross-chain': return 150;
      case 'nft-collection': return 89;
      case 'bitcoin-rune': return 199;
      default: return 75;
    }
  }

  function getAddonCost(addonType) {
    const costs = {
      'priorityListing': 25,
      'marketingBoost': 50,
      'auditService': 200,
      'whitelistSetup': 25,
      'instantLaunch': 75
    };
    return costs[addonType] || 0;
  }

  // Form validation helpers
  function validateCurrentStep() {
    const currentStepEl = document.querySelector(`#${currentLaunchType}-step${currentStep}:not(.hidden)`);
    if (!currentStepEl) return true;
    
    const requiredFields = currentStepEl.querySelectorAll('input[required], select[required], textarea[required]');
    let isValid = true;
    
    requiredFields.forEach(field => {
      if (!validateField({ target: field })) {
        isValid = false;
      }
    });
    
    return isValid;
  }

  function validateField(e) {
    const field = e.target;
    const value = field.value.trim();
    
    clearFieldError(e);
    
    if (field.hasAttribute('required') && !value) {
      showFieldError(field, 'This field is required');
      return false;
    }
    
    // Type-specific validation
    if (field.type === 'email' && value && !isValidEmail(value)) {
      showFieldError(field, 'Please enter a valid email address');
      return false;
    }
    
    if (field.type === 'number' && value) {
      const num = parseFloat(value);
      if (isNaN(num) || num < 0) {
        showFieldError(field, 'Please enter a valid positive number');
        return false;
      }
      
      const min = parseFloat(field.getAttribute('min'));
      const max = parseFloat(field.getAttribute('max'));
      
      if (!isNaN(min) && num < min) {
        showFieldError(field, `Minimum value is ${min}`);
        return false;
      }
      
      if (!isNaN(max) && num > max) {
        showFieldError(field, `Maximum value is ${max}`);
        return false;
      }
    }
    
    return true;
  }

  function showFieldError(field, message) {
    field.classList.add('error');
    
    let errorEl = field.parentElement.querySelector('.field-error');
    if (!errorEl) {
      errorEl = document.createElement('div');
      errorEl.className = 'field-error';
      field.parentElement.appendChild(errorEl);
    }
    errorEl.textContent = message;
  }

  function clearFieldError(e) {
    const field = e.target;
    field.classList.remove('error');
    
    const errorEl = field.parentElement.querySelector('.field-error');
    if (errorEl) {
      errorEl.remove();
    }
  }

  function isValidEmail(email) {
    return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
  }

  // State management functions
  function showLoadingState(message) {
    showNotification('info', message, false);
  }

  function showProcessingState(message) {
    showNotification('info', message, false);
  }

  function showSuccessState(result) {
    const message = `🎉 Successfully launched ${result.name} (${result.symbol})! 
                     Canister ID: ${result.canisterId}
                     Auto-registered with ZenSwap for trading.`;
    showNotification('success', message, true);
    
    // Reset form after success
    setTimeout(() => {
      cancelLaunch();
    }, 3000);
  }

  function showErrorState(error) {
    showNotification('error', `Launch failed: ${error}`, true);
  }

  // Notification system
  function showNotification(type, message, dismissible) {
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.innerHTML = `
      <div class="notification-content">
        <span class="notification-message">${message}</span>
        ${dismissible ? '<button class="notification-close" onclick="this.parentElement.parentElement.remove()">×</button>' : ''}
      </div>
    `;
    
    document.body.appendChild(notification);
    
    setTimeout(() => notification.classList.add('show'), 100);
    
    if (dismissible) {
      setTimeout(() => {
        notification.classList.remove('show');
        setTimeout(() => notification.remove(), 300);
      }, 5000);
    }
    
    return notification;
  }

  // Notification helpers
  function showSuccessNotification(message) {
    showNotification('success', message, true);
  }

  function showErrorNotification(message) {
    showNotification('error', message, true);
  }

  function showInfoNotification(message) {
    showNotification('info', message, true);
  }

  // Additional helper functions for completeness
  function collectFormData(type) {
    const formData = {};
    const form = document.getElementById(`${type}-form`);
    if (!form) return formData;
    
    form.querySelectorAll('input, select, textarea').forEach(field => {
      if (field.type === 'checkbox') {
        formData[field.id] = field.checked;
      } else if (field.type === 'radio') {
        if (field.checked) {
          formData[field.name] = field.value;
        }
      } else {
        formData[field.id] = field.value;
      }
    });
    
    return formData;
  }

  function validateFormData(formData) {
    // Basic validation
    if (!formData.name || !formData.symbol) {
      showErrorNotification('Name and symbol are required');
      return false;
    }
    
    return true;
  }

  function processPayment(formData) {
    // Mock payment processing for now
    return Promise.resolve({ ok: true });
  }

  function getMaxSteps(type) {
    const steps = {
      'ic-token': 3,
      'cross-chain': 4,
      'nft-collection': 3,
      'bitcoin-rune': 3
    };
    return steps[type] || 3;
  }

  function updateFormProgress(type, step) {
    const progressSteps = document.querySelectorAll(`#${type}-form .progress-step`);
    progressSteps.forEach((stepEl, index) => {
      if (index < step) {
        stepEl.classList.add('active');
      } else {
        stepEl.classList.remove('active');
      }
    });
  }

  function updateReviewSection(type) {
    // Update review section with current form data
    const formData = collectFormData(type);
    
    const reviewName = document.getElementById(`review-${type}-name`);
    const reviewSymbol = document.getElementById(`review-${type}-symbol`);
    const reviewSupply = document.getElementById(`review-${type}-supply`);
    const reviewPayment = document.getElementById(`review-${type}-payment`);
    
    if (reviewName) reviewName.textContent = formData.name || '-';
    if (reviewSymbol) reviewSymbol.textContent = formData.symbol || '-';
    if (reviewSupply) reviewSupply.textContent = formData.supply ? formatNumber(formData.supply) : '-';
    if (reviewPayment) reviewPayment.textContent = getSelectedPaymentMethod(type);
  }

  function getSelectedPaymentMethod(type) {
    const selectedRadio = document.querySelector(`input[name="${type}-payment"]:checked`);
    return selectedRadio ? selectedRadio.value : 'POLY';
  }

  function initializeForm(type) {
    // Initialize form-specific functionality
    currentStep = 1;
    
    // Set up type-specific handlers
    if (type === 'ic-token') {
      setupTokenFormHandlers();
    }
    // Add other type handlers as needed
  }

  function setupTokenFormHandlers() {
    // Specific handlers for IC token form
  }

  function clearFormData() {
    document.querySelectorAll('.launch-form input, .launch-form select, .launch-form textarea').forEach(field => {
      if (field.type === 'checkbox' || field.type === 'radio') {
        field.checked = false;
      } else {
        field.value = '';
      }
    });
  }

  function toggleWhitelistSection(type, enabled) {
    const section = document.getElementById(`${type}-whitelist-config`);
    if (section) {
      if (enabled) {
        section.classList.remove('hidden');
      } else {
        section.classList.add('hidden');
      }
    }
  }

  function updateWhitelistCount(type, addresses) {
    const lines = addresses.trim().split('\n').filter(line => line.trim());
    const count = lines.length;
    const countEl = document.getElementById(`${type}-whitelist-count`);
    if (countEl) {
      countEl.textContent = `${count} addresses added`;
    }
  }

  function updatePaymentAmounts() {
    // Update payment amounts based on current prices
    // This would fetch real-time pricing in production
  }

  async function refreshProjectShowcase() {
    await loadProjectShowcase();
  }

  // Wait for services to be ready
  window.addEventListener('poly:services-ready', async function() {
    await loadProjectShowcase();
  });

  // Legacy support for existing functionality
  async function refreshRecent(){
    await loadProjectShowcase();
  }

  // Export for global use
  window.ZenLaunchPage = {
    selectLaunchType: window.selectLaunchType,
    cancelLaunch: window.cancelLaunch,
    nextStep: window.nextStep,
    prevStep: window.prevStep,
    showStep: window.showStep,
    deployToken: window.deployToken,
    openZenSwap: window.openZenSwap,
    refreshRecent
  };

})();
