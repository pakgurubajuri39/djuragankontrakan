/* DJuragan Kontrakan - service worker (mode offline)
 * Dibuat oleh Pak GuruAI Studio.
 * Saat build di GitHub Actions, tanda 1796584790 dan daftar file ["icon-192.png", "icon-512.png", "index.apple-touch-icon.png", "index.audio.worklet.js", "index.html", "index.icon.png", "index.js", "index.pck", "index.png", "index.wasm.gz", "manifest.webmanifest"] diisi otomatis.
 * Kunjungan pertama (online) menyimpan seluruh game ke cache browser; sesudah itu game bisa
 * dibuka tanpa internet. Tiap build baru memakai nama cache baru, cache lama dihapus otomatis.
 */
const BUILD = '1796584790';
const CACHE = 'djk-' + BUILD;
const PRECACHE = ["icon-192.png", "icon-512.png", "index.apple-touch-icon.png", "index.audio.worklet.js", "index.html", "index.icon.png", "index.js", "index.pck", "index.png", "index.wasm.gz", "manifest.webmanifest"];

self.addEventListener('install', (event) => {
  event.waitUntil((async () => {
    const cache = await caches.open(CACHE);
    // satu per satu supaya file besar (index.pck) tidak membuat seluruh proses gagal tanpa pesan
    for (const url of PRECACHE) {
      const res = await fetch(new Request(url, { cache: 'reload' }));
      if (!res.ok) throw new Error('Gagal menyimpan ' + url + ' (HTTP ' + res.status + ')');
      await cache.put(url, res);
    }
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter((k) => k.startsWith('djk-') && k !== CACHE).map((k) => caches.delete(k)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return;

  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(req, { ignoreSearch: true });
    if (hit) return hit;
    try {
      const res = await fetch(req);
      if (res && res.ok && res.status === 200) cache.put(req, res.clone());
      return res;
    } catch (e) {
      if (req.mode === 'navigate') {
        const home = (await cache.match('index.html')) || (await cache.match('./'));
        if (home) return home;
      }
      return new Response('Offline dan file belum tersimpan. Buka sekali dengan internet.', { status: 503, headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
    }
  })());
});
