# Bit a Bit — Digital Inclusion

![Four real screens of Bit a Bit in dark mode: the trail with downloaded modules, the History of the Internet module, the ARPANET lesson with a photo of the first IMP, and a challenge answered correctly](docs/assets/cover.png)

A free app that teaches computing basics to Brazilian public-school students aged 15 to 17: the history of computing and of the internet, how a computer works, computational thinking, and online safety and scams. It is built for the worst case of a public school: an entry-level Android phone, an old lab computer and an internet connection that drops.

This is the final version of the app from Ryan Costa's undergraduate final project (TCC, February 2024, React + Node/Express + MongoDB), used at the time by high-school students. The new version keeps the purpose and the content and rewrites everything else: new layout, Flutter code, publication on the web and on Google Play (iOS after launch). The TCC code is not reused.

"Bit a Bit" is a working name only; the final name is still open (decision 12). The app's interface and lessons are in Portuguese, for Brazilian users; the code and the repository docs are in English (some older docs in `docs/` are still in Portuguese).

## Principles

- **Minors first.** Students join with a class code and a nickname. No email, phone number, photo or date of birth; no chat, public profile, public ranking, ads, purchases, virtual currencies, loot boxes or third-party analytics. Brazil's ECA Digital (Law 15.211/2025) and LGPD apply.
- **Accessibility is a requirement.** Screen readers, scalable text that does not break the layout, contrast, nothing conveyed by color alone, large touch targets, audio narration and simplified reading.
- **Offline.** The app is light and works without internet once a module is downloaded.
- **Content is data.** Lessons, challenges, glossary and audio are versioned files, separate from the code, and every fact cites a source.

