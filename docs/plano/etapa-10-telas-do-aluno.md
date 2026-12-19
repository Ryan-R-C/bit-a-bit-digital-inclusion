# Etapa 10 — Telas do aluno

**Objetivo:** o fluxo principal do aluno, funcionando offline.
**Depende de:** etapas 3 (resultados do teste), 7, 8 e 9. **Decisões que bloqueiam:** 3 (estado), 5 (entrada), fechadas. **Branch:** `etapa-10/telas-do-aluno`.

## Tarefas

- [x] Usar os provedores de `app/lib/features/lessons/data/data_providers.dart` (etapa 8) e o aviso `ModuleUpdateNotice` (tamanho em MB, Wi-Fi da escola, versão antiga até terminar). Tratar `ContentUnavailableException`, `CorruptDownloadException` e `NotEnoughSpaceException` com mensagens para o aluno. Sem plugin de espaço livre (decisão de 09/12/2026): mostrar o tamanho antes de baixar e, com disco cheio, dizer com clareza quanto espaço falta e o que fazer.
- [ ] (pendente: o teste com alunos ainda não aconteceu) Conferir se os resultados do teste com alunos (etapa 3) chegaram e aplicar as mudanças.
- [x] Entrada: código da turma e apelido (com servidor simulado até a etapa 13), sem nenhum outro dado pessoal. O apelido segue `Nickname` do domínio (2 a 20 caracteres, letras com acento, números e espaço; único na turma sem diferenciar maiúsculas). A tela orienta o aluno a não usar o nome completo e normaliza o texto em NFC antes de validar.
- [x] Trilha de módulos com progresso; download do módulo.
- [x] Lição: texto, imagens com texto alternativo, glossário.
- [x] Desafios dos três tipos, com retorno por texto e ícone.
- [x] Fim da lição com resumo.
- [x] Estado com a solução da decisão 3; navegação.
- [x] Testes de widget de cada tela e um teste do fluxo completo sem rede.

## Critério de pronto

Fluxo completo entrada → lição → desafios → fim em teste de widget sem rede; análise e formatação limpas.

## Como foi feita

Refeita em 19/12/2026 sem código do PR #15, corrigindo os achados 15-01 a 15-34 e seguindo o esboço do PR #20. A base (casca, sessão, progresso e modelo do conteúdo) e a integração foram feitas pelo Claude; as fatias, por agentes com modelos menores, cada um na sua worktree. Detalhes em `docs/memoria/etapa-10.md`.
