// Spark Lingo service worker: makes the app installable and usable offline.
//  - App shell: network-first (a new deploy is picked up on the next online launch),
//    cached copy when offline.
//  - Course content: stale-while-revalidate (instant, refreshed in the background).
// Bump VERSION when the list of shell files changes.

const VERSION = 'v19-2026-12-06';
const SHELL = `shell-${VERSION}`;
const RUNTIME = 'runtime-v2';
const SHELL_FILES = [
  './',
  'index.html',
  'manifest.json',
  'favicon.png',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
  'app/styles.css',
  'app/fonts/fonts.css',
  'app/fonts/bricolage-grotesque-latin-wght-normal.woff2',
  'app/fonts/plus-jakarta-sans-latin-wght-normal.woff2',
  'app/main.js',
  'app/theme-boot.js',
  'app/ui.js',
  'app/store.js',
  'app/pairs.js',
  'app/i18n.js',
  'app/stairs.js',
  'app/fun.js',
  'app/duel.js',
  'app/session.js',
  'app/practice.js',
  'app/exercises.js',
  'app/keyboard.js',
  'app/letters.js',
  'app/letters-view.js',
  'app/words.js',
  'app/words-view.js',
  'app/activities.js',
  'app/rules.js',
  'app/fsrs.js',
  'app/text.js',
  'app/speech.js',
  'app/motion.js',
  'app/theme.js',
  'app/config.js',
  'app/auth.js',
  'app/sparky.js',
  'app/sparky-api.js',
  'app/recorder.js',
  'app/recorder-worklet.js',
  'app/flags/my.svg',
  'app/flags/de.svg',
  'app/flags/gb.svg',
  'app/flags/es.svg',
  'app/flags/fr.svg',
  'app/flags/it.svg',
  'app/flags/br.svg',
  'app/flags/ph.svg',
  'app/flags/ru.svg',
  'app/flags/in.svg',
  'app/flags/th.svg',
  'app/flags/kr.svg',
  'app/flags/cn.svg',
  'app/flags/jp.svg',
  'content/catalog.json',
  'content/insights.json',
  'content/daily.json',
  'content/funny.json',
];

self.addEventListener('install', (event) => {
  event.waitUntil(caches.open(SHELL).then((c) => c.addAll(SHELL_FILES)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== SHELL && k !== RUNTIME).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

async function networkFirst(request) {
  const cache = await caches.open(SHELL);
  try {
    const res = await fetch(request);
    if (res.ok) cache.put(request, res.clone());
    return res;
  } catch {
    return (await cache.match(request, { ignoreSearch: true })) ?? (request.mode === 'navigate' ? cache.match('index.html') : Response.error());
  }
}

async function staleWhileRevalidate(request) {
  const cache = await caches.open(RUNTIME);
  const cached = await cache.match(request);
  const fresh = fetch(request)
    .then((res) => (res.ok && cache.put(request, res.clone()), res))
    .catch(() => cached ?? Response.error());
  return cached ?? fresh;
}


self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin === self.location.origin) {
    if (url.pathname.includes('/content/') && !url.pathname.endsWith('catalog.json')) event.respondWith(staleWhileRevalidate(request));
    else if (!url.pathname.includes('/legal/') && !url.pathname.includes('/assets/')) event.respondWith(networkFirst(request));
  }
});
