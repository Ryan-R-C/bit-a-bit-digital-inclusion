# Etapa 6 — Projeto Flutter e CI

**Objetivo:** criar o esqueleto do código e a integração contínua.
**Depende de:** etapa 1. **Decisões que bloqueiam:** 2 (Flutter), 3 (Riverpod), 10 (web e Android), todas fechadas. **Branch:** `etapa-06/projeto-flutter-e-ci`.

## Tarefas

- [x] Instalar o Flutter estável na sessão (ver "Ambiente" na memória) e fixar a versão do projeto (arquivo de versão ou `environment` no `pubspec.yaml`).
- [x] Estrutura do repositório como workspace do Dart (pub workspaces): `app/` (Flutter, só web e Android; iOS depois do lançamento), `packages/domain` (Dart puro), `packages/design_system` (Flutter), `packages/content` (Dart puro; integrar o da etapa 4, se já existir).
- [x] Clean Architecture por funcionalidade dentro de `app/lib/` (`lessons`, `challenges`, `classroom`; código em inglês, regra 7 do CLAUDE.md), com dependências apontando para o domínio.
- [x] Lints estritos (`analysis_options.yaml`), formatação e um teste trivial por pacote.
- [x] Sem analytics de terceiros, sem Firebase Analytics, sem fontes remotas; registrar a regra num teste ou checagem de dependências.
- [x] GitHub Actions: análise, formatação e testes em Linux; build web; build Android (debug) se couber no tempo. iOS fica para depois do lançamento.
- [x] Nome dos pacotes e `applicationId` neutros e provisórios: a decisão 12 está adiada, e o `applicationId` não muda depois da primeira publicação no Google Play (definir o definitivo até a etapa 18).
- [x] Preencher "Comandos" no CLAUDE.md.
- [x] Propor o script de configuração do ambiente na nuvem (instalar o Flutter), se ainda não existir.

## Critério de pronto

CI verde no PR; `flutter analyze`, `dart format --set-exit-if-changed` e os testes passam localmente.

## Resultado

Feita em 05/12/2026 (PR #5). Detalhes em `docs/memoria/etapa-06.md`.

- Workspace do Dart na raiz, com Flutter fixado em 3.50.1 no `pubspec.yaml` da raiz e um só `pubspec.lock`.
- `app/` (web e Android), `packages/domain`, `packages/design_system` e `packages/content` (integrado).
- Lints estritos num só `analysis_options.yaml`; teste de dependências proibidas em `app/test/dependency_policy_test.dart`.
- CI em `.github/workflows/ci.yml`: formatação, análise, testes, `content:validate`, build web sem CDN e APK de depuração.
- O script do ambiente na nuvem já existia (etapa 0); nenhum novo foi proposto.
