# AGENTS.md — Bit a Bit

Short guide for any coding agent. The full rules are in [`CLAUDE.md`](CLAUDE.md); when the two differ, `CLAUDE.md` wins. Whoever changes a rule, a command or a path in `CLAUDE.md` updates this file in the same commit.

## What this is

A Flutter app that teaches computing to Brazilian public-school students aged 15 to 17 (digital inclusion), the final version of the owner's undergraduate project (TCC). Targets: Android and web at launch, iOS later. The app's interface and lesson text are in Portuguese; everything else in the repository is in English.

## Layout

- `app/`: the Flutter app (Android and web), Riverpod, features under `app/lib/features/`.
- `packages/domain/`: business rules in pure Dart (no Flutter).
- `packages/data/`: offline data layer (module download, local storage with sembast, sync queue), pure Dart.
- `packages/design_system/`: tokens, light and dark themes, components, goldens, bundled font.
- `packages/content/`: content package format and its validator (pure Dart).
- `content/`: lesson modules as versioned data (JSON + media), with JSON Schemas in `content/schema/`.
- `design/tokens/`: design tokens that the design system generates code from.
- `supabase/`: database migrations and pgTAP tests (Supabase/PostgreSQL backend).
- `tool/`: check scripts (`check_coverage.sh`, `check_web_build.sh`, `db/test.sh`, `content/`).
- `docs/`: `STATUS.md` (current status), `memoria/` (shared memory per stage), `plano/` (plan per stage), business rules and product questions. Most of these are still in Portuguese.
- `.claude/`: Claude Code settings, the `SessionStart` hook, the skills `proxima-etapa` and `registrar-memoria`, and `MEMORY.md`, which points to `docs/STATUS.md` and `docs/memoria/`.

## Commands

Flutter 3.50.1 (pinned in the root `pubspec.yaml`; CI reads it from there). At the root:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
```

Tests (same as CI, `.github/workflows/ci.yml`):

```bash
(cd packages/content && dart test && dart run content:validate ../../content)
(cd packages/domain && dart test --coverage-path=coverage/lcov.info)
tool/check_coverage.sh packages/domain/coverage/lcov.info 90
(cd packages/data && dart test --coverage-path=coverage/lcov.info --coverage-package='^data$')
tool/check_coverage.sh packages/data/coverage/lcov.info 90
(cd packages/design_system && flutter test)
(cd app && flutter test)
```

Database: `tool/db/test.sh` (needs `postgresql-16` and `postgresql-16-pgtap`, not as root). Web build: in `app/`, `flutter build web --release --no-web-resources-cdn --dart-define=CONTENT_BASE_URL=<address>`, then `tool/check_web_build.sh app/build/web`. More commands (goldens, tokens, contrast table) in `CLAUDE.md`.

## Non-negotiables (from `CLAUDE.md`)

1. Users are minors: sign-in with class code and nickname only; no email, phone, photo or date of birth; no chat, public profile, public ranking, ads, purchases, virtual currencies, loot boxes or third-party analytics (ECA Digital and LGPD).
2. Accessibility is a requirement: screen readers, scalable text that does not break the layout, contrast, nothing by color alone, large touch targets, narration and simplified reading.
3. Low-end devices and unreliable internet: light, and offline once a module is downloaded.
4. Content is data, in versioned files, separate from code.
5. Do not invent rules or decisions; open questions go to the owner.
6. Never write teaching content or BNCC skills from memory; cite the official source and mark what needs teacher validation.
7. Everything committed is in English, except text that students and teachers see. Never rename code identifiers to translate them.
8. Use `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
9. Do not lower contrast or touch-target minimums, and do not fake a delivery with hard-coded data, a `TODO` or a test without a real assertion.

## Workflow

- One branch and one PR per task (English `<type>/<short-description>` names, as CLAUDE.md "Branch names" says; stages use `feat/stage-NN-<slug>`). PRs are stacked: a new one branches from the last open PR and uses it as its base, and its description gives its place in the stack and the merge order. After each merge, the next PR's base becomes `main` and `main` is merged into it (no rebase).
- Never push to `main` and never merge a PR: the owner reviews and merges, one at a time, once CI is green and there is no conflict.
- The main session coordinates; each task goes to a subagent in its own git worktree (at most two at a time), and the main session reviews and opens the PR. Details in `CLAUDE.md`, "Orchestrator and agent worktrees".
- Commits: `type(scope): summary`, in English.
- Before starting, read `docs/STATUS.md` and the memory in `docs/memoria/README.md`; update both when you close a stage, then ask the owner to run `/compact`. Talk to the owner in Portuguese.

## Definition of done

The PR's CI is green (format, analyze, all package tests, coverage of at least 90% for `domain` and `data`, database tests, web and Android builds), and a stage counts as done only after the owner merges it.
