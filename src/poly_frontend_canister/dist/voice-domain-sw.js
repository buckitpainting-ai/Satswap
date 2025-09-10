// 🎯 ADVANCED VOICE DOMAIN SERVICE WORKER
// Offline-First Progressive Web App for Universal Domain Management
// Powered by AI Agents & Voice Recognition
// September 9, 2025

const CACHE_NAME = 'voice-domains-v2.0.0';
const STATIC_CACHE_NAME = 'voice-domains-static-v2.0.0';
const DYNAMIC_CACHE_NAME = 'voice-domains-dynamic-v2.0.0';
const AI_CACHE_NAME = 'voice-domains-ai-v2.0.0';

// 🚀 ADVANCED CACHING STRATEGY
const STATIC_ASSETS = [
  '/',
  '/advanced-voice-domains.html',
  '/voice-domain-manifest.json',
  '/assets/services/advancedVoiceDomainService.js',
  '/assets/services/walletService.js',
  '/assets/services/aiService.js',
  '/universal-domain-creator.html',
  '/domain-manager.html',
  '/icons/icon-192.png',
  '/icons/icon-512.png',
  '/icons/voice-domain-192.png',
  '/icons/voice-domain-512.png'
];

const DYNAMIC_ASSETS = [
  '/api/domains/',
  '/api/ai-agents/',
  '/api/voice-commands/',
  '/api/blockchain/',
  '/src/ai_canister/'
];

// 🎯 INSTALL EVENT - CACHE CRITICAL ASSETS
self.addEventListener('install', (event) => {
  console.log('🎯 Voice Domain SW: Installing...');
  
  event.waitUntil(
    Promise.all([
      // Cache static assets
      caches.open(STATIC_CACHE_NAME).then((cache) => {
        console.log('📦 Caching static assets...');
        return cache.addAll(STATIC_ASSETS);
      }),
      
      // Initialize AI agents cache
      caches.open(AI_CACHE_NAME).then((cache) => {
        console.log('🤖 Initializing AI agents cache...');
        return cache.put('/ai-agents-status', new Response(JSON.stringify({
          initialized: true,
          agents: 18,
          timestamp: Date.now()
        })));
      })
    ]).then(() => {
      console.log('✅ Voice Domain SW: Installation complete');
      self.skipWaiting();
    })
  );
});

// 🔄 ACTIVATE EVENT - CLEANUP OLD CACHES
self.addEventListener('activate', (event) => {
  console.log('🎯 Voice Domain SW: Activating...');
  
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          if (cacheName !== STATIC_CACHE_NAME && 
              cacheName !== DYNAMIC_CACHE_NAME && 
              cacheName !== AI_CACHE_NAME) {
            console.log('🗑️ Deleting old cache:', cacheName);
            return caches.delete(cacheName);
          }
        })
      );
    }).then(() => {
      console.log('✅ Voice Domain SW: Activation complete');
      self.clients.claim();
    })
  );
});

// 🌐 FETCH EVENT - ADVANCED CACHING STRATEGY
self.addEventListener('fetch', (event) => {
  const request = event.request;
  const url = new URL(request.url);
  
  // Skip non-HTTP requests
  if (!request.url.startsWith('http')) return;
  
  // 🎯 VOICE DOMAIN SPECIFIC HANDLING
  if (url.pathname.includes('voice-domain') || 
      url.pathname.includes('advanced-voice') ||
      url.pathname.includes('ai-agents')) {
    event.respondWith(handleVoiceDomainRequest(request));
    return;
  }
  
  // 🤖 AI CANISTER REQUESTS
  if (url.pathname.includes('src/ai_canister/')) {
    event.respondWith(handleAICanisterRequest(request));
    return;
  }
  
  // 📋 DOMAIN API REQUESTS
  if (url.pathname.includes('/api/domains/')) {
    event.respondWith(handleDomainAPIRequest(request));
    return;
  }
  
  // 🌐 STATIC ASSETS
  if (STATIC_ASSETS.includes(url.pathname)) {
    event.respondWith(handleStaticAsset(request));
    return;
  }
  
  // 🔄 DYNAMIC CONTENT
  event.respondWith(handleDynamicContent(request));
});

// 🎯 VOICE DOMAIN REQUEST HANDLER
async function handleVoiceDomainRequest(request) {
  try {
    // Try network first for latest features
    const networkResponse = await fetch(request);
    
    if (networkResponse.ok) {
      // Cache successful responses
      const cache = await caches.open(DYNAMIC_CACHE_NAME);
      cache.put(request, networkResponse.clone());
      return networkResponse;
    }
    
    throw new Error('Network response not ok');
  } catch (error) {
    console.log('📱 Voice Domain: Serving from cache due to network error');
    
    // Fallback to cache
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }
    
    // Ultimate fallback - offline voice domain page
    return new Response(generateOfflineVoicePage(), {
      headers: { 'Content-Type': 'text/html' }
    });
  }
}

