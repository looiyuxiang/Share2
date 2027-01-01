// Opens the app without internet. Each build has its own copy: a new version
// is fetched whole beside the old one, and takes over when every tab is
// closed, so the two are never mixed. Records and /api are never kept here.
const BUILD = '__BUILD__';
const CACHE = `app-${BUILD}`;
const CORE = ['./', 'start.css', 'start.js', 'flutter_bootstrap.js', 'main.dart.js', 'drift_worker.js', 'sqlite3.wasm', 'manifest.json', 'icons/Icon-192.png'];

const ours = (url) => {
  const u = new URL(url, self.registration.scope);
  return (
    (u.origin === self.location.origin && !u.pathname.startsWith('/api/') && !u.pathname.endsWith('/sw.js')) ||
    u.origin === 'https://fonts.gstatic.com' // Chinese letters
  );
};

async function keep(cache, urls) {
  await Promise.all(
    urls.filter(ours).map(async (u) => {
      if (await cache.match(u)) return;
      try {
        const r = await fetch(u, { cache: 'no-cache' });
        if (r.ok) await cache.put(u, r);
      } catch {
        // Fetched again when it is needed.
      }
    }),
  );
}

self.addEventListener('install', (e) => {
  e.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      await cache.addAll(CORE.map((u) => new Request(u, { cache: 'no-cache' })));
      // Whatever else the version before this one used.
      for (const name of await caches.keys()) {
        if (name === CACHE || !name.startsWith('app-')) continue;
        await keep(cache, (await (await caches.open(name)).keys()).map((r) => r.url));
      }
    })(),
  );
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    (async () => {
      for (const name of await caches.keys()) {
        if (name.startsWith('app-') && name !== CACHE) await caches.delete(name);
      }
    })(),
  );
});

self.addEventListener('message', (e) => {
  const urls = e.data?.keep;
  if (Array.isArray(urls)) e.waitUntil(caches.open(CACHE).then((c) => keep(c, urls)));
});

self.addEventListener('fetch', (e) => {
  if (e.request.method !== 'GET' || !ours(e.request.url)) return;
  e.respondWith(
    (async () => {
      const cache = await caches.open(CACHE);
      const hit = await cache.match(e.request.mode === 'navigate' ? './' : e.request);
      if (hit) return hit;
      const r = await fetch(e.request);
      if (r.ok && r.type !== 'opaque') e.waitUntil(cache.put(e.request, r.clone()));
      return r;
    })(),
  );
});
