# Etapa 7 — Domínio

**Objetivo:** as regras do app em Dart puro, testadas sem Flutter.
**Depende de:** etapa 6 e as RN da etapa 1. **Decisões que bloqueiam:** 5 (identidade do aluno), 9 (offline e conflito). **Branch:** `etapa-07/dominio`.

## Tarefas (cada uma com teste primeiro)

- [ ] Entidades: módulo, lição, desafio, opção, tentativa, progresso, medalha, aluno (apelido e turma), turma.
- [ ] Correção de cada tipo de desafio (escolha única, escolha com imagem, montar a resposta, conforme a RN sobre a ordem).
- [ ] Conclusão de lição, pontos, níveis e medalhas conforme as RN.
- [ ] Progresso por módulo e da trilha.
- [ ] Junção de progresso em conflito: vale o maior, sem perder tentativas (RN de sincronização).
- [ ] Casos de teste a partir dos defeitos do TCC (`docs/inventario-tcc.md`): placar zerado entre lições, última resposta contada, sem resposta não conta como acerto, progresso sem passar do total.
- [ ] Interfaces (portas) de repositório para a camada de dados, sem implementação.

## Critério de pronto

Toda RN do domínio citada em pelo menos um teste (com o número da RN no nome do teste); cobertura do pacote `dominio` ≥ 90%.