// 🤖 AI CANISTER REQUEST HANDLER
async function handleAICanisterRequest(request) {
  const url = new URL(request.url);
  const agentType = url.pathname.split('/').pop();
  
  try {
    // Try to fetch from network first
    const networkResponse = await fetch(request);
    
    if (networkResponse.ok) {
      // Cache AI agent responses for offline use
      const cache = await caches.open(AI_CACHE_NAME);
      cache.put(request, networkResponse.clone());
      return networkResponse;
    }
    
    throw new Error('AI canister network error');
  } catch (error) {
    console.log('🤖 AI Agent: Using cached response for', agentType);
    
    // Check cache for AI agent
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }
    
    // Return mock AI agent response for offline functionality
    return new Response(JSON.stringify({
      agent: agentType,
      status: 'offline',
      message: 'AI agent running in offline mode',
      capabilities: ['basic-processing', 'cached-responses'],
      timestamp: Date.now()
    }), {
      headers: { 'Content-Type': 'application/json' }
    });
  }
}

// 📋 DOMAIN API REQUEST HANDLER
async function handleDomainAPIRequest(request) {
  const url = new URL(request.url);
  
  try {
    // Network first for real-time domain data
    const networkResponse = await fetch(request);
    
    if (networkResponse.ok) {
      // Cache domain responses
      const cache = await caches.open(DYNAMIC_CACHE_NAME);
      cache.put(request, networkResponse.clone());
      return networkResponse;
    }
    
    throw new Error('Domain API network error');
  } catch (error) {
    console.log('📋 Domain API: Using cached/offline response');
    
    // Check cache first
    const cachedResponse = await caches.match(request);
    if (cachedResponse) {
      return cachedResponse;
    }
    
    // Generate offline domain response
    return new Response(JSON.stringify({
      domains: [],
      message: 'Domain search unavailable offline. Connect to internet for latest results.',
      offline: true,
      timestamp: Date.now()
    }), {
      headers: { 'Content-Type': 'application/json' }
    });
  }
}

// 🌐 STATIC ASSET HANDLER
async function handleStaticAsset(request) {
  // Cache first strategy for static assets
  const cachedResponse = await caches.match(request);
  if (cachedResponse) {
    return cachedResponse;
  }
  
  try {
    const networkResponse = await fetch(request);
    if (networkResponse.ok) {
      const cache = await caches.open(STATIC_CACHE_NAME);
      cache.put(request, networkResponse.clone());
    }
    return networkResponse;
  } catch (error) {
    console.log('🌐 Static asset fetch failed:', request.url);
    return new Response('Asset unavailable offline', { status: 503 });
  }
}

// 🔄 DYNAMIC CONTENT HANDLER
async function handleDynamicContent(request) {
  try {
    // Network first for dynamic content
    const networkResponse = await fetch(request);
    
    if (networkResponse.ok) {
      // Cache successful responses
      const cache = await caches.open(DYNAMIC_CACHE_NAME);
      cache.put(request, networkResponse.clone());
      return networkResponse;
    }
    
    throw new Error('Network response not ok');
  } catch (error) {
    // Fallback to cache
    const cachedResponse = await caches.match(request);
    return cachedResponse || new Response('Content unavailable offline', { status: 503 });
  }
}

// 📱 BACKGROUND SYNC - DOMAIN COMMANDS
self.addEventListener('sync', (event) => {
  console.log('🔄 Background sync triggered:', event.tag);
  
  if (event.tag === 'domain-command-sync') {
    event.waitUntil(processPendingDomainCommands());
  }
  
  if (event.tag === 'ai-agent-sync') {
    event.waitUntil(syncAIAgentData());
  }
});

// 🔄 PROCESS PENDING DOMAIN COMMANDS
async function processPendingDomainCommands() {
  try {
    console.log('🔄 Processing pending domain commands...');
    
    // Get pending commands from IndexedDB or localStorage
    const pendingCommands = await getPendingCommands();
    
    for (const command of pendingCommands) {
      try {
        // Process each command
        await processVoiceDomainCommand(command);
        await removePendingCommand(command.id);
        console.log('✅ Processed pending command:', command.transcript);
      } catch (error) {
        console.error('❌ Failed to process command:', command.transcript, error);
      }
    }
  } catch (error) {
    console.error('❌ Background sync error:', error);
  }
}

