# Bit a Bit — Digital Inclusion (TCC 2.0)

Final version of the computing-education app from Ryan's TCC (undergraduate final project, Feb. 2024, React + Node/Express + MongoDB, used by high-school students at Escola Monsenhor Seckler, in Porto Feliz/SP): new layout, code rewritten in Flutter, and publication on the web and on Google Play (iOS after launch). It reuses the purpose and the content, not the code. "Bit a Bit" is only the repository's working name: in stage 1 it and "Trilha Digital" had a trademark conflict, and decision 12 is postponed.

This file is the full rule set for agents. `AGENTS.md` is a short summary of it for other agents: when you change a rule, a command or a path here, update `AGENTS.md` in the same commit.

## Sources of truth

Read in this order when you need context:

1. `docs/memoria/README.md`: the project's shared memory (decisions, findings, pitfalls, open items and the index of stages). **Always start there**, with `docs/STATUS.md`. `.claude/MEMORY.md` only points to these two, so every project has its memory in the same place; it holds no status of its own.
2. `docs/memoria/etapa-NN.md`: what each stage left for the next ones.
3. `docs/questoes-de-produto.md`: product questions, with the 12 blocking decisions. A copy of the document kept in Claude; do not edit without being asked.
4. `docs/plano/`: implementation plan per stage (created in stage 0).
5. `docs/regras-de-negocio.md`: business rules (RN-01 to RN-50) and questions P-01 to P-08, answered on 05/12/2026.
6. TCC version (read only): `github.com/Ryan-R-C/computer-education-for-teenagers-app` and `github.com/Ryan-R-C/computer-education-backend`. Clone into `/tmp` with `git clone --depth 1`; never commit that code here.

Most of these docs are still in Portuguese; they will be translated separately.

## Non-negotiable rules

1. **Minors.** Students aged 15 to 17. The ECA Digital (Law 15.211/2025, in force since 17/03/2026) and the LGPD apply. Students sign in with a class code and a nickname; no email, phone number, photo or date of birth. No chat, public profile, public individual ranking, ads, purchases, virtual currencies, loot boxes or third-party analytics.
2. **Accessibility is a requirement, not an extra.** Screen readers, scalable text without breaking the layout, contrast, nothing conveyed by color alone, large touch targets, audio narration and simplified reading.
3. **Worst case of a public school.** Entry-level Android phone, old lab computer and an internet connection that drops: the app is light and works offline once a module is downloaded.
4. **Content is data.** Lessons, challenges, glossary and audio live in versioned files, separate from the code.
5. **Do not invent rules or decisions.** While a blocking decision or an open RN question is open, do not implement what depends on it. Ambiguity becomes a question for Ryan and goes into "Pendências" (open items) in the memory.
6. **Never write teaching content or a BNCC skill from memory.** Check the official source and mark what needs validation by a teacher.
7. **English in the repository.** Everything committed is in English: identifiers, package, folder and code file names, content file keys, comments, tests, log messages, docs, commit messages and PRs. What stays in Portuguese: the text that students and teachers see (content, interface and site copy). Older docs in `docs/` that are still in Portuguese stay as they are until they are translated; never rename code identifiers just to translate them.

## Architecture (decisions 2, 3, 4, 9 and 10, closed in stage 1)

- Flutter (Android and web at `/app` at launch; iOS later), Clean Architecture per feature (`lessons`, `challenges`, `classroom`), domain in pure Dart tested without Flutter, state with Riverpod, local database with a sync queue (on conflict, the higher progress wins).
- Design system as a separate package in the repository, mirroring Figma tokens, with light and dark themes.
- Site in HTML (presentation, teacher guide, privacy) outside Flutter, for SEO and accessibility.
- Backend: Supabase (PostgreSQL), with per-class access rules in the database, teacher login and anonymous student sign-in tied to the class. There is no custom API. The diagram in the product document in Claude still shows FastAPI and is out of date.
- Tests: domain unit tests, widget, golden (layout), accessibility guidelines (contrast and touch target), integration of the main flows. CI on GitHub Actions; the iOS build on macOS comes after launch.

