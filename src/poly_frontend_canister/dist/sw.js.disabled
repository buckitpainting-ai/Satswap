self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(
    caches.open('polyglot-v3').then((cache) => cache.addAll([
      '/',
      '/index.html',
      '/manifest.json',
      '/icons/icon-192.svg',
      '/icons/icon-512.svg',
  '/icons/icon-192.png',
  '/icons/icon-512.png',
      '/screenshot-desktop.svg',
  '/screenshot-mobile.svg',
  '/screenshot-desktop.png',
  '/screenshot-mobile.png',
  '/images/nfts/bull.svg',
  '/images/nfts/bear.svg',
  '/images/nfts/confucius.svg',
  '/images/nfts/parrot.svg',
  '/images/nfts/abstract.svg',
  '/images/nfts/diamond.svg'
    ])).catch(() => {})
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keep = 'polyglot-v3';
    const names = await caches.keys();
    await Promise.all(names.filter(n => n !== keep).map(n => caches.delete(n)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const url = new URL(event.request.url);
  // Network-first for JSON to avoid stale data
  if (url.pathname.endsWith('.json')) {
    event.respondWith((async () => {
      try {
        const fresh = await fetch(event.request);
        const cache = await caches.open('polyglot-v3');
        cache.put(event.request, fresh.clone()).catch(() => {});
        return fresh;
      } catch (_) {
        const cached = await caches.match(event.request);
        return cached || Response.error();
      }
    })());
    return;
  }
  // Default: cache-first
  event.respondWith(
    caches.match(event.request).then((resp) => resp || fetch(event.request))
  );
});
