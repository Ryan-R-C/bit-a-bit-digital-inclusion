# Status — Bit a Bit

Updated: 2026-12-24, after the second autonomous window (06h São Paulo) (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stage 2 partly done (PR #14); stage 17 partly done (site on `main` via #19, not live). Status of each stage: `docs/plano/README.md`.
- Stage 11 (gamification and narration), in progress. On `main` (23/12): #34, #35, #36/#42, #39, #41, #44 (MP3 replacing Opus from #40), #45 (closes #25) and #46 (Piper script).
- Stage 11, open as one stack (24/12), with green CI on each PR. Merge in this order: [#49](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/49) CI on stacked PRs, [#50](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/50) narration process in the memory, [#56](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/56) pronunciation list, then the narration of the five modules: [#51](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/51), [#52](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/52), [#53](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/53), [#54](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/54) and [#55](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/55). Then #57 (STATUS of the first window, which includes #47).
- Narration: 15 lessons, about 29 minutes, 6.6 MB of MP3 at 32 kbps mono, all `draft` with no `reviewedBy` (RN-12). The modules are not in the catalog yet.
- Stage 12, started at Ryan's request (plan step 4) while stage 11 waits on the listening review; same stack, after #57: [#58](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/58) manual screen-reader script, [#59](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/59) download flow through the app, [#60](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/60) guidelines for the shell and the glossary sheet, [#61](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/61) guidelines for update, download, narration and error states. This STATUS comes last. The app has 232 tests with the whole stack.
- Also open, from other sessions: #47 (STATUS from GitHub, contained in #57) and #48 (stage 12 goldens, closes #26).

## Next step (just one)

- Ryan merges the stack in order and listens to the narration (`reviewedBy`, RN-12); then stage 11 closes (index row in `docs/memoria/README.md`, plan ticks). Stage 12 next: labels, reading order and announcements per screen, then the APK size and startup time.

## Waiting on Ryan

- Stage 12 questions:
  - A theme switch in a Settings screen, or follow the system theme?
  - `flutter_localizations`, a new direct dependency, so TalkBack stops reading "Back" in English?
  - Device tests (`integration_test` and an emulator in CI)?
  - Who runs TalkBack and NVDA (script in #58), and on which phone and computer? Android only, or Android and web?
  - Changing `ci.yml` to report the release APK size (stage 12 measurement)?
- Found by #48, not fixed: at 200% text the class-code helper is cut and "processamento" breaks without a hyphen; app bar titles are cut even at 100%; the Reading tab still says narration comes later (fixing any of these means regenerating #48's goldens).
- Decision 12 (name and `applicationId`) postponed; blocks publishing the site and stage 18. Teacher validation of the five modules; stage 3 waits on the school.
- Trama: once the first release tag exists, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
