# Etapa 6 — Projeto Flutter e CI

**Objetivo:** criar o esqueleto do código e a integração contínua.
**Depende de:** etapa 1. **Decisões que bloqueiam:** 2 (Flutter), 3 (Riverpod), 10 (web e Android), todas fechadas. **Branch:** `etapa-06/projeto-flutter-e-ci`.

## Tarefas

- [ ] Instalar o Flutter estável na sessão (ver "Ambiente" na memória) e fixar a versão do projeto (arquivo de versão ou `environment` no `pubspec.yaml`).
- [ ] Estrutura do repositório como workspace do Dart (pub workspaces): `app/` (Flutter, só web e Android; iOS depois do lançamento), `packages/domain` (Dart puro), `packages/design_system` (Flutter), `packages/content` (Dart puro; integrar o da etapa 4, se já existir).
- [ ] Clean Architecture por funcionalidade dentro de `app/lib/` (`lessons`, `challenges`, `classroom`; código em inglês, regra 7 do CLAUDE.md), com dependências apontando para o domínio.
- [ ] Lints estritos (`analysis_options.yaml`), formatação e um teste trivial por pacote.
- [ ] Sem analytics de terceiros, sem Firebase Analytics, sem fontes remotas; registrar a regra num teste ou checagem de dependências.
- [ ] GitHub Actions: análise, formatação e testes em Linux; build web; build Android (debug) se couber no tempo. iOS fica para depois do lançamento.
- [ ] Nome dos pacotes e `applicationId` neutros e provisórios: a decisão 12 está adiada, e o `applicationId` não muda depois da primeira publicação no Google Play (definir o definitivo até a etapa 18).
- [ ] Preencher "Comandos" no CLAUDE.md.
- [ ] Propor o script de configuração do ambiente na nuvem (instalar o Flutter), se ainda não existir.

## Critério de pronto

CI verde no PR; `flutter analyze`, `dart format --set-exit-if-changed` e os testes passam localmente.
