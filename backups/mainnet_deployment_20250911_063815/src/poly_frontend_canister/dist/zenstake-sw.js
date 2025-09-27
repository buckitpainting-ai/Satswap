// ZenStake PWA Service Worker
// Provides offline functionality and app-like experience

const CACHE_NAME = 'zenstake-v1.0.0';
const urlsToCache = [
  '/stake-btc-app.html',
  '/src/bitcoin-l2-universal-staking-protocol.js',
  '/zenstake-manifest.json',
  '/assets/icons/zenstake-192x192.png',
  '/assets/icons/zenstake-512x512.png'
];

// Install Service Worker
self.addEventListener('install', (event) => {
  console.log('🚀 ZenStake Service Worker installing...');
  
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => {
        console.log('📦 Caching ZenStake app resources');
        return cache.addAll(urlsToCache);
      })
      .then(() => {
        console.log('✅ ZenStake PWA installed successfully!');
        return self.skipWaiting();
      })
  );
});

// Activate Service Worker
self.addEventListener('activate', (event) => {
  console.log('🔄 ZenStake Service Worker activating...');
  
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          if (cacheName !== CACHE_NAME) {
            console.log('🗑️ Deleting old cache:', cacheName);
            return caches.delete(cacheName);
          }
        })
      );
    }).then(() => {
      console.log('✅ ZenStake Service Worker activated!');
      return self.clients.claim();
    })
  );
});

// Fetch Strategy: Network First with Cache Fallback
self.addEventListener('fetch', (event) => {
  // Skip cross-origin requests
  if (!event.request.url.startsWith(self.location.origin)) {
    return;
  }

  event.respondWith(
    fetch(event.request)
      .then((response) => {
        // If request is successful, clone and cache the response
        if (response.status === 200) {
          const responseToCache = response.clone();
          caches.open(CACHE_NAME)
            .then((cache) => {
              cache.put(event.request, responseToCache);
            });
        }
        return response;
      })
      .catch(() => {
        // Network failed, try to get from cache
        return caches.match(event.request)
          .then((response) => {
            if (response) {
              return response;
            }
            
            // If not in cache and it's a navigation request, return app shell
            if (event.request.mode === 'navigate') {
              return caches.match('/stake-btc-app.html');
            }
            
            // For other requests, return a generic offline response
            return new Response('Offline - ZenStake requires internet connection for staking operations', {
              status: 503,
              statusText: 'Service Unavailable',
              headers: new Headers({
                'Content-Type': 'text/plain',
              }),
            });
          });
      })
  );
});

// Background Sync for Offline Staking Requests
self.addEventListener('sync', (event) => {
  if (event.tag === 'background-stake') {
    console.log('📡 Processing offline staking requests...');
    event.waitUntil(processOfflineStakeRequests());
  }
});

async function processOfflineStakeRequests() {
  // In production, this would process queued staking requests
  // when the app comes back online
  console.log('🔄 Processing queued staking operations...');
  
  // Get offline requests from IndexedDB (implementation would go here)
  // Process each request when back online
  
  return Promise.resolve();
}

// Push Notifications for Staking Updates
self.addEventListener('push', (event) => {
  if (event.data) {
    const data = event.data.json();
    
    const options = {
      body: data.body || 'Your staking position has been updated!',
      icon: '/assets/icons/zenstake-192x192.png',
      badge: '/assets/icons/zenstake-72x72.png',
      data: data.data || {},
      actions: [
        {
          action: 'view',
          title: 'View Stakes',
          icon: '/assets/icons/view-action.png'
        },
        {
          action: 'dismiss',
          title: 'Dismiss',
          icon: '/assets/icons/dismiss-action.png'
        }
      ],
      tag: 'zenstake-update',
      requireInteraction: true
    };

    event.waitUntil(
      self.registration.showNotification(data.title || 'ZenStake Update', options)
    );
  }
});

// Notification Click Handler
self.addEventListener('notificationclick', (event) => {
  console.log('📱 ZenStake notification clicked:', event.action);
  
  event.notification.close();

  if (event.action === 'view') {
    // Open the app to portfolio section
    event.waitUntil(
      clients.openWindow('/stake-btc-app.html#portfolio')
    );
  } else if (event.action === 'dismiss') {
    // Just close the notification
    return;
  } else {
    // Default action - open the app
    event.waitUntil(
      clients.openWindow('/stake-btc-app.html')
    );
  }
});

// Message Handler for Communication with App
self.addEventListener('message', (event) => {
  if (event.data && event.data.type) {
    switch (event.data.type) {
      case 'GET_VERSION':
        event.ports[0].postMessage({ version: CACHE_NAME });
        break;
        
      case 'SKIP_WAITING':
        self.skipWaiting();
        break;
        
      case 'QUEUE_STAKE_REQUEST':
        // Queue staking request for background sync
        queueStakeRequest(event.data.payload);
        break;
        
      default:
        console.log('Unknown message type:', event.data.type);
    }
  }
});

async function queueStakeRequest(stakeData) {
  // In production, store in IndexedDB for background sync
  console.log('📝 Queuing stake request for background sync:', stakeData);
  
  // Register for background sync
  return self.registration.sync.register('background-stake');
}

console.log('🌟 ZenStake Service Worker loaded successfully!');
console.log('📱 PWA ready for universal Bitcoin L2 staking!');
