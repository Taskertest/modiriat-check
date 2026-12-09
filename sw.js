/* =====================================================================
   مدیریت چک — Service Worker
   فقط برای نصب‌شدن به‌عنوان اپ (PWA) و نمایش سریع‌تر فایل‌های ثابت.
   استراتژی: شبکه اول، کش به‌عنوان پشتیبان.
   ===================================================================== */

const CACHE_NAME = 'modiriat-check-v3';

const APP_SHELL = [
  './',
  './index.html',
  './config.js',
  './manifest.json',
  './assets/vendor/supabase-js.js',
  './assets/favicon.svg',
  './assets/favicon-32.png',
  './assets/apple-touch-icon.png',
  './assets/icon-192.png',
  './assets/icon-512.png',
  './assets/icon-maskable-512.png',
  './assets/fonts/Vazir-Light.woff2',
  './assets/fonts/Vazir-Regular.woff2',
  './assets/fonts/Vazir-Medium.woff2',
  './assets/fonts/Vazir-Bold.woff2'
];

self.addEventListener('install', function (event) {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then(function (cache) { return cache.addAll(APP_SHELL); })
      .then(function () { return self.skipWaiting(); })
  );
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    caches.keys()
      .then(function (keys) {
        return Promise.all(keys.map(function (key) {
          if (key !== CACHE_NAME) return caches.delete(key);
          return null;
        }));
      })
      .then(function () { return self.clients.claim(); })
  );
});

self.addEventListener('fetch', function (event) {
  var request = event.request;

  if (request.method !== 'GET') return;

  var url;
  try { url = new URL(request.url); } catch (e) { return; }

  /* درخواست‌های Supabase و CDN را دست نمی‌زنیم */
  if (url.origin !== self.location.origin) return;

  event.respondWith(
    fetch(request)
      .then(function (response) {
        if (response && response.ok) {
          var copy = response.clone();
          caches.open(CACHE_NAME)
            .then(function (cache) { return cache.put(request, copy); })
            .catch(function () {});
        }
        return response;
      })
      .catch(function () {
        return caches.match(request).then(function (hit) {
          if (hit) return hit;
          if (request.mode === 'navigate') return caches.match('./index.html');
          return Response.error();
        });
      })
  );
});
