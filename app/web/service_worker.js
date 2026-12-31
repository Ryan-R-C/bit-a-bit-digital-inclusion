// Offline cache of the app shell. Flutter's own flutter_service_worker.js is
// deprecated and only unregisters itself, so the app ships this one.
//
// tool/web/version_service_worker.py fills in BUILD after `flutter build web`
// with the version and the SHA-256 of each built file. Without that step the
// worker caches nothing and every request goes to the network.
//
// Rules:
// - Only the files listed in BUILD are handled, so only same-origin GETs under
//   the scope. Content downloads and the backend are never touched.
// - One cache per build. Every file is fetched with its hash (integrity), so
//   files of two builds never end up in the same cache.
// - A new build waits until the app is closed (no skipWaiting): a lesson in
//   progress is never reloaded or changed under the student.
'use strict';

const BUILD = null; // build-manifest

const SCOPE = new URL(self.registration.scope);
// Cache names are shared by the whole origin: keep the scope in them.
const PREFIX = `app-shell|${SCOPE.pathname}|`;
const CACHE = PREFIX + (BUILD ? BUILD.version : 'unversioned');

// The entry points and the engine exist in several variants and each browser
// uses only one. They are cached once the page says which ones it loaded.
const VARIANT = /^(canvaskit\/|main\.dart[^/]*\.(js|mjs|wasm)$)/;

function relativePath(url) {
  const { origin, pathname } = new URL(url);
  if (origin !== SCOPE.origin || !pathname.startsWith(SCOPE.pathname)) {
    return null;
  }
  return decodeURIComponent(pathname.slice(SCOPE.pathname.length));
}

function isBuildFile(path) {
  return BUILD !== null && Object.hasOwn(BUILD.files, path);
}

function keyFor(path) {
  return new URL(path.split('/').map(encodeURIComponent).join('/'), SCOPE).href;
}

// The response of `path`, from the cache or else from the server. A server that
// already has another build fails the integrity check instead of mixing.
async function load(cache, path) {
  const key = keyFor(path);
  const cached = await cache.match(key);
  if (cached) {
    return cached;
  }
  let response = await fetch(key, {
    cache: 'no-cache',
    integrity: BUILD.files[path],
  });
  if (!response.ok) {
    throw new Error(`${path}: HTTP ${response.status}`);
  }
  if (response.redirected) {
    // A navigation cannot be answered with a redirected response.
    response = new Response(response.body, {
      headers: response.headers,
      status: response.status,
    });
  }
  // A full disk must not break the page that asked for the file.
  await cache.put(key, response.clone()).catch(() => {});
  return response;
}

// Variants cached by the previous build: the ones this browser uses.
async function variantsInUse() {
  const paths = new Set();
  for (const name of await caches.keys()) {
    if (!name.startsWith(PREFIX) || name === CACHE) {
      continue;
    }
    for (const request of await (await caches.open(name)).keys()) {
      const path = relativePath(request.url);
      if (path !== null && VARIANT.test(path) && isBuildFile(path)) {
        paths.add(path);
      }
    }
  }
  return paths;
}

async function precache(paths) {
  const cache = await caches.open(CACHE);
  // One at a time, for weak connections. What was already saved stays, so an
  // interrupted download resumes on the next visit.
  for (const path of paths) {
    await load(cache, path);
    if (!(await cache.match(keyFor(path)))) {
      throw new Error(`${path}: not stored`);
    }
  }
}

self.addEventListener('install', (event) => {
  if (BUILD === null) {
    return;
  }
  event.waitUntil((async () => {
    const shell = Object.keys(BUILD.files).filter((path) => !VARIANT.test(path));
    await precache([...shell, ...(await variantsInUse())]);
  })());
});

// Runs only when no page uses the previous build anymore.
self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(PREFIX) && name !== CACHE) {
        await caches.delete(name);
      }
    }
  })());
});

// The page lists what it loaded before this worker could see the requests. Only
// the variants matter: install caches everything else.
self.addEventListener('message', (event) => {
  if (BUILD === null || !Array.isArray(event.data?.loaded)) {
    return;
  }
  const paths = event.data.loaded
    .map(relativePath)
    .filter((path) => path !== null && VARIANT.test(path) && isBuildFile(path));
  // Offline or out of space: the next visit tries again.
  event.waitUntil(precache(paths).catch(() => {}));
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') {
    return;
  }
  let path = relativePath(request.url);
  if (request.mode === 'navigate' && path === '') {
    path = 'index.html';
  }
  if (path === null || !isBuildFile(path)) {
    return;
  }
  event.respondWith(caches.open(CACHE).then((cache) => load(cache, path)));
});
