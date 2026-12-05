# Etapa 8 — Dados offline

**Objetivo:** baixar o módulo uma vez e usar sem internet; guardar progresso localmente com fila de sincronização.
**Depende de:** etapas 7 e 4. **Decisões que bloqueiam:** 9 (offline), 10 (web exige banco local que funcione no navegador), fechadas. Regras: RN-33 a RN-35. **Branch:** `etapa-08/dados-offline`.

## Tarefas

- [ ] Escolher o banco local que funcione em Android, iOS e web (comparar 2 opções; registrar a decisão e o porquê na memória).
- [ ] Implementar os repositórios do domínio sobre o banco local.
- [ ] Download do pacote de módulo: retomada após queda, verificação de integridade (hash), espaço livre, atualização de versão sem perder progresso.
- [ ] Armazenamento de imagens e áudio do pacote.
- [ ] Fila de sincronização local (sem servidor ainda), na porta `SyncQueue` do domínio: como a junção de progresso (RN-35) é comutativa e idempotente, a fila pode guardar um só retrato do progresso já juntado, que sobrevive ao fechamento do app.
- [ ] `content/rules.json` com os números do `GameRules` (70%, 10 pontos, 1 ponto por acerto, 50 pontos por nível), com esquema e conferido pelo validador de `packages/content` (decisão da etapa 7; RN-29).
- [ ] Serializar `StudentProgress` (lições, melhor tentativa, conclusão, narração e medalhas guardadas).
- [ ] Testes com rede simulada caindo no meio do download.

## Critério de pronto

Teste em que o módulo é baixado, a rede some e a lição inteira roda; fila preservada ao reabrir o app.
