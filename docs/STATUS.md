# Status — Bit a Bit

Updated: 2026-12-24, after the third autonomous window (afternoon, São Paulo) (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stage 2 and stage 17 partly done (the site is on `main`, not live). Stage 11 up to #54 and stage 12's goldens (#48) are on `main`, with CI on stacked PRs (#49). Status of each stage: `docs/plano/README.md`.
- On 24/12, #55 and #57 to #64 were merged into the stack's branches instead of `main`. [#65](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/65) brings them to `main` with no new changes (#66 was a duplicate, closed).
- Open as one stack, green CI on each PR. Merge in this order, and only once each base is `main` (I switch the next base right after each merge):
  1. [#65](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/65) lands #55 and #57 to #64: the narration of the last module, the manual screen-reader script, the download flow, the guideline tests and the semantics fixes.
  2. [#67](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/67) stage 12: the class-code helper is no longer cut at 200%; the Reading tab says where narration is.
  3. [#68](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/68) stage 14: the sync use case in the domain (RN-34, RN-35).
  4. [#69](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/69) stage 14: lesson progress never goes back on the server (trigger, RN-35).
  5. This STATUS.
- #47 is contained in #65 and can be closed.

## Next step (just one)

- Ryan merges the stack in order; then stage 14 goes on with the Supabase client in the app, if approved.

## Waiting on Ryan

- Stage 14:
  - May the app add the Supabase client (`supabase_flutter`, a new dependency)? The teacher screens and the real sync need it.
  - Class goal (RN-32): does it count each student's completed lessons (30 students × 1 lesson = 30), or each lesson once? Do only completions before the deadline count? The server stores no completion date today.
  - Should the server check that a student's score is possible (it trusts the app today)?
- Stage 12: theme switch or system theme; `flutter_localizations` (TalkBack reads "Back" in English); `integration_test` and an emulator in CI; who runs TalkBack and NVDA, on which devices, Android only or also web; `ci.yml` reporting the APK size; the feedback panel heading read with the whole message; app bar titles cut at 100% and "processamento" broken without a hyphen at 200%.
- Stage 11 closes after the narration is listened to (`reviewedBy`, RN-12) and checked in airplane mode on a phone.
- Decision 12 (name and `applicationId`) postponed; it blocks publishing the site and stage 18. Teacher validation of the five modules; stage 3 waits on the school.
- Trama: once the first release tag exists, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
