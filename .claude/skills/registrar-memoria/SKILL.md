---
name: registrar-memoria
description: Writes to docs/memoria/ what must survive context compaction (decisions, findings, open items, pitfalls and where the stage stopped). Use before a /compact in the middle of a stage, when the context is full, or when Ryan asks to record something in the memory.
argument-hint: "[what to record, optional]"
---

Record in the project memory what must survive compaction. If `$ARGUMENTS` names a subject, record that subject.

1. Find the stage in progress from `docs/STATUS.md` and the branch (`git branch --show-current`).
2. In `docs/memoria/etapa-NN.md` (create it from the template in `docs/memoria/README.md` if it does not exist), update:
   - **Where it stopped:** what is done, what is half done (files and tests) and the exact next step.
   - **Decisions** made in this conversation, with the why and who decided.
   - New **findings, pitfalls and open items**.
3. Whatever applies to the whole project also goes to the matching sections of `docs/memoria/README.md`.
4. One line per item, with a date. Do not copy code or long excerpts; point to the file.
5. Commit the memory files on the current branch (`docs(memory): ...`).
6. Answer in at most three lines what was recorded and say that `/compact` can be run now.
