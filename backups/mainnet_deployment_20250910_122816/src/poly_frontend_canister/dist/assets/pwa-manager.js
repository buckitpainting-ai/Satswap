// PWA Registration and Installation Script

// Wait for DOM to be ready
document.addEventListener('DOMContentLoaded', () => {
  initializePWA();
});

function initializePWA() {
  // Register service worker
  if ('serviceWorker' in navigator) {
    registerServiceWorker();
  }
  
  // Handle PWA installation
  handlePWAInstallation();
  
  // Setup PWA features
  setupPWAFeatures();
}

async function registerServiceWorker() {
  try {
    const registration = await navigator.serviceWorker.register('/sw.js', {
      scope: '/'
    });
    
    console.log('✅ Service Worker registered:', registration);
    
    // Handle updates
    registration.addEventListener('updatefound', () => {
      const newWorker = registration.installing;
      
      newWorker.addEventListener('statechange', () => {
        if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
          // New version available
          showUpdateNotification();
        }
      });
    });
    
  } catch (error) {
    console.error('❌ Service Worker registration failed:', error);
  }
}

let deferredPrompt = null;

function handlePWAInstallation() {
  // Listen for install prompt
  window.addEventListener('beforeinstallprompt', (e) => {
    console.log('💾 PWA install prompt available');
    
    // Prevent default mini-infobar
    e.preventDefault();
    
    // Store for later use
    deferredPrompt = e;
    
    // Show custom install UI
    showInstallPrompt();
  });
  
  // Handle successful installation
  window.addEventListener('appinstalled', (e) => {
    console.log('✅ PWA installed successfully');
    hideInstallPrompt();
    deferredPrompt = null;
    
    // Track installation
    trackEvent('pwa_installed', {
      platform: getPlatform(),
      timestamp: new Date().toISOString()
    });
  });
}

function showInstallPrompt() {
  // Check if user hasn't dismissed recently
  const dismissed = localStorage.getItem('pwa_install_dismissed');
  const dismissedTime = dismissed ? parseInt(dismissed) : 0;
  const daysSinceDismissed = (Date.now() - dismissedTime) / (1000 * 60 * 60 * 24);
  
  // Don't show if dismissed in last 7 days
  if (daysSinceDismissed < 7) {
    return;
  }
  
  // Create install banner if it doesn't exist
  if (!document.getElementById('pwa-install-banner')) {
    createInstallBanner();
  }
  
  // Show banner
  const banner = document.getElementById('pwa-install-banner');
  if (banner) {
    banner.classList.remove('hidden');
    
    // Auto-hide after 10 seconds
    setTimeout(() => {
      if (banner && !banner.classList.contains('hidden')) {
        banner.classList.add('hidden');
      }
    }, 10000);
  }
}

function createInstallBanner() {
  const isZenWallet = window.location.pathname.includes('wallet') || 
                     window.location.pathname.includes('zenwallet');
  
  const banner = document.createElement('div');
  banner.id = 'pwa-install-banner';
  banner.className = 'pwa-install-banner hidden';
  
  banner.innerHTML = `
    <div class="banner-content">
      <div class="banner-icon">${isZenWallet ? '💼' : '⚡'}</div>
      <div class="banner-text">
        <div class="banner-title">Install ${isZenWallet ? 'ZenWallet' : 'ZenSwap'}</div>
        <div class="banner-subtitle">Get native app experience on all devices</div>
      </div>
      <div class="banner-actions">
        <button id="pwa-install-btn" class="install-btn">Install</button>
        <button id="pwa-dismiss-btn" class="dismiss-btn">×</button>
      </div>
    </div>
  `;
  
  // Add styles
  banner.innerHTML += `
    <style>
      .pwa-install-banner {
        position: fixed;
        bottom: 80px;
        left: 16px;
        right: 16px;
        background: linear-gradient(135deg, ${isZenWallet ? '#7C3AED' : '#00A7D4'} 0%, ${isZenWallet ? '#5B21B6' : '#0066CC'} 100%);
        border-radius: 12px;
        padding: 16px;
        box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
        z-index: 10000;
        transform: translateY(0);
        transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        backdrop-filter: blur(10px);
        border: 1px solid rgba(255, 255, 255, 0.1);
      }
      
      .pwa-install-banner.hidden {
        transform: translateY(150%);
      }
      
      .banner-content {
        display: flex;
        align-items: center;
        gap: 12px;
      }
      
      .banner-icon {
        font-size: 28px;
        flex-shrink: 0;
      }
      
      .banner-text {
        flex: 1;
        min-width: 0;
      }
      
      .banner-title {
        font-size: 16px;
        font-weight: 600;
        color: white;
        margin: 0 0 2px 0;
      }
      
      .banner-subtitle {
        font-size: 13px;
        color: rgba(255, 255, 255, 0.9);
        margin: 0;
      }
      
      .banner-actions {
        display: flex;
        align-items: center;
        gap: 8px;
        flex-shrink: 0;
      }
      
      .install-btn {
        background: rgba(255, 255, 255, 0.2);
        border: 1px solid rgba(255, 255, 255, 0.3);
        color: white;
        padding: 8px 16px;
        border-radius: 8px;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s ease;
        white-space: nowrap;
      }
      
      .install-btn:hover {
        background: rgba(255, 255, 255, 0.3);
        transform: translateY(-1px);
      }
      
      .dismiss-btn {
        background: none;
        border: none;
        color: rgba(255, 255, 255, 0.8);
        font-size: 20px;
        width: 32px;
        height: 32px;
        border-radius: 50%;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: center;
        transition: all 0.2s ease;
      }
      
      .dismiss-btn:hover {
        background: rgba(255, 255, 255, 0.2);
        color: white;
      }
      
      @media (max-width: 480px) {
        .pwa-install-banner {
          left: 12px;
          right: 12px;
          padding: 12px;
        }
        
        .banner-title {
          font-size: 14px;
        }
        
        .banner-subtitle {
          font-size: 12px;
        }
        
        .install-btn {
          padding: 6px 12px;
          font-size: 12px;
        }
      }
    </style>
  `;
  
  document.body.appendChild(banner);
  
  // Bind events
  const installBtn = banner.querySelector('#pwa-install-btn');
  const dismissBtn = banner.querySelector('#pwa-dismiss-btn');
  
  installBtn?.addEventListener('click', installPWA);
  dismissBtn?.addEventListener('click', dismissInstallPrompt);
}

