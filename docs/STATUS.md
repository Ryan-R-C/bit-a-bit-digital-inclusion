# Status — Bit a Bit

Updated: 2026-12-31, after Ryan merged #85 to #91 (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stages 2, 11, 12, 14 and 17 in part. Status of each stage: `docs/plano/README.md`.
- Stage 14 on `main`: Supabase client and student entry, progress sync (RN-51), teacher sign-in, classes, codes, the class screen, modules, deleting a class (#73 to #79, via #82); medals kept on the server (#83) and sync tests with the network dropping and two devices (#84, no bug found), both via #85.
- 31/12: #86 and #89 (teacher screens: goldens at 200%, dialogs and states, guideline tests); #87 (a removed student's device goes back to the entry screen; decided by Ryan on 30/12, in `docs/memoria/README.md`); #88 (the web app opens offline after the first visit, `docs/web.md`); #90 (Lighthouse: the site scores 100 for accessibility, `docs/lighthouse.md`); #91 (the lab computer test script, `docs/lab-test-script.md`).
- Open: #92, the student "Sair" for shared computers (decided by Ryan on 31/12), then #93, the workflow rules for all projects (stacked PRs, `.claude/MEMORY.md`, agent worktrees), then #94, the plan table brought up to date, each stacked on the one before.
- Nothing was run against a real Supabase project yet (`docs/backend.md`).

## Next step (just one)

- Ryan merges #92, #93 and #94, in that order, then answers the questions below, starting with the ones in #87 to #93.

## Waiting on Ryan

- Stage 17 and web: the CI step that versions the offline copy (`ci.yml`, CLAUDE.md, AGENTS.md); JavaScript or Wasm on the host; a "ready offline" notice; a loading indicator for the slow first visit; the texts in #90; who runs the lab test, from which address (HTTPS needed), and the school's authorization; the texts of the student "Sair".
- Stage 12: the calendar's days are 43 dp (#89); the "Data de término" screen-reader text; app locale `pt-BR` and `flutter_localizations`; tie the entry help texts to their fields and add a heading; theme switch or system theme; `integration_test` and an emulator in CI; who runs TalkBack and NVDA; `ci.yml` reporting the APK size; feedback heading; app bar titles and "processamento" at 200%.
- Stage 14:
  - #87: the notice text; removal with the app closed for over an hour counts as unconfirmed; detection only on sync.
  - Questions in #73 (already-joined ignores the code; unconfigured builds keep the simulated entry; privacy policy and the anonymous session; `SUPABASE_*` defines in `ci.yml`; entry timeout), #76 (teacher session on a shared computer; messages for too many attempts and unconfirmed e-mail), #77 (catalog on a teacher's device; duplicate class after a dropped connection; error 42501), #78 (refused device change; count across modules) and #79 ("sessões" in the delete text; say the code stops working). Texts of #77 to #79.
  - #83: apply its migration before a build with it ships; should teachers see medals; should the privacy page mention them. #84: detect the network coming back (a new dependency)?
  - Class goal (RN-32): each student's lessons or each lesson once, only before the deadline? Should the server check scores? Projector mode.
- Stage 11 closes after the narration is listened to (`reviewedBy`, RN-12) and checked in airplane mode on a phone.
- Decision 12 (name and `applicationId`) postponed; it blocks publishing the site and stage 18. Teacher validation of the five modules; stage 3 waits on the school. Trama: after the first release tag, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
