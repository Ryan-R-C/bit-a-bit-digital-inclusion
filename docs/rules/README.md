# Regras de negócio

Escritas na etapa 1 (04/12/2026), depois do fechamento das decisões. O domínio (etapa 7), o backend (etapa 13) e o formato do conteúdo (etapa 4) implementam estas regras; cada teste de regra cita o número da RN.

## Como ler

- **Origem:** de onde vem a regra.
  - `D1` a `D12`: as decisões de `docs/questoes-de-produto.md`.
  - `Produto`: o próprio documento de produto.
  - `stakeholder, em nome do Ryan`: resposta dada pelo stakeholder em nome do Ryan, em 04/12/2026 (registrada em `docs/memoria/etapa-01.md`) ou, nas perguntas P-01 a P-08, em 05/12/2026.
  - `Inventário`: comportamento do TCC descrito em `docs/inventario-tcc.md`.
  - `Proposta`: regra proposta pelo Claude. Só vale depois do ok do stakeholder, em nome do Ryan, registrado na própria linha.
- **Validar:** `professor` (validar com um professor antes do piloto), `jurídico` (validar com alguém da área jurídica antes do lançamento).
- **Perguntas** ficam no fim, com a etapa que bloqueavam e a resposta. Uma regra que depende de pergunta aberta diz isso.
- Mudar uma RN exige registrar a mudança na memória, com data e origem. Não reaproveite números de regras apagadas.

## Areas

One file per area, in this order. The generated [traceability table](traceability.md) lists where code, tests, SQL and tools cite each rule.

1. [Entrada do aluno](01-student-entry.md)
2. [Conteúdo](02-content.md)
3. [Perguntas e correção](03-questions-and-grading.md)
4. [Tentativas e conclusão de lição](04-attempts-and-lesson-completion.md)
5. [Pontos, níveis e medalhas](05-points-levels-and-medals.md)
6. [Turma e meta coletiva](06-class-and-group-goal.md)
7. [Offline e sincronização](07-offline-and-sync.md)
8. [Professor](08-teacher.md)
9. [Retenção e exclusão de dados](09-data-retention-and-deletion.md)
10. [Proibições](10-prohibitions.md)
11. [Plataformas, lojas e documentação](11-platforms-stores-and-documentation.md)
12. [Perguntas](12-questions.md)
