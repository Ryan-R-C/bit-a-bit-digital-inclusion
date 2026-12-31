# Lighthouse and accessibility tree

Stage 17. Measured on 2026-12-31, on the local build (hosting waits for decision 12), in a cloud container with 4 CPUs and no GPU.

- Lighthouse 13.9.1, run with `npx`; it is not a dependency of the repository.
- Chrome for Testing 158.0.8127.88 (Playwright's Chromium), headless.
- Node 22.23.5.

**Still needed:** a run with NVDA and TalkBack by a person (`docs/accessibility/manual-script.md`, stage 12) and a run on the school lab computers. Nothing here replaces them.

## Reproduce

Build the app as in `docs/web.md` (`--base-href /app/`, then the version script). Then serve `site/` at `/` and the build at `/app/`, with gzip as a host would. Save this outside the repository as `serve.mjs`:

```js
import fs from 'node:fs'; import http from 'node:http'; import path from 'node:path'; import zlib from 'node:zlib';
const TYPES = { '.html': 'text/html; charset=utf-8', '.css': 'text/css', '.js': 'text/javascript', '.mjs': 'text/javascript',
  '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf' };
http.createServer((req, res) => {
  const { pathname } = new URL(req.url, 'http://local');
  if (pathname === '/app') return res.writeHead(301, { Location: '/app/' }).end();
  const inApp = pathname.startsWith('/app/');
  const root = path.resolve(inApp ? 'app/build/web' : 'site');
  const full = path.join(root, decodeURIComponent(pathname.slice(inApp ? 5 : 1)) || 'index.html');
  if (!full.startsWith(root + path.sep) || !fs.existsSync(full) || !fs.statSync(full).isFile()) return res.writeHead(404).end();
  const headers = { 'Content-Type': TYPES[path.extname(full)] ?? 'application/octet-stream' };
  if (inApp) headers['Cache-Control'] = 'no-cache';
  let body = fs.readFileSync(full);
  if (/gzip/.test(req.headers['accept-encoding'] ?? '')) { headers['Content-Encoding'] = 'gzip'; body = zlib.gzipSync(body); }
  res.writeHead(200, headers).end(body);
}).listen(8765, '127.0.0.1');
```

At the repository root:

```
node <folder>/serve.mjs &
CHROME_PATH=<chromium binary> npx --yes lighthouse@13.9.1 http://127.0.0.1:8765/ \
  --only-categories=accessibility,best-practices,performance,seo \
  --chrome-flags="--headless=new --no-sandbox" --view      # mobile; add --preset=desktop for desktop
```

The URLs are `/`, `/teacher-guide.html`, `/privacy.html` and `/app/`. Lighthouse clears storage, so `/app/` is measured as a first visit.

## Scores

Accessibility / best practices / performance / SEO. The site was run once per page and preset; the app three times (median). "Before" is the branch `etapa-17/web-app-offline`.

| Page | Preset | Before | After |
|---|---|---|---|
| `/` | mobile | 96 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/` | desktop | 96 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/teacher-guide.html` | mobile | 96 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/teacher-guide.html` | desktop | 96 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/privacy.html` | mobile | 97 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/privacy.html` | desktop | 97 / 96 / 100 / 90 | 100 / 100 / 100 / 100 |
| `/app/` | mobile | 100 / 81 / 38 / 100 | 100 / 81 / 38 / 100 |
| `/app/` | desktop | 100 / 81 / 49 / 100 | 100 / 81 / 54 / 100 |

The app changes do not target performance; the desktop difference is within what runs vary (a run on a busy machine also moves it).

## Fixed

Site:

- No `main` landmark (the only failing accessibility audit).
- No meta description (SEO).
- `favicon.ico` 404 in the console (best practices): `<link rel="icon" href="data:,">`, until the project has an icon.
- Not reported by Lighthouse: the privacy table made the whole page scroll sideways on narrow screens (571 px wide at 320 and 412 px; WCAG 1.4.10). The table now scrolls alone, in a region that takes keyboard focus.
- Not reported by Lighthouse: `aria-current="page"` on the current link, `scope="col"` on the table headers, the `|` in the menu hidden from screen readers.

App (`app/web/` only):

- `theme-color` meta, and the manifest colors, which were still Flutter's default blue: now the design tokens `primary` and `surface`.
- A `noscript` message.

## Remaining in the app

| Finding | Why it stays |
|---|---|
| Mobile: first contentful paint 0.6 s but largest at 18 s, total blocking time about 4 s. Desktop: 3.1 s and about 0.65 s | The first visit transfers 3.2 MB (CanvasKit 2.0 MB, `main.dart.js` 1.0 MB, fonts) over the simulated slow network and CPU. The screen is blank or nearly so until Flutter draws. Later visits come from the service worker cache, which was not measured here. Without a GPU, drawing in this container is likely slower than on real hardware. |
| 600 KiB of unused JavaScript | The compiled Flutter app is one bundle; splitting needs deferred imports in Dart. |
| `Intl.v8BreakIterator` is deprecated | Comes from the Flutter engine. |
| No source maps | They are not published by the release build. |

Lighthouse's 100 for accessibility in the app means little. Flutter draws to a canvas, and until someone activates the semantics the page holds only one hidden button. The audits check that shell (title, `lang`, viewport, that button), not the screens: no contrast, touch target, label or reading order inside the app. Those are covered by the Flutter guideline tests and by the manual script.

## Accessibility tree

Read from Chromium through the DevTools protocol (`Accessibility.getFullAXTree`). It shows what a screen reader receives, not how NVDA or TalkBack reads it.

### Site

The three pages have the same shape: page title; `navigation` with three links, the current one marked; `main` with one `h1` and `h2` sections, lists read with their size and position; `contentinfo`. The privacy table has four column headers, and its scrolling region is named "2. Dados coletados". `lang="pt-BR"`.

Gaps:

- No skip link. Screen readers can jump to `main`; a keyboard-only user tabs through three links.
- The sticky menu is about 123 px tall at 320 px wide, a large part of a small or zoomed screen.

### App, entry screen

Before activating the semantics, the only thing announced is a button, **"Enable accessibility"**, in English. After activating it:

1. heading level 2 "Entrar na turma"
2. text "Use o código que o seu professor mostrou e escolha um apelido."
3. edit field "Código da turma", then its help text
4. edit field "Seu apelido", then "Não use seu nome completo. Só o professor vê o apelido."
5. button "Entrar"
6. the two notes about data and changing phones

Tab goes through the code, the nickname and "Entrar" in that order.

Gaps, all outside `app/web/`:

- **The page language becomes `en-US`.** `index.html` says `pt-BR`, but Flutter replaces it with the app's locale, and `MaterialApp` sets none. A screen reader may read the Portuguese text with an English voice (WCAG 3.1.1). Lighthouse passes because the value is valid.
- The help texts are not tied to their fields, so a user who tabs from field to field does not hear them, including "Não use seu nome completo".
- No `h1` and no landmarks.
- A screen reader user has to find and activate the English button before anything else exists.

Only the entry screen was read. Lesson, challenge and teacher screens were not.