![Student screens in the light theme, from the app's golden tests with test data: joining a class with a code and a nickname, a lesson with audio narration, a challenge answered "not yet" with the explanation, and medals without a ranking](docs/assets/screens-light.png)

## Status

In development, not released yet. The domain rules, the offline data layer, the content format and validator, the design system in code, the backend schema (Supabase) and the student screens are in place; the five content modules are drafts waiting for human review and teacher validation. The teacher's side (sign-in, classes, codes, removing a student) and the two-way progress sync with Supabase are in the code and tested, but nothing has run against a real Supabase project yet. Reviewed narration, the site, the Google Play release, the beta and the school pilot are still ahead.

- Current status: [`docs/STATUS.md`](docs/STATUS.md).
- Plan, with every stage and its status: [`docs/plano/README.md`](docs/plano/README.md) (Portuguese).
- How the app, the content and Supabase fit together, and how progress syncs: [`docs/architecture/app-and-sync.md`](docs/architecture/app-and-sync.md).

## Stack

- **App:** Flutter (Android and web), Riverpod, Clean Architecture per feature (`lessons`, `challenges`, `classroom`).
- **Domain:** pure Dart, tested without Flutter (coverage of at least 90% enforced in CI).
- **Offline data:** sembast local database, module download with SHA-256 checks, local sync queue (on conflict, the higher progress wins).
- **Design system:** a separate package with tokens mirrored from Figma, light and dark themes, golden tests and accessibility-guideline tests; the Atkinson Hyperlegible Next font is bundled (no Google Fonts at runtime).
- **Backend:** Supabase (PostgreSQL) with per-class access rules in the database, teacher login and anonymous student sign-in tied to a class; no custom API. Migrations are tested with pgTAP.
- **CI:** GitHub Actions (format, analyze, tests, coverage, database tests on PostgreSQL 16 and on the Supabase CLI, web and Android builds).

![Offline-first data flow: versioned content checked in CI is served as catalog.json, rules.json and modules from a content server, each module is downloaded with size and SHA-256 checks into the Flutter app (domain, data with the local sembast store and sync queue, design system, features); progress syncs both ways with Supabase, and on conflict the higher progress wins lesson by lesson (RN-35)](docs/assets/offline-first.png)

## Getting started

Requirements: Flutter 3.50.1 (pinned in the root `pubspec.yaml`), with Dart 3.14. The repository is a Dart pub workspace, so one `flutter pub get` at the root resolves every package.

```bash
flutter pub get
cd app
flutter run -d chrome --dart-define=CONTENT_BASE_URL=<address>
```

`CONTENT_BASE_URL` is where the content packages are served from; without it the app runs but offers no download. The design system catalog opens in debug mode with `flutter run -d chrome --route /catalogo`. Backend setup is described in [`docs/backend.md`](docs/backend.md) (Portuguese).

Builds, inside `app/`:

```bash
flutter build web --release --no-web-resources-cdn --dart-define=CONTENT_BASE_URL=<address>
# then, at the root, so that the app opens offline (docs/web.md):
# tool/web/version_service_worker.py app/build/web
flutter build apk --debug --dart-define=CONTENT_BASE_URL=<address>   # needs the Android SDK
```

After the web build, `tool/check_web_build.sh app/build/web` (from the root) fails if CanvasKit would come from a CDN or the fallback font from `fonts.gstatic.com`.

## Checks

The same checks CI runs (`.github/workflows/ci.yml`):

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
(cd packages/content && dart test && dart run content:validate ../../content)
(cd packages/domain && dart test --coverage-path=coverage/lcov.info)
tool/check_coverage.sh packages/domain/coverage/lcov.info 90
(cd packages/data && dart test --coverage-path=coverage/lcov.info --coverage-package='^data$')
tool/check_coverage.sh packages/data/coverage/lcov.info 90
(cd packages/design_system && flutter test)
(cd app && flutter test)
tool/db/test.sh   # needs postgresql-16 and postgresql-16-pgtap; does not run as root
```

## Project layout

```
app/                     Flutter app (Android and web)
packages/domain/         business rules, pure Dart
packages/data/           offline data layer: download, local storage, sync queue
packages/design_system/  tokens, themes, components, goldens, bundled font
packages/content/        content package format and validator
content/                 the lesson modules (JSON + media) and their JSON Schemas
design/tokens/           design tokens the design system generates code from
supabase/                database migrations and pgTAP tests
tool/                    check scripts (coverage, web build, database, content origin)
docs/                    status, plan, shared memory, business rules, product questions
```

## Docs

- [`AGENTS.md`](AGENTS.md) and [`CLAUDE.md`](CLAUDE.md): rules and commands for coding agents (`CLAUDE.md` is the full version).
- [`docs/STATUS.md`](docs/STATUS.md): where the project is now.
- [`docs/memoria/`](docs/memoria/README.md): shared memory, one file per stage (Portuguese).
- [`docs/plano/`](docs/plano/README.md): implementation plan per stage (Portuguese).
- [`docs/rules/`](docs/rules/README.md): business rules RN-01 to RN-51, one file per area (Portuguese).
- [`docs/design-system.md`](docs/design-system.md): design system, with the contrast table (Portuguese).
- [`content/README.md`](content/README.md): content format and authoring rules (Portuguese).
- [`docs/conteudo/revisao-professor.md`](docs/conteudo/revisao-professor.md): teacher review checklist for each module (Portuguese).

## Contributing

The owner reviews and merges every change. Work on a branch and open a pull request to `main`; CI must be green. See `AGENTS.md` for the rules that every change follows.

## License

The source code is licensed under the [MIT License](LICENSE), Copyright (c) 2026 Ryan Costa.

The MIT license covers the code only. Fonts, images, icons and the educational content keep their own licenses:

- **Font:** Atkinson Hyperlegible Next (`packages/design_system/fonts/`), by the Braille Institute, under the [SIL Open Font License 1.1](packages/design_system/fonts/OFL.txt). The app registers it with Flutter's license registry at startup (`registerDesignSystemLicenses()` in `app/lib/main.dart`).
- **Photographs:** the photos in `content/modules/*/media/` come from Wikimedia Commons, under CC BY-SA 3.0 (motherboard, laptop hard drive, SRI mouse prototype, IMP front panel, first web server), CC BY-SA 4.0 (Intel Celeron processor) or the public domain (ENIAC, U.S. Army photo). Author, license and source link of each one are recorded in the `images` list of its `module.json`; they were resized and converted to WebP.
- **Project illustrations:** the pattern figures (computational thinking module) and the scam message examples (security and scams module) are the project's own, drawn by the scripts in `tool/content/` and marked CC BY 4.0 in their `module.json`. The scam examples are rendered with the DejaVu Sans font (DejaVu fonts license).
- **Lesson text:** the text of the lessons and glossary in `content/` is not covered by the MIT license; its license has not been chosen yet.
- **App icons:** the Android launcher icons and web icons in `app/` are still the Flutter project template's defaults (the Flutter logo, from the Flutter SDK, BSD 3-Clause; the Flutter name and logo are Google trademarks). They will be replaced once the name and logo are decided (decision 12).
- **Dependencies:** Flutter, Dart packages from pub.dev (listed in `pubspec.lock`) and the Material icons bundled by Flutter at build time are under their own licenses.
