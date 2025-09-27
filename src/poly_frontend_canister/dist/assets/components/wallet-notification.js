// 🔔 GLOBAL WALLET NOTIFICATION SYSTEM
// Shows friendly notifications when wallet connection is required
// Integrates with existing wallet systems

(function() {
  'use strict';

  // Create global notification container if it doesn't exist
  function ensureNotificationContainer() {
    let container = document.getElementById('wallet-notification-container');
    if (!container) {
      container = document.createElement('div');
      container.id = 'wallet-notification-container';
      container.className = 'wallet-notification-container';
      document.body.appendChild(container);
      
      // Add styles if not already loaded
      if (!document.getElementById('wallet-notification-styles')) {
        const styles = document.createElement('style');
        styles.id = 'wallet-notification-styles';
        styles.innerHTML = `
          .wallet-notification-container {
            position: fixed;
            top: 80px;
            right: 20px;
            z-index: 9999;
            width: 350px;
            max-width: 90vw;
          }
          
          .wallet-notification {
            background: linear-gradient(135deg, rgba(0, 0, 0, 0.9), rgba(16, 24, 40, 0.95));
            color: white;
            border-radius: 12px;
            padding: 16px;
            margin-bottom: 10px;
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.25);
            border-left: 4px solid #0066ff;
            opacity: 0;
            transform: translateX(50px);
            transition: all 0.3s ease;
            backdrop-filter: blur(10px);
          }
          
          .wallet-notification.show {
            opacity: 1;
            transform: translateX(0);
          }
          
          .wallet-notification-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
          }
          
          .wallet-notification-title {
            font-family: 'Orbitron', sans-serif;
            font-weight: 600;
            margin: 0;
            font-size: 1rem;
            display: flex;
            align-items: center;
            gap: 8px;
          }
          
          .wallet-notification-close {
            background: transparent;
            border: none;
            color: rgba(255, 255, 255, 0.7);
            cursor: pointer;
            font-size: 1.2rem;
            line-height: 1;
            padding: 0;
          }
          
          .wallet-notification-close:hover {
            color: white;
          }
          
          .wallet-notification-message {
            margin-bottom: 12px;
            font-size: 0.9rem;
            line-height: 1.4;
          }
          
          .wallet-notification-actions {
            display: flex;
            gap: 8px;
          }
          
          .wallet-notification-button {
            background: linear-gradient(135deg, #0066ff, #00a7d4);
            border: none;
            border-radius: 6px;
            color: white;
            cursor: pointer;
            font-family: 'Inter', sans-serif;
            font-weight: 600;
            padding: 8px 16px;
            font-size: 0.85rem;
            flex: 1;
            transition: all 0.2s ease;
          }
          
          .wallet-notification-button:hover {
            background: linear-gradient(135deg, #0059e0, #0095c0);
          }
          
          .wallet-notification-button.secondary {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
          }
          
          .wallet-notification-button.secondary:hover {
            background: rgba(255, 255, 255, 0.15);
          }
        `;
        document.head.appendChild(styles);
      }
    }
    return container;
  }

  // Show wallet connection notification
  function showWalletNotification(message, featureName, actionCallback) {
    const container = ensureNotificationContainer();
    
    // Create notification element
    const notification = document.createElement('div');
    notification.className = 'wallet-notification';
    notification.innerHTML = `
      <div class="wallet-notification-header">
        <h3 class="wallet-notification-title">
          <span>🔒</span>
          <span>Wallet Required</span>
        </h3>
        <button class="wallet-notification-close">&times;</button>
      </div>
      <div class="wallet-notification-message">
        ${message || `Connect your wallet to access ${featureName || 'this feature'}.`}
      </div>
      <div class="wallet-notification-actions">
        <button class="wallet-notification-button connect-wallet">Connect Wallet</button>
        <button class="wallet-notification-button secondary">Cancel</button>
      </div>
    `;
    
    // Add to container
    container.appendChild(notification);
    
    // Animation
    setTimeout(() => {
      notification.classList.add('show');
    }, 10);
    
    // Event handlers
    const closeBtn = notification.querySelector('.wallet-notification-close');
    const cancelBtn = notification.querySelector('.wallet-notification-button.secondary');
    const connectBtn = notification.querySelector('.wallet-notification-button.connect-wallet');
    
    function closeNotification() {
      notification.classList.remove('show');
      setTimeout(() => {
        container.removeChild(notification);
      }, 300);
    }
    
    closeBtn.addEventListener('click', closeNotification);
    cancelBtn.addEventListener('click', closeNotification);
    
    connectBtn.addEventListener('click', function() {
      // If we have a modal to open directly
      if (typeof openWalletModal === 'function') {
        openWalletModal();
        closeNotification();
      } 
      // If we're using the wallet service directly
      else if (window.WalletService) {
        if (typeof actionCallback === 'function') {
          actionCallback();
        }
        closeNotification();
      }
      // Fallback to the wallet page
      else {
        window.location.href = '/wallet.html';
      }
    });
    
    // Auto close after 15 seconds
    const autoCloseTimeout = setTimeout(closeNotification, 15000);
    
    // Clear timeout if user interacts with notification
    notification.addEventListener('mouseenter', () => {
      clearTimeout(autoCloseTimeout);
    });
    
    return {
      close: closeNotification
    };
  }
  
  // Helper function to check if wallet is connected
  function isWalletConnected() {
    return window.WALLET_STATE && window.WALLET_STATE.connected === true;
  }
  
  // Global error handler to catch wallet connection errors
  function setupGlobalWalletErrorHandler() {
    const originalWindowError = window.onerror;
    
    window.onerror = function(message, source, lineno, colno, error) {
      // Check if it's a wallet connection error
      if (message && typeof message === 'string') {
        if (message.includes('not connected') || 
            message.includes('wallet first') || 
            message.includes('principal') ||
            (error && error.message && (
              error.message.includes('not connected') || 
              error.message.includes('wallet first') || 
              error.message.includes('principal')
            ))
           ) {
          // Extract feature name from page URL
          let featureName = 'this feature';
          const path = window.location.pathname;
          const pageName = path.split('/').pop().replace('.html', '');
          
          switch(pageName) {
            case 'voice-deploy':
              featureName = 'Voice Deploy';
              break;
            case 'launchpad':
              featureName = 'ZenLaunch';
              break;
            case 'marketplace':
            case 'marketplace-new':
              featureName = 'NFT Marketplace';
              break;
            case 'index':
              // Try to detect from hash
              if (window.location.hash.includes('swap')) {
                featureName = 'ZenSwap';
              }
              break;
            default:
              // Capitalize first letter of page name
              if (pageName) {
                featureName = pageName.charAt(0).toUpperCase() + pageName.slice(1);
              }
          }
          
          showWalletNotification(
            `You need to connect your wallet to access ${featureName}.`, 
            featureName,
            function() {
              if (typeof openWalletModal === 'function') {
                openWalletModal();
              }
            }
          );
          
          // Prevent default error handling for wallet errors
          return true;
        }
      }
      
      // Pass to original error handler if exists
      if (originalWindowError) {
        return originalWindowError(message, source, lineno, colno, error);
      }
      
      // Default behavior
      return false;
    };
  }
  
  // Function to enhance API calls with wallet connection check
  function enhanceApiCalls() {
    // Get all services that might make API calls
    const services = [
      'VoiceDeployService',
      'TradingService',
      'MarketplaceService',
      'LaunchpadService',
      'AIService'
    ];
    
    services.forEach(serviceName => {
      const service = window[serviceName];
      if (service) {
        // Backup original methods
        const originalMethods = {};
        
        // Enhance all methods with wallet check
        Object.keys(service).forEach(methodName => {
          const method = service[methodName];
          if (typeof method === 'function') {
            originalMethods[methodName] = method;
            
            service[methodName] = async function(...args) {
              try {
                // Check if wallet is connected
                if (!isWalletConnected() && serviceName !== 'WalletService') {
                  showWalletNotification(
                    `You need to connect your wallet to use ${serviceName}.`, 
                    serviceName,
                    function() {
                      if (typeof openWalletModal === 'function') {
                        openWalletModal();
                      }
                    }
                  );
                  throw new Error('Wallet not connected');
                }
                
                // Call original method
                return await originalMethods[methodName].apply(this, args);
              } catch (error) {
                // If it's a wallet error, show notification
                if (error.message && (
                    error.message.includes('not connected') || 
                    error.message.includes('wallet first') || 
                    error.message.includes('principal')
                  )) {
                  showWalletNotification(
                    `You need to connect your wallet to use ${serviceName}.`, 
                    serviceName,
                    function() {
                      if (typeof openWalletModal === 'function') {
                        openWalletModal();
                      }
                    }
                  );
                }
                throw error;
              }
            };
          }
        });
      }
    });
  }
  
  // Initialize wallet notification system
  function initWalletNotificationSystem() {
    console.log('🔔 Initializing wallet notification system...');
    
    // Setup global error handler
    setupGlobalWalletErrorHandler();
    
    // Enhance API calls when document is ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', enhanceApiCalls);
    } else {
      enhanceApiCalls();
    }
    
    // Expose methods globally
    window.WalletNotification = {
      show: showWalletNotification,
      isWalletConnected: isWalletConnected
    };
    
    console.log('✅ Wallet notification system initialized');
  }
  
  // Initialize on load
  initWalletNotificationSystem();

})();
