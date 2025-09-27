// 🔔 UNIVERSAL WALLET NOTIFICATION SYSTEM
// Global system for wallet connection notifications across all pages

(function(global) {
  'use strict';
  
  console.log('🔔 Initializing Universal Wallet Notification System...');
  
  // Create the notification container if it doesn't exist
  function ensureNotificationContainer() {
    let container = document.getElementById('wallet-notification-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'wallet-notification-container';
      container.className = 'wallet-notification-container';
      document.body.appendChild(container);
      
      // Add styles for the notification system
      const style = document.createElement('style');
      style.textContent = `
        .wallet-notification-container {
          position: fixed;
          top: 20px;
          right: 20px;
          z-index: 10000;
          max-width: 350px;
        }
        
        .wallet-notification {
          background: rgba(20, 20, 30, 0.95);
          border: 1px solid rgba(0, 167, 212, 0.5);
          border-radius: 8px;
          box-shadow: 0 4px 20px rgba(0, 0, 0, 0.4);
          color: #fff;
          margin-bottom: 10px;
          overflow: hidden;
          padding: 16px;
          transition: all 0.3s ease;
          backdrop-filter: blur(8px);
          transform: translateX(400px);
          opacity: 0;
        }
        
        .wallet-notification.show {
          transform: translateX(0);
          opacity: 1;
        }
        
        .wallet-notification-title {
          color: #00a7d4;
          font-family: 'Orbitron', sans-serif;
          font-size: 14px;
          font-weight: 700;
          margin: 0 0 8px;
        }
        
        .wallet-notification-message {
          font-size: 14px;
          margin-bottom: 12px;
        }
        
        .wallet-notification-actions {
          display: flex;
          gap: 8px;
        }
        
        .wallet-notification-button {
          background: linear-gradient(135deg, #00a7d4, #0066ff);
          border: none;
          border-radius: 4px;
          color: white;
          cursor: pointer;
          font-family: 'Inter', sans-serif;
          font-size: 12px;
          font-weight: 600;
          padding: 8px 16px;
          transition: all 0.2s ease;
        }
        
        .wallet-notification-button:hover {
          filter: brightness(1.1);
        }
        
        .wallet-notification-button.secondary {
          background: transparent;
          border: 1px solid rgba(255, 255, 255, 0.2);
        }
      `;
      document.head.appendChild(style);
    }
    return container;
  }
  
  // Create and show a notification
  function showNotification({ 
    title = 'Wallet Required', 
    message = 'Please connect your wallet to continue.', 
    actions = [
      { label: 'Connect Wallet', primary: true, action: () => openWalletModal() },
      { label: 'Later', primary: false, action: (el) => closeNotification(el) }
    ],
    duration = 10000 // 10 seconds
  }) {
    const container = ensureNotificationContainer();
    
    // Create notification element
    const notification = document.createElement('div');
    notification.className = 'wallet-notification';
    notification.innerHTML = `
      <div class="wallet-notification-title">${title}</div>
      <div class="wallet-notification-message">${message}</div>
      <div class="wallet-notification-actions"></div>
    `;
    
    // Add actions
    const actionsContainer = notification.querySelector('.wallet-notification-actions');
    actions.forEach(action => {
      const button = document.createElement('button');
      button.className = `wallet-notification-button ${action.primary ? 'primary' : 'secondary'}`;
      button.textContent = action.label;
      button.addEventListener('click', () => action.action(notification));
      actionsContainer.appendChild(button);
    });
    
    // Add to DOM
    container.appendChild(notification);
    
    // Show with animation
    setTimeout(() => notification.classList.add('show'), 50);
    
    // Auto-dismiss after duration (if duration is provided)
    if (duration > 0) {
      setTimeout(() => {
        closeNotification(notification);
      }, duration);
    }
    
    return notification;
  }
  
  // Close a notification
  function closeNotification(element) {
    element.classList.remove('show');
    setTimeout(() => {
      if (element && element.parentNode) {
        element.parentNode.removeChild(element);
      }
    }, 300); // Match transition duration
  }
  
  // Open the wallet modal (uses existing wallet modal)
  function openWalletModal() {
    // Check if we have the wallet modal function
    if (typeof window.openWalletModal === 'function') {
      window.openWalletModal();
    } else {
      console.error('Wallet modal function not found');
      
      // Try to include wallet modal if it's not already loaded
      const modalTemplate = document.getElementById('wallet-modal-template');
      if (!modalTemplate) {
        fetch('/assets/templates/wallet-modal-template.html')
          .then(response => response.text())
          .then(html => {
            const div = document.createElement('div');
            div.innerHTML = html;
            document.body.appendChild(div);
            
            // Try to open again after loading
            setTimeout(() => {
              if (typeof window.openWalletModal === 'function') {
                window.openWalletModal();
              }
            }, 100);
          })
          .catch(error => {
            console.error('Failed to load wallet modal template:', error);
          });
      }
    }
  }
  
  // Check if wallet is connected
  function isWalletConnected() {
    return global.WALLET_STATE && global.WALLET_STATE.connected;
  }
  
  // Show wallet connection required notification
  function showWalletRequired(customMessage) {
    const message = customMessage || 'This feature requires a connected wallet to access blockchain functionality.';
    return showNotification({ message });
  }
  
  // Attach global error handler to catch wallet connection errors
  const originalOnError = window.onerror;
  window.onerror = function(message, source, lineno, colno, error) {
    // Check if error is related to wallet connection
    if (message && (
      message.includes('wallet not connected') || 
      message.includes('not connected') || 
      (error && error.message && (
        error.message.includes('wallet') || 
        error.message.includes('connect') ||
        error.message.includes('canister') ||
        error.message.includes('actor')
      ))
    )) {
      showWalletRequired();
      return true; // Error handled
    }
    
    // Pass to original handler if exists
    if (originalOnError) {
      return originalOnError.apply(this, arguments);
    }
    
    return false;
  };
  
  // Intercept service calls to check for wallet connection
  function wrapServiceMethods(service, methodsToWrap) {
    if (!service) return;
    
    methodsToWrap.forEach(methodName => {
      const originalMethod = service[methodName];
      if (typeof originalMethod === 'function') {
        service[methodName] = async function(...args) {
          if (!isWalletConnected()) {
            showWalletRequired(`Wallet connection required to use ${methodName}.`);
            throw new Error(`Wallet connection required for ${methodName}`);
          }
          return originalMethod.apply(this, args);
        };
      }
    });
  }
  
  // Initialize the notification system
  function initialize() {
    // Make functions globally available
    global.WalletNotification = {
      show: showNotification,
      close: closeNotification,
      showWalletRequired: showWalletRequired,
      isWalletConnected: isWalletConnected,
      openWalletModal: openWalletModal
    };
    
    // Add connection listeners
    document.addEventListener('wallet-connected', () => {
      showNotification({
        title: 'Wallet Connected',
        message: 'Your wallet has been successfully connected.',
        actions: [
          { label: 'Great!', primary: true, action: (el) => closeNotification(el) }
        ],
        duration: 3000
      });
    });
    
    // Wrap common services that require wallet connection
    if (global.VoiceDeployService) {
      wrapServiceMethods(global.VoiceDeployService, [
        'processVoiceDeploymentCommand',
        'deployContract',
        'executeVoiceCommand'
      ]);
    }
    
    if (global.TradingService) {
      wrapServiceMethods(global.TradingService, [
        'executeSwap',
        'getOptimalRoute',
        'approveToken'
      ]);
    }
    
    if (global.LaunchpadService) {
      wrapServiceMethods(global.LaunchpadService, [
        'deployToken',
        'createLaunch',
        'participate'
      ]);
    }
    
    if (global.DomainRegistryService) {
      wrapServiceMethods(global.DomainRegistryService, [
        'registerDomain',
        'transferDomain',
        'listDomainForSale'
      ]);
    }
    
    console.log('✅ Universal Wallet Notification System initialized');
  }
  
  // Initialize on page load
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initialize);
  } else {
    initialize();
  }

})(window);
