---
name: proxima-etapa
description: Resumes the Bit a Bit implementation at the next stage of the "Implementation order" in CLAUDE.md, from docs/STATUS.md and the memory in docs/memoria/, and closes the stage by writing the memory before /compact.
argument-hint: "[stage number, optional]"
disable-model-invocation: true
---

Work on stage $ARGUMENTS of the "Implementation order" in CLAUDE.md. If no number was given, use the stage that `docs/STATUS.md` names as next.

1. **Get your bearings.** Read `docs/memoria/README.md`, the memory of the last stage (`docs/memoria/etapa-NN.md`), `docs/STATUS.md` and the stage file in `docs/plano/`. Run `git log --oneline -15` and `git status` and check what already exists in the code. If the written status does not match the code, say so before going on.
2. **Check the blockers.** List the decisions in `docs/questoes-de-produto.md` (or RNs in `docs/regras-de-negocio.md`) the stage depends on. If any is open, stop and ask; do not invent.
3. **Present a short plan and wait for my ok.** What the stage delivers, files you will create, planned tests and ambiguous points (which become questions).
4. **Create the branch** `etapa-NN/<slug>` from the branch of the last open PR (stacked PRs, see "Git and GitHub" in CLAUDE.md), or from `origin/main` if none is open.
5. **Implement in small slices, test first,** delegating each slice to a subagent in its own worktree as in "Orchestrator and agent worktrees" in CLAUDE.md. For each slice: write the test, see it fail, implement, see it pass. Follow the "Non-negotiable rules" in CLAUDE.md (minors, accessibility, offline, content as data).
6. **Check.** Run the commands in the "Commands" section of CLAUDE.md (tests, static analysis and formatting). If any does not exist yet, say so.
7. **Close the stage.**
   - Update `docs/STATUS.md` (at most 30 lines): date, what is done, what is pending and the next stage; the history goes to `docs/memoria/`. If the commands changed, update "Commands" (and `AGENTS.md`).
   - Mark the stage status in `docs/plano/README.md`.
8. **Record the stage memory.** Write `docs/memoria/etapa-NN.md` following the template in `docs/memoria/README.md`, with what must survive compaction: decisions (and why), findings about the environment and the tools, implementation rules that are not in the RNs, open items and pitfalls. In `docs/memoria/README.md`, update the index of stages and the decisions, findings and open-items sections that apply to the whole project. Be concise.
9. **Deliver.** Commit (`type(scope): summary`, in English), `git push -u origin HEAD` and a PR with `gh api` (REST; see CLAUDE.md), based on the branch it was created from, with its place in the stack and the merge order first, then the stage summary, the decisions and the open items. Do not merge.
10. **Ask for compaction.** End with: the PR, what was left out, the next stage and the request for me to run `/compact` before it.