async function installPWA() {
  if (!deferredPrompt) {
    console.log('No install prompt available');
    return;
  }
  
  try {
    // Show the install prompt
    deferredPrompt.prompt();
    
    // Wait for the user's response
    const { outcome } = await deferredPrompt.userChoice;
    
    console.log(`PWA install outcome: ${outcome}`);
    
    if (outcome === 'accepted') {
      trackEvent('pwa_install_accepted', {
        platform: getPlatform(),
        timestamp: new Date().toISOString()
      });
    } else {
      trackEvent('pwa_install_dismissed', {
        platform: getPlatform(),
        timestamp: new Date().toISOString()
      });
    }
    
    // Clear the prompt
    deferredPrompt = null;
    hideInstallPrompt();
    
  } catch (error) {
    console.error('PWA installation error:', error);
  }
}

function dismissInstallPrompt() {
  hideInstallPrompt();
  
  // Remember dismissal
  localStorage.setItem('pwa_install_dismissed', Date.now().toString());
  
  trackEvent('pwa_install_banner_dismissed', {
    platform: getPlatform(),
    timestamp: new Date().toISOString()
  });
}

function hideInstallPrompt() {
  const banner = document.getElementById('pwa-install-banner');
  if (banner) {
    banner.classList.add('hidden');
  }
}

function setupPWAFeatures() {
  // Check if running as PWA
  const isStandalone = window.matchMedia('(display-mode: standalone)').matches || 
                      window.navigator.standalone === true;
  
  if (isStandalone) {
    document.body.classList.add('pwa-mode');
    console.log('✅ Running as installed PWA');
    
    // Setup PWA-specific features
    setupPWANavigation();
    setupPWAStatusBar();
    setupOfflineIndicator();
  }
  
  // Handle network status
  setupNetworkHandling();
  
  // Handle app lifecycle
  setupAppLifecycle();
}

function setupPWANavigation() {
  // Prevent external links from opening in PWA
  document.addEventListener('click', (e) => {
    const link = e.target.closest('a');
    if (link && link.hostname !== window.location.hostname) {
      e.preventDefault();
      // Open in system browser
      window.open(link.href, '_blank');
    }
  });
}

function setupPWAStatusBar() {
  // Update theme color based on current page
  const themeColorMeta = document.querySelector('meta[name="theme-color"]');
  if (themeColorMeta) {
    const isZenWallet = window.location.pathname.includes('wallet') || 
                       window.location.pathname.includes('zenwallet');
    themeColorMeta.content = isZenWallet ? '#7C3AED' : '#00A7D4';
  }
}

function setupOfflineIndicator() {
  const indicator = document.createElement('div');
  indicator.id = 'offline-indicator';
  indicator.className = 'offline-indicator hidden';
  indicator.innerHTML = `
    <div class="offline-content">
      <span class="offline-icon">📡</span>
      <span class="offline-text">You're offline</span>
    </div>
  `;
  
  // Add styles
  indicator.innerHTML += `
    <style>
      .offline-indicator {
        position: fixed;
        top: 0;
        left: 0;
        right: 0;
        background: #EF4444;
        color: white;
        padding: 8px 16px;
        text-align: center;
        font-size: 14px;
        font-weight: 500;
        z-index: 10001;
        transform: translateY(-100%);
        transition: transform 0.3s ease;
      }
      
      .offline-indicator:not(.hidden) {
        transform: translateY(0);
      }
      
      .offline-content {
        display: flex;
        align-items: center;
        justify-content: center;
        gap: 8px;
      }
      
      .offline-icon {
        font-size: 16px;
      }
    </style>
  `;
  
  document.body.appendChild(indicator);
}