## How to work: one stage at a time, with memory and compaction

Each item of the "Implementation order" is a stage (`etapa`). Use `/proxima-etapa` to resume. The cycle is:

1. **Get your bearings:** read the memory (`docs/memoria/README.md` and the one for the last stage), `docs/STATUS.md` and the stage plan; run `git log --oneline -15` and `git status`.
2. **Short plan:** present the stage plan and wait for Ryan's ok.
3. **Implement** in small slices, test first.
4. **Verify:** tests, static analysis and formatting (see "Commands").
5. **Close:** update `docs/STATUS.md`, write `docs/memoria/etapa-NN.md`, update the index and the decisions in `docs/memoria/README.md`, commit and open the stage PR.
6. **Compact:** a session cannot run `/compact` itself, so ask Ryan to run it, with a summary focused on the next step. Cloud sessions also compact on their own when the context fills up. Either way, the memory written in step 5 is what carries over. After compaction, the `SessionStart` hook re-injects `docs/STATUS.md` and the memory; reread the memory before starting the next stage. If the context gets too full in the middle of a stage, run `/registrar-memoria` first.

Talk to Ryan in Portuguese. Decisions are his: list the options, with a recommendation if useful, and never pick one yourself.

### Orchestrator and agent worktrees

The main session coordinates and reviews; subagents implement.

- Each task goes to a subagent in its own git worktree (the Agent tool with `isolation: "worktree"`), on its own branch, stacked on the previous open PR (see "Git and GitHub"). At most two subagents run at a time.
- The prompt names the task, the base branch, the tests to write first, the commands to run and what not to touch (`ci.yml`, CLAUDE.md, AGENTS.md and settings, unless Ryan asked).
- The orchestrator reviews the subagent's diff, runs the checks, merges the base branch in if it moved, opens the PR and lists any new screen text for Ryan.
- Afterwards, remove the worktree (`git worktree remove --force .claude/worktrees/<name>`) and its local `worktree-*` branch. `.claude/worktrees/` is ignored by git.
- Small changes to docs or memory, and fixes to a PR's CI, can be done by the orchestrator itself.

## Git and GitHub

- One branch and one PR per task (named as "Branch names" says; stages use `feat/stage-NN-<slug>`). Never push directly to `main` and never merge a PR: Ryan reviews and merges.
- **Stacked PRs.** A new PR branches from the branch of the last open PR and uses it as its base. Its description starts with its place in the stack and the merge order (e.g. "Stack: 1 of 2 on top of #90. Merge order: #90, this one, then #92"). Ryan merges one at a time, each only once its base shows `main`.
- Right after a PR is merged, change the next PR's base to `main` (`gh api -X PATCH repos/{owner}/{repo}/pulls/<n> -f base=main`), merge `origin/main` into its branch (no rebase, no force push) and update the stack lines of the PRs that are still open. If a PR was merged into a stack branch instead of `main`, open a rescue PR from the top of the stack to `main`.
- Present a PR as ready to merge only with CI green and no conflict.
- Commits follow `type(scope): summary`, in English (e.g. `feat(domain): points per completed lesson`).
- In cloud sessions GitHub's GraphQL API is not available, so `gh pr create` and `gh issue create` fail. Use REST: `gh api repos/{owner}/{repo}/pulls -f title='...' -f head="$(git branch --show-current)" -f base=main -F body=@/tmp/pr.md`.

## Commands

The repository is a Dart workspace (`pubspec.yaml` at the root) with `app/`, `packages/domain`, `packages/data`, `packages/design_system` and `packages/content`. Flutter is pinned to 3.50.1 in the root `pubspec.yaml`, and CI reads the version from there. It comes from the `bit-a-bit-digital-inclusion` cloud environment (setup script); in the Default environment, install it by hand with the commands in `docs/memoria/etapa-00.md`. Check with `flutter --version`.

At the root:

- `flutter pub get`: resolves all packages (a single `pubspec.lock`, committed).
- `dart format --set-exit-if-changed .` and `flutter analyze`: formatting and analysis of all packages (lints in `analysis_options.yaml`).

Tests, each in the package folder:

- `packages/content`, `packages/domain` and `packages/data`: `dart test`.
- Domain coverage: in `packages/domain`, `dart test --coverage-path=coverage/lcov.info`; then, at the root, `tool/check_coverage.sh packages/domain/coverage/lcov.info 90` (CI requires 90%).
- Data coverage: in `packages/data`, `dart test --coverage-path=coverage/lcov.info --coverage-package='^data$'` (without the filter, the report includes the domain); then, at the root, `tool/check_coverage.sh packages/data/coverage/lcov.info 90`.
- `packages/design_system` and `app`: `flutter test`.
- Contrast table: in `packages/design_system`, `dart run tool/contrast_report.dart` generates the table that goes between the markers in `docs/design-system.md` (the test checks it).
- Tokens in code: in `packages/design_system`, `dart run tool/generate_tokens.dart` rewrites `lib/src/generated/tokens.g.dart` from `design/tokens/` (the test checks it).
- Goldens: in `packages/design_system`, `flutter test --update-goldens` rewrites `test/components/goldens/` after an intentional visual change; check the images before committing.
- App goldens: in `app/`, `flutter test --update-goldens test/golden` rewrites `test/golden/goldens/` (the main screens in light, dark and text at 200%). Only `test/golden/` loads the real fonts; the guideline tests keep the test font, because `textContrastGuideline` misreads anti-aliased glyphs.
- `packages/content`: `dart run content:validate ../../content` validates the catalog and the modules.
- Database (Supabase): `tool/db/test.sh` applies `supabase/migrations/` to a throwaway PostgreSQL 16 and runs the pgTAP tests in `supabase/tests/database/`. It needs `postgresql-16` and `postgresql-16-pgtap` and does not run as root (in the container: `runuser -u postgres -- tool/db/test.sh`). Project walkthrough in `docs/backend.md`.
- Content origin: `tool/content/check_origin.sh <CONTENT_BASE_URL>` checks CORS and `Range`.

Builds, inside `app/`:

- The content origin is configuration: `--dart-define=CONTENT_BASE_URL=<address>` in `flutter run` or `flutter build`. Without it, the app offers no download.
- `flutter build web --release --no-web-resources-cdn`, then, at the root, `tool/check_web_build.sh` (fails if CanvasKit comes from a CDN or if the fallback font could come from `fonts.gstatic.com`).
- Design system catalog: `flutter run -d chrome --route /catalogo` (debug mode only).
- `flutter build apk --debug`: needs the Android SDK, which this cloud environment does not have; it runs in CI.

CI (`.github/workflows/ci.yml`) runs all of this on every PR, whatever its base (so stacked PRs are checked too), and on each push to `main`, plus the database tests on the Supabase CLI; the builds get `CONTENT_BASE_URL` from the repository variable `vars.CONTENT_BASE_URL`.

## Implementation order

Refined in stage 0 into 24 stages and adjusted in stage 1 (26, with stage 5 split per module); the table with dependencies, blocking decisions and status is in `docs/plano/README.md`, and the tasks in `docs/plano/etapa-NN-<slug>.md`.

0. Foundation (done). 1. Decisions and business rules (done). 2. Design system in Figma. 3. Prototype and test with students. 4. Content format. 5a, 5b and 5c. Rewrite of the three TCC modules, one per stage. 6. Flutter project and CI. 7. Domain. 8. Offline data. 9. Design system in code. 10. Student screens. 11. Gamification and narration. 12. Accessibility and tests. 13. Backend and classes. 14. Teacher and sync. 15. Computational Thinking module. 16. Security and Scams module. 17. Site and web. 18. Google Play preparation. 19. Closed beta. 20. Beta fixes. 21. Pilot. 22. Pilot fixes. 23. Publication and case study.

