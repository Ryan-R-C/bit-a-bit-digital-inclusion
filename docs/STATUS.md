# Status — Bit a Bit

Updated: 2026-12-30, after Ryan merged the stage 14 stack (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stage 2 and stage 17 partly done (the site is on `main`, not live). Stage 11 up to #64, stage 12 up to #67, and stage 14 up to #72 are on `main`. Status of each stage: `docs/plano/README.md`.
- On 25/12, #73 to #80 were merged into the stack's branches instead of `main`. [#82](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/82) brings them to `main` with no new code (only this STATUS and a merge of `main`):
  - #73 Supabase client and student entry; INTERNET permission in the release APK. #74 progress sent to the server. #75 sync in the app, with fetch on start, entry and resume (RN-51).
  - #76 teacher sign-in ("Sou professor") and class list. #77 create a class and its code. #78 class screen: progress, device change, removal. #79 modules, deleting a class, the 7-day warning. #80 the previous STATUS.
- Decided by Ryan on 24–25/12 (in `docs/memoria/README.md`): `supabase_flutter`; the connection message; 1-minute push timeout; "Sou professor" link; no teacher sign-in with a student on the device; classes may start with no modules; #76's texts. Nothing was run against a real Supabase project yet (`docs/backend.md`).
- The autonomous rotation ended on 27/12 (its routine is turned off).
- Stacked on #82 on 30/12: [#83](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/83) keeps the medals on the server (RN-30, RN-51), then [#84](https://github.com/Ryan-R-C/bit-a-bit-digital-inclusion/pull/84) tests the sync with the network dropping and two devices (no bug found). Merge order: #82, #83, #84.

## Next step (just one)

- Ryan merges #82, #83 and #84 in that order; then he reviews the texts of #77 to #79 (now in the app) and answers the stage 14 questions below.

## Waiting on Ryan

- Stage 14:
  - A removed student's device keeps the saved student, with no way back to the entry screen (#78). Send it to the entry screen, and keep or drop the progress on the device?
  - Questions in #73 (already-joined ignores the code; unconfigured builds keep the simulated entry; privacy policy and the anonymous session; `SUPABASE_*` defines in `ci.yml`; entry timeout), #76 (teacher session on a shared computer; own messages for too many attempts and unconfirmed e-mail), #77 (catalog on a teacher's device; duplicate class after a dropped connection; error 42501), #78 (refused device change; count across modules) and #79 ("sessões" in the delete text; say the code stops working).
  - #83: apply its migration before a build with it ships; should teachers see medals; should the privacy page mention them. #84: is a send only on an attempt, start, entry or resume enough, or detect the network coming back (a new dependency)?
  - Class goal (RN-32): each student's lessons or each lesson once, only before the deadline? Should the server check scores?
- Stage 12: theme switch or system theme; `flutter_localizations` (#77 has a small Portuguese date picker meanwhile); `integration_test` and an emulator in CI; who runs TalkBack and NVDA; `ci.yml` reporting the APK size; feedback heading; app bar titles and "processamento" at 200%.
- Stage 11 closes after the narration is listened to (`reviewedBy`, RN-12) and checked in airplane mode on a phone.
- Decision 12 (name and `applicationId`) postponed; it blocks publishing the site and stage 18. Teacher validation of the five modules; stage 3 waits on the school. Trama: after the first release tag, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
