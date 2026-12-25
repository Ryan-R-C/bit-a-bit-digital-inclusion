# Status — Bit a Bit

Updated: 2026-12-25, after the fourth autonomous window (morning, São Paulo) (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stage 2 and stage 17 partly done (the site is on `main`, not live). Stage 11 up to #64, stage 12 up to #67 (via #65 and #71), and stage 14's sync use case (#68) are on `main`. Status of each stage: `docs/plano/README.md`.
- Stage 14, open as one stack with green CI on each PR. Merge in this order, and only once each base is `main` (I switch the next base right after each merge):
  1. [#72](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/72) brings #69 (progress never goes back on the server) and #70 (the previous STATUS) to `main`.
  2. [#73](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/73) Supabase client and student entry through `join_classroom`; INTERNET permission in the release APK.
  3. [#74](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/74) progress sent to the server (upsert migration).
  4. [#75](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/75) sync running in the app; fetch on start, entry and resume (RN-51).
  5. [#76](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/76) teacher sign-in ("Sou professor") and class list.
  6. [#77](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/77) create a class and show its code.
  7. [#78](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/78) class screen: students' progress, device change, removal.
  8. [#79](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/79) class modules, deleting a class, the 7-day warning.
  9. This STATUS.
- Decided by Ryan on 24–25/12: `supabase_flutter`; the connection message; 1-minute push timeout; "Sou professor" link; no teacher sign-in with a student on the device; classes may start with no modules; #76's texts. Recorded in `docs/memoria/README.md`.
- Nothing was run against a real Supabase project yet (`docs/backend.md`, with Ryan).

## Next step (just one)

- Ryan reviews the texts of #77, #78 and #79 and merges the stack in order.

## Waiting on Ryan

- Stage 14:
  - A removed student's device keeps the saved student, with no way back to the entry screen (#78). Send it to the entry screen, and keep or drop the progress on the device?
  - Questions in #73 (already-joined ignores the code; unconfigured builds keep the simulated entry; privacy policy and the anonymous session; `SUPABASE_*` defines in `ci.yml`; entry timeout), #76 (teacher session on a shared computer; own messages for too many attempts and unconfirmed e-mail), #77 (catalog on a teacher's device; duplicate class after a dropped connection; error 42501), #78 (refused device change; count across modules) and #79 ("sessões" in the delete text; say the code stops working).
  - Class goal (RN-32): each student's lessons or each lesson once, and only before the deadline? Should the server check scores?
- Stage 12: theme switch or system theme; `flutter_localizations` (#77 has a small Portuguese date picker meanwhile); `integration_test` and an emulator in CI; who runs TalkBack and NVDA; `ci.yml` reporting the APK size; feedback heading; app bar titles and "processamento" at 200%.
- Stage 11 closes after the narration is listened to (`reviewedBy`, RN-12) and checked in airplane mode on a phone.
- Decision 12 (name and `applicationId`) postponed; it blocks publishing the site and stage 18. Teacher validation of the five modules; stage 3 waits on the school.
- Trama: once the first release tag exists, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
