// 🚀 SATOSHI.BTC SERVICE WORKER
// Provides offline functionality for Bitcoin Layer 2 PWA

const CACHE_NAME = 'satoshi-btc-v1.0.0';
const STATIC_CACHE_URLS = [
  '/',
  '/satoshi-btc.html',
  '/bitcoin-l2-landing.html',
  '/bitcoin-l2-architecture.html',
  '/wallet.html',
  '/zenswap-widget.html',
  '/assets/services/walletService.js',
  '/assets/scripts/wallet-integration.js',
  '/assets/scripts/nexus-ai.js',
  '/assets/styles/wallet-integration.css',
  '/satoshi-manifest.json'
];

// Install event - cache static assets
self.addEventListener('install', event => {
  console.log('🚀 Satoshi.BTC Service Worker: Installing...');
  
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(cache => {
        console.log('📦 Caching static assets...');
        return cache.addAll(STATIC_CACHE_URLS);
      })
      .then(() => {
        console.log('✅ Static assets cached successfully');
        return self.skipWaiting();
      })
      .catch(error => {
        console.error('❌ Failed to cache static assets:', error);
      })
  );
});

// Activate event - cleanup old caches
self.addEventListener('activate', event => {
  console.log('🔄 Satoshi.BTC Service Worker: Activating...');
  
  event.waitUntil(
    caches.keys()
      .then(cacheNames => {
        return Promise.all(
          cacheNames
            .filter(cacheName => cacheName.startsWith('satoshi-btc-') && cacheName !== CACHE_NAME)
            .map(cacheName => {
              console.log(`🗑️ Deleting old cache: ${cacheName}`);
              return caches.delete(cacheName);
            })
        );
      })
      .then(() => {
        console.log('✅ Service Worker activated');
        return self.clients.claim();
      })
  );
});

// Fetch event - handle requests
self.addEventListener('fetch', event => {
  const { request } = event;
  const url = new URL(request.url);

  // Skip cross-origin requests
  if (url.origin !== location.origin) {
    return;
  }

  // Skip non-GET requests
  if (request.method !== 'GET') {
    return;
  }

  // Cache-first strategy for static assets
  event.respondWith(cacheFirstStrategy(request));
});

// Cache-first strategy
async function cacheFirstStrategy(request) {
  try {
    // Try cache first
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }

    // If not in cache, fetch from network
    const response = await fetch(request);
    
    // Cache successful responses
    if (response.status === 200) {
      const cache = await caches.open(CACHE_NAME);
      cache.put(request, response.clone());
    }
    
    return response;
  } catch (error) {
    console.error('❌ Fetch failed:', error);
    
    // Return offline fallback for HTML pages
    if (request.headers.get('accept')?.includes('text/html')) {
      return createOfflineFallback();
    }
    
    throw error;
  }
}

// Create offline fallback response
function createOfflineFallback() {
  const offlineHTML = `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>Satoshi.BTC - Offline</title>
      <style>
        body {
          background: linear-gradient(135deg, #1A1A2E, #16213E);
          color: #FFFFFF;
          font-family: Arial, sans-serif;
          display: flex;
          align-items: center;
          justify-content: center;
          min-height: 100vh;
          margin: 0;
          text-align: center;
        }
        .offline-container {
          padding: 2rem;
          border-radius: 20px;
          border: 2px solid #F7931A;
          background: rgba(0, 0, 0, 0.3);
          backdrop-filter: blur(10px);
        }
        .bitcoin-icon {
          font-size: 4rem;
          margin-bottom: 1rem;
        }
        h1 { color: #F7931A; margin-bottom: 1rem; }
        p { color: #CCCCCC; margin-bottom: 1.5rem; }
        .retry-btn {
          background: #F7931A;
          color: #000000;
          border: none;
          padding: 1rem 2rem;
          border-radius: 50px;
          font-weight: bold;
          cursor: pointer;
          font-size: 1rem;
        }
        .retry-btn:hover {
          background: #FF8445;
        }
      </style>
    </head>
    <body>
      <div class="offline-container">
        <div class="bitcoin-icon">₿</div>
        <h1>Satoshi.BTC Offline</h1>
        <p>You're currently offline, but don't worry!<br>
        Some features are still available in offline mode.</p>
        <button class="retry-btn" onclick="window.location.reload()">
          🔄 Try Again
        </button>
      </div>
    </body>
    </html>
  `;
  
  return new Response(offlineHTML, {
    headers: {
      'Content-Type': 'text/html',
      'Cache-Control': 'no-store'
    }
  });
}

console.log('🚀 Satoshi.BTC Service Worker loaded successfully!');
