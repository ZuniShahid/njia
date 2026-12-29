// Njia offline support for the prototype at "/". The Flutter app under /app/ and all other pages are left alone.
// The page comes from the network first (always the newest version) and from the cache when the connection is slow or gone.
const CACHE = "njia-site-v1";
const SHELL = ["/", "/manifest.webmanifest", "/favicon.png", "/icons/Icon-192.png"];
const FONT_HOSTS = ["fonts.googleapis.com", "fonts.gstatic.com"];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys()
      .then((ks) => Promise.all(ks.filter((k) => k.startsWith("njia-site-") && k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

async function page(e) {
  const cache = await caches.open(CACHE);
  const net = fetch(e.request).then(async (r) => {
    if (r.ok) await cache.put("/", r.clone());
    return r;
  });
  e.waitUntil(net.catch(() => {}));
  const saved = await cache.match("/");
  if (!saved) return net;
  const slow = new Promise((ok) => setTimeout(() => ok(saved), 4000));
  return Promise.race([net.catch(() => saved), slow]);
}

async function saved(req) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(req);
  if (hit) return hit;
  const r = await fetch(req);
  if (r.ok || r.type === "opaque") await cache.put(req, r.clone());
  return r;
}

self.addEventListener("fetch", (e) => {
  if (e.request.method !== "GET") return;
  const u = new URL(e.request.url);
  if (u.origin === location.origin) {
    if (e.request.mode === "navigate" && (u.pathname === "/" || u.pathname === "/index.html")) e.respondWith(page(e));
    else if (SHELL.slice(1).includes(u.pathname)) e.respondWith(saved(e.request));
  } else if (FONT_HOSTS.includes(u.hostname)) e.respondWith(saved(e.request));
});
