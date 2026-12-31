// Checks that the web build, served under /app/, opens with no network after the
// first visit, that an interrupted first download resumes, and that a new build
// takes over on the next open (stage 17).
//
//   flutter build web --release --no-web-resources-cdn --base-href /app/   (in app/)
//   tool/web/version_service_worker.py app/build/web
//   node tool/web/check_offline.mjs app/build/web [next-build]
//
// Needs Playwright and Chromium already installed (no npm package in the repo).
// Without [next-build] the update check uses a copy with a changed index.html.
// ISOLATED=1 serves the cross-origin isolation headers.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const { chromium } = createRequire(import.meta.url)('playwright');

const [, , buildArg, nextArg] = process.argv;
if (!buildArg) {
  console.error('usage: check_offline.mjs <build folder> [next build folder]');
  process.exit(1);
}
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'check-offline-'));
const versionTool = fileURLToPath(new URL('version_service_worker.py', import.meta.url));

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.mjs': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
};

let root = path.resolve(buildArg);
let server;
let port = 0;
// A file whose connection the server drops, and what it was asked for.
let broken = null;
let asked = [];

async function startServer() {
  server = http.createServer((request, response) => {
    const { pathname } = new URL(request.url, 'http://local');
    let file = pathname.startsWith('/app/') ? decodeURIComponent(pathname.slice(5)) : null;
    if (file === '') file = 'index.html';
    asked.push(file);
    if (file !== null && file === broken) {
      request.socket.destroy();
      return;
    }
    const full = file === null ? null : path.join(root, file);
    if (!full || !full.startsWith(root + path.sep) || !fs.existsSync(full) || !fs.statSync(full).isFile()) {
      response.writeHead(404).end();
      return;
    }
    const headers = { 'Content-Type': TYPES[path.extname(full)] ?? 'application/octet-stream' };
    if (process.env.ISOLATED) {
      headers['Cross-Origin-Opener-Policy'] = 'same-origin';
      headers['Cross-Origin-Embedder-Policy'] = 'require-corp';
    }
    response.writeHead(200, headers).end(fs.readFileSync(full));
  });
  await new Promise((resolve) => server.listen(port, '127.0.0.1', resolve));
  port = server.address().port;
}

async function stopServer() {
  server.closeAllConnections();
  await new Promise((resolve) => server.close(resolve));
}

function check(condition, message) {
  if (!condition) throw new Error(`FAILED: ${message}`);
  console.log(`ok - ${message}`);
}

const browser = await chromium.launch();
const context = await browser.newContext();
const origin = () => `http://127.0.0.1:${port}`;

// Opens the app and waits for Flutter's first frame.
async function open() {
  const page = await context.newPage();
  const seen = { failed: [], external: [], paths: [], warnings: [] };
  page.on('console', (m) => ['warning', 'error'].includes(m.type()) && seen.warnings.push(m.text()));
  page.on('pageerror', (e) => seen.warnings.push(String(e)));
  page.on('requestfailed', (r) => seen.failed.push(`${r.url()} ${r.failure()?.errorText}`));
  page.on('response', (r) => r.status() >= 400 && seen.failed.push(`${r.url()} ${r.status()}`));
  page.on('request', (r) => {
    const url = new URL(r.url());
    if (url.protocol.startsWith('http') && url.origin !== origin()) seen.external.push(r.url());
    else seen.paths.push(url.pathname);
  });
  await page.addInitScript(() => {
    window.addEventListener('flutter-first-frame', () => (window.firstFrame = true));
  });
  await page.goto(`${origin()}/app/`);
  return { page, seen };
}

async function rendered({ page, seen }) {
  try {
    await page.waitForFunction(() => window.firstFrame === true, null, { timeout: 60000 });
    // Turns the semantics tree on, as a screen reader would, and reads it.
    await page.locator('flt-semantics-placeholder').dispatchEvent('click');
    await page.waitForFunction(
      () => (document.querySelector('flt-semantics-host')?.textContent ?? '').trim().length > 0,
      null,
      { timeout: 30000 },
    );
  } catch (error) {
    console.error(seen);
    throw error;
  }
  return (await page.locator('flt-semantics-host').textContent()).trim();
}

// Polls an async predicate inside the page. (page.waitForFunction does not wait
// for promises: a pending one already counts as true.)
async function until(page, predicate, what) {
  const deadline = Date.now() + 60000;
  while (!(await page.evaluate(predicate))) {
    if (Date.now() > deadline) throw new Error(`timed out waiting for ${what}`);
    await page.waitForTimeout(250);
  }
}

// Waits until the active worker has cached the shell and what the page used.
async function cached({ page }) {
  await until(
    page,
    async () => {
      const registration = await navigator.serviceWorker.getRegistration();
      if (!registration?.active) return false;
      const stored = new Set();
      for (const name of await caches.keys()) {
        for (const r of await (await caches.open(name)).keys()) stored.add(r.url);
      }
      return performance
        .getEntriesByType('resource')
        .map((e) => e.name)
        .filter((n) => n.startsWith(registration.scope) && !n.endsWith('service_worker.js'))
        .concat(new URL('index.html', registration.scope).href)
        .every((n) => stored.has(n));
    },
    'the files in use to be cached',
  );
}