function setupNetworkHandling() {
  function updateOnlineStatus() {
    const isOnline = navigator.onLine;
    const indicator = document.getElementById('offline-indicator');
    
    if (indicator) {
      if (isOnline) {
        indicator.classList.add('hidden');
      } else {
        indicator.classList.remove('hidden');
      }
    }
    
    // Update network status indicators
    const networkStatus = document.querySelectorAll('.network-status');
    networkStatus.forEach(status => {
      status.textContent = isOnline ? '🟢' : '🔴';
      status.title = isOnline ? 'Online' : 'Offline';
    });
    
    // Sync data when coming back online
    if (isOnline && 'serviceWorker' in navigator) {
      navigator.serviceWorker.ready.then(registration => {
        if (registration.sync) {
          registration.sync.register('background-sync');
        }
      });
    }
  }
  
  window.addEventListener('online', updateOnlineStatus);
  window.addEventListener('offline', updateOnlineStatus);
  updateOnlineStatus();
}

function setupAppLifecycle() {
  // Handle app becoming visible/hidden
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') {
      console.log('📱 App became visible');
      // Refresh data if needed
      triggerDataRefresh();
    } else {
      console.log('📱 App hidden');
      // Save state if needed
      saveAppState();
    }
  });
  
  // Handle app focus/blur
  window.addEventListener('focus', () => {
    console.log('📱 App focused');
    triggerDataRefresh();
  });
  
  window.addEventListener('blur', () => {
    console.log('📱 App blurred');
  });
}

function showUpdateNotification() {
  const notification = document.createElement('div');
  notification.className = 'update-notification';
  notification.innerHTML = `
    <div class="update-content">
      <span class="update-icon">🔄</span>
      <div class="update-text">
        <div class="update-title">Update Available</div>
        <div class="update-subtitle">New version ready to install</div>
      </div>
      <button class="update-btn" onclick="reloadApp()">Update</button>
    </div>
  `;
  
  // Add styles
  notification.innerHTML += `
    <style>
      .update-notification {
        position: fixed;
        top: 20px;
        left: 16px;
        right: 16px;
        background: linear-gradient(135deg, #10B981 0%, #059669 100%);
        border-radius: 12px;
        padding: 16px;
        box-shadow: 0 8px 32px rgba(16, 185, 129, 0.3);
        z-index: 10002;
        animation: slideDown 0.3s ease;
      }
      
      .update-content {
        display: flex;
        align-items: center;
        gap: 12px;
      }
      
      .update-icon {
        font-size: 24px;
        animation: rotate 2s linear infinite;
      }
      
      .update-text {
        flex: 1;
        color: white;
      }
      
      .update-title {
        font-size: 16px;
        font-weight: 600;
        margin: 0 0 2px 0;
      }
      
      .update-subtitle {
        font-size: 13px;
        opacity: 0.9;
        margin: 0;
      }
      
      .update-btn {
        background: rgba(255, 255, 255, 0.2);
        border: 1px solid rgba(255, 255, 255, 0.3);
        color: white;
        padding: 8px 16px;
        border-radius: 8px;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: all 0.2s ease;
      }
      
      .update-btn:hover {
        background: rgba(255, 255, 255, 0.3);
      }
      
      @keyframes slideDown {
        from { transform: translateY(-100%); opacity: 0; }
        to { transform: translateY(0); opacity: 1; }
      }
      
      @keyframes rotate {
        from { transform: rotate(0deg); }
        to { transform: rotate(360deg); }
      }
    </style>
  `;
  
  document.body.appendChild(notification);
}

function reloadApp() {
  window.location.reload();
}

function triggerDataRefresh() {
  // Refresh data when app becomes visible
  const event = new CustomEvent('app-refresh', {
    detail: { timestamp: Date.now() }
  });
  document.dispatchEvent(event);
}

function saveAppState() {
  // Save current app state
  const state = {
    timestamp: Date.now(),
    path: window.location.pathname,
    // Add more state data as needed
  };
  localStorage.setItem('app_state', JSON.stringify(state));
}

function getPlatform() {
  const userAgent = navigator.userAgent;
  if (/iPad|iPhone|iPod/.test(userAgent)) return 'iOS';
  if (/Android/.test(userAgent)) return 'Android';
  if (/Windows/.test(userAgent)) return 'Windows';
  if (/Macintosh/.test(userAgent)) return 'macOS';
  if (/Linux/.test(userAgent)) return 'Linux';
  return 'Unknown';
}

function trackEvent(eventName, properties = {}) {
  // Analytics tracking (implement based on your analytics provider)
  console.log(`📊 Event: ${eventName}`, properties);
  
  // Example: Send to analytics service
  if (window.gtag) {
    window.gtag('event', eventName, properties);
  }
  
  if (window.analytics) {
    window.analytics.track(eventName, properties);
  }
}

// Export for external use
window.PWAManager = {
  installPWA,
  dismissInstallPrompt,
  showInstallPrompt,
  trackEvent,
  getPlatform
};

console.log('🚀 PWA Manager initialized');
