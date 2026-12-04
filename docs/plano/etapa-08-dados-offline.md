# Etapa 8 — Dados offline

**Objetivo:** baixar o módulo uma vez e usar sem internet; guardar progresso localmente com fila de sincronização.
**Depende de:** etapas 7 e 4. **Decisões que bloqueiam:** 9 (offline), 10 (web exige banco local que funcione no navegador), fechadas. Regras: RN-33 a RN-35. **Branch:** `etapa-08/dados-offline`.

## Tarefas

- [ ] Escolher o banco local que funcione em Android, iOS e web (comparar 2 opções; registrar a decisão e o porquê na memória).
- [ ] Implementar os repositórios do domínio sobre o banco local.
- [ ] Download do pacote de módulo: retomada após queda, verificação de integridade (hash), espaço livre, atualização de versão sem perder progresso.
- [ ] Armazenamento de imagens e áudio do pacote.
- [ ] Fila de sincronização local (sem servidor ainda): eventos de progresso persistidos, idempotentes, com id único.
- [ ] Testes com rede simulada caindo no meio do download.

## Critério de pronto

Teste em que o módulo é baixado, a rede some e a lição inteira roda; fila preservada ao reabrir o app.
