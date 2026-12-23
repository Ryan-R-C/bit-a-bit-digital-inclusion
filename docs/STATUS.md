# Status — Bit a Bit

Updated: 2026-12-22, after stage 10 was merged (the old "Estado atual" moved to `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 13, 15 and 16 done; stage 2 partly done (PR #14). Status of each stage: `docs/plano/README.md`.
- Stage 9 (design system in code) done in PR #21. Still pending from it: 3 components and 13 icons in Figma, and the logo (decision 12).
- Stage 10 (student screens) done in PR #24, redone without code from PR #15. Still pending from it: the stage 3 results, the real class client (stage 14), simplified reading and narration (stage 11).
- PR #20 (sketch of the 14 screens, `docs/esboco-telas.html`): design approved by Ryan on 18/12 and review fixes made on 19/12; waiting for merge.
- PRs #15, #16 and #17 (stages 10, 11 and 12): still open, but built out of order (before stage 9 and without stage 3). The stage 12 branch imports `package:app/app_state.dart`, which does not exist, has duplicated state and button, a daily-streak medal (against RN-43 and RN-30) and narration as a `TODO`. Decided on 18/12: close all three without merging and redo stages 10 to 12. Do not build anything on top of them.
- PR #19 (stage 17, site): open, with the review fixes made on 19/12. Decided on 18/12: the school name and the city come off the site until there is written authorization, and the site does not go live for now. Publishing also depends on decision 12 and on the legal review of the privacy policy.

## Next step (just one)

- Stage 11 (gamification and narration), after Ryan picks the audio format and approves the player dependency. The test script with students and the authorization request to the school (stage 3) move in parallel.

## Blockers and open questions

- Decision 12 (name and `applicationId`) postponed; blocks stages 17 and 18.
- Human review and teacher validation of the five content modules.

## Trama

- Adopted on 2026-12-18 (PR #23, `trama-agent` plugin). Once the tag `trama-agent-v0.1.0` exists in trama, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