const cacheState = ({ page }) =>
  page.evaluate(async () => {
    const state = {};
    for (const name of await caches.keys()) {
      const cache = await caches.open(name);
      let bytes = 0;
      const files = [];
      for (const request of await cache.keys()) {
        bytes += (await (await cache.match(request)).arrayBuffer()).byteLength;
        files.push(new URL(request.url).pathname.replace('/app/', ''));
      }
      state[name] = { bytes, files };
    }
    return state;
  });

async function offlineOpen(label) {
  await stopServer();
  await context.setOffline(true);
  const offline = await open();
  const text = await rendered(offline);
  check(text.length > 0, `${label}: new tab renders offline (server stopped)`);
  await offline.page.reload();
  await rendered(offline);
  check(true, `${label}: reload renders offline`);
  check(offline.seen.failed.length === 0, `${label}: no failed request offline ${offline.seen.failed.join(', ')}`);
  await offline.page.close();
  await context.setOffline(false);
}

try {
  await startServer();

  // The connection drops during the first download: the next visit resumes.
  broken = 'assets/NOTICES';
  const dropped = await open();
  await rendered(dropped);
  const deadline = Date.now() + 60000;
  while (!asked.includes(broken) && Date.now() < deadline) await dropped.page.waitForTimeout(250);
  await until(
    dropped.page,
    async () => !(await navigator.serviceWorker.getRegistration()),
    'the interrupted install to fail',
  );
  const partial = Object.values(await cacheState(dropped))[0]?.files ?? [];
  check(partial.length > 0, `interrupted install keeps ${partial.length} files`);
  await dropped.page.close();
  broken = null;
  asked = [];

  const first = await open();
  const text = await rendered(first);
  check(text.length > 0, `first visit renders: "${text.slice(0, 60)}"`);
  await cached(first);
  const state = await cacheState(first);
  const names = Object.keys(state);
  check(names.length === 1, `one cache: ${names[0]}`);
  const { files, bytes } = state[names[0]];
  const variants = files.filter((f) => /^(canvaskit\/|main\.dart)/.test(f)).sort();
  console.log(`   cached ${files.length} files, ${(bytes / 1e6).toFixed(1)} MB; variants: ${variants.join(' ')}`);
  console.log(`   crossOriginIsolated: ${await first.page.evaluate(() => window.crossOriginIsolated)}`);
  console.log(`   warnings: ${[...new Set(first.seen.warnings.map((w) => w.split('\n')[0]))].join(' | ') || 'none'}`);
  check(first.seen.failed.length === 0, `no failed request online ${first.seen.failed.join(', ')}`);
  check(first.seen.external.length === 0, `no request to another origin ${first.seen.external.join(', ')}`);
  check(asked.includes('assets/NOTICES'), 'the next visit downloads what was missing');
  await first.page.close();

  await offlineOpen('first build');

  // A new build: the open page keeps the old one, the next open gets the new.
  let next = nextArg && path.resolve(nextArg);
  if (!next) {
    next = path.join(temp, 'next');
    fs.cpSync(root, next, { recursive: true });
    const index = path.join(next, 'index.html');
    fs.writeFileSync(index, fs.readFileSync(index, 'utf8').replace('</body>', '<!-- next build -->\n</body>'));
    execFileSync(versionTool, [next], { stdio: 'inherit' });
  }
  root = next;
  await startServer();
  const before = await open();
  await rendered(before);
  await until(
    before.page,
    async () => !!(await navigator.serviceWorker.getRegistration())?.waiting,
    'the new worker to wait',
  );
  check(Object.keys(await cacheState(before)).length === 2, 'new build downloaded and waiting; the open page was not reloaded');
  const nextIndex = fs.readFileSync(path.join(next, 'index.html'), 'utf8');
  const served = (page) => page.evaluate(async () => (await fetch('index.html')).text());
  check((await served(before.page)) !== nextIndex || nextArg, 'the open page still gets the old files');
  await before.page.close();

  const after = await open();
  await rendered(after);
  await until(
    after.page,
    async () => {
      const registration = await navigator.serviceWorker.getRegistration();
      return !registration.waiting && !registration.installing && (await caches.keys()).length === 1;
    },
    'the new worker to take over',
  );
  const [newName] = Object.keys(await cacheState(after));
  check(newName !== names[0], `next open uses the new cache ${newName}; old one deleted`);
  check((await served(after.page)) === nextIndex, 'next open gets the new files');
  await cached(after);
  await after.page.close();
  await offlineOpen('second build');
  console.log('Offline check passed.');
} finally {
  await browser.close();
  server.close();
  fs.rmSync(temp, { recursive: true, force: true });
}