Out of scope for now: AI tutor for students, chat, public ranking, purchases and other languages. After launch: iOS and the modules "How the internet and data work" and "AI in everyday life".

## Where we are

The current status lives in `docs/STATUS.md` (at most 30 lines), which the `SessionStart` hook injects at the start and after each `/compact`. Update that file when you close each stage or session. The history of the stages lives in `docs/memoria/` (the old "Estado atual" is in `docs/memoria/historico-estado.md`). Do not write status or history in this file.

## Do not

- Do not start a stage with an open dependency or blocker in `docs/plano/README.md` (e.g. stage 10 depends on 3 and 9).
- Do not mix files of different tasks in one PR; stack a new PR instead (see "Git and GitHub").
- Do not commit reformatting of packages you did not touch.
- Do not use hard-coded data, a `TODO` or a test without a real assertion to fake a delivery.
- Do not lower the contrast or touch-target minimums to make a test pass.
- Do not mark a stage as done before its PR is merged with CI green.
- Use `package:material_ui/material_ui.dart`, never `package:flutter/material.dart` (finding from 05/12 in `docs/memoria/`).

## Trama (trama-agent plugin)

This repository adopted Trama in `ADOPTION` mode (`.trama/config.toml`). With the `trama-agent` plugin, the entry skill `using-trama` runs at the start of each session, reads the state and calls the skill for the current step.

- **Install:** when you trust the folder, Claude Code offers the plugin declared in `.claude/settings.json`. By hand: `/plugin marketplace add Ryan-R-C/trama#trama-agent-v0.1.0` (the same ref as `.claude/settings.json`; Claude Code refuses another one) and `/plugin install trama-agent@trama`. The skills call `uv run trama`, so the CLI must be on the PATH: `uv tool install "git+https://github.com/Ryan-R-C/trama@trama-agent-v0.1.0#subdirectory=tools/trama"`, the same version as the plugin. It only works once the tag `trama-agent-v0.1.0`, which pins the plugin version, exists in the trama repository.
- **Gates:** only the owner types `/trama-agent:approve spec docs/spec/02-rules.md` and `/trama-agent:approve plan <plan>`. No session runs `trama approve` or edits `.trama/approvals/`.
- **Sources:** rules in `docs/regras-de-negocio.md` and `docs/questoes-de-produto.md`, indexed with their hashes in `docs/spec/02-rules.md`. Plan: `docs/plano/` (stages; index in `docs/plano/README.md`). Changed a rule? Update its hash in the same commit; that reopens the spec gate.
- **Plan:** when Trama calls `trama-agent:plan`, turn only the next piece of the project plan into tasks in `docs/plans/`. Do not replan the project.
- **Implement:** a task, or a card in Approved or In Progress, is implemented with `/proxima-etapa` (one stage per branch, test first, stop for Ryan's ok before implementing). Do not use `trama-agent:implement`, which generates Python skeletons in the Trama scaffold format.
- **Architecture:** ADR `docs/adr/0001` points to the decisions that already exist; do not call `trama-agent:architecture` to redesign.
- **Without the CLI:** if `uv run trama` fails (CLI not installed), follow this `CLAUDE.md` as before and tell the owner. Never treat a gate as approved.
- **Review:** run the commands in the Commands section and CI; the `registrar-memoria` skill writes the memory before `/compact`; then `trama-agent:review <ID>` writes `docs/reviews/<ID>.md`.

## Branch names

- Name every branch in English, as `<type>/<short-description>` in lowercase kebab-case: `feat/spec-index`, `fix/lost-queue-reservation`, `docs/rule-traceability`.
- Types: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `ci`, `style`, and `swarm` for parallel swarm tasks.
- A stage or roadmap task goes in the description, after the type: `feat/stage-04-presidio-anonymizer`, `feat/t-11-trama-plan`.
- No Portuguese words, no generated names such as `claude/modest-shannon-m98ybh`, and no bare numbers such as `pr-8`. If a tool creates a branch with such a name, rename it before the first push (`git branch -m <new-name>`).