// 🤖 SYNC AI AGENT DATA
async function syncAIAgentData() {
  try {
    console.log('🤖 Syncing AI agent data...');
    
    const agentTypes = [
      'universal_language_processor',
      'domain_intelligence_engine',
      'voice_to_blockchain_deployer',
      'natural_language_processor'
    ];
    
    for (const agentType of agentTypes) {
      try {
        const response = await fetch(`/src/ai_canister/${agentType}.mo`);
        if (response.ok) {
          const cache = await caches.open(AI_CACHE_NAME);
          cache.put(`/ai-agent/${agentType}`, response.clone());
        }
      } catch (error) {
        console.log(`🤖 Failed to sync ${agentType}:`, error);
      }
    }
  } catch (error) {
    console.error('❌ AI agent sync error:', error);
  }
}

// 📨 PUSH NOTIFICATIONS - DOMAIN UPDATES
self.addEventListener('push', (event) => {
  console.log('📨 Push notification received');
  
  let notificationData = {
    title: '🎯 Voice Domains',
    body: 'Domain update available',
    icon: '/icons/voice-domain-192.png',
    badge: '/icons/voice-domain-96.png',
    tag: 'voice-domain-update'
  };
  
  if (event.data) {
    try {
      notificationData = { ...notificationData, ...event.data.json() };
    } catch (error) {
      console.log('📨 Push data parse error:', error);
    }
  }
  
  event.waitUntil(
    self.registration.showNotification(notificationData.title, {
      body: notificationData.body,
      icon: notificationData.icon,
      badge: notificationData.badge,
      tag: notificationData.tag,
      requireInteraction: true,
      actions: [
        {
          action: 'view',
          title: '👀 View Domain'
        },
        {
          action: 'dismiss',
          title: '❌ Dismiss'
        }
      ]
    })
  );
});

// 🎯 NOTIFICATION CLICK HANDLER
self.addEventListener('notificationclick', (event) => {
  console.log('🎯 Notification clicked:', event.action);
  
  event.notification.close();
  
  if (event.action === 'view') {
    event.waitUntil(
      clients.openWindow('/advanced-voice-domains.html?notification=true')
    );
  }
});

// 📱 OFFLINE PAGE GENERATOR
function generateOfflineVoicePage() {
  return `
    <!DOCTYPE html>
    <html lang="en">
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <title>🎯 Voice Domains - Offline</title>
      <style>
        body {
          font-family: -apple-system, BlinkMacSystemFont, sans-serif;
          background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
          min-height: 100vh;
          display: flex;
          align-items: center;
          justify-content: center;
          color: white;
          text-align: center;
          padding: 2rem;
        }
        .offline-container {
          background: rgba(255, 255, 255, 0.1);
          backdrop-filter: blur(20px);
          border-radius: 20px;
          padding: 3rem;
          max-width: 500px;
          border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .offline-icon { font-size: 4rem; margin-bottom: 1rem; }
        h1 { margin-bottom: 1rem; }
        p { margin-bottom: 2rem; color: rgba(255, 255, 255, 0.8); }
        .retry-btn {
          background: linear-gradient(45deg, #ff6b6b, #4ecdc4);
          border: none;
          padding: 1rem 2rem;
          border-radius: 10px;
          color: white;
          font-weight: bold;
          cursor: pointer;
          font-size: 1.1rem;
        }
      </style>
    </head>
    <body>
      <div class="offline-container">
        <div class="offline-icon">📱</div>
        <h1>Voice Domains - Offline Mode</h1>
        <p>You're currently offline, but basic voice domain functionality is still available using cached data and AI agents.</p>
        <p>Some features may be limited. Connect to the internet for full functionality.</p>
        <button class="retry-btn" onclick="location.reload()">🔄 Retry Connection</button>
      </div>
    </body>
    </html>
  `;
}

// 🎯 HELPER FUNCTIONS FOR INDEXEDDB/LOCALSTORAGE
async function getPendingCommands() {
  // This would implement IndexedDB or localStorage access
  // For now, return empty array
  return [];
}

async function removePendingCommand(commandId) {
  // This would remove from IndexedDB or localStorage
  console.log('🗑️ Removing pending command:', commandId);
}

async function processVoiceDomainCommand(command) {
  // This would process the voice command when back online
  console.log('🎯 Processing voice command:', command.transcript);
  
  // Send to domain API
  return fetch('/api/domains/voice-command', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(command)
  });
}

console.log('🎯 Advanced Voice Domain Service Worker loaded!');
