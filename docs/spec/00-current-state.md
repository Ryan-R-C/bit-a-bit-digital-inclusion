# Estado atual (adoção)

Mapa do Bit a Bit na adoção da Trama (18/12/2026), sem mudar código do app, como pede o modo de adoção da Trama. O estado do dia a dia continua em `docs/ESTADO.md`.

## Stack

Flutter 3.50.1 (workspace Dart): `app/`, `packages/domain`, `packages/data`, `packages/design_system`, `packages/content`; Supabase (PostgreSQL) em `supabase/`.

## Checagem

`flutter analyze && dart format --set-exit-if-changed . (testes por pacote: ver Comandos no CLAUDE.md)`

## Testes

`dart test` e `flutter test` por pacote, cobertura de 90% exigida no domínio e nos dados, goldens no design system, pgTAP no banco. O CI roda tudo em cada PR para `main`.

## Fontes da verdade

- `docs/regras-de-negocio.md`: regras de negócio (RN-xx)
- `docs/questoes-de-produto.md`: decisões de produto, abertas e fechadas
- Plano: `docs/plano/` (etapas; índice em `docs/plano/README.md`).

## Skills e hooks do projeto

`proxima-etapa`, `registrar-memoria`; hook de início em `.claude/hooks/sessao_inicio.sh` (estado e memória).

## Lacunas conhecidas

As etapas 10 a 12 estão em branches que não compilam (auditoria de 18/12). A decisão 12 (nome) está adiada.
