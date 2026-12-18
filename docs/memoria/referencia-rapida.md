# Bit a Bit — Referência Rápida do Repositório

> Resumo comprimido para onboarding rápido de novas sessões. Fonte: inventário de 16/12/2026.

## Visão Geral
- **Projeto:** `Ryan-R-C/bit-a-bit-digital-inclusion` (Inclusão Digital TCC 2.0)
- **Workspace:** `C:/Users/cereb/bit-a-bit-digital-inclusion`
- **Stack:** Flutter 3.50.1, Dart ^3.14.0, Supabase (PostgreSQL + pgTAP)
- **Arquitetura:** Clean Architecture por feature (`lessons`, `challenges`, `classroom`), Riverpod, DB local com fila de sincronização
- **Branch atual:** `etapa-17/site-e-web-clean`

## Estrutura de Pacotes (Dart Workspace)

| Pacote | Arquivos | Testes | Responsabilidade |
|--------|----------|--------|------------------|
| `packages/domain` | 30 | 12 | Domínio puro: classroom, challenges, gamification, progress, rules, nickname |
| `packages/data` | 29 | 10 | Offline: sembast/IndexedDB, download/resume, sync queue, codecs |
| `packages/design_system` | 10 | 3 | Tokens (cor, tipografia, contraste), temas, relatórios de contraste |
| `packages/content` | 19 | 8 | Validador, schemas catálogo/módulo/lição, CLI |
| `app` | 18 | 6 | Flutter app (web + Android), feature lessons, Riverpod |

## Módulos de Conteúdo (5 módulos, 15 lições — todos `draft`)
1. `historia-da-computacao` (3 lições)
2. `historia-da-internet` (3 lições)
3. `arquitetura-de-computadores` (3 lições) — só recomposição (EF05CO05, EF15CO06, EF05CO07)
4. `pensamento-computacional` (3 lições) — BNCC EM13CO01-03 + recomposição
5. `seguranca-e-golpes` (3 lições) — BNCC EM13CO08,14,25 + recomposição

## Configurações-Chave
- Flutter fixado em 3.50.1 no `pubspec.yaml` da raiz
- CI: `.github/workflows/ci.yml` (testes, análise, cobertura ≥90%, testes DB)
- Backend: Supabase — migrações em `supabase/migrations/`, 95 testes pgTAP
- Design tokens: Figma-sync em `design/tokens/` (claro/escuro, contraste, dimensão, tipografia)
- Origem do conteúdo via `CONTENT_BASE_URL` (`--dart-define`)

## PRs e Etapas
| PR | Etapa | Status | Descrição |
|----|-------|--------|-----------|
| #1–#14 | 0–8, 13, 15, 16 | merged | Fundação, decisões, conteúdo, domínio, dados, backend, módulos |
| #15 | 10 | open | Telas do aluno |
| #16 | 11 | open | Gamificação e narração |
| #17 | 12 | open | Acessibilidade e testes |
| #18 | 12 | closed | Substituído por #19 |
| #19 | 17 | open | Site e web (clean) |
| #20 | layout | open | Esboço incrementado das 14 telas |
| #21 | design_system | open | Design system em código |

## Regras Críticas (não-negociáveis)
- **Menores 15–17:** ECA Digital (Lei 15.211/2025), LGPD — sem email, telefone, foto, nascimento
- **Acessibilidade obrigatória:** leitor de tela, texto escalável, contraste, alvos de toque 48dp, narração em áudio
- **Offline-first:** Android de entrada, PCs antigos, internet instável — app leve, módulos offline após download
- **Conteúdo versionado:** lições, desafios, glossário, áudio em arquivos separados do código
- **Sem regras inventadas:** decisões bloqueantes abertas = não implementar o que depende delas
- **Código em inglês** (identificadores, pacotes, chaves, comentários, testes); **UI/docs/commits em português**

## Decisões Pendentes
- **Decisão 12:** Nome final do app (bloqueia logo, `applicationId`, Google Play)
- Módulo Arquitetura: entra no lançamento como recomposição? (validar com professor)
- Revisão humana + validação professor dos 5 módulos (`docs/conteudo/revisao-professor.md`)
- Narração em áudio (etapa 11)
- Jurídico: RN-51 (troca de aparelho 15 min) e política de privacidade
- Exemplos de golpes datados — revisar até 09/12/2027

## Comandos Essenciais
```bash
# Raiz
flutter pub get
dart format --set-exit-if-changed . && flutter analyze

# Testes domínio/dados/conteúdo
cd packages/domain && dart test --coverage-path=coverage/lcov.info
cd ../../ && tool/check_coverage.sh packages/domain/coverage/lcov.info 90

# Testes design_system/app
cd packages/design_system && flutter test
cd ../../app && flutter test

# Contraste
cd packages/design_system && dart run tool/contrast_report.dart

# Banco (Supabase pgTAP)
tool/db/test.sh

# Origem do conteúdo
tool/content/check_origin.sh <CONTENT_BASE_URL>

# Build web (app/)
flutter build web --release --no-web-resources-cdn
tool/check_web_build.sh
```

## Arquivos-Chave para Referência Rápida
- `CLAUDE.md` — Regras do projeto e workflow
- `docs/memoria/README.md` — Memória compartilhada (decisões, achados, pendências)
- `docs/regras-de-negocio.md` — RN-01 a RN-50 + P-01 a P-08
- `docs/plano/README.md` — Plano de 26 etapas com dependências
- `docs/design-system.md` — Tokens e componentes
- `analysis_options.yaml` — Lints

## Tamanhos de Arquivos Notáveis (>10KB)
- `docs/conteudo/revisao-professor.md` (35KB)
- `docs/memoria/README.md` (24KB)
- `docs/questoes-de-produto.md` (20KB)
- `packages/content/lib/src/module_validator.dart` (18KB)
- `docs/regras-de-negocio.md` (17KB)
- `CLAUDE.md` (15KB)