// ZenSwap & ZenWallet PWA Service Worker
// Enables offline functionality, background sync, and push notifications

const CACHE_NAME = 'zenswap-v1.2.0';
const WALLET_CACHE_NAME = 'zenwallet-v1.2.0';

// Files to cache for ZenSwap
const ZENSWAP_ASSETS = [
  '/trading.html',
  '/assets/core.css',
  '/assets/styles.css', 
  '/assets/services/tradingService.js',
  '/assets/services/walletService.js',
  '/assets/services/analyticsService.js',
  '/assets/config.js',
  '/assets/common.js',
  '/assets/app.js',
  '/assets/partials/header.html',
  '/zenswap-manifest.json',
  // Essential icons
  '/assets/icons/zenswap-192.png',
  '/assets/icons/zenswap-512.png'
];

// Files to cache for ZenWallet
const ZENWALLET_ASSETS = [
  '/wallet.html',
  '/assets/core.css',
  '/assets/styles.css',
  '/assets/services/walletService.js',
  '/assets/services/tradingService.js',
  '/assets/config.js', 
  '/assets/common.js',
  '/assets/app.js',
  '/assets/partials/header.html',
  '/zenwallet-manifest.json',
  // Essential icons
  '/assets/icons/zenwallet-192.png',
  '/assets/icons/zenwallet-512.png'
];

// Network-first strategy for API calls
const NETWORK_FIRST_URLS = [
  '/api/',
  'https://ic0.app/',
  'https://api.coindesk.com/',
  'https://api.coingecko.com/'
];

// Cache-first strategy for static assets
const CACHE_FIRST_URLS = [
  '.css',
  '.js',
  '.png', 
  '.jpg',
  '.svg',
  '.woff2',
  '.woff'
];

// Install event - cache essential files
self.addEventListener('install', (event) => {
  console.log('[ServiceWorker] Install');
  
  event.waitUntil(
    Promise.all([
      // Cache ZenSwap assets
      caches.open(CACHE_NAME).then((cache) => {
        console.log('[ServiceWorker] Caching ZenSwap assets');
        return cache.addAll(ZENSWAP_ASSETS);
      }),
      // Cache ZenWallet assets  
      caches.open(WALLET_CACHE_NAME).then((cache) => {
        console.log('[ServiceWorker] Caching ZenWallet assets');
        return cache.addAll(ZENWALLET_ASSETS);
      })
    ]).then(() => {
      // Force the waiting service worker to become the active service worker
      self.skipWaiting();
    })
  );
});

// Activate event - clean up old caches
self.addEventListener('activate', (event) => {
  console.log('[ServiceWorker] Activate');
  
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          // Delete old cache versions
          if (cacheName !== CACHE_NAME && cacheName !== WALLET_CACHE_NAME) {
            console.log('[ServiceWorker] Removing old cache:', cacheName);
            return caches.delete(cacheName);
          }
        })
      );
    }).then(() => {
      // Take control of all open clients
      self.clients.claim();
    })
  );
});

// Fetch event - serve cached content when offline
self.addEventListener('fetch', (event) => {
  const { request } = event;
  const url = new URL(request.url);
  
  // Skip non-GET requests
  if (request.method !== 'GET') {
    return;
  }
  
  // Skip chrome-extension and other non-http requests
  if (!request.url.startsWith('http')) {
    return;
  }
  
  event.respondWith(
    (async () => {
      try {
        // Strategy 1: Network-first for API calls and dynamic content
        if (NETWORK_FIRST_URLS.some(pattern => request.url.includes(pattern))) {
          return await networkFirst(request);
        }
        
        // Strategy 2: Cache-first for static assets  
        if (CACHE_FIRST_URLS.some(ext => request.url.includes(ext))) {
          return await cacheFirst(request);
        }
        
        // Strategy 3: Stale-while-revalidate for HTML pages
        return await staleWhileRevalidate(request);
        
      } catch (error) {
        console.error('[ServiceWorker] Fetch failed:', error);
        
        // Fallback for offline scenarios
        return await getOfflineFallback(request);
      }
    })()
  );
});

// Network-first strategy
async function networkFirst(request) {
  try {
    const networkResponse = await fetch(request);
    
    // Cache successful responses
    if (networkResponse.ok) {
      const cache = await caches.open(CACHE_NAME);
      cache.put(request, networkResponse.clone());
    }
    
    return networkResponse;
  } catch (error) {
    // Return cached version if network fails
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }
    throw error;
  }
}

// Cache-first strategy
async function cacheFirst(request) {
  const cachedResponse = await caches.match(request);
  
  if (cachedResponse) {
    // Update cache in background
    fetch(request).then(response => {
      if (response.ok) {
        const cache = caches.open(CACHE_NAME);
        cache.then(c => c.put(request, response));
      }
    }).catch(() => {
      // Ignore background update errors
    });
    
    return cachedResponse;
  }
  
  // Fetch from network if not in cache
  const networkResponse = await fetch(request);
  
  if (networkResponse.ok) {
    const cache = await caches.open(CACHE_NAME);
    cache.put(request, networkResponse.clone());
  }
  
  return networkResponse;
}

