# Business rules

Written in stage 1 (04/12/2026), after the decisions were closed. The domain (stage 7), the backend (stage 13) and the content format (stage 4) implement these rules; each rule test cites the RN number.

## How to read

- **Origin:** where the rule comes from.
  - `D1` to `D12`: the decisions in `docs/questoes-de-produto.md`.
  - `Produto` (written "Product" in the tables): the product document itself.
  - `stakeholder, em nome do Ryan` (written "stakeholder, on Ryan's behalf"): an answer given by the stakeholder on Ryan's behalf, on 04/12/2026 (recorded in `docs/memoria/etapa-01.md`) or, for questions P-01 to P-08, on 05/12/2026.
  - `Inventário` (written "Inventory"): TCC behavior described in `docs/inventario-tcc.md`.
  - `Proposta` (written "Claude's proposal"): a rule proposed by Claude. It only holds after the stakeholder's ok, on Ryan's behalf, recorded in the row itself.
- **Validate:** `professor` (written "teacher": validate with a teacher before the pilot), `jurídico` (written "legal": validate with someone from the legal field before launch).
- **Questions** are at the end (`12-questions.md`), with the stage they were blocking and the answer. A rule that depends on an open question says so.
- Changing an RN requires recording the change in memory, with date and origin. Do not reuse the numbers of deleted rules.
- Text that the student or the teacher sees in the app (a button label, a module name, a marking) stays in Portuguese, as the app shows it, with an English gloss in parentheses.

## Areas

One file per area, in this order. The generated [traceability table](traceability.md) lists where code, tests, SQL and tools cite each rule.

1. [Student entry](01-student-entry.md)
2. [Content](02-content.md)
3. [Questions and grading](03-questions-and-grading.md)
4. [Attempts and lesson completion](04-attempts-and-lesson-completion.md)
5. [Points, levels and medals](05-points-levels-and-medals.md)
6. [Class and group goal](06-class-and-group-goal.md)
7. [Offline and sync](07-offline-and-sync.md)
8. [Teacher](08-teacher.md)
9. [Data retention and deletion](09-data-retention-and-deletion.md)
10. [Prohibitions](10-prohibitions.md)
11. [Platforms, stores and documentation](11-platforms-stores-and-documentation.md)
12. [Questions](12-questions.md)
