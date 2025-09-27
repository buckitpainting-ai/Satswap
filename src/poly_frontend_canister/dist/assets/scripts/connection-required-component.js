// 🚨 CONNECTION REQUIRED COMPONENT
// Displays a message when wallet connection is required

(function() {
  // Create and insert the connection required component
  function createConnectionRequiredComponent() {
    // Create the component container
    const componentContainer = document.createElement('div');
    componentContainer.id = 'connection-required-component';
    componentContainer.classList.add('connection-required-container');
    componentContainer.style.display = 'none';
    
    // Add component HTML
    componentContainer.innerHTML = `
      <div class="connection-required-content">
        <div class="connection-required-icon">🔒</div>
        <h3 class="connection-required-title">Connect Your Wallet</h3>
        <p class="connection-required-message">
          This feature requires a wallet connection to access blockchain functionality.
        </p>
        <div class="connection-required-buttons">
          <button id="connect-wallet-btn" class="poly-button poly-button-primary">Connect Wallet</button>
          <button id="learn-more-btn" class="poly-button poly-button-secondary">Learn More</button>
        </div>
      </div>
    `;
    
    // Add component styles
    const styleElement = document.createElement('style');
    styleElement.textContent = `
      .connection-required-container {
        position: absolute;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background-color: rgba(18, 21, 31, 0.95);
        backdrop-filter: blur(8px);
        z-index: 1000;
        display: flex;
        align-items: center;
        justify-content: center;
        opacity: 0;
        transition: opacity 0.3s ease;
      }
      
      .connection-required-container.active {
        opacity: 1;
      }
      
      .connection-required-content {
        background-color: rgba(30, 36, 53, 0.9);
        border: 1px solid rgba(0, 167, 212, 0.4);
        border-radius: 16px;
        padding: 32px;
        text-align: center;
        max-width: 480px;
        box-shadow: 0 16px 32px rgba(0, 0, 0, 0.3);
      }
      
      .connection-required-icon {
        font-size: 48px;
        margin-bottom: 16px;
      }
      
      .connection-required-title {
        font-family: 'Orbitron', sans-serif;
        font-size: 24px;
        font-weight: 700;
        margin-bottom: 16px;
        background: linear-gradient(135deg, #00a7d4, #0066ff);
        -webkit-background-clip: text;
        -webkit-text-fill-color: transparent;
      }
      
      .connection-required-message {
        color: #ffffff;
        font-size: 16px;
        margin-bottom: 24px;
        line-height: 1.5;
      }
      
      .connection-required-buttons {
        display: flex;
        gap: 12px;
        justify-content: center;
      }
      
      .poly-button {
        padding: 12px 24px;
        border-radius: 8px;
        font-family: 'Inter', sans-serif;
        font-weight: 600;
        font-size: 14px;
        cursor: pointer;
        transition: all 0.2s ease;
        border: none;
      }
      
      .poly-button-primary {
        background: linear-gradient(135deg, #00a7d4, #0066ff);
        color: white;
      }
      
      .poly-button-primary:hover {
        filter: brightness(1.1);
      }
      
      .poly-button-secondary {
        background: transparent;
        border: 1px solid rgba(255, 255, 255, 0.2);
        color: white;
      }
      
      .poly-button-secondary:hover {
        background-color: rgba(255, 255, 255, 0.1);
      }
    `;
    
    // Add to document
    document.head.appendChild(styleElement);
    document.body.appendChild(componentContainer);
    
    // Add event listeners
    const connectWalletBtn = document.getElementById('connect-wallet-btn');
    const learnMoreBtn = document.getElementById('learn-more-btn');
    
    if (connectWalletBtn) {
      connectWalletBtn.addEventListener('click', () => {
        hideConnectionRequired();
        if (typeof window.openWalletModal === 'function') {
          window.openWalletModal();
        }
      });
    }
    
    if (learnMoreBtn) {
      learnMoreBtn.addEventListener('click', () => {
        // Redirect to wallet info page
        window.location.href = "/wallet.html";
      });
    }
    
    return componentContainer;
  }
  
  // Show the connection required component
  function showConnectionRequired(targetElementId = null) {
    let component = document.getElementById('connection-required-component');
    
    if (!component) {
      component = createConnectionRequiredComponent();
    }
    
    // If a target element is specified, position the component within that element
    if (targetElementId) {
      const targetElement = document.getElementById(targetElementId);
      if (targetElement) {
        targetElement.style.position = 'relative';
        targetElement.appendChild(component);
      }
    }
    
    component.style.display = 'flex';
    setTimeout(() => {
      component.classList.add('active');
    }, 10);
  }
  
  // Hide the connection required component
  function hideConnectionRequired() {
    const component = document.getElementById('connection-required-component');
    if (component) {
      component.classList.remove('active');
      setTimeout(() => {
        component.style.display = 'none';
      }, 300);
    }
  }
  
  // Check if wallet is connected
  function checkWalletConnection() {
    // Implement actual wallet check logic
    return window.WALLET_STATE && window.WALLET_STATE.connected;
  }
  
  // Main function to protect feature access
  function protectFeature(featureElementId, checkFunction = checkWalletConnection) {
    const featureElement = document.getElementById(featureElementId);
    
    if (!featureElement) {
      console.warn(`Feature element with ID '${featureElementId}' not found`);
      return;
    }
    
    if (!checkFunction()) {
      showConnectionRequired(featureElementId);
      return false;
    }
    
    return true;
  }
  
  // Add to window object for global access
  window.PolyConnectionRequired = {
    show: showConnectionRequired,
    hide: hideConnectionRequired,
    check: checkWalletConnection,
    protect: protectFeature
  };
  
  // Initialize on page load
  document.addEventListener('DOMContentLoaded', () => {
    // Listen for wallet connection events
    document.addEventListener('wallet-connected', () => {
      hideConnectionRequired();
    });
    
    // Add connection checks to common feature containers
    const featureMap = [
      { id: 'voice-deploy-container', name: 'Voice Deploy' },
      { id: 'launchpad-container', name: 'Launchpad' },
      { id: 'domain-marketplace', name: 'Domain Marketplace' },
      { id: 'swap-interface', name: 'ZenSwap Interface' },
      { id: 'gaming-container', name: 'Gaming Platform' }
    ];
    
    // Protect features that exist on this page
    featureMap.forEach(feature => {
      if (document.getElementById(feature.id)) {
        console.log(`Adding wallet protection to ${feature.name}`);
        protectFeature(feature.id);
      }
    });
  });
})();
