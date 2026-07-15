/**
 * Service Worker for Libertad cuantificada web platform.
 * Provides offline support for file:// and http:// deployments.
 * 
 * Note: Service Workers only work over HTTP/HTTPS, not file://.
 * For file:// deployments, the app works without SW (all assets embedded).
 */

const CACHE_NAME = 'libertad-v1';
const STATIC_ASSETS = [
  './',
  './index.html',
  './portada.html',
  './paper.html',
  './campo-lab.html',
  './sc-lab.html',
  './meta-lab.html',
  './continuacion-lab.html',
  './reglas-lab.html',
  './ac-lab.html',
  './ac-blando-lab.html',
  './tabla-periodica.html',
  './mapa-conceptual.html',
  './coq/index.html',
  './favicon.svg',
  './favicon.ico',
];

// Install: cache static assets
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(STATIC_ASSETS).catch((err) => {
        console.log('SW: Some assets failed to cache:', err);
      });
    })
  );
  self.skipWaiting();
});

// Activate: clean up old caches
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames
          .filter((name) => name !== CACHE_NAME)
          .map((name) => caches.delete(name))
      );
    })
  );
  self.clients.claim();
});

// Fetch: serve from cache, fallback to network
self.addEventListener('fetch', (event) => {
  // Skip non-GET requests
  if (event.request.method !== 'GET') return;

  // Skip cross-origin requests (e.g., Google Fonts)
  const url = new URL(event.request.url);
  if (url.origin !== location.origin) return;

  event.respondWith(
    caches.match(event.request).then((cachedResponse) => {
      if (cachedResponse) {
        return cachedResponse;
      }

      return fetch(event.request).then((networkResponse) => {
        // Cache successful responses
        if (networkResponse.ok) {
          const responseClone = networkResponse.clone();
          caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, responseClone);
          });
        }
        return networkResponse;
      }).catch(() => {
        // Offline fallback for HTML pages
        if (event.request.headers.get('accept').includes('text/html')) {
          return caches.match('./index.html');
        }
      });
    })
  );
});