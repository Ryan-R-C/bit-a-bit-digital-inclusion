# Web app

The app is served under `/app/`. Hosting and the domain wait for decision 12.

## Build

```
cd app
flutter build web --release --no-web-resources-cdn --base-href /app/ \
  --dart-define=CONTENT_BASE_URL=<address>   # add --wasm for WebAssembly
cd ..
tool/web/version_service_worker.py app/build/web
tool/check_web_build.sh
```

The last two steps come after every `flutter build web`. Without the version step the app works, but only with a network.

## Offline use

Flutter's `flutter_service_worker.js` is deprecated ([flutter/flutter#156910](https://github.com/flutter/flutter/issues/156910)) and only unregisters itself, so the app has its own worker, `app/web/service_worker.js`.

- **First visit:** after the first frame, the worker caches the app files and the engine variant this browser loaded. It downloads one file at a time and keeps what it saved, so a dropped connection resumes on the next visit. The app opens offline once that download ends.
- **Updates:** each build has its own cache, and every file is checked against its SHA-256. A new build downloads in the background and takes over on the first open after every tab of the app is closed; reloading does not switch versions. The old cache is then deleted.
- **Not cached:** anything outside `/app/`, other origins (content, Supabase) and files the build does not list. Downloaded lessons and progress are in IndexedDB.

Measured on Chromium (the build folder is about 42 MB; the browser stores only part of it):

| Build | Cached | Engine files |
|---|---|---|
| JavaScript | 10.8 MB | `main.dart.js`, `canvaskit/chromium/` |
| `--wasm` | 8.5 MB | `main.dart.wasm`, `main.dart.mjs`, `canvaskit/skwasm.*` |

The sizes are uncompressed; a server with compression transfers less.

## WebAssembly

`--wasm` does not require cross-origin isolation. Without the headers `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`, Chromium still runs the Wasm build, with Skwasm on a single thread, and logs a warning. With them it can use more threads, but every cross-origin resource (content origin, for instance) must then send CORS or CORP headers. Browsers without the needed Wasm support, and by default Firefox and Safari, get the JavaScript build from the same folder.

## Requirements for the host

- HTTPS (service workers do not run over plain HTTP, except on `localhost`).
- `/app` redirects to `/app/`.
- Files are served unchanged (no minification or script injection), or the hash check rejects them.
- `Cache-Control: no-cache` for the files under `/app/`, so a new build is seen.

## Limits

- If a deploy switches between the JavaScript and `--wasm` builds, a device that updates and then goes offline before opening the new version online may not start. Pick one mode per host.
- If the app was closed before the engine files were saved and a new build is deployed meanwhile, the next open may stay blank; the one after it loads the new build.
- The browser may delete the cache when the disk is full.
- Lab computers that wipe the browser profile at each session need the first visit every time.

## Check

With Playwright and Chromium installed (not dependencies of the repository):

```
node tool/web/check_offline.mjs app/build/web            # build with --base-href /app/, versioned
ISOLATED=1 node tool/web/check_offline.mjs app/build/web # with the isolation headers
python3 -m unittest discover -s tool/web                 # the version script
```
