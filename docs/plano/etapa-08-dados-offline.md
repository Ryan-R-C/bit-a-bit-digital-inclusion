# Etapa 8 — Dados offline

**Objetivo:** baixar o módulo uma vez e usar sem internet; guardar progresso localmente com fila de sincronização.
**Depende de:** etapas 7 e 4. **Decisões que bloqueiam:** 9 (offline), 10 (web exige banco local que funcione no navegador), fechadas. Regras: RN-33 a RN-35. **Branch:** `etapa-08/dados-offline`.

## Tarefas

- [x] Escolher o banco local que funcione em Android, iOS e web (comparar 2 opções; registrar a decisão e o porquê na memória).
- [x] Implementar os repositórios do domínio sobre o banco local.
- [x] Download do pacote de módulo: retomada após queda, verificação de integridade (hash), espaço livre, atualização de versão sem perder progresso.
- [x] Armazenamento de imagens e áudio do pacote.
- [x] Fila de sincronização local (sem servidor ainda), na porta `SyncQueue` do domínio: como a junção de progresso (RN-35) é comutativa e idempotente, a fila pode guardar um só retrato do progresso já juntado, que sobrevive ao fechamento do app.
- [x] `content/rules.json` com os números do `GameRules` (70%, 10 pontos, 1 ponto por acerto, 50 pontos por nível), com esquema e conferido pelo validador de `packages/content` (decisão da etapa 7; RN-29).
- [x] Serializar `StudentProgress` (lições, melhor tentativa, conclusão, narração e medalhas guardadas).
- [x] Testes com rede simulada caindo no meio do download.

## Resultado (09/12/2026)

- **Banco local:** sembast (sembast_web no navegador), comparado com drift; decisão e porquê em `docs/memoria/etapa-08.md`. Arquivos dos módulos: arquivos do aparelho no Android (`path_provider`) e IndexedDB na web, um banco por versão de módulo.
- **Pacote novo `packages/data`** (Dart puro): leitura de `rules.json`, do catálogo e do módulo; progresso em JSON; download com retomada, hash, espaço e troca de versão; repositórios do domínio. 60 testes, cobertura de 94,6% (mínimo de 90% no CI).
- **Espaço livre:** a porta `StorageSpace` existe, mas o app ainda não sabe o espaço livre do aparelho (precisaria de um plugin novo). Disco cheio ao gravar vira `NotEnoughSpaceException`. Pendência registrada.
- **Critério de pronto:** `packages/data/test/offline_lesson_test.dart`.

## Critério de pronto

Teste em que o módulo é baixado, a rede some e a lição inteira roda; fila preservada ao reabrir o app.