// Stale-while-revalidate strategy
async function staleWhileRevalidate(request) {
  const cachedResponse = await caches.match(request);
  
  // Always try to fetch fresh content in background
  const networkResponsePromise = fetch(request).then(response => {
    if (response.ok) {
      const cache = caches.open(CACHE_NAME);
      cache.then(c => c.put(request, response.clone()));
    }
    return response;
  }).catch(() => {
    // Ignore network errors for background updates
  });
  
  // Return cached version immediately if available
  if (cachedResponse) {
    return cachedResponse;
  }
  
  // Otherwise wait for network
  return await networkResponsePromise;
}

// Offline fallback
async function getOfflineFallback(request) {
  const url = new URL(request.url);
  
  // Return cached version if available
  const cachedResponse = await caches.match(request);
  if (cachedResponse) {
    return cachedResponse;
  }
  
  // Fallback for HTML requests - serve appropriate app
  if (request.headers.get('accept')?.includes('text/html')) {
    if (url.pathname.includes('trading') || url.pathname.includes('zenswap')) {
      return await caches.match('/trading.html');
    } else if (url.pathname.includes('wallet') || url.pathname.includes('zenwallet')) {
      return await caches.match('/wallet.html');  
    } else {
      return await caches.match('/index.html');
    }
  }
  
  // For other resources, return a generic offline response
  return new Response('Offline - Resource not available', {
    status: 503,
    statusText: 'Service Unavailable',
    headers: new Headers({
      'Content-Type': 'text/plain',
    }),
  });
}

// Background sync for failed transactions
self.addEventListener('sync', (event) => {
  console.log('[ServiceWorker] Background sync:', event.tag);
  
  if (event.tag === 'background-swap') {
    event.waitUntil(processFailedSwaps());
  } else if (event.tag === 'background-wallet-sync') {
    event.waitUntil(syncWalletData());
  }
});

// Process failed swap transactions when connection is restored
async function processFailedSwaps() {
  try {
    // Get failed swaps from IndexedDB
    const failedSwaps = await getFailedSwapsFromDB();
    
    for (const swap of failedSwaps) {
      try {
        // Retry the swap transaction
        await retrySwapTransaction(swap);
        
        // Remove from failed queue
        await removeFailedSwapFromDB(swap.id);
        
        // Notify user of successful retry
        self.registration.showNotification('ZenSwap Transaction Completed', {
          body: `Your ${swap.fromToken} → ${swap.toToken} swap completed successfully`,
          icon: '/assets/icons/zenswap-96.png',
          badge: '/assets/icons/zenswap-96.png',
          tag: 'swap-success'
        });
        
      } catch (error) {
        console.error('Failed to retry swap:', error);
      }
    }
  } catch (error) {
    console.error('Background sync failed:', error);
  }
}

// Sync wallet data when connection is restored
async function syncWalletData() {
  try {
    // Sync wallet balances, transaction history, etc.
    const walletData = await getWalletDataFromDB();
    
    // Update with latest blockchain data
    await updateWalletBalances(walletData);
    await updateTransactionHistory(walletData);
    
  } catch (error) {
    console.error('Wallet sync failed:', error);
  }
}

// Push notification handling
self.addEventListener('push', (event) => {
  console.log('[ServiceWorker] Push received:', event);
  
  let notificationData = {};
  
  if (event.data) {
    try {
      notificationData = event.data.json();
    } catch (error) {
      notificationData = { title: 'ZenSwap', body: event.data.text() };
    }
  }
  
  const title = notificationData.title || 'ZenSwap';
  const options = {
    body: notificationData.body || 'You have a new notification',
    icon: notificationData.icon || '/assets/icons/zenswap-96.png',
    badge: '/assets/icons/zenswap-96.png',
    data: notificationData.data || {},
    actions: notificationData.actions || [
      {
        action: 'open',
        title: 'Open ZenSwap'
      },
      {
        action: 'dismiss', 
        title: 'Dismiss'
      }
    ]
  };
  
  event.waitUntil(
    self.registration.showNotification(title, options)
  );
});

// Handle notification clicks
self.addEventListener('notificationclick', (event) => {
  console.log('[ServiceWorker] Notification click:', event);
  
  event.notification.close();
  
  const action = event.action;
  const data = event.notification.data;
  
  if (action === 'dismiss') {
    return;
  }
  
  // Open appropriate app based on notification type
  let urlToOpen = '/';
  
  if (data.type === 'swap') {
    urlToOpen = '/trading.html';
  } else if (data.type === 'wallet') {
    urlToOpen = '/wallet.html';
  } else if (data.type === 'launch') {
    urlToOpen = '/launchpad.html';
  } else if (data.url) {
    urlToOpen = data.url;
  }
  
  event.waitUntil(
    clients.matchAll({ type: 'window' }).then((clientList) => {
      // Focus existing window if available
      for (const client of clientList) {
        if (client.url.includes(urlToOpen.split('/')[1]) && 'focus' in client) {
          return client.focus();
        }
      }
      
      // Open new window
      if (clients.openWindow) {
        return clients.openWindow(urlToOpen);
      }
    })
  );
});

// Placeholder functions for database operations (would use IndexedDB)
async function getFailedSwapsFromDB() {
  // Implementation would use IndexedDB
  return [];
}

async function removeFailedSwapFromDB(id) {
  // Implementation would use IndexedDB
}

async function retrySwapTransaction(swap) {
  // Implementation would retry the actual swap
}

async function getWalletDataFromDB() {
  // Implementation would use IndexedDB
  return {};
}

async function updateWalletBalances(walletData) {
  // Implementation would update balances
}

async function updateTransactionHistory(walletData) {
  // Implementation would update transaction history
}
