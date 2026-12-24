# Status — Bit a Bit

Updated: 2026-12-24, from GitHub (the old "Estado atual" is in `docs/memoria/historico-estado.md`).

## Where we are

- On `main`: stages 0, 1, 4, 5a, 5b, 5c, 6, 7, 8, 9, 10, 13, 15 and 16 done; stage 2 partly done (PR #14). Status of each stage: `docs/plano/README.md`.
- Stage 9 still pending: 3 components and 13 icons in Figma, and the logo (decision 12). Stage 10 still pending: the stage 3 results and the real class client (stage 14).
- Stage 11 (gamification and narration): in progress, all merged on 2026-12-23. "Do not use" test (#34), "Próxima lição" (#35), simplified reading (#36, kept after a restart in #42), class goal placeholder (#39), offline narration player with `just_audio` (#41), narration in MP3 mono at 32 kbps (#44, replacing Opus from #40), narration script with Piper for authors (#46), level boundary tests (#45, closes #25).
- Stage 17 (site): the static site is on `main` (#19, merged on 2026-12-23). The school name and the city stay off it, and it does not go live until decision 12 and the legal review of the privacy policy.
- Also merged on 2026-12-23: #20 (screen sketch), #22 and #28 (agent docs), #23 (Trama adoption), #29 to #33 (database CI and fixes), #37 (English README, AGENTS.md, MIT license), #38 and #43 (README cover).
- PRs #15, #16 and #17 were closed without merging, as decided on 18/12. Issue #26 keeps the parts of #17 to reuse in stage 12.
- No open PRs. CI on `main` is green (Flutter, Android and web builds, both database jobs, ShellCheck).

## Next step (just one)

- Close stage 11: record the narration process (tool, voice, format) in `docs/memoria/etapa-11.md`, then check the narration in airplane mode on a device. Stage 12 (accessibility and tests) comes after it, reusing #26.

## Blockers and open questions

- Decision 12 (name and `applicationId`) postponed; blocks publishing the site (stage 17) and stage 18.
- Human review and teacher validation of the five content modules; then Ryan narrates them (RN-12).
- Stage 3 (test with students and the school's authorization) waits on the school.

## Trama

- Adopted on 2026-12-23 (PR #23, `trama-agent` plugin). Once the first release tag exists in trama, the owner approves the spec with `/trama-agent:approve spec docs/spec/02-rules.md`.
