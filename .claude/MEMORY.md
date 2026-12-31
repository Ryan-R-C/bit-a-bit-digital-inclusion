# Memory

This project keeps its memory in the repository, so that a new or compacted session can continue where the last one stopped. It lives in two places; this file only points to them, so that there is no second copy to drift:

1. `docs/STATUS.md`: where we are, the next step, the open PRs and their merge order, and what waits on Ryan (at most 30 lines). The `SessionStart` hook injects it at the start of each session and after each `/compact`.
2. `docs/memoria/README.md`: decisions, findings, open items and the index of stages, with one `docs/memoria/etapa-NN.md` per stage.

Read both at the start of every session. Before asking Ryan for `/compact` (at the end of each stage, or when the context fills up), update `docs/STATUS.md`, and at the end of a stage also the stage memory (`/registrar-memoria` in the middle of one). Commit them: a cloud session loses whatever is not in the repository.
