# Etapa 7 — Domínio

**Objetivo:** as regras do app em Dart puro, testadas sem Flutter.
**Depende de:** etapa 6 e as RN da etapa 1. **Decisões que bloqueiam:** 5 e 9, fechadas. **Perguntas das RN:** P-02 (ordem das lições), P-03 (pontos) e P-04 (níveis), respondidas em 05/12/2026 (RN-27 a RN-29). **Branch:** `etapa-07/dominio`.

## Tarefas (cada uma com teste primeiro)

- [x] Entidades: módulo, lição, desafio, opção, tentativa, progresso, medalha, aluno (apelido e turma), turma.
- [x] Correção de cada tipo de desafio (escolha única, escolha com imagem, montar a resposta, com a ordem das palavras conferida, RN-16).
- [x] Tentativa, conclusão com 70% e melhor tentativa (RN-21 a RN-26); pontos e níveis (RN-28 e RN-29); medalhas (RN-30, lista da P-05); ordem das lições dentro do módulo, com os módulos livres entre si (RN-27).
- [x] Progresso por módulo e da trilha.
- [x] Junção de progresso em conflito: vale o maior, lição por lição (RN-35).
- [x] Casos de teste a partir dos defeitos do TCC (`docs/inventario-tcc.md`): placar zerado entre lições, última resposta contada, sem resposta não conta como acerto, progresso sem passar do total.
- [x] Interfaces (portas) de repositório para a camada de dados, sem implementação.

## Critério de pronto

Toda RN do domínio citada em pelo menos um teste (com o número da RN no nome do teste); cobertura do pacote `domain` ≥ 90%.

## Resultado (05/12/2026)

Feita. 112 testes no pacote `domain` e cobertura de 95,1% das linhas, conferida no CI com `tool/check_coverage.sh` (mínimo de 90%). Detalhes em `docs/memoria/etapa-07.md`.
