# Current state (adoption)

Map of Bit a Bit when it adopted Trama (2026-12-18), without changing app code, as Trama's adoption mode requires. The day-to-day status stays in `docs/STATUS.md`.

## Stack

Flutter 3.50.1 (Dart workspace): `app/`, `packages/domain`, `packages/data`, `packages/design_system`, `packages/content`; Supabase (PostgreSQL) in `supabase/`.

## Check

`dart format --output=none --set-exit-if-changed . && flutter analyze`

## Tests

`dart test` and `flutter test` per package, 90% coverage required in domain and data, goldens in the design system, pgTAP in the database. CI runs all of it on every PR to `main`.

## Sources of truth

- `docs/rules/`: business rules (RN-xx), one file per area
- `docs/questoes-de-produto.md`: product decisions, open and closed
- Plan: `docs/plano/` (steps; index in `docs/plano/README.md`).

## Project skills and hooks

`proxima-etapa`, `registrar-memoria`; session-start hook in `.claude/hooks/sessao_inicio.sh` (status and memory).

## Known gaps

Steps 10 to 12 are on branches that do not compile (audit of Dec 18). Decision 12 (the name) is postponed.
